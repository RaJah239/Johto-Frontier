"""Assembly tests of S3 serializer/draft boundary; not full-game acceptance."""
import random
import struct
import zlib

import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import (V2_STAGE, V2_CANDIDATE_ENTRY, invoke_v2,
                              read_sram, write_sram, write_wram5, read_wram5)
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s2e_r_verify import full_cold_reboot


def prepare(g):
    clear_all_sram(g)
    assert not invoke_v2(g, "StorageV2_InitBoxes")[0]
    assert not invoke_v2(g, "StorageV2_CommitD3")[0]
    assert not invoke_v2(g, "StorageV2_MirrorCoreAtomic")[0]
    bank, base = g.symbol("sV2CoreImageB")
    write_sram(g, bank, base + 31, b"\0")
    write_wram5(g, V2_CANDIDATE_ENTRY, b"\1")
    body = read_sram(g, bank, base + 32, 5349)
    write_wram5(g, g.symbol("wStorageDraftCRC")[1], struct.pack("<I", zlib.crc32(body) ^ 0xFFFFFFFF))
    return bank, base, bytearray(body)


@pytest.mark.parametrize("offset,length", [(32, 2934), (2966, 4), (2970, 354),
                                          (3324, 18), (3342, 261),
                                          (4966, 220), (5186, 96), (5282, 9)])
def test_s3_frozen_owner_spans_match_intended_crc_and_survive_cold_boot(offset, length):
    with Game(V2_ROM) as g:
        bank, base, expected = prepare(g)
        source = read_sram(g, 1, 0xA000, 5381)
        intended = random.Random(0x530000 + offset).randbytes(length)
        assert not invoke_v2(g, "StorageV2_CoreOverlayBegin")[0]
        position = 0
        while position < length:
            size = min((1, 17, 32, 3)[position % 4], length - position)
            write_wram5(g, V2_STAGE, intended[position:position + size])
            assert not invoke_v2(g, "StorageV2_CoreOverlayChunk", de=offset + position, bc=size)[0]
            position += size
        invoke_v2(g, "StorageV2_CoreOverlayFinish", bc=5381 - offset - length)
        expected[offset - 32:offset - 32 + length] = intended
        raw = read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4)
        assert int.from_bytes(raw, "little") ^ 0xFFFFFFFF == zlib.crc32(expected)
        assert not invoke_v2(g, "StorageV2_SealStreamedD3", a=1)[0]
        assert read_sram(g, bank, base + 32, 5349) == expected
        assert read_sram(g, 1, 0xA000, 5381) == source
        assert not full_cold_reboot(g)[0]


@pytest.mark.parametrize("offset,length", [(0, 1), (31, 1), (32, 0), (32, 33), (32, 256),
                                          (3602, 2), (3603, 1), (4965, 2),
                                          (5290, 2), (5291, 1), (0xFFFF, 1)])
def test_s3_overlay_bounds_refuse_without_sram_mutation(offset, length):
    with Game(V2_ROM) as g:
        prepare(g)
        before = snapshot_all_sram(g)
        result = invoke_v2(g, "StorageV2_CoreOverlayChunk", de=offset, bc=length)
        assert result[0] and result[1] == 5
        assert snapshot_all_sram(g) == before


@pytest.mark.parametrize("target,marker", [(0, 0), (0, 0xA5), (1, 0xA5), (2, 0)])
def test_s3_overlay_rejects_active_published_and_invalid_targets(target, marker):
    with Game(V2_ROM) as g:
        prepare(g)
        bank, base = g.symbol("sV2CoreImageA" if target == 0 else "sV2CoreImageB")
        write_sram(g, bank, base + 31, bytes([marker]))
        write_wram5(g, V2_CANDIDATE_ENTRY, bytes([target]))
        before = snapshot_all_sram(g)
        assert invoke_v2(g, "StorageV2_CoreOverlayBegin")[0]
        assert invoke_v2(g, "StorageV2_CoreOverlayChunk", de=32, bc=1)[0]
        assert snapshot_all_sram(g) == before


