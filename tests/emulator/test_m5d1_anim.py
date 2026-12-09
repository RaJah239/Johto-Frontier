"""M5d-1: battle animation playback through the handle-aware move build.

A player move held as a permuted live handle must play the same animation as the
static production move: the same wFXAnimID dispatch and the same OAM contents on
every distinct animation frame. Scenarios cover physical, special and status moves, a miss
(the target is mid-Fly), Protect, Mystic Dance, Spikes, send-out, recall, the
animation-disabled option and an extended fixture word that reuses TACKLE's animation.
Needs both the production ROM and the movedev ROM; both are built by `make`.
"""
import hashlib
from pathlib import Path

import pytest

from harness import Game, HAS_MOVES
from opening import reach_town
from battle_setup import start_wild_battle
from test_battle import switch_to_second_party_member
from test_m5c import static_ids

pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
ROOT = Path(__file__).parents[2]
PROD, DEV = ROOT / 'johtofrontier.gbc', ROOT / 'johtofrontier_movedev.gbc'
IDS = static_ids()
FLYING = 1 << 6
PERMUTE = 97  # handle = (word * PERMUTE) % 229 + 1, a bijection on 1..253 words used here


def handle_of(word):
    return (word * PERMUTE) % 229 + 1


def bind(g, word, handle):
    raw = bytearray(g.read('wMoveIndexTableEntries', 460))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wMoveIndexTableEntries', bytes(raw))
    g.write('wMoveIndexTableUsedSlots', bytes([max(g.read('wMoveIndexTableUsedSlots')[0], handle)]))


def prep_dev(g, words):
    g.write('wIndexActiveTables', bytes([0xa3]))
    g.write('wIndexCollectionGuard', bytes([0]))
    g.write('wMoveIndexTableEntries', bytes(460))
    g.write('wMoveIndexTableUsedSlots', bytes([0]))
    for w in words:
        bind(g, w, handle_of(w))


@pytest.fixture(scope='module')
def states():
    out = {}
    for name, rom in (('prod', PROD), ('dev', DEV)):
        with Game(rom) as g:
            reach_town(g)
            out[name] = g.save_state()
    return out


def trace(rom, state, words, scenario, extra=None):
    """Play scenario in a wild battle; return the ordered (anim word, distinct OAM snapshots).

    Snapshots are listed in order of first appearance, so the comparison does not depend on how
    many idle frames the (slightly slower) handle-aware build spends between animations."""
    dev = rom == DEV
    with Game(rom) as g:
        g.load_state(state)
        if dev:
            prep_dev(g, words)
        lead = bytes((handle_of(w) if dev else w) for w in words) + bytes(4 - len(words))
        g.write('wPartyMon1Moves', lead)
        g.write('wPartyMon1PP', bytes([5] * len(words)) + bytes(4 - len(words)))
        if extra:
            extra(g, 'pre')
        events = []
        wfx, oam = g.symbol('wFXAnimID'), g.symbol('wShadowOAM')

        def play(_):
            events.append(['p', bytes(g.gb.memory[wfx[0], wfx[1]:wfx[1] + 2]).hex(), []])

        def frame(_):
            if events:
                # OAM and the WRAM bank in force: a nested farcall that failed to restore
                # a bank would show here. Palette bytes vary with the wild mon and the
                # time of day between runs, so palettes are compared separately below.
                state = bytes(g.gb.memory[oam[0], oam[1]:oam[1] + 160]) + bytes([g.gb.memory[0xFF70] & 7])
                snap = hashlib.md5(state).hexdigest()[:8]
                if snap not in events[-1][2]:
                    events[-1][2].append(snap)

        g.gb.hook_register(*g.symbol('_PlayBattleAnim'), play, None)
        g.gb.hook_register(*g.symbol('DoBattleAnimFrame'), frame, None)
        start_wild_battle(g)
        scenario(g, extra)
        g.tick(900)
        return [(e[1], tuple(e[2])) for e in events]


def fight(slot):
    def run(g, extra):
        if extra:
            extra(g, 'battle')
        g.press('a', 2, 30)  # Fight
        for _ in range(slot):
            g.press('down', 2, 10)
        g.press('a', 2, 30)
    return run


