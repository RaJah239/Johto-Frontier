"""Auto wild battle prototype: the AI plays the lead mon through the real menus."""

import pytest

from battle_setup import start_wild_battle
from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

GROWL, TACKLE, HYPER_BEAM = 0x53, 0xDE, 0x64
AUTO_WILD = 0x80  # wOptions5 bit 7


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def lead_moves(game, moves):
    game.write("wPartyMon1Moves", bytes(moves))
    game.write("wPartyMon1PP", bytes((10, 10, 10, 10)))


def wait_for_stream(game):
    # the menu is drawn first; the AI queues its presses just before polling
    game.until(lambda: game.read("wInputType") == b"\xff", limit=120, step=1)


def pp(game):
    return list(game.read("wBattleMonPP", 4))


def test_ai_picks_the_strongest_move_and_presses_the_real_menus(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        assert game.read("wAutoWildActive") == b"\x01"
        assert game.read("wInputType") == b"\xff"  # stream running
        game.write("wBattleMonSpeed", b"\xff\xff")  # first to act
        game.write("wEnemyMonHP", b"\xff\x03")  # survives
        cursor_rows = []
        for _ in range(300):
            row = game.read("wMenuCursorY")[0]
            if row and (not cursor_rows or cursor_rows[-1] != row):
                cursor_rows.append(row)
            if pp(game)[2] == 9:
                break
            game.tick(1)
        # the cursor visibly walked from Growl down to Hyper Beam
        # (the last row is the chosen slot: the menu decrements it on A)
        assert cursor_rows[-2:] == [3, 2], cursor_rows
        assert pp(game) == [10, 10, 9, 10]
        # the AI keeps control: no real press was needed
        assert game.read("wAutoWildActive") == b"\x01"


def test_real_button_press_hands_control_back(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        assert game.read("wInputType") == b"\xff"
        game.press("b", 6, 0)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(400)
        # the AI never fought, and stays out of the next menus too
        assert pp(game) == [10, 10, 10, 10]
        assert game.read("wInputType") == b"\x00"


def test_manual_mode_leaves_the_menus_alone(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        start_wild_battle(game, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(300)
        assert pp(game) == [10, 10, 10, 10]


@pytest.mark.parametrize("button, bit_after", [(0x10, AUTO_WILD), (0x20, AUTO_WILD), (0x00, 0)],
                         ids=["right", "left", "no-press"])
def test_wild_encounters_option_toggles_on_left_or_right(town_state, button, bit_after):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions5", b"\x00")
        game.gb.memory[game.symbol("hJoyPressed")[1]] = button
        call_rom_routine(game, "Options_WildEncounters")
        assert game.read("wOptions5")[0] & AUTO_WILD == bit_after
        assert game.read("wOptions5")[0] & ~AUTO_WILD == 0  # other options untouched

def test_ai_advances_text_and_finishes_the_battle_without_presses(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")  # one hit finishes it
        # no button is ever pressed from here: the AI picks, fights, and the
        # win text, EXP text and exit all advance by themselves
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=3000)
        assert game.read("wEnemyMonHP", 2) == b"\x00\x00"  # it was knocked out
        assert game.read("wOptions5")[0] & AUTO_WILD


def test_ai_advances_text_between_turns(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\xff\x03")  # survives
        game.write("wEnemyMonMoves", b"\xde\xde\xde\xde")
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.hits.discard("BattleMenu")
        game.until(lambda: "BattleMenu" in game.hits, limit=1500, step=1)
        # a whole turn ran, text included, and the AI is still in charge
        assert pp(game)[2] == 9
        assert game.read("wAutoWildActive") == b"\x01"