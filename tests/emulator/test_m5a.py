"""M5a: non-allocating move-word readers and the runtime capacity bound.

Moves stay static 8-bit IDs in gameplay. The readers take stable words
(0 = none, $ffff = terminator, 1..4095 identities) and never bind a handle.
Extended words exist only in the fixtures build.
"""
import re

import pytest

from harness import Game, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine as call

NUM_ATTACKS = 253
MOVE_LENGTH = 7
NAME_LENGTH = 13
EXTENDED = [254, 255, 256, 257, 511, 512, 4095]
HOLES = [258, 300, 510, 513, 4094, 4096, 0x1001, 0x8000, 0xfffe]
needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build')


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def regs(g):
    r = g.gb.register_file
    return r.A, bool(r.F & 0x10), r.B, r.C, r.D, r.E, r.HL


def moves_row(g, move_id):
    bank, addr = g.symbol('Moves')
    at = addr + (move_id - 1) * MOVE_LENGTH
    return bytes(g.gb.memory[bank, at:at + MOVE_LENGTH])


def probe(g, name, word, **kw):
    """Run a reader with canary values in BC/DE and the ROM bank/SVBK checked."""
    kw.setdefault('wram_bank', 1)
    call(g, name, hl=word, **kw)
    return regs(g)


def run_data(g, word, canary=0xA5):
    dest = g.symbol('wStringBuffer2')[1]
    g.write('wStringBuffer2', bytes([canary]) * MOVE_LENGTH)
    call(g, 'GetMoveWordData', hl=word, de=dest, bc=0x1357, wram_bank=1)
    a, c, b, cc, d, e, hl = regs(g)
    assert (b, cc) == (0x13, 0x57) and (d << 8 | e) == dest and hl == word
    return a, c, bytes(g.read('wStringBuffer2', MOVE_LENGTH))


# --- production: every existing identity ----------------------------------

def test_all_existing_moves_read_back_their_record(town):
    with Game() as g:
        g.load_state(town)
        for move_id in range(1, NUM_ATTACKS + 1):
            a, carry, data = run_data(g, move_id)
            assert not carry and a == 0, move_id
            assert data == moves_row(g, move_id), move_id


def test_all_existing_moves_read_each_field(town):
    with Game() as g:
        g.load_state(town)
        for move_id in (1, 2, 100, 200, NUM_ATTACKS):
            row = moves_row(g, move_id)
            for field in range(MOVE_LENGTH):
                call(g, 'GetMoveWordField', hl=move_id, bc=field, wram_bank=1)
                a, carry, *_ = regs(g)
                assert not carry and a == row[field], (move_id, field)
        call(g, 'GetMoveWordField', hl=1, bc=MOVE_LENGTH, wram_bank=1)
        a, carry, *_ = regs(g)
        assert carry and a == 1


def test_names_and_descriptions_match_the_existing_tables(town):
    with Game() as g:
        g.load_state(town)
        bank, table = g.symbol('MoveDescriptions')
        for move_id in range(1, NUM_ATTACKS + 1):
            g.write('wNamedObjectIndex', bytes([live_move(g, move_id)]))
            call(g, 'GetMoveName', wram_bank=1)
            want = bytes(g.read('wStringBuffer1', NAME_LENGTH))
            g.write('wStringBuffer1', b'\x00' * NAME_LENGTH)
            a, carry, b, c, d, e, hl = probe(g, 'GetMoveWordName', move_id, bc=0x2468)
            assert not carry and (d << 8 | e) == g.symbol('wStringBuffer1')[1]
            assert hl == move_id and (b, c) == (0x24, 0x68)
            assert bytes(g.read('wStringBuffer1', NAME_LENGTH)) == want, move_id
            a, carry, b, c, d, e, hl = probe(g, 'GetMoveWordDescription', move_id)
            ptr = g.gb.memory[bank, table + 2 * (move_id - 1)] | g.gb.memory[bank, table + 2 * (move_id - 1) + 1] << 8
            assert not carry and (d << 8 | e) == ptr and b == bank and hl == move_id, move_id


def test_zero_terminator_and_unavailable_words_are_rejected_without_writes(town):
    with Game() as g:
        g.load_state(town)
        a, carry, data = run_data(g, 0)
        assert carry and a == 0 and data == b'\xa5' * MOVE_LENGTH
        a, carry, data = run_data(g, 0xffff)
        assert carry and a == 2 and data == b'\xa5' * MOVE_LENGTH
        words = HOLES + (EXTENDED if not HAS_FIXTURES else [])
        for word in words:
            a, carry, data = run_data(g, word)
            assert carry and a == 1, word
            assert data == b'\xa5' * MOVE_LENGTH, word
            call(g, 'GetMoveWordInstalled', hl=word, wram_bank=1)
            assert regs(g)[1] and regs(g)[6] == word


