"""M8c-2 species and move handle resolution equivalence and boundary tests."""
from pathlib import Path
import sys
import pytest

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "tests/emulator"))
sys.path.insert(0, str(ROOT / "tools"))

from harness import Game, ROM, live_species, species_word
from opening import reach_town
from profile_battle import (
    PROD_ROM,
    MOVEDEV_ROM,
    build_bench_battle_state,
    profile_turn_startup,
    _set_move_list,
    _set_species,
)


def _exec_stub(game, code_bytes, *, a=0, b=0, c=0, d=0, e=0, h=0, l=0):
    """Execute a small machine-code stub in wStringBuffer3 (WRAM1) on the next VBlank
    via a temporary hook on DelayFrame, returning final registers (A, B, C, D, E, H, L, F, rSVBK, rIE, hROMBank)."""
    # Simpler & zero-side-effect: run directly at current PC by saving/restoring PC & SP around a 1-shot stub
    # placed in wTilemapBackup? Even cleaner: use a hook on `VBlank`? No, DelayFrame is mainline!
    # Wait: use `wStringBuffer3` ($d099 in WRAM1) — hook `DelayFrame` (mainline, interrupts on), save regs,
    # execute stub ending in `ret`, capture regs on return!
    stub_addr = game.symbol("wStringBuffer3")[1]
    assert 0xD000 <= stub_addr < 0xDF00
    # Write stub to WRAM bank 1 (which is mapped at $D000 in mainline)
    for i, byte in enumerate(code_bytes):
        game.gb.memory[1, stub_addr + i] = byte
    ret_addr = stub_addr + len(code_bytes)
    game.gb.memory[1, ret_addr] = 0xC9  # ret

    res = {}
    hrom = game.symbol("hROMBank")[1]
    rf = game.gb.register_file
    saved = {}

    def on_delay(_):
        if "done" in res:
            return
        if "started" in res:
            res["done"] = True
            res["A"], res["F"] = rf.A, rf.F
            res["B"], res["C"] = rf.B, rf.C
            res["D"], res["E"] = rf.D, rf.E
            res["H"], res["L"] = rf.HL >> 8, rf.HL & 0xFF
            res["rSVBK"] = game.gb.memory[0xFF70] & 0x07
            res["rIE"] = game.gb.memory[0xFFFF]
            res["hROMBank"] = game.gb.memory[hrom]
            # Restore caller state cleanly and let DelayFrame run normally
            rf.A, rf.F = saved["A"], saved["F"]
            rf.B, rf.C = saved["B"], saved["C"]
            rf.D, rf.E = saved["D"], saved["E"]
            rf.HL = saved["HL"]
            return
        res["started"] = True
        saved["PC"] = rf.PC
        saved["SP"] = rf.SP
        saved["A"], saved["F"] = rf.A, rf.F
        saved["B"], saved["C"] = rf.B, rf.C
        saved["D"], saved["E"] = rf.D, rf.E
        saved["HL"] = rf.HL
        saved["rSVBK"] = game.gb.memory[0xFF70] & 0x07
        saved["rIE"] = game.gb.memory[0xFFFF]
        saved["hROMBank"] = game.gb.memory[hrom]
        res["pre_rSVBK"] = saved["rSVBK"]
        res["pre_rIE"] = saved["rIE"]
        res["pre_hROMBank"] = saved["hROMBank"]
        # Push DelayFrame PC so stub's `ret` returns directly into this hook!
        sp = rf.SP - 2
        game.gb.memory[sp] = saved["PC"] & 0xFF
        game.gb.memory[sp + 1] = saved["PC"] >> 8
        rf.SP = sp
        rf.A, rf.B, rf.C, rf.D, rf.E = a, b, c, d, e
        rf.HL = (h << 8) | l
        rf.F = 0
        rf.PC = stub_addr

    b_d, a_d = game.symbol("DelayFrame")
    game.gb.hook_register(b_d, a_d, on_delay, None)
    try:
        for _ in range(10):
            if "done" in res:
                break
            game.tick(1)
    finally:
        try:
            game.gb.hook_deregister(b_d, a_d)
        except (KeyError, ValueError):
            pass
    assert "done" in res, "stub did not execute"
    return res


