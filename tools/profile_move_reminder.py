"""M8d-1 Move Reminder profiler and ROM/RAM memory audit.

Read-only profiling and audit tool: does not modify production ROMs or gameplay.
Measures Move Reminder operations at CGB double speed with active interrupts,
locked RTC, 3 reproducible repeats, and directly measured CPU cycles via `gb._cycles()`.
"""
import argparse
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game, ROM
from opening import reach_town
from benchmark_storage import CycleProfiler

PROD_ROM = ROOT / "johtofrontier.gbc"
MOVEDEV_ROM = ROOT / "johtofrontier_movedev.gbc"


def audit_learnsets():
    """Scan data/pokemon/evos_attacks*.asm for production learnset size distribution."""
    counts = []
    for p in sorted((ROOT / "data/pokemon").glob("evos_attacks*.asm")):
        cur = None
        cnt = 0
        for line in p.read_text().splitlines():
            s = line.strip()
            if s.endswith("EvosAttacks:"):
                if cur is not None:
                    counts.append((cnt, cur))
                cur = s[:-1]
                cnt = 0
            elif s.startswith("learn "):
                cnt += 1
        if cur is not None:
            counts.append((cnt, cur))
    counts.sort(reverse=True)
    print("=== Production Learnset Size Distribution ===")
    if counts:
        print(f"  Species scanned: {len(counts)}")
        print(f"  Max: {counts[0][0]} ({counts[0][1]}) | Top 5: {counts[:5]}")
        print(f"  Median: {counts[len(counts)//2][0]} ({counts[len(counts)//2][1]}) | Min: {counts[-1][0]} ({counts[-1][1]})")


def audit_memory_map(map_path):
    """Parse RGBLINK .map file for ROM0, ROMX, WRAM0, WRAMX, HRAM, SRAM layout."""
    txt = map_path.read_text()
    cur = None
    banks = {}
    sections = {}
    for line in txt.splitlines():
        m = re.match(r"^(ROM0|ROMX|WRAM0|WRAMX|SRAM|HRAM) bank #(\d+):", line)
        if m:
            cur = (m.group(1), int(m.group(2)))
            banks[cur] = {"empty": [], "total": 0}
            sections[cur] = []
            continue
        if not cur:
            continue
        me = re.match(r"\s+EMPTY: \$([0-9a-f]+)-\$([0-9a-f]+) \(\$([0-9a-f]+) bytes?\)", line)
        if me:
            banks[cur]["empty"].append((int(me.group(1), 16), int(me.group(2), 16), int(me.group(3), 16)))
            continue
        mt = re.match(r"\s+TOTAL EMPTY: \$([0-9a-f]+) bytes?", line)
        if mt:
            banks[cur]["total"] = int(mt.group(1), 16)
            continue
        ms = re.match(r'\s+SECTION: \$([0-9a-f]+)-\$([0-9a-f]+) \(\$([0-9a-f]+) bytes?\) \["([^"]+)"\]', line)
        if ms:
            sections[cur].append((int(ms.group(1), 16), int(ms.group(2), 16), int(ms.group(3), 16), ms.group(4)))

    print(f"\n=== Memory Map Audit ({map_path.name}) ===")
    romx = [(b, d["total"], max((x[2] for x in d["empty"]), default=0)) for (k, b), d in sorted(banks.items()) if k == "ROMX"]
    full_b = [b for b, t, _ in romx if t == 0]
    tight_b = [(b, t) for b, t, _ in romx if 0 < t < 256]
    large_b = sorted([(t, mx, b) for b, t, mx in romx if t >= 8192], reverse=True)
    print(f"  ROMX total banks: {len(romx)}")
    print(f"  ROMX full (0 free): {len(full_b)} banks -> {full_b}")
    print(f"  ROMX tight (<256B free): {len(tight_b)} banks -> {tight_b}")
    print(f"  ROMX large (>=8KiB free): {len(large_b)} banks; top 10 (free, max_contig, bank): {large_b[:10]}")
    for k in ("ROM0", "WRAM0", "WRAMX", "HRAM", "SRAM"):
        items = [(b, d["total"], d["empty"]) for (kk, b), d in sorted(banks.items()) if kk == k]
        print(f"  {k}:")
        for b, t, em in items:
            em_str = ", ".join(f"${a:04x}-${e:04x}({sz}B)" for a, e, sz in em) if em else "none"
            print(f"    bank #{b}: free={t:4d}B | {em_str}")


