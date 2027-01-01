"""No random wild encounters on a step, on land or water: wild Pokémon only
wander (engine/overworld/wild_spawns.asm). Sweet Scent still finds them."""

import pytest

from battle_setup import block_wild_spawns, queue_script
from harness import Game
from test_wild_spawns import collision_at, route_state, warp_to_route  # noqa: F401 (fixture)

PLAYER_NORMAL, PLAYER_SURF = 0, 4
COLL_FLOOR, COLL_TALL_GRASS, COLL_LONG_GRASS, COLL_WATER = 0x00, 0x18, 0x14, 0x29
CAVE, ROUTE = 4, 2  # wEnvironment
PLAYEREVENTS_WILD = 1 << 4  # the old wild-encounter bit of wEnabledPlayerEvents
RATES = ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate", "wWaterEncounterRate")


GRASS = (COLL_TALL_GRASS, COLL_LONG_GRASS)
ROW = 4  # grass tiles in a row to walk on


def max_rates(game):
    for name in RATES:
        game.write(name, b"\xff")


def warp_to_grass_row(game):
    """Warp to the left end of a row of ROW grass tiles on Route 1."""
    warp_to_route(game)
    w, h = game.read("wMapWidth")[0], game.read("wMapHeight")[0]
    for y in range(4, 4 + 2 * h):
        for x in range(4, 4 + 2 * w - ROW):
            if all(collision_at(game, x + i, y) in GRASS for i in range(ROW)):
                warp_to_route(game, x - 4, y - 4)
                assert collision_at(game, game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4) in GRASS
                return
    raise AssertionError("no grass row")


@pytest.mark.parametrize("state, coll, environment", [
    (PLAYER_NORMAL, COLL_TALL_GRASS, ROUTE),
    (PLAYER_NORMAL, COLL_LONG_GRASS, ROUTE),
    (PLAYER_NORMAL, COLL_FLOOR, CAVE),
    (PLAYER_SURF, COLL_WATER, ROUTE),
], ids=["tall-grass", "long-grass", "cave-floor", "surfing"])
def test_a_step_never_rolls_a_wild_encounter(route_state, state, coll, environment):
    """CheckTileEvent, with only wild encounters enabled (as a step used to
    roll them) and every rate at its highest, picks no wild Pokémon."""
    with Game() as game:
        game.load_state(route_state)
        game.hook("ChooseWildEncounter")
        game.hits.discard("ChooseWildEncounter")
        writes = {"wEnabledPlayerEvents": bytes((PLAYEREVENTS_WILD,)), "wPlayerState": bytes((state,)),
                  "wPlayerTileCollision": bytes((coll,)), "wEnvironment": bytes((environment,)),
                  "wRepelEffect": b"\x00", "wStatusFlags2": b"\x00"}
        writes.update({name: b"\xff" for name in RATES})
        for _ in range(64):
            assert not game.call("CheckTileEvent", writes=writes)["carry"]
        assert "ChooseWildEncounter" not in game.hits


def test_random_encounter_routines_are_gone(route_state):
    with Game() as game:
        for name in ("RandomEncounter", "TryWildEncounter", "WildBattleScript", "CheckWildEncounterCooldown"):
            with pytest.raises(Exception):
                game.symbol(name)


def test_walking_in_grass_starts_no_battle(route_state):
    """Back and forth through Route 1's grass with the highest rates and no
    spawns: no battle, though the player steps on grass."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_grass_row(game)
        block_wild_spawns(game)
        game.hook("StartBattle")
        game.hits.discard("StartBattle")
        on_grass = 0
        for button in ("right", "left") * 6:
            for _ in range(ROW - 1):
                max_rates(game)
                game.press(button, 16, 4)
                on_grass += game.read("wPlayerTileCollision")[0] in GRASS
        assert on_grass >= 24, on_grass
        assert "StartBattle" not in game.hits
        assert game.read("wBattleMode") == b"\x00"


def test_sweet_scent_still_finds_a_wild_mon(route_state):
    with Game() as game:
        game.load_state(route_state)
        warp_to_grass_row(game)
        block_wild_spawns(game)
        game.hook("StartBattle")
        game.hits.discard("StartBattle")
        queue_script(game, "SweetScentFromMenu.skip")
        game.until(lambda: "StartBattle" in game.hits, limit=300, step=4)
        assert "StartBattle" in game.hits
