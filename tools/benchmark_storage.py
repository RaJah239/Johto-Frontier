"""Reproducible save/load and PC-checksum benchmarks for the production ROM.

Measures internal routine latency and player-facing entry-point latency in both
frames and CPU cycles, recording CGB speed mode (rKEY1 bit 7) and sub-routine
breakdowns (PackedPC_Checksum, StorageScanPool, StorageCRC32).
"""
import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))

from harness import Game, ROM, IS_DYNAMIC, HAS_MOVES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_debug_gift_save import continue_game, save_from_start_menu
from test_dynamic import bind
from test_m5d1 import bind as mbind

PROD_SPECIES = [1, 4, 7, 25, 100, 133, 150, 151, 200, 249, 250, 253]
PROD_MOVESETS = [
    (33, 45, 0, 0),
    (1, 2, 3, 4),
    (53, 56, 58, 85),
    (126, 150, 200, 253),
    (15, 57, 70, 127),
    (89, 94, 157, 247),
]
SLOT_HANDLE = 99
MOVE_HANDLES = (229, 228, 227, 226)
NICK = bytes((0x80, 0x81, 0x82, 0x50)) + bytes(7)

PC_SLOTS = [(box, slot) for box in range(1, 17) for slot in range(1, 21)]


def pc_indices(kind):
    if kind == "empty":
        return []
    if kind == "partial":
        # 160 slots (50% full), evenly distributed across both SRAM pools
        return list(range(0, 320, 2))
    if kind == "full":
        return list(range(320))
    raise ValueError(kind)


