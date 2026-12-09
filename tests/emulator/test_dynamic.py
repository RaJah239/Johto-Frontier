"""Dynamic species on the fixtures build (JF_ROM=johtofrontier_fixtures.gbc).

Live species bytes are permuted runtime handles; adapters must resolve the
stable global word. The fixtures build adds the synthetic words 254..260 to the
production code; skipped on builds without them.
"""
import os
import random
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
DYN = ROOT / 'johtofrontier_fixtures.gbc'
os.environ.setdefault('JF_ROM', str(DYN))

from harness import Game, ROM, HAS_FIXTURES, HAS_MOVES, STATIC  # noqa: E402
from test_battle import call_rom_routine  # noqa: E402

pytestmark = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build')


@pytest.fixture(scope='module')
def boot():
    with Game() as g:
        g.hook('_TitleScreen')
        g.until(lambda: '_TitleScreen' in g.hits, limit=4000, button='a')
        return g.save_state()


def permute(g, seed, count=100):
    """Fresh table whose handle h binds a shuffled global word."""
    call_rom_routine(g, 'InitIndexTables', wram_bank=5)
    words = list(range(1, 252))
    random.Random(seed).shuffle(words)
    words = words[:count]
    g.write('wPokemonIndexTableEntries', b''.join(w.to_bytes(2, 'little') for w in words))
    g.write('wPokemonIndexTableUsedSlots', bytes([count]))
    return words


def rom_bytes(g, label, offset, length):
    bank, addr = g.symbol(label)
    return bytes(g.gb.memory[bank, addr + offset:addr + offset + length])


@pytest.mark.parametrize('seed', [1, 2, 3])
def test_base_data_and_names_resolve_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        base = g.symbol('wCurBaseDataEnd')[1] - g.symbol('wCurBaseData')[1] - 1
        for handle in (1, 2, 17, 63, 100):
            word = words[handle - 1]
            g.write('wCurSpecies', bytes([handle]))
            call_rom_routine(g, 'GetBaseData')
            assert g.read('wCurBaseData', base + 1)[1:] == rom_bytes(g, 'BaseData', (word - 1) * base, base)
            assert g.read('wBaseDexNo') == bytes([handle])
            g.write('wNamedObjectIndex', bytes([handle]))
            call_rom_routine(g, 'GetPokemonName')
            assert g.read('wStringBuffer1', 10) == rom_bytes(g, 'PokemonNames', (word - 1) * 10, 10)
            assert g.read('wStringBuffer1', 11)[10:] == b'\x50'


def call_regs(g, name, a=None, **kw):
    call_rom_routine(g, name, a=a, wram_bank=1, **kw)
    r = g.gb.register_file
    return r.A, r.B << 8 | r.C, bool(r.F & 0x10)


@pytest.mark.parametrize('seed', [4, 5])
def test_cry_token_resolves_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (1, 9, 50, 100):
            _, bc, carry = call_regs(g, 'GetCryIndex', a=handle)
            assert not carry and bc == (words[handle - 1] - 1) * 6
        assert call_regs(g, 'GetCryIndex', a=0)[2] and call_regs(g, 'GetCryIndex', a=0xfd)[2]


def pic_entry(g, table, index, off):
    raw = rom_bytes(g, table, (index - 1) * 6 + off, 3)
    return raw[0], raw[1] | raw[2] << 8


@pytest.mark.parametrize('seed', [6, 7])
def test_pic_pointers_resolve_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (1, 8, 33, 100):
            word = words[handle - 1]
            g.write('wCurPartySpecies', bytes([handle]))
            call_rom_routine(g, 'GetFrontpicPointer', wram_bank=1)
            r = g.gb.register_file
            assert (r.B, r.HL) == pic_entry(g, 'PokemonPicPointers', word, 0)
        # back pointer: B = handle, C = Unown letter
        for handle in (2, 60):
            word = words[handle - 1]
            call_rom_routine(g, 'DynGetBackpicPointer', bc=handle << 8, wram_bank=1)
            r = g.gb.register_file
            assert (r.A, r.HL) == pic_entry(g, 'PokemonPicPointers', word, 3)


@pytest.mark.parametrize('seed', [8, 9])
def test_palettes_and_icon_pals_resolve_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (1, 12, 77, 100):
            word = words[handle - 1]
            call_rom_routine(g, 'DynGetMonPalettePointer', a=handle, wram_bank=1)
            r = g.gb.register_file
            assert bytes(g.gb.memory[r.HL:r.HL + 8]) != b''
            assert (r.HL, r.A) == (g.symbol('PokemonPalettes')[1] + word * 8, handle)
            call_rom_routine(g, 'DynGetIconPalByte', a=handle, wram_bank=1)
            assert g.gb.register_file.A == rom_bytes(g, 'MonMenuIconPals', word - 1, 1)[0]
        call_rom_routine(g, 'DynGetIconPalByte', a=0, wram_bank=1)
        assert g.gb.register_file.F & 0x10


def regs(g):
    r = g.gb.register_file
    return r.A, r.B, r.C, r.D << 8 | r.E, r.HL, r.F


