"""Merits menu (checklist with a progress bar) and its overworld toast."""

import pytest

from harness import ROOT, Game
from test_16bit_placeholders import run_script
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
LIST_Y = 4  # first visible merit's row; one merit every 2 rows
LIST_ROWS = 4  # merits visible at once

# Merit names in MERIT_* order (constants/merit_constants.asm)
MERITS = [
    "Defeat Falkner",
    "Defeat Bugsy",
    "Defeat Whitney",
    "Defeat Morty",
    "Defeat Chuck",
    "Defeat Jasmine",
    "Defeat Pryce",
    "Defeat Clair",
    "Defeat Will",
    "Defeat Koga",
    "Defeat Bruno",
    "Defeat Karen",
    "Defeat Lance",
]
NUM_MERITS = len(MERITS)


def merit_event(game, merit):
    """A merit's earn_event, read from its MeritTable entry (8 bytes each)."""
    bank, addr = game.symbol("MeritTable")
    addr += merit * 8
    return game.gb.memory[bank, addr] | (game.gb.memory[bank, addr + 1] << 8)


def far_string(game, entry_addr, bank):
    """The string a table's dba at bank:entry_addr points to (through its stored bank)."""
    mem = game.gb.memory
    text_bank = mem[bank, entry_addr]
    addr = mem[bank, entry_addr + 1] | (mem[bank, entry_addr + 2] << 8)
    out = bytearray()
    while (c := mem[text_bank, addr]) != 0x50:  # "@"
        out.append(c)
        addr += 1
    return text_bank, bytes(out)


def test_merit_table_points_at_far_text():
    """Names and descriptions live in their own floating sections: each entry
    stores the bank of each string, not just its address."""
    with Game() as game:
        bank, table = game.symbol("MeritTable")
        for merit, name in enumerate(MERITS):
            entry = table + merit * 8
            text_bank, text = far_string(game, entry + 2, bank)
            assert text == encode_text(name)
            assert text_bank == game.symbol(f"MeritDefeat{name.split()[-1]}Name")[0]
            _, desc = far_string(game, entry + 5, bank)
            assert desc.startswith(encode_text(name))


def merit_row(slot):
    return LIST_Y + 2 * slot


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


def assert_merit_row(game, slot, merit, earned):
    y = merit_row(slot)
    row = tile_row(game, y)
    name = encode_text(MERITS[merit])
    assert row[2] == (TICK if earned else BOX)
    assert row[4:4 + len(name)] == name
    pal = PAL_MERIT_EARNED if earned else PAL_BG_TEXT
    assert attr(game, 2, y) == pal
    assert attr(game, 4, y) == pal


