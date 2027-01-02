"""The summary screen (engine/pokemon/summary_screen.asm): its frame, page
switching, window slide and pages, and its callers."""

from pathlib import Path

import pytest

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import MOVES, SPECIES, Game
from test_battle import call_rom_routine
from opening import reach_town
from pc_setup import fill_pc, open_bills_pc

NUM_PAGES = 4
PINK, BLUE, GREEN, PURPLE = 0, 1, 2, 3
LEFT_ARROW_COL = 19 - NUM_PAGES * 2
PAGE_MASK = 0b111
OAM_PAGE, OAM_SELECTED_PAGE = 0x3C, 0x3D
TYPE_START = 0x04
VRAM_BANK_1 = 0x08
JP_INSTRUCTION = 0xC3
WINDOW_X, WINDOW_Y = 7 + 64, 16
TERMINATOR, SLASH = 0x50, 0xF3
PINK_INTERRUPTS = bytes((22, 1, 23, 0, 31, 1, 39, 0, 43, 1, 51, 0, 59, 1, 67, 0,
                         71, 1, 79, 0, 83, 1, 91, 0, 127, 2, 0xFF))
PURPLE_INTERRUPTS = bytes((22, 1, 23, 0, 26, 1, 34, 0, 39, 1, 47, 0, 54, 1, 62, 0,
                           63, 2, 66, 1, 74, 0, 79, 2, 0xFF))
CAUGHT_LOCATION_MASK, CAUGHT_EGG_LEVEL, BSP = 0x7F, 1, 0x1F
STAT_INT, WINDOW_ON = 1 << 1, 1 << 5
SPACE, BOTTOM_WINDOW_T = 0x7F, 0x38
TAB_TITLE_Y, PURPLE_SCROLL = 108, 8
BG_ROW_18 = 0x9800 + 18 * 32
BLUE_INTERRUPTS = bytes((22, 1, 31, 0, 35, 1, 43, 0, 47, 1, 55, 0, 59, 1, 67, 0,
                         71, 1, 79, 0, 83, 1, 91, 0, 0xFF))
DIGIT_0 = 0xF6
TILE_PP, TILE_PP_2, TILE_ITEM, TILE_CATEGORY, TILE_CONTACT = 0x4D, 0x53, 0x44, 0x50, 0x5E
FONT_PP = 0xC2  # "<PP>"
DASH, PERCENT = 0xE3, 0xC9
TILE_BADGES, PAL_BADGES, PAL_MOVE_ICONS, PAL_EFF_BADGE = 0x55, 4, 5, 7


def panel_badge_tile(badges, t):
    """Badge tile t (of POW, ACC, EFF's 3 each) as the summary redraws it:
    color 0 only outside the rounded edges (rows 0 and 6's end pixels, row 7),
    the lettering in color 3 (POW, ACC) or 1 (EFF)."""
    edge = (0x80, 0, 0x01)[t % 3]
    out = bytearray(badges[t * 16:t * 16 + 16])
    for row in range(8):
        outside = 0xFF if row == 7 else edge if row in (0, 6) else 0
        lo, hi = out[row * 2], out[row * 2 + 1]
        letters = ~(lo | hi | outside) & 0xFF
        out[row * 2] = lo | letters
        if t < 6:
            out[row * 2 + 1] = hi | letters
    return bytes(out)
OAM_ITEM_TITLE, OAM_MOVE_TITLE, OAM_A_INFO, OAM_ARROW = 0x4C, 0x50, 0x40, 0x5C
ARROW_PALS = (6, 6, 7, 7)
TILE_UNOWN, UNOWN_RUN_1, TILE_UNOWN_2 = 0x79, 6, 0x51
CHAR_LV, CHAR_STAR = 0x6E, 0xCB
EGG_ID, OAM_EGG_TITLE, SUMMARY_TILE_ARROW = 0xFE, 0x58, 0x3E
EGG_INTERRUPTS = bytes((22, 1, 23, 0, 31, 1, 39, 0, 43, 1, 51, 0, 59, 1, 67, 0,
                        71, 1, 79, 0, 83, 1, 91, 0, 111, 2, 123, 2, 0xFF))
TILES2 = 0x9000  # vTiles2: BG tiles $00-$7f
SIDE_PAL, NATURE_UP_PAL, HP_BAR_PAL, NATURE_DOWN_PAL = 3, 4, 5, 7
# rows of Attack, Defense, Speed, Spcl.Atk, Spcl.Def (the nature's stat order)
NATURE_STAT_ROWS = (2, 3, 6, 4, 5)
UP_ARROW, DOWN_ARROW = 0xD8, 0xEE  # "▲", "▼"
SHOW_EVS_F, OAM_A_EVS, OAM_B_BACK, A_BUTTON_PAL = 3, 0x68, 0x54, 4
def rgb(r, g, b):
    return (r | g << 5 | b << 10).to_bytes(2, "little")


BLUE_A_BUTTON = rgb(6, 18, 28)


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def lcd_state(game):
    return (hram(game, "hFunctionInstruction"), hram(game, "hFunctionTargetLo"),
            hram(game, "hFunctionTargetHi"), game.gb.memory[0xFF41] & 0x78,
            hram(game, "hWX"), hram(game, "hWY"), game.gb.memory[0xFFFF])


def open_summary(game):
    """Returns lcd_state() as the screen was entered."""
    entered = []
    bank, addr = game.symbol("SummaryScreenInit")
    game.gb.hook_register(bank, addr, lambda _: entered.append(lcd_state(game)), None)
    game.hook("SummaryScreenLoop")
    game.press("start", 2, 40)  # start menu: Pokémon
    game.press("a", 2, 60)      # party: the first mon
    game.press("a", 2, 40)      # its menu: Stats
    game.press("a", 2, 120)
    assert "SummaryScreenLoop" in game.hits
    return entered[0]


def hram(game, name):
    return game.gb.memory[game.symbol(name)[1]]


def page(game):
    return game.read("wStatsScreenFlags")[0] & PAGE_MASK


def page_squares(game):
    oam = game.read("wShadowOAM", NUM_PAGES * 4)
    return [oam[i * 4 + 2] for i in range(NUM_PAGES)]


def window_row(game, row):
    return bytes(game.read("wSummaryScreenWindowBuffer", 32 * 10))[row * 32:row * 32 + 32]


def name(raw):
    return bytes(raw).split(bytes((TERMINATOR,)))[0]


def test_opens_on_info_page_with_window_slide(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)

        assert page(game) == PINK
        assert page_squares(game) == [OAM_SELECTED_PAGE] + [OAM_PAGE] * (NUM_PAGES - 1)
        assert hram(game, "hFunctionInstruction") == JP_INSTRUCTION
        assert bytes(game.read("wSummaryScreenInterrupts", len(PINK_INTERRUPTS))) == PINK_INTERRUPTS
        assert game.gb.memory[0xFF40] & WINDOW_ON
        assert game.gb.memory[0xFFFF] & STAT_INT
        assert (hram(game, "hWX"), hram(game, "hWY")) == (WINDOW_X, WINDOW_Y)

        # the panel's tiles and attributes were copied to the window maps
        buffer = bytes(game.read("wSummaryScreenWindowBuffer", 32 * 6))
        tiles = bytes(game.gb.memory[0, 0x9C00:0x9C00 + 32 * 6])
        attrs = bytes(game.gb.memory[1, 0x9C00:0x9C00 + 32 * 6])
        for row in range(6):
            assert tiles[row * 32:row * 32 + 12] == buffer[row * 32:row * 32 + 12], row
            assert attrs[row * 32:row * 32 + 12] == buffer[row * 32 + 16:row * 32 + 28], row


