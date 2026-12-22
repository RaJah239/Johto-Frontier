"""End-of-turn held items (engine/battle/turn_end_effects.asm) in real battles."""

import pytest

from battle_setup import start_wild_battle, MENU_PRESS_FRAMES
from harness import MOVES, Game
from opening import reach_town

TACKLE, GROWL, PROTECT = MOVES["TACKLE"], MOVES["GROWL"], MOVES["PROTECT"]
FLAME_ORB, MYSTERYBERRY, TOXIC_ORB = 0x91, 0x96, 0x98
FROST_SHARD, RAIN_SHARD, SUN_SHARD, SAND_SHARD = 0x2C, 0x31, 0x33, 0x35
WEATHER_NONE, WEATHER_RAIN, WEATHER_SUN, WEATHER_SANDSTORM, WEATHER_SNOW = range(5)
FIRE, POISON, STEEL = 0x14, 0x03, 0x09
PSN, BRN = 0x08, 0x10


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def begin(game, state, *, moves, pp, item=0, enemy_item=0):
    """Battle where the lead's move 1 is used and the foe only Growls."""
    game.load_state(state)
    game.write("wPartyMon1Moves", list(moves) + [0] * (4 - len(moves)))
    game.write("wPartyMon1PP", bytes(pp) + bytes(4 - len(pp)))
    game.write("wPartyMon1Item", bytes((item,)))
    start_wild_battle(game)
    game.write("wEnemyMonMoves", bytes((GROWL, 0, 0, 0)))
    game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
    game.write("wEnemyMonItem", bytes((enemy_item,)))


def take_turn(game):
    game.hits.discard("BattleMenu")
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    game.press("a", MENU_PRESS_FRAMES, 30)  # move 1
    game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")


def test_mysteryberry_restores_empty_move_and_is_consumed(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT, TACKLE), pp=(5, 0), item=MYSTERYBERRY)
        assert game.read("wBattleMonItem") == bytes((MYSTERYBERRY,))
        take_turn(game)
        assert game.read("wBattleMonPP", 2) == bytes((4, 5))
        assert game.read("wPartyMon1PP", 2) == bytes((4, 5))
        assert game.read("wBattleMonItem") == b"\x00"
        assert game.read("wPartyMon1Item") == b"\x00"


def test_mysteryberry_restores_only_first_empty_move_and_keeps_pp_ups(town_state):
    with Game() as game:
        # Two empty moves: one gets +5, the other waits; PP Up bits survive
        begin(game, town_state, moves=(PROTECT, TACKLE, GROWL), pp=(5, 0x40, 0), item=MYSTERYBERRY)
        take_turn(game)
        assert game.read("wPartyMon1PP", 3) == bytes((4, 0x45, 0))
        assert game.read("wBattleMonPP", 3) == bytes((4, 0x45, 0))
        assert game.read("wBattleMonItem") == b"\x00"


def test_mysteryberry_kept_when_no_move_is_empty(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT, TACKLE), pp=(5, 3), item=MYSTERYBERRY)
        take_turn(game)
        assert game.read("wBattleMonPP", 2) == bytes((4, 3))
        assert game.read("wBattleMonItem") == bytes((MYSTERYBERRY,))
        assert game.read("wPartyMon1Item") == bytes((MYSTERYBERRY,))


def test_mysteryberry_used_when_the_turns_own_move_empties_it(town_state):
    with Game() as game:
        # Protect used its last PP this turn: berry must refill it
        begin(game, town_state, moves=(PROTECT,), pp=(1,), item=MYSTERYBERRY)
        take_turn(game)
        assert game.read("wBattleMonPP", 1) == b"\x05"
        assert game.read("wBattleMonItem") == b"\x00"


def test_enemy_mysteryberry_restores_wild_mon_pp(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), enemy_item=MYSTERYBERRY)
        game.write("wEnemyMonMoves", bytes((GROWL, TACKLE, 0, 0)))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wWildMonMoves", bytes((GROWL, TACKLE, 0, 0)))
        game.write("wWildMonPP", b"\x20\x00\x00\x00")
        take_turn(game)
        assert game.read("wEnemyMonPP", 2)[1] == 5
        assert game.read("wWildMonPP", 2)[1] == 5
        assert game.read("wEnemyMonItem") == b"\x00"


