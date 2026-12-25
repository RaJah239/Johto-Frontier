"""The Dex Tracker mod: wild KOs of one species chain up its shiny odds, from
1/4096 to 1/256 at 50 KOs (1/128 with the Shiny Charm). A KO of another species
starts a new chain; catching a wild mon or unequipping the mod ends it. The start menu shows the chain
above the day and time box: the species' mini, its KOs ("Max" at 50) and a bar."""

import pytest

from battle_setup import start_wild_battle, MENU_PRESS_FRAMES
from harness import SPECIES, Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)
from test_shiny import feed_battle_random

MOD_HEALER_CHARM = 0
MOD_SHINY_CHARM = 1
MOD_DEX_TRACKER = 2
TRACKER = MOD_DEX_TRACKER + 1  # a wModSlots value
CHARM = MOD_SHINY_CHARM + 1
MAX_CHAIN = 50
STEP = 77  # 16ths of the numerator per KO
SHINY_MASK = 0x80
MAGIKARP = SPECIES["MAGIKARP"]
GYARADOS = SPECIES["GYARADOS"]
SCREEN_WIDTH = 20
BOX_X = 10
BOX_Y = 0
STARTMENUITEM_MODS = 11
ICON_TILE = 0xCB  # "<star>"
SHINY_TILE = 0xCA  # "<⁂>"
BAR_TILE = 0xC0  # "<half>"
BAR_WIDTH = 5
VERSION_TILE = 0xC6  # START_MENU_VERSION_TILE
VERSION_WIDTH = 5
SELECT_TILE = 0xCF  # START_MENU_SELECT_TILE: a copy of "<se><le><ct>"
FONT_SE = 0xC3  # "<se>"
# the borrowed font slots on screen: the bar, the version label, the mini,
# the sort hint
SHOWN_TILES = [*range(BAR_TILE, BAR_TILE + BAR_WIDTH),
               *range(VERSION_TILE, VERSION_TILE + VERSION_WIDTH),
               *range(ICON_TILE, ICON_TILE + 4),
               *range(SELECT_TILE, SELECT_TILE + 3)]
TIMES = 0xF1  # "×"
DIGIT_0 = 0xF6


def chain(game):
    """(the chained species' 16-bit index, its KOs)"""
    data = game.read("wDexTrackerSpecies", 3)
    return int.from_bytes(data[:2], "little"), data[2]


def set_chain(game, index, kos):
    game.write("wDexTrackerSpecies", index.to_bytes(2, "little") + bytes((kos,)))


def ko(game, species):
    game.write("wTempEnemyMonSpecies", [species])
    call_rom_routine(game, "DexTrackerKO")


def test_kos_chain_one_species_up_to_the_max(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((0, TRACKER, 0)))
        assert chain(game) == (0, 0)  # a new game: none
        ko(game, MAGIKARP)
        assert chain(game) == (MAGIKARP, 1)
        ko(game, MAGIKARP)
        assert chain(game) == (MAGIKARP, 2)
        set_chain(game, MAGIKARP, MAX_CHAIN - 1)
        ko(game, MAGIKARP)
        assert chain(game) == (MAGIKARP, MAX_CHAIN)
        ko(game, MAGIKARP)
        assert chain(game) == (MAGIKARP, MAX_CHAIN)  # stays at the max
        # another species starts a new chain
        ko(game, GYARADOS)
        assert chain(game) == (GYARADOS, 1)


def test_kos_count_nothing_unequipped(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModsOwned", bytes((1 << MOD_DEX_TRACKER, 0, 0, 0)))  # owned only
        game.write("wModSlots", bytes((CHARM, 0, 0)))
        ko(game, MAGIKARP)
        assert chain(game) == (0, 0)


def roll(game, species, values):
    feed_battle_random(game, values)
    call_rom_routine(game, "RollWildShininess", a=game.mon_id(species), bc=0x1234, de=0x5678, hl=0x9ABC)
    regs = game.gb.register_file
    assert (regs.B, regs.C, regs.D, regs.E, regs.HL) == (0x12, 0x34, 0x56, 0x78, 0x9ABC)
    return regs.A


def assert_numerator(game, species, numerator):
    """Shiny exactly when the 16-bit roll (high byte first) is below numerator."""
    below = numerator - 1
    assert roll(game, species, (below >> 8, below & 0xFF)) == SHINY_MASK, numerator
    values = (numerator >> 8, numerator & 0xFF)
    assert roll(game, species, values) == 0, numerator
    assert roll(game, species, (0xFF, 0xFF)) == 0


@pytest.mark.parametrize("kos", [0, 1, 10, 23, 49, MAX_CHAIN])
@pytest.mark.parametrize("charm", [False, True], ids=["no-charm", "charm"])
def test_chain_raises_the_odds_to_one_in_256(town_state, kos, charm):
    numerator = (16 * 16 + kos * STEP) // 16 << charm
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, CHARM if charm else 0, 0)))
        set_chain(game, MAGIKARP, kos)
        assert_numerator(game, MAGIKARP, numerator)
        # another species keeps the base odds
        assert_numerator(game, GYARADOS, 16 << charm)
    if kos == MAX_CHAIN:
        assert numerator == 256 << charm  # 1/256, 1/128


