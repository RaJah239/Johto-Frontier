"""M8b-2: targeted verification of combined Battle Tower defeat and quick-save-quit transactions."""
import sys
from pathlib import Path
import pytest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game, ROM, read_identity
from test_debug_gift_save import continue_game
from benchmark_facilities import prepare_base_states, seed_rng
from benchmark_storage import CycleProfiler


@pytest.fixture(scope="module")
def base_states():
    return prepare_base_states()


def _script_opcodes(g):
    bank_cmd, addr_cmd = g.symbol("ScriptCommandTable")
    dispatch = bytes(g.gb.memory[bank_cmd, addr_cmd:addr_cmd + 512])

    def op(name):
        ptr = g.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == ptr)

    return op


def _queue_script(g, label, with_opentext=False):
    op = _script_opcodes(g)
    bank, addr = g.symbol(label)
    seq = [op("farsjump"), bank, addr & 0xFF, addr >> 8]
    if with_opentext:
        seq = [op("opentext")] + seq
    g.gb.memory[0, 0x104:0x104 + len(seq)] = seq
    g.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


def _seed_in_progress_challenge(g):
    """Commit an active Battle Tower challenge (state=2 IN_PROGRESS, points=5) as the durable baseline."""
    from benchmark_facilities import call_probe
    g.write("sBattleTowerChallengeState", b"\x02")  # BATTLETOWER_CHALLENGE_IN_PROGRESS
    g.write("sBTChoiceOfLevelGroup", b"\x01")
    g.write("wBTChoiceOfLvlGroup", b"\x01")
    g.write("wBattleTowerNormalPoints", b"\x05")
    call_probe(g, "StorageProdSaveFull")
    ram, rtc = g.export_cartridge()
    return ram, rtc


def _boot_overworld(ram, rtc):
    g = Game(ROM, ram=ram, rtc=rtc)
    g.gb.rtc_lock_experimental(True)
    continue_game(g)
    g.tick(10)
    return g


@pytest.mark.parametrize("pc_kind", ["empty", "full"])
def test_defeat_commits_cancellation_points_and_map_in_one_transaction(base_states, pc_kind):
    with Game(ROM) as g:
        g.load_state(base_states[pc_kind])
        ram, rtc = _seed_in_progress_challenge(g)

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        party_before = read_identity(g, "wPartySpecies", 7)
        prof = CycleProfiler(g, ("StorageProdSaveTowerFactory", "StorageProdSaveFull", "SavedTheGame", "StorageCommitDraft"))
        try:
            g.hook("PlayerEvents")
            g.hits.discard("PlayerEvents")
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["SavedTheGame"]["calls"] >= 1
                and "PlayerEvents" in g.hits,
                limit=6000,
                button="a",
            )
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 0
        assert snap["StorageProdSaveFull"]["calls"] == 1
        assert snap["StorageCommitDraft"]["calls"] == 1
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 0  # BATTLETOWER_NO_CHALLENGE
        assert g.read("wBattleTowerNormalPoints")[0] == 0
        assert g.read("wMapGroup", 2) != start_map
        assert read_identity(g, "wPartySpecies", 7) == party_before


def test_defeat_falls_back_to_scoped_cancel_when_quicksave_refused(base_states):
    """If TryQuickSave returns FALSE (player refuses overwrite of another player's save),
    Script_FailedBattleTowerChallenge falls back to BATTLETOWERACTION_CHALLENGECANCELED."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        ram, rtc = _seed_in_progress_challenge(g)

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        # Change live player ID so AskOverwriteSaveFile prompts and pressing B refuses it
        old_id = g.read("wPlayerID", 2)
        g.write("wPlayerID", bytes((old_id[0] ^ 0xFF, old_id[1] ^ 0x55)))
        prof = CycleProfiler(g, ("StorageProdSaveTowerFactory", "StorageProdSaveFull", "StorageCommitDraft"))
        try:
            g.hook("PlayerEvents")
            g.hits.discard("PlayerEvents")
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["StorageProdSaveTowerFactory"]["calls"] >= 1
                and "PlayerEvents" in g.hits,
                limit=6000,
                button="b",
            )
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveFull"]["calls"] == 0
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 1
        assert snap["StorageCommitDraft"]["calls"] == 1
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 0


def test_defeat_power_cut_before_commit_recovers_in_progress_state(base_states):
    """Power cut right at StorageCommitDraft.commit during defeat must recover the
    previous committed image with BATTLETOWER_CHALLENGE_IN_PROGRESS (no defeat avoidance)."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        ram, rtc = _seed_in_progress_challenge(g)

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        cut_ram = []

        def on_commit(_):
            if not cut_ram:
                # Snapshot all 4 SRAM banks right BEFORE $a5 is written (true pre-commit cut)
                cut_ram.append(b"".join(
                    bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes((g.gb.memory[b, 0xBFFF],))
                    for b in range(4)
                ))

        g.gb.hook_register(*g.symbol("StorageCommitDraft.commit"), on_commit, None)
        _queue_script(g, "Script_FailedBattleTowerChallenge")
        g.until(lambda: bool(cut_ram), limit=6000, button="a", step=1)
        _, rtc_cut = g.export_cartridge()
        ram_cut = cut_ram[0]

    with _boot_overworld(ram_cut, rtc_cut) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 2  # BATTLETOWER_CHALLENGE_IN_PROGRESS
        assert g.read("wBattleTowerNormalPoints")[0] == 5


