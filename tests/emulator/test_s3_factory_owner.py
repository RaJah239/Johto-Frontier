"""Real Factory snapshot serializer on V2; fixture catalog and static moves."""
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import (V2_STAGE, make_test_mon, read_sram,
                              read_wram5, write_wram5)
from test_s2e_domains_2pc import clear_all_sram
from test_s3_game_owner import ROM, call
from test_storage_images import install_storage_catalog, live_factory_party, set_species_bindings


def setup(g, kind=0, mode=0, source=0, extra_commit=0):
    clear_all_sram(g)
    call(g, "StorageV2_InitBoxes")
    call(g, "StorageV2_CommitD3")
    call(g, "StorageV2_CommitD2")
    if extra_commit:
        call(g, "StorageV2_CommitD2")
    install_storage_catalog(g)
    words = [1, 257, 254, 255, 256, 512] if mode else list(range(1, 7))
    set_species_bindings(g, words)
    live = live_factory_party(list(range(1, 7)))
    g.write("wOTPartyCount" if source else "wPartyCount", live)
    write_wram5(g, 0xD603, bytes([kind, mode, source]))
    return bytes(live), words


def expected_snapshot(live, words):
    expected = bytearray(live)
    for member, word in enumerate(words):
        expected[1 + member] = word >> 8
        expected[8 + member * 48] = word & 255
        expected[8 + member * 48 + 18:8 + member * 48 + 20] = bytes(2)
    return expected


@pytest.mark.parametrize("kind", [0, 1])
@pytest.mark.parametrize("mode", [0, 1])
@pytest.mark.parametrize("source", [0, 1])
@pytest.mark.parametrize("extra_commit", [0, 1])
def test_s3_tf_snapshot_has_intended_words_and_inherits_other_snapshot(kind, mode, source, extra_commit):
    with Game(ROM) as g:
        live, words = setup(g, kind, mode, source, extra_commit)
        old_name = "sV2TFImageB" if extra_commit else "sV2TFImageA"
        old = read_sram(g, *g.symbol(old_name), 916)
        _, capture = g.symbol("StorageV2_TestFactoryCapture")
        c, a, *_ = call(g, "StorageV2_CommitD2Captured", hl=capture)
        assert not c, a
        name = "sV2TFImageA" if extra_commit else "sV2TFImageB"
        raw = read_sram(g, *g.symbol(name), 916)
        expected = bytearray(old[20:])
        start = kind * 428
        expected[start:start + 428] = expected_snapshot(live, words)
        assert raw[20:] == expected
        assert int.from_bytes(raw[14:18], "little") == zlib.crc32(raw[:14] + raw[20:])
        assert read_sram(g, *g.symbol(old_name), 916) == old
        assert g.read("wOTPartyCount" if source else "wPartyCount", 428) == live


@pytest.mark.parametrize("damage", ["count", "duplicate", "name"])
def test_s3_tf_invalid_live_snapshot_preserves_source_and_refuses_publication(damage):
    with Game(ROM) as g:
        setup(g)
        if damage == "count":
            g.write("wPartyCount", b"\5")
        elif damage == "duplicate":
            g.write("wPartySpecies", b"\2")
            g.write("wPartyMon1Species", b"\2")
        else:
            g.write("wPartyMon1Nickname", bytes([0x80]) * 11)
        source = read_sram(g, *g.symbol("sV2TFImageA"), 916)
        _, capture = g.symbol("StorageV2_TestFactoryCapture")
        assert call(g, "StorageV2_CommitD2Captured", hl=capture)[0]
        assert read_sram(g, *g.symbol("sV2TFImageA"), 916) == source
        bank, base = g.symbol("sV2TFImageB")
        assert read_sram(g, bank, base + 19, 1) == b"\0"


def test_s3_tf_capture_preserves_unsaved_pc_witness_and_working_directory():
    with Game(ROM) as g:
        setup(g)
        assert not call(g, "StorageV2_WriteBoxSlot", bc=0x1214, hl=V2_STAGE, data=make_test_mon(512))[0]
        pointer = call(g, "StorageV2_GetWorkingPointer", bc=359)[4]
        witness = read_wram5(g, g.symbol("wStorageSessionGen")[1], 8)
        core = read_sram(g, *g.symbol("sV2CoreImageA"), 5381)
        _, capture = g.symbol("StorageV2_TestFactoryCapture")
        assert not call(g, "StorageV2_CommitD2Captured", hl=capture)[0]
        assert read_wram5(g, g.symbol("wStorageSessionGen")[1], 8) == witness
        assert call(g, "StorageV2_GetWorkingPointer", bc=359)[4] == pointer
        assert read_sram(g, *g.symbol("sV2CoreImageA"), 5381) == core
        assert not call(g, "StorageV2_CommitD3")[0]


def test_s3_tf_snapshot_late_corruption_cannot_be_resealed():
    with Game(ROM) as g:
        setup(g)
        source = read_sram(g, *g.symbol("sV2TFImageA"), 916)
        bank, pc = g.symbol("StorageV2_ComputeD2CRC32")
        target_bank, target = g.symbol("sV2TFImageB")
        hits = []
        def corrupt(_):
            hits.append(True)
            if len(hits) == 2:
                g.gb.memory[target_bank, target + 28] ^= 1
        g.gb.hook_register(bank, pc, corrupt, None)
        _, capture = g.symbol("StorageV2_TestFactoryCapture")
        try:
            c, a, *_ = call(g, "StorageV2_CommitD2Captured", hl=capture)
        finally:
            g.gb.hook_deregister(bank, pc)
        assert len(hits) == 2 and c and a == 4
        assert read_sram(g, target_bank, target + 19, 1) == b"\0"
        assert read_sram(g, *g.symbol("sV2TFImageA"), 916) == source
