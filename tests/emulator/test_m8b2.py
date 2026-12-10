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

        # Inject failure right after capture (offset 15 of StorageScopedGroup), before StorageCommitDraft
        bank, addr = g.symbol("StorageScopedGroup")
        g.gb.hook_register(bank, addr + 15, fail_capture, None)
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