@pytest.mark.parametrize('seed', [10, 11])
def test_cp_species_compares_word(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (1, 40, 100):
            word = words[handle - 1]
            for const in (word, word - 1, word + 1):
                call_rom_routine(g, 'DynCpSpecies', a=handle, hl=const & 0xff, wram_bank=1)
                a, b, c, de, hl, f = regs(g)
                assert a == handle
                assert bool(f & 0x80) == (const == word)
                assert bool(f & 0x10) == (word < const)


@pytest.mark.parametrize('seed', [12, 13])
def test_icon_and_mini_resolve_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (3, 29, 88):
            word = words[handle - 1]
            call_rom_routine(g, 'DynGetMiniGfx', a=handle, wram_bank=1)
            a, b, c, de, hl, f = regs(g)
            raw = rom_bytes(g, 'MiniIconPointers', word * 3, 3)
            bank, ptr = raw[0], raw[1] | raw[2] << 8
            assert (b, de, c) == (bank, ptr, 8)
            call_rom_routine(g, 'DynLoadOverworldIcon', a=handle, wram_bank=1)
            a, b, c, de, hl, f = regs(g)
            ptr = int.from_bytes(rom_bytes(g, 'IconPointers', word * 2, 2), 'little')
            assert de == ptr and c == 8


@pytest.mark.parametrize('seed', [14, 15])
def test_pic_animation_pointers_resolve_permuted_handles(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        sym = g.symbol
        johto = None
        for handle in (5, 31, 64, 99):
            word = words[handle - 1]
            g.write('wPokeAnimSpecies', bytes([handle]))
            g.write('wPokeAnimUnownLetter', b'\x01')
            for idle, table, dyn, var in ((0, 'AnimationPointers', 'DynGetMonAnimPointer', 'wPokeAnimPointer'),
                                          (1, 'AnimationIdlePointers', 'DynGetMonAnimPointer', 'wPokeAnimPointer'),
                                          (0, 'BitmasksPointers', 'DynGetMonBitmaskPointer', 'wPokeAnimBitmask'),
                                          (0, 'FramesPointers', 'DynGetMonFramesPointer', 'wPokeAnimFrames')):
                g.write('wPokeAnimIdleFlag', bytes([idle]))
                call_rom_routine(g, dyn, wram_bank=g.symbol(var + 'Addr')[0])
                want = int.from_bytes(rom_bytes(g, table, (word - 1) * 2, 2), 'little')
                got = int.from_bytes(g.read(var + 'Addr', 2), 'little')
                assert got == want, (handle, word, table)


def static_to_live(g, static, owner=1):
    call_rom_routine(g, 'DynStaticToLive', a=static, bc=owner << 8, wram_bank=1)
    r = g.gb.register_file
    return r.A, bool(r.F & 0x10)


def live_to_static(g, live):
    call_rom_routine(g, 'DynLiveToStatic', a=live, wram_bank=1)
    r = g.gb.register_file
    return r.A, bool(r.F & 0x10)


@pytest.mark.parametrize('seed', [16, 17])
def test_static_live_round_trip_and_collection(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed, count=60)
        # an existing identity maps back to the same handle
        want = words[9]
        live, carry = static_to_live(g, want)
        assert not carry and live == 10
        assert live_to_static(g, live) == (want, False)
        # a new identity gets a fresh handle and round-trips
        absent = next(w for w in range(1, 252) if w not in words)
        live, carry = static_to_live(g, absent)
        assert not carry and live > 60
        assert live_to_static(g, live) == (absent, False)
        # EGG and zero pass through; garbage fails
        assert static_to_live(g, 0xfe) == (0xfe, False)
        assert live_to_static(g, 0)[1]
        # full table: acquiring a new species forces a collection and succeeds
        words = permute(g, seed + 100, count=100)
        absent = next(w for w in range(1, 252) if w not in words)
        live, carry = static_to_live(g, absent)
        assert not carry
        assert live_to_static(g, live) == (absent, False)


@pytest.mark.parametrize('seed', [18, 19])
def test_evo_dex_eggmove_footprint_pointers(boot, seed):
    with Game() as g:
        g.load_state(boot)
        words = permute(g, seed)
        for handle in (4, 36, 91):
            word = words[handle - 1]
            call_rom_routine(g, 'DynGetEvosAttacks', a=handle, wram_bank=1)
            assert g.gb.register_file.HL == int.from_bytes(rom_bytes(g, 'EvosAttacksPointers', (word - 1) * 2, 2), 'little')
            call_rom_routine(g, 'DynGetEggMoves', a=handle, wram_bank=1)
            assert g.gb.register_file.HL == int.from_bytes(rom_bytes(g, 'EggMovePointers', (word - 1) * 2, 2), 'little')
            call_rom_routine(g, 'DynGetDexEntry', a=handle, wram_bank=1)
            a, b, c, de, hl, f = regs(g)
            raw = rom_bytes(g, 'PokedexDataPointerTable', (word - 1) * 3, 3)
            assert (b, de) == (raw[0], raw[1] | raw[2] << 8)
            call_rom_routine(g, 'DynGetFootprint', a=handle, wram_bank=1)
            a, b, c, de, hl, f = regs(g)
            assert de == g.symbol('Footprints')[1] + (word - 1) * 32
        # failure yields benign records
        call_rom_routine(g, 'DynGetEvosAttacks', a=0, wram_bank=1)
        r = g.gb.register_file
        assert r.F & 0x10 and r.HL == g.symbol('DynEmptyEvosAttacks')[1]


def table_words(g):
    n = g.read('wPokemonIndexTableUsedSlots')[0]
    raw = g.read('wPokemonIndexTableEntries', 2 * n)
    return [raw[i] | raw[i + 1] << 8 for i in range(0, 2 * n, 2)]


def test_new_game_starters_are_handles_for_the_static_species(tmp_path):
    from opening import reach_town
    import importlib
    with Game() as g:
        reach_town(g)
        assert g.read('wIndexActiveTables') == b'\xa3'
        handles = list(g.read('wPartySpecies', 3))
        words = table_words(g)
        dyn_words = [words[h - 1] for h in handles]
    static_rom = STATIC
    with Game(rom=static_rom) as g:
        reach_town(g)
        static_ids = list(g.read('wPartySpecies', 3))
    assert dyn_words == static_ids


def test_real_wild_battle_uses_handles_for_party_and_enemy():
    from opening import reach_town
    from battle_setup import start_wild_battle
    with Game() as g:
        reach_town(g)
        start_wild_battle(g)
        words = table_words(g)
        player = g.read('wBattleMonSpecies')[0]
        enemy = g.read('wEnemyMonSpecies')[0]
        assert 1 <= player <= len(words) and 1 <= enemy <= len(words)
        pw, ew = words[player - 1], words[enemy - 1]
        assert 1 <= pw <= 251 and 1 <= ew <= 251
        seen = g.read('wPokedexSeen', 32)
        assert seen[(ew - 1) // 8] >> ((ew - 1) % 8) & 1, 'enemy not marked seen by word'
        assert int.from_bytes(g.read('wEnemyMonMaxHP', 2), 'big') > 0
        assert g.read('wEnemyMonLevel')[0] > 0


def test_trainer_party_species_are_handles_for_the_static_species():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        base = g.save_state()
    with Game() as g:
        g.load_state(base)
        g.write('wOtherTrainerClass', b'\x01')
        g.write('wOtherTrainerID', b'\x01')
        g.write('wPartyMon1Level', b'\x0b')
        call_rom_routine(g, 'ReadTrainerParty')
        n = g.read('wOTPartyCount')[0]
        handles = list(g.read('wOTPartySpecies', n))
        words = table_words(g)
        got = [words[h - 1] for h in handles]
        assert n == 3 and all(1 <= w <= 251 for w in got)
        mon = g.read('wOTPartyMon1Species')[0]
        assert mon == handles[0]


def table_word(g, handle):
    raw = g.read('wPokemonIndexTableEntries', 2 * 100)
    return raw[2 * handle - 2] | raw[2 * handle - 1] << 8


def bind(g, word, handle):
    """Make handle (1..100) bind word by a memory edit; extends UsedSlots."""
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    n = g.read('wPokemonIndexTableUsedSlots')[0]
    g.write('wPokemonIndexTableUsedSlots', bytes([max(n, handle)]))


def _two_member_party(g, high_word):
    """Starter in handle 77, a second member of stable word high_word in 41."""
    from opening import reach_town
    reach_town(g)
    first = g.read('wPartySpecies')[0]
    word = table_word(g, first)
    bind(g, word, 77)
    bind(g, high_word, 41)
    struct = bytearray(g.read('wPartyMon1', 48))
    struct[0] = 77
    g.write('wPartyMon1', bytes(struct))
    second = bytearray(struct)
    second[0] = 41
    g.write('wPartyMon2', bytes(second))
    g.write('wPartyMon2OT', g.read('wPartyMon1OT', 11))
    g.write('wPartyMon2Nickname', g.read('wPartyMon1Nickname', 11))
    g.write('wPartyCount', bytes([2]))
    g.write('wPartySpecies', bytes([77, 41, 0xff]))
    return word


@pytest.mark.parametrize('high', [256, 257, 260, 331, 512])
def test_save_reload_keeps_stable_words_and_never_handles(high):
    from test_save_reload import _continue
    with Game() as g:
        word = _two_member_party(g, high)
        g.hook('SaveGameData')
        g.hook('StorageCommitDraft')
        g.write('wOptions3', bytes((g.read('wOptions3')[0] | 8,)))
        g.press('start', 60, 100)
        g.until(lambda: 'StorageCommitDraft' in g.hits, limit=4000, button='a')
        g.tick(120)
        assert g.read('wSaveFileExists') == b'\x01'
        ram, rtc = g.export_cartridge()
    # The persisted party carries words, not handles 77 and 41.
    image = ram[0x2000:0x4000]
    if high < 300:  # the packed record layout is checked through the reload below
        assert (high & 255).to_bytes(1, 'little') + (high >> 8).to_bytes(1, 'little') in image
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        assert g.read('wPartyCount') == b'\x02'
        handles = g.read('wPartySpecies', 3)
        assert handles[2] == 0xff and 0 < handles[0] <= 100 and 0 < handles[1] <= 100
        assert handles[:2] != bytes([77, 41])  # fresh bindings, not saved handles
        assert table_word(g, handles[0]) == word
        assert table_word(g, handles[1]) == high
        assert g.read('wPartyMon1Species') == handles[:1]
        assert g.read('wPartyMon2Species') == handles[1:2]
        assert g.read('wLockedPins' if False else 'wPokemonIndexTableLockedEntries', 30) == bytes(30)


@pytest.mark.parametrize('high', [200, 256, 260, 331, 512])
def test_pc_deposit_withdraw_by_stable_word(high):
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        bind(g, high, 41)
        call_rom_routine(g, 'CopyBetweenPartyAndTemp', bc=0x0101)
        g.write('wBufferMonSpecies', bytes([41]))
        g.write('wBufferMonAltSpecies', bytes([41]))
        g.write('wBufferMonBox', bytes([1]))
        g.write('wBufferMonSlot', bytes([3]))
        call_rom_routine(g, 'UpdateStorageBoxMonFromTemp')
        assert not g.gb.register_file.F & 0x10
        # The stored record never holds the handle: rebuild a fresh table.
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        g.write('wBufferMonSpecies', bytes([0]))
        call_rom_routine(g, 'GetStorageBoxMon', bc=0x0103)
        r = g.gb.register_file
        assert not r.F & 0x10 and r.F & 0x80 == 0  # nz|nc: a mon exists
        handle = g.read('wBufferMonSpecies')[0]
        assert 0 < handle <= 100 and handle != 41
        assert table_word(g, handle) == high
        assert g.read('wBufferMonAltSpecies') == bytes([handle])


def fill_table(g, keep):
    """Bind 100 distinct words; handles in keep stay as they are."""
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    used = {raw[2 * h - 2] | raw[2 * h - 1] << 8 for h in keep}
    free = [w for w in range(1, 252) if w not in used]
    random.Random(9).shuffle(free)
    for h in range(1, 101):
        if h in keep:
            continue
        raw[2 * h - 2:2 * h] = free.pop().to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    g.write('wPokemonIndexTableUsedSlots', bytes([100]))


def test_forced_collection_in_real_wild_battle():
    from opening import reach_town
    from battle_setup import start_wild_battle
    with Game() as g:
        reach_town(g)
        starter = g.read('wPartySpecies')[0]
        word = table_word(g, starter)
        fill_table(g, {starter})
        assert g.read('wPokemonIndexTableUsedSlots') == bytes([100])
        start_wild_battle(g)
        wild = g.read('wEnemyMonSpecies')[0]
        assert 0 < wild <= 100
        # The starter binding survived the collection; the wild one resolves.
        assert table_word(g, g.read('wPartySpecies')[0]) == word
        assert 0 < table_word(g, wild) < 252


def test_load_refused_without_mutation_when_pins_are_held():
    """A foreign pin makes the load fail closed: the live party is untouched."""
    from test_save_reload import _continue
    with Game() as g:
        _two_member_party(g, 256)
        g.hook('StorageCommitDraft')
        g.write('wOptions3', bytes((g.read('wOptions3')[0] | 8,)))
        g.press('start', 60, 100)
        g.until(lambda: 'StorageCommitDraft' in g.hits, limit=4000, button='a')
        g.tick(120)
        ram, rtc = g.export_cartridge()
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        party = g.read('wPartySpecies', 3)
        mon1 = g.read('wPartyMon1', 48)
        # Hold one pin, then reload the saved game over the live one.
        g.write('wPokemonIndexTableLockedEntries', bytes([party[0]]))
        call_rom_routine(g, 'StorageProdLoadPokemonData', wram_bank=1)
        r = g.gb.register_file
        assert r.F & 0x10, 'load must fail with a foreign pin held'
        assert g.read('wPartySpecies', 3) == party
        assert g.read('wPartyMon1', 48) == mon1
        assert g.read('wPokemonIndexTableLockedEntries', 30)[0] == party[0]
        # Release the pin: the same load now succeeds and holds no pins.
        g.write('wPokemonIndexTableLockedEntries', bytes(30))
        call_rom_routine(g, 'StorageProdLoadPokemonData', wram_bank=1)
        assert not g.gb.register_file.F & 0x10
        assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)
        assert table_word(g, g.read('wPartySpecies', 3)[1]) == 256


def test_dex_selection_publishes_cursor_and_handle_together():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        for word in (1, 5, 150, 256):
            call_rom_routine(g, 'Pokedex_SetSelectedIndex', bc=word, wram_bank=1)
            sel = int.from_bytes(g.read('wDexSelectedIndex', 2), 'little')
            handle = g.read('wTempSpecies')[0]
            assert sel == word
            assert 0 < handle <= 100 and table_word(g, handle) == word


def _six_member_party(g, words):
    """Six distinct stable words in scattered handles of a copied starter."""
    from opening import reach_town
    reach_town(g)
    struct = bytes(g.read('wPartyMon1', 48))
    handles = [90, 11, 63, 5, 38, 72]
    for n, (word, handle) in enumerate(zip(words, handles)):
        bind(g, word, handle)
        rec = bytearray(struct)
        rec[0] = handle
        g.write(f'wPartyMon{n + 1}', bytes(rec))
        g.write(f'wPartyMon{n + 1}OT', g.read('wPartyMon1OT', 11))
        g.write(f'wPartyMon{n + 1}Nickname', g.read('wPartyMon1Nickname', 11))
    g.write('wPartyCount', bytes([6]))
    g.write('wPartySpecies', bytes(handles) + b'\xff')
    return handles


def test_factory_team_stores_words_and_reacquires_handles():
    words = [25, 256, 100, 257, 260, 150]
    with Game() as g:
        _six_member_party(g, words)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        # The stored list is the high bytes; records hold the low bytes.
        bank, addr = g.symbol('sBattleFactoryTeam')
        stored = bytes(g.gb.memory[bank, addr + 1:addr + 7])
        assert stored == bytes(w >> 8 for w in words)
        # Scramble the table, then load the template back.
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        g.write('wPartySpecies', bytes(7))
        call_rom_routine(g, 'BattleFactory_LoadTeam')
        handles = g.read('wPartySpecies', 6)
        assert [table_word(g, h) for h in handles] == words
        for n, h in enumerate(handles):
            assert g.read(f'wPartyMon{n + 1}Species') == bytes([h])


@pytest.mark.parametrize('words', [[255, 256, 300, 511, 512, 1], [512, 25, 100, 150, 200, 50]])
def test_factory_team_keeps_every_word_up_to_the_flag_capacity(words):
    with Game() as g:
        _six_member_party(g, words)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        bank, addr = g.symbol('sBattleFactoryTeam')
        assert bytes(g.gb.memory[bank, addr + 1:addr + 7]) == bytes(w >> 8 for w in words)
        lows = g.read('wPartyMon1Species') + g.read('wPartyMon2Species')  # live handles stay live
        assert all(1 <= b <= 100 for b in lows)


def test_link_receive_without_a_handle_fails_and_leaves_the_player_party_untouched():
    words = [25, 100, 150, 200, 50, 75]
    with Game() as g:
        handles = _six_member_party(g, words)
        party = g.read('wPartySpecies', 7)
        mons = g.read('wPartyMon1', 6 * 48)
        _, ot_count = g.symbol('wOTPartyCount')
        _, ot_mons = g.symbol('wOTPartyMons')
        g.write('wOTPartyCount', b'\x02')
        g.write('wOTPartySpecies', bytes([25, 100, 0xff]))
        g.write('wOTPartyMon1Species', b'\x19')
        g.write('wOTPartyMon2Species', b'\x64')
        g.write('wIndexCollectionGuard', b'\x01')  # no acquisition can succeed
        call_rom_routine(g, 'DynLinkWireConvert', bc=0x0100, hl=ot_count, de=ot_mons)
        assert g.gb.register_file.F & 0x10
        assert g.read('wPartySpecies', 7) == party
        assert g.read('wPartyMon1', 6 * 48) == mons
        assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)


def test_mail_load_without_a_handle_fails_with_no_pin_or_binding_left():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        _, addr = g.symbol('wTempMailSpecies')
        g.write('wTempMailSpecies', (257 & 255).to_bytes(1, 'little') + b'\x03' + (257 >> 8).to_bytes(1, 'little'))
        before = g.read('wPokemonIndexTableEntries', 200), g.read('wPokemonIndexTableUsedSlots')
        g.write('wIndexCollectionGuard', b'\x01')
        call_rom_routine(g, 'DynMailLoadSpecies', hl=addr)
        assert g.gb.register_file.F & 0x10 and g.gb.register_file.A == 0
        assert (g.read('wPokemonIndexTableEntries', 200), g.read('wPokemonIndexTableUsedSlots')) == before
        assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)


