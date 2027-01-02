"""Regressions for the battle engine and trainer AI review (one test or more per fix)."""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import ROOT, SPECIES, Game
from test_battle import (ai_layer_score, call_rom_routine, clear_player_guards, const_value, give_ot_backup,
                         move_id, physical_player, safe_to_boost, set_hp, town_state)  # noqa: F401

ITEMS, EFFECTS, TYPES = ("constants/item_constants.asm", "constants/move_effect_constants.asm",
                         "constants/type_constants.asm")
PHYSICAL, SPECIAL, STATUS = 0x40, 0x80, 0xC0
RET, XOR_A = 0xC9, 0xAF
PLAIN = SPECIES["MAGIKARP"]


def item(name):
    return const_value(ITEMS, name)


def type_id(name):
    """A type's value (const_value doesn't follow const_next)."""
    value = 0
    for line in (ROOT / TYPES).read_text(encoding="utf-8").splitlines():
        words = line.split()
        if words[:1] == ["const_next"]:
            value = int(words[1])
        elif words[:1] == ["const"]:
            if words[1] == name:
                return value
            value += 1
    raise KeyError(name)


def stub(game, *names, code=(RET,)):
    """Replace routines (text, animations) so that a probe can call their callers."""
    for name in names:
        bank, address = game.symbol(name)
        game.gb.memory[bank, address:address + len(code)] = list(code)


def give_ability(game, label, species):
    """Make species the only one in an ability list (updating both the list and SpeciesAbilities)."""
    from battle_lab import _ability_id_map, _ability_table, _label_to_ability
    from harness import NUM_POKEMON

    ab_name = _label_to_ability(label)
    if ab_name is not None:
        id_by_name, name_by_id = _ability_id_map()
        ab_id = id_by_name[ab_name]
        mem = game.gb.memory
        bank, base = game.symbol("SpeciesAbilities")
        for idx in range(1, NUM_POKEMON + 1):
            off = base + idx * 4
            cur = [x for x in (mem[bank, off], mem[bank, off + 1]) if x]
            had = ab_id in cur
            want = idx == species
            if had == want:
                continue
            if had:
                cur = [x for x in cur if x != ab_id]
            if want:
                cur = ([cur[0], ab_id] if len(cur) >= 2 else cur + [ab_id])
            cur.sort()
            ab1 = cur[0] if len(cur) >= 1 else 0
            ab2 = cur[1] if len(cur) >= 2 else 0
            lo = hi = 0
            for x in cur:
                n_lo, n_hi = _ability_table.category_masks(name_by_id[x])
                lo |= n_lo
                hi |= n_hi
            mem[bank, off:off + 4] = [ab1, ab2, lo, hi]
        game.write_raw("wPlayerAbilityCache", b"\0" * 10)
    try:
        bank, address = game.symbol(label)
        game.gb.memory[bank, address:address + 4] = [species & 0xFF, species >> 8, 0xFF, 0xFF]
    except ValueError:
        pass


def word(game, name):
    return int.from_bytes(game.read(name, 2), "big")


def carry(game):
    return bool(game.gb.register_file.F & 0x10)


@pytest.fixture(scope="module")
def battle_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        return game.save_state()


@pytest.fixture
def battle(battle_state):
    """A wild battle at its first menu, with nothing up on either side."""
    with Game() as game:
        game.load_state(battle_state)
        for name, value in (("wBattleMonItem", 0), ("wEnemyMonItem", 0), ("wBattleMonStatus", 0),
                            ("wEnemyMonStatus", 0), ("wBattleWeather", 0), ("wTrickRoomCount", 0),
                            ("wCriticalHit", 0), ("wNeutralizingGas", 0), ("wEnemyTauntCount", 0),
                            ("wPlayerTauntCount", 0), ("hBattleTurn", 0)):
            game.write(name, bytes((value,)))
        clear_player_guards(game)
        game.write("wPlayerSubStatus1", bytes(5))
        game.write("wEnemySubStatus1", bytes(5))
        game.write("wPlayerScreens", b"\0\0")
        game.write("wPlayerStatLevels", b"\x07" * 7)
        game.write("wEnemyStatLevels", b"\x07" * 7)
        game.write("wBattleMonSpecies", [PLAIN])
        game.write("wEnemyMonSpecies", [PLAIN])
        yield game


@pytest.mark.parametrize("held, crit", [("NO_ITEM", 1), ("LIFE_ORB", 0), ("MUSCLE_BAND", 0)])
def test_confusion_self_hit_is_not_boosted(battle, held, crit):
    def damage(held, crit):
        battle.write("hBattleTurn", b"\x01")
        battle.write("wEnemyMonLevel", b"\x32")
        battle.write("wEnemyMonItem", bytes((item(held),)))
        battle.write("wCriticalHit", bytes((crit,)))
        call_rom_routine(battle, "HitSelfInConfusion")
        call_rom_routine(battle, "ConfusionDamageCalc")
        return word(battle, "wCurDamage")
    plain = damage("NO_ITEM", 0)
    assert plain > 10
    assert damage(held, crit) == plain


@pytest.mark.parametrize("kind, category, halved", [
    ("NORMAL", STATUS, True), ("POISON", STATUS, True), ("FIRE", STATUS, True),
    ("POISON", PHYSICAL, False), ("FIRE", SPECIAL, False)])
def test_sucker_punch_halved_against_any_status_move(battle, kind, category, halved):
    battle.write("wEnemyGoesFirst", b"\0")
    battle.write("wHalfDamage", b"\0")
    moves = battle.symbol("wEnemyMoveStruct")
    battle.gb.memory[moves[0], moves[1] + 3] = type_id(kind) | category  # MOVE_TYPE
    call_rom_routine(battle, "BattleCommand_SuckerPunch")
    assert bool(battle.read("wHalfDamage")[0]) == halved


@pytest.mark.parametrize("ability, status, damage", [
    (None, "BRN", 40), ("Core_GutsPokemon", "BRN", 20), ("Core_ResiliencePokemon", "BRN", 20),
    (None, "PSN", 20), (None, None, 10)])
def test_facade_burn_doubling(battle, ability, status, damage):
    if ability:
        give_ability(battle, ability, PLAIN)
    battle.write("wBattleMonStatus", bytes(({None: 0, "PSN": 8, "BRN": 16}[status],)))
    battle.write("wCurDamage", b"\0\x0a")
    call_rom_routine(battle, "BattleCommand_Facade")
    assert word(battle, "wCurDamage") == damage


def test_blessing_doubles_each_roll_once(battle):
    # Ice Fang and the like roll twice: 30% is 60% both times.
    give_ability(battle, "BlessingPokemon", PLAIN)
    bank, address = battle.symbol("wPlayerMoveStruct")
    chance = address + 6  # MOVE_CHANCE
    battle.gb.memory[bank, chance] = 77
    for roll, hit in ((153, True), (154, False), (153, True), (200, False)):
        stub(battle, "BattleRandom", code=(0x3E, roll, RET))  # ld a, roll
        call_rom_routine(battle, "BattleCommand_EffectChance")
        assert (battle.read("wEffectFailed") == b"\0") == hit, roll
        assert battle.gb.memory[bank, chance] == 77


@pytest.mark.parametrize("move, held, weather, kind, boosted", [
    ("PSYSHOCK", "ASSAULT_VEST", 0, "NORMAL", False), ("PSYCHIC_M", "ASSAULT_VEST", 0, "NORMAL", True),
    ("PSYSHOCK", "NO_ITEM", "WEATHER_SANDSTORM", "ROCK", False),
    ("PSYCHIC_M", "NO_ITEM", "WEATHER_SANDSTORM", "ROCK", True),
    ("PSYSHOCK", "NO_ITEM", "WEATHER_SNOW", "ICE", True), ("PSYCHIC_M", "NO_ITEM", "WEATHER_SNOW", "ICE", False)])
@pytest.mark.parametrize("turn", [0, 1])
def test_psyshock_defense_modifiers(battle, move, held, weather, kind, boosted, turn):
    user, target = ("Player", "Enemy") if turn == 0 else ("Enemy", "Player")
    mon = "wEnemyMon" if turn == 0 else "wBattleMon"
    battle.write("hBattleTurn", bytes((turn,)))
    battle.write(f"{mon}Defense", b"\0\x28")
    battle.write(f"{mon}SpclDef", b"\0\x28")
    battle.write(f"{mon}Item", bytes((item(held),)))
    battle.write(f"{mon}Type", bytes((type_id(kind),) * 2))
    if weather:
        battle.write("wBattleWeather", bytes((const_value("constants/battle_constants.asm", weather),)))
    call_rom_routine(battle, f"AIGet{user}Move", a=battle.move_id(move_id(move)))
    battle.write("hBattleTurn", bytes((turn,)))
    call_rom_routine(battle, f"{user}AttackDamage")
    assert battle.gb.register_file.C == (60 if boosted else 40)


@pytest.mark.parametrize("guard, hurt", [(True, False), (False, True)])
def test_magic_guard_stops_trap_damage(battle, guard, hurt):
    give_ability(battle, "MagicGuardPokemon", PLAIN if guard else SPECIES["ABRA"])
    stub(battle, "StdBattleTextbox", "PlayBattleAnim", "SubtractHPFromUser")
    subtracted = []
    battle.gb.hook_register(*battle.symbol("SubtractHPFromUser"), lambda _: subtracted.append(1), None)
    battle.write("wPlayerWrapCount", b"\x03")
    battle.write("wPlayerTrappingMove", [move_id("FIRE_SPIN")])
    battle.write("wPlayerSubStatus3", b"\x20")  # (underground: no animation)
    call_rom_routine(battle, "HandleWrap.do_it")
    assert battle.read("wPlayerWrapCount") == b"\x02"
    assert bool(subtracted) == hurt


@pytest.mark.parametrize("own, foe, texts", [(0x20, 0, 1), (0x01, 0x01, 1), (0, 0x01, 0), (0, 0, 0)])
def test_rapid_spin_says_when_hazards_go(battle, own, foe, texts):
    stub(battle, "StdBattleTextbox")
    shown = []
    battle.gb.hook_register(*battle.symbol("StdBattleTextbox"), lambda _: shown.append(1), None)
    battle.write("wPlayerScreens", bytes((own | 0x10, foe)))
    battle.write("wPlayerWrapCount", b"\0")
    call_rom_routine(battle, "BattleCommand_ClearHazards")
    assert len(shown) == texts
    # only the user's side is cleared; the foe's hazards stay (D6, docs/battle_audit.md)
    assert battle.read("wPlayerScreens", 2) == bytes((0x10, foe))


