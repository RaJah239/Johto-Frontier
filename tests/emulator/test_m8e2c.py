"""M8e-2c verification: ping-pong A/B commits, power-cut recovery, previous-gen fallback,
independent incremental write verification, and 4-root PC allocation auto-mirror."""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))

from harness import Game
from opening import reach_town
from benchmark_storage import call_measured, store_slot, PC_SLOTS


def _img_gen(g, bank):
    base = 0xA000 if bank == 1 else 0xA600
    return int.from_bytes(bytes(g.gb.memory[bank, base + 8 + i] for i in range(4)), "little")


def _img_marker(g, bank):
    base = 0xA000 if bank == 1 else 0xA600
    return g.gb.memory[bank, base + 0x1F]


def test_ping_pong_alternating_commits_and_cold_load():
    """Verify A->B->A->B alternating commits, distinct retained generations, and cold load from both banks."""
    with Game() as g:
        reach_town(g)
        _, wSaveExists = g.symbol("wSaveFileExists")
        _, wSessBank = g.symbol("wStorageSessionBank")
        _, wSessFlags = g.symbol("wStorageSessionFlags")
        _, wMoney = g.symbol("wMoney")

        # 1. First save on blank cartridge mirrors A & B at gen 0
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1
        g0 = _img_gen(g, 1)
        assert _img_gen(g, 0) == g0 and _img_marker(g, 1) == 0xA5 and _img_marker(g, 0) == 0xA5
        assert g.gb.memory[5, wSessBank] == 1 and (g.gb.memory[5, wSessFlags] & 3) == 3

        # 2. Second save commits gen+1 into Image B (bank 0) WITHOUT mirroring over Image A!
        g.gb.memory[wMoney + 2] = 0x22
        m = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m["StorageMirrorAdmittedImage"]["calls"] == 0
        assert _img_gen(g, 0) == g0 + 1 and _img_gen(g, 1) == g0
        assert g.gb.memory[5, wSessBank] == 0 and (g.gb.memory[5, wSessFlags] & 3) == 1

        # 3. Cold load while Image B (bank 0) is newest loads gen+1 (money=0x22) without mirroring!
        g.gb.memory[wMoney + 2] = 0x00
        m = call_measured(g, "StorageProdLoad", watch_names=("StorageMirrorAdmittedImage",))
        assert m["StorageMirrorAdmittedImage"]["calls"] == 0
        assert g.gb.memory[wMoney + 2] == 0x22
        assert g.gb.memory[5, wSessBank] == 0

        # 4. Third save commits gen+2 into Image A (bank 1) WITHOUT mirroring over Image B!
        g.gb.memory[wMoney + 2] = 0x33
        m = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m["StorageMirrorAdmittedImage"]["calls"] == 0
        assert _img_gen(g, 1) == g0 + 2 and _img_gen(g, 0) == g0 + 1
        assert g.gb.memory[5, wSessBank] == 1

        # 5. Cold load while Image A (bank 1) is newest loads gen+2 (money=0x33)
        g.gb.memory[wMoney + 2] = 0x00
        call_measured(g, "StorageProdLoad")
        assert g.gb.memory[wMoney + 2] == 0x33
        assert g.gb.memory[5, wSessBank] == 1


def test_ping_pong_power_cut_and_previous_generation_fallback():
    """Verify pre-commit interruption recovers G, and newest-image corruption falls back to G-1."""
    with Game() as g:
        reach_town(g)
        _, wSaveExists = g.symbol("wSaveFileExists")
        _, wMoney = g.symbol("wMoney")

        # Establish A=gen0, B=gen1 (money=0x11 -> 0x22)
        g.gb.memory[wMoney + 2] = 0x11
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1
        g.gb.memory[wMoney + 2] = 0x22
        call_measured(g, "StorageProdSaveFull")
        gen1 = _img_gen(g, 0)

        # 1. Inject precommit write-guard failure during B->A save (trying to write money=0x33)
        g.gb.memory[wMoney + 2] = 0x33
        bg, ag = g.symbol("StorageSealDraft.write_guard")
        fired = [0]

        def fail_once(_):
            if not fired[0]:
                fired[0] = 1
                g.gb.memory[g.gb.register_file.HL] = 0x00

        g.gb.hook_register(bg, ag + 2, fail_once, None)
        try:
            failed = False
            try:
                call_measured(g, "StorageProdSaveFull")
            except AssertionError:
                failed = True
            assert failed and fired[0] == 1
        finally:
            g.gb.hook_deregister(bg, ag + 2)

        # Cold load recovers intact gen1 (money=0x22), never partial 0x33
        g.gb.memory[wMoney + 2] = 0x00
        call_measured(g, "StorageProdLoad")
        assert g.gb.memory[wMoney + 2] == 0x22

        # 2. Now commit gen2 (money=0x44) into Image B (bank 0) while Image A holds gen1 (money=0x22)
        g.gb.memory[wMoney + 2] = 0x44
        call_measured(g, "StorageProdSaveFull")
        # Corrupt newest Image B's payload (bank 0:$a700)
        g.gb.memory[0, 0xA700] ^= 0xFF
        # Cold load must fall back to previous generation Image A (money=0x22) cleanly!
        g.gb.memory[wMoney + 2] = 0x00
        call_measured(g, "StorageProdLoad")
        assert g.gb.memory[wMoney + 2] == 0x22


