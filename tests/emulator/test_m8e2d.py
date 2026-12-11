"""M8e-2d: Integrated production ping-pong A/B storage verification suite.

Exercises the actual production ROM (johtofrontier.gbc) and movedev ROM
(johtofrontier_movedev.gbc) with genuine cold boots from 32 KiB persistent SRAM
(fresh Game instances, zero retained WRAM).
"""
import struct
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game, PRODUCTION, ROOT
from opening import reach_town
from benchmark_storage import call_measured, store_slot, PC_SLOTS

MOVEDEV = ROOT / "johtofrontier_movedev.gbc"


def dump_sram(g):
    """Return exact 32 KiB cartridge SRAM across banks 0..3."""
    return b"".join(
        bytes(g.gb.memory[bank, 0xA000:0xBFFF]) + bytes([g.gb.memory[bank, 0xBFFF]])
        for bank in range(4)
    )


def img_base(bank):
    return 0xA000 if bank == 1 else 0xA600


def img_gen(g, bank):
    base = img_base(bank)
    return int.from_bytes(bytes(g.gb.memory[bank, base + 8 + i] for i in range(4)), "little")


def img_marker(g, bank):
    return g.gb.memory[bank, img_base(bank) + 0x1F]


def call_storage_raw(g, entry_name, bc=0):
    """Call a StorageProd* far routine directly, returning (carry, a_reg)."""
    bank, addr = g.symbol(entry_name)
    code_addr = 0xDF80
    # ld bc, bc; call FarCall (or bankswitch + call) -> use call_measured pattern via ROM0 FarCall
    # Simpler: use FarCall in home with a=bank, hl=addr
    fc_bank, fc_addr = g.symbol("FarCall")
    # Save state is clean in overworld; run small stub in unused WRAM0? Better: reuse call_measured's stub!
    raise NotImplementedError


def call_prod_status(g, entry_name, bc=None, hook_fn=None, hook_sym=None, hook_offset=0):
    """Call a StorageProd* entry via call_measured, returning (ok, metrics_or_none)."""
    if hook_sym is not None and hook_fn is not None:
        hb, ha = g.symbol(hook_sym)
        g.gb.hook_register(hb, ha + hook_offset, hook_fn, None)
    try:
        try:
            m = call_measured(g, entry_name)
            return True, m
        except AssertionError:
            return False, None
    finally:
        if hook_sym is not None and hook_fn is not None:
            g.gb.hook_deregister(hb, ha + hook_offset)


def cold_boot_load(sram_bytes, rom=PRODUCTION):
    """Genuine cold boot: fresh Game(rom, ram=sram_bytes), zero retained WRAM."""
    with Game(rom, ram=sram_bytes) as g:
        g.tick(90)
        ok, m = call_prod_status(g, "StorageProdLoad")
        if not ok:
            return False, None
        bMoney, wMoney = g.symbol("wMoney")
        bOpt, wOptions = g.symbol("wOptions")
        bBT, sBTState = g.symbol("sBattleTowerChallengeState")
        _, wSessBank = g.symbol("wStorageSessionBank")
        _, wSessFlags = g.symbol("wStorageSessionFlags")
        bHP, wPartyMon1HP = g.symbol("wPartyMon1HP")
        bExp, wPartyMon1Exp = g.symbol("wPartyMon1Exp")
        state = {
            "money2": g.gb.memory[bMoney, wMoney + 2],
            "options0": g.gb.memory[bOpt, wOptions],
            "bt_state": g.gb.memory[bBT, sBTState],
            "sess_bank": g.gb.memory[5, wSessBank],
            "sess_flags": g.gb.memory[5, wSessFlags],
            "gen_a": img_gen(g, 1),
            "gen_b": img_gen(g, 0),
            "marker_a": img_marker(g, 1),
            "marker_b": img_marker(g, 0),
            "party_hp": bytes(g.gb.memory[bHP, wPartyMon1HP + i] for i in range(2)),
            "party_exp": bytes(g.gb.memory[bExp, wPartyMon1Exp + i] for i in range(3)),
            "dir_slot0": (g.gb.memory[1, 0xB84E], g.gb.memory[1, 0xB84E + 20] & 1),
            "sram": dump_sram(g),
        }
        # Also read slot 0 raw record if occupied
        ent, pool = state["dir_slot0"]
        if ent:
            rec_addr = 0xA000 + (ent - 1) * 47
            state["slot0_rec"] = bytes(g.gb.memory[2 + pool, rec_addr + i] for i in range(47))
        else:
            state["slot0_rec"] = None
        return True, state


