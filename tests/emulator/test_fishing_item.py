"""Fishing, Headbutt, and Rock Smash item encounters require wBattleResult == WIN."""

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


@pytest.mark.parametrize(
    "routine",
    ("FishingtItemEncounter", "HeadbuttItemEncounter", "RockItemEncounter"),
)
def test_encounter_item_blocked_on_run_or_loss(town_state, routine):
    with Game() as game:
        game.load_state(town_state)
        for result in (DRAW, DRAW | BATTLERESULT_BOX_FULL, LOSE):
            for _ in range(120):
                assert _roll_item(game, routine, result) == 0


@pytest.mark.parametrize(
    ("routine", "table_label", "rolls"),
    (
        ("FishingtItemEncounter", "FishingtItemEncounter.FishingItems", 120),
        ("HeadbuttItemEncounter", "HeadbuttItemEncounter.HeadbuttItems", 200),
        ("RockItemEncounter", "RockItemEncounter.RockItems", 120),
    ),
)
def test_encounter_item_allowed_on_win_and_box_full_capture(
    town_state, routine, table_label, rolls
):
    with Game() as game:
        game.load_state(town_state)
        valid_items = _table_items(game, table_label)
        assert valid_items
        for result in (WIN, WIN | BATTLERESULT_BOX_FULL):
            seen = {_roll_item(game, routine, result) for _ in range(rolls)}
            assert seen <= valid_items | {0}
            assert seen & valid_items, f"expected an item for {routine} result={result:#x}"
