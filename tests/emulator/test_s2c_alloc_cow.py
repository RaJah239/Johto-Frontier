"""S2c isolated SRAM-backed allocation bitmap, pool-agnostic COW allocator,
and transaction reserve management tests & benchmarks.

Exercises tests/storage/storage_v2.gbc against an independent Python ownership
model, fault injection, unequal-pool exhaustion, 360-slot full PC operation,
and CGB double-speed benchmarks.
"""
from __future__ import annotations

import random
import statistics
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import (
    BALL_TABLE,
    CYCLES_PER_FRAME_DBL,
    make_staging,
    ref_crc16,
    ref_decode45,
    ref_encode45,
)
from test_s2b_layout_pools import (
    V1_ROM,
    V2_ROM,
    _parse_syms,
    invoke_v2 as _invoke_v2_raw,
)


def invoke_v2(*args, **kwargs):
    c, a, hl, bc, de, cyc, _frames = _invoke_v2_raw(*args, **kwargs)
    return c, a, hl, bc, de, cyc

# S2c WRAM5 scratch addresses (constants/storage_v2_constants.asm)
V2_STAGE = 0xD4A5
V2_PARITY = 0xD4E5
V2_BITMAP = 0xD512
V2_CRC = 0xD542
V2_ALLOC_CRC = 0xD546
V2_CANDIDATE_POOL = 0xD549
V2_CANDIDATE_ENTRY = 0xD54A
V2_PENDING_POOL = 0xD54F
V2_PENDING_ENTRY = 0xD550
V2_REBUILD_COUNT = 0xD551
V2_CORRUPT_DETECTS = 0xD553
V2_RECLAIM_COUNT = 0xD555
V2_ALLOC_STATUS = 0xD560

V2_VISIBLE_SLOTS = 360
V2_POOL0_TOTAL = 198
V2_POOL1_TOTAL = 182
V2_PHYSICAL_SLOTS = 380
V2_MIN_MONDB_SLACK = 10
V2_DIR_SIZE = 594
V2_ALLOC_BITMAP_SIZE = 48

V2_ERR_NEED_RECLAIM = 1
V2_ERR_UNAVAILABLE = 2
V2_ERR_DIR_INVALID = 3
V2_ERR_WRITE_VERIFY = 4
V2_ERR_BAD_SLOT = 5
V2_ERR_PENDING_ACTIVE = 6


# ---------------- Independent Python Reference Ownership Model ----------------

def ref_pool_phys_addr(pool: int, entry: int) -> tuple[int, int]:
    if pool == 0:
        if 1 <= entry <= 182:
            return (2, 0xA000 + (entry - 1) * 45)
        if 183 <= entry <= 188:
            return (0, 0xBEED + (entry - 183) * 45)
        if 189 <= entry <= 198:
            return (1, 0xBE2E + (entry - 189) * 45)
    elif pool == 1 and 1 <= entry <= 182:
        return (3, 0xA000 + (entry - 1) * 45)
    raise ValueError(f"Invalid physical ({pool}, {entry})")


def ref_encode_dir(slots: list[tuple[int, int] | None]) -> bytearray:
    """Encode 360 visible slots (None or (pool, entry)) into 594-byte 18-box dir."""
    assert len(slots) == V2_VISIBLE_SLOTS
    buf = bytearray(V2_DIR_SIZE)
    for box in range(18):
        base = box * 33
        banks = [0, 0, 0]
        for i in range(20):
            ref = slots[box * 20 + i]
            if ref is not None:
                pool, entry = ref
                assert pool in (0, 1) and 1 <= entry <= (198 if pool == 0 else 182)
                buf[base + i] = entry
                if pool == 1:
                    banks[i >> 3] |= 1 << (i & 7)
        buf[base + 20:base + 23] = bytes(banks)
    return buf


def ref_decode_dir(raw: bytes | bytearray) -> list[tuple[int, int] | None]:
    assert len(raw) == V2_DIR_SIZE
    out: list[tuple[int, int] | None] = []
    for box in range(18):
        base = box * 33
        banks = raw[base + 20:base + 23]
        assert (banks[2] & 0xF0) == 0
        for i in range(20):
            entry = raw[base + i]
            pool = (banks[i >> 3] >> (i & 7)) & 1
            if entry == 0:
                assert pool == 0
                out.append(None)
            else:
                out.append((pool, entry))
    return out


def ref_bitmap_from_refs(refs: set[tuple[int, int]]) -> bytearray:
    bm = bytearray(V2_ALLOC_BITMAP_SIZE)
    for pool, entry in refs:
        idx = entry - 1
        off = (idx >> 3) + (25 if pool == 1 else 0)
        bm[off] |= 1 << (idx & 7)
    return bm


def ref_first_free(used: set[tuple[int, int]]) -> tuple[int, int] | None:
    for e in range(1, V2_POOL0_TOTAL + 1):
        if (0, e) not in used:
            return (0, e)
    for e in range(1, V2_POOL1_TOTAL + 1):
        if (1, e) not in used:
            return (1, e)
    return None


