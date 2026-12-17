"""Registered Key Items Select menu shows the highlighted item's icon on the left."""

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18

BICYCLE = 0x07
ITEMFINDER = 0x37
OLD_ROD = 0x3A

TEXTBOX_ICON_TILE = 0xC0
ICON_TILES = 9
ICON_VRAM = 0x8800 + (TEXTBOX_ICON_TILE - 0x80) * 16
PAL_BG_TEXT = 7
PAL_TEXT_OFFSET = PAL_BG_TEXT * 8


def setup_registered_items(game, items):
    game.write("wKeyItems", bytes(items) + b"\xFF")
    slots = (list(items) + [0, 0, 0, 0])[:4]
    game.write("wRegisteredItemSlot1", bytes([slots[0]]))
    game.write("wRegisteredItemSlot2", bytes([slots[1]]))
    game.write("wRegisteredItemSlot3", bytes([slots[2]]))
    game.write("wRegisteredItemSlot4", bytes([slots[3]]))


def open_select_menu(game):
    game.press("select", 2, 40)


def expected_icon_colors(game, item_id):
    bank, addr = game.symbol("ItemIconPalettes")
    offset = item_id * 4
    return bytes(game.gb.memory[bank, addr + offset:addr + offset + 4])


def current_text_pal_colors(game):
    pals = game.read("wBGPals2", 64)
    return pals[PAL_TEXT_OFFSET + 2:PAL_TEXT_OFFSET + 6]


def current_icon_vram(game):
    return bytes(game.gb.memory[ICON_VRAM:ICON_VRAM + ICON_TILES * 16])


def tilemap_box(game, x, y, w, h):
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return [list(tmap[(y + row) * SCREEN_WIDTH + x:(y + row) * SCREEN_WIDTH + x + w])
            for row in range(h)]


def attrmap_box(game, x, y, w, h):
    amap = game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return [list(amap[(y + row) * SCREEN_WIDTH + x:(y + row) * SCREEN_WIDTH + x + w])
            for row in range(h)]


def test_registered_menu_shows_icon_box_on_left(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD])
        open_select_menu(game)

        # Menu sits at cols 5..19 to the right of the 5x5 icon box (cols 0..4).
        assert game.read("wMenuBorderLeftCoord")[0] == 5
        assert game.read("wMenuBorderRightCoord")[0] == SCREEN_WIDTH - 1

        # 3x3 icon tiles $c0..$c8 sit at (1, 1)..(3, 3) inside the 5x5 box.
        assert tilemap_box(game, 1, 1, 3, 3) == [
            [0xC0, 0xC1, 0xC2],
            [0xC3, 0xC4, 0xC5],
            [0xC6, 0xC7, 0xC8],
        ]
        assert attrmap_box(game, 0, 0, 5, 5) == [[PAL_BG_TEXT] * 5 for _ in range(5)]

        # Palette and VRAM match the first highlighted item (Bicycle).
        assert current_text_pal_colors(game) == expected_icon_colors(game, BICYCLE)
        bike_vram = current_icon_vram(game)
        assert any(bike_vram)


def test_registered_menu_updates_icon_on_cursor_move_and_reorder(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD])
        open_select_menu(game)

        bike_vram = current_icon_vram(game)
        assert current_text_pal_colors(game) == expected_icon_colors(game, BICYCLE)

        # Move down to Itemfinder.
        game.press("down", 2, 20)
        finder_vram = current_icon_vram(game)
        assert finder_vram != bike_vram
        assert current_text_pal_colors(game) == expected_icon_colors(game, ITEMFINDER)

        # Move down to Old Rod.
        game.press("down", 2, 20)
        rod_vram = current_icon_vram(game)
        assert rod_vram != finder_vram
        assert current_text_pal_colors(game) == expected_icon_colors(game, OLD_ROD)

        # Reorder: pick up Old Rod (slot 3), move up to slot 2, place it there.
        game.press("select", 2, 20)
        game.press("up", 2, 20)
        assert current_icon_vram(game) == finder_vram
        game.press("select", 2, 30)
        assert current_icon_vram(game) == rod_vram
        assert current_text_pal_colors(game) == expected_icon_colors(game, OLD_ROD)


def test_registered_menu_restores_palette_and_tiles_on_close(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER])
        open_select_menu(game)

        assert game.read("wTextboxIconPalsSaved")[0] == 1
        saved_pal = game.read("wTextboxIconSavedPals", 8)[4:8]
        assert current_text_pal_colors(game) == expected_icon_colors(game, BICYCLE)

        game.press("b", 2, 40)
        assert game.read("wTextboxIconPalsSaved")[0] == 0
        assert current_text_pal_colors(game) == saved_pal
        box_tiles = [t for row in tilemap_box(game, 1, 1, 3, 3) for t in row]
        assert not any(TEXTBOX_ICON_TILE <= t < TEXTBOX_ICON_TILE + ICON_TILES for t in box_tiles)
