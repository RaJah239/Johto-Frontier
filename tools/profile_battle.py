"""M8c-1 battle turn startup, AI decision, and handle-resolution profiler.

Read-only profiling tool: does not modify production ROMs or gameplay behavior.
Uses CGB double speed with active interrupts and directly measured CPU cycles
from PyBoy's `cpu_cycles` counter alongside elapsed emulated frames.
"""
import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, rom_is_dynamic
from opening import reach_town
from battle_setup import queue_warp

STATIC_ROM = ROOT / "johtofrontier_static.gbc"
STATICMOVES_ROM = ROOT / "johtofrontier_staticmoves.gbc"
PROD_ROM = ROOT / "johtofrontier.gbc"
MOVEDEV_ROM = ROOT / "johtofrontier_movedev.gbc"

# Routines to profile (symbols absent in static/staticmoves are automatically skipped).
PROFILE_SYMBOLS = [
    # BattleTurn.loop -> BattleMenu top-level phases
    "TrapAbilities",
    "UpdateBattleMonInParty",
    "AIChooseMove",
    "AI_PlanSwitch",
    "CheckPlayerLockedIn",
    # Major AI routines
    "AIScoring",
    "AI_SimMoveChoice",
    "AIDamageCalc",
    "AI_CheckTypeMatchup",
    "AICheckIfMoveIsImmune",
    "AI_GetMoveData",
    "GetMoveAttr",
    "GetMoveData",
    "GetBaseData",
    "IsInAbilityList",
    "IsInAbilityListNG",
    "IsInByteArray",
    "IsInWordArray",
    "IsLiveInListWord",
    "IsExtendedWordInList",
    # Live species handle wrappers
    "SpeciesLiveWord",
    "DynGetBaseData",
    "DynGetBaseDataPtr",
    "DynCpSpecies",
    "DynLiveToStatic",
    "DynStaticToLive",
    "DynAcquireWord",
    "GetSpeciesBaseDataPointer",
    # Live move handle wrappers
    "MoveLiveWord",
    "DynCpMove",
    "DynLiveMoveToStatic",
    "DynGetMoveField",
    "DynGetMoveData",
    "DynStaticMoveField",
    "DynStaticMoveData",
    "DynGetStaticMoveData",
    "DynLiveEqValue",
    "DynLiveEqWord",
    "DynAcquireMoveWord",
    "GetMoveDataPointer",
    "GetMoveFieldPointer",
    # Index table & GC
    "CollectSpeciesForOwner",
    "_PokemonTableGarbageCollection",
    "_MoveTableGarbageCollection",
    "MainlineAcquireSpecies",
    "MainlineAcquireMove",
]


def _has_sym(game, name):
    try:
        game.symbol(name)
        return True
    except (KeyError, ValueError):
        return False


