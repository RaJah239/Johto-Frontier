"""Moves 254-256, past the 8-bit range (Phase 7 of docs/16bit_upgrade_plan.md).

The debug ROM fills indexes 254-256 past the real moves with placeholder moves
PLACEHOLDER_MOVE_<index> (copies of Tackle); real moves take them over as they are
added. Three Mewtwos from givepoke, each taught one of them, run them through the
real game with no fake index hooks: the data tables, a battle using the move, the
Pokédex orders, the box, saving and reloading, and the link payload. Index 254's low
byte is EGG's ID and 255's is the list end, so each is checked where a stored low
byte could be taken for one. The release ROM has no placeholders.

The mons come from givepoke and the battles from loadwildmon, which take
16-bit species indexes, run from a script in ROM0's spare header.
"""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, track_battle_menu_input
from harness import SPECIES, ROOT, Game
from test_quests import CHAR_MAP, encode_text

CHAR_MAP.setdefault("-", 0xE3)

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"
pytestmark = pytest.mark.skipif(not DEBUG_ROM.exists(), reason="debug ROM not built")

MEWTWO = SPECIES["MEWTWO"]
PLACEHOLDERS = (254, 255, 256)  # move indexes


def debug_placeholders():
    """The debug-only placeholder moves' names, in order, and their first index."""
    text = (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8")
    block = re.search(r"^if DEF\(_DEBUG\)\n((?:.*\n)*?)endc\nDEF NUM_ATTACKS", text, re.M)
    names = re.findall(r"^\tconst (\w+)", block.group(1), re.M) if block else []
    return names, len(re.findall(r"^\tconst (?!PLACEHOLDER|NO_MOVE)\w+", text.split("DEF NUM_ATTACKS")[0], re.M))


def move_names():
    """Every move name in the debug ROM's MoveNames, by index (1 first)."""
    text = (ROOT / "data/moves/names.asm").read_text(encoding="utf-8")
    return re.findall(r'^\tli "(.*)"', text, re.M)
LEVELS = (9, 19, 30)
NUM_POKEMON = len(SPECIES)
MAX_DEX_ORDER_LENGTH = 0x200
NEW, OLD, ABC = 0, 1, 2
MASTER_BALL = 1


def run_script(game, *commands):
    """Queue a script of (command, argument bytes) pairs, run from ROM0's spare header."""
    bank, table = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, table:table + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)

    script = b"".join(bytes((opcode(name),)) + args for name, args in commands)
    game.gb.memory[0, 0x104:0x104 + len(script)] = script
    game.write_raw("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


def idle(game, limit=3000, button="b"):
    """Wait for the queued script to start and end (B answers No to a nickname)."""
    game.until(lambda: game.read_raw("wMapReentryScriptQueueFlag")[0] == 0, limit=200)
    game.until(lambda: game.read_raw("wScriptMode") == b"\x00", limit=limit, button=button)
    game.tick(30)


def give(game, species, level):
    count = game.read_raw("wPartyCount")[0]
    run_script(game, ("givepoke", species.to_bytes(2, "little") + bytes((level, 0, 0))), ("end", b""))
    idle(game)
    assert game.read_raw("wPartyCount")[0] == count + 1


@pytest.fixture(scope="module")
def bare():
    """A new game in the debug ROM, with an empty party."""
    with Game(DEBUG_ROM) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
        game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
        game.tick(60)
        assert game.read_raw("wPartyCount")[0] == 0
        yield game.save_state()


def teach(game, slot, move):
    """Make move (an index) party mon slot's only move, with 35 PP."""
    game.write_raw(f"wPartyMon{slot}Moves", bytes((game.move_id(move, exact=True), 0, 0, 0)))
    game.write_raw(f"wPartyMon{slot}PP", bytes((35, 0, 0, 0)))


@pytest.fixture(scope="module")
def party(bare):
    """Party mons 1-3: Mewtwos from givepoke, knowing moves 254, 255 and 256."""
    with Game(DEBUG_ROM) as game:
        game.load_state(bare)
        for slot, (move, level) in enumerate(zip(PLACEHOLDERS, LEVELS), 1):
            give(game, MEWTWO, level)
            teach(game, slot, move)
        yield game.save_state()


@pytest.fixture
def game(party):
    with Game(DEBUG_ROM) as game:
        game.load_state(party)
        yield game


def address(game, name):
    return game.symbol(name)[1]


def mon_id(game, index):
    return game.mon_id(index, exact=True)


def move_id(game, index):
    return game.move_id(index, exact=True)


def stride(game):
    return address(game, "wPartyMon2") - address(game, "wPartyMon1")


def flags(game, name, count=NUM_POKEMON):
    data = game.read_raw(name, (count + 7) // 8)
    return {i + 1 for i in range(count) if data[i // 8] >> (i % 8) & 1}


def party_indexes(game):
    """The party's species and moves, as indexes."""
    count = game.read_raw("wPartyCount")[0]
    ids = game.read_raw("wPartySpecies", count + 1)
    assert ids[count] == 0xFF
    n = stride(game)
    data = game.read_raw("wPartyMon1", n * count)
    mons = [data[i * n:(i + 1) * n] for i in range(count)]
    assert [m[0] for m in mons] == list(ids[:count])
    return ([game.mon_index(s) for s in ids[:count]],
            [[game.move_index(m) for m in mon[2:6] if m] for mon in mons])


PARTY = ([MEWTWO] * 3, [[m] for m in PLACEHOLDERS])


def const(path, name):
    from test_battle import const_value
    return const_value(path, name)


# --- data tables ----------------------------------------------------------


def test_placeholders_fill_254_to_256():
    mons = (ROOT / "constants/pokemon_constants.asm").read_text()
    assert "PLACEHOLDER" not in mons
    names, real = debug_placeholders()
    assert real + len(names) == max(real, PLACEHOLDERS[-1])
    assert names == [f"PLACEHOLDER_MOVE_{i}" for i in range(real + 1, PLACEHOLDERS[-1] + 1)]


@pytest.mark.parametrize("index", PLACEHOLDERS)
def test_move_tables(game, index):
    tackle = const("constants/move_constants.asm", "TACKLE")
    entry = [game.call("GetMoveDataEntry", A=move_id(game, m))["HL"] for m in (index, tackle)]
    bank, moves = game.symbol("Moves")
    assert entry[0] == moves + 7 * (index - 1)
    data = [bytes(game.gb.memory[bank, a + i] for i in range(7)) for a in entry]
    real = debug_placeholders()[1]
    if index > real:
        assert data[0][1:] == data[1][1:]  # Tackle's effect, power, type, accuracy, PP and chance
    out = game.call("GetMoveName", raw_writes={"wNamedObjectIndex": bytes((move_id(game, index),))},
                    reads=[("wStringBuffer1", 13)])
    name = out["wStringBuffer1"].split(b"\x50")[0]
    want = move_names()[index - 1]
    assert name == encode_text(want) and (index <= real or want == f"FakeMove{index}")


def test_party_knows_the_placeholder_moves(game):
    assert party_indexes(game) == PARTY
    for slot, level in enumerate(LEVELS, 1):
        assert game.read_raw(f"wPartyMon{slot}Level")[0] == level
        assert int.from_bytes(game.read_raw(f"wPartyMon{slot}HP", 2), "big") > 0


# --- battle -----------------------------------------------------------------


def wild_battle(game, species, level=5):
    """Start a wild battle with species (an index) and wait for the battle menu."""
    track_battle_menu_input(game)
    game.hits.discard("BattleMenuInput")
    run_script(game, ("loadwildmon", species.to_bytes(2, "little") + bytes((level,))),
               ("startbattle", b""), ("reloadmapafterbattle", b""), ("end", b""))
    game.until(lambda: "BattleMenuInput" in game.hits, limit=4000, button="a")


def move_data(index):
    """Move index's (power, type), from data/moves/moves.asm."""
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    power, type_ = re.findall(r"^\tmove (?!NO_MOVE)\w+,\s*\w+,\s*(\d+),\s*(\w+),", text, re.M)[index - 1]
    return int(power), type_


def move_effect(index):
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    return re.findall(r"^\tmove (?!NO_MOVE)\w+,\s*(\w+),", text, re.M)[index - 1]


def target_for(index, candidates=("QUILAVA", "SQUIRTLE")):
    """The first candidate species (an index) whose types take damage from move index."""
    immune = re.findall(r"^\ttype_matchup (\w+),\s*(\w+),\s*NO_EFFECT",
                        (ROOT / "data/types/type_matchups.asm").read_text(encoding="utf-8"), re.M)
    attacker = move_data(index)[1]
    for name in candidates:
        stats = (ROOT / f"data/pokemon/base_stats/{name.lower()}.asm").read_text(encoding="utf-8")
        types = re.search(r"^\tdb (\w+), (\w+) ; type", stats, re.M).groups()
        if not any((attacker, t) in immune for t in types):
            return SPECIES[name]
    raise AssertionError(f"no candidate takes damage from {attacker}")


@pytest.mark.parametrize("slot", [1, 2, 3])
def test_placeholder_move_is_used(game, slot):
    index = PLACEHOLDERS[slot - 1]
    if slot != 1:  # lead with it
        game.call("SwapPartyMons", C=1, E=slot)
    species, moves = party_indexes(game)
    assert moves[0] == [index]
    wild_battle(game, target_for(index), level=30)  # one the move can damage
    assert game.mon_index(game.read_raw("wBattleMonSpecies")[0]) == species[0]
    assert game.move_index(game.read_raw("wBattleMonMoves")[0]) == index
    growl = const("constants/move_constants.asm", "GROWL")
    game.write_raw("wEnemyMonMoves", bytes((game.move_id(growl), 0, 0, 0)))
    game.write_raw("wEnemyMonPP", b"\x20\x00\x00\x00")
    game.write_raw("wBattleMonSpeed", b"\xff\xff")
    game.write_raw("wEnemyMonSpeed", b"\x00\x01")
    if move_effect(index) == "EFFECT_SNORE":  # it only works while its user sleeps
        game.write_raw("wBattleMonStatus", b"\x03")
    hp = int.from_bytes(game.read_raw("wEnemyMonHP", 2), "big")
    pp = game.read_raw("wBattleMonPP")[0] & 0x3F
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    game.press("a", MENU_PRESS_FRAMES, 30)  # the placeholder move
    name = move_names()[index - 1]
    uses_pp = name != "Struggle"  # (a real move took this index over)
    if uses_pp:
        used = lambda: game.read_raw("wBattleMonPP")[0] & 0x3F < pp
        game.until(used, limit=5000, button="a")
    if move_data(index)[0]:  # a damaging move: wait for the hit
        game.until(lambda: int.from_bytes(game.read_raw("wEnemyMonHP", 2), "big") < hp,
                   limit=5000, button="a")
    if name == "Transform":
        # a real move took this index over: Transform clears the last move and
        # gives the copied moves their own PP, so check that it transformed
        transformed = 1 << 3  # SUBSTATUS_TRANSFORMED
        game.until(lambda: game.read_raw("wPlayerSubStatus5")[0] & transformed, limit=5000, button="a")
        return
    if move_effect(index) == "EFFECT_SLEEP_TALK":
        # a real move took this index over: Sleep Talk clears the last move
        # (BattleCommand_SleepTalk), so check that it ran and used its PP
        assert game.read_raw("wLastPlayerMove")[0] == 0
        assert game.read_raw("wBattleMonPP")[0] & 0x3F == pp - 1
        return
    assert game.move_index(game.read_raw("wLastPlayerMove")[0]) == index
    assert game.read_raw("wBattleMonPP")[0] & 0x3F == pp - uses_pp


# --- Pokédex ----------------------------------------------------------------


@pytest.mark.parametrize("mode", [NEW, OLD, ABC])
def test_dex_orders_list_every_species(game, mode):
    out = game.call("Pokedex_OrderMonsByMode", limit=600,
                    raw_writes={"wCurDexMode": bytes([mode]), "wPokedexSeen": bytes([0xFF] * ((NUM_POKEMON + 7) // 8))},
                    reads=[("wDexListingEnd", 2)])
    mem = game.gb.memory
    bank, a = game.symbol("wPokedexOrder")
    order = [mem[bank, a + 2 * i] | mem[bank, a + 2 * i + 1] << 8 for i in range(MAX_DEX_ORDER_LENGTH)]
    assert not any(order[NUM_POKEMON:])
    assert int.from_bytes(out["wDexListingEnd"], "little") == NUM_POKEMON
    assert sorted(order[:NUM_POKEMON]) == list(range(1, NUM_POKEMON + 1))


# --- box, save and link -----------------------------------------------------


def test_box_deposit_and_withdraw(game):
    def boxed(slot, move):
        out = game.call("GetStorageBoxMon", B=1, C=slot)
        assert not out["carry"] and not out["zero"]  # valid checksum
        buffer = game.read_raw("wBufferMon", 6)
        assert game.mon_index(buffer[0]) == MEWTWO and game.move_index(buffer[2]) == move
        game.call("GetStorageIconMon", B=1, C=slot)
        assert game.mon_index(game.read_raw("wBufferMonAltSpecies")[0]) == MEWTWO

    def swap(**regs):
        assert game.call("SwapStorageBoxSlots", **regs)["A"] == 0

    for slot in (1, 2):  # party mon 1 each time: 254, then 255 (the last mon cannot go)
        swap(D=0, E=1, B=1, C=slot)
        boxed(slot, PLACEHOLDERS[slot - 1])
    swap(D=1, E=1, B=0, C=0)  # 254 back: the party is 256, 254
    swap(D=0, E=1, B=1, C=1)  # 256 in
    boxed(1, 256)
    swap(D=1, E=1, B=0, C=0)
    swap(D=1, E=2, B=0, C=0)
    assert party_indexes(game) == ([MEWTWO] * 3, [[254], [256], [255]])

def test_save_and_reload(party):
    with Game(DEBUG_ROM) as game:
        game.load_state(party)
        game.hook("SaveBackupChecksum")
        game.write_raw("wOptions3", bytes((game.read_raw("wOptions3")[0] | 8,)))  # quick-save
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000, button="a")
        game.tick(120)
        ram, rtc = game.export_cartridge()
    with Game(DEBUG_ROM, ram=ram, rtc=rtc) as game:
        game.hook("PlayerEvents")  # the debug build saves FAST_BOOT: A continues
        game.until(lambda: "PlayerEvents" in game.hits, limit=6000, button="a")
        assert party_indexes(game) == PARTY


def test_link_party_keeps_the_indexes(bare, party):
    """Game A packs its party; game B, whose IDs differ, unpacks it."""
    with Game(DEBUG_ROM) as a, Game(DEBUG_ROM) as b:
        a.load_state(party)
        b.load_state(bare)
        n = stride(a)
        out = a.call("Link_PrepPartyData_Gen2", raw_writes={"wLinkMode": b"\x00"},
                     reads=[("wLinkData", 1300)])
        out = a.call("PackLinkParty", raw_writes={"wLinkData": out["wLinkData"]},
                     reads=[("wLinkData", 1300)])
        data = out["wLinkData"]
        for i in range(400, 410):  # B's tables give these out first
            b.mon_id(i)
            b.move_id(i)
        off = 6 + 11  # SERIAL_PREAMBLE_LENGTH + NAME_LENGTH
        mons = off + 1 + 6 + 1 + 2
        mons_len = address(b, "wOTPartyDataEnd") - address(b, "wOTPartyMons")
        out = b.call("UnpackLinkParty", raw_writes={
            "wOTPartyCount": data[off:off + 1 + 6 + 1],
            "wOTPartyMons": data[mons:mons + mons_len]},
            reads=[("wOTPartyCount", 5), ("wOTPartyMons", 3 * n)])
        count, ot = out["wOTPartyCount"], out["wOTPartyMons"]
        assert count[0] == 3 and count[4] == 0xFF
        assert [b.mon_index(s) for s in count[1:4]] == [MEWTWO] * 3
        assert count[1] != mon_id(a, MEWTWO)  # under B's own IDs
        for i, move in enumerate(PLACEHOLDERS):
            mon = ot[i * n:(i + 1) * n]
            assert b.mon_index(mon[0]) == MEWTWO and b.move_index(mon[2]) == move


# --- the release build ------------------------------------------------------


def test_release_rom_has_no_placeholders():
    fake = bytes((0x85, 0xA0, 0xAA, 0xA4, 0x8C, 0xAE, 0xB5, 0xA4))  # "FakeMove" (move names)
    assert DEBUG_ROM.read_bytes().count(fake) == len(debug_placeholders()[0])
    assert fake not in (ROOT / "johtofrontier.gbc").read_bytes()
    with Game() as game:
        game.tick(400)
        # past NUM_POKEMON: GetCryIndex gives carry, as for a reserved index
        for index, past in ((NUM_POKEMON, False), (NUM_POKEMON + 1, True)):
            assert game.call("GetCryIndex", A=game.mon_id(index, exact=True))["carry"] == past, index