class RefOwnershipModel:
    """Independent reference state machine for Candidate D ownership & COW."""

    def __init__(self):
        self.dir_a: list[tuple[int, int] | None] = [None] * V2_VISIBLE_SLOTS
        self.dir_b: list[tuple[int, int] | None] = [None] * V2_VISIBLE_SLOTS
        self.dir_w: list[tuple[int, int] | None] = [None] * V2_VISIBLE_SLOTS
        self.active_b = True
        self.active_a = True
        self.mirrored = True
        self.latest_a = True
        self.records: dict[tuple[int, int], bytes] = {}

    @property
    def status_mask(self) -> int:
        return (
            (1 if self.active_b else 0)
            | (2 if self.active_a else 0)
            | (4 if self.mirrored else 0)
            | (8 if self.latest_a else 0)
        )

    @property
    def latest_dir(self) -> list[tuple[int, int] | None]:
        return self.dir_a if self.latest_a else self.dir_b

    def protected_set(self) -> set[tuple[int, int]]:
        s: set[tuple[int, int]] = set()
        if self.active_b:
            s.update(r for r in self.dir_b if r is not None)
        if self.active_a:
            s.update(r for r in self.dir_a if r is not None)
        s.update(r for r in self.dir_w if r is not None)
        return s

    def free_count(self) -> int:
        return V2_PHYSICAL_SLOTS - len(self.protected_set())

    def bitmap(self) -> bytearray:
        return ref_bitmap_from_refs(self.protected_set())

    def reclaim_ping_pong(self) -> bool:
        if not (self.active_a and self.active_b) or self.mirrored:
            return False
        if self.latest_a:
            self.dir_b = list(self.dir_a)
        else:
            self.dir_a = list(self.dir_b)
        self.mirrored = True
        return True

    def cow_put(self, slot: int, packed: bytes) -> tuple[bool, tuple[int, int] | int]:
        if not (0 <= slot < V2_VISIBLE_SLOTS):
            return (False, V2_ERR_BAD_SLOT)
        used = self.protected_set()
        free = V2_PHYSICAL_SLOTS - len(used)
        if free <= V2_MIN_MONDB_SLACK:
            if not self.reclaim_ping_pong():
                return (False, V2_ERR_NEED_RECLAIM if free > 0 else V2_ERR_UNAVAILABLE)
            used = self.protected_set()
            free = V2_PHYSICAL_SLOTS - len(used)
            if free <= V2_MIN_MONDB_SLACK:
                return (False, V2_ERR_NEED_RECLAIM if free > 0 else V2_ERR_UNAVAILABLE)
        cand = ref_first_free(used)
        assert cand is not None
        assert cand not in used
        self.records[cand] = packed
        self.dir_w[slot] = cand
        return (True, cand)

    def release(self, slot: int) -> bool:
        if not (0 <= slot < V2_VISIBLE_SLOTS):
            return False
        self.dir_w[slot] = None
        return True

    def swap(self, s1: int, s2: int) -> bool:
        if not (0 <= s1 < V2_VISIBLE_SLOTS and 0 <= s2 < V2_VISIBLE_SLOTS):
            return False
        self.dir_w[s1], self.dir_w[s2] = self.dir_w[s2], self.dir_w[s1]
        return True

    def abort(self):
        if self.latest_a and self.active_a:
            self.dir_w = list(self.dir_a)
        elif self.active_b:
            self.dir_w = list(self.dir_b)
        else:
            self.dir_w = [None] * V2_VISIBLE_SLOTS

    def commit_ping_pong(self):
        """Simulate a ping-pong save: commit W into the older committed root."""
        if self.latest_a:
            self.dir_b = list(self.dir_w)
            self.latest_a = False
        else:
            self.dir_a = list(self.dir_w)
            self.latest_a = True
        self.active_a = True
        self.active_b = True
        self.mirrored = (self.dir_a == self.dir_b)


# ---------------- PyBoy SRAM / WRAM Helpers ----------------

def read_sram(g: Game, bank: int, addr: int, length: int) -> bytes:
    m = g.gb.memory
    m[0x0000] = 0x0A
    m[0x4000] = bank
    return bytes(m[addr:addr + length])


def write_sram(g: Game, bank: int, addr: int, data: bytes | bytearray):
    m = g.gb.memory
    m[0x0000] = 0x0A
    m[0x4000] = bank
    m[addr:addr + len(data)] = data


def read_wram5(g: Game, addr: int, length: int) -> bytes:
    m = g.gb.memory
    old = m[0xFF70] & 7
    m[0xFF70] = 5
    out = bytes(m[addr:addr + length])
    m[0xFF70] = old
    return out


def read_wram5_u16(g: Game, addr: int) -> int:
    b = read_wram5(g, addr, 2)
    return b[0] | (b[1] << 8)


def write_wram5(g: Game, addr: int, data: bytes | bytearray):
    m = g.gb.memory
    old = m[0xFF70] & 7
    m[0xFF70] = 5
    m[addr:addr + len(data)] = data
    m[0xFF70] = old


def reset_v2_state(g: Game):
    """Zero directories, alloc map, and WRAM5 diagnostic counters."""
    syms = _parse_syms(V2_ROM.with_suffix(".sym"))
    write_sram(g, 0, syms["sV2CoreImageBDirectory"][1], bytes(V2_DIR_SIZE))
    write_sram(g, 1, syms["sV2CoreImageADirectory"][1], bytes(V2_DIR_SIZE))
    write_sram(g, 1, syms["sV2StorageDirectory"][1], bytes(V2_DIR_SIZE))
    write_sram(g, 1, syms["sV2StorageAllocMap"][1], bytes(V2_ALLOC_BITMAP_SIZE))
    write_wram5(g, V2_REBUILD_COUNT, bytes(6))
    write_wram5(g, V2_PENDING_POOL, bytes([0xFF, 0x00]))
    write_wram5(g, V2_ALLOC_STATUS, bytes([0x00]))
    return syms


