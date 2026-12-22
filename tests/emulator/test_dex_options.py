"""Pokédex option screen (Select on the main screen): layout and Move Dex."""

import pytest

from harness import MOVES, Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_battle_tower_champ_lock import set_champion

SCREEN_WIDTH = 20
DEXSTATE_MAIN_SCR = 0
DEXSTATE_UPDATE_MAIN_SCR = 1
DEXSTATE_UPDATE_OPTION_SCR = 8
UNOWN_DEX_FLAG = 1 << 1  # STATUSFLAGS_UNOWN_DEX_F
BLANK = 0x7F  # " "
STARTMENUITEM_POKEDEX = 0


def select_start_menu_item(game, item):
    """Move the 2-column Start Menu drawer's cursor onto item (STARTMENUITEM_*).

    Entries fill the drawer row by row (positions 1 2 / 3 4 / ...): from the
    top-left entry, Right picks the column and each Down moves one row.
    """
    entries = game.read("wMenuItemsList", 16)
    entries = list(entries[1:1 + entries[0]])
    assert item in entries, entries
    target = entries.index(item) + 1  # wMenuCursorPosition is 1-based
    assert game.read("wMenuCursorPosition")[0] == 1
    row, column = divmod(target - 1, 2)
    if column:
        game.press("right", 2, 12)
    for _ in range(row):
        game.press("down", 2, 12)
    assert game.read("wMenuCursorPosition")[0] == target, entries


def open_options(game, unown=False, champion=True):
    if unown:
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | UNOWN_DEX_FLAG,)))
    set_champion(game, champion)
    game.press("start", 2, 40)
    select_start_menu_item(game, STARTMENUITEM_POKEDEX)
    game.press("a", 2, 120)  # Pokédex
    game.press("select", 2, 60)
    assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR


def open_move_dex(game, unown=False):
    """From the option screen: Move Dex is the last entry."""
    game.hook("OpenAllMovesDetailsScreen")
    for _ in range(4 if unown else 3):
        game.press("down", 2, 10)
    game.press("a", 2, 0)
    game.until(lambda: "OpenAllMovesDetailsScreen" in game.hits, limit=300, step=1)
    game.tick(60)


def row(game, y):
    addr = game.symbol("wTilemap")[1] + y * SCREEN_WIDTH
    return bytes(game.gb.memory[addr + 1:addr + SCREEN_WIDTH - 1])


def text(game, y):
    return row(game, y)[2:].rstrip(bytes((BLANK,)))


def blank(line):
    return all(tile == BLANK for tile in line)


def options_snapshot(town_state, unown, champion=True):
    with Game() as game:
        game.load_state(town_state)
        open_options(game, unown, champion)
        return game.save_state()


@pytest.fixture(scope="module")
def options_state(town_state):
    return options_snapshot(town_state, False)


@pytest.fixture(scope="module")
def unown_options_state(town_state):
    return options_snapshot(town_state, True)


@pytest.fixture(params=(False, True), ids=("no_unown", "unown"))
def option_case(request, options_state, unown_options_state):
    unown = request.param
    return unown, unown_options_state if unown else options_state


@pytest.mark.parametrize("unown", (False, True), ids=("no_unown", "unown"))
def test_move_dex_is_locked_until_champion(town_state, unown):
    with Game() as game:
        game.load_state(town_state)
        open_options(game, unown=unown, champion=False)
        filled = (3, 5, 7, 9) if unown else (3, 5, 7)
        for y in filled:
            assert not blank(row(game, y)), y
        for y in range(4, 12, 2):
            assert blank(row(game, y)), y
        if not unown:
            assert blank(row(game, 9))
        assert blank(row(game, 11))

        # Pressing Down past the last entry stops before Move Dex.
        for _ in range(5):
            game.press("down", 2, 10)
        assert game.read("wDexArrowCursorPosIndex")[0] == (3 if unown else 2)

        # Pressing A on the last entry does not open Move Dex.
        game.hook("OpenAllMovesDetailsScreen")
        game.press("a", 2, 30)
        assert "OpenAllMovesDetailsScreen" not in game.hits


def test_modes_have_a_blank_row_between_them(option_case):
    unown, state = option_case
    with Game() as game:
        game.load_state(state)
        filled = (3, 5, 7, 9, 11) if unown else (3, 5, 7, 9)
        for y in filled:
            assert not blank(row(game, y)), y
        for y in range(4, 12, 2):
            assert blank(row(game, y)), y
        if not unown:
            assert blank(row(game, 10)) and blank(row(game, 11))


def test_move_dex_is_last_and_returns_to_options(option_case):
    unown, state = option_case
    with Game() as game:
        game.load_state(state)
        move_dex_row = 11 if unown else 9
        options = [text(game, y) for y in range(3, 12)]
        open_move_dex(game, unown)
        assert game.gb.memory[game.symbol("hSCX")[1]] == 0
        game.hook("Pokedex_InitOptionScreen.keep_cursor")
        game.press("b", 2, 0)  # close the move list
        game.until(lambda: "Pokedex_InitOptionScreen.keep_cursor" in game.hits,
                   limit=300, step=1)
        game.tick(60)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR
        # the cursor stays on Move Dex and the screen is redrawn as before
        assert game.read("wDexArrowCursorPosIndex")[0] == (4 if unown else 3)
        assert [text(game, y) for y in range(3, 12)] == options
        assert not blank(row(game, move_dex_row))

        # The Pokédex still works: back to the main screen, then open again.
        game.press("b", 2, 120)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_MAIN_SCR
        game.press("select", 2, 60)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR


def frame(game):
    game.gb.tick(1, True)
    return game.gb.screen.image.convert("RGB")


def colors(image):
    return {c for _, c in image.getcolors(160 * 144)}


BLACK = (0, 0, 0)


def test_move_dex_fades_in_without_flashes(options_state):
    # Regression: the screen went black, white, black again, then the list.
    with Game() as game:
        game.load_state(options_state)
        for _ in range(3):
            game.press("down", 2, 10)
        game.hook("OpenAllMovesDetailsScreen")
        game.gb.button_press("a")
        frames = []
        while "OpenAllMovesDetailsScreen" not in game.hits:
            frames.append(colors(frame(game)))
            if len(frames) == 2:
                game.gb.button_release("a")
            assert len(frames) < 300
        assert all(c != {BLACK} for c in frames)
        # it ends on a plain white screen, as from the bag
        assert len(frames[-1]) == 1 and frames[-1] != {BLACK}


def test_move_dex_starts_with_blank_bg_maps(options_state):
    # Regression: the previews' screen shakes and window showed Pokédex
    # tiles left in the hidden columns and the window map.
    with Game() as game:
        game.load_state(options_state)
        open_move_dex(game)
        m = game.gb.memory
        assert m[game.symbol("hWX")[1]] == 7
        for row in range(32):
            base = 0x9800 + row * 32
            assert all(m[0, base + x] == BLANK for x in range(20, 32)), row
            assert all(m[0, 0x9C00 + row * 32 + x] == BLANK for x in range(32)), row


def test_move_dex_closes_without_stray_colors(options_state):
    # Regression: the option screen was drawn with the Move Dex's palettes
    # (blue and red borders) before its own were set.
    with Game() as game:
        game.load_state(options_state)
        open_move_dex(game)
        game.hook("Pokedex_InitOptionScreen.keep_cursor")
        game.gb.button_press("b")
        shots = []
        for i in range(120):
            shots.append(frame(game))
            if i == 2:
                game.gb.button_release("b")
        final = shots[-1].tobytes()
        assert "Pokedex_InitOptionScreen.keep_cursor" in game.hits
        reached = False
        for shot in shots[3:]:
            if shot.tobytes() == final:
                reached = True
            elif reached:
                continue  # the blinking cursor
            else:
                assert len(colors(shot)) == 1  # plain white or black
        assert reached


def rgb(r, g, b):
    return (r | g << 5 | b << 10).to_bytes(2, "little")


PHYSICAL_COLORS = rgb(31, 28, 0) + rgb(27, 4, 2)  # gfx/battle/categories.pal
CONTACT_COL, CONTACT_ROW = 16, 13
DRAIN_KISS, DRAIN_PUNCH = MOVES["DRAIN_KISS"], MOVES["DRAIN_PUNCH"]  # Drain Kiss: special, contact
MOVE_DEX_ROWS = 5
# right presses (a page each), then down presses, from the first move to Drain Kiss
DRAIN_KISS_PAGE, DRAIN_KISS_ROW = divmod(DRAIN_KISS - 1, MOVE_DEX_ROWS)


def test_contact_icon_has_physical_colors(options_state):
    # Regression: a special contact move's contact icon took the special
    # category's colors (blue for Drain Kiss).
    with Game() as game:
        game.load_state(options_state)
        open_move_dex(game)
        for _ in range(DRAIN_KISS_PAGE):
            game.press("right", 2, 8)
        for _ in range(DRAIN_KISS_ROW):
            game.press("down", 2, 8)
        game.tick(30)
        for move in (DRAIN_KISS, DRAIN_PUNCH):
            assert game.move_index(game.read("wMenuSelection")[0]) == move
            attr = game.symbol("wAttrmap")[1] + CONTACT_ROW * SCREEN_WIDTH + CONTACT_COL
            pal = game.gb.memory[attr] & 7
            assert pal == 4
            pals = game.read("wBGPals1", 64)
            assert pals[pal * 8 + 2:pal * 8 + 6] == PHYSICAL_COLORS
            game.press("down", 2, 30)


def test_move_dex_preview_returns_to_list(options_state):
    with Game() as game:
        game.load_state(options_state)
        open_move_dex(game)
        game.hook("MoveDetailsMenu_Run.input_loop")
        game.hook("PlayMoveDexBattleAnim")
        game.press("a", 2, 0)  # view the first move
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.hits.discard("MoveDetailsMenu_Run.input_loop")
        game.until(lambda: "MoveDetailsMenu_Run.input_loop" in game.hits, limit=3000)
        game.press("b", 2, 120)
        assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_OPTION_SCR
