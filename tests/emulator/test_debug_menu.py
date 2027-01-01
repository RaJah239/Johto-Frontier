"""The debug ROM's start menu Debug entry (at the top): Debug Basics, the
Freebies submenu's Give #mon, Give Item, Give Battle Pts and Give Stars editors,
Make Shiny and Give Pokerus
(engine/menus/debug_menu.asm), the Unlock Flags submenu, and B stopping
View Animations' sweep. The normal ROM has no Debug entry."""

import pytest

from battle_setup import MENU_PRESS_FRAMES, track_battle_menu_input
from harness import SPECIES, ROOT, Game
from test_16bit_move_checks import MOVES  # move indexes by name
from test_battle import town_state  # noqa: F401 (fixture)
from test_16bit_placeholders import encode_text, move_names

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"
NUM_ATTACKS = max(MOVES.values())  # the debug ROM has the release ROM's moves, past 255
needs_debug_rom = pytest.mark.skipif(not DEBUG_ROM.exists(), reason="debug ROM not built")

STARTMENUITEM_EXIT = 6
STARTMENUITEM_DEBUG = 14
MOVE_PP, MOVE_LENGTH = 5, 7


def visible_entries(game):
    items = game.read("wMenuItemsList", 16)
    return list(items[1:1 + items[0]])


def new_debug_game(game):
    """A new game in the debug ROM, up to its first overworld frame."""
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
    game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
    game.tick(30)


def move_to_start_entry(game, entry):
    entries = visible_entries(game)
    idx = entries.index(entry)
    cur = game.read("wMenuCursorPosition")[0] - 1
    row_diff = (idx >> 1) - (cur >> 1)
    button = "down" if row_diff > 0 else "up"
    for _ in range(abs(row_diff)):
        game.press(button, 2, 12)
    cur = game.read("wMenuCursorPosition")[0] - 1
    if (cur & 1) != (idx & 1):
        game.press("right", 2, 12)
    assert game.read("wMenuCursorPosition")[0] - 1 == idx


def open_debug_menu(game):
    game.press("start", 2, 60)
    entries = visible_entries(game)
    assert entries[0] == STARTMENUITEM_DEBUG
    move_to_start_entry(game, STARTMENUITEM_DEBUG)
    game.press("a", 2, 90)  # the Debug menu


MENU_FREEBIES, MENU_UNLOCK_FLAGS, MENU_VIEW_ANIMATIONS = 1, 5, 7  # rows below Debug Basics
FREEBIES_GIVE_EGG, FREEBIES_MAKE_SHINY, FREEBIES_GIVE_POKERUS = 1, 2, 3  # rows below Give #mon
FREEBIES_GIVE_ITEM, FREEBIES_GIVE_SCORE = 4, 5


def pick(game, downs, frames=60):
    for _ in range(downs):
        game.press("down", 2, 12)
    game.press("a", 2, frames)


def open_editor(game, downs, draw_hook="DebugGive_Draw"):
    """Pick Freebies' entry `downs` below Give #mon; wait for the editor."""
    open_debug_menu(game)
    pick(game, MENU_FREEBIES)
    for _ in range(downs):
        game.press("down", 2, 12)
    game.hook(draw_hook)
    game.hits.discard(draw_hook)
    game.press("a", 2, 0)
    game.until(lambda: draw_hook in game.hits, limit=300)
    game.tick(20)


def step(game, button, times=1, select=False):
    if select:
        game.gb.button_press("select")
    for _ in range(times):
        game.press(button, 2, 12)
    if select:
        game.gb.button_release("select")
        game.tick(4)


def move_pp(game, move):
    bank, moves = game.symbol("Moves")
    return game.gb.memory[bank, moves + (move - 1) * MOVE_LENGTH + MOVE_PP]


def mon_base_hp(game, index):
    bank, base = game.symbol("BaseData")
    size = game.symbol("wCurBaseDataEnd")[1] - game.symbol("wCurBaseData")[1]
    at = game.symbol("wBaseHP")[1] - game.symbol("wCurBaseData")[1]
    return game.gb.memory[bank, base + (index - 1) * size + at]


def party_mon(game, slot, field, length=1):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, address = game.symbol(f"wPartyMon1{field}")
    start = address + slot * size
    data = bytes(game.gb.memory[bank, start:start + length])
    to_index = {"Species": game.mon_index, "Moves": game.move_index}.get(field)
    return [to_index(b) for b in data] if to_index else data  # indexes, not IDs


def give_moves(game):
    """The Give #mon move rows: big-endian 16-bit move indexes."""
    data = game.read("wDebugGiveMoves", 8)
    return [int.from_bytes(data[i:i + 2], "big") for i in range(0, 8, 2)]