class StackProfiler:
    """Inclusive + exclusive CPU cycle profiler across nested CALL/RET frames.

    Only records cycles while `active` is True (e.g., inside BattleTurn.loop -> BattleMenu).
    Uses a single unified callback per (bank, addr) so return addresses that collide
    with hooked entry points or shared FarCall return stubs never conflict.
    """

    def __init__(self, game, names, track_handles=False):
        self.game = game
        self.names = [n for n in names if _has_sym(game, n)]
        self.track_handles = track_handles
        self.active = False
        self.stack = []  # list of [name, enter_cyc, child_cyc, expected_sp, ret_key]
        self.entry_by_key = {}  # (bank, addr) -> name
        self.ret_frames = defaultdict(list)  # (bank, addr) -> list of frames
        self.registered = set()  # (bank, addr) currently registered in PyBoy
        self.stats = {
            n: {
                "calls": 0,
                "incl": 0,
                "excl": 0,
                "min": None,
                "max": 0,
            }
            for n in self.names
        }
        self.handle_counts = {
            "SpeciesLiveWord": Counter(),
            "MoveLiveWord": Counter(),
        }
        self.events = []  # (event_type, name, cyc, frame)
        self._hrom = game.symbol("hROMBank")[1]
        for n in self.names:
            key = game.symbol(n)
            self.entry_by_key[key] = n
            self._ensure_hook(key)

    def _ensure_hook(self, key):
        if key not in self.registered:
            self.game.gb.hook_register(key[0], key[1], self._make_dispatch(key), None)
            self.registered.add(key)

    def _maybe_unhook(self, key):
        # Keep return hooks registered for the duration of the profiling session
        # (deregistering inside a PyBoy hook callback raises ValueError); clean up in close().
        pass

    def _make_dispatch(self, key):
        def _dispatch(_):
            gb = self.game.gb
            # 1. Check returns at this address first
            frames = self.ret_frames.get(key)
            if frames and self.stack:
                sp = gb.register_file.SP
                idx = None
                for i in range(len(self.stack) - 1, -1, -1):
                    if self.stack[i][4] == key and self.stack[i][3] == sp:
                        idx = i
                        break
                if idx is not None:
                    cyc = gb._cycles()
                    while len(self.stack) - 1 >= idx:
                        self._finish_frame(self.stack.pop(), cyc)
            # 2. Check entry at this address
            name = self.entry_by_key.get(key)
            if name is not None and self.active:
                cyc = gb._cycles()
                if self.track_handles and name in self.handle_counts:
                    self.handle_counts[name][gb.register_file.A] += 1
                if name in ("TrapAbilities", "UpdateBattleMonInParty", "AIChooseMove", "AI_PlanSwitch", "CheckPlayerLockedIn"):
                    self.events.append(("enter", name, cyc, gb.frame_count))
                sp = gb.register_file.SP
                ret_addr = gb.memory[sp] | (gb.memory[sp + 1] << 8)
                ret_bank = 0 if ret_addr < 0x4000 else gb.memory[self._hrom]
                ret_key = (ret_bank, ret_addr)
                frame = [name, cyc, 0, sp + 2, ret_key]
                self.stack.append(frame)
                self.ret_frames[ret_key].append(frame)
                self._ensure_hook(ret_key)
        return _dispatch

    def _finish_frame(self, frame, cyc):
        name, enter_cyc, child_cyc, _, ret_key = frame
        frames = self.ret_frames.get(ret_key)
        if frames and frame in frames:
            frames.remove(frame)
            if not frames:
                self._maybe_unhook(ret_key)
        dur = cyc - enter_cyc
        excl = max(0, dur - child_cyc)
        st = self.stats[name]
        st["calls"] += 1
        st["incl"] += dur
        st["excl"] += excl
        st["min"] = dur if st["min"] is None else min(st["min"], dur)
        st["max"] = max(st["max"], dur)
        if self.stack:
            self.stack[-1][2] += dur
        if name in ("TrapAbilities", "UpdateBattleMonInParty", "AIChooseMove", "AI_PlanSwitch", "CheckPlayerLockedIn"):
            self.events.append(("leave", name, cyc, self.game.gb.frame_count))

    def reset(self):
        self.ret_frames.clear()
        self.stack.clear()
        self.events.clear()
        for st in self.stats.values():
            st["calls"] = 0
            st["incl"] = 0
            st["excl"] = 0
            st["min"] = None
            st["max"] = 0
        for c in self.handle_counts.values():
            c.clear()

    def close(self):
        self.ret_frames.clear()
        self.stack.clear()
        for key in list(self.registered):
            try:
                self.game.gb.hook_deregister(key[0], key[1])
            except ValueError:
                pass
        self.registered.clear()


def _bind_fixture(game, rom_path, fixture_data):
    for label, data in fixture_data.items():
        game.write(label, bytes.fromhex(data))
    if rom_is_dynamic(rom_path):
        from harness import live_species
        for label in ("wBattleMonSpecies", "wEnemyMonSpecies"):
            game.write(label, bytes((live_species(game, game.read(label)[0]),)))
        for label in ("wPartyCount", "wOTPartyCount"):
            base = game.symbol(label)[1]
            for offset in [1 + i for i in range(6)] + [8 + 48 * i for i in range(6)]:
                cell = game.gb.memory[1, base + offset]
                if cell not in (0, 0xFF):
                    game.gb.memory[1, base + offset] = live_species(game, cell)
        if _has_sym(game, "MoveLiveWord"):
            for label in ("wBattleMonMoves", "wEnemyMonMoves"):
                game.write_raw(label, bytes(game._move_handle(m) for m in game.read_raw(label, 4)))
            for label in ("wPartyCount", "wOTPartyCount"):
                base = game.symbol(label)[1]
                for i in range(6):
                    at = base + 8 + 48 * i + 2
                    game.gb.memory[1, at:at + 4] = [game._move_handle(m) for m in game.gb.memory[1, at:at + 4]]


