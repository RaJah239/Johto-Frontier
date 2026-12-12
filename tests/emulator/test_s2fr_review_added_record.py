"""Independent S2f-R review: CRC16-valid corruption before pool publication."""

import random
import struct
import zlib

import pytest

from harness import Game
from test_s2a_packed45 import ref_crc16, ref_encode45
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import (
    V2_STAGE, invoke_v2, make_test_mon, read_sram, ref_pool_phys_addr, write_sram,
    read_wram5, write_wram5,
)
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s2e_r_verify import full_cold_reboot


@pytest.mark.parametrize("count", [0, 1, 160, 360])
def test_working_witness_accepts_intended_records(count):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        for slot in range(count):
            assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                                 hl=V2_STAGE, data=make_test_mon(1000 + slot))[0]
        result = invoke_v2(g, "StorageV2_CommitD3")
        assert not result[0]


@pytest.mark.parametrize("fresh", [False, True], ids=["incremental", "first-save"])
@pytest.mark.parametrize("entry", [1, 182, 183, 188, 189, 198, 199])
def test_added_crc16_collision_must_not_be_legitimized(fresh, entry):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        assert not invoke_v2(g, "StorageV2_InitBoxes")[0]
        if not fresh:
            assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        for slot in range(entry):
            assert not invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                hl=V2_STAGE, data=make_test_mon(200 + slot),
            )[0]
        bank, addr = ref_pool_phys_addr(0 if entry <= 198 else 1, entry if entry <= 198 else 1)
        original = read_sram(g, bank, addr, 45)
        damaged = bytearray(original)
        # CRC16 generator x^16 + x^12 + x^5 + 1: a four-bit payload
        # error with unchanged checksum bytes. No checksum is rewritten.
        for offset, mask in ((4, 0x01), (5, 0x10), (6, 0x21)):
            damaged[offset] ^= mask
        assert damaged != original
        assert damaged[43:] == original[43:]
        assert ref_crc16(damaged[:43]) == ref_crc16(original[:43])
        write_sram(g, bank, addr, damaged)
        carry, code, *_ = invoke_v2(g, "StorageV2_CommitD3", limit=400)
        assert carry and code == 11
        # Refusal never publishes the damaged record. A previous committed save
        # remains loadable; a first-save refusal leaves no committed image.
        c, a = full_cold_reboot(g)
        assert (c and a == 9) if fresh else (not c and a == 0)


def test_witness_matches_intended_bytes_through_working_lifecycle():
    rng = random.Random(0x52F321)
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        working, committed = {}, {}
        witness_addr = g.symbol("wStorageSessionGen")[1]
        for step in range(240):
            op = rng.choice(("put", "put", "release", "swap", "save", "mirror", "abort", "boot"))
            slot = rng.randrange(20)
            if op == "put":
                intended = make_test_mon(step + 1000)
                result = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101 + slot, hl=V2_STAGE, data=intended)
                assert not result[0]
                _, _, _, _, de, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=slot)
                working[slot] = (de >> 8, de & 255, bytes(ref_encode45(intended)))
            elif op == "release":
                assert not invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=0x0101 + slot)[0]
                working.pop(slot, None)
            elif op == "swap":
                other = rng.randrange(20)
                assert not invoke_v2(g, "StorageV2_SwapBoxSlots", bc=0x0101 + slot, de=0x0101 + other)[0]
                a, b = working.pop(slot, None), working.pop(other, None)
                if a is not None:
                    working[other] = a
                if b is not None:
                    working[slot] = b
            elif op == "save":
                assert not invoke_v2(g, "StorageV2_CommitD3")[0]
                committed = dict(working)
            elif op == "mirror" and committed:
                assert not invoke_v2(g, "StorageV2_MirrorCoreAtomic")[0]
            elif op == "abort":
                assert not invoke_v2(g, "StorageV2_AbortWorking")[0]
                working = dict(committed)
            elif op == "boot" and committed:
                assert not full_cold_reboot(g)[0]
                working = dict(committed)
            committed_refs = {(p, e) for p, e, _ in committed.values()}
            expected = []
            for pool, size in ((0, 198), (1, 182)):
                stream = bytearray(size * 45)
                for p, e, raw in working.values():
                    if p == pool and (p, e) not in committed_refs:
                        stream[(e - 1) * 45:e * 45] = raw
                expected.append(zlib.crc32(stream) ^ zlib.crc32(bytes(size * 45)))
            assert read_wram5(g, witness_addr, 8) == struct.pack("<II", *expected), (step, op)


