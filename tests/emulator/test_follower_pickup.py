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


ROUTE_1 = 0x02
NEW_BARK_TOWN = 0x01
GIFT = 0x7E


def setup_party_mon(game, species, location):
    """species: a 16-bit index (as the data tables hold it)."""
    mon = game.symbol("wPartyMon1")
    game.write("wPartyCount", b"\x01")
    game.gb.memory[mon[0], mon[1]] = game.mon_id(species)
    loc = game.symbol("wPartyMon1CaughtLocation")
    game.gb.memory[loc[0], loc[1]] = location
    away = game.symbol("wPartyMon1CaughtBall")
    game.gb.memory[away[0], away[1] + 1] = 0
    return away[1] + 1, away[0]


def away_bit(game, addr_bank):
    addr, bank = addr_bank
    return game.gb.memory[bank, addr] & 1


def test_party_mon_is_marked_away_only_when_not_at_home():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        species = game.read("wPartyMon1Species")[0]
        where = setup_party_mon(game, species, ROUTE_1)
        game.write("wCurLandmark", bytes((ROUTE_1,)))
        call_rom_routine(game, "MarkPartyAwayFromHome")
        assert away_bit(game, where) == 0
        for special in (0, 0xFF):
            game.write("wCurLandmark", bytes((special,)))
            call_rom_routine(game, "MarkPartyAwayFromHome")
            assert away_bit(game, where) == 0
        game.write("wCurLandmark", bytes((ROUTE_1 + 2,)))
        call_rom_routine(game, "MarkPartyAwayFromHome")
        assert away_bit(game, where) == 1


def test_gift_has_no_home_unless_it_is_an_elm_starter():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        mon = game.symbol("wPartyMon1")
        bank, addr = game.symbol("GetMonHomeLandmark.Starters")
        starter = game.gb.memory[bank, addr] | game.gb.memory[bank, addr + 1] << 8
        assert starter not in (0, 0xFFFF)

        def home(species, location):
            setup_party_mon(game, species, location)
            call_rom_routine(game, "GetMonHomeLandmark", de=mon[1])
            return game.gb.register_file.A

        assert home(starter, GIFT) == NEW_BARK_TOWN
        assert home(0x10, GIFT) == 0
        assert home(0x10, ROUTE_1) == ROUTE_1
        assert home(starter, ROUTE_1) == ROUTE_1


def test_follower_is_home_only_after_being_away():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        game.write("wSelectedFollower", b"\x01")
        species = game.read("wPartyMon1Species")[0]
        where = setup_party_mon(game, species, ROUTE_1)
        game.write("wPlayerID", game.read("wPartyMon1ID", 2))

        def at_home():
            call_rom_routine(game, "FollowerCaughtHere")
            return bool(game.gb.register_file.F & 0x10)

        game.write("wCurLandmark", bytes((ROUTE_1,)))
        assert not at_home()
        game.write("wCurLandmark", bytes((ROUTE_1 + 2,)))
        call_rom_routine(game, "MarkPartyAwayFromHome")
        assert not at_home()
        game.write("wCurLandmark", bytes((ROUTE_1,)))
        assert at_home()
        # A traded mon (another trainer's ID) never counts.
        game.write("wPlayerID", bytes((0x12, 0x34)))
        assert not at_home()


def test_pickup_item_band_follows_level_in_fives():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        game.write("wSelectedFollower", b"\x01")
        level = game.symbol("wPartyMon1Level")
        bank, addr = game.symbol("FollowerPickupItems")
        table = bytes(game.gb.memory[bank, addr:addr + 20])
        for lvl, band in ((1, 0), (5, 0), (6, 1), (25, 4), (45, 8),
                          (46, 9), (50, 9), (100, 9)):
            game.gb.memory[level[0], level[1]] = lvl
            seen = set()
            for _ in range(60):
                call_rom_routine(game, "GetFollowerPickupItem")
                seen.add(game.read("wScriptVar")[0])
            assert seen <= set(table[band:band + 11]), (lvl, seen)
            assert table[band] in seen, lvl
