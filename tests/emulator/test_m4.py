"""M4: extended species (words above 253) in readers, lists, evolution, Tower.

Runs on the fixtures build, which installs the disposable words 254..260, 331
and 512 (holes between). The production roster never contains them.
"""
import pytest

from harness import Game, HAS_FIXTURES, IS_DYNAMIC, PRODUCTION, species_word
from opening import reach_town
from test_battle import call_rom_routine as call
from test_dynamic import bind, table_word

needs_fixtures = pytest.mark.skipif(not HAS_FIXTURES, reason='needs the fixtures build')
EXTENDED = [256, 257, 331, 512]


@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def regs(g):
    r = g.gb.register_file
    return r.A, bool(r.F & 0x10)


# --- species lists: abilities and AI ----------------------------------------

def list_word_result(g, handle, label):
    bank, addr = g.symbol(label)
    call(g, 'IsLiveInListWord', a=handle, bc=bank << 8, hl=addr, wram_bank=1)
    return regs(g)


@needs_fixtures
@pytest.mark.parametrize('label,members', [
    ('SturdyPokemon', {256, 331}), ('SturdyPokemon_AI', {256, 331}),
    ('RoughSkinPokemon', {256, 331}), ('RoughSkinPokemon_AI', {256, 331}),
    ('LevitatePokemon', {512}), ('StayInPokemon_AI', {331}),
])
def test_extended_words_match_only_their_own_list_entries(town, label, members):
    with Game() as g:
        g.load_state(town)
        for slot, word in enumerate(EXTENDED, start=60):
            bind(g, word, slot)
            a, carry = list_word_result(g, slot, label)
            assert carry == (word in members), (label, word)
            assert a == 0  # an extended word never asks the caller to scan bytes


@needs_fixtures
def test_extended_word_never_matches_a_static_id_with_its_low_byte(town):
    """Word 331 has low byte 75: patching the Levitate list to hold static 75
    must not make 331 levitate, and static 75 still matches its own entry."""
    with Game() as g:
        g.load_state(town)
        bank, addr = g.symbol('LevitatePokemon')
        old = bytes(g.gb.memory[bank, addr:addr + 2])
        g.gb.memory[bank, addr:addr + 2] = [75, 255]
        try:
            bind(g, 331, 61)
            bind(g, 75, 62)
            bind(g, 512, 63)
            assert list_word_result(g, 61, 'LevitatePokemon') == (0, False)
            a, carry = list_word_result(g, 62, 'LevitatePokemon')
            assert (a, carry) == (75, False)  # static ID: the caller scans the byte list
            assert list_word_result(g, 63, 'LevitatePokemon') == (0, True)  # registered word
        finally:
            g.gb.memory[bank, addr:addr + 2] = old


@needs_fixtures
def test_eggs_and_unavailable_handles_are_in_no_list(town):
    with Game() as g:
        g.load_state(town)
        assert list_word_result(g, 0xfe, 'SturdyPokemon') == (0, False)
        assert list_word_result(g, 99, 'SturdyPokemon') == (0, False)  # unbound handle


@needs_fixtures
def test_ability_list_helper_uses_the_extended_entry(town):
    with Game() as g:
        g.load_state(town)
        bind(g, 512, 60)
        bind(g, 257, 61)
        _, addr = g.symbol('LevitatePokemon')  # ROM0 list: its bank key is 0
        for handle, expected in ((60, True), (61, False)):
            call(g, 'IsInAbilityList', a=handle, hl=addr, wram_bank=1)
            assert regs(g)[1] == expected


@needs_fixtures
@pytest.mark.parametrize('word,stays', [(331, True), (256, False), (512, False), (25, False)])
def test_ai_stay_in_list_uses_the_enemy_words(town, word, stays):
    with Game() as g:
        g.load_state(town)
        bind(g, word, 60)
        g.write('wEnemyMonSpecies', bytes([60]))
        g.write('wAISwitchCount', b'\x00')
        call(g, 'IsEnemyStayInMon', wram_bank=1)
        assert regs(g)[1] == stays


@needs_fixtures
@pytest.mark.parametrize('word,immune', [(256, True), (257, False), (331, False)])
def test_real_battle_grounded_list_membership_of_an_extended_enemy(town, word, immune):
    """Thunderbolt against a wild extended species: only word 256 is Grounded."""
    from battle_setup import start_wild_battle
    with Game() as game:
        game.load_state(town)
        game.write('wPartyMon1Moves', b'\xe6\x00\x00\x00')  # THUNDERBOLT
        game.write('wPartyMon1PP', b'\x0f\x00\x00\x00')
        start_wild_battle(game, enemy_species=word)
        assert species_word(game, game.read('wEnemyMonSpecies')[0]) == word
        game.write('wEnemyMonMoves', b'\x53\x00\x00\x00')  # GROWL only
        game.write('wEnemyMonPP', b'\x20\x00\x00\x00')
        game.write('wBattleMonSpeed', b'\xff\xff')
        game.write('wEnemyMonSpeed', b'\x00\x01')
        game.hits.discard('BattleMenu')
        enemy_hp = int.from_bytes(game.read('wEnemyMonHP', 2), 'big')
        game.press('a', 2, 30)  # Fight
        game.press('a', 2, 30)  # Thunderbolt
        hp = lambda: int.from_bytes(game.read('wEnemyMonHP', 2), 'big')
        game.until(lambda: 'BattleMenu' in game.hits or hp() != enemy_hp,
                   limit=5000, button='a')
        assert (hp() == enemy_hp) == immune