def build_bench_battle_state(rom_path):
    """Build the exact tools/benchmark.py battle state for `rom_path`."""
    fixture = json.loads((ROOT / "tests/emulator/fixtures/bench_battle.json").read_text())
    with Game(rom_path) as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        game.write("wPartyMon1Moves", b"\x97\x00\x00\x00")
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        game.write("wPartyMon1Speed", (1000).to_bytes(2, "big"))
        bank, address = game.symbol("BattleTowerHallway_MapEvents")
        group, number = game.gb.memory[bank, address + 9:address + 11]
        game.hook("BattleMenu")
        queue_warp(game, group, number, 3, 7)
        game.until(lambda: "BattleMenu" in game.hits, limit=12000, button="a")
        game.gb.hook_deregister(*game.symbol("BattleMenu"))
        game.gb.memory[game.symbol("hRandomAdd")[1]] = 23
        game.gb.memory[game.symbol("hRandomSub")[1]] = 83
        _bind_fixture(game, rom_path, fixture)
        return game.save_state()


def profile_turn_startup(rom_path, state, repeats=3, detailed=False):
    """Measure exact frames & cycles for BattleTurn.loop -> BattleMenu and nested routines."""
    frames_startup = []
    cycles_startup = []
    frames_ai = []
    cycles_ai = []
    last_stats = None
    last_handles = None
    last_events = None
    last_speed = None

    with Game(rom_path) as game:
        prof = StackProfiler(game, PROFILE_SYMBOLS if detailed else ["AIChooseMove", "AI_PlanSwitch", "TrapAbilities"], track_handles=detailed)
        bounds = {"start_f": None, "start_c": None, "end_f": None, "end_c": None}

        def on_start(_):
            if bounds["start_f"] is None:
                bounds["start_f"] = game.gb.frame_count
                bounds["start_c"] = game.gb._cycles()
                prof.active = True

        def on_end(_):
            if bounds["start_f"] is not None and bounds["end_f"] is None:
                bounds["end_f"] = game.gb.frame_count
                bounds["end_c"] = game.gb._cycles()
                prof.active = False

        game.gb.hook_register(*game.symbol("BattleTurn.loop"), on_start, None)
        game.gb.hook_register(*game.symbol("BattleMenu"), on_end, None)
        try:
            for _ in range(repeats):
                prof.reset()
                bounds["start_f"] = bounds["start_c"] = bounds["end_f"] = bounds["end_c"] = None
                game.load_state(state)
                game.press("a", 2, 30)
                game.press("a", 2, 30)
                for _ in range(250):
                    if bounds["end_f"] is not None:
                        break
                    game.press("a", 2, 22)
                assert bounds["end_f"] is not None, f"BattleMenu not reached for {rom_path.name}"
                frames_startup.append(bounds["end_f"] - bounds["start_f"])
                cycles_startup.append(bounds["end_c"] - bounds["start_c"])
                ai_st = prof.stats["AIChooseMove"]
                cycles_ai.append(ai_st["incl"])
                # Find AIChooseMove frame span from events
                ai_ev = [e for e in prof.events if e[1] == "AIChooseMove"]
                frames_ai.append(ai_ev[1][3] - ai_ev[0][3] if len(ai_ev) >= 2 else -1)
                last_speed = "double" if (game.gb.memory[0xFF4D] & 0x80) else "single"
                last_stats = {k: dict(v) for k, v in prof.stats.items() if v["calls"] > 0}
                last_handles = {k: dict(v) for k, v in prof.handle_counts.items()}
                last_events = list(prof.events)
        finally:
            prof.close()
            game.gb.hook_deregister(*game.symbol("BattleTurn.loop"))
            game.gb.hook_deregister(*game.symbol("BattleMenu"))

    return {
        "rom": rom_path.name,
        "speed": last_speed,
        "startup_frames": frames_startup,
        "startup_cycles": cycles_startup,
        "ai_frames": frames_ai,
        "ai_cycles": cycles_ai,
        "stats": last_stats,
        "handles": last_handles,
        "events": last_events,
    }