def test_tower_generation_remembers_static_ids_never_handles():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('sBTTrainers', b'\xff' * 7)
        g.write('sNrOfBeatenBattleTowerTrainers', b'\x00')
        # The move build acquires the generated moves through the mainline gate.
        call_rom_routine(g, 'LoadOpponentTrainerAndPokemon', ie=1 if HAS_MOVES else 0)
        assert not g.gb.register_file.F & 0x10
        _, base = g.symbol('wBT_OTMon1')
        stride = g.symbol('wBT_OTMon2')[1] - base
        party = [g.gb.memory[3, base + n * stride] for n in range(6)]
        words = [table_word(g, h) for h in party]
        assert all(0 < w < 252 for w in words) and len(set(words)) == 6
        prev = [g.read(f'sBTMonPrevTrainer{n}')[0] for n in (1, 2, 3)]
        assert prev == words[:3]  # static IDs, not the handles
        assert prev != party[:3]


@pytest.mark.parametrize('word', [25, 200, 256, 259, 331, 512])
def test_mail_species_is_stored_as_word_and_reacquired(word):
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        bind(g, word, 41)
        _, addr = g.symbol('wTempMailSpecies')
        # Store: the live handle sits at Species; the word lands in low/high.
        g.write('wTempMailSpecies', bytes([41, 3, 0]))
        call_rom_routine(g, 'DynMailStoreWord', a=41, de=addr + 2)
        assert g.read('wTempMailSpecies', 3) == bytes([word & 255, 3, word >> 8])
        # Load: a fresh table, so the handle must be acquired for the word.
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        call_rom_routine(g, 'DynMailLoadSpecies', hl=addr)
        r = g.gb.register_file
        assert not r.F & 0x10 and 0 < r.A <= 100
        assert table_word(g, r.A) == word


