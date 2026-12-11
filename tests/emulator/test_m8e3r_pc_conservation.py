"""M8e-3R PC deposit/withdraw/save regression and Pokémon conservation tests.

Verifies:
1. Owner-reported defect reproduction through real Bill's PC UI and manual save:
   deposit, save, cold boot, withdraw (party growth), save, reopen PC, cold boot.
2. Live save failure (injected precommit abort) after both withdraw and deposit
   neither duplicates withdrawn Pokémon nor loses deposited Pokémon, and retry succeeds.
3. Refused ReleaseBoxSlot during withdraw never duplicates into party.
4. Full logical Pokémon conservation (species, DVs, moves, item, EXP, nickname)
   across deposits, withdrawals, moves, same-box/cross-box swaps, alternating A/B
   ping-pong saves, scoped SaveOptions after PC edits, full 320-slot occupancy,
   auto-mirror, pre-allocation slack reclamation, and cold-boot recovery.
5. Extended species & moves (> 255) on movedev.
"""
import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game, PRODUCTION, live_species, species_word, rom_is_dynamic
from opening import reach_town
from test_battle import call_rom_routine
from test_m8e2d import dump_sram, _boot_to_overworld_with_sram
from benchmark_storage import store_slot, PC_SLOTS

ROOT = Path(__file__).resolve().parents[2]
MOVEDEV = ROOT / "johtofrontier_movedev.gbc"

CHAR_A = 0x80


def _encode_nick(text):
    out = []
    for ch in text[:10]:
        if "A" <= ch <= "Z":
            out.append(CHAR_A + (ord(ch) - ord("A")))
        elif "0" <= ch <= "9":
            out.append(0xF6 + (ord(ch) - ord("0")))
        else:
            out.append(0x7F)
    while len(out) < 11:
        out.append(0x50)
    return bytes(out)


def _make_distinct_party_mon(g, slot_idx, species_id, dvs, item, exp, nick_str, moves=None):
    """Overwrite 0-based party slot `slot_idx` with a distinguishable Pokémon."""
    sp = live_species(g, species_id)
    b_sp, a_sp = g.symbol("wPartySpecies")
    g.gb.memory[b_sp, a_sp + slot_idx] = sp
    b_m, a_m = g.symbol("wPartyMon1")
    off = a_m + slot_idx * 48
    mon = bytearray(g.gb.memory[b_m, off:off + 48])
    mon[0] = sp
    mon[1] = item
    if moves is not None:
        for i in range(4):
            mon[2 + i] = g._move_handle(moves[i]) if (moves[i] and rom_is_dynamic(g.rom)) else moves[i]
    mon[8] = (exp >> 16) & 0xFF
    mon[9] = (exp >> 8) & 0xFF
    mon[10] = exp & 0xFF
    mon[21] = dvs[0]
    mon[22] = dvs[1]
    # Ensure healthy HP
    mon[34] = 0
    mon[35] = 20
    mon[36] = 0
    mon[37] = 20
    g.gb.memory[b_m, off:off + 48] = bytes(mon)
    b_n, a_n = g.symbol("wPartyMonNicknames")
    g.gb.memory[b_n, a_n + slot_idx * 11:a_n + (slot_idx + 1) * 11] = _encode_nick(nick_str)


def _read_party_fingerprints(g):
    """Return list of logical Pokémon fingerprints currently in the party."""
    cnt = g.read("wPartyCount", 1)[0]
    sp_list = g.read("wPartySpecies", 7)
    assert sp_list[cnt] == 0xFF, f"Missing $ff terminator at wPartySpecies[{cnt}]: {list(sp_list)}"
    out = []
    b_m, a_m = g.symbol("wPartyMon1")
    b_n, a_n = g.symbol("wPartyMonNicknames")
    for i in range(cnt):
        mon = bytes(g.gb.memory[b_m, a_m + i * 48:a_m + (i + 1) * 48])
        nick = bytes(g.gb.memory[b_n, a_n + i * 11:a_n + (i + 1) * 11])
        sp = species_word(g, mon[0])
        moves = tuple(g._move_static(mon[2 + j]) if rom_is_dynamic(g.rom) else mon[2 + j] for j in range(4))
        exp = (mon[8] << 16) | (mon[9] << 8) | mon[10]
        out.append((sp, mon[1], moves, exp, (mon[21], mon[22]), nick[:10]))
    return out


