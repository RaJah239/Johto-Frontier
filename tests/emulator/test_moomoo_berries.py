"""Route 11 Barn Miltank healing: 7 Berries or 1 Gold Berry via vertical menu."""

import pytest

from battle_setup import queue_warp
from harness import Game
from opening import reach_town

OLIVINE_GROUP = 1
ROUTE_11_BARN = 9

BERRY = 0xAD
GOLD_BERRY = 0xAE

EVENT_HEALED_MOOMOO = 50
EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO = 52


def set_event_flag(game, flag):
    bank, addr = game.symbol("wEventFlags")
    offset = flag >> 3
    bit = 1 << (flag & 7)
    cur = game.gb.memory[bank, addr + offset]
    game.gb.memory[bank, addr + offset] = cur | bit


def get_event_flag(game, flag):
    bank, addr = game.symbol("wEventFlags")
    offset = flag >> 3
    bit = 1 << (flag & 7)
    return bool(game.gb.memory[bank, addr + offset] & bit)


def set_fruits(game, items):
    """Populate the Fruits pocket with [(item_id, qty), ...]."""
    game.write("wNumFruits", bytes((len(items),)))
    payload = bytearray()
    for item_id, qty in items:
        payload.extend((item_id, qty))
    payload.append(0xFF)
    game.write("wFruits", bytes(payload))


def fruit_qty(game, item_id):
    count = game.read("wNumFruits")[0]
    if count == 0:
        return 0
    raw = game.read("wFruits", count * 2)
    for i in range(count):
        if raw[i * 2] == item_id:
            return raw[i * 2 + 1]
    return 0


def open_berry_menu(game):
    """Talk to Miltank and advance until the Berry/Gold Berry/Cancel menu opens."""
    game.hits.clear()
    game.hook("VerticalMenu")
    game.press("a", 2, 20)
    game.until(lambda: "VerticalMenu" in game.hits, limit=600, button="a")
    game.tick(10)


def finish_script(game):
    """Advance dialogue until the overworld script finishes."""
    def idle():
        if game.read("wScriptMode") != b"\x00":
            return False
        game.tick(20)
        return game.read("wScriptMode") == b"\x00"

    for _ in range(40):
        if idle():
            return
        game.press("a", 2, 20)
    raise AssertionError("MoomooScript did not finish")


@pytest.fixture(scope="module")
def barn_state():
    """Standing below Miltank in Route 11 Barn, having talked to the farmer."""
    with Game() as game:
        reach_town(game)
        queue_warp(game, OLIVINE_GROUP, ROUTE_11_BARN, 3, 4)
        game.tick(300)
        game.press("up", 4, 15)
        assert game.read("wMapGroup", 2) == bytes((OLIVINE_GROUP, ROUTE_11_BARN))
        set_event_flag(game, EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO)
        game.write("wMooMooBerries", b"\x00")
        return game.save_state()


def test_cancel_and_b_do_not_consume_or_heal(barn_state):
    with Game() as game:
        game.load_state(barn_state)
        set_fruits(game, [(BERRY, 7), (GOLD_BERRY, 1)])

        # Select Cancel (option 3)
        open_berry_menu(game)
        game.press("down", 2, 10)
        game.press("down", 2, 10)
        game.press("a", 2, 20)
        finish_script(game)
        assert fruit_qty(game, BERRY) == 7
        assert fruit_qty(game, GOLD_BERRY) == 1
        assert game.read("wMooMooBerries")[0] == 0
        assert not get_event_flag(game, EVENT_HEALED_MOOMOO)

        # Press B to cancel
        open_berry_menu(game)
        game.press("b", 2, 20)
        finish_script(game)
        assert fruit_qty(game, BERRY) == 7
        assert fruit_qty(game, GOLD_BERRY) == 1
        assert not get_event_flag(game, EVENT_HEALED_MOOMOO)


def test_missing_berries_do_not_heal(barn_state):
    with Game() as game:
        game.load_state(barn_state)
        set_fruits(game, [])

        # Pick Berry with none in bag
        open_berry_menu(game)
        game.press("a", 2, 20)
        finish_script(game)
        assert game.read("wMooMooBerries")[0] == 0
        assert not get_event_flag(game, EVENT_HEALED_MOOMOO)

        # Pick Gold Berry with none in bag
        open_berry_menu(game)
        game.press("down", 2, 10)
        game.press("a", 2, 20)
        finish_script(game)
        assert game.read("wMooMooBerries")[0] == 0
        assert not get_event_flag(game, EVENT_HEALED_MOOMOO)


def test_one_gold_berry_heals_miltank(barn_state):
    with Game() as game:
        game.load_state(barn_state)
        set_fruits(game, [(GOLD_BERRY, 1)])

        open_berry_menu(game)
        game.press("down", 2, 10)
        game.press("a", 2, 20)
        finish_script(game)

        assert fruit_qty(game, GOLD_BERRY) == 0
        assert game.read("wMooMooBerries")[0] == 7
        assert get_event_flag(game, EVENT_HEALED_MOOMOO)


def test_seven_berries_heal_miltank(barn_state):
    with Game() as game:
        game.load_state(barn_state)
        set_fruits(game, [(BERRY, 7)])

        for expected in range(1, 8):
            open_berry_menu(game)
            game.press("a", 2, 20)
            finish_script(game)
            assert game.read("wMooMooBerries")[0] == expected
            assert fruit_qty(game, BERRY) == 7 - expected
            assert get_event_flag(game, EVENT_HEALED_MOOMOO) == (expected == 7)
