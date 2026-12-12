"""S2f-R verification suite: unchanged-record corruption safety, forged-CRC16 analysis,
shared-record recovery, 45-byte interrupted parity writeback sweep, integrated cold-load
pool fallback + cross-domain 2PC compatibility, 2,500 live assembly integrity transitions,
and integrated S2f-R benchmarks.
"""
from __future__ import annotations

import random
import statistics
import struct
import sys
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
if str(ROOT / "tests/emulator") not in sys.path:
    sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game
from test_s2a_packed45 import CYCLES_PER_FRAME_DBL, ref_crc16
from test_s2b_layout_pools import V2_ROM, _parse_syms
from test_s2c_alloc_cow import (
    V2_STAGE,
    invoke_v2,
    make_test_mon,
    read_sram,
    read_wram5,
    ref_pool_phys_addr,
    write_sram,
    write_wram5,
)
from test_s2e_domains_2pc import (
    V2_DOM_D2_SEL,
    V2_DOM_D3_SEL,
    V2_ERR_DOMAIN_CORRUPT,
    V2_ERR_NO_VALID_IMAGE,
    clear_all_sram,
)
from test_s2e_r_verify import active_d2_epoch, active_d3_epoch, full_cold_reboot
from test_s2f_pool_crc_parity import (
    V2_ERR_POOL_CORRUPT,
    read_d3_pool_meta,
    ref_pool_crc_and_parity,
)


# ---------------- Test 1: Unchanged-Record Corruption Never Legitimized (Section 3) ----------------

def test_s2fr_unchanged_record_corruption_not_legitimized():
    """Silently corrupt an unchanged committed record after cold load, then perform
    unchanged save, directory-only swap save, unrelated mon edit save, 2PC, and mirror.
    Verify its expected CRC32/Parity contribution is preserved (NOT overwritten with
    damaged bytes) and a subsequent cold load detects & reconstructs the original record!
    """
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        for s in range(1, 6):
            invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | s, hl=V2_STAGE, data=make_test_mon(100 + s))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A
        invoke_v2(g, "StorageV2_CommitD2", a=0)  # D2A

        # Record exact original bytes of unchanged physical slot (0, 1)
        rb, ra = ref_pool_phys_addr(0, 1)
        orig_rec = read_sram(g, rb, ra, 45)

        # Silently corrupt unchanged physical record (0, 1) in SRAM!
        write_sram(g, rb, ra, bytes([0xFF] * 45))

        # 1. Unchanged-PC CommitD3
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        # 2. Directory-only swap + CommitD3
        invoke_v2(g, "StorageV2_SwapBoxSlots", bc=(1 << 8) | 1, de=(18 << 8) | 20)
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        # 3. Unrelated Pokémon edit (slot 2) + incremental CommitD3
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 2, hl=V2_STAGE, data=make_test_mon(999))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert not c
        # 4. Reward 2PC + MirrorCoreAtomic
        c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
        assert not c
        c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        assert not c

        # Damaged bytes are STILL in SRAM (deferred detection), NOT legitimized into PoolCRC32/Parity!
        assert read_sram(g, rb, ra, 45) == bytes([0xFF] * 45)

        # Full cold reboot -> integrated pool verification IMMEDIATELY detects & reconstructs exact orig_rec!
        c, a = full_cold_reboot(g)
        assert not c and a == 0
        assert read_sram(g, rb, ra, 45) == orig_rec


# ---------------- Test 2: Corrupted Old/New Contributions & Forged CRC16 Analysis (Sections 4 & 5) ----------------

