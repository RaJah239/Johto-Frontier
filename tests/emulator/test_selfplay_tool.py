"""tools/selfplay_ai.py's lookahead player: its switches by choice go through the engine's PlayerSwitch."""
import sys
from pathlib import Path

from battle_lab import Lab, base_battle
from harness import ROM, SPECIES, Game

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "tools"))
import selfplay_ai as S  # noqa: E402


def test_a_lookahead_switch_puts_that_mon_out():
    switched, checked = [], []

    class Watched(S.Player):
        expect = None

        def battle_menu(self, x):
            super().battle_menu(x)
            if self.raw("wBattlePlayerAction")[0] == 2:
                self.expect = self.team[self.raw("wCurBattleMon")[0]].species
                switched.append(self.expect)

        def pick_move(self, x):
            if self.expect:
                checked.append(self.raw("wBattleMonSpecies")[0] == self.lab.game.mon_id(SPECIES[self.expect]))
                self.expect = None
            super().pick_move(x)

    player_class, S.Player = S.Player, Watched
    try:
        results = []
        with Game(ROM) as game:
            lab = Lab(game, base_battle(ROM.resolve()))
            for (a, b), add, sub in S.teams(3, 31, S.SETS + S.EXTRA_SETS):  # (the first ones with switches)
                for player_team, ai_team in ((a, b), (b, a)):
                    results.append(S.battle(lab, player_team, ai_team, "lookahead", add, sub, S.type_chart())[0])
    finally:
        S.Player = player_class
    assert "draw" not in results
    assert len(switched) >= 3
    assert sum(checked) >= len(checked) - 1  # (one can faint as it comes in)