@pytest.mark.parametrize("pc_kind", ["empty", "full"])
def test_quicksave_quit_commits_options_and_tower_state_atomically(base_states, pc_kind):
    with Game(ROM) as g:
        g.load_state(base_states[pc_kind])
        ram, rtc = _seed_in_progress_challenge(g)

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        party_before = read_identity(g, "wPartySpecies", 7)
        new_opts = bytes((0x03, 0x01, 0x02, 0x00, 0x01, 0x02, 0x03))
        g.write("wOptions", new_opts)
        g.write("wBTChoiceOfLvlGroup", b"\x02")
        prof = CycleProfiler(
            g,
            ("StorageProdSaveOptions", "StorageProdSaveTowerFactory",
             "StorageProdSaveTowerFactoryOptions", "StorageCommitDraft"),
        )
        try:
            g.hook("Reset")
            g.hits.discard("Reset")
            _queue_script(g, "Script_DontBattleNextOpponent", with_opentext=True)
            g.until(lambda: "Reset" in g.hits, limit=6000, button="a")
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveOptions"]["calls"] == 0
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 0
        assert snap["StorageProdSaveTowerFactoryOptions"]["calls"] == 1
        assert snap["StorageCommitDraft"]["calls"] == 1
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 1  # BATTLETOWER_SAVED_AND_LEFT
        assert g.read("sBTChoiceOfLevelGroup")[0] == 2
        assert g.read("wOptions", 7) == new_opts
        assert read_identity(g, "wPartySpecies", 7) == party_before


def test_quicksave_quit_does_not_reset_on_commit_failure(base_states):
    """If StorageProdSaveTowerFactoryOptions fails precommit, Script_DontBattleNextOpponent
    must recover the committed image and NOT play SFX_SAVE or call Reset."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        ram, rtc = _seed_in_progress_challenge(g)

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        old_opts = bytes(g.read("wOptions", 7))
        g.write("wOptions", bytes((0x03, 0x01, 0x02, 0x00, 0x01, 0x02, 0x03)))
        injected = []

        def fail_capture(_):
            injected.append(1)
            g.gb.register_file.A = 1
            g.gb.register_file.F |= 0x10

        # Inject precommit failure right after capture, before StorageCommitDraft publishes
        bank, addr = g.symbol("StorageSealDraft.write_guard")
        def _corrupt_guard(_):
            injected.append(1)
            g.gb.memory[g.gb.register_file.HL] = 0x00
        g.gb.hook_register(bank, addr + 2, _corrupt_guard, None)
        for name in ("Reset", "StorageRecoverCommitted"):
            g.hook(name)
            g.hits.discard(name)
        _queue_script(g, "Script_DontBattleNextOpponent", with_opentext=True)
        g.until(lambda: "StorageRecoverCommitted" in g.hits, limit=6000, button="a")
        g.tick(120)
        assert injected and "StorageRecoverCommitted" in g.hits
        assert "Reset" not in g.hits
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 2  # rolled back to IN_PROGRESS
        assert g.read("wOptions", 7) == old_opts


# ---- M8b-3 final verification tests ----

def test_m8b3_defeat_power_cut_forfeits_on_tower1f_reentry(base_states):
    """After a pre-$a5 power cut during defeat, cold-booting into BattleTower1F
    with SCENE_BATTLETOWER1F_CHECKSTATE must trigger BattleTower_LeftWithoutSaving,
    forfeit the challenge (state -> 0), and never resume or award a win."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        ram_t, rtc_t = _seed_in_progress_challenge(g)

    with _boot_overworld(ram_t, rtc_t) as g:
        seed_rng(g, 17, 83)
        cut_ram = []

        def on_commit(_):
            if not cut_ram:
                cut_ram.append(b"".join(
                    bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes((g.gb.memory[b, 0xBFFF],))
                    for b in range(4)
                ))

        g.gb.hook_register(*g.symbol("StorageCommitDraft.commit"), on_commit, None)
        _queue_script(g, "Script_FailedBattleTowerChallenge")
        g.until(lambda: bool(cut_ram), limit=6000, button="a", step=1)
        _, rtc_cut = g.export_cartridge()
        ram_cut = cut_ram[0]

    # Cold-boot on the interrupted cartridge, then enter BattleTower1F with SCENE_BATTLETOWER1F_CHECKSTATE (0)
    with _boot_overworld(ram_cut, rtc_cut) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 2  # recovered IN_PROGRESS
        g.write("wBattleTower1FSceneID", b"\x00")
        prof = CycleProfiler(g, ("StorageProdSaveTowerFactory", "BattleTower_GiveReward"))
        try:
            op = _script_opcodes(g)
            # Warp to BATTLE_TOWER_1F (0x11, 0x04) at (7, 7)
            g.gb.memory[0, 0x104:0x10a] = [op("warp"), 0x11, 0x04, 7, 7, op("end")]
            g.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
            g.until(
                lambda: g.read("sBattleTowerChallengeState")[0] == 0
                and prof.stats["StorageProdSaveTowerFactory"]["calls"] >= 1,
                limit=4000,
                button="a",
            )
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 1
        assert snap["BattleTower_GiveReward"]["calls"] == 0
        assert g.read("sBattleTowerChallengeState")[0] == 0  # forfeited & canceled
        assert g.read("wBattleTower1FSceneID")[0] == 1  # SCENE_BATTLETOWER1F_NOOP