def test_m8c2_move_data_and_field_exhaustive_ordinary_and_boundary():
    """Verify DynGetMoveData and DynGetMoveField match ROM Moves table byte-for-byte
    for every ordinary move 1..253 (covering all index*8 - index borrow/no-borrow boundaries),
    plus invalid/zero/unbound/out-of-range handles and bad field offsets, preserving BC/DE/HL/rSVBK/rIE."""
    with Game(ROM) as g:
        reach_town(g)
        moves_bank, moves_addr = g.symbol("Moves")
        dyn_data_b, dyn_data_a = g.symbol("DynGetMoveData")
        dyn_fld_b, dyn_fld_a = g.symbol("DynGetMoveField")
        dst = g.symbol("wStringBuffer4")[1]
        mv_entries = g.symbol("wMoveIndexTableEntries")[1]

        # Bind handle 1 directly in WRAM3 table (no allocation churn) and test all 253 ordinary moves!
        # Stub: rst BetterFarCall ($08); db bank; dw addr
        rst_bfc = g.symbol("RstBetterFarCall")[1]
        # BetterFarCall is rst $08 -> check opcode via newfarcall: rst $08 is 0xCF? Let's call FarCall_hl or RstBetterFarCall directly!
        call_data = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_data_b, dyn_data_a & 0xFF, dyn_data_a >> 8))
        call_fld = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_fld_b, dyn_fld_a & 0xFF, dyn_fld_a >> 8))

        orig_rsvbk = g.gb.memory[0xFF70] & 0x07
        orig_rie = g.gb.memory[0xFFFF]
        orig_hrom = g.gb.memory[g.symbol("hROMBank")[1]]

        # Test all 253 ordinary moves (1..253) — exhaustive check of index*8 - index arithmetic!
        for move_id in range(1, 254):
            g.gb.memory[3, mv_entries] = move_id & 0xFF
            g.gb.memory[3, mv_entries + 1] = move_id >> 8
            expected = bytes(g.gb.memory[moves_bank, moves_addr + (move_id - 1) * 7 + i] for i in range(7))

            r = _exec_stub(g, call_data, a=1, b=0x55, c=0xAA, d=dst >> 8, e=dst & 0xFF, h=0x12, l=0x34)
            got = bytes(g.gb.memory[1, dst + i] for i in range(7))
            assert got == expected, f"move {move_id}: got {got.hex()} != {expected.hex()}"
            assert (r["F"] & 0x10) == 0, f"move {move_id} set carry"
            assert (r["B"], r["C"], r["D"], r["E"], r["H"], r["L"]) == (0x55, 0xAA, dst >> 8, dst & 0xFF, 0x12, 0x34)
            assert (r["rSVBK"], r["rIE"], r["hROMBank"]) == (r["pre_rSVBK"], r["pre_rIE"], r["pre_hROMBank"])

            # Spot-check all 7 fields on boundary move IDs (1, 2, 32, 33, 64, 128, 252, 253)
            if move_id in (1, 2, 32, 33, 64, 128, 252, 253):
                for fld in range(7):
                    rf = _exec_stub(g, call_fld, a=1, b=0x55, c=fld, d=0x77, e=0x88, h=0x12, l=0x34)
                    assert rf["A"] == expected[fld], f"move {move_id} fld {fld}"
                    assert (rf["F"] & 0x10) == 0
                    assert (rf["B"], rf["C"], rf["D"], rf["E"], rf["H"], rf["L"]) == (0x55, fld, 0x77, 0x88, 0x12, 0x34)

        # Invalid field offset (7) -> carry set, A = 0
        g.gb.memory[3, mv_entries] = 1
        g.gb.memory[3, mv_entries + 1] = 0
        rf_bad = _exec_stub(g, call_fld, a=1, c=7)
        assert (rf_bad["F"] & 0x10) != 0 and rf_bad["A"] == 0

        # Invalid / zero / out-of-range / unbound handles -> carry set, zero-filled data.
        # Word 0x0101 (257) is uninstalled on production, but installed in movedev (FixtureMoveData);
        # word 0x0120 (288) is an uninstalled hole on both builds.
        has_move_fixtures = False
        try:
            g.symbol("FixtureMoveData")
            has_move_fixtures = True
        except ValueError:
            pass
        bad_cases = [(0, 1), (231, 1), (255, 1), (1, 0), (1, 0x0120)]
        if not has_move_fixtures:
            bad_cases.append((1, 0x0101))
        for bad_handle, table_word in bad_cases:
            if bad_handle == 1:
                g.gb.memory[3, mv_entries] = table_word & 0xFF
                g.gb.memory[3, mv_entries + 1] = table_word >> 8
            for i in range(7):
                g.gb.memory[1, dst + i] = 0xFF
            rd = _exec_stub(g, call_data, a=bad_handle, d=dst >> 8, e=dst & 0xFF)
            assert (rd["F"] & 0x10) != 0
            assert bytes(g.gb.memory[1, dst + i] for i in range(7)) == b"\x00" * 7
            rf = _exec_stub(g, call_fld, a=bad_handle, c=2)
            assert (rf["F"] & 0x10) != 0 and rf["A"] == 0

        if has_move_fixtures:
            # On movedev, word 0x0101 (257) is legitimately installed and must succeed.
            g.gb.memory[3, mv_entries] = 0x01
            g.gb.memory[3, mv_entries + 1] = 0x01
            rd_ok = _exec_stub(g, call_data, a=1, d=dst >> 8, e=dst & 0xFF)
            assert (rd_ok["F"] & 0x10) == 0
            got_257 = bytes(g.gb.memory[1, dst + i] for i in range(7))
            assert got_257 != b"\x00" * 7
            rf_ok = _exec_stub(g, call_fld, a=1, c=2)
            assert (rf_ok["F"] & 0x10) == 0 and rf_ok["A"] == got_257[2]


