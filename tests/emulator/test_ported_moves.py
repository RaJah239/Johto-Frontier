"""Moves ported from chattycrystal: their effects in real wild battles, and the
tables that list moves by ID."""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import MOVES, ROOT, Game
from opening import reach_town

SPLASH = MOVES["SPLASH"]
BASE_STAT_LEVEL = 7


def moves_with_effect(effect):
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    return re.findall(rf"^\tmove (\w+),\s*{effect},", text, re.M)


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def begin(game, state, *, moves, enemy_moves=(SPLASH,)):
    """A wild battle at its first menu: the player's lead knows moves, the foe
    enemy_moves, and both have plenty of HP."""
    game.load_state(state)
    game.write("wPartyMon1Moves", [MOVES[m] for m in moves] + [0] * (4 - len(moves)))
    game.write("wPartyMon1PP", bytes((20,) * len(moves)) + bytes(4 - len(moves)))
    game.write("wPartyMon1Status", b"\x00")
    start_wild_battle(game)
    game.write("wEnemyMonMoves", list(enemy_moves) + [0] * (4 - len(enemy_moves)))
    game.write("wEnemyMonPP", bytes((20,) * len(enemy_moves)) + bytes(4 - len(enemy_moves)))
    for mon in ("wBattleMon", "wEnemyMon"):
        game.write(f"{mon}HP", b"\x01\x2c")
        game.write(f"{mon}MaxHP", b"\x01\x2c")


def take_turn(game, slot=0):
    game.hits.discard("BattleMenu")
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    for _ in range(slot):
        game.press("down", MENU_PRESS_FRAMES, 20)
    game.press("a", MENU_PRESS_FRAMES, 30)
    game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")


def hp(game, name):
    return int.from_bytes(game.read(name, 2), "big")


def test_every_trapping_move_has_its_trap_text():
    # BattleCommand_TrapTarget looks the move up in .Traps and assumes it's there
    text = (ROOT / "engine/battle/effect_commands.asm").read_text(encoding="utf-8")
    table = re.search(r"^\.Traps:\n((?:\tdw .*\n)+)", text, re.M).group(1)
    listed = re.findall(r"^\tdw (\w+),", table, re.M)
    assert set(moves_with_effect("EFFECT_TRAP_TARGET")) <= set(listed)


def count_calls(game, name):
    """A list that grows by one each time routine name runs."""
    calls = []
    game.gb.hook_register(*game.symbol(name), lambda _: calls.append(1), None)
    return calls


def test_dual_chop_hits_twice(town_state):
    with Game() as game:
        begin(game, town_state, moves=("DUAL_CHOP",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        hits = count_calls(game, "BattleCommand_ApplyDamage")
        before = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert len(hits) == 2
        assert hp(game, "wEnemyMonHP") < before


def frameset_bounds():
    """(FIRST_OAMSET2_FRAMESET, FIRST_DYNAMIC_FRAMESET)"""
    text = (ROOT / "constants/battle_anim_constants.asm").read_text(encoding="utf-8")
    block = text[text.index("\tconst BATTLE_ANIM_FRAMESET_"):text.index("DEF NUM_BATTLE_ANIM_FRAMESETS")]
    first = len(re.findall(r"^\tconst ", block[:block.index("DEF FIRST_OAMSET2_FRAMESET")], re.M))
    dynamic = re.findall(r"^\tconst (\w+)", block, re.M).index("BATTLE_ANIM_FRAMESET_POISON_JAB")
    return first, dynamic


@pytest.mark.parametrize("table", ["BattleAnimOAMData", "BattleAnimOAMData2"])
def test_framesets_pick_their_oamset_table(town_state, table):
    first, dynamic = frameset_bounds()
    framesets = {"BattleAnimOAMData": (first - 1, dynamic), "BattleAnimOAMData2": (first, dynamic - 1)}[table]
    if first == dynamic and table == "BattleAnimOAMData2":
        pytest.skip("no framesets use BattleAnimOAMData2 yet")
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        bank, base = game.symbol(table)
        for frameset in framesets:
            game.gb.memory[struct + 3] = frameset  # BATTLEANIMSTRUCT_FRAMESET_ID
            regs = game.call("GetBattleAnimOAMPointer", A=5, B=struct >> 8, C=struct & 0xFF)
            assert regs["HL"] == base + 5 * 4, frameset
