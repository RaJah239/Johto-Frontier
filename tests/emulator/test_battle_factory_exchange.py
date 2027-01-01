"""Battle Factory exchange screen: your rentals beside the offers, swaps with A,
the two-swap limit, Select reordering, Start summaries and B's "Finished?"."""

import os
import re
from pathlib import Path

import pytest

from harness import Game
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
WIDTH = 20
SHOTS = os.environ.get("FACTORY_SHOTS")  # a folder for screenshots, when set


def _charmap():
    chars = {}
    for line in (ROOT / "constants/charmap.asm").read_text(encoding="utf-8").splitlines():
        m = re.match(r'\s*charmap "(.)",\s*\$([0-9a-fA-F]{2})', line)
        if m and int(m.group(2), 16) not in chars:
            chars[int(m.group(2), 16)] = m.group(1)
    return chars


CHARS = _charmap()


def _codes():
    codes = {}
    for line in (ROOT / "constants/charmap.asm").read_text(encoding="utf-8").splitlines():
        m = re.match(r'\s*charmap "([^"]+)",\s*\$([0-9a-fA-F]{2})', line)
        if m:
            codes.setdefault(m.group(1), int(m.group(2), 16))
    return codes


CODES = _codes()
# as RGBASM reads a string: the longest charmap entry first ("'s" is one character)
_TOKEN = re.compile("|".join(re.escape(k) for k in sorted(CODES, key=len, reverse=True)))


def tokens(text):
    """text split as RGBASM's charmap reads it; None for a part with no entry."""
    out, pos = [], 0
    while pos < len(text):
        m = _TOKEN.match(text, pos)
        if not m:
            return None
        out.append(m.group())
        pos = m.end()
    return out


def encode(text):
    """Character codes of text, as the assembler writes them: <...> names and
    entries such as "'s" are one character each."""
    return [CODES[t] for t in tokens(text)]


def rows(game):
    data = game.read_raw("wTilemap", WIDTH * 18)
    return ["".join(CHARS.get(t, "#") for t in data[y * WIDTH:(y + 1) * WIDTH]) for y in range(18)]


def put(game, name, data):
    bank, address = game.symbol(name)
    game.gb.memory[bank, address:address + len(data)] = list(data)


def get(game, name, length):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def shot(game, name):
    if SHOTS:
        game.screenshot(str(Path(SHOTS) / f"{name}.png"))


