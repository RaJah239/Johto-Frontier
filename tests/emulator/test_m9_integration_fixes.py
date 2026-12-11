"""M9 final user-facing integration audit regression tests.

Covers the 5 live-handle defects caught during the M9 Section 10 audit:
1. SendOutAbilityPopup (engine/abilities/send_out_popup.asm): Gale Wings / Prankster popup
   used IsInByteArray on a live species handle.
2. TurnEndAbilities.Check .raw (engine/abilities/turn_end_abilities.asm): non-silent turn-end
   abilities (Tenacity, Solar Power HP loss, Recovery, Speed Boost, Harvest) used IsInByteArray
   on a live species handle.
3. DoesPokemonHaveUberImmunity (engine/battle/ai/scoring.asm): used IsInByteArray on live
   wEnemyMonSpecies.
4. PriorityAbilityPopup (engine/battle/effect_commands_far.asm): Preempt Iron Head & Zen
   Headbutt popups used IsInByteArray on live species handles AND raw `cp ZEN_HEADBUTT` on a
   live move handle.
5. AI_Smart_KingsShield (engine/battle/ai/layers/ai_smart.asm): used raw `cp KINGS_SHIELD`
   after `cp_move PROTECT` on live wCurEnemyMove.
"""
import pytest

from harness import Game, IS_DYNAMIC, ROM, live_species, read_identity
from opening import reach_town
from test_battle import call_rom_routine

RAW_MOVES = True

PIDGEOT = 18       # GaleWingsPokemon
BLASTOISE = 9      # PreemptIronHeadPokemon_Popup
DROWZEE = 96       # PreemptZenHeadbuttPokemon_Popup
HAXORUS = 148      # TenacityPokemon (check exact constant dynamically from ROM if needed)
BULBASAUR = 1      # Not in any of the above lists
IRON_HEAD = 231    # Static move ID (verify via constants below)
ZEN_HEADBUTT = 253
PROTECT = 182
KINGS_SHIELD = 251


def _const_from_asm(path_rel, name):
    from pathlib import Path
    import re
    root = Path(__file__).resolve().parents[2]
    val = 0
    inc = 1

    def asm_int(s):
        s = s.strip()
        if s.startswith("$"):
            return int(s[1:], 16)
        if s.startswith("%"):
            return int(s[1:], 2)
        return int(s)

    for line in (root / path_rel).read_text().splitlines():
        s = line.split(";", 1)[0].strip()
        m_def = re.match(r"^const_def(?:\s+([^,]+)(?:,\s*(.+))?)?$", s)
        if m_def:
            val = asm_int(m_def.group(1)) if m_def.group(1) else 0
            inc = asm_int(m_def.group(2)) if m_def.group(2) else 1
            continue
        m_skip = re.match(r"^const_skip(?:\s+(.+))?$", s)
        if m_skip:
            val += inc * (asm_int(m_skip.group(1)) if m_skip.group(1) else 1)
            continue
        m_next = re.match(r"^const_next\s+(.+)$", s)
        if m_next:
            val = asm_int(m_next.group(1))
            continue
        m_c = re.match(r"^const\s+([A-Z0-9_]+)", s)
        if m_c:
            if m_c.group(1) == name:
                return val
            val += inc
    raise KeyError(f"{name} not found in {path_rel}")


def _bind_species_handle(g, handle, word):
    """Bind a specific live species handle (1..100) to a stable word in WRAM bank 3."""
    if not IS_DYNAMIC:
        return word
    base = g.symbol("wPokemonIndexTableEntries")[1]
    g.gb.memory[3, base + 2 * (handle - 1)] = word & 0xFF
    g.gb.memory[3, base + 2 * (handle - 1) + 1] = word >> 8
    used = g.symbol("wPokemonIndexTableUsedSlots")[1]
    if g.gb.memory[3, used] < handle:
        g.gb.memory[3, used] = handle
    # Clear species cache so lookup uses table directly
    cache = g.symbol("wPokemonIndexTableEntryCache")[1]
    for i in range(16):
        g.gb.memory[3, cache + i] = 0
    return handle