def snapshot_at_hook(g, entry_name, hook_sym, offset=0, hit_number=1):
    """Run entry_name and capture exact 32 KiB SRAM at the Nth hit of hook_sym+offset."""
    hb, ha = g.symbol(hook_sym)
    hits = [0]
    snap = [None]

    def on_hit(_):
        hits[0] += 1
        if hits[0] == hit_number:
            snap[0] = dump_sram(g)

    g.gb.hook_register(hb, ha + offset, on_hit, None)
    try:
        call_measured(g, entry_name)
    finally:
        g.gb.hook_deregister(hb, ha + offset)
    assert snap[0] is not None, f"Hook {hook_sym}+{offset} (hit {hit_number}) did not fire during {entry_name}"
    return snap[0]


def make_town_save(g):
    """Reach town and perform initial full save (A & B mirrored at gen 0)."""
    reach_town(g)
    _, wSaveExists = g.symbol("wSaveFileExists")
    call_measured(g, "StorageProdSaveFull")
    g.gb.memory[wSaveExists] = 1
    return dump_sram(g)


def _boot_to_overworld_with_sram(sram_bytes, rom=PRODUCTION):
    """Open a fresh Game with sram_bytes, reach overworld state via StorageProdLoad."""
    g = Game(rom, ram=sram_bytes)
    g.tick(90)
    call_measured(g, "StorageProdLoad")
    _, wSaveExists = g.symbol("wSaveFileExists")
    g.gb.memory[wSaveExists] = 1
    return g


# ---------------------------------------------------------------------------
# Section 3: Production Transaction Interruption Matrix (A->B and B->A)
# ---------------------------------------------------------------------------

