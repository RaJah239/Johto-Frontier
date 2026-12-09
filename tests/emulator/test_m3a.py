"""M3a word readers against frozen approved M2b records and asset payloads."""
from pathlib import Path
import hashlib
import json

import pytest
from harness import Game, IS_DYNAMIC, live_species, HAS_FIXTURES, HAS_MOVES
from opening import reach_town

BASE = json.loads((Path(__file__).parent / 'fixtures/m3a_baseline.json').read_text())
ASSETS = ['Frontpic', 'Backpic', 'Icon', 'Mini', 'MiniMask', 'Animation',
          'IdleAnimation', 'Frames', 'Bitmask', 'Follower']
DIRECT = ['BaseData', 'Name', 'Cry', 'Palette', 'Footprint']


@pytest.fixture(scope='module')
def game():
    with Game() as g:
        reach_town(g)
        yield g


def call(g, name, index, form=1, hl=0, wram=5):
    gb = g.gb
    bank, addr = g.symbol(name)
    gb.memory[0, 0x100:0x107] = [0xF3, 0xDF, bank, addr & 255, addr >> 8, 0x18, 0xFE]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF0F] = 0
    gb.memory[0xFF70] = wram
    gb.memory[0x2000] = 0x41
    gb.memory[g.symbol('hROMBank')[1]] = 0x41
    r = gb.register_file
    r.PC, r.SP = 0x100, 0xC0F0
    r.B, r.C, r.D, r.E, r.HL = index >> 8, index & 255, 0x42, form, hl
    before = bytes(gb.memory[3, 0xD300:0xD623])
    for _ in range(20):
        gb.tick(1, False)
        if r.PC == 0x105:
            break
    else:
        pytest.fail(name + ' failed to return')
    assert (r.SP, r.D, r.E) == (0xC0F0, 0x42, form)
    assert gb.memory[0xFF70] & 7 == wram
    assert gb.memory[0xFFFF] == 0
    assert gb.memory[g.symbol('hROMBank')[1]] == 0x41
    assert gb.memory[0x4000] == gb.memory[0x41, 0x4000]
    assert bytes(gb.memory[3, 0xD300:0xD623]) == before
    return r.A, r.HL, bool(r.F & 16)


def verify_asset(g, result, expected):
    bank, addr, failed = result
    if expected is None:
        assert result == (0, 0, True)  # deliberate Nown missing art
        return
    name, length, digest = expected
    assert not failed
    assert (bank, addr) == g.symbol(name), name
    # Banked PyBoy slices reject the exclusive 8000 endpoint.
    data = bytes(g.gb.memory[bank, addr:addr + length]) if length > 1 and addr + length < 0x8000 else bytes(g.gb.memory[bank, addr + n] for n in range(length))
    assert hashlib.sha256(data).hexdigest() == digest, name


@pytest.mark.parametrize('kind', DIRECT)
def test_all_253_direct_records(game, kind):
    for index, record in enumerate(BASE['species'], 1):
        expected = bytes.fromhex(record[kind])
        if kind == 'BaseData':
            assert expected[0] == index
            expected = expected[1:]  # identity is no longer stored in ROM
        bank, addr, failed = call(game, 'GetSpecies' + kind + 'Pointer', index)
        assert not failed
        assert bytes(game.gb.memory[bank, addr:addr + len(expected)]) == expected, (kind, index)


@pytest.mark.parametrize('kind', ASSETS)
def test_all_253_asset_pointers_and_bytes(game, kind):
    # Unown is explicitly selected by complete word; use form A.
    for index, record in enumerate(BASE['species'], 1):
        expected = BASE['unown'][0][kind] if index == 247 else record[kind]
        verify_asset(game, call(game, 'GetSpecies' + kind + 'Pointer', index), expected)


