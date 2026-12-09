"""M5d-2: move ownership and persistent adapters (movedev build only)."""
import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m5c import static_ids
from test_m5d1 import bind as bind_move, prep, table_words, regs

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the synthetic extended words (make movedev)')
RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
TACKLE, GROWL = IDS['TACKLE'], IDS['GROWL']
WORD_SETS = [
    [TACKLE, GROWL, 0, 0],
    [254, 255, 256, 257],
    [511, 512, 4095, TACKLE],
    [4095, 0, 257, 0],
]


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def bind_species(g, word, handle):
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    n = g.read('wPokemonIndexTableUsedSlots')[0]
    g.write('wPokemonIndexTableUsedSlots', bytes([max(n, handle)]))


def stored_words(g):
    t = table_words(g)
    return [t[h] if h else 0 for h in g.read('wBufferMonMoves', 4)]


@pytest.mark.parametrize('words', [WORD_SETS[0]] + [pytest.param(w, marks=needs_fixtures) for w in WORD_SETS[1:]])
def test_pc_record_round_trip_stores_words_not_handles(town, words):
    with Game() as g:
        prep(g, town, {})
        bind_species(g, 41, 41)
        handles = [200 - i * 37 if w else 0 for i, w in enumerate(words)]
        for w, h in zip(words, handles):
            if w:
                bind_move(g, w, h)
        call(g, 'CopyBetweenPartyAndTemp', bc=0x0101)
        g.write('wBufferMonSpecies', bytes([41]))
        g.write('wBufferMonAltSpecies', bytes([41]))
        g.write('wBufferMonBox', bytes([1]))
        g.write('wBufferMonSlot', bytes([3]))
        g.write('wBufferMonMoves', bytes(handles))
        call(g, 'UpdateStorageBoxMonFromTemp')
        assert not g.gb.register_file.F & 0x10
        # Fresh tables: the reread must bind new handles to the same words.
        call(g, 'InitIndexTables', wram_bank=5)
        g.write('wBufferMonMoves', bytes(4))
        call(g, 'GetStorageBoxMon', bc=0x0103)
        assert not g.gb.register_file.F & 0x10
        assert stored_words(g) == words
        got = list(g.read('wBufferMonMoves', 4))
        assert all((h == 0) == (w == 0) for h, w in zip(got, words))
        assert got != handles or not any(words)


@needs_fixtures
def test_pc_read_collects_garbage_to_reserve_handles(town):
    with Game() as g:
        prep(g, town, {})
        bind_species(g, 41, 41)
        bind_move(g, 4095, 5)
        bind_move(g, 511, 6)
        call(g, 'CopyBetweenPartyAndTemp', bc=0x0101)
        g.write('wBufferMonSpecies', bytes([41]))
        g.write('wBufferMonAltSpecies', bytes([41]))
        g.write('wBufferMonBox', bytes([1]))
        g.write('wBufferMonSlot', bytes([3]))
        g.write('wBufferMonMoves', bytes([5, 6, 0, 0]))
        call(g, 'UpdateStorageBoxMonFromTemp')
        # Fill the table with unrooted garbage: a read must collect, not fail.
        g.write('wBufferMonMoves', bytes(4))
        for h in range(1, 231):
            bind_move(g, 1 + (h % 200), h)
        g.write('wMoveIndexTableUsedSlots', bytes([230]))
        call(g, 'GetStorageBoxMon', bc=0x0103)
        assert not g.gb.register_file.F & 0x10
        assert stored_words(g)[:2] == [4095, 511]


def _save(g):
    g.hook('StorageCommitDraft')
    g.write('wOptions3', bytes((g.read('wOptions3')[0] | 8,)))
    g.press('start', 60, 100)
    g.until(lambda: 'StorageCommitDraft' in g.hits, limit=4000, button='a')
    g.tick(120)
    return g.export_cartridge()


def _continue(g):
    from test_save_reload import _continue as cont
    cont(g)


def _party_words(g):
    t = table_words(g)
    return [[t[h] if h else 0 for h in g.read('wPartyMon%dMoves' % m, 4)] for m in (1, 2)]


SAVE_SETS = [
    [TACKLE, 254, 255, 256],
    [257, 511, 512, 4095],
]


@needs_fixtures
def test_game_save_reload_stores_words_and_rebinds_handles(town):
    with Game() as g:
        g.load_state(town)
        g.write('wIndexActiveTables', bytes([0xa3]))
        n = g.read('wPartyCount')[0]
        handles = [[(60 + 13 * i + 41 * m) % 230 + 1 for i in range(4)] for m in range(2)]
        for m, words in enumerate(SAVE_SETS):
            if m >= n:
                pytest.skip('town party has fewer than two mons')
            for w, h in zip(words, handles[m]):
                bind_move(g, w, h)
            g.write('wPartyMon%dMoves' % (m + 1), bytes(handles[m]))
        ram, rtc = _save(g)
        saved = [list(handles[0]), list(handles[1])]
    assert not any(bytes(h) in ram for h in saved if any(h))  # handles never persisted verbatim
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        assert _party_words(g) == SAVE_SETS
        got = [list(g.read('wPartyMon%dMoves' % m, 4)) for m in (1, 2)]
        assert got != saved