def test_production_interruption_matrix_a_to_b_and_b_to_a():
    """Snapshot real production SRAM at all 13 transaction boundaries in both A->B and B->A
    directions across manual, options, Tower/Factory, combined, PC-edit, and auto-mirror saves,
    then cold-boot a fresh Game from each snapshot and verify exact generation recovery."""
    with Game() as g:
        base_sram = make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))

    # Build a base state with 1 PC mon in slot 0 so PC-modifying saves have a clean baseline.
    with _boot_to_overworld_with_sram(base_sram) as g:
        bMoney, wMoney = g.symbol("wMoney")
        bOpt, wOptions = g.symbol("wOptions")
        bBT, sBTState = g.symbol("sBattleTowerChallengeState")
        g.gb.memory[bMoney, wMoney + 2] = 0x11
        g.gb.memory[bOpt, wOptions] = 0x01
        g.gb.memory[bBT, sBTState] = 0x00
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=1)
        call_measured(g, "StorageProdSaveFull")  # gen 1 in Bank 0 (B)
        # Do one more save so gen 2 is in Bank 1 (A) -> next save is A->B!
        g.gb.memory[1, wMoney + 2] = 0x22
        call_measured(g, "StorageProdSaveFull")  # gen 2 in Bank 1 (A)
        sram_a_newest = dump_sram(g)

        # Advance one more save so gen 3 is in Bank 0 (B) -> next save is B->A!
        g.gb.memory[1, wMoney + 2] = 0x33
        call_measured(g, "StorageProdSaveFull")  # gen 3 in Bank 0 (B)
        sram_b_newest = dump_sram(g)

    # Test representative interruption points for each transaction type in BOTH directions.
    tx_cases = [
        # (name, entry, mutate_fn, check_field, old_val, new_val, boundaries)
        (
            "manual",
            "StorageProdSaveFull",
            lambda g: g.gb.memory.__setitem__((1, g.symbol("wMoney")[1] + 2), 0x77),
            "money2",
            None,
            0x77,
            [
                ("StorageCopySelectedToDraft.invalidate", 0, 1, False),
                ("StorageCopySelectedToDraft.invalidate", 1, 1, False),
                ("StorageCopySelectedToDraft.write", 0, 50, False),
                ("StorageCaptureWorking", 0, 1, False),
                ("StorageSealDraft.full_body_crc", 0, 1, False),
                ("StorageSealDraft.write_body_crc", 0, 1, False),
                ("StorageSealDraft.write_guard", 0, 1, False),
                ("StorageCommitDraft.commit", 0, 1, False),
                ("StorageCommitDraft.commit", 1, 1, True),
                ("StorageBuildAdmittedAllocationMap", 0, 1, True),
                ("StorageSessionRecordBank", 0, 1, True),
            ],
        ),
        (
            "options",
            "StorageProdSaveOptions",
            lambda g: g.gb.memory.__setitem__(g.symbol("wOptions"), 0x05),
            "options0",
            0x01,
            0x05,
            [
                ("StorageCopySelectedToDraft.invalidate", 1, 1, False),
                ("StorageCaptureOptions.write_options", 0, 1, False),
                ("StorageVerifyOptionsSpans", 0, 1, False),
                ("StorageCRC32DraftSpanXor", 0, 1, False),
                ("StorageCommitDraft.commit", 0, 1, False),
                ("StorageCommitDraft.commit", 1, 1, True),
            ],
        ),
        (
            "tower_factory",
            "StorageProdSaveTowerFactory",
            lambda g: g.gb.memory.__setitem__((1, g.symbol("sBattleTowerChallengeState")[1]), 0x02),
            "bt_state",
            0x00,
            0x02,
            [
                ("StorageCopySelectedToDraft.invalidate", 1, 1, False),
                ("StorageVerifyTowerFactorySpans", 0, 1, False),
                ("StorageCRC32DraftSpanXor", 0, 1, False),
                ("StorageCommitDraft.commit", 0, 1, False),
                ("StorageCommitDraft.commit", 1, 1, True),
            ],
        ),
        (
            "combined_tf_options",
            "StorageProdSaveTowerFactoryOptions",
            lambda g: (
                g.gb.memory.__setitem__(g.symbol("wOptions"), 0x06),
                g.gb.memory.__setitem__((1, g.symbol("sBattleTowerChallengeState")[1]), 0x01),
            ),
            "bt_state",
            0x00,
            0x01,
            [
                ("StorageVerifyTowerFactorySpans", 0, 1, False),
                ("StorageVerifyOptionsSpans", 0, 1, False),
                ("StorageCommitDraft.commit", 0, 1, False),
                ("StorageCommitDraft.commit", 1, 1, True),
            ],
        ),
        (
            "pc_edit",
            "StorageProdSaveFull",
            lambda g: (
                g.gb.memory.__setitem__((1, g.symbol("wMoney")[1] + 2), 0x88),
                store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=9),
            ),
            "money2",
            None,
            0x88,
            [
                ("StorageCopySelectedToDraft.write", 0, 50, False),
                ("StorageSealDraft.full_body_crc", 0, 1, False),
                ("StorageCommitDraft.commit", 0, 1, False),
                ("StorageCommitDraft.commit", 1, 1, True),
            ],
        ),
    ]

    for dir_name, start_sram, expected_old_money in [
        ("A->B", sram_a_newest, 0x22),
        ("B->A", sram_b_newest, 0x33),
    ]:
        for case_name, entry, mutate_fn, field, old_val, new_val, boundaries in tx_cases:
            exp_old = expected_old_money if old_val is None else old_val
            for hook_sym, offset, hit_n, post_commit in boundaries:
                with _boot_to_overworld_with_sram(start_sram) as g:
                    mutate_fn(g)
                    snap = snapshot_at_hook(g, entry, hook_sym, offset=offset, hit_number=hit_n)
                ok, st = cold_boot_load(snap)
                assert ok, f"Cold boot failed for {dir_name} {case_name} @ {hook_sym}+{offset}"
                expected = new_val if post_commit else exp_old
                assert st[field] == expected, (
                    f"{dir_name} {case_name} @ {hook_sym}+{offset}: "
                    f"expected {field}={expected:#x}, got {st[field]:#x}"
                )
                if case_name == "combined_tf_options":
                    exp_opt = 0x06 if post_commit else 0x01
                    assert st["options0"] == exp_opt, "Hybrid state detected in combined save!"

    # Also test auto-mirror fallback interruption boundaries (prepare, mid-copy, before $a5, after $a5).
    with _boot_to_overworld_with_sram(base_sram) as g:
        for i in range(320):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=0)
        g.gb.memory[1, g.symbol("wMoney")[1] + 2] = 0x41
        call_measured(g, "StorageProdSaveFull")
        full_pc_sram = dump_sram(g)

    for hook_sym, offset, hit_n in [
        ("StorageMirrorVerifiedImage.invalidate", 0, 1),
        ("StorageMirrorVerifiedImage.write", 0, 50),
        ("StorageMirrorVerifiedImage.commit", 0, 1),
        ("StorageMirrorVerifiedImage.commit", 1, 1),
    ]:
        with _boot_to_overworld_with_sram(full_pc_sram) as g:
            for i in range(15):
                box, slot = PC_SLOTS[i]
                store_slot(g, template, box, slot, i, salt=5)
            g.gb.memory[1, g.symbol("wMoney")[1] + 2] = 0x42
            snap = snapshot_at_hook(g, "StorageProdSaveFull", hook_sym, offset=offset, hit_number=hit_n)
        ok, st = cold_boot_load(snap)
        assert ok and st["money2"] == 0x42, f"Auto-mirror interruption @ {hook_sym}+{offset} lost G+1!"


