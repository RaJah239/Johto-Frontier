"""DV colour variation (engine/gfx/vary_colors.asm): GetMonNormalOrShinyPalettePointer
returns the normal or shiny colours nudged by the DVs, in wMonPalBuffer.
Light red/green/blue follow Atk/Def/Spe, dark red/green/blue Spc/HP/(Atk xor Spc).
Smeargle's dark colour is a paint picked by Atk and Def; eggs are not varied;
the "#mon Colors" option (wOptions3 NO_COLOR_VARY) turns it off."""

import random

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_battle import town_state  # noqa: F401 (fixture)
from test_follower_palette import load_follower, set_daytime_untinted
from test_start_menu_daytime import move_to_entry

EGG = 0xFFFE  # its reserved index
OPTIONS_ENTRY = 5  # STARTMENUITEM_OPTION
MON_COLORS_ROW = 11  # below Battle Tint in the Options menu
SHINY_MASK = 0x80
NO_COLOR_VARY = 1 << 6
D_RIGHT = 0x10
PAL_ENTRY = 8  # 2 colours normal + 2 colours shiny


def vary_channel(channel, dv):
    if dv == 0b0010:
        value = channel + 4
    elif dv == 0b1000:
        value = channel - 4
    else:
        value = channel + (dv & 3) - (dv >> 2)
    if value < 0:
        return value + 5
    if value > 31:
        return value - 5
    return value


def vary_color(color, r_dv, g_dv, b_dv):
    r, g, b = color & 31, color >> 5 & 31, color >> 10 & 31
    return (vary_channel(r, r_dv) | vary_channel(g, g_dv) << 5
            | vary_channel(b, b_dv) << 10 | color & 0x8000)


def words(data):
    return tuple(data[i] | data[i + 1] << 8 for i in range(0, len(data), 2))


def rom_colors(game, species, shiny):
    bank, table = game.symbol("PokemonPalettes")
    start = table + PAL_ENTRY * species + (4 if shiny else 0)
    return words(bytes(game.gb.memory[bank, start:start + 4]))


def paint_colors(game):
    bank, address = game.symbol("SmearglePaintColors")
    return words(bytes(game.gb.memory[bank, address:address + 32]))


def expected(game, species, dvs, base):
    light, dark = base
    atk, def_ = dvs[0] >> 4, dvs[0] & 15
    spe, spc = dvs[1] >> 4, dvs[1] & 15
    hp = (atk & 1) << 3 | (def_ & 1) << 2 | (spe & 1) << 1 | spc & 1
    if species == SPECIES["SMEARGLE"]:
        dark = paint_colors(game)[(atk & 3) << 2 | def_ & 3]
    else:
        light = vary_color(light, atk, def_, spe)
    return light, vary_color(dark, spc, hp, atk ^ spc)


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def set_option(game, off):
    options = game.read("wOptions3")[0] & ~NO_COLOR_VARY
    game.write("wOptions3", bytes((options | (NO_COLOR_VARY if off else 0),)))


def mon_colors(game, species, dvs, form=0):
    _, dv_address = game.symbol("wTempMonDVs")
    regs = game.call("GetMonNormalOrShinyPalettePointer", A=game.mon_id(species),
                     B=dv_address >> 8, C=dv_address & 0xFF, D=0x56, E=0x78,
                     raw_writes={"wTempMonUnownForm": bytes((form,)),
                                 "wTempMonDVs": bytes(dvs)},
                     reads=[("wMonPalBuffer", 4)])
    assert regs["HL"] == game.symbol("wMonPalBuffer")[1]
    assert (regs["B"] << 8 | regs["C"], regs["D"], regs["E"]) == (dv_address, 0x56, 0x78)
    return words(regs["wMonPalBuffer"])


def dv_cases():
    rng = random.Random(239)
    return [bytes((rng.randrange(256), rng.randrange(256))) for _ in range(12)]


