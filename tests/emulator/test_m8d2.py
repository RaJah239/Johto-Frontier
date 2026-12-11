"""M8d-2 targeted verification for ROMX relocations and MoveList_EarlierSame helpers."""
import pytest

from harness import Game
from opening import reach_town


def _run_stub(game, code_bytes, *, a=0, b=0, c=0, d=0, e=0, h=0, l=0):
    """Execute a small machine-code stub in wStringBuffer3 on the next DelayFrame."""
    stub_addr = game.symbol("wStringBuffer3")[1]
    assert 0xD000 <= stub_addr < 0xDF00
    for i, byte in enumerate(code_bytes):
        game.gb.memory[1, stub_addr + i] = byte
    game.gb.memory[1, stub_addr + len(code_bytes)] = 0xC9  # ret

    res = {}
    hrom = game.symbol("hROMBank")[1]
    rf = game.gb.register_file
    delay_bank, delay_addr = game.symbol("DelayFrame")
    saved = {}

    def on_delay(_):
        if "done" in res:
            return
        if "started" in res:
            res["done"] = True
            res["cycles"] = game.gb._cycles() - res["start_cycles"]
            res["A"], res["F"] = rf.A, rf.F
            res["B"], res["C"] = rf.B, rf.C
            res["D"], res["E"] = rf.D, rf.E
            res["H"], res["L"] = rf.HL >> 8, rf.HL & 0xFF
            res["hROMBank"] = game.gb.memory[hrom]
            res["SP"] = rf.SP
            rf.A, rf.F = saved["A"], saved["F"]
            rf.B, rf.C = saved["B"], saved["C"]
            rf.D, rf.E = saved["D"], saved["E"]
            rf.HL = saved["HL"]
            return
        res["started"] = True
        saved["A"], saved["F"] = rf.A, rf.F
        saved["B"], saved["C"] = rf.B, rf.C
        saved["D"], saved["E"] = rf.D, rf.E
        saved["HL"] = rf.HL
        res["orig_bank"] = game.gb.memory[hrom]
        res["orig_sp"] = rf.SP
        rf.SP -= 2
        game.gb.memory[rf.SP] = delay_addr & 0xFF
        game.gb.memory[rf.SP + 1] = delay_addr >> 8
        rf.A, rf.B, rf.C, rf.D, rf.E = a, b, c, d, e
        rf.HL = (h << 8) | l
        rf.PC = stub_addr
        res["start_cycles"] = game.gb._cycles()

    game.gb.hook_register(delay_bank, delay_addr, on_delay, None)
    try:
        for _ in range(30):
            game.gb.tick(1, False)
            if "done" in res:
                break
    finally:
        game.gb.hook_deregister(delay_bank, delay_addr)
    assert "done" in res
    return res


def _newfarcall_bytes(game, symbol_name):
    bank, addr = game.symbol(symbol_name)
    _, rst_bfc = game.symbol("BetterFarCall")
    return bytes([0xC7 + rst_bfc, bank, addr & 0xFF, addr >> 8])


@pytest.fixture(scope="module")
def town_game():
    with Game() as g:
        reach_town(g)
        yield g


def test_get_tmhm_name_relocated(town_game):
    g = town_game
    tmhm_bank, _ = g.symbol("GetTMHMName")
    assert tmhm_bank != 0, "GetTMHMName must reside in ROMX"

    _, get_item = g.symbol("GetItemName")
    _, wNamedObjectIndex = g.symbol("wNamedObjectIndex")
    _, wStringBuffer1 = g.symbol("wStringBuffer1")
    call_item = bytes([0xCD, get_item & 0xFF, get_item >> 8])

    cases = [
        (0xCD, "938cf6f750"),  # TM01@
        (0xF2, "938cf9fe50"),  # TM38@
        (0xF3, "938cf9ff50"),  # TM39@
        (0xFE, "938cfbf650"),  # TM50@
        (0xFF, "878cf6f750"),  # HM01@ edge (NUM_HMS == 0)
    ]
    for item_id, expected_hex in cases:
        g.gb.memory[wNamedObjectIndex] = item_id
        r = _run_stub(g, call_item, b=0x12, c=0x34, h=0x56, l=0x78)
        got = bytes(g.gb.memory[wStringBuffer1 + i] for i in range(5)).hex()
        assert got == expected_hex
        assert g.gb.memory[wNamedObjectIndex] == item_id
        assert (r["B"], r["C"], r["H"], r["L"]) == (0x12, 0x34, 0x56, 0x78)
        assert r["hROMBank"] == r["orig_bank"]
        assert r["SP"] == r["orig_sp"]


