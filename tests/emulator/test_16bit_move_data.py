"""Move data (Moves) read by 16-bit move index: the MoveData_Get* helpers and FillPP."""

import pytest

from harness import Game

from test_16bit_move_checks import NUM_ATTACKS  # the release ROM's moves
FIELDS = {"Effect": 1, "Power": 2, "Type": 3, "Accuracy": 4, "PP": 5, "Chance": 6}


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def moves(game):
    mem = game.gb.memory
    bank, table = game.symbol("Moves")
    size = 7
    return lambda move, field: mem[bank, table + size * (move - 1) + field]


@pytest.mark.parametrize("name,field", FIELDS.items())
def test_move_data_fields(game, moves, name, field):
    for move in range(1, NUM_ATTACKS + 1):
        regs = game.call(f"MoveData_Get{name}", A=game.move_id(move), B=0x12, C=0x34, D=0x56, E=0x78, HL=0x9ABC)
        assert regs["A"] == moves(move, field), (name, move)
        assert (regs["B"], regs["C"], regs["D"], regs["E"], regs["HL"]) == \
            (0x12, 0x34, 0x56, 0x78, 0x9ABC)


def test_fill_pp(game, moves):
    _, src = game.symbol("wStringBuffer2")
    _, dst = game.symbol("wStringBuffer3")
    for chunk in ([1, 2, 3, 4], [NUM_ATTACKS, 0, 0, 0], [57, 0, 100, 200]):
        # with the ID table full (after test_move_data_fields), allocating one
        # move's ID can reclaim the slot just given to another: ask again
        ids = [game.move_id(m) for m in chunk]
        ids = [game.move_id(m) for m in chunk]
        assert [game.move_index(i) if i else 0 for i in ids] == chunk
        regs = game.call("FillPP", HL=src, D=dst >> 8, E=dst & 0xFF,
                         writes={"wStringBuffer2": bytes(ids), "wStringBuffer3": bytes([0xAA] * 4)},
                         reads=[("wStringBuffer3", 4)])
        want = bytes(moves(m, FIELDS["PP"]) if m else 0 for m in chunk)
        assert regs["wStringBuffer3"] == want, chunk
