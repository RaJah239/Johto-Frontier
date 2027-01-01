"""Mods: the start menu entry (above Exit, shown once a mod is owned), the scrolling
start menu it makes necessary, equipping through the real menus, the Healer Charm
and Ambrosia."""

import pytest

from battle_setup import queue_script, start_wild_battle, MENU_PRESS_FRAMES
from harness import MOVES, SPECIES, ROM, ROOT, Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"

STARTMENUITEM_SAVE = 4
STARTMENUITEM_OPTION = 5
STARTMENUITEM_EXIT = 6
STARTMENUITEM_MODS = 11
STARTMENUITEM_QUESTS = 12
STARTMENUITEM_MERITS = 13
MOD_HEALER_CHARM = 0
MOD_SHINY_CHARM = 1
MOD_DEX_TRACKER = 2
MOD_AMBROSIA = 3
MOD_NOMAD_SIGIL = 4
MOD_SMOKE_BALL = 5
MOD_POWER_BELT = 6
MOD_ANGLER_PRO = 7
MOD_PICKUP_LOOT = 8
MOD_DEX_LOCK = 9
MOD_TREE_SHAKER = 10
MOD_ROCK_BREAKER = 11
MOD_AMULET_COIN = 12
MOD_FRENZY_MUSK = 13
SCREEN_WIDTH = 20
SCREEN_HEIGHT = 18
START_MENU_COL1_CURSOR_X = 1
START_MENU_COL2_CURSOR_X = 10


def every_entry(game):
    """Pokedex and Pokegear too: with a mod, 11 entries in a 6-row drawer."""
    game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | 1,)))  # Pokedex
    game.write("wPokegearFlags", bytes((game.read("wPokegearFlags")[0] | 0x80,)))


def own_mods(game, bits=1):
    game.write("wModsOwned", bits.to_bytes(4, "little"))


def visible_entries(game):
    items = game.read("wMenuItemsList", 16)
    return list(items[1:1 + items[0]])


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


def tile(game, x, y):
    return game.read("wTilemap", SCREEN_WIDTH * 18)[y * SCREEN_WIDTH + x]


def open_start_menu(game):
    game.press("start", 2, 60)


def test_mods_hidden_until_a_mod_is_owned(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        open_start_menu(game)
        assert STARTMENUITEM_MODS not in visible_entries(game)
        assert len(visible_entries(game)) == 10


def test_mods_sits_in_the_drawer_without_scrolling(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        open_start_menu(game)
        entries = visible_entries(game)
        assert len(entries) == 11
        assert entries[-6:] == [
            STARTMENUITEM_QUESTS, STARTMENUITEM_MODS, STARTMENUITEM_MERITS,
            STARTMENUITEM_SAVE, STARTMENUITEM_OPTION, STARTMENUITEM_EXIT,
        ]
        assert game.read("wMenuBorderTopCoord")[0] == 10
        assert game.read("wMenuBorderBottomCoord")[0] == SCREEN_HEIGHT - 1

        # 4-way wrap on the 6-row grid: down 6 wraps back to row 1, up wraps to row 6
        for _ in range(6):
            game.press("down", 2, 12)
        assert game.read("wMenuCursorPosition")[0] == 1
        game.press("up", 2, 12)
        assert game.read("wMenuCursorPosition")[0] == 11  # Exit (lone bottom-left)
        game.press("right", 2, 12)
        assert game.read("wMenuCursorPosition")[0] == 11  # no bottom-right entry


def test_contest_menu_fits_all_entries_below_top_hud(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        # the contest timer, started now with 20 minutes left: Pack hidden, Save
        # becomes Quit, 9 entries in 5 rows at bottom
        now = [game.read("wCurDay")[0]] + [game.gb.memory[game.symbol(name)[1]]
                                            for name in ("hHours", "hMinutes", "hSeconds")]
        game.write("wBugContestStartTime", bytes(now))
        game.write("wBugContestMinsRemaining", bytes((20, 0)))
        game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | 0x04,)))
        open_start_menu(game)
        assert len(visible_entries(game)) == 10
        assert game.read("wMenuBorderTopCoord")[0] == 11
        assert game.read("wMenuBorderBottomCoord")[0] == SCREEN_HEIGHT - 1


