"""Seen/caught sets: 64 bytes each, one bit per stable word 1..512, LSB first.

Runs on any build. Words above the static roster need a dynamic build (live
handles resolved to their words)."""
import pytest

from harness import Game, ROM, IS_DYNAMIC, HAS_FIXTURES
from opening import reach_town
from test_battle import call_rom_routine
from test_save_reload import IMAGE_A, IMAGE_B, _continue

DYN = IS_DYNAMIC
CAPACITY = 512


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def table_bind(g, word, handle):
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    n = g.read('wPokemonIndexTableUsedSlots')[0]
    g.write('wPokemonIndexTableUsedSlots', bytes([max(n, handle)]))


def live(g, word, handle=60):
    if not DYN:
        return word
    table_bind(g, word, handle)
    return handle


def bit(g, name, word):
    data = g.read(name, CAPACITY // 8)
    return data[(word - 1) // 8] >> ((word - 1) % 8) & 1


def call(g, name, a):
    call_rom_routine(g, name, a=a, wram_bank=1)
    r = g.gb.register_file
    return r.A, r.C, bool(r.F & 0x10)


def test_layout_is_64_bytes_each_and_seen_follows_the_follower_byte():
    with Game() as g:
        sym = g.symbol
        assert sym('wEndPokedexCaught')[1] - sym('wPokedexCaught')[1] == 64
        assert sym('wEndPokedexSeen')[1] - sym('wPokedexSeen')[1] == 64
        assert sym('wPokedexSeen')[1] == sym('wSelectedFollower')[1] + 1 == 0xdb85


STATIC_WORDS = [1, 8, 9, 100, 252, 253]
HIGH_WORDS = [254, 255, 256, 257, 260, 300, 511, 512]


def popcount(data):
    return sum(bin(b).count('1') for b in data)


@pytest.mark.parametrize('word', STATIC_WORDS + (HIGH_WORDS if DYN else []))
def test_set_check_and_independence(town, word):
    with Game() as g:
        g.load_state(town)
        seen0 = popcount(g.read('wPokedexSeen', 64))
        caught0 = popcount(g.read('wPokedexCaught', 64))
        h = live(g, word)
        was_seen, was_caught = bit(g, 'wPokedexSeen', word), bit(g, 'wPokedexCaught', word)
        call(g, 'SetSeenMon', h - 1)
        assert bit(g, 'wPokedexSeen', word) == 1
        assert bit(g, 'wPokedexCaught', word) == was_caught
        assert call(g, 'CheckSeenMon', h - 1)[1] != 0
        call(g, 'SetSeenAndCaughtMon', h - 1)
        assert bit(g, 'wPokedexCaught', word) == 1
        assert call(g, 'CheckCaughtMon', h - 1)[1] != 0
        assert popcount(g.read('wPokedexSeen', 64)) == seen0 + (1 - was_seen)
        assert popcount(g.read('wPokedexCaught', 64)) == caught0 + (1 - was_caught)


@pytest.mark.parametrize('word', [513, 1000, 4095] if DYN else [])
def test_words_beyond_the_capacity_are_refused(town, word):
    with Game() as g:
        g.load_state(town)
        before = g.read('wPokedexSeen', 64), g.read('wPokedexCaught', 64)
        h = live(g, word)
        assert call(g, 'SetSeenMon', h - 1)[2]
        assert call(g, 'CheckSeenMon', h - 1)[2]
        assert (g.read('wPokedexSeen', 64), g.read('wPokedexCaught', 64)) == before


def test_release_rejects_ids_past_the_roster():
    if DYN:
        pytest.skip('release roster rule')
    with Game() as g:
        reach_town(g)
        assert call(g, 'SetSeenMon', 253)[2]  # static ID 254 does not exist


@pytest.mark.parametrize('bits', [0, 1, 252, 253, 255, 256, 300, 512])
def test_dex_counts_are_exact_and_script_vars_saturate(bits):
    """Displays count exactly through 512 (16-bit); the one-byte script
    variables saturate at 255; badge counting stays one byte."""
    with Game() as g:
        reach_town(g)
        flags = ((1 << bits) - 1).to_bytes(64, 'little')
        g.write('wPokedexCaught', flags)
        g.write('wPokedexSeen', flags)
        for var, size_name in ((5, 'caught'), (6, 'seen')):
            g.write('wPokedexCaught', flags)
            g.write('wPokedexSeen', flags)
            call_rom_routine(g, '_GetVarAction', wram_bank=1, bc=var)
            assert g.gb.register_file.A == min(bits, 255), size_name
        g.write('wPokedexCaught', flags)
        call_rom_routine(g, 'CountDexFlags', wram_bank=1,
                         hl=g.symbol('wPokedexCaught')[1], bc=512)
        r = g.gb.register_file
        assert (r.D << 8 | r.E) == bits


def test_count_set_bits_is_one_byte_for_badges():
    with Game() as g:
        reach_town(g)
        g.write('wBadges', b'\xff\x03')
        call_rom_routine(g, 'CountSetBits', wram_bank=1,
                         hl=g.symbol('wBadges')[1], bc=2 << 8)
        assert g.read('wNumSetBits') == b'\x0a'



def test_flags_survive_a_real_save_and_reload():
    words = [1, 100, 252, 253] + ([254, 256, 257, 260] if HAS_FIXTURES else [])
    with Game() as game:
        reach_town(game)
        game.write('wOptions3', bytes((game.read('wOptions3')[0] | 8,)))
        seen = bytearray(64)
        caught = bytearray(64)
        for i, w in enumerate(words):
            seen[(w - 1) // 8] |= 1 << ((w - 1) % 8)
            if i % 2 == 0:
                caught[(w - 1) // 8] |= 1 << ((w - 1) % 8)
        game.write('wPokedexSeen', bytes(seen))
        game.write('wPokedexCaught', bytes(caught))
        game.hook('StorageCommitDraft')
        game.press('start', 60, 100)
        game.until(lambda: 'StorageCommitDraft' in game.hits, limit=4000, button='a')
        game.tick(120)
        assert game.read('wSaveFileExists') == b'\x01'
        ram, rtc = game.export_cartridge()
    with Game(ram=ram, rtc=rtc) as game:
        _continue(game)
        assert game.read('wPokedexSeen', 64) == bytes(seen)
        assert game.read('wPokedexCaught', 64) == bytes(caught)
