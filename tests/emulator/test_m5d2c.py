"""M5d-2c: move ownership, collection and rollback (movedev build)."""
import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES
from opening import reach_town
from battle_setup import start_wild_battle
from test_battle import call_rom_routine as call
from test_m5c import static_ids
from test_m5d1 import bind, prep, table_words
from test_m5d2a import MEMBER, STRIDE, stored_image, live_words, scatter

RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
CF = 0x10
# 24 words with repeats (a word has one handle). The fixtures build uses synthetic extended
# words; the product build uses roster moves.
if HAS_FIXTURES:
    FULL = [[255, 256, 512, 4095], [254, 257, 511, 255], [4095, 512, 256, 254],
            [511, 257, 255, 256], [512, 254, 4095, 257], [255, 511, 256, 512]]
    SECOND, EXT = [[511, 512, 255, 256]] * 6, 512
else:
    FULL = [[200, 201, 202, 203], [204, 205, 200, 201], [203, 202, 206, 204],
            [205, 201, 200, 202], [206, 204, 203, 205], [200, 205, 202, 206]]
    SECOND, EXT = [[207, 208, 209, 210]] * 6, 211

PEAK = [[40 + 4 * m + k for k in range(4)] for m in range(6)]  # 24 distinct ordinary moves


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def root_slots(g):
    """Every distinct (bank, address) of MoveIndexRoots and the descriptor count."""
    bank, ptr = g.symbol('MoveIndexRoots')
    out, descriptors = [], 0
    while True:
        d = bytes(g.gb.memory[bank, ptr:ptr + 5])
        if d[0] == 0xff:
            break
        b, addr, count, stride = d[0], d[1] | d[2] << 8, d[3], d[4]
        out += [(b, addr + i * stride) for i in range(count)]
        ptr += 5
        descriptors += 1
    return out, descriptors


def mem(g, bank, addr):
    return g.gb.memory[addr] if bank == 0 else g.gb.memory[bank, addr]


def put(g, bank, addr, v):
    if bank == 0:
        g.gb.memory[addr] = v
    else:
        g.gb.memory[bank, addr] = v


def fill_table(g, reachable, garbage_from):
    """Bind handles 1..230 to words; handles in `reachable` stay, the rest is garbage."""
    g.write('wMoveIndexTableEntries', bytes(460))
    for h in range(1, 231):
        bind(g, 300 + h if h in reachable else 1 + (h * 7) % 250, h)
    g.write('wMoveIndexTableUsedSlots', bytes([230]))


def reachable(g):
    """Handles a collection must keep: root slot values, locks and recents."""
    vals = {mem(g, b, a) for b, a in root_slots(g)[0]}
    lock = g.symbol('wMoveIndexTableLockedEntries')[1]
    vals |= set(g.gb.memory[3, lock:lock + 34])
    return {v for v in vals if 1 <= v <= 230}


def bound(g):
    return sum(1 for w in table_words(g).values() if w)


def test_root_inventory_is_170_slots_166_distinct_and_the_hidden_references_are_34(town):
    with Game() as g:
        g.load_state(town)
        slots, descriptors = root_slots(g)
        assert (descriptors, len(slots)) == (48, 170)
        assert len(set(slots)) == 166  # two union aliases appear twice: 4 slots are not distinct
        assert g.symbol('wMoveIndexTableEnd')[1] - g.symbol('wMoveIndexTableLockedEntries')[1] == 18 + 16