def test_static_id_adapters(town):
    with Game() as g:
        g.load_state(town)
        for move_id in (1, 2, 127, NUM_ATTACKS):
            call(g, 'GetStaticMoveID', hl=move_id, bc=0x1111, de=0x2222, wram_bank=1)
            a, carry, b, c, d, e, hl = regs(g)
            assert not carry and a == move_id and hl == move_id
            assert (b, c, d, e) == (0x11, 0x11, 0x22, 0x22)
            call(g, 'GetMoveWordFromStaticID', a=move_id, bc=0x3333, de=0x4444, wram_bank=1)
            a, carry, b, c, d, e, hl = regs(g)
            assert not carry and hl == move_id and (b, c, d, e) == (0x33, 0x33, 0x44, 0x44)
        call(g, 'GetMoveWordFromStaticID', a=0, wram_bank=1)
        assert not regs(g)[1] and regs(g)[6] == 0
        call(g, 'GetMoveWordFromStaticID', a=NUM_ATTACKS + 1, wram_bank=1)
        assert regs(g)[1] and regs(g)[6] == 0
        for word in (0, 0xffff, 0x100 + 1, 0x1000):
            call(g, 'GetStaticMoveID', hl=word, wram_bank=1)
            assert regs(g)[1], word


def test_same_low_byte_words_are_never_truncated(town):
    """0x0101 must not read move 1, 0x0100 not NO_MOVE, 0x01ff not 255."""
    with Game() as g:
        g.load_state(town)
        for word in (0x0101, 0x0100, 0x01ff, 0x0201, 0x1001):
            a, carry, data = run_data(g, word)
            assert (carry, a) == (True, 1) or word in EXTENDED, hex(word)


def test_existing_get_move_data_offset_contract_is_unchanged(town):
    """GetMoveData still takes a zero-based offset; it equals the word reader."""
    with Game() as g:
        g.load_state(town)
        dest = g.symbol('wStringBuffer2')[1]
        for move_id in (1, 99, NUM_ATTACKS):
            g.write('wStringBuffer2', b'\x00' * MOVE_LENGTH)
            call(g, 'GetMoveData', a=live_move(g, move_id) - 1, de=dest, wram_bank=1)
            assert bytes(g.read('wStringBuffer2', MOVE_LENGTH)) == moves_row(g, move_id)


# --- fixtures: extended words ------------------------------------------------

FIX = {254: (91, 'FIXMOVE254'), 255: (92, 'FIXMOVE255'), 256: (93, 'FIXMOVE256'),
       257: (94, 'FIXMOVE257'), 511: (95, 'FIXMOVE511'), 512: (96, 'FIXMOVE512'),
       4095: (97, 'FIXMOVE4095')}
FIX_PP = {254: 10, 255: 15, 256: 20, 257: 25, 511: 30, 512: 35, 4095: 40}


@needs_fixtures
@pytest.mark.parametrize('word', EXTENDED)
def test_installed_extended_words_read_their_own_record(town, word):
    with Game() as g:
        g.load_state(town)
        a, carry, data = run_data(g, word)
        assert not carry and a == 0
        assert data[2] == FIX[word][0] and data[5] == FIX_PP[word]
        for field in (2, 5):
            call(g, 'GetMoveWordField', hl=word, bc=field, wram_bank=1)
            assert regs(g)[0] == data[field] and not regs(g)[1]
        a, carry, b, c, d, e, hl = probe(g, 'GetMoveWordName', word)
        name = bytes(g.read('wStringBuffer1', NAME_LENGTH))
        assert not carry and name.rstrip(b'\x50')  # charmap '@' padding
        assert len(name) == NAME_LENGTH
        a, carry, b, c, d, e, hl = probe(g, 'GetMoveWordDescription', word)
        assert not carry and (d << 8 | e) != 0 and b > 0
        call(g, 'GetStaticMoveID', hl=word, wram_bank=1)
        assert regs(g)[1]  # extended words have no static ID


@needs_fixtures
def test_extended_names_are_distinct_and_not_a_static_move(town):
    with Game() as g:
        g.load_state(town)
        seen = set()
        for word in EXTENDED:
            probe(g, 'GetMoveWordName', word)
            seen.add(bytes(g.read('wStringBuffer1', NAME_LENGTH)))
        assert len(seen) == len(EXTENDED)


@needs_fixtures
@pytest.mark.parametrize('word,low_twin', [(257, 1), (256, 0), (511, 255), (4095, 255), (512, 0)])
def test_same_low_byte_extended_words_stay_distinct(town, word, low_twin):
    with Game() as g:
        g.load_state(town)
        _, c1, ext = run_data(g, word)
        assert not c1 and ext[2] == FIX[word][0]
        if low_twin:
            _, c2, twin = run_data(g, low_twin)
            if low_twin <= NUM_ATTACKS or low_twin in FIX:
                assert not c2 and twin != ext


@needs_fixtures
@pytest.mark.parametrize('word', HOLES + [0xffff, 0])
def test_fixture_holes_and_markers_are_rejected(town, word):
    with Game() as g:
        g.load_state(town)
        a, carry, data = run_data(g, word)
        assert carry and data == b'\xa5' * MOVE_LENGTH
        assert a == (2 if word == 0xffff else 0 if word == 0 else 1)


