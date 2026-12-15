"""Arriving on foot from rain or sun: 50% same weather, 50% clear."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NONE, RAIN, SUN = 0, 1, 2
DOOR, CONNECTION, FLY = 0xF5, 0xF7, 0xFC
TOWN_MAP = bytes((15, 4))
CAVE_MAP = bytes((3, 37))  # Union Cave 1F
TRIALS = 40


def arrive(game, snapshot, prev, method, chain=0, seed=1):
    """Run HandleMapDefaultWeather on a new outdoor map; return its weather."""
    game.load_state(snapshot)
    state = game.symbol("hRandomState")[1]
    for i in range(4):  # distinct, non-zero generator state per trial
        game.gb.memory[state + i] = (seed * 0x9E3779B1 >> (8 * i)) & 0xFF or 1
    game.write("wMapGroup", TOWN_MAP)
    game.write("wTimeOfDay", b"\x01")  # day, so sun is allowed
    game.write("wLastWeatherMapGroup", b"\xff")
    game.write("wGroupWeather", bytes((prev,)))
    game.write("wWeatherChain", bytes((chain,)))
    game.gb.memory[game.symbol("hMapEntryMethod")[1]] = method
    call_rom_routine(game, "HandleMapDefaultWeather")
    return game.read("wFieldWeather")[0], game.read("wWeatherChain")[0]


def outcomes(game, snapshot, prev, method, chain=0):
    seen = set()
    for seed in range(1, TRIALS + 1):
        weather, state = arrive(game, snapshot, prev, method, chain, seed)
        assert state == 0  # a fresh roll restarts the chain
        seen.add(weather)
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