def test_no_debug_entry_in_the_normal_rom(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.press("start", 2, 60)
        assert STARTMENUITEM_DEBUG not in visible_entries(game)
        assert visible_entries(game)[-1] == STARTMENUITEM_EXIT


@needs_debug_rom
def test_b_in_the_debug_menu_reopens_the_start_menu():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_debug_menu(game)
        for name in ("StartMenu_Reopen", "StartMenu.GetInput",
                     "CloseWindow", "ReanchorBGMap_NoOAMUpdate"):
            game.hook(name)
            game.hits.discard(name)
        game.press("b", 2, 10)
        assert "StartMenu_Reopen" in game.hits
        assert "StartMenu.GetInput" in game.hits
        assert "CloseWindow" not in game.hits
        assert "ReanchorBGMap_NoOAMUpdate" not in game.hits
        entries = visible_entries(game)
        assert entries[game.read("wMenuCursorPosition")[0] - 1] == STARTMENUITEM_DEBUG
        # the reopened start menu still works: Debug opens the Debug menu again,
        # and B there comes back once more
        game.hook("Script_verticalmenu")
        game.hits.discard("Script_verticalmenu")
        game.press("a", 2, 90)
        assert "Script_verticalmenu" in game.hits
        for name in ("StartMenu_Reopen", "CloseWindow", "ReanchorBGMap_NoOAMUpdate"):
            game.hits.discard(name)
        game.press("b", 2, 10)
        assert "StartMenu_Reopen" in game.hits
        assert "CloseWindow" not in game.hits
        assert "ReanchorBGMap_NoOAMUpdate" not in game.hits


STARTMENUITEM_SAVE = 4


@needs_debug_rom
@pytest.mark.parametrize("entry", [STARTMENUITEM_SAVE, STARTMENUITEM_EXIT])
def test_closing_the_reopened_start_menu_does_not_rerun_the_debug_menu(entry):
    """Regression: after B in the Debug menu, Save or Exit reopened the Debug menu."""
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_debug_menu(game)
        game.press("b", 2, 60)  # the start menu, cursor on Debug
        move_to_start_entry(game, entry)
        game.hook("SaveGameData")
        game.hook("Script_verticalmenu")
        game.hits.discard("Script_verticalmenu")
        game.press("a", 2, 60)
        if entry == STARTMENUITEM_SAVE:
            game.until(lambda: "SaveGameData" in game.hits, limit=3000, button="a")
        game.tick(300)
        assert "Script_verticalmenu" not in game.hits


@needs_debug_rom
def test_give_mon_with_chosen_level_item_and_moves():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert game.read("wPartyCount")[0] == 0
        open_editor(game, 0)  # Give #mon
        assert game.read("wDebugGiveNumRows")[0] == 7

        step(game, "right", 3)                 # species 1 -> 4
        step(game, "right", select=True)       # +10 -> 14
        step(game, "down")
        step(game, "left")                     # level 100 (MAX_LEVEL) -> 99
        step(game, "down")
        step(game, "right")                    # held item 1
        step(game, "down")
        step(game, "right", 2)                 # move 1: 2
        step(game, "down")
        step(game, "left")                     # move 2: wraps to the last move
        assert game.read("wDebugGiveSpecies", 2) == b"\x00\x0e"  # big-endian index
        assert game.read("wDebugGiveLevel")[0] == 99
        assert game.read("wDebugGiveItem")[0] == 1
        moves = give_moves(game)
        assert moves == [2, NUM_ATTACKS, 0, 0]

        # up from the top row wraps to the bottom one
        step(game, "up", 4)
        assert game.read("wDebugGiveCursor")[0] == 0
        step(game, "up")
        assert game.read("wDebugGiveCursor")[0] == 6
        step(game, "down")

        game.press("a", 2, 60)  # give
        assert game.read("wPartyCount")[0] == 1
        assert game.read("wPartySpecies", 2) == bytes((14, 0xFF))
        assert party_mon(game, 0, "Level")[0] == 99
        assert party_mon(game, 0, "Item")[0] == 1
        assert party_mon(game, 0, "Moves", 4) == moves
        assert party_mon(game, 0, "PP", 4) == bytes((move_pp(game, moves[0]),
                                                     move_pp(game, moves[1]), 0, 0))
        assert game.read("wScriptVar")[0] == 1


@needs_debug_rom
def test_give_mon_without_moves_keeps_its_learnset_and_b_gives_nothing():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, 0)
        game.press("a", 2, 60)  # species 1, level 100, no moves picked
        assert game.read("wPartyCount")[0] == 1
        assert party_mon(game, 0, "Moves")[0] != 0
        assert party_mon(game, 0, "PP")[0] == move_pp(game, party_mon(game, 0, "Moves")[0])

        game.press("a", 2, 60)  # the text: back to #mon & Item
        game.hits.discard("DebugGive_Draw")
        game.press("a", 2, 0)   # Give #mon again
        game.until(lambda: "DebugGive_Draw" in game.hits, limit=300)
        game.tick(20)
        game.press("b", 2, 60)
        assert game.read("wPartyCount")[0] == 1
        assert game.read("wScriptVar")[0] == 0


