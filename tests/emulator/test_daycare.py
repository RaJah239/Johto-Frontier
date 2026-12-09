"""Day Care breeding, egg generation and hatching.

Runs on whichever ROM JF_ROM selects (production, fixtures or static). Species
are stable words; on dynamic builds they are bound to handles first, and the
words above 253 need the fixtures build.
"""
import pytest

from harness import Game, ROM, IS_DYNAMIC, HAS_FIXTURES, HAS_MOVES
from opening import reach_town
from test_battle import call_rom_routine

DYN = IS_DYNAMIC
DITTO = 251  # static species ID of this repository's numbering


def table_word(g, handle):
    raw = g.read('wPokemonIndexTableEntries', 200)
    return raw[2 * handle - 2] | raw[2 * handle - 1] << 8


def bind(g, word, handle):
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    raw[2 * handle - 2:2 * handle] = word.to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    n = g.read('wPokemonIndexTableUsedSlots')[0]
    g.write('wPokemonIndexTableUsedSlots', bytes([max(n, handle)]))


def live(g, word, handle):
    if not DYN:
        return word
    bind(g, word, handle)
    return handle


def word_of(g, live_byte):
    return table_word(g, live_byte) if DYN else live_byte


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def setup_pair(g, mon1, mon2):
    """Starter in the party, mon1/mon2 (stable words) in the Day Care."""
    if DYN:
        first = g.read('wPartySpecies')[0]
        bind(g, table_word(g, first), 77)
        struct = bytearray(g.read('wPartyMon1', 48))
        struct[0] = 77
        g.write('wPartyMon1', bytes(struct))
        g.write('wPartySpecies', bytes([77, 0xff]))
    else:
        g.write('wPartySpecies', bytes([g.read('wPartySpecies')[0], 0xff]))
    g.write('wPartyCount', b'\x01')
    box = g.read('wPartyMon1', 32)
    for n, word, handle in ((1, mon1, 41), (2, mon2, 42)):
        b = bytearray(box)
        b[0] = live(g, word, handle)
        g.write(f'wBreedMon{n}', bytes(b))
        g.write(f'wBreedMon{n}Nickname', g.read('wPartyMon1Nickname', 11))
        g.write(f'wBreedMon{n}OT', g.read('wPartyMon1OT', 11))
    g.write('wDayCareLady', b'\x81')
    g.write('wDayCareMan', b'\x81')


def init_breeding(g):
    # The development move build acquires the egg's move handles through the mainline gate.
    call_rom_routine(g, 'DayCare_InitBreeding', wram_bank=1, frames=2000, ie=1 if HAS_MOVES else 0)
    assert g.read('wDayCareMan')[0] & 0x20, 'pair not compatible'
    return g.read('wEggMonSpecies')[0]


@pytest.mark.parametrize('mother,egg', [
    (1, 1), (2, 1),              # Quilava, Typhlosion -> Quilava
    (79, 79), (80, 79),          # Magikarp, Gyarados -> Magikarp
    (129, 129), (131, 129),      # Vulpix, Alolan Ninetales -> Vulpix
    (208, 208), (209, 208),      # Chansey, Blissey -> Chansey
])
def test_egg_is_the_basic_form_of_the_mother(town, mother, egg):
    with Game() as g:
        for pair in ((DITTO, mother), (mother, DITTO)):
            g.load_state(town)
            setup_pair(g, *pair)
            assert word_of(g, init_breeding(g)) == egg


@pytest.mark.parametrize('word', [254, 256, 257, 260])
def test_breeding_above_255(town, word):
    if not HAS_FIXTURES:
        pytest.skip('words above 253 exist only in the fixtures build')
    with Game() as g:
        for pair in ((DITTO, word), (word, DITTO)):
            g.load_state(town)
            setup_pair(g, *pair)
            assert word_of(g, init_breeding(g)) == word


def test_egg_fields_are_filled(town):
    with Game() as g:
        g.load_state(town)
        setup_pair(g, DITTO, 79)
        init_breeding(g)
        assert g.read('wStepsToEgg')[0] == 255
        assert g.read('wEggMonNickname', 4) == b'\x84\x86\x86\x50'  # "EGG@"
        assert g.read('wEggMonOT', 11) == g.read('wPlayerName', 11)
        assert any(g.read('wEggMonMoves', 4))
        assert g.read('wEggMonID', 2) == g.read('wPlayerID', 2)


