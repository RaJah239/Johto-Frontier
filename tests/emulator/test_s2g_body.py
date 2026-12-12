"""Intended-output CRC and inherited-span verification for S2g."""
import random
import struct
import zlib
import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import V2_STAGE, invoke_v2, make_test_mon, read_sram, read_wram5, write_sram
from test_s2e_domains_2pc import clear_all_sram
from test_s2e_r_verify import full_cold_reboot


def test_s2g_intended_body_crc_matches_written_image():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(512))
        observed = []
        bank, pc = g.symbol("StorageV2_SealStreamedD3Expected")
        def check(_):
            slot = g.gb.register_file.A
            rb, base = g.symbol("sV2CoreImageB" if slot else "sV2CoreImageA")
            body = bytes(g.gb.memory[rb, base + 32:base + 5381])
            raw = struct.unpack("<I", read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4))[0]
            observed.append((raw ^ 0xFFFFFFFF, zlib.crc32(body)))
        g.gb.hook_register(bank, pc, check, None)
        try:
            result = invoke_v2(g, "StorageV2_CommitD3")
        finally:
            g.gb.hook_deregister(bank, pc)
        assert observed and observed[0][0] == observed[0][1], observed
        assert not result[0], result


def test_s2g_all_inherited_fields_and_random_mail_are_preserved():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        rb, source = g.symbol("sV2CoreImageA")
        directory = g.symbol("sV2CoreImageADirectory")[1] - source
        parity = g.symbol("sV2CoreImageAParity")[1] - source
        suffix = directory + 594 + 769
        rng = random.Random(0x52_67_B0)
        before_directory = rng.randbytes(directory - 32)
        after_mail = rng.randbytes(parity - suffix)
        mail = rng.randbytes(769)
        write_sram(g, rb, source + 32, before_directory)
        write_sram(g, rb, source + suffix, after_mail)
        assert not invoke_v2(g, "StorageV2_SealAndPublishD3", a=0)[0]
        mb, ma = g.symbol("sV2StorageMail")
        write_sram(g, mb, ma, mail)
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        rb, target = g.symbol("sV2CoreImageB")
        assert read_sram(g, rb, target + 32, len(before_directory)) == before_directory
        assert read_sram(g, rb, target + suffix, len(after_mail)) == after_mail
        assert read_sram(g, rb, target + directory + 594, 769) == mail
        body = read_sram(g, rb, target + 32, 5349)
        assert read_sram(g, rb, target + 16, 4) == struct.pack("<I", zlib.crc32(body))
        assert not full_cold_reboot(g)[0]


@pytest.mark.parametrize("field", ["prefix", "directory", "mail", "suffix", "parity"])
def test_s2g_late_destination_corruption_is_detected_before_publication(field):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(512))
        invoke_v2(g, "StorageV2_CommitD3")
        source_bank, source = g.symbol("sV2CoreImageA")
        source_bytes = read_sram(g, source_bank, source, 5381)
        target_bank, target = g.symbol("sV2CoreImageB")
        directory = g.symbol("sV2CoreImageBDirectory")[1]
        addresses = {"prefix": target + 32, "directory": directory + 23,
                     "mail": directory + 594, "suffix": directory + 594 + 769,
                     "parity": g.symbol("sV2CoreImageBParity")[1] + 89}
        bank, pc = g.symbol("StorageV2_SealStreamedD3Expected")
        hits = []
        def corrupt(_):
            address = addresses[field]
            old = read_sram(g, target_bank, address, 1)[0]
            write_sram(g, target_bank, address, bytes([old ^ 1]))
            hits.append(address)
        g.gb.hook_register(bank, pc, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD3")
        finally:
            g.gb.hook_deregister(bank, pc)
        assert hits and c and a == 4
        assert read_sram(g, target_bank, target + 31, 1) == b"\x00"
        assert read_sram(g, source_bank, source, 5381) == source_bytes
        assert not full_cold_reboot(g)[0]


def test_s2g_d2_inherited_team_offers_rng_and_working_fields():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        invoke_v2(g, "StorageV2_CommitD2")
        rb, source = g.symbol("sV2TFImageA")
        rng = random.Random(0x52_67_D2)
        body = rng.randbytes(896)
        write_sram(g, rb, source + 20, body)
        header = read_sram(g, rb, source, 14)
        write_sram(g, rb, source + 14, struct.pack("<I", zlib.crc32(header + body)))
        controls, tower = rng.randbytes(12), rng.randbytes(20)
        for name, raw in (("sV2StorageFactoryControls", controls), ("sV2StorageTower", tower)):
            bank, address = g.symbol(name)
            write_sram(g, bank, address, raw)
        assert not invoke_v2(g, "StorageV2_CommitD2")[0]
        rb, target = g.symbol("sV2TFImageB")
        expected = body[:856] + controls + tower + body[888:]
        assert read_sram(g, rb, target + 20, 896) == expected
        header = read_sram(g, rb, target, 14)
        assert read_sram(g, rb, target + 14, 4) == struct.pack("<I", zlib.crc32(header + expected))


@pytest.mark.parametrize("offset", [6, 20, 448, 876, 888, 908])
def test_s2g_d2_final_readback_rejects_late_corruption(offset):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        invoke_v2(g, "StorageV2_CommitD2")
        source_bank, source = g.symbol("sV2TFImageA")
        before = read_sram(g, source_bank, source, 916)
        target_bank, target = g.symbol("sV2TFImageB")
        bank, pc = g.symbol("StorageV2_ComputeD2CRC32")
        visits = []
        def corrupt(_):
            visits.append(g.gb.register_file.HL)
            if len(visits) == 2:
                old = read_sram(g, target_bank, target + offset, 1)[0]
                write_sram(g, target_bank, target + offset, bytes([old ^ 1]))
        g.gb.hook_register(bank, pc, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD2")
        finally:
            g.gb.hook_deregister(bank, pc)
        assert len(visits) == 2 and c and a == 4
        assert read_sram(g, source_bank, source, 916) == before
        assert read_sram(g, target_bank, target + 19, 1) == b"\x00"


@pytest.mark.parametrize("positions", [(0,), (31,), (32,), (33,), (768,), (0, 768), (127, 128, 511, 512)])
def test_s2g_sparse_working_deltas_and_zero_gaps_match_full_crc(positions):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        bank, mail = g.symbol("sV2StorageMail")
        for offset in positions:
            write_sram(g, bank, mail + offset, b"\xA5")
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        bank, target = g.symbol("sV2CoreImageB")
        body = read_sram(g, bank, target + 32, 5349)
        assert read_sram(g, bank, target + 16, 4) == struct.pack("<I", zlib.crc32(body))


def test_s2g_working_body_write_failure_refuses_publication():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        source_bank, source = g.symbol("sV2CoreImageA")
        before = read_sram(g, source_bank, source, 5381)
        bank, pc = g.symbol("StorageV2_WriteWorkingBodyDelta.wr")
        assert bytes(g.gb.memory[bank, pc:pc + 3]) == b"\x7e\x12\x1a"
        hits = []
        def corrupt(_):
            r = g.gb.register_file
            address = (r.D << 8) | r.E
            g.gb.memory[address] ^= 1
            hits.append(address)
        g.gb.hook_register(bank, pc + 2, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD3")
        finally:
            g.gb.hook_deregister(bank, pc + 2)
        assert len(hits) == 1 and c and a == 4
        bank, target = g.symbol("sV2CoreImageB")
        assert read_sram(g, bank, target + 31, 1) == b"\x00"
        assert read_sram(g, source_bank, source, 5381) == before
        assert not full_cold_reboot(g)[0]