EGG = 0xFE  # the party species list's Egg marker


@needs_debug_rom
def test_give_egg_of_any_species_and_b_gives_nothing():
    num_pokemon = len(SPECIES)
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, FREEBIES_GIVE_EGG)
        assert game.read("wDebugGiveNumRows")[0] == 1
        step(game, "left")                     # 1 wraps to the last species
        assert game.read("wDebugGiveSpecies", 2) == num_pokemon.to_bytes(2, "big")
        step(game, "right", 3)                 # wraps to 1, then 3
        assert game.read("wDebugGiveSpecies", 2) == b"\x00\x03"
        game.press("a", 2, 60)  # give
        assert game.read("wScriptVar")[0] == 1
        assert game.read("wPartyCount")[0] == 1
        assert game.read("wPartySpecies", 2) == bytes((EGG, 0xFF))
        assert party_mon(game, 0, "Species") == [3]
        assert party_mon(game, 0, "Level")[0] == 1  # EGG_LEVEL
        assert party_mon(game, 0, "HP", 2) == b"\x00\x00"
        assert party_mon(game, 0, "Moves")[0] != 0

        game.press("a", 2, 60)  # the text: back to Freebies, cursor on Give #mon
        game.hits.discard("DebugGive_Draw")
        game.press("down", 2, 12)
        game.press("a", 2, 0)   # Give Egg again
        game.until(lambda: "DebugGive_Draw" in game.hits, limit=300)
        game.tick(20)
        game.press("b", 2, 60)
        assert game.read("wPartyCount")[0] == 1
        assert game.read("wScriptVar")[0] == 0


@needs_debug_rom
def test_give_egg_with_a_full_party_gives_nothing():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        game.write("wPartyCount", bytes((6,)))  # checked before any party data
        open_editor(game, FREEBIES_GIVE_EGG)
        game.press("a", 2, 60)
        assert game.read("wScriptVar")[0] == 2
        assert game.read("wPartyCount")[0] == 6


MON_SHINY_MASK = 0x80


def set_party_unown_form(game, slot, value):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, address = game.symbol("wPartyMon1UnownForm")
    game.gb.memory[bank, address + slot * size] = value


@needs_debug_rom
def test_make_shiny_fails_without_pokemon():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert game.read("wPartyCount")[0] == 0
        open_debug_menu(game)
        pick(game, MENU_FREEBIES)
        game.hook("SelectMonFromPartyNoMap")
        game.hits.discard("SelectMonFromPartyNoMap")
        pick(game, FREEBIES_MAKE_SHINY)
        assert "SelectMonFromPartyNoMap" not in game.hits
        assert game.read("wScriptVar")[0] == 2
        # A dismisses the text and returns to Freebies
        game.hook("Script_verticalmenu")
        game.hits.discard("Script_verticalmenu")
        game.press("a", 2, 60)
        assert "Script_verticalmenu" in game.hits


@needs_debug_rom
def test_make_shiny_sets_shiny_bit_skips_eggs_and_b_cancels():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        # Give a normal mon (slot 0), an Egg (slot 1), and a second mon (slot 2)
        open_editor(game, 0)  # Give #mon
        game.press("a", 2, 60)
        game.press("a", 2, 60)  # back to Freebies
        game.hook("DebugGive_Draw")
        game.hits.discard("DebugGive_Draw")
        pick(game, FREEBIES_GIVE_EGG, 0)
        game.until(lambda: "DebugGive_Draw" in game.hits, limit=300)
        game.tick(20)
        game.press("a", 2, 60)
        game.press("a", 2, 60)  # back to Freebies
        game.hits.discard("DebugGive_Draw")
        pick(game, 0, 0)  # Give #mon
        game.until(lambda: "DebugGive_Draw" in game.hits, limit=300)
        game.tick(20)
        game.press("a", 2, 60)
        game.press("a", 2, 60)  # back to Freebies

        assert game.read("wPartyCount")[0] == 3
        # Seed known non-shiny form bytes (with low bits to verify preservation)
        set_party_unown_form(game, 0, 0x05)
        set_party_unown_form(game, 1, 0x03)
        set_party_unown_form(game, 2, 0x07)

        # 1. Pick slot 0 -> becomes shiny, low form bits preserved
        game.hook("PartyMenuSelect")
        game.hits.discard("PartyMenuSelect")
        pick(game, FREEBIES_MAKE_SHINY, 0)
        game.until(lambda: "PartyMenuSelect" in game.hits, limit=300)
        game.tick(30)
        game.press("a", 2, 90)
        assert game.read("wScriptVar")[0] == 1
        assert party_mon(game, 0, "UnownForm")[0] == (MON_SHINY_MASK | 0x05)
        assert party_mon(game, 1, "UnownForm")[0] == 0x03
        assert party_mon(game, 2, "UnownForm")[0] == 0x07
        game.press("a", 2, 60)  # dismiss text -> back to Freebies

        # 2. Pick slot 0 again -> already shiny, rejected without rewriting
        game.hits.discard("PartyMenuSelect")
        pick(game, FREEBIES_MAKE_SHINY, 0)
        game.until(lambda: "PartyMenuSelect" in game.hits, limit=300)
        game.tick(30)
        game.press("a", 2, 90)
        assert game.read("wScriptVar")[0] == 4
        assert party_mon(game, 0, "UnownForm")[0] == (MON_SHINY_MASK | 0x05)
        game.press("a", 2, 60)  # dismiss text -> back to Freebies

        # 3. Pick slot 1 (Egg) -> rejected, shiny bit stays clear
        game.hits.discard("PartyMenuSelect")
        pick(game, FREEBIES_MAKE_SHINY, 0)
        game.until(lambda: "PartyMenuSelect" in game.hits, limit=300)
        game.tick(30)
        game.press("down", 2, 12)
        game.press("a", 2, 90)
        assert game.read("wScriptVar")[0] == 3
        assert party_mon(game, 1, "UnownForm")[0] == 0x03
        game.press("a", 2, 60)  # dismiss text -> back to Freebies

        # 3. Press B in party menu -> cancels without modifying slot 2
        game.hits.discard("PartyMenuSelect")
        pick(game, FREEBIES_MAKE_SHINY, 0)
        game.until(lambda: "PartyMenuSelect" in game.hits, limit=300)
        game.tick(30)
        game.press("down", 2, 12)
        game.press("down", 2, 12)
        game.press("b", 2, 90)
        assert game.read("wScriptVar")[0] == 0
        assert party_mon(game, 2, "UnownForm")[0] == 0x07


