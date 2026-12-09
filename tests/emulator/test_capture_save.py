"""Saving after catching wild Pokemon through the real route, on the production build.

Starting from the opening (three starters in the party), the player saves, then catches wild
Pokemon on Route 1 with a thrown ball and saves after each catch. The party fills at six, so
the last catch is sent to the PC box. Then: save again, cold reload through the Continue menu,
and compare the party (species words, moves, PP) and the box.
"""
import pytest

from harness import Game, ROOT, read_identity
from battle_setup import enter_route1_grass, traverse_route1_grass
from opening import reach_town
from test_debug_gift_save import continue_game, save_from_start_menu

CATCHES = 4  # 3 starters + 3 fill the party, the fourth goes to the PC

pytestmark = pytest.mark.skipif(not (ROOT / "johtofrontier.gbc").exists(),
                                reason="needs the production build")


def throw_ball_at_wild(game):
    """Weaken the wild Pokemon and throw a ball from the battle Pack."""
    for name in ("BattlePack.BallsPocketMenu", "PokeBallEffect.ThrowBallAnim"):
        game.hook(name)
        game.hits.discard(name)
    game.write("wEnemyMonHP", b"\x00\x01")
    game.press("right", 2, 30)
    game.press("a", 2, 30)
    game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits, limit=2000)
    game.press("a", 2, 30)
    game.press("a", 2, 30)
    game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits, limit=2000, button="a")
    game.until(lambda: game.read("wBattleMode") == b"\x00", limit=8000, button="b")


def state(game):
    n = game.read("wPartyCount")[0]
    return (n, read_identity(game, "wPartySpecies", 7),  # stable words: handles may renumber
            [game.read(f"wPartyMon{i}Moves", 4) for i in range(1, n + 1)],
            [game.read(f"wPartyMon{i}PP", 4) for i in range(1, n + 1)],
            game.read("sNewBox1Entries", 4))


def test_wild_catches_save_repeat_save_and_cold_reload():
    with Game(ram=b"\xff" * 0x8000) as game:
        reach_town(game)
        assert save_from_start_menu(game) == "saved"  # before any catch
        for _ in range(40):
            game.press("b", 2, 22)
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", bytes((1, 20, 0xff)))
        enter_route1_grass(game)
        for caught in range(1, CATCHES + 1):
            game.press("b", 2, 22)
            traverse_route1_grass(game)
            before = game.read("wPartyCount")[0]
            throw_ball_at_wild(game)
            if before < 6:
                assert game.read("wPartyCount")[0] == before + 1
            else:
                assert game.read("sNewBox1Entries", 1)[0] == 1  # sent to the PC
            assert save_from_start_menu(game) == "saved", f"save after catch {caught}"
        final = state(game)
        assert final[0] == 6 and final[4][0] == 1
        assert save_from_start_menu(game) == "saved"  # repeated save
        assert state(game) == final
        ram, rtc = game.export_cartridge()

    with Game(ram=ram, rtc=rtc) as game:
        continue_game(game)
        game.tick(60)
        assert state(game) == final
