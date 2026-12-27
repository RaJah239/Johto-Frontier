"""The battle audit (docs/battle_audit.md): the engine's rules against the AI's copies."""

import itertools

import pytest

from battle_lab import ENEMY, PLAYER, STATUS, Lab, Mon, base_battle, battle_const, constants, item_id
from harness import MOVES, SPECIES, Game

PLAIN = Mon("MAGIKARP", "TACKLE")


@pytest.fixture(scope="module")
def state():
    return base_battle()


@pytest.fixture(scope="module")
def shared(state):
    with Game() as game:
        yield Lab(game, state)


@pytest.fixture
def lab(shared):
    """One emulator for the module: ROM patches are undone after each test."""
    yield shared
    shared.unpatch()


# Speed abilities

WEATHER_SPEED = {"SwiftSwim": "WEATHER_RAIN", "Chlorophyll": "WEATHER_SUN", "SandRush": "WEATHER_SANDSTORM",
                 "SlushRush": "WEATHER_SNOW"}


def give_weather_speed(lab, ability, species):
    """The engine's list and the AI's copy."""
    for label in (f"{ability}Pokemon", f"{ability}Pokemon_AI"):
        lab.ability(label, *([species] if species else []))


def speeds(lab, player, enemy, **fields):
    lab.setup([Mon("PIKACHU", "TACKLE")], [Mon("MAGIKARP", "TACKLE")],
              wBattleMonSpeed=player.to_bytes(2, "big"), wEnemyMonSpeed=enemy.to_bytes(2, "big"),
              wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", **fields)


@pytest.mark.parametrize("ability", WEATHER_SPEED)
@pytest.mark.parametrize("holder", ["PIKACHU", "MAGIKARP"])
def test_weather_speed_abilities_double_speed(lab, ability, holder):
    # Twice its Speed, no more: it's still slower than a mon over twice as fast.
    give_weather_speed(lab, ability, holder)
    weather = battle_const(WEATHER_SPEED[ability])
    for own, foe, active, trick_room in itertools.product((100,), (90, 150, 199, 201, 250), (True, False), (0, 3)):
        player, enemy = (own, foe) if holder == "PIKACHU" else (foe, own)
        speeds(lab, player, enemy, wBattleWeather=weather if active else 0, wTrickRoomCount=trick_room)
        holder_first = (own * (2 if active else 1) > foe) != bool(trick_room)
        want = holder_first if holder == "PIKACHU" else not holder_first
        lab.run("DetermineMoveOrder")
        assert lab.carry() == want, ("engine", foe, active, trick_room)  # carry: the player is first
        lab.run("DoesAIOutSpeedPlayer")
        assert lab.carry() == (not want), ("AI", foe, active, trick_room)


def test_both_weather_speed_abilities_and_stages(lab):
    # Both doubled: plain comparison. Paralysis and stages are in the stat already, doubling adds to them.
    give_weather_speed(lab, "SwiftSwim", "PIKACHU")
    rain = battle_const("WEATHER_RAIN")
    for player, enemy, status, level in ((40, 79, "PAR", 7), (40, 81, "PAR", 7), (50, 90, None, 5), (50, 110, None, 5)):
        speeds(lab, player, enemy, wBattleWeather=rain, wBattleMonStatus=STATUS[status], wPlayerSpdLevel=level)
        lab.run("DetermineMoveOrder")
        assert lab.carry() == (2 * player > enemy)
        lab.run("DoesAIOutSpeedPlayer")
        assert lab.carry() == (2 * player < enemy)


def test_a_failed_quick_draw_keeps_the_doubled_speed(lab):
    lab.ability("QuickDrawPokemon", "PIKACHU")
    give_weather_speed(lab, "SwiftSwim", "PIKACHU")
    lab.patch("BattleRandom", b"\x3e\xff\xc9")  # ld a, $ff / ret: never the 1/3 chance
    speeds(lab, 100, 150, wBattleWeather=battle_const("WEATHER_RAIN"))
    lab.run("DetermineMoveOrder")
    assert lab.carry()


@pytest.mark.parametrize("enemy_speed, first", [(60, True), (40, False)])
def test_ai_rain_dance_before_a_ko_only_if_swift_swim_makes_it_faster(lab, enemy_speed, first):
    give_weather_speed(lab, "SwiftSwim", "MAGIKARP")
    lab.setup([Mon("PIKACHU", "SPLASH", hp=0.01)], [Mon("MAGIKARP", "TACKLE", "RAIN_DANCE")],
              wBattleMonSpeed=(100).to_bytes(2, "big"), wEnemyMonSpeed=enemy_speed.to_bytes(2, "big"),
              wEnemyAIMoveScores=b"\x32" * 4)
    lab.run("AI_UseSpeedBoostBeforeKO")
    assert (lab.game.read_raw("wEnemyAIMoveScores", 2)[1] == 0xE0) == first


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("weather, shown", [("WEATHER_RAIN", 246), ("WEATHER_SUN", 123)])
def test_info_tab_shows_the_doubled_speed(lab, side, weather, shown):
    give_weather_speed(lab, "SwiftSwim", ("PIKACHU", "MAGIKARP")[side])
    speeds(lab, *((123, 77) if side == PLAYER else (77, 123)), wBattleWeather=battle_const(weather))
    lab.run("StatsInfoBox")
    bank, tilemap = lab.game.symbol("wTilemap")
    row = tilemap + 20 * 11 + (5 if side == PLAYER else 15)
    tiles = lab.game.gb.memory[bank, row:row + 4]
    assert int("".join(str(t - 0xF6) for t in tiles if 0xF6 <= t <= 0xFF)) == shown


# Status moves: does the engine's move do anything, and does the AI know?

def bit(name):
    return 1 << battle_const(name)


STATUS_MOVES = ("STUN_SPORE THUNDER_WAVE HYPNOSIS SING LOVELY_KISS SLEEP_POWDER SPORE TOXIC POISONPOWDER WILL_O_WISP "
                "CONFUSE_RAY GROWL CHARM LEER SCREECH SMOKESCREEN SCARY_FACE STRING_SHOT LEECH_SEED TAUNT PAIN_SPLIT").split()
TARGETS = ("PIKACHU", "CHIKORITA", "GENGAR", "STEELIX", "CHARIZARD", "SNORLAX", "UMBREON", "METAGROSS", "TOGEKISS")
FIELD = {
    "plain": {},
    "substitute": dict(wPlayerSubStatus4=bit("SUBSTATUS_SUBSTITUTE"), wPlayerSubstituteHP=30),
    "safeguard": dict(wPlayerScreens=bit("SCREENS_SAFEGUARD"), wPlayerSafeguardCount=3),
    "mist": dict(wPlayerScreens=bit("SCREENS_MIST")),
    "poisoned": dict(wBattleMonStatus=8),
    "asleep": dict(wBattleMonStatus=3),
    "confused": dict(wPlayerSubStatus3=bit("SUBSTATUS_CONFUSED"), wPlayerConfuseCount=3),
    "seeded": dict(wPlayerSubStatus4=bit("SUBSTATUS_LEECH_SEED")),
    "sun": dict(wBattleWeather=battle_const("WEATHER_SUN"), wWeatherCount=4),
    "rain": dict(wBattleWeather=battle_const("WEATHER_RAIN"), wWeatherCount=4),
    "identified": dict(wPlayerSubStatus1=bit("SUBSTATUS_IDENTIFIED")),
    "taunted": dict(wPlayerTauntCount=3),
    "lowest stats": dict(wPlayerStatLevels=bytes([1] * 7)),
}
PLAYER_ABILITIES = ("Serenity", "LeafGuard", "Overcoat", "MagicBounce", "Oblivious", "Resilience", "Ultimate", "Contrary",
                    "Grounded", "Immunity", "FlameWard", "Levitate")
ENEMY_ABILITIES = ("Infiltrator", "MoldBreaker")


def status_case(lab, move, target, field):
    lab.setup([Mon(target, "TACKLE", "SPLASH")], [Mon("GARDEVOIR", move, "TACKLE", hp=0.5)], wCurPlayerMove="TACKLE",
              wLastPlayerMove="TACKLE", wLastPlayerCounterMove="TACKLE", **FIELD[field])


def status_differences(lab, move, cases):
    """[(case, what the engine did)] wherever the AI's verdict isn't the engine's."""
    out = []
    for target, field in cases:
        status_case(lab, move, target, field)
        changed = lab.enemy_uses(move)
        # Contrary: a raised stat is no use either; Magic Bounce: it lands on the enemy instead
        before, after = changed.get("wPlayerStatLevels", (b"", b""))
        works = any(name.startswith(("wPlayer", "wBattleMon")) for name in changed) and not any(a > b for b, a in zip(before, after))
        status_case(lab, move, target, field)
        lab.game.write_raw("wEnemyAIMoveScores", b"\x14" * 4)
        lab.run("AI_DismissImmuneMoves")
        dismissed = lab.game.read_raw("wEnemyAIMoveScores", 1)[0] == 0xFE
        if works == dismissed:
            out.append((target, field, changed))
    return out


@pytest.mark.parametrize("move", STATUS_MOVES)
def test_ai_knows_when_a_status_move_fails(lab, move):
    lab.silence()
    assert status_differences(lab, move, itertools.product(TARGETS, FIELD)) == []


@pytest.mark.parametrize("ability", PLAYER_ABILITIES)
def test_ai_knows_which_abilities_stop_a_status_move(lab, ability):
    lab.silence()
    out = {}
    for gas, breaker in ((0, False), (1, False), (0, True)):
        lab.ability(f"{ability}Pokemon", "SNORLAX")
        if breaker:
            lab.ability("MoldBreakerPokemon", "GARDEVOIR")
        FIELD["gas"] = dict(wNeutralizingGas=gas)
        FIELD["gas, sun"] = dict(wNeutralizingGas=gas, **FIELD["sun"])
        for move in STATUS_MOVES:
            diff = status_differences(lab, move, [("SNORLAX", "gas"), ("SNORLAX", "gas, sun")])
            if diff:
                out[gas, breaker, move] = diff
    assert out == {}


def test_ai_knows_infiltrator_gets_a_status_move_through(lab):
    lab.silence()
    lab.ability("InfiltratorPokemon", "GARDEVOIR")
    out = {move: status_differences(lab, move, [("SNORLAX", f) for f in ("substitute", "safeguard", "mist")])
           for move in STATUS_MOVES}
    assert {move: diff for move, diff in out.items() if diff} == {}


def basic_score(lab, move, target, **fields):
    """AI_Basic's change to the score of the enemy's only move."""
    lab.setup([Mon(target, "TACKLE")], [Mon("GARDEVOIR", move)], **fields)
    lab.game.write_raw("wEnemyAIMoveScores", b"\x14" * 4)
    lab.run("AI_Basic")
    return lab.game.read_raw("wEnemyAIMoveScores", 1)[0] - 20


@pytest.mark.parametrize("ability, move", [("Levitate", "SPIKES"), ("Immunity", "TOXIC_SPIKES"), ("Waterproof", "RAIN_DANCE"),
                                           ("FlameWard", "SUNNY_DAY")])
def test_ai_field_moves_ignore_the_players_type_immunity_ability(lab, ability, move):
    lab.ability(f"{ability}Pokemon", "SNORLAX")
    assert basic_score(lab, move, "SNORLAX") == 0


@pytest.mark.parametrize("move, field, blocked", [
    ("SLEEP_POWDER", "plain", True), ("HYPNOSIS", "plain", False), ("HYPNOSIS", "safeguard", True), ("LEECH_SEED", "plain", True),
    ("GROWL", "mist", True), ("GROWL", "plain", False), ("TOXIC", "plain", False), ("TOXIC", "substitute", True)])
def test_ai_basic_and_the_simulation_use_the_same_check(lab, move, field, blocked):
    # Chikorita is a Grass type
    assert (basic_score(lab, move, "CHIKORITA", **FIELD[field]) > 0) == blocked
    if move == "GROWL":
        return  # (not a first-turn status)
    lab.setup([Mon("CHIKORITA", "TACKLE")], [Mon("GARDEVOIR", move)], **FIELD[field])
    lab.game.write("wCurEnemyMove", [MOVES[move]])
    lab.run("EnemyMoveSlotHasNoEffect", bc=0)  # (loads the move)
    lab.run("MSim_T1Inflict", bc=lab.game.read_raw("wEnemyMoveStruct", 2)[1])
    assert (lab.game.gb.register_file.A == 0) == blocked


def test_simulation_sleeps_a_mon_the_moves_type_cant_hit(lab):
    # Hypnosis works on a Dark type, Sing on a Ghost: sleep has no type check
    for move, target in (("HYPNOSIS", "UMBREON"), ("SING", "GENGAR")):
        lab.setup([Mon(target, "TACKLE")], [Mon("GARDEVOIR", move)])
        lab.run("EnemyMoveSlotHasNoEffect", bc=0)
        lab.run("MSim_T1Inflict", bc=lab.game.read_raw("wEnemyMoveStruct", 2)[1])
        assert lab.game.gb.register_file.A != 0, move


def smart_change(lab, routine, player, enemy, **fields):
    """A smart layer routine's change to the score of the enemy's first move (loaded)."""
    lab.setup([player], [enemy], **fields)
    lab.game.write_raw("wEnemyAIMoveScores", b"\x50" * 4)
    lab.run("EnemyMoveSlotHasNoEffect", bc=0)  # (loads the move)
    lab.run(routine, hl=lab.game.symbol("wEnemyAIMoveScores")[1], turn=ENEMY)
    return lab.game.read_raw("wEnemyAIMoveScores", 1)[0] - 0x50


@pytest.mark.parametrize("move, worth", [
    ("SPORE", True), ("POISONPOWDER", True), ("BARRIER", True), ("MYSTIC_DANCE", True), ("AGILITY", True), ("SPIKES", True),
    ("STICKY_WEB", True), ("SUBSTITUTE", True), ("HEALING_LIGHT", True), ("RECOVER", True), ("SPLASH", False)])
def test_ai_taunts_players_with_a_status_move_worth_stopping(lab, move, worth):
    change = smart_change(lab, "AI_Smart_Taunt", Mon("CHANSEY", "TACKLE", move), Mon("UMBREON", "TAUNT"),
                          wLastPlayerMove="TACKLE")
    assert (change < 0) == worth


@pytest.mark.parametrize("routine, screen, attacker", [
    ("AI_Smart_LightScreen", "LIGHT_SCREEN", "MACHAMP"), ("AI_Smart_Reflect", "REFLECT", "ALAKAZAM")])
def test_ai_light_clay_doesnt_pick_the_wrong_screen(lab, routine, screen, attacker):
    enemy = Mon("BLISSEY", screen, item="LIGHT_CLAY")  # slower: the clay gives its screens priority
    assert smart_change(lab, routine, Mon(attacker, "TACKLE"), enemy) >= 0


@pytest.mark.parametrize("ability, routine, move", [
    ("Guts", "AI_Smart_Burn", "WILL_O_WISP"), ("Guts", "AI_Smart_Toxic", "TOXIC"), ("PoisonHeal", "AI_Smart_Toxic", "TOXIC")])
def test_ai_gives_no_status_that_helps_the_player(lab, ability, routine, move):
    player, enemy = Mon("MACHAMP", "TACKLE"), Mon("UMBREON", move)
    assert smart_change(lab, routine, player, enemy) < 0
    lab.ability(f"{ability}Pokemon", "MACHAMP")
    assert smart_change(lab, routine, player, enemy) > 0


@pytest.mark.parametrize("fields, item, found", [
    ({}, None, True), (dict(wEnemyTauntCount=2), None, False), ({}, "ASSAULT_VEST", False)])
def test_ai_plans_teleport_only_when_it_can_use_it(lab, fields, item, found):
    lab.setup([PLAIN], [Mon("ALAKAZAM", "PSYCHIC_M", "TELEPORT", item=item), Mon("SNORLAX", "TACKLE")], **fields)
    lab.run("AI_FindTeleportSlot")
    assert lab.carry() == found


# Damage: the engine's hit against the simulation's estimate

LOWEST_ROLL, HIGHEST_ROLL = 0xB3, 0xFF  # what BattleRandom returns: 85% and 100%, no added effect


def engine_damage(lab, attacker, defender, side, roll, **fields):
    """HP the defender loses to the attacker's first move."""
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    foe, name = ("wEnemyMon", "wCurPlayerMove") if side == PLAYER else ("wBattleMon", "wCurEnemyMove")
    lab.setup(*teams, **{**fields, name: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    crit = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0xAF, 0xEA, crit & 0xFF, crit >> 8, 0xC9)))
    # (X Accuracy: every move hits)
    lab.game.write_raw(("wPlayerSubStatus4", "wEnemySubStatus4")[side], bytes([bit("SUBSTATUS_X_ACCURACY")]))
    before = lab.word(f"{foe}HP")
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    return before - lab.word(f"{foe}HP"), before


