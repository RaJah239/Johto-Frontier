"""Eleven-byte ROM facility records (word species, item, four move words) decode into unchanged six-byte prefixes."""
import pytest
import json
from pathlib import Path
from harness import Game, IS_DYNAMIC, HAS_MOVES, HAS_FIXTURES, species_word
from opening import reach_town
from test_battle import call_rom_routine
from test_m2a import Guard

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_tower_baseline.json').read_text())


def test_all_tower_pool_records_and_decoded_fields(town_state):
    with Game() as g:
        g.load_state(town_state)
        guard=None if IS_DYNAMIC else Guard(g)  # the table is live on handle builds
        for label,hexdata in BASE.items():
            old=bytes.fromhex(hexdata)
            expected=bytes(v for n in range(0,len(old),6) for v in (old[n],0,old[n+1],*(x for m in old[n+2:n+6] for x in (m,0))))
            assert g.read(label,len(expected))==expected
            bank,address=g.symbol(label)
            for n in range(0,len(old),6):
                call_rom_routine(g,'ExpandBattleTowerCompactMonToTemp',bc=bank<<8,
                                 hl=address+(n//6)*11,wram_bank=5,ie=1 if HAS_MOVES else 0)
                assert not g.gb.register_file.F&16
                got=g.read('wBT_OTTempMon1',6)
                mv=tuple(g._move_static(x) if HAS_MOVES else x for x in got[2:6])
                assert (species_word(g,got[0]),got[1])+mv==tuple(old[n:n+6])
                assert g.gb.memory[0xFF70]&7==5
        if guard: guard.check()


def test_high_word_decode_rejection_is_atomic(town_state):
    with Game() as g:
        g.load_state(town_state)
        before=bytes([0x96])*60
        g.write('wBT_OTTempMon1',before)
        for index in [0,0x101,0x1ff,0xfffe,0xffff]:
            if IS_DYNAMIC and index==0x101: continue # an installed fixture species word
            g.gb.memory[6,0x4000:0x400b]=[index&255,index>>8,7,1,0,2,0,3,0,4,0]
            call_rom_routine(g,'ExpandBattleTowerCompactMonToTemp',bc=6<<8,
                             hl=0x4000,wram_bank=5,ie=1 if HAS_MOVES else 0)
            assert g.gb.register_file.F&16
            assert g.read('wBT_OTTempMon1',60)==before
            assert g.gb.memory[0xFF70]&7==5


INSTALLED_FIXTURE_MOVES=(254,255,256,257,511,512,4095)


@pytest.mark.parametrize('bad',[254,255,256,257,511,512,4095,258,1000,0x1000,0xffff])
def test_non_static_move_words_refuse_the_whole_record_atomically(town_state,bad):
    if HAS_MOVES and HAS_FIXTURES and bad in INSTALLED_FIXTURE_MOVES:
        pytest.skip('an installed word is admitted on the move build')
    with Game() as g:
        g.load_state(town_state)
        before=bytes([0x96])*60
        for slot in range(4):
            words=[1,2,3,4]
            words[slot]=bad
            g.write('wBT_OTTempMon1',before)
            used=g.read('wPokemonIndexTableUsedSlots')
            g.gb.memory[6,0x4000:0x400b]=[1,0,7,*(x for w in words for x in (w&255,w>>8))]
            call_rom_routine(g,'ExpandBattleTowerCompactMonToTemp',bc=6<<8,hl=0x4000,wram_bank=5,ie=1 if HAS_MOVES else 0)
            assert g.gb.register_file.F&16,(bad,slot)
            assert g.read('wBT_OTTempMon1',60)==before
            assert g.read('wPokemonIndexTableUsedSlots')==used  # no handle was acquired
            assert g.gb.memory[0xFF70]&7==5


def test_success_flags_and_all_six_opponent_records(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wBTChoiceOfLvlGroup',b'\x01')
        g.write('sBTTrainers',b'\xff'*7)
        g.write('sNrOfBeatenBattleTowerTrainers',b'\x00')
        guard=None if IS_DYNAMIC else Guard(g)  # the table is live on handle builds
        call_rom_routine(g,'LoadOpponentTrainerAndPokemon',wram_bank=5,ie=1 if HAS_MOVES else 0)
        assert not g.gb.register_file.F&16
        assert g.gb.memory[0xFF70]&7==5
        base=g.symbol('wBT_OTMon1')[1]
        stride=g.symbol('wBT_OTMon2')[1]-base
        for slot in range(6):
            assert 0<g.gb.memory[3,base+slot*stride]<254
        if guard: guard.check()


@pytest.fixture(scope="module")
def town_state():
    with Game() as snapshot:
        reach_town(snapshot)
        return snapshot.save_state()