def test_s3_overlay_byte_write_fault_refuses_and_preserves_source():
    with Game(V2_ROM) as g:
        bank, base, _ = prepare(g)
        source = read_sram(g, 1, 0xA000, 5381)
        invoke_v2(g, "StorageV2_CoreOverlayBegin")
        write_wram5(g, V2_STAGE, bytes([0xA5] * 32))
        rb, pc = g.symbol("StorageV2_CoreOverlayChunk.write")
        assert bytes(g.gb.memory[rb, pc:pc + 3]) == b"\x7e\x12\x1a"
        hits = []
        def corrupt(_):
            r = g.gb.register_file
            address = r.D << 8 | r.E
            g.gb.memory[address] ^= 1
            hits.append(address)
        g.gb.hook_register(rb, pc + 2, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CoreOverlayChunk", de=32, bc=32)
        finally:
            g.gb.hook_deregister(rb, pc + 2)
        assert len(hits) == 1 and c and a == 4
        assert read_sram(g, bank, base + 31, 1) == b"\0"
        assert read_sram(g, 1, 0xA000, 5381) == source
        assert not full_cold_reboot(g)[0]


@pytest.mark.parametrize("fresh", [False, True])
def test_s3_captured_commit_publishes_intended_live_byte(fresh):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        if not fresh:
            invoke_v2(g, "StorageV2_CommitD3")
        write_wram5(g, 0xD600, b"\xA5")
        _, capture = g.symbol("StorageV2_TestCoreCapture")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3Captured", hl=capture)
        assert not c, a
        name = "sV2CoreImageA" if fresh else "sV2CoreImageB"
        bank, base = g.symbol(name)
        assert read_sram(g, bank, base + 32, 1) == b"\xA5"
        assert not full_cold_reboot(g)[0]


def test_s3_callback_failure_preserves_old_image_and_allows_retry():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        source = read_sram(g, 1, 0xA000, 5381)
        _, capture = g.symbol("StorageV2_TestCoreCaptureFail")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3Captured", hl=capture)
        assert c and a == 4
        assert read_sram(g, 1, 0xA000, 5381) == source
        bank, base = g.symbol("sV2CoreImageB")
        assert read_sram(g, bank, base + 31, 1) == b"\0"
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        assert not full_cold_reboot(g)[0]


def test_s3_captured_commit_instruction_boundaries_reboot_atomically():
    states, hooks = [], []
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        write_wram5(g, 0xD600, b"\xA5")
        def snapshot(_):
            # Read physical banks without changing the CPU's selected SRAM bank.
            states.append([bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes([g.gb.memory[b, 0xBFFF]])
                           for b in range(4)])
        for label in ("StorageV2_CoreOverlayBegin", "StorageV2_CoreOverlayChunk.write",
                      "StorageV2_CoreOverlayFinish", "StorageV2_SealStreamedD3Expected",
                      "StorageV2_CommitD3.store_sel"):
            point = g.symbol(label)
            g.gb.hook_register(*point, snapshot, None)
            hooks.append(point)
        _, capture = g.symbol("StorageV2_TestCoreCapture")
        try:
            assert not invoke_v2(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        finally:
            for point in hooks:
                g.gb.hook_deregister(*point)
    assert len(states) == 5
    for state in states:
        with Game(V2_ROM) as g:
            for bank, raw in enumerate(state):
                write_sram(g, bank, 0xA000, raw)
            assert not full_cold_reboot(g)[0]
            selector = read_wram5(g, 0xD55D, 1)[0]
            name = "sV2CoreImageB" if selector & 0x80 else "sV2CoreImageA"
            bank, base = g.symbol(name)
            assert read_sram(g, bank, base + 32, 1) in (b"\0", b"\xA5")


def test_s3_captured_commit_rejects_corrupt_source_before_capture():
    with Game(V2_ROM) as g:
        prepare(g)
        write_sram(g, 1, 0xA000 + 32, b"\x5A")
        # Restore a healthy committed fallback before attempting the save.
        bank, base = g.symbol("sV2CoreImageB")
        write_sram(g, bank, base + 31, b"\xA5")
        before = snapshot_all_sram(g)
        _, capture = g.symbol("StorageV2_TestCoreCapture")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3Captured", hl=capture)
        assert c and a == 8
        assert snapshot_all_sram(g) == before
        assert not full_cold_reboot(g)[0]


@pytest.mark.parametrize("source,length,offset", [(0xD000, 2934, 32), (0xDFFF, 1, 5282),
                                                (0xDFE0, 32, 32), (0xD600, 261, 3342)])
@pytest.mark.parametrize("source_bank", [1, 2])
def test_s3_wram_capture_stream_matches_frozen_bytes_and_preserves_stack(source, length, offset, source_bank):
    with Game(V2_ROM) as g:
        bank, base, expected = prepare(g)
        intended = random.Random(0x53_1000 + length).randbytes(length)
        g.gb.memory[0xFF70] = source_bank
        g.gb.memory[source:source + length] = intended
        g.gb.memory[0xFF70] = 5
        # Existing stack's bottom 64 bytes must survive chunk staging.
        canary = bytes(range(64))
        g.gb.memory[0xC000:0xC040] = canary
        routine = f"StorageV2_CaptureCoreWRAM{source_bank}"
        assert not invoke_v2(g, routine, hl=source, bc=length, de=offset)[0]
        assert bytes(g.gb.memory[0xC000:0xC040]) == canary
        expected[offset - 32:offset - 32 + length] = intended
        assert read_sram(g, bank, base + 32, 5349) == expected
        raw = read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4)
        assert int.from_bytes(raw, "little") ^ 0xFFFFFFFF == zlib.crc32(expected)


@pytest.mark.parametrize("source,length,offset", [(0xCFFF, 1, 32), (0xE000, 1, 32),
                                                (0xDFFF, 2, 32), (0xD000, 0, 32),
                                                (0xD000, 2934, 3500), (0xFFFF, 2, 32)])
def test_s3_wram1_capture_rejects_whole_bad_span_before_writing(source, length, offset):
    with Game(V2_ROM) as g:
        prepare(g)
        before = snapshot_all_sram(g)
        c, a, *_ = invoke_v2(g, "StorageV2_CaptureCoreWRAM1", hl=source, bc=length, de=offset)
        assert c and a == 5
        assert snapshot_all_sram(g) == before


@pytest.mark.parametrize("value,length", [(0, 55), (0xA5, 261), (0xFF, 1), (1, 32)])
def test_s3_constant_span_matches_intended_crc(value, length):
    with Game(V2_ROM) as g:
        bank, base, expected = prepare(g)
        assert not invoke_v2(g, "StorageV2_CaptureCoreFill", a=value, de=32, bc=length)[0]
        expected[:length] = bytes([value] * length)
        assert read_sram(g, bank, base + 32, 5349) == expected
        raw = read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4)
        assert int.from_bytes(raw, "little") ^ 0xFFFFFFFF == zlib.crc32(expected)