def test_chain_needs_the_tracker_equipped(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((CHARM, 0, 0)))
        set_chain(game, MAGIKARP, MAX_CHAIN)  # left over: never counts
        assert_numerator(game, MAGIKARP, 32)


def test_gift_mons_ignore_the_chain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, MAX_CHAIN)
        game.write("wCurPartySpecies", [MAGIKARP])
        for values, form in (((0, 15), SHINY_MASK), ((0, 16), 0)):
            feed_battle_random(game, values)
            call_rom_routine(game, "GenerateUnownForm")
            assert game.gb.register_file.A == form


def test_wild_pokepic_preroll_uses_the_chain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, MAX_CHAIN)
        game.write("wScriptVar", bytes((game.mon_id(MAGIKARP),)))
        game.write("wBattleType", b"\x00")
        feed_battle_random(game, (0, 0xFF, 0x12, 0x34))  # below 256: shiny
        call_rom_routine(game, "PrerollWildPokepic")
        assert game.read("wPokepicWildForm")[0] == SHINY_MASK


def test_a_real_wild_ko_starts_a_chain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        game.hook("DexTrackerKO")
        start_wild_battle(game)
        species = game.read("wTempEnemyMonSpecies")[0]
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # the first move
        game.until(lambda: "DexTrackerKO" in game.hits, limit=5000, button="a")
        game.tick(2)
        assert chain(game) == (species, 1)


@pytest.mark.parametrize("same", [False, True], ids=["other-species", "chained-species"])
def test_catching_ends_the_chain(town_state, same):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", bytes((1, 1, 0xFF)))  # one Master Ball
        initial_party_count = game.read("wPartyCount")[0]
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("PokeBallEffect.ThrowBallAnim")
        start_wild_battle(game)
        wild = game.read("wTempEnemyMonSpecies")[0]
        chained = wild if same else (GYARADOS if wild != GYARADOS else MAGIKARP)
        set_chain(game, chained, 23)
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits, limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.press("a", MENU_PRESS_FRAMES, 30)  # Use
        game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits, limit=2000, button="a")
        game.until(lambda: game.read("wPartyCount")[0] > initial_party_count, limit=5000, button="a")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=6000, button="b")
        assert chain(game) == (0, 0)


def test_chain_compares_the_whole_index(town_state):
    # regression: the chain held an 8-bit ID; an index sharing Magikarp's low
    # byte must not count as Magikarp
    other = 0x100 | MAGIKARP
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, other, 10)
        ko(game, MAGIKARP)
        assert chain(game) == (MAGIKARP, 1)
        assert game.read("wLastKOWildSpecies", 2) == bytes((MAGIKARP, 0))
        set_chain(game, other, MAX_CHAIN)
        assert_numerator(game, MAGIKARP, 16)

def move_to_start_entry(game, entry):
    entries = visible_entries(game)
    idx = entries.index(entry)
    cur = game.read("wMenuCursorPosition")[0] - 1
    if (cur & 1) != (idx & 1):
        game.press("right", 2, 12)
        cur = game.read("wMenuCursorPosition")[0] - 1
    row_diff = (idx >> 1) - (cur >> 1)
    button = "down" if row_diff > 0 else "up"
    for _ in range(abs(row_diff)):
        game.press(button, 2, 12)
    assert game.read("wMenuCursorPosition")[0] - 1 == idx