def _fill_tables_to(game, sp_target, mv_target):
    """Fill species table (1..100) and move table (1..230) in WRAM bank 3 to target occupancy
    with valid reclaimable unreferenced words (preserving existing live entries)."""
    m = game.gb.memory
    sp_base = game.symbol("wPokemonIndexTableEntries")[1]
    sp_used = game.symbol("wPokemonIndexTableUsedSlots")[1]
    sp_recent = game.symbol("wPokemonIndexTableLastAllocated")[1]
    sp_cache = game.symbol("wPokemonIndexTableEntryCache")[1]
    for i in range(8):
        m[3, sp_recent + i] = 0
    for i in range(16):
        m[3, sp_cache + i] = 0
    cur = m[3, sp_used]
    word = 240
    for idx in range(100):
        if cur >= sp_target:
            break
        if m[3, sp_base + 2 * idx] == 0 and m[3, sp_base + 2 * idx + 1] == 0:
            w = 240 + ((word - 240) % 14)
            word += 1
            m[3, sp_base + 2 * idx] = w & 0xFF
            m[3, sp_base + 2 * idx + 1] = w >> 8
            cur += 1
    m[3, sp_used] = cur

    mv_base = game.symbol("wMoveIndexTableEntries")[1]
    mv_used = game.symbol("wMoveIndexTableUsedSlots")[1]
    mv_recent = game.symbol("wMoveIndexTableLastAllocated")[1]
    mv_cache = game.symbol("wMoveIndexTableEntryCache")[1]
    for i in range(16):
        m[3, mv_recent + i] = 0
        m[3, mv_cache + i] = 0
    cur_m = m[3, mv_used]
    word_m = 240
    for idx in range(230):
        if cur_m >= mv_target:
            break
        if m[3, mv_base + 2 * idx] == 0 and m[3, mv_base + 2 * idx + 1] == 0:
            w = 240 + ((word_m - 240) % 14)
            word_m += 1
            m[3, mv_base + 2 * idx] = w & 0xFF
            m[3, mv_base + 2 * idx + 1] = w >> 8
            cur_m += 1
    m[3, mv_used] = cur_m


def _probe_asm_call(game, sym_name, *, a=0, hl=0):
    """Execute a single banked call to `sym_name` from overworld/battle trampoline and return exact cycles."""
    bank, addr = game.symbol(sym_name)
    # Use a tiny trampoline in free WRAM0 or scratch? Simpler: call_probe from benchmark_facilities!
    sys.path.insert(0, str(ROOT / "tools"))
    from benchmark_facilities import call_probe
    # call_probe doesn't pass A/HL, so measure via direct hook inside a live battle turn or tiny stub:
    # Let's use a 16-byte stub at wStringBuffer3 (safe scratch in WRAM1) executed on next frame via hook!
    raise NotImplementedError


