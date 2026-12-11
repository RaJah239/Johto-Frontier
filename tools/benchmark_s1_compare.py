#!/usr/bin/env python3
"""Audited S1 reproducible benchmark: Original c543b0a3a vs M9 Production ROM.

Measures empty (0), partial (160), and full (320) PC occupancy across 3
independent repeats with CGB double speed, locked RTC, zero duplicate hooks,
exact SP-matched return tracking, and identical save contents/transaction state.
"""
from __future__ import annotations

import argparse
import hashlib
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests" / "emulator"))
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game
from opening import reach_town
from benchmark_storage import CycleProfiler, PC_SLOTS, PROD_SPECIES, PROD_MOVESETS, NICK, pc_indices

ORIG_ROM = Path("/tmp/jf_orig/johtofrontier.gbc")
PROD_ROM = ROOT / "johtofrontier.gbc"
CYCLES_PER_FRAME_DBL = 140448
SAVE_ENTRY = 4
SLOT_HANDLE = 99
MOVE_HANDLES = (229, 228, 227, 226)


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def call_iso(g: Game, entry_name: str, bc: int | None = None, check_carry: bool = False, max_frames: int = 3000):
    """Isolated routine call via $0100 trampoline (rIE=0, zero intermediate hooks)."""
    gb = g.gb
    bank, address = g.symbol(entry_name)
    stack_top = g.symbol("wStackTop")[1]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF0F] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[g.symbol("hROMBank")[1]] = bank
    gb.memory[0, 0x100:0x103] = [0x00, 0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0x00, 0x01]
    rf = gb.register_file
    rf.SP = stack_top - 2
    rf.PC = address
    if bc is not None:
        rf.B = (bc >> 8) & 0xFF
        rf.C = bc & 0xFF

    key1_before = gb.memory[0xFF4D]
    f0 = gb.frame_count
    c0 = gb._cycles()
    done = {}

    def on_ret(_):
        if not done:
            done["frames"] = gb.frame_count - f0
            done["cycles"] = gb._cycles() - c0

    gb.hook_register(0, 0x100, on_ret, None)
    try:
        for _ in range(max_frames):
            gb.tick(1, False)
            if rf.PC == 0x101:
                assert rf.SP == stack_top, entry_name
                break
        else:
            raise AssertionError(f"{entry_name} timed out")
        carry = bool(rf.F & 0x10)
        if check_carry:
            assert not carry, f"{entry_name} returned carry (A={rf.A})"
        return {
            "frames": done.get("frames", gb.frame_count - f0),
            "cycles": done.get("cycles", gb._cycles() - c0),
            "speed": "double" if (key1_before & 0x80) else "single",
            "ie": 0,
            "a": rf.A,
            "carry": carry,
        }
    finally:
        gb.hook_deregister(0, 0x100)