def test_equip_and_remove_the_healer_charm_through_the_menus(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        open_start_menu(game)
        move_to_start_entry(game, STARTMENUITEM_MODS)
        assert visible_entries(game)[game.read("wMenuCursorPosition")[0] - 1] == STARTMENUITEM_MODS
        game.press("a", 2, 90)  # Mods: the slots screen
        game.press("a", 2, 90)  # slot 1: the mod list
        game.press("a", 2, 30)  # Healer Charm
        game.press("a", 2, 60)  # Equip
        assert game.read("wModSlots", 4) == bytes((MOD_HEALER_CHARM + 1, 0, 0, 0))

        game.press("a", 2, 90)  # slot 1 again
        game.press("a", 2, 30)  # Healer Charm
        game.press("a", 2, 60)  # Remove
        assert game.read("wModSlots", 4) == bytes(4)

        # back out: the start menu reopens on Mods
        game.press("b", 2, 90)
        assert len(visible_entries(game)) == 11
        assert visible_entries(game)[game.read("wMenuCursorPosition")[0] - 1] == STARTMENUITEM_MODS


MODS_PIP_EQUIPPED, MODS_PIP_EMPTY, MODS_BAR_TILE = 0x78, 0x79, 0x7A
MODS_PIPS_X = 15


def open_mod_list(game, slot):
    open_start_menu(game)
    move_to_start_entry(game, STARTMENUITEM_MODS)
    game.press("a", 2, 90)  # Mods: the slots screen
    for _ in range(slot):
        game.press("down", 2, 12)
    game.press("a", 2, 90)  # the mod list


def pips(game):
    return list(game.read("wTilemap", SCREEN_WIDTH)[MODS_PIPS_X:SCREEN_WIDTH])


def test_every_slot_is_open_without_badges(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wJohtoBadges", b"\x00\x00")
        every_entry(game)
        own_mods(game)
        open_mod_list(game, 3)  # slot 4
        assert pips(game) == [MODS_PIP_EMPTY] * 4 + [MODS_BAR_TILE]
        game.press("a", 2, 30)  # Healer Charm
        game.press("a", 2, 60)  # Equip
        assert game.read("wModSlots", 4) == bytes((0, 0, 0, MOD_HEALER_CHARM + 1))

        # equipping it in slot 3 takes it out of slot 4
        game.press("up", 2, 12)
        game.press("a", 2, 90)
        game.press("a", 2, 30)
        game.press("a", 2, 60)
        assert game.read("wModSlots", 4) == bytes((0, 0, MOD_HEALER_CHARM + 1, 0))


def test_mod_list_shows_a_pip_per_slot(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        game.write("wModSlots", bytes((MOD_HEALER_CHARM + 1, 0, 0, 0)))
        open_mod_list(game, 1)
        assert pips(game) == [MODS_PIP_EQUIPPED, MODS_PIP_EMPTY, MODS_PIP_EMPTY,
                              MODS_PIP_EMPTY, MODS_BAR_TILE]


def test_equip_the_shiny_charm_beside_the_healer_charm(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_HEALER_CHARM | 1 << MOD_SHINY_CHARM)
        game.write("wModSlots", bytes((MOD_HEALER_CHARM + 1, 0, 0, 0)))
        open_mod_list(game, 1)  # slot 2
        assert list(game.read("wModsList", 3)) == [MOD_HEALER_CHARM, MOD_SHINY_CHARM, 0xFF]
        game.press("down", 2, 30)  # Shiny Charm
        game.press("a", 2, 30)
        game.press("a", 2, 60)  # Equip
        assert game.read("wModSlots", 4) == bytes((MOD_HEALER_CHARM + 1, MOD_SHINY_CHARM + 1, 0, 0))


CURSOR_SOLID, CURSOR_HOLLOW = 0xED, 0xEC


def cursor_darkness(game, cx, cy):
    """Dark pixels in the start menu cursor's cell at (cx, cy), as shown."""
    game.gb.tick(1, True)
    image = game.gb.screen.image.convert("L")
    left, top = cx * 8, cy * 8
    return sum(image.getpixel((x, y)) < 100
               for x in range(left, left + 8) for y in range(top, top + 8))


def test_start_menu_cursor_fades_back_in_solid(town_state):
    """Regression: leaving the mods menu, the start menu came back with the hollow
    cursor, which then blinked off for a few frames before turning solid."""
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        open_mod_list(game, 0)
        game.press("a", 2, 30)  # Healer Charm
        game.press("a", 2, 90)  # Equip
        # Mods is index 6 (row 3, col 0 -> x=1, y=10+1+3=14)
        cx, cy = START_MENU_COL1_CURSOR_X, 14
        game.press("b", 2, 0)  # back to the start menu
        darkness = []
        for _ in range(60):
            darkness.append(cursor_darkness(game, cx, cy))
            tiles = game.read("wTilemap", SCREEN_WIDTH * 18)
            assert CURSOR_HOLLOW not in tiles[START_MENU_COL1_CURSOR_X::SCREEN_WIDTH]
            assert CURSOR_HOLLOW not in tiles[START_MENU_COL2_CURSOR_X::SCREEN_WIDTH]
        # it only darkens as the menu fades in: it never goes blank once shown
        assert darkness == sorted(darkness), darkness
        assert tile(game, cx, cy) == CURSOR_SOLID


MODS_ICON_TILE = 0x40  # vTiles2 ($9000): 9 tiles per slot


def test_slot_icons_have_no_corner_pixels(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        # the menus never equip one mod twice: this fills every slot at once
        game.write("wModSlots", bytes((MOD_HEALER_CHARM + 1,) * 4))
        open_start_menu(game)
        move_to_start_entry(game, STARTMENUITEM_MODS)
        game.press("a", 2, 90)  # Mods: the slots screen
        assert game.gb.memory[0xFF4F] & 1 == 0  # VRAM bank 0
        for slot in range(4):
            base = 0x9000 + (MODS_ICON_TILE + slot * 9) * 16
            icon = bytes(game.gb.memory[base:base + 9 * 16])
            assert any(icon), slot

            def row(tile, y):
                return icon[tile * 16 + y * 2], icon[tile * 16 + y * 2 + 1]

            corners = (
                (row(0, 0), 0x80),  # top left
                (row(2, 0), 0x01),  # top right
                (row(6, 7), 0x80),  # bottom left
                (row(8, 7), 0x01),  # bottom right
            )
            for (lo, hi), bit in corners:
                assert not (lo | hi) & bit, (slot, bit)


# each mod's own icon (gfx/mods/) and colours 1 and 2 (data/items/mod_icons.asm)
MOD_ICONS = (
    ("healer_charm", ((20, 25, 23), (16, 12, 21))),  # MOD_HEALER_CHARM
    ("shiny_charm", ((30, 26, 8), (26, 6, 10))),     # MOD_SHINY_CHARM
    ("dex_tracker", ((14, 28, 16), (4, 14, 8))),     # MOD_DEX_TRACKER
    ("ambrosia", ((31, 26, 10), (26, 16, 2))),       # MOD_AMBROSIA
    ("nomad_sigil", ((28, 20, 8), (14, 8, 24))),     # MOD_NOMAD_SIGIL
    ("smoke_ball", ((24, 18, 26), (18, 12, 20))),    # MOD_SMOKE_BALL
    ("power_belt", ((31, 18, 6), (22, 6, 6))),       # MOD_POWER_BELT
    ("angler_pro", ((14, 24, 30), (28, 6, 6))),      # MOD_ANGLER_PRO
    ("pickup_loot", ((30, 24, 10), (20, 12, 4))),    # MOD_PICKUP_LOOT
    ("dex_lock", ((28, 24, 14), (26, 6, 8))),        # MOD_DEX_LOCK
    ("tree_shaker", ((12, 26, 8), (20, 12, 4))),     # MOD_TREE_SHAKER
    ("rock_breaker", ((22, 20, 16), (12, 10, 8))),   # MOD_ROCK_BREAKER
    ("amulet_coin", ((31, 30, 6), (30, 22, 6))),     # MOD_AMULET_COIN
    ("frenzy_musk", ((31, 20, 8), (24, 4, 8))),      # MOD_FRENZY_MUSK
)
PAL_MODS_SLOT1 = 1


def rgb(r, g, b):
    return (r | g << 5 | b << 10).to_bytes(2, "little")


def test_slot_icons_are_the_mods_own_graphics(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_HEALER_CHARM | 1 << MOD_SHINY_CHARM
                 | 1 << MOD_DEX_TRACKER | 1 << MOD_AMBROSIA)
        # the second entry checks the table's stride; all 4 slots fit on screen
        game.write("wModSlots", bytes((MOD_SHINY_CHARM + 1, MOD_HEALER_CHARM + 1,
                                       MOD_DEX_TRACKER + 1, MOD_AMBROSIA + 1)))
        check_slot_icons(game, (MOD_SHINY_CHARM, MOD_HEALER_CHARM,
                                MOD_DEX_TRACKER, MOD_AMBROSIA))
        # slot 4's bottom icon row (row 12) sits right above the shared divider (row 13)
        assert tile(game, 2, 12) == MODS_ICON_TILE + 3 * 9 + 6
        assert tile(game, 0, 13) == tile(game, 0, 0)  # top-left corner of the description box


def test_empty_slots_keep_background_palette(town_state):
    """Regression: empty slots (notably slot 4, BG palette 4 from SCGB_DIPLOMA)
    must keep PAL_BG_TEXT so no coloured 3x3 square shows when unequipped."""
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game)
        game.write("wModSlots", bytes(4))
        open_start_menu(game)
        move_to_start_entry(game, STARTMENUITEM_MODS)
        game.press("a", 2, 90)  # Mods: the slots screen
        attrs = game.read("wAttrmap", SCREEN_WIDTH * SCREEN_HEIGHT)
        game.gb.tick(1, True)
        image = game.gb.screen.image.convert("RGB")
        bg = image.getpixel((1 * 8, 1 * 8))
        for slot in range(4):
            top = 1 + slot * 3
            for dy in range(3):
                for dx in range(3):
                    assert attrs[(top + dy) * SCREEN_WIDTH + 2 + dx] == 7, (slot, dx, dy)
            for py in range(top * 8, (top + 3) * 8):
                for px in range(2 * 8, 5 * 8):
                    assert image.getpixel((px, py)) == bg, (slot, px, py)


def test_ambrosia_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_AMBROSIA)
        game.write("wModSlots", bytes((0, MOD_AMBROSIA + 1, 0)))
        check_slot_icons(game, (None, MOD_AMBROSIA, None))


def test_nomad_sigil_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_NOMAD_SIGIL)
        game.write("wModSlots", bytes((0, 0, MOD_NOMAD_SIGIL + 1)))
        check_slot_icons(game, (None, None, MOD_NOMAD_SIGIL))


def test_smoke_ball_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_SMOKE_BALL)
        game.write("wModSlots", bytes((MOD_SMOKE_BALL + 1, 0, 0)))
        check_slot_icons(game, (MOD_SMOKE_BALL, None, None))


def test_power_belt_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_POWER_BELT)
        game.write("wModSlots", bytes((0, MOD_POWER_BELT + 1, 0)))
        check_slot_icons(game, (None, MOD_POWER_BELT, None))


def test_angler_pro_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_ANGLER_PRO)
        game.write("wModSlots", bytes((0, 0, MOD_ANGLER_PRO + 1)))
        check_slot_icons(game, (None, None, MOD_ANGLER_PRO))


def test_pickup_loot_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_PICKUP_LOOT)
        game.write("wModSlots", bytes((MOD_PICKUP_LOOT + 1, 0, 0)))
        check_slot_icons(game, (MOD_PICKUP_LOOT, None, None))


def test_dex_lock_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_DEX_LOCK)
        game.write("wModSlots", bytes((0, MOD_DEX_LOCK + 1, 0)))
        check_slot_icons(game, (None, MOD_DEX_LOCK, None))


