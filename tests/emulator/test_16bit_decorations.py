"""Decoration names with 16-bit species.

DecorationAttributes stores a poster's or doll's species as a 16-bit index
(some, such as RAIKOU, DITTO and UNOWN, are past 255). GetDecorationName must
convert it to an ID and name the mon at that index."""

import pytest

from harness import Game

DECO_POSTER, DECO_DOLL, DECO_BIGDOLL = 4, 5, 6
STRUCT_LENGTH = 7  # type, name (2), action, event flag (2), sprite
TERM = 0x50


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def decorations(game):
    """(deco, type, species index) for every poster and doll in the ROM table."""
    mem = game.gb.memory
    bank, table = game.symbol("DecorationAttributes")
    _, end = game.symbol("GetDecoName")  # data/decorations/names.asm follows the table
    _, names = game.symbol("DecorationNames")
    end = min(end, names)
    out = []
    for deco in range((end - table) // STRUCT_LENGTH):
        e = table + STRUCT_LENGTH * deco
        type_ = mem[bank, e]
        if type_ in (DECO_POSTER, DECO_DOLL, DECO_BIGDOLL):
            out.append((deco, type_, mem[bank, e + 1] | mem[bank, e + 2] << 8))
    return out


def mon_name(game, index):
    mem = game.gb.memory
    bank, table = game.symbol("PokemonNames")
    raw = bytes(mem[bank, table + 10 * (index - 1) + i] for i in range(10))
    return raw.split(bytes([TERM]))[0]


def test_table_has_species_past_255(game):
    assert any(index > 0xFF for _, _, index in decorations(game))


def test_decoration_names(game):
    _, buf = game.symbol("wStringBuffer3")
    decos = decorations(game)
    assert decos
    for deco, type_, index in decos:
        regs = game.call("GetDecorationName", A=deco, HL=buf, reads=[("wStringBuffer3", 20)])
        got = regs["wStringBuffer3"].split(bytes([TERM]))[0]
        assert mon_name(game, index) in got, (deco, type_, hex(index))