# ---------------------------------------------------------------------------
# Section 4 & 5: Four-Root Allocation Pressure & Auto-Mirror Boundaries
# ---------------------------------------------------------------------------

def test_four_root_allocation_pressure_and_pre_alloc_mirror():
    """Exact Section 4 full-PC sequence:
    1. 320 Pokemon, 28 spare.
    2. Modify 13 distinct records (free = 15).
    3. Commit -> no auto-mirror (15 > 14), ping-pong retained.
    4. Modify additional distinct records without committing -> hits MIN_MONDB_SLACK
       after 5 edits, then 6th edit triggers pre-allocation mirror of already-committed G
       onto G-1 WITHOUT committing unsaved working edits W, restoring full 18-edit capacity!
    """
    with Game() as g:
        make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))
        _, wMoney = g.symbol("wMoney")
        _, wSessFlags = g.symbol("wStorageSessionFlags")

        # 1. Fill all 320 PC slots and commit (mirrored: free = 28)
        for i in range(320):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=0)
        g.gb.memory[1, wMoney + 2] = 0x10
        call_measured(g, "StorageProdSaveFull")
        # Ensure mirrored baseline (320 records -> 28 spare)
        if (g.gb.memory[5, wSessFlags] & 2) == 0:
            call_measured(g, "StorageProdSaveFull")

        # 2. Modify 13 distinct records -> 15 free slots remain
        for i in range(13):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=1)
        g.gb.memory[1, wMoney + 2] = 0x20

        # 3. Commit: free == 15 > 14 -> auto-mirror must NOT trigger
        m = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m["StorageMirrorAdmittedImage"]["calls"] == 0, "Auto-mirror must NOT fire at free == 15!"
        assert (g.gb.memory[5, wSessFlags] & 3) == 1, "Expected unmirrored ping-pong state at free == 15"
        assert img_gen(g, 0) != img_gen(g, 1)

        # 4. Modify 18 distinct records WITHOUT committing (matching pre-ping-pong 28-10=18 capacity!)
        # Edits 0..4 consume free 15->10; Edit 5 (6th edit) triggers StorageReclaimPingPongSlack
        # which mirrors G (money=0x20) onto G-1 (money=0x10), freeing the 13 G-1-only records
        # WITHOUT committing unsaved W (money=0x99)!
        g.gb.memory[1, wMoney + 2] = 0x99  # unsaved working change!
        for j in range(18):
            idx = 20 + j
            box, slot = PC_SLOTS[idx]
            store_slot(g, template, box, slot, idx, salt=2)

        # Pre-allocation mirror must have occurred (flags bit 1 now set)
        assert (g.gb.memory[5, wSessFlags] & 3) == 3, "Pre-allocation mirror should have set mirrored flag"
        assert img_gen(g, 0) == img_gen(g, 1)

        # 5. Cold boot right now MUST recover G (money=0x20), NOT unsaved W (money=0x99)!
        snap_before_save = dump_sram(g)
        ok, st = cold_boot_load(snap_before_save)
        assert ok and st["money2"] == 0x20, "Pre-allocation mirror must NEVER commit unsaved working state!"

        # 6. 19th unsaved edit must now cleanly fail (A=1 needs save) — exact same 18-edit ceiling!
        box19, slot19 = PC_SLOTS[38]
        failed = False
        try:
            store_slot(g, template, box19, slot19, 38, salt=2)
        except AssertionError:
            failed = True
        assert failed, "19th unsaved edit at MIN_MONDB_SLACK=10 must require a save!"

        # 7. Saving now succeeds and commits all 18 unsaved working edits + money=0x99!
        call_measured(g, "StorageProdSaveFull")
        ok2, st2 = cold_boot_load(dump_sram(g))
        assert ok2 and st2["money2"] == 0x99


