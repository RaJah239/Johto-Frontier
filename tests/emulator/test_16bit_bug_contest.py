"""Bug Catching Contest winners with 16-bit species (dw species, score per place).

Parses BugContestantPointers from ROM and runs ComputeAIContestantScores: every
placed contestant's mon and score must come from one of its three entries."""

import pytest

from harness import Game, NUM_POKEMON

NUM_BUG_CONTESTANTS = 10
PLACES = ("wBugContestFirstPlaceWinnerID", "wBugContestSecondPlaceWinnerID",
          "wBugContestThirdPlaceWinnerID")


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def contestants(game):
    mem = game.gb.memory
    bank, table = game.symbol("BugContestantPointers")
    word = lambda a: mem[bank, a] | mem[bank, a + 1] << 8
    out = {}
    for cid in range(2, NUM_BUG_CONTESTANTS + 2):
        entry = word(table + 2 * (cid - 1)) + 2
        mons = [(word(entry + 4 * i), word(entry + 4 * i + 2)) for i in range(3)]
        assert all(1 <= s <= NUM_POKEMON and 0 < score < 1000 for s, score in mons), cid
        out[cid] = mons
    return out


def test_ai_contestant_scores(game, contestants):
    placed = 0
    for _ in range(12):
        game.call("ClearContestResults")
        regs = game.call("ComputeAIContestantScores", reads=[(p, 4) for p in PLACES])
        scores = []
        for p in PLACES:
            cid, mon, hi, lo = regs[p]
            if not cid:
                continue
            placed += 1
            score = hi << 8 | lo
            assert any(game.mon_index(mon) == s and base <= score <= base + 7 for s, base in contestants[cid]), \
                (cid, mon, score)
            scores.append(score)
        assert scores == sorted(scores, reverse=True)
    assert placed
