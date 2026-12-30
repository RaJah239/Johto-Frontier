"""The "Battle Tint" option (wOptions5 NO_BATTLE_TINT) gives battles outdoors at
night, and battles in rain, sun, sandstorm or snow, a tinted background colour;
it is On by default."""

from battle_setup import (MENU_PRESS_FRAMES, enter_route1_grass,
                          start_wild_battle, traverse_route1_grass)
from harness import MOVES, SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

NO_BATTLE_TINT = 1 << 6
DAY_F, NITE_F = 1, 2
TINT_NONE, TINT_DAY, TINT_NIGHT = 0, 1, 2
WEATHER_NONE, WEATHER_RAIN, WEATHER_SUN, WEATHER_SANDSTORM, WEATHER_SNOW = range(5)
WEATHER_SNOW_END = 8

WHITE = (31, 31, 31)
NIGHT = (25, 25, 31)
RAIN = (23, 27, 31)
SUN = (31, 28, 22)
SANDSTORM = (29, 26, 20)
SNOW = (25, 29, 31)


def rgb15(color):
    r, g, b = color
    value = r | g << 5 | b << 10
    return bytes((value & 0xFF, value >> 8))


def battle_tint(game, time_of_day, options5):
    game.write("wOptions5", bytes((options5,)))
    game.write("wTimeOfDay", bytes((time_of_day,)))
    game.write("wBattleTint", b"\xff")
    game.write("wBattleWeather", bytes((WEATHER_RAIN,)))
    call_rom_routine(game, "SetBattleTint")
    return game.read("wBattleTint")[0], game.read("wBattleWeather")[0]


def palette_color0(game, tint, weather,
                   routine="LoadBattlePalette_Tint_Col1_Col2_Black"):
    game.write("wBattleTint", bytes((tint,)))
    game.write("wBattleWeather", bytes((weather,)))
    bank, address = game.symbol("wBGPals1")
    call_rom_routine(game, routine,
                     de=address, hl=game.symbol("ExpBarPalette")[1],
                     wram_bank=bank)
    return bytes(game.gb.memory[bank, address:address + 2])


def custom_palette_color0(game, index):
    game.write("wBattleTint", bytes((TINT_NIGHT,)))
    game.write("wBattleWeather", bytes((WEATHER_NONE,)))
    bank, address = game.symbol("wBGPals1")
    call_rom_routine(game, "CopyCustomBattlePalette", bc=index << 8,
                     de=address, wram_bank=bank)
    return bytes(game.gb.memory[bank, address:address + 2])


def battle_color0s(game):
    bank, address = game.symbol("wBGPals1")
    return [bytes(game.gb.memory[bank, address + 8 * pal:address + 8 * pal + 2])
            for pal in range(8)]  # player, enemy, both HP bars, EXP, icons, status, text


def test_weather_tints_a_real_battle(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=SPECIES["TYRANITAR"])  # Sand Stream
        assert game.read("wBattleWeather") == bytes((WEATHER_SANDSTORM,))
        assert game.read("wBattleTint")[0] in (TINT_DAY, TINT_NIGHT)
        game.tick(120)  # the menu repaints the HUDs, and so the palettes
        # every battle palette took the sandstorm colour, whatever the time of day
        assert battle_color0s(game)[:7] == [rgb15(SANDSTORM)] * 7
        # ...except the textbox palette
        assert battle_color0s(game)[7] == rgb15(WHITE)


def attr_pal(game, x, y):
    # the palette the screen shows (VRAM bank 1 of the BG map), not wAttrmap:
    # ApplyTilemap doesn't send attributes in battle
    return game.gb.memory[1, 0x9800 + y * 32 + x] & 7


def test_move_info_box_is_not_tinted(town_state):
    PAL_PLAYER, PAL_TEXT = 0, 7
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=SPECIES["TYRANITAR"])  # sandstorm tints the scene
        game.tick(120)
        assert attr_pal(game, 5, 9) == PAL_PLAYER
        game.press("a", MENU_PRESS_FRAMES, 60)  # Fight: the move menu with its info box
        box = {(x, y) for x in range(11) for y in range(8, 13)}
        assert all(attr_pal(game, x, y) == PAL_TEXT for x, y in box)
        game.press("b", MENU_PRESS_FRAMES, 120)  # back to the battle menu: the HUD palettes return
        assert attr_pal(game, 5, 9) == PAL_PLAYER