@pytest.mark.parametrize("count, kept", [(3, True), (255, False)])
def test_trick_only_ends_choice_locks(battle, count, kept):
    stub(battle, "StdBattleTextbox", "AnimateCurrentMove", "RecalculateBothItemStats")
    battle.write("wBattleMonItem", bytes((item("CHOICE_BAND"),)))
    battle.write("wEnemyMonItem", bytes((item("LEFTOVERS"),)))
    battle.write("wBattleMode", b"\x02")
    battle.write("wAttackMissed", b"\0")
    for side in ("Player", "Enemy"):
        battle.write(f"w{side}SubStatus5", b"\x10")
        battle.write(f"w{side}EncoreCount", bytes((count,)))
        battle.write(f"w{side}TauntCount", b"\x02")
    call_rom_routine(battle, "BattleCommand_Trick")
    assert battle.read("wEnemyMonItem")[0] == item("CHOICE_BAND")
    for side in ("Player", "Enemy"):
        assert bool(battle.read(f"w{side}SubStatus5")[0] & 0x10) == kept
        assert battle.read(f"w{side}TauntCount") == b"\x02"


@pytest.mark.parametrize("who, status, foe_speed, announced", [
    ("Enemy", 0, 7, True), ("Enemy", 0x40, 7, False), ("Enemy", 0, 9, False),
    ("Player", 0, 7, True), ("Player", 0x40, 7, False), ("Player", 0, 9, False)])
def test_quick_draw_only_shown_when_it_moves_first(battle, who, status, foe_speed, announced):
    foe = "Player" if who == "Enemy" else "Enemy"
    mon, other = ("wEnemyMon", "wBattleMon") if who == "Enemy" else ("wBattleMon", "wEnemyMon")
    give_ability(battle, "QuickDrawPokemon", PLAIN)
    battle.write(f"{other}Species", [SPECIES["ABRA"]])
    stub(battle, "BattleRandom", code=(XOR_A, RET))
    stub(battle, "ShowAbilityPopup", code=(0xA7, RET))  # and a: not suppressed
    stub(battle, "StdBattleTextbox")
    shown = []
    battle.gb.hook_register(*battle.symbol("ShowAbilityPopup"), lambda _: shown.append(1), None)
    battle.write(f"{mon}Status", bytes((status,)))
    battle.write(f"w{foe}SpdLevel", bytes((foe_speed,)))
    battle.write(f"{mon}Speed", b"\0\x0a")
    battle.write(f"{other}Speed", b"\0\xc8")
    battle.write("wBattlePlayerAction", b"\0")
    for name in ("wCurPlayerMove", "wCurEnemyMove"):
        battle.write(name, [move_id("TACKLE")])
    call_rom_routine(battle, "DetermineMoveOrder")
    assert bool(shown) == announced
    assert carry(battle) == ((who == "Player") == announced)  # carry: the player is first


@pytest.mark.parametrize("substitute", [False, True])
def test_focus_sash_works_once_and_not_behind_a_substitute(battle, substitute):
    stub(battle, "StdBattleTextbox", "ItemRecoveryAnim", "DoEnemyDamage")
    battle.write("wEnemyMonItem", bytes((item("FOCUS_SASH"),)))
    battle.write("wEnemySubStatus4", b"\x10" if substitute else b"\0")
    set_hp(battle, "wEnemyMon", 40, 40)
    battle.write("wCurDamage", b"\0\xc8")
    call_rom_routine(battle, "BattleCommand_ApplyDamage")
    assert word(battle, "wCurDamage") == (200 if substitute else 39)
    assert battle.read("wEnemyMonItem")[0] == (item("FOCUS_SASH") if substitute else 0)


PLAYER, ENEMY = 0, 1


def estimate(game, side, name):
    """The AI's damage estimate for a move of that side's mon."""
    load, calc = (("AIGetPlayerMove", "AIPlayerDamageCalc"), ("AIGetEnemyMove", "AIDamageCalc"))[side]
    call_rom_routine(game, load, a=game.move_id(move_id(name)))
    game.write("hBattleTurn", bytes((side,)))
    call_rom_routine(game, calc)
    return word(game, "wCurDamage")


def level_fifty(game):
    """Even stats, big HP and no type matchups."""
    water = type_id("WATER")
    for mon in ("wBattleMon", "wEnemyMon"):
        game.write(f"{mon}Level", [50])
        game.write(f"{mon}Type", bytes((water, water)))
        for stat in ("Attack", "Defense", "Speed", "SpclAtk", "SpclDef"):
            game.write(f"{mon}{stat}", b"\0\x64")
        set_hp(game, mon, 400, 400)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move, own_status, foe_status, times", [
    ("HEX", 0, 0x40, 2), ("HEX", 0x40, 0, 1), ("VENOSHOCK", 0, 0x08, 2), ("VENOSHOCK", 0, 0x40, 1),
    ("FACADE", 0x40, 0, 2), ("FACADE", 0, 0x40, 1)])
def test_ai_counts_conditional_power(battle, side, move, own_status, foe_status, times):
    level_fifty(battle)
    own, foe = ("wBattleMon", "wEnemyMon")[::1 if side == PLAYER else -1]
    plain = estimate(battle, side, move)
    battle.write(f"{own}Status", bytes((own_status,)))
    battle.write(f"{foe}Status", bytes((foe_status,)))
    assert plain > 10 and estimate(battle, side, move) == times * plain


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_counts_acrobatics_without_an_item(battle, side):
    level_fifty(battle)
    empty = estimate(battle, side, "ACROBATICS")
    battle.write(("wBattleMonItem", "wEnemyMonItem")[side], [item("FOCUS_SASH")])
    assert empty == 2 * estimate(battle, side, "ACROBATICS") > 0


def test_ai_respects_a_slower_players_avalanche(battle):
    level_fifty(battle)
    battle.write("wEnemyMonSpeed", b"\0\x32")
    plain = [estimate(battle, side, "AVALANCHE") for side in (PLAYER, ENEMY)]
    battle.write("wEnemyMonSpeed", b"\0\xc8")
    assert [estimate(battle, side, "AVALANCHE") for side in (PLAYER, ENEMY)] == [2 * plain[0], plain[1]]


@pytest.mark.parametrize("effect, boosted", [
    ("EFFECT_BURN_HIT", True), ("EFFECT_AVALANCHE", False), ("EFFECT_THIEF", False), ("EFFECT_KNOCK_OFF", False),
    ("EFFECT_SELF_SPEED_DOWN_HIT", False)])
def test_sheer_force_boosts_only_secondary_effects(battle, effect, boosted):
    # Revenge and Hammer Arm have a 100% chance but nothing to give up
    give_ability(battle, "SheerForcePokemon", PLAIN)
    battle.write("hBattleTurn", b"\0")
    bank, address = battle.symbol("wPlayerMoveStruct")
    battle.gb.memory[bank, address + 1] = const_value(EFFECTS, effect)  # MOVE_EFFECT
    battle.gb.memory[bank, address + 2] = 60  # MOVE_POWER
    battle.gb.memory[bank, address + 6] = 100  # MOVE_CHANCE
    call_rom_routine(battle, "SheerForceApplies")
    assert bool(battle.gb.register_file.F & 0x10) == boosted


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_counts_snore_only_through_sleep(battle, side):
    level_fifty(battle)
    status = ("wBattleMonStatus", "wEnemyMonStatus")[side]
    damage = []
    for sleep in (0, 1, 2):
        battle.write(status, bytes((sleep,)))
        damage.append(estimate(battle, side, "SNORE"))
    assert damage[0] == damage[1] == 0 < damage[2]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_counts_fake_out_only_on_the_first_turn(battle, side):
    level_fifty(battle)
    turns = ("wPlayerTurnsTaken", "wEnemyTurnsTaken")[side]
    battle.write(turns, b"\0")
    first = estimate(battle, side, "FAKE_OUT")
    battle.write(turns, b"\1")
    assert first > 0 == estimate(battle, side, "FAKE_OUT")


def ai_smart_handler(battle, effect):
    """The AI_Smart_EffectHandlers routine for an effect, as (bank, address)."""
    bank, at = battle.symbol("AI_Smart_EffectHandlers")
    mem = battle.gb.memory
    want = const_value("constants/move_effect_constants.asm", effect)
    while mem[bank, at] != 0xFF:
        if mem[bank, at] == want:
            return bank, mem[bank, at + 1] | mem[bank, at + 2] << 8
        at += 3
    return None


AQUA_RING_BIT = 1 << 1  # SUBSTATUS_AQUA_RING, in wPlayerSubStatus5 / wEnemySubStatus5


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("rooted", [False, True])
def test_aqua_ring_roots_its_user(battle, side, rooted):
    for name in ("wPlayerSubStatus5", "wEnemySubStatus5", "wPlayerWrapCount", "wEnemyWrapCount"):
        battle.write(name, b"\0")
    battle.write(("wPlayerSubStatus5", "wEnemySubStatus5")[side], bytes((AQUA_RING_BIT * rooted,)))
    battle.write("hBattleTurn", bytes((side,)))
    call_rom_routine(battle, "TeleportUserTrapped")
    assert bool(battle.gb.register_file.F & 0x10) == rooted
    if side == ENEMY:  # the AI knows it can't switch out
        call_rom_routine(battle, "IsEnemyTrapped")
        assert bool(battle.gb.register_file.F & 0x10) == rooted


@pytest.mark.parametrize("rooted", [False, True])
def test_ai_doesnt_repeat_aqua_ring(battle, rooted):
    battle.write("wEnemySubStatus5", bytes((AQUA_RING_BIT * rooted,)))
    call_rom_routine(battle, "AI_Redundant", bc=const_value("constants/move_effect_constants.asm", "EFFECT_AQUA_RING"))
    assert (not battle.gb.register_file.F & 0x80) == rooted  # nz: redundant

def test_ai_weighs_tickle_as_an_attack_drop(battle):
    assert ai_smart_handler(battle, "EFFECT_TICKLE") == battle.symbol("AI_Smart_AttackDown")


def test_ai_weighs_work_up_as_growth(battle):
    assert ai_smart_handler(battle, "EFFECT_WORK_UP") == battle.symbol("AI_Smart_Growth")


@pytest.mark.parametrize("effect", ["EFFECT_SUPERPOWER", "EFFECT_SELF_SPATK_DN_2_HIT"])
def test_ai_weighs_self_stat_drop_hits_as_close_combat(battle, effect):
    assert ai_smart_handler(battle, effect) == battle.symbol("AI_Smart_CloseCombat")

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_frustration_grows_as_return_shrinks_with_happiness(battle, side):
    level_fifty(battle)
    happiness = ("wBattleMonHappiness", "wEnemyMonHappiness")[side]
    damage = {}
    for value in (0, 255):
        battle.write(happiness, [value])
        damage[value] = (estimate(battle, side, "RETURN"), estimate(battle, side, "FRUSTRATION"))
    assert damage[255][0] == damage[0][1] > 4 * damage[255][1]
    assert damage[0][0] == damage[255][1]

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_counts_magnitude_at_its_average_power(battle, side):
    level_fifty(battle)
    quake, magnitude = estimate(battle, side, "EARTHQUAKE"), estimate(battle, side, "MAGNITUDE")
    # (power 100 against 71, and damage grows a little faster than power)
    assert quake * 60 // 100 < magnitude < quake * 75 // 100