def simulated_damage(lab, attacker, defender, side, **fields):
    """The simulation's hit: the enemy's lowest roll, the player's highest."""
    lab.setup(*(([attacker], [defender]) if side == PLAYER else ([defender], [attacker])), **fields)
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.run("MSim_SetupActive")
    who = ("Player", "Enemy")[side]
    return max(lab.word(f"wMSim{who}{kind}") for kind in ("Dmg", "PrioDmg", "GWDmg", "HBDmg"))


def damage_differences(lab, cases):
    out = []
    for attacker, defender, fields in cases:
        for side, roll in ((ENEMY, LOWEST_ROLL), (PLAYER, HIGHEST_ROLL)):
            real, hp = engine_damage(lab, attacker, defender, side, roll, **fields)
            guess = min(simulated_damage(lab, attacker, defender, side, **fields), hp)
            if abs(real - guess) > 2 + real // 50:  # (rounding)
                out.append((attacker, defender, fields, ("player", "enemy")[side], real, guess))
    return out


def mon(species, *moves, **kw):
    return Mon(species, *(moves or ("SPLASH",)), **kw)


WEATHER = {name: dict(wBattleWeather=battle_const(f"WEATHER_{name}"), wWeatherCount=4) for name in ("SUN", "RAIN", "SANDSTORM", "SNOW")}
DAMAGE_CASES = {
    "types": [(mon(a, m), mon(d), {}) for a, m in (("CHARIZARD", "FLAMETHROWER"), ("GARCHOMP", "EARTHQUAKE"), ("GENGAR", "SHADOW_BALL"),
                                                  ("WEAVILE", "ICE_BEAM"), ("ALAKAZAM", "PSYCHIC_M"), ("STARMIE", "SURF"))
              for d in ("SNORLAX", "SCIZOR", "AGGRON", "DRAGONITE", "FLAREON", "UMBREON", "MEW", "JOLTEON", "TYRANITAR")],
    "abilities": [(mon(a, m), mon(d), {}) for a, m, d in (
        ("METAGROSS", "METEOR_MASH", "SNORLAX"), ("ESPEON", "PSYCHIC_M", "SNORLAX"), ("VAPOREON", "SURF", "SNORLAX"),
        ("AERODACTYL", "STONE_EDGE", "SNORLAX"), ("AERODACTYL", "DOUBLE_EDGE", "SNORLAX"), ("PORYGONZ", "TRI_ATTACK", "SNORLAX"),
        ("HAXORUS", "EARTHQUAKE", "MEW"), ("PIDGEOT", "HURRICANE", "SNORLAX"), ("MACHAMP", "CLOSE_COMBAT", "AGGRON"),
        ("MACHAMP", "TACKLE", "FLAREON"), ("AEGISLASH", "IRON_HEAD", "SNORLAX"), ("SALAMENCE", "DRAGON_CLAW", "DRAGONITE"))
        if m in MOVES],
    "items": [(mon(a, m, item=i), mon("SNORLAX", item=d), {}) for a, m, i, d in (
        ("TYRANITAR", "CRUNCH", "CHOICE_BAND", None), ("ALAKAZAM", "PSYCHIC_M", "CHOICE_SPECS", None),
        ("TYRANITAR", "CRUNCH", "MUSCLE_BAND", None), ("ALAKAZAM", "PSYCHIC_M", "WISE_GLASSES", None),
        ("TYRANITAR", "CRUNCH", "LIFE_ORB", None), ("MACHAMP", "CLOSE_COMBAT", "EXPERT_BELT", None),
        ("PIKACHU", "THUNDERBOLT", "LIGHT_BALL", None), ("MAROWAK", "EARTHQUAKE", "THICK_CLUB", None),
        ("STARMIE", "SURF", "MYSTIC_WATER", None), ("ALAKAZAM", "PSYCHIC_M", None, "ASSAULT_VEST")) if a in SPECIES],
    "weather": [(mon(a, m), mon(d), w) for w in WEATHER.values() for a, m, d in (
        ("CHARIZARD", "FLAMETHROWER", "SNORLAX"), ("STARMIE", "SURF", "TYRANITAR"), ("MACHAMP", "TACKLE", "ABOMASNOW"),
        ("VENUSAUR", "SOLARBEAM", "SNORLAX"), ("ALAKAZAM", "SHADOW_BALL", "AERODACTYL"))],
    "moves": [(mon("MACHAMP", m), mon(d), {}) for d in ("MILOTIC", "AGGRON", "GENGAR") for m in (
        "SEISMIC_TOSS", "NIGHT_SHADE", "SUPER_FANG", "DRAGON_RAGE", "HYPER_BEAM", "FACADE", "HEX", "VENOSHOCK", "ACROBATICS", "REVERSAL",
        "BODY_PRESS", "PSYSHOCK", "FREEZE_DRY", "BRICK_BREAK", "KNOCK_OFF", "RETURN", "DRAIN_PUNCH", "HIDDEN_POWER") if m in MOVES],
    "states": [(mon("MACHAMP", m, **kw), mon("MILOTIC", **dk), {}) for m, kw, dk in (
        ("FACADE", dict(status="BRN"), {}), ("TACKLE", dict(status="BRN"), {}), ("HEX", {}, dict(status="PSN")),
        ("VENOSHOCK", {}, dict(status="PSN")), ("KNOCK_OFF", {}, dict(item="LEFTOVERS")), ("ACROBATICS", dict(item="LEFTOVERS"), {}),
        ("REVERSAL", dict(hp=0.1), {})) if m in MOVES]
    + [(mon(a, m), mon("MILOTIC"), {"wPlayerScreens": s, "wEnemyScreens": s}) for s in (bit("SCREENS_REFLECT"), bit("SCREENS_LIGHT_SCREEN"))
       for a, m in (("MACHAMP", "TACKLE"), ("ALAKAZAM", "PSYCHIC_M"), ("MACHAMP", "BRICK_BREAK"))]
    + [(mon("MACHAMP", "TACKLE"), mon("MILOTIC"), {"wPlayerStatLevels": bytes(p), "wEnemyStatLevels": bytes(e)})
       for p, e in (([9, 7, 7, 7, 7, 7, 7], [7, 9, 7, 7, 7, 7, 7]), ([5, 7, 7, 7, 7, 7, 7], [7, 5, 7, 7, 7, 7, 7]))],
}


@pytest.mark.parametrize("group", DAMAGE_CASES)
def test_simulation_expects_the_engines_damage(lab, group):
    lab.silence()
    assert damage_differences(lab, DAMAGE_CASES[group]) == []


def test_scoring_layers_expect_the_engines_highest_roll(lab):
    lab.silence()
    out = []
    for attacker, defender, fields in DAMAGE_CASES["types"] + DAMAGE_CASES["abilities"] + DAMAGE_CASES["states"]:
        real, hp = engine_damage(lab, attacker, defender, ENEMY, HIGHEST_ROLL, **fields)
        lab.setup([defender], [attacker], **fields)
        lab.run("EnemyMoveSlotHasNoEffect", bc=0)  # (loads the move)
        lab.run("AIDamageCalc")
        guess = min(lab.word("wCurDamage"), hp)
        if abs(real - guess) > 2 + real // 50:
            out.append((attacker, defender, fields, real, guess))
    assert out == []


def test_tinted_lens_doubles_a_double_resist(lab):
    lab.silence()
    weak, _ = engine_damage(lab, mon("ALAKAZAM", "SOLARBEAM"), mon("SCIZOR"), ENEMY, HIGHEST_ROLL, **WEATHER["SUN"])
    lab.ability("TintedLensPokemon", "ALAKAZAM")
    full, _ = engine_damage(lab, mon("ALAKAZAM", "SOLARBEAM"), mon("SCIZOR"), ENEMY, HIGHEST_ROLL, **WEATHER["SUN"])
    assert abs(full - 2 * weak) <= 2


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_simulation_leaves_fixed_damage_alone(lab, side):
    # Fur Coat and Solid Rock don't change Seismic Toss
    lab.silence()
    for defender in ("FLAREON", "AGGRON"):
        assert simulated_damage(lab, mon("MACHAMP", "SEISMIC_TOSS"), mon(defender), side) == 50


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, move", [("SNORLAX", "HYPER_BEAM"), ("PIDGEOT", "DRILL_PECK")])
def test_an_infatuated_mons_recharge_and_gale_wings_hits_count_half(lab, side, species, move):
    lab.silence()
    full = simulated_damage(lab, mon(species, move), mon("MILOTIC"), side)
    love = {("wPlayerSubStatus1", "wEnemySubStatus1")[side]: bit("SUBSTATUS_IN_LOVE")}
    assert simulated_damage(lab, mon(species, move), mon("MILOTIC"), side, **love) == full // 2


@pytest.mark.parametrize("item, hp, left, kept", [
    ("FOCUS_SASH", 1, True, True), ("FOCUS_BAND", 0.5, True, True), (None, 1, True, True), (None, 0.5, False, True)])
def test_sturdy_goes_before_the_focus_items(lab, item, hp, left, kept):
    # Sturdy at full HP keeps the Sash; hurt, the Focus Band still gets its chance (BattleRandom returns 1)
    lab.silence()
    lab.ability("SturdyPokemon", "MAGIKARP")
    lab.setup([mon("MAGIKARP", item=item, hp=hp)], [PLAIN], wCurDamage=b"\3\0")
    lab.run("BattleCommand_ApplyDamage", turn=ENEMY)
    assert lab.word("wBattleMonHP") == int(left)
    assert (lab.game.read_raw("wBattleMonItem", 1)[0] == item_id(item)) == kept


# Turn order

@pytest.mark.parametrize("player, enemy", [(100, 150), (150, 100)])
def test_battle_towers_trick_room_mode_reverses_speed_for_the_ai_too(lab, player, enemy):
    speeds(lab, player, enemy, wBattleType=battle_const("BATTLETYPE_TRICK_ROOM"))
    lab.run("InitBattleTypeTrickRoom")
    for _ in range(9):  # (a used Trick Room lasts 5 turns)
        lab.run("DetermineMoveOrder")
        assert lab.carry() == (player < enemy)
        lab.run("DoesAIOutSpeedPlayer")
        assert lab.carry() == (enemy < player)
        lab.run("HandleTrickRoom")


def test_trick_room_fails_in_trick_room_mode_and_the_ai_knows(lab):
    lab.silence()
    for permanent in (True, False):
        def field():
            lab.setup([PLAIN], [Mon("ALAKAZAM", "TRICK_ROOM", "TACKLE")])
            lab.game.write_raw("wTrickRoomCount", bytes([255 * permanent]))
        field()
        lab.enemy_uses("TRICK_ROOM")
        assert lab.game.read_raw("wTrickRoomCount", 1)[0] == (255 if permanent else 5)
        field()
        lab.game.write_raw("wEnemyAIMoveScores", b"\x14" * 4)
        lab.run("AI_DismissImmuneMoves")
        assert (lab.game.read_raw("wEnemyAIMoveScores", 1)[0] == 0xFE) == permanent


PRIORITY_MOVES = ("TACKLE", "QUICK_ATTACK", "EXTREMESPEED", "PROTECT", "SUCKER_PUNCH", "IRON_HEAD", "ZEN_HEADBUTT", "RAIN_DANCE",
                  "TRICK_ROOM", "REFLECT", "DRILL_PECK", "THUNDER_WAVE", "ROAR", "COUNTER", "SLACK_OFF", "TELEPORT")


@pytest.mark.parametrize("species, ability", [
    ("SNORLAX", None), ("BLASTOISE", None), ("HYPNO", None), ("PIDGEOT", None), ("SABLEYE", "Prankster")])
def test_ai_reads_move_priority_as_the_engine_does(lab, species, ability):
    if ability:
        lab.ability(f"{ability}Pokemon", species)
    out = []
    for item in (None, "LIGHT_CLAY", "WEATHER_ROCK", "TRICK_STICK"):
        for move, hp, gas in itertools.product(PRIORITY_MOVES, (1, 0.5), (0, 3)):
            lab.setup([Mon(species, move, item=item, hp=hp)], [Mon(species, move, item=item, hp=hp)], wNeutralizingGas=gas)
            move_id, reg = lab.game.move_id(MOVES[move]), lab.game.gb.register_file
            seen = []
            for side, name in ((PLAYER, "Player"), (ENEMY, "Enemy")):
                lab.run(f"Get{name}MovePriority_Far", bc=move_id << 8)
                seen.append(reg.B)
            # the engine's, against Tackle
            for side, name in ((PLAYER, "Player"), (ENEMY, "Enemy")):
                other = ("Enemy", "Player")[side]
                lab.game.write(f"wCur{name}Move", [MOVES[move]])
                lab.game.write(f"wCur{other}Move", [MOVES["TACKLE"]])
                lab.run("CompareMovePriority")
                carry, zero = lab.carry(), bool(reg.F & 0x80)
                order = 0 if zero else 1 if carry == (side == PLAYER) else -1
                want = (seen[side] > 1) - (seen[side] < 1)
                if order != want:
                    out.append((item, move, hp, gas, name, seen[side], order))
    assert out == []


# End of turn

def end_of_turn(lab, player, enemy, turns, **fields):
    """Both sides' HP after each end of turn: [(engine's, simulation's)]."""
    real, guess = [], []
    lab.setup([player], [enemy], **fields)
    for _ in range(turns):
        lab.run("ResidualDamage", turn=PLAYER)
        lab.run("ResidualDamage", turn=ENEMY)
        hp = lab.word("wBattleMonHP"), lab.word("wEnemyMonHP")
        if not all(hp):  # (a faint ends the comparison)
            real.append(hp)
            break
        lab.run("HandleBetweenTurnEffects")
        real.append((lab.word("wBattleMonHP"), lab.word("wEnemyMonHP")))
    lab.setup([player], [enemy], **fields)
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    for turn in range(turns):
        lab.game.write_raw("wMSimTurns", bytes([32 - turn]))
        lab.run("MSim_PlayerResidual")
        lab.run("MSim_EnemyResidual")
        hp = lab.word("wMSimPlayerHP"), lab.word("wMSimEnemyHP")
        if not all(hp):
            guess.append(hp)
            break
        lab.run("MSim_EndOfTurn")
        guess.append((lab.word("wMSimPlayerHP"), lab.word("wMSimEnemyHP")))
    return real, guess