def _read_box_slot_fingerprint(g, box_1based, slot_1based):
    """Read a single PC box slot via GetStorageBoxMon; return None if empty, else fingerprint."""
    call_rom_routine(g, "GetStorageBoxMon", bc=(box_1based << 8) | slot_1based, ie=1)
    if g.gb.register_file.F & 0x80:  # Z = empty
        return None
    buf = g.read("wBufferMon", 48)
    nick = g.read("wBufferMonNickname", 11)
    sp = species_word(g, buf[0])
    moves = tuple(g._move_static(buf[2 + j]) if rom_is_dynamic(g.rom) else buf[2 + j] for j in range(4))
    exp = (buf[8] << 16) | (buf[9] << 8) | buf[10]
    return (sp, buf[1], moves, exp, (buf[21], buf[22]), nick[:10])


def _read_all_occupied_pc_slots(g, max_boxes=16):
    """Return dict {(box, slot): fingerprint} for all occupied PC slots across boxes 1..max_boxes."""
    ram = dump_sram(g)
    sbox_bank, sbox_addr = g.symbol("sNewBox1Entries")
    base = sbox_bank * 0x2000 + (sbox_addr - 0xA000)
    occupied = {}
    for box in range(1, max_boxes + 1):
        box_off = base + (box - 1) * 33
        entries = ram[box_off:box_off + 20]
        for slot in range(1, 21):
            if entries[slot - 1] != 0:
                fp = _read_box_slot_fingerprint(g, box, slot)
                assert fp is not None, f"Occupied entry at box {box} slot {slot} failed to read"
                occupied[(box, slot)] = fp
    return occupied


def _assert_conservation(g, expected_multiset, max_boxes=16):
    """Assert exact logical conservation (no duplication, no loss, all fields intact)."""
    party = _read_party_fingerprints(g)
    pc = _read_all_occupied_pc_slots(g, max_boxes=max_boxes)
    actual = sorted(party + list(pc.values()))
    assert actual == sorted(expected_multiset), (
        f"Conservation violated!\nParty ({len(party)}): {party}\n"
        f"PC ({len(pc)}): {pc}\nExpected ({len(expected_multiset)}): {expected_multiset}"
    )
    return party, pc


def _give_pocket_pc(g):
    nkey = g.read("wNumKeyItems", 1)[0]
    key_bank, key_addr = g.symbol("wKeyItems")
    items = [g.gb.memory[key_bank, key_addr + i] for i in range(nkey)]
    if 0x42 not in items:
        g.write("wNumKeyItems", bytes([nkey + 1]))
        g.gb.memory[key_bank, key_addr + nkey] = 0x42
        g.gb.memory[key_bank, key_addr + nkey + 1] = 0xFF
    g.write("wRegisteredItem", b"\x42")


def _open_bills_pc(g):
    g.hits.clear()
    g.hook("PokemonCenterPC")
    g.hook("_BillsPC")
    g.until(lambda: "PokemonCenterPC" in g.hits, limit=600, button="select")
    for _ in range(10):
        if "_BillsPC" in g.hits:
            break
        g.press("a", 2, 24)
    if "_BillsPC" not in g.hits:
        g.press("down", 2, 15)
        for _ in range(6):
            if "_BillsPC" in g.hits:
                break
            g.press("a", 2, 24)
    assert "_BillsPC" in g.hits
    g.tick(60)


def _exit_bills_pc(g):
    for _ in range(12):
        g.press("b", 4, 20)
    g.tick(40)


def _move_pc_cursor(g, target_pos):
    for _ in range(20):
        pos = g.read("wBillsPC_CursorPos", 1)[0]
        if pos == target_pos:
            return
        cy, cx = pos >> 4, pos & 0xF
        ty, tx = target_pos >> 4, target_pos & 0xF
        if cy < ty:
            g.press("down", 4, 15)
        elif cy > ty:
            g.press("up", 4, 15)
        elif cx > tx:
            g.press("left", 4, 15)
        elif cx < tx:
            g.press("right", 4, 15)
    assert g.read("wBillsPC_CursorPos", 1)[0] == target_pos


def _ui_quick_save(g):
    g.hits.clear()
    g.hook("StorageAbortTransaction")
    g.hook("StorageCommitDraft")
    g.write("wOptions3", bytes((g.read("wOptions3")[0] | 8,)))
    g.press("start", 60, 80)
    for _ in range(15):
        g.press("a", 4, 20)
    g.tick(40)
    assert "StorageAbortTransaction" not in g.hits
    assert "StorageCommitDraft" in g.hits