def test_tree_shaker_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_TREE_SHAKER)
        game.write("wModSlots", bytes((0, 0, MOD_TREE_SHAKER + 1)))
        check_slot_icons(game, (None, None, MOD_TREE_SHAKER))


def test_rock_breaker_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_ROCK_BREAKER)
        game.write("wModSlots", bytes((MOD_ROCK_BREAKER + 1, 0, 0)))
        check_slot_icons(game, (MOD_ROCK_BREAKER, None, None))


def test_amulet_coin_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_AMULET_COIN)
        game.write("wModSlots", bytes((0, MOD_AMULET_COIN + 1, 0)))
        check_slot_icons(game, (None, MOD_AMULET_COIN, None))


def test_frenzy_musk_slot_icon(town_state):
    with Game() as game:
        game.load_state(town_state)
        every_entry(game)
        own_mods(game, 1 << MOD_FRENZY_MUSK)
        game.write("wModSlots", bytes((0, 0, MOD_FRENZY_MUSK + 1)))
        check_slot_icons(game, (None, None, MOD_FRENZY_MUSK))


@pytest.mark.parametrize("held, equip", [(MOD_NOMAD_SIGIL, MOD_FRENZY_MUSK),
                                         (MOD_FRENZY_MUSK, MOD_NOMAD_SIGIL)])
def test_frenzy_musk_and_nomad_sigil_unequip_each_other(town_state, held, equip):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, 1 << MOD_NOMAD_SIGIL | 1 << MOD_FRENZY_MUSK | 1 << MOD_HEALER_CHARM)
        game.call("EquipMod", A=equip,
                  writes={"wModSlots": bytes((held + 1, MOD_HEALER_CHARM + 1, 0, 0)),
                          "wModsTargetSlot": b"\x02"})
        assert game.read("wModSlots", 4) == bytes((0, MOD_HEALER_CHARM + 1, equip + 1, 0))


def check_slot_icons(game, slots):
    """Open the slots screen; each slot's mod (None: empty) shows its own icon."""
    open_start_menu(game)
    move_to_start_entry(game, STARTMENUITEM_MODS)
    game.press("a", 2, 90)  # Mods: the slots screen
    pals = game.read("wBGPals1", 8 * 5)
    for slot, mod in enumerate(slots):
        if mod is None:
            continue
        name, colours = MOD_ICONS[mod]
        want = bytearray((ROOT / "gfx" / "mods" / f"{name}.2bpp").read_bytes())
        # the slots screen drops the corner pixels (see above)
        for tile, y, bit in ((0, 0, 0x80), (2, 0, 0x01), (6, 7, 0x80), (8, 7, 0x01)):
            want[tile * 16 + y * 2] &= ~bit
            want[tile * 16 + y * 2 + 1] &= ~bit
        base = 0x9000 + (MODS_ICON_TILE + slot * 9) * 16
        assert bytes(game.gb.memory[base:base + 9 * 16]) == bytes(want), name
        pal = (PAL_MODS_SLOT1 + slot) * 8
        assert pals[pal + 2:pal + 6] == rgb(*colours[0]) + rgb(*colours[1]), name


def party_hp(game):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, hp = game.symbol("wPartyMon1HP")
    out = []
    for i in range(game.read("wPartyCount")[0]):
        raw = bytes(game.gb.memory[bank, hp + i * size:hp + i * size + 4])
        out.append((int.from_bytes(raw[:2], "big"), int.from_bytes(raw[2:], "big")))
    return out


def set_party_hp(game, values):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, hp = game.symbol("wPartyMon1HP")
    for i, (cur, top) in enumerate(values):
        game.gb.memory[bank, hp + i * size:hp + i * size + 4] = \
            list(cur.to_bytes(2, "big") + top.to_bytes(2, "big"))


def test_healer_charm_heals_a_sixteenth_skipping_fainted_and_eggs(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wPartyCount")[0] == 3
        species = game.read("wPartySpecies", 3)
        egg = game.symbol("wPartySpecies")
        set_party_hp(game, [(10, 100), (0, 100), (99, 100)])
        game.write("wModSlots", bytes((MOD_HEALER_CHARM + 1, 0, 0)))
        game.write("wStepCount", b"\x40")
        call_rom_routine(game, "HealerCharmStep")
        assert party_hp(game) == [(16, 100), (0, 100), (100, 100)]

        # not on the 64th step: nothing
        set_party_hp(game, [(10, 100), (0, 100), (99, 100)])
        game.write("wStepCount", b"\x41")
        call_rom_routine(game, "HealerCharmStep")
        assert party_hp(game) == [(10, 100), (0, 100), (99, 100)]

        # small max HP still heals 1; an Egg isn't healed
        set_party_hp(game, [(1, 15), (1, 100), (1, 100)])
        game.gb.memory[egg[0], egg[1] + 1] = 0xFE  # EGG
        game.write("wStepCount", b"\x00")
        call_rom_routine(game, "HealerCharmStep")
        assert party_hp(game) == [(2, 15), (1, 100), (7, 100)]
        game.write("wPartySpecies", species)


def test_healer_charm_does_nothing_unequipped(town_state):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game)  # owned is not equipped
        set_party_hp(game, [(10, 100), (10, 100), (10, 100)])
        game.write("wStepCount", b"\x40")
        call_rom_routine(game, "HealerCharmStep")
        assert party_hp(game) == [(10, 100), (10, 100), (10, 100)]


