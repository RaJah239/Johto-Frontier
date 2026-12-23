"""4-way Select wheel for registered items on the overworld."""

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18

BICYCLE = 0x07
ITEMFINDER = 0x37
OLD_ROD = 0x3A
GOOD_ROD = 0x3B
PLAYER_BIKE = 1

SELECT_WHEEL_ICON_TILE = 0x80
SELECT_WHEEL_GFX_TILE = 0xA4
SELECT_WHEEL_BORDER_TL = 0xA4
SELECT_WHEEL_BORDER_T = 0xA5
SELECT_WHEEL_BORDER_L = 0xA6
SELECT_WHEEL_BORDER_T_ARROW = 0xA7
SELECT_WHEEL_BORDER_L_ARROW = 0xA8
SELECT_WHEEL_BLANK_TILE = 0xA9
SELECT_WHEEL_SELECT_1 = 0xAA
SELECT_WHEEL_SELECT_2 = 0xAB
SELECT_WHEEL_SELECT_3 = 0xAC
CHAR_RIGHT_ARROW = 0xED  # "▶"
POKEGEAR_OBTAINED = 0x80

VRAM_BANK_1 = 0x08
X_FLIP = 0x20
Y_FLIP = 0x40
PAL_BG_TEXT = 7
BOX_ATTR = VRAM_BANK_1 | PAL_BG_TEXT

# (interior_x, interior_y, arrow_x, arrow_y, arrow_tile, arrow_attr)
SLOT_GEOMETRY = [
    (8, 4, 9, 3, SELECT_WHEEL_BORDER_T_ARROW, BOX_ATTR),                 # 0: Top
    (13, 7, 16, 8, SELECT_WHEEL_BORDER_L_ARROW, BOX_ATTR | X_FLIP),      # 1: Right
    (8, 11, 9, 14, SELECT_WHEEL_BORDER_T_ARROW, BOX_ATTR | Y_FLIP),      # 2: Down
    (3, 7, 2, 8, SELECT_WHEEL_BORDER_L_ARROW, BOX_ATTR),                 # 3: Left
]


def setup_registered_items(game, items):
    game.write("wKeyItems", bytes(items) + b"\xFF")
    slots = (list(items) + [0, 0, 0, 0])[:4]
    game.write("wRegisteredItemSlot1", bytes([slots[0]]))
    game.write("wRegisteredItemSlot2", bytes([slots[1]]))
    game.write("wRegisteredItemSlot3", bytes([slots[2]]))
    game.write("wRegisteredItemSlot4", bytes([slots[3]]))


def set_pokegear(game, obtained):
    flags = game.read("wPokegearFlags")[0] & ~POKEGEAR_OBTAINED
    game.write("wPokegearFlags", bytes([flags | (POKEGEAR_OBTAINED if obtained else 0)]))


def open_select_wheel(game):
    game.press("select", 2, 30)


def expected_icon_colors(game, item_id):
    bank, addr = game.symbol("ItemIconPalettes")
    offset = item_id * 4
    return bytes(game.gb.memory[bank, addr + offset:addr + offset + 4])


def bg_pal2_colors(game, pal_index):
    pals = game.read("wBGPals2", 64)
    offset = pal_index * 8
    return pals[offset + 2:offset + 6]


def tilemap_box(game, x, y, w, h):
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return [list(tmap[(y + row) * SCREEN_WIDTH + x:(y + row) * SCREEN_WIDTH + x + w])
            for row in range(h)]


def attrmap_box(game, x, y, w, h):
    amap = game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return [list(amap[(y + row) * SCREEN_WIDTH + x:(y + row) * SCREEN_WIDTH + x + w])
            for row in range(h)]


def test_single_registered_item_uses_directly(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE])
        assert game.read("wPlayerState")[0] != PLAYER_BIKE

        game.press("select", 2, 60)
        assert game.read("wPlayerState")[0] == PLAYER_BIKE


