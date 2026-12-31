"""In Hard Mode the Start menu shows "Hard Mode" in the small font, centred on
its box's top border (like the version label on the bottom border)."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_tracker import move_to_start_entry, vram_tile

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18
HARD_MODE_BIT = 1 << 4  # wOptions2 bit 4 (HARD_MODE)
BUG_CONTEST_BIT = 1 << 2  # wStatusFlags2 bit 2
HALF = 3  # START_MENU_HARD_MODE_HALF
LABEL = [0xD2, 0xD3, 0xD4, 0xD9, 0xDA, 0xDB]  # "'m" to "'s", "☎" to "<BOLD_S>"
LABEL_X = (SCREEN_WIDTH - 2 * HALF) // 2
STARTMENUITEM_OPTION = 5


def set_hard_mode(game, on=True):
    opts = game.read("wOptions2")[0]
    game.write("wOptions2", bytes((opts | HARD_MODE_BIT if on else opts & ~HARD_MODE_BIT,)))


def open_start_menu(game):
    game.press("start", 2, 60)


def row(game, y):
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return list(tmap[y * SCREEN_WIDTH:(y + 1) * SCREEN_WIDTH])


def top_row(game):
    return row(game, game.read("wMenuBorderTopCoord")[0])


def font_glyphs(game, tiles):
    rom = game.read("Font", (max(tiles) + 1 - 0x80) * 8)  # 1bpp
    return [bytes(x for b in rom[(t - 0x80) * 8:(t - 0x7F) * 8] for x in (b, b)) for t in tiles]


def test_label_centred_on_top_border(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game)
        open_start_menu(game)
        top = top_row(game)
        assert top[LABEL_X:LABEL_X + 2 * HALF] == LABEL
        # border on both sides of the label, corners at the ends
        border = top[1]
        assert top[1:LABEL_X] == [border] * (LABEL_X - 1)
        assert top[LABEL_X + 2 * HALF:SCREEN_WIDTH - 1] == [border] * (SCREEN_WIDTH - 1 - LABEL_X - 2 * HALF)
        # the glyphs reached VRAM: VWF text, not the font's own glyphs
        drawn = [vram_tile(game, t) for t in LABEL]
        assert all(any(t) for t in drawn)
        assert drawn != font_glyphs(game, LABEL)


def test_old_box_is_gone(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.sync_overworld_tilemap()
        before = row(game, 4)[:11] + row(game, 5)[:11] + row(game, 6)[:11]
        set_hard_mode(game)
        open_start_menu(game)
        after = row(game, 4)[:11] + row(game, 5)[:11] + row(game, 6)[:11]
        # the map shows there, as without Hard Mode
        assert after == before


def test_no_label_without_hard_mode(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game, False)
        open_start_menu(game)
        top = top_row(game)
        assert top[1:SCREEN_WIDTH - 1] == [top[1]] * (SCREEN_WIDTH - 2)
        assert not set(LABEL) & set(top)


def test_label_after_reopening(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game)
        open_start_menu(game)
        game.press("b", 2, 60)
        open_start_menu(game)
        assert top_row(game)[LABEL_X:LABEL_X + 2 * HALF] == LABEL


def test_label_follows_short_menu(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game)
        game.write("wStatusFlags", b"\x00")  # no Pokedex
        game.write("wPartyCount", b"\x00")
        game.write("wPokegearFlags", b"\x00")
        open_start_menu(game)
        assert game.read("wMenuBorderTopCoord")[0] > 11
        assert top_row(game)[LABEL_X:LABEL_X + 2 * HALF] == LABEL


def test_submenu_gets_the_slots_back_and_label_returns(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game)
        open_start_menu(game)
        drawn = [vram_tile(game, t) for t in LABEL]
        move_to_start_entry(game, STARTMENUITEM_OPTION)
        game.press("a", 2, 150)
        assert [vram_tile(game, t) for t in LABEL] == font_glyphs(game, LABEL)
        # back to the start menu (held past the Options menu's joypad read,
        # once every 4 frames, so it lands whatever the frame phase)
        game.press("b", 6, 150)
        assert top_row(game)[LABEL_X:LABEL_X + 2 * HALF] == LABEL
        assert [vram_tile(game, t) for t in LABEL] == drawn


@pytest.mark.parametrize("glyph", [0xD5, 0xD7, 0xD8, 0xDC], ids=["'t", "■", "▲", "<COLON>"])
def test_glyphs_shown_with_the_menu_stay_intact(town_state, glyph):
    # the save prompts' "can't", the warp's black fill, the carrying hint and
    # the save box's time print while the menu's glyphs are loaded
    with Game() as game:
        game.load_state(town_state)
        set_hard_mode(game)
        open_start_menu(game)
        assert vram_tile(game, glyph) == font_glyphs(game, [glyph])[0]


def test_label_text_fits_its_tiles():
    with Game() as game:
        text = game.read_raw("_LoadStartMenuGlyphs.HardModeString", 16)
        text = text[:text.index(0x50)]  # "@"
        assert text == bytes((0x87, 0xA0, 0xB1, 0xA3, 0x7F, 0x8C, 0xAE, 0xA3, 0xA4))  # "Hard Mode"
        widths = game.read_raw("VWFWidths", 0x100 - 0x7F)
        ink = sum(widths[c - 0x7F] for c in text) - 1  # trailing column is spacing
        # drawn from x=2: centred in the 6 tiles
        assert 2 + ink + 2 == 2 * HALF * 8