def test_enemy_type_box_is_not_tinted(town_state):
    # Select shows the foe's types in a white box over its HUD; once it goes,
    # the HUD palettes return, also when the move menu sends the attributes
    PAL_ENEMY_HP, PAL_ENEMY, PAL_TEXT = 2, 1, 7
    box = {(x, y) for x in range(1, 12) for y in range(4)}
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=SPECIES["TYRANITAR"])  # sandstorm tints the scene
        game.tick(120)
        before = {xy: attr_pal(game, *xy) for xy in box}
        assert before[(5, 2)] == PAL_ENEMY_HP and before[(11, 2)] == PAL_ENEMY
        game.press("select", MENU_PRESS_FRAMES, 60)
        assert game.read("wEnemyTypeDisplayActive") == b"\x01"
        assert all(attr_pal(game, x, y) == PAL_TEXT for x, y in box)
        game.press("a", MENU_PRESS_FRAMES, 60)  # Fight: the move menu
        assert game.read("wEnemyTypeDisplayActive") == b"\x00"
        assert {xy: attr_pal(game, *xy) for xy in box} == before
        game.press("b", MENU_PRESS_FRAMES, 120)
        assert {xy: attr_pal(game, *xy) for xy in box} == before


def test_forfeit_yes_no_box_is_not_tinted(town_state):
    PAL_PLAYER_HP, PAL_TEXT = 3, 7
    box = {(x, y) for x in range(14, 20) for y in range(7, 12)}
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=SPECIES["TYRANITAR"])  # sandstorm tints the scene
        game.tick(120)
        assert attr_pal(game, 14, 9) == PAL_PLAYER_HP
        game.write("wBattleMode", b"\x02")  # trainer battles ask to forfeit instead of the Pack
        game.hook("NoYesBox")
        game.press("right", MENU_PRESS_FRAMES, 15)
        game.press("a", MENU_PRESS_FRAMES, 0)  # Quit: "Forfeit Battle?"
        game.until(lambda: "NoYesBox" in game.hits, limit=2000)
        game.tick(60)
        assert all(attr_pal(game, x, y) == PAL_TEXT for x, y in box)
        game.press("a", MENU_PRESS_FRAMES, 120)  # No: back to the battle menu
        assert game.read("wBattleMoveBoxPal") == b"\x00"
        assert attr_pal(game, 14, 9) == PAL_PLAYER_HP


def test_ability_banner_tip_keeps_the_picture_palette(town_state):
    # the band's text is white on the textbox palette, but its tip (no text)
    # keeps the picture's palette, so the background around it stays tinted
    PAL_ENEMY, PAL_ENEMY_HP, PAL_TEXT = 1, 2, 7
    seen = []

    def record(_):
        seen.append([[attr_pal(game, x, y) for x in range(10, 20)] for y in (3, 4)])

    with Game() as game:
        game.load_state(town_state)
        game.gb.hook_register(*game.symbol("AbilityPopup_DrawText"), record, None)
        start_wild_battle(game, enemy_species=SPECIES["SALAMENCE"])  # Intimidate
        assert seen
        # the enemy's band comes from the right: its tip is the first column,
        # over the enemy's picture and HUD palettes (both tinted)
        tip = [attr_pal(game, 10, y) for y in (3, 4)]
        assert tip == [PAL_ENEMY_HP, PAL_ENEMY]
        for row, pal in zip(seen[0], tip):
            assert row == [pal] + [PAL_TEXT] * 9


def test_battle_tint_defaults_on():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert game.read("wOptions5")[0] & NO_BATTLE_TINT == 0


def test_battle_tint_choice():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert battle_tint(game, NITE_F, 0) == (TINT_NIGHT, WEATHER_NONE)
        assert battle_tint(game, DAY_F, 0) == (TINT_DAY, WEATHER_NONE)
        assert battle_tint(game, NITE_F, NO_BATTLE_TINT) == (TINT_NONE, WEATHER_NONE)


def test_battle_palette_color0():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        assert palette_color0(game, TINT_DAY, WEATHER_NONE) == rgb15(WHITE)
        assert palette_color0(game, TINT_NIGHT, WEATHER_NONE) == rgb15(NIGHT)
        for weather, color in ((WEATHER_RAIN, RAIN), (WEATHER_SUN, SUN),
                               (WEATHER_SANDSTORM, SANDSTORM),
                               (WEATHER_SNOW, SNOW)):
            # weather tints replace the time of day tint, day or night
            assert palette_color0(game, TINT_DAY, weather) == rgb15(color)
            assert palette_color0(game, TINT_NIGHT, weather) == rgb15(color)
        # ended weather falls back to the time of day
        assert palette_color0(game, TINT_NIGHT, WEATHER_SNOW_END) == rgb15(NIGHT)
        # option Off (no tint), or outside battle: never tinted
        assert palette_color0(game, TINT_NONE, WEATHER_RAIN) == rgb15(WHITE)


def test_screens_opened_from_battle_are_not_tinted():
    # stats, moves, Pokedex... share this loader: it stays white mid-battle
    with Game() as game:
        reach_town(game)
        game.tick(60)
        for tint, weather in ((TINT_NIGHT, WEATHER_NONE), (TINT_DAY, WEATHER_RAIN)):
            assert palette_color0(game, tint, weather,
                                  "LoadPalette_White_Col1_Col2_Black") == rgb15(WHITE)
        # the info screen's party page: palette 0 shows the healthy mons'
        # empty status icon cells
        game.write("wBattleTint", bytes((TINT_NIGHT,)))
        bank, address = game.symbol("wBGPals1")
        game.gb.memory[bank, address:address + 2] = list(rgb15(NIGHT))
        call_rom_routine(game, "LoadPartyInfoHPPals", wram_bank=bank)
        assert battle_color0s(game)[:4] == [rgb15(WHITE)] * 4