def open_mod_list(game, slot):
    game.press("start", 2, 60)
    move_to_start_entry(game, STARTMENUITEM_MODS)
    game.press("a", 2, 90)  # Mods: the slots screen
    for _ in range(slot):
        game.press("down", 2, 12)
    game.press("a", 2, 90)  # the mod list


def every_entry(game):
    game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | 1,)))  # Pokedex
    game.write("wPokegearFlags", bytes((game.read("wPokegearFlags")[0] | 0x80,)))


def test_unequipping_ends_the_chain_moving_keeps_it(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        game.write("wModsOwned", bytes((1 << MOD_DEX_TRACKER, 0, 0, 0)))
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, 23)
        open_mod_list(game, 1)  # slot 2
        game.press("a", 2, 30)  # Dex Tracker
        game.press("a", 2, 60)  # Equip: moves it from slot 1
        assert game.read("wModSlots", 3) == bytes((0, TRACKER, 0))
        assert chain(game) == (MAGIKARP, 23)
        game.press("a", 2, 90)  # slot 2 again
        game.press("a", 2, 30)  # Dex Tracker
        game.press("a", 2, 60)  # Remove
        assert game.read("wModSlots", 3) == bytes(3)
        assert chain(game) == (0, 0)


def test_equipping_from_the_start_menu_shows_the_box(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        game.write("wModsOwned", bytes((1 << MOD_DEX_TRACKER, 0, 0, 0)))
        open_mod_list(game, 0)
        game.press("a", 2, 30)  # Dex Tracker
        game.press("a", 2, 60)  # Equip
        assert game.read("wModSlots", 3) == bytes((TRACKER, 0, 0))
        assert chain(game) == (0, 0)  # unequipping ended the last one
        anim = game.read("wTilesetAnim", 2)
        game.press("b", 2, 200)  # back to the start menu, the overworld redrawn
        assert at(game, BOX_X + 4, BOX_Y + 1) == TIMES
        assert [at(game, BOX_X + 4 + i, BOX_Y + 2) for i in range(BAR_WIDTH)] == \
            [BAR_TILE + i for i in range(BAR_WIDTH)]
        # regression: the redraw sized the menu box by the mods menu's WRAM and
        # overran the tilemap into the map's (a crash on the next tile animation)
        assert game.read("wTilesetAnim", 2) == anim
        assert len(visible_entries(game)) == 10

        # unequipping hides it again
        game.press("a", 2, 90)  # Mods (the cursor stayed on it)
        game.press("a", 2, 90)  # slot 1
        game.press("a", 2, 30)  # Dex Tracker
        game.press("a", 2, 60)  # Remove
        assert game.read("wModSlots", 3) == bytes(3)
        game.press("b", 2, 200)
        assert at(game, BOX_X + 4, BOX_Y + 1) != TIMES
        assert at(game, BOX_X + 4, BOX_Y + 2) != BAR_TILE
        assert game.read("wTilesetAnim", 2) == anim


def visible_entries(game):
    items = game.read("wMenuItemsList", 16)
    return list(items[1:1 + items[0]])


def tilemap(game):
    return game.read("wTilemap", SCREEN_WIDTH * 18)


def at(game, x, y):
    return tilemap(game)[y * SCREEN_WIDTH + x]


def attr(game, x, y):
    return game.read("wAttrmap", SCREEN_WIDTH * 18)[y * SCREEN_WIDTH + x] & 7


def vram_tile(game, tile):
    base = 0x8800 + (tile - 0x80) * 16
    return bytes(game.gb.memory[base:base + 16])


def bar_fill(game):
    """The bar's filled pixels: color 1 inside (low bit set, high bit clear)."""
    filled = 0
    for i in range(BAR_WIDTH):
        data = vram_tile(game, BAR_TILE + i)
        lo, hi = data[4], data[5]  # an inside row
        filled += bin(lo & ~hi & 0xFF).count("1")
    return filled


def test_start_menu_box_shows_the_chain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, 23)
        pals_before = game.read("wBGPals1", 64)
        game.press("start", 2, 60)
        assert game.gb.memory[0xFF4F] & 1 == 0  # VRAM bank 0
        assert at(game, BOX_X + 4, BOX_Y + 1) == TIMES
        assert at(game, BOX_X + 5, BOX_Y + 1) == DIGIT_0 + 2
        assert at(game, BOX_X + 6, BOX_Y + 1) == DIGIT_0 + 3
        assert [at(game, BOX_X + 4 + i, BOX_Y + 2) for i in range(BAR_WIDTH)] == \
            [BAR_TILE + i for i in range(BAR_WIDTH)]
        assert [at(game, BOX_X + 1, BOX_Y + 1), at(game, BOX_X + 2, BOX_Y + 1),
                at(game, BOX_X + 1, BOX_Y + 2), at(game, BOX_X + 2, BOX_Y + 2)] == \
            [ICON_TILE + i for i in range(4)]
        assert any(vram_tile(game, ICON_TILE + i) for i in range(4))
        assert bar_fill(game) == 23 * 4 // 5 - 1  # the outline's left end is black
        # the mini and the bar share a borrowed palette, not the text one
        pal = attr(game, BOX_X + 1, BOX_Y + 1)
        assert pal != 7
        assert {attr(game, BOX_X + x, BOX_Y + y)
                for x, y in ((2, 1), (1, 2), (2, 2))} == {pal}
        assert {attr(game, BOX_X + 4 + i, BOX_Y + 2) for i in range(BAR_WIDTH)} == {pal}
        assert attr(game, BOX_X + 4, BOX_Y + 1) == 7  # the text
        # the box sits top-right (x=10..19, y=0..3) beside the Day/Time box (x=0..9, y=0..3)
        assert at(game, BOX_X, BOX_Y) == at(game, 0, 0)  # matching top-left corners

        game.press("b", 2, 60)
        borrowed = slice(pal * 8, pal * 8 + 8)
        assert game.read("wBGPals1", 64)[borrowed] == pals_before[borrowed]  # given back