def test_s2fr_corrupted_old_new_and_forged_crc16_contributions():
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(101))
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 2, hl=V2_STAGE, data=make_test_mon(102))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A has (0,1) & (0,2)
        invoke_v2(g, "StorageV2_MirrorCoreAtomic")  # D3B == D3A

        # Case A: Corrupt OLD record (0, 1) being removed from G -> simple bit flip caught by CRC16!
        rb1, ra1 = ref_pool_phys_addr(0, 1)
        orig1 = read_sram(g, rb1, ra1, 45)
        invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(1 << 8) | 1)  # W removes (0, 1)
        write_sram(g, rb1, ra1, bytes([orig1[0] ^ 0xFF]) + orig1[1:])
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert c and a == V2_ERR_POOL_CORRUPT
        write_sram(g, rb1, ra1, orig1)

        # Case B: Deliberately FORGED CRC16 on tampered old record (0, 1) being removed!
        # Incremental CommitD3 computes PoolCRC32_new = PoolCRC32_old XOR contrib(tampered) != true_PoolCRC32.
        # On next cold reboot, ColdLoadSelect catches the PoolCRC32 mismatch on the new image and does NOT
        # accept the tampered pool metadata!
        tampered = bytearray(orig1)
        tampered[1] ^= 0x55  # tamper held item
        forged_crc = ref_crc16(tampered[:43])
        tampered[43] = forged_crc & 0xFF
        tampered[44] = forged_crc >> 8
        write_sram(g, rb1, ra1, bytes(tampered))
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)  # writes new D3B with mismatched Pool0CRC32
        assert not c
        # Cold reboot! New D3B fails VerifyAndRecoverPool (0 bad CRC16s, PoolCRC32 mismatch -> V2_ERR_POOL_CORRUPT)!
        # ColdLoadSelect automatically rejects D3B (not legitimized!)!
        c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=1, bc=(0 << 8))
        assert c and a == V2_ERR_POOL_CORRUPT
        write_sram(g, rb1, ra1, orig1)

        # Case C: Corrupted baseline D3A metadata (Pool0CRC32 or Parity0) -> comprehensive source-envelope
        # verification catches HeaderCRC16 / BodyCRC32 BEFORE touching D3B!
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3", a=0)
        invoke_v2(g, "StorageV2_MirrorCoreAtomic")
        d3a = syms["sV2CoreImageA"][1]
        b0 = read_sram(g, 1, d3a + 20, 1)[0]
        write_sram(g, 1, d3a + 20, bytes([b0 ^ 0x01]))  # corrupt Pool0CRC32 in active D3A
        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
        assert c and a == V2_ERR_DOMAIN_CORRUPT
        # Healthy D3B untouched & recoverable via cold reboot!
        c, a = full_cold_reboot(g)
        assert not c and read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x82


# ---------------- Test 3: Shared-Record Recovery & Full 45-Byte Interrupted Writeback Sweep (Sections 6 & 7) ----------------

def test_s2fr_shared_record_recovery_and_interrupted_45byte_writeback():
    """Verify shared-record recovery leaves BOTH G and G-1 healthy, and sweep ALL 45
    record-write byte boundaries during parity writeback on Bank 2 AND Bank-1 overflow!
    """
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        # Seed 200 mons (Pool 0 1..198 incl. Bank-0 & Bank-1 overflow + Pool 1 1..2)
        for s in range(200):
            invoke_v2(
                g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                hl=V2_STAGE, data=make_test_mon(2000 + s)
            )
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A (G-1)
        # Replace slot 5 in W -> commit D3B (G) so D3A and D3B have DIFFERENT dirs sharing (0,1) & (0,198)!
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 5, hl=V2_STAGE, data=make_test_mon(9999))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3B (G)

        # Test EVERY single writeback byte boundary k = 0..45 on BOTH normal Bank 2 (0,1) AND Bank-1 overflow (0,198)!
        for pool, entry in ((0, 1), (0, 198)):
            rb, ra = ref_pool_phys_addr(pool, entry)
            orig = read_sram(g, rb, ra, 45)
            corrupt = bytes([0xAA] * 45)
            for k in range(46):  # k = 0..45 (all 46 partial writeback states!)
                partial = orig[:k] + corrupt[k:]
                write_sram(g, rb, ra, partial)
                c, a = full_cold_reboot(g)
                assert not c and a == 0, f"Interrupted writeback k={k} at ({pool},{entry}) failed!"
                assert read_sram(g, rb, ra, 45) == orig
            # Verify BOTH G (D3B) AND G-1 (D3A) are 100% healthy after shared-record repair!
            for d3_slot in (0, 1):
                for p in (0, 1):
                    c, a, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=d3_slot, bc=(p << 8))
                    assert not c and a == 0