def test_select_wheel_layout_palettes_and_blank_slot(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD])
        orig_pals1 = game.read("wBGPals1", 64)

        open_select_wheel(game)

        # Map palettes 0..6 in wBGPals1 stay untouched; overworld tile (0, 0) is dimmed to BG pal 0.
        assert game.read("wBGPals1", 56) == orig_pals1[:56]
        assert (attrmap_box(game, 0, 0, 1, 1)[0][0] & 0x07) == 0

        # Slots 0..2 (Top=Bicycle, Right=Itemfinder, Down=Old Rod) show 3x3 icons
        # in VRAM bank 1 with BG palettes 1..3 and directional arrows.
        for slot, item_id in enumerate([BICYCLE, ITEMFINDER, OLD_ROD]):
            ix, iy, ax, ay, arrow_tile, arrow_attr = SLOT_GEOMETRY[slot]
            base = SELECT_WHEEL_ICON_TILE + slot * 9
            assert tilemap_box(game, ix, iy, 3, 3) == [
                [base + 0, base + 1, base + 2],
                [base + 3, base + 4, base + 5],
                [base + 6, base + 7, base + 8],
            ]
            expected_attr = VRAM_BANK_1 | (1 + slot)
            assert attrmap_box(game, ix, iy, 3, 3) == [[expected_attr] * 3 for _ in range(3)]
            assert bg_pal2_colors(game, 1 + slot) == expected_icon_colors(game, item_id)
            assert tilemap_box(game, ax, ay, 1, 1)[0][0] == arrow_tile
            assert attrmap_box(game, ax, ay, 1, 1)[0][0] == arrow_attr

        # Slot 3 (Left) is unregistered: blank white 3x3 interior + left arrow.
        ix, iy, ax, ay, arrow_tile, arrow_attr = SLOT_GEOMETRY[3]
        assert tilemap_box(game, ix, iy, 3, 3) == [[SELECT_WHEEL_BLANK_TILE] * 3 for _ in range(3)]
        assert attrmap_box(game, ix, iy, 3, 3) == [[BOX_ATTR] * 3 for _ in range(3)]
        assert tilemap_box(game, ax, ay, 1, 1)[0][0] == arrow_tile
        assert attrmap_box(game, ax, ay, 1, 1)[0][0] == arrow_attr


def test_select_wheel_instant_tap_and_blank_slot_ignored(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD])
        orig_pals1 = game.read("wBGPals1", 64)

        open_select_wheel(game)

        # Pressing Left (blank slot 3) keeps the wheel open.
        game.press("left", 2, 20)
        assert tilemap_box(game, 3, 7, 1, 1)[0][0] == SELECT_WHEEL_BLANK_TILE
        assert game.read("wPlayerState")[0] != PLAYER_BIKE

        # Pressing Up (slot 0 = Bicycle) closes the wheel, restores palettes, and mounts bike.
        game.press("up", 2, 60)
        assert game.read("wPlayerState")[0] == PLAYER_BIKE
        assert bg_pal2_colors(game, 1) != expected_icon_colors(game, BICYCLE)
        assert tilemap_box(game, 8, 4, 1, 1)[0][0] != SELECT_WHEEL_ICON_TILE


def test_select_wheel_cancel_restores_overworld(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER])
        orig_tilemap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        orig_attrmap = game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)

        # Cancel with B.
        open_select_wheel(game)
        assert bg_pal2_colors(game, 1) == expected_icon_colors(game, BICYCLE)
        game.press("b", 2, 30)
        assert bg_pal2_colors(game, 1) != expected_icon_colors(game, BICYCLE)
        assert game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT) == orig_tilemap
        assert game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT) == orig_attrmap

        # Without the Pokégear, Select also cancels and no hint box is drawn.
        set_pokegear(game, False)
        open_select_wheel(game)
        assert bg_pal2_colors(game, 1) == expected_icon_colors(game, BICYCLE)
        assert tilemap_box(game, 1, 16, 3, 1)[0] != [
            SELECT_WHEEL_SELECT_1, SELECT_WHEEL_SELECT_2, SELECT_WHEEL_SELECT_3]
        game.hook("PokeGear")
        game.press("select", 2, 30)
        assert "PokeGear" not in game.hits
        assert bg_pal2_colors(game, 1) != expected_icon_colors(game, BICYCLE)
        assert game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT) == orig_tilemap
        assert game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT) == orig_attrmap


