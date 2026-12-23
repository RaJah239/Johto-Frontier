"""The battle audit (docs/battle_audit.md): the engine's rules against the AI's copies."""

import itertools

import pytest

from battle_lab import ENEMY, PLAYER, STATUS, Lab, Mon, base_battle, battle_const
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
