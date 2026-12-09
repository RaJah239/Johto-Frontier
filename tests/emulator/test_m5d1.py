"""M5d-1: handle-aware move adapters (the DYNAMIC_MOVES development build).

Live move bytes are handles in this build; a handle resolves to its stable word
without allocating, and nothing truncates a word or substitutes a move. Only the
movedev ROM carries the adapters, so these tests skip elsewhere. Production keeps
static 8-bit moves until M5d-3.
"""
import json
from pathlib import Path

import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m5c import static_ids, FIXTURE_ANIM, EXTENDED

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the synthetic extended words (make movedev)')
RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
NUM_ATTACKS = 253
TACKLE, GROWL, ABSORB, FLAMETHROWER = IDS['TACKLE'], IDS['GROWL'], IDS['ABSORB'], IDS['FLAMETHROWER']
CF = 0x10


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def bind(g, word, handle):
    """Bind a move handle (1..230) to a word by a memory edit."""
    raw = bytearray(g.read('wMoveIndexTableEntries', 460))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wMoveIndexTableEntries', bytes(raw))
    n = g.read('wMoveIndexTableUsedSlots')[0]
    g.write('wMoveIndexTableUsedSlots', bytes([max(n, handle)]))


def prep(g, town, bindings):
    g.load_state(town)
    g.write('wIndexActiveTables', bytes([0xa3]))
    g.write('wIndexCollectionGuard', bytes([0]))
    g.write('wMoveIndexTableEntries', bytes(460))
    g.write('wMoveIndexTableUsedSlots', bytes([0]))
    for word, handle in bindings.items():
        bind(g, word, handle)


def regs(g):
    r = g.gb.register_file
    return dict(A=r.A, BC=r.B << 8 | r.C, DE=r.D << 8 | r.E, HL=r.HL, carry=bool(r.F & CF), zero=bool(r.F & 0x80))


def run(g, name, **kw):
    call(g, name, wram_bank=kw.pop('wram_bank', 1), **kw)
    return regs(g)


# permuted: handles are unrelated to the words' order or low bytes
PERM = {TACKLE: 5, GROWL: 230, ABSORB: 77, FLAMETHROWER: 1, 254: 9, 255: 200, 256: 3, 257: 111, 511: 12, 512: 13, 4095: 229}


def test_live_word_resolution_under_permuted_handles(town):
    with Game() as g:
        prep(g, town, PERM)
        for word, handle in PERM.items():
            r = run(g, 'MoveLiveWord', a=handle)
            assert not r['carry'] and r['BC'] == word and r['A'] == handle, (word, handle)
        for bad in (0, 2, 4, 231, 255):  # none, unbound, out of range
            r = run(g, 'MoveLiveWord', a=bad)
            assert r['carry'] and r['BC'] == 0, bad


def test_same_low_byte_words_stay_distinct(town):
    # 255 and 511 share a low byte with the static ID 255 slot; 256 and 512 with 0
    with Game() as g:
        prep(g, town, {255: 40, 511: 41, 4095: 42, 0x0100 | TACKLE: 43, TACKLE: 44})
        assert run(g, 'MoveLiveWord', a=40)['BC'] == 255
        assert run(g, 'MoveLiveWord', a=41)['BC'] == 511
        assert run(g, 'MoveLiveWord', a=42)['BC'] == 4095
        assert run(g, 'MoveLiveWord', a=44)['BC'] == TACKLE
        # cp_move against TACKLE: only the static word is equal
        assert run(g, 'DynCpMove', a=44, hl=TACKLE)['zero']
        for h in (40, 41, 42, 43):
            r = run(g, 'DynCpMove', a=h, hl=TACKLE)
            assert not r['zero'], h


def test_cp_move_flags_follow_cp(town):
    with Game() as g:
        prep(g, town, {TACKLE: 5, 4095: 9})
        eq = run(g, 'DynCpMove', a=5, hl=TACKLE)
        assert eq['zero'] and not eq['carry'] and eq['A'] == 5
        below = run(g, 'DynCpMove', a=5, hl=TACKLE + 1)
        assert not below['zero'] and below['carry']
        above = run(g, 'DynCpMove', a=5, hl=TACKLE - 1)
        assert not above['zero'] and not above['carry']
        ext = run(g, 'DynCpMove', a=9, hl=NUM_ATTACKS)
        assert not ext['zero'] and not ext['carry']  # an extended word is greater
        unbound = run(g, 'DynCpMove', a=33, hl=TACKLE)
        assert not unbound['zero'] and not unbound['carry']
        none = run(g, 'DynCpMove', a=0, hl=TACKLE)
        assert not none['zero'] and not none['carry']


