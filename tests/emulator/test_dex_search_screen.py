"""Pokédex search screen: type rows and options, without Area Search.

Rows (Pokedex_UpdateSearchScreen.ArrowCursorData): TYPE 1, TYPE 2, TYPE SEARCH,
CANCEL, centred in the box."""

import pytest

from harness import Game

W = 20
D_RIGHT, D_LEFT = 0x10, 0x20


def encode(s):
    out = bytearray()
    for ch in s:
        if ch == " ":
            out.append(0x7F)
        elif "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(0xF6 + ord(ch) - ord("0"))
    return bytes(out)


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def test_search_screen_layout(game):
    regs = game.call("Pokedex_DrawSearchScreenBG", limit=1200,
                     writes={"wTilemap": bytes(W * 18)}, reads=[("wTilemap", W * 18)])
    screen = regs["wTilemap"]

    def at(x, y, n):
        return screen[y * W + x:y * W + x + n]

    for y, label in ((6, "Type1"), (8, "Type2"), (11, "Type Search"), (13, "Cancel")):
        assert at(3, y, len(label)) == encode(label), label
    for y in (4, 7, 9, 10, 12, 14, 15):  # Area Search row and the gaps stay empty
        assert set(at(1, y, 18)) <= {0x7F, 0}, y


def test_menu_has_four_rows(game):
    bank, a = game.symbol("Pokedex_UpdateSearchScreen.ArrowCursorData")
    assert game.gb.memory[bank, a + 1] == 4


@pytest.mark.parametrize("row,field", [(0, "wDexSearchMonType1"), (1, "wDexSearchMonType2")])
def test_type_rows_change_their_own_type(game, row, field):
    other = "wDexSearchMonType2" if row == 0 else "wDexSearchMonType1"
    regs = game.call("Pokedex_UpdateSearchMonType",
                     writes={"wDexArrowCursorPosIndex": bytes([row]), "hJoyLast": bytes([D_RIGHT]),
                             "wDexSearchMonType1": b"\x03", "wDexSearchMonType2": b"\x05"},
                     reads=[(field, 1), (other, 1)])
    assert regs["carry"]
    assert regs[field][0] == (3 if row == 0 else 5) + 1
    assert regs[other][0] == (5 if row == 0 else 3)
    regs = game.call("Pokedex_UpdateSearchMonType",
                     writes={"hJoyLast": bytes([D_LEFT])}, reads=[(field, 1)])
    assert regs["carry"]
    assert regs[field][0] == (3 if row == 0 else 5)


@pytest.mark.parametrize("row", [2, 3])
def test_other_rows_leave_types_alone(game, row):
    regs = game.call("Pokedex_UpdateSearchMonType",
                     writes={"wDexArrowCursorPosIndex": bytes([row]), "hJoyLast": bytes([D_RIGHT]),
                             "wDexSearchMonType1": b"\x03", "wDexSearchMonType2": b"\x05"},
                     reads=[("wDexSearchMonType1", 1), ("wDexSearchMonType2", 1)])
    assert not regs["carry"]
    assert (regs["wDexSearchMonType1"][0], regs["wDexSearchMonType2"][0]) == (3, 5)


def test_type1_wraps_without_blank_type2_does(game):
    regs = game.call("Pokedex_PrevSearchMonType",
                     writes={"wDexArrowCursorPosIndex": b"\x00", "wDexSearchMonType1": b"\x01"},
                     reads=[("wDexSearchMonType1", 1)])
    top = regs["wDexSearchMonType1"][0]
    assert top > 1
    regs = game.call("Pokedex_NextSearchMonType", reads=[("wDexSearchMonType1", 1)])
    assert regs["wDexSearchMonType1"][0] == 1  # type 1 never reaches "----"
    regs = game.call("Pokedex_NextSearchMonType",
                     writes={"wDexArrowCursorPosIndex": b"\x01", "wDexSearchMonType2": bytes([top])},
                     reads=[("wDexSearchMonType2", 1)])
    assert regs["wDexSearchMonType2"][0] == 0