@pytest.mark.parametrize("move, diver, hits", [
    ("EARTHQUAKE", False, True), ("MAGNITUDE", False, True), ("SURF", False, False),
    ("SURF", True, True), ("WHIRLPOOL", True, True), ("EARTHQUAKE", True, False), ("MAGNITUDE", True, False)])
def test_quakes_reach_a_digger(battle, move, diver, hits):
    # (and Surf and Whirlpool a diver: Dive sets SUBSTATUS_UNDERWATER as well as SUBSTATUS_UNDERGROUND)
    call_rom_routine(battle, "AIGetPlayerMove", a=battle.move_id(move_id(move)))
    battle.write("hBattleTurn", b"\0")
    battle.write("wEnemySubStatus3", [1 << const_value(BATTLE, "SUBSTATUS_UNDERGROUND")])
    battle.write("wEnemySubStatus2", [diver << const_value(BATTLE, "SUBSTATUS_UNDERWATER")])
    call_rom_routine(battle, "FlyDigMovesMiss")
    assert bool(battle.gb.register_file.F & 0x80) == hits
    battle.write("wCurDamage", b"\0\x10")
    call_rom_routine(battle, "BattleCommand_DoubleUndergroundDamage")
    assert battle.read("wCurDamage", 2) == (b"\0\x20" if hits else b"\0\x10")

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_grass_knot_hits_heavier_targets_harder(battle, side):
    level_fifty(battle)
    target = ("wEnemyMonSpecies", "wBattleMonSpecies")[side]
    damage = []
    for species in ("PIKACHU", "RAICHU", "SNORLAX"):  # 13.0, 66.0, 1014.0 lb: power 20, 60, 120
        battle.write(target, [SPECIES[species]])
        damage.append(estimate(battle, side, "GRASS_KNOT"))
    assert 0 < 2 * damage[0] < damage[1] < damage[2] and 5 * damage[0] < damage[2]

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("user, target, power", [
    (100, 100, 26), (100, 50, 13), (100, 600, 150), (100, 0, 1), (400, 100, 7), (0, 100, 150), (999, 999, 26)])
def test_gyro_ball_power_from_speeds(battle, side, user, target, power):
    own, foe = ("wBattleMon", "wEnemyMon")[::1 if side == PLAYER else -1]
    battle.write(f"{own}Speed", user.to_bytes(2, "big"))
    battle.write(f"{foe}Speed", target.to_bytes(2, "big"))
    battle.write("hBattleTurn", bytes((side,)))
    call_rom_routine(battle, "GyroBallPower", bc=0x1234, de=0x0056, hl=0x789A)
    regs = battle.gb.register_file
    assert (regs.D, regs.E, regs.B << 8 | regs.C, regs.HL) == (power, 0x56, 0x1234, 0x789A)

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_counts_gyro_ball_by_speed(battle, side):
    level_fifty(battle)
    foe = ("wEnemyMonSpeed", "wBattleMonSpeed")[side]
    damage = []
    for speed in (50, 200, 800):  # power 13, 51, 150
        battle.write(foe, speed.to_bytes(2, "big"))
        damage.append(estimate(battle, side, "GYRO_BALL"))
    assert 0 < 3 * damage[0] < damage[1] < damage[2]

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_foul_play_hits_with_its_targets_attack(battle, side):
    level_fifty(battle)
    own, foe = (("wBattleMonAttack", "wEnemyMonAttack"), ("wEnemyMonAttack", "wBattleMonAttack"))[side]
    plain = estimate(battle, side, "FOUL_PLAY")
    battle.write(own, b"\1\x2c")  # 300: not its own Attack...
    assert estimate(battle, side, "FOUL_PLAY") == plain
    battle.write(foe, b"\0\xc8")  # ...but its target's, 200
    assert estimate(battle, side, "FOUL_PLAY") > plain * 18 // 10

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("types, like", [(("GROUND", "GROUND"), ("NORMAL", "NORMAL")),
                                         (("WATER", "GROUND"), ("WATER", "NORMAL")),
                                         (("GROUND", "FLYING"), ("NORMAL", "FLYING"))])
def test_crystal_bolt_hits_ground_types(battle, side, types, like):
    level_fifty(battle)  # (Water users: no STAB)
    foe = ("wEnemyMonType", "wBattleMonType")[side]
    battle.write(foe, bytes(type_id(t) for t in like))
    expected = estimate(battle, side, "CRYSTAL_BOLT")
    battle.write(foe, bytes(type_id(t) for t in types))
    assert expected > 0 and estimate(battle, side, "CRYSTAL_BOLT") == expected
    assert estimate(battle, side, "THUNDERSHOCK") == 0  # other Electric moves don't
    # the AI's type-only checks see it too
    call_rom_routine(battle, "CheckMoveTypeMatchup", a=battle.move_id(move_id("CRYSTAL_BOLT")),
                     hl=battle.symbol(foe)[1])
    matchup = battle.read("wTypeMatchup")[0]
    call_rom_routine(battle, "CheckMoveTypeMatchup", a=battle.move_id(move_id("THUNDERSHOCK")),
                     hl=battle.symbol(foe)[1])
    assert matchup >= 10 and battle.read("wTypeMatchup")[0] == 0

@pytest.mark.parametrize("hp, max_hp, can_pay", [(101, 200, True), (100, 200, False), (51, 101, True), (50, 101, False)])
def test_sim_belly_drum_needs_more_than_half_hp(battle, hp, max_hp, can_pay):
    set_hp(battle, "wEnemyMon", max_hp, max_hp)
    battle.write("wEnemyAtkLevel", b"\x07")
    battle.write("wMSimEnemyHP", hp.to_bytes(2, "big"))
    call_rom_routine(battle, "MSim_BoostUseful.changes", hl=battle.symbol("MSim_BellyDrumChanges")[1])
    assert carry(battle) == can_pay


@pytest.mark.parametrize("hp, dismissed", [(150, True), (151, False)])
def test_ai_dismisses_belly_drum_it_cannot_pay(town_state, hp, dismissed):
    def setup(game):
        set_hp(game, "wEnemyMon", hp, 300)
    score = ai_layer_score(town_state, "AI_Smart_BellyDrum", setup, move=move_id("BELLY_DRUM"))
    assert (score >= 0x32 + 20) == dismissed


SURE_HIT_TYPES = [  # (list, type): every move of that type never misses (surefire_type_ability)
    ("StormboundPokemon", "ELECTRIC"),
    ("TrueFlamePokemon", "FIRE"),
    ("FrostLockPokemon", "ICE"),
    ("HydroAimPokemon", "WATER"),
    ("StoneboundPokemon", "ROCK"),
    ("IronWillPokemon", "STEEL"),
]


def moves_data():
    """{move: (effect, type, accuracy)} from data/moves/moves.asm."""
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    rows = re.findall(r"^\tmove (\w+),\s*(\w+),\s*\w+,\s*(\w+),\s*\w+,\s*(\d+),", text, re.M)
    return {name: (effect, type_, int(acc)) for name, effect, type_, acc in rows}


def sure_hit_holder(battle, label):
    """Give the list only to Drowzee (its ID is its index in this save, unlike Magikarp's) and make
    both mons it. Its own abilities (Drowsy Aura, Preempt) don't touch these moves."""
    species = SPECIES["DROWZEE"]
    give_ability(battle, label, species)
    battle.write("wBattleMonSpecies", [species])
    battle.write("wEnemyMonSpecies", [species])
    return species


def plain_miss_move():
    """A Normal move under 100% that no ability makes sure (not a Combatant move, not a sleep move)."""
    combatant = set(re.findall(r"^\tdw (\w+)", (ROOT / "data/abilities/accuracy_abilities/combatant_mons.asm")
                               .read_text(encoding="utf-8").split("CombatantMoves:")[1], re.M))
    return next(m for m, (effect, t, acc) in moves_data().items()
                if t == "NORMAL" and acc < 100 and effect not in ("EFFECT_SLEEP", "EFFECT_ALWAYS_HIT")
                and m not in combatant)


def test_sure_hit_types_match_the_battle():
    text = (ROOT / "engine/battle/effect_commands_far.asm").read_text(encoding="utf-8")
    battle = re.findall(r"^\tsurefire_type_ability (\w+), (\w+),", text, re.M)
    table = re.search(r"^\.SureHitTypes:\n(.*?)^\tdb -1", text, re.M | re.S).group(1)
    assert sorted(battle) == sorted(re.findall(r"^\tdbw (\w+), (\w+)", table, re.M))
    assert sorted((t, label) for label, t in SURE_HIT_TYPES) == sorted(battle)


@pytest.mark.parametrize("label, type_", SURE_HIT_TYPES)
@pytest.mark.parametrize("case", ["its type", "other type", "not listed", "suppressed"])
def test_sure_hit_type_abilities_never_miss(battle, label, type_, case):
    sure_hit_holder(battle, label)
    if case == "not listed":
        give_ability(battle, label, SPECIES["DODRIO"])
    tackle = battle.move_id(move_id("TACKLE"))
    battle.write("hBattleTurn", b"\0")
    battle.write("wAttackMissed", b"\0")
    bank, address = battle.symbol("wPlayerMoveStruct")
    battle.gb.memory[bank, address] = tackle  # MOVE_ANIM
    battle.gb.memory[bank, address + 1] = const_value(EFFECTS, "EFFECT_NORMAL_HIT")
    battle.gb.memory[bank, address + 3] = type_id("NORMAL" if case == "other type" else type_) | PHYSICAL  # MOVE_TYPE
    battle.gb.memory[bank, address + 4] = 1  # MOVE_ACC
    stub(battle, "BattleRandom", code=(0x3E, 0xFF, RET))  # ld a, $ff: a miss
    stub(battle, "_ShowOncePerSendOutPopup", code=(0x37 if case == "suppressed" else XOR_A, RET))
    call_rom_routine(battle, "_BattleCommand_CheckHit")
    assert (battle.read("wAttackMissed") == b"\0") == (case == "its type")


@pytest.mark.parametrize("label, type_", SURE_HIT_TYPES)
@pytest.mark.parametrize("its_type", [True, False])
def test_ai_knows_sure_hit_types(battle, label, type_, its_type):
    # every AI accuracy estimate (scoring layers, matchup, move sim) goes through this
    sure_hit_holder(battle, label)
    move = next(m for m, (_, t, _) in moves_data().items() if t == type_) if its_type else plain_miss_move()
    call_rom_routine(battle, "AIGetEnemyMove", a=battle.move_id(move_id(move)))
    bank, address = battle.symbol("wEnemyMoveStruct")
    battle.gb.memory[bank, address + 1] = const_value(EFFECTS, "EFFECT_NORMAL_HIT")
    battle.gb.memory[bank, address + 4] = 100  # MOVE_ACC (~39%)
    call_rom_routine(battle, "AI_EnemyMoveAccuracy")
    assert (battle.gb.register_file.A == 0xFF) == its_type, move