def box_state(game):
    """The borrowed font slots (the box's and the version label's), the box's
    cells' palettes, and the colors of the mini's palette."""
    m = game.gb.memory
    assert m[0xFF4F] & 1 == 0  # VRAM bank 0
    pal = attr(game, BOX_X + 1, BOX_Y + 1)
    return (b"".join(vram_tile(game, t) for t in SHOWN_TILES),
            [attr(game, BOX_X + x, BOX_Y + y) for y in (1, 2) for x in range(1, 9)],
            pal, game.read("wBGPals1", 64)[pal * 8:pal * 8 + 8])


@pytest.mark.parametrize("entry", [1, 5], ids=["pokemon", "options"])
def test_box_is_whole_when_a_submenu_fades_back(town_state, entry):
    # regression: closing a submenu faded the start menu back in with the font's
    # glyphs in the box's (and version label's) slots and the map's colors on
    # the mini, until the menu asked for input again
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, 23)
        game.press("start", 2, 60)
        settled = box_state(game)
        assert settled[2] != 7
        move_to_start_entry(game, entry)
        game.press("a", 2, 150)
        fading = []
        game.gb.hook_register(*game.symbol("FadeInPalettes_EnableDynNoApply"),
                              lambda _: fading.append(box_state(game)), None)
        for _ in range(3):  # Options may need more than one B to leave
            if fading:
                break
            game.press("b", 2, 120)
        assert fading
        assert fading[0] == settled
        game.tick(60)
        assert box_state(game) == settled


@pytest.mark.parametrize("tracker", [False, True], ids=["no-tracker", "tracker"])
@pytest.mark.parametrize("entry", [0, 1, 5], ids=["pokedex", "pokemon", "options"])
def test_borrowed_colors_fade_in_with_the_rest(town_state, entry, tracker):
    # regression: closing a submenu showed the day and weather badges (and the
    # mini) in their colors on the white screen, before the rest faded in
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        if tracker:
            game.write("wModSlots", bytes((TRACKER, 0, 0)))
            set_chain(game, MAGIKARP, 23)
        game.press("start", 2, 60)
        move_to_start_entry(game, entry)
        game.press("a", 2, 150)
        fading = []
        game.gb.hook_register(*game.symbol("FadeInPalettes_EnableDynNoApply"),
                              lambda _: fading.append((game.read("wBGPals2", 64),
                                                       game.read("wBGPals1", 64))), None)
        for _ in range(3):  # Options may need more than one B to leave
            if fading:
                break
            game.press("b", 2, 120)
        assert fading
        live, target = fading[0]
        assert live == b"\xff" * 64  # all still white
        assert target[7 * 8 + 2:7 * 8 + 6] != b"\xff" * 4  # the badges' colors
        game.tick(60)
        assert game.read("wBGPals2", 64) == game.read("wBGPals1", 64)


