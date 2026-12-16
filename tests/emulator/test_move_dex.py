"""Move Dex previews: B stops the animation and returns to the move list."""

import pytest

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

KEY_ITEM_POCKET = 2
MOVE_DEX, TYPE_CHART = 0x43, 0xB5
ABSORB, FLY = 0x01, 0x4A


@pytest.fixture(scope="module")
def move_list_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.hook("OpenAllMovesDetailsScreen")
        game.write("wLastPocket", bytes((KEY_ITEM_POCKET,)))
        game.write("wNumKeyItems", bytes((2, MOVE_DEX, TYPE_CHART, 0xFF)))
        game.press("start", 2, 40)
        game.press("down", 2, 10)
        game.press("down", 2, 10)
        game.press("a", 2, 90)  # Bag, on the Key Items pocket
        game.press("a", 2, 40)  # Move Dex
        game.press("a", 2, 40)  # Use
        game.until(lambda: "OpenAllMovesDetailsScreen" in game.hits, limit=300)
        game.tick(60)
        return game.save_state()


def count_calls(game, name):
    calls = []

    def record(_):
        calls.append(name)
        game.hits.add(name)

    game.gb.hook_register(*game.symbol(name), record, None)
    return calls


def back_at_list(game):
    game.hits.discard("MoveDetailsMenu_Run.input_loop")
    game.until(lambda: "MoveDetailsMenu_Run.input_loop" in game.hits, limit=3000)


def test_preview_plays_both_sides_without_b(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        cancels = count_calls(game, "RunMoveDexBattleAnimScript.wait_release")
        game.press("a", 2, 0)  # view Absorb
        back_at_list(game)
        assert len(anims) == 2
        assert not cancels


def test_b_stops_preview_and_stays_on_list(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        for name in ("MoveDetailsMenu_Run.input_loop", "MoveDetailsMenu_Run.carry"):
            game.hook(name)
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        cancels = count_calls(game, "RunMoveDexBattleAnimScript.wait_release")
        game.press("a", 2, 0)
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.tick(10)  # mid-animation on the player's side
        # Hold B past the cancel: the held press must not also close the list.
        game.press("b", 30, 0)
        back_at_list(game)
        game.tick(60)
        assert cancels
        assert len(anims) == 1  # the enemy side was skipped
        assert "MoveDetailsMenu_Run.carry" not in game.hits
        for name in ("hLCDCPointer", "hSCX", "hSCY"):
            assert game.gb.memory[game.symbol(name)[1]] == 0, name

        # The list still works afterwards: a fresh B closes it.
        game.press("b", 2, 30)
        assert "MoveDetailsMenu_Run.carry" in game.hits


def preview_fly(game):
    # The list is on Absorb; swap in Fly, which plays a charge phase first.
    # The caller saves and restores wMenuSelection around the preview.
    game.gb.hook_register(*game.symbol("MoveDetailsMenu_PreviewMove"),
                          lambda _: game.write("wMenuSelection", bytes((FLY,))),
                          None)
    game.press("a", 2, 0)


def test_fly_preview_plays_both_phases_on_both_sides(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        preview_fly(game)
        back_at_list(game)
        assert len(anims) == 4


def test_b_during_charge_phase_skips_the_rest(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        preview_fly(game)
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.tick(10)
        game.press("b", 8, 0)
        back_at_list(game)
        assert len(anims) == 1
        assert game.read("wMenuSelection") == bytes((ABSORB,))
