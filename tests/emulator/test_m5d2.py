"""M5d-2: move ownership and persistent adapters (movedev build only)."""
import pytest

from harness import Game, HAS_MOVES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m5c import static_ids
from test_m5d1 import bind as bind_move, prep, table_words, regs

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


@pytest.mark.parametrize('words', WORD_SETS)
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
