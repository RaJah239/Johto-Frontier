"""Script commands with 16-bit species and move operands (dw).

Places the operands in WRAM, points wScriptPos at them and calls each handler:
setmonval, setmoveval, loadwildmon, checkpoke, checkpokelevel and getmonname
(index 0 reads wScriptVar)."""

import pytest

from harness import Game

NUM_POKEMON, NUM_ATTACKS = 253, 253
BUFFER = "wStringBuffer5"


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def run(game, handler, operands, writes=None, reads=()):
    _, buf = game.symbol(BUFFER)
    w = {BUFFER: bytes(operands), "wScriptPos": bytes([buf & 0xFF, buf >> 8])}
    w.update(writes or {})
    regs = game.call(handler, writes=w, reads=[("wScriptPos", 2), *reads])
    pos = regs["wScriptPos"]
    assert pos[0] | pos[1] << 8 == buf + len(operands), handler
    return regs


def word(n):
    return [n & 0xFF, n >> 8]


def test_setmonval_and_setmoveval(game):
    for species in (1, 2, 100, NUM_POKEMON):
        regs = run(game, "Script_setmonval", word(species), reads=[("wScriptVar", 1)])
        assert game.mon_index(regs["wScriptVar"][0]) == species
    for move in (1, 57, NUM_ATTACKS):
        regs = run(game, "Script_setmoveval", word(move), reads=[("wScriptVar", 1)])
        assert game.move_index(regs["wScriptVar"][0]) == move


def test_loadwildmon(game):
    regs = run(game, "Script_loadwildmon", word(201) + [37],
               reads=[("wTempWildMonSpecies", 1), ("wCurPartyLevel", 1), ("wBattleScriptFlags", 1)])
    assert (regs["wTempWildMonSpecies"][0], regs["wCurPartyLevel"][0]) == (201, 37)
    assert regs["wBattleScriptFlags"][0] == 0x80


PARTY = {"wPartyCount": bytes([2]), "wPartySpecies": bytes([9, 120, 0xFF]),
         "wPartyMon1Level": bytes([20]), "wPartyMon2Level": bytes([45])}


@pytest.mark.parametrize("species,found", [(9, 1), (120, 1), (121, 0)])
def test_checkpoke(game, species, found):
    regs = run(game, "Script_checkpoke", word(species), writes=PARTY, reads=[("wScriptVar", 1)])
    assert regs["wScriptVar"][0] == found


@pytest.mark.parametrize("species,level,ok", [(120, 45, 1), (120, 46, 0), (9, 20, 1), (9, 21, 0), (7, 1, 0)])
def test_checkpokelevel(game, species, level, ok):
    regs = run(game, "Script_checkpokelevel", word(species) + [level], writes=PARTY,
               reads=[("wScriptVar", 1)])
    assert regs["wScriptVar"][0] == ok


@pytest.mark.parametrize("operand,script_var,want", [(77, 5, 77), (0, 133, 133)])
def test_getmonname(game, operand, script_var, want):
    regs = run(game, "Script_getmonname", word(operand) + [0],
               writes={"wScriptVar": bytes([game.mon_id(script_var)])}, reads=[("wNamedObjectIndex", 1)])
    assert game.mon_index(regs["wNamedObjectIndex"][0]) == want