def _hatch(town, mother, egg):
    # call_rom_routine destroys the execution context: breed in one instance,
    # then replay the resulting egg through real overworld hatching in another.
    with Game() as g:
        g.load_state(town)
        setup_pair(g, DITTO, mother)
        live_egg = init_breeding(g)
        body = bytes(g.read('wEggMon', 32))
        word = word_of(g, live_egg)
    assert word == egg
    with Game() as g:
        g.load_state(town)
        setup_pair(g, DITTO, mother)
        if DYN:
            bind(g, word, live_egg)
        struct = bytearray(g.read('wPartyMon1', 48))
        struct[:32] = body
        off = g.symbol('wPartyMon1Happiness')[1] - g.symbol('wPartyMon1')[1]
        struct[off] = 1
        g.write('wPartyMon2', bytes(struct))
        g.write('wPartyMon2OT', g.read('wPartyMon1OT', 11))
        g.write('wPartyMon2Nickname', b'\x84\x86\x86\x50' + b'\x50' * 7)
        g.write('wPartyCount', b'\x02')
        first = g.read('wPartySpecies')[0]
        g.write('wPartySpecies', bytes([first, 0xfe, 0xff]))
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
        hatched = g.read('wPartySpecies', 3)[1]
        assert word_of(g, hatched) == egg
        assert g.read('wPartyMon2Species')[0] == hatched


@pytest.mark.parametrize('mother,egg', [(2, 1), (80, 79), (131, 129)])
def test_bred_egg_hatches(town, mother, egg):
    _hatch(town, mother, egg)


@pytest.mark.parametrize('word', [256, 257])
def test_bred_egg_above_255_hatches(town, word):
    if not HAS_FIXTURES:
        pytest.skip('words above 253 exist only in the fixtures build')
    _hatch(town, word, word)


@pytest.mark.parametrize('mother,egg', [(2, 1)] + ([(257, 257), (512, 8)] if HAS_FIXTURES else []))
def test_bred_egg_enters_the_party(town, mother, egg):
    with Game() as g:
        g.load_state(town)
        setup_pair(g, DITTO, mother)
        init_breeding(g)
        call_rom_routine(g, 'DayCare_GiveEgg', wram_bank=1)
        assert not g.gb.register_file.F & 0x10
        assert g.read('wPartyCount') == b'\x02'
        assert g.read('wPartySpecies', 3)[1] == 0xfe
        assert word_of(g, g.read('wPartyMon2Species')[0]) == egg


def _fill_table(g, keep, avoid):
    """Bind all 100 handles; handles in keep stay, avoid words are never bound."""
    import random
    raw = bytearray(g.read('wPokemonIndexTableEntries', 200))
    used = {raw[2 * h - 2] | raw[2 * h - 1] << 8 for h in keep} | set(avoid)
    free = [w for w in range(1, 252) if w not in used]
    random.Random(3).shuffle(free)
    for h in range(1, 101):
        if h not in keep:
            raw[2 * h - 2:2 * h] = free.pop().to_bytes(2, 'little')
    g.write('wPokemonIndexTableEntries', bytes(raw))
    g.write('wPokemonIndexTableUsedSlots', bytes([100]))


@pytest.mark.parametrize('mother,egg', [(2, 1), (80, 79)])
def test_breeding_with_a_full_table_keeps_the_parents_and_roots_the_egg(town, mother, egg):
    """The pre-evolution needs a new handle while the table is full: the
    collection must keep both Day Care parents and the party."""
    if not DYN:
        pytest.skip('handles exist only in the dynamic build')
    with Game() as g:
        g.load_state(town)
        setup_pair(g, DITTO, mother)
        _fill_table(g, keep={77, 41, 42}, avoid={egg})
        assert word_of(g, g.read('wBreedMon1Species')[0]) == DITTO
        live_egg = init_breeding(g)
        assert word_of(g, live_egg) == egg
        assert word_of(g, g.read('wBreedMon1Species')[0]) == DITTO
        assert word_of(g, g.read('wBreedMon2Species')[0]) == mother
        assert word_of(g, g.read('wPartySpecies')[0]) == word_of(g, 77)


@pytest.mark.parametrize('mother,egg', [(331, 8), (512, 8)])
def test_breeding_extended_evolved_forms_yields_the_basic_word(town, mother, egg):
    if not HAS_FIXTURES:
        pytest.skip('words above 253 exist only in the fixtures build')
    with Game() as g:
        for pair in ((DITTO, mother), (mother, DITTO)):
            g.load_state(town)
            setup_pair(g, *pair)
            assert word_of(g, init_breeding(g)) == egg


@pytest.mark.parametrize('mother,egg', [(331, 8), (512, 8)])
def test_bred_extended_evolved_egg_hatches(town, mother, egg):
    if not HAS_FIXTURES:
        pytest.skip('words above 253 exist only in the fixtures build')
    _hatch(town, mother, egg)
