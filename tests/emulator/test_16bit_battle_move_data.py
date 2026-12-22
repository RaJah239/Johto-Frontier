"""Battle, AI and ability reads of Moves look the entry up by 16-bit move index:
GetMoveDataEntry, AILoadMoveStruct, GetMoveData(EffCmd2) and the per-field
readers built on MoveData_Get*. In identity mode an `ID - 1` read gives the same
bytes, so the static checks at the end are what catch a missed conversion."""

import re
from pathlib import Path

import pytest

from harness import Game
from test_16bit_move_checks import MOVES, NUM_ATTACKS, code_lines

ROOT = Path(__file__).resolve().parents[2]
SIZE = 7  # MOVE_LENGTH
EFFECT, POWER, TYPE, PP = 1, 2, 3, 5
TYPE_MASK, STATUS = 0x3F, 0xC0
MOVE_IDS = range(1, NUM_ATTACKS + 1)


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def loaded(game, move, data):
    # a loaded struct's MOVE_ANIM is the move ID (the ROM entry holds the index low byte)
    return bytes([game.move_id(move)]) + data[1:]


@pytest.fixture(scope="module")
def entry(game):
    bank, table = game.symbol("Moves")
    mem = game.gb.memory
    return lambda move: bytes(mem[bank, table + SIZE * (move - 1) + i] for i in range(SIZE))


def test_get_move_data_entry(game):
    bank, table = game.symbol("Moves")
    for move in MOVE_IDS:
        regs = game.call("GetMoveDataEntry", A=game.move_id(move), B=0x12, C=0x34, D=0x56, E=0x78)
        assert regs["HL"] == table + SIZE * (move - 1), move
        assert (regs["B"], regs["C"], regs["D"], regs["E"]) == (0x12, 0x34, 0x56, 0x78)


@pytest.mark.parametrize("routine", ["GetMoveData", "GetMoveDataEffCmd2"])
def test_get_move_data_copies_entry(game, entry, routine):
    _, dst = game.symbol("wStringBuffer1")
    for move in MOVE_IDS:
        regs = game.call(routine, A=game.move_id(move), D=dst >> 8, E=dst & 0xFF,
                         writes={"wStringBuffer1": bytes([0xAA] * SIZE)},
                         reads=[("wStringBuffer1", SIZE)])
        assert regs["wStringBuffer1"] == loaded(game, move, entry(move)), (routine, move)


@pytest.mark.parametrize("routine,struct", [
    ("AILoadMoveStruct", "wEnemyMoveStruct"),
    ("AIGetEnemyMove", "wEnemyMoveStruct"),
    ("AIGetPlayerMove", "wPlayerMoveStruct"),
    ("AIGetMoveAttributes", "wEnemyMoveStruct"),
])
def test_ai_move_struct_loads(game, entry, routine, struct):
    # Hidden Power and Flail get their user's type or power: skip their effects
    special = {entry(MOVES["HIDDEN_POWER"])[EFFECT], entry(MOVES["FLAIL"])[EFFECT]}
    _, dst = game.symbol(struct)
    for move in MOVE_IDS:
        want = entry(move)
        if want[EFFECT] in special:
            continue
        regs = game.call(routine, A=game.move_id(move), D=dst >> 8, E=dst & 0xFF,
                         writes={struct: bytes([0xAA] * SIZE)}, reads=[(struct, SIZE)])
        assert regs[struct] == loaded(game, move, want), (routine, move)


def test_field_readers(game, entry):
    flying = entry(MOVES["FLY"])[TYPE] & TYPE_MASK
    for move in MOVE_IDS:
        e = entry(move)
        regs = game.call("GetMoveEffect", B=game.move_id(move))
        assert regs["B"] == e[EFFECT], move
        regs = game.call("GetMovePower", B=game.move_id(move))
        assert regs["B"] == e[POWER], move
        regs = game.call("AI_LastTurn.MoveEffect", A=game.move_id(move), B=0x12, C=0x34, HL=0x9ABC)
        assert regs["A"] == e[EFFECT], move
        assert (regs["B"], regs["C"], regs["HL"]) == (0x12, 0x34, 0x9ABC)
        regs = game.call("GaleWingsIsFlyingMove", A=game.move_id(move))
        assert regs["zero"] == ((e[TYPE] & TYPE_MASK) == flying), move
        regs = game.call("GaleWingsIsDamagingMove", A=game.move_id(move))
        assert regs["zero"] == (e[POWER] == 0), move
        regs = game.call("PranksterIsStatusMove", A=game.move_id(move), B=0x12, C=0x34)
        assert regs["zero"] == ((e[TYPE] & ~TYPE_MASK & 0xFF) == STATUS), move
        assert (regs["B"], regs["C"]) == (0x12, 0x34)


def test_auto_wild_move_tier_reads_move_a(game):
    """AutoWild_MoveTier takes the move in a (it used to read the power of
    whatever move ID was in b)."""
    growl, tackle = MOVES["GROWL"], MOVES["TACKLE"]
    assert game.call("AutoWild_MoveTier", A=game.move_id(growl), B=game.move_id(tackle))["A"] == 0xFF
    assert game.call("AutoWild_MoveTier", A=game.move_id(tackle), B=game.move_id(growl))["A"] != 0xFF


# --- static checks --------------------------------------------------------

# the only code that may address Moves directly: the index lookups themselves
MOVES_LOOKUPS = {"engine/pokemon/move_data.asm", "home/16bit.asm"}


def test_no_moves_table_reads_by_id():
    """Code reaches Moves only through GetMoveDataEntry, AILoadMoveStruct,
    GetMoveData(EffCmd2) or MoveData_Get*; BANK(Moves) for the entry's bank."""
    pattern = re.compile(r"(?<![\w.])Moves(?!\w)")
    left = []
    for rel, n, code, _ in code_lines(("engine", "home")):
        if rel in MOVES_LOOKUPS:
            continue
        if pattern.search(code.replace("BANK(Moves)", "")):
            left.append(f"{rel}:{n}: {code.strip()}")
    assert not left, "\n".join(left)


def test_move_data_copies_take_the_id():
    """GetMoveData and GetMoveDataEffCmd2 take the move ID itself, not ID - 1."""
    call = re.compile(r"\b(call|newfarcall|farcall)\s+(GetMoveData|GetMoveDataEffCmd2)\s*$")
    left = []
    for rel, n, code, lines in code_lines(("engine", "home")):
        if not call.search(code):
            continue
        before = [l.split(";")[0].strip() for l in lines[max(0, n - 4):n - 1]]
        if "dec a" in before:
            left.append(f"{rel}:{n}: {code.strip()}")
    assert not left, "\n".join(left)
