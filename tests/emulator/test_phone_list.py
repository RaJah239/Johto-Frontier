"""Park Balls must not share storage with the phone contact list.

wParkBallsRemaining used to be a label on wPhoneList[0]: starting the Bug-Catching
Contest wrote the ball count over the first contact, and the next phone check
read a contact ID that is not in PhoneContacts (a glitched call, then a crash).
"""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

CONTACT_LIST_SIZE = 10
NUM_PHONE_CONTACTS = 4


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


def test_park_balls_do_not_overlap_the_phone_list(town):
    game, snapshot = town
    game.load_state(snapshot)
    balls = game.symbol("wParkBallsRemaining")[1]
    phones = game.symbol("wPhoneList")[1]
    assert not phones <= balls < phones + CONTACT_LIST_SIZE + 1
    game.write("wPhoneList", bytes((1, 4)) + bytes(CONTACT_LIST_SIZE - 1))
    game.write("wParkBallsRemaining", b"\x14")
    assert game.read("wPhoneList", 2) == bytes((1, 4))


def test_sweep_clears_ids_that_are_not_contacts(town):
    game, snapshot = town
    game.load_state(snapshot)
    game.write("wPhoneList", bytes((20, 1, 5, 4, 255, 0, 3, 2, 99, 4, 0)))
    call_rom_routine(game, "SweepPhoneList")
    assert game.read("wPhoneList", CONTACT_LIST_SIZE + 1) == bytes(
        (0, 1, 0, 4, 0, 0, 3, 2, 0, 4, 0))
