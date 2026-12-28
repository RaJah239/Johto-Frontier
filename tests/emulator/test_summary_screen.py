"""The summary screen (engine/pokemon/summary_screen.asm): its frame, page
switching, window slide and pages. Nothing opens it yet, so the
party menu's Stats is redirected to SummaryScreenInit."""

import pytest

from harness import Game
from opening import reach_town

NUM_PAGES = 5
PINK, BLUE, PURPLE, ORANGE = 0, 1, 3, 4
PAGE_MASK = 0b111
OAM_PAGE, OAM_SELECTED_PAGE = 0x3C, 0x3D
TYPE_START = 0x04
VRAM_BANK_1 = 0x08
JP_INSTRUCTION = 0xC3
WINDOW_X, WINDOW_Y = 7 + 64, 16
TERMINATOR, SLASH = 0x50, 0xF3
PINK_INTERRUPTS = bytes((22, 1, 23, 0, 31, 1, 39, 0, 43, 1, 51, 0, 59, 1, 67, 0,
                         71, 1, 79, 0, 83, 1, 91, 0, 127, 2, 0xFF))
PURPLE_INTERRUPTS = bytes((22, 1, 23, 0, 31, 1, 39, 0, 63, 2, 79, 2, 0xFF))
STAT_INT, WINDOW_ON = 1 << 1, 1 << 5
SPACE, BOTTOM_WINDOW_T = 0x7F, 0x38
TAB_TITLE_Y, PURPLE_SCROLL = 108, 8
BG_ROW_18 = 0x9800 + 18 * 32
BLUE_INTERRUPTS = bytes((22, 1, 31, 0, 35, 1, 43, 0, 47, 1, 55, 0, 59, 1, 67, 0,
                         71, 1, 79, 0, 83, 1, 91, 0, 127, 2, 0xFF))
DIGIT_0 = 0xF6
SIDE_PAL, NATURE_UP_PAL, HP_BAR_PAL, NATURE_DOWN_PAL = 3, 4, 5, 7
# rows of Attack, Defense, Speed, Spcl.Atk, Spcl.Def (the nature's stat order)
NATURE_STAT_ROWS = (2, 3, 6, 4, 5)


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
    stats_bank, stats_addr = game.symbol("StatsScreenInit")
    hrom = game.symbol("hROMBank")[1]

    def redirect(_):
        entered.append(lcd_state(game))
        game.gb.memory[0x2000] = bank
        game.gb.memory[hrom] = bank
        game.gb.register_file.PC = addr

    game.gb.hook_register(stats_bank, stats_addr, redirect, None)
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
        assert page(game) == ORANGE
        assert page_squares(game)[ORANGE] == OAM_SELECTED_PAGE
        game.press("right", 2, 40)
        game.press("right", 2, 40)
        assert page(game) == BLUE
        assert page_squares(game) == [OAM_PAGE, OAM_SELECTED_PAGE] + [OAM_PAGE] * 3
        game.press("left", 2, 40)
        assert page(game) == PINK

        first = window_row(game, 2)
        game.press("down", 2, 90)
        assert game.read("wCurPartyMon")[0] == 1
        assert game.read("wPartyMenuCursor")[0] == 2
        assert page(game) == PINK
        assert window_row(game, 2) != first


def test_exit_restores_lcd_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        before = open_summary(game)
        game.hits.clear()
        game.press("b", 2, 60)

        assert "SummaryScreenLoop" not in game.hits
        assert lcd_state(game) == before

def tilemap_row(game, row):
    return bytes(game.read("wTilemap", 20 * 18))[row * 20:row * 20 + 20]


def test_purple_page_shows_six_lines_of_dex_text(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_summary(game)
        game.press("left", 2, 40)
        game.press("left", 2, 40)
        assert page(game) == PURPLE

        assert bytes(game.read("wSummaryScreenInterrupts", len(PURPLE_INTERRUPTS))) == PURPLE_INTERRUPTS
        oam = game.read("wShadowOAM", 40 * 4)
        assert [oam[i * 4] for i in range(36, 40)] == [TAB_TITLE_Y - PURPLE_SCROLL] * 4

        # the category on the right; lines 1-5 in rows 13-17, line 6 in BG row 18
        assert window_row(game, 0)[0] != SPACE
        row_12 = tilemap_row(game, 12)
        assert row_12[0] == BOTTOM_WINDOW_T and row_12[6:] == bytes((BOTTOM_WINDOW_T,)) * 14
        for row in range(13, 18):
            assert tilemap_row(game, row)[1] != SPACE, row
        assert bytes(game.gb.memory[0, BG_ROW_18 + 1:BG_ROW_18 + 2]) != bytes((SPACE,))

        # the next page blanks BG row 18 and puts the title back
        game.press("right", 2, 40)
        assert page(game) == ORANGE
        assert bytes(game.gb.memory[0, BG_ROW_18:BG_ROW_18 + 20]) == bytes((SPACE,)) * 20
        oam = game.read("wShadowOAM", 40 * 4)
        assert [oam[i * 4] for i in range(36, 40)] == [TAB_TITLE_Y] * 4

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


def test_stats_page_shows_stats_nature_tints_and_hp_bar(town_state):
    with Game() as game:
        game.load_state(town_state)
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
                assert window_row(game, row)[16 + 9:16 + 12] == bytes((pal,)) * 3, (nature, row)

            # the nature's name, from the same table as the old screen
            ptr = rom(game, "NatureNamePointers", 2, nature * 2)
            bank = game.symbol("NatureNamePointers")[0]
            addr = ptr[0] | ptr[1] << 8
            expected = name(game.gb.memory[bank, addr:addr + 12])
            assert tilemap_row(game, 13)[9:].rstrip(bytes((SPACE,))) == expected

            hp_pal = game.read("wCurHPPal")[0]
            assert bytes(game.read("wSummaryScreenPals", 8 * 8))[HP_BAR_PAL * 8:HP_BAR_PAL * 8 + 8] == \
                rom(game, "SummaryScreenHPBarPals", 8, hp_pal * 8)
        assert len(natures) == 2