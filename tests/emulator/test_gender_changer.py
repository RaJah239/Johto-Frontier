"""Pokecenter 2F gender changer NPC: Yes swaps Chris and Kris (sprite and
colors) and swaps back on a second visit; No changes nothing."""

import pytest

from battle_setup import queue_warp
from harness import Game
from opening import reach_town

CABLE_CLUB, POKECENTER_2F = 13, 1


@pytest.fixture(scope="module")
def changer_state():
    with Game() as game:
        reach_town(game)
        queue_warp(game, CABLE_CLUB, POKECENTER_2F, 10, 4)
        game.tick(200)
        assert game.read("wMapGroup", 2) == bytes((CABLE_CLUB, POKECENTER_2F))
        game.press("right", 2, 20)  # face the NPC
        return game.save_state()


def look(game):
    slot = game.read("wPlayerPalette")[0] & 7
    return {
        "gender": game.read("wPlayerGender")[0] & 1,
        "sprite": game.read("wPlayerSprite")[0],
        "pal": game.read("wPlayerPalIndex")[0],
        "loaded": game.read("wLoadedObjPal0", 8)[slot],
    }


def talk(game, answer):
    game.hook("YesNoBox")
    game.hits.discard("YesNoBox")
    # advance the intro text to the yes/no box (A on its first frame is
    # not read), then pick the answer and finish
    game.until(lambda: "YesNoBox" in game.hits, limit=1000, button="a", step=8)
    game.tick(30)
    if answer == "no":
        game.press("down", 2, 20)
    game.press("a", 2, 20)
    game.until(lambda: not game.read("wScriptRunning")[0], limit=2000, button="a")
    game.tick(30)


def test_yes_toggles_gender_sprite_and_palette(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        boy = look(game)
        assert boy["gender"] == 0
        assert boy["loaded"] == boy["pal"]

        talk(game, "yes")
        girl = look(game)
        assert girl["gender"] == 1
        assert girl["sprite"] != boy["sprite"]
        assert girl["pal"] == boy["pal"] + 1  # PAL_OW_RED to PAL_OW_BLUE
        assert girl["loaded"] == girl["pal"]
        assert game.read("wMapGroup", 2) == bytes((CABLE_CLUB, POKECENTER_2F))
        assert game.read("wPlayerMapX", 2) == bytes((10 + 4, 4 + 4))

        talk(game, "yes")
        assert look(game) == boy


def test_no_keeps_gender(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        before = look(game)
        talk(game, "no")
        assert look(game) == before
