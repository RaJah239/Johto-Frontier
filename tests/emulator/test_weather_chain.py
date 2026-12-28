"""Arriving on foot or rerolling in place: the weather stays or clears."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine
from test_safari_zone_maps import CONSTS

NONE, RAIN, SUN, SANDSTORM, SNOW, CHERRY = 0, 1, 2, 3, 4, 0x10
DOOR, CONNECTION, FLY = 0xF5, 0xF7, 0xFC
DAY, NITE = 1, 2
TOWN_MAP = bytes((15, 4))
CAVE_MAP = bytes((3, 37))  # Union Cave 1F
CHERRYGROVE = bytes((16, 3))
AZALEA = bytes((6, 7))  # always rain
ROUTE_18 = bytes((2, 6))  # rain, sun, clear, snow by day; no sun at night
TRIALS = 40


def seed_rng(game, seed):
    state = game.symbol("hRandomState")[1]
    for i in range(4):  # distinct, non-zero generator state per trial
        game.gb.memory[state + i] = (seed * 0x9E3779B1 >> (8 * i)) & 0xFF or 1


def arrive(game, snapshot, prev, method, chain=0, seed=1, map_=TOWN_MAP, time=DAY):
    """Run HandleMapDefaultWeather on a new outdoor map; return its weather."""
    game.load_state(snapshot)
    seed_rng(game, seed)
    game.write("wMapGroup", map_)
    game.write("wTimeOfDay", bytes((time,)))
    game.write("wLastWeatherMapGroup", b"\xff")
    game.write("wGroupWeather", bytes((prev,)))
    game.write("wWeatherChain", bytes((chain,)))
    game.gb.memory[game.symbol("hMapEntryMethod")[1]] = method
    call_rom_routine(game, "HandleMapDefaultWeather")
    return game.read("wFieldWeather")[0], game.read("wWeatherChain")[0]


def outcomes(game, snapshot, prev, method=DOOR, chain=0, **kw):
    seen = set()
    for seed in range(1, TRIALS + 1):
        weather, state = arrive(game, snapshot, prev, method, chain, seed, **kw)
        assert state == 0  # a fresh roll restarts the chain
        seen.add(weather)
    return seen


def reroll_outcomes(game, snapshot, prev, map_=TOWN_MAP, time=DAY):
    """Run the ten-minute RerollMapWeather in place; return the rolled weathers."""
    seen = set()
    for seed in range(1, TRIALS + 1):
        game.load_state(snapshot)
        seed_rng(game, seed)
        game.write("wMapGroup", map_)
        game.write("wTimeOfDay", bytes((time,)))
        game.write("wGroupWeather", bytes((prev,)))
        game.write("wFieldWeather", bytes((prev,)))
        game.write("wWeatherChain", b"\x00")
        call_rom_routine(game, "RerollMapWeather")
        assert game.read("wWeatherChain")[0] == 0
        seen.add(game.read("wGroupWeather")[0])
    return seen


def test_weather_chain():
    with Game() as game:
        reach_town(game)
        snapshot = game.save_state()
        for method in (DOOR, CONNECTION):
            assert outcomes(game, snapshot, RAIN, method) == {RAIN, NONE}
            assert outcomes(game, snapshot, SUN, method) == {SUN, NONE}

        # non-walking arrival: plain roll, so rain can lead to sun
        assert SUN in outcomes(game, snapshot, RAIN, FLY)
        # a broken chain stays broken until the next roll
        assert SUN in outcomes(game, snapshot, RAIN, DOOR, chain=1)

        # caves break the chain; gates and buildings do not
        game.load_state(snapshot)
        game.write("wMapGroup", CAVE_MAP)
        game.write("wWeatherChain", b"\x00")
        game.gb.memory[game.symbol("hMapEntryMethod")[1]] = DOOR
        call_rom_routine(game, "HandleMapDefaultWeather")
        assert game.read("wWeatherChain")[0] & 1


def test_weather_chain_all_weathers():
    with Game() as game:
        reach_town(game)
        snapshot = game.save_state()

        # weather the new map can't roll clears
        for prev in (SNOW, SANDSTORM, CHERRY):
            assert outcomes(game, snapshot, prev) == {NONE}
        # Cherrygrove keeps cherry blossoms; Route 18 keeps snow
        assert outcomes(game, snapshot, CHERRY, map_=CHERRYGROVE) == {CHERRY, NONE}
        assert outcomes(game, snapshot, SNOW, map_=ROUTE_18) == {SNOW, NONE}
        # sun can't carry over at night
        assert outcomes(game, snapshot, SUN, time=NITE) == {NONE}
        assert outcomes(game, snapshot, SUN, map_=ROUTE_18, time=NITE) == {NONE}
        # fixed-weather maps ignore the chain
        assert outcomes(game, snapshot, SUN, map_=AZALEA) == {RAIN}
        assert outcomes(game, snapshot, NONE, map_=AZALEA) == {RAIN}


def test_safari_zone_weather():
    with Game() as game:
        reach_town(game)
        snapshot = game.save_state()
        marsh = bytes(CONSTS["SAFARI_ZONE_AREA_3"][:2])
        desert = bytes(CONSTS["SAFARI_ZONE_AREA_2"][:2])
        # the Marshland always rains
        for time in (DAY, NITE):
            assert outcomes(game, snapshot, NONE, FLY, map_=marsh, time=time) == {RAIN}
        # the Desert: sandstorm, sun or clear by day; clear, sandstorm or rain at night
        assert outcomes(game, snapshot, NONE, FLY, map_=desert, time=DAY) == {SANDSTORM, SUN, NONE}
        assert outcomes(game, snapshot, NONE, FLY, map_=desert, time=NITE) == {NONE, SANDSTORM, RAIN}


def test_weather_chain_reroll_and_nightfall():
    with Game() as game:
        reach_town(game)
        snapshot = game.save_state()

        # the ten-minute reroll stays or clears, never jumps
        assert reroll_outcomes(game, snapshot, RAIN) == {RAIN, NONE}
        assert reroll_outcomes(game, snapshot, SNOW, map_=ROUTE_18) == {SNOW, NONE}
        assert reroll_outcomes(game, snapshot, SUN, time=NITE) == {NONE}
        # from clear it rolls freely
        assert reroll_outcomes(game, snapshot, NONE) - {NONE}

        # stored sun clears at nightfall on the same map
        game.load_state(snapshot)
        game.write("wMapGroup", TOWN_MAP)
        game.write("wLastWeatherMapGroup", TOWN_MAP)
        game.write("wTimeOfDay", bytes((NITE,)))
        game.write("wGroupWeather", bytes((SUN,)))
        game.gb.memory[game.symbol("hMapEntryMethod")[1]] = DOOR
        call_rom_routine(game, "HandleMapDefaultWeather")
        assert game.read("wFieldWeather")[0] == NONE
        assert game.read("wGroupWeather")[0] == NONE