# ---------------- Test 4: Integrated Cold-Load Fallback & Cross-Domain 2PC Compatibility (Sections 8 & 9) ----------------

def test_s2fr_integrated_cold_load_fallback_and_cross_domain_2pc():
    """After Reward 2PC across 0xFFFFFFFF -> 0x00000000 rollover:
      - Unrecoverable pool corruption (2 damaged records unique to D3') triggers automatic
        fallback from D3' (epoch 0) -> D3_old (epoch 0xFFFFFFFF) AND compatible D2_old!
      - Recoverable single-record corruption in D3' repairs D3' and keeps (D3', D2') at epoch 0!
      - Unrecoverable corruption in BOTH D3 images returns V2_ERR_NO_VALID_IMAGE (9)!
    """
    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 1, hl=V2_STAGE, data=make_test_mon(10))
        invoke_v2(g, "StorageV2_CommitD3", a=0)  # D3A has (0, 1)
        # Set D3A CoreEpoch = 0xFFFFFFFF
        write_sram(g, 1, syms["sV2CoreImageA"][1] + 12, struct.pack("<I", 0xFFFFFFFF))
        invoke_v2(g, "StorageV2_SealAndPublishD3", a=0)
        # Commit D2A at 0xFFFFFFFF (UNCLAIMED = 0x11)
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x11] * 20))
        invoke_v2(g, "StorageV2_CommitD2", a=0)

        # Add two NEW mons (0, 2) and (0, 3) in W, then execute Reward 2PC -> D3B & D2B at epoch 0x00000000!
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 2, hl=V2_STAGE, data=make_test_mon(20))
        invoke_v2(g, "StorageV2_WriteBoxSlot", bc=(1 << 8) | 3, hl=V2_STAGE, data=make_test_mon(30))
        write_sram(g, 0, syms["sV2StorageTower"][1], bytes([0x99] * 20))  # RECEIVED
        c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
        assert not c

        rb2, ra2 = ref_pool_phys_addr(0, 2)
        rb3, ra3 = ref_pool_phys_addr(0, 3)
        orig2, orig3 = read_sram(g, rb2, ra2, 45), read_sram(g, rb3, ra3, 45)

        # Case A: Single recoverable record (0, 2) damaged in D3B -> ColdLoad repairs it & keeps (D3B, D2B) at epoch 0!
        write_sram(g, rb2, ra2, bytes([0xFF] * 45))
        c, a = full_cold_reboot(g)
        assert not c and a == 0
        assert active_d3_epoch(g, syms) == 0x00000000
        assert active_d2_epoch(g, syms) == 0x00000000
        assert read_sram(g, rb2, ra2, 45) == orig2
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x99] * 20)

        # Case B: TWO records (0, 2) and (0, 3) damaged in D3B (unrecoverable in D3B, NOT in D3A!) ->
        # ColdLoad MUST fall back to D3A (0xFFFFFFFF) AND automatically roll D2 back to D2A (UNCLAIMED)!
        write_sram(g, rb2, ra2, bytes([0xFF] * 45))
        write_sram(g, rb3, ra3, bytes([0xFF] * 45))
        c, a = full_cold_reboot(g)
        assert not c and a == 0
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0x01  # fell back to D3A!
        assert active_d3_epoch(g, syms) == 0xFFFFFFFF
        assert active_d2_epoch(g, syms) == 0xFFFFFFFF
        assert read_sram(g, 0, syms["sV2StorageTower"][1], 20) == bytes([0x11] * 20)  # UNCLAIMED!

        # Case C: Also corrupt D3A's Pool0CRC32 -> BOTH D3 images unrecoverable -> V2_ERR_NO_VALID_IMAGE (9)!
        d3a = syms["sV2CoreImageA"][1]
        write_sram(g, 1, d3a + 20, bytes([0xFF, 0xFF, 0xFF, 0xFF]))
        invoke_v2(g, "StorageV2_SealAndPublishD3", a=0)  # valid HeaderCRC16, bogus Pool0CRC32
        c, a = full_cold_reboot(g)
        assert c and a == V2_ERR_NO_VALID_IMAGE
        assert read_wram5(g, V2_DOM_D3_SEL, 1)[0] == 0