E_ACUTE = 0xEA  # "é"
POKERUS_3_DAYS = 0xE0  # MON_CAUGHTBALL bits 7-5: had it, 3 days left


def set_party_caught_ball(game, slot, value):
    size = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    bank, address = game.symbol("wPartyMon1CaughtBall")
    game.gb.memory[bank, address + slot * size] = value


def textbox(game):
    return bytes(game.read("wTilemap", 20 * 18))[12 * 20:]


def pick_for_pokerus(game, slot=0, button="a"):
    """Freebies -> Give Pokerus; pick party slot `slot` (the party menu keeps its
    last cursor). Returns wScriptVar."""
    game.hook("PartyMenuSelect")
    game.hits.discard("PartyMenuSelect")
    pick(game, FREEBIES_GIVE_POKERUS, 0)
    game.until(lambda: "PartyMenuSelect" in game.hits, limit=300)
    game.tick(30)
    while game.read("wMenuCursorY")[0] - 1 != slot:
        game.press("down" if game.read("wMenuCursorY")[0] - 1 < slot else "up", 2, 12)
    game.press(button, 2, 90)
    return game.read("wScriptVar")[0]


@needs_debug_rom
def test_give_pokerus_infects_any_mon_but_an_egg_and_says_if_infected():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert game.read("wPartyCount")[0] == 0
        open_debug_menu(game)
        pick(game, MENU_FREEBIES)
        game.hook("SelectMonFromPartyNoMap")
        game.hits.discard("SelectMonFromPartyNoMap")
        pick(game, FREEBIES_GIVE_POKERUS)
        assert "SelectMonFromPartyNoMap" not in game.hits
        assert game.read("wScriptVar")[0] == 2  # "You have no #mon!"
        game.press("a", 2, 60)  # back to Freebies

        # a mon, an Egg and a mon
        for entry in (0, FREEBIES_GIVE_EGG, 0):
            game.hook("DebugGive_Draw")
            game.hits.discard("DebugGive_Draw")
            pick(game, entry, 0)
            game.until(lambda: "DebugGive_Draw" in game.hits, limit=300)
            game.tick(20)
            game.press("a", 2, 60)
            game.press("a", 2, 60)  # back to Freebies
        assert game.read("wPartyCount")[0] == 3
        set_party_caught_ball(game, 0, 0x05)  # ball 5, never had it
        set_party_caught_ball(game, 1, 0x02)  # the Egg
        set_party_caught_ball(game, 2, 0x83)  # ball 3, cured

        # 1. a clean mon catches it for 3 days, its ball kept
        assert pick_for_pokerus(game) == 1
        assert party_mon(game, 0, "CaughtBall")[0] == POKERUS_3_DAYS | 0x05
        assert encode_text("caught") in textbox(game)
        assert encode_text("Pok") + bytes((E_ACUTE,)) + encode_text("rus!") in textbox(game)
        game.press("a", 2, 60)

        # 2. again: already infected, unchanged
        assert pick_for_pokerus(game) == 4
        assert party_mon(game, 0, "CaughtBall")[0] == POKERUS_3_DAYS | 0x05
        assert encode_text("already infected!") in textbox(game)
        game.press("a", 2, 60)

        # 3. the Egg: refused
        assert pick_for_pokerus(game, 1) == 3
        assert party_mon(game, 1, "CaughtBall")[0] == 0x02
        assert encode_text("Egg") in textbox(game)
        game.press("a", 2, 60)

        # 4. a cured mon is infected again
        assert pick_for_pokerus(game, 2) == 1
        assert party_mon(game, 2, "CaughtBall")[0] == POKERUS_3_DAYS | 0x03
        game.press("a", 2, 60)

        # 5. B backs out
        set_party_caught_ball(game, 2, 0x83)
        assert pick_for_pokerus(game, 2, "b") == 0
        assert party_mon(game, 2, "CaughtBall")[0] == 0x83