def assert_progress(game, earned):
    assert encode_text(f"{earned}/{NUM_MERITS}") in tile_row(game, 0)
    filled = earned * BAR_WIDTH // NUM_MERITS
    percent = str(earned * 100 // NUM_MERITS)
    bar = tile_row(game, BAR_Y)
    assert bar[1:15] == bytes(
        [BAR_LEFT] + [BAR_FULL] * filled + [BAR_EMPTY] * (BAR_WIDTH - filled) + [BAR_RIGHT])
    assert bar[19 - len(percent) - 1:19] == encode_text(percent) + bytes((CHAR_PERCENT,))
    assert attr(game, 2, BAR_Y) == PAL_MERIT_EARNED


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
        assert_progress(game, 0)

        # every merit is listed from the start: empty box, plain name
        assert tile_row(game, merit_row(0))[1] == CHAR_CURSOR
        for slot in range(min(LIST_ROWS, NUM_MERITS)):
            assert_merit_row(game, slot, slot, earned=False)
        assert encode_text("Not yet earned.") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_LOCKED

        # the list scrolls through every merit, each with its own description
        for merit in range(NUM_MERITS):
            assert encode_text(MERITS[merit]) in tile_row(game, 13)
            game.press("down", 2, 20)

        # then Cancel: the status line resets and A closes the menu
        assert encode_text("Close Merits.") in tile_row(game, 13)
        assert attr(game, 1, 16) == PAL_BG_TEXT
        game.press("up", 2, 20)
        assert encode_text(MERITS[-1]) in tile_row(game, 13)
        game.press("down", 2, 20)
        game.press("a", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


def assert_merits_position(game, scroll, cursor_y):
    assert game.read("wMenuScrollPosition")[0] == scroll
    assert game.read("wMenuCursorY")[0] == cursor_y
    assert tile_row(game, merit_row(cursor_y - 1))[1] == CHAR_CURSOR
    selected = scroll + cursor_y - 1
    desc = "Close Merits." if selected == NUM_MERITS else MERITS[selected]
    assert encode_text(desc) in tile_row(game, 13)
    assert_merit_row(game, 0, scroll, earned=False)


def test_merits_menu_left_right_pages(town_state):
    last = NUM_MERITS + 1 - LIST_ROWS  # last scroll position (Cancel at the bottom)
    with Game() as game:
        game.load_state(town_state)
        open_merits(game)

        # Right: a page down at a time, the cursor keeping its row
        game.press("down", 2, 20)
        assert_merits_position(game, 0, 2)
        game.press("right", 2, 20)
        assert_merits_position(game, LIST_ROWS, 2)
        game.press("left", 2, 20)
        assert_merits_position(game, 0, 2)
        game.press("up", 2, 20)

        scroll = 0
        while scroll < last:
            scroll = min(scroll + LIST_ROWS, last)
            game.press("right", 2, 20)
            assert_merits_position(game, scroll, 1)
        # on the last page: to the bottom row (Cancel), then wrap to the top
        game.press("right", 2, 20)
        assert_merits_position(game, last, LIST_ROWS)
        game.press("right", 2, 20)
        assert_merits_position(game, 0, 1)

        # Left on the top row of the first page wraps to Cancel
        game.press("left", 2, 20)
        assert_merits_position(game, last, LIST_ROWS)
        while scroll > 0:
            scroll = max(scroll - LIST_ROWS, 0)
            game.press("left", 2, 20)
            assert_merits_position(game, scroll, LIST_ROWS)
        # on the first page: to the top row
        game.press("left", 2, 20)
        assert_merits_position(game, 0, 1)

        # still closes normally
        game.press("b", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


def test_merits_menu_first_earned(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, merit_event(game, 0))
        open_merits(game)

        assert_progress(game, 1)
        assert_merit_row(game, 0, 0, earned=True)
        assert_merit_row(game, 1, 1, earned=False)
        assert encode_text("EARNED!") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_EARNED

        game.press("down", 2, 20)
        assert encode_text(MERITS[1]) in tile_row(game, 13)
        assert encode_text("Not yet earned.") in tile_row(game, 16)
        assert attr(game, 1, 16) == PAL_MERIT_LOCKED


def test_merits_menu_all_earned(town_state):
    with Game() as game:
        game.load_state(town_state)
        for merit in range(NUM_MERITS):
            set_event_flag(game, merit_event(game, merit))
        open_merits(game)

        assert_progress(game, NUM_MERITS)
        for slot in range(min(LIST_ROWS, NUM_MERITS)):
            assert_merit_row(game, slot, slot, earned=True)
        assert encode_text("EARNED!") in tile_row(game, 16)

        game.press("b", 2, 60)
        assert STARTMENUITEM_MERITS in visible_entries(game)


@pytest.mark.parametrize("merit", range(NUM_MERITS), ids=MERITS)
def test_earning_a_merit_queues_its_toast_once(town_state, merit):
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


def test_lances_room_waits_for_the_merit_banner():
    """Regression: Lance's script goes from text boxes straight into the Hall of
    Fame, so his banner never showed. It now waits for it after the trophy text
    (and the Battle Points award)."""
    text = (ROOT / "maps/areas/PokemonLeague/asm/LancesRoom.asm").read_text(encoding="utf-8")
    assert ("\twritetext LanceBattleAfterTextTropySenttoBedroomPC\n"
            "\tpromptbutton\n"
            "\tsetval 1\n"
            "\tcallstd ReceiveBPScript\n"
            "\tclosetext\n"
            "\tcallasm WaitForQuestNotify") in text
    assert text.index("setevent EVENT_BEAT_CHAMPION_LANCE") < text.index("callasm WaitForQuestNotify")


def test_wait_for_quest_notify_plays_the_banner_inside_a_script(town_state):
    """Lance's pattern: earn the merit, a text box, wait, more text: the banner
    shows and slides away before the script goes on."""
    lance = MERITS.index("Defeat Lance")
    with Game() as game:
        game.load_state(town_state)
        event = merit_event(game, lance)
        bank, addr = game.symbol("WaitForQuestNotify")
        game.hook("DrawQuestNotifyBar")
        run_script(game,
                   ("setevent", event.to_bytes(2, "little")),
                   ("opentext", b""), ("closetext", b""),
                   ("callasm", bytes((bank, addr & 0xFF, addr >> 8))),
                   ("opentext", b""), ("closetext", b""),
                   ("end", b""))
        game.until(lambda: game.read_raw("wMapReentryScriptQueueFlag")[0] == 0, limit=200)
        game.until(lambda: "DrawQuestNotifyBar" in game.hits, limit=300, step=2)
        assert game.read_raw("wScriptMode") != b"\x00"  # still inside the script
        assert encode_text(" MERIT EARNED! ") in tile_row(game, 0)
        assert encode_text("Defeat Lance") in tile_row(game, 1)

        # the ~5 second hold plays out in full before the script carries on
        frames = game.until(lambda: game.read_raw("wScriptMode") == b"\x00", limit=1200, step=4)
        assert frames >= 5 * 60
        assert game.read("wQuestNotifyID")[0] == 0
        assert game.read("wLandmarkSignTimer")[0] == 0


@pytest.mark.parametrize("merit", range(NUM_MERITS), ids=MERITS)
def test_merit_toast_banner(town_state, merit):
    pal_bg_text_offset = PAL_BG_TEXT * 8  # 8 bytes per palette
    with Game() as game:
        game.load_state(town_state)
        set_event_flag(game, merit_event(game, merit))
        game.write("wQuestNotifyID", bytes((0xFF - merit,)))
        game.write("wLandmarkSignTimer", bytes((0,)))
        game.tick(20)

        assert encode_text(" MERIT EARNED! ") in tile_row(game, 0)
        assert encode_text(MERITS[merit]) in tile_row(game, 1)
        pal = game.read("wBGPals1", 8 * 8)[pal_bg_text_offset:pal_bg_text_offset + 2]
        assert pal == rgb555(2, 11, 5)
