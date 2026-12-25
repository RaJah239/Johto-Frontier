"""Ice Path is always misty: every floor gets the mist particles and tint."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NONE, RAIN, MIST = 0, 1, 0x11
OVERWORLD_WEATHER_MIST, WEATHER_TINT_MIST = 5, 5
MIST_TILE = 0x6D
DOOR = 0xF5
DUNGEONS = 3
ICE_PATH_FLOORS = range(61, 66)  # 1F, B1F, B2F (both sides), B3F
OTHER_CAVES = (37, 60, 66)  # Union Cave 1F and the maps either side of Ice Path
OAM_COUNT, WEATHER_SLOTS = 40, 16


def arrive(game, snapshot, map_, prev=RAIN):
    game.load_state(snapshot)
    game.write("wMapGroup", bytes(map_))
    game.write("wGroupWeather", bytes((prev,)))
    game.gb.memory[game.symbol("hMapEntryMethod")[1]] = DOOR
    call_rom_routine(game, "HandleMapDefaultWeather")
    return game.read("wFieldWeather")[0], game.read("wGroupWeather")[0]


def test_every_ice_path_floor_is_misty():
    with Game() as game:
        reach_town(game)
        snapshot = game.save_state()
        for floor in ICE_PATH_FLOORS:
            # the outdoor weather is kept for when you head back outside
            assert arrive(game, snapshot, (DUNGEONS, floor)) == (MIST, RAIN)
        for cave in OTHER_CAVES:
            assert arrive(game, snapshot, (DUNGEONS, cave))[0] == NONE


def test_mist_particles_and_tint():
    with Game() as game:
        reach_town(game)
        game.write("wFieldWeather", bytes((MIST,)))
        game.write("wTextboxFlags", b"\x00")
        call_rom_routine(game, "GetOverworldWeatherType")
        assert game.gb.register_file.A == OVERWORLD_WEATHER_MIST
        call_rom_routine(game, "GetWeatherTint")
        assert game.gb.register_file.A == WEATHER_TINT_MIST

        # spawn and drift wisps for a while with the player standing still
        oam = game.symbol("wShadowOAM")[1]
        first = oam + (OAM_COUNT - WEATHER_SLOTS) * 4
        pal_slot = 7
        game.gb.memory[oam:oam + OAM_COUNT * 4] = [0] * (OAM_COUNT * 4)
        game.write("wWeatherPalSlot", bytes((pal_slot,)))
        game.write("wPlayerStepVectorX", b"\x00")
        game.write("wPlayerStepVectorY", b"\x00")
        game.write("wWeatherFlags", b"\x00")
        state_flags = game.read("wStateFlags")[0] & ~(1 << 1)  # LAST_12_SPRITE_OAM_STRUCTS_RESERVED_F
        game.write("wStateFlags", bytes((state_flags,)))
        game.gb.memory[game.symbol("hUsedSpriteIndex")[1]] = 0
        hrand = game.symbol("hWeatherRandom")[1]
        game.gb.memory[hrand:hrand + 2] = [0x5A, 0xC3]
        seen = 0
        for tick in range(600):
            game.write("wOverworldWeatherTimer", bytes(((tick * 2 + 1) & 0xFF,)))
            call_rom_routine(game, "DoOverworldMist")
            wisps = []
            for slot in range(WEATHER_SLOTS):
                y, x, tile, attr = game.gb.memory[first + slot * 4:first + slot * 4 + 4]
                if y:
                    assert (tile, attr) == (MIST_TILE, pal_slot)
                    assert 0 < y < 160 and 0 < x < 176
                    wisps.append((y, x))
            seen = max(seen, len(wisps))
        # a few wisps at a time, never the whole particle budget
        assert 2 <= seen < WEATHER_SLOTS
        # nothing outside the weather slots was touched
        assert not any(game.gb.memory[oam:first])
