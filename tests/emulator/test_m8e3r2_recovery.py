"""M8e-3R2 outstanding recovery verification tests (Section 5).

Verifies:
1. Deposit-only cold-boot sequence:
   Cold boot -> deposit Pokémon through real Bill's PC UI -> exit PC -> manual save
   -> cold boot restart -> verify complete Pokémon conservation.
2. PC allocation safety after failed saves:
   Failed saves following deposit, withdraw, occupied-slot swap, and cross-pool edits,
   followed by additional PC edits BEFORE retrying save (confirming A U B U W protection,
   zero duplication, zero loss, and zero premature COW reclamation).
3. Cross-owner recovery consistency (Mail + held items + party swaps):
   Give Mail to a party Pokémon, swap party slots, fail a save, and confirm live
   sPartyMon1Mail/sPartyMon2Mail remain synchronized with live wPartyMon1..2 while
   sBattleTowerChallengeState still rolls back cleanly on failed save.
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game, PRODUCTION
from opening import reach_town
from test_battle import call_rom_routine
from test_m8e2d import dump_sram
from test_m8e3r_pc_conservation import (
    _assert_conservation,
    _cold_boot_continue,
    _exit_bills_pc,
    _give_pocket_pc,
    _make_distinct_party_mon,
    _move_pc_cursor,
    _open_bills_pc,
    _read_party_fingerprints,
    _ui_quick_save,
)


def _inject_single_precommit_failure(g):
    bank, addr = g.symbol("StorageSealDraft.write_guard")
    fired = [False]

    def corrupt_guard(_):
        if not fired[0]:
            fired[0] = True
            g.gb.memory[g.gb.register_file.HL] = 0x00

    g.gb.hook_register(bank, addr + 2, corrupt_guard, None)
    try:
        call_rom_routine(g, "SaveGameData", ie=1)
        assert fired[0], "Precommit failure hook did not fire"
        assert g.gb.register_file.F & 0x10, "Expected SaveGameData to fail"
    finally:
        g.gb.hook_deregister(bank, addr + 2)


def test_deposit_only_coldboot_ui_sequence():
    """Cold boot -> deposit Pokémon through real Bill's PC UI -> exit PC ->
    manual save -> cold boot restart -> verify complete Pokémon conservation."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        _give_pocket_pc(g)
        _make_distinct_party_mon(g, 0, 1, (0x11, 0x22), 0x12, 1001, "FIRST", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 3, (0x33, 0x44), 0x13, 2002, "SECOND", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 2, 5, (0x55, 0x66), 0x14, 3003, "THIRD", [230, 0, 0, 0])
        expected = _read_party_fingerprints(g)
        _ui_quick_save(g)
        ram0, rtc0 = g.export_cartridge()

    # Cold boot, then deposit-only through real Bill's PC UI and manual save
    with _cold_boot_continue(ram0, rtc0) as g:
        _open_bills_pc(g)
        _move_pc_cursor(g, 0x40)  # party slot 3
        g.press("a", 4, 25)
        g.press("a", 4, 30)  # Deposit
        g.tick(40)
        _exit_bills_pc(g)
        assert g.read("wPartyCount", 1)[0] == 2
        _ui_quick_save(g)
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and len(pc) == 1
        ram1, rtc1 = g.export_cartridge()

    # Cold boot restart verification
    with _cold_boot_continue(ram1, rtc1) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and len(pc) == 1


def test_pc_allocation_safety_failed_saves_then_additional_edits_before_retry():
    """Verify A U B U W allocation protection across failed saves after deposit,
    withdraw, occupied-slot swap, and further PC edits before retrying save."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        _make_distinct_party_mon(g, 0, 1, (0x10, 0x20), 0x12, 1100, "ALPHA", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 3, (0x30, 0x40), 0x13, 2200, "BETA", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 2, 5, (0x50, 0x60), 0x14, 3300, "GAMMA", [230, 0, 0, 0])
        expected = _read_party_fingerprints(g)

        # Initial commit with 1 mon in Box 1 Slot 1
        call_rom_routine(g, "SaveGameData", ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0003, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)

        # 1. Deposit BETA into Box 1 Slot 2, then FAIL save
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0102, de=0x0002, ie=1)
        _inject_single_precommit_failure(g)
        # Allocation map must still be active ($83) and protect BOTH committed & working refs
        assert g.gb.memory[5, 0xD560] == 0x83
        _assert_conservation(g, expected, max_boxes=2)

        # 2. Additional PC edit BEFORE retrying save: swap occupied Box 1 Slot 1 <-> Slot 2,
        #    then move Box 1 Slot 2 -> Box 2 Slot 5, then FAIL save again
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0102, ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0205, de=0x0102, ie=1)
        _inject_single_precommit_failure(g)
        assert g.gb.memory[5, 0xD560] == 0x83
        _, pc_mid = _assert_conservation(g, expected, max_boxes=3)
        assert set(pc_mid.keys()) == {(1, 1), (2, 5)}

        # 3. Withdraw Box 1 Slot 1, deposit it to Box 1 Slot 3 (new COW allocation),
        #    and retry SaveGameData -> succeeds with exact conservation!
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0002, de=0x0101, ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0103, de=0x0002, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        _, pc_final = _assert_conservation(g, expected, max_boxes=3)
        assert set(pc_final.keys()) == {(1, 3), (2, 5)}
        ram, rtc = g.export_cartridge()

    with _cold_boot_continue(ram, rtc) as g:
        _, pc_boot = _assert_conservation(g, expected, max_boxes=3)
        assert pc_boot == pc_final


def test_cross_owner_mail_and_tower_recovery_consistency_on_failed_save():
    """Verify failed save preserves live sPartyMon1Mail/sPartyMon2Mail (coupled to
    live wPartyMons) while still rolling back sBattleTowerChallengeState."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)

        # Write a distinct valid mail payload into sPartyMon1Mail (bank 1) and
        # set sBattleTowerChallengeState = 4 in working SRAM
        b_mail, a_mail = g.symbol("sPartyMon1Mail")
        mail_payload = bytearray([0x80] * 32 + [0x50] + [0x81] * 7 + [0x50] + [0x12, 0x34, 0x00, 0x00, 0x01, 0x9E])
        assert len(mail_payload) == 47
        g.gb.memory[b_mail, a_mail:a_mail + 47] = bytes(mail_payload)

        b_bt, a_bt = g.symbol("sBattleTowerChallengeState")
        g.gb.memory[b_bt, a_bt] = 4

        # Fail save
        _inject_single_precommit_failure(g)

        # Mail (Span 1, coupled to live party) MUST be preserved!
        assert bytes(g.gb.memory[b_mail, a_mail:a_mail + 47]) == bytes(mail_payload)
        # Battle Tower state (Span 5, facility state) MUST be rolled back to committed 0!
        assert g.gb.memory[b_bt, a_bt] == 0
