"""Headbutt with Pokepics off shakes the tree without shifting the map."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from battle_setup import queue_script, queue_warp

POKE_PICS = 1  # wOptions4 bit: set = Pokepics off
SCREEN_WIDTH, SCREEN_HEIGHT = 20, 18
NEW_BARK_TOWN = (15, 4)


def visible_bg(game):
    """The 20x18 tiles the BG shows, read from vBGMap0 at the scroll offset."""
    m = game.gb.memory
    scx, scy = m[0xFF43] // 8, m[0xFF42] // 8
    return bytes(m[0, 0x9800 + ((scy + y) % 32) * 32 + (scx + x) % 32]
                 for y in range(SCREEN_HEIGHT) for x in range(SCREEN_WIDTH))


@pytest.mark.parametrize("script", ["AskHeadbuttScript", "AskTaurosHeadbuttScript"],
                         ids=["party", "tauros"])
def test_pokepics_off_headbutt_keeps_the_map_in_place(town_state, script):
    # regression: with Pokepics off the script skipped the pokepic's
    # reanchormap, so HideHeadbuttTree copied wTilemap to the corner of
    # vBGMap0 while the BG was still scrolled from walking: the screen showed
    # the map shifted until the shake ended
    with Game() as game:
        game.load_state(town_state)
        queue_warp(game, *NEW_BARK_TOWN, 6, 4)
        game.tick(120)
        assert game.read("wMapGroup", 2) == bytes(NEW_BARK_TOWN)
        game.write("wOptions4", bytes((game.read("wOptions4")[0] | 1 << POKE_PICS,)))
        for button, frames in (("down", 16), ("left", 16), ("down", 16)):
            game.press(button, frames, 20)
        assert game.read("wBGMapAnchor", 2) != b"\x00\x98", "walk left the BG anchored"

        shown = []
        game.gb.hook_register(*game.symbol("ShakeHeadbuttTree.loop"),
                              lambda _: shown or shown.append(
                                  (visible_bg(game), game.read("wTilemap", 360))), None)
        queue_script(game, script)
        game.tick(120)
        assert shown, "the tree never shook"
        bg, tilemap = shown[0]
        assert bg == tilemap, "the shake drew the map off its scroll position"
