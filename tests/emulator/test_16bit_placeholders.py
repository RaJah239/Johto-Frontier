"""Debug-build placeholders past the 8-bit range (Phase 7 of docs/16bit_upgrade_plan.md).

The debug ROM adds species PLACEHOLDER_254-256 (Mewtwo, but breedable; 254 evolves
to 255 at level 10, 255 to 256 at level 20) and moves PLACEHOLDER_MOVE_254-256
(copies of Tackle). These run through the real game with no fake index hooks:
the data tables, a wild battle and catch, a battle using the move, evolution, the
Pokédex orders, breeding, the box, saving and reloading, and the link payload.
Index 254's low byte is EGG's ID and 255's is the list end, so each is checked
where a stored low byte could be taken for one. The release ROM has none of them.

The mons come from givepoke and the battles from loadwildmon, which take
16-bit species indexes, run from a script in ROM0's spare header.
"""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, track_battle_menu_input
from harness import ROOT, Game

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"
pytestmark = pytest.mark.skipif(not DEBUG_ROM.exists(), reason="debug ROM not built")

MEWTWO, DITTO, EGG = 253, 251, 0xFE
PLACEHOLDERS = (254, 255, 256)
LEVELS = (9, 19, 30)  # below each evolution: each knows only the move of its own index
NUM_POKEMON = 256
MAX_DEX_ORDER_LENGTH = 0x200
NEW, OLD, ABC = 0, 1, 2
BASE_STATS, BASE_TYPES = slice(1, 7), slice(9, 11)  # after the dex number; types after the EVs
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


@pytest.fixture(scope="module")
def party(bare):
    """Party mons 1-3: species 254, 255 and 256 from givepoke."""
    with Game(DEBUG_ROM) as game:
        game.load_state(bare)
        for species, level in zip(PLACEHOLDERS, LEVELS):
            give(game, species, level)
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


PARTY = (list(PLACEHOLDERS), [[m] for m in PLACEHOLDERS])


def const(path, name):
    from test_battle import const_value
    return const_value(path, name)


def base_data(game, index):
    out = game.call("GetBaseData", raw_writes={"wCurSpecies": bytes((mon_id(game, index),))},
                    reads=[("wCurBaseData", 32)])
    return out["wCurBaseData"]


# --- data tables ----------------------------------------------------------


def test_constants_follow_mewtwo_and_zen_headbutt():
    mons = (ROOT / "constants/pokemon_constants.asm").read_text()
    moves = (ROOT / "constants/move_constants.asm").read_text()
    assert re.search(r"const MEWTWO .*\nif DEF\(_DEBUG\)\n(?:;.*\n)*"
                     r"\tconst PLACEHOLDER_254 .*\n\tconst PLACEHOLDER_255 .*\n\tconst PLACEHOLDER_256 .*\n"
                     r"endc\nDEF NUM_POKEMON EQU const_value - 1\n", mons)
    assert re.search(r"const ZEN_HEADBUTT\n(?:;.*\n)*DEF NUM_REAL_MOVES EQU const_value - 1\n"
                     r"if DEF\(_DEBUG\)\n(?:;.*\n)*\tconst PLACEHOLDER_MOVE_254\n"
                     r"\tconst PLACEHOLDER_MOVE_255\n\tconst PLACEHOLDER_MOVE_256\nendc\n"
                     r"DEF NUM_ATTACKS EQU const_value - 1\n", moves)