@pytest.mark.parametrize('words,refused', [([25, 100, 150, 200, 50, 75], False), ([25, 256, 150, 200, 50, 75], True)])
def test_link_start_refuses_an_unrepresentable_party_before_sending(words, refused):
    with Game() as g:
        _six_member_party(g, words)
        for name in ('LinkUnsupportedParty', 'FixDataForLinkTransfer'):
            g.hook(name)
        try:  # the routine ends in the link wait or the failure screen, never returning
            call_rom_routine(g, 'Gen2ToGen2LinkComms', wram_bank=1, frames=400)
        except AssertionError as error:
            assert 'failed to return' in str(error)
        assert ('LinkUnsupportedParty' in g.hits) == refused
        # Refused: nothing was prepared for the wire. Accepted: it proceeds.
        assert ('FixDataForLinkTransfer' in g.hits) == (not refused)


def test_link_wire_carries_static_ids_and_refuses_unrepresentable():
    words = [25, 100, 150, 200, 50, 75]
    with Game() as g:
        _six_member_party(g, words)
        _, count = g.symbol('wPartyCount')
        _, mon1 = g.symbol('wPartyMon1')
        call_rom_routine(g, 'DynLinkWireConvert', bc=0x0000, hl=count, de=mon1)
        assert not g.gb.register_file.F & 0x10
        assert g.read('wPartySpecies', 6) == bytes(words)
        assert [g.read(f'wPartyMon{n + 1}Species')[0] for n in range(6)] == words
        # Receiving: static IDs become fresh live handles for the same words.
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        call_rom_routine(g, 'DynLinkWireConvert', bc=0x0100, hl=count, de=mon1)
        assert not g.gb.register_file.F & 0x10
        handles = g.read('wPartySpecies', 6)
        assert [table_word(g, h) for h in handles] == words
        assert [g.read(f'wPartyMon{n + 1}Species')[0] for n in range(6)] == list(handles)
    with Game() as g:
        _six_member_party(g, [25, 256, 150, 200, 50, 75])
        _, count = g.symbol('wPartyCount')
        _, mon1 = g.symbol('wPartyMon1')
        call_rom_routine(g, 'DynLinkWireConvert', bc=0x0000, hl=count, de=mon1)
        assert g.gb.register_file.F & 0x10  # 256 has no static wire form


