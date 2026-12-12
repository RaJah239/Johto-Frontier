"""Scoped Core commits must preserve uncommitted PC/mail and their witness."""
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import V2_STAGE, make_test_mon, read_sram, read_wram5, write_sram
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s2e_r_verify import full_cold_reboot
from test_s3_game_owner import ROM, call


def setup(g, extra=0):
    clear_all_sram(g)
    call(g, "StorageV2_InitBoxes")
    call(g, "StorageV2_CommitD3")
    call(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(1))
    call(g, "StorageV2_CommitD3")
    if extra:
        call(g, "StorageV2_CommitD3")
    call(g, "StorageV2_MirrorCoreAtomic")
    selector = read_wram5(g, 0xD55D, 1)[0]
    name = "sV2CoreImageB" if selector & 0x80 else "sV2CoreImageA"
    return name, read_sram(g, *g.symbol(name), 5381)


@pytest.mark.parametrize("extra", [0, 1])
@pytest.mark.parametrize("bump", [0, 1])
def test_s3_scoped_palette_inherits_pc_and_preserves_working_intent(extra, bump):
    with Game(ROM) as g:
        old_name, old = setup(g, extra)
        assert not call(g, "StorageV2_WriteBoxSlot", bc=0x0102, hl=V2_STAGE, data=make_test_mon(512))[0]
        pointer = call(g, "StorageV2_GetWorkingPointer", bc=1)[4]
        bank, directory = g.symbol("sV2StorageDirectory")
        write_sram(g, bank, directory + 17 * 33 + 23, b"NEWBOX@@@")
        bank, mail = g.symbol("sV2StorageMail")
        write_sram(g, bank, mail, b"\x77")
        work = read_sram(g, *g.symbol("sV2StorageDirectory"), 1363)
        witness = read_wram5(g, g.symbol("wStorageSessionGen")[1], 8)
        assert any(witness)
        g.write("wMonPalOverrideCount", b"\0")
        _, capture = g.symbol("StorageV2_TestPaletteCapture")
        assert not call(g, "StorageV2_CommitD3ScopedCaptured", a=bump, hl=capture, wram_bank=3)[0]
        assert read_sram(g, *g.symbol(old_name), 5381) == old
        new_name = "sV2CoreImageA" if old_name.endswith("B") else "sV2CoreImageB"
        bank, base = g.symbol(new_name)
        raw = read_sram(g, bank, base, 5381)
        expected = bytearray(old[32:])
        pal = g.symbol(new_name + "Palettes")[1] - base - 32
        expected[pal:pal + 354] = b"\0\x63" + bytes(352)
        assert raw[32:] == expected
        assert raw[20:28] == old[20:28]
        assert int.from_bytes(raw[12:16], "little") == (int.from_bytes(old[12:16], "little") + bump) & 0xFFFFFFFF
        assert int.from_bytes(raw[16:20], "little") == zlib.crc32(expected)
        assert read_sram(g, *g.symbol("sV2StorageDirectory"), 1363) == work
        assert read_wram5(g, g.symbol("wStorageSessionGen")[1], 8) == witness
        assert call(g, "StorageV2_GetWorkingPointer", bc=1)[4] == pointer
        # The next full save still verifies and publishes the original W intent.
        assert not call(g, "StorageV2_CommitD3")[0]
        assert read_wram5(g, g.symbol("wStorageSessionGen")[1], 8) == bytes(8)
        assert not full_cold_reboot(g)[0]
        assert call(g, "StorageV2_GetWorkingPointer", bc=1)[4] == pointer
        assert read_sram(g, *g.symbol("sV2StorageMail"), 1) == b"\x77"


def test_s3_failed_scoped_capture_keeps_witness_and_committed_source():
    with Game(ROM) as g:
        name, original = setup(g)
        call(g, "StorageV2_WriteBoxSlot", bc=0x0102, hl=V2_STAGE, data=make_test_mon(512))
        witness = read_wram5(g, g.symbol("wStorageSessionGen")[1], 8)
        work = read_sram(g, *g.symbol("sV2StorageDirectory"), 1363)
        g.write("wMonPalOverrideCount", b"\x21")
        _, capture = g.symbol("StorageV2_TestPaletteCapture")
        assert call(g, "StorageV2_CommitD3ScopedCaptured", hl=capture)[0]
        assert read_sram(g, *g.symbol(name), 5381) == original
        assert read_wram5(g, g.symbol("wStorageSessionGen")[1], 8) == witness
        assert read_sram(g, *g.symbol("sV2StorageDirectory"), 1363) == work
        assert not call(g, "StorageV2_CommitD3")[0]


def test_s3_scoped_save_still_checks_full_source_even_with_identical_pc_roots():
    with Game(ROM) as g:
        name, _ = setup(g)
        bank, base = g.symbol(name)
        write_sram(g, bank, base + 32, b"\xA5")
        before = snapshot_all_sram(g)
        c, a, *_ = call(g, "StorageV2_CommitD3ScopedCaptured", hl=0)
        assert c and a == 8
        assert snapshot_all_sram(g) == before
        assert not full_cold_reboot(g)[0]


def test_s3_scoped_save_cannot_create_a_game_from_partial_owner_data():
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        before = snapshot_all_sram(g)
        c, a, *_ = call(g, "StorageV2_CommitD3ScopedCaptured", hl=0)
        assert c and a == 2
        assert snapshot_all_sram(g) == before