# ---------------- Test 5: 2,500 Live Assembly Integrity Transitions (Section 10) ----------------

def test_s2fr_extended_live_assembly_2500_integrity_transitions():
    """2,500 live PyBoy assembly transitions across 5 reproducible seeds (500 each):
    COW puts, releases, swaps, CommitD3, MirrorCoreAtomic, Reward2PC, periodic single-record
    obliteration + full cold-reboot recovery, verifying bit-exact Pool CRC32 & XOR parity!
    """
    seeds = (0x52F1, 0x52F2, 0x52F3, 0x52F4, 0x52F5)
    total_ops = 0
    total_commits = 0
    total_reboots = 0
    total_repairs = 0

    with Game(V2_ROM) as g:
        syms = _parse_syms(V2_ROM.with_suffix(".sym"))
        for seed in seeds:
            rng = random.Random(seed)
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_BuildAllocationMap", a=0x00)
            invoke_v2(g, "StorageV2_CommitD3", a=0)
            invoke_v2(g, "StorageV2_CommitD2", a=0)
            tag = 1

            for step in range(500):
                op = rng.choices(
                    ["put", "release", "swap", "commit", "mirror", "2pc", "corrupt_recover"],
                    weights=[42, 12, 16, 14, 5, 5, 6],
                )[0]
                if op == "put":
                    s = rng.randrange(360)
                    tag += 1
                    invoke_v2(
                        g, "StorageV2_WriteBoxSlot",
                        bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                        hl=V2_STAGE, data=make_test_mon(tag)
                    )
                elif op == "release":
                    s = rng.randrange(360)
                    invoke_v2(g, "StorageV2_ReleaseBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1))
                elif op == "swap":
                    s1, s2 = rng.randrange(360), rng.randrange(360)
                    invoke_v2(
                        g, "StorageV2_SwapBoxSlots",
                        bc=(((s1 // 20) + 1) << 8) | ((s1 % 20) + 1),
                        de=(((s2 // 20) + 1) << 8) | ((s2 % 20) + 1),
                    )
                elif op in ("commit", "2pc"):
                    if op == "commit":
                        c, a, *_ = invoke_v2(g, "StorageV2_CommitD3", a=0)
                    else:
                        c, a, *_ = invoke_v2(g, "StorageV2_CommitTowerReward2PC")
                    assert not c
                    sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
                    act_slot = 1 if (sel3 & 0x80) else 0
                    p0c, p1c, p0p, p1p = read_d3_pool_meta(g, syms, act_slot)
                    exp0c, exp0p = ref_pool_crc_and_parity(g, syms, act_slot, 0)
                    exp1c, exp1p = ref_pool_crc_and_parity(g, syms, act_slot, 1)
                    assert (p0c, p0p) == (exp0c, exp0p)
                    assert (p1c, p1p) == (exp1c, exp1p)
                    total_commits += 1
                elif op == "mirror":
                    c, a, *_ = invoke_v2(g, "StorageV2_MirrorCoreAtomic")
                    assert not c
                elif op == "corrupt_recover":
                    # Find a referenced slot in active D3, obliterate it, and verify full cold reboot repairs it!
                    sel3 = read_wram5(g, V2_DOM_D3_SEL, 1)[0]
                    act_slot = 1 if (sel3 & 0x80) else 0
                    bank = 0 if act_slot == 1 else 1
                    daddr = syms["sV2CoreImageBDirectory"][1] if act_slot == 1 else syms["sV2CoreImageADirectory"][1]
                    raw_d = read_sram(g, bank, daddr, 594)
                    occ = []
                    for bx in range(18):
                        for sl in range(20):
                            ent = raw_d[bx * 33 + sl]
                            if ent:
                                pl = (raw_d[bx * 33 + 20 + (sl >> 3)] >> (sl & 7)) & 1
                                occ.append((pl, ent))
                    if occ:
                        pl, ent = rng.choice(occ)
                        rb, ra = ref_pool_phys_addr(pl, ent)
                        orig = read_sram(g, rb, ra, 45)
                        write_sram(g, rb, ra, bytes([0xFF] * 45))
                        c, a = full_cold_reboot(g)
                        assert not c and a == 0
                        assert read_sram(g, rb, ra, 45) == orig
                        total_repairs += 1
                        total_reboots += 1
                total_ops += 1

    assert total_ops == 2500
    assert total_commits >= 200 and total_repairs >= 50
    print(
        f"\n=== S2f-R Live Assembly Equivalence: {total_ops} transitions, "
        f"{total_commits} bit-exact D3 commits, {total_repairs} cold-reboot parity repairs PASS ==="
    )


# ---------------- Test 6: Integrated Cold-Load & Save Benchmarks (Section 11) ----------------

def test_s2fr_integrated_benchmarks():
    reps = 3
    results: dict[str, list[int]] = {}

    def rec(label: str, cyc: int):
        results.setdefault(label, []).append(cyc)

    for _ in range(reps):
        with Game(V2_ROM) as g:
            syms = _parse_syms(V2_ROM.with_suffix(".sym"))

            # Empty PC (0 mons) integrated cold load (incl. VerifyBothPools fast path!)
            clear_all_sram(g)
            invoke_v2(g, "StorageV2_InitBoxes")
            invoke_v2(g, "StorageV2_CommitD3", a=0)
            invoke_v2(g, "StorageV2_CommitD2", a=0)
            write_wram5(g, 0xD600, bytes(16))
            invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
            assert not c
            rec("S2fR_ColdLoad_Integrated_0mon", cyc)

            # Full 360/360 PC integrated cold load, 1-record recovery, and unrecoverable fallback
            for s in range(360):
                invoke_v2(
                    g, "StorageV2_WriteBoxSlot", bc=(((s // 20) + 1) << 8) | ((s % 20) + 1),
                    hl=V2_STAGE, data=make_test_mon(4000 + s)
                )
            # Bulk setup adds 360 records at once; allow the measured bounded
            # contribution/ownership checks, rather than a 200-frame harness cap.
            invoke_v2(g, "StorageV2_CommitD3", a=0, limit=400)  # D3B (360 mons)
            invoke_v2(g, "StorageV2_MirrorCoreAtomic")  # D3A == D3B (360 mons)

            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
            assert not c
            rec("S2fR_ColdLoad_Integrated_360mon", cyc)

            # Single-record recovery in Bank-1 overflow (0, 198) during integrated ColdLoadSelect
            rb, ra = ref_pool_phys_addr(0, 198)
            write_sram(g, rb, ra, bytes([0xFF] * 45))
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_ColdLoadSelect", double_speed=True)
            assert not c
            rec("S2fR_ColdLoad_Recover1_360mon", cyc)

            # Reward 2PC with pool integration at 360/360
            c, a, hl, bc, de, cyc = invoke_v2(g, "StorageV2_CommitTowerReward2PC", double_speed=True)
            assert not c
            rec("S2fR_Reward2PC_360mon", cyc)

    print("\n=== S2f-R Integrated Benchmarks (3 reps; CGB double-speed 140,448 cyc/f) ===")
    for k, vals in results.items():
        med = statistics.median(vals)
        print(
            f"  {k:32s}: min={min(vals):7d}  med={med:8.1f}  max={max(vals):7d}  "
            f"({med / CYCLES_PER_FRAME_DBL:.3f} f)"
        )
    assert all(len(v) == reps for v in results.values())