@pytest.mark.parametrize('kind', ASSETS)
def test_all_26_unown_forms(game, kind):
    for form, record in enumerate(BASE['unown'], 1):
        verify_asset(game, call(game, 'GetSpecies' + kind + 'Pointer', 247, form), record[kind])
    for invalid in (0, 27, 255):
        assert call(game, 'GetSpecies' + kind + 'Pointer', 247, invalid) == (0, 0, True)


@pytest.mark.parametrize('kind', DIRECT + ASSETS)
def test_reserved_invalid_and_high_word_no_alias(game, kind):
    # The fixture species words 254..257 are installed in the fixtures and move builds.
    fixtures = HAS_FIXTURES or HAS_MOVES
    for invalid in (0, 254, 255, 256, 257, 0x101, 0x1F7, 0xFFFD, 0xFFFF):
        if fixtures and invalid in (254, 255, 256, 257):
            continue
        assert call(game, 'GetSpecies' + kind + 'Pointer', invalid) == (0, 0, True)
    egg_supported = kind in ('Name', 'Palette', 'Frontpic', 'Icon', 'Mini', 'MiniMask',
                             'Animation', 'IdleAnimation', 'Frames', 'Bitmask')
    result = call(game, 'GetSpecies' + kind + 'Pointer', 0xFFFE)
    assert result[2] != egg_supported


def test_high_index_runs_null_and_bank_boundary(game):
    # Descriptor format: one-based stride=10; first 255 records in bank 6,
    # next 45 in bank 7. Fixture lives only in this disposable emulator.
    bank, address = game.symbol('SpeciesNameTable')
    old = bytes(game.gb.memory[bank, address:address + 11])
    game.gb.memory[bank, address:address + 11] = [10, 128, 255, 6, 0, 0x40, 45, 7, 0x3E, 0x7E, 0]
    try:
        for index, expected in [(1, (6, 0x4000)), (255, (6, 0x49EC)),
                                (256, (7, 0x7E3E)), (257, (7, 0x7E48)), (300, (7, 0x7FF6))]:
            assert call(game, 'GetSpeciesNamePointer', index) == (*expected, False)
        assert call(game, 'GetSpeciesNamePointer', 301) == (0, 0, True)
        # Null run is explicit, never interpreted as a near zero pointer.
        game.gb.memory[bank, address + 7:address + 10] = [0, 0, 0]
        assert call(game, 'GetSpeciesNamePointer', 257) == (0, 0, True)
    finally:
        game.gb.memory[bank, address:address + 11] = old


def test_legacy_base_loader_derived_identity(game):
    # Existing gameplay adapter remains a byte identity. Its packed-ROM copy
    # must reproduce every byte of the approved WRAM record.
    for index, record in enumerate(BASE['species'], 1):
        want = bytearray.fromhex(record['BaseData'])
        if IS_DYNAMIC:
            # one reusable handle bound to the word; the record's dex number is that handle
            game.write('wPokemonIndexTableEntries', index.to_bytes(2, 'little'))
            game.write('wPokemonIndexTableUsedSlots', b'\x01')
            game.write('wCurSpecies', b'\x01')
            want[0] = 1
        else:
            game.write('wCurSpecies', bytes([index]))
        call(game, 'GetBaseData', 0, wram=1)
        assert game.read('wCurBaseData', len(want)) == bytes(want)
    game.write('wCurSpecies', bytes([254]))
    call(game, 'GetBaseData', 0, wram=1)
    assert game.read('wBaseDexNo') == b'\xfe'
    assert game.read('wBasePicSize') == b'\x55'

