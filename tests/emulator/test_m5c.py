"""M5c: move identity and animation identity are separate namespaces.

wFXAnimID holds either a stable move word or a special animation id in the
reserved range ANIM_SPECIAL_BASE.. ($f000). Only static moves (1..NUM_ATTACKS) and
special ids dispatch; every other word plays BattleAnim_Dummy, never a truncated
low byte. Extended words exist only in the fixtures build.
"""
import json
from pathlib import Path

import pytest

from harness import Game, ROM, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine as call

BASE = json.loads((Path(__file__).parent / 'fixtures/m5c_anim_baseline.json').read_text())
NUM_ATTACKS = 253
SPECIAL = 0xf000
NUM_SPECIAL = len(BASE['special'])
DUMMY = BASE['moves']['0']
EXTENDED = [254, 255, 256, 257, 511, 512, 4095]


def static_ids():
    ids, n, on = {}, 0, False
    for line in (Path(__file__).parents[2] / 'constants/move_constants.asm').read_text().splitlines():
        t = line.split(';')[0].split()
        if t[:1] == ['const'] and t[1] == 'NO_MOVE':
            on = True
        elif on and t[:1] == ['const']:
            n += 1
            ids[t[1]] = n
        elif on and 'NUM_ATTACKS' in line:
            break
    return ids


# Fixture records animate with these existing static animations (move_words.asm).
FIXTURE_ANIM = dict(zip(EXTENDED, [static_ids()[n] for n in (
    'TACKLE', 'FLAMETHROWER', 'SURF', 'SOLARBEAM', 'THUNDERBOLT', 'ICE_BEAM', 'SHADOW_BALL')]))
needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build')


def labels():
    out = {}
    for line in Path(ROM).with_suffix('.sym').read_text().splitlines():
        if line and line[0] != ';' and ' ' in line:
            addr, name = line.split(None, 1)
            bank, ad = addr.split(':')
            out.setdefault((int(bank, 16), int(ad, 16)), []).append(name)
    return out


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def resolve(g, word):
    call(g, 'ResolveBattleAnimIndex', de=word)
    r = g.gb.register_file
    return r.D << 8 | r.E


def script(g, index, names=labels()):
    bank, addr = g.symbol('BattleAnimations')
    e = bytes(g.gb.memory[bank, addr + 3 * index:addr + 3 * index + 3])
    return next(n for n in names[(e[0], e[1] | e[2] << 8)] if n.startswith('BattleAnim_'))


def test_special_ids_are_outside_the_move_word_space():
    assert SPECIAL > 0x0fff and SPECIAL + NUM_SPECIAL < 0xffff


def test_table_matches_approved_baseline(town):
    with Game() as g:
        g.load_state(town)
        assert [script(g, i) for i in range(NUM_ATTACKS + 1)] == [BASE['moves'][str(i)] for i in range(NUM_ATTACKS + 1)]
        assert [script(g, NUM_ATTACKS + 1 + k) for k in range(NUM_SPECIAL)] == BASE['special']


def test_all_production_moves_resolve_to_baseline_animation(town):
    with Game() as g:
        g.load_state(town)
        for m in range(1, NUM_ATTACKS + 1):
            i = resolve(g, m)
            assert i == m and script(g, i) == BASE['moves'][str(m)], m


def test_special_ids_resolve_to_baseline_scripts(town):
    with Game() as g:
        g.load_state(town)
        for k, name in enumerate(BASE['special']):
            assert script(g, resolve(g, SPECIAL + k)) == name, k


def test_invalid_and_unavailable_words_are_dummy_not_truncated(town):
    words = [0, 0x1000, 0x1001, 0x0f00, 0xefff, SPECIAL + NUM_SPECIAL, 0xf0ff, 0xf100, 0xfffe, 0xffff]
    words += [0x0300 + m for m in (1, 0x53, 0xde, NUM_ATTACKS)]  # same low byte as a real move
    words += [0x0800 | m for m in (1, 0x53, 0xde)]
    words += [0x0300, 0x0400]
    with Game() as g:
        g.load_state(town)
        for w in words:
            i = resolve(g, w)
            assert i == 0 and script(g, i) == DUMMY, hex(w)


def test_extended_words_never_alias_static_moves_or_specials(town):
    with Game() as g:
        g.load_state(town)
        for w in EXTENDED + [4096]:
            want = FIXTURE_ANIM[w] if HAS_FIXTURES and w in FIXTURE_ANIM else 0
            assert resolve(g, w) == want, w
        # their low bytes name real moves/specials; the resolver must not follow them
        assert {w & 0xff for w in EXTENDED} & set(range(1, NUM_ATTACKS + 1))


def test_move_ids_and_special_ids_do_not_overlap(town):
    with Game() as g:
        g.load_state(town)
        moves = {resolve(g, m) for m in range(1, NUM_ATTACKS + 1)}
        specials = {resolve(g, SPECIAL + k) for k in range(NUM_SPECIAL)}
        assert not moves & specials
        assert specials == set(range(NUM_ATTACKS + 1, NUM_ATTACKS + 1 + NUM_SPECIAL))


@needs_fixtures
def test_fixture_extended_moves_use_their_records_animation_without_truncation(town):
    with Game() as g:
        g.load_state(town)
        for w in EXTENDED:
            i = resolve(g, w)
            assert i == FIXTURE_ANIM[w] and script(g, i) == BASE['moves'][str(FIXTURE_ANIM[w])], w
        # same low byte as a fixture word, but not installed: dummy, not the fixture's script
        for w in (0x0301, 0x0aff, 0x0eff, 0x0ffe, 4096):
            assert resolve(g, w) == 0, hex(w)


def test_clear_battle_anims_selects_script_by_word(town):
    cases = [(0xde, BASE['moves']['222']), (SPECIAL, BASE['special'][0]), (SPECIAL + 3, BASE['special'][3]),
             (0x03de, DUMMY), (4096, DUMMY), (0xffff, DUMMY)]
    names = labels()
    with Game() as g:
        for word, name in cases:
            g.load_state(town)
            g.write('wFXAnimID', bytes([word & 0xff, word >> 8]))
            try:  # the routine ends in DelayFrame, which never returns in the isolated probe
                call(g, 'ClearBattleAnims', frames=300, wram_bank=5)
            except AssertionError:
                pass
            bank = g.read('wBattleAnimBank')[0]
            ad = int.from_bytes(g.read('wBattleAnimAddress', 2), 'little')
            assert next(n for n in names[(bank, ad)] if n.startswith('BattleAnim_')) == name, hex(word)
