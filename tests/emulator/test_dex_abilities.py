"""Pokédex INFO page: Purple-summary-style paged 4-ability bottom panel."""

from harness import SPECIES, Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_evo_page import DEXSTATE_UPDATE_DEX_ENTRY_SCR, dex_order, fill_dex
from test_dex_options import STARTMENUITEM_POKEDEX, select_start_menu_item

SCREEN_WIDTH = 20
SPACE = 0x7F
ARROW = 0xED  # "▶"
DIVIDER = 0x55
DIGIT_0 = 0xF6
PAL_ABILITY_SEL = 5  # PAL_DEXENTRY_ABILITY_SEL


def open_dex_entry(game, name):
    fill_dex(game)
    game.press("start", 2, 40)
    select_start_menu_item(game, STARTMENUITEM_POKEDEX)
    game.press("a", 2, 120)
    position = dex_order(game).index(SPECIES[name])
    game.write_raw("wDexListingScrollOffset", position.to_bytes(2, "little"))
    game.write_raw("wDexListingCursor", b"\0")
    game.press("a", 2, 90)
    assert game.read("wJumptableIndex")[0] == DEXSTATE_UPDATE_DEX_ENTRY_SCR
    assert game.read_species("wTempSpecies") == SPECIES[name]


def tilemap_row(game, y):
    addr = game.symbol("wTilemap")[1] + y * SCREEN_WIDTH
    return bytes(game.gb.memory[addr:addr + SCREEN_WIDTH])


def attr_row(game, y):
    addr = game.symbol("wAttrmap")[1] + y * SCREEN_WIDTH
    return bytes(game.gb.memory[addr:addr + SCREEN_WIDTH])


def patch_species_abilities(game, species_idx, abilities):
    bank, base = game.symbol("SpeciesAbilities")
    off = base + species_idx * 8
    padded = (list(abilities) + [0, 0, 0, 0])[:4]
    game.gb.memory[bank, off:off + 8] = [0x01, 0x00, *padded, 0, 0]


def test_dex_info_shows_two_abilities_and_cycles(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Tyranitar has 2 abilities (Sand Stream + No Guard)
        open_dex_entry(game, "TYRANITAR")

        # Initial: Ability 1 selected on row 9 with purple highlight (pal 5),
        # Ability 2 unselected on row 10, divider + "1/2" on row 11,
        # 3-line description on rows 12-14, "[A] Next" on row 15.
        assert tilemap_row(game, 9)[1] == ARROW
        assert tilemap_row(game, 10)[1] == SPACE and tilemap_row(game, 10)[2] != SPACE
        r11 = tilemap_row(game, 11)
        assert r11[1] == DIVIDER and r11[16] == DIGIT_0 + 1 and r11[18] == DIGIT_0 + 2
        assert tilemap_row(game, 12)[1] != SPACE
        assert tilemap_row(game, 14)[1] != SPACE
        assert tilemap_row(game, 15)[11] != SPACE  # "[A] Next"
        assert attr_row(game, 9)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((0,)) * 18

        # Press A: cycles to Ability 2 on row 10
        desc1 = tilemap_row(game, 12)
        game.press("a", 2, 30)
        assert tilemap_row(game, 9)[1] == SPACE and tilemap_row(game, 9)[2] != SPACE
        assert tilemap_row(game, 10)[1] == ARROW
        assert tilemap_row(game, 11)[16] == DIGIT_0 + 2
        assert tilemap_row(game, 12) != desc1
        assert attr_row(game, 9)[1:19] == bytes((0,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18

        # Toggling Shiny (SELECT) preserves the purple highlight on row 10
        game.press("select", 2, 30)
        assert attr_row(game, 9)[1:19] == bytes((0,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18

        # Switching to STAT clears the purple highlight from rows 9-10
        game.press("right", 2, 10)
        game.press("a", 2, 30)
        assert attr_row(game, 9)[1:19] == bytes((0,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((0,)) * 18

        # Returning to INFO resets back to Ability 1 (1/2)
        game.press("left", 2, 10)
        game.press("a", 2, 30)
        assert tilemap_row(game, 9)[1] == ARROW
        assert tilemap_row(game, 11)[16] == DIGIT_0 + 1
        assert attr_row(game, 9)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((0,)) * 18


def test_dex_info_pages_four_abilities(town_state):
    with Game() as game:
        game.load_state(town_state)
        patch_species_abilities(game, SPECIES["TYRANITAR"], [1, 2, 3, 4])
        open_dex_entry(game, "TYRANITAR")

        seen_descs = []
        for idx in range(4):
            r11 = tilemap_row(game, 11)
            assert r11[16] == DIGIT_0 + idx + 1 and r11[18] == DIGIT_0 + 4
            sel_row = 9 + (idx & 1)
            other_row = 10 - (idx & 1)
            assert tilemap_row(game, sel_row)[1] == ARROW
            assert tilemap_row(game, other_row)[1] == SPACE
            assert tilemap_row(game, other_row)[2] != SPACE
            assert attr_row(game, sel_row)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18
            assert attr_row(game, other_row)[1:19] == bytes((0,)) * 18
            seen_descs.append(tilemap_row(game, 12))
            game.press("a", 2, 30)

        assert len(set(seen_descs)) == 4
        # Wraps back to 1/4 after 4th press
        assert tilemap_row(game, 11)[16] == DIGIT_0 + 1
        assert attr_row(game, 9)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18


def test_dex_info_zero_and_one_ability(town_state):
    with Game() as game:
        game.load_state(town_state)
        # 0 abilities: "None", no ▶, no purple highlight, no X/N, no [A] Next
        patch_species_abilities(game, SPECIES["TYRANITAR"], [])
        open_dex_entry(game, "TYRANITAR")
        assert tilemap_row(game, 9)[1] != ARROW and tilemap_row(game, 9)[1] != SPACE
        assert tilemap_row(game, 10)[1:19] == bytes((SPACE,)) * 18
        assert tilemap_row(game, 11)[1:19] == bytes((DIVIDER,)) * 18
        assert tilemap_row(game, 15)[1:19] == bytes((SPACE,)) * 18
        assert attr_row(game, 9)[1:19] == bytes((0,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((0,)) * 18

    with Game() as game:
        game.load_state(town_state)
        # 1 ability: ▶ + purple highlight on row 9, blank row 10, no X/N, no [A] Next
        patch_species_abilities(game, SPECIES["TYRANITAR"], [30])
        open_dex_entry(game, "TYRANITAR")
        assert tilemap_row(game, 9)[1] == ARROW
        assert tilemap_row(game, 10)[1:19] == bytes((SPACE,)) * 18
        assert tilemap_row(game, 11)[1:19] == bytes((DIVIDER,)) * 18
        assert tilemap_row(game, 15)[1:19] == bytes((SPACE,)) * 18
        assert attr_row(game, 9)[1:19] == bytes((PAL_ABILITY_SEL,)) * 18
        assert attr_row(game, 10)[1:19] == bytes((0,)) * 18