def make_test_mon(tag: int) -> bytearray:
    """Create a deterministic valid 58-byte canonical mon with unique distinguishing tag."""
    sp = (tag % 512) + 1
    m0 = (tag * 7 + 1) % 4095 + 1
    m1 = (tag * 13) % 4096
    m2 = (tag * 29) % 4096
    m3 = (tag * 43) % 4096
    return make_staging(
        species=sp,
        moves=(m0, m1, m2, m3),
        item=(tag * 3) & 0xFF,
        ot_id=(tag * 257) & 0xFFFF,
        exp=(tag * 1999) % (1 << 21),
        evs=tuple((tag + i * 17) & 0xFF for i in range(6)),
        dvs=((tag * 19) & 0xFF) << 8 | ((tag * 31) & 0xFF),
        pp_ups=tag & 0xFF,
        happiness=(tag * 5) & 0xFF,
        pokerus=(tag * 11) & 0xFF,
        caught_data=((tag * 23) & 0xFF) << 8 | ((tag * 37) & 0xFF),
        level=(tag % 100) + 1,
        caught_ball=BALL_TABLE[tag % 16],
        unown_form=tag % 26,
        egg=(1 if (tag % 37 == 0 and sp != 201) else 0),
    )


def sync_model_to_sram(g: Game, syms: dict, model: RefOwnershipModel):
    write_sram(g, 0, syms["sV2CoreImageBDirectory"][1], ref_encode_dir(model.dir_b))
    write_sram(g, 1, syms["sV2CoreImageADirectory"][1], ref_encode_dir(model.dir_a))
    write_sram(g, 1, syms["sV2StorageDirectory"][1], ref_encode_dir(model.dir_w))
    for (pool, entry), packed in model.records.items():
        bank, addr = ref_pool_phys_addr(pool, entry)
        write_sram(g, bank, addr, packed)
    c, a, *_ = invoke_v2(g, "StorageV2_BuildAllocationMap", a=model.status_mask)
    assert not c and a == 0


# ---------------- Test 1: Directory Validation & Bitmap ----------------

def test_s2c_directory_validation_and_bitmap():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        dir_addr = syms["sV2StorageDirectory"][1]

        # Empty directory -> 0 bits set, 380 free
        c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
        assert not c and a == 0
        assert read_wram5(g, V2_BITMAP, 48) == bytes(48)

        # Full 360-slot directory spanning Pool 0 main (1..182), B0 ov (183..188),
        # B1 ov (189..198), and Pool 1 (1..162)
        slots = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
        assert len(slots) == 360
        raw = ref_encode_dir(slots)
        write_sram(g, 1, dir_addr, raw)
        c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
        assert not c and a == 0
        got_bm = read_wram5(g, V2_BITMAP, 48)
        exp_bm = ref_bitmap_from_refs(set(slots))
        assert got_bm == bytes(exp_bm)
        # Unused tail bits must be zero
        assert (got_bm[24] & 0xC0) == 0
        assert (got_bm[47] & 0xC0) == 0

        # Out-of-SRAM pointers rejected
        for bad_hl in (0x9FFF, 0xC000, 0xBE00):
            c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=bad_hl, sram_bank=1)
            assert c and a == V2_ERR_DIR_INVALID

        # Reserved high nibble of Banks[2] rejected
        for box in (0, 9, 17):
            bad = bytearray(raw)
            bad[box * 33 + 22] |= 0x10
            write_sram(g, 1, dir_addr, bad)
            c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
            assert c and a == V2_ERR_DIR_INVALID

        # entry == 0 with pool == 1 rejected
        bad = bytearray(V2_DIR_SIZE)
        bad[20] = 0x01  # slot 0 has entry=0, pool=1
        write_sram(g, 1, dir_addr, bad)
        c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
        assert c and a == V2_ERR_DIR_INVALID

        # Out-of-range Pool 0 (199, 255) and Pool 1 (183, 255) rejected
        for pool, entry in ((0, 199), (0, 255), (1, 183), (1, 255)):
            bad = bytearray(V2_DIR_SIZE)
            bad[0] = entry
            bad[20] = pool
            write_sram(g, 1, dir_addr, bad)
            c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
            assert c and a == V2_ERR_DIR_INVALID

        # Duplicate physical reference rejected (normal and overflow)
        for ref in ((0, 1), (0, 183), (0, 198), (1, 182)):
            bad = bytearray(V2_DIR_SIZE)
            bad[0] = ref[1]
            bad[20] = ref[0]
            bad[17 * 33 + 19] = ref[1]
            bad[17 * 33 + 22] = (ref[0] << 3)
            write_sram(g, 1, dir_addr, bad)
            c, a, *_ = invoke_v2(g, "StorageV2_CheckDirectoryReferences", hl=dir_addr, sram_bank=1)
            assert c and a == V2_ERR_DIR_INVALID


# ---------------- Test 2: Corrupted Allocation Map Fault Injection ----------------