def _bank5(g, name, length=1):
    bank, address = g.symbol(name)
    return bytes(g.gb.memory[5, address:address + length])


@pytest.mark.parametrize('word', [25, 200, 255, 256, 257, 260])
def test_palette_override_keys_are_stable_words_not_handles(word):
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        bind(g, word, 41)
        g.write('wCurPartySpecies', bytes([41]))
        call_rom_routine(g, 'MonPalEdit_EnsureEntry')
        assert not g.gb.register_file.F & 0x10
        assert _bank5(g, 'wMonPalOverrideCount') == b'\x01'
        assert _bank5(g, 'wMonPalOverrideEntries')[0] == word & 0xff  # compatibility byte
        assert _bank5(g, 'wMonPalOverrideIndexKeys', 2) == word.to_bytes(2, 'little')
        call_rom_routine(g, 'MonPalEdit_Begin')
        cur = g.read('wDebugColorCurMon')[0] | g.read('wDebugColorCurMonHigh')[0] << 8
        assert cur == word - 1


def test_palette_editor_refuses_eggs_and_words_beyond_the_range():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        for live in (0, 0xfe):
            g.write('wCurPartySpecies', bytes([live]))
            call_rom_routine(g, 'MonPalEdit_EnsureEntry')
            assert g.gb.register_file.F & 0x10
        bind(g, 513, 41)
        g.write('wCurPartySpecies', bytes([41]))
        call_rom_routine(g, 'MonPalEdit_EnsureEntry')
        assert g.gb.register_file.F & 0x10
        assert _bank5(g, 'wMonPalOverrideCount') == b'\x00'