def test_removed_damaged_working_record_cannot_cancel_its_witness():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(80))
        bank, addr = ref_pool_phys_addr(0, 1)
        raw = bytearray(read_sram(g, bank, addr, 45))
        for offset, mask in ((4, 1), (5, 0x10), (6, 0x21)):
            raw[offset] ^= mask
        write_sram(g, bank, addr, raw)
        assert not invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=0x0101)[0]
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3")
        assert c and a == 11
        assert not invoke_v2(g, "StorageV2_AbortWorking")[0]
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]


@pytest.mark.parametrize("routine", ["StorageV2_WriteBoxSlot", "StorageV2_ReleaseBoxSlot"])
@pytest.mark.parametrize("pool,entry", [(0, 199), (1, 255), (1, 0)])
def test_invalid_working_reference_cannot_reach_reclamation(routine, pool, entry):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(70))
        invoke_v2(g, "StorageV2_CommitD3")
        bank, directory = g.symbol("sV2StorageDirectory")
        write_sram(g, bank, directory, bytes([entry]))
        write_sram(g, bank, directory + 20, bytes([pool]))
        before = snapshot_all_sram(g)
        c, a, *_ = invoke_v2(g, routine, bc=0x0101, hl=V2_STAGE, data=make_test_mon(90))
        assert c and a == 3
        assert snapshot_all_sram(g) == before


@pytest.mark.parametrize("routine", ["StorageV2_CommitD3", "StorageV2_MirrorCoreAtomic"])
@pytest.mark.parametrize("byte_in_block", [0, 7])
def test_copy_write_failure_is_not_resealed(routine, byte_in_block):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        bank, pc = g.symbol("StorageV2_CopySRAMBytes.wr")
        pc += byte_in_block * 8
        # Hook after LD [DE], A, before the new SRAM readback.
        assert bytes(g.gb.memory[bank, pc:pc + 3]) == b"\x7e\x12\x1a"
        hits = []
        def corrupt(_):
            if not hits:
                r = g.gb.register_file
                hits.append((r.D << 8) | r.E)
                addr = hits[-1]
                g.gb.memory[addr] ^= 1
        g.gb.hook_register(bank, pc + 2, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, routine)
        finally:
            g.gb.hook_deregister(bank, pc + 2)
        assert hits and c and a == 4
        assert not full_cold_reboot(g)[0]


def test_mirror_late_destination_corruption_is_not_resealed():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        bank, pc = g.symbol("StorageV2_ValidateUnpublishedD3")
        target = g.symbol("sV2CoreImageB")[1]
        def corrupt(_):
            write_sram(g, 0, target + 100, b"\x01")
        g.gb.hook_register(bank, pc, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        finally:
            g.gb.hook_deregister(bank, pc)
        assert c and a == 8
        assert not full_cold_reboot(g)[0]


@pytest.mark.parametrize("routine", ["StorageV2_CommitD1", "StorageV2_CommitD2", "StorageV2_CommitD3"])
def test_direct_header_write_failure_is_not_resealed(routine):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        for name in ("StorageV2_CommitD3", "StorageV2_CommitD2", "StorageV2_CommitD1"):
            assert not invoke_v2(g, name, hl=0xD600, data=bytes(16))[0]
        bank, pc = g.symbol("StorageV2_WriteCheckedHLI")
        assert g.gb.memory[bank, pc] == 0x77  # LD [HL], A
        hits = []
        def corrupt(_):
            if not hits:
                addr = g.gb.register_file.HL
                hits.append(addr)
                g.gb.memory[addr] ^= 1
        g.gb.hook_register(bank, pc + 1, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, routine, hl=0xD600, data=bytes(16))
        finally:
            g.gb.hook_deregister(bank, pc + 1)
        assert hits and c and a == 4
        assert not full_cold_reboot(g)[0]


def test_options_alternation_and_active_b_source_corruption():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        for step in range(6):
            assert not invoke_v2(g, "StorageV2_CommitD1", hl=0xD600, data=bytes([step] * 16))[0]
            selected = read_wram5(g, 0xD55B, 1)[0]
            assert bool(selected & 0x80) == bool(step & 1)
        peer_bank, peer_addr = g.symbol("sV2OptImageA")
        healthy_peer = read_sram(g, peer_bank, peer_addr, 32)
        _, active_addr = g.symbol("sV2OptImageB")
        write_sram(g, 0, active_addr + 20, b"\x99")
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600, data=bytes(16))
        assert c and a == 8
        assert read_sram(g, peer_bank, peer_addr, 32) == healthy_peer


