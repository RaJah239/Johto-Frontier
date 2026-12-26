"""Option A Quest Log menu (empty state with 0 quests defined)."""

from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
STARTMENUITEM_QUESTS = 12
SET_FLAG = 1

CHAR_A = 0x80
CHAR_a = 0xA0
CHAR_0 = 0xF6
CHAR_SPACE = 0x7F
CHAR_MAP = {
    " ": CHAR_SPACE,
    "/": 0xF3,
    "[": 0x9E,
    "]": 0x9F,
    "!": 0xE7,
    ".": 0xE8,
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
    return bytes(out)


def tile_row(game, y):
    tmap = game.read("wTilemap", SCREEN_WIDTH * 18)
    return tmap[y * SCREEN_WIDTH:(y + 1) * SCREEN_WIDTH]


def open_quests_from_start_menu(game):
    game.press("start", 2, 60)
    items = game.read("wMenuItemsList", 16)
    visible = list(items[1:1 + items[0]])
    idx = visible.index(STARTMENUITEM_QUESTS)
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


def test_quests_menu_empty_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_quests_from_start_menu(game)

        assert game.read("wQuestsListCount")[0] == 0
        assert game.read("wQuestsClearedCount")[0] == 0
        assert encode_text("QUESTS") in tile_row(game, 0)
        assert encode_text("0/0") in tile_row(game, 0)
        assert encode_text("No quests yet.") in tile_row(game, 6)

        game.press("b", 2, 60)
        items = game.read("wMenuItemsList", 16)
        visible = list(items[1:1 + items[0]])
        assert STARTMENUITEM_QUESTS in visible


def test_event_flag_set_with_no_quests_does_not_notify(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(game, "EventFlagAction", bc=SET_FLAG << 8, de=1)
        assert game.read("wQuestNotifyID")[0] == 0


EVENT_HEALED_MOOMOO = 50
EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO = 52


def set_event_flag(game, flag):
    bank, addr = game.symbol("wEventFlags")
    offset = flag >> 3
    bit = 1 << (flag & 7)
    game.gb.memory[bank, addr + offset] |= bit


def test_heal_moomoo_quest_unlock_and_clear(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        open_quests_from_start_menu(game)

        assert game.read("wQuestsListCount")[0] == 1
        assert game.read("wQuestsClearedCount")[0] == 0
        assert encode_text("0/1") in tile_row(game, 0)
        assert encode_text("Heal Moomoo") in tile_row(game, 2)
        assert encode_text("Feed Moomoo at") in tile_row(game, 13)
        assert encode_text("CLEAR") not in tile_row(game, 1)

        game.press("b", 2, 60)
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(
            game, "EventFlagAction", bc=SET_FLAG << 8, de=EVENT_HEALED_MOOMOO
        )
        assert game.read("wQuestNotifyID")[0] == 1

    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        set_event_flag(game, EVENT_HEALED_MOOMOO)
        open_quests_from_start_menu(game)

        assert game.read("wQuestsListCount")[0] == 1
        assert game.read("wQuestsClearedCount")[0] == 1
        assert encode_text("1/1") in tile_row(game, 0)
        assert encode_text("Heal Moomoo") in tile_row(game, 2)
        assert encode_text("CLEAR") in tile_row(game, 1)


def rgb555(r, g, b):
    val = r | (g << 5) | (b << 10)
    return bytes((val & 0xFF, val >> 8))


def test_new_quest_and_quest_clear_toast_banners(town_state):
    pal_bg_text_offset = 7 * 8  # PAL_BG_TEXT = 7, 8 bytes per palette

    # Unlock event -> Royal Blue " NEW QUEST " banner
    with Game() as game:
        game.load_state(town_state)
        game.write("wQuestNotifyID", bytes((0,)))
        call_rom_routine(
            game, "EventFlagAction", bc=SET_FLAG << 8, de=EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO
        )
        assert game.read("wQuestNotifyID")[0] == 1

        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        game.write("wQuestNotifyID", bytes((1,)))
        game.write("wLandmarkSignTimer", bytes((0,)))
        game.tick(20)

        assert encode_text(" NEW QUEST ") in tile_row(game, 0)
        assert encode_text("Heal Moomoo") in tile_row(game, 1)
        pal = game.read("wBGPals1", 8 * 8)[pal_bg_text_offset:pal_bg_text_offset + 2]
        assert pal == rgb555(3, 8, 18)

    # Clear event -> Dark Slate " QUEST CLEAR! " banner
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        set_event_flag(game, EVENT_HEALED_MOOMOO)
        game.write("wQuestNotifyID", bytes((1,)))
        game.write("wLandmarkSignTimer", bytes((0,)))
        game.tick(20)

        assert encode_text(" QUEST CLEAR! ") in tile_row(game, 0)
        assert encode_text("Heal Moomoo") in tile_row(game, 1)
        pal = game.read("wBGPals1", 8 * 8)[pal_bg_text_offset:pal_bg_text_offset + 2]
        assert pal == rgb555(4, 6, 10)


def test_quests_cursor_moves_and_a_does_not_select_quest(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        open_quests_from_start_menu(game)

        # Starts on quest row 1 with solid cursor; pressing A does nothing
        assert game.read("wMenuCursorY")[0] == 1
        assert game.read("wMenuJoypad")[0] == 0
        assert tile_row(game, 2)[1] == 0xED  # solid cursor ▶

        game.press("a", 2, 20)
        assert game.read("wMenuCursorY")[0] == 1
        assert game.read("wMenuJoypad")[0] == 0
        assert tile_row(game, 2)[1] == 0xED  # not hollow ▷
        assert encode_text("Feed Moomoo at") in tile_row(game, 13)

        # Moving cursor down to Cancel and back up works
        game.press("down", 2, 20)
        assert game.read("wMenuCursorY")[0] == 2
        assert encode_text("Close Quest Log.") in tile_row(game, 13)

        game.press("up", 2, 20)
        assert game.read("wMenuCursorY")[0] == 1
        assert encode_text("Feed Moomoo at") in tile_row(game, 13)

        # Pressing A on Cancel still closes the Quest Log
        game.press("down", 2, 20)
        game.press("a", 2, 60)
        items = game.read("wMenuItemsList", 16)
        visible = list(items[1:1 + items[0]])
        assert STARTMENUITEM_QUESTS in visible


def test_quests_left_right_page_a_one_page_list(town_state):
    """With every quest on one page, Right/Left jump to the bottom/top row,
    then wrap to the other end."""
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        open_quests_from_start_menu(game)

        def assert_at(cursor_y, desc):
            assert game.read("wMenuScrollPosition")[0] == 0
            assert game.read("wMenuCursorY")[0] == cursor_y
            assert tile_row(game, 2 * cursor_y)[1] == 0xED
            assert encode_text(desc) in tile_row(game, 13)

        assert_at(1, "Feed Moomoo at")
        game.press("right", 2, 20)
        assert_at(2, "Close Quest Log.")
        game.press("right", 2, 20)
        assert_at(1, "Feed Moomoo at")
        game.press("left", 2, 20)
        assert_at(2, "Close Quest Log.")
        game.press("left", 2, 20)
        assert_at(1, "Feed Moomoo at")

        # SELECT still sorts after paging, and B closes
        game.press("right", 2, 20)
        game.press("up", 2, 20)
        game.press("select", 2, 30)
        assert encode_text("[ID]") in tile_row(game, 0)
        assert_at(1, "Feed Moomoo at")
        game.press("b", 2, 60)
        items = game.read("wMenuItemsList", 16)
        visible = list(items[1:1 + items[0]])
        assert STARTMENUITEM_QUESTS in visible
