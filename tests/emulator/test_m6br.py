"""M6b-R: restrictions, enemy PP and non-normal-hit effects for extended moves.

Real-move tests run on the builds without fixtures (static IDs on the static build,
handles through the harness adapters on the dynamic ones) and the extended ones on the
movedev build, so the two are compared under the same conditions. The effect fixtures are
words $09de, $0ade, $0bde, $0cde and $0dde: every one shares its low byte with TACKLE.
"""
from pathlib import Path

import pytest

from harness import Game, HAS_FIXTURES, HAS_MOVES
from test_m5d2b import town, TACKLE
from test_m5d1 import IDS, prep
from battle_setup import start_wild_battle

HARDEN = IDS['HARDEN']
FX = dict(sleep=0x09de, atkup=0x0ade, heal=0x0bde, prio=0x0cde, dance=0x0dde)
REAL = dict(sleep='SING', atkup='SWORDS_DANCE', heal='RECOVER', prio='QUICK_ATTACK', dance='DRAGON_DANCE')
# live handles, unrelated to the words and their low bytes
HANDLE = {TACKLE: 5, HARDEN: 7, 255: 200, 256: 3, 257: 111, 511: 12, 512: 13, 4095: 229,
          FX['sleep']: 21, FX['atkup']: 22, FX['heal']: 23, FX['prio']: 24, FX['dance']: 25}
WORD = {h: w for w, h in HANDLE.items()}
EXT = HAS_FIXTURES and HAS_MOVES  # the extended-word fixtures need both the species fixtures and the dynamic move build

fixtures = pytest.mark.skipif(not (HAS_MOVES and HAS_FIXTURES), reason='needs the synthetic extended words (make movedev)')
real_moves = pytest.mark.skipif(EXT, reason='the real-move comparison runs on the builds without fixtures')
BASE = 7  # BASE_STAT_LEVEL
EFFECT = dict(sleep='EFFECT_SLEEP', atkup='EFFECT_ATTACK_UP_2', heal='EFFECT_HEAL', prio='EFFECT_PRIORITY_HIT',
              dance='EFFECT_DRAGON_DANCE')


def effect_id(name):
    index = -1
    for line in (Path(__file__).parents[2] / 'constants/move_effect_constants.asm').read_text().splitlines():
        if line.strip() == 'const_def':
            index = 0
        elif line.strip().startswith('const EFFECT_') and index >= 0:
            if line.split()[1] == name:
                return index
            index += 1
    raise KeyError(name)


def hb(word):
    """The byte a move slot holds for this word: a live handle on movedev, the static ID elsewhere
    (the harness adapters translate it on the dynamic production builds)."""
    return HANDLE[word] if EXT and word else word


def put(g, label, words):
    words = list(words) + [0] * (4 - len(words))
    g.write(label, bytes(hb(w) for w in words))


def cur(g, label):
    raw = g.read(label)[0]
    return WORD.get(raw, raw) if EXT else raw


def enter(g, town, player, enemy=(), enemy_pp=0x20):
    """A wild battle where neither side can faint, with the given move words."""
    if EXT:
        prep(g, town, HANDLE)
    else:
        g.load_state(town)
    start_wild_battle(g)
    for side in ('Enemy', 'Battle'):
        g.write(f'w{side}MonHP', (999).to_bytes(2, 'big'))
        g.write(f'w{side}MonMaxHP', (999).to_bytes(2, 'big'))
    put(g, 'wBattleMonMoves', player)
    g.write('wBattleMonPP', bytes([0x20] * len(player) + [0] * (4 - len(player))))
    if enemy:
        put(g, 'wEnemyMonMoves', enemy)
        pp = list(enemy_pp) if isinstance(enemy_pp, (list, tuple)) else [enemy_pp] * len(enemy)
        g.write('wEnemyMonPP', bytes(pp) + bytes(4 - len(pp)))
        g.write('wWildMonPP', bytes(pp) + bytes(4 - len(pp)))


def turn(g, downs=0, limit=8000):
    """Fight, press down (the cursor keeps its last slot), choose, and run the turn to the next battle menu."""
    g.hook('BattleMenu')
    g.hits.discard('BattleMenu')
    g.press('a', 2, 30)
    for _ in range(downs):
        g.press('down', 2, 30)
    g.press('a', 2, 30)
    g.until(lambda: 'BattleMenu' in g.hits, limit=limit, button='a')