def test_s2c_corrupted_alloc_map_fault_injection():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        alloc_addr = syms["sV2StorageAllocMap"][1]

        model = RefOwnershipModel()
        # Protected records across Pool 0 main, B0 overflow, B1 overflow, Pool 1
        test_refs = [
            (0, 1), (0, 2), (0, 182),
            (0, 183), (0, 188),
            (0, 189), (0, 198),
            (1, 1), (1, 182),
        ]
        for idx, ref in enumerate(test_refs):
            packed = bytes(ref_encode45(make_test_mon(100 + idx)))
            model.records[ref] = packed
            if idx < 3:
                model.dir_b[idx] = ref  # G-1 only
            elif idx < 6:
                model.dir_a[idx] = ref  # G only
            else:
                model.dir_w[idx] = ref  # W only
        model.mirrored = False
        sync_model_to_sram(g, syms, model)
        protected = model.protected_set()
        assert len(protected) == len(test_refs)

        # Fault 1: Zero ALL 48 bytes of sV2StorageAllocMap while V2_ALLOC_STATUS bit 7 stays 1!
        assert (read_wram5(g, V2_ALLOC_STATUS, 1)[0] & 0x80) != 0
        write_sram(g, 1, alloc_addr, bytes(48))
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c and a == 0
        reserved = ((de >> 8) & 0xFF, de & 0xFF)
        assert reserved not in protected, f"Corrupted map allowed overwriting protected {reserved}!"
        assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == 1
        invoke_v2(g, "StorageV2_ReleaseCOWReservation")

        # Fault 2: Clear individual protected bits across all 4 regions while bit 7 stays 1
        detects = 1
        for idx, (pool, entry) in enumerate(test_refs):
            bm = bytearray(read_sram(g, 1, alloc_addr, 48))
            bit_idx = entry - 1
            off = (bit_idx >> 3) + (25 if pool == 1 else 0)
            bm[off] &= ~(1 << (bit_idx & 7))
            write_sram(g, 1, alloc_addr, bm)
            assert (read_wram5(g, V2_ALLOC_STATUS, 1)[0] & 0x80) != 0

            mon = make_test_mon(500 + idx)
            c, a, hl, bc, de, _ = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=20 + idx, hl=V2_STAGE, data=mon
            )
            assert not c and a == 0
            new_ref = ((de >> 8) & 0xFF, de & 0xFF)
            assert new_ref not in protected
            detects += 1
            assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == detects
            # Verify ALL original protected records in SRAM are completely untouched!
            for pref in protected:
                bank, paddr = ref_pool_phys_addr(*pref)
                assert read_sram(g, bank, paddr, 45) == model.records[pref]

        # Fault 3: Unused tail bits set (even if CRC16 is forged to match!)
        bm = bytearray(read_sram(g, 1, alloc_addr, 48))
        bm[24] |= 0x40
        write_sram(g, 1, alloc_addr, bm)
        forged_crc = ref_crc16(bm)
        write_wram5(g, V2_ALLOC_CRC, bytes([forged_crc & 0xFF, forged_crc >> 8]))
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyOrRebuildAllocMap")
        assert not c and a == 0
        detects += 1
        assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == detects
        assert (read_sram(g, 1, alloc_addr + 24, 1)[0] & 0xC0) == 0

        # Fault 4: Cold boot (bit 7 = 0) auto-rebuilds without counting as corruption
        write_wram5(g, V2_ALLOC_STATUS, bytes([model.status_mask]))  # bit 7 = 0
        write_sram(g, 1, alloc_addr, bytes(48))
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c and a == 0
        assert ((de >> 8) & 0xFF, de & 0xFF) not in protected
        assert read_wram5_u16(g, V2_CORRUPT_DETECTS) == detects  # unchanged
        invoke_v2(g, "StorageV2_ReleaseCOWReservation")

        # Fault 5: Corrupt working directory itself -> fails safely, bit 7 cleared
        bad_dir = bytearray(read_sram(g, 1, syms["sV2StorageDirectory"][1], V2_DIR_SIZE))
        bad_dir[0] = 199  # invalid Pool 0 entry
        bad_dir[20] &= ~1
        write_sram(g, 1, syms["sV2StorageDirectory"][1], bad_dir)
        write_sram(g, 1, alloc_addr, bytes(48))
        c, a, *_ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert c and a == V2_ERR_DIR_INVALID
        assert (read_wram5(g, V2_ALLOC_STATUS, 1)[0] & 0x80) == 0


# ---------------- Test 3: Unequal-Pool Exhaustion & Full 360 PC ----------------