def test_auto_mirror_boundaries_and_peer_corrupt_body():
    """Verify exact auto-mirror boundaries (15 vs 14 vs 13 free) and valid-peer-header + corrupt-body."""
    with Game() as g:
        make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))
        _, wMoney = g.symbol("wMoney")
        _, wSessBank = g.symbol("wStorageSessionBank")
        _, wSessFlags = g.symbol("wStorageSessionFlags")

        for i in range(320):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=0)
        call_measured(g, "StorageProdSaveFull")
        # Trigger a mirror by modifying 14 records -> free = 14 <= 14 -> auto-mirror MUST trigger!
        for i in range(14):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=1)
        m14 = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m14["StorageMirrorAdmittedImage"]["calls"] == 1, "Auto-mirror MUST fire at exact boundary free == 14!"
        assert img_gen(g, 0) == img_gen(g, 1)

        # Now do 15 edits -> free = 13 <= 14 -> auto-mirror MUST trigger!
        for i in range(15):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=2)
        m13 = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m13["StorageMirrorAdmittedImage"]["calls"] == 1, "Auto-mirror MUST fire at free == 13!"

        # Create clean alternating pair (G in Bank 0, G-1 in Bank 1)
        g.gb.memory[1, wMoney + 2] = 0x55
        call_measured(g, "StorageProdSaveFull")
        newest_bank = g.gb.memory[5, wSessBank]
        peer_bank = newest_bank ^ 1
        peer_base = img_base(peer_bank)

        # Case A: Peer has valid 32B committed header, but CORRUPT PC directory ($e1c)!
        # Cold load must fall back to .restore_mirror and recover healthy G cleanly!
        sram_corrupt_peer_dir = bytearray(dump_sram(g))
        # Corrupt peer directory slot 0 entry to invalid value 250 (>174)
        off = peer_bank * 0x2000 + (peer_base - 0xA000) + 0xE1C
        sram_corrupt_peer_dir[off] = 250
        ok, st = cold_boot_load(bytes(sram_corrupt_peer_dir))
        assert ok and st["money2"] == 0x55, "Cold load must recover healthy G when peer has valid header + corrupt PC dir!"
        assert st["gen_a"] == st["gen_b"], "Fallback mirror should have repaired corrupt peer!"

        # Case B: Peer has valid 32B committed header + valid PC dir, but corrupt non-directory body byte!
        sram_corrupt_peer_body = bytearray(dump_sram(g))
        off_body = peer_bank * 0x2000 + (peer_base - 0xA000) + 0x100
        sram_corrupt_peer_body[off_body] ^= 0xFF
        ok_b, st_b = cold_boot_load(bytes(sram_corrupt_peer_body))
        assert ok_b and st_b["money2"] == 0x55
        # If newest G is ALSO corrupted, cold boot MUST reject both (never admit corrupt peer!)
        newest_base = img_base(newest_bank)
        sram_corrupt_peer_body[newest_bank * 0x2000 + (newest_base - 0xA000) + 0x100] ^= 0xFF
        ok_both, _ = cold_boot_load(bytes(sram_corrupt_peer_body))
        assert not ok_both, "Must never admit peer whose body CRC32 is invalid!"


# ---------------------------------------------------------------------------
# Section 6: Previous-Generation Recoverability Matrix
# ---------------------------------------------------------------------------