def test_healer_charm_heals_on_a_real_step(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_party_hp(game, [(10, 100), (10, 100), (10, 100)])
        game.write("wModSlots", bytes((MOD_HEALER_CHARM + 1, 0, 0)))
        game.write("wStepCount", b"\x3f")
        game.press("down", 2, 40)  # one step
        assert game.read("wStepCount") == b"\x40"
        assert party_hp(game) == [(16, 100), (16, 100), (16, 100)]


PLAYERS_HOUSE_1F = (15, 6)  # an INDOOR map (wMapGroup, wMapNumber)
LINK_COLOSSEUM = 2  # wLinkMode
PSN = 1 << 3


def party_status(game):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, status = game.symbol("wPartyMon1Status")
    return [game.gb.memory[bank, status + i * size] for i in range(game.read("wPartyCount")[0])]


def set_party_status(game, value):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, status = game.symbol("wPartyMon1Status")
    for i in range(game.read("wPartyCount")[0]):
        game.gb.memory[bank, status + i * size] = value


HURT = [(10, 100), (0, 100), (99, 100)]


def test_ambrosia_fully_heals_outdoors(town_state):
    with Game() as game:
        game.load_state(town_state)
        set_party_hp(game, HURT)
        set_party_status(game, PSN)
        game.write("wModSlots", bytes((0, 0, MOD_AMBROSIA + 1)))
        call_rom_routine(game, "AmbrosiaAfterBattle")
        assert party_hp(game) == [(100, 100)] * 3  # the fainted one too
        assert party_status(game) == [0] * 3


@pytest.mark.parametrize("case", ("unequipped", "indoors", "link"))
def test_ambrosia_does_nothing(town_state, case):
    with Game() as game:
        game.load_state(town_state)
        set_party_hp(game, HURT)
        if case == "unequipped":
            own_mods(game, 1 << MOD_AMBROSIA)  # owned is not equipped
        else:
            game.write("wModSlots", bytes((MOD_AMBROSIA + 1, 0, 0)))
        if case == "indoors":
            game.write("wMapGroup", bytes(PLAYERS_HOUSE_1F))
        if case == "link":
            game.write("wLinkMode", bytes((LINK_COLOSSEUM,)))
        call_rom_routine(game, "AmbrosiaAfterBattle")
        assert party_hp(game) == HURT


def test_ambrosia_heals_after_a_real_wild_battle(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModSlots", bytes((MOD_AMBROSIA + 1, 0, 0)))
        game.hook("AmbrosiaAfterBattle")
        game.hook("CleanUpBattleRAM")
        start_wild_battle(game)  # Route 1
        set_party_hp(game, [(top, top) for _, top in party_hp(game)])
        bench = party_hp(game)[1:]
        set_party_hp(game, party_hp(game)[:1] + [(1, top) for _, top in bench])
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # the first move
        game.until(lambda: "CleanUpBattleRAM" in game.hits, limit=8000, button="a")
        assert "AmbrosiaAfterBattle" in game.hits
        assert all(hp == top for hp, top in party_hp(game))


def test_tohjo_falls_spot_gives_the_ambrosia_mod(town_state):
    TEXTBOX_ICON_TILE = 0xC0
    ICON_VRAM = 0x8800 + (TEXTBOX_ICON_TILE - 0x80) * 16
    PAL_BG_TEXT = 7
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wModsOwned", 4) == bytes(4)
        game.hook("Script_callstd")
        game.hook("ShowModIcon")
        game.hook("PlaySFX")
        game.hook("RestoreTextboxItemIconPal")
        queue_script(game, "TohjoFallsAmbrosiaScript.Script")
        game.until(lambda: "ShowModIcon" in game.hits and "PlaySFX" in game.hits, limit=600)
        assert "Script_callstd" in game.hits
        assert int.from_bytes(game.read("wMusicID", 2), "little") == 0x8A  # SFX_KEY_ITEM
        assert game.read("wModsOwned", 4) == bytes((1 << MOD_AMBROSIA, 0, 0, 0))
        # 3x3 icon tiles at cols 16-18, rows 13-15
        tilemap = game.read("wTilemap", 20 * 18)
        got_tiles = [tilemap[row * 20 + col] for row in range(13, 16) for col in range(16, 19)]
        assert got_tiles == list(range(TEXTBOX_ICON_TILE, TEXTBOX_ICON_TILE + 9))
        # VRAM tiles match ambrosia.2bpp with corner pixels cleared
        name, colours = MOD_ICONS[MOD_AMBROSIA]
        want = bytearray((ROOT / "gfx" / "mods" / f"{name}.2bpp").read_bytes())
        for tile, y, bit in ((0, 0, 0x80), (2, 0, 0x01), (6, 7, 0x80), (8, 7, 0x01)):
            want[tile * 16 + y * 2] &= ~bit
            want[tile * 16 + y * 2 + 1] &= ~bit
        assert bytes(game.gb.memory[ICON_VRAM:ICON_VRAM + 9 * 16]) == bytes(want)
        # PAL_BG_TEXT colors 1 and 2 match the mod's icon colors
        icon_pal = rgb(*colours[0]) + rgb(*colours[1])
        pals = game.read("wBGPals1", 8 * 8)
        assert pals[PAL_BG_TEXT * 8 + 2:PAL_BG_TEXT * 8 + 6] == icon_pal
        assert game.read("wTextboxIconPalsSaved")[0] == 1
        saved_pal = game.read("wTextboxIconSavedPals", 4)
        assert saved_pal != icon_pal
        # closing the textbox restores PAL_BG_TEXT
        game.until(lambda: "RestoreTextboxItemIconPal" in game.hits, limit=1200, button="a")
        game.tick(10)
        assert game.read("wTextboxIconPalsSaved")[0] == 0
        pals_after = game.read("wBGPals1", 8 * 8)
        assert pals_after[PAL_BG_TEXT * 8 + 2:PAL_BG_TEXT * 8 + 6] == saved_pal


def test_nomad_sigil_prevents_trainer_sight_battles(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.hook("CheckTrainerBattle.loop")
        game.write("wModSlots", bytes((MOD_NOMAD_SIGIL + 1, 0, 0)))
        call_rom_routine(game, "CheckTrainerBattle")
        assert "CheckTrainerBattle.loop" not in game.hits

        # Owned but unequipped still scans map objects for trainers
        game.hits.clear()
        own_mods(game, 1 << MOD_NOMAD_SIGIL)
        game.write("wModSlots", bytes(3))
        call_rom_routine(game, "CheckTrainerBattle")
        assert "CheckTrainerBattle.loop" in game.hits


def test_nomad_sigil_prevents_whiteout_money_loss(town_state):
    with Game() as game:
        game.load_state(town_state)
        money = (10000).to_bytes(3, "big")
        game.write("wMoney", money)
        game.write("wModSlots", bytes((0, MOD_NOMAD_SIGIL + 1, 0)))
        call_rom_routine(game, "LoseWhiteOutMoney")
        assert game.read("wMoney", 3) == money

        # Owned but unequipped deducts money normally
        own_mods(game, 1 << MOD_NOMAD_SIGIL)
        game.write("wModSlots", bytes(3))
        call_rom_routine(game, "LoseWhiteOutMoney")
        assert int.from_bytes(game.read("wMoney", 3), "big") < 10000


def test_new_bark_town_spot_gives_the_nomad_sigil_mod(town_state):
    TEXTBOX_ICON_TILE = 0xC0
    ICON_VRAM = 0x8800 + (TEXTBOX_ICON_TILE - 0x80) * 16
    PAL_BG_TEXT = 7
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wModsOwned", 4) == bytes(4)
        order = []
        for sym in ("ShowModIcon", "WaitSFX", "_PlaySFX"):
            game.gb.hook_register(*game.symbol(sym), order.append, sym)
        game.hook("Script_callstd")
        game.hook("RestoreTextboxItemIconPal")
        queue_script(game, "NewBarkTownNomadSigilScript.Script")
        game.until(lambda: "_PlaySFX" in order, limit=600)
        assert "Script_callstd" in game.hits
        # waitsfx must run before PlaySFX so a lingering A-press click (higher
        # priority than SFX_KEY_ITEM) cannot drop the collection jingle.
        assert order[:3] == ["ShowModIcon", "WaitSFX", "_PlaySFX"]
        assert game.read("wCurSFX")[0] == 0x8A  # SFX_KEY_ITEM
        assert int.from_bytes(game.read("wMusicID", 2), "little") == 0x8A  # SFX_KEY_ITEM
        assert game.read("wModsOwned", 4) == bytes((1 << MOD_NOMAD_SIGIL, 0, 0, 0))
        tilemap = game.read("wTilemap", 20 * 18)
        got_tiles = [tilemap[row * 20 + col] for row in range(13, 16) for col in range(16, 19)]
        assert got_tiles == list(range(TEXTBOX_ICON_TILE, TEXTBOX_ICON_TILE + 9))
        name, colours = MOD_ICONS[MOD_NOMAD_SIGIL]
        want = bytearray((ROOT / "gfx" / "mods" / f"{name}.2bpp").read_bytes())
        for tile, y, bit in ((0, 0, 0x80), (2, 0, 0x01), (6, 7, 0x80), (8, 7, 0x01)):
            want[tile * 16 + y * 2] &= ~bit
            want[tile * 16 + y * 2 + 1] &= ~bit
        assert bytes(game.gb.memory[ICON_VRAM:ICON_VRAM + 9 * 16]) == bytes(want)
        icon_pal = rgb(*colours[0]) + rgb(*colours[1])
        pals = game.read("wBGPals1", 8 * 8)
        assert pals[PAL_BG_TEXT * 8 + 2:PAL_BG_TEXT * 8 + 6] == icon_pal
        game.until(lambda: "RestoreTextboxItemIconPal" in game.hits, limit=1200, button="a")
        game.tick(10)
        assert game.read("wTextboxIconPalsSaved")[0] == 0


def test_old_nomad_sigil_item_has_no_effect():
    ITEM_B9 = 0xB9  # placeholder: was the Nomad Sigil item
    with Game() as game:
        table = game.read("ItemEffects", ITEM_B9 * 2)
        entry = table[(ITEM_B9 - 1) * 2:]
        assert int.from_bytes(entry, "little") == game.symbol("NoEffect")[1]


def test_old_score_card_item_is_a_placeholder():
    ITEM_BA = 0xBA  # placeholder: was the Score Card item
    with Game() as game:
        table = game.read("ItemEffects", ITEM_BA * 2)
        entry = table[(ITEM_BA - 1) * 2:]
        assert int.from_bytes(entry, "little") == game.symbol("NoEffect")[1]
        # the Grand Gauntlet dungeon bag no longer starts with it
        bag = game.read("GGDungeonBagKeyItems", 8)
        assert ITEM_BA not in bag[:bag.index(0xFF)]


def test_old_smoke_ball_item_has_no_effect():
    ITEM_6A = 0x6A  # placeholder: was the Smoke Ball item
    with Game() as game:
        table = game.read("ItemEffects", ITEM_6A * 2)
        entry = table[(ITEM_6A - 1) * 2:]
        assert int.from_bytes(entry, "little") == game.symbol("NoEffect")[1]


def test_old_amulet_coin_item_is_a_placeholder():
    ITEM_5B = 0x5B  # placeholder: was the Amulet Coin item
    HELD_NONE = 0
    ITEM_ATTRIBUTES_LENGTH = 7
    with Game() as game:
        table = game.read("ItemEffects", ITEM_5B * 2)
        entry = table[(ITEM_5B - 1) * 2:]
        assert int.from_bytes(entry, "little") == game.symbol("NoEffect")[1]
        attrs = game.read("ItemAttributes", ITEM_5B * ITEM_ATTRIBUTES_LENGTH)
        assert attrs[(ITEM_5B - 1) * ITEM_ATTRIBUTES_LENGTH + 2] == HELD_NONE


def win_trainer_reward(game, slots):
    """The money WinTrainerBattle gives for a wBattleReward of 100, from .full_reward
    (Mom saves none) with wModSlots slots."""
    rf = game.gb.register_file

    def skip_text(_):  # .full_reward ends by jumping to it: return to the caller
        sp = rf.SP
        rf.PC = game.gb.memory[sp] | game.gb.memory[sp + 1] << 8
        rf.SP = sp + 2

    hook = game.symbol("StdBattleTextbox")
    game.gb.hook_register(*hook, skip_text, None)
    try:
        regs = game.call("WinTrainerBattle.full_reward", reads=[("wMoney", 3)], writes={
            "wBattleReward": (100).to_bytes(3, "big"), "wMoney": bytes(3),
            "wMomSavingMoney": b"\x00", "wModSlots": bytes(slots)})
    finally:
        game.gb.hook_deregister(*hook)
    return int.from_bytes(regs["wMoney"], "big")


@pytest.mark.parametrize("slots, doubled", [
    ((0, 0, 0, 0), False),
    ((MOD_ROCK_BREAKER + 1, 0, 0, 0), False),
    ((MOD_AMULET_COIN + 1, 0, 0, 0), True),
    ((0, 0, 0, MOD_AMULET_COIN + 1), True),
], ids=["unequipped", "other_mod", "slot1", "slot4"])
def test_amulet_coin_mod_doubles_trainer_reward(town_state, slots, doubled):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, (1 << MOD_AMULET_COIN) | (1 << MOD_ROCK_BREAKER))
        assert win_trainer_reward(game, slots) == 4 * 100 * (2 if doubled else 1)


def test_goldenrod_dept_store_b1f_gives_amulet_coin_mod(town_state):
    TEXTBOX_ICON_TILE = 0xC0
    ICON_VRAM = 0x8800 + (TEXTBOX_ICON_TILE - 0x80) * 16
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wModsOwned", 4) == bytes(4)
        game.hook("ShowModIcon")
        game.hook("PlaySFX")
        queue_script(game, "GoldenrodDeptStoreB1FAmuletCoin")
        game.until(lambda: "ShowModIcon" in game.hits and "PlaySFX" in game.hits, limit=600)
        assert int.from_bytes(game.read("wMusicID", 2), "little") == 0x8A  # SFX_KEY_ITEM
        assert game.read("wModsOwned", 4) == (1 << MOD_AMULET_COIN).to_bytes(4, "little")
        name, _ = MOD_ICONS[MOD_AMULET_COIN]
        want = bytearray((ROOT / "gfx" / "mods" / f"{name}.2bpp").read_bytes())
        for tile, y, bit in ((0, 0, 0x80), (2, 0, 0x01), (6, 7, 0x80), (8, 7, 0x01)):
            want[tile * 16 + y * 2] &= ~bit
            want[tile * 16 + y * 2 + 1] &= ~bit
        assert bytes(game.gb.memory[ICON_VRAM:ICON_VRAM + 9 * 16]) == bytes(want)


def choose_run(game):
    game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
    game.press("down", MENU_PRESS_FRAMES, 30)   # Run
    game.press("a", MENU_PRESS_FRAMES, 30)


@pytest.mark.parametrize("battle_type", [8, 10, 11], ids=["trap", "celebi", "suicune"])
def test_smoke_ball_mod_flees_trapped_and_slow_wild_encounters(town_state, battle_type):
    SUBSTATUS_CANT_RUN = 1 << 7
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMonSpeed", (1).to_bytes(2, "big"))
        game.write("wEnemyMonSpeed", (999).to_bytes(2, "big"))
        game.write("wEnemySubStatus5", bytes((SUBSTATUS_CANT_RUN,)))
        game.write("wBattleType", bytes((battle_type,)))
        own_mods(game, 1 << MOD_SMOKE_BALL)
        game.write("wModSlots", bytes((0, MOD_SMOKE_BALL + 1, 0)))
        game.hook("ExitBattle")

        choose_run(game)
        game.until(lambda: "ExitBattle" in game.hits, limit=5000, button="a")


def test_smoke_ball_mod_unequipped_does_not_bypass_trap(town_state):
    BATTLETYPE_TRAP = 8
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleType", bytes((BATTLETYPE_TRAP,)))
        own_mods(game, 1 << MOD_SMOKE_BALL)
        game.write("wModSlots", bytes(3))
        game.hits.discard("BattleMenu")

        choose_run(game)
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert game.read("wBattleMode") == b"\x01"


@pytest.mark.parametrize("battle_type, shiny_bit", [
    (0, 0x80),   # normal wild encounter with MON_SHINY_F
    (6, 0x00),   # BATTLETYPE_FORCESHINY
    (8, 0x80),   # BATTLETYPE_TRAP with MON_SHINY_F
], ids=["shiny_bit", "forceshiny", "trap_shiny"])
def test_smoke_ball_mod_does_not_flee_shiny_encounter(town_state, battle_type, shiny_bit):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleType", bytes((battle_type,)))
        game.write("wEnemyMonUnownForm", bytes((shiny_bit,)))
        own_mods(game, 1 << MOD_SMOKE_BALL)
        game.write("wModSlots", bytes((MOD_SMOKE_BALL + 1, 0, 0)))

        seen_texts = []
        game.gb.hook_register(*game.symbol("StdBattleTextbox"),
                              lambda _: seen_texts.append(game.gb.register_file.HL), None)
        game.hits.discard("BattleMenu")

        choose_run(game)
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert game.read("wBattleMode") == b"\x01"
        assert game.symbol("BattleText_ShinyCantEscape")[1] in seen_texts


def test_goldenrod_underground_gives_smoke_ball_mod(town_state):
    TEXTBOX_ICON_TILE = 0xC0
    ICON_VRAM = 0x8800 + (TEXTBOX_ICON_TILE - 0x80) * 16
    PAL_BG_TEXT = 7
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wModsOwned", 4) == bytes(4)
        game.hook("Script_callstd")
        game.hook("ShowModIcon")
        game.hook("PlaySFX")
        game.hook("RestoreTextboxItemIconPal")
        queue_script(game, "GoldenrodUndergroundSwitchRoomEntrancesSmokeBall")
        game.until(lambda: "ShowModIcon" in game.hits and "PlaySFX" in game.hits, limit=600)
        assert "Script_callstd" in game.hits
        assert int.from_bytes(game.read("wMusicID", 2), "little") == 0x8A  # SFX_KEY_ITEM
        assert game.read("wModsOwned", 4) == bytes((1 << MOD_SMOKE_BALL, 0, 0, 0))
        tilemap = game.read("wTilemap", 20 * 18)
        got_tiles = [tilemap[row * 20 + col] for row in range(13, 16) for col in range(16, 19)]
        assert got_tiles == list(range(TEXTBOX_ICON_TILE, TEXTBOX_ICON_TILE + 9))
        name, colours = MOD_ICONS[MOD_SMOKE_BALL]
        want = bytearray((ROOT / "gfx" / "mods" / f"{name}.2bpp").read_bytes())
        for tile, y, bit in ((0, 0, 0x80), (2, 0, 0x01), (6, 7, 0x80), (8, 7, 0x01)):
            want[tile * 16 + y * 2] &= ~bit
            want[tile * 16 + y * 2 + 1] &= ~bit
        assert bytes(game.gb.memory[ICON_VRAM:ICON_VRAM + 9 * 16]) == bytes(want)
        icon_pal = rgb(*colours[0]) + rgb(*colours[1])
        pals = game.read("wBGPals1", 8 * 8)
        assert pals[PAL_BG_TEXT * 8 + 2:PAL_BG_TEXT * 8 + 6] == icon_pal
        game.until(lambda: "RestoreTextboxItemIconPal" in game.hits, limit=1200, button="a")
        game.tick(10)
        assert game.read("wTextboxIconPalsSaved")[0] == 0


DRAGONITE = SPECIES["DRAGONITE"]  # evs 0, 2, 0, 0, 1, 0 (HP, Atk, Def, Spd, SpA, SpD)
ZERO_EXP_F = 2
MAX_EV = 252


def decode_base_evs(game):
    b1 = game.read("wBaseHPAtkDefSpdEVs")[0]
    b2 = game.read("wBaseSpAtkSpDefEVs")[0]
    return [
        (b1 >> 6) & 3,
        (b1 >> 4) & 3,
        (b1 >> 2) & 3,
        b1 & 3,
        (b2 >> 6) & 3,
        (b2 >> 4) & 3,
    ]


@pytest.mark.parametrize("slots, pokerus, start, expected", [
    ((0, 0, 0), 0, [0] * 6, [0, 2, 0, 0, 1, 0]),
    ((MOD_HEALER_CHARM + 1, 0, 0), 0, [0] * 6, [0, 2, 0, 0, 1, 0]),
    ((MOD_POWER_BELT + 1, 0, 0), 0, [0] * 6, [0, 4, 0, 0, 2, 0]),
    ((0, MOD_POWER_BELT + 1, 0), 0, [0] * 6, [0, 4, 0, 0, 2, 0]),
    ((0, 0, MOD_POWER_BELT + 1), 0, [0] * 6, [0, 4, 0, 0, 2, 0]),
    ((MOD_POWER_BELT + 1, 0, 0), 0xA1, [0] * 6, [0, 8, 0, 0, 4, 0]),
    ((MOD_POWER_BELT + 1, 0, 0), 0x81, [0] * 6, [0, 8, 0, 0, 4, 0]),
    ((0, 0, 0), 0x61, [0] * 6, [0, 2, 0, 0, 1, 0]),
    ((MOD_POWER_BELT + 1, 0, 0), 0xA1, [0, 249, 0, 0, 250, 0], [0, MAX_EV, 0, 0, MAX_EV, 0]),
], ids=["unequipped", "other_mod", "slot1", "slot2", "slot3", "with_pokerus", "with_cured_pokerus",
        "days_without_pokerus_bit", "clamps_at_max"])
def test_power_belt_doubles_evs(town_state, slots, pokerus, start, expected):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, (1 << MOD_POWER_BELT) | (1 << MOD_HEALER_CHARM))
        game.write("wModSlots", bytes(slots))
        game.write("wEnemyMonSpecies", [DRAGONITE])
        game.write("wBattleParticipantsNotFainted", b"\x01")
        game.write("wPartyMon1EVs", bytes(start))
        game.write("wPartyMon1CaughtBall", bytes((pokerus,)))  # Poke Ball, Pokerus in bits 7-5
        game.write("wTextboxFlags", bytes((1 << ZERO_EXP_F,)))
        call_rom_routine(game, "GiveExperiencePoints")
        assert list(game.read("wPartyMon1EVs", 6)) == expected


def test_power_belt_doubles_evs_in_a_real_wild_battle(town_state):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, 1 << MOD_POWER_BELT)
        game.write("wModSlots", bytes((0, 0, MOD_POWER_BELT + 1)))
        game.hook("CleanUpBattleRAM")
        base_evs = []
        game.gb.hook_register(*game.symbol("GiveExperiencePoints.evs_done"),
                              lambda _: base_evs.extend(decode_base_evs(game)), None)
        start_wild_battle(game)  # Route 1
        game.write("wPartyMon1EVs", bytes(6))
        game.write("wPartyMon1CaughtBall", b"\x01")  # Poke Ball, no Pokerus
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # the first move
        game.until(lambda: "CleanUpBattleRAM" in game.hits, limit=8000, button="a")
        assert len(base_evs) == 6 and any(base_evs)
        assert list(game.read("wPartyMon1EVs", 6)) == [v * 2 for v in base_evs]


