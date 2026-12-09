"""M5d-1: battle mechanics with live moves held as permuted handles.

The same scenarios as the static battle tests (Mystic Dance, Protect) plus a forced
Struggle, run on the DYNAMIC_MOVES development build. Their expected results are the
production ones.
"""
import pytest

from harness import Game, HAS_MOVES
from opening import reach_town
from battle_setup import start_wild_battle
from test_m5c import static_ids
from test_m5d1 import prep

RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
H = {name: 17 + 11 * i for i, name in enumerate(['MYSTIC_DANCE', 'PROTECT', 'TACKLE', 'STRUGGLE'])}


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def setup(g, town, lead, enemy_moves=None):
    prep(g, town, {IDS[n]: H[n] for n in H})
    g.write('wPartyMon1Moves', bytes([H[lead], 0, 0, 0]))
    g.write('wPartyMon1PP', bytes([5, 0, 0, 0]))
    start_wild_battle(g)
    if enemy_moves:
        g.write('wEnemyMonMoves', bytes([H[enemy_moves]] * 4))
        g.write('wEnemyMonPP', bytes([0x20] * 4))


def test_mystic_dance_raises_special_attack_and_speed(town):
    with Game() as g:
        setup(g, town, 'MYSTIC_DANCE')
        assert g.read('wBattleMonMoves', 1) == bytes([H['MYSTIC_DANCE']])
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: g.read('wPlayerSpdLevel') == b'\x08' and g.read('wPlayerSAtkLevel') == b'\x08',
                limit=5000, button='a')


def test_protect_blocks_once_and_fails_when_repeated(town):
    with Game() as g:
        setup(g, town, 'PROTECT', 'TACKLE')
        g.write('wBattleMonSpeed', b'\xff\xff')
        g.write('wEnemyMonSpeed', b'\x01\x00')
        g.hits.discard('BattleMenu')

        def use():
            g.press('a', 2, 30)
            g.press('a', 2, 30)
            g.until(lambda: 'BattleMenu' in g.hits, limit=5000, button='a')
            g.hits.discard('BattleMenu')

        hp = int.from_bytes(g.read('wBattleMonHP', 2), 'big')
        g.hook('BattleMenu')
        use()
        assert int.from_bytes(g.read('wBattleMonHP', 2), 'big') == hp
        assert g.read('wPlayerProtectCount') == b'\x01'
        use()
        assert int.from_bytes(g.read('wBattleMonHP', 2), 'big') < hp
        assert g.read('wPlayerProtectCount') == b'\x00'


def test_forced_struggle_acquires_a_handle_and_hits(town):
    with Game() as g:
        setup(g, town, 'TACKLE', 'TACKLE')
        g.write('wBattleMonPP', bytes(4))  # nothing usable: Struggle
        g.write('wBattleMonSpeed', b'\xff\xff')
        enemy_hp = int.from_bytes(g.read('wEnemyMonHP', 2), 'big')
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.until(lambda: int.from_bytes(g.read('wEnemyMonHP', 2), 'big') < enemy_hp, limit=6000, button='a')
        handle = g.read('wCurPlayerMove')[0]
        raw = g.read('wMoveIndexTableEntries', 460)
        assert int.from_bytes(raw[2 * handle - 2:2 * handle], 'little') == IDS['STRUGGLE']