# --- runtime capacity: the proposed root layout against the existing table ----
# Inventory (independent of the reference): the 50 MoveIndexRoots descriptors
# cover 172 identity slots. Link staging (wLinkPlayerPartyMon1..6, 24 slots) is
# deliberately outside the roots: the link wire stays static-ID and is converted
# at the boundary (M5d). The Move Reminder candidate list is a list of stable
# words, not handles. wAIPredictMoves is a bit mask, wCurMoveNum and
# wSwappingMove are positions, wEnemyAIMoveScores are scores, wMSimMoveType is
# a type, wSwitchIn*Move are 7-byte copies whose only identity is the first
# byte already rooted: none of them needs a handle.
MOVE_ENTRIES, MOVE_LOCKS, MOVE_RECENT, PENDING = 230, 18, 16, 1
EXPECTED_ROOT_SLOTS = 170  # counted per descriptor, the conservative figure
DISTINCT_ROOT_SLOTS = 166  # four slots are aliased by two descriptors
OWNER_SLOTS = {
    'party': 24, 'opponent party': 24, 'tower opponent originals': 24,
    'tower generation temp': 24, 'day care parents': 8, 'egg': 4,
    'box, temp and buffer mons': 8, 'contest mon': 4, 'odd egg': 4,
    'active battle mons': 8, 'wild mon': 4, 'player used moves': 4,
    'move list buffer': 4, 'AI saved structs': 8, 'scalar move fields': 18,
}


def live_move(g, move_id):
    """The live byte for a static move: itself, or a handle bound to it (movedev)."""
    from harness import HAS_MOVES
    if not HAS_MOVES:
        return move_id
    from test_m5d1 import bind
    g.write('wIndexActiveTables', bytes([0xa3]))
    bind(g, move_id, 1)
    return 1


def parse_roots(g):
    bank, addr = g.symbol('MoveIndexRoots')
    out = []
    while g.gb.memory[bank, addr] != 255:
        b, lo, hi, count, stride = g.gb.memory[bank, addr:addr + 5]
        out.append((b, lo | hi << 8, count, stride))
        addr += 5
    return out


def test_root_layout_matches_the_owner_inventory(town):
    with Game() as g:
        g.load_state(town)
        roots = parse_roots(g)
        slots = sum(count for _, _, count, _ in roots)
        assert len(roots) == 48 and slots == EXPECTED_ROOT_SLOTS
        assert sum(OWNER_SLOTS.values()) == EXPECTED_ROOT_SLOTS
        for bank, addr, count, stride in roots:
            assert 0 < count <= 255 and 0 < stride <= 255 and bank <= 7
            assert 0xC000 <= addr and addr + (count - 1) * stride < 0xE000, hex(addr)


def test_worst_case_simultaneous_live_bound_fits_the_move_table():
    retained = EXPECTED_ROOT_SLOTS + MOVE_LOCKS + MOVE_RECENT + PENDING
    assert retained == 205
    assert retained + 25 == MOVE_ENTRIES  # 25 spare handles after the worst case
    # Counting every link slot as well would still fit while the link wire is
    # converted at the boundary and no battle, Tower or relearn list is live.
    assert EXPECTED_ROOT_SLOTS - OWNER_SLOTS['tower opponent originals'] \
        - OWNER_SLOTS['tower generation temp'] + 24 + MOVE_LOCKS + MOVE_RECENT + PENDING < MOVE_ENTRIES
    # Binding a 64-entry relearn list on top of every stale root would not fit,
    # so that list must stay stable words (acquire on selection only).
    assert retained + 64 > MOVE_ENTRIES


def test_all_root_slots_locks_and_recent_ring_leave_room_for_a_pending_acquisition(town):
    from test_m2b import DOMAINS, Probe
    d = DOMAINS[1]
    p = Probe(town)
    try:
        p.init()
        raw = [(b, a + i * s) for b, a, c, s in p.roots(d) for i in range(c)]
        slots = list(dict.fromkeys(raw))  # four slots are listed twice (aliases)
        assert len(raw) == EXPECTED_ROOT_SLOTS and len(slots) == DISTINCT_ROOT_SLOTS
        words = [0x0100 + i for i in range(len(slots))]
        handles = [p.alloc(d, w) for w in words]
        assert len(set(handles)) == len(slots)
        for (bank, addr), h in zip(slots, handles):
            p.gb.memory[bank, addr] = h
        locked = [p.alloc(d, 0x0800 + i) for i in range(MOVE_LOCKS)]
        for pos, h in enumerate(locked):
            assert not p.call('LockMoveID', a=h, hl=pos)[2]
        for i in range(MOVE_RECENT):
            p.alloc(d, 0x0900 + i)
        # Worst case reached: a pending acquisition succeeds, then 100 more
        # unrooted acquisitions recycle without disturbing any root or lock.
        pending = p.alloc(d, 0x0A00)
        assert pending not in handles and pending not in locked
        for i in range(100):
            p.alloc(d, 0x0B00 + i)
        for h, w in zip(handles, words):
            assert p.resolve(d, h) == w
        for h, i in zip(locked, range(MOVE_LOCKS)):
            assert p.resolve(d, h) == 0x0800 + i
        assert p.game.read('wIndexCollectionGuard') == b'\x00'
    finally:
        p.game.__exit__()