def _patch_learnset(game, entries_bytes):
    """Write a synthetic learnset into unused tail of BANK('Evolutions and Attacks')
    and repoint wPartyMon1Species's EvosAttacksPointers entry (in-memory only)."""
    sp_handle = game.read("wPartyMon1Species")[0]
    sp_entries = game.symbol("wPokemonIndexTableEntries")[1]
    word = game.gb.memory[3, sp_entries + 2 * (sp_handle - 1)] | (game.gb.memory[3, sp_entries + 2 * (sp_handle - 1) + 1] << 8)
    ptr_b, ptr_a = game.symbol("EvosAttacksPointers")
    # Place synthetic learnset at $7800 in BANK('Evolutions and Attacks') (safe in-memory scratch in ROMX bank)
    ea_addr = 0x7800
    blob = b"\x00" + entries_bytes + b"\x00"
    assert ea_addr + len(blob) <= 0x8000
    for i, b in enumerate(blob):
        game.gb.memory[ptr_b, ea_addr + i] = b
    if word <= 253:
        game.gb.memory[ptr_b, ptr_a + 2 * (word - 1)] = ea_addr & 0xFF
        game.gb.memory[ptr_b, ptr_a + 2 * (word - 1) + 1] = ea_addr >> 8
    else:
        fb, fa = game.symbol("FixtureEvosAttacksPointers")
        idx = word - 254
        game.gb.memory[fb, fa + 2 * idx] = ea_addr & 0xFF
        game.gb.memory[fb, fa + 2 * idx + 1] = ea_addr >> 8


def _encode_learnset(move_words, level=1):
    out = bytearray()
    for w in move_words:
        out.append(level)
        out.append(w & 0xFF)
        out.append((w >> 8) & 0xFF)
    return bytes(out)


def _probe_build(rom_path, town_state, learnset_bytes, *, level=50, known_handles=None, repeats=3):
    """Measure GetRemindableMoves (MoveList_Build) cycles, frames, and inner call counts."""
    from benchmark_facilities import call_probe
    watch = (
        "MoveList_ReadEntry",
        "MoveList_EarlierSame",
        "MoveList_PartyKnows",
        "GetMoveWordInstalled",
        "GetFarByte",
        "DynLiveEqValue",
    )
    frames_list = []
    cycles_list = []
    last_snap = None
    offered_count = None
    with Game(rom_path) as g:
        for _ in range(repeats):
            g.load_state(town_state)
            g.write("wCurPartyMon", b"\x00")
            g.write("wPartyMon1Level", bytes((level,)))
            if known_handles is not None:
                g.write_raw("wPartyMon1Moves", bytes(known_handles))
            if learnset_bytes is not None:
                _patch_learnset(g, learnset_bytes)
            snap = call_probe(g, "GetRemindableMoves", watch_names=watch, check_carry=False)
            frames_list.append(snap["GetRemindableMoves"]["frames"])
            cycles_list.append(snap["GetRemindableMoves"]["cycles"])
            offered_count = g.read("wd002")[0]
            last_snap = snap
    return offered_count, frames_list, cycles_list, last_snap