def test_field_weather_tints_all_weathers_in_real_battle(town_state):
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)
        route1_state = game.save_state()
        for weather, color in ((WEATHER_RAIN, RAIN), (WEATHER_SUN, SUN),
                               (WEATHER_SANDSTORM, SANDSTORM),
                               (WEATHER_SNOW, SNOW)):
            game.load_state(route1_state)
            game.write("wFieldWeather", bytes((weather,)))
            traverse_route1_grass(game)
            assert game.read("wBattleWeather") == bytes((weather,))
            assert battle_color0s(game)[:7] == [rgb15(color)] * 7
            assert battle_color0s(game)[7] == rgb15(WHITE)


def test_weather_moves_and_weather_end_update_tint(town_state):
    GROWL, SNOW_MOVE, RAIN_DANCE, SANDSTORM_MOVE, SUNNY_DAY = (
        MOVES[m] for m in ("GROWL", "SNOW", "RAIN_DANCE", "SANDSTORM", "SUNNY_DAY")
    )
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves",
                   [RAIN_DANCE, SUNNY_DAY, SANDSTORM_MOVE, SNOW_MOVE])
        game.write("wPartyMon1PP", b"\x05\x05\x05\x05")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [GROWL, 0, 0, 0])
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x00\x01")
        base_tint = WHITE if game.read("wBattleTint")[0] == TINT_DAY else NIGHT
        assert battle_color0s(game)[:7] == [rgb15(base_tint)] * 7

        for slot, weather, color in (
            (0, WEATHER_RAIN, RAIN),
            (1, WEATHER_SUN, SUN),
            (2, WEATHER_SANDSTORM, SANDSTORM),
            (3, WEATHER_SNOW, SNOW),
        ):
            game.hits.discard("BattleMenu")
            game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
            if slot:
                game.press("down", MENU_PRESS_FRAMES, 15)
            game.press("a", MENU_PRESS_FRAMES, 30)  # use weather move
            game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
            assert game.read("wBattleWeather") == bytes((weather,))
            assert battle_color0s(game)[:7] == [rgb15(color)] * 7
            assert battle_color0s(game)[7] == rgb15(WHITE)

        # Let the weather expire at turn end: tint reverts to day/night.
        game.write("wBattleMonMoves", [GROWL] * 4)
        game.write("wBattleMonPP", b"\x20" * 4)
        game.write("wWeatherCount", b"\x01")
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Growl
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert game.read("wBattleWeather") == bytes((WEATHER_NONE,))
        assert battle_color0s(game)[:7] == [rgb15(base_tint)] * 7


def test_weather_shard_retints_before_the_next_animation(town_state):
    # A shard's weather is retinted as it starts, not only at the next battle
    # menu: a move animation before then (the foe's move after a switch-in)
    # rebuilds the screen from wBGPals1, mixing white and tinted palettes.
    RAIN_SHARD, PROTECT = 0x31, MOVES["PROTECT"]
    seen = []

    def record(_):
        seen.append((battle_color0s(game), game.read("wBattleTintApplied")[0]))

    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [PROTECT, 0, 0, 0])
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [MOVES["GROWL"], 0, 0, 0])
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonItem", bytes((RAIN_SHARD,)))
        game.write("wPartyMon1Item", bytes((RAIN_SHARD,)))
        # BattleMenu calls this just before its own RefreshBattleTint
        game.gb.hook_register(*game.symbol("GetTimeOfDayImage"), record, None)
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect: the shard fires at turn end
        game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")
        assert game.read("wBattleWeather") == bytes((WEATHER_RAIN,))
        color0s, applied = seen[-1]
        assert applied == WEATHER_RAIN + 1  # BattleTintColors: rain
        assert color0s[:7] == [rgb15(RAIN)] * 7


def test_animation_palettes_keep_the_tint():
    # a stat change's colour over the user's picture keeps the tinted background;
    # a custom palette with its own colour 0 keeps it, and neither marks the
    # full battle palettes as having applied the tint (wBattleTintApplied)
    with Game() as game:
        reach_town(game)
        game.tick(60)
        table = game.read("CustomBattlePalettes", 8 * 16)
        white = [i for i in range(16) if table[8 * i:8 * i + 2] == rgb15(WHITE)]
        other = [i for i in range(16) if table[8 * i:8 * i + 2] != rgb15(WHITE)]
        assert white and other
        game.write("wBattleTintApplied", b"\x00")
        assert custom_palette_color0(game, white[-1]) == rgb15(NIGHT)
        assert game.read("wBattleTintApplied") == b"\x00"
        assert custom_palette_color0(game, other[0]) == table[8 * other[0]:8 * other[0] + 2]