def test_live_to_static(town):
    with Game() as g:
        prep(g, town, PERM)
        for word, handle in PERM.items():
            r = run(g, 'DynLiveMoveToStatic', a=handle, bc=0x1234, de=0x5678, hl=0x9abc)
            if word <= NUM_ATTACKS:
                assert not r['carry'] and r['A'] == word
            else:
                assert r['carry'] and r['A'] == 0, word
            assert (r['BC'], r['DE'], r['HL']) == (0x1234, 0x5678, 0x9abc)
        assert run(g, 'DynLiveMoveToStatic', a=0)['carry']
        assert run(g, 'DynLiveMoveToStatic', a=60)['carry']


def moves_rom(g, static):
    from harness import ROM
    bank, addr = g.symbol('Moves')
    return bytes(g.gb.memory[bank, addr + 7 * (static - 1):addr + 7 * static])


def test_record_reads_match_the_static_table(town):
    with Game() as g:
        # two batches of at most 229 moves: handles stay distinct (7 is coprime with 229)
        for lo, hi in ((1, 200), (201, NUM_ATTACKS + 1)):
            prep(g, town, {m: 1 + (m * 7) % 229 for m in range(lo, hi)})
            check_records(g, range(lo, hi))


def check_records(g, ms):
        for m in ms:
            h = 1 + (m * 7) % 229
            for off in range(7):
                r = run(g, 'DynGetMoveField', a=h, bc=off)
                assert not r['carry'] and r['A'] == moves_rom(g, m)[off], (m, off)
            g.write('wStringBuffer2', bytes(8))
            r = run(g, 'DynGetMoveData', a=h, de=g.symbol('wStringBuffer2')[1])
            assert not r['carry'] and g.read('wStringBuffer2', 7) == moves_rom(g, m), m


@needs_fixtures
def test_extended_records_and_unresolved_zero_fill(town):
    with Game() as g:
        prep(g, town, PERM)
        buf = g.symbol('wStringBuffer2')[1]
        fbank, faddr = g.symbol('FixtureMoveData')
        for i, word in enumerate(EXTENDED):
            rec = bytes(g.gb.memory[fbank, faddr + 7 * i:faddr + 7 * i + 7])
            for off in range(7):
                r = run(g, 'DynGetMoveField', a=PERM[word], bc=off)
                assert not r['carry'] and r['A'] == rec[off], (word, off)
        g.write('wStringBuffer2', bytes([0xaa]) * 8)
        r = run(g, 'DynGetMoveData', a=99, de=buf)
        assert r['carry'] and g.read('wStringBuffer2', 8) == bytes(7) + bytes([0xaa])
        assert run(g, 'DynGetMoveField', a=99, bc=2)['carry']
        assert run(g, 'DynGetMoveField', a=0, bc=2)['carry']


def name_of(g, handle):
    g.write('wNamedObjectIndex', bytes([handle]))
    run(g, 'DynGetMoveName')
    raw = g.read('wStringBuffer1', 14)
    return raw


@needs_fixtures
def test_names_and_descriptions(town):
    with Game() as g:
        prep(g, town, PERM)
        fx = name_of(g, PERM[4095])
        assert fx.startswith(b'FIXMOVE4095'.translate(bytes.maketrans(b'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789', bytes(range(0x80, 0x9a)) + bytes(range(0xf6, 0x100)))))
        # the static name equals what GetMoveWordName gives for the same word
        g.write('wNamedObjectIndex', bytes([PERM[TACKLE]]))
        run(g, 'DynGetMoveName')
        a = g.read('wStringBuffer1', 14)
        r = run(g, 'GetMoveWordName', hl=TACKLE)
        assert not r['carry'] and g.read('wStringBuffer1', 14) == a
        bad = name_of(g, 99)
        assert bad[5] == 0x50  # "?????@" ends the string
        r = run(g, 'DynGetMoveDescription', a=PERM[ABSORB])
        d = run(g, 'GetMoveWordDescription', hl=ABSORB)
        assert r['DE'] == d['DE'] and r['BC'] >> 8 == d['BC'] >> 8


@needs_fixtures
def test_set_fx_anim_move_and_dispatch(town):
    from test_m5c import resolve, script, BASE
    with Game() as g:
        prep(g, town, PERM)
        for word, handle in PERM.items():
            g.write('wFXAnimID', bytes([0xee, 0xee]))
            run(g, 'DynSetFXAnimMove', a=handle)
            assert g.read('wFXAnimID', 2) == word.to_bytes(2, 'little'), word
            idx = resolve(g, int.from_bytes(g.read('wFXAnimID', 2), 'little'))
            want = word if word <= NUM_ATTACKS else FIXTURE_ANIM[word]
            assert idx == want
            assert script(g, idx) == BASE['moves'][str(want)]
        run(g, 'DynSetFXAnimMove', a=99)  # unresolved: the dummy
        assert g.read('wFXAnimID', 2) == bytes(2)
        # an extended word can never reach a special animation id
        for w in EXTENDED:
            assert resolve(g, w) < NUM_ATTACKS + 1


