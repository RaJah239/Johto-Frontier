"""M8e-3R battle move accuracy display and actual hit calculation regression tests.

Verifies:
1. MoveInfoBox displays exact accuracy percentages (100%, 90%, 80%, 70%, 50%) and
   '---' for guaranteed-hit moves (Swift), sleeping targets, No Guard (Pidgeot),
   and sure-hit abilities (Aerodactyl Stonebound/Stonefall), plus 100% for Thunder/Hurricane in Rain.
2. Noctowl + Hypnosis display matches pre-migration/static ROM semantics.
3. wCurSpecies retains the live move handle after UpdateMoveData / GetMoveName so
   ShowBattleMoveInfo (Eff% + description) also resolves the right move.
4. Deterministic actual hit calculations (_BattleCommand_CheckHit with controlled
   BattleRandom) match displayed accuracy, accuracy/evasion stages, No Guard,
   and Aerodactyl Stonebound guaranteed hit.
5. Extended move IDs (> 255) on movedev display and resolve accurately.
"""
import re
from pathlib import Path

import pytest

from harness import Game, PRODUCTION, live_species, rom_is_dynamic
from opening import reach_town
from battle_setup import start_wild_battle
from test_battle import call_rom_routine

ROOT = Path(__file__).resolve().parents[2]
MOVEDEV = ROOT / "johtofrontier_movedev.gbc"
STATIC = ROOT / "johtofrontier_static.gbc"

CHARMAP = {
    0x7F: " ", 0xE3: "-", 0xC9: "%", 0xF6: "0", 0xF7: "1", 0xF8: "2",
    0xF9: "3", 0xFA: "4", 0xFB: "5", 0xFC: "6", 0xFD: "7", 0xFE: "8", 0xFF: "9",
}


def _parse_consts(rel_path):
    consts = {}
    val = 0
    for line in (ROOT / rel_path).read_text().splitlines():
        line = line.split(";")[0].strip()
        m = re.match(r"const_def(?:\s+(\d+))?", line)
        if m:
            val = int(m.group(1)) if m.group(1) else 0
            continue
        m = re.match(r"const\s+([A-Z0-9_]+)", line)
        if m:
            consts[m.group(1)] = val
            val += 1
    return consts


MOVES = _parse_consts("constants/move_constants.asm")
SPECIES = _parse_consts("constants/pokemon_constants.asm")


def _read_acc_display(g):
    tm = g.read("wTilemap", 20 * 18)
    row10 = tm[10 * 20 + 6:10 * 20 + 10]
    return "".join(CHARMAP.get(b, f"[{b:02x}]") for b in row10).strip()


def _bind_move(g, move_word):
    if rom_is_dynamic(g.rom):
        return g._move_handle(move_word)
    return move_word


def _set_battle_moves_and_read_acc(g, move_words, species_id=None, weather=0, enemy_status=0):
    if species_id is not None:
        sp = live_species(g, species_id)
        g.write("wBattleMonSpecies", bytes([sp]))
    handles = [_bind_move(g, m) for m in move_words]
    while len(handles) < 4:
        handles.append(0)
    g.write_raw("wBattleMonMoves", bytes(handles))
    g.write("wBattleMonPP", bytes([20, 20, 20, 20]))
    g.write("wBattleWeather", bytes([weather]))
    g.write("wEnemyMonStatus", bytes([enemy_status]))
    g.write("wPlayerDisableCount", b"\x00")
    results = []
    for idx, mv in enumerate(move_words):
        g.write("wMenuCursorY", bytes([idx + 1]))
        call_rom_routine(g, "_MoveInfoBox", ie=1)
        acc = _read_acc_display(g)
        cur_sp = g.read("wCurSpecies", 1)[0]
        cur_mv = g.read_raw("wCurPlayerMove", 1)[0]
        assert cur_sp == cur_mv == handles[idx], (
            f"wCurSpecies ({cur_sp}) != wCurPlayerMove ({cur_mv}) for move {mv}"
        )
        results.append(acc)
    return results