def test_m8b3_defeat_actual_quicksave_failure_triggers_fallback_and_both_fail_rolls_back(base_states):
    """Case A: StorageProdSaveFull fails precommit inside TryQuickSave -> TryQuickSave returns FALSE
    -> fallback BATTLETOWERACTION_CHALLENGECANCELED runs and persists state=0.
    Case B: Both StorageProdSaveFull and fallback fail -> working & persistent state both roll back to 2."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        ram, rtc = _seed_in_progress_challenge(g)

    # Case A: fail 1st StorageSealDraft only (StorageProdSaveFull), let 2nd (fallback) succeed
    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        calls = []
        b_g, a_g = g.symbol("StorageSealDraft.write_guard")

        def fail_guard_once(_):
            calls.append(1)
            if len(calls) == 1:
                g.gb.memory[g.gb.memory[5, 0xD547], g.gb.register_file.HL - 1] ^= 0xFF

        g.gb.hook_register(b_g, a_g, fail_guard_once, None)
        prof = CycleProfiler(g, ("StorageProdSaveFull", "StorageProdSaveTowerFactory", "StorageAbortTransaction"))
        try:
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["StorageProdSaveTowerFactory"]["calls"] >= 1,
                limit=6000,
                button="a",
            )
            for _ in range(30):
                g.press("a", 4, 4)
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveFull"]["calls"] == 1, snap
        assert snap["StorageAbortTransaction"]["calls"] == 1, snap
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 1, snap
        assert g.read("sBattleTowerChallengeState")[0] == 0
        ram_a, rtc_a = g.export_cartridge()

    with _boot_overworld(ram_a, rtc_a) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 0  # fallback persisted cancellation!

    # Case B: fail BOTH StorageProdSaveFull AND fallback StorageProdSaveTowerFactory
    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        start_map = g.read("wMapGroup", 2)
        b_g, a_g = g.symbol("StorageSealDraft.write_guard")

        def fail_guard_always(_):
            g.gb.memory[g.gb.memory[5, 0xD547], g.gb.register_file.HL - 1] ^= 0xFF

        g.gb.hook_register(b_g, a_g, fail_guard_always, None)
        prof = CycleProfiler(g, ("StorageProdSaveFull", "StorageProdSaveTowerFactory", "StorageAbortTransaction"))
        try:
            _queue_script(g, "Script_FailedBattleTowerChallenge")
            g.until(
                lambda: g.read("wMapGroup", 2) != start_map
                and prof.stats["StorageAbortTransaction"]["calls"] >= 2,
                limit=6000,
                button="a",
            )
            g.tick(10)
            snap = prof.snapshot()
        finally:
            prof.close()
        assert snap["StorageProdSaveFull"]["calls"] == 1, snap
        assert snap["StorageProdSaveTowerFactory"]["calls"] == 1, snap
        assert snap["StorageAbortTransaction"]["calls"] == 2, snap
        assert g.read("sBattleTowerChallengeState")[0] == 2  # working SRAM rolled back cleanly
        ram_b, rtc_b = g.export_cartridge()

    with _boot_overworld(ram_b, rtc_b) as g:
        assert g.read("sBattleTowerChallengeState")[0] == 2  # persistent SRAM consistent


def test_m8b3_quicksave_quit_failure_continues_to_next_battle(base_states):
    """After a precommit failure in Script_DontBattleNextOpponent, continuing through
    Script_ContinueAndBattleNextOpponent must roll back state/options, preserve streak
    history and party, and prepare the next opponent cleanly to BattleMenu."""
    with Game(ROM) as g:
        g.load_state(base_states["empty"])
        from benchmark_facilities import call_probe
        g.write("sBattleTowerChallengeState", b"\x02")
        g.write("sBTChoiceOfLevelGroup", b"\x01")
        g.write("wBTChoiceOfLvlGroup", b"\x01")
        g.write("sNrOfBeatenBattleTowerTrainers", b"\x01")
        g.write("sBTTrainers", bytes((10, 0xFF, 0xFF)))
        call_probe(g, "StorageProdSaveFull")
        ram, rtc = g.export_cartridge()

    with _boot_overworld(ram, rtc) as g:
        seed_rng(g, 17, 83)
        old_opts = bytes(g.read("wOptions", 7))
        party_before = read_identity(g, "wPartySpecies", 7)
        g.write("wOptions", bytes((0x03, 0x01, 0x02, 0x00, 0x01, 0x02, 0x03)))
        # Fail only the 1st StorageSealDraft (the quick-save commit), allowing the next battle's
        # CopyBTTrainer_FromBT_OT_TowBT_OTTemp commit to succeed cleanly!
        fails = []
        b_g, a_g = g.symbol("StorageSealDraft.write_guard")

        def fail_first_only(_):
            fails.append(1)
            if len(fails) == 1:
                g.gb.memory[g.gb.memory[5, 0xD547], g.gb.register_file.HL - 1] ^= 0xFF

        g.gb.hook_register(b_g, a_g, fail_first_only, None)
        for name in ("Reset", "StorageAbortTransaction", "LoadOpponentTrainerAndPokemon", "BattleMenu"):
            g.hook(name)
            g.hits.discard(name)
        _queue_script(g, "Script_DontBattleNextOpponent", with_opentext=True)
        g.until(lambda: "BattleMenu" in g.hits, limit=6000, button="a")
        assert "StorageAbortTransaction" in g.hits
        assert "Reset" not in g.hits
        assert "LoadOpponentTrainerAndPokemon" in g.hits
        assert g.read("sBTTrainers", 1)[0] == 10  # prior opponent history preserved
        assert g.read("sNrOfBeatenBattleTowerTrainers")[0] == 2  # incremented for next battle
        assert read_identity(g, "wPartySpecies", 7) == party_before
        # Confirm options were NOT committed to the saved image
        ram2, rtc2 = g.export_cartridge()

    with _boot_overworld(ram2, rtc2) as g:
        assert g.read("wOptions", 7) == old_opts
        assert g.read("sBattleTowerChallengeState")[0] == 2


@pytest.mark.parametrize("pc_kind", ["empty", "full"])
def test_m8b3_interactive_factory_exchange_end_to_end(base_states, pc_kind):
    """Exercise the real interactive BattleFactory_Menu exchange route (entry -> initial rental
    swap -> BattleFactory_SaveTeam -> LoadPokemonData -> cold reload) on empty & full PC."""
    with Game(ROM) as g:
        g.load_state(base_states[pc_kind])
        seed_rng(g, 17, 83)
        party_before = read_identity(g, "wPartySpecies", 7)
        g.write("wBattleFactoryMode", b"\x01")
        g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
        g.write("sBTTrainers", b"\xFF" * 3)
        watch = (
            "BattleFactory_Start",
            "BattleFactory_SaveTeam",
            "StorageProdSaveTowerFactory",
            "BattleFactory_LoadTeam",
            "StorageProdLoadPokemonData",
        )
        prof = CycleProfiler(g, watch)
        try:
            g.hook("BattleFactory_Menu")
            g.hits.discard("BattleFactory_Menu")
            bank, addr = g.symbol("BattleTowerHallway_MapEvents")
            group, number = g.gb.memory[bank, addr + 9:addr + 11]
            from battle_setup import queue_warp
            queue_warp(g, group, number, 3, 7)
            g.until(lambda: "BattleFactory_Menu" in g.hits, limit=6000)
            g.tick(30)  # let menu finish loading screen
            # Snapshot team & offers before interactive swap
            team_before = bytes(g.read("sBattleFactoryTeam", 428))
            # Interactive menu: starts in FACTORY_REVIEW_TEAM at Continue (cursor=6).
            # Right -> Exchange (7), A -> FACTORY_SELECT_OUTGOING (cursor=0), A -> select mon 0,
            # Up -> Exchange/Next (cursor=7), A -> FACTORY_SELECT_INCOMING (cursor=0), A -> select offer 0,
            # Up -> Confirm Exchange (cursor=7), A -> BattleFactory_CommitExchange -> BattleFactory_SaveTeam,
            # A -> Continue (exits BattleFactory_Menu -> LoadPokemonData).
            f_swap0 = g.gb.frame_count
            c_swap0 = g.gb._cycles()
            for btn in ("right", "a", "a", "up", "a", "a", "up", "a"):
                g.press(btn, 2, 20)
            g.until(lambda: prof.stats["BattleFactory_SaveTeam"]["calls"] >= 2, limit=2000)
            g.press("a", 2, 20)  # Continue from FACTORY_REVIEW_FINAL_TEAM
            g.until(lambda: prof.stats["StorageProdLoadPokemonData"]["calls"] >= 1, limit=2000, button="a")
            f_swap = g.gb.frame_count - f_swap0
            c_swap = g.gb._cycles() - c_swap0
            snap = prof.snapshot()
        finally:
            prof.close()

        team_after = bytes(g.read("sBattleFactoryTeam", 428))
        assert team_after != team_before  # exchange actually mutated the saved rental team!
        assert team_after[0] == 6  # all 6 rental members preserved
        assert snap["BattleFactory_SaveTeam"]["calls"] == 2
        assert snap["StorageProdSaveTowerFactory"]["calls"] >= 2
        assert snap["StorageProdLoadPokemonData"]["calls"] >= 1
        # Original player party restored after Factory menu exit
        assert read_identity(g, "wPartySpecies", 7) == party_before
        print(
            f"FACTORY_EXCHANGE[{pc_kind}]: swap+exit={f_swap}f ({c_swap} cyc), "
            f"SaveTeam(x2)={snap['BattleFactory_SaveTeam']['frames']}f "
            f"({snap['BattleFactory_SaveTeam']['cycles']} cyc), "
            f"LoadPokemonData={snap['StorageProdLoadPokemonData']['frames']}f "
            f"({snap['StorageProdLoadPokemonData']['cycles']} cyc)"
        )
        ram2, rtc2 = g.export_cartridge()

    # Cold reload verifies exchanged rental team persisted cleanly
    with _boot_overworld(ram2, rtc2) as g:
        assert bytes(g.read("sBattleFactoryTeam", 428)) == team_after
        assert read_identity(g, "wPartySpecies", 7) == party_before


def test_m8b3_forced_gc_under_full_handle_tables(base_states):
    """Representative worst-case GC probe: fill both the 100-entry species table and 230-entry
    move table with reclaimable unreferenced handles, then run Tower opponent generation,
    Factory rental generation, Factory team load, and party restoration."""
    from benchmark_facilities import call_probe

    def fill_reclaimable_tables(g, clear_existing=False):
        # Fill unused slots (or all slots when clear_existing=True with empty party/OTParty)
        # of species table (1..100) and move table (1..230) in WRAM bank 3 with valid reclaimable
        # words not referenced by any root, so the next acquisition forces GC.
        m = g.gb.memory
        sp_base = g.symbol("wPokemonIndexTableEntries")[1]
        sp_used = g.symbol("wPokemonIndexTableUsedSlots")[1]
        sp_recent = g.symbol("wPokemonIndexTableLastAllocated")[1]
        sp_cache = g.symbol("wPokemonIndexTableEntryCache")[1]
        for i in range(8):
            m[3, sp_recent + i] = 0
        for i in range(16):
            m[3, sp_cache + i] = 0
        for idx in range(100):
            if clear_existing or (m[3, sp_base + 2 * idx] == 0 and m[3, sp_base + 2 * idx + 1] == 0):
                word = 240 + (idx % 14)
                m[3, sp_base + 2 * idx] = word & 0xFF
                m[3, sp_base + 2 * idx + 1] = word >> 8
        m[3, sp_used] = 100

        mv_base = g.symbol("wMoveIndexTableEntries")[1]
        mv_used = g.symbol("wMoveIndexTableUsedSlots")[1]
        mv_recent = g.symbol("wMoveIndexTableLastAllocated")[1]
        mv_cache = g.symbol("wMoveIndexTableEntryCache")[1]
        for i in range(16):
            m[3, mv_recent + i] = 0
            m[3, mv_cache + i] = 0
        for idx in range(230):
            if clear_existing or (m[3, mv_base + 2 * idx] == 0 and m[3, mv_base + 2 * idx + 1] == 0):
                word = 240 + (idx % 14)
                m[3, mv_base + 2 * idx] = word & 0xFF
                m[3, mv_base + 2 * idx + 1] = word >> 8
        m[3, mv_used] = 230

    watch = ("CollectSpeciesForOwner", "_MoveTableGarbageCollection")
    with Game(ROM) as g:
        # 1. Tower opponent generation under full tables
        g.load_state(base_states["empty"])
        party_before = read_identity(g, "wPartySpecies", 7)
        seed_rng(g, 17, 83)
        fill_reclaimable_tables(g)
        s_tower = call_probe(g, "LoadOpponentTrainerAndPokemon", watch_names=watch)
        assert read_identity(g, "wPartySpecies", 7) == party_before

        # 2. Factory rental generation under full tables
        g.load_state(base_states["empty"])
        seed_rng(g, 17, 83)
        fill_reclaimable_tables(g)
        s_gen = call_probe(g, "BattleTower_GenerateRandomPlayerParty", watch_names=watch)

        # 3. Factory team load under full tables (clear live party so loaded handles aren't pre-cached)
        g.load_state(base_states["empty"])
        seed_rng(g, 17, 83)
        call_probe(g, "BattleTower_GenerateRandomPlayerParty")
        call_probe(g, "BattleFactory_SaveOffers", check_carry=False)
        call_probe(g, "BattleFactory_SaveTeam")
        g.write("wPartyCount", b"\x00")
        g.write("wPartySpecies", b"\xff" * 7)
        g.write("wOTPartyCount", b"\x00")
        g.write("wOTPartySpecies", b"\xff" * 7)
        fill_reclaimable_tables(g, clear_existing=True)
        s_load = call_probe(g, "BattleFactory_LoadTeam", watch_names=watch)

        # 4. Party restoration under full tables (clear live party so restored handles aren't pre-cached)
        g.load_state(base_states["empty"])
        party_before = read_identity(g, "wPartySpecies", 7)
        g.write("wPartyCount", b"\x00")
        g.write("wPartySpecies", b"\xff" * 7)
        g.write("wOTPartyCount", b"\x00")
        g.write("wOTPartySpecies", b"\xff" * 7)
        fill_reclaimable_tables(g, clear_existing=True)
        s_rest = call_probe(g, "StorageProdLoadPokemonData", watch_names=watch)
        assert read_identity(g, "wPartySpecies", 7) == party_before

        for label, s, key in [
            ("TowerGen", s_tower, "LoadOpponentTrainerAndPokemon"),
            ("FactoryGen", s_gen, "BattleTower_GenerateRandomPlayerParty"),
            ("FactoryLoad", s_load, "BattleFactory_LoadTeam"),
            ("PartyRestore", s_rest, "StorageProdLoadPokemonData"),
        ]:
            print(
                f"FORCED_GC[{label}]: {s[key]['frames']}f ({s[key]['cycles']} cyc) "
                f"sp_gc={s['CollectSpeciesForOwner']['calls']} "
                f"mv_gc={s['_MoveTableGarbageCollection']['calls']}"
            )
        # Confirm GC actually fired under full tables
        assert s_tower["CollectSpeciesForOwner"]["calls"] >= 1
        assert s_gen["CollectSpeciesForOwner"]["calls"] >= 1
        assert s_load["CollectSpeciesForOwner"]["calls"] >= 1
        assert s_load["_MoveTableGarbageCollection"]["calls"] >= 1
        assert s_rest["CollectSpeciesForOwner"]["calls"] >= 1
        assert s_rest["_MoveTableGarbageCollection"]["calls"] >= 1