def test_default_options_have_color_variation_on(game):
    bank, address = game.symbol("DefaultOptions")
    _, options = game.symbol("wOptions")
    _, options3 = game.symbol("wOptions3")
    assert game.gb.memory[bank, address + options3 - options] & NO_COLOR_VARY == 0


def test_channel_rule_matches_model(game):
    # Every DV nibble on every channel, through the light red of a plain colour.
    set_option(game, off=False)
    species = SPECIES["PIKACHU"]
    light, dark = rom_colors(game, species, False)
    for atk in range(16):
        colors = mon_colors(game, species, (atk << 4, 0))
        assert colors == expected(game, species, (atk << 4, 0), (light, dark)), atk


@pytest.mark.parametrize("name", ["BULBASAUR", "PIKACHU", "GENGAR", "TYRANITAR", "UNOWN"])
@pytest.mark.parametrize("shiny", [False, True])
def test_colors_are_varied_by_dvs(game, name, shiny):
    set_option(game, off=False)
    species = SPECIES[name]
    base = rom_colors(game, species, shiny)
    seen = set()
    for dvs in dv_cases():
        colors = mon_colors(game, species, dvs, SHINY_MASK if shiny else 0)
        assert colors == expected(game, species, dvs, base), dvs.hex()
        seen.add(colors)
    assert len(seen) > 1


def test_smeargle_dark_color_is_a_paint(game):
    set_option(game, off=False)
    species = SPECIES["SMEARGLE"]
    paints = set()
    for shiny in (False, True):
        base = rom_colors(game, species, shiny)
        for atk in range(4):
            for def_ in range(4):
                dvs = (atk << 4 | def_, 0x55)  # Spc 5 and HP 15: dark red/green unvaried
                colors = mon_colors(game, species, dvs, SHINY_MASK if shiny else 0)
                assert colors == expected(game, species, dvs, base)
                assert colors[0] == base[0]  # the body colour stays
                paints.add(colors[1])
    assert len(paints) == 16


@pytest.mark.parametrize("shiny", [False, True])
def test_egg_keeps_its_colors(game, shiny):
    set_option(game, off=False)
    for dvs in dv_cases():
        assert mon_colors(game, EGG, dvs, SHINY_MASK if shiny else 0) == \
            rom_colors(game, -2, shiny)  # EGG's entry is above the table


@pytest.mark.parametrize("shiny", [False, True])
def test_option_off_gives_species_colors(game, shiny):
    set_option(game, off=True)
    try:
        for name in ("PIKACHU", "SMEARGLE"):
            species = SPECIES[name]
            for dvs in dv_cases():
                assert mon_colors(game, species, dvs, SHINY_MASK if shiny else 0) == \
                    rom_colors(game, species, shiny)
    finally:
        set_option(game, off=False)


def test_variation_applies_to_palette_overrides(game):
    set_option(game, off=False)
    species = SPECIES["PIKACHU"]
    normal = (0x1234 & 0x7FFF, 0x0421)
    shiny = (0x7C1F, 0x03E0)
    entry = bytes((species & 0xFF, (species >> 8) << 2)) + bytes(
        b for color in normal + shiny for b in (color & 0xFF, color >> 8))
    saved_count = game.read("wMonPalOverrideCount")
    saved_entry = game.read("wMonPalOverrideEntries", len(entry))
    game.write("wMonPalOverrideCount", b"\x01")
    game.write("wMonPalOverrideEntries", entry)
    try:
        dvs = bytes((0x37, 0xC9))
        assert mon_colors(game, species, dvs) == expected(game, species, dvs, normal)
        assert mon_colors(game, species, dvs, SHINY_MASK) == \
            expected(game, species, dvs, shiny)
    finally:
        game.write("wMonPalOverrideCount", saved_count)
        game.write("wMonPalOverrideEntries", saved_entry)


