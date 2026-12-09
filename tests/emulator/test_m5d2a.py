"""M5d-2a: trainer, Battle Tower and Battle Factory move identities (movedev build)."""
import pytest

from harness import Game, HAS_MOVES, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine as call
from test_m3d4a import count_calls
from test_m3d4b1 import TEMPLATES
from test_m5c import static_ids
from test_m5d1 import bind as bind_move, prep, table_words

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the synthetic extended words (make movedev)')
RAW_MOVES = True  # these tests write live handles themselves (conftest)
pytestmark = pytest.mark.skipif(not HAS_MOVES, reason='needs the DYNAMIC_MOVES build (make movedev)')
IDS = static_ids()
TACKLE, GROWL = IDS['TACKLE'], IDS['GROWL']
SETS = [
    [TACKLE, 255, 256, 512],
    [4095, 257, 511, 254],
    [GROWL, 0, 512, 0],
    [256, TACKLE, GROWL, 255],
    [512, 255, 0, 0],
    [4095, GROWL, 4095, TACKLE],
]
CF = 0x10
MEMBER = 8  # first record in the stored image
STRIDE = 48


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def pp_offset(g):
    return g.symbol('wPartyMon1PP')[1] - g.symbol('wPartyMon1')[1]


def stored_image(g, sets):
    """The offers template with stable move words in the packed member form."""
    img = bytearray.fromhex(TEMPLATES['offers'])
    for n, words in enumerate(sets):
        base = MEMBER + n * STRIDE
        img[base + 18] = img[base + 19] = 0
        for k, w in enumerate(words):
            img[base + 2 + k] = w & 255
            img[base + 18 + k // 2] |= (w >> 8) << (4 * (k & 1))
            img[base + pp_offset(g) + k] = (k & 1) << 6 | (5 + n + k)
    return bytes(img)


def live_words(g):
    t = table_words(g)
    return [[t[h] if h else 0 for h in g.read('wPartyMon%dMoves' % (n + 1), 4)] for n in range(6)]


def scatter(g, sets):
    """Bind every word at a scattered handle so a handle can never equal its word."""
    words = sorted({w for s in sets for w in s if w})
    for i, w in enumerate(words):
        bind_move(g, w, 229 - 11 * i)


@needs_fixtures
def test_factory_stored_words_round_trip_all_members(town):
    with Game() as g:
        prep(g, town, {})
        scatter(g, SETS)
        img = stored_image(g, SETS)
        g.write('sBattleFactoryOffers', img)
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert g.read('wPartyCount')[0] == 6
        assert live_words(g) == SETS
        handles = [h for n in range(6) for h in g.read('wPartyMon%dMoves' % (n + 1), 4)]
        assert all(h <= 230 for h in handles)
        for n in range(6):  # nibbles consumed, PP and PP Ups untouched
            base = g.symbol('wPartyMon%d' % (n + 1))[1]
            rec = bytes(g.gb.memory[1, base:base + STRIDE])
            assert rec[18:20] == bytes(2)
            assert rec[pp_offset(g):pp_offset(g) + 4] == img[MEMBER + n * STRIDE + pp_offset(g):][:4]
        g.write('sBattleFactoryOffers', bytes(len(img)))
        call(g, 'BattleFactory_SaveOffers', ie=1)
        assert g.read('sBattleFactoryOffers', len(img)) == img  # words, never handles


@needs_fixtures
def test_factory_save_reload_keeps_extended_moves(town):
    from test_m5d2 import _continue, _save
    with Game() as g:
        g.load_state(town)
        g.write('wIndexActiveTables', bytes([0xa3]))
        img = stored_image(g, SETS)
        g.write('sBattleFactoryOffers', img)  # the working copy, in the stored form
        g.write('sBattleFactoryTeam', bytes.fromhex(TEMPLATES['team']))
        g.write('sBattleFactoryCheck', b'\xbf')
        g.write('sFactoryOfferKind', b'\x01')
        ram, rtc = _save(g)
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        assert g.read('sBattleFactoryOffers', len(img)) == img
        g.write('wIndexActiveTables', bytes([0xa3]))
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert live_words(g) == SETS


@needs_fixtures
def test_factory_load_collects_once_before_the_party_is_touched(town):
    with Game() as g:
        prep(g, town, {})
        g.write('wMoveIndexTableEntries', bytes(460))
        # 226 unrooted bindings leave four free handles: the up-front reserve of the
        # whole team (M5d-2c) collects once, before any member is written.
        for h in range(1, 227):
            bind_move(g, 1 + (h * 7) % 250, h)
        g.write('sBattleFactoryOffers', stored_image(g, SETS))
        seen = []
        base = g.symbol('wPartyMon1Moves')[1]
        stride = g.symbol('wPartyMon2Moves')[1] - base
        before = bytes(g.gb.memory[1, base:base + 6 * stride])

        def collected(_):
            seen.append(bytes(g.gb.memory[1, base:base + 6 * stride]))

        g.gb.hook_register(*g.symbol('_MoveTableGarbageCollection'), collected, None)
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert len(seen) == 1 and seen[0] == before  # party untouched at the collection
        assert g.read('wPartyCount')[0] == 6
        assert live_words(g) == SETS


@pytest.mark.parametrize('bad', [258, 1000, 3000])
def test_factory_load_with_an_uninstalled_word_changes_nothing(town, bad):
    with Game() as g:
        prep(g, town, {})
        scatter(g, SETS)
        good = stored_image(g, SETS)
        g.write('sBattleFactoryTeam', good)
        call(g, 'BattleFactory_LoadTeam', ie=1)
        party, used = g.read('wPartyCount', 428), g.read('wMoveIndexTableUsedSlots')
        table = g.read('wMoveIndexTableEntries', 460)
        img = bytearray(good)
        img[MEMBER + 4 * STRIDE + 4] = bad & 255  # fifth member, third move
        img[MEMBER + 4 * STRIDE + 19] = (img[MEMBER + 4 * STRIDE + 19] & 0xf0) | (bad >> 8 & 0xf)
        g.write('sBattleFactoryOffers', bytes(img))
        call(g, 'BattleFactory_LoadOffers', ie=1)
        assert g.gb.register_file.F & CF
        assert g.read('wPartyCount', 428) == party  # live team untouched
        assert g.read('wMoveIndexTableUsedSlots') == used
        assert g.read('wMoveIndexTableEntries', 460) == table
        assert g.read('sBattleFactoryOffers', len(img)) == bytes(img)
        assert g.read('sBattleFactoryTeam', len(img)) == good


@pytest.mark.parametrize('bad', [258, 1000, 3000])
@needs_fixtures
def test_factory_offer_with_an_uninstalled_word_leaves_the_party_unchanged(town, bad):
    with Game() as g:
        prep(g, town, {})
        scatter(g, SETS)
        g.write('sBattleFactoryTeam', stored_image(g, SETS))
        call(g, 'BattleFactory_LoadTeam', ie=1)
        party = g.read('wPartyCount', 428)
        words = [list(s) for s in SETS]
        offer = [[TACKLE, bad & 255, 0, 0]] * 6
        img = bytearray(stored_image(g, [[TACKLE, 0, 0, 0]] * 6))
        for n in range(6):
            img[MEMBER + n * STRIDE + 3] = bad & 255
            img[MEMBER + n * STRIDE + 18] |= (bad >> 8 & 0xf) << 4
        g.write('sBattleFactoryOffers', bytes(img))
        g.write('wCurPartyMon', b'\x00')
        call(g, 'BattleFactory_CopyOfferToParty', bc=0x0001, ie=1)
        assert g.gb.register_file.F & CF
        assert g.read('wPartyCount', 428) == party
        assert live_words(g) == words
        assert g.read('sBattleFactoryOffers', 428) == bytes(img)


def garbage_table(g, free):
    """Bind unrooted garbage so only `free` handles stay unbound (collection must free it)."""
    g.write('wMoveIndexTableEntries', bytes(460))
    for h in range(1, 231 - free):
        bind_move(g, 1 + (h * 7) % 250, h)


def mon_moves(g, label, n, stride):
    base = g.symbol(label)[1]
    bank = g.symbol(label)[0]
    t = table_words(g)
    return [[t[h] if h else 0 for h in g.gb.memory[bank, base + i * stride:base + i * stride + 4]] for i in range(n)]


@needs_fixtures
def test_tower_opponent_team_carries_extended_words_through_collection(town):
    with Game() as g:
        prep(g, town, {})
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('sBTTrainers', b'\xff' * 7)
        g.write('sNrOfBeatenBattleTowerTrainers', b'\x00')
        # Rewrite every Elite pool record's moves with extended words.
        bank, addr = g.symbol('BattleTowerPool_Elite')
        for i in range(100):
            words = SETS[i % 6]
            raw = [x for w in words for x in (w & 255, w >> 8)]
            g.gb.memory[bank, addr + i * 11 + 3:addr + i * 11 + 11] = raw
        garbage_table(g, 4)
        collections = count_calls(g, ['_MoveTableGarbageCollection'])
        call(g, 'LoadOpponentTrainerAndPokemon', wram_bank=5, ie=1)
        assert not g.gb.register_file.F & CF
        assert collections['_MoveTableGarbageCollection'] >= 1
        stride = g.symbol('wBT_OTMon2')[1] - g.symbol('wBT_OTMon1')[1]
        got = mon_moves(g, 'wBT_OTMon1Moves', 6, stride)
        assert all(w in SETS for w in got)
        assert any(255 in w or 256 in w for w in got) and any(512 in w or 4095 in w for w in got)


@pytest.mark.parametrize('word', [255, 256, 512, 4095])
@needs_fixtures
def test_tower_decode_keeps_each_extended_word_and_move_order(town, word):
    with Game() as g:
        prep(g, town, {})
        g.gb.memory[6, 0x4000:0x400b] = [1, 0, 7, TACKLE, 0, word & 255, word >> 8, GROWL, 0, 0, 0]
        call(g, 'ExpandBattleTowerCompactMonToTemp', bc=6 << 8, hl=0x4000, wram_bank=5, ie=1)
        assert not g.gb.register_file.F & CF
        base = g.symbol('wBT_OTTempMon1Moves')[1]
        t = table_words(g)
        got = [t[h] if h else 0 for h in g.gb.memory[g.symbol('wBT_OTTempMon1Moves')[0], base:base + 4]]
        assert got == [TACKLE, word, GROWL, 0]


@needs_fixtures
def test_trainer_party_of_six_carries_extended_words_through_collection(town):
    with Game() as g:
        prep(g, town, {})
        g.write('wOTPartyCount', b'\x00')
        g.write('wOtherTrainerType', b'\x03')
        g.write('wTrainerGroupBank', b'\x06')
        raw = b''.join(bytes([50, n + 1, 0, 0]) + b''.join(m.to_bytes(2, 'little') for m in SETS[n])
                       for n in range(6)) + b'\xff'
        g.gb.memory[6, 0x4000:0x4000 + len(raw)] = list(raw)
        garbage_table(g, 4)
        collections = count_calls(g, ['_MoveTableGarbageCollection'])
        call(g, 'ReadTrainerPartyPieces', a=3, de=0x4000, wram_bank=1, frames=6000, ie=1)
        assert not g.gb.register_file.F & CF
        assert g.read('wOTPartyCount')[0] == 6
        assert collections['_MoveTableGarbageCollection'] >= 1
        stride = g.symbol('wOTPartyMon2')[1] - g.symbol('wOTPartyMon1')[1]
        assert mon_moves(g, 'wOTPartyMon1Moves', 6, stride) == SETS


@needs_fixtures
def test_factory_exchange_copies_an_extended_offer_into_the_team(town):
    with Game() as g:
        prep(g, town, {})
        scatter(g, SETS)
        g.write('sBattleFactoryTeam', stored_image(g, SETS))
        call(g, 'BattleFactory_LoadTeam', ie=1)
        offer_sets = [[4095, 512, 256, 255]] * 6
        g.write('sBattleFactoryOffers', stored_image(g, offer_sets))
        g.write('wCurPartyMon', b'\x02')
        call(g, 'BattleFactory_CopyOfferToParty', bc=0x0001, ie=1)
        assert not g.gb.register_file.F & CF
        want = list(SETS)
        want[2] = offer_sets[0]
        assert live_words(g) == want