@pytest.mark.parametrize('word', [25, 256, 257, 260])
def test_palette_editor_screen_shows_the_edited_word(word):
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        index = word - 1
        g.write('wDebugColorCurMon', bytes([index & 0xff]))
        g.write('wDebugColorCurMonHigh', bytes([index >> 8]))
        call_rom_routine(g, 'DebugColor_InitScreen', wram_bank=1, frames=600)
        handle = g.read('wCurPartySpecies')[0]
        assert 0 < handle <= 100 and table_word(g, handle) == word
        row = g.read('wTilemap', 40)[20:23]
        assert row == bytes(0xf6 + int(d) for d in f'{word:03d}')


def _store(g, words):
    from opening import reach_town
    reach_town(g)
    for handle, word in enumerate(words, start=41):
        bind(g, word, handle)
        g.write('wCurPartySpecies', bytes([handle]))
        call_rom_routine(g, 'MonPalEdit_EnsureEntry')
        assert not g.gb.register_file.F & 0x10


@pytest.mark.parametrize('drop', [0, 1, 2])
def test_palette_remove_key_moves_the_last_entry_and_key(drop):
    words = [25, 256, 260]
    with Game() as g:
        _store(g, words)
        size = 10
        before = [_bank5(g, 'wMonPalOverrideEntries', 30)[i * size:(i + 1) * size] for i in range(3)]
        call_rom_routine(g, 'MonPalOverrides_RemoveKey', bc=words[drop], wram_bank=5)
        assert _bank5(g, 'wMonPalOverrideCount') == b'\x02'
        keys = _bank5(g, 'wMonPalOverrideIndexKeys', 6)
        left = [w for i, w in enumerate(words) if i != drop]
        assert sorted(int.from_bytes(keys[i:i + 2], 'little') for i in (0, 2)) == sorted(left)
        assert keys[4:6] == b'\x00\x00'
        entries = _bank5(g, 'wMonPalOverrideEntries', 30)
        for slot in (0, 1):
            word = int.from_bytes(keys[slot * 2:slot * 2 + 2], 'little')
            assert entries[slot * size:(slot + 1) * size] == before[words.index(word)]
        assert entries[20:30] == bytes(10)
        # an absent key is a no-op
        call_rom_routine(g, 'MonPalOverrides_RemoveKey', bc=300, wram_bank=5)
        assert _bank5(g, 'wMonPalOverrideCount') == b'\x02'


@pytest.mark.parametrize('word', [25, 251, 257])
def test_dex_grid_cells_hold_live_handles_for_words(word):
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        call_rom_routine(g, 'DexGrid_StaticIDFromWord', bc=word, wram_bank=5)
        r = g.gb.register_file
        assert not r.F & 0x10
        assert 0 < r.A <= 100 and table_word(g, r.A) == word
        call_rom_routine(g, 'DexGrid_StaticIDFromWord', bc=0, wram_bank=5)
        assert g.gb.register_file.F & 0x10


