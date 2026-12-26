"""Merits menu (checklist with a progress bar) and its overworld toast."""

from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)
from test_quests import encode_text, rgb555, set_event_flag, tile_row

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18
STARTMENUITEM_SAVE = 4
STARTMENUITEM_MERITS = 13
SET_FLAG = 1
CHAR_CURSOR = 0xED  # ▶
CHAR_PERCENT = 0xC9  # <%>
PAL_BG_TEXT = 7
PAL_MERIT_EARNED = 2
PAL_MERIT_LOCKED = 3

# gfx/merits/merits.png tiles
BOX, TICK, BAR_LEFT, BAR_EMPTY, BAR_FULL, BAR_RIGHT = range(6)
BAR_Y = 2
BAR_WIDTH = 12
LIST_Y = 4  # first merit's row
NOTIFY_MERIT_0 = 0xFF  # $ff - merit ID


def morty_event(game):
    """EVENT_BEAT_MORTY, read from the first MeritTable entry."""
    bank, addr = game.symbol("MeritTable")
    return game.gb.memory[bank, addr] | (game.gb.memory[bank, addr + 1] << 8)


def visible_entries(game):
    items = game.read("wMenuItemsList", 16)
    return list(items[1:1 + items[0]])


def attr(game, x, y):
    return game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)[y * SCREEN_WIDTH + x] & 7


def open_merits(game):
    game.press("start", 2, 60)
    visible = visible_entries(game)
    idx = visible.index(STARTMENUITEM_MERITS)
    cur = game.read("wMenuCursorPosition")[0] - 1
    if (cur & 1) != (idx & 1):
        game.press("right", 2, 12)
        cur = game.read("wMenuCursorPosition")[0] - 1
    row_diff = (idx >> 1) - (cur >> 1)
    button = "down" if row_diff > 0 else "up"
    for _ in range(abs(row_diff)):
        game.press(button, 2, 12)
    assert game.read("wMenuCursorPosition")[0] - 1 == idx
    game.press("a", 2, 90)


def test_merits_entry_sits_right_before_save(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.press("start", 2, 60)
        visible = visible_entries(game)
        idx = visible.index(STARTMENUITEM_MERITS)
        assert visible[idx + 1] == STARTMENUITEM_SAVE


def test_merits_menu_unearned(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_merits(game)

        assert encode_text("MERITS") in tile_row(game, 0)
        assert encode_text("0/1") in tile_row(game, 0)
        bar = tile_row(game, BAR_Y)
        assert bar[1:15] == bytes([BAR_LEFT] + [BAR_EMPTY] * BAR_WIDTH + [BAR_RIGHT])
        assert bar[17:19] == encode_text("0") + bytes((CHAR_PERCENT,))

        # listed from the start: empty box, plain name
        row = tile_row(game, LIST_Y)
        assert row[1] == CHAR_CURSOR
        assert row[2] == BOX
        assert row[4:16] == encode_text("Defeat Morty")
        assert attr(game, 4, LIST_Y) == PAL_BG_TEXT
        assert encode_text("Defeat Morty") in tile_row(game, 13)
        assert encode_text("Not yet earned.") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_LOCKED

        # Cancel row resets the status line; A on it closes the menu
        game.press("down", 2, 20)
        assert encode_text("Close Merits.") in tile_row(game, 13)
        assert attr(game, 1, 16) == PAL_BG_TEXT
        game.press("up", 2, 20)
        assert encode_text("Defeat Morty") in tile_row(game, 13)
        game.press("down", 2, 20)
        game.press("a", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


def test_merits_menu_earned(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, morty_event(game))
        open_merits(game)

        assert encode_text("1/1") in tile_row(game, 0)
        bar = tile_row(game, BAR_Y)
        assert bar[2:14] == bytes([BAR_FULL] * BAR_WIDTH)
        assert bar[15:19] == encode_text("100") + bytes((CHAR_PERCENT,))
        assert attr(game, 2, BAR_Y) == PAL_MERIT_EARNED

        row = tile_row(game, LIST_Y)
        assert row[2] == TICK
        assert row[4:16] == encode_text("Defeat Morty")
        assert attr(game, 2, LIST_Y) == PAL_MERIT_EARNED
        assert attr(game, 4, LIST_Y) == PAL_MERIT_EARNED
        assert encode_text("EARNED!") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_EARNED

        game.press("b", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


def test_beating_morty_queues_merit_toast_once(town_state):
    with Game() as game:
        game.load_state(town_state)
        event = morty_event(game)
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(game, "EventFlagAction", bc=SET_FLAG << 8, de=event)
        assert game.read("wQuestNotifyID")[0] == NOTIFY_MERIT_0

        # already set: no 0 -> 1 transition, no new toast
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(game, "EventFlagAction", bc=SET_FLAG << 8, de=event)
        assert game.read("wQuestNotifyID")[0] == 0


def test_merit_toast_banner(town_state):
    pal_bg_text_offset = PAL_BG_TEXT * 8  # 8 bytes per palette
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, morty_event(game))
        game.write("wQuestNotifyID", bytes((NOTIFY_MERIT_0,)))
        game.write("wLandmarkSignTimer", bytes((0,)))
        game.tick(20)

        assert encode_text(" MERIT EARNED! ") in tile_row(game, 0)
        assert encode_text("Defeat Morty") in tile_row(game, 1)
        pal = game.read("wBGPals1", 8 * 8)[pal_bg_text_offset:pal_bg_text_offset + 2]
        assert pal == rgb555(2, 11, 5)
