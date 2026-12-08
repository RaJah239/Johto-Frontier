"""Disposable dynamic-species build (JF_ROM=johtofrontier_dynamic.gbc).

Live species bytes are permuted runtime handles; adapters must resolve the
stable global word. Skipped against the normal release.
"""
import os
import random
from pathlib import Path

import pytest

ROOT = Path(__file__).resolve().parents[2]
DYN = ROOT / 'johtofrontier_dynamic.gbc'
os.environ.setdefault('JF_ROM', str(DYN))

from harness import Game, ROM  # noqa: E402
from test_battle import call_rom_routine  # noqa: E402

pytestmark = pytest.mark.skipif('dynamic' not in ROM.name, reason='needs the dynamic build')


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
