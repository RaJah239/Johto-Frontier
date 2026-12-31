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


RST_VECTORS = {"Bankswitch": 0x08, "BetterFarCall": 0x10, "AddNTimes": 0x18,
               "CopyBytes": 0x20, "ByteFill": 0x28, "PlaceString": 0x30}
# small routines in the vectors' spare bytes: (address, size); the first two
# fall through into the next vector
VECTOR_FILLERS = {"SwitchToMapScriptsBank": (0x05, 3), "_de_": (0x0E, 2),
                  "FarCopyColorWRAM": (0x1B, 2), "FarCopyWRAM": (0x1D, 3), "SwapHLDE": (0x23, 5)}


def test_vector_fillers(game):
    for name, (address, _) in VECTOR_FILLERS.items():
        assert game.symbol(name) == (0, address), name
    assert sum(VECTOR_FILLERS["SwitchToMapScriptsBank"]) == RST_VECTORS["Bankswitch"]
    assert sum(VECTOR_FILLERS["FarCopyWRAM"]) == RST_VECTORS["CopyBytes"]


def test_switch_to_map_scripts_bank(game):
    bank = game.read("wMapScriptsBank")[0] ^ 0x15 or 1
    out = game.call("SwitchToMapScriptsBank", raw_writes={"wMapScriptsBank": bytes([bank])},
                    reads=[("hROMBank", 1)])
    assert out["A"] == bank
    assert out["hROMBank"][0] == bank


def test_swap_hl_de(game):
    out = game.call("SwapHLDE", A=0x5A, B=0x12, C=0x34, D=0xAB, E=0xCD, HL=0x6789)
    assert (out["HL"], out["D"], out["E"]) == (0xABCD, 0x67, 0x89)
    assert (out["A"], out["B"], out["C"]) == (0x5A, 0x12, 0x34)


def test_de_jumps_to_de(game):
    target = game.symbol("DoNothing")[1]
    out = game.call("_de_", A=0x5A, D=target >> 8, E=target & 0xFF, HL=0x1234)
    assert (out["A"], out["HL"]) == (0x5A, 0x1234)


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


FAR = "BaseData"  # far ROM data, read back from the ROM


def far_source(game):
    bank, address = game.symbol(FAR)
    assert bank > 1
    return bank, address, bytes(game.gb.memory[bank, address:address + 0x40])


def hrom(game):
    return game.symbol("hROMBank")[1]


def test_get_far_byte_and_word(game):
    bank, address, data = far_source(game)
    out = game.call("GetFarByte", A=bank, HL=address + 5, B=0x12, C=0x34, D=0x56, E=0x78)
    assert out["A"] == data[5]
    assert (out["B"], out["C"], out["D"], out["E"], out["HL"]) == (0x12, 0x34, 0x56, 0x78, address + 5)
    out = game.call("GetFarWord", A=bank, HL=address + 6, B=0x12, C=0x34, D=0x56, E=0x78)
    assert out["HL"] == data[6] | data[7] << 8
    assert (out["B"], out["C"], out["D"], out["E"]) == (0x12, 0x34, 0x56, 0x78)


def test_far_copy_bytes(game):
    """FarCopyBytes runs in the source bank through StackCallInBankA and comes back."""
    bank, address, data = far_source(game)
    out = game.call("FarCopyBytes", wram_bank=BANK, raw_writes={SCRATCH: bytes([GUARD]) * 0x40},
                    reads=[(SCRATCH, 0x40)], A=bank, B=0, C=0x21, D=SRC >> 8, E=SRC & 0xFF, HL=address)
    assert out[SCRATCH][:0x21] == data[:0x21]
    assert out[SCRATCH][0x21] == GUARD
    assert out["HL"] == address + 0x21 and (out["D"] << 8 | out["E"]) == SRC + 0x21


def test_far_copy_bytes_double(game):
    bank, address, data = far_source(game)
    out = game.call("FarCopyBytesDouble", wram_bank=BANK, raw_writes={SCRATCH: bytes([GUARD]) * 0x40},
                    reads=[(SCRATCH, 0x40)], A=bank, B=0, C=9, D=SRC >> 8, E=SRC & 0xFF, HL=address)
    assert out[SCRATCH][:18] == bytes(b for b in data[:9] for _ in (0, 1))
    assert out[SCRATCH][18] == GUARD


