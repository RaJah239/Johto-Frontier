"""Tileset graphics: every tileset's tiles reach VRAM, roofs included, quickly.

The graphics are stored uncompressed and copied by GDMA (LoadTilesetGFX).
Each tileset is loaded with VRAM filled with a pattern first, so a tile the
loader leaves out (a tile count too small, a wrong bank) shows.
"""

import re

import pytest

from harness import ROOT, Game
from tileset_lab import (GDMA_BLOCKS_PER_FRAME, ROOF_FIRST, ROOF_LENGTH, ROOF_TILESETS, TilesetLab, gfx_files,
                         reach_overworld, tilesets, used_tiles)


@pytest.fixture(scope="module")
def lab():
    with Game() as game:
        reach_overworld(game)
        lab = TilesetLab(game)
        lab.frame = lab.frame_cycles()
        yield lab


def roof_gfx(group):
    """The roof tiles map group `group` loads, or None."""
    text = (ROOT / "data/maps/roofs.asm").read_text()
    names = re.findall(r"^\s*const ROOF_(\w+)", text, re.M)
    table = text[text.index("MapGroupRoofs:"):text.index("\nRoofs:")]
    entries = re.findall(r"^\s*db (-1|ROOF_\w+)", table, re.M)
    if entries[group] == "-1":
        return None
    files = re.findall(r'INCBIN "([^"]+)"', text[text.index("\nRoofs:"):])
    return (ROOT / files[names.index(entries[group][len("ROOF_"):])]).read_bytes()


@pytest.mark.parametrize("constant,value", tilesets(), ids=[name for name, _ in tilesets()])
def test_tileset_tiles_reach_vram(lab, constant, value):
    gfx = gfx_files()[constant].read_bytes()
    _, _, bank0, bank1 = lab.load(value)
    group = lab.game.read_raw("wMapGroup")[0]
    roofs = roof_gfx(group) if constant in ROOF_TILESETS else None
    used = used_tiles(constant)
    assert 0x7F not in used and 0xFF not in used, "tile $7f is the font's space"
    for tile in sorted(used):
        vram = bank1 if tile & 0x80 else bank0
        slot = tile & 0x7F
        got = vram[slot * 16:slot * 16 + 16]
        if roofs is not None and ROOF_FIRST <= tile < ROOF_FIRST + ROOF_LENGTH:
            want = roofs[(tile - ROOF_FIRST) * 16:(tile - ROOF_FIRST + 1) * 16]
        else:
            want = gfx[tile * 16:tile * 16 + 16]
        assert got == want, f"{constant} tile ${tile:02x}"


def test_roof_tilesets_load_a_roof(lab):
    """The player's room is in New Bark's group, which has a roof."""
    assert roof_gfx(lab.game.read_raw("wMapGroup")[0]) is not None


def test_tileset_load_is_fast(lab):
    """Every tileset loads in under a quarter of a frame, GDMA time included
    (decompressing took two frames or more)."""
    frame = lab.frame
    for constant, value in tilesets():
        cycles, gdma_tiles, _, _ = lab.load(value)
        assert gdma_tiles, f"{constant}: not copied by GDMA"
        total = cycles + gdma_tiles / GDMA_BLOCKS_PER_FRAME * frame
        assert total < frame / 4, f"{constant}: {total / frame:.2f} frames"