def test_compute_path_to_walk_to_player_relocated(town_game):
    g = town_game
    comp_bank, _ = g.symbol("ComputePathToWalkToPlayer")
    assert comp_bank != 0, "ComputePathToWalkToPlayer must reside in ROMX"

    _, wMovementBufferCount = g.symbol("wMovementBufferCount")
    _, wMovementBuffer = g.symbol("wMovementBuffer")
    call_comp = _newfarcall_bytes(g, "ComputePathToWalkToPlayer")

    cases = [
        (1, 5, 5, 8, 7, [0x0C, 0x0C, 0x0F, 0x0F, 0x0F]),
        (0, 10, 9, 7, 5, [0x0A, 0x0A, 0x0A, 0x09, 0x09, 0x09, 0x09]),
        (2, 4, 2, 5, 6, [0x13, 0x10, 0x10, 0x10, 0x10]),
        (1, 5, 5, 5, 5, []),
    ]
    for speed, bx, cy, dx, ey, expected in cases:
        g.gb.memory[wMovementBufferCount] = 0
        for i in range(16):
            g.gb.memory[wMovementBuffer + i] = 0
        r = _run_stub(g, call_comp, a=speed, b=bx, c=cy, d=dx, e=ey)
        cnt = g.gb.memory[wMovementBufferCount]
        buf = [g.gb.memory[wMovementBuffer + i] for i in range(cnt)]
        assert buf == expected
        assert r["hROMBank"] == r["orig_bank"]
        assert r["SP"] == r["orig_sp"]

    # Also exercise the actual ROMX bank 2 caller (TrainerWalkToPlayer.GetPathToPlayer & TrainerWalkToPlayer)
    _, wObjectStructs = g.symbol("wObjectStructs")
    _, wMapObjects = g.symbol("wMapObjects")
    _, hLastTalked = g.symbol("hLastTalked")
    _, wSeenTrainerDistance = g.symbol("wSeenTrainerDistance")
    saved_obj0 = bytes(g.gb.memory[wObjectStructs + i] for i in range(40))
    saved_obj1 = bytes(g.gb.memory[wObjectStructs + 40 + i] for i in range(40))
    saved_map1_id = g.gb.memory[wMapObjects + 16]
    saved_last_talked = g.gb.memory[hLastTalked]
    saved_seen_dist = g.gb.memory[wSeenTrainerDistance]
    try:
        g.gb.memory[wMapObjects + 16] = 1
        call_gp = _newfarcall_bytes(g, "TrainerWalkToPlayer.GetPathToPlayer")
        caller_cases = [
            # (speed, npc_x, npc_y, plr_x, plr_y, expected_steps)
            (1, 5, 5, 8, 7, [0x0C, 0x0C, 0x0F, 0x0F, 0x0F]),
            (0, 10, 9, 7, 5, [0x0A, 0x0A, 0x0A, 0x09, 0x09, 0x09, 0x09]),
            (2, 4, 2, 5, 6, [0x13, 0x10, 0x10, 0x10, 0x10]),
            (1, 5, 5, 5, 5, []),
        ]
        for speed, nx, ny, px, py, expected in caller_cases:
            g.gb.memory[wObjectStructs + 0x10] = px
            g.gb.memory[wObjectStructs + 0x11] = py
            g.gb.memory[wObjectStructs + 40 + 0x10] = nx
            g.gb.memory[wObjectStructs + 40 + 0x11] = ny
            g.gb.memory[wMovementBufferCount] = 0
            r = _run_stub(g, call_gp, b=1, c=0, d=speed)
            cnt = g.gb.memory[wMovementBufferCount]
            buf = [g.gb.memory[wMovementBuffer + i] for i in range(cnt)]
            assert buf == expected
            assert r["hROMBank"] == r["orig_bank"]
            assert r["SP"] == r["orig_sp"]

        # Exercise full TrainerWalkToPlayer entry point (InitMovementBuffer + sleep + GetPathToPlayer + dec + end)
        call_twp = _newfarcall_bytes(g, "TrainerWalkToPlayer")
        g.gb.memory[hLastTalked] = 1
        g.gb.memory[wSeenTrainerDistance] = 4
        g.gb.memory[wObjectStructs + 0x10] = 8
        g.gb.memory[wObjectStructs + 0x11] = 5
        g.gb.memory[wObjectStructs + 40 + 0x10] = 5
        g.gb.memory[wObjectStructs + 40 + 0x11] = 5
        r = _run_stub(g, call_twp)
        cnt = g.gb.memory[wMovementBufferCount]
        buf = [g.gb.memory[wMovementBuffer + i] for i in range(cnt)]
        # movement_step_sleep ($45? or $3f), 2x step RIGHT ($0f), movement_step_end ($47)
        assert cnt == 4 and buf[1:3] == [0x0F, 0x0F] and buf[-1] == 0x47
        assert r["hROMBank"] == r["orig_bank"]
        assert r["SP"] == r["orig_sp"]
    finally:
        g.gb.memory[hLastTalked] = saved_last_talked
        g.gb.memory[wSeenTrainerDistance] = saved_seen_dist
        g.gb.memory[wMapObjects + 16] = saved_map1_id
        for i, v in enumerate(saved_obj0):
            g.gb.memory[wObjectStructs + i] = v
        for i, v in enumerate(saved_obj1):
            g.gb.memory[wObjectStructs + 40 + i] = v