@pytest.mark.parametrize("routine", ["StorageV2_CommitD1", "StorageV2_CommitD2",
                                     "StorageV2_CommitD3", "StorageV2_MirrorCoreAtomic"])
def test_failed_marker_invalidation_stops_before_payload_writes(routine):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        for name in ("StorageV2_CommitD1", "StorageV2_CommitD2"):
            for _ in range(2):
                assert not invoke_v2(g, name, hl=0xD600, data=bytes(16))[0]
        before = snapshot_all_sram(g)
        bank, pc = g.symbol(routine + ".invalidate_target")
        assert g.gb.memory[bank, pc] == 0x77
        hits = []
        def ignore_write(_):
            addr = g.gb.register_file.HL
            hits.append(addr)
            g.gb.memory[addr] = 0xA5
        g.gb.hook_register(bank, pc + 1, ignore_write, None)
        try:
            c, a, *_ = invoke_v2(g, routine, hl=0xD600, data=bytes(16))
        finally:
            g.gb.hook_deregister(bank, pc + 1)
        assert hits and c and a == 4
        assert snapshot_all_sram(g) == before


def test_automatic_reclaim_mirrors_envelope_without_committing_working_edits():
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        for slot in range(360):
            assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=((slot // 20 + 1) << 8) | (slot % 20 + 1),
                                 hl=V2_STAGE, data=make_test_mon(1000 + slot))[0]
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        for slot in range(9):
            assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101 + slot, hl=V2_STAGE, data=make_test_mon(2000 + slot))[0]
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        # One more unsaved version exhausts the currently available reserve.
        assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x010A, hl=V2_STAGE, data=make_test_mon(3000))[0]
        bank, pc = g.symbol("StorageV2_MirrorCoreAtomic")
        visits = []
        g.gb.hook_register(bank, pc, lambda _: visits.append(g.gb.register_file.SP), None)
        # Guard the bottom 64 B of the existing stack during the extra 64 B staging.
        g.gb.memory[0xC000:0xC040] = bytes([0xA5] * 64)
        intended = make_test_mon(4000)
        try:
            result = invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x010B, hl=V2_STAGE, data=intended)
        finally:
            g.gb.hook_deregister(bank, pc)
        assert visits and not result[0]
        assert min(visits) >= 0xC080
        assert bytes(g.gb.memory[0xC000:0xC040]) == bytes([0xA5] * 64)
        for slot in (0, 1):
            assert not invoke_v2(g, "StorageV2_ValidateD3", a=slot)[0]
        _, _, _, _, de, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=10)
        rb, ra = ref_pool_phys_addr(de >> 8, de & 255)
        assert read_sram(g, rb, ra, 45) == bytes(ref_encode45(intended))
        assert not full_cold_reboot(g)[0]
        # Both unsaved changes disappeared; the nine previously committed edits survive.
        for slot, tag in ((0, 2000), (9, 1009), (10, 1010)):
            _, _, _, _, de, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=slot)
            rb, ra = ref_pool_phys_addr(de >> 8, de & 255)
            assert read_sram(g, rb, ra, 45) == bytes(ref_encode45(make_test_mon(tag)))


