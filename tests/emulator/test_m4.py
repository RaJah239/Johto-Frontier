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


# --- trainer parties -------------------------------------------------------

def trainer_pieces(g, word, level=50):
    g.write('wOTPartyCount', b'\x00')
    g.write('wOtherTrainerType', b'\x00')
    g.write('wTrainerGroupBank', b'\x06')
    g.gb.memory[6, 0x4000:0x4004] = [level, word & 255, word >> 8, 255]
    call(g, 'ReadTrainerPartyPieces', a=0, de=0x4000)
    return bool(g.gb.register_file.F & 0x10)


@needs_fixtures
@pytest.mark.parametrize('word', EXTENDED)
def test_trainer_party_member_of_an_extended_species(town, word):
    with Game() as g:
        g.load_state(town)
        assert not trainer_pieces(g, word)
        assert g.read('wOTPartyCount') == b'\x01'
        handle = g.read('wOTPartySpecies')[0]
        assert 0 < handle <= 100 and table_word(g, handle) == word
        assert g.read('wOTPartyMon1Species') == bytes([handle])
        assert g.read('wOTPartyMon1Level') == b'\x32'


@needs_fixtures
@pytest.mark.parametrize('word', [332, 261, 330, 511, 513])
def test_trainer_party_refuses_unavailable_words_without_substitution(town, word):
    with Game() as g:
        g.load_state(town)
        assert trainer_pieces(g, word)
        assert g.read('wOTPartyCount') == b'\x00'


@needs_fixtures
@pytest.mark.parametrize('word', [331, 512])
def test_trainer_battle_ai_keeps_the_extended_identity(town, word):
    """Trainer-mode AI turn against an extended enemy: it still is that word."""
    from battle_setup import start_wild_battle
    with Game() as g:
        g.load_state(town)
        start_wild_battle(g, enemy_species=word)
        g.write('wBattleMode', b'\x02')
        g.write('wTrainerClass', b'\x01')
        g.write('wEnemyMonMoves', b'\xde\x53\x00\x00')
        g.write('wEnemyMonPP', b'\x20\x20\x00\x00')
        g.hits.discard('BattleMenu')
        g.press('a', 2, 30)
        g.press('a', 2, 30)
        g.until(lambda: 'BattleMenu' in g.hits, limit=5000, button='a')
        assert species_word(g, g.read('wEnemyMonSpecies')[0]) == word


# --- evolution and pre-evolution --------------------------------------------

@needs_fixtures
@pytest.mark.parametrize('source,target,level', [(8, 331, 50), (331, 512, 10)])
def test_level_evolution_into_an_extended_word(town, source, target, level):
    with Game() as g:
        g.load_state(town)
        bind(g, source, 77)
        g.write('wCurPartyMon', b'\x00')
        g.write('wEvolutionOldSpecies', b'\x4d')
        g.write('wPartyMon1Species', b'\x4d')
        g.write('wPartyMon1Item', b'\x00')
        g.write('wForceEvolution', b'\x00')
        g.write('wLinkMode', b'\x00')
        g.write('wPartyMon1Level', bytes([level - 1]))
        call(g, 'CheckHowToEvolve')
        assert g.gb.register_file.F & 0x80  # not eligible below the level
    with Game() as g:
        g.load_state(town)
        bind(g, source, 77)
        g.write('wCurPartyMon', b'\x00')
        g.write('wEvolutionOldSpecies', b'\x4d')
        g.write('wPartyMon1Species', b'\x4d')
        g.write('wPartyMon1Item', b'\x00')
        g.write('wForceEvolution', b'\x00')
        g.write('wLinkMode', b'\x00')
        g.write('wPartyMon1Level', bytes([level]))
        call(g, 'CheckHowToEvolve')
        assert not g.gb.register_file.F & 0x80
        assert g.gb.register_file.A == ((target & 255) | (target >> 8))


@needs_fixtures
def test_pre_evolution_chain_walks_extended_words_down_to_the_basic_form(town):
    with Game() as g:
        g.load_state(town)
        bind(g, 512, 77)
        g.write('wCurPartySpecies', b'\x4d')
        call(g, 'GetPreEvolution')
        assert g.gb.register_file.F & 0x10
        h = g.read('wCurPartySpecies')[0]
        assert table_word(g, h) == 331
    with Game() as g:
        g.load_state(town)
        bind(g, 331, 77)
        g.write('wCurPartySpecies', b'\x4d')
        call(g, 'GetPreEvolution')
        assert g.gb.register_file.F & 0x10
        assert table_word(g, g.read('wCurPartySpecies')[0]) == 8
    with Game() as g:
        g.load_state(town)
        bind(g, 8, 77)
        g.write('wCurPartySpecies', b'\x4d')
        call(g, 'GetPreEvolution')
        assert not g.gb.register_file.F & 0x10  # basic form


# --- Tower history, Factory, rollback ---------------------------------------

def history_words(g):
    bank, addr = g.symbol('sBTMonPrevTrainer1')
    raw = bytes(g.gb.memory[bank, addr:addr + 12])
    return [raw[i] | raw[i + 1] << 8 for i in range(0, 12, 2)]