def _probe_interactive(rom_path, town_state, learnset_bytes, *, label="", repeats=3):
    """Measure interactive Move Reminder menu: open/build, initial draw, cursor down, select/teach, cancel."""
    import test_m6b as m6b
    watch = (
        "GetRemindableMoves",
        "MoveList_OrdinalWord",
        "MoveList_AcquireAndName",
        "GetMoveWordName",
        "GetMoveWordData",
        "GetMoveWordField",
        "GetFarByte",
        "MainlineAcquireMove",
        "_MoveTableGarbageCollection",
    )
    open_f, open_c = [], []
    down_f, down_c = [], []
    teach_f, teach_c = [], []
    last_open, last_down, last_teach = None, None, None

    with Game(rom_path) as g:
        for _ in range(repeats):
            g.load_state(town_state)
            g.write("wPartyMon1Level", b"\x64")
            g.write("wMoney", (100_000).to_bytes(3, "big"))
            # Give 1 known move so teaching adds to slot 2 cleanly without overwrite prompt
            g.write_raw("wPartyMon1Moves", bytes((g.read_raw("wPartyMon1Moves")[0], 0, 0, 0)))
            g.write("wPartyMon1PP", bytes((35, 0, 0, 0)))
            if learnset_bytes is not None:
                _patch_learnset(g, learnset_bytes)

            # 1. Measure ChooseMoveToLearn initial display (from GetRemindableMoves through first menu loop wait)
            prof = CycleProfiler(g, watch)
            try:
                m6b.start(g, "MoveRelearner")
                # Step through intro -> Yes -> party select -> move menu ready (w2DMenuCursorInitY / ScrollingMenu)
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                # Use test_m6b's open_reminder style: press A until ChooseMoveToLearn is entered and menu is drawn
                g.hook("ChooseMoveToLearn")
                g.hits.discard("ChooseMoveToLearn")
                g.until(lambda: "ChooseMoveToLearn" in g.hits, limit=3000, button="a")
                # Let menu finish initial draw (20 frames idle)
                g.tick(20)
                open_f.append(g.gb.frame_count - f0)
                open_c.append(g.gb._cycles() - c0)
                last_open = prof.snapshot()
            finally:
                prof.close()

            # 2. Measure single cursor-down move + redraw
            prof = CycleProfiler(g, watch)
            try:
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                g.press("down", 2, 18)
                down_f.append(g.gb.frame_count - f0)
                down_c.append(g.gb._cycles() - c0)
                last_down = prof.snapshot()
            finally:
                prof.close()

            # 3. Measure selecting & teaching the highlighted move (through MoveReminderPaymentReceivedText / recheck)
            prof = CycleProfiler(g, watch)
            try:
                f0 = g.gb.frame_count
                c0 = g.gb._cycles()
                g.press("a", 2, 20)
                # Advance until GetRemindableMoves is called for .recheck_for_moves (after teaching + payment)
                g.until(lambda: prof.stats["GetRemindableMoves"]["calls"] >= 1, limit=3000, button="a")
                teach_f.append(g.gb.frame_count - f0)
                teach_c.append(g.gb._cycles() - c0)
                last_teach = prof.snapshot()
            finally:
                prof.close()

    print(f"\n  [Interactive: {label}]")
    print(f"    Open+MenuDraw (incl text/input): {open_f} f | GetRemindableMoves={last_open['GetRemindableMoves']['cycles']} cyc ({last_open['GetRemindableMoves']['frames']}f) | OrdinalWord={last_open['MoveList_OrdinalWord']['calls']}x ({last_open['MoveList_OrdinalWord']['cycles']} cyc) | WordName={last_open['GetMoveWordName']['calls']}x ({last_open['GetMoveWordName']['cycles']} cyc) | WordData={last_open['GetMoveWordData']['calls']}x ({last_open['GetMoveWordData']['cycles']} cyc) | GC={last_open['_MoveTableGarbageCollection']['calls']}")
    print(f"    Cursor Down+Redraw (20f window): {down_f} f | OrdinalWord={last_down['MoveList_OrdinalWord']['calls']}x ({last_down['MoveList_OrdinalWord']['cycles']} cyc) | WordName={last_down['GetMoveWordName']['calls']}x ({last_down['GetMoveWordName']['cycles']} cyc) | WordData={last_down['GetMoveWordData']['calls']}x ({last_down['GetMoveWordData']['cycles']} cyc) | GetFarByte={last_down['GetFarByte']['calls']}x")
    print(f"    Select+Teach+Recheck (incl UI) : {teach_f} f | OrdinalWord={last_teach['MoveList_OrdinalWord']['calls']}x ({last_teach['MoveList_OrdinalWord']['cycles']} cyc) | AcquireAndName={last_teach['MoveList_AcquireAndName']['calls']}x ({last_teach['MoveList_AcquireAndName']['cycles']} cyc) | Recheck={last_teach['GetRemindableMoves']['cycles']} cyc ({last_teach['GetRemindableMoves']['frames']}f) | AcquireMove={last_teach['MainlineAcquireMove']['calls']}x | GC={last_teach['_MoveTableGarbageCollection']['calls']}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--repeats", type=int, default=3)
    args = parser.parse_args()

    audit_learnsets()
    audit_memory_map(PROD_ROM.with_suffix(".map"))

    print(f"\n=== Move Reminder GetRemindableMoves (MoveList_Build) Scaling (repeats={args.repeats}, CGB double speed) ===")
    with Game(PROD_ROM) as g:
        g.gb.rtc_lock_experimental(True)
        reach_town(g)
        town_prod = g.save_state()

    # Representative build cases on production ROM
    cases = [
        ("0_no_eligible (all gated)", _encode_learnset(range(1, 16), level=99), 50),
        ("1_small_10_moves", _encode_learnset(range(1, 11), level=1), 50),
        ("2_typical_16_moves (real max)", _encode_learnset(range(1, 17), level=1), 50),
        ("3_large_40_moves", _encode_learnset(range(1, 41), level=1), 50),
        ("4_dupes_known_gated (40 src)", _encode_learnset(list(range(1, 16)) + list(range(1, 16)), level=1) + _encode_learnset(range(16, 26), level=99), 50),
        ("5_max_250_moves", _encode_learnset(range(1, 251), level=1), 100),
    ]
    for label, ls, lvl in cases:
        n, frms, cycs, snap = _probe_build(PROD_ROM, town_prod, ls, level=lvl, repeats=args.repeats)
        print(
            f"  {label:30s}: offered={n:3d} | frames={frms} | cycles={cycs[0]:9d} | "
            f"ReadEntry={snap['MoveList_ReadEntry']['calls']:5d}x | EarlierSame={snap['MoveList_EarlierSame']['calls']:3d}x ({snap['MoveList_EarlierSame']['cycles']:8d} cyc) | "
            f"PartyKnows={snap['MoveList_PartyKnows']['calls']:3d}x ({snap['MoveList_PartyKnows']['cycles']:7d} cyc) | "
            f"Installed={snap['GetMoveWordInstalled']['calls']:3d}x ({snap['GetMoveWordInstalled']['cycles']:6d} cyc) | "
            f"GetFarByte={snap['GetFarByte']['calls']:5d}x"
        )

    # Extended species & moves in movedev
    if MOVEDEV_ROM.exists():
        with Game(MOVEDEV_ROM) as g:
            g.gb.rtc_lock_experimental(True)
            reach_town(g)
            town_mv = g.save_state()
        ext_words = [1, 2, 3, 4, 254, 255, 256, 257, 511, 512, 4095, 0x09DE, 0x0ADE, 0x0BDE, 0x0CDE, 0x0DDE]
        n, frms, cycs, snap = _probe_build(MOVEDEV_ROM, town_mv, _encode_learnset(ext_words, level=1), level=100, repeats=args.repeats)
        print(
            f"  {'6_movedev_16_extended':30s}: offered={n:3d} | frames={frms} | cycles={cycs[0]:9d} | "
            f"ReadEntry={snap['MoveList_ReadEntry']['calls']:5d}x | EarlierSame={snap['MoveList_EarlierSame']['calls']:3d}x ({snap['MoveList_EarlierSame']['cycles']:8d} cyc) | "
            f"PartyKnows={snap['MoveList_PartyKnows']['calls']:3d}x ({snap['MoveList_PartyKnows']['cycles']:7d} cyc) | "
            f"Installed={snap['GetMoveWordInstalled']['calls']:3d}x ({snap['GetMoveWordInstalled']['cycles']:6d} cyc) | "
            f"GetFarByte={snap['GetFarByte']['calls']:5d}x"
        )

    print(f"\n=== Interactive Move Reminder Operations (repeats={args.repeats}, CGB double speed) ===")
    _probe_interactive(PROD_ROM, town_prod, _encode_learnset(range(1, 17), level=1), label="typical_16_moves", repeats=args.repeats)
    _probe_interactive(PROD_ROM, town_prod, _encode_learnset(range(1, 61), level=1), label="large_60_moves", repeats=args.repeats)
    if MOVEDEV_ROM.exists():
        _probe_interactive(MOVEDEV_ROM, town_mv, _encode_learnset(ext_words, level=1), label="movedev_16_extended", repeats=args.repeats)


if __name__ == "__main__":
    main()