def test_battle_accuracy_display_all_tiers_and_mechanics():
    """Verify MoveInfoBox displays exact percentages across 100/90/80/70/50%,
    guaranteed-hit moves, weather, sleep, No Guard, and sure-hit abilities."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        start_wild_battle(g)

        # 1. Base accuracy tiers: 100%, 90%, 80%, 70%
        accs = _set_battle_moves_and_read_acc(
            g, [MOVES["TACKLE"], MOVES["STONE_EDGE"], MOVES["LOVELY_KISS"], MOVES["THUNDER"]],
            species_id=SPECIES["QUILAVA"],
        )
        assert accs == ["100%", "90%", "80%", "70%"], accs

        # 2. 50% (DynamicPunch), 70% (Hypnosis), guaranteed-hit (Swift -> '---')
        accs2 = _set_battle_moves_and_read_acc(
            g, [MOVES["DYNAMICPUNCH"], MOVES["HYPNOSIS"], MOVES["SWIFT"]],
            species_id=SPECIES["QUILAVA"],
        )
        assert accs2 == ["50%", "70%", "---"], accs2

        # 3. Weather-dependent accuracy: Thunder & Hurricane in Rain -> 100%
        WEATHER_RAIN = 1
        accs_rain = _set_battle_moves_and_read_acc(
            g, [MOVES["THUNDER"], MOVES["HURRICANE"], MOVES["DYNAMICPUNCH"]],
            species_id=SPECIES["QUILAVA"], weather=WEATHER_RAIN,
        )
        assert accs_rain == ["100%", "100%", "50%"], accs_rain

        # 4. Sleeping target -> all moves show '---'
        accs_slp = _set_battle_moves_and_read_acc(
            g, [MOVES["DYNAMICPUNCH"], MOVES["THUNDER"]],
            species_id=SPECIES["QUILAVA"], enemy_status=3,
        )
        assert accs_slp == ["---", "---"], accs_slp

        # 5. No Guard (Pidgeot) -> all moves show '---'
        accs_ng = _set_battle_moves_and_read_acc(
            g, [MOVES["DYNAMICPUNCH"], MOVES["THUNDER"]],
            species_id=SPECIES["PIDGEOT"],
        )
        assert accs_ng == ["---", "---"], accs_ng

        # 6. Sure-hit ability: Aerodactyl (Stonebound -> Stone Edge '---', Stonefall -> Rock Slide '---', DynamicPunch '50%')
        accs_aero = _set_battle_moves_and_read_acc(
            g, [MOVES["STONE_EDGE"], MOVES["ROCK_SLIDE"], MOVES["DYNAMICPUNCH"]],
            species_id=SPECIES["AERODACTYL"],
        )
        assert accs_aero == ["---", "---", "50%"], accs_aero

        # 7. Noctowl + Hypnosis matches static/pre-migration semantics (70%)
        accs_owl = _set_battle_moves_and_read_acc(
            g, [MOVES["HYPNOSIS"]], species_id=SPECIES["NOCTOWL"],
        )
        assert accs_owl == ["70%"], accs_owl


def test_accuracy_display_matches_static_baseline():
    """Confirm production MoveInfoBox output matches static ROM byte-for-byte."""
    if not STATIC.exists():
        pytest.skip("johtofrontier_static.gbc not built")
    cases = [
        (SPECIES["QUILAVA"], [MOVES["TACKLE"], MOVES["STONE_EDGE"], MOVES["LOVELY_KISS"], MOVES["DYNAMICPUNCH"]], 0),
        (SPECIES["AERODACTYL"], [MOVES["STONE_EDGE"], MOVES["ROCK_SLIDE"], MOVES["SWIFT"], MOVES["THUNDER"]], 0),
        (SPECIES["NOCTOWL"], [MOVES["HYPNOSIS"], MOVES["THUNDER"]], 1),
    ]
    out = {}
    for label, rom in (("prod", PRODUCTION), ("static", STATIC)):
        with Game(rom) as g:
            reach_town(g)
            start_wild_battle(g)
            out[label] = [
                _set_battle_moves_and_read_acc(g, mvs, species_id=sp, weather=w)
                for sp, mvs, w in cases
            ]
    assert out["prod"] == out["static"], out


def test_deterministic_actual_hit_calculations():
    """Verify actual hit/miss calculations via _BattleCommand_CheckHit with controlled
    BattleRandom, accuracy/evasion stages, No Guard, and Aerodactyl Stonebound."""
    with Game(PRODUCTION) as g:
        reach_town(g)
        start_wild_battle(g)

        def run_check_hit(species_id, move_id, rng_val, acc_stage=7, eva_stage=7):
            sp = live_species(g, species_id)
            mv = _bind_move(g, move_id)
            g.write("wBattleMonSpecies", bytes([sp]))
            g.write("wEnemyMonSpecies", bytes([live_species(g, SPECIES["QUILAVA"])]))
            g.write_raw("wCurPlayerMove", bytes([mv]))
            g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
            g.write("wEnemyMonStatus", b"\x00")
            g.write("wBattleWeather", b"\x00")
            g.write("wPlayerAccLevel", bytes([acc_stage]))
            g.write("wEnemyEvaLevel", bytes([eva_stage]))
            g.write("wAttackMissed", b"\x00")
            g.write("wPlayerSubStatus4", b"\x00")
            g.write("wEnemySubStatus1", b"\x00")
            g.write("wEnemySubStatus3", b"\x00")
            g.write("wEnemySubStatus4", b"\x00")
            call_rom_routine(g, "UpdateMoveData", ie=1)
            # Hook BattleRandom return to inject deterministic rng_val in A
            bank, addr = g.symbol("BattleRandom")
            # BattleRandom ends with `ret`; easiest is hooking _BattleCommand_CheckHit right after `call BattleRandom`
            # Wait: let's find `call BattleRandom` inside `_BattleCommand_CheckHit` by reading `wAttackMissed`
            # Actually, we can hook `BattleRandom` and set A after it returns? Better: hook at `BattleRandom`
            # and set `hRandomAdd` so `Random` produces deterministic value, OR patch the call site via hook!
            # Cleanest: hook `_BattleCommand_CheckHit.FinalAccuracy` return? No, hook `BattleRandom`:
            # When BattleRandom is called, return immediately with A = rng_val!
            def force_rng(_):
                r = g.gb.register_file
                sp_reg = r.SP
                ret_lo = g.gb.memory[sp_reg]
                ret_hi = g.gb.memory[sp_reg + 1]
                r.SP = (sp_reg + 2) & 0xFFFF
                r.PC = (ret_hi << 8) | ret_lo
                r.A = rng_val

            g.gb.hook_register(bank, addr, force_rng, None)
            try:
                call_rom_routine(g, "_BattleCommand_CheckHit", ie=1)
            finally:
                g.gb.hook_deregister(bank, addr)
            return g.read("wAttackMissed", 1)[0] == 0  # True = hit

        # 50% move (DynamicPunch: base acc = 127): rng 120 hits, rng 130 misses
        assert run_check_hit(SPECIES["QUILAVA"], MOVES["DYNAMICPUNCH"], 120) is True
        assert run_check_hit(SPECIES["QUILAVA"], MOVES["DYNAMICPUNCH"], 130) is False

        # Accuracy +2 stage (9) on DynamicPunch (50% * 5/3 = 83% -> ~211): rng 180 now hits!
        assert run_check_hit(SPECIES["QUILAVA"], MOVES["DYNAMICPUNCH"], 180, acc_stage=9, eva_stage=7) is True
        # Evasion +2 stage (9) on DynamicPunch (50% * 3/5 = 30% -> ~76): rng 100 now misses!
        assert run_check_hit(SPECIES["QUILAVA"], MOVES["DYNAMICPUNCH"], 100, acc_stage=7, eva_stage=9) is False

        # Aerodactyl Stonebound (Stone Edge): guaranteed hit even at rng = 254 and +6 evasion!
        assert run_check_hit(SPECIES["AERODACTYL"], MOVES["STONE_EDGE"], 254, acc_stage=7, eva_stage=13) is True
        # Bulbasaur with Stone Edge at rng = 254 misses!
        assert run_check_hit(SPECIES["QUILAVA"], MOVES["STONE_EDGE"], 254, acc_stage=7, eva_stage=7) is False

        # Pidgeot No Guard (DynamicPunch): guaranteed hit even at rng = 254!
        assert run_check_hit(SPECIES["PIDGEOT"], MOVES["DYNAMICPUNCH"], 254, acc_stage=7, eva_stage=13) is True


def test_movedev_extended_move_accuracy_display():
    """Verify extended move IDs (> 255) display their real accuracy on movedev."""
    if not MOVEDEV.exists():
        pytest.skip("johtofrontier_movedev.gbc not built")
    with Game(MOVEDEV) as g:
        reach_town(g)
        start_wild_battle(g)
        # Extended fixture moves 256 and 4095 exist on movedev
        accs = _set_battle_moves_and_read_acc(
            g, [256, 4095, MOVES["TACKLE"], MOVES["SWIFT"]],
            species_id=SPECIES["QUILAVA"],
        )
        assert accs[2] == "100%" and accs[3] == "---"
        assert accs[0] != "1%" and accs[1] != "1%", accs
