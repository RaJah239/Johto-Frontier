"""Reproducible Battle Tower, Battle Factory, and shared facility benchmarks (M8b-1).

Measures both player-facing live gameplay routes (interrupts active, CGB double
speed, fixed RTC/RNG) and isolated routine probes, across empty (0-slot) and
full (320-slot) PCs, with handle acquisition/resolution and GC telemetry.
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game, ROM
from opening import reach_town
from battle_setup import queue_warp
from benchmark_storage import CycleProfiler, call_measured, store_slot, PC_SLOTS

TELEMETRY = (
    "SpeciesLiveWord",
    "DynStaticToLive",
    "GetFarSpeciesLive",
    "TryAcquireSpeciesHandle",
    "CollectSpeciesForOwner",
    "MoveLiveWord",
    "DynAcquireMoveWord",
    "MoveTableGarbageCollection",
)

STORAGE_HOOKS = (
    "StorageProdSaveTowerFactory",
    "StorageProdSaveTowerReward",
    "StorageProdLoadPokemonData",
)


def prepare_base_states():
    """Create saved town states with a valid committed save for empty (0) and full (320) PC."""
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        g.write("wBTChoiceOfLvlGroup", b"\x01")
        template = bytes(g.read("wPartyMon1", 48))
        town = g.save_state()

    with Game(ROM) as g:
        g.load_state(town)
        g.write("wSaveFileExists", b"\x00")
        call_measured(g, "StorageProdSaveFull")
        g.write("wSaveFileExists", b"\x01")
        ram_empty, rtc_empty = g.export_cartridge()

    with Game(ROM) as g:
        g.load_state(town)
        for n in range(320):
            box, slot = PC_SLOTS[n]
            store_slot(g, template, box, slot, n, salt=0)
        g.write("wSaveFileExists", b"\x00")
        call_measured(g, "StorageProdSaveFull")
        g.write("wSaveFileExists", b"\x01")
        ram_full, rtc_full = g.export_cartridge()

    # Boot clean live overworld states via Continue so interrupts, stack, and SRAM are live
    states = {}
    for label, ram, rtc in (("empty", ram_empty, rtc_empty), ("full", ram_full, rtc_full)):
        with Game(ROM, ram=ram, rtc=rtc) as g:
            g.gb.rtc_lock_experimental(True)
            g.hook("PlayerEvents")
            for _ in range(400):
                if "PlayerEvents" in g.hits:
                    break
                g.press("start", 2, 20)
                g.press("a", 2, 30)
            assert "PlayerEvents" in g.hits
            g.tick(10)
            g.write("wBTChoiceOfLvlGroup", b"\x01")
            g.write("sBTChoiceOfLevelGroup", b"\x01")
            states[label] = g.save_state()
    return states


def seed_rng(g, add=17, sub=83):
    g.gb.memory[g.symbol("hRandomAdd")[1]] = add
    g.gb.memory[g.symbol("hRandomSub")[1]] = sub


def call_probe(g, entry_name, watch_names=(), max_frames=3000, check_carry=True):
    """Isolated routine probe preserving rIE (VBlank enabled for MainlineAcquireSpecies)."""
    gb = g.gb
    bank, address = g.symbol(entry_name)
    stack_top = g.symbol("wStackTop")[1]
    gb.memory[0xFFFF] = 1  # VBlank enabled (required by SpeciesMainlineMode)
    gb.memory[0xFF0F] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[g.symbol("hROMBank")[1]] = bank
    gb.memory[0, 0x100:0x103] = [0x00, 0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0x00, 0x01]
    gb.register_file.SP = stack_top - 2
    gb.register_file.PC = address

    key1_before = gb.memory[0xFF4D]
    f0 = gb.frame_count
    c0 = gb._cycles()
    done = {}

    def on_ret(_):
        if not done:
            done["frames"] = gb.frame_count - f0
            done["cycles"] = gb._cycles() - c0

    prof = CycleProfiler(g, [n for n in watch_names if n != entry_name])
    gb.hook_register(0, 0x100, on_ret, None)
    try:
        for _ in range(max_frames):
            gb.tick(1, False)
            if gb.register_file.PC == 0x101:
                assert gb.register_file.SP == stack_top, entry_name
                break
        else:
            raise AssertionError(f"{entry_name} failed to return in {max_frames} frames")
        if check_carry:
            carry = bool(gb.register_file.F & 0x10)
            assert not carry, f"{entry_name} returned carry (A={gb.register_file.A})"
        snap = prof.snapshot()
        snap[entry_name] = {
            "calls": 1,
            "frames": done.get("frames", gb.frame_count - f0),
            "cycles": done.get("cycles", gb._cycles() - c0),
            "speed": "double" if (key1_before & 0x80) else "single",
        }
        return snap
    finally:
        gb.hook_deregister(0, 0x100)
        prof.close()


def run_isolated_probes(state, repeats=3):
    """Isolated routine probes (CGB double speed, fixed RNG, rIE=1)."""
    probes = [
        ("LoadOpponentTrainerAndPokemon", (), None, True),
        ("CopyBTTrainer_FromBT_OT_TowBT_OTTemp", ("StorageProdSaveTowerFactory",), "prep_bt_ot", True),
        ("LoadOpponentTrainerAndPokemonWithOTSprite", ("LoadOpponentTrainerAndPokemon", "CopyBTTrainer_FromBT_OT_TowBT_OTTemp", "StorageProdSaveTowerFactory"), None, False),
        ("ResetBattleTowerTrainersSRAM", ("StorageProdSaveTowerFactory",), None, True),
        ("BattleTowerAction_1D", ("StorageProdSaveTowerReward",), None, True),
        ("BattleTower_GenerateRandomPlayerParty", (), None, True),
        ("BattleFactory_SaveTeam", ("StorageProdSaveTowerFactory",), "prep_factory_team", True),
        ("BattleFactory_LoadTeam", (), "prep_factory_saved", True),
        ("BattleFactory_LoadBattleParty", ("BattleFactory_LoadTeam",), "prep_factory_saved", True),
        ("BattleFactory_CopyOpponentParty", (), "prep_bt_ot", False),
        ("BattleFactory_SaveOffers", (), "prep_factory_team", False),
        ("StorageProdLoadPokemonData", (), None, True),
        ("GGDungeonBag_Enter", (), None, False),
        ("GGDungeonBag_Exit", (), "prep_gg_bag", False),
    ]
    out = {}
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        for name, extra_watch, prep, check_carry in probes:
            runs = []
            for rep in range(repeats):
                g.load_state(state)
                seed_rng(g, 17, 83)
                g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
                g.write("sBTTrainers", b"\xff" * 3)
                g.write("sBTChoiceOfLevelGroup", b"\x01")
                if prep in ("prep_factory_team", "prep_factory_saved"):
                    call_probe(g, "BattleTower_GenerateRandomPlayerParty")
                    call_probe(g, "BattleFactory_SaveOffers", check_carry=False)
                    if prep == "prep_factory_saved":
                        call_probe(g, "BattleFactory_SaveTeam")
                elif prep == "prep_bt_ot":
                    call_probe(g, "LoadOpponentTrainerAndPokemon")
                elif prep == "prep_gg_bag":
                    call_probe(g, "GGDungeonBag_Enter", check_carry=False)
                seed_rng(g, 17, 83)
                watch = tuple(dict.fromkeys(extra_watch + TELEMETRY))
                snap = call_probe(g, name, watch_names=watch, max_frames=3000, check_carry=check_carry)
                runs.append(snap)
            out[name] = runs
    return out


def run_player_tower_arrival(state, repeats=3):
    """Player-facing Battle Tower room entry -> opponent arrival -> BattleMenu (interrupts active)."""
    runs = []
    watch = (
        "LoadOpponentTrainerAndPokemonWithOTSprite",
        "LoadOpponentTrainerAndPokemon",
        "CopyBTTrainer_FromBT_OT_TowBT_OTTemp",
        "StorageProdSaveTowerFactory",
        "BattleTowerBattle",
    ) + TELEMETRY
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        for _ in range(repeats):
            g.load_state(state)
            seed_rng(g, 17, 83)
            g.write("wBattleFactoryMode", b"\x00")
            g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
            g.write("sBTTrainers", b"\xff" * 3)
            prof = CycleProfiler(g, watch)
            try:
                g.hook("BattleMenu")
                g.hits.discard("BattleMenu")
                bank, addr = g.symbol("BattleTowerHallway_MapEvents")
                group, number = g.gb.memory[bank, addr + 9:addr + 11]
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                key1 = g.gb.memory[0xFF4D]
                queue_warp(g, group, number, 3, 7)
                # Advance until BattleMenu, pressing A to dismiss intro text
                g.until(lambda: "BattleMenu" in g.hits, limit=6000, button="a")
                total_f = g.gb.frame_count - f0
                total_c = g.gb._cycles() - c0
                snap = prof.snapshot()
                snap["_total_to_battle_menu"] = {
                    "frames": total_f,
                    "cycles": total_c,
                    "speed": "double" if (key1 & 0x80) else "single",
                }
                runs.append(snap)
            finally:
                prof.close()
    return runs


def run_player_factory_entry(state, repeats=3):
    """Player-facing Battle Factory room entry -> BattleFactory_Menu ready (interrupts active)."""
    runs = []
    watch = (
        "BattleFactory_Start",
        "BattleTower_GenerateRandomPlayerParty",
        "BattleFactory_SaveOffers",
        "BattleFactory_SaveTeam",
        "StorageProdSaveTowerFactory",
        "BattleFactory_LoadTeam",
    ) + TELEMETRY
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        for _ in range(repeats):
            g.load_state(state)
            seed_rng(g, 17, 83)
            g.write("wBattleFactoryMode", b"\x01")
            g.write("sNrOfBeatenBattleTowerTrainers", b"\x00")
            g.write("sBTTrainers", b"\xff" * 3)
            prof = CycleProfiler(g, watch)
            try:
                g.hook("BattleFactory_Menu")
                g.hits.discard("BattleFactory_Menu")
                bank, addr = g.symbol("BattleTowerHallway_MapEvents")
                group, number = g.gb.memory[bank, addr + 9:addr + 11]
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                key1 = g.gb.memory[0xFF4D]
                queue_warp(g, group, number, 3, 7)
                g.until(lambda: "BattleFactory_Menu" in g.hits, limit=6000)
                total_f = g.gb.frame_count - f0
                total_c = g.gb._cycles() - c0
                snap = prof.snapshot()
                snap["_total_to_factory_menu"] = {
                    "frames": total_f,
                    "cycles": total_c,
                    "speed": "double" if (key1 & 0x80) else "single",
                }
                runs.append(snap)
            finally:
                prof.close()
    return runs


def run_player_defeat_route(state, repeats=3):
    """Player-facing Script_FailedBattleTowerChallenge route (interrupts active)."""
    runs = []
    watch = (
        "StorageProdSaveTowerFactory",
        "StorageProdSaveFull",
        "SavedTheGame",
        "SaveGameData",
        "StorageCommitDraft",
    )
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        bank_cmd, addr_cmd = g.symbol("ScriptCommandTable")
        dispatch = bytes(g.gb.memory[bank_cmd, addr_cmd:addr_cmd + 512])
        sjump_op = next(
            i // 2 for i in range(0, len(dispatch), 2)
            if dispatch[i:i + 2] == g.symbol("Script_sjump")[1].to_bytes(2, "little")
        )
        # Queue farcall/sjump via Script_farjump? Script_FailedBattleTowerChallenge is in BattleTowerBattleRoom's bank.
        farjump_op = next(
            i // 2 for i in range(0, len(dispatch), 2)
            if dispatch[i:i + 2] == g.symbol("Script_farsjump")[1].to_bytes(2, "little")
        )
        script_bank, script_addr = g.symbol("Script_FailedBattleTowerChallenge")
        for _ in range(repeats):
            g.load_state(state)
            seed_rng(g, 17, 83)
            g.write("sBattleTowerChallengeState", b"\x01")  # BATTLETOWER_CHALLENGE_IN_PROGRESS
            g.write("wBattleTowerNormalPoints", b"\x05")
            prof = CycleProfiler(g, watch)
            try:
                g.hook("PlayerEvents")
                g.hits.discard("PlayerEvents")
                start_map = g.read("wMapGroup", 2)
                g.gb.memory[0, 0x104:0x108] = [
                    farjump_op, script_bank, script_addr & 0xFF, script_addr >> 8
                ]
                g.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                key1 = g.gb.memory[0xFF4D]
                # Wait until the script warps to BattleTower1F, finishes SavedTheGame, and returns to overworld
                g.until(
                    lambda: g.read("wMapGroup", 2) != start_map
                    and prof.stats["SavedTheGame"]["calls"] >= 1
                    and "PlayerEvents" in g.hits,
                    limit=6000,
                    button="a",
                )
                # Ensure SavedTheGame finished
                total_f = g.gb.frame_count - f0
                total_c = g.gb._cycles() - c0
                snap = prof.snapshot()
                snap["_total_defeat_route"] = {
                    "frames": total_f,
                    "cycles": total_c,
                    "speed": "double" if (key1 & 0x80) else "single",
                }
                runs.append(snap)
            finally:
                prof.close()
    return runs


def run_player_quicksave_quit_route(state, repeats=3):
    """Player-facing Script_DontBattleNextOpponent (Yes -> save & quit -> Reset, interrupts active)."""
    runs = []
    watch_base = [
        "StorageProdSaveOptions",
        "StorageProdSaveTowerFactory",
        "StorageCommitDraft",
    ]
    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        try:
            g.symbol("StorageProdSaveTowerFactoryOptions")
            watch_base.append("StorageProdSaveTowerFactoryOptions")
        except (KeyError, ValueError):
            pass
        watch = tuple(watch_base)
        bank_cmd, addr_cmd = g.symbol("ScriptCommandTable")
        dispatch = bytes(g.gb.memory[bank_cmd, addr_cmd:addr_cmd + 512])
        opentext_op = next(
            i // 2 for i in range(0, len(dispatch), 2)
            if dispatch[i:i + 2] == g.symbol("Script_opentext")[1].to_bytes(2, "little")
        )
        farjump_op = next(
            i // 2 for i in range(0, len(dispatch), 2)
            if dispatch[i:i + 2] == g.symbol("Script_farsjump")[1].to_bytes(2, "little")
        )
        script_bank, script_addr = g.symbol("Script_DontBattleNextOpponent")
        for _ in range(repeats):
            g.load_state(state)
            seed_rng(g, 17, 83)
            g.write("sBattleTowerChallengeState", b"\x01")
            g.write("wBTChoiceOfLvlGroup", b"\x01")
            prof = CycleProfiler(g, watch)
            try:
                g.hook("Reset")
                g.hits.discard("Reset")
                g.gb.memory[0, 0x104:0x109] = [
                    opentext_op, farjump_op, script_bank, script_addr & 0xFF, script_addr >> 8
                ]
                g.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                key1 = g.gb.memory[0xFF4D]
                # Press A to confirm "Yes" on Text_SaveAndEndTheSession, stop at Reset
                g.until(lambda: "Reset" in g.hits, limit=6000, button="a")
                total_f = g.gb.frame_count - f0
                total_c = g.gb._cycles() - c0
                snap = prof.snapshot()
                snap["_total_quicksave_quit"] = {
                    "frames": total_f,
                    "cycles": total_c,
                    "speed": "double" if (key1 & 0x80) else "single",
                }
                runs.append(snap)
            finally:
                prof.close()
    return runs


def summarize_runs(runs, key):
    frames = [r[key]["frames"] for r in runs]
    cycles = [r[key]["cycles"] for r in runs]
    calls = [r[key]["calls"] for r in runs] if "calls" in runs[0][key] else [1] * len(runs)
    speed = runs[0][key]["speed"]
    return frames, cycles, calls, speed


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repeats", type=int, default=3)
    parser.add_argument("--json", type=Path)
    args = parser.parse_args()

    print(f"ROM: {ROM.name} (repeats={args.repeats})", flush=True)
    states = prepare_base_states()
    results = {"rom": ROM.name, "repeats": args.repeats, "pc": {}}

    for pc_label in ("empty", "full"):
        print(f"\n==================== PC: {pc_label} ====================", flush=True)
        iso = run_isolated_probes(states[pc_label], repeats=args.repeats)
        tower = run_player_tower_arrival(states[pc_label], repeats=args.repeats)
        factory = run_player_factory_entry(states[pc_label], repeats=args.repeats)
        defeat = run_player_defeat_route(states[pc_label], repeats=args.repeats)
        qs_quit = run_player_quicksave_quit_route(states[pc_label], repeats=args.repeats)
        results["pc"][pc_label] = {
            "isolated": iso,
            "player_tower_arrival": tower,
            "player_factory_entry": factory,
            "player_defeat_route": defeat,
            "player_quicksave_quit": qs_quit,
        }

        print("\n-- Isolated routine probes (double speed, fixed RNG) --", flush=True)
        for name, runs in iso.items():
            f, c, _, spd = summarize_runs(runs, name)
            r0 = runs[0]
            sp_res = r0["SpeciesLiveWord"]["calls"]
            sp_acq = r0["DynStaticToLive"]["calls"] + r0["GetFarSpeciesLive"]["calls"] + r0["TryAcquireSpeciesHandle"]["calls"]
            sp_gc = r0["CollectSpeciesForOwner"]["calls"]
            mv_res = r0["MoveLiveWord"]["calls"]
            mv_acq = r0["DynAcquireMoveWord"]["calls"]
            mv_gc = r0["MoveTableGarbageCollection"]["calls"]
            print(
                f"  {name:44s}: {f} f | {c[0]:9d} cyc ({spd}) "
                f"| sp(res={sp_res},acq={sp_acq},gc={sp_gc}) mv(res={mv_res},acq={mv_acq},gc={mv_gc})",
                flush=True,
            )

        print("\n-- Player-facing Battle Tower arrival -> BattleMenu (interrupts active) --", flush=True)
        for k in (
            "_total_to_battle_menu",
            "LoadOpponentTrainerAndPokemonWithOTSprite",
            "LoadOpponentTrainerAndPokemon",
            "CopyBTTrainer_FromBT_OT_TowBT_OTTemp",
            "StorageProdSaveTowerFactory",
        ):
            f, c, calls, spd = summarize_runs(tower, k)
            print(f"  {k:44s}: {f} f | {c[0]:9d} cyc (calls={calls[0]}, {spd})", flush=True)
        t0 = tower[0]
        print(
            f"  telemetry: sp(res={t0['SpeciesLiveWord']['calls']},acq={t0['TryAcquireSpeciesHandle']['calls']},"
            f"gc={t0['CollectSpeciesForOwner']['calls']}) "
            f"mv(res={t0['MoveLiveWord']['calls']},acq={t0['DynAcquireMoveWord']['calls']},"
            f"gc={t0['MoveTableGarbageCollection']['calls']})",
            flush=True,
        )

        print("\n-- Player-facing Battle Factory entry -> BattleFactory_Menu (interrupts active) --", flush=True)
        for k in (
            "_total_to_factory_menu",
            "BattleTower_GenerateRandomPlayerParty",
            "BattleFactory_SaveOffers",
            "BattleFactory_SaveTeam",
            "StorageProdSaveTowerFactory",
            "BattleFactory_LoadTeam",
        ):
            f, c, calls, spd = summarize_runs(factory, k)
            print(f"  {k:44s}: {f} f | {c[0]:9d} cyc (calls={calls[0]}, {spd})", flush=True)
        f0 = factory[0]
        print(
            f"  telemetry: sp(res={f0['SpeciesLiveWord']['calls']},acq={f0['TryAcquireSpeciesHandle']['calls']},"
            f"gc={f0['CollectSpeciesForOwner']['calls']}) "
            f"mv(res={f0['MoveLiveWord']['calls']},acq={f0['DynAcquireMoveWord']['calls']},"
            f"gc={f0['MoveTableGarbageCollection']['calls']})",
            flush=True,
        )

        print("\n-- Player-facing Script_FailedBattleTowerChallenge (interrupts active) --", flush=True)
        for k in ("_total_defeat_route", "StorageProdSaveTowerFactory", "StorageProdSaveFull", "SavedTheGame", "StorageCommitDraft"):
            f, c, calls, spd = summarize_runs(defeat, k)
            print(f"  {k:44s}: {f} f | {c[0]:9d} cyc (calls={calls[0]}, {spd})", flush=True)

        print("\n-- Player-facing Script_DontBattleNextOpponent (interrupts active) --", flush=True)
        qs_keys = ["_total_quicksave_quit", "StorageProdSaveOptions", "StorageProdSaveTowerFactory", "StorageCommitDraft"]
        if "StorageProdSaveTowerFactoryOptions" in qs_quit[0]:
            qs_keys.insert(3, "StorageProdSaveTowerFactoryOptions")
        for k in qs_keys:
            f, c, calls, spd = summarize_runs(qs_quit, k)
            print(f"  {k:44s}: {f} f | {c[0]:9d} cyc (calls={calls[0]}, {spd})", flush=True)

    if args.json:
        args.json.write_text(json.dumps(results, indent=2) + "\n")
        print(f"\nWrote {args.json}", flush=True)


if __name__ == "__main__":
    main()