@pytest.mark.parametrize("index", PLACEHOLDERS)
def test_species_tables(game, index):
    mem = game.gb.memory
    want, got = base_data(game, MEWTWO), base_data(game, index)
    assert got[BASE_STATS] == want[BASE_STATS] and got[BASE_TYPES] == want[BASE_TYPES]

    bank, names = game.symbol("PokemonNames")
    name = lambda i: bytes(mem[bank, names + 10 * (i - 1) + n] for n in range(10)).split(b"\x50")[0]
    out = game.call("GetPokemonName", raw_writes={"wNamedObjectIndex": bytes((mon_id(game, index),))},
                    reads=[("wStringBuffer1", 11)])
    assert out["wStringBuffer1"].split(b"\x50")[0] == name(index) != name(MEWTWO)

    out = game.call("GetCryIndex", A=mon_id(game, index))
    assert not out["carry"] and out["B"] << 8 | out["C"] == index - 1

    pal = [game.call("GetMonROMPalettePointer", A=mon_id(game, s))["HL"] for s in (index, MEWTWO)]
    assert pal[0] - pal[1] == 8 * (index - MEWTWO)  # its own entry (a copy of Mewtwo's)
    pics = [game.call("GetFrontpicPointer", raw_writes={"wCurPartySpecies": bytes((mon_id(game, s),))})
            for s in (index, MEWTWO)]
    assert (pics[0]["B"], pics[0]["HL"]) == (pics[1]["B"], pics[1]["HL"])
    _, minis = game.symbol("MiniIconPointers")
    minis = [game.call("GetMiniSpeciesEntry", A=mon_id(game, s), D=minis >> 8, E=minis & 0xFF)
             for s in (index, MEWTWO)]
    assert [(m["B"], m["D"], m["E"]) for m in minis[:1]] == [(m["B"], m["D"], m["E"]) for m in minis[1:]]
    entries = [game.call("GetDexEntryPointer", B=mon_id(game, s), C=0x34) for s in (index, MEWTWO)]
    assert (entries[0]["B"], entries[0]["D"], entries[0]["E"]) == (entries[1]["B"], entries[1]["D"], entries[1]["E"])


@pytest.mark.parametrize("index", PLACEHOLDERS)
def test_move_tables(game, index):
    tackle = const("constants/move_constants.asm", "TACKLE")
    entry = [game.call("GetMoveDataEntry", A=move_id(game, m))["HL"] for m in (index, tackle)]
    bank = game.symbol("Moves")[0]
    data = [bytes(game.gb.memory[bank, a + i] for i in range(7)) for a in entry]
    assert data[0][1:] == data[1][1:]  # Tackle's effect, power, type, accuracy, PP and chance
    out = game.call("GetMoveName", raw_writes={"wNamedObjectIndex": bytes((move_id(game, index),))},
                    reads=[("wStringBuffer1", 13)])
    names = [out["wStringBuffer1"].split(b"\x50")[0]]
    out = game.call("GetMoveName", raw_writes={"wNamedObjectIndex": bytes((move_id(game, tackle),))},
                    reads=[("wStringBuffer1", 13)])
    assert names[0] and names[0] != out["wStringBuffer1"].split(b"\x50")[0]


def test_givepoke_gives_the_placeholders(game):
    assert party_indexes(game) == PARTY
    assert set(PLACEHOLDERS) <= flags(game, "wPokedexCaught") & flags(game, "wPokedexSeen")
    for slot, level in enumerate(LEVELS, 1):
        assert game.read_raw(f"wPartyMon{slot}Level")[0] == level
        assert int.from_bytes(game.read_raw(f"wPartyMon{slot}HP", 2), "big") > 0


# --- battle, catch and evolution -------------------------------------------


def wild_battle(game, species, level=5):
    """Start a wild battle with species (an index) and wait for the battle menu."""
    track_battle_menu_input(game)
    game.hits.discard("BattleMenuInput")
    run_script(game, ("loadwildmon", species.to_bytes(2, "little") + bytes((level,))),
               ("startbattle", b""), ("reloadmapafterbattle", b""), ("end", b""))
    game.until(lambda: "BattleMenuInput" in game.hits, limit=4000, button="a")


@pytest.mark.parametrize("index", PLACEHOLDERS)
def test_wild_placeholder_is_caught(bare, index):
    with Game(DEBUG_ROM) as game:
        game.load_state(bare)
        give(game, MEWTWO, 50)
        game.write_raw("wNumBalls", b"\x01")
        game.write_raw("wBalls", bytes((MASTER_BALL, 1, 0xFF)))
        wild_battle(game, index)
        assert game.mon_index(game.read_raw("wEnemyMonSpecies")[0]) == index
        assert index in flags(game, "wPokedexSeen") and index not in flags(game, "wPokedexCaught")
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("PokeBallEffect.ThrowBallAnim")
        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits, limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.press("a", MENU_PRESS_FRAMES, 30)  # Use
        game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits, limit=2000, button="a")
        game.until(lambda: game.read_raw("wPartyCount")[0] == 2, limit=5000, button="a")
        game.until(lambda: game.read_raw("wBattleMode") == b"\x00", limit=6000, button="b")
        species, moves = party_indexes(game)
        assert species == [MEWTWO, index]
        assert index in flags(game, "wPokedexCaught")