@pytest.mark.parametrize("phase", [
    "StorageV2_ToggleWorkingWitness", "StorageV2_PublishWorkingPointer",
    "StorageV2_TryReclaimOldRef", "StorageV2_SealStreamedD3Expected",
    "StorageV2_CommitD3.store_sel", "StorageV2_ClearWorkingWitness",
])
def test_new_witness_publication_power_cuts_have_only_old_or_new_state(phase):
    snapshots = []
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(70))
        invoke_v2(g, "StorageV2_CommitD3")
        bank, pc = g.symbol(phase)
        def snapshot(_):
            if not snapshots:
                # Direct banked debugger reads leave MBC banking untouched.
                snapshots.append([
                    bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes([g.gb.memory[b, 0xBFFF]])
                    for b in range(4)
                ])
        g.gb.hook_register(bank, pc, snapshot, None)
        try:
            assert not invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(90))[0]
            assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        finally:
            g.gb.hook_deregister(bank, pc)
        assert snapshots
    with Game(V2_ROM) as cold:
        for bank, raw in enumerate(snapshots[0]):
            write_sram(cold, bank, 0xA000, raw)
        assert not full_cold_reboot(cold)[0]
        _, _, _, _, de, _ = invoke_v2(cold, "StorageV2_GetWorkingPointer", bc=0)
        rb, ra = ref_pool_phys_addr(de >> 8, de & 255)
        actual = read_sram(cold, rb, ra, 45)
        expected_tag = 90 if phase in ("StorageV2_CommitD3.store_sel", "StorageV2_ClearWorkingWitness") else 70
        assert actual == bytes(ref_encode45(make_test_mon(expected_tag)))
        addr = cold.symbol("wStorageSessionGen")[1]
        assert read_wram5(cold, addr, 8) == bytes(8)


@pytest.mark.parametrize("routine", ["StorageV2_CommitD3", "StorageV2_MirrorCoreAtomic", "StorageV2_CommitTowerReward2PC"])
def test_actual_assembly_write_snapshots_cold_boot_atomically(routine):
    snapshots, hooks, counts = [], [], {}
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(70))
        invoke_v2(g, "StorageV2_CommitD3")
        tower_bank, tower_addr = g.symbol("sV2StorageTower")
        write_sram(g, tower_bank, tower_addr, bytes([0x11] * 20))
        invoke_v2(g, "StorageV2_CommitD2")
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=0x0101, hl=V2_STAGE, data=make_test_mon(90))
        write_sram(g, tower_bank, tower_addr, bytes([0x99] * 20))
        def snapshot():
            snapshots.append([
                bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes([g.gb.memory[b, 0xBFFF]])
                for b in range(4)
            ])
        for label in ("StorageV2_CopySRAMBytes.wr", "StorageV2_WriteWorkingBodyDelta.wr", "StorageV2_WriteCheckedHLI",
                      "StorageV2_SealStreamedD3Expected", "StorageV2_CommitD3.store_sel",
                      "StorageV2_ValidateUnpublishedD3", "StorageV2_CommitTowerReward2PC_Phase2"):
            bank, pc = g.symbol(label)
            def capture(_, label=label):
                count = counts.get(label, 0)
                counts[label] = count + 1
                # The generic copier writes eight checked bytes per loop entry.
                stride = 8 if label == "StorageV2_CopySRAMBytes.wr" else 64
                if count % stride == 0:
                    snapshot()
            g.gb.hook_register(bank, pc, capture, None)
            hooks.append((bank, pc))
        snapshot()
        try:
            assert not invoke_v2(g, routine)[0]
        finally:
            for bank, pc in hooks:
                g.gb.hook_deregister(bank, pc)
        snapshot()
    assert len(snapshots) >= 80
    with Game(V2_ROM) as cold:
        for saved in snapshots:
            for bank, raw in enumerate(saved):
                write_sram(cold, bank, 0xA000, raw)
            assert not full_cold_reboot(cold)[0]
            _, _, _, _, de, _ = invoke_v2(cold, "StorageV2_GetWorkingPointer", bc=0)
            rb, ra = ref_pool_phys_addr(de >> 8, de & 255)
            raw = read_sram(cold, rb, ra, 45)
            old = bytes(ref_encode45(make_test_mon(70)))
            new = bytes(ref_encode45(make_test_mon(90)))
            assert raw in ((old,) if routine.endswith("MirrorCoreAtomic") else (old, new))
            tower = read_sram(cold, tower_bank, tower_addr, 20)
            if routine.endswith("Reward2PC") and raw == new:
                assert tower == bytes([0x99] * 20)
            else:
                assert tower == bytes([0x11] * 20)
    print(f"{routine}: {len(snapshots)} chronological assembly snapshots recovered atomically")