TOXIC = {"wPlayerSubStatus5": bit("SUBSTATUS_TOXIC"), "wEnemySubStatus5": bit("SUBSTATUS_TOXIC"),
         "wPlayerToxicCount": 2, "wEnemyToxicCount": 2}
SEEDED = {"wPlayerSubStatus4": bit("SUBSTATUS_LEECH_SEED")}
CURSED = {"wEnemySubStatus1": bit("SUBSTATUS_CURSE")}
END_OF_TURN = {
    "nothing": ({}, {}), "poison": (dict(status="PSN"), {}), "burn": (dict(status="BRN"), {}),
    "frostbite": (dict(status="FRZ"), {}), "toxic": (dict(status="PSN"), TOXIC), "seed": ({}, SEEDED),
    "seed and toxic": (dict(status="PSN"), {**TOXIC, **SEEDED}), "curse": ({}, CURSED),
    "leftovers": (dict(item="LEFTOVERS"), {}), "leftovers and burn": (dict(item="LEFTOVERS", status="BRN"), {}),
    "toxic orb": (dict(item="TOXIC_ORB"), {}), "flame orb": (dict(item="FLAME_ORB"), {}),
    "berry": (dict(item="BERRY"), {}), "gold berry": (dict(item="GOLD_BERRY"), {}),
    "silver berry": (dict(item="SILVER_BERRY"), {}), "miracleberry": (dict(item="MIRACLEBERRY", status="BRN"), {}),
    **{name.lower(): ({}, field) for name, field in WEATHER.items()},
    "nightmare": (dict(status="SLP"), {"wPlayerSubStatus1": bit("SUBSTATUS_NIGHTMARE")}),
    "wrap": ({}, {"wPlayerWrapCount": 5, "wPlayerTrappingMove": "WRAP"}),
}
# (Bad Dreams is not modelled: no mon has it)
END_OF_TURN_ABILITIES = ("MagicGuard", "PoisonHeal", "Recovery", "RainDish", "IceBody", "SandBody", "Photosynthesis", "Hydration",
                         "SolarPowerHPLoss", "Overcoat", "Ultimate", "Serenity", "Immunity")


@pytest.mark.parametrize("case", END_OF_TURN)
def test_simulated_end_of_turn_matches_the_engine(lab, case):
    lab.silence()
    kw, fields = END_OF_TURN[case]
    out = []
    for ability in (None,) + END_OF_TURN_ABILITIES:
        lab.unpatch()
        lab.silence()
        if ability:
            lab.ability(f"{ability}Pokemon", "MILOTIC")
        for hp in (0.7, 0.45):
            real, guess = end_of_turn(lab, mon("MILOTIC", hp=hp, **kw), mon("MILOTIC", hp=hp, **kw), 3, **fields)
            if any(abs(a - b) > 1 for r, g in itertools.zip_longest(real, guess, fillvalue=(0, 0)) for a, b in zip(r, g)):
                out.append((ability, hp, real, guess))
    assert out == []



@pytest.mark.parametrize("seeded", ["Player", "Enemy"])
def test_simulated_leech_seed_ko_still_heals(lab, seeded):
    """tools/fuzz_ai_end_of_turn.py: when Leech Seed drains a mon's last HP, the seeder still gets what was drained
    (the HP that mon had left), in the engine and in the simulation (msim_residual)."""
    lab.silence()
    low, hurt = mon("MILOTIC", hp=0.05), mon("MILOTIC", hp=0.5)
    player, enemy = (low, hurt) if seeded == "Player" else (hurt, low)
    real, guess = end_of_turn(lab, player, enemy, 1, **{f"w{seeded}SubStatus4": bit("SUBSTATUS_LEECH_SEED")})
    assert 0 in real[0], real  # the seeded mon faints
    assert real == guess


# Whole turns

def hps(lab, names=("wBattleMonHP", "wEnemyMonHP")):
    return tuple(lab.word(name) for name in names)


def status_stats(lab):
    """The stats as a battle has them: a burn halves Attack, paralysis Speed (CalcPlayerStats; lab.setup doesn't)."""
    lab.run("CalcPlayerStats", turn=PLAYER)
    lab.run("CalcEnemyStats", turn=ENEMY)


def multi_hits(lab):
    """(hook at BattleCommand_EndLoop.double_hit, a = hits - 1) The hits the simulation counts: the enemy's multi-hit
    move 2 (its two-hit moves too), the player's 2-5 hit move 3 (files/BATTLE AI.md)."""
    r, game = lab.game.gb.register_file, lab.game
    effect = game.read_raw("wPlayerMoveStruct", 2)[1]  # MOVE_EFFECT
    if game.read_raw("hBattleTurn")[0]:
        r.A = 1
    elif effect == constants("move_effect_constants.asm")["EFFECT_MULTI_HIT"]:
        r.A = 2


def engine_turn(lab, player, enemy, player_roll=HIGHEST_ROLL, **fields):
    """(player HP, enemy HP) after one turn in the engine: its move order, each side's first move and residual damage,
    then the end of the turn. As the simulation assumes: the enemy's lowest roll, the player's highest, no crits,
    every move hits. None on a speed tie (the engine flips a coin)."""
    lab.setup([player], [enemy], **{"wBattlePlayerAction": 0, "wCurPlayerMove": player.moves[0],
                                    "wCurEnemyMove": enemy.moves[0], **fields})
    status_stats(lab)
    turn = lab.game.symbol("hBattleTurn")[1] & 0xFF
    # ldh a, [hBattleTurn] / and a / ld a, HIGHEST_ROLL / ret z / ld a, LOWEST_ROLL / ret
    lab.patch("BattleRandom", bytes((0xF0, turn, 0xA7, 0x3E, player_roll, 0xC8, 0x3E, LOWEST_ROLL, 0xC9)))
    crit = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0xAF, 0xEA, crit & 0xFF, crit >> 8, 0xC9)))
    for side, name in enumerate(("wPlayerSubStatus4", "wEnemySubStatus4")):
        lab.game.write_raw(name, bytes([lab.game.read_raw(name)[0] | bit("SUBSTATUS_X_ACCURACY")]))
        lab.run("UpdateMoveData", turn=side)
    lab.run("GetBattleSpeeds")
    r = lab.game.gb.register_file
    if r.HL == (r.D << 8 | r.E):
        return None
    lab.run("DetermineMoveOrder", limit=60000)
    order = (PLAYER, ENEMY) if lab.carry() else (ENEMY, PLAYER)
    # (as Battle_EnemyFirst / Battle_PlayerFirst: Sucker Punch reads it)
    lab.game.write_raw("wEnemyGoesFirst", bytes([order[0] == ENEMY]))
    # (as UsedMoveText would, which silence() skips: Counter and Mirror Coat read it)
    for struct, last in (("wPlayerMoveStruct", "wLastPlayerCounterMove"), ("wEnemyMoveStruct", "wLastEnemyCounterMove")):
        lab.game.write_raw(last, lab.game.read_raw(struct, 1))
    gb = lab.game.gb
    loop = lab.game.symbol("BattleCommand_EndLoop.double_hit")
    gb.hook_register(*loop, multi_hits, lab)
    try:
        for side in order:
            lab.run(("DoPlayerTurn", "DoEnemyTurn")[side], turn=side, limit=3000)
            if not all(hps(lab)):
                return hps(lab)
            lab.run("ResidualDamage", turn=side)
            if not all(hps(lab)):
                return hps(lab)
    finally:
        gb.hook_deregister(*loop)
    try:
        lab.run("HandleBetweenTurnEffects", limit=600)
    except AssertionError:  # (a faint there goes on to the send-out)
        if all(hps(lab)):
            raise
    return hps(lab)


def simulated_turn(lab, player, enemy, **fields):
    """The same turn in the simulation (MSim_ChooseActions, MSim_PlayTurn)."""
    lab.setup([player], [enemy], **fields)
    status_stats(lab)
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    lab.game.write_raw("wMSimTurns", bytes([32]))
    lab.run("MSim_ChooseActions")
    lab.run("MSim_PlayTurn")
    return hps(lab, ("wMSimPlayerHP", "wMSimEnemyHP"))


def whole_turn(lab, player, enemy, **fields):
    real = engine_turn(lab, player, enemy, **fields)
    lab.unpatch()
    lab.silence()
    return real, real and simulated_turn(lab, player, enemy, **fields)


KO_TURNS = {
    "drain": (mon("TOGEPI", "GIGA_DRAIN"), mon("STARYU", "BUG_BUZZ", hp=0.15, item="MUSCLE_BAND", status="PSN"), {}),
    "enemy drain": (mon("CORSOLA", "EARTHQUAKE", hp=0.15), mon("SCYTHER", "GIGA_DRAIN", hp=0.4), WEATHER["SUN"]),
    "life orb": (mon("WURMPLE", "SEED_BOMB", item="LIFE_ORB"), mon("SWABLU", "THUNDERPUNCH", hp=0.15), {}),
    "enemy life orb": (mon("OMASTAR", "ENERGY_BALL", hp=0.15), mon("PRIMARINA", "ENERGY_BALL", hp=0.7, item="LIFE_ORB"), {}),
    "recoil": (mon("TAUROS", "DOUBLE_EDGE"), mon("MILOTIC", "SURF", hp=0.1), {}),
    # (no KO: the drain goes before the Life Orb, at full HP it heals nothing)
    "drain then life orb": (mon("ORTHWORM", "DRAIN_PUNCH", item="LIFE_ORB", status="PAR"),
                            mon("SILCOON", "DOUBLE_EDGE", item="CHOICE_BAND", status="BRN"), WEATHER["RAIN"]),
    # (Knock Off takes the Rocky Helmet before it hurts, a KO too)
    "knock off": (mon("DODRIO", "KNOCK_OFF", status="PAR"), mon("ABRA", "THUNDERPUNCH", hp=0.4, item="ROCKY_HELMET", status="PAR"), {}),
    # (no KO: a hit the target is immune to costs nothing, no Rocky Helmet or Life Orb)
    "immune hit": (mon("SLOWPOKE", "MACH_PUNCH", item="LIFE_ORB", status="PSN"), mon("ROTOM", "CUT", hp=0.7, item="ROCKY_HELMET"), {}),
    # (no KO: a Life Orb costs 1/10 for each hit of a two-hit move, either side; F81)
    "two-hit life orb": (mon("BLISSEY", "DUAL_CHOP", item="LIFE_ORB"), mon("SNORLAX", "TACKLE"), {}),
    "enemy two-hit life orb": (mon("BLISSEY", "TACKLE"), mon("SNORLAX", "IRON_DUKES", item="LIFE_ORB"), {}),
    # (F82: a multi-hit move is played hit by hit) the first hit KOs: the second, and its Life Orb / Rocky Helmet
    # cost, never come
    "two-hit ko": (mon("VIBRAVA", "DUAL_CHOP", item="LIFE_ORB"), mon("LILEEP", "ROCK_BLAST", hp=0.15), {}),
    "two-hit ko on a helmet": (mon("AZUMARILL", "IRON_DUKES", item="EXPERT_BELT", hp=0.15),
                               mon("GALLADE", "DRAGON_CLAW", item="ROCKY_HELMET", status="PSN", hp=0.15),
                               WEATHER["SNOW"]),
    # its user faints to the Rocky Helmet after the first hit: no second hit
    "helmet ko mid-move": (mon("SCEPTILE", "FURY_STRIKES", item="ROCKY_HELMET", status="PSN"),
                           mon("ARCANINE_H", "IRON_DUKES", hp=0.15), WEATHER["SUN"]),
    # a Focus Sash only saves from the first hit
    "sash vs multi-hit": (mon("INFERNAPE", "FURY_STRIKES", hp=0.4), mon("PICHU", "SLUDGE_BOMB", item="FOCUS_SASH"),
                          WEATHER["SNOW"]),
}
KO_TURNS.update({
    # (no KO) False Swipe hits Ghosts in the simulation too: it read the move ID the sim never sets (F83)
    "false swipe on a ghost": (mon("DREEPY", "DRILL_PECK", hp=0.4), mon("DRAPION", "FALSE_SWIPE", hp=0.4), {}),
    "player false swipe on a ghost": (mon("DRAPION", "FALSE_SWIPE", hp=0.4), mon("DREEPY", "DRILL_PECK", hp=0.4), {}),
    # and leaves its target at least 1 HP there (F83)
    "false swipe leaves 1 hp": (mon("PIDGEY", "TACKLE", hp=0.15), mon("MACHAMP", "FALSE_SWIPE"), {}),
    "player false swipe leaves 1 hp": (mon("MACHAMP", "FALSE_SWIPE"), mon("PIDGEY", "TACKLE", hp=0.15), {}),
})
KO_TURNS.update({
    # (no KO) Super Fang halves the HP its target has when it lands: here after the target's own poison (F84)
    "super fang after poison": (mon("POLIWRATH", "SUPER_FANG"), mon("LUGIA", "TACKLE", status="PSN"), {}),
    "enemy super fang after poison": (mon("LUGIA", "TACKLE", status="PSN"), mon("POLIWRATH", "SUPER_FANG"), {}),
    # trap damage at the end of the turn hurts the player's mon first, then the enemy's, then they faint (F85)
    "trap damage player first": (mon("PORYGON2", "WHIRLPOOL", status="PAR"), mon("PIPLUP", "WHIRLPOOL", hp=0.15), {}),
    # (no KO) Sucker Punch does half damage when its target moves first (F86): Mach Punch, faster, or Dream Eater's
    # priority
    "sucker punch moving second": (mon("PORYGONZ", "MACH_PUNCH"), mon("ROSELIA", "SUCKER_PUNCH"), {}),
    "player sucker punch moving second": (mon("ROSELIA", "SUCKER_PUNCH"), mon("PORYGONZ", "MACH_PUNCH"), {}),
    # a Dream Eater on an awake target fails, but still moves at its priority (as Sucker Punch's): the faster one
    # first, so the Sucker Punch fails (F91)
    "player sucker punch vs a failing dream eater": (mon("VENUSAUR", "SUCKER_PUNCH", status="BRN", hp=0.7),
                                                     mon("SCEPTILE", "DREAM_EATER", item="LIFE_ORB", hp=0.4),
                                                     WEATHER["SUN"]),
    "sucker punch vs a failing dream eater": (mon("SCEPTILE", "DREAM_EATER", item="LIFE_ORB", hp=0.4),
                                              mon("VENUSAUR", "SUCKER_PUNCH", status="BRN", hp=0.7), WEATHER["SUN"]),
    # the player's Counter / Mirror Coat: after the enemy's hit, twice what it took
    "player counter": (mon("SNORLAX", "COUNTER", "TACKLE"), mon("TAUROS", "BODY_SLAM", hp=0.4), {}),
    "player mirror coat": (mon("SNORLAX", "MIRROR_COAT", "TACKLE"), mon("ALAKAZAM", "PSYCHIC_M", hp=0.4), {}),
    # (no KO) not against a Ghost / Dark type, which is immune
    "player counter on a ghost": (mon("SNORLAX", "COUNTER", "TACKLE"), mon("GENGAR", "FOCUS_BLAST"), {}),
    # Flail / Reversal take their power from the user's HP when used: here after a hit took it lower (F88), worked
    # out again with that HP, not scaled by the power (F90: the scaled hit was 4-5 HP off at a big power change)
    "flail after a hit": (mon("JOLTEON", "THUNDERBOLT"), mon("SNORLAX", "FLAIL", hp=0.35), {}),
    "player reversal after a hit": (mon("SNORLAX", "REVERSAL", hp=0.35), mon("JOLTEON", "THUNDERBOLT"), {}),
    "player flail, power x5": (mon("TOTODILE", "FLAIL", item="MUSCLE_BAND", status="PSN", hp=0.4),
                               mon("ALAKAZAM", "THUNDERPUNCH", item="LEFTOVERS", hp=0.7), WEATHER["SNOW"]),
    "reversal, power changed": (mon("PORYGONZ", "PURSUIT", item="LEFTOVERS", hp=0.7),
                                mon("CYCLIZAR", "REVERSAL", item="LIFE_ORB", status="PAR", hp=0.7), WEATHER["SUN"]),
})
MSIM_FIELD = {"COUNTER": 0x81, "MIRROR_COAT": 0x82}  # engine/battle/ai/matchup.asm