@pytest.mark.parametrize("slot", [1, 2, 3])
def test_placeholder_uses_its_move(game, slot):
    index = PLACEHOLDERS[slot - 1]
    if slot != 1:  # lead with it
        game.call("SwapPartyMons", C=1, E=slot)
    species, moves = party_indexes(game)
    assert species[0] == index and moves[0] == [index]
    wild_battle(game, const("constants/pokemon_constants.asm", "QUILAVA"), level=30)
    assert game.mon_index(game.read_raw("wBattleMonSpecies")[0]) == index
    assert game.move_index(game.read_raw("wBattleMonMoves")[0]) == index
    growl = const("constants/move_constants.asm", "GROWL")
    game.write_raw("wEnemyMonMoves", bytes((game.move_id(growl), 0, 0, 0)))
    game.write_raw("wEnemyMonPP", b"\x20\x00\x00\x00")
    game.write_raw("wBattleMonSpeed", b"\xff\xff")
    game.write_raw("wEnemyMonSpeed", b"\x00\x01")
    hp = int.from_bytes(game.read_raw("wEnemyMonHP", 2), "big")
    pp = game.read_raw("wBattleMonPP")[0] & 0x3F
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    game.press("a", MENU_PRESS_FRAMES, 30)  # the placeholder move
    game.until(lambda: int.from_bytes(game.read_raw("wEnemyMonHP", 2), "big") < hp,
               limit=5000, button="a")
    assert game.move_index(game.read_raw("wLastPlayerMove")[0]) == index
    assert game.read_raw("wBattleMonPP")[0] & 0x3F == pp - 1


@pytest.mark.parametrize("old,new,level", [(254, 255, 10), (255, 256, 20)])
def test_placeholder_evolves(bare, old, new, level):
    with Game(DEBUG_ROM) as game:
        game.load_state(bare)
        give(game, old, level)
        assert new not in flags(game, "wPokedexCaught")
        game.write_raw("wCurPartyMon", b"\x00")
        bank, evolve = game.symbol("EvolvePokemon")
        run_script(game, ("callasm", bytes((bank, evolve & 0xFF, evolve >> 8))), ("end", b""))
        game.until(lambda: game.mon_index(game.read_raw("wPartyMon1Species")[0]) == new,
                   limit=4000, button="a")
        idle(game, button="a")
        species, _ = party_indexes(game)
        assert species == [new]
        assert new in flags(game, "wPokedexCaught") and new in flags(game, "wPokedexSeen")


def test_pre_evolutions(game):
    for index, pre in ((256, 255), (255, 254), (254, 254)):
        out = game.call("GetPreEvolution", raw_writes={"wCurPartySpecies": bytes((mon_id(game, index),))})
        assert out["carry"] == (index != 254)
        assert game.mon_index(game.read_raw("wCurPartySpecies")[0]) == pre


# --- Pokédex ----------------------------------------------------------------


@pytest.mark.parametrize("mode", [NEW, OLD, ABC])
def test_dex_orders_list_the_placeholders(game, mode):
    out = game.call("Pokedex_OrderMonsByMode", limit=600,
                    raw_writes={"wCurDexMode": bytes([mode]), "wPokedexSeen": bytes([0xFF] * 32)},
                    reads=[("wDexListingEnd", 2)])
    mem = game.gb.memory
    bank, a = game.symbol("wPokedexOrder")
    order = [mem[bank, a + 2 * i] | mem[bank, a + 2 * i + 1] << 8 for i in range(MAX_DEX_ORDER_LENGTH)]
    assert not any(order[NUM_POKEMON:])
    assert int.from_bytes(out["wDexListingEnd"], "little") == NUM_POKEMON
    assert sorted(order[:NUM_POKEMON]) == list(range(1, NUM_POKEMON + 1))
    assert order[NUM_POKEMON - 3:NUM_POKEMON] == list(PLACEHOLDERS)  # each order lists them last
    for position, index in zip(range(NUM_POKEMON - 3, NUM_POKEMON), PLACEHOLDERS):  # the grid's cells
        out = game.call("DexGrid_GetListSpecies", HL=position, wram_bank=5)
        assert game.mon_index(out["A"]) == index


