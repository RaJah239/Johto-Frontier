"""The Start menu shows "ver. x.x.x" in the small font on its box's bottom border."""

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18
VERSION_FIRST_TILE = 0xC6
VERSION_TILES = 5
VERSION_X = SCREEN_WIDTH - 2 - VERSION_TILES
VERSION_VRAM = 0x8800 + (VERSION_FIRST_TILE - 0x80) * 16
LABEL = list(range(VERSION_FIRST_TILE, VERSION_FIRST_TILE + VERSION_TILES))


def open_start_menu(game):
    game.press("start", 2, 60)


def tilemap_row(game, y):
    return list(game.read("wTilemap", SCREEN_WIDTH * SCREEN_HEIGHT)[y * SCREEN_WIDTH:(y + 1) * SCREEN_WIDTH])


def label_row(game):
    return game.read("wMenuBorderBottomCoord")[0]


def test_version_label_on_bottom_border(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_start_menu(game)
        row = tilemap_row(game, label_row(game))
        assert row[VERSION_X:VERSION_X + VERSION_TILES] == LABEL
        # the glyphs reached VRAM: "ver" in the first tile leaves its top 3 rows
        # blank, the unused font glyph left in that slot does not
        vram = bytes(game.gb.memory[VERSION_VRAM:VERSION_VRAM + VERSION_TILES * 16])
        assert any(vram)
        assert not any(vram[:6])


def test_version_label_after_reopening(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_start_menu(game)
        game.press("b", 2, 60)  # close
        open_start_menu(game)
        row = tilemap_row(game, label_row(game))
        assert row[VERSION_X:VERSION_X + VERSION_TILES] == LABEL


def test_version_label_follows_short_menu(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wStatusFlags", b"\x00")  # no Pokedex
        game.write("wPartyCount", b"\x00")
        game.write("wPokegearFlags", b"\x00")
        open_start_menu(game)
        bottom = label_row(game)
        top = game.read("wMenuBorderTopCoord")[0]
        # Bottom-anchored drawer: bottom stays at y=17, top shrinks down
        assert bottom == SCREEN_HEIGHT - 1
        assert top > 11
        row = tilemap_row(game, bottom)
        assert row[VERSION_X:VERSION_X + VERSION_TILES] == LABEL


def test_version_label_text_fits_its_tiles():
    with Game() as game:
        text = game.read_raw("_LoadStartMenuGlyphs.VersionString", 16)
        text = text[:text.index(0x50)]  # "@"
        assert text == bytes((0xB5, 0xA4, 0xB1, 0xE8, 0x7F, 0xF6, 0xE8, 0xF6, 0xE8, 0xF7))  # "ver. 0.0.1"
        widths = game.read_raw("VWFWidths", 0x100 - 0x7F)
        # the last glyph's trailing column is blank spacing
        assert sum(widths[c - 0x7F] for c in text) - 1 <= VERSION_TILES * 8
