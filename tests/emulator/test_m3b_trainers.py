"""Trainer word-record alignment, structured skips and scaling boundaries."""
import json
from pathlib import Path
import pytest
from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_trainers_baseline.json').read_text())


def wordify_trainer_moves(raw,count):
    """M5b: the baseline bytes with each explicit move byte widened to a word."""
    out=bytearray();i=0
    for _ in range(count):
        while raw[i]!=0x50:
            out.append(raw[i]);i+=1
        out.append(raw[i]);i+=1
        kind=raw[i];out.append(kind);i+=1
        if kind&32:  # random: count and list index, no inline members
            out+=raw[i:i+2];i+=2
        else:
            while raw[i]!=0xff:
                out+=raw[i:i+3];i+=3  # level and species word
                if kind&4:
                    while raw[i]!=0x50:
                        out.append(raw[i]);i+=1
                    out.append(raw[i]);i+=1
                n=(2 if kind&8 else 0)+(6 if kind&16 else 0)+(1 if kind&2 else 0)
                out+=raw[i:i+n];i+=n
                if kind&1:
                    for m in raw[i:i+4]:
                        out+=bytes([m,0])
                    i+=4
        assert raw[i]==0xff;out.append(0xff);i+=1
    assert i==len(raw)
    return bytes(out)


def test_all_trainer_and_scaled_records_preserve_every_field():
    with Game() as g:
        for name,spec in BASE.items():
            expected=wordify_trainer_moves(bytes.fromhex(spec['converted']),spec['count'])
            bank,address=g.symbol(name)
            actual=g.read(name,len(expected)) if address+len(expected)<0x8000 else bytes(g.gb.memory[bank,address+n] for n in range(len(expected)))
            assert actual==expected,name


def test_skippers_respect_word_ff_fe_and_optional_fields(town_state):
    with Game() as g:
        g.load_state(town_state)
        # Name, all ordinary flags, LV, species=01ff, nickname, DVs, EVs,
        # item, moves, terminator. Delimiters inside payload must be ignored.
        raw=bytes([0x80,0x50,31,50,255,1,0x81,0x50]+[255,254]+[255]*6+[254]+[255,254,1,2,255,255,254,254]+[255])
        g.gb.memory[6,0x4000:0x4000+len(raw)]=raw
        g.write('wTrainerGroupBank',b'\x06')
        call_rom_routine(g,'SkipTrainerEntry',hl=0x4000,bc=0x1234,de=0x5678)
        r=g.gb.register_file
        assert r.HL==0x4000+len(raw)
        assert (r.B,r.C,r.D,r.E)==(0x12,0x34,0x56,0x78)
        for flags in range(32):
            payload=bytes([50,0xfe,1])
            if flags&4:payload+=b'\x80\x50'
            payload+=bytes([255])*((2 if flags&8 else 0)+(6 if flags&16 else 0)+(1 if flags&2 else 0)+(8 if flags&1 else 0))
            g.gb.memory[6,0x4000:0x4000+len(payload)]=payload
            call_rom_routine(g,'SkipTrainerMon',a=flags,hl=0x4000,bc=0x1234,de=0x5678)
            assert g.gb.register_file.HL==0x4000+len(payload),flags


def test_random_pool_pointer_selection_bounds(town_state):
    with Game() as g:
        g.load_state(town_state)
        for index in range(3):
            call_rom_routine(g,'SelectRandomTrainerPool',a=index)
            assert not g.gb.register_file.F&16
            assert g.gb.register_file.HL==g.symbol('RandomPartyList'+str(index))[1]
            assert g.read('wTrainerGroupBank')[0]==g.symbol('RandomPartyList'+str(index))[0]
        before=g.read('wTrainerGroupBank')
        for index in (3,255):
            call_rom_routine(g,'SelectRandomTrainerPool',a=index)
            assert g.gb.register_file.F&16
            assert g.read('wTrainerGroupBank')==before


def test_falkner_scaling_all_bracket_boundaries(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wOtherTrainerClass',b'\x01')
        g.write('wOtherTrainerID',b'\x01')
        g.write('wInBattleTowerBattle',b'\x00')
        g.write('wLinkMode',b'\x00')
        for level in (5,6,10,11,15,16,20,21,50,100):
            g.write('wPartyMon1Level',bytes([level]))
            call_rom_routine(g,'ReadTrainerParty')
            assert g.read('wOTPartyCount')[0]==(1 if level<=5 else 2 if level<=10 else 3 if level<=15 else 4)
            assert all(x in range(1,254) for x in g.read('wOTPartySpecies',g.read('wOTPartyCount')[0]))
            assert g.read('wOTPartyMon1Level')[0]==min(level,50)


def test_random_teams_load_all_requested_members(town_state):
    import re
    labels=re.findall(r'^\s*dba\s+(\w+)',(Path(__file__).parents[2]/'data/trainers/party_pointers.asm').read_text(),re.M)
    with Game() as g:
        g.load_state(town_state)
        for label,tid,count in [('RedGroup',1,1),('RedGroup',2,1),('MaximaGroup',1,6)]:
            g.write('wOtherTrainerClass',bytes([labels.index(label)+1]))
            g.write('wOtherTrainerID',bytes([tid]))
            call_rom_routine(g,'ReadTrainerParty')
            assert g.read('wOTPartyCount')[0]==count
            members=g.read('wOTPartySpecies',count)
            assert len(set(members))==count
            assert all(0<x<254 for x in members)


def test_unavailable_high_species_fails_before_party_insertion(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wOTPartyCount',b'\x00')
        g.write('wOtherTrainerType',b'\x00')
        g.write('wTrainerGroupBank',b'\x06')
        g.gb.memory[6,0x4000:0x4004]=[50,0xff,1,255]
        call_rom_routine(g,'ReadTrainerPartyPieces',a=0,de=0x4000)
        assert g.gb.register_file.F&16
        assert g.read('wOTPartyCount')==b'\x00'


@pytest.fixture(scope="module")
def town_state():
    with Game() as snapshot:
        reach_town(snapshot)
        return snapshot.save_state()