@needs_fixtures
def test_tower_history_stores_and_compares_complete_words(town):
    with Game() as g:
        g.load_state(town)
        bind(g, 331, 60)
        bind(g, 512, 61)
        bind(g, 75, 62)
        bank, addr = g.symbol('sBTMonPrevTrainer1')
        g.gb.memory[bank, addr:addr + 12] = [0] * 12
        call(g, 'OpenSRAM', a=bank)
        for n, handle in enumerate((60, 61, 62)):
            call(g, 'BattleTowerStoreHistoryWord', a=handle, hl=addr + 2 * n)
        assert history_words(g)[:3] == [331, 512, 75]
    bwank = None
    for cand, want in ((331, True), (75, True), (512, True), (587, False), (843, False),
                       (76, False)):
        with Game() as g:
            g.load_state(town)
            bank, addr = g.symbol('sBTMonPrevTrainer1')
            g.gb.memory[bank, addr:addr + 12] = [75, 1, 0, 2, 75, 0, 0, 0, 0, 0, 0, 0]
            cb, ca = g.symbol('wBTCandidateWord')
            g.gb.memory[cb, ca:ca + 2] = [cand & 255, cand >> 8]
            call(g, 'OpenSRAM', a=bank)
            call(g, 'BattleTowerCandidateInHistory', wram_bank=cb)
            assert bool(g.gb.register_file.F & 0x10) == want, cand


@needs_fixtures
def test_factory_exchange_brings_in_an_extended_offer():
    from test_dynamic import _six_member_party
    team = [25, 100, 150, 200, 50, 60]
    offers = [10, 11, 331, 512, 14, 256]
    with Game() as g:
        handles = _six_member_party(g, team)
        call(g, 'BattleFactory_SaveTeam')
        for word, handle in zip(offers, handles):
            bind(g, word, handle)
        call(g, 'BattleFactory_SaveOffers')
        g.write('sFactoryOutCount', b'\x01')
        g.write('sFactoryInCount', b'\x01')
        g.write('sFactoryOutSlots', b'\x02')
        g.write('sFactoryInSlots', b'\x03')
        call(g, 'BattleFactory_CommitExchange')
        assert not g.gb.register_file.F & 0x10
        want = list(team)
        want[2] = 512
        got = [species_word(g, b) for b in g.read('wPartySpecies', 6)]
        assert got == want


@needs_fixtures
@pytest.mark.parametrize('word', [331, 512])
def test_forced_collection_in_a_wild_battle_with_an_extended_species(town, word):
    from battle_setup import start_wild_battle
    from test_dynamic import fill_table
    with Game() as g:
        g.load_state(town)
        starter = g.read('wPartySpecies')[0]
        start_word = table_word(g, starter)
        fill_table(g, {starter})
        patch_route1_grass(g, word)
        start_wild_battle(g)
        enemy = g.read('wEnemyMonSpecies')[0]
        assert species_word(g, enemy) == word
        assert table_word(g, g.read('wPartySpecies')[0]) == start_word


@needs_fixtures
@pytest.mark.parametrize('word', [331, 512])
def test_forced_collection_for_an_extended_trainer_member_keeps_the_party(town, word):
    from test_dynamic import fill_table
    with Game() as g:
        g.load_state(town)
        starter = g.read('wPartySpecies')[0]
        start_word = table_word(g, starter)
        fill_table(g, {starter})
        assert not trainer_pieces(g, word)
        handle = g.read('wOTPartySpecies')[0]
        assert table_word(g, handle) == word
        assert table_word(g, g.read('wPartySpecies')[0]) == start_word


@needs_fixtures
def test_extended_trainer_member_fails_closed_when_no_handle_can_be_acquired(town):
    with Game() as g:
        g.load_state(town)
        starter = g.read('wPartySpecies')[0]
        start_word = table_word(g, starter)
        g.write('wIndexCollectionGuard', b'\x01')
        from test_dynamic import fill_table
        fill_table(g, {starter})
        assert trainer_pieces(g, 331)
        assert g.read('wOTPartyCount') == b'\x00'
        assert table_word(g, g.read('wPartySpecies')[0]) == start_word


@needs_fixtures
def test_pre_evolution_search_fails_closed_without_a_handle_and_never_substitutes(town):
    from test_dynamic import fill_table
    with Game() as g:
        g.load_state(town)
        bind(g, 512, 77)
        fill_table(g, {77})
        bind(g, 512, 77)
        g.write('wIndexCollectionGuard', b'\x01')
        g.write('wCurPartySpecies', b'\x4d')
        call(g, 'GetPreEvolution')
        assert not g.gb.register_file.F & 0x10
        assert g.read('wCurPartySpecies') == b'\x4d'
        assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)


@needs_fixtures
def test_acquiring_the_same_extended_word_twice_returns_one_handle(town):
    with Game() as g:
        g.load_state(town)
        got = []
        for _ in range(2):
            call(g, 'DynAcquireWord', bc=0x0100 | 1, hl=331, wram_bank=5)
            r = g.gb.register_file
            assert not r.F & 0x10
            got.append(r.A)
        assert got[0] == got[1] and table_word(g, got[0]) == 331