CRADILY = SPECIES["CRADILY"]  # Suction Cups species
FISHGROUP_SHORE = 1
OLD_ROD, GOOD_ROD, SUPER_ROD = 0, 1, 2


@pytest.mark.parametrize("slots, party_species, rod, always_bites", [
    ((0, 0, 0), None, OLD_ROD, False),
    ((MOD_HEALER_CHARM + 1, 0, 0), None, GOOD_ROD, False),
    ((0, 0, 0), CRADILY, OLD_ROD, False),
    ((MOD_ANGLER_PRO + 1, 0, 0), None, OLD_ROD, True),
    ((0, MOD_ANGLER_PRO + 1, 0), None, GOOD_ROD, True),
    ((0, 0, MOD_ANGLER_PRO + 1), None, SUPER_ROD, True),
], ids=["unequipped", "other_mod", "suction_cups_no_longer_bites", "slot1_old", "slot2_good", "slot3_super"])
def test_angler_pro_fishing_bite(town_state, slots, party_species, rod, always_bites):
    with Game() as game:
        misses = 0
        bites = 0
        for seed in range(1, 33):
            game.load_state(town_state)
            own_mods(game, (1 << MOD_ANGLER_PRO) | (1 << MOD_HEALER_CHARM))
            game.write("wModSlots", bytes(slots))
            if party_species is not None:
                game.write("wPartyCount", b"\x01")
                game.write("wPartySpecies", [party_species, 0xFFFF])
            rng = game.symbol("hRandomState")[1]
            game.gb.memory[rng:rng + 4] = [seed, seed * 7 & 0xFF, 0x5A, 0xA5]
            call_rom_routine(game, "Fish", de=(FISHGROUP_SHORE << 8) | rod)
            species = game.gb.register_file.D
            level = game.gb.register_file.E
            if species == 0:
                assert level == 0
                misses += 1
            else:
                assert level > 0
                bites += 1
        if always_bites:
            assert misses == 0 and bites == 32
        else:
            assert misses > 0 and bites > 0