@pytest.mark.parametrize("label, type_", SURE_HIT_TYPES)
@pytest.mark.parametrize("its_type", [True, False])
def test_battle_menu_shows_sure_hit_types(battle, label, type_, its_type):
    # the Fight menu's accuracy reads "---" for a move that can't miss
    sure_hit_holder(battle, label)
    move = (next(m for m, (_, t, acc) in moves_data().items() if t == type_ and acc < 100) if its_type
            else plain_miss_move())
    battle.write("wMenuCursorY", b"\x01")
    battle.write("wPlayerDisableCount", b"\0")
    battle.write("wTextboxFlags", b"\0")
    battle.write("wBattleMonMoves", [battle.move_id(move_id(move)), 0, 0, 0])
    battle.write("wBattleMonPP", b"\x0f\0\0\0")
    call_rom_routine(battle, "_MoveInfoBox")
    tilemap = battle.symbol("wTilemap")[1]
    shown = bytes(battle.gb.memory[0, tilemap + 10 * 20 + 6:tilemap + 10 * 20 + 9])  # hlcoord 6, 10
    assert (shown == b"\xe3\xe3\xe3") == its_type, (move, shown.hex())


def player_move_hits(battle, move):
    """_BattleCommand_CheckHit for the player's move at 1 accuracy."""
    battle.write("hBattleTurn", b"\0")
    battle.write("wAttackMissed", b"\0")
    bank, address = battle.symbol("wPlayerMoveStruct")
    battle.gb.memory[bank, address] = battle.move_id(move_id(move))  # MOVE_ANIM
    battle.gb.memory[bank, address + 4] = 1  # MOVE_ACC
    call_rom_routine(battle, "_BattleCommand_CheckHit")
    return battle.read("wAttackMissed") == b"\0"


@pytest.mark.parametrize("mon", ["DODRIO", "LOPUNNY", "MAGIKARP"])
def test_combatant_punches_and_kicks_never_miss(battle, mon):
    # its popup slides in the first time it uses one since it came in
    has_it = mon != "MAGIKARP"
    battle.write("wBattleMonSpecies", [SPECIES[mon]])
    battle.write("wEnemyTauntCount", b"\0")  # counts the popups
    _, count = battle.symbol("wEnemyTauntCount")
    stub(battle, "BattleRandom", code=(0x3E, 0xFF, RET))  # ld a, $ff: a miss
    stub(battle, "ShowAbilityPopup", code=(0x21, count & 0xFF, count >> 8, 0x34, XOR_A, RET))  # inc [hl]
    call_rom_routine(battle, "ResetPlayerSendOutPopups")
    popups = lambda: battle.read("wEnemyTauntCount")[0]
    assert not player_move_hits(battle, "TACKLE") and popups() == 0  # not its other moves
    assert player_move_hits(battle, "DRAIN_PUNCH") == has_it
    assert popups() == has_it
    assert player_move_hits(battle, "HI_JUMP_KICK") == has_it
    assert player_move_hits(battle, "METEOR_MASH") == has_it
    assert popups() == has_it  # once per send-out
    call_rom_routine(battle, "ResetPlayerSendOutPopups")  # sent out again
    assert player_move_hits(battle, "MEGA_KICK") == has_it
    assert popups() == 2 * has_it


@pytest.mark.parametrize("mon, move, sure", [("DODRIO", "HI_JUMP_KICK", True), ("LOPUNNY", "DRAIN_PUNCH", True),
                                             ("DODRIO", "TACKLE", False), ("MAGIKARP", "HI_JUMP_KICK", False)])
def test_ai_knows_combatant_never_misses(battle, mon, move, sure):
    # every AI accuracy estimate (scoring layers, matchup, move sim) goes through this
    battle.write("wEnemyMonSpecies", [SPECIES[mon]])
    call_rom_routine(battle, "AIGetEnemyMove", a=battle.move_id(move_id(move)))
    bank, address = battle.symbol("wEnemyMoveStruct")
    battle.gb.memory[bank, address + 4] = 100  # MOVE_ACC
    call_rom_routine(battle, "AI_EnemyMoveAccuracy")
    assert (battle.gb.register_file.A == 0xFF) == sure


@pytest.mark.parametrize("mon, move, perfect", [("DODRIO", "HI_JUMP_KICK", True), ("LOPUNNY", "DRAIN_PUNCH", True),
                                                ("DODRIO", "ROCK_SLIDE", False), ("MAGIKARP", "HI_JUMP_KICK", False)])
def test_battle_menu_shows_combatant_perfect_accuracy(battle, mon, move, perfect):
    # the Fight menu's accuracy reads "---" for a move that can't miss
    battle.write("wBattleMonSpecies", [SPECIES[mon]])
    battle.write("wMenuCursorY", b"\x01")
    battle.write("wPlayerDisableCount", b"\0")
    battle.write("wTextboxFlags", b"\0")
    battle.write("wBattleMonMoves", [move_id(move), 0, 0, 0])
    battle.write("wBattleMonPP", b"\x0f\0\0\0")
    call_rom_routine(battle, "_MoveInfoBox")
    tilemap = battle.symbol("wTilemap")[1]
    shown = bytes(battle.gb.memory[0, tilemap + 10 * 20 + 6:tilemap + 10 * 20 + 9])  # hlcoord 6, 10
    assert (shown == b"\xe3\xe3\xe3") == perfect, shown.hex()


def test_combatant_suppressed_by_neutralizing_gas(battle):
    battle.write("wBattleMonSpecies", [SPECIES["DODRIO"]])
    stub(battle, "BattleRandom", code=(0x3E, 0xFF, RET))
    stub(battle, "_ShowOncePerSendOutPopup", code=(0x37, RET))  # scf: suppressed
    assert not player_move_hits(battle, "HI_JUMP_KICK")


SLEEP_MOVES = ["HYPNOSIS", "SING", "LOVELY_KISS", "SLEEP_POWDER", "DARK_VOID", "SPORE"]
DROWSY_AURA = ["DROWZEE", "HYPNO", "CLEFAIRY", "CLEFABLE"]


def player_sleep_move_hits(battle, move):
    """player_move_hits with the move's effect loaded as well (Drowsy Aura checks it)."""
    effect = const_value(EFFECTS, "EFFECT_SLEEP") if move in SLEEP_MOVES else const_value(EFFECTS, "EFFECT_NORMAL_HIT")
    bank, address = battle.symbol("wPlayerMoveStruct")
    battle.gb.memory[bank, address + 1] = effect  # MOVE_EFFECT
    return player_move_hits(battle, move)


def test_drowsy_aura_list():
    text = (ROOT / "data/abilities/accuracy_abilities/drowsy_aura_mons.asm").read_text(encoding="utf-8")
    assert re.findall(r"^\s*dw ([\w-]+)", text, re.M) == DROWSY_AURA + ["-1"]
    moves = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    assert sorted(re.findall(r"^\tmove (\w+),\s*EFFECT_SLEEP,", moves, re.M)) == sorted(SLEEP_MOVES)


@pytest.mark.parametrize("mon", DROWSY_AURA + ["MAGIKARP"])
def test_drowsy_aura_sleep_moves_never_miss(battle, mon):
    # its popup slides in the first time it uses one since it came in
    has_it = mon != "MAGIKARP"
    battle.write("wBattleMonSpecies", [SPECIES[mon]])
    battle.write("wEnemyTauntCount", b"\0")  # counts the popups
    _, count = battle.symbol("wEnemyTauntCount")
    stub(battle, "BattleRandom", code=(0x3E, 0xFF, RET))  # ld a, $ff: a miss
    stub(battle, "ShowAbilityPopup", code=(0x21, count & 0xFF, count >> 8, 0x34, XOR_A, RET))  # inc [hl]
    call_rom_routine(battle, "ResetPlayerSendOutPopups")
    popups = lambda: battle.read("wEnemyTauntCount")[0]
    assert not player_sleep_move_hits(battle, "TACKLE") and popups() == 0  # not its other moves
    for move in SLEEP_MOVES:
        assert player_sleep_move_hits(battle, move) == has_it, move
    assert popups() == has_it  # once per send-out
    call_rom_routine(battle, "ResetPlayerSendOutPopups")  # sent out again
    assert player_sleep_move_hits(battle, "SING") == has_it
    assert popups() == 2 * has_it


def test_drowsy_aura_suppressed_by_neutralizing_gas(battle):
    battle.write("wBattleMonSpecies", [SPECIES["HYPNO"]])
    stub(battle, "BattleRandom", code=(0x3E, 0xFF, RET))
    stub(battle, "_ShowOncePerSendOutPopup", code=(0x37, RET))  # scf: suppressed
    assert not player_sleep_move_hits(battle, "HYPNOSIS")


@pytest.mark.parametrize("mon, move, sure", [(mon, move, True) for mon in DROWSY_AURA for move in ("HYPNOSIS", "SING")] +
                         [("HYPNO", "LOVELY_KISS", True), ("CLEFABLE", "SLEEP_POWDER", True),
                          ("HYPNO", "ZEN_HEADBUTT", False), ("MAGIKARP", "HYPNOSIS", False)])
def test_ai_knows_drowsy_aura_never_misses(battle, mon, move, sure):
    # every AI accuracy estimate (scoring layers, matchup, move sim) goes through this
    battle.write("wEnemyMonSpecies", [SPECIES[mon]])
    call_rom_routine(battle, "AIGetEnemyMove", a=battle.move_id(move_id(move)))
    bank, address = battle.symbol("wEnemyMoveStruct")
    battle.gb.memory[bank, address + 4] = 100  # MOVE_ACC (~39%: Zen Headbutt is 100% here)
    call_rom_routine(battle, "AI_EnemyMoveAccuracy")
    assert (battle.gb.register_file.A == 0xFF) == sure


@pytest.mark.parametrize("mon, move, perfect", [("HYPNO", "HYPNOSIS", True), ("CLEFAIRY", "SING", True),
                                                ("DROWZEE", "DARK_VOID", True), ("HYPNO", "ZEN_HEADBUTT", False),
                                                ("MAGIKARP", "HYPNOSIS", False)])
def test_battle_menu_shows_drowsy_aura_perfect_accuracy(battle, mon, move, perfect):
    # the Fight menu's accuracy reads "---" for a move that can't miss
    battle.write("wBattleMonSpecies", [SPECIES[mon]])
    battle.write("wMenuCursorY", b"\x01")
    battle.write("wPlayerDisableCount", b"\0")
    battle.write("wTextboxFlags", b"\0")
    battle.write("wBattleMonMoves", [move_id(move), 0, 0, 0])
    battle.write("wBattleMonPP", b"\x0f\0\0\0")
    call_rom_routine(battle, "_MoveInfoBox")
    tilemap = battle.symbol("wTilemap")[1]
    shown = bytes(battle.gb.memory[0, tilemap + 10 * 20 + 6:tilemap + 10 * 20 + 9])  # hlcoord 6, 10
    assert (shown == b"\xe3\xe3\xe3") == perfect, shown.hex()


def no_moves_but(game, side, *names):
    """That side's moves (all with PP)."""
    mon = ("wBattleMon", "wEnemyMon")[side]
    moves = [move_id(name) for name in names]
    game.write(f"{mon}Moves", moves + [0] * (4 - len(moves)))
    game.write(f"{mon}PP", [5] * 4)


