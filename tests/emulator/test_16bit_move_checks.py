"""Code that checks for a specific move compares 16-bit move indexes: cpmove
(CompareMoveIndex), ldmove, IsInMoveList over dw lists, the (move, data) word
tables, and the lists themselves. In identity mode a byte compare still works,
so the static checks at the end are what catch a missed conversion."""

import re
from pathlib import Path

import pytest

from harness import SPECIES, Game
from test_16bit_species_checks import rom_list, source_list

ROOT = Path(__file__).resolve().parents[2]
MOVE_RESERVED = 0xFF


def move_ids():
    """The release ROM's moves (the debug placeholders left out)."""
    ids, value = {}, 0
    text = (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8")
    text = re.sub(r"^if DEF\(_DEBUG\)\n(?:.*\n)*?endc\n", "", text, flags=re.M)
    for line in text.splitlines():
        if line.strip().startswith("DEF NUM_ATTACKS"):
            break
        if line.strip().startswith("const_def"):
            value = 0
        m = re.match(r"\s*const\s+(\w+)", line)
        if m:
            ids[m.group(1)] = value
            value += 1
    return ids


MOVES = move_ids()
NUM_ATTACKS = max(MOVES.values())
# every move index, plus the reserved ID $ff's index ($ffff): index 255 is a real move
IDS = [*range(0, NUM_ATTACKS + 1), 0xFF00 | MOVE_RESERVED]


def index_of(move):
    return move


LISTS = [
    ("EncoreMoves", "data/battle/ai/encore_moves.asm"),
    ("UsefulMoves", "data/battle/ai/useful_moves.asm"),
    ("StallMoves", "data/battle/ai/stall_moves.asm"),
    ("RainDanceMoves", "data/battle/ai/rain_dance_moves.asm"),
    ("SunnyDayMoves", "data/battle/ai/sunny_day_moves.asm"),
    ("NonContactMoves", "data/battle/no_contact_physical_moves.asm"),
    ("CriticalHitMoves", "data/moves/critical_hit_moves.asm"),
    ("MetronomeExcepts", "data/moves/metronome_exception_moves.asm"),
    ("SharpMoves", "engine/abilities/boosting_abilities.asm"),
    ("BallisticsMoves", "engine/abilities/boosting_abilities.asm"),
    ("PunchingMoves", "engine/abilities/boosting_abilities.asm"),
    ("StrongJawMoves", "engine/abilities/boosting_abilities.asm"),
    ("CombatantMoves", "data/abilities/accuracy_abilities/combatant_mons.asm"),
    ("OvercoatBlockedMoves", "engine/abilities/overcoat.asm"),
    ("PowderMoves_EffectCommands", "engine/battle/effect_commands.asm"),
    ("AI_StatusMoveFails.PowderMoves", "engine/battle/ai/immune_moves.asm"),
    ("AI_Smart_Snow.GoodSnowMoves", "engine/battle/ai/layers/ai_smart.asm"),
]
WORD_TABLES = [
    # (label, path, moves in order)
    ("BattleCommand_TrapTarget.Traps", "engine/battle/effect_commands.asm"),
    ("SpeciesHasSureHitAbility.SureHitAbilities", "engine/battle/effect_commands_far.asm"),
]


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.mark.parametrize("label,path", LISTS, ids=[label for label, _ in LISTS])
def test_move_list(game, label, path):
    names = source_list(label, path)
    assert names, label
    expected = {MOVES[name] for name in names}
    assert rom_list(game, label) == [MOVES[name] for name in names]
    bank, addr = game.symbol(label)
    for move in IDS:
        regs = game.call("IsInMoveList", A=game.move_id(move), B=0x12, C=0x34, D=0x56, E=0x78,
                         HL=addr, rom_bank=bank)
        assert regs["carry"] == (index_of(move) in expected), (label, move)
        assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
            (game.move_id(move), 0x12, 0x34, 0x56, 0x78, addr), (label, move)


def word_table(path, label):
    """(move, data label) pairs of the dw table `label`, up to dw -1."""
    lines = (ROOT / path).read_text(encoding="utf-8").splitlines()
    name = label.split(".")[-1]
    start = next(i for i, line in enumerate(lines) if re.match(rf"\.?{name}::?\s*$", line))
    pairs = []
    for line in lines[start + 1:]:
        code = line.split(";")[0].strip()
        if not code:
            continue
        if code == "dw -1":
            return pairs
        m = re.fullmatch(r"dw\s+(\w+),\s*(\w+)", code)
        assert m, f"{label}: not a dw pair: {line!r}"
        pairs.append((m.group(1), m.group(2)))
    raise AssertionError(f"{label}: no dw -1")


@pytest.mark.parametrize("label,path", WORD_TABLES, ids=[label for label, _ in WORD_TABLES])
def test_move_word_table(game, label, path):
    pairs = word_table(path, label)
    assert pairs, label
    mem = game.gb.memory
    bank, addr = game.symbol(label)
    for move, data in pairs:
        word = lambda a: mem[bank, a] | mem[bank, a + 1] << 8
        assert word(addr) == MOVES[move], (label, move)
        assert word(addr + 2) == game.symbol(data)[1], (label, data)
        addr += 4
    assert mem[bank, addr] == mem[bank, addr + 1] == 0xFF, label


def test_compare_move_index(game):
    for move in IDS:
        for target in (MOVES["STRUGGLE"], MOVES["DRAIN_KISS"], 0, index_of(MOVE_RESERVED)):
            regs = game.call("CompareMoveIndex", A=game.move_id(move), B=0x12, C=0x34, D=0x56, E=0x78,
                             HL=target)
            assert regs["zero"] == (index_of(move) == target), (move, target)
            assert (regs["A"], regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
                (game.move_id(move), 0x12, 0x34, 0x56, 0x78, target)


def test_sure_hit_ability_pairs(game):
    pairs = word_table("engine/battle/effect_commands_far.asm",
                       "SpeciesHasSureHitAbility.SureHitAbilities")
    species = SPECIES
    lists = {}
    for move, label in pairs:
        path = next(p for p in (ROOT / "data/abilities").rglob("*.asm")
                    if re.search(rf"^{label}::?\s*$", p.read_text(encoding="utf-8"), re.M))
        lists[label] = {species[n] for n in source_list(label, path.relative_to(ROOT).as_posix())}
    assert any(lists.values())
    for move, label in pairs:
        if not lists[label]:
            continue  # no species has this ability yet
        mon = min(lists[label])
        for probe in (MOVES[move], MOVES["TACKLE"]):
            sure = any(MOVES[m] == probe and mon in lists[l] for m, l in pairs)
            regs = game.call("SpeciesHasSureHitAbility", A=game.mon_id(mon), B=game.move_id(probe), C=0x34, D=0x56, E=0x78)
            assert regs["carry"] == sure, (move, label, probe)
            assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (game.move_id(probe), 0x34, 0x56, 0x78)


@pytest.mark.parametrize("mon", ["DODRIO", "LOPUNNY", "MAGIKARP"])
def test_combatant_sure_hit(game, mon):
    """Combatant: the AI's accuracy and the party move screens see its punches and kicks never miss."""
    has_it = mon != "MAGIKARP"
    for probe, sure in (("DRAIN_PUNCH", has_it), ("BLAZE_KICK", has_it), ("THUNDERPUNCH", has_it),
                        ("TACKLE", False), ("SUCKER_PUNCH", False)):
        regs = game.call("SpeciesHasSureHitAbility", A=game.mon_id(SPECIES[mon]), B=game.move_id(MOVES[probe]),
                         C=0x34, D=0x56, E=0x78)
        assert regs["carry"] == sure, (mon, probe)
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (game.move_id(MOVES[probe]), 0x34, 0x56, 0x78)


def sure_hit_types():
    """(type, list) pairs of SpeciesHasSureHitAbility.SureHitTypes."""
    text = (ROOT / "engine/battle/effect_commands_far.asm").read_text(encoding="utf-8")
    table = re.search(r"^\.SureHitTypes:\n(.*?)^\tdb -1", text, re.M | re.S).group(1)
    return re.findall(r"^\tdbw (\w+), (\w+)", table, re.M)


def move_types():
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    return dict(re.findall(r"^\tmove (\w+),\s*\w+,\s*\w+,\s*(\w+),", text, re.M))


@pytest.mark.parametrize("type_, label", sure_hit_types())
def test_sure_hit_type_lookup(game, type_, label):
    """The type abilities (Stormbound...): the AI's accuracy and the move screens see every move of the type,
    and no other, never miss for the holder (the list given only to Magikarp here)."""
    mem = game.gb.memory
    bank, addr = game.symbol(label)
    saved = [mem[bank, addr + i] for i in range(4)]
    mon = SPECIES["MAGIKARP"]
    mem[bank, addr:addr + 4] = [mon & 0xFF, mon >> 8, 0xFF, 0xFF]
    try:
        for move, its_type in move_types().items():
            probe = game.move_id(MOVES[move])
            regs = game.call("SpeciesHasSureHitAbility", A=game.mon_id(mon), B=probe, C=0x34, D=0x56, E=0x78)
            assert regs["carry"] == (its_type == type_), move
            assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (probe, 0x34, 0x56, 0x78), move
    finally:
        mem[bank, addr:addr + 4] = saved


@pytest.mark.parametrize("mon", ["DROWZEE", "HYPNO", "CLEFAIRY", "CLEFABLE", "MAGIKARP"])
def test_drowsy_aura_sure_hit(game, mon):
    """Drowsy Aura: the AI's accuracy and the move screens see its sleep moves (EFFECT_SLEEP) never miss."""
    has_it = mon != "MAGIKARP"
    for probe, sure in (("HYPNOSIS", has_it), ("SING", has_it), ("LOVELY_KISS", has_it), ("SLEEP_POWDER", has_it),
                        ("DARK_VOID", has_it), ("SPORE", has_it), ("TACKLE", False), ("DREAM_EATER", False)):
        regs = game.call("SpeciesHasSureHitAbility", A=game.mon_id(SPECIES[mon]), B=game.move_id(MOVES[probe]),
                         C=0x34, D=0x56, E=0x78)
        assert regs["carry"] == sure, (mon, probe)
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (game.move_id(MOVES[probe]), 0x34, 0x56, 0x78)


def test_ai_has_move_in_array(game):
    bank, addr = game.symbol("RainDanceMoves")
    rain = rom_list(game, "RainDanceMoves")
    other = next(m for m in range(1, NUM_ATTACKS + 1) if m not in rain)
    for moves, expected in (
        ((other, 0, 0, 0), False),
        ((other, other, other, rain[-1]), True),
        ((rain[0], 0, 0, 0), True),
        ((0, 0, 0, 0), False),
    ):
        regs = game.call("AIHasMoveInArray", HL=addr, B=0x12, C=0x34, D=0x56, E=0x78,
                         writes={"wEnemyMonMoves": list(moves)})
        assert regs["carry"] == expected, moves
        assert (regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
            (0x12, 0x34, 0x56, 0x78, addr)


@pytest.mark.parametrize("damage", (0, 1, 2, 3, 4, 5, 7, 100, 255, 256, 999, 0xFFFF))
def test_drain_healing_amount(game, damage):
    half, kiss = max(1, damage // 2), max(1, 3 * damage // 4)
    for name, a, expected in (
        ("GetDrainHealingAmount", MOVES["DRAIN_KISS"], kiss),
        ("GetDrainHealingAmount", MOVES["ABSORB"], half),
        ("GetDrainKissHealingAmount", 0, kiss),
        ("GetHalfDrainHealingAmount", 0, half),
    ):
        regs = game.call(name, A=game.move_id(a), B=damage >> 8, C=damage & 0xFF, D=0x56, E=0x78, HL=0x1234)
        assert regs["B"] << 8 | regs["C"] == expected, (name, damage)
        assert not regs["zero"], name
        assert (regs["D"], regs["E"], regs["HL"]) == (0x56, 0x78, 0x1234), name


def test_msim_no_usable_move_gives_struggle(game):
    moves, pp = game.symbol("wEnemyMonMoves")[1], game.symbol("wEnemyMonPP")[1]
    usable = MOVES["TACKLE"]
    for move_bytes, pp_bytes, disabled, struggle in (
        ((0, 0, 0, 0), (0, 0, 0, 0), 0, True),
        ((usable, 0, 0, 0), (0, 0, 0, 0), 0, True),
        ((usable, 0, 0, 0), (5, 0, 0, 0), 0, False),
        ((usable, 0, 0, 0), (5, 0, 0, 0), usable, True),
    ):
        regs = game.call("MSim_NoUsableMove", HL=pp, D=moves >> 8, E=moves & 0xFF, C=game.move_id(disabled),
                         writes={"wEnemyMonMoves": list(move_bytes), "wEnemyMonPP": bytes(pp_bytes)})
        assert regs["carry"] == struggle, (move_bytes, pp_bytes, disabled)
        if struggle:
            assert game.move_index(regs["B"]) == MOVES["STRUGGLE"]


def test_dratini_movesets_are_words(game):
    mem = game.gb.memory
    bank, addr = game.symbol("GiveDratini.Moveset0")
    end = game.symbol("GiveDratini.Moveset1")[1]
    words = [mem[bank, a] | mem[bank, a + 1] << 8 for a in range(addr, end, 2)]
    assert words == [MOVES[m] for m in ("WRAP", "THUNDER_WAVE", "TACKLE", "EXTREMESPEED")] + [0]


# --- static checks --------------------------------------------------------

MOVE_NAMES = "|".join(sorted((m for m in MOVES if m != "NO_MOVE"), key=len, reverse=True))
CODE_DIRS = ("engine", "home")
# Animation loads take the low byte of a battle animation index (LoadAnim and
# BattleItemAnimCommon write the high byte themselves), not a move ID.
ANIM_CALLS = re.compile(r"\b(LoadAnim|BattleItemAnimCommon|LoadAimFarcall)\b")


def code_lines(folders):
    for folder in folders:
        for path in sorted((ROOT / folder).rglob("*.asm")):
            rel = path.relative_to(ROOT).as_posix()
            lines = path.read_text(encoding="utf-8").splitlines()
            for n, line in enumerate(lines, 1):
                code = re.sub(r'"[^"]*"', '""', line.split(";")[0])
                yield rel, n, code, lines


def test_no_byte_move_compares_or_loads():
    """No cp of a move constant, and no load of one as an ID, is left in code
    (battle animation code compares 16-bit animation indexes by bytes)."""
    cp = re.compile(rf"^\s*(?:\.?\w+:+\s*)?cp\s+({MOVE_NAMES})\s*$")
    ld = re.compile(rf"^\s*(?:\.?\w+:+\s*)?ld\s+[abcdehl],\s*({MOVE_NAMES})\s*$")
    left = []
    for rel, n, code, lines in code_lines(CODE_DIRS):
        if rel.startswith("engine/battle_anims/"):
            continue
        if cp.match(code):
            left.append(f"{rel}:{n}: {code.strip()}")
        elif ld.match(code):
            following = " ".join(lines[n:n + 2])
            if not ANIM_CALLS.search(following):
                left.append(f"{rel}:{n}: {code.strip()}")
    assert not left, "\n".join(left)


def test_no_byte_move_data_in_battle_code():
    """Move lists and tables in battle, AI, ability, item and event code hold
    16-bit move indexes (party-struct images aside: see Phase 5)."""
    pattern = re.compile(rf"^\s*(?:\.?\w+:+\s*)?(db|dbw|lb)\s[^;]*\b({MOVE_NAMES})\b")
    folders = ("engine", "home", "data/battle", "data/moves", "data/wild")
    left = [f"{rel}:{n}: {code.strip()}" for rel, n, code, _ in code_lines(folders)
            if pattern.match(code)]
    assert not left, "\n".join(left)


def test_no_byte_search_of_move_lists():
    """Every move list is searched by index (IsInMoveList, IsInWordArray or a
    word loop), never with IsInByteArray or IsInArray."""
    labels = {label.split(".")[-1] for label, _ in LISTS}
    left = []
    for rel, n, code, lines in code_lines(CODE_DIRS):
        m = re.match(r"^\s*ld hl, \.?(\w+)\s*$", code)
        if not m or m.group(1) not in labels:
            continue
        for later in lines[n:n + 6]:
            if re.search(r"\b(IsInByteArray|IsInArray|IsInFarByteList)\b", later.split(";")[0]):
                left.append(f"{rel}:{n}: {code.strip()}")
                break
    assert not left, "\n".join(left)