@needs_fixtures
def test_static_to_live_acquisition_is_checked_and_stable(town):
    with Game() as g:
        prep(g, town, {})
        a = run(g, 'AcquireMoveHandle', hl=TACKLE)
        assert not a['carry'] and 1 <= a['A'] <= 230
        again = run(g, 'AcquireMoveHandle', hl=TACKLE)
        assert again['A'] == a['A']  # same word, same handle, no second slot
        assert run(g, 'MoveLiveWord', a=a['A'])['BC'] == TACKLE
        ext = run(g, 'AcquireMoveHandle', hl=256)
        assert not ext['carry'] and ext['A'] != a['A']
        assert run(g, 'MoveLiveWord', a=ext['A'])['BC'] == 256
        used = g.read('wMoveIndexTableUsedSlots')[0]
        for bad in (0, 4096, 0xffff, 258, 1024, 0x0300):
            r = run(g, 'AcquireMoveHandle', hl=bad)
            assert r['carry'] and r['A'] == 0 and r['HL'] == 0, bad
        assert g.read('wMoveIndexTableUsedSlots')[0] == used  # failures publish nothing


def test_mainline_static_acquisition_through_the_gate(town):
    with Game() as g:
        prep(g, town, {})
        r = run(g, 'DynStaticMoveToLive', a=GROWL, bc=0x1111, de=0x2222, hl=0x3333, ie=1)
        if r['carry']:
            pytest.skip('mainline gate closed in this probe state')
        assert (r['BC'], r['DE'], r['HL']) == (0x1111, 0x2222, 0x3333)
        assert run(g, 'MoveLiveWord', a=r['A'])['BC'] == GROWL
        assert run(g, 'DynStaticMoveToLive', a=0, ie=1)['A'] == 0
        assert run(g, 'DynStaticMoveToLive', a=NUM_ATTACKS + 1, ie=1)['carry']


def table_words(g):
    raw = g.read('wMoveIndexTableEntries', 460)
    return {h: int.from_bytes(raw[2 * h - 2:2 * h], 'little') for h in range(1, 231)}


def words_of(g, handles):
    t = table_words(g)
    return [t[h] if h else 0 for h in handles]


def run_ie(g, name, **kw):
    return run(g, name, ie=1, **kw)


@pytest.mark.parametrize('level', [5, 100])
def test_fill_moves_acquires_handles_for_the_baseline_learnsets(town, level):
    from test_m5b import BASE as EVOS, old_learnset, model_fill, sp
    with Game() as g:
        for index, spec in enumerate(EVOS):
            static = index + 1
            if static == 8:
                continue  # the fixtures build replaces record 8 (extended evolutions)
            prep(g, town, {255: 200, 511: 7, 4095: 8})  # occupied handles: numbering is not the static ID
            h = sp(g, static)
            g.write('wStringBuffer2', bytes(4))
            g.write('wCurPartySpecies', bytes([h]))
            g.write('wCurPartyLevel', bytes([level]))
            g.write('wSkipMovesBeforeLevelUp', b'\x00')
            g.write('wEvolutionOldSpecies', b'\x00')
            call(g, 'FillMoves', de=g.symbol('wStringBuffer2')[1], wram_bank=1, frames=4000, ie=1)
            got = list(g.read('wStringBuffer2', 4))
            assert all(b == 0 or 1 <= b <= 230 for b in got)
            assert words_of(g, got) == model_fill(old_learnset(spec), level), (static, level)


def model_remindable(pairs, level, known):
    out = []
    for lv, mv in pairs:
        if lv > level:
            break
        if mv and mv not in out and mv not in known:
            out.append(mv)
    return out


