"""Palette editor Option A UI: decimal 00-31 RGB readouts, filled bars, tabs, and save."""

from battle_setup import queue_script
from harness import Game
from opening import reach_town

SCREEN_WIDTH = 20
MAGIKARP_SPECIES = 84

CHAR_0 = 0xF6
CHAR_CURSOR = 0xED
PALEDIT_BAR_0 = 0x59
PALEDIT_BAR_8 = 0x61
PALEDIT_PAL_TAB_ACT = 6
PALEDIT_PAL_TAB_IDLE = 7


def _tile(game, x, y):
    return game.read("wTilemap", SCREEN_WIDTH * 18)[y * SCREEN_WIDTH + x]


def _attr(game, x, y):
    return game.read("wAttrmap", SCREEN_WIDTH * 18)[y * SCREEN_WIDTH + x]


def _read_dec2(game, x, y):
    hi = _tile(game, x, y) - CHAR_0
    lo = _tile(game, x + 1, y) - CHAR_0
    assert 0 <= hi <= 9 and 0 <= lo <= 9, (x, y, hi, lo)
    return hi * 10 + lo


def _read_bar(game, y):
    return [_tile(game, x, y) for x in range(4, 16)]


def _open_editor(game, species=MAGIKARP_SPECIES):
    game.write("wPartySpecies", bytes((species,)))
    game.write("wPartyMon1Species", bytes((species,)))
    game.hook("MonPalEdit_Begin")
    game.hook("MonPalEdit_Joypad")
    game.hits.discard("MonPalEdit_Begin")
    game.hits.discard("MonPalEdit_Joypad")
    queue_script(game, "SilverCavePokecenter1FPaletteNPC.change")
    game.until(lambda: "MonPalEdit_Begin" in game.hits, limit=1500, button="a")
    game.until(lambda: "MonPalEdit_Joypad" in game.hits, limit=300)
    game.tick(10)


def test_palette_editor_decimal_bars_tabs_and_commit():
    with Game() as game:
        reach_town(game)
        game.tick(30)
        _open_editor(game)

        # Initial state: Normal variant, Light color selected (Magikarp $195D = R29 G10 B06).
        assert game.gb.memory[game.symbol("hSCX")[1]] == 0
        assert game.gb.memory[game.symbol("hSCY")[1]] == 0
        assert game.read("wDebugColorCurColor")[0] == 0
        assert game.read("wDebugColorIsShiny")[0] == 0
        assert _read_dec2(game, 17, 12) == game.read("wDebugRedChannel")[0]
        assert _read_dec2(game, 17, 14) == game.read("wDebugGreenChannel")[0]
        assert _read_dec2(game, 17, 16) == game.read("wDebugBlueChannel")[0]

        for row in (12, 14, 16):
            bar = _read_bar(game, row)
            assert all(PALEDIT_BAR_0 <= t <= PALEDIT_BAR_8 for t in bar), (row, bar)

        # Light tab active (BG6), Dark tab inactive (BG7).
        assert _attr(game, 1, 10) == PALEDIT_PAL_TAB_ACT
        assert _attr(game, 10, 10) == PALEDIT_PAL_TAB_IDLE

        light_r = game.read("wDebugRedChannel")[0]
        light_bar_r = _read_bar(game, 12)

        # Switch to Dark swatch: updates decimal readout, bars, and tab highlight.
        game.press("right", 2, 12)
        assert game.read("wDebugColorCurColor")[0] == 1
        dark_r = game.read("wDebugRedChannel")[0]
        assert _read_dec2(game, 17, 12) == dark_r
        assert _read_dec2(game, 17, 14) == game.read("wDebugGreenChannel")[0]
        assert _read_dec2(game, 17, 16) == game.read("wDebugBlueChannel")[0]
        assert _attr(game, 1, 10) == PALEDIT_PAL_TAB_IDLE
        assert _attr(game, 10, 10) == PALEDIT_PAL_TAB_ACT
        if dark_r != light_r:
            assert _read_bar(game, 12) != light_bar_r

        # Move down to Red channel and increment by 1; cursors must never blink off.
        game.press("down", 2, 10)
        game.gb.button("right")
        for _ in range(8):
            game.tick(1)
            assert _tile(game, 10, 10) == CHAR_CURSOR, "Dark tab cursor blinked off"
            assert _tile(game, 1, 12) == CHAR_CURSOR, "Red bar cursor blinked off"
        game.gb.button_release("right")
        game.tick(6)
        new_r = game.read("wDebugRedChannel")[0]
        assert new_r > dark_r
        assert _read_dec2(game, 17, 12) == new_r
        dark_raw = game.read("wDebugDarkColor", 2)
        assert (dark_raw[0] & 0x1F) == new_r

        # Toggle Normal -> Shiny with A.
        game.press("a", 2, 20)
        assert game.read("wDebugColorIsShiny")[0] != 0
        assert _read_dec2(game, 17, 12) == game.read("wDebugRedChannel")[0]

        # Exit with B and confirm override was committed.
        game.press("b", 2, 30)
        assert game.read("wMonPalOverrideCount")[0] >= 1
