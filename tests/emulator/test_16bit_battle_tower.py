"""Battle Tower compact mons with 16-bit species and moves (bt_mon, 13 bytes).

Expands every pool record and checks species, item and moves, and checks that
the random pick lands on a record boundary of its pool."""

import pytest

from harness import MOVES, Game, NUM_POKEMON

RECORD = 13  # BATTLETOWER_MON_STRUCT_LENGTH
POOLS = [("BattleTowerPool_Elite", "BattleTowerPool_EliteEnd"),
         ("BattleTowerPool_Champ", "BattleTowerPool_ChampEnd"),
         ("BattleTowerMon_Mewtwo", "BattleTowerMon_MewtwoEnd")]
TEMP_MON = [("wBT_OTTempMon1", 6)]  # species, item, moves


def records(game, start, end):
    mem = game.gb.memory
    bank, a = game.symbol(start)
    _, b = game.symbol(end)
    assert (b - a) % RECORD == 0 and b > a
    word = lambda p: mem[bank, p] | mem[bank, p + 1] << 8
    return bank, [(p, word(p), mem[bank, p + 2], [word(p + 3 + 2 * i) for i in range(4)])
                  for p in range(a, b, RECORD)]


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture(scope="module")
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


@pytest.mark.parametrize("start,end", POOLS)
def test_expand_every_pool_record(game, start, end):
    bank, recs = records(game, start, end)
    for address, species, item, moves in recs:
        assert 0 < species <= NUM_POKEMON and all(m < len(MOVES) for m in moves)
        regs = game.call("ExpandBattleTowerCompactMonToTemp", limit=60, B=bank, HL=address,
                         reads=TEMP_MON)
        mon = regs["wBT_OTTempMon1"]
        got = (game.mon_index(mon[0]), mon[1], [game.move_index(m) for m in mon[2:6]])
        assert got == (species, item, moves), hex(address)


@pytest.mark.parametrize("challenge,pools", [(1, POOLS[:1]), (2, POOLS[:2])])
def test_random_pick_lands_on_a_record(game, challenge, pools):
    starts = {}
    for start, end in pools:
        bank, recs = records(game, start, end)
        for address, species, *_ in recs:
            starts[bank, address] = species
    for _ in range(40):
        regs = game.call("PickRandomBattleTowerCompactMon",
                         writes={"wBTChoiceOfLvlGroup": bytes([challenge])})
        key = (regs["B"], regs["HL"])
        assert key in starts, key
        assert game.mon_index(regs["A"]) == starts[key]