def test_s2c_unequal_pool_exhaustion_and_full_360():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)

        # Case A: Pool 0 completely saturated (198/198) + 162 in Pool 1 = 360 visible
        model = RefOwnershipModel()
        refs_a = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
        for slot, ref in enumerate(refs_a):
            packed = bytes(ref_encode45(make_test_mon(1000 + slot)))
            model.records[ref] = packed
            model.dir_a[slot] = ref
            model.dir_b[slot] = ref
            model.dir_w[slot] = ref
        sync_model_to_sram(g, syms, model)

        # Verify all 360 visible slots read back cleanly
        for slot in (0, 181, 182, 187, 188, 197, 198, 359):
            c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=slot)
            assert not c and ((de >> 8) & 0xFF, de & 0xFF) == refs_a[slot]
            c, a, *_ = invoke_v2(g, "StorageV2_ReadRecordDecoded", de=de, hl=V2_STAGE)
            assert not c and a == 0
            assert read_wram5(g, V2_STAGE, 58) == bytes(make_test_mon(1000 + slot))

        # COW edit on slot 0 (which was in Pool 0) MUST seamlessly cross-allocate to Pool 1 (1, 163)!
        mon_new = make_test_mon(2000)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=mon_new)
        assert not c and a == 0
        assert ((de >> 8) & 0xFF, de & 0xFF) == (1, 163)
        # Verify selector bit updated to Pool 1 in working directory
        c, a, hl, bc, de2, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=0)
        assert not c and de2 == de
        # Verify decoded record matches mon_new
        c, a, *_ = invoke_v2(g, "StorageV2_ReadRecordDecoded", de=de, hl=V2_STAGE)
        assert not c and read_wram5(g, V2_STAGE, 58) == bytes(mon_new)

        # Case B: Pool 1 completely saturated (182/182) + 178 in Pool 0 (1..178) = 360 visible
        reset_v2_state(g)
        model = RefOwnershipModel()
        refs_b = [(1, e) for e in range(1, 183)] + [(0, e) for e in range(1, 179)]
        for slot, ref in enumerate(refs_b):
            packed = bytes(ref_encode45(make_test_mon(3000 + slot)))
            model.records[ref] = packed
            model.dir_a[slot] = ref
            model.dir_b[slot] = ref
            model.dir_w[slot] = ref
        sync_model_to_sram(g, syms, model)

        # 10 consecutive distinct COW edits MUST allocate Pool 0 main (179..182) then B0 overflow (183..188)!
        expected_allocs = [(0, e) for e in range(179, 189)]
        for i, exp_ref in enumerate(expected_allocs):
            mon = make_test_mon(4000 + i)
            c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=i, hl=V2_STAGE, data=mon)
            assert not c and a == 0
            assert ((de >> 8) & 0xFF, de & 0xFF) == exp_ref
        # 11th distinct edit hits MIN_MONDB_SLACK (free == 10, mirrored) -> V2_ERR_NEED_RECLAIM
        c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=10, hl=V2_STAGE, data=make_test_mon(4999))
        assert c and a == V2_ERR_NEED_RECLAIM

        # Case C: Bank-1 overflow (189..198) allocation, reclamation, and reuse
        reset_v2_state(g)
        model = RefOwnershipModel()
        # Occupy Pool 1 (1..182) + Pool 0 (1..188) = 370? No, 360 visible: leave 10 Pool 1 slots free
        refs_c = [(0, e) for e in range(1, 189)] + [(1, e) for e in range(1, 173)]  # 360 visible
        for slot, ref in enumerate(refs_c):
            packed = bytes(ref_encode45(make_test_mon(5000 + slot)))
            model.records[ref] = packed
            model.dir_a[slot] = ref
            model.dir_b[slot] = ref
            model.dir_w[slot] = ref
        sync_model_to_sram(g, syms, model)

        # Next 10 distinct edits allocate Bank-1 overflow (0, 189)..(0, 198)!
        for i, exp_entry in enumerate(range(189, 199)):
            mon = make_test_mon(6000 + i)
            c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=i, hl=V2_STAGE, data=mon)
            assert not c and ((de >> 8) & 0xFF, de & 0xFF) == (0, exp_entry)
        # Release slot 0 (which held working-only Bank-1 overflow (0, 189)) -> reclaims (0, 189)!
        c, a, *_ = invoke_v2(g, "StorageV2_ReleaseWorkingSlot", bc=0)
        assert not c and a == 0
        # Next COW put reuses reclaimed Bank-1 overflow (0, 189)!
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(6999))
        assert not c and ((de >> 8) & 0xFF, de & 0xFF) == (0, 189)


# ---------------- Test 4: COW Lifecycle, Failure Injection & Ping-Pong Reclaim ----------------

def test_s2c_cow_lifecycle_and_failure_injection():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        model = RefOwnershipModel()
        sync_model_to_sram(g, syms, model)

        # Bad visible slots rejected without mutating V2_STAGE
        mon = make_test_mon(7000)
        for bad_slot in (360, 361, 0xFFFF):
            c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=bad_slot, hl=V2_STAGE, data=mon)
            assert c and a == V2_ERR_BAD_SLOT
            assert read_wram5(g, V2_STAGE, 58) == bytes(mon)

        # Invalid codec input (species = 0, species = 513) rejected without reserving
        bad_mon = bytearray(mon)
        bad_mon[47] = 0
        bad_mon[48] = 0
        c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=bad_mon)
        assert c and a == 2  # PackedPC45 invalid species
        assert read_wram5(g, V2_PENDING_POOL, 1)[0] == 0xFF
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and de == 380

        # Active pending reservation prevents double reservation; release restores cleanly
        c, a, hl, bc, de1, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c and de1 == 0x0001
        c, a, *_ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert c and a == V2_ERR_PENDING_ACTIVE
        c, a, *_ = invoke_v2(g, "StorageV2_ReleaseCOWReservation")
        assert not c and a == 0
        c, a, hl, bc, de2, _ = invoke_v2(g, "StorageV2_ReserveCOWEntry")
        assert not c and de2 == 0x0001
        invoke_v2(g, "StorageV2_ReleaseCOWReservation")

        # Write-verify failure injection: hook StorageV2_WriteRecordRaw's .verify_fail path
        # by corrupting the first written byte in SRAM right before verify!
        write_bank, write_addr = g.symbol("StorageV2_WriteRecordRaw")
        # In StorageV2_WriteRecordRaw, verify starts at offset +29 from symbol (after .copy loop).
        # Instead of fragile offset, inject by disabling SRAM enable right at StorageV2_WriteRecordRaw entry!
        def corrupt_write(_):
            # Disable SRAM writes during WriteRecordRaw -> reads return 0xFF -> verify_fail!
            g.gb.memory[0x0000] = 0x00

        g.gb.hook_register(write_bank, write_addr, corrupt_write, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=5, hl=V2_STAGE, data=mon)
        finally:
            g.gb.hook_deregister(write_bank, write_addr)
        g.gb.memory[0x0000] = 0x0A
        assert c and a == V2_ERR_WRITE_VERIFY
        assert read_wram5(g, V2_PENDING_POOL, 1)[0] == 0xFF
        # Working directory slot 5 must still be empty, and all 380 slots still free!
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_GetWorkingPointer", bc=5)
        assert not c and de == 0
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and de == 380

        # Ping-pong slack reclamation: G (Image A) has 360 mons (Pool 0 1..198 + Pool 1 1..162),
        # G-1 (Image B) has 10 obsolete mons in Pool 1 (163..172) for slots 0..9 -> |G U G-1| = 370 (free = 10).
        reset_v2_state(g)
        model = RefOwnershipModel()
        refs_g = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
        for slot, ref in enumerate(refs_g):
            packed = bytes(ref_encode45(make_test_mon(8000 + slot)))
            model.records[ref] = packed
            model.dir_a[slot] = ref
            model.dir_b[slot] = ref
            model.dir_w[slot] = ref
        for slot in range(10):
            old_ref = (1, 163 + slot)
            model.records[old_ref] = bytes(ref_encode45(make_test_mon(8500 + slot)))
            model.dir_b[slot] = old_ref  # G-1 differs in 10 slots
        model.mirrored = False
        model.latest_a = True
        sync_model_to_sram(g, syms, model)

        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and de == 10  # exactly MIN_MONDB_SLACK

        # COW put triggers automatic ping-pong reclaim (mirrors G -> G-1, does NOT commit W!)
        edit_mon = make_test_mon(8999)
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=edit_mon)
        assert not c and a == 0
        assert read_wram5_u16(g, V2_RECLAIM_COUNT) == 1
        # Verify G-1 now equals G, and W != G (no silent autosave of edit_mon!)
        dir_a = read_sram(g, 1, syms["sV2CoreImageADirectory"][1], V2_DIR_SIZE)
        dir_b = read_sram(g, 0, syms["sV2CoreImageBDirectory"][1], V2_DIR_SIZE)
        dir_w = read_sram(g, 1, syms["sV2StorageDirectory"][1], V2_DIR_SIZE)
        assert dir_a == dir_b
        assert dir_w != dir_a

        # AbortWorking restores W <- G and reclaims working-only record
        c, a, *_ = invoke_v2(g, "StorageV2_AbortWorking")
        assert not c and a == 0
        assert read_sram(g, 1, syms["sV2StorageDirectory"][1], V2_DIR_SIZE) == dir_a
        c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and de == 20