def test_info_page_names_and_types(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)

        nickname = name(game.read_raw("wPartyMonNicknames", 11))
        assert window_row(game, 1)[:len(nickname)] == nickname
        species = window_row(game, 2)
        assert species[1] == SLASH and species[2] != 0x7F

        # each type's icon: 4 sprites from VRAM bank 1, its color in color 3
        icons_bank, icons = game.symbol("MoveTypeIconIndices")
        pals_bank, pals = game.symbol("MoveTypeIconPals")
        types = game.read("wBaseType1", 2)
        oam = game.read("wShadowOAM", 13 * 4)
        obj_pals = bytes(game.gb.memory[5, game.symbol("wOBPals1")[1]:game.symbol("wOBPals1")[1] + 16])
        for i, sprite in enumerate((5, 9)[:1 if types[0] == types[1] else 2]):
            icon = game.gb.memory[icons_bank, icons + types[i]]
            for j in range(4):
                assert oam[(sprite + j) * 4 + 2] == TYPE_START + icon * 4 + j
                assert oam[(sprite + j) * 4 + 3] == VRAM_BANK_1 | i
            color = bytes(game.gb.memory[pals_bank, pals + icon * 2:pals + icon * 2 + 2])
            assert obj_pals[i * 8 + 6:i * 8 + 8] == color


def test_pages_wrap_and_switching_mons_redraws(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)

        game.press("left", 2, 40)
        assert page(game) == PURPLE
        assert page_squares(game)[PURPLE] == OAM_SELECTED_PAGE
        game.press("right", 2, 40)
        game.press("right", 2, 40)
        assert page(game) == BLUE
        assert page_squares(game) == [OAM_PAGE, OAM_SELECTED_PAGE] + [OAM_PAGE] * 2
        # four squares right of the left arrow (col 11), in their colors
        squares = oam(game, 0, NUM_PAGES)
        assert [(s[1], s[3]) for s in squares] == [(104, 0), (120, 1), (136, 2), (152, 5)]
        assert LEFT_ARROW_COL == 11 and tilemap_row(game, 0)[11] == SUMMARY_TILE_ARROW
        assert tilemap_row(game, 0)[9] == SPACE
        game.press("left", 2, 40)
        assert page(game) == PINK

        first = window_row(game, 2)
        game.press("down", 2, 90)
        assert game.read("wCurPartyMon")[0] == 1
        assert game.read("wPartyMenuCursor")[0] == 2
        assert page(game) == PINK
        assert window_row(game, 2) != first


def test_switching_mons_keeps_the_page_layout(town_state):
    # the H-Blank steps (the purple page's BG scrolls) keep running while the
    # next mon loads; turned off, the frame showed at its own size meanwhile
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        for _ in range(3):
            game.press("right", 2, 60)
        assert page(game) == 3
        game.gb.button_press("down")
        game._tick(1, False)
        game.gb.button_release("down")
        for _ in range(40):
            game._tick(1, False)
            assert game.gb.memory[0xFFFF] & 0x02  # LCD_STAT
        assert game.read("wCurPartyMon")[0] == 1

def test_exit_restores_lcd_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        before = open_summary(game)
        game.hits.clear()
        game.press("b", 2, 60)

        assert "SummaryScreenLoop" not in game.hits
        assert lcd_state(game) == before

def attr_row(game, row):
    return bytes(game.gb.memory[1, 0x9800 + row * 32:0x9800 + row * 32 + 20])


def tilemap_row(game, row):
    return bytes(game.read("wTilemap", 20 * 18))[row * 20:row * 20 + 20]


