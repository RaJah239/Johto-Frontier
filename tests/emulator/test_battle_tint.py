"""The "Battle Tint" option (wOptions5 NO_BATTLE_TINT) gives battles outdoors at
night, and battles in rain, sun, sandstorm or snow, a tinted background colour;
it is On by default."""

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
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
        start_wild_battle(game, enemy_species=0xD9)  # TYRANITAR: Sand Stream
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
        start_wild_battle(game, enemy_species=0xD9)  # sandstorm tints the scene
        game.tick(120)
        assert attr_pal(game, 5, 9) == PAL_PLAYER
        game.press("a", MENU_PRESS_FRAMES, 60)  # Fight: the move menu with its info box
        box = {(x, y) for x in range(11) for y in range(8, 13)}
        assert all(attr_pal(game, x, y) == PAL_TEXT for x, y in box)
        game.press("b", MENU_PRESS_FRAMES, 120)  # back to the battle menu: the HUD palettes return
        assert attr_pal(game, 5, 9) == PAL_PLAYER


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
        start_wild_battle(game, enemy_species=0xDA)  # SALAMENCE: Intimidate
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


def test_animation_palettes_keep_the_tint():
    # a stat change's colour over the user's picture keeps the tinted background;
    # a custom palette with its own colour 0 keeps it
    with Game() as game:
        reach_town(game)
        game.tick(60)
        table = game.read("CustomBattlePalettes", 8 * 16)
        white = [i for i in range(16) if table[8 * i:8 * i + 2] == rgb15(WHITE)]
        other = [i for i in range(16) if table[8 * i:8 * i + 2] != rgb15(WHITE)]
        assert white and other
        assert custom_palette_color0(game, white[-1]) == rgb15(NIGHT)
        assert custom_palette_color0(game, other[0]) == table[8 * other[0]:8 * other[0] + 2]