def test_collection_keeps_exactly_the_roots_locks_and_recents_at_200(town):
    """Peak reachable handles: every distinct root address, lock and recent entry."""
    with Game() as g:
        prep(g, town, {})
        slots = list(dict.fromkeys(root_slots(g)[0]))
        lock = g.symbol('wMoveIndexTableLockedEntries')[1]
        recent = g.symbol('wMoveIndexTableLastAllocated')[1]
        reach = set(range(1, 201))
        fill_table(g, reach, 201)
        for i, (b, a) in enumerate(slots):
            put(g, b, a, i + 1)  # handles 1..166
        for i in range(18):
            g.gb.memory[3, lock + i] = 167 + i
        for i in range(16):
            g.gb.memory[3, recent + i] = 185 + i
        call(g, 'DynReserveMoves', a=30, ie=0)
        assert not g.gb.register_file.F & CF
        t = table_words(g)
        assert sum(1 for h in range(1, 231) if t[h]) == 200  # garbage 201..230 freed
        assert all(t[h] for h in range(1, 201)) and not any(t[h] for h in range(201, 231))
        # 30 are free: a full 24-word team fits with room to spare, 31 does not.
        call(g, 'DynReserveMoves', a=31, ie=0)
        assert g.gb.register_file.F & CF


def test_unrooted_and_stale_handles_are_freed_and_reuse_reads_the_new_word(town):
    with Game() as g:
        prep(g, town, {})
        fill_table(g, set(), 0)
        g.write('wBattleMonMoves', bytes([10, 0, 0, 0]))
        bind(g, EXT, 10)
        call(g, 'DynReserveMoves', a=1, ie=0)
        t = table_words(g)
        keep = reachable(g)
        assert 10 in keep and t[10] == EXT
        assert {h for h, w in t.items() if w} == keep  # exactly the rooted handles
        g.write('wBattleMonMoves', bytes(4))  # the root goes stale
        g.write('wMoveIndexTableUsedSlots', bytes([230]))  # a full table collects again
        call(g, 'DynReserveMoves', a=1, ie=0)
        t = table_words(g)
        assert not t[10] and {h for h, w in t.items() if w} == reachable(g)
        call(g, 'DynAcquireMoveWord', hl=EXT, ie=0)
        h = g.gb.register_file.A
        assert 1 <= h <= 230 and table_words(g)[h] == EXT and not g.gb.register_file.F & CF


def test_locks_and_recents_protect_handles_and_position_18_is_rejected(town):
    with Game() as g:
        prep(g, town, {})
        fill_table(g, set(), 0)
        lock = g.symbol('wMoveIndexTableLockedEntries')[1]
        recent = g.symbol('wMoveIndexTableLastAllocated')[1]
        g.gb.memory[3, lock + 17] = 33
        g.gb.memory[3, recent + 15] = 34
        call(g, 'DynReserveMoves', a=1, ie=0)
        t = table_words(g)
        assert t[33] and t[34] and {h for h, w in t.items() if w} == reachable(g)
        call(g, 'LockMoveID', a=33, hl=17, ie=0)
        assert not g.gb.register_file.F & CF
        call(g, 'LockMoveID', a=33, hl=18, ie=0)
        assert g.gb.register_file.F & CF  # 18 locks only


def test_factory_load_succeeds_at_the_peak_and_binds_each_word(town):
    with Game() as g:
        prep(g, town, {})
        slots = list(dict.fromkeys(root_slots(g)[0]))
        lock = g.symbol('wMoveIndexTableLockedEntries')[1]
        recent = g.symbol('wMoveIndexTableLastAllocated')[1]
        fill_table(g, set(range(1, 201)), 201)
        for i, (b, a) in enumerate(slots):
            put(g, b, a, i + 1)
        for i in range(18):
            g.gb.memory[3, lock + i] = 167 + i
        for i in range(16):
            g.gb.memory[3, recent + i] = 185 + i
        g.write('sBattleFactoryOffers', stored_image(g, PEAK))
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert not g.gb.register_file.F & CF
        assert live_words(g) == PEAK
        # 200 reachable plus the 24 new handles: the measured peak, within 230.
        assert bound(g) == 224