# ---------------- Test 5: Multiple Unsaved PC Operations ----------------

def test_s2c_multiple_unsaved_pc_operations():
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        model = RefOwnershipModel()
        refs = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
        for slot, ref in enumerate(refs):
            model.records[ref] = bytes(ref_encode45(make_test_mon(9000 + slot)))
            model.dir_a[slot] = ref
            model.dir_b[slot] = ref
            model.dir_w[slot] = ref
        sync_model_to_sram(g, syms, model)

        # 100 consecutive edits to the SAME Pokémon (slot 0) -> only 1 dirty record, free stays 19, 0 reclaims!
        min_free = 380
        for i in range(100):
            c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(9500 + i))
            assert not c and a == 0
            c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
            assert not c and free_de == 19
            min_free = min(min_free, free_de)
        assert min_free == 19
        assert read_wram5_u16(g, V2_RECLAIM_COUNT) == 0

        # 100 consecutive swaps/moves across all 18 boxes -> 0 allocations, free stays 19!
        rng = random.Random(202604)
        for _ in range(100):
            s1, s2 = rng.sample(range(360), 2)
            c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=s1, de=s2)
            assert not c and a == 0
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 19

        # Abort back to clean 360/360 state (free = 20), then 10 distinct edits -> free drops 20 -> 10
        invoke_v2(g, "StorageV2_AbortWorking")
        for s in range(10):
            c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=s, hl=V2_STAGE, data=make_test_mon(9700 + s))
            assert not c and a == 0
        c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
        assert not c and free_de == 10

        # Even at free == 10 (MIN_MONDB_SLACK), swaps & moves STILL succeed with 0 allocations!
        c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=0, de=359)
        assert not c and a == 0
        # 11th distinct edit refuses cleanly with V2_ERR_NEED_RECLAIM (no silent autosave)
        c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=10, hl=V2_STAGE, data=make_test_mon(9800))
        assert c and a == V2_ERR_NEED_RECLAIM


# ---------------- Test 6: 10,000+ Randomized Reference-Model & Assembly Equivalence ----------------