# --- breeding, box, save and link -------------------------------------------


def test_day_care_egg_of_256_is_254(game):
    length = address(game, "wBreedMon2") - address(game, "wBreedMon1")
    mon = bytearray(game.read_raw("wPartyMon3", length))  # species 256
    game.write_raw("wBreedMon1", bytes(mon))
    mon[0] = game.mon_id(DITTO)
    mon[6] ^= 0xFF  # another trainer's ID
    game.write_raw("wBreedMon2", bytes(mon))
    game.write_raw("wDayCareMan", b"\x01")
    game.write_raw("wDayCareLady", b"\x01")
    game.call("DayCare_InitBreeding", limit=60)
    assert game.read_raw("wBreedingCompatibility")[0] != 0
    assert game.mon_index(game.read_raw("wEggMonSpecies")[0]) == 254
    assert not game.call("DayCare_GiveEgg", limit=60)["carry"]
    assert game.read_raw("wPartySpecies", 5) == bytes((*game.read_raw("wPartySpecies", 3), EGG, 0xFF))
    assert game.mon_index(game.read_raw("wPartyMon4Species")[0]) == 254

    # saved: the Egg's index 254 has EGG's ID as its low byte; the Egg flag tells them apart
    game.call("SavePokemonData")
    game.write_raw("wPartyMon4Species", b"\x00")
    game.write_raw("wBreedMon1Species", b"\x00")
    game.call("LoadPokemonData")
    assert game.mon_index(game.read_raw("wPartyMon4Species")[0]) == 254
    assert game.read_raw("wPartySpecies", 5)[3:] == bytes((EGG, 0xFF))
    assert game.mon_index(game.read_raw("wBreedMon1Species")[0]) == 256


def test_box_deposit_and_withdraw(game):
    def boxed(slot, index):
        out = game.call("GetStorageBoxMon", B=1, C=slot)
        assert not out["carry"] and not out["zero"]  # valid checksum
        buffer = game.read_raw("wBufferMon", 6)
        assert game.mon_index(buffer[0]) == index and game.move_index(buffer[2]) == index
        game.call("GetStorageIconMon", B=1, C=slot)
        assert game.mon_index(game.read_raw("wBufferMonAltSpecies")[0]) == index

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
    assert party_indexes(game) == ([254, 256, 255], [[254], [256], [255]])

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
    """Game A packs its party of placeholders; game B, whose IDs differ, unpacks it."""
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
        assert [b.mon_index(s) for s in count[1:4]] == list(PLACEHOLDERS)
        assert list(count[1:4]) != [mon_id(a, s) for s in PLACEHOLDERS]  # under B's own IDs
        for i, species in enumerate(PLACEHOLDERS):
            mon = ot[i * n:(i + 1) * n]
            assert b.mon_index(mon[0]) == species and b.move_index(mon[2]) == species


# --- the release build ------------------------------------------------------


def test_release_rom_has_no_placeholders():
    release = (ROOT / "johtofrontier.sym").read_text()
    debug = DEBUG_ROM.with_suffix(".sym").read_text()
    labels = re.compile(r"^\w+:\w+ Placeholder25[4-6]EvosAttacks$", re.M)
    assert len(labels.findall(debug)) == 3
    assert not labels.findall(release)
    with Game() as game:
        game.tick(400)
        # past NUM_POKEMON (253): GetCryIndex gives carry, as for a reserved index
        for index, past in ((253, False), (254, True), (256, True)):
            assert game.call("GetCryIndex", A=game.mon_id(index, exact=True))["carry"] == past, index