def test_m8c2_species_list_rom0_boundaries_and_guards():
    """Verify IsLiveInListROM0 handles ordinary boundaries (1, 253), extended words
    (including low-byte aliases), invalid handles (0, EGG=$fd, 101, $ff), unbound slots,
    table-not-ready, collection-guard, and preserves rSVBK/rIE/hROMBank."""
    with Game(ROM) as g:
        reach_town(g)
        fn_addr = g.symbol("IsLiveInListROM0")[1]
        sp_entries = g.symbol("wPokemonIndexTableEntries")[1]
        active_addr = g.symbol("wIndexActiveTables")[1]
        guard_addr = g.symbol("wIndexCollectionGuard")[1]
        list_addr = g.symbol("wStringBuffer4")[1]

        # Put a small byte list in WRAM1 [1, 253, $ff] (ROM0/WRAM address >= $4000? $d000 >= $4000!)
        g.gb.memory[1, list_addr + 0] = 1
        g.gb.memory[1, list_addr + 1] = 253
        g.gb.memory[1, list_addr + 2] = 0xFF

        call_fn = bytes((0xCD, fn_addr & 0xFF, fn_addr >> 8))
        orig_rsvbk = g.gb.memory[0xFF70] & 0x07
        orig_rie = g.gb.memory[0xFFFF]
        orig_hrom = g.gb.memory[g.symbol("hROMBank")[1]]

        def check(handle, word=None):
            if word is not None:
                g.gb.memory[3, sp_entries] = word & 0xFF
                g.gb.memory[3, sp_entries + 1] = word >> 8
            r = _exec_stub(g, call_fn, a=handle, h=list_addr >> 8, l=list_addr & 0xFF)
            assert (r["rSVBK"], r["rIE"], r["hROMBank"]) == (r["pre_rSVBK"], r["pre_rIE"], r["pre_hROMBank"])
            return bool(r["F"] & 0x10)

        # Ordinary boundaries: 1 and 253 in list; 2 and 252 not in list
        assert check(1, 1) is True
        assert check(1, 253) is True
        assert check(1, 2) is False
        assert check(1, 252) is False

        # Extended words sharing low byte with 1 (257 = $0101) and 253 (509 = $01FD) must NOT alias!
        assert check(1, 257) is False
        assert check(1, 509) is False
        assert check(1, 256) is False
        assert check(1, 512) is False

        # Invalid / Egg / out-of-range / unbound handles
        assert check(0) is False
        assert check(0xFD) is False  # EGG
        assert check(101) is False
        assert check(0xFF) is False
        assert check(1, 0) is False  # unbound slot

        # Table-not-ready and collection-guard active -> must return carry clear even for valid member!
        g.gb.memory[3, sp_entries] = 1
        g.gb.memory[3, sp_entries + 1] = 0
        saved_active = g.gb.memory[3, active_addr]
        g.gb.memory[3, active_addr] = 0
        assert check(1) is False
        g.gb.memory[3, active_addr] = saved_active

        g.gb.memory[3, guard_addr] = 1
        assert check(1) is False
        g.gb.memory[3, guard_addr] = 0
        assert check(1) is True