@needs_debug_rom
def test_give_item_with_quantity():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, FREEBIES_GIVE_ITEM)
        assert game.read("wDebugGiveNumRows")[0] == 2
        step(game, "right")                # item 2
        step(game, "down")
        step(game, "right", select=True)   # quantity 1 -> 11
        step(game, "right")                # 12
        assert game.read("wDebugGiveQuantity")[0] == 12
        game.press("a", 2, 60)
        assert game.read("wScriptVar")[0] == 1
        found = []
        for pocket in ("wNumItems", "wNumBalls", "wNumFruits", "wNumBattles"):
            data = game.read(pocket, 1 + 2 * 40)
            pairs = [tuple(data[1 + 2 * i:3 + 2 * i]) for i in range(data[0])]
            found += [qty for item, qty in pairs if item == 2]
        assert found == [12]


@needs_debug_rom
def test_quantity_wraps_and_clamps():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, FREEBIES_GIVE_ITEM)
        step(game, "down")
        step(game, "left")                 # 1 wraps to 99
        assert game.read("wDebugGiveQuantity")[0] == 99
        step(game, "right")                # 99 wraps to 1
        assert game.read("wDebugGiveQuantity")[0] == 1
        step(game, "left", select=True)    # 1 - 10 wraps to 99
        step(game, "left", select=True)    # 89
        step(game, "right", select=True)   # 99, clamped at the top
        assert game.read("wDebugGiveQuantity")[0] == 99
        step(game, "left")
        step(game, "right", select=True)   # 98 + 10 clamps to 99
        assert game.read("wDebugGiveQuantity")[0] == 99


def read_score(game):
    return int.from_bytes(game.read("wBattlePoints", 3), "little")


def key_items(game):
    data = game.read("wNumKeyItems", 1 + 26)
    return list(data[1:1 + data[0]])


@needs_debug_rom
def test_give_score_adds_points_and_clamps():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert read_score(game) == 0
        assert key_items(game) == []

        # Open Freebies -> Give Battle Pts
        open_editor(game, FREEBIES_GIVE_SCORE, draw_hook="DebugGiveScore_Draw")
        title_row = game.read("wTilemap", 40)[20:40]
        assert title_row[2:17] == encode_text("Give Battle Pts")
        assert game.read("wDebugGiveCursor")[0] == 6  # starts on ones digit
        step(game, "up", times=5)          # ones = 5
        step(game, "left", times=3)        # thousands digit (index 3)
        assert game.read("wDebugGiveCursor")[0] == 3
        step(game, "up")                   # thousands = 1 -> 1,005

        # A gives points, gives no item, and stays in the Give Battle Pts menu
        game.hits.discard("DebugGiveScore_Draw")
        game.press("a", 2, 30)
        assert "DebugGiveScore_Draw" in game.hits
        assert read_score(game) == 1005
        assert key_items(game) == []

        # Pressing A again in the same menu adds another 1,005
        game.hits.discard("DebugGiveScore_Draw")
        game.press("a", 2, 30)
        assert "DebugGiveScore_Draw" in game.hits
        assert read_score(game) == 2010
        assert key_items(game) == []

        # Move to millions (index 0) and set 9,000,000 + existing 1,005 -> 9,001,005;
        # then add 9,001,005 again to exceed 9,999,999 and verify clamp
        step(game, "left", times=3)        # 3 -> 0 (millions)
        assert game.read("wDebugGiveCursor")[0] == 0
        step(game, "down")                 # 0 wraps to 9 -> 9,001,005
        game.press("a", 2, 30)
        assert read_score(game) == 9_003_015
        game.press("a", 2, 30)
        assert read_score(game) == 9_999_999
        assert key_items(game) == []

        # Edit a digit and exit with B -> returns to Freebies without adding
        game.hook("Script_verticalmenu")
        game.hits.discard("Script_verticalmenu")
        step(game, "up")
        game.press("b", 2, 30)
        assert "Script_verticalmenu" in game.hits
        assert read_score(game) == 9_999_999


FREEBIES_GIVE_STARS = 6