def test_ai_ko_checks_count_fixed_damage(battle):
    level_fifty(battle)
    no_moves_but(battle, ENEMY, "SEISMIC_TOSS")

    def check(routine, hp):
        set_hp(battle, "wBattleMon", hp, 400)
        call_rom_routine(battle, routine)
        return carry(battle)
    assert [check("CanAIKO", hp) for hp in (50, 51)] == [True, False]
    assert [check("CanAI2HKO", hp) for hp in (100, 101)] == [True, False]
    no_moves_but(battle, ENEMY, "SUPER_FANG")
    assert not check("CanAIKO", 100) and not check("CanAI2HKO", 100)


@pytest.mark.parametrize("move", ["ROCK_BLAST", "TACKLE"])
def test_ai_2hko_counts_multi_hits(battle, move):
    level_fifty(battle)
    no_moves_but(battle, ENEMY, move)
    two_uses = 2 * estimate(battle, ENEMY, move) * 217 // 255
    for hp, ko in ((two_uses, True), (two_uses + 1, False)):
        set_hp(battle, "wBattleMon", hp, 999)
        call_rom_routine(battle, "CanAI2HKO")
        assert carry(battle) == ko, hp


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ai_estimates_no_damage_into_immunities(battle, side):
    level_fifty(battle)
    foe = ("wEnemyMon", "wBattleMon")[side]
    assert estimate(battle, side, "EARTHQUAKE") and estimate(battle, side, "SEISMIC_TOSS") == 50
    battle.write(f"{foe}Type", bytes((type_id("GHOST"),) * 2))
    assert estimate(battle, side, "SEISMIC_TOSS") == 0
    battle.write(f"{foe}Species", [SPECIES["PIKACHU"]])
    give_ability(battle, "LevitatePokemon", SPECIES["PIKACHU"])
    assert estimate(battle, side, "EARTHQUAKE") == 0
    assert estimate(battle, side, "SURF") > 0


def test_ai_ko_check_ignores_an_absorbed_move(battle):
    level_fifty(battle)
    no_moves_but(battle, ENEMY, "EARTHQUAKE")
    battle.write("wBattleMonSpecies", [SPECIES["PIKACHU"]])
    set_hp(battle, "wBattleMon", 1, 100)
    call_rom_routine(battle, "CanAIKO")
    assert carry(battle)
    give_ability(battle, "LevitatePokemon", SPECIES["PIKACHU"])
    call_rom_routine(battle, "CanAIKO")
    assert not carry(battle)


def test_ai_2hko_from_full_hp_uses_the_lowest_roll(battle):
    level_fifty(battle)
    no_moves_but(battle, ENEMY, "TACKLE")
    two_uses = 2 * estimate(battle, ENEMY, "TACKLE") * 217 // 255
    for hp, ko in ((two_uses, True), (two_uses + 1, False)):
        set_hp(battle, "wBattleMon", 1, hp)
        call_rom_routine(battle, "CanAI2HKOMaxHP")
        assert carry(battle) == ko, hp


@pytest.mark.parametrize("routine, side", [
    ("CanPlayerKO", PLAYER), ("CanPlayer2HKO", PLAYER), ("CanPlayer2HKOMaxHP", PLAYER),
    ("CanPlayer3HKOMaxHP", PLAYER), ("CanAIKO", ENEMY), ("CanAI2HKO", ENEMY), ("CanAI2HKOMaxHP", ENEMY)])
def test_ai_ko_checks_skip_unusable_moves(battle, routine, side):
    level_fifty(battle)
    no_moves_but(battle, side, "SPLASH", "TACKLE")
    own, foe = ("wBattleMon", "wEnemyMon")[::1 if side == PLAYER else -1]
    locked, disabled, slot = (("wPlayerSubStatus5", "wDisabledMove", "wCurMoveNum"),
                              ("wEnemySubStatus5", "wEnemyDisabledMove", "wCurEnemyMoveNum"))[side]
    set_hp(battle, foe, 1, 1)

    def kos():
        call_rom_routine(battle, routine)
        return carry(battle)
    battle.write(disabled, [0])
    assert kos()
    battle.write(f"{own}PP", [5, 0, 5, 5])
    assert not kos()
    battle.write(f"{own}PP", [5, 0xC5, 5, 5])
    battle.write(disabled, [move_id("TACKLE")])
    assert not kos()
    battle.write(disabled, [0])
    battle.write(locked, bytes((1 << const_value("constants/battle_constants.asm", "SUBSTATUS_ENCORED"),)))
    for number, ko in ((0, False), (1, True)):
        battle.write(slot, [number])
        assert kos() == ko


@pytest.mark.parametrize("spare, held, score", [
    (0, "NO_ITEM", 0x32 - 5), (1, "NO_ITEM", 0x32), (0, "FOCUS_SASH", 0x32)])
def test_ai_priority_hit_needs_a_sure_ko(town_state, spare, held, score):
    # Faster than the player: only a KO makes it special.
    def setup(game):
        clear_player_guards(game)
        level_fifty(game)
        game.write("wEnemyMonSpeed", b"\0\xc8")
        game.write("wBattleMonSpecies", [PLAIN])
        game.write("wBattleMonMoves", [move_id("SPLASH"), 0, 0, 0])
        lowest = estimate(game, ENEMY, "EXTREMESPEED") * 217 // 255
        set_hp(game, "wBattleMon", lowest + spare, lowest + spare)
        game.write("wBattleMonItem", [item(held)])
    assert ai_layer_score(town_state, "AI_Smart_PriorityHit", setup,
                          move=move_id("EXTREMESPEED")) == score


@pytest.mark.parametrize("move, kos", [("TACKLE", False), ("ROCK_BLAST", True)])
def test_ai_multi_hits_break_a_focus_sash(battle, move, kos):
    level_fifty(battle)
    no_moves_but(battle, ENEMY, move)
    set_hp(battle, "wBattleMon", 5, 5)
    battle.write("wBattleMonItem", [item("FOCUS_SASH")])
    call_rom_routine(battle, "CanAIKO")
    assert carry(battle) == kos


def sim_hits(game):
    """The simulation's best hit of each side: (player's, enemy's)."""
    call_rom_routine(game, "MSim_ComputeHits")
    return word(game, "wMSimPlayerDmg"), word(game, "wMSimEnemyDmg")


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_sim_skips_a_disabled_move(battle, side):
    level_fifty(battle)
    no_moves_but(battle, side, "TACKLE", "SURF", "RECOVER", "SWORDS_DANCE")
    own = ("wBattleMon", "wEnemyMon")[side]
    set_hp(battle, own, 100, 400)
    disabled = ("wDisabledMove", "wEnemyDisabledMove")[side]
    heal = ("wMSimPlayerHeal", "wMSimEnemyHeal")[side]
    find_boost = ("MSim_PlayerSetupFind", "MSim_FindBoost")[side]
    battle.write("wDisabledMove", [0])
    battle.write("wEnemyDisabledMove", [0])
    best = sim_hits(battle)[side]
    call_rom_routine(battle, "MSim_FindHeal", a=1 - side)
    assert word(battle, heal) == 200
    call_rom_routine(battle, find_boost)
    assert carry(battle)
    battle.write(disabled, [move_id("SURF")])
    assert 0 < sim_hits(battle)[side] < best
    battle.write(disabled, [move_id("RECOVER")])
    call_rom_routine(battle, "MSim_FindHeal", a=1 - side)
    assert word(battle, heal) == 0
    battle.write(disabled, [move_id("SWORDS_DANCE")])
    call_rom_routine(battle, find_boost)
    assert not carry(battle)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_sim_halves_fly_and_dig(battle, side):
    level_fifty(battle)
    no_moves_but(battle, side, "DIG")
    battle.write("wDisabledMove", [0])
    battle.write("wEnemyDisabledMove", [0])
    full = estimate(battle, side, "DIG")
    if side == ENEMY:
        full = full * 217 // 255  # its lowest roll
    assert abs(sim_hits(battle)[side] - full // 2) <= 1
    battle.write(("wPlayerSubStatus3", "wEnemySubStatus3")[side],
                 bytes((1 << const_value("constants/battle_constants.asm", "SUBSTATUS_CHARGED"),)))
    battle.write(("wCurMoveNum", "wCurEnemyMoveNum")[side], [0])
    assert abs(sim_hits(battle)[side] - full) <= 1


def test_ai_dig_is_no_knock_out_this_turn(battle):
    level_fifty(battle)
    set_hp(battle, "wBattleMon", 1, 400)
    for move, ko in (("DIG", False), ("EARTHQUAKE", True)):
        no_moves_but(battle, ENEMY, move)
        call_rom_routine(battle, "CanAIKO")
        assert carry(battle) == ko, move


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("sun, charged, counted", [(0, 0, False), (1, 0, True), (0, 1, True)])
def test_sim_counts_solar_beam_when_it_fires_now(battle, side, sun, charged, counted):
    level_fifty(battle)
    battle.write("wDisabledMove", [0])
    battle.write("wEnemyDisabledMove", [0])
    no_moves_but(battle, side, "SPLASH", "SOLARBEAM")
    battle.write(("wCurMoveNum", "wCurEnemyMoveNum")[side], [1])
    battle.write("wBattleWeather", bytes((sun * const_value("constants/battle_constants.asm", "WEATHER_SUN"),)))
    battle.write(("wPlayerSubStatus3", "wEnemySubStatus3")[side],
                 bytes((charged << const_value("constants/battle_constants.asm", "SUBSTATUS_CHARGED"),)))
    assert (sim_hits(battle)[side] > 0) == counted


@pytest.mark.parametrize("routine, side", [("MSim_PlayerHitsSpecial", PLAYER), ("MSim_EnemyHitsSpecial", ENEMY)])
def test_sim_attacker_kind_is_its_best_moves(battle, routine, side):
    level_fifty(battle)
    battle.write("wDisabledMove", [0])
    battle.write("wEnemyDisabledMove", [0])
    own = ("wBattleMon", "wEnemyMon")[side]
    for high, move, special in (("Attack", "SURF", 1), ("SpclAtk", "EARTHQUAKE", 0)):
        for stat in ("Attack", "SpclAtk"):
            battle.write(f"{own}{stat}", (120 if stat == high else 100).to_bytes(2, "big"))
        no_moves_but(battle, side, move)
        call_rom_routine(battle, "MSim_ComputeHits")
        call_rom_routine(battle, routine)
        assert battle.gb.register_file.A == special


def boost_found(game, side):
    """The stat changes the simulation sets that side's mon up with, or None."""
    call_rom_routine(game, ("MSim_PlayerSetupFind", "MSim_FindBoost")[side])
    if not carry(game):
        return None
    bank = game.symbol("MSim_BoostEffects")[0]
    pointer = game.gb.register_file.HL
    return [(value + 128) % 256 - 128 for value in game.gb.memory[bank, pointer:pointer + 5]]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_sim_finds_every_kind_of_boosting_move(battle, side):
    level_fifty(battle)
    battle.write("wDisabledMove", [0])
    battle.write("wEnemyDisabledMove", [0])
    own = ("wBattleMon", "wEnemyMon")[side]
    for moves, changes in ((("CURSE",), [1, 1, -1, 0, 0]), (("BARRIER",), [0, 1, 0, 0, 1]), (("WORK_UP",), [1, 0, 0, 1, 0]),
                           (("HARDEN", "SWORDS_DANCE"), [2, 0, 0, 0, 0]),
                           (("TACKLE", "HARDEN"), [0, 1, 0, 0, 0]), (("TACKLE",), None)):
        no_moves_but(battle, side, *moves)
        assert boost_found(battle, side) == changes, moves
    battle.write(f"{own}Type", bytes((type_id("GHOST"),) * 2))
    no_moves_but(battle, side, "CURSE")
    assert boost_found(battle, side) is None


@pytest.mark.parametrize("name, value", [("wEnemyTauntCount", 2), ("wEnemyMonItem", "ASSAULT_VEST"),
                                         ("wEnemySubStatus5", 0x10)])
def test_sim_does_not_set_up_when_it_cannot(battle, name, value):
    level_fifty(battle)
    battle.write("wEnemyDisabledMove", [0])
    no_moves_but(battle, ENEMY, "SWORDS_DANCE", "TACKLE")
    assert boost_found(battle, ENEMY)
    if name == "wEnemySubStatus5":
        value = 1 << const_value("constants/battle_constants.asm", "SUBSTATUS_ENCORED")
    battle.write(name, [item(value) if isinstance(value, str) else value])
    assert boost_found(battle, ENEMY) is None


BATTLE = "constants/battle_constants.asm"


def score(game, routine, move):
    """The score (from 0x32) an AI_Smart handler gives the enemy's move in slot 1."""
    game.write("wEnemyAIMoveScores", b"\x32" * 4)
    moves = [value for value in game.read("wEnemyMonMoves", 4)]
    call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move_id(move)))
    call_rom_routine(game, routine, hl=game.symbol("wEnemyAIMoveScores")[1])
    return game.read("wEnemyAIMoveScores")[0]


