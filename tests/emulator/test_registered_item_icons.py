"""4-way Select wheel for registered items on the overworld, and the Pack's
SEL option that picks an item's direction on it."""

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


SLOT_SYMBOLS = ("wRegisteredItemSlot1", "wRegisteredItemSlot2",
                "wRegisteredItemSlot3", "wRegisteredItemSlot4")


def set_slots(game, slots):
    for symbol, item in zip(SLOT_SYMBOLS, slots):
        game.write(symbol, bytes([item]))


def read_slots(game):
    return [game.read(symbol)[0] for symbol in SLOT_SYMBOLS]


def setup_registered_items(game, items, slots=None):
    """Key items `items` in the bag, registered in `slots` (by direction:
    Up, Right, Down, Left), or in order from Up if not given."""
    game.write("wNumKeyItems", bytes([len([i for i in items if i])]))
    game.write("wKeyItems", bytes(i for i in items if i) + b"\xFF")
    set_slots(game, slots if slots is not None else (list(items) + [0, 0, 0, 0])[:4])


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
        game.sync_overworld_tilemap()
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
        game.sync_overworld_tilemap()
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


def test_wheel_slots_keep_their_direction(town_state):
    # Each slot is a fixed direction: an empty Up slot stays empty instead of
    # the Right item moving up into it.
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER], slots=[0, BICYCLE, 0, ITEMFINDER])

        open_select_wheel(game)
        assert read_slots(game) == [0, BICYCLE, 0, ITEMFINDER]
        for slot in (0, 2):
            ix, iy = SLOT_GEOMETRY[slot][:2]
            assert tilemap_box(game, ix, iy, 3, 3) == [[SELECT_WHEEL_BLANK_TILE] * 3 for _ in range(3)]
        for slot, item_id in ((1, BICYCLE), (3, ITEMFINDER)):
            ix, iy = SLOT_GEOMETRY[slot][:2]
            assert tilemap_box(game, ix, iy, 1, 1)[0][0] == SELECT_WHEEL_ICON_TILE + slot * 9
            assert bg_pal2_colors(game, 1 + slot) == expected_icon_colors(game, item_id)

        game.press("up", 2, 20)  # empty: the wheel stays open
        assert game.read("wPlayerState")[0] != PLAYER_BIKE
        game.press("right", 2, 60)
        assert game.read("wPlayerState")[0] == PLAYER_BIKE


def test_single_registered_item_off_the_up_slot_uses_directly(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE], slots=[0, 0, BICYCLE, 0])
        game.press("select", 2, 60)
        assert game.read("wPlayerState")[0] == PLAYER_BIKE


def test_validate_clears_missing_and_repeated_items_in_place(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER],
                               slots=[OLD_ROD, BICYCLE, ITEMFINDER, BICYCLE])
        out = game.call("ValidateRegisteredItems", reads=[("wStringBuffer2", 5)])
        assert not out["carry"]
        assert read_slots(game) == [0, BICYCLE, ITEMFINDER, 0]
        assert list(out["wStringBuffer2"]) == [2, 0, BICYCLE, ITEMFINDER, 0]

        set_slots(game, [OLD_ROD, 0, 0, 0])  # not in the bag
        out = game.call("ValidateRegisteredItems")
        assert out["carry"]
        assert read_slots(game) == [0, 0, 0, 0]


def assign(game, item, slot):
    out = game.call("AssignRegisteredItem", E=slot, writes={"wCurItem": bytes([item])},
                    reads=[("wCurItem", 1)])
    assert out["wCurItem"] == bytes([item])
    return out["carry"]


def test_assign_registered_item_rules(town_state):
    with Game() as game:
        game.load_state(town_state)
        setup_registered_items(game, [BICYCLE, ITEMFINDER, OLD_ROD], slots=[BICYCLE, 0, 0, 0])

        assert not assign(game, ITEMFINDER, 2)  # to an empty slot
        assert read_slots(game) == [BICYCLE, 0, ITEMFINDER, 0]
        assert not assign(game, ITEMFINDER, 0)  # onto another item: they swap
        assert read_slots(game) == [ITEMFINDER, 0, BICYCLE, 0]
        assert not assign(game, ITEMFINDER, 1)  # to an empty slot: it moves
        assert read_slots(game) == [0, ITEMFINDER, BICYCLE, 0]
        assert not assign(game, OLD_ROD, 2)  # a new item replaces the old one
        assert read_slots(game) == [0, ITEMFINDER, OLD_ROD, 0]
        assert assign(game, ITEMFINDER, 1)  # its own slot unregisters it
        assert read_slots(game) == [0, 0, OLD_ROD, 0]


# Pack SEL option: the direction wheel

KEY_ITEM_POCKET = 2
STARTMENUITEM_PACK = 2
TEXT_SEL = [0x92, 0x84, 0x8B]  # "SEL"
TEXT_WHICH = [0x96, 0xA7, 0xA8, 0xA2, 0xA7]  # "Which"
REGISTERED_ICON_TILE = 0x73  # arrows: Up, Right, Down, Left
UP_ARROW, RIGHT_ARROW, DOWN_ARROW, LEFT_ARROW = range(REGISTERED_ICON_TILE, REGISTERED_ICON_TILE + 4)
PACK_BG_TILE = 0x24
BLANK_TILE = 0x7F  # " "
PACK_ITEM_ICON_PAL = 7


def find_text(game, text):
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    for y in range(SCREEN_HEIGHT):
        row = list(tmap[y * SCREEN_WIDTH:(y + 1) * SCREEN_WIDTH])
        for x in range(SCREEN_WIDTH - len(text) + 1):
            if row[x:x + len(text)] == text:
                return x, y
    return None