def simulated_t1_turn(lab, player, enemy, **fields):
    """simulated_turn with the enemy's first move forced (AI_SimMoveChoice): Counter or Mirror Coat."""
    lab.setup([player], [enemy], **fields)
    status_stats(lab)
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    lab.game.write_raw("wMSimT1Kind", bytes([MSIM_T1_STATUS]))
    lab.game.write_raw("wMSimT1Effect", bytes([MSIM_FIELD[enemy.moves[0]]]))
    lab.game.write_raw("wMSimTurns", bytes([32]))
    lab.run("MSim_ChooseActions")
    lab.run("MSim_PlayTurn")
    return hps(lab, ("wMSimPlayerHP", "wMSimEnemyHP"))


# The AI's forced Counter / Mirror Coat against the engine's: twice the damage it took. The simulation counts the
# player's lowest roll for it (MSim_ApplyT1Field), so the engine plays that roll here. (Coverage, no bug found.)
T1_TURNS = {
    "counter": (mon("TAUROS", "BODY_SLAM"), mon("SNORLAX", "COUNTER"), {}),
    "mirror coat": (mon("ALAKAZAM", "PSYCHIC_M"), mon("SNORLAX", "MIRROR_COAT"), {}),
    # a Focus Sash leaves it 1 HP: it took (and hits back twice) only the HP it had less 1
    "counter after a focus sash": (mon("GARCHOMP", "EARTHQUAKE"), mon("PIKACHU", "COUNTER", item="FOCUS_SASH"), {}),
    "mirror coat after a focus sash": (mon("ALAKAZAM", "PSYCHIC_M"), mon("MACHOP", "MIRROR_COAT", item="FOCUS_SASH"), {}),
}


@pytest.mark.parametrize("case", T1_TURNS)
def test_simulated_counter_hits_back_what_it_took(lab, case):
    player, enemy, fields = T1_TURNS[case]
    lab.silence()
    real = engine_turn(lab, player, enemy, player_roll=LOWEST_ROLL, **fields)
    lab.unpatch()
    lab.silence()
    guess = simulated_t1_turn(lab, player, enemy, **fields)
    assert real is not None
    # (the player's HP: what was hit back; the enemy's took the player's highest roll in the simulation)
    assert abs(real[0] - guess[0]) <= 2 + max(real[0], guess[0]) // 50, (real, guess)
    assert [hp == 0 for hp in real] == [hp == 0 for hp in guess]


NO_KO = ("drain then life orb", "immune hit", "two-hit life orb", "enemy two-hit life orb", "false swipe on a ghost",
         "player false swipe on a ghost", "false swipe leaves 1 hp", "player false swipe leaves 1 hp",
         "super fang after poison", "enemy super fang after poison", "sucker punch moving second",
         "player sucker punch moving second", "player counter on a ghost",
         "player sucker punch vs a failing dream eater", "sucker punch vs a failing dream eater",
         "player reversal after a hit", "player flail, power x5", "reversal, power changed")


@pytest.mark.parametrize("case", KO_TURNS)
def test_simulated_ko_turn_keeps_the_hits_own_effects(lab, case):
    """tools/fuzz_ai_turn.py: a hit that knocks the target out still drains (by the HP it had left), costs its
    recoil (the same) and its Life Orb, in the engine's order: drain, recoil, contact recoil, Life Orb. A hit that does
    nothing costs nothing (F80). A multi-hit move pays its costs per hit (F81) and is played hit by hit (F82)."""
    lab.silence()
    player, enemy, fields = KO_TURNS[case]
    real, guess = whole_turn(lab, player, enemy, **fields)
    assert real is not None
    if case not in NO_KO:
        assert 0 in real, real
    assert all(abs(a - b) <= 1 for a, b in zip(real, guess)), (real, guess)
    assert [hp == 0 for hp in real] == [hp == 0 for hp in guess], (real, guess)  # (1 HP left is not a KO)


