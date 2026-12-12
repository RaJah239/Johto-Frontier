"""D2 intended snapshot overlays and captured commits; no facility UI claim."""
import random
import zlib

import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import (V2_STAGE, V2_CANDIDATE_ENTRY, invoke_v2, read_sram,
                              read_wram5, write_sram, write_wram5)
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s2e_r_verify import full_cold_reboot


def prepare(g):
    clear_all_sram(g)
    invoke_v2(g, "StorageV2_InitBoxes")
    invoke_v2(g, "StorageV2_CommitD3")
    invoke_v2(g, "StorageV2_CommitD2")
    return read_sram(g, *g.symbol("sV2TFImageA"), 916)


@pytest.mark.parametrize("fresh", [False, True])
def test_s3_captured_tf_commit_matches_intended_snapshots_and_envelope(fresh):
    with Game(V2_ROM) as g:
        if fresh:
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_CommitD3")
        else:
            source = prepare(g)
        intended = random.Random(0x53_D200).randbytes(856)
        g.gb.memory[0xFF70] = 1
        g.gb.memory[0xD000:0xD000 + 856] = intended
        g.gb.memory[0xFF70] = 5
        _, callback = g.symbol("StorageV2_TestTFCapture")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2Captured", hl=callback)
        assert not c, a
        bank, base = g.symbol("sV2TFImageA" if fresh else "sV2TFImageB")
        raw = read_sram(g, bank, base, 916)
        assert raw[20:876] == intended
        assert int.from_bytes(raw[14:18], "little") == zlib.crc32(raw[:14] + raw[20:])
        if not fresh:
            assert read_sram(g, *g.symbol("sV2TFImageA"), 916) == source
        assert not full_cold_reboot(g)[0]


def unsealed(g):
    source = prepare(g)
    bank, base = g.symbol("sV2TFImageB")
    write_sram(g, bank, base, source)
    write_sram(g, bank, base + 19, b"\0")
    write_wram5(g, V2_CANDIDATE_ENTRY, b"\1")
    expected = zlib.crc32(source[:14] + source[20:]) ^ 0xFFFFFFFF
    write_wram5(g, g.symbol("wStorageDraftCRC")[1], expected.to_bytes(4, "little"))
    return bank, base


@pytest.mark.parametrize("offset,length", [(0, 1), (19, 1), (20, 0), (20, 33),
                                          (875, 2), (876, 1), (915, 1), (0xFFFF, 2)])
def test_s3_tf_overlay_refuses_header_controls_tower_and_out_of_range(offset, length):
    with Game(V2_ROM) as g:
        unsealed(g)
        before = snapshot_all_sram(g)
        c, a, *_ = invoke_v2(g, "StorageV2_TFOverlayChunk", de=offset, bc=length)
        assert c and a == 5
        assert snapshot_all_sram(g) == before


@pytest.mark.parametrize("target,marker", [(0, 0), (0, 0xA5), (1, 0xA5), (2, 0)])
def test_s3_tf_overlay_cannot_write_active_published_or_invalid_target(target, marker):
    with Game(V2_ROM) as g:
        unsealed(g)
        bank, base = g.symbol("sV2TFImageA" if target == 0 else "sV2TFImageB")
        write_sram(g, bank, base + 19, bytes([marker]))
        write_wram5(g, V2_CANDIDATE_ENTRY, bytes([target]))
        before = snapshot_all_sram(g)
        assert invoke_v2(g, "StorageV2_TFOverlayBegin")[0]
        assert invoke_v2(g, "StorageV2_TFOverlayChunk", de=20, bc=1)[0]
        assert snapshot_all_sram(g) == before


def test_s3_tf_callback_failure_preserves_committed_domain_and_allows_retry():
    with Game(V2_ROM) as g:
        source = prepare(g)
        _, callback = g.symbol("StorageV2_TestCoreCaptureFail")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD2Captured", hl=callback)
        assert c and a == 4
        assert read_sram(g, *g.symbol("sV2TFImageA"), 916) == source
        bank, base = g.symbol("sV2TFImageB")
        assert read_sram(g, bank, base + 19, 1) == b"\0"
        assert not invoke_v2(g, "StorageV2_CommitD2")[0]
        assert not full_cold_reboot(g)[0]