def harmless_player(game):
    """An even fight in which the player's mon only knows Splash."""
    level_fifty(game)
    game.write("wDisabledMove", [0])
    game.write("wEnemyDisabledMove", [0])
    no_moves_but(game, PLAYER, "SPLASH")
    no_moves_but(game, ENEMY, "SPLASH")


def deadly_player(game):
    """The player's mon moves first and knocks the enemy's out."""
    harmless_player(game)
    no_moves_but(game, PLAYER, "TACKLE")
    game.write("wBattleMonSpeed", b"\0\xc8")
    set_hp(game, "wEnemyMon", 1, 400)


def test_ai_uses_focus_energy_once(battle):
    harmless_player(battle)
    battle.write("wEnemyMonSpeed", b"\0\xc8")
    first = score(battle, "AI_Smart_LesserStatChange", "FOCUS_ENERGY")
    battle.write("wEnemySubStatus4", bytes((1 << const_value(BATTLE, "SUBSTATUS_FOCUS_ENERGY"),)))
    assert score(battle, "AI_Smart_LesserStatChange", "FOCUS_ENERGY") > first


@pytest.mark.parametrize("sleep, wanted", [(0, False), (1, False), (2, True), (3, True)])
def test_ai_sleep_talk_only_while_asleep(battle, sleep, wanted):
    battle.write("wEnemyMonStatus", [sleep])
    assert (score(battle, "AI_Smart_SleepTalk", "SLEEP_TALK") < 0x32) == wanted


@pytest.mark.parametrize("routine, move", [
    ("AI_Smart_Agility", "AGILITY"), ("AI_Smart_QuiverDance", "QUIVER_DANCE"), ("AI_Smart_DragonDance", "DRAGON_DANCE"),
    ("AI_Smart_SpeedDown", "SCARY_FACE"), ("AI_Smart_SpeedDownHit", "ICY_WIND")])
def test_ai_leaves_speed_alone_in_trick_room(battle, routine, move):
    # It can knock the player out and moves second, both times.
    harmless_player(battle)
    no_moves_but(battle, ENEMY, "TACKLE")
    set_hp(battle, "wBattleMon", 1, 400)
    battle.write("wEnemyMonSpeed", b"\0\x32")
    assert score(battle, routine, move) < 0x32
    battle.write("wEnemyMonSpeed", b"\0\xc8")
    battle.write("wTrickRoomCount", [3])
    assert score(battle, routine, move) > 0x32


@pytest.mark.parametrize("routine, move, ability", [
    ("AI_Smart_Sandstorm", "SANDSTORM", "SandRushPokemon_AI"), ("AI_Smart_RainDance", "RAIN_DANCE", "SwiftSwimPokemon_AI"),
    ("AI_Smart_SunnyDay", "SUNNY_DAY", "ChlorophyllPokemon_AI")])
def test_ai_sash_holder_does_not_help_the_player_with_weather(battle, routine, move, ability):
    harmless_player(battle)
    battle.write("wEnemyMonItem", [item("FOCUS_SASH")])
    battle.write("wBattleMonSpecies", [SPECIES["PIKACHU"]])
    give_ability(battle, ability, SPECIES["PIKACHU"])
    assert score(battle, routine, move) > 0x32


def player_has_a_backup(game):
    stub(game, "AICheckLastPlayerMon", code=(0xF6, 1, RET))  # or 1: nz


def test_ai_evasion_and_hazards_not_into_a_knockout(battle):
    player_has_a_backup(battle)
    for routine, move in (("AI_Smart_EvasionUp", "DOUBLE_TEAM"), ("AI_Smart_Spikes", "SPIKES")):
        harmless_player(battle)
        assert score(battle, routine, move) < 0x32, move
        deadly_player(battle)
        assert score(battle, routine, move) > 0x32, move
    # it gets them up first
    battle.write("wEnemyMonSpeed", b"\x01\0")
    assert score(battle, "AI_Smart_Spikes", "SPIKES") < 0x32


def test_ai_hazards_neutral_into_a_spinner(battle):
    player_has_a_backup(battle)
    harmless_player(battle)
    no_moves_but(battle, PLAYER, "RAPID_SPIN")
    assert score(battle, "AI_Smart_Spikes", "SPIKES") == 0x32


@pytest.mark.parametrize("own, players, status, wanted", [
    ("CHOICE_BAND", "NO_ITEM", 0, True), ("CHOICE_BAND", "CHOICE_SCARF", 0, False), ("CHOICE_BAND", "TOXIC_ORB", 0, False),
    ("FLAME_ORB", "NO_ITEM", 0, True), ("FLAME_ORB", "NO_ITEM", 0x40, False), ("CHOICE_BAND", "NO_ITEM", 0x40, True),
    ("LIFE_ORB", "NO_ITEM", 0, False)])
def test_ai_trick_considers_both_items(battle, own, players, status, wanted):
    battle.write("wEnemyMonItem", [item(own)])
    battle.write("wBattleMonItem", [item(players)])
    battle.write("wBattleMonStatus", [status])
    assert (score(battle, "AI_Smart_Trick", "TRICK") < 0x32) == wanted


def test_ai_faster_knockout_beats_healing_at_low_hp(battle):
    def tackle(speed):
        harmless_player(battle)
        no_moves_but(battle, ENEMY, "TACKLE", "RECOVER")
        set_hp(battle, "wBattleMon", 1, 400)
        set_hp(battle, "wEnemyMon", 50, 400)
        battle.write("wEnemyMonSpeed", speed.to_bytes(2, "big"))
        battle.write("wEnemyAIMoveScores", b"\x32" * 4)
        call_rom_routine(battle, "AI_Basic")
        return battle.read("wEnemyAIMoveScores")[0]
    assert (tackle(50), tackle(200)) == (0x32 - 3, 0x32 - 9)


def lasting(game, move):
    no_moves_but(game, ENEMY, move)
    call_rom_routine(game, "AI_LastTurn.Lasting", bc=0)
    return carry(game)


@pytest.mark.parametrize("move, immune_type", [
    ("TOXIC", "STEEL"), ("THUNDER_WAVE", "GROUND"), ("WILL_O_WISP", "FIRE"), ("LEECH_SEED", "GRASS")])
def test_ai_lasting_status_must_land(battle, move, immune_type):
    harmless_player(battle)
    assert lasting(battle, move)
    battle.write("wBattleMonType", bytes((type_id(immune_type),) * 2))
    assert not lasting(battle, move)


def test_ai_lasting_status_knows_serenity(battle):
    harmless_player(battle)
    battle.write("wBattleMonSpecies", [SPECIES["PIKACHU"]])
    assert lasting(battle, "TOXIC")
    give_ability(battle, "SerenityPokemon", SPECIES["PIKACHU"])
    assert not lasting(battle, "TOXIC")


def test_ai_does_not_count_on_rapid_spin_into_a_ghost(battle):
    harmless_player(battle)
    no_moves_but(battle, ENEMY, "RAPID_SPIN")

    def clears():
        call_rom_routine(battle, "AI_HazardRemoval.Remover", bc=0)
        return carry(battle)
    assert clears()
    battle.write("wBattleMonType", bytes((type_id("GHOST"),) * 2))
    assert not clears()


@pytest.mark.parametrize("move", ["HYPER_BEAM", "EXPLOSION"])
def test_ai_does_not_boost_into_a_single_big_hit(battle, move):
    deadly_player(battle)
    no_moves_but(battle, PLAYER, move)
    battle.write("wAIBoostMove", [0])
    call_rom_routine(battle, "ShouldAIBoost", hl=battle.symbol("wEnemyAIMoveScores")[1])
    assert not carry(battle)
    set_hp(battle, "wEnemyMon", 999, 999)
    call_rom_routine(battle, "ShouldAIBoost", hl=battle.symbol("wEnemyAIMoveScores")[1])
    assert carry(battle)


@pytest.mark.parametrize("routine, move", [
    ("AI_Smart_SwordsDance", "SWORDS_DANCE"), ("AI_Smart_DragonDance", "DRAGON_DANCE"),
    ("AI_Smart_MysticDance", "MYSTIC_DANCE")])
def test_ai_past_plus_two_stops_boosting_once_it_2hkos(battle, routine, move):
    """Past +2 a boost only keeps up with a boosting player, and never once its hits already 2HKO: more boosts
    only give the player time (Dragon Dance and Mystic Dance too). Against a physical attacker ShouldAIBoost
    leaves that 2HKO check to the move's own handler."""
    harmless_player(battle)
    no_moves_but(battle, PLAYER, "TACKLE")
    battle.write("wBattleMonAttack", b"\0\x64")
    battle.write("wBattleMonSpclAtk", b"\0\x0a")
    set_hp(battle, "wEnemyMon", 999, 999)
    no_moves_but(battle, ENEMY, move, "SEISMIC_TOSS")
    for stat in ("wEnemyAtkLevel", "wEnemySAtkLevel", "wPlayerAtkLevel", "wPlayerSAtkLevel"):
        battle.write(stat, [9])  # +2
    set_hp(battle, "wBattleMon", 400, 400)
    assert score(battle, routine, move) < 0x32
    set_hp(battle, "wBattleMon", 100, 400)
    assert score(battle, routine, move) > 0x32