# --- wild encounters -------------------------------------------------------

def patch_route1_grass(g, word):
    bank, addr = g.symbol('JohtoGrassWildMons')
    for slot in range(21):
        at = addr + 5 + slot * 3
        g.gb.memory[bank, at + 1:at + 3] = list(word.to_bytes(2, 'little'))


@needs_fixtures
@pytest.mark.parametrize('word', EXTENDED)
def test_real_grass_encounter_of_an_extended_species(town, word):
    from battle_setup import start_wild_battle
    with Game() as g:
        g.load_state(town)
        patch_route1_grass(g, word)
        start_wild_battle(g)
        enemy = g.read('wEnemyMonSpecies')[0]
        assert species_word(g, enemy) == word  # never a static ID with its low byte
        seen = g.read('wPokedexSeen', 64)
        assert seen[(word - 1) // 8] >> ((word - 1) % 8) & 1
        assert int.from_bytes(g.read('wEnemyMonMaxHP', 2), 'big') > 0
        hp = lambda: int.from_bytes(g.read('wEnemyMonHP', 2), 'big')
        start = hp()
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattleMenu' in g.hits or hp() != start, limit=5000, button='a')
        assert species_word(g, g.read('wEnemyMonSpecies')[0]) == word or hp() == 0


@needs_fixtures
def test_unavailable_word_in_grass_gives_no_encounter_and_no_static_substitute(town):
    from battle_setup import enter_route1_grass, traverse_route1_grass
    with Game() as g:
        g.load_state(town)
        patch_route1_grass(g, 332)  # a hole between installed words
        enter_route1_grass(g)
        before = g.read('wIndexInfrastructure', 803)
        with pytest.raises(AssertionError):  # no battle ever starts
            traverse_route1_grass(g)
        assert g.read('wBattleMode') == b'\x00'


@needs_fixtures
def test_nest_scan_compares_complete_words(town):
    """CpFarSpeciesWordLive: 331 matches 331 only, not 75 (same low byte)."""
    with Game() as g:
        g.load_state(town)
        bank, addr = g.symbol('JohtoGrassWildMons')
        at = addr + 5 + 1
        g.gb.memory[bank, at:at + 2] = [331 & 255, 331 >> 8]
        bind(g, 331, 60)
        bind(g, 75, 61)
        bind(g, 512, 62)
        cell = g.symbol('wNamedObjectIndex')[1]
        for handle, same in ((60, True), (61, False), (62, False)):
            g.write('wNamedObjectIndex', bytes([handle]))
            call(g, 'CpFarSpeciesWordLive', a=bank, hl=at, de=cell, wram_bank=1)
            r = g.gb.register_file
            assert bool(r.F & 0x80) == same
            assert r.HL == at and (r.D << 8 | r.E) == cell


# --- capture ---------------------------------------------------------------

@needs_fixtures
@pytest.mark.parametrize('word', EXTENDED)
def test_master_ball_captures_an_extended_species(town, word):
    from battle_setup import start_wild_battle
    with Game() as g:
        g.load_state(town)
        before = g.read('wPartyCount')[0]
        g.write('wNumBalls', b'\x01')
        g.write('wBalls', b'\x01\x01\xff')
        start_wild_battle(g, enemy_species=word)
        assert species_word(g, g.read('wEnemyMonSpecies')[0]) == word
        g.write('wEnemyMonHP', b'\x00\x01')
        g.hook('BattlePack.BallsPocketMenu')
        g.hook('PokeBallEffect.ThrowBallAnim')
        g.press('right', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattlePack.BallsPocketMenu' in g.hits, limit=2000)
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'PokeBallEffect.ThrowBallAnim' in g.hits, limit=2000, button='a')
        g.until(lambda: g.read('wPartyCount')[0] > before, limit=5000, button='a')
        g.until(lambda: g.read('wBattleMode') == b'\x00', limit=6000, button='b')
        assert g.read('wPartyCount')[0] == before + 1
        handle = g.read('wPartySpecies', 7)[before]
        assert species_word(g, handle) == word
        assert species_word(g, g.read(f'wPartyMon{before + 1}Species')[0]) == word
        caught = g.read('wPokedexCaught', 64)
        assert caught[(word - 1) // 8] >> ((word - 1) % 8) & 1