def test_incremental_capture_write_fault_rejected():
    """Verify M8e-2b Gap 2A: wrong write during StorageCaptureOptions is rejected before CRC update."""
    with Game() as g:
        reach_town(g)
        _, wSaveExists = g.symbol("wSaveFileExists")
        _, wOptions = g.symbol("wOptions")

        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1
        g.gb.memory[wOptions] = 0x03

        # Corrupt the byte written by StorageCaptureOptions.write_options right after res NO_TEXT_SCROLL, [hl]
        bo, ao = g.symbol("StorageCaptureOptions.write_options")
        fired = [0]

        def corrupt_opt(_):
            if not fired[0]:
                fired[0] = 1
                g.gb.memory[g.gb.register_file.HL] ^= 0x0F

        g.gb.hook_register(bo, ao + 2, corrupt_opt, None)
        try:
            failed = False
            try:
                call_measured(g, "StorageProdSaveOptions")
            except AssertionError:
                failed = True
            assert failed and fired[0] == 1, "Corrupted incremental capture write must be rejected!"
        finally:
            g.gb.hook_deregister(bo, ao + 2)


def test_full_pc_auto_mirror_fallback_and_modified_pool_corruption():
    """Verify 4-root allocation auto-mirror under full-PC pressure and modified-pool corruption rejection."""
    with Game() as g:
        reach_town(g)
        _, wSaveExists = g.symbol("wSaveFileExists")
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[wSaveExists] = 1

        # Fill all 320 PC slots and save
        template = bytes(g.read("wPartyMon1", 48))
        for i in range(320):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=0)
        call_measured(g, "StorageProdSaveFull")

        # Modify 15 PC mons in one cycle (MIN_MONDB_SLACK=10, 28 spare -> 13 <= 14 free -> triggers auto-mirror!)
        for i in range(15):
            box, slot = PC_SLOTS[i]
            store_slot(g, template, box, slot, i, salt=3)
        m = call_measured(g, "StorageProdSaveFull", watch_names=("StorageMirrorAdmittedImage",))
        assert m["StorageMirrorAdmittedImage"]["calls"] == 1, "Auto-mirror must trigger when free <= 14!"
        # After auto-mirror, both images hold the same generation and 28 spare slots are restored
        assert _img_gen(g, 0) == _img_gen(g, 1)

        # Verify Gap 2B: corrupting record R1 in Pool 0 and then modifying a DIFFERENT record R2 in Pool 0
        # causes StorageScanPool to reject R1 immediately (never legitimising R1!), and cold load repairs R1.
        slot0 = g.gb.memory[1, 0xB84E]
        pool0_bit = g.gb.memory[1, 0xB84E + 20] & 1
        rec0_bank = 2 + pool0_bit
        rec0_addr = 0xA000 + (slot0 - 1) * 47 + 5
        orig_byte = g.gb.memory[rec0_bank, rec0_addr]
        g.gb.memory[rec0_bank, rec0_addr] = orig_byte ^ 0xAA

        # Edit a different PC slot (slot 1) and try to save -> MUST FAIL!
        box1, s1 = PC_SLOTS[1]
        store_slot(g, template, box1, s1, 1, salt=9)
        failed = False
        try:
            call_measured(g, "StorageProdSaveFull")
        except AssertionError:
            failed = True
        assert failed, "Modified pool containing corrupted record R1 must reject save!"

        # Cold load detects and parity-repairs R1!
        m_load = call_measured(g, "StorageProdLoad", watch_names=("StorageRepairAndRecover",))
        assert m_load["StorageRepairAndRecover"]["calls"] == 1
        new_slot0 = g.gb.memory[1, 0xB84E]
        new_bank0 = 2 + (g.gb.memory[1, 0xB84E + 20] & 1)
        new_addr0 = 0xA000 + (new_slot0 - 1) * 47 + 5
        assert g.gb.memory[new_bank0, new_addr0] == orig_byte