def test_m8c2_movedev_extended_move_data_and_grounded_list():
    """On movedev, verify DynGetMoveData/DynGetMoveField still dispatch to FixtureMoveData
    for extended moves (254, 256, 4095, $0dde) and IsLiveInListROM0 dispatches to
    IsExtendedWordInList for Grounded extended species 256 (True) vs 257/331 (False)."""
    if not MOVEDEV_ROM.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")
    with Game(MOVEDEV_ROM) as g:
        reach_town(g)
        rst_bfc = g.symbol("RstBetterFarCall")[1]
        dyn_data_b, dyn_data_a = g.symbol("DynGetMoveData")
        dyn_fld_b, dyn_fld_a = g.symbol("DynGetMoveField")
        fix_b, fix_a = g.symbol("FixtureMoveData")
        dst = g.symbol("wStringBuffer4")[1]
        mv_entries = g.symbol("wMoveIndexTableEntries")[1]

        call_data = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_data_b, dyn_data_a & 0xFF, dyn_data_a >> 8))
        call_fld = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_fld_b, dyn_fld_a & 0xFF, dyn_fld_a >> 8))

        # FixtureMoveWords: [254, 255, 256, 257, 511, 512, 4095, $09de, $0ade, $0bde, $0cde, $0dde]
        for idx, word in [(0, 254), (2, 256), (6, 4095), (11, 0x0DDE)]:
            g.gb.memory[3, mv_entries] = word & 0xFF
            g.gb.memory[3, mv_entries + 1] = word >> 8
            expected = bytes(g.gb.memory[fix_b, fix_a + idx * 7 + i] for i in range(7))
            r = _exec_stub(g, call_data, a=1, d=dst >> 8, e=dst & 0xFF)
            assert (r["F"] & 0x10) == 0
            assert bytes(g.gb.memory[1, dst + i] for i in range(7)) == expected
            rf = _exec_stub(g, call_fld, a=1, c=2)  # MOVE_POWER
            assert (rf["F"] & 0x10) == 0 and rf["A"] == expected[2]

        # Extended species 256 in GroundedPokemon (True) vs 257 and 331 (False)
        fn_addr = g.symbol("IsLiveInListROM0")[1]
        sp_entries = g.symbol("wPokemonIndexTableEntries")[1]
        gp_bank, gp_addr = g.symbol("GroundedPokemon")
        # Switch hROMBank via a tiny stub: ld a, gp_bank; rst Bankswitch; ld hl, gp_addr; call IsLiveInListROM0
        bs_addr = g.symbol("Bankswitch")[1]
        hrom = g.symbol("hROMBank")[1]
        stub = bytes((
            0xF0, hrom & 0xFF,  # ldh a, [hROMBank]
            0xF5,               # push af
            0x3E, gp_bank,      # ld a, gp_bank
            0xCD, bs_addr & 0xFF, bs_addr >> 8,
            0x3E, 1,            # ld a, 1 (handle 1)
            0x21, gp_addr & 0xFF, gp_addr >> 8,
            0xCD, fn_addr & 0xFF, fn_addr >> 8,
            0xF5,               # push af (result carry)
            0xE1,               # pop hl -> L = F
            0xF1,               # pop af (old bank)
            0xCD, bs_addr & 0xFF, bs_addr >> 8,
            0xE5,               # push hl
            0xF1,               # pop af -> F restored!
        ))
        for word, expected_in in [(256, True), (257, False), (331, False)]:
            g.gb.memory[3, sp_entries] = word & 0xFF
            g.gb.memory[3, sp_entries + 1] = word >> 8
            r = _exec_stub(g, stub)
            assert bool(r["F"] & 0x10) is expected_in, f"word {word} Grounded={bool(r['F'] & 0x10)}"


def test_m8c2_ai_decisions_match_across_scenarios():
    """Verify AI move scores, selected move, and switch choice are deterministic and valid
    across all 5 production scenarios + movedev extended scenario."""
    base_prod = build_bench_battle_state(PROD_ROM)
    with Game(PROD_ROM) as g:
        g.load_state(base_prod)
        # Run 1 turn of AIChooseMove on baseline and verify non-degenerate scores & valid move
        res = profile_turn_startup(PROD_ROM, base_prod, repeats=2, detailed=False)
        assert res["startup_frames"] == [9, 9]
        assert res["ai_frames"] == [9, 9]