def tree_map(game, index=0):
    """(group, number) of TreeMonMaps entry index."""
    bank, p = game.symbol("TreeMonMaps")
    p += 3 * index
    return game.gb.memory[bank, p], game.gb.memory[bank, p + 1]


@pytest.mark.parametrize("slots, always", [
    ((0, 0, 0, 0), False),
    ((MOD_ANGLER_PRO + 1, 0, 0, 0), False),
    ((MOD_TREE_SHAKER + 1, 0, 0, 0), True),
    ((0, 0, 0, MOD_TREE_SHAKER + 1), True),
], ids=["unequipped", "other_mod", "slot1", "slot4"])
def test_tree_shaker_every_tree_battles(town_state, slots, always):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, (1 << MOD_TREE_SHAKER) | (1 << MOD_ANGLER_PRO))
        group, number = tree_map(game)
        state = {"wMapGroup": [group], "wMapNumber": [number], "wModSlots": bytes(slots)}
        hits = 0
        for _ in range(40):
            regs = game.call("TreeMonEncounter", writes=state,
                             reads=[("wScriptVar", 1), ("wTempWildMonSpecies", 1), ("wCurPartyLevel", 1)])
            if regs["wScriptVar"][0]:
                hits += 1
                assert regs["wTempWildMonSpecies"][0] and regs["wCurPartyLevel"][0]
        if always:
            assert hits == 40
        else:
            assert 0 < hits < 40


