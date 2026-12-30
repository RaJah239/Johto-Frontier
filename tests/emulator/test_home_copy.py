"""Home copy and fill routines (home/copy.asm) and the rst vectors (home/header.asm), called directly.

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


RST_VECTORS = {"PlaceString": 0x08, "Bankswitch": 0x10, "BetterFarCall": 0x18,
               "CopyBytes": 0x20, "ByteFill": 0x28, "AddNTimes": 0x30}


def test_rst_vectors(game):
    """The hot routines sit on rst vectors (1-byte calls), each jumping to its body."""
    for name, address in RST_VECTORS.items():
        assert game.symbol(name) == (0, address), name
    rom = game.gb.memory
    for name in ("PlaceString", "CopyBytes", "ByteFill", "AddNTimes"):
        body = game.symbol("_" + name)
        vector = RST_VECTORS[name]
        assert rom[0, vector] == 0xC3, name  # jp _X
        assert rom[0, vector + 1] | rom[0, vector + 2] << 8 == body[1], name


@pytest.mark.parametrize("a, bc", [(0, 7), (1, 7), (3, 0x30), (15, 0x123), (16, 0x10), (40, 0x0B), (200, 0x101)])
def test_add_n_times(game, a, bc):
    out = game.call("AddNTimes", A=a, B=bc >> 8, C=bc & 0xFF, D=0x12, E=0x34, HL=0x1000)
    assert out["HL"] == (0x1000 + a * bc) & 0xFFFF
    assert (out["B"] << 8 | out["C"]) == bc
    assert (out["D"], out["E"]) == (0x12, 0x34)


@pytest.mark.parametrize("index", [0, 1, 2])
def test_jump_table(game, index):
    """JumpTable (no longer on an rst vector) jumps to the a-th pointer at hl."""
    code = bytearray([GUARD]) * 0x40
    for i in range(3):
        code[0x10 + 4 * i:0x14 + 4 * i] = bytes([0x06, 0x70 + i, 0xC9, 0])  # ld b, $7i / ret
        target = SRC + 0x10 + 4 * i
        code[2 * i:2 * i + 2] = bytes([target & 0xFF, target >> 8])
    out = game.call("JumpTable", wram_bank=BANK, raw_writes={SCRATCH: bytes(code)},
                    A=index, HL=SRC, D=0x12, E=0x34, C=0x56)
    assert out["B"] == 0x70 + index
    assert (out["C"], out["D"], out["E"]) == (0x56, 0x12, 0x34)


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