@pytest.mark.parametrize('word', [254, 257, 260, 331, 512])
def test_installed_words_above_253_have_complete_assets(boot, word):
    """Each fixture word reuses record word-253's assets (not the egg
    fallback) and has its own name and cry."""
    real = {331: 8, 512: 9}.get(word, word - 253)
    name_at = {331: 7, 512: 8}.get(word, word - 254)
    with Game() as g:
        g.load_state(boot)
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        bind(g, word, 41)
        bind(g, real, 42)

        def run(name, handle, **kw):
            call_rom_routine(g, name, wram_bank=1, **kw)
            r = g.gb.register_file
            return r.A, r.B, r.C, r.D, r.E, r.HL, bool(r.F & 0x10)

        g.write('wNamedObjectIndex', bytes([41]))
        call_rom_routine(g, 'DynGetPokemonName', wram_bank=1)
        assert g.read('wStringBuffer1', 10) == rom_bytes(g, 'FixtureNames', name_at * 10, 10)
        assert g.read('wStringBuffer1', 10) != rom_bytes(g, 'PokemonNames', (real - 1) * 10, 10)
        for name in ('DynGetMiniGfx', 'DynGetMiniMaskGfx', 'DynLoadOverworldIcon',
                     'DynGetIconPalByte', 'DynGetFootprint', 'DynGetEvosAttacks',
                     'DynGetEggMoves', 'DynGetDexEntry', 'DynGetMonPalettePointer'):
            hi = run(name, 41, a=41)
            lo = run(name, 42, a=42)
            assert not hi[-1], name
            want = tuple(x if not isinstance(x, int) or x not in (41, 42) else 0 for x in lo)
            got = tuple(x if not isinstance(x, int) or x not in (41, 42) else 0 for x in hi)
            if name == 'DynGetMonPalettePointer':
                got, want = (hi[-2], hi[-1]), (lo[-2], lo[-1])  # BC holds scratch
            if name == 'DynGetEvosAttacks' and word in (331, 512):
                continue  # custom evolutions; covered by test_m4
            assert got == want, name
        call_rom_routine(g, 'DynGetCryIndex', a=41, wram_bank=1)
        assert not g.gb.register_file.F & 0x10
        g.write('wCurPartySpecies', bytes([41]))
        call_rom_routine(g, 'GetFrontpicPointer', wram_bank=1)
        hi = (g.gb.register_file.B, g.gb.register_file.HL)
        g.write('wCurPartySpecies', bytes([42]))
        call_rom_routine(g, 'GetFrontpicPointer', wram_bank=1)
        assert hi == (g.gb.register_file.B, g.gb.register_file.HL)
        call_rom_routine(g, 'DynGetBackpicPointer', bc=41 << 8, wram_bank=1)
        hi = (g.gb.register_file.A, g.gb.register_file.HL)
        call_rom_routine(g, 'DynGetBackpicPointer', bc=42 << 8, wram_bank=1)
        assert hi == (g.gb.register_file.A, g.gb.register_file.HL)


def test_pre_evolution_search_returns_a_handle_for_the_pre_evolved_word():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        bind(g, 2, 77)  # Ivysaur
        g.write('wCurPartySpecies', bytes([77]))
        call_rom_routine(g, 'GetPreEvolution', wram_bank=1)
        assert g.gb.register_file.F & 0x10
        handle = g.read('wCurPartySpecies')[0]
        assert handle != 77 and table_word(g, handle) == 1  # Bulbasaur
        call_rom_routine(g, 'GetPreEvolution', wram_bank=1)
        assert not g.gb.register_file.F & 0x10
        assert g.read('wCurPartySpecies') == bytes([handle])


def _party_with_egg(g, word, direct):
    """Starter in handle 77 and an egg of stable word in handle 41."""
    from opening import reach_town
    reach_town(g)
    first = g.read('wPartySpecies')[0]
    bind(g, table_word(g, first), 77)
    bind(g, word, 41)
    struct = bytearray(g.read('wPartyMon1', 48))
    struct[0] = 77
    g.write('wPartyMon1', bytes(struct))
    g.write('wPartyCount', b'\x01')
    g.write('wPartySpecies', bytes([77, 0xff]))
    egg = bytearray(struct)
    egg[0] = 41
    g.write('wEggMon', bytes(egg[:32]))
    g.write('wEggMonNickname', g.read('wPartyMon1Nickname', 11))
    g.write('wEggMonOT', g.read('wPartyMon1OT', 11))
    g.write('wEggMonLevel', b'\x01')
    off = g.symbol('wPartyMon1Happiness')[1] - g.symbol('wPartyMon1')[1]
    if direct:
        egg[off] = 1
        g.write('wPartyMon2', bytes(egg))
        g.write('wPartyMon2OT', g.read('wPartyMon1OT', 11))
        g.write('wPartyMon2Nickname', b'EGG@@@@@@@@')
        g.write('wPartyCount', b'\x02')
        g.write('wPartySpecies', bytes([77, 0xfe, 0xff]))


@pytest.mark.parametrize('word', [172, 257, 331, 512])
def test_day_care_egg_enters_the_party_with_its_species_handle(word):
    with Game() as g:
        _party_with_egg(g, word, direct=False)
        call_rom_routine(g, 'DayCare_GiveEgg', wram_bank=1)
        assert not g.gb.register_file.F & 0x10
        assert g.read('wPartyCount') == b'\x02'
        assert g.read('wPartySpecies', 3) == bytes([77, 0xfe, 0xff])
        assert g.read('wPartyMon2Species') == bytes([41])
        assert table_word(g, 41) == word


@pytest.mark.parametrize('word', [172, 257, 331, 512])
def test_egg_hatches_in_the_overworld_with_its_stable_identity(word):
    with Game() as g:
        _party_with_egg(g, word, direct=True)
        g.hook('OverworldHatchEgg')
        g.write('wStepCount', bytes([0x7f]))
        for i in range(40):
            g.press(['down', 'up', 'left', 'right'][i % 4], 10, 10)
            if 'OverworldHatchEgg' in g.hits:
                break
        assert 'OverworldHatchEgg' in g.hits
        for _ in range(60):
            g.tick(30)
            g.press('a', 4, 20)
            if g.read('wPartySpecies', 3)[1] != 0xfe:
                break
        handle = g.read('wPartySpecies', 3)[1]
        assert 0 < handle <= 100 and table_word(g, handle) == word
        assert g.read('wPartyMon2Species') == bytes([handle])


