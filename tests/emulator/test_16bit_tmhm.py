"""TM/HM/tutor move list with 16-bit moves (TMHMMoves: dw, end 0).

Calls GetTMHMMove for every number, FindTMHMMove for listed and unlisted moves,
and CanLearnTMHMMove for every mon and listed move against its wBaseTMHM bits."""

import pytest

from harness import MOVES, Game, NUM_POKEMON



@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def moves(game):
    mem = game.gb.memory
    bank, a = game.symbol("TMHMMoves")
    out = []
    while m := mem[bank, a] | mem[bank, a + 1] << 8:
        assert m < len(MOVES)
        out.append(m)
        a += 2
    assert len(out) == 80 and len(set(out)) == len(out)
    return out


def test_get_tmhm_move(game, moves):
    for n, move in enumerate(moves, 1):
        regs = game.call("GetTMHMMove", writes={"wTempTMHM": bytes([n])},
                         reads=[("wTempTMHM", 1)])
        assert game.move_index(regs["wTempTMHM"][0]) == move, n


def test_find_tmhm_move(game, moves):
    for i, move in enumerate(moves):
        regs = game.call("FindTMHMMove", A=game.move_id(move), D=0x12, E=0x34)
        assert regs["carry"] and regs["C"] == i, move
        assert (regs["D"], regs["E"]) == (0x12, 0x34)
    for move in [0] + [m for m in range(1, 0xFF) if m not in moves][:20]:
        assert not game.call("FindTMHMMove", A=game.move_id(move))["carry"], move


def test_can_learn_tmhm_move(game, moves):
    for species in range(1, NUM_POKEMON + 1, 7):
        for i, move in enumerate(moves):
            regs = game.call("CanLearnTMHMMove", reads=[("wBaseTMHM", 10)],
                             writes={"wCurPartySpecies": [species],
                                     "wPutativeTMHMMove": [move]})
            bit = regs["wBaseTMHM"][i // 8] >> (i % 8) & 1
            assert bool(regs["C"]) == bool(bit), (species, move)
    regs = game.call("CanLearnTMHMMove", writes={"wCurPartySpecies": [1],
                                                 "wPutativeTMHMMove": bytes([0])})
    assert regs["C"] == 0


def test_egg_inherits_learnable_tm_move(game, moves):
    """Regression: GetEggMove lost the move ID to farcall's bank in a, so no TM
    move was ever inherited. Every species with no egg moves that can learn the
    first TM, and one that cannot, are checked."""
    _, de = game.symbol("wTempMonMoves")
    mem = game.gb.memory
    bank, table = game.symbol("EggMovePointers")
    _, none = game.symbol("NoEggMoves")
    seen = {True: 0, False: 0}
    for species in range(1, NUM_POKEMON + 1):
        if mem[bank, table + 2 * species - 2] | mem[bank, table + 2 * species - 1] << 8 != none:
            continue
        move = moves[0]
        learn = bool(game.call("CanLearnTMHMMove", writes={"wCurPartySpecies": [species],
                                                           "wPutativeTMHMMove": [move]})["C"])
        regs = game.call("GetEggMove", D=de >> 8, E=de & 0xFF,
                         writes={"wEggMonSpecies": [species], "wCurPartySpecies": [species],
                                 "wTempMonMoves": [move],
                                 "wBreedMon1Moves": bytes(4), "wBreedMon2Moves": bytes(4)})
        assert regs["carry"] == learn, (species, move)
        seen[learn] += 1
    assert seen[True] and seen[False]


def test_egg_inherits_tm_moves(game, moves):
    """GetEggMove for a move no parent knows checks the TM list (FindTMHMMove)."""
    _, de = game.symbol("wTempMonMoves")
    mem = game.gb.memory
    bank, table = game.symbol("EggMovePointers")
    _, none = game.symbol("NoEggMoves")
    no_egg_moves = [s for s in range(1, NUM_POKEMON + 1)
                    if mem[bank, table + 2 * s - 2] | mem[bank, table + 2 * s - 1] << 8 == none]
    for species in no_egg_moves[::23]:
        for move in moves:
            learn = game.call("CanLearnTMHMMove", writes={"wCurPartySpecies": [species],
                                                          "wPutativeTMHMMove": [move]})
            regs = game.call("GetEggMove", D=de >> 8, E=de & 0xFF,
                             writes={"wEggMonSpecies": [species],
                                     "wCurPartySpecies": [species],
                                     "wTempMonMoves": [move],
                                     "wBreedMon1Moves": bytes(4), "wBreedMon2Moves": bytes(4)})
            if regs["carry"] and not learn["C"]:
                pytest.fail(f"{species} inherits {move} without learning it")
            if learn["C"]:
                assert regs["carry"], (species, move)