def test_mini_palette_uses_varied_colors(game):
    set_option(game, off=False)
    species = SPECIES["CHARMANDER"]
    dvs = bytes((0x9E, 0x3B))
    _, dv_address = game.symbol("wTempMonDVs")
    regs = game.call("LoadMiniPalette", A=game.mon_id(species),
                     B=dv_address >> 8, C=dv_address & 0xFF, E=3,
                     raw_writes={"wTempMonUnownForm": b"\x00", "wTempMonDVs": dvs},
                     reads=[("wOBPals1", 64)])
    pal = words(regs["wOBPals1"][3 * 8:4 * 8])
    assert pal[1:3] == expected(game, species, dvs, rom_colors(game, species, False))


def test_option_toggles_on_left_or_right(game):
    set_option(game, off=False)
    game.call("Options_MonColors", raw_writes={"hJoyPressed": bytes((D_RIGHT,))})
    assert game.read("wOptions3")[0] & NO_COLOR_VARY
    game.call("Options_MonColors", raw_writes={"hJoyPressed": bytes((D_RIGHT,))})
    assert game.read("wOptions3")[0] & NO_COLOR_VARY == 0


def test_option_is_listed_below_battle_tint(game):
    bank, table = game.symbol("GetOptionPointer.Pointers")
    pointers = words(bytes(game.gb.memory[bank, table:table + 2 * 42]))
    tint = pointers.index(game.symbol("Options_BattleTint")[1])
    assert pointers[tint + 1] == game.symbol("Options_MonColors")[1]


def follower_slot_colors(game, slot):
    return words(game.read("wOBPals1", 64)[slot * 8:slot * 8 + 8])


def test_follower_refreshes_when_the_option_is_toggled(town_state):
    # Through the Start menu's Options: leaving it rebuilds the follower's
    # palette (RefreshSprites -> LoadPartyFollower) with the new setting.
    with Game() as game:
        game.load_state(town_state)
        set_option(game, off=False)
        set_daytime_untinted(game)
        party_slot = game.read("wSelectedFollower")[0]
        assert party_slot and game.read("wFollowerPalette")[0] < 8
        dvs = bytes((0x9E, 0x3B))
        bank, form = game.symbol("wPartyMon1UnownForm")
        stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
        start = form + stride * (party_slot - 1)
        game.gb.memory[bank, start:start + 3] = b"\x00" + dvs
        species = game.read("wFollowerSpecies")[0]
        plain = rom_colors(game, species, False)
        varied = expected(game, species, dvs, plain)
        assert varied != plain
        # The slot still has the colours from before the DVs were written.
        assert follower_slot_colors(game, game.read("wFollowerPalette")[0])[2:] != varied
        for want_off, want in ((True, plain), (False, varied)):
            game.press("start", 2, 60)
            move_to_entry(game, OPTIONS_ENTRY)
            game.press("a", 2, 150)
            assert game.read("wJumptableIndex")[0] == 0  # Options opened at the top
            for _ in range(2 * MON_COLORS_ROW):
                if game.read("wJumptableIndex")[0] == MON_COLORS_ROW:
                    break
                game.press("down", 2, 12)
            assert game.read("wJumptableIndex")[0] == MON_COLORS_ROW
            for _ in range(4):  # a short press can fall between the menu's polls
                if bool(game.read("wOptions3")[0] & NO_COLOR_VARY) == want_off:
                    break
                game.press("right", 4, 12)
            assert bool(game.read("wOptions3")[0] & NO_COLOR_VARY) == want_off
            game.press("b", 2, 150)  # back to the start menu
            game.press("b", 2, 60)  # back to the map
            slot = game.read("wFollowerPalette")[0]
            assert follower_slot_colors(game, slot)[2:] == want, want_off


def test_follower_uses_varied_colors():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        set_daytime_untinted(game)
        dvs = bytes((0x9E, 0x3B))
        species, slot, _, colors = load_follower(game, 1, dvs)
        assert colors is not None, slot
        assert colors[2:] == expected(game, species, dvs, rom_colors(game, species, False))