def star_set(game):
    """Which trainer card stars' events are set, red to gold."""
    bank, address = game.symbol("TrainerCard_PlaceStars.Stars")
    events = [int.from_bytes(bytes(game.gb.memory[bank, address + i * 5:address + i * 5 + 2]),
                             "little") for i in range(5)]
    flags = game.read("wEventFlags", events[-1] // 8 + 1)
    return [bool(flags[e // 8] & 1 << e % 8) for e in events]


@needs_debug_rom
def test_give_stars_sets_the_chosen_star_event():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert star_set(game) == [False] * 5
        open_editor(game, FREEBIES_GIVE_STARS, draw_hook="DebugGiveStars_Draw")
        title_row = game.read("wTilemap", 40)[20:40]
        assert title_row[2:12] == encode_text("Give Stars")
        assert game.read("wDebugGiveCursor")[0] == 0  # Red
        step(game, "right", 2)             # Yellow
        game.press("a", 2, 30)             # A gives and stays
        assert star_set(game) == [False, False, True, False, False]
        assert game.read("wTilemap", 20 * 7)[6 * 20 + 4:6 * 20 + 9] == encode_text("Given")
        step(game, "left", 3)              # wraps from Red to Gold
        assert game.read("wDebugGiveCursor")[0] == 4
        game.press("a", 2, 30)
        assert star_set(game) == [False, False, True, False, True]
        game.hook("Script_verticalmenu")
        game.hits.discard("Script_verticalmenu")
        game.press("b", 2, 30)             # back to Freebies
        assert "Script_verticalmenu" in game.hits
        assert star_set(game) == [False, False, True, False, True]


UNOWN = SPECIES["UNOWN"]
NUM_UNOWN = 26
STATUSFLAGS_POKEDEX_F, STATUSFLAGS_UNOWN_DEX_F = 0, 1
MAP_CARD, RADIO_CARD, PHONE_CARD, PAGER_CARD, START_MENU_WARP, OBTAINED = 0, 1, 2, 3, 4, 7
ALL_MODS = 0b1111111111111  # Healer Charm, Shiny Charm, Dex Tracker, Ambrosia, Nomad Sigil, Smoke Ball, Power Belt, Angler Pro, Pickup Loot, Dex Lock, Tree Shaker, Rock Breaker, Amulet Coin
DEBUG_BATTLE_F, DEBUG_ANIM_CANCELLED_F = 0, 2


def bits(*flags):
    return sum(1 << flag for flag in flags)


@needs_debug_rom
def test_debug_basics_gives_the_old_debug_radio_kit():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert game.read("wPartyCount")[0] == 0
        assert game.read("wPokegearFlags")[0] == 0
        open_debug_menu(game)
        game.hook("Script_warp")
        game.hook("GiveANickname_YesNo")
        pick(game, 0, 0)  # Debug Basics: everything, then the map reloads
        # no nickname prompts to answer: no buttons pressed
        game.until(lambda: "Script_warp" in game.hits, limit=6000)
        game.tick(60)
        assert "GiveANickname_YesNo" not in game.hits
        party = [
            ("GYARADOS", 50, ("ZEN_HEADBUTT", "SPLASH", "LOVELY_KISS", "EXTREMESPEED")),
            ("TYRANITAR", 50, ("CRUNCH", "STONE_EDGE", "EARTHQUAKE", "DRAGON_DANCE")),
            ("GENGAR", 50, ("SHADOW_BALL", "SLUDGE_BOMB", "THUNDERBOLT", "HYPNOSIS")),
            ("SCIZOR", 50, ("BULLET_PUNCH", "X_SCISSOR", "SWORDS_DANCE", "ROOST")),
            ("DRAGONITE", 50, ("OUTRAGE", "EXTREMESPEED", "FIRE_PUNCH", "DRAGON_DANCE")),
            ("LAPRAS", 50, ("SURF", "ICE_BEAM", "THUNDERBOLT", "CONFUSE_RAY")),
        ]
        assert game.read("wPartyCount")[0] == len(party)
        for slot, (species, level, names) in enumerate(party):
            assert party_mon(game, slot, "Species") == [SPECIES[species]]
            assert party_mon(game, slot, "Level")[0] == level
            assert (party_mon(game, slot, "Item")[0] != 0) == (slot != 0)
            # Move IDs from the move table (a raw index byte showed as the wrong move),
            # three PP Ups (ComputeMaxPP's +base/5 each, capped at 7) and full PP
            moves = [MOVES[name] for name in names]
            assert list(party_mon(game, slot, "Moves", 4)) == moves
            assert list(party_mon(game, slot, "PP", 4)) == [
                0xC0 | (pp + 3 * min(pp // 5, 7)) for pp in (move_pp(game, m) for m in moves)]
            # 252 EVs in every stat, with stats (and full HP) worked out from them
            assert list(party_mon(game, slot, "EVs", 6)) == [252] * 6
            base_hp = mon_base_hp(game, SPECIES[species])
            max_hp = ((base_hp + 15) * 2 + 252 // 4) * level // 100 + level + 10
            assert int.from_bytes(party_mon(game, slot, "MaxHP", 2), "big") == max_hp
            assert party_mon(game, slot, "HP", 2) == party_mon(game, slot, "MaxHP", 2)
        assert game.read("wTMsHMs")[0] == 10
        assert game.read("wStatusFlags")[0] & bits(STATUSFLAGS_POKEDEX_F)
        assert game.read("wPokegearFlags")[0] & 0x9F == bits(
            MAP_CARD, RADIO_CARD, PHONE_CARD, PAGER_CARD, START_MENU_WARP, OBTAINED)
        # every fly point (wVisitedSpawns bits 2-21: Route 22 to the Safari Zone Gate)
        visited = int.from_bytes(game.read_raw("wVisitedSpawns", 3), "little")
        assert [bit for bit in range(2, 22) if not visited >> bit & 1] == []


@needs_debug_rom
def test_unlock_flags_each_entry_and_b_backs_out_of_submenus():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert not game.read("wStatusFlags")[0] & bits(STATUSFLAGS_POKEDEX_F, STATUSFLAGS_UNOWN_DEX_F)
        assert game.read("wPokegearFlags")[0] == 0
        assert game.read("wModsOwned", 4) == bytes(4)
        open_debug_menu(game)
        pick(game, MENU_FREEBIES)
        game.press("b", 2, 60)        # back to the Debug menu, cursor on Debug Basics
        pick(game, MENU_UNLOCK_FLAGS)

        game.hook("Script_waitbutton")
        game.hook("Script_verticalmenu")

        def unlock(row):
            game.hits.discard("Script_waitbutton")
            pick(game, row, 0)
            # A through a three-line text's prompt
            game.until(lambda: "Script_waitbutton" in game.hits, limit=600, button="a")
            game.tick(30)
            game.hits.discard("Script_verticalmenu")
            game.press("a", 2, 0)     # back to Unlock Flags, cursor on #dex
            game.until(lambda: "Script_verticalmenu" in game.hits, limit=300)
            game.tick(30)

        unlock(0)                     # #dex
        assert game.read("wStatusFlags")[0] & bits(STATUSFLAGS_POKEDEX_F)
        assert game.read("wPokegearFlags")[0] == 0
        unlock(2)                     # #Gear: the Phone and Pager cards
        assert game.read("wPokegearFlags")[0] == bits(PHONE_CARD, PAGER_CARD, OBTAINED)
        unlock(3)                     # Map
        assert game.read("wPokegearFlags")[0] == bits(MAP_CARD, PHONE_CARD, PAGER_CARD, OBTAINED)
        unlock(4)                     # Radio
        assert game.read("wPokegearFlags")[0] == bits(
            MAP_CARD, RADIO_CARD, PHONE_CARD, PAGER_CARD, OBTAINED)
        assert game.read("wModsOwned", 4) == bytes(4)
        unlock(5)                     # Mods
        assert game.read("wModsOwned", 4) == ALL_MODS.to_bytes(4, "little")
        unlock(6)                     # Warp Menu
        assert game.read("wPokegearFlags")[0] & bits(START_MENU_WARP)
        assert not game.read("wStatusFlags")[0] & bits(STATUSFLAGS_UNOWN_DEX_F)

        # B leaves Unlock Flags for the Debug menu: Unlock Flags opens again from there
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] & ~1 & 0xFF,)))
        game.press("b", 2, 60)
        pick(game, MENU_UNLOCK_FLAGS)
        unlock(0)
        assert game.read("wStatusFlags")[0] & bits(STATUSFLAGS_POKEDEX_F)


@needs_debug_rom
def test_unown_dex_unlocks_unown_mode():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        assert not game.read("wStatusFlags")[0] & 1 << STATUSFLAGS_UNOWN_DEX_F
        open_debug_menu(game)
        pick(game, MENU_UNLOCK_FLAGS)
        pick(game, 1, 240)  # Unown Dex
        assert game.read("wStatusFlags")[0] & 1 << STATUSFLAGS_UNOWN_DEX_F
        assert game.read("wUnownDex", NUM_UNOWN) == bytes(range(1, NUM_UNOWN + 1))
        assert game.read("wFirstUnownSeen")[0] != 0
        index = UNOWN - 1
        for flags in ("wPokedexCaught", "wPokedexSeen"):
            assert game.read(flags, index // 8 + 1)[index // 8] & 1 << index % 8, flags


MENU_FILL_POKEDEX = 3


@needs_debug_rom
def test_fill_pokedex_sets_every_species_past_255():
    """It looped over 8-bit IDs 1..EGG-1, missing the species past them."""
    from harness import NUM_POKEMON
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        size = (NUM_POKEMON + 7) // 8
        for flags in ("wPokedexCaught", "wPokedexSeen"):
            assert game.read(flags, size) == bytes(size), flags
        open_debug_menu(game)
        game.hook("Script_waitbutton")
        pick(game, MENU_FILL_POKEDEX, 0)
        game.until(lambda: "Script_waitbutton" in game.hits, limit=1200)
        for flags in ("wPokedexCaught", "wPokedexSeen"):
            data = int.from_bytes(game.read(flags, size), "little")
            assert data == (1 << NUM_POKEMON) - 1, flags


@needs_debug_rom
def test_b_stops_the_animation_sweep():
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, 0)
        game.press("a", 2, 60)  # a level 100 mon to battle with
        game.press("a", 2, 60)  # back to #mon & Item
        game.press("b", 2, 60)  # back to the Debug menu
        for _ in range(MENU_VIEW_ANIMATIONS):
            game.press("down", 2, 12)

        animations = []
        game.gb.hook_register(*game.symbol("RunMoveDexBattleAnimScript"),
                              lambda _: animations.append(1), None)
        game.hook("DisplayUsedMoveText.done")
        track_battle_menu_input(game)
        game.press("a", 2, 60)  # View Animations: the text, then Yes
        game.until(lambda: "BattleMenuInput" in game.hits, limit=6000, button="a")
        # Fight, then the first move: the sweep
        game.until(lambda: animations, limit=1200, button="a", step=MENU_PRESS_FRAMES * 4)
        assert game.read("wDebugFlags")[0] & 1 << DEBUG_BATTLE_F

        # the hint sits on the textbox's bottom border
        bank, hint = game.symbol("DisplayUsedMoveText.CancelHint")
        want = bytes(game.gb.memory[bank, hint:hint + 9])
        row = game.read("wTilemap", 20 * 18)[17 * 20:18 * 20]
        assert row[9:18] == want

        # the stopped animation waits for B to be let go, as in the Move Dex
        game.press("b", 10, 0)
        game.until(lambda: "DisplayUsedMoveText.done" in game.hits, limit=600, step=1)
        assert len(animations) <= 2  # not ~500
        # regression: the sweep left its last move in place of the one picked
        assert game.read("wCurPlayerMove")[0] == party_mon(game, 0, "Moves")[0]
        assert game.read("wDebugFlags")[0] & (1 << DEBUG_BATTLE_F | 1 << DEBUG_ANIM_CANCELLED_F) == 0

@needs_debug_rom
def test_give_mon_species_row_wraps_over_its_16bit_index():
    num_pokemon = len(SPECIES)
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, 0)
        step(game, "left")                     # 1 wraps to the last species
        assert game.read("wDebugGiveSpecies", 2) == num_pokemon.to_bytes(2, "big")
        step(game, "right")                    # and back to 1
        assert game.read("wDebugGiveSpecies", 2) == b"\x00\x01"
        step(game, "left", select=True)        # 1 - 10 wraps to the last species
        step(game, "left", select=True)        # -10 from the last
        assert game.read("wDebugGiveSpecies", 2) == (num_pokemon - 10).to_bytes(2, "big")
        step(game, "right", select=True)       # +10 reaches the last
        step(game, "right", select=True)       # at the last: wraps to 1
        assert game.read("wDebugGiveSpecies", 2) == b"\x00\x01"


@needs_debug_rom
def test_give_mon_move_rows_reach_the_moves_past_255_and_wrap():
    """The move rows hold 16-bit indexes from 0 (none) to NUM_ATTACKS."""
    with Game(DEBUG_ROM) as game:
        new_debug_game(game)
        open_editor(game, 0)
        for _ in range(3):
            step(game, "down")                 # Move 1
        step(game, "left")                     # none wraps to the last move
        assert give_moves(game)[0] == NUM_ATTACKS
        step(game, "right")                    # and back to none
        assert give_moves(game)[0] == 0
        step(game, "left", select=True)        # none - 10 wraps to the last move
        step(game, "left", select=True)        # -10 from the last
        assert give_moves(game)[0] == NUM_ATTACKS - 10
        step(game, "right", select=True)       # +10 reaches the last
        assert give_moves(game)[0] == NUM_ATTACKS
        step(game, "right", select=True)       # at the last: wraps to none
        assert give_moves(game)[0] == 0
        step(game, "left", 3)                  # 256, 255, 254
        assert give_moves(game)[0] == NUM_ATTACKS - 2
        step(game, "down")
        step(game, "left")                     # Move 2: the last move
        assert give_moves(game) == [NUM_ATTACKS - 2, NUM_ATTACKS, 0, 0]
        # the row names the move past 255
        row = game.read("wTilemap", 20 * 18)[10 * 20:11 * 20]
        name = encode_text(move_names()[NUM_ATTACKS - 1])
        assert bytes(row[3:3 + len(name)]) == name

        game.press("a", 2, 60)  # give
        assert game.read("wScriptVar")[0] == 1
        moves = party_mon(game, 0, "Moves", 4)
        assert moves == [NUM_ATTACKS - 2, NUM_ATTACKS, 0, 0]
        assert list(party_mon(game, 0, "PP", 4)) == [move_pp(game, NUM_ATTACKS - 2),
                                                     move_pp(game, NUM_ATTACKS), 0, 0]