def test_tree_shaker_needs_a_tree_area(town_state):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, 1 << MOD_TREE_SHAKER)
        bank, p = game.symbol("TreeMonMaps")
        mapped = set()
        while game.gb.memory[bank, p] != 0xFF:
            mapped.add((game.gb.memory[bank, p], game.gb.memory[bank, p + 1]))
            p += 3
        group, number = next((g, n) for g in range(1, 30) for n in range(1, 30) if (g, n) not in mapped)
        state = {"wMapGroup": [group], "wMapNumber": [number],
                 "wModSlots": bytes((MOD_TREE_SHAKER + 1, 0, 0, 0))}
        for _ in range(5):
            assert game.call("TreeMonEncounter", writes=state, reads=[("wScriptVar", 1)])["wScriptVar"][0] == 0


def rock_maps(game):
    """[(group, number)] of every RockMonMaps entry."""
    bank, p = game.symbol("RockMonMaps")
    out = []
    while game.gb.memory[bank, p] != 0xFF:
        out.append((game.gb.memory[bank, p], game.gb.memory[bank, p + 1]))
        p += 3
    return out


@pytest.mark.parametrize("slots, always", [
    ((0, 0, 0, 0), False),
    ((MOD_TREE_SHAKER + 1, 0, 0, 0), False),
    ((MOD_ROCK_BREAKER + 1, 0, 0, 0), True),
    ((0, 0, 0, MOD_ROCK_BREAKER + 1), True),
], ids=["unequipped", "other_mod", "slot1", "slot4"])
def test_rock_breaker_every_rock_battles(town_state, slots, always):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, (1 << MOD_ROCK_BREAKER) | (1 << MOD_TREE_SHAKER))
        group, number = rock_maps(game)[0]
        state = {"wMapGroup": [group], "wMapNumber": [number], "wModSlots": bytes(slots)}
        hits = 0
        for _ in range(40):
            regs = game.call("RockMonEncounter", writes=state,
                             reads=[("wTempWildMonSpecies", 1), ("wCurPartyLevel", 1)])
            if regs["wTempWildMonSpecies"][0]:
                hits += 1
                assert regs["carry"] and regs["wCurPartyLevel"][0]
        if always:
            assert hits == 40
        else:
            assert 0 < hits < 40


def test_rock_breaker_needs_a_rock_area(town_state):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, 1 << MOD_ROCK_BREAKER)
        mapped = set(rock_maps(game))
        group, number = next((g, n) for g in range(1, 30) for n in range(1, 30) if (g, n) not in mapped)
        state = {"wMapGroup": [group], "wMapNumber": [number],
                 "wModSlots": bytes((MOD_ROCK_BREAKER + 1, 0, 0, 0))}
        for _ in range(5):
            regs = game.call("RockMonEncounter", writes=state, reads=[("wTempWildMonSpecies", 1)])
            assert regs["wTempWildMonSpecies"][0] == 0 and not regs["carry"]


ANTIDOTE = 0x0B  # held item not in PickupLootItems
PICKUP_LOOT_ITEMS = {
    0x12,  # POTION
    0x11,  # SUPER_POTION
    0x10,  # HYPER_POTION
    0x04,  # GREAT_BALL
    0x02,  # ULTRA_BALL
    0x14,  # REPEL
    0x2A,  # SUPER_REPEL
    0x26,  # FULL_HEAL
    0x27,  # REVIVE
    0x24,  # NUGGET
    0x20,  # RARE_CANDY
    0x3E,  # PP_UP
}


def find_pickup_loot_hit_seed(game, town_state):
    """Find an hRandomState seed where _TryPickupLoot's 10% roll succeeds."""
    rng = game.symbol("hRandomState")[1]
    textbox_bank, textbox_addr = game.symbol("StdBattleTextbox")
    hit = []
    game.gb.hook_register(textbox_bank, textbox_addr, lambda _: (
        hit.append(game.gb.register_file.HL),
        setattr(game.gb.register_file, "SP", game.gb.register_file.SP + 2),
        setattr(game.gb.register_file, "PC", 0x0100),
    ), None)
    try:
        for seed in range(1, 256):
            hit.clear()
            game.load_state(town_state)
            own_mods(game, 1 << MOD_PICKUP_LOOT)
            game.write("wModSlots", bytes((MOD_PICKUP_LOOT + 1, 0, 0)))
            game.write("wNumItems", b"\x00")
            game.write("wItems", b"\xFF")
            state = [seed, (seed * 13 + 7) & 0xFF, 0x5A, 0xA5]
            game.gb.memory[rng:rng + 4] = state
            call_rom_routine(game, "_TryPickupLoot")
            if hit:
                return state
    finally:
        game.gb.hook_deregister(textbox_bank, textbox_addr)
    raise AssertionError("no Pickup Loot hit seed found")


def bag_items(game):
    items = {}
    for count_sym, list_sym in (("wNumItems", "wItems"), ("wNumBalls", "wBalls")):
        count = game.read(count_sym)[0]
        if not count:
            continue
        raw = game.read(list_sym, count * 2)
        for i in range(0, count * 2, 2):
            items[raw[i]] = items.get(raw[i], 0) + raw[i + 1]
    return items


@pytest.mark.parametrize("slots, active", [
    ((0, 0, 0), False),
    ((MOD_HEALER_CHARM + 1, 0, 0), False),
    ((MOD_PICKUP_LOOT + 1, 0, 0), True),
    ((0, MOD_PICKUP_LOOT + 1, 0), True),
    ((0, 0, MOD_PICKUP_LOOT + 1), True),
], ids=["unequipped", "other_mod", "slot1", "slot2", "slot3"])
def test_pickup_loot_rate_and_slots(town_state, slots, active):
    with Game() as game:
        rng = game.symbol("hRandomState")[1]
        textbox_bank, textbox_addr = game.symbol("StdBattleTextbox")
        loot_bag_text = game.symbol("BattleText_PickupLootBag")[1]
        texts = []
        game.gb.hook_register(textbox_bank, textbox_addr, lambda _: (
            texts.append(game.gb.register_file.HL),
            setattr(game.gb.register_file, "SP", game.gb.register_file.SP + 2),
            setattr(game.gb.register_file, "PC", 0x0100),
        ), None)
        hits = 0
        found_items = set()
        for seed in range(1, 201):
            texts.clear()
            game.load_state(town_state)
            own_mods(game, (1 << MOD_PICKUP_LOOT) | (1 << MOD_HEALER_CHARM))
            game.write("wModSlots", bytes(slots))
            game.write("wNumItems", b"\x00")
            game.write("wItems", b"\xFF")
            game.write("wNumBalls", b"\x00")
            game.write("wBalls", b"\xFF")
            game.gb.memory[rng:rng + 4] = [seed, (seed * 13 + 7) & 0xFF, 0x5A, 0xA5]
            call_rom_routine(game, "_TryPickupLoot")
            items = bag_items(game)
            if texts:
                assert texts == [loot_bag_text]
                assert len(items) == 1
                item, qty = next(iter(items.items()))
                assert item in PICKUP_LOOT_ITEMS and qty == 1
                found_items.add(item)
                hits += 1
            else:
                assert not items
        if active:
            assert 5 <= hits <= 45, f"expected ~10% of 200, got {hits}"
            assert found_items <= PICKUP_LOOT_ITEMS
        else:
            assert hits == 0


