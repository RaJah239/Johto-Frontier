"""The evolution scene: a black backdrop with a spotlight cone (Polished
Crystal's spotlight) around the Pokémon, in the spotlight palette. Egg
hatching shares its layout but keeps Crystal's plain screen.

Set EVO_SHOTS=<folder> to save screenshots of each scene."""

import os

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_mods import move_to_start_entry, open_start_menu

SHOTS = os.environ.get("EVO_SHOTS")
W = 20
RARE_CANDY = 0x20
STARTMENUITEM_PACK = 2
BLACK, SPACE = 0xD7, 0x7F  # "■" (a solid font tile) and " "
SPOT = 0x62  # the spotlight's first tile
SPOTLIGHT_RGB = ((31, 31, 31), (25, 25, 25), (17, 17, 17), (0, 0, 0))
X_FLIP = 0x20

# The cone, as upstream draws it: (x, y, tile offset from SPOT); x > 10 is the
# mirrored right side (X-flipped in the attribute map).
CONE = {
    (6, 2): 0, (14, 2): 0, (5, 6): 0, (15, 6): 0,
    (6, 3): 1, (14, 3): 1, (5, 7): 1, (15, 7): 1,
    (7, 0): 2, (13, 0): 2, (6, 4): 2, (14, 4): 2,
    (7, 1): 3, (13, 1): 3, (6, 5): 3, (14, 5): 3,
    (5, 8): 4, (15, 8): 4, (6, 8): 5, (14, 8): 5,
    (5, 9): 6, (15, 9): 6, (6, 9): 7, (14, 9): 7,
    (7, 9): 8, (13, 9): 8, (8, 9): 9, (12, 9): 9,
    (9, 9): 10, (11, 9): 10, (10, 9): 11,
}
# Upstream's X-flipped cells: the right half of the cone.
FLIPPED = {(13, 0), (13, 1), (14, 2), (14, 3), (14, 4), (14, 5), (15, 6), (15, 7),
           (15, 8), (14, 8), (11, 9), (12, 9), (13, 9), (14, 9), (15, 9)}
# Inside the cone: blank, outside the mon's 7x7 box at (7, 2).
OPEN = ({(x, y) for y in range(0, 9) for x in range(7, 14)}
        | {(6, 6), (14, 6), (6, 7), (14, 7)})
MON_BOX = {(x, y) for y in range(2, 9) for x in range(7, 14)}


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def tilemap(game):
    return game.read_raw("wTilemap", W * 18)


def attrmap(game):
    return game.read_raw("wAttrmap", W * 18)


def bg_palette(game, n):
    raw = game.read_raw("wBGPals2", 8 * 8)[n * 8:n * 8 + 8]
    return tuple(((c := raw[i] | raw[i + 1] << 8) & 31, c >> 5 & 31, c >> 10 & 31)
                 for i in range(0, 8, 2))


def shot(game, name):
    if SHOTS:
        os.makedirs(SHOTS, exist_ok=True)
        game.screenshot(os.path.join(SHOTS, name))


def check_spotlight(game):
    tiles, attrs = tilemap(game), attrmap(game)
    for y in range(12):
        for x in range(W):
            tile, attr = tiles[y * W + x], attrs[y * W + x]
            if (x, y) in MON_BOX:
                assert attr & 7 == 0, (x, y, attr)  # the mon's palette
                continue
            if (x, y) in CONE:
                assert tile == SPOT + CONE[x, y], (x, y, hex(tile))
            elif (x, y) in OPEN:
                assert tile == SPACE, (x, y, hex(tile))
            else:
                assert tile == BLACK, (x, y, hex(tile))
            assert attr & 7 == 1, (x, y, attr)
            assert bool(attr & X_FLIP) == ((x, y) in FLIPPED), (x, y, attr)
    assert bg_palette(game, 1) == SPOTLIGHT_RGB
    # the spotlight's 12 tiles are in VRAM (vTiles2 tile $62): not blank
    vram = bytes(game.gb.memory[0, 0x9000 + SPOT * 16:0x9000 + (SPOT + 12) * 16])
    assert any(vram)


def evolve_with_rare_candy(game):
    game.write("wPartySpecies", [SPECIES["CYNDAQUIL"]])
    game.write("wPartyMon1Species", [SPECIES["CYNDAQUIL"]])
    game.write("wPartyMon1Level", bytes((13,)))
    game.write("wNumItems", bytes((1, RARE_CANDY, 1, 0xFF)))
    game.hook("EvolutionAnimation.AnimationSequence")
    game.hook("EvolutionAnimation.PlayEvolvedSFX")
    open_start_menu(game)
    move_to_start_entry(game, STARTMENUITEM_PACK)
    game.press("a", 2, 90)  # the Pack, on the Rare Candy
    game.press("a", 2, 40)  # USE
    game.press("a", 2, 90)  # "Use on which?": the lead
    game.until(lambda: "EvolutionAnimation.AnimationSequence" in game.hits,
               limit=1500, button="a", step=30)