def test_factory_reserve_failure_preserves_party_table_and_storage(town):
    for routine, sram in (('BattleFactory_LoadOffers', 'sBattleFactoryOffers'),
                          ('BattleFactory_LoadTeam', 'sBattleFactoryTeam')):
        with Game() as g:
            prep(g, town, {})
            scatter(g, FULL)
            first = stored_image(g, FULL)
            g.write(sram, first)
            call(g, routine, ie=1)
            assert live_words(g) == FULL
            party, table = g.read('wPartyCount', 428), g.read('wMoveIndexTableEntries', 460)
            used = g.read('wMoveIndexTableUsedSlots')
            other = [[1, 2, 3, 4]] * 6
            second = stored_image(g, SECOND)
            g.write(sram, second)
            g.write('wIndexCollectionGuard', bytes([1]))  # the table refuses every call
            call(g, routine, ie=1)
            assert g.gb.register_file.F & CF
            assert g.read('wPartyCount', 428) == party
            assert g.read('wMoveIndexTableEntries', 460) == table
            assert g.read('wMoveIndexTableUsedSlots') == used
            assert g.read(sram, len(second)) == second
            assert live_words(g) == FULL
            g.write('wIndexCollectionGuard', bytes([0]))  # and a retry then succeeds
            call(g, routine, ie=1)
            assert not g.gb.register_file.F & CF
            assert live_words(g) == SECOND


def test_factory_offer_copy_failure_keeps_party_and_offers(town):
    with Game() as g:
        prep(g, town, {})
        scatter(g, FULL)
        g.write('sBattleFactoryTeam', stored_image(g, FULL))
        call(g, 'BattleFactory_LoadTeam', ie=1)
        party, table = g.read('wPartyCount', 428), g.read('wMoveIndexTableEntries', 460)
        img = stored_image(g, SECOND)
        g.write('sBattleFactoryOffers', img)
        g.write('wCurPartyMon', b'\x00')
        g.write('wIndexCollectionGuard', bytes([1]))
        call(g, 'BattleFactory_CopyOfferToParty', bc=0x0001, ie=1)
        assert g.gb.register_file.F & CF
        assert g.read('wPartyCount', 428) == party and g.read('wMoveIndexTableEntries', 460) == table
        assert g.read('sBattleFactoryOffers', len(img)) == img


# ---- game load: a full table of unrooted garbage forces a collection while restoring ----

def _saved_game(town):
    from test_m5d2 import _save, SAVE_SETS
    with Game() as g:
        g.load_state(town)
        g.write('wIndexActiveTables', bytes([0xa3]))
        if g.read('wPartyCount')[0] < 2:
            pytest.skip('town party has fewer than two mons')
        for m, words in enumerate(SAVE_SETS):
            hs = [(60 + 13 * i + 41 * m) % 230 + 1 for i in range(4)]
            for w, h in zip(words, hs):
                bind(g, w, h)
            g.write('wPartyMon%dMoves' % (m + 1), bytes(hs))
        return _save(g)


@pytest.mark.skipif(not HAS_FIXTURES, reason='the saved sets hold synthetic extended words')
def test_game_load_forces_a_collection_and_restores_every_move(town):
    from test_m5d2 import _continue, _party_words, SAVE_SETS
    ram, rtc = _saved_game(town)
    with Game(ram=ram, rtc=rtc) as g:
        g.write('wIndexActiveTables', bytes([0xa3]))
        g.write('wIndexCollectionGuard', bytes([0]))
        seen, filled = [], []

        def garbage(_):  # as the restore starts, leave no free handle (all unrooted)
            if not filled:
                filled.append(1)
                fill_table(g, set(), 0)

        g.gb.hook_register(*g.symbol('StorageDynReserveMoves'), garbage, None)
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: seen.append(1), None)
        _continue(g)
        assert seen, 'the restore collected'
        assert _party_words(g) == SAVE_SETS
        assert all(1 <= h <= 230 for m in (1, 2) for h in g.read('wPartyMon%dMoves' % m, 4) if h)


# ---- battle paths: a real collection runs inside the turn with garbage elsewhere ----

H = {name: 17 + 11 * i for i, name in enumerate(['METRONOME', 'TACKLE', 'TRANSFORM', 'GROWL'])}
SINGLES = ['wMagicBounceSavedMove', 'wSwitchInSavedEnemyMove', 'wSwitchInSavedPlayerMove',
           'wDisabledMove', 'wEnemyDisabledMove']
WORDS = [254, 255, 256, 257, 511, 512, 4095, 9, 10, 11, 12, 13, 14, 15]


