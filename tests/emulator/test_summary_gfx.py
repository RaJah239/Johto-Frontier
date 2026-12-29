"""SummaryScreen_InitTiles (engine/pokemon/summary_screen.asm) loads the
summary screen's panel frame into vTiles2 and its sprites (page squares, tab
titles, arrows) into vTiles0, at the SUMMARY_TILE_* places."""

import pytest

from harness import Game

TILE = 16
VTILES0, VTILES2 = 0x8000, 0x9000
FRAME_START, FRAME_TILES = 0x31, 16
OAM_START, SPRITE_TILES = 0x3C, 48
EXP_TITLE, STATS_TITLE = 0x44, 0x64
A_INFO, A_EVS, B_BACK = 0x40, 0x68, 0x54


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def rom_bytes(game, name, length):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def vram(game, address, length):
    return bytes(game.gb.memory[0, address:address + length])


def test_init_tiles_loads_frame_and_sprites(game):
    frame = rom_bytes(game, "SummaryScreenFrameGFX", FRAME_TILES * TILE)
    sprites = rom_bytes(game, "SummaryScreenSpritesGFX", SPRITE_TILES * TILE)
    game.gb.memory[0xFF40] = 0  # LCD off: Get2bpp copies at once
    game.call("SummaryScreen_InitTiles")

    assert vram(game, VTILES2 + FRAME_START * TILE, len(frame)) == frame
    assert vram(game, VTILES0 + OAM_START * TILE, len(sprites)) == sprites


def test_stats_title_is_its_own_drawing(game):
    sprites = rom_bytes(game, "SummaryScreenSpritesGFX", SPRITE_TILES * TILE)
    title = sprites[(STATS_TITLE - OAM_START) * TILE:(STATS_TITLE - OAM_START + 4) * TILE]
    exp = sprites[(EXP_TITLE - OAM_START) * TILE:(EXP_TITLE - OAM_START + 4) * TILE]
    assert any(title) and title != exp


def test_a_evs_shares_a_info_s_a_button(game):
    sprites = rom_bytes(game, "SummaryScreenSpritesGFX", SPRITE_TILES * TILE)

    def tile(n):
        return sprites[(n - OAM_START) * TILE:(n - OAM_START + 1) * TILE]

    assert tile(A_EVS) == tile(A_INFO)  # "A" and the pill's left end
    assert [tile(A_EVS + i) for i in range(1, 4)] != [tile(A_INFO + i) for i in range(1, 4)]
    assert all(any(tile(A_EVS + i)) for i in range(4))


def test_b_back_is_a_button_of_its_own(game):
    # in the old "Met" title's place
    sprites = rom_bytes(game, "SummaryScreenSpritesGFX", SPRITE_TILES * TILE)

    def tile(n):
        return sprites[(n - OAM_START) * TILE:(n - OAM_START + 1) * TILE]

    assert all(any(tile(B_BACK + i)) for i in range(4))
    assert tile(B_BACK) != tile(A_INFO)  # "B", not "A"
    assert [tile(B_BACK + i) for i in range(1, 4)] != [tile(A_INFO + i) for i in range(1, 4)]