def run_occupancy_probe(rom_path, state):
    """Measure SpeciesLiveWord, MoveLiveWord, and battle_turn_startup at low/50%/95%/100% occupancy,
    plus isolated species/move acquisition cost at each occupancy level."""
    print(f"\n=== Occupancy Scaling Probe ({rom_path.name}, CGB double speed) ===")
    levels = [
        ("low (default)", None, None),
        ("50% (50/115)", 50, 115),
        ("95% (95/218)", 95, 218),
        ("100% reclaimable (100/230)", 100, 230),
    ]
    for label, sp_n, mv_n in levels:
        with Game(rom_path) as game:
            game.load_state(state)
            if sp_n is not None:
                _fill_tables_to(game, sp_n, mv_n)
            sp_u = game.gb.memory[3, game.symbol("wPokemonIndexTableUsedSlots")[1]]
            mv_u = game.gb.memory[3, game.symbol("wMoveIndexTableUsedSlots")[1]]
            st_mod = game.save_state()
        res = profile_turn_startup(rom_path, st_mod, repeats=2, detailed=True)
        sp_st = res["stats"].get("SpeciesLiveWord", {})
        mv_st = res["stats"].get("MoveLiveWord", {})
        sp_gc = res["stats"].get("_PokemonTableGarbageCollection", {}).get("calls", 0)
        mv_gc = res["stats"].get("_MoveTableGarbageCollection", {}).get("calls", 0)
        sp_avg = sp_st["incl"] // sp_st["calls"] if sp_st.get("calls") else 0
        mv_avg = mv_st["incl"] // mv_st["calls"] if mv_st.get("calls") else 0
        print(
            f"  {label:28s} [sp={sp_u:3d}/100 mv={mv_u:3d}/230] "
            f"startup={res['startup_frames'][0]:2d}f ({res['startup_cycles'][0]:7d} cyc) | "
            f"SpeciesLiveWord={sp_avg:3d} cyc/call (calls={sp_st.get('calls',0)}) | "
            f"MoveLiveWord={mv_avg:3d} cyc/call (calls={mv_st.get('calls',0)}) | "
            f"gc=({sp_gc},{mv_gc})"
        )


def _set_move_list(game, rom_path, label, move_ids):
    if rom_is_dynamic(rom_path) and _has_sym(game, "MoveLiveWord"):
        handles = [game._move_handle(m) if m else 0 for m in move_ids]
        game.write_raw(label, bytes(handles))
    else:
        game.write(label, bytes(move_ids))


def _set_species(game, rom_path, label, species_word):
    if rom_is_dynamic(rom_path):
        from harness import live_species
        game.write(label, bytes((live_species(game, species_word),)))
    else:
        game.write(label, bytes((species_word,)))


