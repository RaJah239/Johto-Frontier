"""Home copy and fill routines (home/copy.asm), called directly.

CopyBytes copies 4 bytes per loop pass (ported from Polished Crystal); these
cases cover every remainder of the length mod 4, lengths around 256, and the
register results callers may use (bc = 0, z, a = the last byte copied, hl and
de past the copied bytes)."""

import pytest

from harness import Game

SCRATCH = "w6_d000"  # WRAM bank 6 scratch (wDecompressScratch)
BANK = 6
SRC = 0xD000
DST = 0xD800
GUARD = 0xA5
SIZE = 0xFF0  # PyBoy cannot read a slice ending at $e000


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


def pattern(length):
    return bytes((i * 7 + 3) & 0xFF for i in range(length))


def scratch(length):
    """Source bytes at SRC, guard bytes over the whole destination area."""
    data = bytearray([GUARD]) * SIZE
    data[0:length] = pattern(length)
    return bytes(data)


@pytest.mark.parametrize("length", [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 31, 255, 256, 257, 258, 259, 260, 261, 1000, 0x7E0])
def test_copy_bytes(game, length):
    out = game.call("CopyBytes", wram_bank=BANK, raw_writes={SCRATCH: scratch(length)},
                    reads=[(SCRATCH, SIZE)], A=0x5A,
                    B=length >> 8, C=length & 0xFF, D=DST >> 8, E=DST & 0xFF, HL=SRC)
    mem = out[SCRATCH]
    dst = DST - SRC
    assert mem[dst:dst + length] == pattern(length)
    assert mem[dst + length:dst + length + 8] == bytes([GUARD]) * 8
    assert mem[0:length] == pattern(length)  # source untouched
    assert (out["B"], out["C"]) == (0, 0)
    assert out["zero"]
    assert out["HL"] == SRC + length
    assert (out["D"] << 8 | out["E"]) == DST + length
    assert out["A"] == (pattern(length)[-1] if length else 0x5A)


@pytest.mark.parametrize("length", [0, 1, 7, 8, 9, 256, 257, 1000])
def test_byte_fill(game, length):
    out = game.call("ByteFill", wram_bank=BANK, raw_writes={SCRATCH: bytes([GUARD]) * SIZE},
                    reads=[(SCRATCH, SIZE)], A=0x3C,
                    B=length >> 8, C=length & 0xFF, HL=DST)
    mem = out[SCRATCH]
    dst = DST - SRC
    assert mem[dst:dst + length] == bytes([0x3C]) * length
    assert mem[dst + length] == GUARD
    assert mem[dst - 1] == GUARD
    assert out["HL"] == DST + length
    assert out["A"] == 0x3C
