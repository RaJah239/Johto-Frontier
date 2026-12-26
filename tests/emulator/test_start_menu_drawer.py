"""Regression tests for the bottom-anchored 2-column Start Menu drawer:
dynamic top-shrinking height, 4-way wrap (even & odd counts), 4-way SELECT
reordering, top HUD placement (normal, Hard Mode, Bug Contest), and right-column
solid cursor restore on submenu return."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18
COL1_CURSOR_X = 1
COL2_CURSOR_X = 10
CURSOR_SOLID = 0xED
CURSOR_HOLLOW = 0xEC
ICON_TILE = 0x79
LEFT_ARROW_TILE = 0xC5
UP_ARROW_TILE = 0xD8
DOWN_ARROW_TILE = 0xEE
RIGHT_ARROW_TILE = 0xED
BAR_TILE = 0xC0
BAR_WIDTH = 5
TIMES = 0xF1
MOD_DEX_TRACKER = 2
TRACKER = MOD_DEX_TRACKER + 1
HARD_MODE_BIT = 1 << 4  # wOptions2 bit 4 (HARD_MODE)
BUG_CONTEST_BIT = 1 << 2  # wStatusFlags2 bit 2 (STATUSFLAGS2_BUG_CONTEST_TIMER_F)
STARTMENUITEM_POKEMON = 1
STARTMENUITEM_PACK = 2
STARTMENUITEM_OPTION = 5
STARTMENUITEM_EXIT = 6

CHAR_A = 0x80
CHAR_a = 0xA0
CHAR_0 = 0xF6
CHAR_MAP = {
    " ": 0x7F,
    ":": 0x9C,
}


def encode_text(s):
    out = []
    for ch in s:
        if "A" <= ch <= "Z":
            out.append(CHAR_A + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(CHAR_a + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(CHAR_0 + ord(ch) - ord("0"))
        else:
            out.append(CHAR_MAP[ch])
    return out


def visible_entries(game):
    items = game.read("wMenuItemsList", 16)
    return list(items[1:1 + items[0]])


def cursor_pos(game):
    """1-based flat cursor index (wMenuCursorPosition)."""
    return game.read("wMenuCursorPosition")[0]


def tile(game, x, y):
    return game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)[y * SCREEN_WIDTH + x]


def tile_slice(game, x, y, width):
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    start = y * SCREEN_WIDTH + x
    return list(tmap[start:start + width])


def unlock_all(game, with_mods=True):
    game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | 1,)))
    game.write("wPokegearFlags", bytes((game.read("wPokegearFlags")[0] | 0x80,)))
    if with_mods:
        game.write("wModsOwned", (1).to_bytes(4, "little"))


def nine_entries(game):
    """Everything but Mods and Pokegear: 9 entries (5 rows, empty bottom-right)."""
    unlock_all(game, with_mods=False)
    game.write("wPokegearFlags", bytes((game.read("wPokegearFlags")[0] & 0x7F,)))


def start_bug_contest(game):
    now = [game.read("wCurDay")[0]] + [
        game.gb.memory[game.symbol(name)[1]]
        for name in ("hHours", "hMinutes", "hSeconds")
    ]
    game.write("wBugContestStartTime", bytes(now))
    game.write("wBugContestMinsRemaining", bytes((20, 0)))
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | BUG_CONTEST_BIT,)))


@pytest.mark.parametrize("setup, expected_count, expected_rows", [
    ("minimal", 5, 3),     # Status, Quests, Merits, Option, Exit
    ("all_no_mods", 10, 5),
    ("all_with_mods", 11, 6),
])
def test_drawer_dynamic_height_bottom_anchored(town_state, setup, expected_count, expected_rows):
    with Game() as game:
        game.load_state(town_state)
        if setup == "minimal":
            # Hide Pokedex, Party, Pokegear, Pack (via link mode), Save (via link mode) -> 5 items
            game.write("wStatusFlags", b"\x00")
            game.write("wPartyCount", b"\x00")
            game.write("wPokegearFlags", b"\x00")
            game.write("wLinkMode", b"\x01")
        elif setup == "all_no_mods":
            unlock_all(game, with_mods=False)
        elif setup == "all_with_mods":
            unlock_all(game, with_mods=True)

        game.press("start", 2, 60)
        entries = visible_entries(game)
        assert len(entries) == expected_count
        expected_top = (SCREEN_HEIGHT - 2) - expected_rows
        assert game.read("wMenuBorderLeftCoord")[0] == 0
        assert game.read("wMenuBorderRightCoord")[0] == SCREEN_WIDTH - 1
        assert game.read("wMenuBorderBottomCoord")[0] == SCREEN_HEIGHT - 1
        assert game.read("wMenuBorderTopCoord")[0] == expected_top
        # Top-left border corner at (0, expected_top), solid cursor at (1, expected_top + 1)
        assert tile(game, 0, expected_top) == tile(game, 0, 0)
        assert tile(game, COL1_CURSOR_X, expected_top + 1) == CURSOR_SOLID
        # Column 1 (x=2) and Column 2 (x=11) both have non-blank text on row 0
        assert tile(game, COL1_CURSOR_X + 1, expected_top + 1) != 0x7F
        assert tile(game, COL2_CURSOR_X + 1, expected_top + 1) != 0x7F
        if setup == "all_with_mods":
            # Row 0: col 1 = #mon (x=2), col 2 = Bag (x=11); no overlap!
            assert tile_slice(game, COL2_CURSOR_X + 1, expected_top + 1, 3) == encode_text("Bag")
            # Row 3 (y=14): col 2 = Merits; row 4 (y=15): Save, Options; row 5 (y=16): Exit
            assert tile_slice(game, COL2_CURSOR_X + 1, 14, 6) == encode_text("Merits")
            assert tile_slice(game, COL1_CURSOR_X + 1, 15, 4) == encode_text("Save")
            assert tile_slice(game, COL2_CURSOR_X + 1, 15, 7) == encode_text("Options")
            assert tile_slice(game, COL1_CURSOR_X + 1, 16, 4) == encode_text("Exit")


def test_four_way_wrap_even_count(town_state):
    """10 entries (5x2 grid): Up/Down wrap in both columns, Left/Right toggle every row."""
    with Game() as game:
        game.load_state(town_state)
        unlock_all(game, with_mods=False)
        game.press("start", 2, 60)
        assert len(visible_entries(game)) == 10
        assert cursor_pos(game) == 1  # (row 0, col 0)

        # Up from top-left (1) wraps to bottom-left (9)
        game.press("up", 2, 12)
        assert cursor_pos(game) == 9
        # Down from bottom-left (9) wraps back to top-left (1)
        game.press("down", 2, 12)
        assert cursor_pos(game) == 1

        # Right from top-left (1) -> top-right (2), Left -> back to 1
        game.press("right", 2, 12)
        assert cursor_pos(game) == 2
        game.press("left", 2, 12)
        assert cursor_pos(game) == 1

        # Move to top-right (2), Up wraps to bottom-right (10), Down wraps to top-right (2)
        game.press("right", 2, 12)
        assert cursor_pos(game) == 2
        game.press("up", 2, 12)
        assert cursor_pos(game) == 10
        assert tile(game, COL2_CURSOR_X, 16) == CURSOR_SOLID
        game.press("down", 2, 12)
        assert cursor_pos(game) == 2
        assert tile(game, COL2_CURSOR_X, 12) == CURSOR_SOLID


def test_four_way_wrap_odd_count(town_state):
    """9 entries (5 rows, empty bottom-right): right column skips empty cell and wraps;
    lone bottom-left item stays put on Left and Right."""
    with Game() as game:
        game.load_state(town_state)
        nine_entries(game)
        game.press("start", 2, 60)
        assert len(visible_entries(game)) == 9
        assert cursor_pos(game) == 1

        # Left column: Up from 1 wraps to lone bottom-left (9)
        game.press("up", 2, 12)
        assert cursor_pos(game) == 9
        # Lone bottom-left (9): Right and Left both stay put!
        game.press("right", 2, 12)
        assert cursor_pos(game) == 9
        game.press("left", 2, 12)
        assert cursor_pos(game) == 9
        # Down from 9 wraps to 1
        game.press("down", 2, 12)
        assert cursor_pos(game) == 1

        # Right column: top-right is 2, bottom-most filled in right col is 8 (row 3)
        game.press("right", 2, 12)
        assert cursor_pos(game) == 2
        # Up from 2 skips empty cell (row 4, col 1) and wraps directly to 8
        game.press("up", 2, 12)
        assert cursor_pos(game) == 8
        assert tile(game, COL2_CURSOR_X, 15) == CURSOR_SOLID
        # Down from 8 skips empty cell and wraps directly to 2
        game.press("down", 2, 12)
        assert cursor_pos(game) == 2


def test_four_way_select_reorder_save_and_cancel(town_state):
    """SELECT reordering moves carried item 4-way with wrap, shows ▲▼◀▶Move / A: OK
    in Day/Time box, saves on A/SELECT, and restores on B."""
    with Game() as game:
        game.load_state(town_state)
        nine_entries(game)  # 9 entries (odd count)
        game.press("start", 2, 60)
        orig = visible_entries(game)
        assert len(orig) == 9

        # Pick up item 0 (index 0, top-left)
        game.press("select", 2, 20)
        # Move hint in Day/Time box (x=1..8, y=1..2)
        expected_line1 = [UP_ARROW_TILE, DOWN_ARROW_TILE, LEFT_ARROW_TILE, RIGHT_ARROW_TILE] + encode_text("Move")
        assert tile_slice(game, 1, 1, 8) == expected_line1
        assert tile_slice(game, 1, 2, 5) == encode_text("A: OK")
        # Left arrow glyph reached VRAM at $c5
        vram_c5 = bytes(game.gb.memory[0x8800 + (LEFT_ARROW_TILE - 0x80) * 16:
                                       0x8800 + (LEFT_ARROW_TILE - 0x80 + 1) * 16])
        assert any(vram_c5)
        # Hollow cursor on carried item
        assert tile(game, COL1_CURSOR_X, 12) == CURSOR_HOLLOW

        # Move Right -> swaps index 0 and 1
        game.press("right", 2, 12)
        assert cursor_pos(game) == 2
        cur = visible_entries(game)
        assert cur[0] == orig[1] and cur[1] == orig[0]

        # Move Up -> wraps in right column from index 1 to index 7 (skipping empty cell!)
        game.press("up", 2, 12)
        assert cursor_pos(game) == 8
        cur = visible_entries(game)
        assert cur[7] == orig[0] and cur[1] == orig[7]

        # Move Down -> wraps back to index 1
        game.press("down", 2, 12)
        assert cursor_pos(game) == 2
        assert visible_entries(game)[1] == orig[0]

        # Move Left -> back to index 0, then Up -> wraps to lone bottom-left (index 8)
        game.press("left", 2, 12)
        assert cursor_pos(game) == 1
        game.press("up", 2, 12)
        assert cursor_pos(game) == 9
        assert visible_entries(game)[8] == orig[0]

        # Right on lone bottom-left stays put (no swap)
        before_noop = visible_entries(game)
        game.press("right", 2, 12)
        assert cursor_pos(game) == 9
        assert visible_entries(game) == before_noop

        # B cancels and restores original order & Day/Time box badges
        game.press("b", 2, 30)
        assert visible_entries(game) == orig
        assert cursor_pos(game) == 1
        assert tile_slice(game, 1, 1, 3) == [ICON_TILE, ICON_TILE + 1, ICON_TILE + 2]

        # Pick up item 0 again, move Right, and save with A
        game.press("select", 2, 20)
        game.press("right", 2, 12)
        game.press("a", 2, 30)
        saved = visible_entries(game)
        assert saved[0] == orig[1] and saved[1] == orig[0]
        assert cursor_pos(game) == 2

        # Close and reopen: saved order persists
        game.press("b", 2, 60)
        game.press("start", 2, 60)
        assert visible_entries(game) == saved

        # Pick up item at cursor 2 (orig[0]), move Left back, save with SELECT
        game.press("select", 2, 20)
        game.press("left", 2, 12)
        game.press("select", 2, 30)
        assert visible_entries(game) == orig


def test_hard_mode_no_box_under_day_time(town_state):
    """Hard Mode draws no box under Day/Time: its label is on the drawer's
    top border (test_start_menu_hard_mode.py)."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions2", bytes((game.read("wOptions2")[0] | HARD_MODE_BIT,)))
        game.press("start", 2, 60)
        # Day/Time badges at y=1
        assert tile_slice(game, 1, 1, 3) == [ICON_TILE, ICON_TILE + 1, ICON_TILE + 2]
        assert tile(game, 0, 4) != tile(game, 0, 0)
        assert tile_slice(game, 1, 5, 9) != encode_text("Hard Mode")