@pytest.mark.parametrize("held_item", [ANTIDOTE, 0], ids=["after_held_drop", "without_held_item"])
def test_pickup_loot_after_wild_ko_in_real_battle(town_state, held_item):
    with Game() as game:
        hit_seed = find_pickup_loot_hit_seed(game, town_state)
        game.load_state(town_state)
        own_mods(game, 1 << MOD_PICKUP_LOOT)
        game.write("wModSlots", bytes((0, MOD_PICKUP_LOOT + 1, 0)))
        game.write("wNumItems", b"\x00")
        game.write("wItems", b"\xFF")
        game.write("wNumBalls", b"\x00")
        game.write("wBalls", b"\xFF")
        rng = game.symbol("hRandomState")[1]
        wild_drop_text = game.symbol("BattleText_WildItemDropBag")[1]
        loot_bag_text = game.symbol("BattleText_PickupLootBag")[1]
        texts = []
        game.gb.hook_register(*game.symbol("StdBattleTextbox"),
                              lambda _: texts.append(game.gb.register_file.HL), None)
        game.gb.hook_register(*game.symbol("_TryPickupLoot"),
                              lambda _: game.gb.memory.__setitem__(slice(rng, rng + 4), hit_seed), None)
        game.hook("CleanUpBattleRAM")
        start_wild_battle(game)
        game.write("wEnemyMonItem", bytes((held_item,)))
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # first move
        game.until(lambda: "CleanUpBattleRAM" in game.hits, limit=8000, button="a")

        items = bag_items(game)
        if held_item:
            assert wild_drop_text in texts and loot_bag_text in texts
            assert texts.index(wild_drop_text) < texts.index(loot_bag_text)
            assert items.get(held_item) == 1
            loot = set(items) - {held_item}
        else:
            assert wild_drop_text not in texts and loot_bag_text in texts
            loot = set(items)
        assert len(loot) == 1 and next(iter(loot)) in PICKUP_LOOT_ITEMS
        assert items[next(iter(loot))] == 1


def test_pickup_loot_does_not_trigger_on_capture(town_state):
    with Game() as game:
        hit_seed = find_pickup_loot_hit_seed(game, town_state)
        game.load_state(town_state)
        own_mods(game, 1 << MOD_PICKUP_LOOT)
        game.write("wModSlots", bytes((MOD_PICKUP_LOOT + 1, 0, 0)))
        game.write("wNumItems", b"\x00")
        game.write("wItems", b"\xFF")
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", bytes((1, 1, 0xFF)))  # Master Ball
        initial_party_count = game.read("wPartyCount")[0]
        rng = game.symbol("hRandomState")[1]
        pickup_hits = []
        game.gb.hook_register(*game.symbol("_TryPickupLoot"), lambda _: (
            pickup_hits.append(True),
            game.gb.memory.__setitem__(slice(rng, rng + 4), hit_seed),
        ), None)
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("PokeBallEffect.ThrowBallAnim")
        start_wild_battle(game)
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits, limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.press("a", MENU_PRESS_FRAMES, 30)  # Use
        game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits, limit=2000, button="a")
        game.until(lambda: game.read("wPartyCount")[0] > initial_party_count, limit=5000, button="a")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=6000, button="b")
        assert not pickup_hits
        assert game.read("wNumItems")[0] == 0


def read_bedroom_bookshelf(game):
    """From a new game's first step in the bedroom, read the shelf at (5, 1)."""
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
    game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")

    def xy():
        return game.read("wXCoord")[0], game.read("wYCoord")[0]

    # round the debug trainer at (4, 2) through row 3
    for target in ((3, 3), (4, 3), (5, 3), (5, 2)):
        for _ in range(3):
            x, y = xy()
            if (x, y) == target:
                break
            tx, ty = target
            game.press("down" if ty > y else "up" if ty < y else "right" if tx > x else "left", 2, 24)
    assert xy() == (5, 2)
    game.press("up", 2, 24)
    game.press("a", 2, 60)


@pytest.mark.parametrize("rom", [ROM, pytest.param(DEBUG_ROM, marks=pytest.mark.skipif(
    not DEBUG_ROM.exists(), reason="debug ROM not built"))], ids=["normal", "debug"])
def test_bookshelf_gives_nothing(rom):
    # the debug ROM's mods moved to the Debug menu's Unlock Flags > Mods
    with Game(rom) as game:
        read_bedroom_bookshelf(game)  # the picture bookshelf's text
        game.tick(60)
        assert game.read("wModsOwned", 4) == bytes(4)


AUTO_WILD = 0x80  # wOptions5 bit 7
TACKLE = MOVES["TACKLE"]
VULPIX, MAGIKARP = SPECIES["VULPIX"], SPECIES["MAGIKARP"]


def equip_dex_lock(game, slot=0):
    own_mods(game, 1 << MOD_DEX_LOCK)
    slots = [0, 0, 0, 0]
    slots[slot] = MOD_DEX_LOCK + 1
    game.write("wModSlots", bytes(slots))


@pytest.mark.parametrize("options_mode", ["manual", "auto"])
def test_dex_lock_runs_when_no_prior_ko_and_overrides_options(town_state, options_mode):
    with Game() as game:
        game.load_state(town_state)
        equip_dex_lock(game)
        game.write("wPartyMon1Moves", [TACKLE, 0, 0, 0])
        game.write("wPartyMon1PP", bytes((10, 0, 0, 0)))
        game.write("wLastKOWildSpecies", b"\x00\x00")
        if options_mode == "auto":
            game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
            game.write("wAutoWildRun", b"\x00")
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x02"
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x00\x01")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=1500)
        assert game.read("wBattleMonPP")[0] == 10  # ran without attacking


def test_dex_lock_auto_kos_last_ko_species_and_runs_from_other(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [TACKLE, 0, 0, 0])
        game.write("wPartyMon1PP", bytes((10, 0, 0, 0)))
        # First KO a wild Vulpix manually (without Dex Tracker equipped): sets wLastKOWildSpecies
        start_wild_battle(game, enemy_species=VULPIX)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=6000, button="a")
        assert game.read("wLastKOWildSpecies", 2) == VULPIX.to_bytes(2, "little")

        # Equip Dex Lock and set Options to Wild = Run to confirm Dex Lock overrides Options
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [TACKLE, 0, 0, 0])
        game.write("wPartyMon1PP", bytes((10, 0, 0, 0)))
        game.write("wLastKOWildSpecies", VULPIX.to_bytes(2, "little"))
        equip_dex_lock(game, slot=3)
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        game.write("wAutoWildRun", b"\x01")
        state = game.save_state()

        # Matching species (Vulpix): auto-fights and KOs
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x01"
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=3000)
        assert game.read("wEnemyMonHP", 2) == b"\x00\x00"

        # Different species (Magikarp): auto-runs without attacking
        game.load_state(state)
        pp_before = game.read("wPartyMon1PP")[0]
        start_wild_battle(game, enemy_species=MAGIKARP, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x02"
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x00\x01")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=1500)
        assert game.read("wPartyMon1PP")[0] == pp_before


@pytest.mark.parametrize("species", [VULPIX, MAGIKARP], ids=["match", "mismatch"])
def test_dex_lock_goes_manual_on_shiny(town_state, species):
    with Game() as game:
        game.load_state(town_state)
        equip_dex_lock(game)
        game.write("wPartyMon1Moves", [TACKLE, 0, 0, 0])
        game.write("wPartyMon1PP", bytes((10, 0, 0, 0)))
        game.write("wLastKOWildSpecies", VULPIX.to_bytes(2, "little"))
        game.gb.hook_register(*game.symbol("BattleStartMessage"),
                              lambda _: game.write("wEnemyMonUnownForm", b"\x80"), None)
        start_wild_battle(game, enemy_species=species, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(400)
        assert game.read("wBattleMode") == b"\x01"
        assert game.read("wBattleMonPP")[0] == 10


def test_dex_lock_goes_manual_on_button_press(town_state):
    with Game() as game:
        game.load_state(town_state)
        equip_dex_lock(game)
        game.write("wPartyMon1Moves", [TACKLE, 0, 0, 0])
        game.write("wPartyMon1PP", bytes((10, 0, 0, 0)))
        game.write("wLastKOWildSpecies", VULPIX.to_bytes(2, "little"))
        start_wild_battle(game, enemy_species=MAGIKARP, menu_step=3)
        game.until(lambda: game.read("wInputType") == b"\xff", limit=120, step=1)
        game.press("b", 6, 0)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(400)
        assert game.read("wBattleMode") == b"\x01"


def test_dex_lock_unequipped_does_not_activate(town_state):
    with Game() as game:
        game.load_state(town_state)
        own_mods(game, 1 << MOD_DEX_LOCK)
        game.write("wModSlots", bytes(4))
        game.write("wLastKOWildSpecies", VULPIX.to_bytes(2, "little"))
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