def store_slot_any(g: Game, template: bytes, box: int, slot: int, n: int, is_prod: bool, salt: int = 0):
    word = PROD_SPECIES[(n + salt) % len(PROD_SPECIES)]
    moves = PROD_MOVESETS[((n // 2) + salt) % len(PROD_MOVESETS)]
    owner = (n + 1 + salt * 37) & 0xFFFF
    level = 2 + ((n + salt) % 48)  # 2..49, legal under MAX_LEVEL=50 on both ROMs

    rec = bytearray(template)
    if is_prod:
        from test_dynamic import bind
        from test_m5d1 import bind as mbind
        bind(g, word, SLOT_HANDLE)
        rec[0] = SLOT_HANDLE
        handles = []
        for i, m in enumerate(moves):
            if m:
                mbind(g, m, MOVE_HANDLES[i])
                handles.append(MOVE_HANDLES[i])
            else:
                handles.append(0)
        rec[2:6] = bytes(handles)
    else:
        rec[0] = word
        rec[2:6] = bytes(moves)

    rec[6:8] = owner.to_bytes(2, "big")
    rec[31] = level
    g.write("wBufferMon", bytes(rec))
    g.write("wBufferMonNickname", NICK)
    g.write("wBufferMonOT", NICK)
    if is_prod:
        res = call_iso(g, "StoreBufferMonInBox", bc=(box << 8) | slot, check_carry=True)
        assert not res["carry"]
    else:
        g.write("wBufferMonBox", bytes([box]))
        g.write("wBufferMonSlot", bytes([slot]))
        res = call_iso(g, "UpdateStorageBoxMonFromTemp", check_carry=False)
        assert res["a"] == 0, f"orig UpdateStorageBoxMonFromTemp failed at {(box, slot)}: A={res['a']}"


def continue_any(g: Game):
    g.hook("PlayerEvents")
    for _ in range(400):
        if "PlayerEvents" in g.hits:
            return
        g.press("start", 2, 20)
        g.press("a", 2, 30)
    raise AssertionError("failed to continue into PlayerEvents")


def save_menu_any(g: Game):
    for _ in range(20):
        g.press("b", 2, 15)
    g.press("start", 2, 35)
    for _ in range(12):
        if g.read("wMenuSelection")[0] == SAVE_ENTRY:
            break
        g.press("down", 2, 15)
    assert g.read("wMenuSelection")[0] == SAVE_ENTRY
    g.press("a", 2, 50)
    g.press("a", 2, 5)
    for _ in range(160):
        g.tick(1)
    g.press("a", 2, 20)


def prepare_states(rom: Path, is_prod: bool, occupancies: list[str]):
    """Build primed states + cartridge RAM for empty/partial/full occupancy."""
    with Game(rom) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        template = bytes(g.read("wPartyMon1", 48))
        town = g.save_state()

    out = {}
    for kind in occupancies:
        indices = pc_indices(kind)
        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            g.load_state(town)
            if is_prod:
                call_iso(g, "StorageProdSaveFull", check_carry=True)
            else:
                call_iso(g, "SaveGameData", check_carry=False)
            g.write("wSaveFileExists", b"\x01")
            for idx in indices:
                box, slot = PC_SLOTS[idx]
                store_slot_any(g, template, box, slot, idx, is_prod=is_prod, salt=0)
            if indices:
                if is_prod:
                    call_iso(g, "StorageProdSaveFull", check_carry=True)
                else:
                    call_iso(g, "SaveGameData", check_carry=False)
            primed_unchanged = g.save_state()

            # Build a 1-mon PC edited state (edit box 1, slot 1) BEFORE export_cartridge()
            box, slot = PC_SLOTS[0]
            store_slot_any(g, template, box, slot, 0, is_prod=is_prod, salt=7)
            primed_edited = g.save_state()

            # Reload unchanged state to export matching cartridge RAM/RTC
            g.load_state(primed_unchanged)
            ram, rtc = g.export_cartridge()

        out[kind] = {
            "count": len(indices),
            "unchanged_state": primed_unchanged,
            "edited_state": primed_edited,
            "ram": ram,
            "rtc": rtc,
        }
    return out


def run_benchmark(rom: Path, is_prod: bool, occupancies: list[str], repeats: int):
    states = prepare_states(rom, is_prod, occupancies)
    results = {"rom": str(rom), "sha256": sha256(rom), "occupancies": {}}
    for kind in occupancies:
        st = states[kind]
        rec = {"slots": st["count"], "isolated": {}, "live": {}}

        # Isolated measurements (3 repeats each)
        with Game(rom) as g:
            g.gb.rtc_lock_experimental(True)
            for label, state_key, routine in [
                ("save_unchanged", "unchanged_state", "SaveGameData"),
                ("save_1mon_edit", "edited_state", "SaveGameData"),
                ("save_options", "unchanged_state", "SaveOptions"),
            ]:
                fs, cs, spds = [], [], []
                for _ in range(repeats):
                    g.load_state(st[state_key])
                    r = call_iso(g, routine, check_carry=is_prod)
                    fs.append(r["frames"])
                    cs.append(r["cycles"])
                    spds.append(r["speed"])
                rec["isolated"][label] = {"frames": fs, "cycles": cs, "speed": spds[0]}

        # Live player-facing measurements (3 repeats each, active IRQs)
        live_keys = ("TryLoadSaveData", "TryLoadSaveFile", "SaveGameData", "SavedTheGame")
        live_acc = {k: {"frames": [], "cycles": [], "speed": None} for k in live_keys}
        for _ in range(repeats):
            with Game(rom, ram=st["ram"], rtc=st["rtc"]) as g:
                g.gb.rtc_lock_experimental(True)
                prof = CycleProfiler(g, list(live_keys))
                continue_any(g)
                s1 = prof.snapshot()
                for k in ("TryLoadSaveData", "TryLoadSaveFile"):
                    live_acc[k]["frames"].append(s1[k]["frames"])
                    live_acc[k]["cycles"].append(s1[k]["cycles"])
                    live_acc[k]["speed"] = s1[k]["speed"]
                prof.reset()
                save_menu_any(g)
                s2 = prof.snapshot()
                for k in ("SaveGameData", "SavedTheGame"):
                    live_acc[k]["frames"].append(s2[k]["frames"])
                    live_acc[k]["cycles"].append(s2[k]["cycles"])
                    live_acc[k]["speed"] = s2[k]["speed"]
                prof.close()
        rec["live"] = live_acc
        results["occupancies"][kind] = rec
    return results


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--repeats", type=int, default=3)
    ap.add_argument("--occupancies", nargs="+", default=["empty", "partial", "full"],
                    choices=["empty", "partial", "full"])
    ap.add_argument("--json", type=Path, help="Optional JSON report path")
    args = ap.parse_args()

    assert ORIG_ROM.exists(), f"Missing original reference ROM: {ORIG_ROM}"
    assert PROD_ROM.exists(), f"Missing production ROM: {PROD_ROM}"

    orig = run_benchmark(ORIG_ROM, is_prod=False, occupancies=args.occupancies, repeats=args.repeats)
    prod = run_benchmark(PROD_ROM, is_prod=True, occupancies=args.occupancies, repeats=args.repeats)

    print(f"ORIG: {orig['rom']} sha256={orig['sha256']}")
    print(f"PROD: {prod['rom']} sha256={prod['sha256']}")
    for kind in args.occupancies:
        o = orig["occupancies"][kind]
        p = prod["occupancies"][kind]
        print(f"\n=== Occupancy: {kind} ({o['slots']} slots, {args.repeats} repeats, CGB double speed) ===")
        for label in ("save_unchanged", "save_1mon_edit", "save_options"):
            oi, pi = o["isolated"][label], p["isolated"][label]
            ratio = pi["cycles"][0] / max(1, oi["cycles"][0])
            print(f"  [iso ] {label:18s} | orig={oi['frames']}f ({oi['cycles'][0]:10,d} cyc, {oi['cycles'][0]/CYCLES_PER_FRAME_DBL:5.2f}f) | prod={pi['frames']}f ({pi['cycles'][0]:10,d} cyc, {pi['cycles'][0]/CYCLES_PER_FRAME_DBL:5.2f}f) | {ratio:7.1f}x")
        for label in ("TryLoadSaveData", "TryLoadSaveFile", "SaveGameData", "SavedTheGame"):
            ol, pl = o["live"][label], p["live"][label]
            ratio = pl["cycles"][0] / max(1, ol["cycles"][0])
            print(f"  [live] {label:18s} | orig={ol['frames']}f ({ol['cycles'][0]:10,d} cyc, {ol['cycles'][0]/CYCLES_PER_FRAME_DBL:5.2f}f) | prod={pl['frames']}f ({pl['cycles'][0]:10,d} cyc, {pl['cycles'][0]/CYCLES_PER_FRAME_DBL:5.2f}f) | {ratio:7.2f}x")

    if args.json:
        args.json.write_text(json.dumps({"orig": orig, "prod": prod}, indent=2) + "\n")
        print(f"\nWrote {args.json}")


if __name__ == "__main__":
    main()