def battle_with_witnesses(g, town, lead):
    prep(g, town, {IDS[n]: H[n] for n in H})
    g.write('wPartyMon1Moves', bytes([H[lead], 0, 0, 0]))
    g.write('wPartyMon1PP', bytes([5, 0, 0, 0]))
    start_wild_battle(g)
    g.write('wEnemyMonMoves', bytes([H['TACKLE']] * 4))
    g.write('wEnemyMonPP', bytes([0x20] * 4))
    msim = g.symbol('wBattleMonMoves')[1] - g.symbol('wBattleMonSpecies')[1]
    witness, nxt = {}, 100
    cells = [(n, g.symbol(n)) for n in SINGLES]
    cells += [('wMSimSavedStruct+%d' % (msim + k), (g.symbol('wMSimSavedStruct')[0], g.symbol('wMSimSavedStruct')[1] + msim + k)) for k in range(4)]
    cells += [('wMSimSavedPlayerMon+%d' % (msim + k), (g.symbol('wMSimSavedPlayerMon')[0], g.symbol('wMSimSavedPlayerMon')[1] + msim + k)) for k in range(4)]
    for i, (name, (b, a)) in enumerate(cells):
        word = WORDS[i % len(WORDS)]
        bind(g, word, nxt)
        put(g, b, a, nxt)
        witness[name] = (b, a, nxt, word)
        nxt += 1
    # Everything else bound is garbage: the table is full, so the next acquisition collects.
    t = table_words(g)
    for h in range(1, 231):
        if not t[h]:
            bind(g, 1000 + h, h)  # uninstalled words: nothing in the turn can reuse them
    g.write('wMoveIndexTableUsedSlots', bytes([230]))
    return witness


def check_witnesses(g, witness):
    t = table_words(g)
    for name, (b, a, h, word) in witness.items():
        assert mem(g, b, a) == h and t[h] == word, name


def test_forced_struggle_collects_in_the_turn_and_keeps_every_witness(town):
    with Game() as g:
        w = battle_with_witnesses(g, town, 'TACKLE')
        g.write('wBattleMonPP', bytes(4))
        g.write('wBattleMonSpeed', b'\xff\xff')
        seen = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: seen.append(1), None)
        enemy_hp = int.from_bytes(g.read('wEnemyMonHP', 2), 'big')
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.until(lambda: int.from_bytes(g.read('wEnemyMonHP', 2), 'big') < enemy_hp, limit=6000, button='a')
        assert seen, 'Struggle collected a full table'
        check_witnesses(g, w)
        t = table_words(g)
        assert t[g.read('wCurPlayerMove')[0]] == IDS['STRUGGLE']
        assert t[H['TACKLE']] == IDS['TACKLE']  # the moves in use survived too
        assert g.read('wBattleMonMoves', 1) == bytes([H['TACKLE']])


def test_metronome_collects_in_the_turn_and_runs_a_real_move(town):
    with Game() as g:
        w = battle_with_witnesses(g, town, 'METRONOME')
        g.write('wBattleMonSpeed', b'\xff\xff')
        seen = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: seen.append(1), None)
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: seen, limit=6000, button='a')
        g.until(lambda: 'BattleMenu' in g.hits, limit=6000, button='a')
        check_witnesses(g, w)
        t = table_words(g)
        assert t[H['METRONOME']] == IDS['METRONOME']  # the player's own move survived
        assert g.read('wBattleMonMoves', 1) == bytes([H['METRONOME']])