def test_select_wheel_pokegear_hint_and_select_opens_pokegear(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER])
        set_pokegear(game, True)
        orig_tilemap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        game.gb.tick(1, True)
        ow_corner = game.gb.screen.image.getpixel((0, 0))[:3]
        assert max(ow_corner) - min(ow_corner) >= 24  # coloured, unlike the dimmed wheel

        open_select_wheel(game)

        # Textbox on rows 15-17 with "[SELECT]▶#Gear" on row 16.
        box = tilemap_box(game, 0, 15, SCREEN_WIDTH, 3)
        attrs = attrmap_box(game, 0, 15, SCREEN_WIDTH, 3)
        assert box[1][1:5] == [SELECT_WHEEL_SELECT_1, SELECT_WHEEL_SELECT_2,
                               SELECT_WHEEL_SELECT_3, CHAR_RIGHT_ARROW]
        assert attrs[1][1:4] == [BOX_ATTR] * 3
        assert attrs[1][4] == PAL_BG_TEXT
        assert all(a == PAL_BG_TEXT for a in attrs[0] + attrs[2])
        # The wheel's Down box still ends on row 14, above the hint box.
        assert tilemap_box(game, 9, 14, 1, 1)[0][0] == SELECT_WHEEL_BORDER_T_ARROW

        # The wheel loaded the standard textbox frame; the Pokégear must get it too.
        frame_tl = 0x8000 + 0xBA * 16  # "┌"
        frame_gfx = bytes(game.gb.memory[0, frame_tl:frame_tl + 6 * 16])
        game.gb.tick(1, True)
        dimmed_corner = game.gb.screen.image.getpixel((0, 0))[:3]
        assert dimmed_corner != ow_corner

        # Select fades the wheel out: the full-colour overworld never shows.
        game.hook("PokeGear")
        game.press("select", 2, 0)
        for _ in range(40):
            game.gb.tick(1, True)
            corner = game.gb.screen.image.getpixel((0, 0))[:3]
            assert corner in (dimmed_corner, (248, 248, 248)) or "PokeGear" in game.hits \
                or max(corner) - min(corner) < 24, corner
        game.tick(30)
        assert "PokeGear" in game.hits
        assert bytes(game.gb.memory[0, frame_tl:frame_tl + 6 * 16]) == frame_gfx

        # B leaves the Pokégear straight back to the overworld.
        game.until(lambda: game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT) == orig_tilemap,
                   limit=600, button="b")
        assert game.read("wPlayerState")[0] != PLAYER_BIKE


def test_select_wheel_pauses_map_anims_so_down_slot_does_not_blink(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD, GOOD_ROD])
        _, map_anims_addr = game.symbol("hMapAnims")
        orig_map_anims = game.gb.memory[map_anims_addr]

        open_select_wheel(game)
        assert game.gb.memory[map_anims_addr] == 0

        # Sample the top-left corner pixel of the Down slot's 3x3 icon area (8, 11)
        # across 60 frames to ensure AnimateWaterPalette never overwrites PAL_BG_WATER.
        game.gb.tick(1, True)
        first_pixel = game.gb.screen.image.getpixel((8 * 8, 11 * 8))
        assert first_pixel[:3] == (248, 248, 248)
        for _ in range(15):
            game.gb.tick(4, False)
            game.gb.tick(1, True)
            assert game.gb.screen.image.getpixel((8 * 8, 11 * 8)) == first_pixel

        game.press("b", 2, 30)
        assert game.gb.memory[map_anims_addr] == orig_map_anims