def open_key_item_pocket(game, items, slots, cursor):
    from test_start_menu_daytime import move_to_entry
    setup_registered_items(game, items, slots)
    game.write("wLastPocket", bytes((KEY_ITEM_POCKET,)))
    game.write("wKeyItemsPocketCursor", b"\x00")
    game.write("wKeyItemsPocketScrollPosition", b"\x00")
    game.press("start", 2, 60)
    move_to_entry(game, STARTMENUITEM_PACK)
    game.press("a", 2, 150)
    assert game.read("wCurPocket")[0] == KEY_ITEM_POCKET
    for _ in range(cursor):
        game.press("down", 2, 10)


def open_register_wheel(game, item):
    game.press("a", 2, 30)  # the item's submenu
    assert game.read("wCurItem")[0] == item
    assert find_text(game, TEXT_SEL), "no SEL option"
    cursor = None
    for _ in range(6):
        cursor = find_text(game, [CHAR_RIGHT_ARROW] + TEXT_SEL)
        if cursor:
            break
        game.press("down", 2, 8)
    assert cursor, "cursor never reached SEL"
    game.hook("ChooseRegisteredItemSlot")
    game.press("a", 2, 30)
    assert "ChooseRegisteredItemSlot" in game.hits
    assert find_text(game, TEXT_WHICH) == (1, 16)


def list_arrows(game, rows):
    """The direction arrows (column 6) of the Pack's first `rows` list rows."""
    tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
    return [tmap[(2 + 2 * row) * SCREEN_WIDTH + 6] for row in range(rows)]


def close_registered_text(game):
    game.until(lambda: find_text(game, TEXT_WHICH) is None, limit=240)
    game.tick(30)
    game.press("a", 2, 30)  # the "registered" text


def test_pack_register_picks_direction_and_restores_pack(town_state):
    with Game() as game:
        game.load_state(town_state)
        # cursor on the Itemfinder (second row)
        open_key_item_pocket(game, [BICYCLE, ITEMFINDER, OLD_ROD], [BICYCLE, 0, 0, 0], 1)
        game.tick(10)
        pack_tilemap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        pack_pals = game.read("wBGPals1", 64)
        open_register_wheel(game, ITEMFINDER)

        # the registered Bicycle is Up and the other slots are empty, in the
        # same layout as on the overworld
        ix, iy = SLOT_GEOMETRY[0][:2]
        assert tilemap_box(game, ix, iy, 1, 1)[0][0] == SELECT_WHEEL_ICON_TILE
        assert bg_pal2_colors(game, 1) == expected_icon_colors(game, BICYCLE)
        for slot in (1, 2, 3):
            ix, iy, ax, ay, arrow_tile, arrow_attr = SLOT_GEOMETRY[slot]
            assert tilemap_box(game, ix, iy, 1, 1)[0][0] == SELECT_WHEEL_BLANK_TILE
            assert tilemap_box(game, ax, ay, 1, 1)[0][0] == arrow_tile
            assert attrmap_box(game, ax, ay, 1, 1)[0][0] == arrow_attr
        # the description box is cleared around the Down slot (cols 7-11)
        for y in (12, 13, 14):
            row = tilemap_box(game, 0, y, SCREEN_WIDTH, 1)[0]
            assert row[:5] == [PACK_BG_TILE] * 5
            assert row[5:7] + row[12:] == [BLANK_TILE] * 10

        game.press("left", 2, 60)
        assert read_slots(game) == [BICYCLE, 0, 0, ITEMFINDER]
        # regression: the layout reset the icon's palette until the text closed
        game.until(lambda: find_text(game, TEXT_WHICH) is None, limit=240)
        game.tick(30)
        assert bg_pal2_colors(game, PACK_ITEM_ICON_PAL) == expected_icon_colors(game, ITEMFINDER)
        # each registered item shows its direction, already with the text up
        assert list_arrows(game, 3) == [UP_ARROW, LEFT_ARROW, BLANK_TILE]
        close_registered_text(game)
        # the Pack is back in its colours
        assert game.read("wBGPals2", 56) == pack_pals[:56]
        tmap = game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)
        assert tmap[:SCREEN_WIDTH * 2] == pack_tilemap[:SCREEN_WIDTH * 2]
        assert list_arrows(game, 3) == [UP_ARROW, LEFT_ARROW, BLANK_TILE]


def test_pack_register_swaps_cancels_and_removes(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_key_item_pocket(game, [BICYCLE, ITEMFINDER], [BICYCLE, 0, ITEMFINDER, 0], 1)
        game.tick(10)
        assert list_arrows(game, 2) == [UP_ARROW, DOWN_ARROW]

        # the Itemfinder onto the Bicycle's Up slot: they swap
        open_register_wheel(game, ITEMFINDER)
        game.press("up", 2, 60)
        assert read_slots(game) == [ITEMFINDER, 0, BICYCLE, 0]
        assert list_arrows(game, 2) == [DOWN_ARROW, UP_ARROW]
        close_registered_text(game)

        # B leaves everything as it was
        open_register_wheel(game, ITEMFINDER)
        game.press("b", 2, 60)
        game.until(lambda: find_text(game, TEXT_WHICH) is None, limit=240)
        assert read_slots(game) == [ITEMFINDER, 0, BICYCLE, 0]
        game.tick(30)

        # its own direction unregisters it
        open_register_wheel(game, ITEMFINDER)
        game.press("up", 2, 60)
        assert read_slots(game) == [0, 0, BICYCLE, 0]
        assert list_arrows(game, 2) == [DOWN_ARROW, BLANK_TILE]