@pytest.mark.parametrize("move, block, picked", [
    ("AGILITY", None, True), ("AGILITY", "taunt", False), ("AGILITY", "vest", False), ("AGILITY", "contrary", False),
    ("FLAME_CHARGE", None, True), ("FLAME_CHARGE", "taunt", True), ("FLAME_CHARGE", "contrary", False)])
def test_ai_speed_boost_before_a_ko_must_work(battle, move, block, picked):
    harmless_player(battle)
    no_moves_but(battle, ENEMY, "TACKLE", move)
    set_hp(battle, "wBattleMon", 1, 400)
    # (its stats are worked out again from the unmodified ones)
    battle.write("wEnemyStats", b"\0\x64" * 5)
    battle.write("wEnemyMonSpeed", b"\0\x64")
    battle.write("wBattleMonSpeed", b"\0\x78")
    battle.write("wEnemyAIMoveScores", b"\x32" * 4)
    if block == "taunt":
        battle.write("wEnemyTauntCount", [2])
    elif block == "vest":
        battle.write("wEnemyMonItem", [item("ASSAULT_VEST")])
    elif block == "contrary":
        battle.write("wEnemyMonSpecies", [SPECIES["PIKACHU"]])
        give_ability(battle, "ContraryPokemon", SPECIES["PIKACHU"])
    call_rom_routine(battle, "AI_UseSpeedBoostBeforeKO")
    assert (battle.read("wEnemyAIMoveScores", 2)[1] == 0xE0) == picked


@pytest.mark.parametrize("hp, attack_level, held, wanted", [
    (400, 7, "NO_ITEM", True), (400, 11, "NO_ITEM", True), (1, 7, "NO_ITEM", False), (400, 7, "CHOICE_BAND", False)])
def test_ai_screens_need_a_safe_turn(battle, hp, attack_level, held, wanted):
    harmless_player(battle)
    no_moves_but(battle, PLAYER, "TACKLE")
    battle.write("wBattleMonAttack", b"\0\x64")
    battle.write("wBattleMonSpclAtk", b"\0\x0a")
    battle.write("wEnemyAtkLevel", [attack_level])
    battle.write("wEnemyMonItem", [item(held)])
    set_hp(battle, "wEnemyMon", hp, 400)
    assert (score(battle, "AI_Smart_Reflect", "REFLECT") < 0x32) == wanted


@pytest.mark.parametrize("move, players_speed, picked", [
    ("SHELL_SMASH", 180, True), ("FURY_DRIVE", 180, True), ("MYSTIC_DANCE", 120, True), ("MYSTIC_DANCE", 180, False)])
def test_ai_other_speed_boosts_before_a_ko(battle, move, players_speed, picked):
    harmless_player(battle)
    no_moves_but(battle, ENEMY, "TACKLE", move)
    set_hp(battle, "wBattleMon", 1, 400)
    battle.write("wEnemyStats", b"\0\x64" * 5)
    battle.write("wEnemyMonSpeed", b"\0\x64")
    battle.write("wBattleMonSpeed", bytes((0, players_speed)))
    battle.write("wEnemyAIMoveScores", b"\x32" * 4)
    call_rom_routine(battle, "AI_UseSpeedBoostBeforeKO")
    assert (battle.read("wEnemyAIMoveScores", 2)[1] == 0xE0) == picked


def test_sim_knows_shell_smash(battle):
    effect = const_value("constants/move_effect_constants.asm", "EFFECT_FURY_DRIVE")
    call_rom_routine(battle, "MSim_BoostEntry", bc=effect)
    assert carry(battle)
    bank = battle.symbol("MSim_BoostEntry")[0]
    hl = battle.gb.register_file.HL
    assert [battle.gb.memory[bank, hl + i] for i in range(5)] == [2, 0xFF, 2, 2, 0xFF]


def plan_smart_switch(game):
    """AI_PlanSwitch after AI_Smart_Switch asked for a switch: is it made?"""
    give_ot_backup(game, True)
    stub(game, "IsEnemyTrapped", "IsEnemyStayInMon", code=(XOR_A, RET))
    stub(game, "AI_PivotInsteadOfSwitch", "AI_FindTeleportSlot", code=(XOR_A, RET))
    stub(game, "AI_MatchupPick", code=(0x06, 1, RET))  # ld b, 1: the mon in slot 1 wins
    game.write("wMSimBestIndex", b"\x01")
    game.write("wBattleMode", b"\x02")
    game.write("wEnemyIsSwitching", b"\x01")
    call_rom_routine(game, "AI_PlanSwitch")
    return game.read("wAITeleportPlan")[0] == const_value("constants/battle_constants.asm", "AI_TELEPORT_PLAN_SWITCH")


@pytest.mark.parametrize("wins_vs, switches", [(None, True), ("another", True), ("this", False)])
def test_ai_smart_switch_stays_in_with_a_winning_move(battle, wins_vs, switches):
    battle.write("wAISwitchedTo", [0xFF])
    mon = battle.read_raw("wBattleMonSpecies", 1)[0]
    battle.write_raw("wMSimMoveWinsVs", bytes(({None: 0, "another": mon ^ 1, "this": mon}[wins_vs],)))
    assert plan_smart_switch(battle) == switches


@pytest.mark.parametrize("came_from, switches", [(1, False), (2, True)])
def test_ai_smart_switch_does_not_go_back_and_forth(battle, came_from, switches):
    battle.write("wMSimMoveWinsVs", [0])
    battle.write("wAISwitchedTo", [0])
    battle.write_raw("wAISwitchedVs", battle.read_raw("wBattleMonSpecies", 1))
    battle.write("wAISwitchedFrom", [came_from])
    assert plan_smart_switch(battle) == switches


def test_ai_switch_marks_the_new_mon(battle):
    stub(battle, "PursuitSwitch", "PrintText", "RegeneratorShowEnemy", "NewEnemyMonStatus", "ResetEnemyStatLevels",
         "EnemySwitch", "ResetBattleParticipants", code=(XOR_A, RET))
    battle.write("wMSimJustSwitched", [0])
    call_rom_routine(battle, "AI_Switch")
    assert battle.read("wMSimJustSwitched") == b"\x01"


def test_ai_matchup_switch_leaves_the_mark_to_the_switch(battle):
    # Its plan can still be called off (AI_SwitchBackLoop, a pivot move).
    give_ot_backup(battle, True)
    battle.write("wBattleMode", b"\x02")
    battle.write("wMSimJustSwitched", [0])
    battle.write("wMSimMoveWinsVs", [0])
    battle.write("wMSimBestIndex", [1])
    battle.write("wMSimBestTaken", [0])
    stub(battle, "MSim_SetupActiveCached", "MSim_RunBest", "MSim_SlowPivot", "MSim_FindBest",
         "MSim_SacrificeForWinner", "MSim_EagerSwitch", "AI_SwitchStayChance", code=(XOR_A, RET))
    call_rom_routine(battle, "AI_MatchupSwitch")
    assert carry(battle) and battle.read("wEnemySwitchMonIndex") == b"\x02"
    assert battle.read("wMSimJustSwitched") == b"\0"


def test_ai_fallback_picker_keeps_the_active_types(battle):
    give_ot_backup(battle, True)
    battle.write("wOTPartySpecies", [PLAIN, SPECIES["PIKACHU"]])
    stub(battle, "AI_MatchupPick", code=(0x06, 0xFF, RET))  # ld b, $ff
    battle.write("wEnemyMonType", bytes((type_id("GHOST"), type_id("DARK"))))
    call_rom_routine(battle, "FindForcedReplacementInOTParty")
    assert battle.read("wEnemyMonType", 2) == bytes((type_id("GHOST"), type_id("DARK")))


@pytest.mark.parametrize("move, counts", [("SURF", True), ("TOXIC", False)])
def test_ai_fallback_picker_wants_attacks(battle, move, counts):
    weak_to = {"SURF": "FIRE", "TOXIC": "GRASS"}[move]
    battle.write("wBattleMonType", bytes((type_id(weak_to),) * 2))
    battle.write("wOTPartyMon1Moves", [move_id(move), 0, 0, 0])
    battle.write("wEnemyEffectivenessVsPlayerMons", [0])
    call_rom_routine(battle, "LookUpTheEffectivenessOfEveryEnemyMove", bc=0)
    assert bool(battle.read("wEnemyEffectivenessVsPlayerMons")[0] & 1) == counts


@pytest.mark.parametrize("move, switches", [("SPLASH", True), ("SURF", False)])
def test_ai_switches_out_of_a_locked_status_move(battle, move, switches):
    harmless_player(battle)
    battle.write("wBattleMonType", bytes((type_id("NORMAL"),) * 2))
    give_ot_backup(battle, True)
    stub(battle, "IsEnemyTrapped", "IsEnemyStayInMon", "AI_LockedMoveWalled", code=(XOR_A, RET))
    no_moves_but(battle, ENEMY, move)
    battle.write("wCurEnemyMove", [move_id(move)])
    battle.write("wCurEnemyMoveNum", [0])
    battle.write("wEnemyIsSwitching", [0])
    battle.write("wEnemySubStatus5", bytes((1 << const_value(BATTLE, "SUBSTATUS_ENCORED"),)))
    call_rom_routine(battle, "AI_Smart_Switch")
    assert bool(battle.read("wEnemyIsSwitching")[0]) == switches


@pytest.mark.parametrize("hp, found", [(0, 0xFF), (10, 0xFF), (11, 1), (80, 1)])
def test_ai_expects_a_healthy_switch_in(battle, hp, found):
    battle.write("wPartyCount", [2])
    battle.write("wCurBattleMon", [0])
    battle.write("wAIPlayerSeenMons", [0b11])
    battle.write("wPartySpecies", [PLAIN, PLAIN])
    battle.write("wPartyMon2HP", bytes((0, hp, 0, 80)))
    battle.write("wAIPredictMoves", [1])
    no_moves_but(battle, ENEMY, "TACKLE")
    battle.write("hBattleTurn", [1])
    call_rom_routine(battle, "AI_FindSwitchIn")
    assert battle.gb.register_file.E == found


def plan_smart_switch(game):
    """AI_PlanSwitch after AI_Smart_Switch asked for a switch: is it made?"""
    give_ot_backup(game, True)
    stub(game, "IsEnemyTrapped", "IsEnemyStayInMon", code=(XOR_A, RET))
    stub(game, "AI_PivotInsteadOfSwitch", "AI_FindTeleportSlot", code=(XOR_A, RET))
    stub(game, "AI_MatchupPick", code=(0x06, 1, RET))  # ld b, 1: the mon in slot 1 wins
    game.write("wMSimBestIndex", b"\x01")
    game.write("wBattleMode", b"\x02")
    game.write("wEnemyIsSwitching", b"\x01")
    call_rom_routine(game, "AI_PlanSwitch")
    return game.read("wAITeleportPlan")[0] == const_value("constants/battle_constants.asm", "AI_TELEPORT_PLAN_SWITCH")