@pytest.mark.parametrize('word', [256, 260, 331, 512])
def test_real_wild_battle_with_a_lead_above_255(word):
    """A full turn in a real battle with an installed word above 255 leading."""
    from opening import reach_town
    from battle_setup import start_wild_battle
    with Game() as g:
        reach_town(g)
        first = g.read('wPartySpecies')[0]
        bind(g, word, 41)
        struct = bytearray(g.read('wPartyMon1', 48))
        struct[0] = 41
        g.write('wPartyMon1', bytes(struct))
        g.write('wPartySpecies', bytes([41, 0xff]))
        start_wild_battle(g)
        assert g.read('wBattleMonSpecies') == bytes([41])
        assert table_word(g, 41) == word
        enemy_hp = g.read('wEnemyMonHP', 2)
        g.hits.discard('BattleMenu')
        g.press('a', 4, 30)  # Fight
        g.press('a', 4, 30)  # first move
        g.until(lambda: 'BattleMenu' in g.hits, limit=4000, button='a')
        assert g.read('wBattleMonSpecies') == bytes([41])
        assert g.read('wEnemyMonHP', 2) != enemy_hp or g.read('wPlayerMoveStruct', 1) != b'\x00'
        assert table_word(g, 41) == word


# Forced collection: every acquisition finds the table full, so each producer
# must root what it already holds (its owner's roots plus the common roots).

def test_forced_collection_factory_load_keeps_every_member():
    words = [25, 256, 100, 257, 260, 150]
    with Game() as g:
        _six_member_party(g, words)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        g.write('wPartySpecies', bytes(7))
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        fill_table(g, set())
        call_rom_routine(g, 'BattleFactory_LoadTeam', frames=2000, wake=True)
        handles = g.read('wPartySpecies', 6)
        assert [table_word(g, h) for h in handles] == words


def test_forced_collection_link_receive_keeps_every_member():
    words = [25, 100, 150, 200, 50, 75]
    with Game() as g:
        _six_member_party(g, words)
        _, count = g.symbol('wPartyCount')
        _, mon1 = g.symbol('wPartyMon1')
        call_rom_routine(g, 'DynLinkWireConvert', bc=0, hl=count, de=mon1)
        fill_table(g, set())
        call_rom_routine(g, 'DynLinkWireConvert', bc=0x0100, hl=count, de=mon1)
        assert not g.gb.register_file.F & 0x10
        assert [table_word(g, h) for h in g.read('wPartySpecies', 6)] == words


def test_forced_collection_mail_load_keeps_the_party():
    words = [25, 100, 150, 200, 50, 75]
    with Game() as g:
        handles = _six_member_party(g, words)
        _, addr = g.symbol('wTempMailSpecies')
        g.write('wTempMailSpecies', bytes([99, 3, 1]))  # word 257 stored as 1:1
        g.write('wTempMailSpecies', bytes([1, 3, 1]))
        fill_table(g, set(handles))
        call_rom_routine(g, 'DynMailLoadSpecies', hl=addr)
        r = g.gb.register_file
        assert not r.F & 0x10 and table_word(g, r.A) == 257
        assert [table_word(g, h) for h in g.read('wPartySpecies', 6)] == words


def test_forced_collection_dex_grid_cells_keep_each_other():
    words = [25, 100, 150, 200, 50, 75, 130, 131, 132, 133, 134, 135, 136, 137, 138]
    with Game() as g:
        from opening import reach_town
        reach_town(g)
        fill_table(g, set())
        cells = []
        for n, word in enumerate(words):
            call_rom_routine(g, 'DexGrid_StaticIDFromWord', bc=word, wram_bank=5)
            assert not g.gb.register_file.F & 0x10
            handle = g.gb.register_file.A
            cells.append(handle)
            g.gb.memory[5, g.symbol('wDexGridCellMon')[1] + n] = handle
        assert [table_word(g, h) for h in cells] == words


def test_forced_collection_tower_generation_keeps_party_and_opponents():
    from opening import reach_town
    with Game() as g:
        reach_town(g)
        starter = g.read('wPartySpecies')[0]
        word = table_word(g, starter)
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('sBTTrainers', b'\xff' * 7)
        g.write('sNrOfBeatenBattleTowerTrainers', b'\x00')
        fill_table(g, {starter})
        call_rom_routine(g, 'LoadOpponentTrainerAndPokemon', ie=1 if HAS_MOVES else 0)
        assert not g.gb.register_file.F & 0x10
        assert table_word(g, g.read('wPartySpecies')[0]) == word
        _, base = g.symbol('wBT_OTMon1')
        stride = g.symbol('wBT_OTMon2')[1] - base
        words = [table_word(g, g.gb.memory[3, base + n * stride]) for n in range(6)]
        assert all(0 < w < 252 for w in words) and len(set(words)) == 6


def test_factory_load_fails_closed_when_no_handle_can_be_acquired():
    words = [25, 100, 150, 200, 50, 75]
    with Game() as g:
        _six_member_party(g, words)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        call_rom_routine(g, 'InitIndexTables', wram_bank=5)
        g.write('wIndexCollectionGuard', b'\x01')  # every acquisition is refused
        before = g.read('wPartyCount', 428)
        call_rom_routine(g, 'BattleFactory_LoadTeam', frames=2000)
        if HAS_MOVES:  # M5d-2d: species handles are acquired before the first write; a refusal keeps the party
            assert g.gb.register_file.F & 0x10
            assert g.read('wPartyCount', 428) == before
            return
        assert g.read('wPartyCount') == b'\x00'
        assert g.read('wPartySpecies') == b'\xff'