def test_transform_then_a_collection_keeps_the_copied_moves(town):
    with Game() as g:
        battle_with_witnesses(g, town, 'TRANSFORM')
        g.write('wEnemyMonMoves', bytes([H['TACKLE'], H['GROWL'], H['TACKLE'], H['GROWL']]))
        g.write('wBattleMonSpeed', b'\xff\xff')
        g.hook('BattleMenu')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattleMenu' in g.hits, limit=6000, button='a')
        t = table_words(g)
        copied = [t[h] if h else 0 for h in g.read('wBattleMonMoves', 4)]
        assert copied == [IDS['TACKLE'], IDS['GROWL'], IDS['TACKLE'], IDS['GROWL']]
        # Next turn: nothing usable, so Struggle allocates into a full table of garbage.
        seen = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: seen.append(1), None)
        for h, w in table_words(g).items():
            if w == IDS['STRUGGLE']:  # make the forced Struggle allocate a fresh handle
                bind(g, 0, h)
        for h in range(1, 231):
            if not table_words(g)[h]:
                bind(g, 1000 + h, h)
        g.write('wMoveIndexTableUsedSlots', bytes([230]))
        g.write('wBattleMonPP', bytes(4))
        enemy_hp = int.from_bytes(g.read('wEnemyMonHP', 2), 'big')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.until(lambda: int.from_bytes(g.read('wEnemyMonHP', 2), 'big') < enemy_hp, limit=6000, button='a')
        assert seen
        t = table_words(g)
        assert [t[h] if h else 0 for h in g.read('wBattleMonMoves', 4)] == copied


def test_move_struct_holds_the_animation_byte_never_a_handle(town):
    """M5d-2 dropped the wPlayer/EnemyMoveStruct roots: byte 0 is the data record's
    animation id (static), so no handle can be reachable only through it."""
    with Game() as g:
        g.load_state(town)
        dest = g.symbol('wStringBuffer2')[1]
        for k, move in enumerate((IDS['TACKLE'], IDS['GROWL'], IDS['METRONOME'], IDS['TRANSFORM'])):
            prep(g, town, {move: 150 + 7 * k})
            call(g, 'GetMoveData', a=150 + 7 * k - 1, de=dest, wram_bank=1)
            assert g.read('wStringBuffer2', 1)[0] == move != 150 + 7 * k


# ---- M5d-2d: species acquisition in the Factory load, reservation protection, locks ----

def fail_at_species_call(g, n):
    """Make the n-th DynAcquireWord call (0-based) see a busy table: it fails."""
    calls = []

    def hook(_):
        calls.append(1)
        if len(calls) == n + 1:
            g.gb.memory[3, g.symbol('wIndexCollectionGuard')[1]] = 1

    g.gb.hook_register(*g.symbol('DynAcquireWord'), hook, None)
    return calls


@pytest.mark.parametrize('member', range(6))
@pytest.mark.parametrize('routine,sram', [('BattleFactory_LoadOffers', 'sBattleFactoryOffers'),
                                          ('BattleFactory_LoadTeam', 'sBattleFactoryTeam')])
def test_factory_species_failure_keeps_party_rentals_offers_and_storage(town, routine, sram, member):
    with Game() as g:
        prep(g, town, {})
        scatter(g, FULL)
        first = stored_image(g, FULL)
        g.write(sram, first)
        call(g, routine, ie=1)
        assert not g.gb.register_file.F & CF
        party = g.read('wPartyCount', 428)
        table, used = g.read('wMoveIndexTableEntries', 460), g.read('wMoveIndexTableUsedSlots')
        other = bytes(g.read('sBattleFactoryOffers' if sram == 'sBattleFactoryTeam' else 'sBattleFactoryTeam', 428))
        second = stored_image(g, SECOND)
        g.write(sram, second)
        calls = fail_at_species_call(g, member)
        call(g, routine, ie=1)
        assert len(calls) >= member + 1 and g.gb.register_file.F & CF
        g.write('wIndexCollectionGuard', bytes([0]))
        assert g.read('wPartyCount', 428) == party  # list, records, names: all as before
        assert g.read('wMoveIndexTableEntries', 460) == table
        assert g.read('wMoveIndexTableUsedSlots') == used
        assert g.read(sram, len(second)) == second
        assert bytes(g.read('sBattleFactoryOffers' if sram == 'sBattleFactoryTeam' else 'sBattleFactoryTeam', 428)) == other
        assert live_words(g) == FULL
        call(g, routine, ie=1)  # and the retry works
        assert not g.gb.register_file.F & CF
        assert live_words(g) == SECOND


