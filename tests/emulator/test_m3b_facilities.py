"""Seven-byte ROM facility records decode into unchanged six-byte prefixes."""
import pytest
import json
from pathlib import Path
from harness import Game, IS_DYNAMIC, species_word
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
            expected=bytes(v for n in range(0,len(old),6) for v in (old[n],0,*old[n+1:n+6]))
            assert g.read(label,len(expected))==expected
            bank,address=g.symbol(label)
            for n in range(0,len(old),6):
                call_rom_routine(g,'ExpandBattleTowerCompactMonToTemp',bc=bank<<8,
                                 hl=address+(n//6)*7,wram_bank=5)
                assert not g.gb.register_file.F&16
                got=g.read('wBT_OTTempMon1',6)
                assert (species_word(g,got[0]),)+tuple(got[1:])==tuple(old[n:n+6])
                assert g.gb.memory[0xFF70]&7==5
        if guard: guard.check()


def test_high_word_decode_rejection_is_atomic(town_state):
    with Game() as g:
        g.load_state(town_state)
        before=bytes([0x96])*60
        g.write('wBT_OTTempMon1',before)
        for index in [0,0x101,0x1ff,0xfffe,0xffff]:
            g.gb.memory[6,0x4000:0x4007]=[index&255,index>>8,7,1,2,3,4]
            call_rom_routine(g,'ExpandBattleTowerCompactMonToTemp',bc=6<<8,
                             hl=0x4000,wram_bank=5)
            assert g.gb.register_file.F&16
            assert g.read('wBT_OTTempMon1',60)==before
            assert g.gb.memory[0xFF70]&7==5


def test_success_flags_and_all_six_opponent_records(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wBTChoiceOfLvlGroup',b'\x01')
        g.write('sBTTrainers',b'\xff'*7)
        g.write('sNrOfBeatenBattleTowerTrainers',b'\x00')
        guard=None if IS_DYNAMIC else Guard(g)  # the table is live on handle builds
        call_rom_routine(g,'LoadOpponentTrainerAndPokemon',wram_bank=5)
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