def test_previous_generation_recoverability_matrix():
    """Verify full state recovery across genuinely different G-1 and G under header/body/gen
    corruption, equal-gen divergence, generation wraparound ($ffffffff -> 0), and uncommitted drafts."""
    with Game() as g:
        make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))
        bMoney, wMoney = g.symbol("wMoney")
        bOpt, wOptions = g.symbol("wOptions")
        bBT, sBTState = g.symbol("sBattleTowerChallengeState")
        bHP, wPartyMon1HP = g.symbol("wPartyMon1HP")

        # Generation G-1 (in Bank 1): money=0x11, options=0x01, bt=0x00, slot0 salt=1
        g.gb.memory[bMoney, wMoney + 2] = 0x11
        g.gb.memory[bOpt, wOptions] = 0x01
        g.gb.memory[bBT, sBTState] = 0x00
        g.gb.memory[bHP, wPartyMon1HP + 1] = 15
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=1)
        call_measured(g, "StorageProdSaveFull")  # gen 1 in Bank 0
        call_measured(g, "StorageProdSaveFull")  # gen 2 in Bank 1 (G-1)
        g_minus_1_bank = 1
        g_minus_1_rec = bytes(
            g.gb.memory[2 + (g.gb.memory[1, 0xB84E + 20] & 1), 0xA000 + (g.gb.memory[1, 0xB84E] - 1) * 47 + i]
            for i in range(47)
        )

        # Generation G (in Bank 0): money=0x22, options=0x04, bt=0x02, HP=9, slot0 salt=7
        g.gb.memory[bMoney, wMoney + 2] = 0x22
        g.gb.memory[bOpt, wOptions] = 0x04
        g.gb.memory[bBT, sBTState] = 0x02
        g.gb.memory[bHP, wPartyMon1HP + 1] = 9
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=7)
        call_measured(g, "StorageProdSaveFull")  # gen 3 in Bank 0 (G)
        g_bank = 0
        g_rec = bytes(
            g.gb.memory[2 + (g.gb.memory[1, 0xB84E + 20] & 1), 0xA000 + (g.gb.memory[1, 0xB84E] - 1) * 47 + i]
            for i in range(47)
        )
        assert g_rec != g_minus_1_rec
        pair_sram = dump_sram(g)

    def mutate_sram(bank, rel_off, val_xor=None, raw_bytes=None):
        buf = bytearray(pair_sram)
        pos = bank * 0x2000 + (img_base(bank) - 0xA000) + rel_off
        if raw_bytes is not None:
            buf[pos:pos + len(raw_bytes)] = raw_bytes
        else:
            buf[pos] ^= val_xor
        return bytes(buf)

    # 1. Corrupt newest header (CRC16 byte) -> cold boot recovers COMPLETE G-1!
    ok, st = cold_boot_load(mutate_sram(g_bank, 0x1C, 0xFF))
    assert ok and st["money2"] == 0x11 and st["options0"] == 0x01 and st["bt_state"] == 0x00
    assert st["party_hp"][1] == 15 and st["slot0_rec"] == g_minus_1_rec

    # 2. Corrupt newest body with UNCHANGED header -> cold boot recovers COMPLETE G-1!
    ok, st = cold_boot_load(mutate_sram(g_bank, 0x100, 0xFF))
    assert ok and st["money2"] == 0x11 and st["options0"] == 0x01 and st["bt_state"] == 0x00
    assert st["party_hp"][1] == 15 and st["slot0_rec"] == g_minus_1_rec

    # 3. Corrupt previous header -> cold boot recovers COMPLETE G and mirrors!
    ok, st = cold_boot_load(mutate_sram(g_minus_1_bank, 0x1C, 0xFF))
    assert ok and st["money2"] == 0x22 and st["options0"] == 0x04 and st["bt_state"] == 0x02
    assert st["party_hp"][1] == 9 and st["slot0_rec"] == g_rec

    # 4. Uncommitted draft (newest marker = 0) -> cold boot recovers COMPLETE G-1!
    ok, st = cold_boot_load(mutate_sram(g_bank, 0x1F, raw_bytes=b"\x00"))
    assert ok and st["money2"] == 0x11 and st["slot0_rec"] == g_minus_1_rec

    # 5. Equal-generation divergent images (copy G's valid header gen into G-1? Better: make valid header
    #    with same gen by setting G-1 gen = G gen and recomputing CRC16) -> MUST reject as ambiguous!
    def crc16_ccitt(data):
        crc = 0xFFFF
        for b in data:
            crc ^= b << 8
            for _ in range(8):
                crc = ((crc << 1) ^ 0x1021) & 0xFFFF if (crc & 0x8000) else ((crc << 1) & 0xFFFF)
        return crc

    buf = bytearray(pair_sram)
    p_a = 1 * 0x2000 + (img_base(1) - 0xA000)
    p_b = 0 * 0x2000 + (img_base(0) - 0xA000)
    # Set Bank 1's generation equal to Bank 0's generation and fix Bank 1's header CRC16
    buf[p_a + 8:p_a + 12] = buf[p_b + 8:p_b + 12]
    c16 = crc16_ccitt(buf[p_a:p_a + 0x1C])
    buf[p_a + 0x1C:p_a + 0x1E] = struct.pack("<H", c16)
    ok_amb, _ = cold_boot_load(bytes(buf))
    assert not ok_amb, "Equal-generation divergent images must be rejected as ambiguous!"

    # 6. Generation wraparound ($FFFFFFFF in Bank 1, $00000000 in Bank 0 -> $00000000 is newest!)
    buf_w = bytearray(pair_sram)
    buf_w[p_a + 8:p_a + 12] = struct.pack("<I", 0xFFFFFFFF)
    buf_w[p_a + 0x1C:p_a + 0x1E] = struct.pack("<H", crc16_ccitt(buf_w[p_a:p_a + 0x1C]))
    buf_w[p_b + 8:p_b + 12] = struct.pack("<I", 0x00000000)
    buf_w[p_b + 0x1C:p_b + 0x1E] = struct.pack("<H", crc16_ccitt(buf_w[p_b:p_b + 0x1C]))
    ok_w, st_w = cold_boot_load(bytes(buf_w))
    assert ok_w and st_w["money2"] == 0x22, "Wraparound $FFFFFFFF -> $00000000 must select $00000000 as newest!"

    # 7. Repeated alternating saves after recovery
    with _boot_to_overworld_with_sram(st["sram"]) as g:
        g.gb.memory[1, g.symbol("wMoney")[1] + 2] = 0x66
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[1, g.symbol("wMoney")[1] + 2] = 0x77
        call_measured(g, "StorageProdSaveFull")
        ok_after, st_after = cold_boot_load(dump_sram(g))
        assert ok_after and st_after["money2"] == 0x77