def _link(g, b, count, structs):
    """Run DynLinkWireConvert on the OT party area (HL list, DE structs)."""
    g.write('wOTPartyCount', bytes([count]) + bytes(7))
    for i, st in enumerate(structs):
        g.write('wOTPartyMon%dSpecies' % (i + 1), bytes([st['species']]))
        g.write('wOTPartyMon%dMoves' % (i + 1), bytes(st['moves']))
    g.write('wOTPartySpecies', bytes(st['species'] for st in structs) + b'\xff')
    call(g, 'DynLinkWireConvert', hl=g.symbol('wOTPartyCount')[1], de=g.symbol('wOTPartyMons')[1], bc=b << 8, wram_bank=1, ie=0)
    return g.gb.register_file


def test_link_wire_converts_moves_at_the_boundary(town):
    with Game() as g:
        prep(g, town, {})
        g.write('wIndexActiveTables', bytes([0xa3]))
        # incoming: static identities become fresh handles bound to those words
        r = _link(g, 1, 2, [dict(species=1, moves=[TACKLE, GROWL, 0, 0]), dict(species=4, moves=[GROWL, 0, 0, 0])])
        assert not r.F & 0x10
        t = table_words(g)
        m1 = list(g.read('wOTPartyMon1Moves', 4))
        m2 = list(g.read('wOTPartyMon2Moves', 4))
        assert [t[h] if h else 0 for h in m1] == [TACKLE, GROWL, 0, 0]
        assert [t[h] if h else 0 for h in m2] == [GROWL, 0, 0, 0]
        assert m1[1] == m2[0]  # one word, one handle
        # outgoing: handles resolve back to the static identities, in place
        r = _link(g, 0, 2, [dict(species=g.read('wOTPartyMon1Species')[0], moves=m1), dict(species=g.read('wOTPartyMon2Species')[0], moves=m2)])
        assert not r.F & 0x10
        assert list(g.read('wOTPartyMon1Moves', 4)) == [TACKLE, GROWL, 0, 0]
        assert list(g.read('wOTPartyMon2Moves', 4)) == [GROWL, 0, 0, 0]


@pytest.mark.parametrize('word', [254, 511, 4095])
def test_link_rejects_unrepresentable_move_identities(town, word):
    with Game() as g:
        prep(g, town, {})
        g.write('wIndexActiveTables', bytes([0xa3]))
        bind_move(g, word, 9)
        bind_move(g, TACKLE, 10)
        bind_species(g, 1, 1)
        ok = _link(g, 0, 1, [dict(species=1, moves=[10, 0, 0, 0])])
        assert not ok.F & 0x10  # the static word alone converts
        r = _link(g, 0, 1, [dict(species=1, moves=[10, 9, 0, 0])])
        assert r.F & 0x10  # nothing above NUM_ATTACKS reaches the wire


@needs_fixtures
def test_pc_read_failure_publishes_no_partial_moveset(town):
    with Game() as g:
        prep(g, town, {})
        bind_species(g, 41, 41)
        for w, h in ((TACKLE, 5), (4095, 6), (254, 7)):
            bind_move(g, w, h)
        call(g, 'CopyBetweenPartyAndTemp', bc=0x0101)
        g.write('wBufferMonSpecies', bytes([41]))
        g.write('wBufferMonAltSpecies', bytes([41]))
        g.write('wBufferMonBox', bytes([1]))
        g.write('wBufferMonSlot', bytes([3]))
        g.write('wBufferMonMoves', bytes([5, 6, 7, 0]))
        call(g, 'UpdateStorageBoxMonFromTemp')
        assert not g.gb.register_file.F & 0x10
        # An unusable table: no handle can be reserved. The read fails as a Bad
        # Egg and the moveset carries no partial handles.
        call(g, 'InitIndexTables', wram_bank=5)
        g.write('wIndexActiveTables', bytes([0]))
        g.write('wBufferMonMoves', b'\xee' * 4)
        call(g, 'GetStorageBoxMon', bc=0x0103)
        assert g.gb.register_file.F & 0x10  # Bad Egg
        assert list(g.read('wBufferMonMoves', 4))[1:] == [0, 0, 0]
        # Only the Bad Egg template's own Tackle is bound: none of the record's words.
        assert stored_words(g) == [TACKLE, 0, 0, 0]
        assert table_words(g)[1] == TACKLE and g.read('wMoveIndexTableUsedSlots')[0] == 1


def test_factory_sram_stores_static_moves_never_handles(town):
    from test_m3d4b1 import TEMPLATES
    offers = bytes.fromhex(TEMPLATES['offers'])
    with Game() as g:
        prep(g, town, {})
        # Pre-bind the template's moves at scattered handles so a handle that
        # leaked into SRAM could not equal the static ID it stands for.
        for i, move in enumerate(sorted({m for n in range(6) for m in offers[9 + n * 48 + 1:9 + n * 48 + 5] if m})):
            bind_move(g, move, 200 - 13 * i)
        g.write('sBattleFactoryOffers', offers)
        before = g.read('wMoveIndexTableUsedSlots')[0]
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert not g.gb.register_file.F & 0x10
        live = [m for n in range(6) for m in g.read('wPartyMon%dMoves' % (n + 1), 4)]
        assert all(h == 0 or 1 <= h <= 230 for h in live)
        assert [m for n in range(6) for m in offers[9 + n * 48 + 1:9 + n * 48 + 5]] != live
        g.write('sBattleFactoryOffers', bytes(len(offers)))
        call(g, 'BattleFactory_SaveOffers', ie=1)
        assert g.read('sBattleFactoryOffers', len(offers)) == offers
        assert g.read('wMoveIndexTableUsedSlots')[0] >= before