def test_player_facing_tmhm_menu_display(town_game):
    """Open the live Start -> Pack menu with TM01 and TM50 and verify rendered screen text."""
    g = town_game
    _, wNumItems = g.symbol("wNumItems")
    _, wItems = g.symbol("wItems")
    _, wTilemap = g.symbol("wTilemap")
    tmhm_bank, tmhm_addr = g.symbol("GetTMHMName")
    _, hROMBank = g.symbol("hROMBank")

    saved_num = g.gb.memory[wNumItems]
    saved_items = bytes(g.gb.memory[wItems + i] for i in range(6))
    hits = [0]

    def on_tmhm(_):
        hits[0] += 1

    g.gb.hook_register(tmhm_bank, tmhm_addr, on_tmhm, None)
    try:
        # Place TM01 ($cd) and TM50 ($fe) at the front of the Items pocket
        g.gb.memory[wNumItems] = 2
        for i, v in enumerate([0xCD, 1, 0xFE, 1, 0xFF]):
            g.gb.memory[wItems + i] = v

        # Open Start menu -> PACK (first item when player has no Dex/Party; wait for fade-in)
        g.press("start", 4, 30)
        g.press("a", 4, 90)
        if hits[0] < 2:
            # If Start menu had POKEMON/POKEDEX above PACK, back out and step down
            for _ in range(4):
                g.press("b", 4, 30)
                g.press("down", 4, 15)
                g.press("a", 4, 90)
                if hits[0] >= 2:
                    break
        assert hits[0] >= 2, f"GetTMHMName was not called in live Pack menu (hits={hits[0]})"

        # Verify "TM01" (93 8c f6 f7) and "TM50" (93 8c fb f6) rendered in wTilemap
        tilemap = bytes(g.gb.memory[wTilemap + i] for i in range(20 * 18))
        assert bytes.fromhex("938cf6f7") in tilemap, "TM01 not rendered on screen"
        assert bytes.fromhex("938cfbf6") in tilemap, "TM50 not rendered on screen"
        assert g.gb.memory[hROMBank] != tmhm_bank
    finally:
        g.gb.hook_deregister(tmhm_bank, tmhm_addr)
        for _ in range(4):
            g.press("b", 4, 25)
        g.gb.memory[wNumItems] = saved_num
        for i, v in enumerate(saved_items):
            g.gb.memory[wItems + i] = v


def test_earlier_same_16bit_word_and_terminator_equivalence(town_game):
    g = town_game
    _, wCurPartyLevel = g.symbol("wCurPartyLevel")
    _, wStringBuffer4 = g.symbol("wStringBuffer4")
    # Use WRAM1 scratch at wStringBuffer4 (always mapped alongside ROMX) as a tiny test list
    call_evo = _newfarcall_bytes(g, "EvosAttacks_EarlierSame")
    call_egg = _newfarcall_bytes(g, "EggMoves_EarlierSame")

    # Learnset: (lvl 1, $0001), (lvl 50, $0101), (lvl 80, $00ff), (lvl 1, $0000 terminator)
    evo_bytes = bytes([
        1, 0x01, 0x00,
        50, 0x01, 0x01,
        80, 0xFF, 0x00,
        0x00,
    ])
    for i, v in enumerate(evo_bytes):
        g.gb.memory[1, wStringBuffer4 + i] = v
    g.gb.memory[wCurPartyLevel] = 50
    hl_hi, hl_lo = wStringBuffer4 >> 8, wStringBuffer4 & 0xFF

    # Match $0001 (offered at lvl 1) -> carry set
    r = _run_stub(g, call_evo, b=0x00, c=0x01, e=3, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) != 0 and r["hROMBank"] == r["orig_bank"] and r["SP"] == r["orig_sp"]

    # Low-byte alias $0101 only at entry 2 -> NOT matched in e=1 (only entry 1 checked)
    r = _run_stub(g, call_evo, b=0x01, c=0x01, e=1, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) == 0

    # $0101 matched in e=2 (entry 2 is lvl 50 == wCurPartyLevel) -> carry set
    r = _run_stub(g, call_evo, b=0x01, c=0x01, e=2, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) != 0

    # Level-gated entry $00ff (lvl 80 > 50) -> NOT matched even with e=3
    r = _run_stub(g, call_evo, b=0x00, c=0xFF, e=3, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) == 0

    # Egg list: $0001, $0101, $00ff, $ffff terminator
    egg_bytes = bytes([0x01, 0x00, 0x01, 0x01, 0xFF, 0x00, 0xFF, 0xFF])
    for i, v in enumerate(egg_bytes):
        g.gb.memory[1, wStringBuffer4 + i] = v

    # Low-byte alias $0101 not in first 1 entry, present in first 2
    r = _run_stub(g, call_egg, b=0x01, c=0x01, e=1, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) == 0
    r = _run_stub(g, call_egg, b=0x01, c=0x01, e=2, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) != 0

    # $ffff terminator must never match $ffff
    r = _run_stub(g, call_egg, b=0xFF, c=0xFF, e=5, h=hl_hi, l=hl_lo)
    assert (r["F"] & 0x10) == 0 and r["hROMBank"] == r["orig_bank"] and r["SP"] == r["orig_sp"]