# ---- 1. the AI never chooses the disabled move, whichever slot holds it ----

def ai_choice(g, st, words, slot, cls=1):
    g.load_state(st)
    g.write('wBattleMode', b'\x02')
    g.write('wTrainerClass', bytes([cls]))
    put(g, 'wEnemyMonMoves', words)
    g.write('wEnemyMonPP', bytes([0x20] * len(words) + [0] * (4 - len(words))))
    g.write('wEnemyDisabledMove', bytes([hb(words[slot])]))
    g.write('wEnemyDisableCount', bytes([(slot + 1) << 4 | 5]))  # the slot lives in the high nibble
    g.write('wEnemyMonSpeed', b'\xff\xff')
    turn(g)
    return cur(g, 'wCurEnemyMove')


PAIRS_REAL = [('EMBER', 'THUNDERBOLT'), ('THUNDERBOLT', 'TACKLE'), ('SURF', 'THUNDERBOLT'), ('TACKLE', 'THUNDERBOLT')]
PAIRS_EXT = [(255, 511), (256, 512), (4095, 257), (511, 255)]


@real_moves
def test_ai_never_picks_the_disabled_move_whichever_slot_holds_it(town):
    with Game() as g:
        enter(g, town, [HARDEN])
        st = g.save_state()
        for a, b in PAIRS_REAL:
            first, second = IDS[a], IDS[b]
            assert ai_choice(g, st, [first, second], 0) == second, (a, b)
            assert ai_choice(g, st, [first, second], 1) == first, (a, b)


@fixtures
def test_ai_never_picks_the_disabled_extended_move_whichever_slot_holds_it(town):
    with Game() as g:
        enter(g, town, [HARDEN])
        st = g.save_state()
        for a, b in PAIRS_EXT:
            for cls in (1, 5):
                assert ai_choice(g, st, [a, b], 0, cls) == b, (a, b)
                assert ai_choice(g, st, [a, b], 1, cls) == a, (a, b)


# ---- 2. the enemy pays PP for the slot it used ----

PP_PAIRS = [(256, 512), (512, 256), (255, 511), (4095, 257), (FX['sleep'], TACKLE), (TACKLE, FX['heal']),
            (FX['atkup'], FX['dance'])]


@fixtures
@pytest.mark.parametrize('first, second', PP_PAIRS)
@pytest.mark.parametrize('slot', [0, 1])
def test_enemy_pays_pp_for_the_slot_it_used_even_with_the_same_low_byte(town, first, second, slot):
    with Game() as g:
        pp = [0, 0]
        pp[slot] = 12
        enter(g, town, [HARDEN], [first, second], enemy_pp=pp)
        g.write('wEnemyMonSpeed', b'\xff\xff')
        turn(g)
        assert cur(g, 'wCurEnemyMove') == (first, second)[slot]
        assert g.read('wCurEnemyMoveNum')[0] == slot
        expect = bytes([pp[0] - (slot == 0), pp[1] - (slot == 1)]) + bytes(2)
        assert g.read('wEnemyMonPP', 4) == expect  # the other slot, same low byte or not, is untouched
        assert g.read('wWildMonPP', 4) == expect


# ---- 3. effects of extended moves, used by the player and by the enemy ----

def observed(g, kind, user):
    if kind == 'sleep':
        return g.read('wBattleMonStatus' if user == 'Enemy' else 'wEnemyMonStatus')[0] & 7 != 0
    if kind == 'atkup':
        return g.read(f'w{user}AtkLevel')[0] == BASE + 2
    if kind == 'dance':
        return g.read(f'w{user}AtkLevel')[0] == BASE + 1 and g.read(f'w{user}SpdLevel')[0] == BASE + 1
    hp = int.from_bytes(g.read('wEnemyMonHP' if user == 'Enemy' else 'wBattleMonHP', 2), 'big')
    return hp >= 100 + 499 - 80  # healed half of 999, less what the other side's Tackle took