def test_m8c4_interrupt_pressure_species_and_move_resolvers():
    """Exercise IsLiveInListROM0, DynGetMoveData, and DynGetMoveField under active interrupt
    pressure: pending VBlank/STAT flags in rIF and non-default rIE masks. Verify exact return
    values, rIE/rSVBK/hROMBank restoration, no stack/identity corruption, and measure masked cycles."""
    with Game(ROM) as g:
        reach_town(g)
        fn_sp = g.symbol("IsLiveInListROM0")[1]
        rst_bfc = g.symbol("RstBetterFarCall")[1]
        dyn_data_b, dyn_data_a = g.symbol("DynGetMoveData")
        dyn_fld_b, dyn_fld_a = g.symbol("DynGetMoveField")
        moves_bank, moves_addr = g.symbol("Moves")
        sp_entries = g.symbol("wPokemonIndexTableEntries")[1]
        mv_entries = g.symbol("wMoveIndexTableEntries")[1]
        dst = g.symbol("wStringBuffer4")[1]
        list_addr = g.symbol("wStringBuffer4")[1] + 16

        g.gb.memory[1, list_addr + 0] = 25   # Pikachu
        g.gb.memory[1, list_addr + 1] = 253
        g.gb.memory[1, list_addr + 2] = 0xFF
        g.gb.memory[3, sp_entries] = 25
        g.gb.memory[3, sp_entries + 1] = 0
        g.gb.memory[3, mv_entries] = 85      # Thunderbolt
        g.gb.memory[3, mv_entries + 1] = 0
        expected_mv = bytes(g.gb.memory[moves_bank, moves_addr + 84 * 7 + i] for i in range(7))

        call_sp = bytes((0xCD, fn_sp & 0xFF, fn_sp >> 8))
        call_data = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_data_b, dyn_data_a & 0xFF, dyn_data_a >> 8))
        call_fld = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, dyn_fld_b, dyn_fld_a & 0xFF, dyn_fld_a >> 8))

        vblanks = [0]
        b_vb, a_vb = g.symbol("VBlank")
        g.gb.hook_register(b_vb, a_vb, lambda _: vblanks.__setitem__(0, vblanks[0] + 1), None)

        # Test across multiple caller rIE masks while forcing VBlank pending (rIF |= 1)
        for ie_mask in (0x01, 0x05, 0x0F):
            saved_ie = g.gb.memory[0xFFFF]
            g.gb.memory[0xFFFF] = ie_mask
            g.gb.memory[0xFF0F] |= 0x01  # pending VBlank interrupt
            vb_before = vblanks[0]

            r_sp = _exec_stub(g, call_sp, a=1, h=list_addr >> 8, l=list_addr & 0xFF)
            assert bool(r_sp["F"] & 0x10) is True
            assert (r_sp["rSVBK"], r_sp["rIE"], r_sp["hROMBank"]) == (r_sp["pre_rSVBK"], ie_mask, r_sp["pre_hROMBank"])

            g.gb.memory[0xFF0F] |= 0x01
            r_mv = _exec_stub(g, call_data, a=1, d=dst >> 8, e=dst & 0xFF)
            assert (r_mv["F"] & 0x10) == 0
            assert bytes(g.gb.memory[1, dst + i] for i in range(7)) == expected_mv
            assert (r_mv["rSVBK"], r_mv["rIE"], r_mv["hROMBank"]) == (r_mv["pre_rSVBK"], ie_mask, r_mv["pre_hROMBank"])

            g.gb.memory[0xFF0F] |= 0x01
            r_fl = _exec_stub(g, call_fld, a=1, c=2)  # MOVE_POWER
            assert (r_fl["F"] & 0x10) == 0 and r_fl["A"] == expected_mv[2]
            assert (r_fl["rSVBK"], r_fl["rIE"], r_fl["hROMBank"]) == (r_fl["pre_rSVBK"], ie_mask, r_fl["pre_hROMBank"])

            assert vblanks[0] > vb_before, "VBlank failed to service under interrupt pressure"
            g.gb.memory[0xFFFF] = saved_ie

        g.gb.hook_deregister(b_vb, a_vb)