def test_bug_contest_hud_layout(town_state):
    """Bug Contest mode: 4-row full-width Contest box at y=0..3, Day/Time at
    x=0..9, y=4..7, Dex Tracker at x=10..19, y=4..7, Hard Mode hidden."""
    with Game() as game:
        game.load_state(town_state)
        unlock_all(game, with_mods=True)
        game.write("wOptions2", bytes((game.read("wOptions2")[0] | HARD_MODE_BIT,)))
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        game.write("wDexTrackerSpecies", bytes((0x54, 0, 15)))  # Magikarp x15
        game.write("wParkBallsRemaining", bytes((17,)))
        game.write("wContestMon", [0x0A])  # Caterpie
        game.write("wContestMonLevel", bytes((14,)))
        start_bug_contest(game)

        game.press("start", 2, 60)

        # Contest box at x=0..19, y=0..3
        assert tile_slice(game, 1, 1, 6) == encode_text("Caught")
        assert tile_slice(game, 1, 2, 6) == encode_text("Balls:")
        assert tile_slice(game, 7, 2, 2) == encode_text("17")
        assert tile_slice(game, 10, 2, 5) == encode_text("Level")
        assert tile_slice(game, 16, 2, 2) == encode_text("14")

        # Day/Time box at x=0..9, y=4..7 (badges at y=5)
        assert tile(game, 0, 4) == tile(game, 0, 0)
        assert tile_slice(game, 1, 5, 3) == [ICON_TILE, ICON_TILE + 1, ICON_TILE + 2]

        # Dex Tracker box at x=10..19, y=4..7
        assert tile(game, 10, 4) == tile(game, 0, 0)
        assert tile(game, 14, 5) == TIMES
        assert tile_slice(game, 14, 6, BAR_WIDTH) == [BAR_TILE + i for i in range(BAR_WIDTH)]

        # Hard Mode text is hidden during Bug Contest
        assert tile_slice(game, 1, 5, 9) != encode_text("Hard Mode")

        # Drawer sits cleanly below HUD (y=11..17 for 9 entries)
        assert game.read("wMenuBorderTopCoord")[0] == 11
        assert game.read("wMenuBorderBottomCoord")[0] == SCREEN_HEIGHT - 1


def test_right_column_submenu_return_solidifies_cursor(town_state):
    """Returning from a right-column submenu (x=10) turns ▷ solid ▶ before fade-in."""
    with Game() as game:
        game.load_state(town_state)
        game.press("start", 2, 60)
        # Move to right column, row 0 (index 1 -> Pack)
        game.press("right", 2, 12)
        assert cursor_pos(game) == 2
        assert visible_entries(game)[1] == STARTMENUITEM_PACK
        game.press("a", 2, 120)  # Open Pack
        fading_col2 = []
        game.gb.hook_register(
            *game.symbol("FadeInPalettes_EnableDynNoApply"),
            lambda _: fading_col2.append(
                list(game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)[COL2_CURSOR_X::SCREEN_WIDTH])
            ),
            None,
        )
        game.press("b", 2, 120)
        assert fading_col2
        assert CURSOR_HOLLOW not in fading_col2[0]
        assert CURSOR_SOLID in fading_col2[0]