@pytest.mark.parametrize("wins_vs, switches", [(None, True), ("another", True), ("this", False)])
def test_ai_smart_switch_stays_in_with_a_winning_move(battle, wins_vs, switches):
    battle.write("wAISwitchedTo", [0xFF])
    mon = battle.read_raw("wBattleMonSpecies", 1)[0]
    battle.write_raw("wMSimMoveWinsVs", bytes(({None: 0, "another": mon ^ 1, "this": mon}[wins_vs],)))
    assert plan_smart_switch(battle) == switches


@pytest.mark.parametrize("came_from, switches", [(1, False), (2, True)])
def test_ai_smart_switch_does_not_go_back_and_forth(battle, came_from, switches):
    battle.write("wMSimMoveWinsVs", [0])
    battle.write("wAISwitchedTo", [0])
    battle.write_raw("wAISwitchedVs", battle.read_raw("wBattleMonSpecies", 1))
    battle.write("wAISwitchedFrom", [came_from])
    assert plan_smart_switch(battle) == switches


def test_ai_switch_marks_the_new_mon(battle):
    stub(battle, "PursuitSwitch", "PrintText", "RegeneratorShowEnemy", "NewEnemyMonStatus", "ResetEnemyStatLevels",
         "EnemySwitch", "ResetBattleParticipants", code=(XOR_A, RET))
    battle.write("wMSimJustSwitched", [0])
    call_rom_routine(battle, "AI_Switch")
    assert battle.read("wMSimJustSwitched") == b"\x01"


def test_ai_matchup_switch_leaves_the_mark_to_the_switch(battle):
    # Its plan can still be called off (AI_SwitchBackLoop, a pivot move).
    give_ot_backup(battle, True)
    battle.write("wBattleMode", b"\x02")
    battle.write("wMSimJustSwitched", [0])
    battle.write("wMSimMoveWinsVs", [0])
    battle.write("wMSimBestIndex", [1])
    battle.write("wMSimBestTaken", [0])
    stub(battle, "MSim_SetupActiveCached", "MSim_RunBest", "MSim_SlowPivot", "MSim_FindBest",
         "MSim_SacrificeForWinner", "MSim_EagerSwitch", "AI_SwitchStayChance", code=(XOR_A, RET))
    call_rom_routine(battle, "AI_MatchupSwitch")
    assert carry(battle) and battle.read("wEnemySwitchMonIndex") == b"\x02"
    assert battle.read("wMSimJustSwitched") == b"\0"


def test_ai_fallback_picker_keeps_the_active_types(battle):
    give_ot_backup(battle, True)
    battle.write("wOTPartySpecies", [PLAIN, SPECIES["PIKACHU"]])
    stub(battle, "AI_MatchupPick", code=(0x06, 0xFF, RET))  # ld b, $ff
    battle.write("wEnemyMonType", bytes((type_id("GHOST"), type_id("DARK"))))
    call_rom_routine(battle, "FindForcedReplacementInOTParty")
    assert battle.read("wEnemyMonType", 2) == bytes((type_id("GHOST"), type_id("DARK")))


@pytest.mark.parametrize("move, counts", [("SURF", True), ("TOXIC", False)])
def test_ai_fallback_picker_wants_attacks(battle, move, counts):
    weak_to = {"SURF": "FIRE", "TOXIC": "GRASS"}[move]
    battle.write("wBattleMonType", bytes((type_id(weak_to),) * 2))
    battle.write("wOTPartyMon1Moves", [move_id(move), 0, 0, 0])
    battle.write("wEnemyEffectivenessVsPlayerMons", [0])
    call_rom_routine(battle, "LookUpTheEffectivenessOfEveryEnemyMove", bc=0)
    assert bool(battle.read("wEnemyEffectivenessVsPlayerMons")[0] & 1) == counts


@pytest.mark.parametrize("move, switches", [("SPLASH", True), ("SURF", False)])
def test_ai_switches_out_of_a_locked_status_move(battle, move, switches):
    harmless_player(battle)
    battle.write("wBattleMonType", bytes((type_id("NORMAL"),) * 2))
    give_ot_backup(battle, True)
    stub(battle, "IsEnemyTrapped", "IsEnemyStayInMon", "AI_LockedMoveWalled", code=(XOR_A, RET))
    no_moves_but(battle, ENEMY, move)
    battle.write("wCurEnemyMove", [move_id(move)])
    battle.write("wCurEnemyMoveNum", [0])
    battle.write("wEnemyIsSwitching", [0])
    battle.write("wEnemySubStatus5", bytes((1 << const_value(BATTLE, "SUBSTATUS_ENCORED"),)))
    call_rom_routine(battle, "AI_Smart_Switch")
    assert bool(battle.read("wEnemyIsSwitching")[0]) == switches


@pytest.mark.parametrize("hp, found", [(0, 0xFF), (10, 0xFF), (11, 1), (80, 1)])
def test_ai_expects_a_healthy_switch_in(battle, hp, found):
    battle.write("wPartyCount", [2])
    battle.write("wCurBattleMon", [0])
    battle.write("wAIPlayerSeenMons", [0b11])
    battle.write("wPartySpecies", [PLAIN, PLAIN])
    battle.write("wPartyMon2HP", bytes((0, hp, 0, 80)))
    battle.write("wAIPredictMoves", [1])
    no_moves_but(battle, ENEMY, "TACKLE")
    battle.write("hBattleTurn", [1])
    call_rom_routine(battle, "AI_FindSwitchIn")
    assert battle.gb.register_file.E == found


@pytest.mark.parametrize("just_switched", [0, 1])
@pytest.mark.parametrize("why, switches_out", [("loses to a winner", True), ("more damage", False)])
def test_ai_matchup_switch_right_after_a_switch(battle, just_switched, why, switches_out):
    """D1 (docs/battle_audit.md): a mon the AI just switched in doesn't always stay a turn. It goes out again when it
    loses the 1-on-1 and another mon wins (MSim_FindBest's winner, wMSimBestIndex), but not only to do more damage
    (wMSimDealtIndex: no back-and-forth); a mon that's been in a while switches either way. The mark lasts one call."""
    give_ot_backup(battle, True)
    battle.write("wBattleMode", b"\x02")
    battle.write("wMSimJustSwitched", [just_switched])
    battle.write("wMSimMoveWinsVs", [0])
    if why == "loses to a winner":
        battle.write("wMSimBestIndex", [1])
        battle.write("wMSimBestTaken", [0])
    else:
        battle.write("wMSimBestIndex", [0xFF])
        battle.write("wMSimDealtIndex", [1])
        battle.write("wMSimBestDealt", [0xFF])
    stub(battle, "MSim_SetupActiveCached", "MSim_RunBest", "MSim_PlayerDealtShare", "MSim_PlayerLeftShare",
         "MSim_SlowPivot", "MSim_FindBest", "MSim_SacrificeForWinner", "MSim_EagerSwitch", "MSim_ActiveRegenerates",
         "MSim_TeamBalance", "AI_SwitchStayChance", code=(XOR_A, RET))
    stub(battle, "MSim_AnswerKept", code=(0xA7, RET))  # and a: no carry, the mon to switch to kept
    call_rom_routine(battle, "AI_MatchupSwitch")
    switches = switches_out or not just_switched
    assert bool(carry(battle)) == switches
    if switches:
        assert battle.read("wEnemySwitchMonIndex") == b"\x02"
    assert battle.read("wMSimJustSwitched") == b"\0"


def tie_near_best(battle, scores, near, seed, gambles=0, dealt=(100,) * 4):
    """MSim_TieNearBest on these scores, with the slots in near (bit 0: slot 0) near the best damage,
    those in gambles winning if they hit, and each slot's share dealt."""
    battle.write_raw("wEnemyAIMoveScores", bytes(scores))
    battle.write_raw("wMSimSlotGamble", bytes((gambles,)))
    battle.write_raw("wMSimSlotDealt", bytes(dealt))
    battle.write_raw("wMSimBestDealt", bytes((max(dealt),)))
    battle.write_raw("hRandomState", seed.to_bytes(4, "little"))
    call_rom_routine(battle, "MSim_TieNearBest", de=near)
    assert battle.gb.register_file.E == near
    return list(battle.read_raw("wEnemyAIMoveScores", 4))


def seeds(count):
    return (n * 0x9E3779B1 & 0xFFFFFFFF for n in range(1, count + 1))


def test_near_best_attack_one_point_behind_sometimes_ties(battle):
    """Among attacks near the best damage, one a point behind the lowest of their scores drops to it
    about 1 time in 4; the lowest, moves further behind and moves outside the band never change."""
    nudged = [0, 0]
    for seed in seeds(200):
        after = tie_near_best(battle, (3, 4, 4, 4), 0b0111, seed)
        assert after[0] == 3 and after[3] == 4  # (slot 3 isn't near the best damage)
        for slot in (1, 2):
            assert after[slot] in (3, 4)
            nudged[slot - 1] += after[slot] == 3
    for count in nudged:
        assert 25 <= count <= 75, nudged  # 1 in 4 of 200: about 50


def test_near_best_tie_skips_wider_gaps_and_only_counts_the_band(battle):
    for seed in seeds(40):
        assert tie_near_best(battle, (7, 9, 8, 8), 0b0011, seed) == [7, 9, 8, 8]
        # the band's lowest is 5 (slot 0's 1 is outside it): only slot 2 can drop
        after = tie_near_best(battle, (1, 5, 6, 2), 0b0110, seed)
        assert after[0] == 1 and after[1] == 5 and after[2] in (5, 6) and after[3] == 2
        # a move that only wins if it hits isn't near-equal damage: no tie
        assert tie_near_best(battle, (1, 2, 80, 80), 0b0011, seed, gambles=0b0001) == [1, 2, 80, 80]
        assert tie_near_best(battle, (1, 2, 80, 80), 0b0011, seed, gambles=0b0100) in ([1, 2, 80, 80], [1, 1, 80, 80])


def test_near_best_tie_needs_seven_eighths_of_the_most_damage(battle):
    """Against a mon low on HP a knock-out and a hit that does next to nothing can both be within
    MSIM_NEAR_DEALT of its max HP: only attacks taking 7/8 of the most off can tie."""
    ties = 0
    for seed in seeds(80):
        assert tie_near_best(battle, (1, 2, 80, 80), 0b0011, seed, dealt=(12, 0, 0, 0)) == [1, 2, 80, 80]
        assert tie_near_best(battle, (1, 2, 80, 80), 0b0011, seed, dealt=(100, 87, 0, 0)) == [1, 2, 80, 80]
        after = tie_near_best(battle, (1, 2, 80, 80), 0b0011, seed, dealt=(100, 88, 0, 0))
        assert after in ([1, 2, 80, 80], [1, 1, 80, 80])
        ties += after[1] == 1
    assert 5 <= ties <= 35, ties  # 1 in 4 of 80: about 20
