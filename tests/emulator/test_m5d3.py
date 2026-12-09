"""M5d-3: dynamic moves are active in the production build.

Production uses live move handles and dynamic species handles, installs the 253-move roster
(the synthetic extended words exist only in the fixtures build), and loads saves written by
the approved pre-activation production (static move bytes) with stable move identities, PP
and PP Ups preserved. The static-move baseline is built by `make staticmoves`.
"""
from pathlib import Path

import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES, IS_DYNAMIC, rom_has_symbol, ROM
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m5d1 import table_words
from test_m5d2 import _save, _continue

RAW_MOVES = True  # these tests read live handles themselves (conftest)
ROOT = Path(__file__).parents[2]
BASELINE = ROOT / 'johtofrontier_staticmoves.gbc'
NUM_ATTACKS = 253
CF = 0x10
pytestmark = pytest.mark.skipif(not (HAS_MOVES and IS_DYNAMIC and not HAS_FIXTURES),
                                reason='needs the production build (dynamic species and moves, no fixtures)')


def test_production_is_dynamic_for_species_and_moves_with_no_synthetic_content():
    assert rom_has_symbol(ROM, 'SpeciesLiveWord') and rom_has_symbol(ROM, 'DynCpMove')
    for fixture_only in ('FixtureNames', 'FixtureMoveData'):
        assert not rom_has_symbol(ROM, fixture_only), fixture_only


def test_roster_is_253_installed_moves_and_every_other_word_is_refused():
    with Game() as g:
        reach_town(g)
        installed = []
        for word in [0, 1, 2, 100, 252, 253, 254, 255, 256, 257, 511, 512, 1000, 4094, 4095, 4096, 0xffff]:
            call(g, 'GetMoveWordInstalled', hl=word, wram_bank=1)
            installed.append((word, not g.gb.register_file.F & CF))
        assert installed == [(0, False), (1, True), (2, True), (100, True), (252, True), (253, True),
                             (254, False), (255, False), (256, False), (257, False), (511, False),
                             (512, False), (1000, False), (4094, False), (4095, False),
                             (4096, False), (0xffff, False)]
        for word in range(1, NUM_ATTACKS + 1):
            call(g, 'GetMoveWordInstalled', hl=word, wram_bank=1)
            assert not g.gb.register_file.F & CF, word


def test_party_moves_are_live_handles_that_resolve_to_the_baseline_move_identities():
    with Game(BASELINE) as base:
        reach_town(base)
        want = [list(base.read('wPartyMon%dMoves' % m, 4)) for m in range(1, base.read('wPartyCount')[0] + 1)]
    with Game() as g:
        reach_town(g)
        t = table_words(g)
        got = [[t[h] if h else 0 for h in g.read('wPartyMon%dMoves' % m, 4)] for m in range(1, g.read('wPartyCount')[0] + 1)]
        assert got == want  # stable identities
        # Handles are slot numbers into the move table, not move words: at least one differs.
        raw = [b for m in range(1, g.read('wPartyCount')[0] + 1) for b in g.read('wPartyMon%dMoves' % m, 4) if b]
        assert raw and all(1 <= b <= 230 for b in raw)
        assert any(t[b] != b for b in raw)


def sets(count):
    return [[(17 + 29 * m + 53 * i) % NUM_ATTACKS + 1 for i in range(4)] for m in range(count)]


@pytest.mark.skipif(not BASELINE.exists(), reason='needs the static-move baseline (make staticmoves)')
def test_pre_activation_save_loads_with_stable_moves_pp_and_pp_ups():
    with Game(BASELINE) as g:
        reach_town(g)
        count = g.read('wPartyCount')[0]
        words = sets(count)
        pp = [[(i & 3) << 6 | (3 + m + i) for i in range(4)] for m in range(count)]
        for m in range(count):
            g.write('wPartyMon%dMoves' % (m + 1), bytes(words[m]))
            g.write('wPartyMon%dPP' % (m + 1), bytes(pp[m]))
        ram, rtc = _save(g)
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        t = table_words(g)
        assert g.read('wPartyCount')[0] == count
        for m in range(count):
            handles = g.read('wPartyMon%dMoves' % (m + 1), 4)
            assert [t[h] if h else 0 for h in handles] == words[m], m
            assert list(g.read('wPartyMon%dPP' % (m + 1), 4)) == pp[m], m