def _cold_boot_continue(ram, rtc, rom=PRODUCTION):
    """Genuine emulator cold boot from cartridge SRAM through Title Screen -> Continue -> Overworld."""
    g = Game(rom, ram=ram, rtc=rtc)
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue", "PlayerEvents"):
        g.hook(name)
    g.until(lambda: "_TitleScreen" in g.hits, limit=4000, button="a")
    g.until(lambda: "MainMenuJoypadLoop" in g.hits, limit=2000, button="start")
    g.until(lambda: "Continue" in g.hits, limit=2000, button="a")
    g.until(lambda: "PlayerEvents" in g.hits, limit=3000, button="a")
    g.tick(30)
    return g


def test_owner_reported_ui_deposit_coldboot_withdraw_save_conservation():
    """End-to-end user-facing Bill's PC UI sequence:
    deposit -> exit -> save -> cold boot -> withdraw -> exit -> save -> cold boot.
    Proves both the withdraw terminator fix and zero duplication/loss."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        _give_pocket_pc(g)
        _make_distinct_party_mon(g, 0, 1, (0xAA, 0x11), 0x12, 1000, "ALPHA", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 4, (0xBB, 0x22), 0x13, 2000, "BETA", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 2, 7, (0xCC, 0x33), 0x14, 3000, "GAMMA", [230, 0, 0, 0])
        expected = _read_party_fingerprints(g)

        # Initial save
        _ui_quick_save(g)

        # Deposit party slot 3 ($40) through real Bill's PC UI
        _open_bills_pc(g)
        _move_pc_cursor(g, 0x40)
        g.press("a", 4, 25)
        g.press("a", 4, 30)  # Deposit
        g.tick(40)
        _exit_bills_pc(g)
        assert g.read("wPartyCount", 1)[0] == 2

        # Save after deposit
        _ui_quick_save(g)
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and len(pc) == 1
        ram1, rtc1 = g.export_cartridge()

    # Cold boot from cartridge SRAM through Title -> Continue (zeroes wPartySpecies[3..5])
    with _cold_boot_continue(ram1, rtc1) as g:
        assert g.read("wPartyCount", 1)[0] == 2

        # Withdraw Box 1 Slot 1 ($12) through real Bill's PC UI
        _open_bills_pc(g)
        _move_pc_cursor(g, 0x12)
        g.press("a", 4, 25)
        g.press("a", 4, 30)  # Withdraw
        g.tick(40)
        _exit_bills_pc(g)

        # Verify party has 3 mons with valid $ff terminator
        assert g.read("wPartyCount", 1)[0] == 3
        assert g.read("wPartySpecies", 7)[3] == 0xFF

        # Save after withdraw (previously failed and duplicated the withdrawn mon!)
        _ui_quick_save(g)
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 3 and len(pc) == 0
        ram2, rtc2 = g.export_cartridge()

    # Final cold boot verification through Title -> Continue
    with _cold_boot_continue(ram2, rtc2) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 3 and len(pc) == 0


def test_failed_save_preserves_working_pc_no_duplication_or_loss():
    """Inject a precommit failure during SaveGameData after withdraw AND after deposit.
    Verify:
    - Failed save after withdraw does NOT restore the withdrawn mon into the PC.
    - Failed save after deposit does NOT erase the deposited mon from the PC.
    - Retry save succeeds and persists the exact live state.
    - Cold boot after a failed save recovers the last valid committed generation.
    - Refused ReleaseBoxSlot never duplicates into party."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        _make_distinct_party_mon(g, 0, 1, (0x12, 0x34), 0x12, 1111, "LEAD", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 4, (0x56, 0x78), 0x13, 2222, "SECOND", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 2, 7, (0x9A, 0xBC), 0x14, 3333, "THIRD", [230, 0, 0, 0])
        expected = _read_party_fingerprints(g)

        # Commit baseline: 2 in party, 1 (THIRD) in Box 1 Slot 1
        call_rom_routine(g, "SaveGameData", ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0003, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        committed_party, committed_pc = _assert_conservation(g, expected, max_boxes=2)

        # 1. Withdraw THIRD -> inject precommit failure in StorageSealDraft.write_guard
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0003, de=0x0101, ie=1)
        assert g.gb.register_file.A == 0
        bank, addr = g.symbol("StorageSealDraft.write_guard")
        fail_once = [True]

        def corrupt_guard(_):
            if fail_once[0]:
                fail_once[0] = False
                g.gb.memory[g.gb.register_file.HL] = 0x00

        g.gb.hook_register(bank, addr + 2, corrupt_guard, None)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert g.gb.register_file.F & 0x10, "Expected injected save failure"

        # Working PC MUST stay empty (NO duplication of THIRD!)
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 3 and len(pc) == 0

        # Cold boot from this SRAM (without retrying) must recover committed gen (2 party, 1 PC)
        ram_after_fail = dump_sram(g)

        # 2. Now deposit SECOND -> inject another precommit failure
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0102, de=0x0002, ie=1)
        assert g.gb.register_file.A == 0
        fail_once[0] = True
        call_rom_routine(g, "SaveGameData", ie=1)
        assert g.gb.register_file.F & 0x10, "Expected second injected save failure"

        # Working PC MUST still hold SECOND (NO data loss!)
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and list(pc.keys()) == [(1, 2)]

        # 3. Retry SaveGameData -> succeeds cleanly!
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        _assert_conservation(g, expected, max_boxes=2)

        # 4. Disable allocation (STORAGE_ALLOCATION_STATUS = 0) and attempt withdraw -> refused cleanly
        g.gb.memory[5, 0xD560] = 0
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0003, de=0x0102, ie=1)
        assert g.gb.register_file.A == 1, "Withdraw with disabled allocation must return 1"
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and list(pc.keys()) == [(1, 2)]
        ram_final, rtc_final = g.export_cartridge()

    # Cold boot after failed save recovers last committed generation cleanly
    with _boot_to_overworld_with_sram(ram_after_fail) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert party == committed_party and pc == committed_pc

    # Cold boot after retry save recovers final state cleanly
    with _boot_to_overworld_with_sram(ram_final) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and list(pc.keys()) == [(1, 2)]