# ---------------------------------------------------------------------------
# Section 7: Parity and Shared-Record Recovery (movedev extended words)
# ---------------------------------------------------------------------------

def test_parity_and_shared_record_recovery_movedev():
    """On johtofrontier_movedev.gbc, test parity recovery of unique-to-G and shared PC records
    containing extended species/move words under ping-pong storage."""
    if not MOVEDEV.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")

    with Game(MOVEDEV) as g:
        reach_town(g)
        _, wSaveExists = g.symbol("wSaveFileExists")
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1
        template = bytes(g.read("wPartyMon1", 48))

        # Populate 10 PC slots (slots 0..9)
        for i in range(10):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=i + 1)
        call_measured(g, "StorageProdSaveFull")  # gen 1 (Bank 0)
        call_measured(g, "StorageProdSaveFull")  # gen 2 (Bank 1) = G-1

        # Modify slot 0 only so slot 0 is unique to G, while slot 1 is shared by G-1 and G!
        store_slot(g, template, PC_SLOTS[0][0], PC_SLOTS[0][1], 0, salt=99)
        call_measured(g, "StorageProdSaveFull")  # gen 3 (Bank 0) = G

        ent0, pool0 = g.gb.memory[1, 0xB84E], g.gb.memory[1, 0xB84E + 20] & 1
        ent1, pool1 = g.gb.memory[1, 0xB84E + 1], (g.gb.memory[1, 0xB84E + 20] >> 1) & 1
        rec0_orig = bytes(g.gb.memory[2 + pool0, 0xA000 + (ent0 - 1) * 47 + i] for i in range(47))
        rec1_orig = bytes(g.gb.memory[2 + pool1, 0xA000 + (ent1 - 1) * 47 + i] for i in range(47))
        base_sram = dump_sram(g)

    # 1. Corrupt record unique to G (slot 0) -> G-1 is still healthy so StorageSelectCommittedImage
    #    actually sees G fail pool scan and G-1 pass! Wait: to test parity repair of G, corrupt G-1
    #    header as well OR corrupt a SHARED record (slot 1, used by BOTH G and G-1)!
    buf_shared = bytearray(base_sram)
    shared_off = (2 + pool1) * 0x2000 + (ent1 - 1) * 47 + 7
    buf_shared[shared_off] ^= 0x5A
    with Game(MOVEDEV, ram=bytes(buf_shared)) as g:
        g.tick(90)
        m = call_measured(g, "StorageProdLoad", watch_names=("StorageRepairAndRecover",))
        assert m["StorageRepairAndRecover"]["calls"] == 1, "Shared record corruption must trigger parity repair!"
        new_ent1 = g.gb.memory[1, 0xB84E + 1]
        new_pool1 = (g.gb.memory[1, 0xB84E + 20] >> 1) & 1
        repaired_rec1 = bytes(g.gb.memory[2 + new_pool1, 0xA000 + (new_ent1 - 1) * 47 + i] for i in range(47))
        assert repaired_rec1 == rec1_orig, "Parity repair must restore exact 47-byte packed record!"

    # 2. Corrupt record unique to G while G-1 header is invalid -> parity repair restores G's unique record!
    buf_uniq = bytearray(base_sram)
    uniq_off = (2 + pool0) * 0x2000 + (ent0 - 1) * 47 + 5
    buf_uniq[uniq_off] ^= 0xA5
    buf_uniq[1 * 0x2000 + 0x1F] = 0x00  # invalidate G-1
    with Game(MOVEDEV, ram=bytes(buf_uniq)) as g:
        g.tick(90)
        m = call_measured(g, "StorageProdLoad", watch_names=("StorageRepairAndRecover",))
        assert m["StorageRepairAndRecover"]["calls"] == 1
        new_ent0 = g.gb.memory[1, 0xB84E]
        new_pool0 = g.gb.memory[1, 0xB84E + 20] & 1
        repaired_rec0 = bytes(g.gb.memory[2 + new_pool0, 0xA000 + (new_ent0 - 1) * 47 + i] for i in range(47))
        assert repaired_rec0 == rec0_orig


# ---------------------------------------------------------------------------
# Section 8: Session Verification Lifecycle & Independent Write Integrity
# ---------------------------------------------------------------------------