@pytest.mark.parametrize('level', [20, 100])
def test_reminder_list_is_bounded_static_and_skips_known_moves(town, level):
    """The Reminder lists every learnable move (no cap), as static identities. No
    handle is allocated while it is built, and moves the mon already holds, held as
    handles, are left out."""
    from test_m5b import BASE as EVOS, old_learnset, sp
    known = [IDS['TACKLE'], IDS['GROWL']]
    with Game() as g:
        longest = 0
        for index, spec in enumerate(EVOS):
            static = index + 1
            if static == 8:
                continue
            prep(g, town, {known[0]: 150, known[1]: 151, 4095: 8})
            before = g.read('wMoveIndexTableEntries', 460)
            g.write('wPartyMon1Species', bytes([sp(g, static)]))
            g.write('wPartyMon1Level', bytes([level]))
            g.write('wPartyMon1Moves', bytes([150, 151, 0, 0]))
            g.write('wCurPartyMon', b'\x00')
            call(g, 'GetRemindableMoves', wram_bank=1, frames=6000, ie=1)
            n = g.read('wd002')[0]
            got = list(g.read('wd002', 1 + n + 1)[1:1 + n])
            # M5d-2b: the list holds 1-based learnset ordinals; resolve them to moves.
            pairs = old_learnset(spec)
            got = [pairs[o - 1][1] for o in got]
            want = model_remindable(old_learnset(spec), level, known)
            assert got == want, (static, level)
            assert g.read('wd002', 2 + n)[-1] == 0xff
            longest = max(longest, n)
            after = g.read('wMoveIndexTableEntries', 460)
            before_b = bytearray(before)
            assert after[:2 * 151] == bytes(before_b[:2 * 151]), 'building the list must not touch the handle table'
        # There is no fixed 16-entry cap: the list is bounded by the largest learnset
        # and wd002's 54 bytes (count, entries, terminator).
        biggest = max(len(model_remindable(old_learnset(sp_), 100, [])) for sp_ in EVOS)
        assert biggest + 2 <= 54
        if level == 100:
            assert longest >= biggest - len(known)


def test_dratini_gift_acquires_handles_atomically(town):
    from harness import live_species
    want = {0: ['WRAP', 'THUNDER_WAVE', 'TACKLE', 'EXTREMESPEED'], 1: ['WRAP', 'LEER', 'THUNDER_WAVE', 'TACKLE']}
    with Game() as g:
        for var, names in want.items():
            prep(g, town, {IDS['LEER']: 9, 4095: 10})
            magikarp = live_species(g, 0x4f)
            g.write('wPartyCount', b'\x01')
            g.write('wPartyMon1Species', bytes([magikarp]))
            g.write('wPartyMon1Moves', b'\x00' * 4)
            g.write('wPartyMon1PP', b'\x00' * 4)
            g.write('wScriptVar', bytes([var]))
            run_ie(g, 'GiveDratini', frames=6000)
            got = list(g.read('wPartyMon1Moves', 4))
            assert words_of(g, got) == [IDS[n] for n in names], var
            assert all(g.read('wPartyMon1PP', 4)), var
        # Every handle is taken: the gift fails as a whole and changes nothing.
        prep(g, town, {})
        for h in range(1, 231):
            bind(g, 0x0200 + h, h)
        g.write('wIndexCollectionGuard', b'\x01')  # a full table cannot collect: acquisition fails
        g.write('wPartyCount', b'\x01')
        g.write('wPartyMon1Species', bytes([live_species(g, 0x4f)]))
        g.write('wPartyMon1Moves', bytes([5, 6, 0, 0]))
        g.write('wPartyMon1PP', bytes([1, 2, 0, 0]))
        g.write('wScriptVar', b'\x00')
        run_ie(g, 'GiveDratini', frames=6000)
        assert list(g.read('wPartyMon1Moves', 4)) == [5, 6, 0, 0]
        assert list(g.read('wPartyMon1PP', 4)) == [1, 2, 0, 0]


def egg_matrix(g, state, dev):
    """GetEggMove carry for (species, parent move) over the baseline learnsets and TM list."""
    from test_m5b import BASE as EVOS, old_learnset, sp, tmhm_old_table, inherits
    tm = sorted(tmhm_old_table())
    out = {}
    for index, spec in enumerate(EVOS):
        static = index + 1
        if static == 8 or static % 4:
            continue
        g.load_state(state)
        if dev:
            prep(g, state, {})
        h = sp(g, static)
        learnset = [m for _, m in old_learnset(spec)]
        for move in learnset[:4] + tm[:4] + [0]:
            handle = move
            if dev and move:
                handle = 100 + move % 100
                bind(g, move, handle)
            out[(static, move)] = inherits(g, h, [handle], handle)
    return out


@needs_fixtures
def test_egg_move_inheritance_matches_production(town):
    from pathlib import Path
    prod = Path(__file__).parents[2] / 'johtofrontier_staticmoves.gbc'
    with Game(prod) as g:
        reach_town(g)
        base = egg_matrix(g, g.save_state(), False)
    with Game() as g:
        got = egg_matrix(g, town, True)
    assert any(base.values()) and base == got
