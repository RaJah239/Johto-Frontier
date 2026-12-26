"""Merits menu (checklist with a progress bar) and its overworld toast."""

import pytest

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
LIST_Y = 4  # first merit's row; one merit every 2 rows

# MERIT_* IDs (constants/merit_constants.asm), in list order
MERIT_DEFEAT_FALKNER = 0
MERIT_DEFEAT_MORTY = 1
NAMES = {MERIT_DEFEAT_FALKNER: "Defeat Falkner", MERIT_DEFEAT_MORTY: "Defeat Morty"}


def merit_event(game, merit):
    """A merit's earn_event, read from its MeritTable entry (6 bytes each)."""
    bank, addr = game.symbol("MeritTable")
    addr += merit * 6
    return game.gb.memory[bank, addr] | (game.gb.memory[bank, addr + 1] << 8)


def merit_row(merit):
    return LIST_Y + 2 * merit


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


def assert_merit_row(game, merit, earned):
    row = tile_row(game, merit_row(merit))
    name = encode_text(NAMES[merit])
    assert row[2] == (TICK if earned else BOX)
    assert row[4:4 + len(name)] == name
    pal = PAL_MERIT_EARNED if earned else PAL_BG_TEXT
    assert attr(game, 2, merit_row(merit)) == pal
    assert attr(game, 4, merit_row(merit)) == pal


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
        assert encode_text("0/2") in tile_row(game, 0)
        bar = tile_row(game, BAR_Y)
        assert bar[1:15] == bytes([BAR_LEFT] + [BAR_EMPTY] * BAR_WIDTH + [BAR_RIGHT])
        assert bar[17:19] == encode_text("0") + bytes((CHAR_PERCENT,))

        # every merit is listed from the start: empty box, plain name
        assert tile_row(game, merit_row(MERIT_DEFEAT_FALKNER))[1] == CHAR_CURSOR
        assert_merit_row(game, MERIT_DEFEAT_FALKNER, earned=False)
        assert_merit_row(game, MERIT_DEFEAT_MORTY, earned=False)
        assert encode_text("Defeat Falkner") in tile_row(game, 13)
        assert encode_text("Not yet earned.") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_LOCKED

        game.press("down", 2, 20)
        assert encode_text("Defeat Morty") in tile_row(game, 13)

        # Cancel row resets the status line; A on it closes the menu
        game.press("down", 2, 20)
        assert encode_text("Close Merits.") in tile_row(game, 13)
        assert attr(game, 1, 16) == PAL_BG_TEXT
        game.press("up", 2, 20)
        assert encode_text("Defeat Morty") in tile_row(game, 13)
        game.press("down", 2, 20)
        game.press("a", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


def test_merits_menu_half_earned(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, merit_event(game, MERIT_DEFEAT_FALKNER))
        open_merits(game)

        assert encode_text("1/2") in tile_row(game, 0)
        bar = tile_row(game, BAR_Y)
        half = BAR_WIDTH // 2
        assert bar[2:14] == bytes([BAR_FULL] * half + [BAR_EMPTY] * half)
        assert bar[16:19] == encode_text("50") + bytes((CHAR_PERCENT,))

        assert_merit_row(game, MERIT_DEFEAT_FALKNER, earned=True)
        assert_merit_row(game, MERIT_DEFEAT_MORTY, earned=False)
        assert encode_text("EARNED!") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_EARNED

        game.press("down", 2, 20)
        assert encode_text("Defeat Morty") in tile_row(game, 13)
        assert encode_text("Not yet earned.") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_LOCKED


def test_merits_menu_all_earned(town_state):
    with Game() as game:
        game.load_state(town_state)
        for merit in NAMES:
            set_event_flag(game, merit_event(game, merit))
        open_merits(game)

        assert encode_text("2/2") in tile_row(game, 0)
        bar = tile_row(game, BAR_Y)
        assert bar[2:14] == bytes([BAR_FULL] * BAR_WIDTH)
        assert bar[15:19] == encode_text("100") + bytes((CHAR_PERCENT,))
        assert attr(game, 2, BAR_Y) == PAL_MERIT_EARNED

        for merit in NAMES:
            assert_merit_row(game, merit, earned=True)
        assert encode_text("EARNED!") in tile_row(game, 16)

        game.press("b", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


@pytest.mark.parametrize("merit", [MERIT_DEFEAT_FALKNER, MERIT_DEFEAT_MORTY])
def test_beating_a_gym_leader_queues_merit_toast_once(town_state, merit):
    with Game() as game:
        game.load_state(town_state)
        event = merit_event(game, merit)
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(game, "EventFlagAction", bc=SET_FLAG << 8, de=event)
        assert game.read("wQuestNotifyID")[0] == 0xFF - merit

        # already set: no 0 -> 1 transition, no new toast
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(game, "EventFlagAction", bc=SET_FLAG << 8, de=event)
        assert game.read("wQuestNotifyID")[0] == 0


@pytest.mark.parametrize("merit", [MERIT_DEFEAT_FALKNER, MERIT_DEFEAT_MORTY])
def test_merit_toast_banner(town_state, merit):
    pal_bg_text_offset = PAL_BG_TEXT * 8  # 8 bytes per palette
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, merit_event(game, merit))
        game.write("wQuestNotifyID", bytes((0xFF - merit,)))
        game.write("wLandmarkSignTimer", bytes((0,)))
        game.tick(20)

        assert encode_text(" MERIT EARNED! ") in tile_row(game, 0)
        assert encode_text(NAMES[merit]) in tile_row(game, 1)
        pal = game.read("wBGPals1", 8 * 8)[pal_bg_text_offset:pal_bg_text_offset + 2]
        assert pal == rgb555(2, 11, 5)