def test_session_verification_lifecycle_and_independent_writes():
    """Verify session invalidation on stale metadata/new-game, independent write verification across
    all 3 incremental scoped captures, and unchanged-PC-record corruption in same vs other pool."""
    with Game() as g:
        make_town_save(g)
        template = bytes(g.read("wPartyMon1", 48))
        _, wSessMagic = g.symbol("wStorageSessionMagic")
        _, wSessBank = g.symbol("wStorageSessionBank")
        _, wSessGen = g.symbol("wStorageSessionGen")
        _, wOptions = g.symbol("wOptions")
        _, sBTState = g.symbol("sBattleTowerChallengeState")

        # 1. Stale session generation triggers fallback to StorageSelectCommittedImage and still succeeds
        g.gb.memory[5, wSessGen] ^= 0xFF
        m = call_measured(g, "StorageProdSaveOptions", watch_names=("StorageSelectCommittedImage",))
        assert m["StorageSelectCommittedImage"]["calls"] >= 1
        assert g.gb.memory[5, wSessMagic] == 0x53

        # 2. Independent write verification: inject wrong write in Tower/Factory and Combined captures
        g.gb.memory[1, sBTState] = 0x03
        bt_b, bt_a = g.symbol("StorageVerifyTowerFactorySpans")
        fired = [0]

        def corrupt_draft_bt(_):
            if not fired[0]:
                fired[0] = 1
                # Corrupt draft's copied sBattleTowerChallengeState byte ($132d + 0) in target bank
                tgt = g.gb.memory[5, 0xD547]  # STORAGE_TARGET
                g.gb.memory[tgt, img_base(tgt) + 0x132D] ^= 0xFF

        ok, _ = call_prod_status(
            g, "StorageProdSaveTowerFactory",
            hook_fn=corrupt_draft_bt, hook_sym="StorageVerifyTowerFactorySpans",
        )
        assert not ok and fired[0] == 1, "Corrupted Tower/Factory draft span must be rejected!"

        fired[0] = 0
        ok2, _ = call_prod_status(
            g, "StorageProdSaveTowerFactoryOptions",
            hook_fn=corrupt_draft_bt, hook_sym="StorageVerifyTowerFactorySpans",
        )
        assert not ok2 and fired[0] == 1, "Corrupted Combined Tower/Factory+Options span must be rejected!"

        # 3. Unchanged PC record corruption in Pool 0 followed by edit in Pool 1 (different pool):
        #    Ensure Pool 0's original CRC/parity is NOT recomputed over corrupt data, so cold boot repairs it!
        # Fill 180 slots so both Pool 0 (1..174) and Pool 1 (175..180) are occupied.
        for i in range(180):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=1)
        call_measured(g, "StorageProdSaveFull")
        # Mirror so both images have all 180 slots
        call_measured(g, "StorageProdSaveFull")

        # Locate one record in Pool 0 and one slot in Pool 1
        p0_idx = p1_idx = None
        for i in range(180):
            box, s = i // 20, i % 20
            bbase = 0xB84E + box * 33
            ent = g.gb.memory[1, bbase + s]
            pbit = (g.gb.memory[1, bbase + 20 + (s >> 3)] >> (s & 7)) & 1
            if pbit == 0 and p0_idx is None:
                p0_idx = (i, ent)
            elif pbit == 1 and p1_idx is None:
                p1_idx = (i, ent)
            if p0_idx and p1_idx:
                break
        assert p0_idx and p1_idx

        # Corrupt Pool 0 record in SRAM
        p0_addr = 0xA000 + (p0_idx[1] - 1) * 47 + 6
        orig_p0_byte = g.gb.memory[2, p0_addr]
        g.gb.memory[2, p0_addr] = orig_p0_byte ^ 0xCC

        # Modify a slot in Pool 1 and save (Pool 0 is unchanged, so its original CRC/parity is preserved!)
        box1, slot1 = PC_SLOTS[p1_idx[0]]
        store_slot(g, template, box1, slot1, p1_idx[0], salt=7)
        call_measured(g, "StorageProdSaveFull")

        # Cold boot MUST detect the Pool 0 corruption and parity-repair it (proving Pool 0 was NOT legitimised!)
        sram_after = dump_sram(g)
        with Game(ram=sram_after) as g2:
            g2.tick(90)
            m_rep = call_measured(g2, "StorageProdLoad", watch_names=("StorageRepairAndRecover",))
            assert m_rep["StorageRepairAndRecover"]["calls"] == 1
            box0, s0 = p0_idx[0] // 20, p0_idx[0] % 20
            bbase0 = 0xB84E + box0 * 33
            new_ent0 = g2.gb.memory[1, bbase0 + s0]
            new_p0 = (g2.gb.memory[1, bbase0 + 20 + (s0 >> 3)] >> (s0 & 7)) & 1
            assert g2.gb.memory[2 + new_p0, 0xA000 + (new_ent0 - 1) * 47 + 6] == orig_p0_byte