def set_flying(g, phase):
    if phase == 'battle':
        g.write('wEnemySubStatus3', bytes([g.read('wEnemySubStatus3')[0] | FLYING]))


def max_accuracy(g, phase):
    if phase == 'battle':
        g.write('wPlayerAccLevel', bytes([13]))  # accuracy x3 and evasion x3 always hit
        g.write('wEnemyEvaLevel', bytes([1]))


def disable_animations(g, phase):
    if phase == 'pre':
        g.write('wOptions', bytes([g.read('wOptions')[0] & ~0x80]))


CASES = [
    ('physical', ['TACKLE'], fight(0), None),
    ('special', ['FLAMETHROWER'], fight(0), None),
    ('status', ['GROWL'], fight(0), None),
    ('miss', ['TACKLE'], fight(0), set_flying),
    ('protect', ['PROTECT'], fight(0), None),
    ('mystic dance', ['MYSTIC_DANCE'], fight(0), None),
    ('hazard', ['SPIKES'], fight(0), None),
    ('second slot', ['GROWL', 'FLAMETHROWER'], fight(1), None),
]


@pytest.mark.parametrize('name,moves,scenario,extra', CASES, ids=[c[0] for c in CASES])
def test_move_playback_matches_production(states, name, moves, scenario, extra):
    words = [IDS[m] for m in moves]
    base = trace(PROD, states['prod'], words, scenario, extra)
    dev = trace(DEV, states['dev'], words, scenario, extra)
    assert base, 'the production scenario played no animation'
    assert any(snaps for _, snaps in base), 'no animation frame ran'
    assert dev == base


def test_send_out_and_recall_playback_matches_production(states):
    def scenario(g, extra):
        g.hook('SpikesDamage')
        g.hook('BattleMenu')
        switch_to_second_party_member(g)

    base = trace(PROD, states['prod'], [IDS['TACKLE']], scenario)
    dev = trace(DEV, states['dev'], [IDS['TACKLE']], scenario)
    assert base and dev == base


def test_animations_disabled_plays_the_same_dispatch(states):
    words = [IDS['FLAMETHROWER']]
    base = trace(PROD, states['prod'], words, fight(0), disable_animations)
    dev = trace(DEV, states['dev'], words, fight(0), disable_animations)
    assert dev == base


@pytest.mark.parametrize('word,anim', [(254, 'TACKLE'), (255, 'FLAMETHROWER'), (4095, 'SHADOW_BALL')])
def test_extended_fixture_word_plays_its_mapped_animation(states, word, anim):
    base = trace(PROD, states['prod'], [IDS[anim]], fight(0), max_accuracy)
    dev = trace(DEV, states['dev'], [word], fight(0), max_accuracy)
    # The enemy's reply is random: compare the animation of the move itself.
    own = IDS[anim].to_bytes(2, 'little').hex()
    mine = [e for e in base if e[0] == own]
    assert mine and all(e in dev for e in mine)


def test_animation_object_palettes_match_production_frame_by_frame(states):
    """Same wild battle state and RTC, same move: every frame's OBJ palettes (custom
    animation palettes included) and the WRAM bank are equal between the builds."""
    out = {}
    for name, rom in (('prod', PROD), ('dev', DEV)):
        with Game(rom) as g:
            g.load_state(states[name])
            words = [IDS['FLAMETHROWER']]
            if rom == DEV:
                prep_dev(g, words)
            lead = bytes([handle_of(words[0]) if rom == DEV else words[0]]) + bytes(3)
            g.write('wPartyMon1Moves', lead)
            g.write('wPartyMon1PP', bytes([5, 0, 0, 0]))
            ob, frames = g.symbol('wOBPals1'), []
            g.gb.hook_register(*g.symbol('DoBattleAnimFrame'), lambda _: frames.append(
                (g.gb.memory[0xFF70] & 7, bytes(g.gb.memory[ob[0], ob[1]:ob[1] + 64]))), None)
            start_wild_battle(g)
            fight(0)(g, None)
            g.tick(900)
            out[name] = frames
    assert out['prod'] and len(out['prod']) == len(out['dev'])
    assert out['dev'] == out['prod']