def test_call_a_de(game):
    """Call_a_de runs a:de with a = bank, passes bc, hl and the callee's af back."""
    bank, address, data = far_source(game)
    # ld a, [hl] / ld b, a / scf / ret  (in WRAM: reads the far bank's byte at hl)
    code = bytes([0x7E, 0x47, 0x37, 0xC9])
    out = game.call("Call_a_de", wram_bank=BANK, raw_writes={SCRATCH: code},
                    A=bank, D=SRC >> 8, E=SRC & 0xFF, HL=address + 3, C=0x99)
    assert out["B"] == data[3]  # the callee ran with the far bank mapped
    assert out["A"] == data[3] and out["carry"]
    assert out["C"] == 0x99 and out["HL"] == address + 3


def test_far_wram(game):
    """GetFarWRAMByte and FarCopyWRAM read another WRAM bank and restore rSVBK."""
    src = bytes(range(0x40, 0x60))
    out = game.call("GetFarWRAMByte", wram_bank=1, raw_writes={SCRATCH: src}, A=BANK, HL=SRC + 4,
                    B=0x12, C=0x34)
    assert out["A"] == src[4] and (out["B"], out["C"], out["HL"]) == (0x12, 0x34, SRC + 4)
    out = game.call("FarCopyWRAM", wram_bank=1, raw_writes={SCRATCH: src + bytes([GUARD]) * 0x20},
                    reads=[(SCRATCH, 0x40)], A=BANK, B=0, C=0x10, D=(SRC + 0x20) >> 8,
                    E=(SRC + 0x20) & 0xFF, HL=SRC)
    assert out[SCRATCH][0x20:0x30] == src[:0x10]
    assert out[SCRATCH][0x30] == GUARD


def test_bank_restored(game):
    """The caller's ROM and WRAM banks are back after each far helper."""
    bank, address, _ = far_source(game)
    # ld a, BANK / ld hl, address / call GetFarByte / ldh a, [hROMBank] / ld b, a / ldh a, [rSVBK] / ld c, a / ret
    get_far_byte = game.symbol("GetFarByte")[1]
    hrom_lo = hrom(game) & 0xFF
    code = bytes([0x3E, bank, 0x21, address & 0xFF, address >> 8, 0xCD, get_far_byte & 0xFF, get_far_byte >> 8,
                  0xF0, hrom_lo, 0x47, 0xF0, 0x70, 0x4F, 0xC9])
    out = game.call(SCRATCH, wram_bank=BANK, rom_bank=3, raw_writes={SCRATCH: code})
    assert out["B"] == 3 and out["C"] & 7 == BANK  # rSVBK reads its unused bits as 1


LZ = bytes([0x03, 1, 2, 3, 4, 0x21, 0xAA, 0xFF])  # LZP: 4 literal bytes, then $aa 3 times


def decompress(game, mode, hook=0):
    """Run Decompress in VBlank mode `mode` (hook: hVBlankHookFunction's first byte);
    return (hVBlank inside _Decompress, hVBlank after, output, registers)."""
    seen = []
    do_nothing = game.symbol("DoNothing")[1]
    hook_function = bytes([hook, do_nothing & 0xFF, do_nothing >> 8]) if hook else bytes(3)
    hvblank = game.symbol("hVBlank")[1]
    game.gb.hook_register(*game.symbol("_Decompress"), lambda _: seen.append(game.gb.memory[hvblank]), None)
    try:
        out = game.call("Decompress", wram_bank=BANK,
                        raw_writes={SCRATCH: LZ + bytes([GUARD]) * 0x20, "hVBlank": bytes([mode]),
                                    "hVBlankHookFunction": hook_function},
                        reads=[(SCRATCH, 0x40), ("hVBlank", 1)], HL=SRC, D=(SRC + 0x20) >> 8, E=(SRC + 0x20) & 0xFF)
    finally:
        game.gb.hook_deregister(*game.symbol("_Decompress"))
    return seen, out["hVBlank"][0], out[SCRATCH][0x20:0x28], out


@pytest.mark.parametrize("mode, hook, inside", [(0, 0, 2), (1, 0, 1), (5, 0, 5), (0, 0xC3, 0)],
                         ids=["normal", "mode 1", "mode 5", "vblank hook"])
def test_decompress_vblank_mode(game, mode, hook, inside):
    """Normal VBlank drops to sound only (2) while decompressing and comes back;
    other modes and screens with a VBlank hook keep theirs."""
    seen, after, data, _ = decompress(game, mode, hook)
    assert seen == [inside]
    assert after == mode
    assert data == bytes([1, 2, 3, 4, 0xAA, 0xAA, 0xAA, GUARD])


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
