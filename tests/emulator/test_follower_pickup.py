"""A follower can find an item when talked to, at most once per 128 steps."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

FOLLOWER_PICKUP_STEPS = 128


def roll(game, steps):
    game.write("wFollowerPickupSteps", bytes((steps,)))
    game.write("wScriptVar", b"\x00")
    call_rom_routine(game, "FollowerPickupRoll")
    return game.read("wFollowerPickupSteps")[0], game.read("wScriptVar")[0]


def test_roll_is_blocked_until_steps_run_out():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        for steps in (1, 77, 255):
            assert roll(game, steps) == (steps, 0)


def test_roll_resets_counter_and_is_about_four_percent():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        finds = 0
        for _ in range(250):
            left, found = roll(game, 0)
            assert left == FOLLOWER_PICKUP_STEPS
            assert found in (0, 1)
            finds += found
        assert 0 < finds < 40, finds


def test_item_table_has_one_entry_per_band_slot():
    with Game() as game:
        bank, addr = game.symbol("FollowerPickupItems")
        assert bytes(game.gb.memory[bank, addr:addr + 20]).count(0) == 0


def pick_generic(game, happiness, weather):
    game.write("wSelectedFollower", b"\x01")
    mon = game.symbol("wPartyMon1Happiness")
    game.gb.memory[mon[0], mon[1]] = happiness
    species = game.read("wPartyMon1Species")[0]
    game.write("wFollowerSpecies", bytes((species,)))
    game.write("wFieldWeather", bytes((weather,)))
    call_rom_routine(game, "FollowerPickGenericText")
    addr = game.read("wScriptTextAddr", 2)
    return game.read("wScriptVar")[0], addr[0] | addr[1] << 8


def test_generic_line_follows_friendship_tier():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        _, base = game.symbol("FollowerFriendshipLines")
        bank, _ = game.symbol("FollowerFriendshipLines")
        lines = bytes(game.gb.memory[bank, base:base + 4 * 6 * 2])
        ptrs = [lines[i] | lines[i + 1] << 8 for i in range(0, len(lines), 2)]
        for happiness, tier, hops in ((0, 0, 0), (100, 1, 1),
                                      (200, 2, 1), (255, 3, 1)):
            for _ in range(20):
                hop, addr = pick_generic(game, happiness, 0)
                assert addr in ptrs[tier * 6:tier * 6 + 6], (happiness, addr)
                assert hop == hops, happiness
                assert game.read("wScriptTextBank")[0] == bank


def test_active_weather_can_use_weather_lines():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        bank, base = game.symbol("FollowerFriendshipLines")
        lines = bytes(game.gb.memory[bank, base:base + 4 * 6 * 2])
        friend = {lines[i] | lines[i + 1] << 8 for i in range(0, len(lines), 2)}
        seen = set()
        for weather in (1, 2, 3, 4, 0x10):
            for _ in range(30):
                seen.add(pick_generic(game, 255, weather)[1])
        assert seen - friend, "no weather line was ever picked"