def test_flame_orb_burns_holder_after_turn(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=FLAME_ORB)
        game.write("wBattleMonType1", bytes((0x00, 0x00)))  # Normal: not immune
        assert game.read("wBattleMonStatus") == b"\x00"
        take_turn(game)
        assert game.read("wBattleMonStatus") == bytes((BRN,))
        assert game.read("wPartyMon1Status") == bytes((BRN,))


def test_flame_orb_does_not_burn_fire_type(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=FLAME_ORB)
        game.write("wBattleMonType1", bytes((FIRE, FIRE)))
        take_turn(game)
        assert game.read("wBattleMonStatus") == b"\x00"


def test_flame_orb_does_not_overwrite_existing_status(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=FLAME_ORB)
        game.write("wBattleMonStatus", bytes((PSN,)))
        take_turn(game)
        assert game.read("wBattleMonStatus") == bytes((PSN,))


def test_toxic_orb_badly_poisons_holder_after_turn(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=TOXIC_ORB)
        game.write("wBattleMonType1", bytes((0x00, 0x00)))
        take_turn(game)
        assert game.read("wBattleMonStatus") == bytes((PSN,))
        assert game.read("wPlayerSubStatus5")[0] & 1  # SUBSTATUS_TOXIC


@pytest.mark.parametrize("types", [(POISON, POISON), (STEEL, STEEL)], ids=["poison", "steel"])
def test_toxic_orb_does_not_poison_immune_types(town_state, types):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=TOXIC_ORB)
        game.write("wBattleMonType1", bytes(types))
        take_turn(game)
        assert game.read("wBattleMonStatus") == b"\x00"


def test_enemy_flame_orb_burns_wild_mon(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), enemy_item=FLAME_ORB)
        game.write("wEnemyMonType1", bytes((0x00, 0x00)))
        take_turn(game)
        assert game.read("wEnemyMonStatus") == bytes((BRN,))


@pytest.mark.parametrize("shard,weather", [
    (RAIN_SHARD, WEATHER_RAIN), (SUN_SHARD, WEATHER_SUN),
    (SAND_SHARD, WEATHER_SANDSTORM), (FROST_SHARD, WEATHER_SNOW)],
    ids=["rain", "sun", "sand", "snow"])
def test_weather_shard_sets_weather_on_entry_and_is_consumed(town_state, shard, weather):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,), item=shard)
        assert game.read("wBattleWeather") == bytes((weather,))
        assert game.read("wBattleMonItem") == b"\x00"
        assert game.read("wPartyMon1Item") == b"\x00"


@pytest.mark.parametrize("shard,weather", [
    (RAIN_SHARD, WEATHER_RAIN), (SUN_SHARD, WEATHER_SUN),
    (SAND_SHARD, WEATHER_SANDSTORM), (FROST_SHARD, WEATHER_SNOW)],
    ids=["rain", "sun", "sand", "snow"])
def test_weather_shard_given_mid_battle_fires_at_turn_end(town_state, shard, weather):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,))
        assert game.read("wBattleWeather") == b"\x00"
        game.write("wBattleMonItem", bytes((shard,)))
        game.write("wPartyMon1Item", bytes((shard,)))
        take_turn(game)
        assert game.read("wBattleWeather") == bytes((weather,))
        assert game.read("wBattleMonItem") == b"\x00"
        assert game.read("wPartyMon1Item") == b"\x00"


def test_weather_shard_kept_when_that_weather_is_already_up(town_state):
    with Game() as game:
        begin(game, town_state, moves=(PROTECT,), pp=(5,))
        game.write("wBattleWeather", bytes((WEATHER_SUN,)))
        game.write("wWeatherCount", b"\xff")
        game.write("wBattleMonItem", bytes((SUN_SHARD,)))
        game.write("wPartyMon1Item", bytes((SUN_SHARD,)))
        take_turn(game)
        # only the normal end-of-turn tick: the shard did not reset it to 8
        assert game.read("wWeatherCount") == b"\xfe"
        assert game.read("wBattleMonItem") == bytes((SUN_SHARD,))
        assert game.read("wPartyMon1Item") == bytes((SUN_SHARD,))
        assert game.read("wBattleMonItem") == bytes((SUN_SHARD,))
        assert game.read("wBattleWeather") == bytes((WEATHER_SUN,))