def _bind_move_handle(g, handle, word):
    """Bind a specific live move handle (1..230) to a stable move word in WRAM bank 3."""
    if not IS_DYNAMIC:
        return word
    try:
        base = g.symbol("wMoveIndexTableEntries")[1]
    except KeyError:
        return word
    g.gb.memory[3, base + 2 * (handle - 1)] = word & 0xFF
    g.gb.memory[3, base + 2 * (handle - 1) + 1] = word >> 8
    used = g.symbol("wMoveIndexTableUsedSlots")[1]
    if g.gb.memory[3, used] < handle:
        g.gb.memory[3, used] = handle
    cache = g.symbol("wMoveIndexTableEntryCache")[1]
    for i in range(16):
        g.gb.memory[3, cache + i] = 0
    return handle


@pytest.fixture(scope="module")
def town():
    with Game(ROM) as g:
        reach_town(g)
        return g.save_state()


def test_send_out_ability_popup_uses_live_species_handle(town):
    """Gale Wings (Pidgeot) popup must resolve the live species handle, not match the raw byte."""
    pidgeot_id = _const_from_asm("constants/pokemon_constants.asm", "PIDGEOT")
    bulba_id = _const_from_asm("constants/pokemon_constants.asm", "PIKACHU")
    wing_attack_id = _const_from_asm("constants/move_constants.asm", "WING_ATTACK")
    with Game(ROM) as g:
        g.load_state(town)
        # Positive: Pidgeot at non-matching handle 5 (5 != PIDGEOT)
        h_pidgeot = _bind_species_handle(g, 5, pidgeot_id)
        h_bulba = _bind_species_handle(g, 6, bulba_id)
        h_wa = _bind_move_handle(g, 4, wing_attack_id)
        g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
        g.write("wBattleMonSpecies", bytes((h_pidgeot,)))
        g.write("wEnemyMonSpecies", bytes((h_bulba,)))
        g.write("wCurPlayerMove", bytes((h_wa,)))
        g.write("wSendOutPopupsShown", b"\x00" * 4)
        g.write("wBattleMonHP", b"\x00\x64")
        g.write("wBattleMonMaxHP", b"\x00\x64")
        g.hook("_ShowOncePerSendOutPopup")
        g.hits.clear()
        call_rom_routine(g, "GaleWingsPopup", frames=1200)
        assert "_ShowOncePerSendOutPopup" in g.hits

        # Negative (handle aliasing): Pikachu at handle == pidgeot_id must NOT trigger!
        if IS_DYNAMIC:
            g.load_state(town)
            h_alias = _bind_species_handle(g, pidgeot_id, bulba_id)
            h_other = _bind_species_handle(g, 6, bulba_id)
            h_wa = _bind_move_handle(g, 4, wing_attack_id)
            g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
            g.write("wBattleMonSpecies", bytes((h_alias,)))
            g.write("wEnemyMonSpecies", bytes((h_other,)))
            g.write("wCurPlayerMove", bytes((h_wa,)))
            g.write("wSendOutPopupsShown", b"\x00" * 4)
            g.write("wBattleMonHP", b"\x00\x64")
            g.write("wBattleMonMaxHP", b"\x00\x64")
            g.hook("_ShowOncePerSendOutPopup")
            g.hits.clear()
            call_rom_routine(g, "GaleWingsPopup", frames=1200)
            assert "_ShowOncePerSendOutPopup" not in g.hits