def run_effect(g, kind, user):
    """The user's side uses the fixture, again if it missed."""
    if kind == 'heal':
        g.write('wEnemyMonHP' if user == 'Enemy' else 'wBattleMonHP', (100).to_bytes(2, 'big'))
    for _ in range(4):
        g.write('wEnemyMonSpeed', b'\xff\xff' if user == 'Enemy' else b'\x00\x01')
        g.write('wBattleMonSpeed', b'\x00\x01' if user == 'Enemy' else b'\xff\xff')
        turn(g)
        if observed(g, kind, user):
            return True
    return False


NO_PRIO = [k for k in FX if k != 'prio']


@fixtures
@pytest.mark.parametrize('kind', NO_PRIO)
def test_player_uses_an_extended_effect_move(town, kind):
    with Game() as g:
        enter(g, town, [FX[kind], TACKLE], [TACKLE])
        assert run_effect(g, kind, 'Player')
        assert cur(g, 'wCurPlayerMove') == FX[kind]
        assert g.read('wPlayerMoveStructEffect')[0] == effect_id(EFFECT[kind])
        assert g.read('wBattleMonPP', 2)[1] == 0x20 and g.read('wBattleMonPP')[0] < 0x20  # its own slot paid


@fixtures
@pytest.mark.parametrize('kind', NO_PRIO)
def test_enemy_uses_an_extended_effect_move(town, kind):
    with Game() as g:
        enter(g, town, [HARDEN], [FX[kind]])
        assert run_effect(g, kind, 'Enemy')
        assert cur(g, 'wCurEnemyMove') == FX[kind]
        assert g.read('wEnemyMoveStructEffect')[0] == effect_id(EFFECT[kind])
        assert g.read('wEnemyMonPP')[0] < 0x20 and g.read('wWildMonPP')[0] < 0x20


def order(g):
    """hBattleTurn of each move as it is paid for: 0 = player, 1 = enemy."""
    calls = []
    address = g.symbol('hBattleTurn')[1]
    g.gb.hook_register(*g.symbol('DoTurn_PayForMove'), lambda _: calls.append(g.gb.memory[address]), None)
    return calls


@fixtures
@pytest.mark.parametrize('side', ['Player', 'Enemy'])
@pytest.mark.parametrize('move, goes_first', [(FX['prio'], True), (256, False)])
def test_priority_extended_move_goes_first_only_because_of_its_effect(town, side, move, goes_first):
    """The user is the slower side: only the priority record overtakes the faster Tackle."""
    with Game() as g:
        enter(g, town, [move] if side == 'Player' else [TACKLE], [TACKLE] if side == 'Player' else [move])
        g.write('wBattleMonSpeed', b'\x00\x01' if side == 'Player' else b'\xff\xff')
        g.write('wEnemyMonSpeed', b'\xff\xff' if side == 'Player' else b'\x00\x01')
        calls = order(g)
        turn(g)
        user = 0 if side == 'Player' else 1
        assert calls[:2] == ([user, 1 - user] if goes_first else [1 - user, user])


@fixtures
def test_same_low_byte_words_run_their_own_effects_in_one_battle(town):
    """TACKLE, FIXATKUP and FIXDANCE share the low byte $de: each turn follows the word chosen."""
    with Game() as g:
        enter(g, town, [TACKLE, FX['atkup'], FX['dance']], [TACKLE])
        g.write('wBattleMonSpeed', b'\xff\xff')
        seen = []
        for slot in range(3):
            turn(g, int(slot > 0))  # slot 0, then one step down each time
            seen.append((cur(g, 'wCurPlayerMove'), g.read('wPlayerMoveStructEffect')[0],
                         g.read('wPlayerAtkLevel')[0], g.read('wPlayerSpdLevel')[0]))
        assert seen == [(TACKLE, effect_id('EFFECT_NORMAL_HIT'), BASE, BASE),
                        (FX['atkup'], effect_id('EFFECT_ATTACK_UP_2'), BASE + 2, BASE),
                        (FX['dance'], effect_id('EFFECT_DRAGON_DANCE'), BASE + 3, BASE + 1)]


# ---- 4. the AI answers the effect, not the word: the same choices as the real equivalent ----

