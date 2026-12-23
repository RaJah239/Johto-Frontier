"""The battle audit (docs/battle_audit.md): the engine's rules against the AI's copies."""

import itertools

import pytest

from battle_lab import ENEMY, PLAYER, STATUS, Lab, Mon, base_battle, battle_const
from harness import Game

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
