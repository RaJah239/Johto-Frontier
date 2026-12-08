"""M3d-5: integrated gameplay and persistence checks on the production build."""
import pytest

from harness import Game, IS_DYNAMIC, species_word
from opening import reach_town
from test_battle import call_rom_routine
from test_dynamic import _six_member_party, bind, fill_table, table_word
from test_m3c import call_ui
from test_save_reload import _continue

pytestmark = pytest.mark.skipif(not IS_DYNAMIC, reason='runtime handles only')

TEAM = [25, 100, 150, 200, 50, 60]
OFFERS = [10, 11, 12, 13, 14, 15]


def party_words(g):
    return [species_word(g, b) for b in g.read('wPartySpecies', 6)]


def test_factory_exchange_brings_in_the_offered_word():
    with Game() as g:
        handles = _six_member_party(g, TEAM)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        for word, handle in zip(OFFERS, handles):
            bind(g, word, handle)
        call_rom_routine(g, 'BattleFactory_SaveOffers')
        g.write('sFactoryOutCount', b'\x01')
        g.write('sFactoryInCount', b'\x01')
        g.write('sFactoryOutSlots', b'\x02')
        g.write('sFactoryInSlots', b'\x04')
        call_rom_routine(g, 'BattleFactory_CommitExchange')
        assert not g.gb.register_file.F & 0x10
        want = list(TEAM)
        want[2] = OFFERS[4]
        assert party_words(g) == want
        for n, handle in enumerate(g.read('wPartySpecies', 6), 1):
            assert g.read(f'wPartyMon{n}Species') == bytes([handle])


def test_factory_exchange_with_an_unavailable_offer_fails_closed():
    with Game() as g:
        handles = _six_member_party(g, TEAM)
        call_rom_routine(g, 'BattleFactory_SaveTeam')
        for word, handle in zip(OFFERS, handles):
            bind(g, word, handle)
        call_rom_routine(g, 'BattleFactory_SaveOffers')
        bank, addr = g.symbol('sBattleFactoryOffers')
        # offer slot 4: word 300 is not installed (high byte 1, low byte 44)
        g.gb.memory[bank, addr + 1 + 4] = 1
        rec = addr + (g.symbol('wPartyMon1')[1] - g.symbol('wPartyCount')[1])
        size = g.symbol('wPartyMon2')[1] - g.symbol('wPartyMon1')[1]
        g.gb.memory[bank, rec + 4 * size] = 44
        g.write('sFactoryOutCount', b'\x01')
        g.write('sFactoryInCount', b'\x01')
        g.write('sFactoryOutSlots', b'\x02')
        g.write('sFactoryInSlots', b'\x04')
        call_rom_routine(g, 'BattleFactory_CommitExchange')
        assert g.gb.register_file.F & 0x10
        # the stored rental team was not touched by the failed exchange
        team_bank, team = g.symbol('sBattleFactoryTeam')
        assert g.gb.memory[team_bank, team + 1] == 0


@pytest.mark.parametrize('word', [1, 5, 100, 251])
def test_dex_entry_header_prints_the_word_not_the_handle(word):
    with Game() as g:
        reach_town(g)
        # Distinct handle and word: bind the word to a high handle.
        bind(g, word, 77)
        for name in ('wTempSpecies', 'wCurSpecies', 'wCurPartySpecies'):
            g.write(name, bytes([77]))
        call_ui(g, 'Pokedex_DrawDexEntryScreenBG')
        row = g.read('wTilemap', 360)[20 + 12:20 + 15]
        assert [t - 246 for t in row] == [int(c) for c in f'{word:03d}']


def test_gauntlet_party_keeper_with_a_full_table():
    with Game() as g:
        reach_town(g)
        keep = set(g.read('wPartySpecies', 3))
        fill_table(g, keep)
        call_rom_routine(g, 'RerollPartyKeeperTeam')
        assert g.read('wPartyCount') == b'\x06'
        words = party_words(g)
        assert len(set(words)) == 6 and all(0 < w < 252 for w in words)
        for n, handle in enumerate(g.read('wPartySpecies', 6), 1):
            assert g.read(f'wPartyMon{n}Species') == bytes([handle])


# --- interrupted writes on the production save path ---------------------------

OLD_MONEY, NEW_MONEY = b'\x00\x01\x00', b'\x00\x27\x10'


@pytest.fixture(scope='module')
def saved_once():
    """Town after one committed quick save; the state is taken after the save."""
    with Game() as g:
        reach_town(g)
        g.write('wMoney', OLD_MONEY)
        g.write('wOptions3', bytes((g.read('wOptions3')[0] | 8,)))
        g.hook('StorageCommitDraft')
        g.press('start', 60, 100)
        g.until(lambda: 'StorageCommitDraft' in g.hits, limit=4000, button='a')
        g.tick(120)
        words = party_words(g)
        return g.save_state(), words


def start_routine(g, name):
    gb = g.gb
    bank, address = g.symbol(name)
    top = g.symbol('wStackTop')[1]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[g.symbol('hROMBank')[1]] = bank
    gb.memory[0, 0x100:0x102] = [0x18, 0xFE]
    gb.memory[top - 2:top] = [0, 1]
    gb.register_file.SP, gb.register_file.PC = top - 2, address
    return top


@pytest.mark.parametrize('cut', [8, 30, 55, 65, 70, 80, 95, 200])
def test_power_cut_during_a_save_loads_the_old_or_the_new_game(saved_once, cut):
    """Stop the emulated save after `cut` frames, keep only the cartridge RAM
    and continue: the game that loads is always one complete save."""
    state, words = saved_once
    with Game() as g:
        g.load_state(state)
        g.write('wMoney', NEW_MONEY)
        top = start_routine(g, 'SaveGameData')
        g.gb.tick(cut, False)
        finished = (g.gb.register_file.PC, g.gb.register_file.SP) == (0x100, top)
        # the volatile copy dies with the power: only the cartridge survives
        ram, rtc = g.export_cartridge()
    with Game(ram=ram, rtc=rtc) as g:
        _continue(g)
        money = g.read('wMoney', 3)
        assert money in (OLD_MONEY, NEW_MONEY)
        if finished:
            assert money == NEW_MONEY
        assert party_words(g) == words
        assert g.read('wSaveFileExists') == b'\x01'


def test_party_summary_prints_the_dex_number_as_the_word():
    with Game() as g:
        reach_town(g)
        handle = g.read('wPartySpecies')[0]
        word = species_word(g, handle)
        assert handle != word  # the number must come from the word
        seen = []
        r = g.gb.register_file
        g.gb.hook_register(*g.symbol('PrintDexCountDE'),
                           lambda _: seen.append(r.D << 8 | r.E), None)
        g.press('start', 2, 40)
        g.press('down', 2, 20)
        g.press('a', 2, 40)  # POKEMON
        for _ in range(3):
            g.press('a', 2, 40)  # first mon, SUMMARY
        g.press('a', 2, 60)
        assert seen and seen[-1] == word