def test_evolution_draws_the_spotlight(town_state):
    with Game() as game:
        game.load_state(town_state)
        evolve_with_rare_candy(game)
        game.tick(4)
        shot(game, "evolution_start.png")
        check_spotlight(game)
        game.until(lambda: "EvolutionAnimation.PlayEvolvedSFX" in game.hits, limit=600, step=4)
        game.tick(40)
        shot(game, "evolution_balls.png")
        check_spotlight(game)
        # the light balls: the new 16x16 bubble's 4 tiles, then the small one
        bank, gfx = game.symbol("EvolutionAnimation.GFX")
        assert bytes(game.gb.memory[0, 0x8000:0x8000 + 5 * 16]) == \
            bytes(game.gb.memory[bank, gfx:gfx + 5 * 16])


def test_evolution_screen_clears_the_spotlight_attributes(town_state):
    with Game() as game:
        game.load_state(town_state)
        evolve_with_rare_candy(game)
        game.hook("UpdateSpeciesNameIfNotNicknamed")
        game.until(lambda: "UpdateSpeciesNameIfNotNicknamed" in game.hits,
                   limit=3000, button="a", step=30)
        assert game.read_species("wPartyMon1Species") == SPECIES["QUILAVA"]
        assert set(tilemap(game)) == {SPACE}
        assert set(attrmap(game)) == {7}  # PAL_BG_TEXT, as ClearScreen leaves it


def give_egg_and_walk(game):
    """Lay a Day-Care egg one step from hatching, then walk until it hatches."""
    length = game.symbol("wBreedMon2")[1] - game.symbol("wBreedMon1")[1]
    mon = bytearray(game.read_raw("wPartyMon1", length))
    mon[0] = game.mon_id(SPECIES["EEVEE"])
    game.write("wBreedMon1", bytes(mon))
    mon[0] = game.mon_id(SPECIES["DITTO"])
    mon[6] ^= 0xFF  # another trainer's ID
    game.write("wBreedMon2", bytes(mon))
    game.write("wDayCareMan", b"\x01")
    game.write("wDayCareLady", b"\x01")
    game.call("DayCare_InitBreeding", limit=60)
    assert not game.call("DayCare_GiveEgg", limit=60)["carry"]
    count = game.read_raw("wPartyCount")[0]
    happiness = game.symbol("wPartyMon1Happiness")[1] + (count - 1) * (
        game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1])
    game.gb.memory[game.symbol("wPartyMon1Happiness")[0], happiness] = 1  # egg cycles
    game.write("wStepCount", b"\x7f")
    game.hook("EggHatch_AnimationSequence")
    game.hook("Hatch_InitShellFragments")
    for button in ("down", "left", "right", "up"):
        game.press(button, 16, 16)
        try:  # "Huh?" then the scene
            game.until(lambda: "EggHatch_AnimationSequence" in game.hits,
                       limit=600, button="a", step=30)
            return
        except AssertionError:
            pass
        game.write("wStepCount", b"\x7f")
    raise AssertionError("the egg did not hatch")


def check_no_spotlight(game, x0, y0, first):
    """Egg hatching keeps Crystal's look: a blank screen in palette 0, the 7x7
    pic at (x0, y0) column by column from tile `first`."""
    tiles, attrs = tilemap(game), attrmap(game)
    box = {(x0 + x, y0 + y): first + x * 7 + y for x in range(7) for y in range(7)}
    for y in range(12):
        for x in range(W):
            assert tiles[y * W + x] == box.get((x, y), SPACE), (x, y)
            assert attrs[y * W + x] == 0, (x, y)


def test_egg_hatch_has_no_spotlight(town_state):
    with Game() as game:
        game.load_state(town_state)
        give_egg_and_walk(game)
        game.tick(150)  # the egg, then its 80-frame wait
        shot(game, "hatch_egg.png")
        check_no_spotlight(game, 7, 4, 0x31)
        game.until(lambda: "Hatch_InitShellFragments" in game.hits, limit=1200, step=2)
        game.tick(20)
        shot(game, "hatch_mon.png")
        check_no_spotlight(game, 6, 3, 0)