@pytest.mark.parametrize('member', [0, 3, 5])
def test_factory_uninstalled_species_word_is_refused_before_any_write(town, member):
    with Game() as g:
        prep(g, town, {})
        scatter(g, FULL)
        g.write('sBattleFactoryOffers', stored_image(g, FULL))
        call(g, 'BattleFactory_LoadOffers', ie=1)
        party, table = g.read('wPartyCount', 428), g.read('wMoveIndexTableEntries', 460)
        img = bytearray(stored_image(g, FULL))
        img[1 + member] = 3  # word 0x3xx, not an installed species
        img[MEMBER + member * STRIDE] = 0xee
        g.write('sBattleFactoryOffers', bytes(img))
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert g.gb.register_file.F & CF
        assert g.read('wPartyCount', 428) == party and g.read('wMoveIndexTableEntries', 460) == table
        assert g.read('sBattleFactoryOffers', len(img)) == bytes(img)


def test_species_phase_never_touches_the_reserved_move_handles(town):
    """Between the reservation and the bindings only the species table is used."""
    with Game() as g:
        prep(g, town, {})
        g.write('sBattleFactoryOffers', stored_image(g, PEAK))
        snaps = []

        def snap(_):
            snaps.append((g.read('wMoveIndexTableEntries', 460), g.read('wMoveIndexTableUsedSlots')))

        g.gb.hook_register(*g.symbol('BattleFactory_AcquireStoredSpecies'), snap, None)
        g.gb.hook_register(*g.symbol('BattleFactory_StoredMovesToLive'), snap, None)
        gcs = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: gcs.append(1), None)
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert len(snaps) == 2 and snaps[0] == snaps[1]
        assert not gcs  # no collection between the reservation and publication
        assert live_words(g) == PEAK


def test_exact_fit_reservation_binds_24_distinct_words_with_no_collection(town):
    with Game() as g:
        prep(g, town, {})
        g.write('wMoveIndexTableEntries', bytes(460))
        for h in range(1, 207):  # 206 bound: exactly 24 free
            bind(g, 1000 + h, h)
        g.write('wMoveIndexTableUsedSlots', bytes([206]))
        g.write('sBattleFactoryOffers', stored_image(g, PEAK))
        gcs = []
        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), lambda _: gcs.append(1), None)
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert not g.gb.register_file.F & CF and not gcs
        assert live_words(g) == PEAK and bound(g) == 230


def test_all_18_locks_occupied_then_a_19th_is_refused_and_nothing_changes(town):
    with Game() as g:
        prep(g, town, {})
        fill_table(g, set(range(1, 19)), 19)
        for pos in range(18):
            call(g, 'LockMoveID', a=pos + 1, hl=pos, ie=0)
            assert not g.gb.register_file.F & CF
        lock = g.symbol('wMoveIndexTableLockedEntries')[1]
        assert list(g.gb.memory[3, lock:lock + 18]) == list(range(1, 19))
        table = g.read('wMoveIndexTableEntries', 460)
        call(g, 'LockMoveID', a=19, hl=18, ie=0)
        assert g.gb.register_file.F & CF
        call(g, 'LockMoveID', a=231, hl=0, ie=0)  # not a handle
        assert g.gb.register_file.F & CF
        call(g, 'LockMoveID', a=200, hl=0, ie=0)  # a handle with no word bound to it is refused too
        assert g.read('wMoveIndexTableEntries', 460) == table
        assert list(g.gb.memory[3, lock:lock + 18])[1:] == list(range(2, 19))
        # Locked handles survive a collection, the rest is freed.
        g.write('wMoveIndexTableUsedSlots', bytes([230]))
        call(g, 'DynReserveMoves', a=1, ie=0)
        t = table_words(g)
        assert {h for h, w in t.items() if w} == reachable(g)
        assert all(t[h] for h in range(2, 19))
        call(g, 'LockMoveID', a=0, hl=17, ie=0)  # zero unlocks, then the slot is free again
        assert not g.gb.register_file.F & CF and g.gb.memory[3, lock + 17] == 0
