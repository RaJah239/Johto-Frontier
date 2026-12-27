"""Learning a fifth move: the text goes straight to the move screen, no YES/NO."""

import pytest

from battle_setup import start_wild_battle
from harness import MOVES, Game
from opening import reach_town
from test_mods import move_to_start_entry, open_start_menu

GROWL, TACKLE, HYPER_BEAM, SURF = (MOVES[m] for m in ("GROWL", "TACKLE", "HYPER_BEAM", "SURF"))
FULL = (TACKLE, GROWL, HYPER_BEAM, SURF)
AUTO_WILD = 0x80  # wOptions5 bit 7: the AI fights, then lets go before a move is forgotten
RARE_CANDY = 0x20
STARTMENUITEM_PACK = 2
HEALTH = bytes((0x87, 0xA4, 0xA0, 0xAB, 0xB3, 0xA7))  # "Health": the level-up stats box


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def moves(game):
    return tuple(game.read("wPartyMon1Moves", 4))


def reach_trying_to_learn(game):
    """Win a wild battle with four moves known; stop at "is trying to learn"."""
    game.write("wPartyMon1Moves", list(FULL))
    game.write("wPartyMon1PP", bytes((10, 10, 10, 10)))
    game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
    start_wild_battle(game, menu_step=3)
    for name in ("ForgetMove", "ChooseMoveToReplace", "YesNoBox", "FadeOutToWhite"):
        game.hook(name)
    game.hits.clear()
    game.write("wBattleMonSpeed", b"\xff\xff")
    game.write("wEnemyMonHP", b"\x00\x01")  # one hit finishes it
    game.write("wEnemyMonLevel", b"\x32")  # a big EXP gain: levels with new moves
    game.until(lambda: "ForgetMove" in game.hits, limit=4000, step=1)


def open_move_screen(game):
    game.until(lambda: "ChooseMoveToReplace" in game.hits, limit=600, button="a", step=8)
    game.tick(60)  # the screen fades in and waits


def ask_stop_learning(game):
    """B on the move screen: "Stop learning X?" and its YES/NO."""
    game.hits.clear()
    game.until(lambda: "YesNoBox" in game.hits, limit=600, button="b", step=8)
    game.tick(30)


def test_backing_out_after_a_rare_candy_leaves_no_stats_box(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumItems", bytes((1, RARE_CANDY, 5, 0xFF)))
        game.write("wPartyMon1Level", bytes((9,)))
        game.write("wPartyMon1Moves", list(FULL))
        for name in ("ForgetMove", "ChooseMoveToReplace", "YesNoBox"):
            game.hook(name)
        open_start_menu(game)
        move_to_start_entry(game, STARTMENUITEM_PACK)
        game.press("a", 2, 90)  # the Pack, on the Rare Candy
        game.press("a", 2, 40)  # USE
        game.press("a", 2, 90)  # "Use on which?": the lead
        # level-up text and stats box, more candies until a move needs a slot
        game.until(lambda: "ForgetMove" in game.hits, limit=1500, button="a", step=30)
        assert HEALTH in game.read_raw("wTilemap", 20 * 18)  # the box is up
        open_move_screen(game)
        ask_stop_learning(game)  # back on the party menu: "Stop learning?"
        assert HEALTH not in game.read_raw("wTilemap", 20 * 18)
        assert moves(game) == FULL


def record_palettes_at_close(game):
    """At PartyMoveIcons_Close: (BG palettes all white, palette update applied)."""
    seen = []

    def check(_):
        white = set(game.read_raw("wBGPals2", 8 * 8)) == {0xFF}
        update = game.gb.memory[game.symbol("hCGBPalUpdate")[1]]  # HRAM has no bank
        seen.append((white, update == 0))
    game.gb.hook_register(*game.symbol("PartyMoveIcons_Close"), check, None)
    return seen


@pytest.mark.parametrize("button", ("a", "b"))  # forget Tackle, or back out
def test_move_screen_goes_white_before_its_icons_clear(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        open_move_screen(game)
        seen = record_palettes_at_close(game)
        game.until(lambda: seen, limit=300, button=button, step=8)
        assert seen == [(True, True)]


def test_trying_to_learn_text_opens_the_move_screen_without_a_yes_no(town_state):
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        open_move_screen(game)
        assert "YesNoBox" not in game.hits  # no "Delete an older move?" question
        assert moves(game) == FULL


def test_the_text_leads_straight_to_the_move_screen(town_state):
    """"X is / trying to learn / Y!" then "Choose a move to replace.": each box waits for one press, and the press on
    the last one opens the move screen, with no YES/NO in between."""
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        presses = 0
        while "ChooseMoveToReplace" not in game.hits:
            assert presses < 3
            game.tick(300)  # the box prints, then waits
            assert "ChooseMoveToReplace" not in game.hits
            game.press("a", 2, 0)
            presses += 1
            game.tick(30)
        assert presses == 3
        assert "YesNoBox" not in game.hits


def test_move_screen_opens_without_the_time_of_day_fade(town_state):
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        open_move_screen(game)
        # that fade tinted the battle screen and party menu for a few frames
        assert "FadeOutToWhite" not in game.hits


def test_no_to_stop_learning_reopens_the_move_screen_directly(town_state):
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        open_move_screen(game)
        ask_stop_learning(game)
        game.hits.clear()
        game.press("b", 2, 0)  # NO
        game.until(lambda: "ChooseMoveToReplace" in game.hits, limit=300, step=1)
        assert "ForgetMove" not in game.hits  # the "trying to learn" text was skipped
        assert moves(game) == FULL
        assert game.read("wBattleMode") == b"\x01"


def test_yes_to_stop_learning_keeps_the_old_moves(town_state):
    with Game() as game:
        game.load_state(town_state)
        reach_trying_to_learn(game)
        open_move_screen(game)
        ask_stop_learning(game)
        game.hits.clear()
        game.press("a", 2, 0)  # YES
        game.tick(300)
        assert "ChooseMoveToReplace" not in game.hits  # no press: the screen stays shut
        assert moves(game) == FULL