@pytest.mark.parametrize("side, hits", [(ENEMY, 5), (PLAYER, 2)])
def test_simulated_multi_hit_life_orb_counts_the_worst_case(lab, side, hits):
    """F81: a 2-5 hit move's Life Orb costs 1/10 for each hit (BattleCommand_CheckFaint runs after every hit), counted
    as Rocky Helmet is (files/BATTLE AI.md): the worst case for the AI, 5 hits for its own move, 2 for the player's."""
    lab.silence()
    who = 1 if side == ENEMY else 0  # (the hitter's place in the (player, enemy) HPs)
    pair = lambda item: ((mon("BLISSEY", "TACKLE"), mon("SNORLAX", "FURY_STRIKES", item=item)) if side == ENEMY
                         else (mon("SNORLAX", "FURY_STRIKES", item=item), mon("BLISSEY", "TACKLE")))
    no_orb = engine_turn(lab, *pair(None))  # the same turn without its cost (the Tackle it takes)
    lab.unpatch()
    lab.silence()
    sim = simulated_turn(lab, *pair("LIFE_ORB"))
    max_hp = lab.word(("wBattleMonMaxHP", "wEnemyMonMaxHP")[who])
    assert sim[who] == no_orb[who] - hits * (max_hp // 10), (sim, no_orb, max_hp)


def test_plain_fight_drains_on_a_ko(lab):
    """MSim_PlainFight's draining KO heals what the full turn does (MSim_*Acts): the HP the target had left."""
    lab.silence()
    out = []
    for player, enemy in ((mon("MILOTIC", "GIGA_DRAIN", hp=0.5), mon("SNORLAX", "SURF", hp=0.1)),
                          (mon("SNORLAX", "SURF", hp=0.1), mon("MILOTIC", "GIGA_DRAIN", hp=0.5))):
        used = []
        where = lab.game.symbol("PlainSetup")
        for plain in (True, False):
            lab.unpatch()
            lab.silence()
            if plain:
                lab.game.gb.hook_register(*where, used.append, None)
            else:
                lab.patch("MSim_PlainFight", b"\xa7\xc9")  # and a / ret: never plain
            lab.setup([player], [enemy])
            lab.game.write_raw("wMSimT1Kind", b"\0")
            lab.game.write_raw("wMSimInflict", b"\0")
            lab.run("MSim_SetupActive")
            lab.run("MSim_SetupSides")
            lab.run("MSim_Run")
            out.append((plain, lab.carry(), hps(lab, ("wMSimPlayerHP", "wMSimEnemyHP"))))
            if plain:
                lab.game.gb.hook_deregister(*where)
        assert used, "not a plain fight"
    lab.unpatch()
    assert out[0][1:] == out[1][1:] and out[2][1:] == out[3][1:], out


# The AI's forced Explosion (MSim_ExplosionShare) against the engine's turn: 255 for a KO as it goes down, 0 when the
# player's mon knocks it out first, else the share of the player's max HP it takes off (255ths).
EXPLOSIONS = {
    "explosion ko": (mon("PIDGEY", "TACKLE", hp=0.3), mon("AERODACTYL", "EXPLOSION")),
    "explosion after its ko": (mon("STARMIE", "SURF"), mon("TYRANITAR", "EXPLOSION", hp=0.2)),
    "explosion share": (mon("SNORLAX", "TACKLE"), mon("AERODACTYL", "EXPLOSION")),
    "explosion on a ghost": (mon("GENGAR", "SHADOW_BALL"), mon("TYRANITAR", "EXPLOSION")),
}


@pytest.mark.parametrize("case", EXPLOSIONS)
def test_simulated_explosion_trades_as_the_engines(lab, case):
    player, enemy = EXPLOSIONS[case]
    lab.silence()
    real = engine_turn(lab, player, enemy)
    assert real is not None
    lab.unpatch()
    lab.silence()
    lab.setup([player], [enemy, mon("PIDGEY", "TACKLE")])
    status_stats(lab)
    start, top = lab.word("wBattleMonHP"), lab.word("wBattleMonMaxHP")
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    lab.game.write_raw("wCurEnemyMove", bytes([lab.game.read_raw("wEnemyMonMoves", 1)[0]]))
    lab.run("UpdateMoveData", turn=ENEMY)
    lab.run("MSim_ExplosionShare", turn=ENEMY)
    share = lab.game.gb.register_file.A
    if real[0] == 0:
        assert share == 255, (real, share)
    elif real[0] == start:
        assert share == 0, (real, share)
    else:
        assert abs(share - (start - real[0]) * 255 // top) <= 2, (real, share)


PLAIN_RULES = {
    # the player's Counter / Mirror Coat hit back after the enemy's hit
    "player counter": (mon("SNORLAX", "COUNTER", "TACKLE"), mon("TAUROS", "BODY_SLAM")),
    "player mirror coat": (mon("SNORLAX", "MIRROR_COAT", "TACKLE"), mon("ALAKAZAM", "PSYCHIC_M")),
}


@pytest.mark.parametrize("case", PLAIN_RULES)
def test_plain_fight_plays_the_full_fights_rules(lab, case):
    """MSim_PlainFight ends a fight as the turn-by-turn one does (MSim_Run), or refuses it (.Special)."""
    player, enemy = PLAIN_RULES[case]
    out = []
    for plain in (True, False):
        lab.unpatch()
        lab.silence()
        if not plain:
            lab.patch("MSim_PlainFight", b"\xa7\xc9")  # and a / ret: never plain
        lab.setup([player], [enemy])
        lab.game.write_raw("wMSimT1Kind", b"\0")
        lab.game.write_raw("wMSimInflict", b"\0")
        lab.run("MSim_SetupActive")
        lab.run("MSim_SetupSides")
        lab.run("MSim_Run")
        out.append((lab.carry(), hps(lab, ("wMSimPlayerHP", "wMSimEnemyHP")), lab.game.read_raw("wMSimTurns", 1)[0]))
    lab.unpatch()
    assert out[0] == out[1], out


# Switch-ins

ENTERED = {"wEnemyMonHP": 2, "wEnemyMonItem": 1, "wEnemyMonStatus": 1, "wEnemyMonAttack": 10, "wEnemyStatLevels": 7,
           "wEnemyMonType": 2, "wEnemyMonMoves": 4, "wBattleMonItem": 1, "wBattleMonAttack": 10, "wPlayerStatLevels": 7,
           "wPlayerTauntCount": 1, "wPlayerSubStatus1": 1, "wPlayerSubStatus4": 1, "wBattleWeather": 1, "wWeatherCount": 1,
           "wTrickRoomCount": 1, "wNeutralizingGas": 1}
LASTING = bit("SCREENS_REFLECT") | bit("SCREENS_LIGHT_SCREEN") | bit("SCREENS_SAFEGUARD")


def came_in(lab, screens_hidden=0):
    out = {name: lab.game.read_raw(name, size) for name, size in ENTERED.items()}
    for name in ("wPlayerScreens", "wEnemyScreens"):
        out[name] = lab.game.read_raw(name, 1)[0] & LASTING  # (hazard layers: MSim_TeamValue)
    if out["wBattleWeather"] == b"\0":
        del out["wWeatherCount"]  # (means nothing)
    return out


def entry_differences(lab, player, candidate, **fields):
    """{field: (engine's, simulation's)} once the candidate has come in."""
    lab.setup([player], [candidate], **fields, wBattleHasJustStarted=0)
    lab.run("CalcPlayerStats", turn=PLAYER)  # (with their stat stages and status)
    lab.run("CalcEnemyStats", turn=ENEMY)
    lab.run("SpikesDamage", turn=ENEMY)
    real = came_in(lab)
    lab.setup([player], [PLAIN, candidate], **fields, wBattleHasJustStarted=0)
    lab.run("CalcPlayerStats", turn=PLAYER)
    lab.run("MSim_SaveField")
    lab.run("MSim_LoadCandidate", bc=0x100)
    lab.run("MSim_HazardDamage")
    lab.run("MSim_SubtractEnemyHP")
    lab.game.write_raw("wEnemyMonHP", lab.game.read_raw("wMSimEnemyHP", 2))
    guess = came_in(lab)
    return {name: (real[name], guess[name]) for name in real if real[name] != guess.get(name)}


HAZARDS = {name.lower(): {"wEnemyScreens": bit(f"SCREENS_{name}")} for name in ("SPIKES", "STEALTH_ROCK", "TOXIC_SPIKES", "STICKY_WEB")}
HAZARDS["all hazards"] = {"wEnemyScreens": sum(f["wEnemyScreens"] for f in HAZARDS.values())}
HAZARDS["toxic spikes, Safeguard"] = {"wEnemyScreens": bit("SCREENS_TOXIC_SPIKES") | bit("SCREENS_SAFEGUARD")}
ENTRY_MONS = ("MILOTIC", "CHARIZARD", "SCIZOR", "GENGAR", "MEW", "AGGRON", "METAGROSS", "TYRANITAR", "SALAMENCE", "CRADILY", "AEGISLASH",
              "PORYGONZ", "MEWTWO", "VENUSAUR")
ENTRY_FIELDS = {
    "clear": {}, "rain": WEATHER["RAIN"],
    "boosted player": {"wPlayerStatLevels": bytes([9, 7, 8, 7, 6, 7, 7])},
    "player's Substitute": {"wPlayerSubStatus4": bit("SUBSTATUS_SUBSTITUTE"), "wPlayerSubstituteHP": 40},
    "screens": {"wPlayerScreens": LASTING, "wEnemyScreens": LASTING, "wPlayerReflectCount": 3, "wEnemyReflectCount": 3},
    "Trick Room": {"wTrickRoomCount": 3},
}
ENTRY_ABILITIES = ("Drizzle", "Drought", "SandStream", "SnowWarning", "NaturalCure", "Seedfall", "DefenseMode", "Fortify", "BattleStance",
                   "BattleDrive", "FadeIn", "Download", "Intimidate", "Menace", "StiflingAura", "InfernalHowl", "CleanSweep",
                   "LightBarrier", "ReflectBarrier", "ChronoShift", "Sanctuary", "TrueSight", "FogOfWar", "Siegebreaker", "Disarm", "Provocateur",
                   "SnowCloak", "NeutralizingGas", "Contrary", "MagicGuard", "Levitate", "Serenity", "Immunity", "LeafGuard")


@pytest.mark.parametrize("hazard", HAZARDS)
def test_simulated_hazards_match_the_engine(lab, hazard):
    lab.silence()
    out = []
    for species in ENTRY_MONS:
        for kw in ({}, dict(item="HEAVY_BOOTS"), dict(status="PAR")):
            changed = entry_differences(lab, mon("MILOTIC"), mon(species, **kw), **HAZARDS[hazard])
            if changed:
                out.append((species, kw, changed))
    assert out == []


@pytest.mark.parametrize("field", ENTRY_FIELDS)
def test_simulated_entry_abilities_match_the_engine(lab, field):
    lab.silence()
    out = []
    cases = [(None, s, p) for s in ENTRY_MONS for p in ("MILOTIC", "METAGROSS", "VENUSAUR", "MEWTWO")]
    cases += [(a, "MILOTIC", p) for a in ENTRY_ABILITIES for p in ("SNORLAX", "METAGROSS")]
    for ability, species, player in cases:
        lab.unpatch()
        lab.silence()
        if ability:
            lab.ability(f"{ability}Pokemon", species)
        changed = entry_differences(lab, mon(player, item="LEFTOVERS"), mon(species, status="BRN"), **ENTRY_FIELDS[field])
        if changed:
            out.append((ability, species, player, changed))
    assert out == []


@pytest.mark.parametrize("ability", ["Imposter", "Allure", "Imposter, Infiltrator"])
@pytest.mark.parametrize("field", ["clear", "player's Substitute"])
def test_simulated_imposter_and_allure_match_the_engine(lab, ability, field):
    """Imposter (Transform as it comes in: not into a Substitute, D11, unless it has Infiltrator) and Allure
    (Attract) in the AI's sim as in the engine, against a female and a male mon (Snorlax, DVs $00 / $ff; the
    candidate male: DVs $ff)."""
    lab.silence()
    for name in ability.split(", "):
        lab.ability(f"{name}Pokemon", "MILOTIC")
    out = []
    for dvs in (0x00, 0xFF):
        fields = {**ENTRY_FIELDS[field], "wPartyMon1DVs": bytes([dvs] * 2), "wBattleMonDVs": bytes([dvs] * 2)}
        changed = entry_differences(lab, mon("SNORLAX", "TACKLE", "REST"), mon("MILOTIC"), **fields)
        if changed:
            out.append((dvs, changed))
    assert out == []


@pytest.mark.parametrize("field", [{"wPlayerSubStatus5": bit("SUBSTATUS_TRANSFORMED")},
                                   {"wPlayerSubStatus3": bit("SUBSTATUS_FLYING")},
                                   {"wPlayerSubStatus3": bit("SUBSTATUS_UNDERGROUND")}],
                         ids=["transformed", "flying", "underground"])
def test_simulated_imposter_fails_as_transform_does(lab, field):
    """Imposter is Transform as it comes in: it fails against a mon that has Transformed already or is out of reach
    (Fly / Dig: CheckHiddenOpponent), in the AI's sim as in the engine."""
    lab.silence()
    lab.ability("ImposterPokemon", "MILOTIC")
    assert entry_differences(lab, mon("SNORLAX", "TACKLE", "REST"), mon("MILOTIC"), **field) == {}


@pytest.mark.parametrize("foe", [None, "Scrappy", "Oblivious", "Contrary", "Resilience"])
def test_simulated_menace_matches_the_engine(lab, foe):
    """Menace (Attack and Speed -1) in the AI's matchup sim, for its candidates and the player's mons coming in:
    Scrappy / Oblivious keep the Attack, Contrary raises both, Resilience keeps both."""
    lab.silence()
    lab.ability("MenacePokemon", "MILOTIC")
    if foe:
        lab.ability(f"{foe}Pokemon", "SNORLAX")
    for field in ENTRY_FIELDS.values():
        assert entry_differences(lab, mon("SNORLAX", item="LEFTOVERS"), mon("MILOTIC", status="BRN"), **field) == {}
    assert player_entry_differences(lab, mon("MILOTIC"), mon("SNORLAX")) == {}


@pytest.mark.parametrize("player, worth", [("MACHAMP", 255 // 16), ("ALAKAZAM", 255 // 16), (None, 0)])
def test_menace_is_worth_its_drops_to_the_ai(lab, player, worth):
    """MSim_StatDropValue: Menace's Speed drop is worth +1/16 against any attacker (not on a Contrary mon), and
    the AI doesn't send it in against a Contrary mon (IsBadEntryVsContrary)."""
    fearow = lab.game.mon_id(SPECIES["FEAROW"])
    lab.silence()
    contrary = player is None
    player = player or "MACHAMP"
    if contrary:
        lab.ability("ContraryPokemon", player)
    moves = {"MACHAMP": "CLOSE_COMBAT", "ALAKAZAM": "PSYCHIC_M"}[player]
    lab.setup([mon(player, moves)], [PLAIN, mon("FEAROW")], wBattleHasJustStarted=0)
    lab.run("CalcPlayerStats", turn=PLAYER)
    lab.run("MSim_SaveField")
    lab.run("MSim_LoadCandidate", bc=0x100)
    lab.run("MSim_StatDropValue")
    assert lab.game.gb.register_file.A == worth
    lab.run("IsBadEntryVsContrary", a=fearow)
    assert lab.carry() == contrary


@pytest.mark.parametrize("item", ["RAIN_SHARD", "SUN_SHARD", "SAND_SHARD", "FROST_SHARD"])
def test_simulated_entry_items_match_the_engine(lab, item):
    lab.silence()
    for field in ({}, *WEATHER.values()):
        assert entry_differences(lab, mon("SNORLAX"), mon("MILOTIC", item=item), **field) == {}


@pytest.mark.parametrize("ability", ["Contrary", "Resilience", "MagicGuard", "Levitate", "Serenity", "Immunity", "LeafGuard"])
def test_simulated_hazards_know_the_candidates_ability(lab, ability):
    lab.silence()
    lab.ability(f"{ability}Pokemon", "MILOTIC")
    for field in (*HAZARDS.values(), {**HAZARDS["all hazards"], **WEATHER["SUN"]}):
        assert entry_differences(lab, mon("SNORLAX"), mon("MILOTIC"), **field) == {}, field


def test_a_sun_shard_doesnt_hide_the_sticky_web(lab):
    # (Unburden's +2 comes on top of the web's -1)
    lab.silence()
    lab.ability("UnburdenPokemon", "MILOTIC")
    assert entry_differences(lab, mon("SNORLAX"), mon("MILOTIC", item="SUN_SHARD"), **HAZARDS["sticky_web"]) == {}


@pytest.mark.parametrize("species, fell", [("MILOTIC", True), ("METAGROSS", False)])
def test_sticky_web_keeps_the_turn_and_only_says_what_happened(lab, species, fell):
    lab.silence()
    said = []
    lab.game.gb.hook_register(*lab.game.symbol("BattleTextbox"), lambda _: said.append(1), None)
    lab.setup([PLAIN], [mon(species)], wBattleHasJustStarted=0, **HAZARDS["sticky_web"])
    lab.run("SpikesDamage", turn=ENEMY)
    lab.game.gb.hook_deregister(*lab.game.symbol("BattleTextbox"))
    assert lab.game.gb.memory[lab.game.symbol("hBattleTurn")[1]] == ENEMY
    assert lab.game.read_raw("wEnemyStatLevels", 7)[2] == (6 if fell else 7)
    assert bool(said) == fell


def test_kings_rock_doesnt_flinch_an_unshaken_mon(lab):
    lab.silence()
    for ability, flinched in ((None, True), ("Unshaken", False)):
        if ability:
            lab.ability(f"{ability}Pokemon", "SNORLAX")
        lab.setup([mon("SNORLAX")], [mon("MACHAMP", item="KINGS_ROCK")])
        lab.run("BattleCommand_HeldFlinch", turn=ENEMY)
        assert bool(lab.game.read_raw("wPlayerSubStatus3", 1)[0] & bit("SUBSTATUS_FLINCHED")) == flinched


def test_a_fainted_magic_guard_mon_counts_as_fainted_at_the_end_of_its_turn(lab):
    lab.silence()
    lab.ability("MagicGuardPokemon", "MILOTIC")
    for hp in (0, 1):
        lab.setup([mon("MILOTIC", hp=hp)], [PLAIN])
        lab.run("ResidualDamage", turn=PLAYER)
        assert bool(lab.game.gb.register_file.F & 0x80) == (hp == 0)


ENTERED_PLAYER = {"wBattleMonHP": 2, "wBattleMonItem": 1, "wBattleMonStatus": 1, "wBattleMonAttack": 10, "wPlayerStatLevels": 7,
                  "wBattleMonType": 2, "wEnemyMonAttack": 10, "wEnemyStatLevels": 7, "wEnemyTauntCount": 1,
                  "wEnemySubStatus4": 1, "wBattleWeather": 1, "wWeatherCount": 1, "wTrickRoomCount": 1}


def player_entry_differences(lab, player, enemy, **fields):
    """The same for one of the player's mons coming in (MSim_LoadPlayerMon)."""
    results = []
    for team in ([player], [PLAIN, player]):
        lab.setup(team, [enemy], **fields, wBattleHasJustStarted=0)
        lab.run("CalcEnemyStats", turn=ENEMY)
        if len(team) == 1:
            lab.run("CalcPlayerStats", turn=PLAYER)
            lab.run("SpikesDamage", turn=PLAYER)
        else:
            lab.run("MSim_LoadPlayerMon", bc=1)
        out = {name: lab.game.read_raw(name, size) for name, size in ENTERED_PLAYER.items()}
        for name in ("wPlayerScreens", "wEnemyScreens"):
            out[name] = lab.game.read_raw(name, 1)[0] & LASTING
        if out["wBattleWeather"] == b"\0":
            out["wWeatherCount"] = b""
        results.append(out)
    real, guess = results
    return {name: (real[name], guess[name]) for name in real if real[name] != guess[name]}


PLAYER_ENTRY = [(None, s) for s in ENTRY_MONS] + [(a, "MILOTIC") for a in (
    "Drizzle", "Drought", "SandStream", "SnowWarning", "NaturalCure", "Seedfall", "DefenseMode", "Fortify", "BattleStance", "BattleDrive",
    "FadeIn", "Download", "Intimidate", "Menace", "StiflingAura", "InfernalHowl", "CleanSweep", "LightBarrier", "ReflectBarrier", "ChronoShift",
    "Sanctuary", "FogOfWar", "Siegebreaker", "Provocateur", "Contrary", "Resilience", "MagicGuard", "Levitate", "Serenity", "Immunity")]


@pytest.mark.parametrize("field", ["clear", "rain", "screens", "boosted enemy", "enemy's Substitute", *HAZARDS])
def test_the_players_simulated_switch_in_matches_the_engine(lab, field):
    fields = {**ENTRY_FIELDS, **{name: {"wPlayerScreens": f["wEnemyScreens"]} for name, f in HAZARDS.items()},
              "boosted enemy": {"wEnemyStatLevels": bytes([9, 7, 8, 7, 6, 7, 7])},
              "enemy's Substitute": {"wEnemySubStatus4": bit("SUBSTATUS_SUBSTITUTE"), "wEnemySubstituteHP": 40}}[field]
    out = []
    for ability, species in PLAYER_ENTRY:
        for status in (None, "PAR", "BRN"):  # (and a Choice Scarf)
            lab.unpatch()
            lab.silence()
            if ability:
                lab.ability(f"{ability}Pokemon", species)
            changed = player_entry_differences(lab, mon(species, item="CHOICE_SCARF" if status else None, status=status), mon("SNORLAX", status=status), **fields)
            if changed:
                out.append((ability, species, status, changed))
    assert out == []


def test_a_mon_that_comes_in_isnt_trapped(lab):
    # a switch ends both sides' traps, in the simulation too
    lab.silence()
    trapped = {"wPlayerWrapCount": 4, "wEnemyWrapCount": 4}
    lab.setup([mon("MILOTIC")], [PLAIN, mon("MILOTIC")], **trapped)
    lab.run("MSim_SaveField")
    lab.run("MSim_LoadCandidate", bc=0x100)
    lab.run("MSim_CandidateDamages")
    assert lab.game.read_raw("wMSimTrapTurns", 1) == b"\0"
    lab.run("MSim_RestoreField")
    assert lab.game.read_raw("wPlayerWrapCount", 2) == b"\4\4"


# Decisions

def test_a_moves_simulation_doesnt_depend_on_the_moves_before_it(lab):
    # Rain changes the player's best move, whose contact and Knock Off flags stayed for the next move
    lab.silence()
    moves = ["TRICK_ROOM", "CALM_MIND", "RAIN_DANCE", "HYPER_BEAM"]
    seen = set()
    for n in range(4):
        order = moves[n:] + moves[:n]
        lab.setup([mon("AERODACTYL", "SHADOW_BALL", "KNOCK_OFF", "SURF", "SWORDS_DANCE", item="FOCUS_SASH")],
                  [mon("UMBREON", *order, item="ROCKY_HELMET", hp=0.6)])
        lab.run("AI_SimMoveChoice")
        dealt = dict(zip(order, lab.game.read_raw("wMSimSlotDealt", 4)))
        seen.add(tuple(dealt[move] for move in moves))
    assert len(seen) == 1


@pytest.mark.parametrize("move, hp, lives", [("HYPER_BEAM", 0.1, False), ("HYPER_BEAM", 1, True), ("TACKLE", 0.05, False), ("TACKLE", 1, True)])
def test_a_slow_pivot_must_live_the_players_recharge_move_too(lab, move, hp, lives):
    lab.silence()
    lab.setup([mon("SALAMENCE", move)], [mon("SNORLAX", "U_TURN", hp=hp)])
    lab.run("MSim_SetupActive")
    lab.run("MSim_SlowPivot")
    assert lab.carry() == lives


@pytest.mark.parametrize("pivot", ["U_TURN", "FLIP_TURN"])
@pytest.mark.parametrize("hp, lives", [(0.05, False), (1, True)])
def test_the_sim_plays_every_pivot_move(lab, pivot, hp, lives):
    lab.silence()
    lab.setup([mon("SALAMENCE", "TACKLE")], [mon("SNORLAX", pivot, hp=hp)])
    lab.run("MSim_SetupActive")
    lab.run("MSim_SlowPivot")
    assert lab.carry() == lives


FIGHTS = {
    "attack": ([mon("SNORLAX", "TACKLE", "EARTHQUAKE", "REST", "CURSE")], [mon("MACHAMP", "CLOSE_COMBAT", "EARTHQUAKE", "TOXIC")]),
    "status": ([mon("MILOTIC", "SURF", "RECOVER", "ICE_BEAM")], [mon("SNORLAX", "TOXIC", "REST", "TACKLE")]),
    "switch": ([mon("JOLTEON", "THUNDERBOLT", "SHADOW_BALL")], [mon("GYARADOS", "SURF", "TACKLE"), mon("GARCHOMP", "EARTHQUAKE", "DRAGON_CLAW")]),
}


@pytest.mark.parametrize("fight", FIGHTS)
def test_the_players_action_this_turn_never_changes_the_ais_choice(lab, fight):
    lab.silence()
    game, mem = lab.game, lab.game.gb.memory
    player, enemy = FIGHTS[fight]
    player = player + [mon("SNORLAX", "TACKLE")]
    decision = lambda: tuple(game.read_raw(name, 1)[0] for name in (
        "wCurEnemyMove", "wCurEnemyMoveNum", "wAITeleportPlan", "wEnemySwitchMonIndex"))
    # (no menu: the AI thinks, then scf, ret: BattleTurn stops there. test_battle_menu_thinking.py plays the real one)
    lab.patch("BattleMenu", bytes([0xCD, *game.symbol("AI_Think")[1].to_bytes(2, "little"), 0x37, 0xC9]))
    lab.patch("AI_Switch", b"\xc9")
    lab.setup(player, enemy, wEnemyTurnsTaken=3, wPlayerTurnsTaken=3)
    lab.run("BattleTurn", limit=6000)
    before = decision()
    assert before[0] in game.read_raw("wEnemyMonMoves", 4)
    assert (before[2] == battle_const("AI_TELEPORT_PLAN_SWITCH")) == (fight == "switch")
    at_menu = game.save_state()
    use, item, switch = (battle_const(f"BATTLEPLAYERACTION_{a}") for a in ("USEMOVE", "USEITEM", "SWITCH"))
    for action, slot in [(use, n) for n in range(len(player[0].moves))] + [(item, 0), (switch, 0)]:
        game.load_state(at_menu)
        game.write_raw("wBattlePlayerAction", bytes([action]))
        if action == use:
            game.write_raw("wCurMoveNum", bytes([slot]))
            game.write("wCurPlayerMove", [MOVES[player[0].moves[slot]]])
            lab.run("UpdateMoveData", turn=PLAYER)
        lab.run("DetermineMoveOrder")
        lab.run("ParseEnemyAction")
        lab.run("TryEnemySwitch")
        assert decision() == before, (action, slot)


# What the battle menu leaves in RAM while the AI thinks behind it (core.asm: AI_Think with the menu open), or from the
# last turn's choice: none of it may change the decision. (wCurMoveNum only counts when the player is locked into a
# move, Encore or a rampage: not here. The last move it used, wLastPlayerMove and the Counter one, is fair game.)
MENU_LEFTOVERS = [("wCurPlayerMove", "move"), ("wCurMoveNum", range(4)), ("wBattlePlayerAction", range(3)),
                  ("wBattleMenuCursorPosition", range(1, 5)), ("wMenuCursorY", range(1, 5)), ("wCurItem", (0, 1, 0x20)),
                  ("wMenuSelection", (0, 1, 0xff)), ("hJoyPressed", (0, 1, 0x80)), ("hJoyDown", (0, 1, 0x80)),
                  ("hJoypadDown", (0, 1, 0x80))]


@pytest.mark.parametrize("fight", FIGHTS)
def test_menu_leftovers_never_change_the_ais_choice(lab, fight):
    lab.silence()
    game = lab.game
    player, enemy = FIGHTS[fight]
    player = player + [mon("SNORLAX", "TACKLE")]
    rolls = game.symbol("hRandomState")[1]
    seen = set()
    for name, values in MENU_LEFTOVERS:
        if values == "move":
            values = [0] + [MOVES[m] for m in player[0].moves]
        for value in values:
            lab.setup(player, enemy, wEnemyTurnsTaken=3, wPlayerTurnsTaken=3)
            game.write_raw(name, bytes([value & 0xff]))
            choice, _ = lab.think()
            seen.add((choice, bytes(game.gb.memory[rolls:rolls + 4])))
    assert len(seen) == 1, seen


# (what, the player's team, the enemy's, the field, the moves that are right)
RAIN = {"wBattleWeather": battle_const("WEATHER_RAIN"), "wWeatherCount": 4}
STRONG = dict(evs=dict(Attack=252))
SELFPLAY_FAST = {"Speed": 252, "Attack": 252, "SpclAtk": 252}  # (tools/selfplay_ai.py FAST)
CHOICE_LOCKED = {"wEnemySubStatus5": bit("SUBSTATUS_ENCORED"), "wCurEnemyMove": "TACKLE", "wLastEnemyMove": "TACKLE"}
SCENARIOS = [
    ("priority finishes a faster mon", [mon("JOLTEON", "THUNDERBOLT", hp=0.08)],
     [mon("SCIZOR", "BULLET_PUNCH", "X_SCISSOR", "SWORDS_DANCE", "ROOST", hp=0.3)], {}, "BULLET_PUNCH"),
    ("no Toxic into Steel", [mon("AGGRON", "STONE_EDGE", "EARTHQUAKE")], [mon("UMBREON", "TOXIC", "CRUNCH")], {}, "CRUNCH"),
    ("Toxic for a wall", [mon("SNORLAX", "TACKLE")], [mon("UMBREON", "TOXIC", "TACKLE", "PROTECT")], {}, "TOXIC"),
    ("no Thunder Wave into Ground", [mon("GARCHOMP", "EARTHQUAKE")], [mon("MILOTIC", "THUNDER_WAVE", "ICE_BEAM", "RECOVER")], {}, "ICE_BEAM"),
    ("no second screen", [mon("SNORLAX", "TACKLE")], [mon("MILOTIC", "REFLECT", "SURF")],
     {"wEnemyScreens": bit("SCREENS_REFLECT"), "wEnemyReflectCount": 4}, "SURF"),
    ("no weather that is up", [mon("SNORLAX", "TACKLE")], [mon("MILOTIC", "RAIN_DANCE", "SURF")], RAIN, "SURF"),
    ("no setting up about to faint", [mon("JOLTEON", "THUNDERBOLT")], [mon("GYARADOS", "DRAGON_DANCE", "SURF", "EARTHQUAKE", hp=0.2)], {}, "EARTHQUAKE"),
    ("Haze a sweeper", [mon("SNORLAX", "BODY_SLAM")], [mon("MILOTIC", "HAZE", "SURF")],
     {"wPlayerStatLevels": bytes([13, 13, 7, 7, 7, 7, 7])}, "HAZE"),
    ("heal before the KO", [mon("SNORLAX", "EARTHQUAKE", "BODY_SLAM", **STRONG)], [mon("MILOTIC", "RECOVER", "SURF", hp=0.4)], {}, "RECOVER"),
    ("no healing at full HP", [mon("SNORLAX", "TACKLE")], [mon("MILOTIC", "RECOVER", "SURF")], {}, "SURF"),
    ("no status into a Substitute", [mon("MACHAMP", "CLOSE_COMBAT")], [mon("GENGAR", "HYPNOSIS", "WILL_O_WISP", "SHADOW_BALL")],
     {"wPlayerSubStatus4": bit("SUBSTATUS_SUBSTITUTE"), "wPlayerSubstituteHP": 20}, "SHADOW_BALL"),
    ("no Transform into a Substitute (D11)", [mon("DRAGONITE", "DRAGON_DANCE", "DRAGON_CLAW")], [mon("DITTO", "TRANSFORM", "TACKLE")],
     {"wPlayerSubStatus4": bit("SUBSTATUS_SUBSTITUTE"), "wPlayerSubstituteHP": 20}, "TACKLE"),
    ("burn a physical attacker", [mon("MACHAMP", "CLOSE_COMBAT", "EARTHQUAKE", **STRONG)], [mon("MILOTIC", "WILL_O_WISP", "SURF", "RECOVER")], {}, "WILL_O_WISP"),
    ("no Sleep Powder on Grass", [mon("VENUSAUR", "GIGA_DRAIN")], [mon("VENUSAUR", "SLEEP_POWDER", "SLUDGE_BOMB")], {}, "SLUDGE_BOMB"),
    ("switch out of a 4x weakness", [mon("JOLTEON", "THUNDERBOLT", "SHADOW_BALL")],
     [mon("GYARADOS", "SURF"), mon("GARCHOMP", "EARTHQUAKE", "DRAGON_CLAW")], {}, "switch GARCHOMP"),
    ("stay in to finish it", [mon("JOLTEON", "THUNDERBOLT", hp=0.1)], [mon("GYARADOS", "AQUA_JET", "EARTHQUAKE"), mon("GARCHOMP", "EARTHQUAKE")], {}, "AQUA_JET"),
    ("coverage over STAB", [mon("SALAMENCE", "DRAGON_CLAW")], [mon("MILOTIC", "SURF", "ICE_BEAM")], {}, "ICE_BEAM"),
    ("no Ground move into Levitate", [mon("MEW", "PSYCHIC_M")], [mon("GARCHOMP", "EARTHQUAKE", "CRUNCH")], {}, "CRUNCH"),
    ("Rapid Spin for the team behind", [mon("SNORLAX")], [mon("STARMIE", "RAPID_SPIN", "SURF"), mon("CHARIZARD", "FLAMETHROWER"), mon("DRAGONITE", "DRAGON_CLAW")],
     {"wEnemyScreens": bit("SCREENS_STEALTH_ROCK") | bit("SCREENS_SPIKES")}, "RAPID_SPIN"),
    ("Rapid Spin keeps the player's hazards (D6)", [mon("SNORLAX"), mon("MACHAMP", "TACKLE"), mon("JOLTEON", "TACKLE"), mon("TYRANITAR", "TACKLE")],
     [mon("STARMIE", "RAPID_SPIN", "SURF"), mon("CHARIZARD", "FLAMETHROWER"), mon("DRAGONITE", "DRAGON_CLAW")],
     {"wEnemyScreens": bit("SCREENS_STEALTH_ROCK") | bit("SCREENS_SPIKES"),
      "wPlayerScreens": bit("SCREENS_STEALTH_ROCK") | bit("SCREENS_SPIKES")}, "RAPID_SPIN"),
    ("hazards against a team", [mon("SNORLAX", "TACKLE"), mon("CHARIZARD", "FLAMETHROWER"), mon("DRAGONITE", "DRAGON_CLAW"), mon("JOLTEON", "THUNDERBOLT")],
     [mon("AGGRON", "STEALTH_ROCK", "TACKLE"), mon("SNORLAX", "TACKLE")], {}, "STEALTH_ROCK"),
    ("no Dream Eater on an awake mon", [mon("SNORLAX", "TACKLE")], [mon("GENGAR", "DREAM_EATER", "SHADOW_BALL", "SLUDGE_BOMB")], {}, "SLUDGE_BOMB"),
    ("set up on a harmless mon that heals", [mon("SNORLAX", "SPLASH", "RECOVER")], [mon("SCIZOR", "SWORDS_DANCE", "BULLET_PUNCH", "X_SCISSOR")], {}, "SWORDS_DANCE"),
    ("Taunt a healer that sets up", [mon("MILOTIC", "RECOVER", "CALM_MIND", "SURF")], [mon("GENGAR", "TAUNT", "TACKLE", "SHADOW_BALL")], {}, "TAUNT"),
    ("no Hyper Beam that doesn't finish", [mon("SNORLAX", "BODY_SLAM")], [mon("DRAGONITE", "HYPER_BEAM", "DRAGON_CLAW")], {}, "DRAGON_CLAW"),
    ("no Counter against a special attacker", [mon("ALAKAZAM", "PSYCHIC_M")], [mon("MACHAMP", "COUNTER", "CLOSE_COMBAT")], {}, "CLOSE_COMBAT"),
    ("no Swagger into Safeguard", [mon("SNORLAX", "TACKLE")], [mon("GENGAR", "SWAGGER", "SHADOW_BALL", "SLUDGE_BOMB")],
     {"wPlayerScreens": bit("SCREENS_SAFEGUARD"), "wPlayerSafeguardCount": 4}, "SLUDGE_BOMB"),
    ("a doomed mon leaves Stealth Rock", [mon("MILOTIC", "SURF"), mon("CHARIZARD", "FLAMETHROWER"), mon("DRAGONITE", "DRAGON_CLAW")],
     [mon("JOLTEON", "STEALTH_ROCK", "TACKLE", hp=0.05)], {}, "STEALTH_ROCK"),
    ("a Taunted doomed mon attacks", [mon("MILOTIC", "SURF"), mon("CHARIZARD", "FLAMETHROWER")],
     [mon("JOLTEON", "STEALTH_ROCK", "THUNDER_WAVE", "TACKLE", hp=0.05)], {"wEnemyTauntCount": 2}, "TACKLE"),
    ("Protect as it comes down from the air", [mon("CHARIZARD", "FLY", "FLAMETHROWER")], [mon("JOLTEON", "PROTECT", "THUNDERBOLT")],
     {"wPlayerSubStatus3": bit("SUBSTATUS_CHARGED") | bit("SUBSTATUS_FLYING"), "wCurPlayerMove": "FLY", "wLastPlayerMove": "FLY"}, "PROTECT"),
    ("no switch to a mon that faints coming in", [mon("STEELIX", "EARTHQUAKE", "ROCK_SLIDE")],
     [mon("SNORLAX", "TACKLE", "EARTHQUAKE", item="CHOICE_BAND"), mon("PIKACHU", "THUNDERBOLT")], CHOICE_LOCKED, "TACKLE"),
    ("out of a move it's locked into for a mon that wins", [mon("STEELIX", "EARTHQUAKE", "ROCK_SLIDE")],
     [mon("SNORLAX", "TACKLE", "EARTHQUAKE", item="CHOICE_BAND"), mon("MILOTIC", "SURF", "RECOVER")], CHOICE_LOCKED, "switch MILOTIC"),
    ("no pivot into a mon in the air", [mon("CHARIZARD", "FLY", "FLAMETHROWER")],
     [mon("JOLTEON", "VOLT_SWITCH", "SHADOW_BALL", hp=0.5), mon("AGGRON", "STONE_EDGE")],
     {"wPlayerSubStatus3": bit("SUBSTATUS_CHARGED") | bit("SUBSTATUS_FLYING"), "wCurPlayerMove": "FLY", "wLastPlayerMove": "FLY"}, "switch AGGRON"),
    ("Counter a physical attacker", [mon("SNORLAX", "BODY_SLAM")], [mon("SNORLAX", "COUNTER", "TACKLE")], {}, "COUNTER"),
    ("no Counter when a physical mon hits with a special move", [mon("MACHAMP", "THUNDERBOLT")],
     [mon("SNORLAX", "COUNTER", "TACKLE")], {}, "TACKLE"),
    ("a likely win over a sure loss", [mon("MILOTIC", "ICE_BEAM", hp=0.5)], [mon("GARCHOMP", "STONE_EDGE", "TACKLE")], {}, "STONE_EDGE"),
    ("a sure win over a likely one", [mon("MILOTIC", "ICE_BEAM", hp=0.3)], [mon("GARCHOMP", "STONE_EDGE", "TACKLE")], {}, "TACKLE"),
    # the player's Counter / Mirror Coat on the turn it's deciding (F89): twice its hit back would knock it out
    ("no physical hit into a lethal Counter", [mon("SNORLAX", "COUNTER", "TACKLE")],
     [mon("SALAMENCE", "EARTHQUAKE", "FLAMETHROWER", hp=0.3)], {}, "FLAMETHROWER"),
    ("no special hit into a lethal Mirror Coat", [mon("SNORLAX", "MIRROR_COAT", "TACKLE")],
     [mon("ALAKAZAM", "PSYCHIC_M", "DRAIN_PUNCH", hp=0.4)], {}, "DRAIN_PUNCH"),
    # (at half HP only Earthquake knocks it out: lower, Body Slam does too and the two winners tie at random)
    ("the stronger move first in Trick Room", [mon("JOLTEON", "THUNDERBOLT", hp=0.5)], [mon("SNORLAX", "QUICK_ATTACK", "BODY_SLAM", "EARTHQUAKE")],
     {"wTrickRoomCount": 255}, "EARTHQUAKE"),
    # (self-play 150.1, F94) staying in costs the Zapdos and leaves the Espeon at a fifth of its HP, but only after its
    # own Life Orb cost: that isn't damage the Zapdos did, so it loses badly and the Houndoom comes in on the Psychic
    ("switch to an immune winner when staying loses badly", [mon("ESPEON", "PSYCHIC_M", "SHADOW_BALL", "CALM_MIND", "RECOVER",
                                                                 item="LIFE_ORB", evs=SELFPLAY_FAST)],
     [mon("ZAPDOS", "THUNDERBOLT", "HURRICANE", "ROOST", "HEAT_WAVE", item="LEFTOVERS", evs=SELFPLAY_FAST, hp=129 / 165),
      mon("HOUNDOOM", "FLAMETHROWER", "DARK_PULSE", "NASTY_PLOT", "SLUDGE_BOMB", item="LIFE_ORB", evs=SELFPLAY_FAST)],
     {}, "switch HOUNDOOM"),
]


@pytest.mark.parametrize("player, enemy, fields, right", [s[1:] for s in SCENARIOS], ids=[s[0] for s in SCENARIOS])
def test_ai_makes_the_clearly_right_choice(lab, player, enemy, fields, right):
    lab.patch("AI_SwitchStayChance", b"\xaf\xc9")  # xor a; ret: no deliberate 10% stay-in roll
    for n in range(5):
        lab.setup(player, enemy, wEnemyTurnsTaken=3, wPlayerTurnsTaken=3, **fields)
        lab.seed(17 * n + 5, 41 * n + 9)
        (kind, name), _ = lab.think()
        assert (name if kind == "move" else f"switch {name}") == right


# The mon it sends out after a faint (FindForcedReplacementInOTParty): a revenge kill, or a safe switch-in
REPLACEMENTS = [
    ("a faster mon finishes it", [mon("MACHAMP", "CLOSE_COMBAT", hp=0.2)],
     [mon("TYRANITAR", "CRUNCH"), mon("JOLTEON", "THUNDERBOLT")], "JOLTEON"),
    ("the same in the other order", [mon("MACHAMP", "CLOSE_COMBAT", hp=0.2)],
     [mon("JOLTEON", "THUNDERBOLT"), mon("TYRANITAR", "CRUNCH")], "JOLTEON"),
    ("priority finishes it", [mon("JOLTEON", "THUNDERBOLT", hp=0.1)],
     [mon("GYARADOS", "SURF"), mon("SCIZOR", "BULLET_PUNCH")], "SCIZOR"),
    ("an immune mon comes in", [mon("ALAKAZAM", "PSYCHIC_M", hp=0.3)],
     [mon("MACHAMP", "CLOSE_COMBAT"), mon("TYRANITAR", "CRUNCH")], "TYRANITAR"),
]


@pytest.mark.parametrize("player, bench, right", [r[1:] for r in REPLACEMENTS], ids=[r[0] for r in REPLACEMENTS])
def test_ai_sends_out_the_clearly_right_mon_after_a_faint(lab, player, bench, right):
    lab.silence()
    enemy = [mon("PIDGEY", "TACKLE", hp=0)] + bench
    for n in range(3):
        lab.setup(player, enemy, wEnemyTurnsTaken=3, wPlayerTurnsTaken=3)
        lab.seed(17 * n + 5, 41 * n + 9)
        lab.run("FindForcedReplacementInOTParty", limit=20000)
        assert enemy[lab.game.gb.register_file.B].species == right


# The player's status moves in the 1-on-1 (MSim_PlayerStatusFind)
PLAYER_STATUS_MOVES = [m for m in ("THUNDER_WAVE", "STUN_SPORE", "SLEEP_POWDER", "SPORE", "HYPNOSIS", "SING", "LOVELY_KISS",
                                   "TOXIC", "WILL_O_WISP") if m in MOVES]
PLAYER_STATUS_FIELD = {
    "plain": {},
    "substitute": dict(wEnemySubStatus4=bit("SUBSTATUS_SUBSTITUTE"), wEnemySubstituteHP=40),
    "safeguard": dict(wEnemyScreens=bit("SCREENS_SAFEGUARD")),
    "poisoned": dict(wEnemyMonStatus=8),
    "sun": WEATHER["SUN"],
}


def player_status_differences(lab, targets, move):
    out = []
    for target in targets:
        for name, field in PLAYER_STATUS_FIELD.items():
            lab.setup([mon("MACHAMP", move)], [mon(target)], wCurPlayerMove=move, **field)
            before = lab.game.read_raw("wEnemyMonStatus", 1)
            lab.run("DoPlayerTurn")
            works = lab.game.read_raw("wEnemyMonStatus", 1) != before
            lab.setup([mon("MACHAMP", move)], [mon(target)], **field)
            lab.run("MSim_PlayerStatusFind")
            if works != (lab.game.read_raw("wMSimPStatusPlans", 1)[0] != 0):
                out.append((move, target, name, works))
    return out


@pytest.mark.parametrize("move", PLAYER_STATUS_MOVES)
def test_the_simulation_knows_which_player_status_moves_work(lab, move):
    lab.silence()
    differences = player_status_differences(lab, TARGETS, move)
    for ability in PLAYER_ABILITIES + ENEMY_ABILITIES:
        lab.unpatch()
        lab.silence()
        lab.ability(f"{ability}Pokemon", "MACHAMP" if ability in ENEMY_ABILITIES else "SNORLAX")
        differences += [(ability, *d) for d in player_status_differences(lab, ("SNORLAX",), move)]
    assert not differences


MSIM_T1_STATUS = 2  # engine/battle/ai/matchup.asm


@pytest.mark.parametrize("move, stat", [("THUNDER_WAVE", "wBattleMonSpeed"), ("WILL_O_WISP", "wBattleMonAttack")])
@pytest.mark.parametrize("target, ability", [("SNORLAX", None), ("SNORLAX", "GutsPokemon"), ("METAGROSS", None)])
def test_a_simulated_status_changes_the_stats_as_the_real_one(lab, target, ability, move, stat):
    lab.silence()
    if ability:
        lab.ability(ability, target)
    team = [mon(target, "EARTHQUAKE")], [mon("UMBREON", move, "TACKLE")]
    lab.setup(*team, wCurEnemyMove=move)
    lab.run("DoEnemyTurn")
    assert lab.game.read_raw("wBattleMonStatus", 1)[0]
    real = lab.word(stat)

    lab.setup(*team)
    seen = []
    address, bank = lab.game.symbol("MSim_RunVsSetup")[::-1]

    def note(_):
        if lab.game.read_raw("wMSimT1Kind", 1)[0] == MSIM_T1_STATUS:
            seen.append(lab.word(stat))

    lab.game.gb.hook_register(bank, address, note, None)
    try:
        lab.think()
    finally:
        lab.game.gb.hook_deregister(bank, address)
    assert seen and set(seen) == {real}


STAT_DROP_FIELD = {
    "plain": {},
    "substitute": dict(wPlayerSubStatus4=bit("SUBSTATUS_SUBSTITUTE"), wPlayerSubstituteHP=200),
    "mist": dict(wPlayerScreens=bit("SCREENS_MIST")),
    "lowest": dict(wPlayerStatLevels=bytes([7, 7, 1, 7, 7, 7, 7])),
}


@pytest.mark.parametrize("field", STAT_DROP_FIELD)
def test_ai_knows_when_a_hit_lowers_speed(lab, field):
    wrong = []
    for species, ability in (("SNORLAX", None), ("SNORLAX", "ResiliencePokemon"), ("SNORLAX", "ContraryPokemon"),
                             ("SNORLAX", "UltimatePokemon"), ("GARDEVOIR", "InfiltratorPokemon")):
        lab.unpatch()
        lab.silence()
        if ability:
            lab.ability(ability, species)
        lab.patch("BattleCommand_DamageVariation", b"\xc9")  # (it would wait for a high roll)
        case = [mon("SNORLAX", "TACKLE")], [mon("GARDEVOIR", "ICY_WIND")]
        lab.setup(*case, wCurEnemyMove="ICY_WIND", **STAT_DROP_FIELD[field])
        before = lab.game.read_raw("wPlayerSpdLevel", 1)[0]
        lab.run("DoEnemyTurn")
        lowered = lab.game.read_raw("wPlayerSpdLevel", 1)[0] < before
        lab.setup(*case, **STAT_DROP_FIELD[field])
        lab.run("AI_StatDropFails", a=battle_const("SPEED"), turn=ENEMY)
        fails = lab.carry()
        if lowered == fails:
            wrong.append((ability, lowered, fails))
    assert not wrong


@pytest.mark.parametrize("item", [None, "LIGHT_BALL"])
def test_a_benched_pikachus_light_ball_counts(lab, item):
    pikachu = mon("PIKACHU", "THUNDERBOLT", item=item)
    out = simulated_damage(lab, pikachu, mon("SNORLAX"), ENEMY)
    lab.setup([mon("SNORLAX")], [mon("SNORLAX"), pikachu])
    lab.run("MSim_SaveField")
    lab.game.write_raw("wMSimCandIndex", b"\1")
    lab.run("MSim_LoadCandidate", bc=0x0100)
    lab.run("MSim_CandidateDamages")
    assert lab.word("wMSimEnemyDmg") == out


def layer(lab, name, player, enemy, **fields):
    """The enemy's move scores after one scoring layer, from 20 each."""
    lab.setup(player, enemy, wEnemyTurnsTaken=3, wPlayerTurnsTaken=3, **fields)
    lab.game.write_raw("wEnemyAIMoveScores", bytes([20] * 4))
    if "wEnemyMonPP" in fields:
        lab.game.write_raw("wEnemyAIMoveScores", bytes(20 if pp else 80 for pp in fields["wEnemyMonPP"]))
    lab.run(name)
    return tuple(lab.game.read_raw("wEnemyAIMoveScores", len(enemy[0].moves)))


def test_types_layer_ignores_fixed_damage_and_unusable_moves(lab):
    # Seismic Toss isn't stronger against Steel
    toss, chop = layer(lab, "AI_Types", [mon("AGGRON")], [mon("MACHAMP", "SEISMIC_TOSS", "CLOSE_COMBAT")])
    assert toss == 20 and chop < 20
    # a resisted move isn't held back by a better one that can't be used
    moves = mon("MILOTIC", "SURF", "ICE_BEAM")
    assert layer(lab, "AI_Types", [mon("VENUSAUR")], [moves])[0] == 21
    assert layer(lab, "AI_Types", [mon("VENUSAUR")], [moves], wEnemyMonPP=bytes([10, 0, 0, 0]))[0] == 20


def test_basic_layer_knows_when_a_hit_doesnt_knock_out(lab):
    enemy = [mon("SCIZOR", "X_SCISSOR", "SPLASH")]
    plain = layer(lab, "AI_Basic", [mon("ALAKAZAM")], enemy)[0]
    sash = layer(lab, "AI_Basic", [mon("ALAKAZAM", item="FOCUS_SASH")], enemy)[0]
    assert plain < sash == 20
    # Solar Beam charges first, except in the sun
    enemy, target = [mon("VENUSAUR", "SOLARBEAM")], [mon("MILOTIC", hp=0.2)]
    assert layer(lab, "AI_Basic", target, enemy)[0] > layer(lab, "AI_Basic", target, enemy, **WEATHER["SUN"])[0]


def test_ai_dances_up_to_two_stages(lab):
    lab.silence()
    team = [mon("SNORLAX")], [mon("DRAGONITE", "DRAGON_DANCE", "DRAGON_CLAW")]
    assert layer(lab, "AI_Smart", *team)[0] < 20
    assert layer(lab, "AI_Smart", *team, wEnemyStatLevels=bytes([9, 7, 9, 7, 7, 7, 7]))[0] > 20


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_a_simulated_focus_sash_is_used_up(lab, side):
    holder = mon("MACHAMP", item="FOCUS_SASH")
    lab.setup(*(([holder], [PLAIN]) if side == PLAYER else ([PLAIN], [holder])))
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.run("MSim_SetupActive")
    lab.game.write_raw("wMSimLuckNext", b"\0")
    saved = []
    for _ in range(2):  # (its HP stay full, as after healing)
        lab.run(f"MSim_{('Player', 'Enemy')[side]}Endures", bc=0x7FFF)
        saved.append(lab.carry())
    assert saved == [True, False]


@pytest.mark.parametrize("cure,ability", [("BattleCommand_HealBell", None), ("KOBoost", "RenewalPokemon"),
                                          ("Hydration_Activate", None), ("Tenacity_Activate", None)])
@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_a_cured_mon_is_as_good_as_new(lab, cure, ability, side):
    # The bad poison's flag goes too (or the next poison is a bad one), and the stats come back.
    lab.silence()
    lab.patch("BattleRandom", b"\xaf\xc9")  # xor a / ret
    if ability:
        lab.ability(ability, "PIKACHU")
    name = ("BattleMon", "EnemyMon")[side]
    speed = {}
    for status in (None, "PSN", "PAR"):
        holder = [Mon("PIKACHU", "TACKLE", status=status)]
        lab.setup(*((holder, [PLAIN]) if side == PLAYER else ([PLAIN], holder)))
        flags = f"w{('Player', 'Enemy')[side]}SubStatus5"
        toxic = 1 << battle_const("SUBSTATUS_TOXIC")
        if status == "PSN":
            lab.game.write_raw(flags, bytes([toxic]))
        if status:
            lab.run(cure, turn=side)
        assert lab.game.read_raw(f"w{name}Status", 1) == b"\0"
        assert not lab.game.read_raw(flags, 1)[0] & toxic, status
        speed[status] = lab.word(f"w{name}Speed")
    assert len(set(speed.values())) == 1, speed


@pytest.mark.parametrize("user,bounces", [("MACHAMP", True), ("HAXORUS", False)])
@pytest.mark.parametrize("move", ["TOXIC", "TAUNT", "SPIKES"])
def test_mold_breaker_gets_a_status_move_past_magic_bounce(lab, user, bounces, move):
    lab.silence()
    lab.setup([Mon("ESPEON", "TACKLE")], [Mon(user, move)])
    lab.enemy_uses(move)
    lab.run("AI_MagicBounceBlocksMove", turn=ENEMY)
    assert lab.carry() == bounces
    # and in the battle
    lab.run("DoEnemyTurn", turn=ENEMY)
    landed = {"TOXIC": "wBattleMonStatus", "TAUNT": "wPlayerTauntCount", "SPIKES": "wPlayerScreens"}[move]
    assert (lab.game.read_raw(landed, 1) != b"\0") != bounces


@pytest.mark.parametrize("item", [None, "CHOICE_SCARF"])
@pytest.mark.parametrize("status", [None, "PAR"])
def test_ai_knows_who_moves_first(lab, item, status):
    # Speed, paralysis, stages, Choice Scarf and Trick Room, on either side.
    lab.silence()
    seen = set()
    for side, foe, stage, trick_room in itertools.product((PLAYER, ENEMY), ("SNORLAX", "PIKACHU", "JOLTEON"),
                                                          (5, 7, 9), (0, 3)):
        holder, other = Mon("MACHAMP", "TACKLE", item=item, status=status), Mon(foe, "TACKLE")
        teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
        lab.setup(*teams, wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", wTrickRoomCount=trick_room)
        lab.game.write_raw(("wPlayerSpdLevel", "wEnemySpdLevel")[side], bytes([stage]))
        lab.run(("CalcPlayerStats", "CalcEnemyStats")[side], turn=side)
        lab.run("DetermineMoveOrder")
        player_first = lab.carry()
        lab.run("DoesAIOutSpeedPlayer", turn=ENEMY)
        assert lab.carry() != player_first, (side, foe, stage, trick_room)
        seen.add(player_first)
    assert seen == {True, False}


def test_a_benched_mons_eviolite_counts(lab):
    # The Everstone is the Eviolite. Snorlax, out now, has no evolution; Chansey, on the bench, has one.
    seen = []
    for item in (None, "EVERSTONE"):
        chansey = mon("CHANSEY", item=item)
        seen.append(simulated_damage(lab, mon("PIKACHU", "TACKLE"), chansey, PLAYER))
        lab.setup([mon("PIKACHU", "TACKLE")], [mon("SNORLAX"), chansey])
        lab.run("MSim_SaveField")
        lab.game.write_raw("wMSimCandIndex", b"\1")
        lab.run("MSim_LoadCandidate", bc=0x0100)
        lab.run("MSim_CandidateDamages")
        assert lab.word("wMSimPlayerDmg") == seen[-1], item
    assert seen[1] < seen[0]


@pytest.mark.parametrize("defense", [60, 120, 180, 240, 300, 600])
def test_eviolite_raises_defense_by_half(lab, defense):
    # at any size: the boost used to add to the low byte alone
    lab.silence()
    seen = []
    for item, value in (("EVERSTONE", defense), (None, defense * 3 // 2)):
        lab.setup([Mon("SNORLAX", "BODY_SLAM")], [Mon("CHANSEY", "TACKLE", item=item)],
                  wEnemyMonDefense=value.to_bytes(2, "big"), wEnemyDefense=value.to_bytes(2, "big"))
        lab.game.write("wCurPlayerMove", [MOVES["BODY_SLAM"]])
        lab.run("UpdateMoveData", turn=PLAYER)
        lab.run("PlayerAttackDamage", turn=PLAYER)
        seen.append(lab.game.gb.register_file.C)  # Defense, as the damage formula gets it
    assert abs(seen[0] - seen[1]) <= 1, seen


PASSED = {"SubStatus1": ("SUBSTATUS_CURSE",), "SubStatus3": ("SUBSTATUS_CONFUSED",),
          "SubStatus4": ("SUBSTATUS_FOCUS_ENERGY", "SUBSTATUS_SUBSTITUTE", "SUBSTATUS_LEECH_SEED"), "SubStatus5": ("SUBSTATUS_TOXIC",)}
NOT_PASSED = {"SubStatus1": ("SUBSTATUS_NIGHTMARE", "SUBSTATUS_IN_LOVE"), "SubStatus5": ("SUBSTATUS_ENCORED",)}


def flag_byte(flags, var):
    return bytes([sum(1 << battle_const(flag) for flag in flags.get(var, ()))])


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_baton_pass_passes_the_same_for_both_sides(lab, side):
    lab.silence()
    for name in ("SetUpBattlePartyMenu", "ForcePickSwitchMonInBattle", "LoadStandardMenuHeader", "CloseWindow",
                 "ClearPalettes", "_LoadBattleFontsHPBar", "GetSGBLayout", "SetDefaultBGPAndOBP", "SendOutMonText",
                 "SendOutPlayerMon", "SlideBattlePicOut", "ShowBattleTextEnemySentOut"):
        lab.patch(name, b"\xc9")
    # (it leaves the enemy's turn set)
    lab.patch("ShowSetEnemyMonAndSendOutAnimation", bytes([0x3E, 1, 0xE0, lab.game.symbol("hBattleTurn")[1] & 0xFF, 0xC9]))
    who, mon_name = (("Player", "Battle"), ("Enemy", "Enemy"))[side]
    team = [Mon("PIKACHU", "BATON_PASS"), Mon("SNORLAX", "TACKLE")]
    lab.setup(*((team, [PLAIN]) if side == PLAYER else ([PLAIN], team)), wCurPartyMon=1)
    stages = bytes([9, 8, 7, 6, 7, 7, 8])
    lab.game.write_raw(f"w{who}StatLevels", stages)
    for n in range(1, 6):
        var = f"SubStatus{n}"
        lab.game.write_raw(f"w{who}{var}", bytes([flag_byte(PASSED, var)[0] | flag_byte(NOT_PASSED, var)[0]]))
    counts = {"SubstituteHP": 40, "TauntCount": 3, "ConfuseCount": 2, "ToxicCount": 4}
    for name, value in counts.items():
        lab.game.write_raw(f"w{who}{name}", bytes([value]))
    lab.run("BattleCommand_BatonPass", turn=side)
    assert lab.game.read_species(f"w{mon_name}MonSpecies") == SPECIES["SNORLAX"]
    assert lab.game.read_raw(f"w{who}StatLevels", 7) == stages
    for n in range(1, 6):
        assert lab.game.read_raw(f"w{who}SubStatus{n}", 1) == flag_byte(PASSED, f"SubStatus{n}"), n
    assert {name: lab.game.read_raw(f"w{who}{name}", 1)[0] for name in counts} == counts


def test_the_players_ordinary_switch_still_clears_everything(lab):
    lab.setup([PLAIN], [PLAIN], wPlayerTauntCount=3)
    lab.game.write_raw("wPlayerSubStatus1", b"\xff" * 5)
    lab.game.write_raw("wEnemySubStatus5", flag_byte({"x": ("SUBSTATUS_CANT_RUN",)}, "x"))
    lab.run("NewBattleMonStatus")
    assert lab.game.read_raw("wPlayerSubStatus1", 5) == bytes(5)
    assert lab.game.read_raw("wPlayerTauntCount", 1) == lab.game.read_raw("wEnemySubStatus5", 1) == b"\0"


@pytest.mark.parametrize("passing", [0, 1])
def test_a_simulated_baton_pass_passes_what_the_engine_does(lab, passing):
    lab.setup([PLAIN], [PLAIN, Mon("SNORLAX", "TACKLE")], wEnemyTauntCount=3, wAIBatonPass=passing)
    lab.run("MSim_SaveField")
    lab.game.write_raw("wMSimSavedLevels", b"\7" * 7)
    lab.game.write_raw("wMSimSavedSubStatus", bytes(
        flag_byte(PASSED, f"SubStatus{n}")[0] | flag_byte(NOT_PASSED, f"SubStatus{n}")[0] for n in range(1, 6)) + b"\1")
    lab.run("MSim_LoadCandidate", bc=0x100)
    expected = b"".join(flag_byte(PASSED, f"SubStatus{n}") for n in range(1, 6)) if passing else bytes(5)
    assert lab.game.read_raw("wEnemySubStatus1", 6) == expected + b"\0"
    assert lab.game.read_raw("wEnemyTauntCount", 1) == (b"\3" if passing else b"\0")


def test_a_passed_substitute_takes_the_hit_as_the_mon_comes_in(lab):
    def lost(substitute):
        lab.setup([Mon("MACHAMP", "BODY_SLAM")], [PLAIN, Mon("SNORLAX", "BODY_SLAM")], wAIBatonPass=1,
                  wMSimMode=1, wEnemySubstituteHP=1)
        lab.run("MSim_SaveField")
        lab.game.write_raw("wMSimSavedLevels", b"\7" * 7)
        lab.game.write_raw("wMSimSavedSubStatus", bytes([0, 0, 0, flag_byte(PASSED, "SubStatus4")[0] & (
            1 << battle_const("SUBSTATUS_SUBSTITUTE")) if substitute else 0, 0, 0]))
        lab.patch("MSim_RunBest", b"\xc9")  # (only the way in)
        lab.patch("MSim_TryResetFirst", b"\xa7\xc9")
        lab.run("MSim_TryCandidate", bc=0x100)
        return lab.word("wEnemyMonHP") - lab.word("wMSimEnemyHP")
    assert lost(False) > 0
    assert lost(True) == 0


@pytest.mark.parametrize("winner", [
    Mon("ALAKAZAM", "PSYCHIC_M", item="LIFE_ORB"),  # it pays 1/10 for its KO, the Snorlax takes a Tackle
    Mon("TAUROS", "DOUBLE_EDGE"),  # Double-Edge's recoil, the same
    Mon("ALAKAZAM", "PSYCHIC_M"),  # (nothing to pay)
])
def test_switch_in_ranking_counts_only_the_damage_the_foe_deals(lab, winner):
    """The switch-in picker ranks winners by the share of HP the player's mon takes off them: what a winner pays
    itself (Life Orb, recoil) still decides whether it wins, but isn't counted as damage taken (wMSimEnemyOwnCost)."""
    lab.setup([Mon("MAGIKARP", "TACKLE", level=30)], [PLAIN, winner, Mon("SNORLAX", "BODY_SLAM")])
    lab.run("AI_MatchupPick", limit=60000)
    assert lab.game.gb.register_file.B == 1  # the first KO, untouched
    assert lab.word("wMSimEnemyOwnCost") == 0  # (reset for the next run)


@pytest.mark.parametrize("player", [
    Mon("ALAKAZAM", "PSYCHIC_M", item="LIFE_ORB"),  # it pays 1/10 for its KO
    Mon("TAUROS", "DOUBLE_EDGE"),  # Double-Edge's recoil, the same
    Mon("ALAKAZAM", "PSYCHIC_M"),  # (nothing to pay)
])
def test_a_mon_knocked_out_before_it_moves_deals_nothing(lab, player):
    """F94 (self-play 201.1), the mirror of F92: what the player's mon pays itself for its hit (Life Orb, recoil) isn't
    damage the AI's mon did. A candidate knocked out before it moves takes 0 off the player's mon, so it isn't the
    "most damage" pick (wMSimBestDealt), however the player's mon got there."""
    lab.setup([player], [PLAIN, Mon("MACHAMP", "CLOSE_COMBAT", level=20)])
    lab.run("AI_MatchupPick", limit=60000)
    assert lab.game.read_raw("wMSimBestDealt", 1)[0] == 0
    assert lab.game.read_raw("wMSimDealtIndex", 1)[0] == 0xFF


def test_a_player_mon_that_ends_above_its_start_hp_took_nothing(lab):
    """F93: the share of the player's HP a losing run took off was its HP before less its HP after, with no floor: a
    player's mon that healed past where it started (here its Leftovers, while the candidate only Splashes) wrapped
    round to 'all of it' (255), so the candidate looked like the one that does the most damage."""
    lab.setup([Mon("BLISSEY", "SEISMIC_TOSS", item="LEFTOVERS", hp=0.9)], [PLAIN, Mon("MAGIKARP", "SPLASH")])
    lab.run("AI_MatchupPick", limit=60000)
    assert lab.game.read_raw("wMSimBestDealt", 1)[0] == 0
    assert lab.game.read_raw("wMSimDealtIndex", 1)[0] == 0xFF


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, ultimate", [("MEWTWO", True), ("ALAKAZAM", False)])
@pytest.mark.parametrize("routine", ["LifeOrb", "MoveRecoil"])
def test_simulated_ultimate_takes_no_recoil_or_life_orb_cost(lab, side, species, ultimate, routine):
    """N16 (docs/engine_audit.md), the AI's copy: MSim_*LifeOrb and MSim_*MoveRecoil leave an Ultimate mon's HP alone,
    as BattleCommand_CheckFaint and BattleCommand_Recoil do."""
    lab.silence()
    who, other = mon(species, "DOUBLE_EDGE", item="LIFE_ORB"), mon("SNORLAX")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])))
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    prefix = ("Player", "Enemy")[side]
    if routine == "MoveRecoil":
        lab.game.write_raw("wMSimRecoil", bytes([1 << (1 if side == PLAYER else 0)]))  # MSIM_P / MSIM_E_RECOIL_F
        lab.game.write_raw("wMSimRecharge", b"\0")
        lab.game.write_raw("wMSimFlags", b"\0")
    before = lab.word(f"wMSim{prefix}HP")
    lab.run(f"MSim_{prefix}{routine}", bc=60)
    assert (lab.word(f"wMSim{prefix}HP") < before) == (not ultimate)


@pytest.mark.parametrize("ability", [None, "Intimidate", "Menace", "StiflingAura", "InfernalHowl"])
def test_simulated_mist_stops_entry_drops(lab, ability):
    """D12 (docs/battle_audit.md): Mist stops the entry abilities' drops and Sticky Web's, in the AI's sim as in the
    engine, for its candidates and the player's mons coming in."""
    lab.silence()
    if ability:
        lab.ability(f"{ability}Pokemon", "MILOTIC")
    mist, web = bit("SCREENS_MIST"), bit("SCREENS_STICKY_WEB")
    for player_side in (mist, mist | web, 0):
        for enemy_side in (mist | web, web, mist):
            fields = dict(wPlayerScreens=player_side, wEnemyScreens=enemy_side)
            assert entry_differences(lab, mon("SNORLAX", item="LEFTOVERS"), mon("MILOTIC"), **fields) == {}, fields
            assert player_entry_differences(lab, mon("MILOTIC"), mon("SNORLAX"), **fields) == {}, fields


@pytest.mark.parametrize("remover, used", [("RAPID_SPIN", True), ("DEFOG", False)])
def test_hazard_removal_spins_even_with_the_players_hazards_up(lab, remover, used):
    """D6 (docs/battle_audit.md): Rapid Spin clears only its user's side, so AI_HazardRemoval uses it (here on a losing
    1-on-1 with no chip) even when as many of the player's mons would walk into its hazards; Defog, which clears those
    too, still waits."""
    lab.silence()
    hazards = bit("SCREENS_STEALTH_ROCK") | bit("SCREENS_SPIKES")
    lab.setup([mon("SNORLAX", "TACKLE"), mon("MACHAMP", "TACKLE"), mon("JOLTEON", "TACKLE"), mon("TYRANITAR", "TACKLE")],
              [mon("STARMIE", remover, "SURF"), mon("CHARIZARD", "FLAMETHROWER"), mon("DRAGONITE", "DRAGON_CLAW")],
              wEnemyScreens=hazards, wPlayerScreens=hazards, wEnemyTauntCount=0)
    lab.game.write_raw("wEnemyAIMoveScores", bytes([20] * 4))
    lab.game.write_raw("wMSimMoveWinsVs", b"\0")
    lab.game.write_raw("wMSimBestDealt", b"\0")
    lab.run("AI_HazardRemoval")
    assert (lab.game.read_raw("wEnemyAIMoveScores")[0] == 1) == used


@pytest.mark.parametrize("item", ["SUN_SHARD", "RAIN_SHARD"])
def test_simulated_unburden_after_a_shard_matches_the_engine(lab, item):
    """D9 (docs/battle_audit.md): an Unburden mon that uses up its weather shard on the way in gets +2 Speed, in the
    AI's sim as in the engine: its candidates (MSim_EntryShard) and the player's mons (MSim_PlayerShard)."""
    lab.silence()
    lab.ability("UnburdenPokemon", "MILOTIC")
    assert entry_differences(lab, mon("SNORLAX"), mon("MILOTIC", item=item)) == {}
    assert player_entry_differences(lab, mon("MILOTIC", item=item), mon("SNORLAX")) == {}



@pytest.mark.parametrize("quick", ["QUICK_CLAW", "Quick Draw"])
def test_ai_knows_who_moves_first_with_a_quick_item_or_ability(lab, quick):
    """The Trick Room pairs (docs/battle_audit.md Next): a Quick Claw or Quick Draw mon, either side, in Trick Room
    or not. The AI counts on neither roll (N15), so with a roll that doesn't land (255: Quick Claw's 1/5 and Quick
    Draw's 1/3 both miss) it must agree with DetermineMoveOrder."""
    lab.silence()
    if quick == "Quick Draw":
        lab.ability("QuickDrawPokemon", "MACHAMP")
    item = quick if quick == "QUICK_CLAW" else None
    seen = set()
    for side, foe, trick_room in itertools.product((PLAYER, ENEMY), ("SNORLAX", "JOLTEON"), (0, 3)):
        holder, other = Mon("MACHAMP", "TACKLE", item=item), Mon(foe, "TACKLE")
        teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
        lab.setup(*teams, wBattlePlayerAction=0, wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE",
                  wTrickRoomCount=trick_room)
        lab.patch("BattleRandom", b"\x3e\xff\xc9")  # ld a, 255 / ret
        lab.run("DetermineMoveOrder", limit=60000)
        player_first = lab.carry()
        lab.run("DoesAIOutSpeedPlayer", turn=ENEMY)
        assert lab.carry() != player_first, (side, foe, trick_room)
        seen.add(player_first)
    assert seen == {True, False}