def queue_callasm(game, routine):
    """Run routine from a queued map script (it may call DelayFrame)."""
    bank, table = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, table:table + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)

    rbank, address = game.symbol(routine)
    script = bytes((opcode("callasm"), rbank)) + address.to_bytes(2, "little") + bytes((opcode("end"),))
    game.gb.memory[0, 0x104:0x104 + len(script)] = script
    game.write_raw("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


def species(game):
    return game.read_raw("wPartySpecies", 6), game.read_raw("wOTPartySpecies", 6)


def masks(game):
    return game.read_raw("wFactoryNewMask")[0], game.read_raw("wFactoryGaveMask")[0]


def cursor(game):
    return game.read_raw("wFactoryCursor")[0]


def tap(game, button, settle=6):
    game.press(button, 2, settle)


def move_to(game, slot):
    """Walk the cursor to a slot (0-5 yours, 6-11 offers)."""
    while cursor(game) // 6 != slot // 6:
        tap(game, "right" if slot >= 6 else "left")
    while cursor(game) != slot:
        tap(game, "down")


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        put(game, "sNrOfBeatenBattleTowerTrainers", b"\x00")
        game.hook("FactoryMenu_LoadScreen")
        game.hook("BattleFactory_SaveExchange")
        queue_callasm(game, "BattleFactory_Start")
        game.until(lambda: "FactoryMenu_LoadScreen" in game.hits, limit=3000)
        game.tick(60)
        yield game


@pytest.fixture
def menu(game):
    """The screen as it opened, with no exchanges."""
    state = getattr(menu, "state", None)
    if state is None:
        menu.state = state = game.save_state()
    game.load_state(state)
    return game


def _vwf():
    widths = [int(w) for w in re.findall(r"^\s*db (\d+) ;", (ROOT / "gfx/vwf.asm").read_text(encoding="utf-8"), re.M)]
    glyphs = (ROOT / "gfx/font/space.1bpp").read_bytes() + (ROOT / "gfx/font/vwf.1bpp").read_bytes()
    return widths, glyphs


VWF_WIDTHS, VWF_GLYPHS = _vwf()
NAME_TILES = 7
NAME_INDENT = 1  # FACTORY_NAME_INDENT


def render_vwf(codes, tiles=NAME_TILES, indent=NAME_INDENT):
    """PlaceNextVWFChar's 2bpp tiles for these character codes; returns the end x."""
    out = bytearray((tiles + 4) * 16)
    x = indent
    for code in codes:
        index = code - 0x7F if 0x7F <= code < 0x7F + len(VWF_WIDTHS) else 0xE8 - 0x7F  # "."
        for y, row in enumerate(VWF_GLYPHS[index * 8:index * 8 + 8]):
            pair = row << 8 >> (x & 7)
            for tile, byte in ((x >> 3, pair >> 8), ((x >> 3) + 1, pair & 0xFF)):
                out[tile * 16 + y * 2] |= byte
                out[tile * 16 + y * 2 + 1] |= byte
        x += VWF_WIDTHS[index]
    return bytes(out[:tiles * 16]), x


def nickname(game, slot):
    """Slot 0-5: your rental's name codes; 6-11: the offer's."""
    bank, base = game.symbol("wPartyMonNicknames" if slot < 6 else "wOTPartyMonNicknames")
    raw = bytes(game.gb.memory[bank, base + slot % 6 * 11:base + slot % 6 * 11 + 11])
    return raw.split(b"\x50")[0]


def check_names(game, slots=range(12)):
    tilemap = game.read_raw("wTilemap", WIDTH * 18)
    attrmap = game.read_raw("wAttrmap", WIDTH * 18)
    blocks = game.read_raw("wFactoryBlocks", 12)
    assert sorted(blocks) == list(range(12))
    for slot in slots:
        cell = (1 + 2 * (slot % 6)) * WIDTH + (13 if slot >= 6 else 3)
        first = blocks[slot] * NAME_TILES  # the block drawn for its Pokemon
        assert list(tilemap[cell:cell + NAME_TILES]) == list(range(first, first + NAME_TILES))
        assert set(attrmap[cell:cell + NAME_TILES]) == {0x08}  # VRAM bank 1, palette 0
        codes = nickname(game, slot)
        expected, width = render_vwf(codes)
        assert width <= NAME_TILES * 8, (slot, codes)  # the whole name fits its column
        vram = bytes(game.gb.memory[1, 0x9000 + first * 16:0x9000 + (first + NAME_TILES) * 16])
        assert vram == expected, (slot, codes)


START_TILE, START_TILES = 12 * NAME_TILES, 3  # FACTORY_START_*


TAG_TILE = START_TILE + START_TILES  # FACTORY_TAG_TILE
TAG_TILES = {"Out": TAG_TILE, "New": TAG_TILE + 3, "In": TAG_TILE + 6, "Gave": TAG_TILE + 8}
TAG_COLORS = {"Out": 2, "New": 2, "In": 1, "Gave": 1}  # the text palette's blue and red


def tag(game, slot):
    """The tag under a slot's name ("" if none), with its attributes checked."""
    cell = (2 + 2 * (slot % 6)) * WIDTH + (13 if slot >= 6 else 3)
    tiles = list(game.read_raw("wTilemap", WIDTH * 18)[cell:cell + NAME_TILES])
    attrs = list(game.read_raw("wAttrmap", WIDTH * 18)[cell:cell + NAME_TILES])
    for name, first in TAG_TILES.items():
        if tiles[0] == first:
            n = len(name)
            assert tiles == list(range(first, first + n)) + [CODES[" "]] * (NAME_TILES - n)
            assert attrs == [0x08 | 7] * n + [0] * (NAME_TILES - n)  # VRAM bank 1, PAL_BG_TEXT
            return name
    assert tiles == [CODES[" "]] * NAME_TILES and attrs == [0] * NAME_TILES
    return ""


def test_tags_are_blue_on_your_side_and_red_on_the_offers(menu):
    font = (ROOT / "gfx/font/font.1bpp").read_bytes()
    vram = bytes(menu.gb.memory[1, 0x9000 + TAG_TILE * 16:0x9000 + (TAG_TILE + 12) * 16])
    for name, first in TAG_TILES.items():
        for k, ch in enumerate(name):
            glyph = font[(CODES[ch] - 0x80) * 8:(CODES[ch] - 0x80) * 8 + 8]
            tile = vram[(first - TAG_TILE + k) * 16:(first - TAG_TILE + k + 1) * 16]
            low, high = tile[0::2], tile[1::2]
            if TAG_COLORS[name] == 1:
                assert low == glyph and not any(high), (name, ch)
            else:
                assert high == glyph and not any(low), (name, ch)
    # the text palette's color 1 is red and color 2 blue
    bank, address = menu.symbol("wBGPals2")
    pal = bytes(menu.gb.memory[bank, address + 7 * 8:address + 8 * 8])
    colors = [int.from_bytes(pal[2 * i:2 * i + 2], "little") for i in range(4)]
    rgb = [(c & 31, c >> 5 & 31, c >> 10 & 31) for c in colors]
    assert rgb[1][0] > rgb[1][2] and rgb[2][2] > rgb[2][0], rgb
    # all four tags, each on its side
    slot = 1
    move_to(menu, slot)
    offer = free_offer(menu, slot)
    tap(menu, "a")
    assert tag(menu, slot) == "Out"
    move_to(menu, slot)
    tap(menu, "a")  # unmark
    assert tag(menu, slot) == ""
    move_to(menu, 6 + offer)
    tap(menu, "a")
    assert tag(menu, 6 + offer) == "In"
    move_to(menu, slot)
    tap(menu, "a")
    assert tag(menu, slot) == "New" and tag(menu, 6 + offer) == "Gave"
    assert all(tag(menu, s) == "" for s in range(12) if s not in (slot, 6 + offer))
    shot(menu, "tags")


def hint_codes(game):
    return list(game.read_raw("wTilemap", WIDTH * 18)[16 * WIDTH + 1:16 * WIDTH + 19])


def hint_attrs(game):
    return list(game.read_raw("wAttrmap", WIDTH * 18)[16 * WIDTH + 1:16 * WIDTH + 19])


def hint_page(game):
    """0: "A:Swap  B:Exit"; 1: "<se><le><ct>:Order START:Info" (START in VRAM bank 1)."""
    blank = CODES[" "]
    main = encode("A:Swap  B:Exit")
    if hint_codes(game) == main + [blank] * (18 - len(main)):
        assert hint_attrs(game) == [0] * 18
        return 0
    head, tail = encode("<se><le><ct>:Order "), encode(":Info")
    start = list(range(START_TILE, START_TILE + START_TILES))
    assert hint_codes(game) == head + start + tail
    assert hint_attrs(game) == [0] * len(head) + [0x08] * START_TILES + [0] * len(tail)
    return 1


def test_hint_pages_say_select_and_start(menu):
    # the START button: black (color 3) or white only, in the font's SELECT
    # button's shape, with letters cut out of it
    vram = bytes(menu.gb.memory[1, 0x9000 + START_TILE * 16:0x9000 + (START_TILE + START_TILES) * 16])
    assert all(vram[k] == vram[k + 1] for k in range(0, len(vram), 2))
    start = [[vram[t * 16 + y * 2] >> (7 - b) & 1 for t in range(3) for b in range(8)] for y in range(8)]
    font = (ROOT / "gfx/font/font.1bpp").read_bytes()
    select = [[font[(code - 0x80) * 8 + y] >> (7 - b) & 1 for code in encode("<se><le><ct>") for b in range(8)]
              for y in range(8)]
    for y in (0, 6, 7):
        assert start[y] == select[y], y  # top and bottom edges
    for y in range(8):
        assert start[y][:2] == select[y][:2] and start[y][-2:] == select[y][-2:], y  # rounded ends
    assert sum(row.count(0) for row in start[1:6]) > 30  # the letters
    pages = set()
    for _ in range(300):  # the pages alternate every 128 frames
        menu.tick(4)
        pages.add(hint_page(menu))
    assert pages == {0, 1}
    menu.until(lambda: hint_page(menu) == 1, limit=300, step=4)
    shot(menu, "hint_start")
    # the other hints and the "Finished?" prompt leave no cell in VRAM bank 1
    tap(menu, "a")
    assert hint_attrs(menu) == [0] * 18 and rows(menu)[16][1:19].strip() == "Swap with?  B:Exit"
    move_to(menu, 6 + free_offer(menu, 0))  # an offer that can join (the draw varies with timing)
    tap(menu, "a")
    menu.until(lambda: hint_page(menu) == 1, limit=300, step=4)
    tap(menu, "b", 20)
    assert rows(menu)[15][1:10] == "Finished?"
    assert not any(a & 0x08 for a in hint_attrs(menu))  # the Yes/No box has its own palette
    tap(menu, "b", 20)


TYPE_ICON_TILE, ITEM_TILE, ITEM_TILES, ITEM_INDENT = 0x80, 0x88, 8, 4  # FACTORY_*


def _rom_label(game, name, length):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def info_row(game):
    cells = 15 * WIDTH + 1
    return (list(game.read_raw("wTilemap", WIDTH * 18)[cells:cells + 18]),
            list(game.read_raw("wAttrmap", WIDTH * 18)[cells:cells + 18]))


def bank1_tiles(game, first, count):
    address = (0x9000 if first < 0x80 else 0x8000) + first * 16
    return bytes(game.gb.memory[1, address:address + count * 16])


def check_info(game):
    """The cursor's types as icons in BG palette 0's colors 1 and 2, its held
    item's name after them (nothing if none), all shown on screen."""
    slot = cursor(game)
    t1, t2 = game.read_raw("wBaseType1")[0], game.read_raw("wBaseType2")[0]  # DrawInfo's
    assert game.read_raw("wCurSpecies")[0] == species(game)[slot // 6][slot % 6]
    tiles, attrs = info_row(game)
    n = 4 if t1 == t2 else 8
    # fixed cells; one type leaves the second icon blank
    assert tiles[:8] == list(range(TYPE_ICON_TILE, TYPE_ICON_TILE + 8)) and attrs[:8] == [0x08] * 8
    gfx = bank1_tiles(game, TYPE_ICON_TILE, 8)
    if n == 4:
        assert not any(gfx[64:])
    # each icon's graphics in one color only, as the move menu's icons
    for k in range(n // 4):
        icon = gfx[k * 64:(k + 1) * 64]
        low, high = icon[0::2], icon[1::2]
        assert any(low) != any(high) and (any(low) if k == 0 else any(high))
    # their colors, sent to the hardware palette with the tiles
    pal = bytes(game.gb.memory[game.symbol("wBGPals2")[0],
                               game.symbol("wBGPals2")[1]:game.symbol("wBGPals2")[1] + 8])
    indices = _rom_label(game, "MoveTypeIconIndices", 0x20)
    colors = _rom_label(game, "MoveTypeIconPals", 2 * 20)
    for k, t in enumerate((t1, t2)[:n // 4]):
        icon = indices[t] if t < len(indices) else 18
        assert pal[2 + 2 * k:4 + 2 * k] == colors[2 * icon:2 * icon + 2], (k, t)
    # the held item
    bank, base = game.symbol("wPartyMon1Item" if slot < 6 else "wOTPartyMon1Item")
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    item = game.gb.memory[bank, base + slot % 6 * stride]
    rest = tiles[8:16], attrs[8:16]
    if not item:
        assert rest == ([CODES[" "]] * 8, [0] * 8)
        return None
    block = game.read_raw("wFactoryBlocks", 12)[slot]
    first_item = ITEM_TILE + block * ITEM_TILES
    assert rest == (list(range(first_item, first_item + 8)), [0x08] * 8)
    return item


def test_info_box_shows_type_icons_and_held_item(menu):
    shot(menu, "info")
    held = [check_info(menu)]
    for slot in list(range(1, 6)) + list(range(6, 12)):
        move_to(menu, slot)
        held.append(check_info(menu))
    assert any(held), "no rental holds an item"
    # every item name drawn when the screen opened, in its block, in full
    names = (ROOT / "data/items/names.asm").read_text(encoding="utf-8")
    item_names = [n.rstrip("@") for n in re.findall(r'li\s+"([^"]*)"', names)]
    blocks = menu.read_raw("wFactoryBlocks", 12)
    for slot in range(12):
        bank, base = menu.symbol("wPartyMon1Item" if slot < 6 else "wOTPartyMon1Item")
        stride = menu.symbol("wPartyMon2")[1] - menu.symbol("wPartyMon1")[1]
        item = menu.gb.memory[bank, base + slot % 6 * stride]
        if item:
            codes = encode(item_names[item - 1])
            expected, width = render_vwf(codes, ITEM_TILES, ITEM_INDENT)
            assert width <= ITEM_TILES * 8 + 1
            assert bank1_tiles(menu, ITEM_TILE + blocks[slot] * ITEM_TILES, ITEM_TILES) == expected, slot


def test_encode_reads_the_charmap_as_the_assembler_does():
    """Regression: "King's Rock" was encoded with "'" and "s" apart, but the
    assembler writes "'s" as one character, drawn narrower."""
    assert encode("King's") == [CODES["K"], CODES["i"], CODES["n"], CODES["g"], CODES["'s"]]
    assert encode("'") == [CODES["'"]]
    assert encode("<se>") == [CODES["<se>"]]


def test_every_item_name_fits(menu):
    names = (ROOT / "data/items/names.asm").read_text(encoding="utf-8")
    widths = [render_vwf(encode(n.rstrip("@")), 12, ITEM_INDENT)[1]
              for n in re.findall(r'li\s+"([^"]*)"', names) if tokens(n.rstrip("@")) is not None]
    assert len(widths) > 200 and max(widths) <= ITEM_TILES * 8 + 1  # the last pixel is a gap


def hardware_type_colors(game):
    """BG palette 0's colors 1-2 in the hardware palette RAM."""
    saved = game.gb.memory[0xFF68]
    colors = []
    for index in range(2, 6):
        game.gb.memory[0xFF68] = index
        colors.append(game.gb.memory[0xFF69])
    game.gb.memory[0xFF68] = saved
    return bytes(colors)


DIVIDER_TILE = TAG_TILE + 12  # FACTORY_DIVIDER_TILE: plain, then with "▶"


def offer_column(game):
    """The offers' cursor column, rows 1-12: (tile, attr) each, as shown."""
    base = 0x9C00 if game.gb.memory[0xFF40] & 0x08 else 0x9800
    return [(game.gb.memory[0, base + 32 * y + 10], game.gb.memory[1, base + 32 * y + 10])
            for y in range(1, 13)]


def test_divider_runs_left_of_the_offers_cursor(menu):
    """A solid line from under the headers to above the box, the offers'
    cursor drawn with it one pixel right of the font's."""
    font = (ROOT / "gfx/font/font.1bpp").read_bytes()
    gfx = bank1_tiles(menu, DIVIDER_TILE, 2)
    assert gfx[:16] == b"\x80" * 16
    for tile, code in ((1, 0xED),):
        glyph = gfx[tile * 16:tile * 16 + 16]
        rows = [font[(code - 0x80) * 8 + r] >> 1 | 0x80 for r in range(8)]
        assert glyph == bytes(b for r in rows for b in (r, r)), code
    assert offer_column(menu) == [(DIVIDER_TILE, 0x08)] * 12  # cursor on your side
    move_to(menu, 8)
    menu.tick(4)
    column = offer_column(menu)
    assert column[4] == (DIVIDER_TILE + 1, 0x08)
    assert column[:4] + column[5:] == [(DIVIDER_TILE, 0x08)] * 11
    shot(menu, "divider")
    move_to(menu, 2)
    menu.tick(4)
    assert offer_column(menu) == [(DIVIDER_TILE, 0x08)] * 12  # the cursor left it whole


ICON_LOG = []


def watch_icons(game):
    """Log the scanline at which FactoryMenu_ShowTypeIcons starts sending the
    icons and the one at which it writes their colors."""
    if getattr(game, "watching_icons", False):
        return
    game.watching_icons = True
    for step in ("send", "write"):
        game.gb.hook_register(*game.symbol(f"FactoryMenu_ShowTypeIcons.{step}"),
                              lambda _, step=step: ICON_LOG.append((step, game.gb.memory[0xFF44])), None)


def test_cursor_moves_change_icons_and_colors_in_the_same_frame(menu):
    """Each move sends the new icons and their colors together, wholly before
    the beam reaches the info row or after it passes: no frame shows new icons
    in old colors."""
    watch_icons(menu)
    icon_row = 15 * 8
    bank, address = menu.symbol("wBGPals2")
    for slot in list(range(1, 6)) + list(range(6, 12)) + [0]:
        ICON_LOG.clear()
        move_to(menu, slot)
        menu.tick(8)
        steps = [step for step, _ in ICON_LOG]
        assert steps and steps == ["send", "write"] * (len(steps) // 2), (slot, ICON_LOG)
        for (_, send), (_, write) in zip(ICON_LOG[::2], ICON_LOG[1::2]):  # each move
            if send < icon_row:
                assert send <= write < icon_row, (slot, ICON_LOG)
            else:
                assert send >= icon_row + 8 and (write >= send or write < icon_row), (slot, ICON_LOG)
        # the hardware shows what was buffered
        assert hardware_type_colors(menu) == bytes(menu.gb.memory[bank, address + 2:address + 6])
        check_info(menu)


def test_cursor_move_reaches_the_info_row_within_three_frames(menu):
    watch_icons(menu)
    ICON_LOG.clear()
    menu.press("down", 1, 0)
    frames = 1
    while not any(step == "write" for step, _ in ICON_LOG) and frames < 10:
        menu.tick(1)
        frames += 1
    assert frames <= 3

def test_every_species_name_fits_its_column():
    text = (ROOT / "data/pokemon/names.asm").read_text(encoding="utf-8")
    names = [n.rstrip("@") for n in re.findall(r'(?:rawchar|li|db|dname)\s+"([^"]*)"', text)]
    assert len(names) > 250
    codes = {v: k for k, v in CHARS.items()}
    widest = max(render_vwf([codes[ch] for ch in name])[1] for name in names if name)
    assert widest <= NAME_TILES * 8


def free_offer(game, slot):
    """An offer slot whose species could join in place of your slot."""
    yours, offers = species(game)
    others = set(yours[:slot] + yours[slot + 1:])
    gave = masks(game)[1]
    return next(j for j in range(6) if offers[j] not in others and not gave >> j & 1)


def test_both_teams_on_one_screen(menu):
    shot(menu, "open")
    screen = rows(menu)
    assert screen[0].startswith(" Yours") and screen[0][11:18] == "Rentals"
    assert screen[1][0] == "▶"
    yours, offers = species(menu)
    assert len(set(yours)) == 6 and 0xFF not in offers
    # every whole name beside its mini, in the variable-width font
    check_names(menu)
    # the offers' minis are background tiles, each in its own palette
    tilemap = menu.read_raw("wTilemap", WIDTH * 18)
    attrmap = menu.read_raw("wAttrmap", WIDTH * 18)
    frame = menu.read_raw("wFactoryMiniFrame")[0]
    for slot in range(6):
        top = (1 + 2 * slot) * WIDTH + 11
        assert [tilemap[top], tilemap[top + 1], tilemap[top + 20], tilemap[top + 21]] == \
            [8 * slot + 4 * frame + k for k in range(4)]
        assert {attrmap[top], attrmap[top + 1], attrmap[top + 20], attrmap[top + 21]} == {slot + 1}
    assert any(menu.gb.memory[0, 0x9000:0x9000 + 6 * 64])  # the minis' tiles are loaded
    assert "Swaps:2" in screen[14]
    assert hint_page(menu) in (0, 1)


def test_swap_is_immediate(menu):
    slot = 2
    move_to(menu, slot)
    offer = free_offer(menu, slot)
    yours, offers = species(menu)
    tap(menu, "a")
    assert menu.read_raw("wFactoryPending")[0] == slot
    assert cursor(menu) == 6 + slot  # crossed to the offers
    assert tag(menu, slot) == "Out"
    move_to(menu, 6 + offer)
    menu.press("a", 2, 0)
    menu.tick(3)  # the data, tilemap and minis all change within a few frames
    new_yours, new_offers = species(menu)
    assert new_yours[slot] == offers[offer] and new_offers[offer] == yours[slot]
    assert masks(menu) == (1 << slot, 1 << offer)
    screen = rows(menu)
    assert tag(menu, slot) == "New"
    assert tag(menu, 6 + offer) == "Gave"
    assert "Swaps:1" in screen[14]
    check_names(menu, (slot, 6 + offer))  # both names followed their Pokemon
    shot(menu, "swapped")
    # the mini and its colors followed the incoming Pokemon
    assert menu.read_raw("wCurIcon")[0] == new_yours[slot]


def frames_until_on_screen(game, x, y, char, limit=10):
    """Frames until tile (x, y) of the shown BG map holds char."""
    return frames_until_tile(game, x, y, next(k for k, v in CHARS.items() if v == char), limit)


def frames_until_tile(game, x, y, tile, limit=10):
    for frame in range(limit):
        base = 0x9C00 if game.gb.memory[0xFF40] & 0x08 else 0x9800
        scx, scy = game.gb.memory[0xFF43], game.gb.memory[0xFF42]
        address = base + ((y + scy // 8) % 32) * 32 + (x + scx // 8) % 32
        if game.gb.memory[0, address] == tile:
            return frame
        game.tick(1)
    return limit


def shown_map(game, x, y, width=1):
    base = 0x9C00 if game.gb.memory[0xFF40] & 0x08 else 0x9800
    return list(game.gb.memory[0, base + y * 32 + x:base + y * 32 + x + width])


def test_offers_minis_animate_like_your_sprites(menu):
    # both frames of each offer are loaded, and differ
    vram = menu.gb.memory[0, 0x9000:0x9000 + 6 * 128]
    assert any(vram[k * 128:k * 128 + 64] != vram[k * 128 + 64:k * 128 + 128] for k in range(6))
    seen = set()
    for _ in range(40):
        rows_ = [tuple(shown_map(menu, 11, 1 + r, 2)) for r in range(12)]
        frame = rows_[0][0] >> 2 & 1
        # every offer shows the same frame, its own tiles, in tilemap and VRAM alike
        expected = [tuple(8 * (r // 2) + 4 * frame + 2 * (r % 2) + k for k in range(2)) for r in range(12)]
        if rows_ == expected:
            seen.add(frame)
        menu.tick(1)
    assert seen == {0, 1}
    tilemap = menu.read_raw("wTilemap", WIDTH * 18)
    frame = menu.read_raw("wFactoryMiniFrame")[0]
    assert tilemap[WIDTH + 11] == 4 * frame  # the buffer follows, for later whole-map copies
    # animating never moves the cursor or the input timing
    assert frames_until_on_screen(menu, 0, 1, "▶") == 0


def sprite_frame(game):
    """The frame your first rental's sprite shows: its top-left tile is 0 or 4."""
    oam = game.gb.memory[0xFE00:0xFEA0]
    tiles = [oam[k + 2] for k in range(0, 160, 4) if oam[k] == 24 and oam[k + 1] == 16]
    assert tiles, "first rental's sprite not found"
    return tiles[0] >> 2 & 1


SYNC_LOG = []


def watch_offer_frames(game):
    """Log each FactoryMenu_AnimateOffers call: the frame the hardware OAM shows
    as it starts (the main loop runs it after VBlank's OAM DMA), the scanline
    whose H-Blank each offer row is written in, and the offers' frame in the BG
    map once done."""
    if getattr(game, "watching_offers", False):
        return
    game.watching_offers = True

    def entry(_):
        if SYNC_LOG:
            SYNC_LOG[-1]["bg"] = shown_map(game, 11, 1)[0] >> 2 & 1
        SYNC_LOG.append({"oam": sprite_frame(game), "rows": []})

    def row(_):
        if SYNC_LOG:
            SYNC_LOG[-1]["rows"].append(game.gb.memory[0xFF44])

    game.gb.hook_register(*game.symbol("FactoryMenu_AnimateOffers"), entry, None)
    game.gb.hook_register(*game.symbol("FactoryMenu_AnimateOffers.write"), row, None)


def check_drawn_frames(game, frames):
    """Over these frames, each drawn frame shows the offers in the sprites'
    frame: every flip writes each offer row before the screen draws it."""
    SYNC_LOG.clear()
    game.tick(frames)
    calls = SYNC_LOG[:-1]  # the last call has not been followed yet
    assert len(calls) >= frames - 2
    for call in calls:
        assert call["oam"] == call["bg"], calls
        # tile row i + 1 starts at line 8 * (i + 1): written in an H-Blank before it
        assert len(call["rows"]) in (0, 12), calls
        for i, line in enumerate(call["rows"]):
            assert line >= 144 or line < 8 * (i + 1), calls
    return calls


def test_both_sides_change_frames_together(menu):
    watch_offer_frames(menu)
    calls = check_drawn_frames(menu, 48)
    assert {c["oam"] for c in calls} == {0, 1} and any(c["rows"] for c in calls)
    # still together after a swap (its sound keeps VBlank busy, so the main loop
    # starts at line 0) and after the summary rebuilt the screen
    offer = free_offer(menu, 0)
    swap(menu, 0, offer)
    assert any(c["rows"] for c in check_drawn_frames(menu, 24))
    tap(menu, "start", 60)
    menu.until(lambda: rows(menu)[0].startswith(" Yours"), limit=600, button="b", step=30)
    menu.tick(10)
    assert any(c["rows"] for c in check_drawn_frames(menu, 24))


def test_input_reaches_the_screen_within_a_few_frames(menu):
    menu.press("down", 1, 0)
    assert frames_until_on_screen(menu, 0, 3, "▶") <= 3
    offer = free_offer(menu, 1)
    tap(menu, "a")
    move_to(menu, 6 + offer)
    menu.press("a", 1, 0)
    assert frames_until_tile(menu, 3, 4, TAG_TILES["New"]) <= 3  # "New" under the incoming mon


def swap(game, slot, offer):
    move_to(game, slot)
    tap(game, "a")
    move_to(game, 6 + offer)
    tap(game, "a")


def test_third_offer_is_refused_but_a_swap_back_is_not(menu):
    yours, offers = species(menu)
    picks = []
    for slot in (0, 1):
        offer = free_offer(menu, slot)
        swap(menu, slot, offer)
        picks.append(offer)
    assert bin(masks(menu)[0]).count("1") == 2
    before = species(menu)
    slot = 3
    offer = next(j for j in range(6) if j not in picks)
    swap(menu, slot, offer)
    assert species(menu) == before
    assert rows(menu)[16][1:19].strip() == "No swaps left!"
    assert "Swaps:0" in rows(menu)[14]
    # your rental back for the offer that replaced it: a swap returns
    tap(menu, "a")  # unmark the refused offer
    swap(menu, 0, picks[0])
    assert species(menu)[0][0] == yours[0]
    assert "Swaps:1" in rows(menu)[14]


def test_species_already_on_team_is_refused(menu):
    yours, offers = species(menu)
    # make offer 0 the same species as your rental 1, then offer it for rental 0
    put_offers = bytearray(offers)
    put_offers[0] = yours[1]
    menu.write_raw("wOTPartySpecies", bytes(put_offers))
    swap(menu, 0, 0)
    assert species(menu)[0] == yours
    assert masks(menu) == (0, 0)
    assert rows(menu)[16][1:19].strip() == "Already on team!"
    menu.write_raw("wOTPartySpecies", offers)


def test_select_reorders_your_side_with_its_marks(menu):
    offer = free_offer(menu, 0)
    swap(menu, 0, offer)
    yours = species(menu)[0]
    move_to(menu, 0)
    tap(menu, "select")
    assert menu.read_raw("wFactoryMoveSlot")[0] == 0
    assert rows(menu)[1][0] == "▶" and hint_codes(menu)[:16] == encode("<se><le><ct>:Drop  B:Exit")
    tap(menu, "right")  # a lifted rental stays on your side
    assert cursor(menu) == 0
    tap(menu, "down")
    tap(menu, "down")
    assert rows(menu)[1][0] == "▷"
    tap(menu, "select")
    after = species(menu)[0]
    assert after[0] == yours[2] and after[2] == yours[0]
    assert masks(menu)[0] == 1 << 2  # "New" moved with it
    assert tag(menu, 2) == "New"
    check_names(menu, (0, 2))
    # Select on the offers does nothing
    tap(menu, "right")
    tap(menu, "select")
    assert menu.read_raw("wFactoryMoveSlot")[0] == 0xFF and species(menu)[0] == after


def test_b_asks_finished_and_no_stays(menu):
    tap(menu, "b", 20)
    screen = rows(menu)
    assert screen[15][1:10] == "Finished?"
    assert "YES" in screen[14].upper() or "Yes" in "".join(screen[13:18])
    shot(menu, "finished")
    tap(menu, "b", 20)  # B answers No
    assert "BattleFactory_SaveExchange" not in menu.hits
    assert "Swaps:2" in rows(menu)[14]
    tap(menu, "down")
    assert cursor(menu) == 1  # still on the screen


def test_yes_saves_both_teams_and_the_round_budget(menu):
    offer = free_offer(menu, 4)
    swap(menu, 4, offer)
    expected = species(menu), masks(menu)
    tap(menu, "b", 20)
    tap(menu, "a", 20)  # Yes
    menu.until(lambda: "BattleFactory_SaveExchange" in menu.hits, limit=200)
    menu.tick(120)
    assert get(menu, "sFactoryNewMask", 2) == bytes(expected[1])
    # reopening the exchange restores both teams and keeps the swap spent
    menu.call("BattleFactory_LoadExchange", limit=600)
    assert species(menu) == expected[0]
    assert masks(menu) == expected[1]
    menu.hits.discard("BattleFactory_SaveExchange")


def test_summary_of_an_offer_returns_to_the_screen(menu):
    offer = free_offer(menu, 1)
    swap(menu, 1, offer)
    state = masks(menu)
    move_to(menu, 6 + 3)
    menu.hits.discard("FactoryMenu_LoadScreen")
    tap(menu, "start", 90)
    assert menu.read_raw("wMonType")[0] == 1  # OTPARTYMON
    shot(menu, "summary")
    menu.until(lambda: "FactoryMenu_LoadScreen" in menu.hits, limit=600, button="b", step=30)
    menu.tick(60)
    assert masks(menu) == state
    assert cursor(menu) // 6 == 1
    assert rows(menu)[0].startswith(" Yours")
    check_names(menu)  # the summary's graphics in VRAM bank 1 are gone again


@pytest.mark.parametrize("slot", (0, 6 + 2), ids=("rental", "offer"))
def test_summary_animates_and_cries(menu, slot):
    for name in ("PokeAnim_Cry", "PokeAnim_CryNoWait", "PokeAnim_StereoCry", "PlayMonCry2",
                 "SummaryScreen_PlaceFrontpic.Animate"):
        menu.hook(name)
        menu.hits.discard(name)
    move_to(menu, slot)
    tap(menu, "start", 120)
    assert "SummaryScreen_PlaceFrontpic.Animate" in menu.hits  # the animated frontpic
    assert menu.hits & {"PokeAnim_Cry", "PokeAnim_CryNoWait", "PokeAnim_StereoCry", "PlayMonCry2"}
    menu.until(lambda: rows(menu)[0].startswith(" Yours"), limit=600, button="b", step=30)


def test_new_offers_reset_the_round_budget(game):
    put(game, "sFactoryNewMask", b"\x03")
    put(game, "sFactoryGaveMask", b"\x05")
    game.write("wBattleFactoryMode", b"\x01")
    game.call("BattleFactory_SaveDefeatedOffers", limit=2000)
    assert get(game, "sFactoryNewMask", 2) == b"\x00\x00"
    game.write("wBattleFactoryMode", b"\x00")


def test_masks_from_another_layout_lend_no_swaps(game):
    for new, gave in ((0x07, 0x07), (0x41, 0x01), (0x01, 0x03)):
        put(game, "sFactoryNewMask", bytes((new, gave)))
        game.call("BattleFactory_LoadExchange", limit=600)
        assert masks(game) == (0, 0)
    put(game, "sFactoryNewMask", b"\x0a\x30")
    game.call("BattleFactory_LoadExchange", limit=600)
    assert masks(game) == (0x0A, 0x30)