def store_slot(g, template, box, slot, n, salt=0):
    word = PROD_SPECIES[(n + salt) % len(PROD_SPECIES)]
    moves = PROD_MOVESETS[((n // 2) + salt) % len(PROD_MOVESETS)]
    owner = (n + 1 + salt * 37) & 0xFFFF
    level = 2 + ((n + salt) % 98)

    rec = bytearray(template)
    if IS_DYNAMIC:
        bind(g, word, SLOT_HANDLE)
        rec[0] = SLOT_HANDLE
    else:
        rec[0] = word

    if HAS_MOVES:
        handles = []
        for i, m in enumerate(moves):
            if m:
                mbind(g, m, MOVE_HANDLES[i])
                handles.append(MOVE_HANDLES[i])
            else:
                handles.append(0)
        rec[2:6] = bytes(handles)
    else:
        rec[2:6] = bytes(moves)

    rec[6:8] = owner.to_bytes(2, "big")
    rec[31] = level
    g.write_raw("wBufferMon", bytes(rec))
    g.write_raw("wBufferMonNickname", NICK)
    g.write_raw("wBufferMonOT", NICK)
    call(g, "StoreBufferMonInBox", bc=(box << 8) | slot, frames=3000)
    assert not (g.gb.register_file.F & 0x10), f"StoreBufferMonInBox failed at {(box, slot)}"


class CycleProfiler:
    """Measure calls, frames, and CPU cycles for one or more ROM routines."""

    def __init__(self, game, names):
        self.game = game
        self.names = list(names)
        self.stats = {
            n: {"calls": 0, "frames": 0, "cycles": 0, "key1": None}
            for n in self.names
        }
        self._active = {}  # (bank, ret_addr) -> list of (name, expected_sp, start_f, start_c)
        self._entry_hooks = []
        self._ret_hooks = set()
        self._hrombank = game.symbol("hROMBank")[1]
        for n in self.names:
            bank, addr = game.symbol(n)
            game.gb.hook_register(bank, addr, self._make_enter(n), None)
            self._entry_hooks.append((bank, addr))

    def _make_enter(self, name):
        def enter(_):
            gb = self.game.gb
            sp = gb.register_file.SP
            ret_addr = gb.memory[sp] | (gb.memory[sp + 1] << 8)
            ret_bank = 0 if ret_addr < 0x4000 else gb.memory[self._hrombank]
            st = self.stats[name]
            if st["key1"] is None:
                st["key1"] = gb.memory[0xFF4D]
            key = (ret_bank, ret_addr)
            self._active.setdefault(key, []).append(
                (name, sp + 2, gb.frame_count, gb._cycles())
            )
            if key not in self._ret_hooks:
                self._ret_hooks.add(key)
                gb.hook_register(ret_bank, ret_addr, self._make_leave(key), None)
        return enter

    def _make_leave(self, key):
        def leave(_):
            stack = self._active.get(key)
            if not stack:
                return
            gb = self.game.gb
            sp = gb.register_file.SP
            # Match innermost active call with this return SP
            for idx in range(len(stack) - 1, -1, -1):
                name, exp_sp, start_f, start_c = stack[idx]
                if sp == exp_sp:
                    stack.pop(idx)
                    st = self.stats[name]
                    st["calls"] += 1
                    st["frames"] += gb.frame_count - start_f
                    st["cycles"] += gb._cycles() - start_c
                    break
        return leave

    def reset(self):
        for n in self.names:
            self.stats[n] = {"calls": 0, "frames": 0, "cycles": 0, "key1": None}
        self._active.clear()

    def close(self):
        gb = self.game.gb
        for bank, addr in self._entry_hooks:
            gb.hook_deregister(bank, addr)
        for bank, addr in self._ret_hooks:
            gb.hook_deregister(bank, addr)
        self._entry_hooks.clear()
        self._ret_hooks.clear()
        self._active.clear()

    def snapshot(self):
        out = {}
        for n, st in self.stats.items():
            key1 = st["key1"]
            speed = None if key1 is None else ("double" if (key1 & 0x80) else "single")
            out[n] = {
                "calls": st["calls"],
                "frames": st["frames"],
                "cycles": st["cycles"],
                "speed": speed,
            }
        return out


SUB_ROUTINES = ("PackedPC_Checksum", "StorageScanPool", "StorageCRC32")


def call_measured(g, entry_name, watch_names=(), max_frames=3000):
    """Call entry_name via stack return to $0100 (nop; jr $0101) for exact cycle timing."""
    gb = g.gb
    bank, address = g.symbol(entry_name)
    stack_top = g.symbol("wStackTop")[1]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF0F] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[g.symbol("hROMBank")[1]] = bank
    # $0100: nop (hit once on return), $0101: jr $0101 (idle spin, unhooked)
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


def measure_direct(g, entry_name, watch_names=(), max_frames=3000):
    return call_measured(g, entry_name, watch_names, max_frames=max_frames)


def measure_cold_load_and_player_save(ram, rtc):
    watch = ("TryLoadSaveData", "StorageProdPreview", "TryLoadSaveFile", "StorageProdLoad") + SUB_ROUTINES
    with Game(ROM, ram=ram, rtc=rtc) as g:
        prof = CycleProfiler(g, watch)
        try:
            for name in ("StorageRepairAndRecover", "PlayerEvents"):
                g.hook(name)
            for _ in range(400):
                if "PlayerEvents" in g.hits:
                    break
                g.press("start", 2, 20)
                g.press("a", 2, 30)
            assert prof.stats["StorageProdLoad"]["calls"] >= 1, "StorageProdLoad did not run"
            assert "PlayerEvents" in g.hits, "PlayerEvents did not run"
            assert "StorageRepairAndRecover" not in g.hits, "unexpected repair during cold load"
            g.tick(10)
            cold_load = prof.snapshot()
        finally:
            prof.close()

        # Now in the live overworld with interrupts enabled: measure real player-facing Start -> Save
        prof2 = CycleProfiler(g, ("SavedTheGame", "SaveGameData", "StorageProdSaveFull") + SUB_ROUTINES)
        try:
            assert save_from_start_menu(g) == "saved"
            # Wait for SavedTheGame to finish SFX/return (it returns after WaitSFX)
            for _ in range(120):
                if prof2.stats["SavedTheGame"]["calls"] >= 1:
                    break
                g.tick(2)
            player_save = prof2.snapshot()
        finally:
            prof2.close()
    return cold_load, player_save


def measure_single_checksum(town):
    """Measure PackedPC_Checksum directly on 16 varied 47-byte records."""
    import random
    with Game(ROM) as g:
        g.load_state(town)
        gb = g.gb
        addr = 0xD4A7
        bank_target, pc_target = g.symbol("PackedPC_Checksum")
        # Call PackedPC_Checksum via newfarcall from $0100 in WRAM5
        cycles_list = []
        for seed in range(16):
            rng = random.Random(100 + seed)
            rec = bytes(rng.randrange(256) for _ in range(47))
            gb.memory[0xFF70] = 5
            gb.memory[addr:addr + 47] = rec
            gb.memory[0, 0x100:0x107] = [0xF3, 0xDF, bank_target, pc_target & 255, pc_target >> 8, 0x18, 0xFE]
            gb.memory[0xFFFF] = 0
            gb.memory[0xFF0F] = 0
            r = gb.register_file
            r.PC, r.SP, r.HL = 0x100, 0xC0F0, addr
            prof = CycleProfiler(g, ["PackedPC_Checksum"])
            try:
                for _ in range(10):
                    gb.tick(1, False)
                    if r.PC == 0x105:
                        break
                else:
                    raise RuntimeError("PackedPC_Checksum timed out")
                cycles_list.append(prof.snapshot()["PackedPC_Checksum"]["cycles"])
            finally:
                prof.close()
        return {
            "count": len(cycles_list),
            "min_cycles": min(cycles_list),
            "max_cycles": max(cycles_list),
            "avg_cycles": round(sum(cycles_list) / len(cycles_list), 1),
            "speed": "double" if (gb.memory[0xFF4D] & 0x80) else "single",
        }


def run_scenario(town, fill_kind):
    with Game(ROM) as g:
        g.load_state(town)
        template = bytes(g.read("wPartyMon1", 48))
        indices = pc_indices(fill_kind)
        for n in indices:
            box, slot = PC_SLOTS[n]
            store_slot(g, template, box, slot, n, salt=0)

        # Ensure first-save state (wSaveFileExists == 0)
        print(f"  [{fill_kind}] first_save...", flush=True)
        g.write("wSaveFileExists", b"\x00")
        first_save = measure_direct(
            g, "StorageProdSaveFull", SUB_ROUTINES
        )
        g.write("wSaveFileExists", b"\x01")

        print(f"  [{fill_kind}] unchanged_save...", flush=True)
        unchanged_save = measure_direct(
            g, "StorageProdSaveFull", SUB_ROUTINES
        )

        # Modify 1 PC slot (box 1, slot 1) then save
        print(f"  [{fill_kind}] modified_save...", flush=True)
        store_slot(g, template, 1, 1, 0, salt=1)
        modified_save = measure_direct(
            g, "StorageProdSaveFull", SUB_ROUTINES
        )

        # Scoped storage commit (Options)
        print(f"  [{fill_kind}] scoped_commit...", flush=True)
        scoped_commit = measure_direct(
            g, "StorageProdSaveOptions", SUB_ROUTINES
        )

        ram, rtc = g.export_cartridge()

    print(f"  [{fill_kind}] cold_load + player_save...", flush=True)
    cold_load, player_save = measure_cold_load_and_player_save(ram, rtc)
    return {
        "occupied_slots": len(indices),
        "first_save": first_save,
        "unchanged_save": unchanged_save,
        "modified_save": modified_save,
        "scoped_commit": scoped_commit,
        "player_saved_the_game": player_save,
        "cold_load": cold_load,
    }


def fmt_entry(d, key):
    e = d[key]
    return f"{e['frames']:4d}f ({e['cycles']:9d} cyc, {e['speed'] or '?'}, calls={e['calls']})"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--scenarios", nargs="+", default=["empty", "partial", "full"],
                        choices=["empty", "partial", "full"])
    parser.add_argument("--json", type=Path, help="Optional JSON output path")
    args = parser.parse_args()

    with Game(ROM) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        town = g.save_state()

    results = {
        "rom": ROM.name,
        "checksum_micro": measure_single_checksum(town),
        "scenarios": {},
    }

    cm = results["checksum_micro"]
    print(f"ROM: {ROM.name}")
    print(f"PackedPC_Checksum micro (n={cm['count']}, {cm['speed']}): "
          f"min={cm['min_cycles']} avg={cm['avg_cycles']} max={cm['max_cycles']} cycles")

    for kind in args.scenarios:
        res = run_scenario(town, kind)
        results["scenarios"][kind] = res
        print(f"\n=== PC: {kind} ({res['occupied_slots']} slots) ===")
        for label, key in [
            ("First save      (StorageProdSaveFull)", "first_save"),
            ("Unchanged save  (StorageProdSaveFull)", "unchanged_save"),
            ("Modified PC save(StorageProdSaveFull)", "modified_save"),
        ]:
            d = res[key]
            ck = d["PackedPC_Checksum"]
            sp = d["StorageScanPool"]
            cr = d["StorageCRC32"]
            tot_c = d["StorageProdSaveFull"]["cycles"] or 1
            print(f"  {label}: {fmt_entry(d, 'StorageProdSaveFull')}")
            print(f"    StorageScanPool    : {fmt_entry(d, 'StorageScanPool')} ({100.0*sp['cycles']/tot_c:.1f}%)")
            print(f"    PackedPC_Checksum  : {fmt_entry(d, 'PackedPC_Checksum')} ({100.0*ck['cycles']/tot_c:.1f}%)")
            print(f"    StorageCRC32       : {fmt_entry(d, 'StorageCRC32')} ({100.0*cr['cycles']/tot_c:.1f}%)")
        ps = res["player_saved_the_game"]
        print(f"  Player SavedTheGame (incl text/SFX): {fmt_entry(ps, 'SavedTheGame')} "
              f"[SaveGameData={ps['SaveGameData']['frames']}f, StorageProdSaveFull={ps['StorageProdSaveFull']['frames']}f]")
        sc = res["scoped_commit"]
        print(f"  Scoped commit (SaveOptions)        : {fmt_entry(sc, 'StorageProdSaveOptions')}")
        print(f"    PackedPC_Checksum  : {fmt_entry(sc, 'PackedPC_Checksum')}")
        cl = res["cold_load"]
        print(f"  Cold load preview (TryLoadSaveData): {fmt_entry(cl, 'TryLoadSaveData')} "
              f"[StorageProdPreview={cl['StorageProdPreview']['frames']}f]")
        print(f"  Cold load full    (TryLoadSaveFile): {fmt_entry(cl, 'TryLoadSaveFile')} "
              f"[StorageProdLoad={cl['StorageProdLoad']['frames']}f]")
        print(f"    PackedPC_Checksum (boot+load)    : {fmt_entry(cl, 'PackedPC_Checksum')}")
        print(f"    StorageScanPool   (boot+load)    : {fmt_entry(cl, 'StorageScanPool')}")

    if args.json:
        args.json.write_text(json.dumps(results, indent=2) + "\n")
        print(f"\nWrote {args.json}")


if __name__ == "__main__":
    main()