def test_high_index_far_assets(game):
    bank, address = game.symbol('SpeciesIconTable')
    old = bytes(game.gb.memory[bank, address:address + 11])
    game.gb.memory[bank, address:address + 11] = [3, 128, 255, 6, 0, 0x40, 2, 7, 0xFA, 0x7F, 0]
    expected = [BASE['species'][n]['Icon'] for n in (0, 1, 8)]
    def row(item):
        b, a = game.symbol(item[0])
        return [b, a & 255, a >> 8]
    game.gb.memory[6, 0x4000:0x4003] = row(expected[0])
    game.gb.memory[7, 0x7FFA:0x7FFD] = row(expected[1])
    # Patch last byte separately because PyBoy rejects exclusive endpoint 8000.
    game.gb.memory[7, 0x7FFD:0x7FFF] = row(expected[2])[:2]
    game.gb.memory[7, 0x7FFF] = row(expected[2])[2]
    try:
        verify_asset(game, call(game, 'GetSpeciesIconPointer', 1), expected[0])
        verify_asset(game, call(game, 'GetSpeciesIconPointer', 256), expected[1])
        verify_asset(game, call(game, 'GetSpeciesIconPointer', 257), expected[2])
        assert call(game, 'GetSpeciesIconPointer', 258) == (0, 0, True)
    finally:
        game.gb.memory[bank, address:address + 11] = old

def test_existing_shiny_and_palette_overrides():
    from test_battle import call_rom_routine
    with Game() as g:
        reach_town(g)
        bank, slots = g.symbol('wMonPalOverrideSlots')
        g.write('wMonPalOverrideCount', b'\x01')
        g.write('wMonPalOverrideEntries', bytes([1, 3, 1, 2, 3, 4, 5, 6, 7, 8]))
        one = live_species(g, 1)
        if IS_DYNAMIC:
            g.write('wMonPalOverrideIndexKeys', b'\x01\x00')
        call_rom_routine(g, 'MonPalOverrides_RebuildSlots', wram_bank=5)
        for dvs, offset in [(b'\x00\x00', 2), (b'\xff\xff', 6)]:
            g.write('wTempMonDVs', dvs)
            call_rom_routine(g, 'GetMonNormalOrShinyPalettePointer', a=one,
                             bc=g.symbol('wTempMonDVs')[1], wram_bank=1)
            assert g.gb.register_file.HL == g.symbol('wMonPalOverrideEntries')[1] + offset
            assert g.gb.memory[0xFF70] & 7 == 1
        g.write('wMonPalOverrideCount', b'\x00')
        call_rom_routine(g, 'GetMonPalettePointer', a=one, wram_bank=1)
        assert g.gb.register_file.HL == g.symbol('PokemonPalettes')[1] + 8


def test_follower_stow_restore_in_game_loop():
    from test_m2a import Guard
    with Game() as g:
        reach_town(g)
        g.write('wSelectedFollower', b'\x01')
        g.write('wFollowerVisible', b'\x01')
        party = g.read('wPartyMon1', 6 * 47)
        guard = None if IS_DYNAMIC else Guard(g)
        bank, address = g.symbol('ScriptCommandTable')
        dispatch = bytes(g.gb.memory[bank, address:address + 512])
        def opcode(name):
            target = g.symbol('Script_' + name)[1].to_bytes(2, 'little')
            return next(i // 2 for i in range(0, 512, 2) if dispatch[i:i + 2] == target)
        def queue(name):
            b, a = g.symbol(name)
            g.gb.memory[0, 0x104:0x109] = [opcode('callasm'), b, a & 255, a >> 8, opcode('end')]
            g.write('wMapReentryScriptQueueFlag', bytes((1, 1, 4, 1)))
        queue('RecallPartyFollower')
        g.until(lambda: g.read('wFollowerStowed') == b'\x01' and g.read('wFollowerBallTimer') == b'\x00', limit=500, step=1)
        assert g.read('wFollowerVisible') == b'\x00'
        queue('ReleasePartyFollower')
        g.until(lambda: g.read('wFollowerVisible') == b'\x01' and g.read('wFollowerStowed') == b'\x00' and g.read('wFollowerBallTimer') == b'\x00', limit=500, step=1)
        assert g.read('wSelectedFollower') == b'\x01'
        assert g.read('wPartyMon1', 6 * 47) == party
        if guard: guard.check()
