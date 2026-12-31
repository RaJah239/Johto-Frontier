"""Home wrappers that switch to a routine's bank and back (home/*.asm), called directly.

Each wrapper is checked against its banked routine called straight: same
registers and memory out, and the caller's ROM bank restored."""

import pytest

from harness import Game



@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


REGS = ("A", "B", "C", "D", "E", "HL", "zero", "carry")


def compare(game, wrapper, routine, reads=(), raw_writes=None, wrapper_regs=None, **regs):
    """Call wrapper from another ROMX bank and routine directly; return both results."""
    assert game.symbol(wrapper)[1] < 0x4000, f"{wrapper} is not in ROM0"
    caller_bank = 2 if game.symbol(routine)[0] == 1 else 1
    via = game.call(wrapper, rom_bank=caller_bank, raw_writes=raw_writes,
                    reads=[*reads, ("hROMBank", 1)], **(wrapper_regs or regs))
    direct = game.call(routine, raw_writes=raw_writes, reads=list(reads), **regs)
    assert via["hROMBank"] == bytes([caller_bank]), f"{wrapper} left the bank switched"
    return via, direct


@pytest.mark.parametrize("angle", [0, 8, 16, 24, 40, 63])
def test_sine_returns_the_result_in_a(game, angle):
    # Sine used homecall, whose `pop af` returned the caller's bank in a
    via, direct = compare(game, "Sine", "_Sine", wrapper_regs={"A": angle, "D": 0x30},
                          E=angle, D=0x30)
    assert via["A"] == direct["A"]
    assert via["HL"] == direct["HL"]


def test_print_num(game):
    number, dest = "wStringBuffer1", "wStringBuffer2"
    writes = {number: bytes([0x01, 0xE2, 0x40]), dest: bytes([0x7F]) * 12}
    hl = game.symbol(dest)[1]
    de = game.symbol(number)[1]
    via, direct = compare(game, "PrintNum", "_PrintNum", reads=[(dest, 12)], raw_writes=writes,
                          HL=hl, D=de >> 8, E=de & 0xFF, B=3, C=6)
    assert via[dest] == direct[dest]
    assert via[dest] != bytes([0x7F]) * 12
    for reg in REGS:
        assert via[reg] == direct[reg], reg


def test_load_overworld_tilemap(game):
    via, direct = compare(game, "LoadOverworldTilemap", "_LoadOverworldTilemap",
                          reads=[("wTilemap", 20 * 18)])
    assert via["wTilemap"] == direct["wTilemap"]
