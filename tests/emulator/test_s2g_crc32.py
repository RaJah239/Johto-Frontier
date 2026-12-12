"""Bit-exact V2 CRC32 updates against independent zlib known answers."""
import random
import struct
import zlib

import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import invoke_v2, read_wram5, write_sram, write_wram5


@pytest.mark.parametrize("length", [0, 1, 2, 3, 7, 15, 16, 17, 31, 32, 33, 63, 64, 65,
                                    255, 256, 257, 511, 512, 513, 896, 916, 1363, 2934, 5349, 5381, 8190, 8192])
def test_s2g_crc32_lengths_and_streaming(length):
    data = random.Random(0x52_670000 + length).randbytes(length)
    with Game(V2_ROM) as g:
        if data:
            write_sram(g, 2, 0xA000, data)
        invoke_v2(g, "StorageCRC32", hl=0xA000, bc=length, sram_bank=2)
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))
        # Arbitrary initial raw state, including continuation and zero length.
        seed = (0x52_670000 + length) & 0xFFFFFFFF
        write_wram5(g, 0xD542, struct.pack("<I", seed))
        _, _, hl, bc, *_ = invoke_v2(g, "StorageCRC32Update", hl=0xA000, bc=length, sram_bank=2)
        assert hl == 0xA000 + length and bc == 0
        expected_raw = zlib.crc32(data, seed ^ 0xFFFFFFFF) ^ 0xFFFFFFFF
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", expected_raw)
        # Two updates must match one complete update, including empty pieces.
        write_wram5(g, 0xD542, bytes([0xFF] * 4))
        split = length // 3
        invoke_v2(g, "StorageCRC32Update", hl=0xA000, bc=split, sram_bank=2)
        invoke_v2(g, "StorageCRC32Update", hl=0xA000 + split, bc=length - split, sram_bank=2)
        invoke_v2(g, "StorageCRC32Finish")
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))


def test_s2g_crc32_known_answer_boundaries_and_maximum_rom_window():
    with Game(V2_ROM) as g:
        for start, data in ((0xA0FF, b"123456789"), (0xBFF7, b"123456789"), (0xBFFF, b"\x00")):
            write_sram(g, 3, start, data)
            invoke_v2(g, "StorageCRC32", hl=start, bc=len(data), sram_bank=3)
            assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))
        assert zlib.crc32(b"123456789") == 0xCBF43926
        # Complete 16 KiB ROMX window, including the last banked address.
        bank, _ = g.symbol("StorageCRC32")
        data = bytes(g.gb.memory[bank, 0x4000:0x7FFF]) + bytes([g.gb.memory[bank, 0x7FFF]])
        invoke_v2(g, "StorageCRC32", hl=0x4000, bc=0x4000)
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))


def test_s2g_crc32_long_update_with_active_vblank():
    data = random.Random(0x52_671E).randbytes(8192)
    with Game(V2_ROM) as g:
        write_sram(g, 2, 0xA000, data)
        # Exercise an update spanning multiple active VBlank interrupts.
        before = int.from_bytes(g.read("wFrameCounter", 2), "little")
        invoke_v2(g, "StorageCRC32", hl=0xA000, bc=len(data), sram_bank=2, ie=1, double_speed=True)
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))
        assert (int.from_bytes(g.read("wFrameCounter", 2), "little") - before) & 0xFFFF >= 2


def test_s2g_crc32_complete_stable_rom_vram_sram_window():
    with Game(V2_ROM) as g:
        g.gb.memory[0xFF40] = 0  # stable/readable VRAM; no stack/CRC-state overlap
        vram = random.Random(0x5267_8000).randbytes(8192)
        sram = random.Random(0x5267_A000).randbytes(8192)
        g.gb.memory[0x8000:0xA000] = vram
        write_sram(g, 2, 0xA000, sram)
        bank, _ = g.symbol("StorageCRC32")
        rom = bytes(g.gb.memory[bank, 0x4000:0x7FFF]) + bytes([g.gb.memory[bank, 0x7FFF]])
        invoke_v2(g, "StorageCRC32", hl=0x4000, bc=0x8000, sram_bank=2)
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(rom + vram + sram))


def test_s2g_crc32_full_logical_pool_stream_across_sram_banks():
    data = random.Random(0x5267_8910).randbytes(8910)
    with Game(V2_ROM) as g:
        invoke_v2(g, "StorageCRC32Init")
        position = 0
        for bank, address, length in ((2, 0xA000, 8190), (0, 0xBEED, 270), (1, 0xBE2E, 450)):
            write_sram(g, bank, address, data[position:position + length])
            invoke_v2(g, "StorageCRC32Update", hl=address, bc=length, sram_bank=bank)
            position += length
        invoke_v2(g, "StorageCRC32Finish")
        assert read_wram5(g, 0xD542, 4) == struct.pack("<I", zlib.crc32(data))
