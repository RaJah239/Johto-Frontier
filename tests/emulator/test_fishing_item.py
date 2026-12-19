"""Fishing item encounters only roll after KO or capture (wBattleResult == WIN)."""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

WIN = 0
LOSE = 1
DRAW = 2
BATTLERESULT_BOX_FULL = 1 << 7


def _table_items(game, label):
    bank, addr = game.symbol(label)
    items = set()
    while True:
        weight = game.gb.memory[bank, addr]
        if weight == 0xFF:
            return items
        items.add(game.gb.memory[bank, addr + 1])
        addr += 2


def _roll_item(game, routine, battle_result):
    game.write("wBattleResult", bytes((battle_result,)))
    game.write("wScriptVar", b"\xff")
    call_rom_routine(game, routine)
    return game.read("wScriptVar")[0]


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_fishing_item_blocked_on_run_or_loss(town_state):
    with Game() as game:
        game.load_state(town_state)
        for result in (DRAW, DRAW | BATTLERESULT_BOX_FULL, LOSE):
            for _ in range(120):
                assert _roll_item(game, "FishingtItemEncounter", result) == 0


def test_fishing_item_allowed_on_win_and_box_full_capture(town_state):
    with Game() as game:
        game.load_state(town_state)
        valid_items = _table_items(game, "FishingtItemEncounter.FishingItems")
        assert valid_items
        for result in (WIN, WIN | BATTLERESULT_BOX_FULL):
            seen = {_roll_item(game, "FishingtItemEncounter", result) for _ in range(120)}
            assert seen <= valid_items | {0}
            assert seen & valid_items, f"expected a fishing item for result={result:#x}"


def test_headbutt_and_rock_item_encounters_preserved(town_state):
    with Game() as game:
        game.load_state(town_state)
        headbutt_items = _table_items(game, "HeadbuttItemEncounter.HeadbuttItems")
        rock_items = _table_items(game, "RockItemEncounter.RockItems")

        for _ in range(120):
            assert _roll_item(game, "HeadbuttItemEncounter", DRAW) == 0

        seen_headbutt = {
            _roll_item(game, "HeadbuttItemEncounter", WIN) for _ in range(200)
        }
        assert seen_headbutt <= headbutt_items | {0}
        assert seen_headbutt & headbutt_items

        # Rock Smash item rolls happen without a battle win.
        seen_rock = {_roll_item(game, "RockItemEncounter", DRAW) for _ in range(120)}
        assert seen_rock <= rock_items | {0}
        assert seen_rock & rock_items