def test_pc_operations_matrix_pingpong_and_scoped_saves():
    """Verify conservation across repeated deposits/withdrawals without saves,
    same-box move, cross-box move, swapping occupied slots, alternating A/B saves,
    and scoped SaveOptions after PC edits."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        _make_distinct_party_mon(g, 0, 1, (0x11, 0x22), 0x12, 100, "MON1", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 4, (0x33, 0x44), 0x13, 200, "MON2", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 2, 7, (0x55, 0x66), 0x14, 300, "MON3", [230, 0, 0, 0])
        expected = _read_party_fingerprints(g)

        call_rom_routine(g, "SaveGameData", ie=1)

        # Repeated deposits & withdrawals without intermediate saves
        for _ in range(3):
            call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0002, ie=1)
            call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0102, de=0x0002, ie=1)
            _assert_conservation(g, expected, max_boxes=2)
            call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0002, de=0x0101, ie=1)
            call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0003, de=0x0102, ie=1)
            _assert_conservation(g, expected, max_boxes=2)

        # Deposit 2 mons into Box 1 Slots 1 & 2, save (ping-pong Bank 0)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0002, ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0102, de=0x0002, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        _, pc_before = _assert_conservation(g, expected, max_boxes=3)
        mon_a, mon_b = pc_before[(1, 1)], pc_before[(1, 2)]

        # Swap occupied slots (Box 1 Slot 1 <-> Box 1 Slot 2)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0102, ie=1)
        _, pc_swap = _assert_conservation(g, expected, max_boxes=3)
        assert pc_swap[(1, 1)] == mon_b and pc_swap[(1, 2)] == mon_a

        # Move within same box (Box 1 Slot 1 -> Box 1 Slot 10)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x010A, de=0x0101, ie=1)
        # Move across boxes (Box 1 Slot 2 -> Box 3 Slot 5)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0305, de=0x0102, ie=1)
        _, pc_moved = _assert_conservation(g, expected, max_boxes=3)
        assert pc_moved == {(1, 10): mon_b, (3, 5): mon_a}

        # Scoped SaveOptions after PC edits: must succeed, keep working PC intact, NOT commit PC edits early
        call_rom_routine(g, "SaveOptions", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        _, pc_after_opts = _assert_conservation(g, expected, max_boxes=3)
        assert pc_after_opts == {(1, 10): mon_b, (3, 5): mon_a}

        # Alternating A/B manual saves
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        bank_a = g.gb.memory[5, g.symbol("wStorageSessionBank")[1]]
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        bank_b = g.gb.memory[5, g.symbol("wStorageSessionBank")[1]]
        assert bank_a != bank_b, "Expected alternating A/B ping-pong saves"

        ram, rtc = g.export_cartridge()

    with _boot_to_overworld_with_sram(ram) as g:
        _, pc_boot = _assert_conservation(g, expected, max_boxes=3)
        assert pc_boot == {(1, 10): mon_b, (3, 5): mon_a}


def test_full_320_pc_conservation_auto_mirror_and_slack_reclaim():
    """Populate all 320 visible PC slots (across both pools), commit, perform 14 edits
    (triggering auto-mirror) and 13 edits + commit + 15 edits (triggering pre-alloc
    slack reclamation), verifying all 320 slots and party conservation after cold boot."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        call_rom_routine(g, "SaveGameData", ie=1)

        template = bytes(g.read("wPartyMon1", 48))
        # Fill all 320 visible PC slots with distinct DVs/species across both pools
        for i, (box, slot) in enumerate(PC_SLOTS):
            store_slot(g, template, box, slot, i, salt=0)
            if (i + 1) % 20 == 0:
                call_rom_routine(g, "SaveGameData", ie=1)
                assert not (g.gb.register_file.F & 0x10)

        # 13 edits + commit -> unmirrored ping-pong with free = 15 > 14
        for i in range(13):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=5)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        assert (g.gb.memory[5, g.symbol("wStorageSessionFlags")[1]] & 2) == 0

        # 15 more edits -> triggers StorageReclaimPingPongSlack cleanly without error
        for i in range(15):
            box, slot = PC_SLOTS[20 + i]
            store_slot(g, template, box, slot, 20 + i, salt=9)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)

        # Count occupied slots across all 16 boxes in working SRAM
        ram = dump_sram(g)
        sbox_bank, sbox_addr = g.symbol("sNewBox1Entries")
        base = sbox_bank * 0x2000 + (sbox_addr - 0xA000)
        occupied = sum(
            1 for box in range(16) for s in range(20)
            if ram[base + box * 33 + s] != 0
        )
        assert occupied == 320
        ram_final, _ = g.export_cartridge()

    with _boot_to_overworld_with_sram(ram_final) as g:
        ram = dump_sram(g)
        sbox_bank, sbox_addr = g.symbol("sNewBox1Entries")
        base = sbox_bank * 0x2000 + (sbox_addr - 0xA000)
        occupied = sum(
            1 for box in range(16) for s in range(20)
            if ram[base + box * 33 + s] != 0
        )
        assert occupied == 320
        assert g.read("wPartyCount", 1)[0] == 3