def test_s2c_reference_model_10000_transitions():
    # Part A: 10,000 seeded randomized transitions on the independent Python ownership model
    rng = random.Random(0x52C_10000)
    m = RefOwnershipModel()
    tag = 1
    for step in range(10_000):
        op = rng.choices(
            ["put", "release", "swap", "abort", "commit", "reclaim"],
            weights=[50, 15, 20, 4, 8, 3],
        )[0]
        if op == "put":
            slot = rng.randrange(V2_VISIBLE_SLOTS)
            packed = bytes(ref_encode45(make_test_mon(tag)))
            tag += 1
            ok, res = m.cow_put(slot, packed)
            if ok:
                assert m.free_count() >= V2_MIN_MONDB_SLACK
            else:
                assert res in (V2_ERR_NEED_RECLAIM, V2_ERR_UNAVAILABLE)
        elif op == "release":
            m.release(rng.randrange(V2_VISIBLE_SLOTS))
        elif op == "swap":
            m.swap(rng.randrange(V2_VISIBLE_SLOTS), rng.randrange(V2_VISIBLE_SLOTS))
        elif op == "abort":
            m.abort()
        elif op == "commit":
            m.commit_ping_pong()
        elif op == "reclaim":
            m.reclaim_ping_pong()
        # Invariant: every protected reference exists in records & free >= 0
        prot = m.protected_set()
        assert len(prot) <= V2_PHYSICAL_SLOTS
        for ref in prot:
            assert ref in m.records

    # Part B: 250 dense randomized transitions executed LIVE in PyBoy assembly vs RefOwnershipModel
    # including periodic SRAM allocation-map corruption fault injection!
    rng_hw = random.Random(0x52C_250)
    with Game(V2_ROM) as g:
        syms = reset_v2_state(g)
        alloc_addr = syms["sV2StorageAllocMap"][1]
        model = RefOwnershipModel()
        # Pre-seed 345 visible mons to exercise high-occupancy, overflow, and slack boundaries
        for s in range(345):
            ref = (0, s + 1) if s < 198 else (1, s - 197)
            packed = bytes(ref_encode45(make_test_mon(10000 + s)))
            model.records[ref] = packed
            model.dir_a[s] = ref
            model.dir_b[s] = ref
            model.dir_w[s] = ref
        sync_model_to_sram(g, syms, model)

        tag = 20000
        for step in range(250):
            # Every 25 steps, inject silent SRAM bitmap corruption while bit 7 stays set!
            if step % 25 == 12:
                bm = bytearray(read_sram(g, 1, alloc_addr, 48))
                bm[rng_hw.randrange(48)] ^= (1 << rng_hw.randrange(6))
                write_sram(g, 1, alloc_addr, bm)

            op = rng_hw.choices(
                ["put", "release", "swap", "abort", "commit", "reclaim"],
                weights=[45, 12, 22, 6, 10, 5],
            )[0]
            if op == "put":
                slot = rng_hw.randrange(V2_VISIBLE_SLOTS)
                mon = make_test_mon(tag)
                packed = bytes(ref_encode45(mon))
                tag += 1
                exp_ok, exp_res = model.cow_put(slot, packed)
                c, a, hl, bc, de, _ = invoke_v2(g, "StorageV2_COWPutSlot", bc=slot, hl=V2_STAGE, data=mon)
                assert (not c) == exp_ok, f"step {step} put mismatch: asm c={c} a={a}, exp={exp_ok}/{exp_res}"
                if exp_ok:
                    assert ((de >> 8) & 0xFF, de & 0xFF) == exp_res
                else:
                    assert a == exp_res
            elif op == "release":
                slot = rng_hw.randrange(V2_VISIBLE_SLOTS)
                model.release(slot)
                c, a, *_ = invoke_v2(g, "StorageV2_ReleaseWorkingSlot", bc=slot)
                assert not c and a == 0
            elif op == "swap":
                s1, s2 = rng_hw.randrange(V2_VISIBLE_SLOTS), rng_hw.randrange(V2_VISIBLE_SLOTS)
                model.swap(s1, s2)
                c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=s1, de=s2)
                assert not c and a == 0
            elif op == "abort":
                model.abort()
                c, a, *_ = invoke_v2(g, "StorageV2_AbortWorking")
                assert not c and a == 0
            elif op == "commit":
                model.commit_ping_pong()
                sync_model_to_sram(g, syms, model)
            elif op == "reclaim":
                exp_ok = model.reclaim_ping_pong()
                c, a, *_ = invoke_v2(g, "StorageV2_ReclaimPingPongSlack")
                assert (not c) == exp_ok

            # Verify exact bitmap & free-count equivalence after EVERY step!
            c, a, hl, bc, free_de, _ = invoke_v2(g, "StorageV2_CountFreeSlots")
            assert not c and free_de == model.free_count()
            assert read_sram(g, 1, alloc_addr, 48) == bytes(model.bitmap())

        # Final audit: EVERY protected physical record in G U G-1 U W matches exact expected payload!
        for ref in model.protected_set():
            bank, addr = ref_pool_phys_addr(*ref)
            assert read_sram(g, bank, addr, 45) == model.records[ref]


# ---------------- Test 7: Memory Safety, Canaries & Active VBlank Interrupts ----------------

def test_s2c_memory_safety_and_vblank_interrupts():
    # Verify exact linked SRAM ledger unchanged (32,743 / 32,768 B; 25 B free)
    syms = _parse_syms(V2_ROM.with_suffix(".sym"))
    assert syms["sV2Pool0OverflowB0End"][1] == 0xBFFB  # 5 B free
    assert syms["sV2Pool0OverflowB1End"][1] == 0xBFF0  # 16 B free
    assert syms["sV2Pool0MainEnd"][1] == 0xBFFE        # 2 B free
    assert syms["sV2Pool1MainEnd"][1] == 0xBFFE        # 2 B free
    alloc_size = syms["StorageV2_AllocEnd"][1] - syms["StorageV2_AllocStart"][1]
    assert alloc_size > 0

    with Game(V2_ROM) as g:
        reset_v2_state(g)
        # Plant WRAM5 canaries immediately before $d4a5 and after $d560
        canary_lo = bytes([0xA5] * 16)
        canary_hi = bytes([0x5A] * 16)
        write_wram5(g, V2_STAGE - 16, canary_lo)
        write_wram5(g, V2_ALLOC_STATUS + 1, canary_hi)

        # Plant WRAM2 canary across reserved 44-byte reclamation window ($d1d2..$d1fd)
        m = g.gb.memory
        m[0xFF70] = 2
        wram2_canary = bytes((i * 13 + 7) & 0xFF for i in range(44))
        m[0xD1D2:0xD1D2 + 44] = wram2_canary
        m[0xFF70] = 5

        # Exercise all S2c routines with active VBlank interrupt (ie=1) and caller in WRAM bank 3
        c, a, *_ = invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x0F, wram_bank=3, ie=1)
        assert not c and a == 0
        write_wram5(g, V2_STAGE, make_test_mon(123))
        c, a, *_ = invoke_v2(g, "StorageV2_COWPutSlot", bc=0, wram_bank=3, ie=1)
        assert not c and a == 0
        c, a, *_ = invoke_v2(g, "StorageV2_SwapWorkingSlots", bc=0, de=359, wram_bank=3, ie=1)
        assert not c and a == 0
        c, a, *_ = invoke_v2(g, "StorageV2_ReleaseWorkingSlot", bc=359, wram_bank=3, ie=1)
        assert not c and a == 0
        c, a, *_ = invoke_v2(g, "StorageV2_AbortWorking", wram_bank=3, ie=1)
        assert not c and a == 0

        # Verify all canaries intact
        assert read_wram5(g, V2_STAGE - 16, 16) == canary_lo
        assert read_wram5(g, V2_ALLOC_STATUS + 1, 16) == canary_hi
        m[0xFF70] = 2
        assert bytes(m[0xD1D2:0xD1D2 + 44]) == wram2_canary
        m[0xFF70] = 5