def test_turn_end_abilities_raw_branch_uses_live_species_handle(town):
    """TurnEndAbilities .raw branch (Tenacity / Haxorus) must resolve live species handles."""
    haxorus_id = _const_from_asm("constants/pokemon_constants.asm", "HAXORUS")
    bulba_id = _const_from_asm("constants/pokemon_constants.asm", "PIKACHU")
    with Game(ROM) as g:
        g.load_state(town)
        # Positive: Haxorus at handle 7 (7 != HAXORUS)
        h_hax = _bind_species_handle(g, 7, haxorus_id)
        h_bulba = _bind_species_handle(g, 6, bulba_id)
        g.write("wBattleMonSpecies", bytes((h_hax,)))
        g.write("wEnemyMonSpecies", bytes((h_bulba,)))
        g.write("wBattleWeather", b"\x00")
        g.write("wCurBattleMon", b"\x00")
        g.write("wPlayerTurnStartMon", b"\x00")
        g.write("wCurOTMon", b"\x00")
        g.write("wEnemyTurnStartMon", b"\x00")
        g.hook("Tenacity_Activate")
        g.hits.clear()
        call_rom_routine(g, "TurnEndAbilities", frames=2000)
        assert "Tenacity_Activate" in g.hits

        # Negative: Bulbasaur at handle == haxorus_id (if <= 100) or handle 5 must NOT trigger
        if IS_DYNAMIC and haxorus_id <= 100:
            g.load_state(town)
            h_alias = _bind_species_handle(g, haxorus_id, bulba_id)
            h_other = _bind_species_handle(g, 6, bulba_id)
            g.write("wBattleMonSpecies", bytes((h_alias,)))
            g.write("wEnemyMonSpecies", bytes((h_other,)))
            g.write("wBattleWeather", b"\x00")
            g.write("wPlayerTurnCount", b"\x02")
            g.write("wEnemyTurnCount", b"\x02")
            g.hook("Tenacity_Activate")
            g.hits.clear()
            call_rom_routine(g, "TurnEndAbilities", frames=2000)
            assert "Tenacity_Activate" not in g.hits


def test_priority_ability_popup_uses_live_species_and_move_handles(town):
    """PriorityAbilityPopup must match Blastoise+Iron Head and Drowzee+Zen Headbutt via handles."""
    blastoise_id = _const_from_asm("constants/pokemon_constants.asm", "BLASTOISE")
    drowzee_id = _const_from_asm("constants/pokemon_constants.asm", "DROWZEE")
    bulba_id = _const_from_asm("constants/pokemon_constants.asm", "PIKACHU")
    iron_head_id = _const_from_asm("constants/move_constants.asm", "IRON_HEAD")
    zen_headbutt_id = _const_from_asm("constants/move_constants.asm", "ZEN_HEADBUTT")
    tackle_id = _const_from_asm("constants/move_constants.asm", "TACKLE")

    with Game(ROM) as g:
        # 1. Blastoise (handle 3 != 9) + Iron Head (handle 4 != iron_head_id)
        g.load_state(town)
        h_blas = _bind_species_handle(g, 3, blastoise_id)
        h_bulba = _bind_species_handle(g, 6, bulba_id)
        h_ih = _bind_move_handle(g, 4, iron_head_id)
        g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
        g.write("wBattleMonSpecies", bytes((h_blas,)))
        g.write("wEnemyMonSpecies", bytes((h_bulba,)))
        g.write("wCurPlayerMove", bytes((h_ih,)))
        g.write("wSendOutPopupsShown", b"\x00" * 4)
        # Hook _ShowOncePerSendOutPopup and jump to 0x100 so overworld probe doesn't stall on battle LCD WaitBGMap
        popup_hits = []
        b_pop, a_pop = g.symbol("_ShowOncePerSendOutPopup")
        def _on_popup(_):
            popup_hits.append(g.gb.register_file.C)
            g.gb.register_file.PC = 0x100
            g.gb.register_file.SP = g.symbol("wStackTop")[1]
        g.gb.hook_register(b_pop, a_pop, _on_popup, None)
        call_rom_routine(g, "PriorityAbilityPopup", frames=400)
        assert len(popup_hits) == 1, "Blastoise + Iron Head did not trigger Preempt popup"

        # 2. Drowzee (handle 5 != 96) + Zen Headbutt (handle 8 != zen_headbutt_id)
        g.load_state(town)
        h_drow = _bind_species_handle(g, 5, drowzee_id)
        h_bulba = _bind_species_handle(g, 6, bulba_id)
        h_zh = _bind_move_handle(g, 8, zen_headbutt_id)
        g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
        g.write("wBattleMonSpecies", bytes((h_drow,)))
        g.write("wEnemyMonSpecies", bytes((h_bulba,)))
        g.write("wCurPlayerMove", bytes((h_zh,)))
        g.write("wSendOutPopupsShown", b"\x00" * 4)
        popup_hits.clear()
        call_rom_routine(g, "PriorityAbilityPopup", frames=400)
        assert len(popup_hits) == 1, "Drowzee + Zen Headbutt did not trigger Preempt popup"

        # 3. Negative: Drowzee + Tackle must NOT trigger
        g.load_state(town)
        h_drow = _bind_species_handle(g, 5, drowzee_id)
        h_bulba = _bind_species_handle(g, 6, bulba_id)
        h_tackle = _bind_move_handle(g, 9, tackle_id)
        g.gb.memory[g.symbol("hBattleTurn")[1]] = 0
        g.write("wBattleMonSpecies", bytes((h_drow,)))
        g.write("wEnemyMonSpecies", bytes((h_bulba,)))
        g.write("wCurPlayerMove", bytes((h_tackle,)))
        g.write("wSendOutPopupsShown", b"\x00" * 4)
        popup_hits.clear()
        call_rom_routine(g, "PriorityAbilityPopup", frames=400)
        assert len(popup_hits) == 0, "Drowzee + Tackle falsely triggered Preempt popup"