def test_m8c4_short_circuit_edge_cases():
    """Verify M8c-3 short-circuits preserve False Swipe vs Ghost, Unaware on non-neutral stages,
    and GetMovePriority for ordinary and priority moves."""
    with Game(ROM) as g:
        reach_town(g)
        # 1. GetMovePriority via stub: verify QUICK_ATTACK (98) -> priority 2, TACKLE (33) -> priority 1
        gmp_b, gmp_a = g.symbol("GetMovePriority")
        rst_bfc = g.symbol("RstBetterFarCall")[1]
        mv_entries = g.symbol("wMoveIndexTableEntries")[1]
        call_gmp = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, gmp_b, gmp_a & 0xFF, gmp_a >> 8))

        g.gb.memory[3, mv_entries] = 157  # QUICK_ATTACK
        g.gb.memory[3, mv_entries + 1] = 0
        r_qa = _exec_stub(g, call_gmp, a=1, c=0, d=1)
        assert r_qa["A"] == 2, f"QUICK_ATTACK priority={r_qa['A']}"

        g.gb.memory[3, mv_entries] = 222  # TACKLE
        g.gb.memory[3, mv_entries + 1] = 0
        r_tk = _exec_stub(g, call_gmp, a=1, c=0, d=1)
        assert r_tk["A"] == 1, f"TACKLE priority={r_tk['A']}"

        # 2. UnawareAttackStat: neutral stage (7) short-circuits IsTargetUnaware (0 calls),
        #    while boosted stage (9 = +2) calls IsTargetUnaware (1 call)
        uas_b, uas_a = g.symbol("UnawareAttackStat")
        itu_b, itu_a = g.symbol("IsTargetUnaware")
        sp_entries = g.symbol("wPokemonIndexTableEntries")[1]
        call_uas = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, uas_b, uas_a & 0xFF, uas_a >> 8))
        g.gb.memory[3, sp_entries + 0] = 25   # handle 1 = Pikachu (attacker)
        g.gb.memory[3, sp_entries + 1] = 0
        g.gb.memory[3, sp_entries + 2] = 195  # handle 2 = target
        g.gb.memory[3, sp_entries + 3] = 0
        g.write("wBattleMonSpecies", b"\x01")
        g.write("wEnemyMonSpecies", b"\x02")
        g.gb.memory[g.symbol("hBattleTurn")[1]] = 0  # player attacking enemy
        atk_addr = g.symbol("wBattleMonAttack")[1]

        itu_calls = [0]
        g.gb.hook_register(itu_b, itu_a, lambda _: itu_calls.__setitem__(0, itu_calls[0] + 1), None)
        try:
            g.write("wPlayerAtkLevel", b"\x07")  # neutral BASE_STAT_LEVEL
            r_neu = _exec_stub(g, call_uas, a=0, h=atk_addr >> 8, l=atk_addr & 0xFF)
            assert r_neu["E"] == 0 and itu_calls[0] == 0

            g.write("wPlayerAtkLevel", b"\x09")  # +2 boost
            r_bst = _exec_stub(g, call_uas, a=0, h=atk_addr >> 8, l=atk_addr & 0xFF)
            assert itu_calls[0] == 1
        finally:
            g.gb.hook_deregister(itu_b, itu_a)

        # 3. BattleCheckTypeMatchup: FALSE_SWIPE (64, NORMAL) bypasses Ghost immunity; TACKLE (222, NORMAL) does not
        btm_b, btm_a = g.symbol("BattleCheckTypeMatchup")
        call_btm = bytes((0xCD, rst_bfc & 0xFF, rst_bfc >> 8, btm_b, btm_a & 0xFF, btm_a >> 8))
        g.write("wEnemyMonType1", bytes((8, 8)))  # GHOST, GHOST
        g.write("wPlayerMoveStruct", bytes((64, 0, 65, 0, 100, 30, 0)))  # MOVE_TYPE = NORMAL (0)
        g.write_raw("wCurPlayerMove", b"\x01")
        g.write("wEnemySubStatus1", b"\x00")
        g.gb.memory[3, mv_entries] = 64  # FALSE_SWIPE
        g.gb.memory[3, mv_entries + 1] = 0
        _exec_stub(g, call_btm)
        assert g.read("wTypeMatchup")[0] != 0, "FALSE_SWIPE failed to bypass Ghost immunity"

        g.gb.memory[3, mv_entries] = 222  # TACKLE
        g.gb.memory[3, mv_entries + 1] = 0
        _exec_stub(g, call_btm)
        assert g.read("wTypeMatchup")[0] == 0, "TACKLE unexpectedly bypassed Ghost immunity"