# (enemy HP, player HP, player status, player slower)
SITUATION = {'full': (999, 999, 0, False), 'critical': (20, 999, 0, False), 'ko1': (1, 999, 0, False),
             'psleep': (999, 999, 2, False), 'plow_fast': (999, 1, 0, False), 'plow_slow': (999, 1, 0, True)}
# E = the effect move was chosen, t = TACKLE: classes 1 and 5, the effect move in slot 0 then in slot 1.
# 'tie' = equal scores, so the pick is a fixed slot chosen by the random seed (EtEt or tEtE).
EXPECTED = {
    'heal': dict.fromkeys(SITUATION, 'tttt'),
    'dance': dict.fromkeys(SITUATION, 'tttt'),
    'sleep': dict(full='tie', critical='tie', ko1='tie', psleep='tttt', plow_fast='tttt', plow_slow='tttt'),
    'atkup': dict(full='EEEE', critical='EEEE', ko1='EEEE', psleep='EEEE', plow_fast='tttt', plow_slow='tttt'),
    'prio': dict.fromkeys(SITUATION, 'tie'),
}


def ai_pattern(g, st, effect_move, situation):
    enemy_hp, player_hp, player_status, player_slow = situation
    out = ''
    for cls in (1, 5):
        for slot in (0, 1):
            g.load_state(st)
            for side, hp in (('Enemy', enemy_hp), ('Battle', player_hp)):
                g.write(f'w{side}MonHP', hp.to_bytes(2, 'big'))
                g.write(f'w{side}MonMaxHP', (999).to_bytes(2, 'big'))
            g.write('wBattleMonStatus', bytes([player_status]))
            g.write('wBattleMode', b'\x02')
            g.write('wTrainerClass', bytes([cls]))
            put(g, 'wEnemyMonMoves', [effect_move, TACKLE] if slot == 0 else [TACKLE, effect_move])
            g.write('wEnemyMonPP', b'\x20\x20\x00\x00')
            g.write('wEnemyMonSpeed', b'\x00\x01' if player_slow else b'\xff\xff')
            g.write('wBattleMonSpeed', b'\xff\xff' if player_slow else b'\x00\x01')
            turn(g)
            out += 'E' if cur(g, 'wCurEnemyMove') == effect_move else 't'
    return out


@pytest.mark.parametrize('kind', list(EXPECTED))
def test_ai_chooses_an_effect_move_as_it_does_its_real_equivalent(town, kind):
    """The static, staticmoves and production builds run SING, SWORDS_DANCE, RECOVER, QUICK_ATTACK and
    DRAGON_DANCE; movedev runs the extended words with the same records. All match one table."""
    with Game() as g:
        enter(g, town, [HARDEN])
        st = g.save_state()
        word = FX[kind] if EXT else IDS[REAL[kind]]
        got = {name: ai_pattern(g, st, word, s) for name, s in SITUATION.items()}
        assert got == {name: got[name] if want == 'tie' and got[name] in ('EtEt', 'tEtE') else want
                       for name, want in EXPECTED[kind].items()}


# ---- 5. the breeding fix on the builds without extended words ----

@real_moves
def test_egg_inherits_every_tm_and_hm_the_species_can_learn_from_a_parent(town):
    """The TM/HM branch of the inheritance scan, with real moves: static ID on the static build, handles
    on the dynamic ones. A move that is in no list of the species is never inherited."""
    from test_m5b import inherits, sp, tmhm_old_table
    old = tmhm_old_table()
    with Game() as g:
        g.load_state(town)
        for species in (1, 25, 100, 200):
            h = sp(g, species)
            g.write('wCurPartySpecies', bytes([h]))
            flags = None
            for n, move in enumerate(old, 1):
                g.write('wCurPartySpecies', bytes([h]))
                if flags is None:
                    from test_battle import call_rom_routine as call
                    g.write('wPutativeTMHMMove', bytes([move]))
                    call(g, 'CanLearnTMHMMove', wram_bank=1, frames=3000)
                    flags = bytes(g.read('wBaseTMHM', (len(old) + 7) // 8))
                if flags[(n - 1) // 8] >> ((n - 1) % 8) & 1:
                    assert inherits(g, h, [move], move), (species, n, move)
            assert not inherits(g, h, [0], 0), species
