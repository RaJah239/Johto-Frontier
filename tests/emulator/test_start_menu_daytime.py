"""The Start menu's day, weather and time box comes back whole after a submenu."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_tracker import visible_entries

SCREEN_WIDTH = 20
ICON_TILE = 0x79  # START_MENU_ICON_TILE: the day's 3 badge tiles, then the weather's
ICON_TILES = 6
PAL_BG_TEXT = 7
BLANK = 0x7F  # " "


def box_state(game):
    """The box's two inside rows, the badges' tiles and the text palette's
    colors (two of them the day's and the weather's)."""
    m = game.gb.memory
    assert m[0xFF4F] & 1 == 0  # VRAM bank 0
    tiles = game.read("wTilemap", SCREEN_WIDTH * 18)
    rows = [list(tiles[y * SCREEN_WIDTH + 1:y * SCREEN_WIDTH + 9]) for y in (1, 2)]
    base = 0x9000 + ICON_TILE * 16
    vram = bytes(m[base:base + ICON_TILES * 16])
    pal = game.read("wBGPals1", 64)[PAL_BG_TEXT * 8:PAL_BG_TEXT * 8 + 8]
    return rows, vram, pal


def move_to_entry(game, entry):
    idx = visible_entries(game).index(entry)
    cur = game.read("wMenuCursorPosition")[0] - 1
    if (cur & 1) != (idx & 1):
        game.press("right", 2, 12)
        cur = game.read("wMenuCursorPosition")[0] - 1
    row_diff = (idx >> 1) - (cur >> 1)
    button = "down" if row_diff > 0 else "up"
    for _ in range(abs(row_diff)):
        game.press(button, 2, 12)
    assert game.read("wMenuCursorPosition")[0] - 1 == idx


@pytest.mark.parametrize("entry", [1, 5], ids=["pokemon", "options"])
def test_day_time_box_is_whole_when_a_submenu_fades_back(town_state, entry):
    # regression: closing a submenu faded the start menu back in with the box
    # empty, and the day, weather and time only came in once the menu asked
    # for input again
    with Game() as game:
        game.load_state(town_state)
        game.press("start", 2, 60)
        settled = box_state(game)
        assert settled[0][0][:3] == [ICON_TILE + i for i in range(3)]
        assert any(settled[1])
        move_to_entry(game, entry)
        game.press("a", 2, 150)
        fading = []
        game.gb.hook_register(*game.symbol("FadeInPalettes_EnableDynNoApply"),
                              lambda _: fading.append(box_state(game)), None)
        for _ in range(3):  # Options may need more than one B to leave
            if fading:
                break
            game.press("b", 2, 120)
        assert fading
        rows, vram, pal = fading[0]
        assert rows[0] == settled[0][0]  # the badges
        # the time: the same layout (the minute may have turned meanwhile)
        time = settled[0][1]
        assert [t == BLANK for t in rows[1]] == [t == BLANK for t in time]
        assert rows[1][2] == time[2]  # the colon
        assert vram == settled[1]
        assert pal == settled[2]