# ---------------- Test 8: Controlled 3-Repeat CGB Double-Speed Benchmarks ----------------

def test_s2c_benchmarks_vs_m9():
    reps = 3
    results: dict[str, list[int]] = {}

    def record(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = reset_v2_state(g)
            alloc_addr = syms["sV2StorageAllocMap"][1]

            # 1. BuildAllocationMap at 0, 160, 320, 360 visible mons
            for count in (0, 160, 320, 360):
                model = RefOwnershipModel()
                for s in range(count):
                    ref = (0, s + 1) if s < 198 else (1, s - 197)
                    model.dir_a[s] = ref
                    model.dir_b[s] = ref
                    model.dir_w[s] = ref
                write_sram(g, 0, syms["sV2CoreImageBDirectory"][1], ref_encode_dir(model.dir_b))
                write_sram(g, 1, syms["sV2CoreImageADirectory"][1], ref_encode_dir(model.dir_a))
                write_sram(g, 1, syms["sV2StorageDirectory"][1], ref_encode_dir(model.dir_w))
                c, a, hl, bc, de, cyc = invoke_v2(
                    g, "StorageV2_BuildAllocationMap", a=0x0F, double_speed=True
                )
                assert not c
                record(f"V2_BuildAllocMap_{count}mon", cyc)

            # 2. VerifyOrRebuildAllocMap: cache hit vs corrupt auto-rebuild at 360 mons
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyOrRebuildAllocMap", double_speed=True)
            assert not c
            record("V2_VerifyCache_Hit", cyc)

            write_sram(g, 1, alloc_addr, bytes(48))  # corrupt while bit 7 set
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_VerifyOrRebuildAllocMap", double_speed=True)
            assert not c
            record("V2_VerifyCache_CorruptRebuild360", cyc)

            # 3. Cached ReserveCOWEntry: Pool 0 normal (0 mons), B0 overflow (182 mons),
            #    B1 overflow (188 mons), cross-pool Pool 1 (198 mons)
            for label, n_p0 in (
                ("V2_Reserve_Pool0_Slot1", 0),
                ("V2_Reserve_Pool0_OvB0_183", 182),
                ("V2_Reserve_Pool0_OvB1_189", 188),
                ("V2_Reserve_CrossPool1_Slot1", 198),
            ):
                model = RefOwnershipModel()
                for s in range(n_p0):
                    ref = (0, s + 1)
                    model.dir_a[s] = ref
                    model.dir_b[s] = ref
                    model.dir_w[s] = ref
                sync_model_to_sram(g, syms, model)
                c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ReserveCOWEntry", double_speed=True)
                assert not c
                record(label, cyc)
                invoke_v2(g, "StorageV2_ReleaseCOWReservation", double_speed=True)

            # 4. Full COWPutSlot, ReleaseWorkingSlot, SwapWorkingSlots, AbortWorking, ReclaimPingPongSlack
            model = RefOwnershipModel()
            refs = [(0, e) for e in range(1, 199)] + [(1, e) for e in range(1, 163)]
            for s, ref in enumerate(refs):
                model.dir_a[s] = ref
                model.dir_b[s] = ref
                model.dir_w[s] = ref
            sync_model_to_sram(g, syms, model)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_COWPutSlot", bc=0, hl=V2_STAGE, data=make_test_mon(555), double_speed=True
            )
            assert not c
            record("V2_COWPutSlot_360mon", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_SwapWorkingSlots", bc=0, de=359, double_speed=True
            )
            assert not c
            record("V2_SwapWorkingSlots_360mon", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReleaseWorkingSlot", bc=0, double_speed=True
            )
            assert not c
            record("V2_ReleaseWorkingSlot_360mon", cyc)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_AbortWorking", double_speed=True)
            assert not c
            record("V2_AbortWorking_360mon", cyc)

            # Unmirrored ping-pong reclaim
            model.mirrored = False
            sync_model_to_sram(g, syms, model)
            c, a, hl, bc, de, cyc = invoke_v2(
                g, "StorageV2_ReclaimPingPongSlack", double_speed=True
            )
            assert not c
            record("V2_ReclaimPingPongSlack_360mon", cyc)

        # M9 baseline comparison in tests/storage/storage.gbc
        with Game(V1_ROM) as g1:
            m1 = g1.gb.memory
            m1[0x0000] = 0x0A
            m1[0x4000] = 1
            m1[0xB84E:0xB84E + 528] = bytes(528)
            c, a, hl, bc, de, cyc = invoke_v2(
                g1, "StorageCheckReferences", hl=0xB84E, sram_bank=1, double_speed=True
            )
            assert not c
            record("M9_CheckReferences_0mon", cyc)
            # M9 StorageReserveCOWEntry (0 mons)
            m1[0xFF70] = 2
            m1[0xD1D2:0xD1D2 + 44] = bytes(44)
            m1[0xFF70] = 5
            m1[0xD560] = 0x83
            c, a, hl, bc, de, cyc = invoke_v2(
                g1, "StorageReserveCOWEntry", sram_bank=1, double_speed=True
            )
            assert not c
            record("M9_ReserveCOWEntry_0mon", cyc)

    print("\n=== S2c CGB Double-Speed Benchmarks (3 reps; 140,448 cyc/frame) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:34s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
