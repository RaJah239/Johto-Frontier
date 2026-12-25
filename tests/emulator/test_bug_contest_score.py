"""Bug Catching Contest player score (ContestScore).

Score = low bytes of Attack, Defense, Speed, Sp. Atk and Sp. Def, plus the DV
bonus (bit 1 of each DV: Def 16, Atk 8, Spc 4, Spd 1), plus 50 if shiny, plus
1 if holding an item. HP (max and remaining) is not counted."""

import pytest

from harness import Game

STATS = ("wContestMonAttack", "wContestMonDefense", "wContestMonSpeed",
         "wContestMonSpclAtk", "wContestMonSpclDef")
SHINY = 0x80  # MON_SHINY_F of the Unown form byte


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def score(game, *, species=0x0A, stats=(0, 0, 0, 0, 0), dvs=(0, 0), hp=0, max_hp=0,
          shiny=False, item=0):
    writes = {"wContestMonSpecies": [species], "wContestMonItem": [item],
              "wContestMonDVs": list(dvs), "wContestMonUnownForm": [SHINY if shiny else 0],
              "wContestMonHP": list(hp.to_bytes(2, "big")),
              "wContestMonMaxHP": list(max_hp.to_bytes(2, "big"))}
    for symbol, value in zip(STATS, stats):
        writes[symbol] = list(value.to_bytes(2, "big"))
    out = game.call("ContestScore", raw_writes=writes, reads=[("hProduct", 2)])
    hi, lo = out["hProduct"]
    return hi << 8 | lo


def test_no_mon_scores_zero(game):
    assert score(game, species=0, stats=(99,) * 5, max_hp=200, hp=200) == 0


def test_hp_is_not_counted(game):
    base = dict(stats=(40, 35, 50, 30, 30), dvs=(0x26, 0x32))
    expected = 40 + 35 + 50 + 30 + 30 + 29
    for hp, max_hp in ((0, 0), (1, 1), (60, 120), (255, 255), (300, 511)):
        assert score(game, hp=hp, max_hp=max_hp, **base) == expected, (hp, max_hp)


def test_stats_use_low_byte(game):
    assert score(game, stats=(0x0105, 0, 0, 0, 0)) == 5


@pytest.mark.parametrize("dvs, bonus", [
    ((0x00, 0x00), 0), ((0x02, 0x00), 16), ((0x20, 0x00), 8),
    ((0x00, 0x02), 4), ((0x00, 0x20), 1), ((0xFF, 0xFF), 29), ((0xDD, 0xDD), 0)])
def test_dv_bonus(game, dvs, bonus):
    assert score(game, dvs=dvs) == bonus


def test_shiny_and_item_bonus(game):
    assert score(game, shiny=True) == 50
    assert score(game, item=1) == 1
    assert score(game, shiny=True, item=1, stats=(10, 10, 10, 10, 10), max_hp=250, hp=250) == 101