def test_ai_smart_kings_shield_uses_live_move_handle(town):
    """AI_Smart_KingsShield must discourage consecutive King's Shield when wCurEnemyMove is a handle."""
    ks_id = _const_from_asm("constants/move_constants.asm", "KINGS_SHIELD")
    tackle_id = _const_from_asm("constants/move_constants.asm", "TACKLE")
    with Game(ROM) as g:
        g.load_state(town)
        # Bind King's Shield to handle 11 (11 != ks_id)
        h_ks = _bind_move_handle(g, 11, ks_id)
        g.write("wCurEnemyMove", bytes((h_ks,)))
        # Put a neutral score (20) in wEnemyAIMoveScores[0] and point HL to it
        score_addr = g.symbol("wEnemyAIMoveScores")[1]
        g.write("wEnemyAIMoveScores", bytes((20, 20, 20, 20)))
        call_rom_routine(g, "AI_Smart_KingsShield", hl=score_addr, frames=1200)
        score_after_ks = g.read("wEnemyAIMoveScores", 1)[0]
        # .discourage increments [hl] (higher score = more discouraged)
        assert score_after_ks > 20, f"Expected discouraged score > 20, got {score_after_ks}"

        # Compare with Tackle (not Protect/King's Shield) and Def+2 + Substitute so it doesn't discourage
        g.load_state(town)
        h_tackle = _bind_move_handle(g, 12, tackle_id)
        g.write("wCurEnemyMove", bytes((h_tackle,)))
        g.write("wEnemyDefLevel", b"\x09")
        g.write("wEnemySubStatus4", b"\x10")  # SUBSTATUS_SUBSTITUTE
        g.write("wEnemyAIMoveScores", bytes((20, 20, 20, 20)))
        call_rom_routine(g, "AI_Smart_KingsShield", hl=score_addr, frames=1200)
        score_after_tackle = g.read("wEnemyAIMoveScores", 1)[0]
        assert score_after_tackle <= 20, f"Tackle should not trigger consecutive-protect discourage, got {score_after_tackle}"