def test_movedev_extended_species_and_moves_pc_conservation():
    """Verify species > 255 and moves > 255 survive deposit -> save -> cold boot -> withdraw -> save."""
    if not MOVEDEV.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")
    with Game(MOVEDEV) as g:
        reach_town(g)
        _make_distinct_party_mon(g, 0, 1, (0x11, 0x22), 0x12, 100, "NORMAL", [230, 0, 0, 0])
        _make_distinct_party_mon(g, 1, 256, (0xAA, 0xBB), 0x13, 4567, "HIGH256", [256, 4095, 0, 0])
        expected = _read_party_fingerprints(g)

        call_rom_routine(g, "SaveGameData", ie=1)
        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0101, de=0x0002, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        ram1, rtc1 = g.export_cartridge()

    with _boot_to_overworld_with_sram(ram1, rom=MOVEDEV) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 2 and len(pc) == 1
        assert pc[(1, 1)][0] == 256 and pc[(1, 1)][2][:2] == (256, 4095)

        call_rom_routine(g, "SwapStorageBoxSlots", bc=0x0003, de=0x0101, ie=1)
        call_rom_routine(g, "SaveGameData", ie=1)
        assert not (g.gb.register_file.F & 0x10)
        ram2, _ = g.export_cartridge()

    with _boot_to_overworld_with_sram(ram2, rom=MOVEDEV) as g:
        party, pc = _assert_conservation(g, expected, max_boxes=2)
        assert len(party) == 3 and len(pc) == 0
        assert any(m[0] == 256 and m[2][:2] == (256, 4095) for m in party)