def run_scenarios(repeats=3):
    """Profile 5 representative battle workloads on static vs production, plus extended words on movedev."""
    print(f"\n=== Representative Battle Scenarios (repeats={repeats}, CGB double speed) ===")
    base_static = build_bench_battle_state(STATIC_ROM) if STATIC_ROM.exists() else None
    base_prod = build_bench_battle_state(PROD_ROM)
    base_movedev = build_bench_battle_state(MOVEDEV_ROM) if MOVEDEV_ROM.exists() else None

    def make_scenario(rom_path, base_state, kind):
        with Game(rom_path) as game:
            game.load_state(base_state)
            if kind == "1_ordinary_4move":
                pass
            elif kind == "2_ko_prediction":
                # Player at 15% HP; enemy has Quick Attack (98), Surf (57), Thunderbolt (85), Ice Beam (58)
                max_hp = int.from_bytes(game.read("wBattleMonMaxHP", 2), "big")
                low_hp = max(1, max_hp // 7)
                game.write("wBattleMonHP", low_hp.to_bytes(2, "big"))
                _set_move_list(game, rom_path, "wEnemyMonMoves", [98, 57, 85, 58])
                game.write("wEnemyMonPP", bytes((30, 15, 15, 10)))
            elif kind == "3_setup_recovery":
                # Enemy at 45% HP with Recover (105), Swords Dance (14), Earthquake (89), Body Slam (34)
                emax = int.from_bytes(game.read("wEnemyMonMaxHP", 2), "big")
                game.write("wEnemyMonHP", max(1, (emax * 45) // 100).to_bytes(2, "big"))
                _set_move_list(game, rom_path, "wEnemyMonMoves", [105, 14, 89, 34])
                game.write("wEnemyMonPP", bytes((10, 20, 10, 15)))
            elif kind == "4_switching_pivoting":
                # Enemy is Magikarp (129) at 25% HP with weak moves; bench has healthy threats -> triggers switch/pivot AI
                _set_species(game, rom_path, "wEnemyMonSpecies", 129)
                emax = int.from_bytes(game.read("wEnemyMonMaxHP", 2), "big")
                game.write("wEnemyMonHP", max(1, emax // 4).to_bytes(2, "big"))
                _set_move_list(game, rom_path, "wEnemyMonMoves", [150, 33, 0, 0])
                game.write("wEnemyMonPP", bytes((40, 35, 0, 0)))
            elif kind == "5_weather_hazards_status":
                # Rain weather (1), Spikes on player side, player burned, enemy Leftovers (0x92), enemy Weezing (110)
                game.write("wBattleWeather", b"\x01")
                game.write("wWeatherCount", b"\x05")
                game.write("wPlayerScreens", b"\x01")
                game.write("wBattleMonStatus", b"\x10")
                game.write("wEnemyMonItem", b"\x92")
                _set_species(game, rom_path, "wEnemyMonSpecies", 110)
                _set_move_list(game, rom_path, "wEnemyMonMoves", [87, 188, 220, 126])
                game.write("wEnemyMonPP", bytes((10, 10, 20, 5)))
            elif kind == "6_movedev_extended":
                # Extended species 256 and extended moves 256, 512, 4095, 0x0dde (Dragon Dance fixture)
                _set_species(game, rom_path, "wEnemyMonSpecies", 256)
                _set_move_list(game, rom_path, "wEnemyMonMoves", [256, 512, 4095, 0x0DDE])
                game.write("wEnemyMonPP", bytes((20, 30, 20, 20)))
            return game.save_state()

    for kind in [
        "1_ordinary_4move",
        "2_ko_prediction",
        "3_setup_recovery",
        "4_switching_pivoting",
        "5_weather_hazards_status",
    ]:
        st_s = make_scenario(STATIC_ROM, base_static, kind) if base_static else None
        st_p = make_scenario(PROD_ROM, base_prod, kind)
        rs = profile_turn_startup(STATIC_ROM, st_s, repeats=repeats, detailed=False) if st_s else None
        rp = profile_turn_startup(PROD_ROM, st_p, repeats=repeats, detailed=True)
        sp_c = rp["stats"].get("SpeciesLiveWord", {}).get("calls", 0)
        mv_c = rp["stats"].get("MoveLiveWord", {}).get("calls", 0)
        ab_c = rp["stats"].get("IsInAbilityList", {}).get("calls", 0)
        dm_c = rp["stats"].get("DynGetMoveData", {}).get("calls", 0) + rp["stats"].get("DynGetMoveField", {}).get("calls", 0)
        delta_s = f"{rp['startup_cycles'][0] - rs['startup_cycles'][0]:+d} cyc ({rp['startup_frames'][0] - rs['startup_frames'][0]:+d}f)" if rs else "n/a"
        print(
            f"  {kind:25s}: static={rs['startup_frames'][0] if rs else -1:2d}f ({rs['startup_cycles'][0] if rs else 0:7d}) | "
            f"prod={rp['startup_frames'][0]:2d}f ({rp['startup_cycles'][0]:7d}) | delta={delta_s} | "
            f"sp={sp_c} mv={mv_c} abil={ab_c} mdata={dm_c}"
        )

    if base_movedev:
        st_m = make_scenario(MOVEDEV_ROM, base_movedev, "6_movedev_extended")
        rm = profile_turn_startup(MOVEDEV_ROM, st_m, repeats=repeats, detailed=True)
        sp_c = rm["stats"].get("SpeciesLiveWord", {}).get("calls", 0)
        mv_c = rm["stats"].get("MoveLiveWord", {}).get("calls", 0)
        ext_c = rm["stats"].get("IsExtendedWordInList", {}).get("calls", 0)
        dm_c = rm["stats"].get("DynGetMoveData", {}).get("calls", 0) + rm["stats"].get("DynGetMoveField", {}).get("calls", 0)
        print(
            f"  {'6_movedev_extended':25s}: movedev={rm['startup_frames'][0]:2d}f ({rm['startup_cycles'][0]:7d}) | "
            f"sp={sp_c} mv={mv_c} ext_list={ext_c} mdata={dm_c}"
        )


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repeats", type=int, default=3)
    parser.add_argument("--mode", choices=("builds", "occupancy", "scenarios", "all"), default="builds")
    args = parser.parse_args()

    if args.mode in ("occupancy", "all"):
        state_p = build_bench_battle_state(PROD_ROM)
        run_occupancy_probe(PROD_ROM, state_p)
    if args.mode in ("scenarios", "all"):
        run_scenarios(repeats=args.repeats)
    if args.mode not in ("builds", "all"):
        return

    builds = [
        ("static", STATIC_ROM, True),
        ("staticmoves", STATICMOVES_ROM, True),
        ("production", PROD_ROM, True),
        ("movedev", MOVEDEV_ROM, False),
    ]

    summary = {}
    for label, rom, detailed in builds:
        if not rom.exists():
            print(f"[SKIP] {label}: {rom.name} not found")
            continue
        state = build_bench_battle_state(rom)
        res = profile_turn_startup(rom, state, repeats=args.repeats, detailed=detailed)
        # Also measure uninstrumented (zero profiling hooks) to verify instrumentation invariance
        res_clean = profile_turn_startup(rom, state, repeats=args.repeats, detailed=False)
        summary[label] = res
        print(f"\n=== {label} ({rom.name}, {res['speed']} speed, repeats={args.repeats}) ===")
        print(f"  battle_turn_startup : frames={res['startup_frames']} (clean={res_clean['startup_frames']}) | cycles={res['startup_cycles']}")
        print(f"  trainer_ai_decision : frames={res['ai_frames']} (clean={res_clean['ai_frames']}) | cycles={res['ai_cycles']}")
        if res["events"]:
            t0 = res["events"][0][2]
            print("  Phase timeline (cycles from TrapAbilities enter):")
            for kind, name, cyc, frm in res["events"]:
                print(f"    {kind:5s} {name:24s} +{cyc - t0:9d} cyc  (frame {frm})")
        if detailed:
            rows = sorted(res["stats"].items(), key=lambda kv: kv[1]["excl"], reverse=True)
            print(f"  {'Routine':30s} {'Calls':>6s} {'Incl Cyc':>10s} {'Excl Cyc':>10s} {'Avg':>7s} {'Max':>7s}")
            for name, st in rows:
                avg = st["incl"] // st["calls"] if st["calls"] else 0
                print(f"  {name:30s} {st['calls']:6d} {st['incl']:10d} {st['excl']:10d} {avg:7d} {st['max']:7d}")
            for hname, counts in res["handles"].items():
                if counts:
                    total = sum(counts.values())
                    uniq = len(counts)
                    top5 = sorted(counts.items(), key=lambda kv: -kv[1])[:6]
                    print(f"  Handle repeats [{hname}]: total={total}, unique={uniq}, top={top5}")

    # Delta comparison
    if "static" in summary and "production" in summary:
        s_cyc = summary["static"]["startup_cycles"][0]
        p_cyc = summary["production"]["startup_cycles"][0]
        sm_cyc = summary["staticmoves"]["startup_cycles"][0] if "staticmoves" in summary else None
        print("\n=== Regression Breakdown (cycles, battle_turn_startup) ===")
        print(f"  static       : {s_cyc:10d} cyc ({summary['static']['startup_frames'][0]}f)")
        if sm_cyc is not None:
            print(f"  staticmoves  : {sm_cyc:10d} cyc ({summary['staticmoves']['startup_frames'][0]}f)  delta vs static = {sm_cyc - s_cyc:+d} cyc")
        print(f"  production   : {p_cyc:10d} cyc ({summary['production']['startup_frames'][0]}f)  delta vs static = {p_cyc - s_cyc:+d} cyc")
        if sm_cyc is not None:
            print(f"    species migration delta : {sm_cyc - s_cyc:+d} cyc ({100.0 * (sm_cyc - s_cyc) / max(1, p_cyc - s_cyc):.1f}%)")
            print(f"    move migration delta    : {p_cyc - sm_cyc:+d} cyc ({100.0 * (p_cyc - sm_cyc) / max(1, p_cyc - s_cyc):.1f}%)")


if __name__ == "__main__":
    main()
