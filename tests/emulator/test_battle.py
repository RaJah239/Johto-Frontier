"""Initial Phase 2 battle regressions on disposable emulator instances."""

import pytest

from battle_setup import start_wild_battle
from harness import Game
from opening import reach_town


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_real_wild_battle_damages_enemy(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")
        maximum = int.from_bytes(game.read("wEnemyMonMaxHP", 2), "big")
        assert 0 < enemy_hp <= maximum
        assert game.read("wBattleMonMoves", 4) != b"\x00" * 4
        game.until(lambda: int.from_bytes(game.read("wEnemyMonHP", 2), "big")
                   < enemy_hp, limit=5000, button="a")
        assert game.read("wBattleTurnCount", 2) != b"\x00\x00"