KEPT_TILES = range(BAR_TILE, BAR_TILE + 18)  # START_MENU_KEPT_TILE(S)


@pytest.mark.parametrize("tracker", [False, True], ids=["no-tracker", "tracker"])
@pytest.mark.parametrize("entry", [1, 5], ids=["pokemon", "options"])
def test_submenus_get_the_borrowed_font_slots_back(town_state, entry, tracker):
    # regression: a submenu printed "<%>" (behind the version label) as ".1"
    with Game() as game:
        game.load_state(town_state)
        if tracker:
            game.write("wModSlots", bytes((TRACKER, 0, 0)))
            set_chain(game, MAGIKARP, 23)
        rom = game.read("Font", (KEPT_TILES.stop - 0x80) * 8)  # 1bpp
        font = [bytes(x for b in rom[(t - 0x80) * 8:(t - 0x7F) * 8] for x in (b, b))
                for t in KEPT_TILES]
        game.press("start", 2, 60)
        assert vram_tile(game, VERSION_TILE + VERSION_WIDTH - 1) != font[VERSION_TILE + VERSION_WIDTH - 1 - BAR_TILE]
        move_to_start_entry(game, entry)
        game.press("a", 2, 150)
        # the party menu loads its own "<⁂>" (and beyond)
        kept = KEPT_TILES if entry == 5 else range(BAR_TILE, SHINY_TILE)
        assert [vram_tile(game, t) for t in kept] == font[:len(kept)]


@pytest.mark.parametrize("tracker", [False, True], ids=["no-tracker", "tracker"])
def test_start_menu_shows_the_sort_hint(town_state, tracker):
    # "<se><le><ct>:Sort" on the left of the bottom border, its SELECT glyphs
    # copied to slots the bar and "◀" don't draw over, the version label kept
    with Game() as game:
        game.load_state(town_state)
        if tracker:
            game.write("wModSlots", bytes((TRACKER, 0, 0)))
            set_chain(game, MAGIKARP, 23)
        rom = game.read("Font", (FONT_SE + 3 - 0x80) * 8)
        glyphs = [bytes(x for b in rom[(t - 0x80) * 8:(t - 0x7F) * 8] for x in (b, b))
                  for t in range(FONT_SE, FONT_SE + 3)]
        game.press("start", 2, 60)
        y = 17
        assert [at(game, 1 + i, y) for i in range(8)] == \
            [SELECT_TILE, SELECT_TILE + 1, SELECT_TILE + 2,
             0x9C, 0x92, 0xAE, 0xB1, 0xB3]  # ":Sort"
        assert [vram_tile(game, SELECT_TILE + i) for i in range(3)] == glyphs
        assert [at(game, SCREEN_WIDTH - 2 - VERSION_WIDTH + i, y) for i in range(VERSION_WIDTH)] == \
            [VERSION_TILE + i for i in range(VERSION_WIDTH)]
        assert at(game, 9, y) == at(game, 18, y)  # border between the two


def test_start_menu_box_shows_max_and_a_full_bar(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        set_chain(game, MAGIKARP, MAX_CHAIN)
        game.press("start", 2, 60)
        assert [at(game, BOX_X + 4 + i, BOX_Y + 1) for i in range(3)] == [0x8C, 0xA0, 0xB7]  # "Max"
        assert bar_fill(game) == BAR_WIDTH * 8 - 2  # all but the outline's ends


def test_start_menu_box_without_a_chain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((TRACKER, 0, 0)))
        game.press("start", 2, 60)
        assert at(game, BOX_X + 4, BOX_Y + 1) == TIMES
        assert at(game, BOX_X + 5, BOX_Y + 1) == DIGIT_0
        assert at(game, BOX_X + 1, BOX_Y + 1) != ICON_TILE
        assert bar_fill(game) == 0


def test_no_box_unequipped(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModsOwned", bytes((1 << MOD_DEX_TRACKER, 0, 0, 0)))
        set_chain(game, MAGIKARP, 23)
        game.press("start", 2, 60)
        assert at(game, BOX_X + 4, BOX_Y + 2) != BAR_TILE
        assert at(game, BOX_X + 4, BOX_Y + 1) != TIMES
