#!/usr/bin/env python3
"""M8e-1 player-facing storage and facility latency profiler.

Compares the original pre-migration Johto Frontier ROM (commit c543b0a3a in
/tmp/jf_orig/johtofrontier.gbc) against the migrated production ROM
(johtofrontier.gbc), and captures a non-double-counted inclusive/exclusive
cycle breakdown of every sub-phase of the production storage transaction.

All primary measurements use CGB double speed, active interrupts, locked RTC,
and 3 deterministic repeats with directly measured CPU cycles via gb._cycles().
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests" / "emulator"))
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game
from opening import reach_town
from benchmark_storage import (
    PC_SLOTS,
    pc_indices,
    store_slot,
    call_measured,
)

ORIG_ROM = Path("/tmp/jf_orig/johtofrontier.gbc")
PROD_ROM = ROOT / "johtofrontier.gbc"
CYCLES_PER_FRAME_DOUBLE = 140448  # 70224 * 2 (CGB double speed)


class CallStackProfiler:
    """Exact inclusive/exclusive cycle profiler using entry + return-address hooks.

    Tracks a live call stack so nested calls never double-count exclusive time.
    """

    def __init__(self, game: Game, symbols: list[str]):
        self.game = game
        self.symbols = symbols
        self.stats: dict[str, dict[str, int]] = {
            s: {"calls": 0, "incl": 0, "excl": 0} for s in symbols
        }
        self._stack: list[tuple[str, int, int, int, int]] = []  # (name, start_cyc, child_cyc, ret_bank, ret_addr)
        self._ret_hooks: set[tuple[int, int]] = set()
        self._entry_hooks: set[tuple[int, int]] = set()
        self._hrom = game.symbol("hROMBank")[1]
        self._active = False

    def install(self):
        for name in self.symbols:
            try:
                bank, addr = self.game.symbol(name)
            except ValueError:
                continue
            self._entry_hooks.add((bank, addr))
            self.game.gb.hook_register(bank, addr, self._make_enter(name), None)

    def remove(self):
        for bank, addr in list(self._entry_hooks):
            try:
                self.game.gb.hook_deregister(bank, addr)
            except ValueError:
                pass
        self._entry_hooks.clear()
        for rb, ra in list(self._ret_hooks):
            try:
                self.game.gb.hook_deregister(rb, ra)
            except ValueError:
                pass
        self._ret_hooks.clear()
        self._stack.clear()

    def reset(self):
        for d in self.stats.values():
            d["calls"] = 0
            d["incl"] = 0
            d["excl"] = 0
        self._stack.clear()

    def set_active(self, active: bool):
        self._active = active

    def _make_enter(self, name: str):
        def _on_enter(_):
            if not self._active:
                return
            now = self.game.gb._cycles()
            sp = self.game.gb.register_file.SP
            ret_addr = self.game.gb.memory[sp] | (self.game.gb.memory[sp + 1] << 8)
            ret_bank = 0 if ret_addr < 0x4000 else self.game.gb.memory[self._hrom]
            key = (ret_bank, ret_addr)
            if key not in self._ret_hooks and key not in self._entry_hooks:
                self._ret_hooks.add(key)
                self.game.gb.hook_register(ret_bank, ret_addr, self._on_ret, key)
            self._stack.append((name, now, 0, ret_bank, ret_addr, sp))
            self.stats[name]["calls"] += 1
        return _on_enter

    def _on_ret(self, key):
        if not self._stack:
            return
        now = self.game.gb._cycles()
        sp = self.game.gb.register_file.SP
        while self._stack and (self._stack[-1][3], self._stack[-1][4]) == key and sp >= self._stack[-1][5]:
            name, start_cyc, child_cyc, rb, ra, _orig_sp = self._stack.pop()
            elapsed = now - start_cyc
            self.stats[name]["incl"] += elapsed
            self.stats[name]["excl"] += max(0, elapsed - child_cyc)
            if self._stack:
                p_name, p_start, p_child, p_rb, p_ra, p_sp = self._stack[-1]
                self._stack[-1] = (p_name, p_start, p_child + elapsed, p_rb, p_ra, p_sp)


def _measure_routine_simple(rom_path: Path, routine_name: str, setup_fn=None, repeats: int = 3):
    """Measure a routine on either original or migrated ROM via stub call in DelayFrame."""
    frames_list = []
    cycles_list = []
    speed_flags = []
    for _ in range(repeats):
        with Game(rom_path) as g:
            reach_town(g)
            if setup_fn is not None:
                setup_fn(g)
            m = call_measured(g, routine_name)
            entry = m[routine_name]
            frames_list.append(entry["frames"])
            cycles_list.append(entry["cycles"])
            speed_flags.append(entry["speed"] == "double")
    return frames_list, cycles_list, speed_flags


def _has_sym(g: Game, name: str) -> bool:
    try:
        g.symbol(name)
        return True
    except ValueError:
        return False


def profile_original_vs_migrated(repeats: int = 3):
    print("\n=== 1. Original Pre-Migration ROM vs Migrated Production ROM (repeats=%d, CGB double speed) ===" % repeats)
    assert ORIG_ROM.exists(), f"Original ROM missing at {ORIG_ROM}"

    def _prime_prod_save(g: Game):
        # Perform initial save so subsequent saves hit the steady-state transaction path
        call_measured(g, "StorageProdSaveFull")
        g.gb.memory[g.symbol("wSaveFileExists")[1]] = 1

    def _prime_orig_save(g: Game):
        g.gb.memory[g.symbol("wSaveFileExists")[1]] = 1

    # Compare SaveGameData (manual/quick save processing core)
    o_f, o_c, o_s = _measure_routine_simple(ORIG_ROM, "SaveGameData", _prime_orig_save, repeats=repeats)
    p_f, p_c, p_s = _measure_routine_simple(PROD_ROM, "SaveGameData", _prime_prod_save, repeats=repeats)
    print(f"  SaveGameData (empty PC)               : orig={o_f}f ({o_c[0]:9d} cyc, dbl={o_s[0]}) | prod={p_f}f ({p_c[0]:9d} cyc, dbl={p_s[0]}) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")

    # Compare SaveOptions (options scoped save)
    o_f, o_c, _ = _measure_routine_simple(ORIG_ROM, "SaveOptions", _prime_orig_save, repeats=repeats)
    p_f, p_c, _ = _measure_routine_simple(PROD_ROM, "SaveOptions", _prime_prod_save, repeats=repeats)
    print(f"  SaveOptions (empty PC)                : orig={o_f}f ({o_c[0]:9d} cyc) | prod={p_f}f ({p_c[0]:9d} cyc) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")

    # Compare CopyBTTrainer_FromBT_OT_TowBT_OTTemp (fires on EVERY Tower/Factory opponent start!)
    o_f, o_c, _ = _measure_routine_simple(ORIG_ROM, "CopyBTTrainer_FromBT_OT_TowBT_OTTemp", _prime_orig_save, repeats=repeats)
    p_f, p_c, _ = _measure_routine_simple(PROD_ROM, "CopyBTTrainer_FromBT_OT_TowBT_OTTemp", _prime_prod_save, repeats=repeats)
    print(f"  CopyBTTrainer (every opponent start)  : orig={o_f}f ({o_c[0]:9d} cyc) | prod={p_f}f ({p_c[0]:9d} cyc) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")

    # Compare ResetBattleTowerTrainersSRAM (Tower challenge entry)
    o_f, o_c, _ = _measure_routine_simple(ORIG_ROM, "ResetBattleTowerTrainersSRAM", _prime_orig_save, repeats=repeats)
    p_f, p_c, _ = _measure_routine_simple(PROD_ROM, "ResetBattleTowerTrainersSRAM", _prime_prod_save, repeats=repeats)
    print(f"  ResetBattleTowerTrainersSRAM          : orig={o_f}f ({o_c[0]:9d} cyc) | prod={p_f}f ({p_c[0]:9d} cyc) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")

    # Compare BattleFactory_SaveTeam (Factory entry & rental exchange)
    if _has_sym(Game(ORIG_ROM), "BattleFactory_SaveTeam"):
        o_f, o_c, _ = _measure_routine_simple(ORIG_ROM, "BattleFactory_SaveTeam", _prime_orig_save, repeats=repeats)
        p_f, p_c, _ = _measure_routine_simple(PROD_ROM, "BattleFactory_SaveTeam", _prime_prod_save, repeats=repeats)
        print(f"  BattleFactory_SaveTeam (empty PC)     : orig={o_f}f ({o_c[0]:9d} cyc) | prod={p_f}f ({p_c[0]:9d} cyc) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")

    # Compare BattleTowerAction_SetByteToQuickSaveChallenge (facility quick-save & quit)
    o_f, o_c, _ = _measure_routine_simple(ORIG_ROM, "BattleTowerAction_SetByteToQuickSaveChallenge", _prime_orig_save, repeats=repeats)
    p_f, p_c, _ = _measure_routine_simple(PROD_ROM, "BattleTowerAction_SetByteToQuickSaveChallenge", _prime_prod_save, repeats=repeats)
    print(f"  Tower QuickSave & Quit action         : orig={o_f}f ({o_c[0]:9d} cyc) | prod={p_f}f ({p_c[0]:9d} cyc) | ratio={p_c[0]/max(1,o_c[0]):.1f}x")


BREAKDOWN_SYMS = [
    "StorageSelectCommittedImage",
    "StorageCheckSupportedHeaders",
    "StorageCompareImages",
    "StorageCheckImage",
    "StorageCheckEnvelope",
    "StorageCheckUncommittedEnvelope",
    "StorageCheckOwnerPayload",
    "StorageCheckPCPayload",
    "StorageScanPool",
    "PackedPC_ValidateStaged",
    "StorageCheckStagedPCIdentities",
    "StorageCopySelectedToDraft",
    "StorageSaveBody",
    "StorageCaptureTowerFactoryGroup",
    "StorageCaptureOptions",
    "StorageCommitDraft",
    "StorageSealDraft",
    "StorageGeneratePoolMetadata",
    "StorageCheckReferences",
    "StorageCheckReusablePools",
    "StorageCRC32",
    "StorageCRC32Update",
    "StorageCRC16",
    "StorageMirrorAdmittedImage",
    "StorageBuildAdmittedAllocationMap",
]


def profile_storage_breakdown():
    print("\n=== 2. Production Storage Transaction Inclusive/Exclusive Breakdown (CGB double speed) ===")
    scenarios = [
        ("empty_unchanged_full",     0,   False, "StorageProdSaveFull"),
        ("empty_modified_party",     0,   False, "StorageProdSaveFull"),
        ("partial_160_unchanged",    160, False, "StorageProdSaveFull"),
        ("full_320_unchanged",       320, False, "StorageProdSaveFull"),
        ("full_320_1mon_edit",       320, True,  "StorageProdSaveFull"),
        ("empty_scoped_tower",       0,   False, "StorageProdSaveTowerFactory"),
        ("full_320_scoped_tower",    320, False, "StorageProdSaveTowerFactory"),
        ("empty_scoped_options",     0,   False, "StorageProdSaveOptions"),
        ("full_320_scoped_options",  320, False, "StorageProdSaveOptions"),
    ]
    for label, fill_kind, edit_one, entry in [
        ("empty_unchanged_full",     "empty",   False, "StorageProdSaveFull"),
        ("empty_modified_party",     "empty",   False, "StorageProdSaveFull"),
        ("partial_160_unchanged",    "partial", False, "StorageProdSaveFull"),
        ("full_320_unchanged",       "full",    False, "StorageProdSaveFull"),
        ("full_320_1mon_edit",       "full",    True,  "StorageProdSaveFull"),
        ("empty_scoped_tower",       "empty",   False, "StorageProdSaveTowerFactory"),
        ("full_320_scoped_tower",    "full",    False, "StorageProdSaveTowerFactory"),
        ("empty_scoped_options",     "empty",   False, "StorageProdSaveOptions"),
        ("full_320_scoped_options",  "full",    False, "StorageProdSaveOptions"),
    ]:
        with Game(PROD_ROM) as g:
            reach_town(g)
            # Initial baseline save
            call_measured(g, "StorageProdSaveFull")
            g.gb.memory[g.symbol("wSaveFileExists")[1]] = 1
            indices = pc_indices(fill_kind)
            if indices:
                template = bytes(g.read("wPartyMon1", 48))
                for idx in indices:
                    box, slot = PC_SLOTS[idx]
                    store_slot(g, template, box, slot, idx, salt=0)
                call_measured(g, "StorageProdSaveFull")
            if label == "empty_modified_party":
                _, wMoney = g.symbol("wMoney")
                g.gb.memory[wMoney + 2] = (g.gb.memory[wMoney + 2] + 1) & 0xFF
            if edit_one:
                template = bytes(g.read("wPartyMon1", 48))
                box, slot = PC_SLOTS[0]
                store_slot(g, template, box, slot, 0, salt=7)

            prof = CallStackProfiler(g, BREAKDOWN_SYMS)
            prof.install()
            prof.set_active(True)
            t0 = g.gb._cycles()
            m = call_measured(g, entry)
            total_cyc = g.gb._cycles() - t0
            frames = m[entry]["frames"]
            prof.set_active(False)
            prof.remove()

            print(f"\n  [{label}] entry={entry} | total={frames}f ({total_cyc:,} cyc, {total_cyc/CYCLES_PER_FRAME_DOUBLE:.2f}f eq)")
            rows = [(k, v["calls"], v["incl"], v["excl"]) for k, v in prof.stats.items() if v["calls"] > 0]
            rows.sort(key=lambda r: -r[2])
            print(f"    {'Routine':36s} {'Calls':>5s} {'Incl Cyc':>11s} {'Incl%':>6s} {'Excl Cyc':>11s} {'Excl%':>6s}")
            for name, calls, incl, excl in rows:
                print(f"    {name:36s} {calls:5d} {incl:11,d} {100.0*incl/max(1,total_cyc):5.1f}% {excl:11,d} {100.0*excl/max(1,total_cyc):5.1f}%")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--repeats", type=int, default=3)
    ap.add_argument("--mode", choices=["compare", "breakdown", "all"], default="all")
    args = ap.parse_args()
    if args.mode in ("compare", "all"):
        profile_original_vs_migrated(args.repeats)
    if args.mode in ("breakdown", "all"):
        profile_storage_breakdown()


if __name__ == "__main__":
    main()