def test_purple_page_shows_abilities_and_toggles(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Tyranitar has 2 abilities (Sand Stream + No Guard)
        game.write("wPartySpecies", [SPECIES["TYRANITAR"]])
        game.write("wPartyMon1Species", [SPECIES["TYRANITAR"]])
        open_summary(game)
        game.press("left", 2, 40)
        assert page(game) == PURPLE

        assert bytes(game.read("wSummaryScreenInterrupts", len(PURPLE_INTERRUPTS))) == PURPLE_INTERRUPTS
        oam = game.read("wShadowOAM", 40 * 4)
        assert [oam[i * 4] for i in range(36, 40)] == [TAB_TITLE_Y - PURPLE_SCROLL] * 4
        # purple "A: Info" pill on the upper box's bottom border (sprites 21-24)
        assert [oam[i * 4] for i in range(21, 25)] == [TAB_TITLE_Y - PURPLE_SCROLL] * 4

        # met info on the right; rows 13-14 = both abilities, row 15 = divider, rows 16-18 = 3-line desc
        assert window_row(game, 0)[:12] != BLANK
        row_12 = tilemap_row(game, 12)
        assert row_12[0] == BOTTOM_WINDOW_T and row_12[6:] == bytes((BOTTOM_WINDOW_T,)) * 14
        assert tilemap_row(game, 13)[1] == 0xED  # ▶ on Ability 1
        assert tilemap_row(game, 14)[1] == SPACE and tilemap_row(game, 14)[2] != SPACE  # Ability 2
        assert tilemap_row(game, 15)[1] == 0xBB  # divider ─
        assert tilemap_row(game, 16)[1] != SPACE
        assert tilemap_row(game, 17)[1] != SPACE
        assert bytes(game.gb.memory[0, BG_ROW_18 + 1:BG_ROW_18 + 2]) != bytes((SPACE,))  # line 3 of Sand Stream

        # selected row (13) highlighted with pal 7, row 14 normal pal 0
        attrs = bytes(game.read("wAttrmap", 20 * 18))
        assert attrs[13 * 20 + 1:13 * 20 + 19] == bytes((7,)) * 18
        assert attrs[14 * 20 + 1:14 * 20 + 19] == bytes((0,)) * 18

        # pressing A toggles to Ability 2 (No Guard)
        desc_ab1 = tilemap_row(game, 16)
        game.press("a", 2, 40)
        assert tilemap_row(game, 13)[1] == SPACE and tilemap_row(game, 13)[2] != SPACE
        assert tilemap_row(game, 14)[1] == 0xED  # ▶ on Ability 2
        assert tilemap_row(game, 16) != desc_ab1
        attrs = bytes(game.read("wAttrmap", 20 * 18))
        assert attrs[13 * 20 + 1:13 * 20 + 19] == bytes((0,)) * 18
        assert attrs[14 * 20 + 1:14 * 20 + 19] == bytes((7,)) * 18

        # the next page blanks BG row 18, resets attrmap rows 13-14, and puts the title back
        game.press("right", 2, 40)
        assert page(game) == PINK
        assert bytes(game.gb.memory[0, BG_ROW_18:BG_ROW_18 + 20]) == bytes((SPACE,)) * 20
        attrs = bytes(game.read("wAttrmap", 20 * 18))
        assert attrs[13 * 20:15 * 20] == bytes((0,)) * 40
        oam = game.read("wShadowOAM", 40 * 4)
        assert [oam[i * 4] for i in range(36, 40)] == [TAB_TITLE_Y] * 4


def test_purple_page_pages_four_abilities(town_state):
    with Game() as game:
        game.load_state(town_state)
        tyr = SPECIES["TYRANITAR"]
        game.write("wPartySpecies", [tyr])
        game.write("wPartyMon1Species", [tyr])
        # Patch Tyranitar in ROM SpeciesAbilities to have 4 distinct abilities (1, 2, 3, 4)
        bank, base = game.symbol("SpeciesAbilities")
        off = base + tyr * 8
        game.gb.memory[bank, off:off + 8] = [0x01, 0x00, 1, 2, 3, 4, 0, 0]
        open_summary(game)
        game.press("left", 2, 40)
        assert page(game) == PURPLE

        seen_descs = []
        for idx in range(4):
            # Counter shows (idx+1)/4 at cols 16..18 on row 15
            r15 = tilemap_row(game, 15)
            assert r15[16] == DIGIT_0 + idx + 1 and r15[18] == DIGIT_0 + 4
            sel_row = 13 + (idx & 1)
            other_row = 14 - (idx & 1)
            assert tilemap_row(game, sel_row)[1] == 0xED
            assert tilemap_row(game, other_row)[1] == SPACE and tilemap_row(game, other_row)[2] != SPACE
            seen_descs.append(tilemap_row(game, 16))
            game.press("a", 2, 40)
        assert len(set(seen_descs)) == 4
        # Wraps back to 1/4 after 4th press
        assert tilemap_row(game, 15)[16] == DIGIT_0 + 1

def number(tiles):
    digits = bytes(tiles).lstrip(bytes((SPACE,)))
    assert all(DIGIT_0 <= d <= DIGIT_0 + 9 for d in digits), tiles
    return int("".join(str(d - DIGIT_0) for d in digits))


def word(game, name):
    hi, lo = game.read_raw(name, 2)
    return hi << 8 | lo


def rom(game, name, length, offset=0):
    bank, addr = game.symbol(name)
    return bytes(game.gb.memory[bank, addr + offset:addr + offset + length])


def set_nature(game, mon, nature):
    name = f"wPartyMon{mon}Away"
    away = game.read_raw(name)[0]
    game.write(name, bytes((away & ~0b00111110 & 0xFF | nature << 1,)))


def test_stats_page_shows_stats_nature_tints_and_hp_bar(town_state):
    with Game() as game:
        game.load_state(town_state)
        # two natures that change two stats (the starters' own are random)
        set_nature(game, 1, 1)   # Lonely: +Attack, -Defense
        set_nature(game, 2, 17)  # Rash: +Spcl.Atk, -Speed
        open_summary(game)
        game.press("right", 2, 60)
        assert page(game) == BLUE
        assert bytes(game.read("wSummaryScreenInterrupts", len(BLUE_INTERRUPTS))) == BLUE_INTERRUPTS

        natures = set()
        for mon in range(2):
            if mon:
                game.press("down", 2, 90)
                assert page(game) == BLUE
            hp = window_row(game, 0)
            assert number(hp[4:7]) == word(game, "wTempMonHP")
            assert hp[7] == SLASH
            assert number(hp[8:11]) == word(game, "wTempMonMaxHP")
            assert window_row(game, 1)[16 + 3:16 + 12] == bytes((HP_BAR_PAL,)) * 9

            stats = ("wTempMonAttack", "wTempMonDefense", "wTempMonSpclAtk",
                     "wTempMonSpclDef", "wTempMonSpeed")
            for row, stat in zip(range(2, 7), stats):
                assert number(window_row(game, row)[9:12]) == word(game, stat), stat

            nature = (game.read_raw("wTempMonAway")[0] & 0b00111110) >> 1
            natures.add(nature)
            boosted, lowered = divmod(nature, 5)
            assert boosted != lowered  # these mons' natures change two stats
            for i, row in enumerate(NATURE_STAT_ROWS):
                pal = NATURE_UP_PAL if i == boosted else NATURE_DOWN_PAL if i == lowered else SIDE_PAL
                assert window_row(game, row)[16 + 8:16 + 12] == bytes((pal,)) * 4, (nature, row)
                arrow = UP_ARROW if i == boosted else DOWN_ARROW if i == lowered else SPACE
                assert window_row(game, row)[8] == arrow, (nature, row)

            # two side-by-side rounded cards on rows 13..17 (VRAM bank 1 borders)
            h_row = bytes((0x70,)) + bytes((0x71,)) * 8 + bytes((0x73,)) + bytes((0x71,)) * 9 + bytes((0x70,))
            assert tilemap_row(game, 13) == h_row
            assert tilemap_row(game, 17) == h_row
            top_attr = SIDE_PAL | VRAM_BANK_1
            assert attr_row(game, 13) == bytes((top_attr,)) * 19 + bytes((top_attr | 0x20,))
            bot_attr = top_attr | 0x40
            assert attr_row(game, 17) == bytes((bot_attr,)) * 19 + bytes((bot_attr | 0x20,))
            for r in range(14, 17):
                trow = tilemap_row(game, r)
                assert trow[0] == 0x72 and trow[9] == 0x74 and trow[19] == 0x72, r
                arow = attr_row(game, r)
                assert arow[0] == top_attr and arow[9] == top_attr and arow[19] == (top_attr | 0x20), r
                assert arow[10:19] == bytes((SIDE_PAL,)) * 9, r
                if r != 16:
                    assert arow[1:9] == bytes((SIDE_PAL,)) * 8, r

            # the nature's name, left-aligned in the left card on row 15
            ptr = rom(game, "NatureNamePointers", 2, nature * 2)
            bank = game.symbol("NatureNamePointers")[0]
            addr = ptr[0] | ptr[1] << 8
            expected = name(game.gb.memory[bank, addr:addr + 12])
            assert tilemap_row(game, 15)[1:1 + len(expected)] == expected

            # boosted/lowered stat effect on row 16, tinted with nature pals
            row16 = tilemap_row(game, 16)
            assert row16[1] == UP_ARROW and row16[5] == DOWN_ARROW
            arow16 = attr_row(game, 16)
            assert arow16[1:5] == bytes((NATURE_UP_PAL,)) * 4
            assert arow16[5:9] == bytes((NATURE_DOWN_PAL,)) * 4

            hp_pal = game.read("wCurHPPal")[0]
            assert bytes(game.read("wSummaryScreenPals", 8 * 8))[HP_BAR_PAL * 8:HP_BAR_PAL * 8 + 8] == \
                rom(game, "SummaryScreenHPBarPals", 8, hp_pal * 8)
        assert len(natures) == 2

        # a neutral nature: no arrows or tints, "Neutral" inside the left card
        away = game.read_raw("wPartyMon1Away")[0]
        game.write("wPartyMon1Away", bytes((away & ~0b00111110 & 0xFF,)))  # Hardy
        game.press("up", 2, 90)
        for row in NATURE_STAT_ROWS:
            assert window_row(game, row)[8] == SPACE
            assert window_row(game, row)[16 + 8:16 + 12] == bytes((SIDE_PAL,)) * 4
        assert attr_row(game, 16)[1:9] == bytes((SIDE_PAL,)) * 8
        assert tilemap_row(game, 16)[1] != UP_ARROW and tilemap_row(game, 16)[5] != DOWN_ARROW

def oam(game, first, count=1):
    raw = game.read("wShadowOAM", 40 * 4)
    return [tuple(raw[i * 4:i * 4 + 4]) for i in range(first, first + count)]


def tab_title(game):
    return oam(game, 36)[0][2]


def obj_pal(game, pal):
    return bytes(game.read("wOBPals1", 8 * 8))[pal * 8:pal * 8 + 8]


def open_green(game):
    open_summary(game)
    game.press("right", 2, 60)
    game.press("right", 2, 60)
    assert page(game) == GREEN


def move_count(game):
    return sum(1 for m in game.read_raw("wTempMonMoves", 4) if m)


def test_moves_page_lists_moves_types_and_item(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_green(game)
        count = move_count(game)
        assert count >= 2
        assert game.read("wSummaryScreenMoveCount")[0] == count
        assert tab_title(game) == OAM_ITEM_TITLE
        assert [s[2] for s in oam(game, 21, 4)] == [OAM_A_INFO + i for i in range(4)]
        # in the old Met page's orange: panels, page square and "A: Info"
        pals = bytes(game.read("wSummaryScreenPals", 8 * 8))
        assert pals[0:2] == rgb(30, 24, 16) and pals[3 * 8 + 2:3 * 8 + 4] == rgb(30, 24, 16)
        assert obj_pal(game, GREEN)[2:4] == rgb(30, 22, 12)
        assert obj_pal(game, A_BUTTON_PAL)[2:4] == rgb(26, 15, 5)

        types = game.read("wSummaryScreenTypes", 6)
        for n in range(4):
            name_row, pp_row = window_row(game, n * 2), window_row(game, n * 2 + 1)
            if n < count:
                assert name_row[0] != SPACE and name_row[0] != 0xE3, n  # a name, not "-"
                assert pp_row[4:7] == bytes((TILE_PP, TILE_PP_2, TILE_PP_2 + 1))
                assert number(pp_row[7:9]) is not None and pp_row[9] == SLASH
                sprites = oam(game, NUM_PAGES + n * 4, 4)
                icon = 0x04 + types[2 + n] * 4
                assert [s[2] for s in sprites] == [icon + i for i in range(4)]
                assert all(s[3] == (VRAM_BANK_1 | (2 + n)) for s in sprites)
                pal = obj_pal(game, 2 + n)[6:8]
                assert pal == rom(game, "MoveTypeIconPals", 2, types[2 + n] * 2)
            else:
                assert oam(game, NUM_PAGES + n * 4)[0][0] == 0

        # the held item: its icon over the level, its name at the bottom
        item = game.read_raw("wTempMonItem")[0]
        assert item
        row_8 = tilemap_row(game, 8)
        assert row_8[2:5] == bytes((TILE_ITEM, TILE_ITEM + 1, TILE_ITEM + 2))
        assert tilemap_row(game, 13)[1] != SPACE

        icon = bytes(game.gb.memory[0, TILES2 + TILE_ITEM * 16:TILES2 + (TILE_ITEM + 9) * 16])
        pp = [bg_tile(game, 0, tile) for tile in (TILE_PP, TILE_PP_2, TILE_PP_2 + 1)]

        # leaving the page puts the level back
        game.press("right", 2, 60)
        assert tilemap_row(game, 8)[2] != TILE_ITEM

        # "PP": two of the font's P's, the first half a tile in
        font_bank, font = game.symbol("Font")
        p = bytes(game.gb.memory[font_bank, font + (FONT_PP - 0x80) * 8:font + (FONT_PP - 0x7F) * 8])
        rows = [(r & 0xF0) >> 4 for r in p], [((r & 0x0F) << 4) | (r >> 4) for r in p], [(r & 0x0F) << 4 for r in p]
        for tile, expected in zip(pp, rows):
            assert tile == bytes(b for r in expected for b in (r, r))

        # its item's icon, without the Pack's corner pixels (farcall can't pass a)
        game.load_state(town_state)
        call_rom_routine(game, "GetItemIconGFX", a=item)
        regs = game.gb.register_file
        call_rom_routine(game, "DecompressItemIconNoCornersToScratch", bc=regs.B << 8 | regs.C, hl=regs.HL)
        scratch_bank, scratch = game.symbol("sScratch")
        assert icon == bytes(game.gb.memory[scratch_bank, scratch:scratch + 9 * 16])


def test_move_info_shows_category_power_and_description(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_green(game)
        ball = obj_pal(game, 7)
        game.press("a", 2, 90)
        assert tab_title(game) == OAM_MOVE_TITLE
        arrow = oam(game, 20, 4)
        assert [s[2] for s in arrow] == [OAM_ARROW + i for i in range(4)]
        assert [s[3] for s in arrow] == list(ARROW_PALS)
        assert obj_pal(game, 7) == rom(game, "SummaryScreenObjPals", 8, 7 * 8)
        first_y = arrow[0][0]
        # "B: Back" where "A: Info" was, in the page's orange
        back = oam(game, 32, 4)
        assert [(s[2], s[3]) for s in back] == [(OAM_B_BACK + i, A_BUTTON_PAL) for i in range(4)]
        assert [s[:2] for s in back] == [(TAB_TITLE_Y, 132 + i * 8) for i in range(4)]
        assert obj_pal(game, A_BUTTON_PAL)[2:4] == rgb(26, 15, 5)
        assert oam(game, 24)[0][0] == 0  # no swap arrow (nor "A: Info"'s last tile)

        # as the battle's: POW, category, type (sprites) and contact; ACC, EFF
        row, row_14 = tilemap_row(game, 13), tilemap_row(game, 14)
        assert row[1:4] == bytes((TILE_BADGES, TILE_BADGES + 1, TILE_BADGES + 2))
        assert row_14[1:4] == bytes((TILE_BADGES + 3, TILE_BADGES + 4, TILE_BADGES + 5))
        assert row_14[10:13] == bytes((TILE_BADGES + 6, TILE_BADGES + 7, TILE_BADGES + 8))
        badges = rom(game, "MoveStatBadgeGFX", 9 * 16)
        for t in range(9):
            assert bg_tile(game, 0, TILE_BADGES + t) == panel_badge_tile(badges, t), t
        assert row[10:12] == bytes((TILE_CATEGORY, TILE_CATEGORY + 1))
        number(row[5:8])    # power (Tackle has one)
        number(row_14[5:8])  # accuracy
        assert row_14[8] == PERCENT
        assert row_14[14:17] == bytes((DASH,)) * 3  # no effect chance
        attrs, attrs_14 = attr_row(game, 13), attr_row(game, 14)
        assert attrs[1:4] == attrs_14[1:4] == bytes((PAL_BADGES,)) * 3
        assert attrs_14[10:13] == bytes((PAL_EFF_BADGE,)) * 3
        assert attrs[10:12] == bytes((PAL_MOVE_ICONS,)) * 2
        # the type icon on the list's white tab, in the panel's colors (no box)
        assert row[12:16] == bytes((0x3A, 0x3B, 0x3B, 0x3C))
        assert attrs[12:16] == bytes((0,)) * 4
        # the badges on the panel's color too: POW and ACC lettering in color 3,
        # EFF's in color 1 of its own palette
        white, panel = bytes((0xFF, 0x7F)), rgb(30, 24, 16)
        pow_acc = rom(game, "MoveStatBadgePals", 4, 2)
        eff = rom(game, "MoveStatBadgePals", 2, 6)
        assert hw_bg_pal(game, PAL_BADGES) == panel + pow_acc + white
        assert hw_bg_pal(game, PAL_EFF_BADGE)[:4] == panel + white
        assert hw_bg_pal(game, PAL_EFF_BADGE)[6:8] == eff
        # the category icon straight on the panel's color
        assert hw_bg_pal(game, PAL_MOVE_ICONS)[:2] == hw_bg_pal(game, 0)[:2] == rgb(30, 24, 16)
        # Tackle: the physical icon, as in battle
        assert bg_tile(game, 0, TILE_CATEGORY) + bg_tile(game, 0, TILE_CATEGORY + 1) \
            == rom(game, "MoveCategoryIconGFX", 32)
        type_icon = oam(game, 28, 4)
        icon = 0x04 + game.read("wSummaryScreenTypes", 3)[2] * 4
        assert [s[2] for s in type_icon] == [icon + i for i in range(4)]
        assert {s[3] for s in type_icon} == {0x08 | 2}  # bank 1, the move's list colors
        assert type_icon[0][:2] == (16 + 13 * 8, 8 + 12 * 8)
        # Tackle: physical colors where the hardware gets them, and contact
        assert hw_bg_pal(game, PAL_MOVE_ICONS)[2:6] == rom(game, "MoveCategoryIconPals", 4)
        assert row[16] == TILE_CONTACT and attrs[16] == PAL_MOVE_ICONS
        assert bg_tile(game, 0, TILE_CONTACT) == rom(game, "ContactIconGFX", 16)
        # the description's second line moved from half-shown row 16 to 17
        assert tilemap_row(game, 15)[1] != SPACE
        assert tilemap_row(game, 16)[1:19] == bytes((SPACE,)) * 18
        assert tilemap_row(game, 17)[1] != SPACE

        game.press("down", 2, 60)
        assert game.read("wSummaryScreenPage")[0] == 1
        # Leer: status colors, no contact
        assert hw_bg_pal(game, PAL_MOVE_ICONS)[2:6] == rom(game, "MoveCategoryIconPals", 4, 2 * 4)
        assert bg_tile(game, 0, TILE_CATEGORY) == rom(game, "MoveCategoryIconGFX", 16, 2 * 32)
        assert hw_bg_pal(game, PAL_MOVE_ICONS)[:2] == rgb(30, 24, 16)
        assert tilemap_row(game, 13)[16] == SPACE
        assert oam(game, 20)[0][0] == first_y + 20
        game.press("up", 2, 60)
        game.press("up", 2, 60)  # wraps to the last move
        assert game.read("wSummaryScreenPage")[0] == move_count(game) - 1

        game.press("b", 2, 90)
        assert "SummaryScreenLoop" in game.hits
        # "A: Info" back, "B: Back" gone
        assert [s[2] for s in oam(game, 21, 4)] == [OAM_A_INFO + i for i in range(4)]
        assert [s[0] for s in oam(game, 32, 4)] == [0] * 4
        # the exp bar's tiles and the panel's colors back
        assert bg_tile(game, 0, TILE_BADGES) == rom(game, "ExpBarGFX", 16)
        assert attr_row(game, 13) == attr_row(game, 14) == bytes(20)
        assert page(game) == GREEN
        assert tab_title(game) == OAM_ITEM_TITLE
        assert obj_pal(game, 7) == ball
        # the blue page gets its nature palette back over EFF's
        game.press("left", 2, 60)
        assert page(game) == BLUE
        assert hw_bg_pal(game, PAL_EFF_BADGE) == rom(game, "SummaryScreenBluePals", 8, 3 * 8)


def test_move_info_shows_the_effect_chance(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [MOVES["EMBER"]])  # 10% burn
        open_green(game)
        game.press("a", 2, 90)
        row_14 = tilemap_row(game, 14)
        assert number(row_14[14:17]) == 10 and row_14[17] == PERCENT
        assert tilemap_row(game, 13)[16] == SPACE  # no contact

def hw_bg_pal(game, pal):
    """The hardware's BG palette (through rBCPS/rBCPD)."""
    mem = game.gb.memory
    saved = mem[0xFF68]
    out = []
    for i in range(8):
        mem[0xFF68] = pal * 8 + i
        out.append(mem[0xFF69])
    mem[0xFF68] = saved
    return bytes(out)


def bg_pal2(game, pal):
    bank, addr = game.symbol("wBGPals2")
    return bytes(game.gb.memory[bank, addr + pal * 8:addr + pal * 8 + 8])


def test_healthy_mon_keeps_animating(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(300, False)  # past the first cry and loop
        pic = set()
        for _ in range(60):
            game._tick(5, False)
            pic.add(bytes(game.gb.memory[0, 0x9800 + 32:0x9800 + 8 * 32]))
        assert len(pic) > 1
        assert game.read("wStatsScreenFlags")[0] & 0x40  # SUMMARY_FLAGS_DO_ANIM_F


def test_pack_item_icon_keeps_its_colors(town_state):
    # LoadItemIcon falls through to LoadItemIconPalette: its colors go to the
    # BG palette asked for, not to the summary's
    with Game() as game:
        game.load_state(town_state)
        item = 0x30
        call_rom_routine(game, "LoadItemIcon", a=item, de=5)
        colors = rom(game, "ItemIconPalettes", 4, item * 4)
        assert bg_pal2(game, 5) == b"\xff\x7f" + colors + b"\x00\x00"

def test_move_info_swaps_party_mon_moves(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_green(game)
        moves = game.read_raw("wPartyMon1Moves", 4)
        pp = game.read_raw("wPartyMon1PP", 4)
        row_0, row_2 = window_row(game, 0)[:12], window_row(game, 2)[:12]

        game.press("a", 2, 90)  # move info
        game.press("a", 2, 60)  # pick the first move
        assert game.read("wSummaryMoveSwap")[0] == 0
        game.press("down", 2, 60)
        game.hook("SummaryScreen_GreenPage.PlaceItemText")
        game.hits.discard("SummaryScreen_GreenPage.PlaceItemText")
        game.press("a", 2, 150)  # swap it with the second
        # only the moves redrawn: not the page, which flashed the item's
        assert "SummaryScreen_GreenPage.PlaceItemText" not in game.hits

        swapped = bytes((moves[1], moves[0])) + moves[2:]
        assert game.read_raw("wPartyMon1Moves", 4) == swapped
        assert game.read_raw("wPartyMon1PP", 4) == bytes((pp[1], pp[0])) + pp[2:]
        assert game.read_raw("wTempMonMoves", 4) == swapped
        assert game.read("wSummaryMoveSwap")[0] == 0xFF
        assert (window_row(game, 0)[:12], window_row(game, 2)[:12]) == (row_2, row_0)
        assert tab_title(game) == OAM_MOVE_TITLE

        game.press("b", 2, 90)
        assert tab_title(game) == OAM_ITEM_TITLE

def event_index(name):
    """Index of an event flag in constants/event_flags.asm (const / const_next)."""
    index = 0
    path = Path(__file__).resolve().parents[2] / "constants/event_flags.asm"
    for line in path.read_text(encoding="utf-8").splitlines():
        text = line.split(";")[0].split()
        if len(text) == 2 and text[0] == "const_next":
            index = int(text[1])
        elif len(text) == 2 and text[0] == "const":
            if text[1] == name:
                return index
            index += 1
    raise KeyError(name)


def set_events(game, *names):
    flags = bytearray(game.read("wEventFlags", 0x100))
    for name in names:
        i = event_index(name)
        flags[i // 8] |= 1 << (i % 8)
    game.write("wEventFlags", bytes(flags))


def bg_tile(game, bank, tile):
    return bytes(game.gb.memory[bank, TILES2 + tile * 16:TILES2 + tile * 16 + 16])


def landmark_name(game, landmark):
    bank, table = game.symbol("Landmarks")
    ptr = bytes(game.gb.memory[bank, table + landmark * 4 + 2:table + landmark * 4 + 4])
    addr = ptr[0] | ptr[1] << 8
    return name(game.gb.memory[bank, addr:addr + 18])


def open_purple(game):
    open_summary(game)
    game.press("left", 2, 60)
    assert page(game) == PURPLE


def type_name_unown_tiles(game):
    """The Hidden Power type's name and the Unown tiles it is drawn with."""
    hp_type = game.read_raw("wTempMonHiddenPowerType")[0]
    bank, table = game.symbol("TypeNames")
    ptr = bytes(game.gb.memory[bank, table + hp_type * 2:table + hp_type * 2 + 2])
    addr = ptr[0] | ptr[1] << 8
    type_name = name(game.gb.memory[bank, addr:addr + 10])
    tiles = [TILE_UNOWN + i if i < UNOWN_RUN_1 else TILE_UNOWN_2 + i - UNOWN_RUN_1
             for i in range(len(type_name))]
    return type_name, tiles


BLANK = bytes((SPACE,)) * 12


def centered(data):
    pad = max(0, (12 - len(data)) // 2)
    return bytes((SPACE,)) * pad + data + bytes((SPACE,)) * (12 - pad - len(data))


def test_purple_page_shows_met_info_and_core_trait(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_purple(game)
        space = bg_tile(game, 0, SPACE)
        bank_1 = [bg_tile(game, 1, TILE_UNOWN + i) for i in range(UNOWN_RUN_1)]
        level = game.read_raw("wTempMonCaughtLevel")[0]
        assert level > 1  # caught, not hatched
        landmark = game.read_raw("wTempMonCaughtLocation")[0] & CAUGHT_LOCATION_MASK
        lines = landmark_name(game, landmark).split(bytes((BSP,)))
        assert len(lines) == 2  # New Bark<BSP>Town: centered on rows 0-1
        for i, line in enumerate(lines):
            assert window_row(game, i)[:12] == centered(line), i
        row = window_row(game, 2)[:12]
        # centered "<Time> at <LV><Level>"
        stripped = row.strip(bytes((SPACE,)))
        assert row == centered(stripped)
        lv_idx = stripped.index(CHAR_LV)
        assert lv_idx >= 7  # "<Time> at " before <LV>
        assert number(stripped[lv_idx + 1:]) == level
        # no Trait before every Unown is caught
        assert window_row(game, 3)[:12] == BLANK and window_row(game, 4)[:12] == BLANK

        set_events(game, "EVENT_CAUGHT_ALL_UNOWN")
        game.press("right", 2, 60)
        game.press("left", 2, 60)
        assert page(game) == PURPLE
        row = window_row(game, 3)[:12]  # "── Trait ───"
        assert row[:2] == bytes((0xBB, 0xBB)) and row[2] == SPACE
        assert row[3] != SPACE and row[8] == SPACE and row[9:12] == bytes((0xBB, 0xBB, 0xBB))
        # row 3 tinted with SUMMARY_PAL_TRAIT_HEADER (pal 4)
        row3_attrs = bytes(game.gb.memory[1, 0x9C00 + 3 * 32:0x9C00 + 3 * 32 + 12])
        assert row3_attrs == bytes((4,)) * 12
        type_name, tiles = type_name_unown_tiles(game)
        row = window_row(game, 4)[:12]
        assert row == centered(bytes(tiles))
        for letter, tile in zip(type_name, tiles):
            index = (letter - 0x80) & 0x1F  # "A" = $80, "a" = $a0
            assert bg_tile(game, 0, tile) == rom(game, "UnownFont", 16, index * 16), chr(letter)
        # " " and VRAM bank 1 (the animated pic's frames) are left alone
        assert bg_tile(game, 0, SPACE) == space
        assert [bg_tile(game, 1, TILE_UNOWN + i) for i in range(UNOWN_RUN_1)] == bank_1

        # a name with no <BSP> keeps to row 0 (centered), "<Time> Hatched" on row 2
        away = game.read_raw("wPartyMon1CaughtLocation")[0]
        game.write("wPartyMon1CaughtLocation", bytes((away & ~CAUGHT_LOCATION_MASK & 0xFF,)))
        game.write("wPartyMon1CaughtLevel", bytes((CAUGHT_EGG_LEVEL,)))
        game.press("down", 2, 90)
        game.press("up", 2, 90)
        assert page(game) == PURPLE
        row0 = window_row(game, 0)[:12]
        assert row0[:3] == bytes((SPACE,)) * 3 and row0[3] != SPACE and row0[8:] == bytes((SPACE,)) * 4  # centered "Trade"
        assert window_row(game, 1)[:12] == BLANK
        row2 = window_row(game, 2)[:12]
        stripped2 = row2.strip(bytes((SPACE,)))
        assert row2 == centered(stripped2)
        assert SPACE in stripped2 and CHAR_LV not in stripped2  # "<Time> Hatched"
        assert window_row(game, 4)[:12] == centered(bytes(tiles))


def test_stats_page_has_no_trait(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_events(game, "EVENT_CAUGHT_ALL_UNOWN")
        open_summary(game)
        game.press("right", 2, 60)
        assert page(game) == BLUE
        # row 17 is the split cards' bottom border (no Unown trait tiles)
        assert tilemap_row(game, 17) == bytes((0x70,)) + bytes((0x71,)) * 8 + bytes((0x73,)) + bytes((0x71,)) * 9 + bytes((0x70,))


def a_evs_sprites(game):
    return [(s[2], s[3]) for s in oam(game, 21, 4)]


def test_stats_page_a_shows_evs_and_b_goes_back(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_nature(game, 1, 1)  # Lonely: +Attack, -Defense
        # HP, Atk, Def, Spe, SpA, SpD; no unlock needed
        game.write("wPartyMon1HPEV", bytes((252, 10, 0, 7, 0, 99)))
        open_summary(game)
        game.press("right", 2, 60)
        assert page(game) == BLUE
        flags = game.read("wStatsScreenFlags")[0]
        assert not flags & 1 << SHOW_EVS_F

        # "A: EVs", in the page's own blue
        assert a_evs_sprites(game) == [(OAM_A_EVS + i, A_BUTTON_PAL) for i in range(4)]
        assert obj_pal(game, A_BUTTON_PAL)[2:4] == BLUE_A_BUTTON
        stats_rows = [window_row(game, r) for r in range(7)]

        game.press("a", 2, 60)
        assert game.read("wStatsScreenFlags")[0] & 1 << SHOW_EVS_F
        assert page(game) == BLUE
        hp = window_row(game, 0)
        assert hp[4:9] == bytes((SPACE,)) * 5  # no HP/max HP
        assert hp[9:12] == bytes((CHAR_STAR,)) * 3  # 252: max
        assert window_row(game, 1)[3:12] == bytes((SPACE,)) * 9  # no HP bar
        assert HP_BAR_PAL not in window_row(game, 1)[16 + 3:16 + 12]
        hp_ev, atk, def_, spe, sat, sdf = game.read_raw("wTempMonHPEV", 6)
        assert (hp_ev, atk, spe, sdf) == (252, 10, 7, 99)
        for row, ev in zip(range(2, 7), (atk, def_, sat, sdf, spe)):
            assert number(window_row(game, row)[9:12]) == ev, row
            assert window_row(game, row)[:8] == stats_rows[row][:8], row  # its label
        for row in NATURE_STAT_ROWS:  # no nature arrows or tints
            assert window_row(game, row)[8] == SPACE
            assert window_row(game, row)[16 + 8:16 + 12] == bytes((SIDE_PAL,)) * 4
        # "B: Back" in place of "A: EVs"
        assert a_evs_sprites(game) == [(OAM_B_BACK + i, A_BUTTON_PAL) for i in range(4)]
        assert obj_pal(game, A_BUTTON_PAL)[2:4] == BLUE_A_BUTTON

        # B: back to the stats, still in the summary
        game.hits.clear()
        game.press("b", 2, 60)
        assert "SummaryScreenLoop" in game.hits
        assert page(game) == BLUE
        assert not game.read("wStatsScreenFlags")[0] & 1 << SHOW_EVS_F
        assert [window_row(game, r) for r in range(7)] == stats_rows
        assert a_evs_sprites(game) == [(OAM_A_EVS + i, A_BUTTON_PAL) for i in range(4)]

        # leaving the page or the mon goes back to the stats
        game.press("a", 2, 60)
        game.press("right", 2, 60)
        assert page(game) == GREEN
        assert not game.read("wStatsScreenFlags")[0] & 1 << SHOW_EVS_F
        assert obj_pal(game, A_BUTTON_PAL)[2:4] == rom(game, "SummaryScreenObjPals", 2,
                                                       A_BUTTON_PAL * 8 + 2)
        game.press("left", 2, 60)
        assert window_row(game, 0)[7] == SLASH
        game.press("a", 2, 60)
        game.press("down", 2, 90)
        assert page(game) == BLUE
        assert not game.read("wStatsScreenFlags")[0] & 1 << SHOW_EVS_F
        assert window_row(game, 0)[7] == SLASH

        # B on the stats quits
        game.press("b", 2, 60)
        game.hits.clear()
        game.tick(10)
        assert "SummaryScreenLoop" not in game.hits

def poke(game, name, value, offset=0):
    bank, addr = game.symbol(name)
    game.gb.memory[bank, addr + offset] = value


def test_egg_page_hides_pages_and_shows_hatch_status(town_state):
    with Game() as game:
        game.load_state(town_state)
        poke(game, "wPartySpecies", EGG_ID, 1)
        poke(game, "wPartySpecies", EGG_ID, 2)
        poke(game, "wPartyMon2Happiness", 5)    # soon
        poke(game, "wPartyMon3Happiness", 100)  # a lot more time
        open_summary(game)
        game.press("down", 2, 120)
        assert game.read_raw("wCurPartySpecies")[0] == EGG_ID

        assert tab_title(game) == OAM_EGG_TITLE
        assert [s[0] for s in oam(game, 0, NUM_PAGES)] == [0] * NUM_PAGES
        assert tilemap_row(game, 0)[LEFT_ARROW_COL] == SPACE and tilemap_row(game, 0)[19] == SPACE
        assert bytes(game.read("wSummaryScreenInterrupts", len(EGG_INTERRUPTS))) == EGG_INTERRUPTS
        assert window_row(game, 1)[:3] == bytes((0x84, 0xA6, 0xA6))  # "Egg"
        soon = [tilemap_row(game, r) for r in (13, 15, 17)]
        assert all(row[1] != SPACE for row in soon)

        # eggs have one page
        flags = game.read("wStatsScreenFlags")[0] & PAGE_MASK
        game.press("right", 2, 60)
        assert game.read("wStatsScreenFlags")[0] & PAGE_MASK == flags

        game.press("down", 2, 120)
        assert [tilemap_row(game, r) for r in (13, 15, 17)] != soon

        # back to a mon: page squares, arrows and its page return
        game.press("up", 2, 60)
        game.press("up", 2, 120)
        assert game.read("wCurPartyMon")[0] == 0
        assert tab_title(game) != OAM_EGG_TITLE
        assert [s[0] for s in oam(game, 0, NUM_PAGES)] == [17] * NUM_PAGES
        assert tilemap_row(game, 0)[LEFT_ARROW_COL] == SUMMARY_TILE_ARROW
        assert tilemap_row(game, 0)[19] == SUMMARY_TILE_ARROW

def test_summary_keeps_the_ram_it_shares(town_state):
    """The screen's RAM is the Overworld Map union's (map blocks, link mail,
    Bill's PC state): it is kept in SRAM meanwhile, so the map comes back."""
    with Game() as game:
        game.load_state(town_state)
        start = game.symbol("wSummaryScreenWindowBuffer")[1]
        size = game.symbol("wSummaryScreenEnd")[1] - start
        before = bytes(game.read("wSummaryScreenWindowBuffer", size))
        blocks = bytes(game.read("wOverworldMapBlocks", 1300))
        game.sync_overworld_tilemap()
        tilemap = bytes(game.read("wTilemap", 20 * 18))
        open_summary(game)
        assert bytes(game.read("wSummaryScreenWindowBuffer", size)) != before
        for _ in range(4):
            game.press("b", 2, 120)
        assert game.gb.memory[0xFF4F] & 1 == 0  # rVBK
        assert bytes(game.read("wSummaryScreenWindowBuffer", size)) == before
        assert bytes(game.read("wOverworldMapBlocks", 1300)) == blocks
        assert bytes(game.read("wTilemap", 20 * 18)) == tilemap


def test_battle_summary_restores_the_battle_tiles(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.tick(60)
        tiles = bytes(game.gb.memory[0, TILES2:TILES2 + 0x80 * 16])
        bg_map = bytes(game.gb.memory[0, 0x9800:0x9800 + 12 * 32])  # above the menu's cursor
        game.hook("SummaryScreenLoop")
        game.press("down", MENU_PRESS_FRAMES, 30)  # PKMN
        game.press("a", MENU_PRESS_FRAMES, 90)
        game.press("a", MENU_PRESS_FRAMES, 30)     # the lead's menu: Stats
        game.press("down", MENU_PRESS_FRAMES, 20)
        game.press("a", MENU_PRESS_FRAMES, 120)
        assert "SummaryScreenLoop" in game.hits
        assert bytes(game.gb.memory[0, TILES2:TILES2 + 0x80 * 16]) != tiles
        for _ in range(3):
            game.press("b", 8, 120)
        assert bytes(game.gb.memory[0, 0x9800:0x9800 + 12 * 32]) == bg_map  # back in battle
        assert bytes(game.gb.memory[0, TILES2:TILES2 + 0x80 * 16]) == tiles

def test_bills_pc_summary_unscrolls_and_returns(town_state):
    with Game() as game:
        game.load_state(town_state)
        fill_pc(game)
        open_bills_pc(game)
        game.tick(30)
        scroll = hram(game, "hSCY")
        assert scroll  # the PC scrolls its BG
        game.hook("SummaryScreenLoop")
        game.hook("BillsPC_RestoreUI")
        game.press("a", 2, 60)     # the first box mon's menu
        game.press("down", 2, 20)  # Stats
        game.press("a", 2, 150)
        assert "SummaryScreenLoop" in game.hits
        assert hram(game, "hSCY") == 0 and hram(game, "hSCX") == 0
        game.press("b", 2, 200)
        assert "BillsPC_RestoreUI" in game.hits
        assert hram(game, "hSCY") == scroll

def test_frame_stays_unseen_until_the_first_page(town_state):
    """Opening, only the mon's palette goes out before the first page sets the
    panels': the frame and page arrows don't show in stale colors first."""
    with Game() as game:
        game.load_state(town_state)
        seen = []
        bank, addr = game.symbol("SummaryScreen_LoadPage")
        game.gb.hook_register(bank, addr, lambda _: seen.append(bytes(game.read("wBGPals2", 64))), None)
        open_summary(game)
        pals = seen[0]
        for pal in range(8):
            if pal != 1:  # the mon's
                assert pals[pal * 8:pal * 8 + 8] == b"\xff" * 8, pal
        attrs = bytes(game.read("wAttrmap", 20))
        assert attrs[9] & 7 == SIDE_PAL and attrs[19] & 7 == SIDE_PAL  # the page arrows

def test_bg_map_past_the_panels_is_blank(town_state):
    """A skipped H-Blank step or a missed VBlank shows the window's rows
    past its panel, or BG rows past the bottom panel, for a frame: they must
    be blank, not the overworld's."""
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        for start, rows in ((0x9800 + 19 * 32, 13), (0x9C00 + 10 * 32, 6)):
            assert set(game.gb.memory[0, start:start + rows * 32]) == {SPACE}, hex(start)
        game.press("down", 2, 120)
        assert set(game.gb.memory[0, 0x9C00 + 10 * 32:0x9C00 + 16 * 32]) == {SPACE}

def test_next_mon_keeps_the_top_unscrolled(town_state):
    """Sound-only VBlank (while the next mon's pic decompresses) left rSCY as
    the bottom panel's step had scrolled it: the top of the next frames showed
    4 lines up, more each frame (the frame's top line jumped). A big pic's
    decompress spans a VBlank."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["TYRANITAR"], SPECIES["GENGAR"]])
        game.write("wPartyMon1Species", [SPECIES["TYRANITAR"]])
        game.write("wPartyMon2Species", [SPECIES["GENGAR"]])
        open_summary(game)
        game._tick(30, True)
        start = game.symbol("SummaryScreen_LCDCode")[1]
        code = game.symbol("wSummaryScreenLCDCode")[1]
        scroll = code + game.symbol("SummaryScreen_LCDCode.ScrollBackground")[1] - start
        seen = []  # rSCY as the pink page's one step comes (the frame's top)
        sound_only = []
        game.gb.hook_register(0, scroll, lambda _: seen.append(game.gb.memory[0xFF42]), None)
        game.gb.hook_register(*game.symbol("VBlank2"), lambda _: sound_only.append(1), None)
        try:
            game.press("down", 2, 60)
        finally:
            game.gb.hook_deregister(0, scroll)
            game.gb.hook_deregister(*game.symbol("VBlank2"))
        assert game.read("wCurPartyMon")[0] == 1
        assert sound_only  # (the case: a decompress in these frames)
        assert seen and set(seen) == {0}, seen

def held_up_frame(town_state, lines):
    """The pink page's frame as shown normally, then with the step at line 43
    (a window show) seeing its first `lines` interrupts dropped, as if held up."""
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(31, True)
        normal = game.gb.screen.image.convert("RGB")
        start = game.symbol("SummaryScreen_LCDCode")[1]
        code = game.symbol("wSummaryScreenLCDCode")[1]
        show = code + game.symbol("SummaryScreen_LCDCode.ShowWindow")[1] - start
        reti = code + game.symbol("SummaryScreen_LCDCode.Done")[1] - start + 1
        dropped = []

        def drop(_):
            # (its interrupts come from the line before, 42, with rLYC 42)
            ly, lyc = game.gb.memory[0xFF44], game.gb.memory[0xFF45]
            if lyc in (42, 43) and lyc <= ly and len(dropped) < lines:
                dropped.append(ly)
                game.gb.register_file.PC = reti

        game.gb.hook_register(0, show, drop, None)
        game._tick(1, True)
        game.gb.hook_deregister(0, show)
        assert len(dropped) == lines
        return normal, game.gb.screen.image.convert("RGB")


def changed_lines(a, b):
    return [y for y in range(144) if any(
        a.getpixel((x, y)) != b.getpixel((x, y)) for x in range(56, 160))]


def test_window_step_held_up_a_line_is_on_time(town_state):
    # The window's line count goes on only while it shows: a step a line late
    # moved the rows after the next gap a line, and they bounced
    normal, shown = held_up_frame(town_state, 1)
    assert changed_lines(normal, shown) == []


def test_late_window_step_still_runs(town_state):
    # Held up longer, the step runs late instead of being skipped with the
    # frame's later steps (the window and the bottom panel flickered)
    normal, shown = held_up_frame(town_state, 2)
    assert all(y < 92 for y in changed_lines(normal, shown))


@pytest.mark.parametrize("direction, last_step", [("right", 91), ("left", 79)])
def test_switching_to_a_big_pic_keeps_every_step(town_state, direction, last_step):
    # A pic sent in one go (49 tiles or more) kept interrupts off for ~20
    # lines: a step came too late, was skipped, and the frame showed a black
    # bar under the window (Tyranitar to Gengar, on the Met page then). Blue,
    # and purple with its back-to-back steps at lines 78 and 79.
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["TYRANITAR"], SPECIES["GENGAR"]])
        game.write("wPartyMon1Species", [SPECIES["TYRANITAR"]])
        game.write("wPartyMon2Species", [SPECIES["GENGAR"]])
        open_summary(game)
        game.press(direction, 2, 40)
        game._tick(30, True)
        start = game.symbol("SummaryScreen_LCDCode")[1]
        code = game.symbol("wSummaryScreenLCDCode")[1]
        late = []

        def step(n):
            ly, lyc = game.gb.memory[0xFF44], game.gb.memory[0xFF45]
            # (past the last step, the list waits for the next frame's first)
            if lyc < ly <= last_step:
                late.append((n, lyc, ly))

        steps = [code + game.symbol(f"SummaryScreen_LCDCode.{n}")[1] - start
                 for n in ("HideWindow", "ShowWindow", "ScrollBackground")]
        for n, addr in enumerate(steps):
            game.gb.hook_register(0, addr, step, n)
        game.press("down", 2, 40)
        for addr in steps:
            game.gb.hook_deregister(0, addr)
        assert game.read("wCurPartyMon")[0] == 1
        assert max((ly - lyc for _, lyc, ly in late), default=0) < 4, late

def test_long_sound_update_keeps_every_step(town_state):
    # The VBlank's sound update (a cry starting, busy music) ran up to ~25 lines
    # with interrupts off: the frame's first step came too late, was skipped
    # with every later one, and the panels jumped for a frame. Here it is held
    # until line 30, past the first step (line 22).
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(30, True)
        no_ei = game.symbol("_UpdateSound.no_ei")
        stub = game.symbol("wSummaryScreenEnd")[1]  # (free during the summary)
        start = game.symbol("SummaryScreen_LCDCode")[1]
        code = game.symbol("wSummaryScreenLCDCode")[1]
        progress = code + game.symbol("SummaryScreen_LCDCode.Progress")[1] - start
        # ldh a, [rLY] / cp 30 / jr nz, @-4 / jp _UpdateSound.no_ei
        loop = bytes((0xF0, 0x44, 0xFE, 30, 0x20, 0xFA, 0xC3, no_ei[1] & 0xFF, no_ei[1] >> 8))
        for i, byte in enumerate(loop):
            game.gb.memory[stub + i] = byte
        state = {"held": 0}
        lines = []

        def enter(_):
            state["held"] += 1
            if state["held"] == 1:
                game.gb.register_file.PC = stub

        def step(_):
            # (held 2: back from the stub; 3: the next frame's sound update)
            if state["held"] in (1, 2):
                lines.append(game.gb.memory[0xFF44])

        game.gb.hook_register(*no_ei, enter, None)
        game.gb.hook_register(0, progress, step, None)
        while state["held"] < 3:
            game._tick(1, False)
        game.gb.hook_deregister(*no_ei)
        game.gb.hook_deregister(0, progress)
        assert lines == list(PINK_INTERRUPTS[:-1:2]), lines

def test_page_palettes_go_out_in_h_blanks_past_steps(town_state):
    # SummaryScreen_SwitchPage writes BG palettes in H-Blanks: a step let in
    # between the H-Blank's wait and the writes (one waits up to a line) held
    # them into mode 3, which drops them, and the colours mixed with the last
    # page's. Here steps that each wait a line come every other line among the
    # palettes' (switching to the stats page, then to the next mon).
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(30, True)
        start = game.symbol("SummaryScreen_LCDCode")[1]
        code = game.symbol("wSummaryScreenLCDCode")[1]
        hide = code + game.symbol("SummaryScreen_LCDCode.HideWindow")[1] - start
        bank, copy = game.symbol("SummaryScreen_SwitchPage.CopyPalettes")
        modes = []

        def record(_):
            modes.append((game.gb.memory[0xFF44], game.gb.memory[0xFF41] & 3))

        def inject(_):
            # (the loop comes back here: only the first, as rLYC is still the
            # one SummaryScreen_SwitchPage set)
            ly = game.gb.memory[0xFF44]
            if not 128 <= ly < 140 or game.gb.memory[0xFF45] != 10 - 1:
                return
            # a step at ly + 1, then entry 1 on (entry 0 is the wrap's, never)
            lines = [ly + 3 + 2 * i for i in range(4)]  # (all before line 141)
            table = [0, 0] + [b for line in lines for b in (line, 0)] + [0xFF]
            game.write_raw("wSummaryScreenInterrupts", bytes(table))
            game.write_raw("wSummaryScreenStep", bytes((2,)))
            game.gb.memory[0xFF45] = ly  # the first step's: ly + 1
            game.write_raw("hFunctionTargetLo", bytes((hide & 0xFF, hide >> 8)))

        game.gb.hook_register(bank, copy, inject, None)
        for offset in (1, 4, 7, 10):  # each ldh [rBGPD], a
            game.gb.hook_register(bank, copy + offset, record, None)
        for button in ("right", "down"):
            game.press(button, 2, 60)
        game.gb.hook_deregister(bank, copy)
        for offset in (1, 4, 7, 10):
            game.gb.hook_deregister(bank, copy + offset)
        assert len(modes) == 3 * (4 + 1) * 2 * 4  # 3 page loads, palettes 4-7 and 0
        assert [m for m in modes if m[1] != 0] == []

def regions(game):
    im = game.gb.screen.image.convert("RGB")
    side = im.crop((64, 16, 160, 88)).tobytes()  # the window's panel
    bottom = im.crop((0, 104, 160, 144)).tobytes()  # the BG's bottom panel
    return side, bottom, im


def frames_after(game, button, count=12):
    shots = []
    game.gb.button_press(button)
    for f in range(count):
        game._tick(1, True)
        if f == 1:
            game.gb.button_release(button)
        shots.append(regions(game))
    return shots


def first_change(shots, start, part):
    return next(i for i, s in enumerate(shots) if s[part] != start[part])


def test_page_switch_shows_in_one_frame(town_state):
    # The window's panel, the BG's and their palettes change together: the
    # BG map once came a frame or two after the window.
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(30, True)
        for _ in range(NUM_PAGES):
            start = regions(game)
            shots = frames_after(game, "right")
            side, bottom = first_change(shots, start, 0), first_change(shots, start, 1)
            assert side == bottom
            assert shots[bottom][1] == shots[-1][1]  # the bottom panel whole at once


def test_move_info_shows_in_one_frame(town_state):
    # The info's text, badge and category tiles, palettes and sprites go out in
    # one VBlank: the badges once showed in the panel's colors first.
    with Game() as game:
        game.load_state(town_state)
        open_green(game)
        game._tick(30, True)
        for button in ("a", "down", "b"):
            start = regions(game)
            shots = frames_after(game, button)
            bottom = first_change(shots, start, 1)
            assert shots[bottom][1] == shots[-1][1], button
            game._tick(20, True)


def test_move_info_back_after_switching_mons_keeps_the_pic(town_state):
    # The pic is placed once per mon: back from the move info (after moving to
    # the moves page by switching mons) placed it again, replaying its cry,
    # stalling ~8 frames and showing the page's colors on the badges first.
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["GENGAR"], SPECIES["GENGAR"]])
        game.write("wPartyMon1Species", [SPECIES["GENGAR"]])
        game.write("wPartyMon2Species", [SPECIES["GENGAR"]])
        open_green(game)
        game.press("down", 2, 120)
        game.press("up", 2, 120)
        assert game.read("wCurPartyMon")[0] == 0 and page(game) == GREEN
        game._tick(200, False)
        game.press("a", 2, 60)
        for _ in range(3):  # swap moves about
            game.press("a", 2, 30)
            game.press("down", 2, 30)
            game.press("a", 2, 60)
        for name in ("SummaryScreen_PlaceFrontpic", "_PlayCry"):
            game.hook(name)
            game.hits.discard(name)
        game._tick(20, True)
        start = regions(game)
        shots = frames_after(game, "b", 16)
        assert "SummaryScreen_PlaceFrontpic" not in game.hits
        assert "_PlayCry" not in game.hits
        bottom = first_change(shots, start, 1)
        assert bottom <= 6
        assert shots[bottom][1] == shots[-1][1]
        assert tab_title(game) == OAM_ITEM_TITLE


def test_exit_blanks_at_once(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game._tick(30, True)
        shots = frames_after(game, "b", 4)
        im = shots[2][2]
        assert im.getcolors() and len(im.getcolors()) == 1  # all white by then
