"""A script that makes an NPC follow the player stows the party follower
until the script ends."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine
from test_follower_palette import NORMAL_DVS, load_follower

FOLLOWER_OUT = 0
FOLLOWER_STOWED = 1
FOLLOWER_STOWED_SCRIPT = 2


def stow(game, start):
    # Not visible: RecallPartyFollower returns without playing the ball.
    game.write("wFollowerVisible", bytes((0,)))
    game.write("wFollowerStowed", bytes((start,)))
    call_rom_routine(game, "StowPartyFollowerForScript")
    return game.read("wFollowerStowed")[0]


def test_script_follow_stows_the_follower():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        load_follower(game, 1, NORMAL_DVS)
        assert stow(game, FOLLOWER_OUT) == FOLLOWER_STOWED_SCRIPT


def test_script_follow_keeps_an_existing_stow():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        load_follower(game, 1, NORMAL_DVS)
        assert stow(game, FOLLOWER_STOWED) == FOLLOWER_STOWED
