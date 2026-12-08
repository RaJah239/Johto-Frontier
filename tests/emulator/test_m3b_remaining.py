"""Remaining encounter and location metadata word records."""
from pathlib import Path
import json
import pytest
from harness import Game, live_species, species_word
from opening import reach_town
from test_battle import call_rom_routine

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_remaining_baseline.json').read_text())

@pytest.fixture(scope='module')
def town_state():
    with Game() as g:
        reach_town(g)
        return g.save_state()


def test_tree_rock_and_contest_slots_preserve_all_fields():
    with Game() as g:
        for label,rows in [(k,BASE[k]) for k in ['TreeMonSet_City','TreeMonSet_Rock','ContestMons']]:
            stride=4 if label=='ContestMons' else 3
            expected=bytearray()
            for row in rows:
                old=bytes.fromhex(row)
                for n in range(0,len(old)-1,stride):
                    expected.extend((old[n],old[n+1],0,*old[n+2:n+stride]))
                expected.append(255)
            assert g.read(label,len(expected))==expected,label
        bank,address=g.symbol('BugContestantPointers')
        for n,hexdata in enumerate(BASE['contestants']):
            ptr=int.from_bytes(bytes(g.gb.memory[bank,address+n*2:address+n*2+2]),'little')
            old=bytes.fromhex(hexdata)
            expected=old[:2]+bytes(v for i in range(2,11,3) for v in (old[i],0,old[i+1],old[i+2]))
            assert bytes(g.gb.memory[bank,ptr:ptr+len(expected)])==expected


def test_location_metadata_words_terminators_and_hints():
    with Game() as g:
        old=bytes.fromhex(BASE['CasinoMons']);expected=old[:2]
        expected+=bytes(v for n in range(2,len(old)-1,3) for v in (old[n],0,old[n+1],old[n+2]))+b'\xff\xff'
        assert g.read('CasinoMons',len(expected))==expected
        for label in ['EventWildMons','GiftMons']:
            expected=bytearray()
            for row in BASE[label]:
                raw=bytes.fromhex(row['fields']);bank,ptr=g.symbol(row['hint'])
                expected.extend((raw[0],0,*raw[1:],ptr&255,ptr>>8))
                assert g.read(row['hint'],len(bytes.fromhex(row['text'])))==bytes.fromhex(row['text'])
            expected.extend(b'\xff\xff')
            assert g.read(label,len(expected))==expected


def test_tree_native_sum_and_cursor_ignore_payload_ff(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wCurSpecies',b'\x01')
        raw=[25,1,1,15,25,255,0,15,50,1,0,20,255]
        g.gb.memory[6,0x4000:0x4000+len(raw)]=raw
        call_rom_routine(g,'FarSumCurSpeciesChances',a=6,hl=0x4000,de=0x1234)
        assert g.gb.register_file.B==50
        assert g.gb.register_file.HL==0x4000+len(raw)
        assert (g.gb.register_file.D,g.gb.register_file.E)==(0x12,0x34)


def test_location_scanner_does_not_stop_at_low_ff(town_state):
    with Game() as g:
        g.load_state(town_state)
        bank,addr=g.symbol('CasinoMons')
        saved=bytes(g.gb.memory[bank,addr:addr+16])
        # Valid metadata schema: 00ff unavailable identity, then existing 1,
        # then ffff. Must advance 4 bytes rather than stop at the first ff.
        g.gb.memory[bank,addr+2:addr+12]=[255,0,1,0,1,0,2,0,255,255]
        try:
            g.write('wCurSpecies',bytes([live_species(g,1)]))
            call_rom_routine(g,'Dex_Check_casino')
            assert g.gb.register_file.A==0
        finally:g.gb.memory[bank,addr:addr+16]=saved
        bank,addr=g.symbol('EventWildMons')
        saved=bytes(g.gb.memory[bank,addr:addr+18])
        g.gb.memory[bank,addr:addr+18]=[255,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,255,255]
        try:
            call_rom_routine(g,'Dex_Check_eventmons',hl=addr)
            assert g.gb.register_file.A==0
        finally:g.gb.memory[bank,addr:addr+18]=saved


def test_contest_selection_preserves_all_probability_rolls(town_state):
    with Game() as g:
        g.load_state(town_state)
        old=bytes.fromhex(BASE['ContestMons'][0]);rows=[old[n:n+4] for n in range(0,len(old)-1,4)]
        bank,ptr=g.symbol('Random');saved=bytes(g.gb.memory[bank,ptr:ptr+3])
        try:
            for roll in range(100):
                g.gb.memory[bank,ptr:ptr+3]=[0x3e,roll*2,0xc9]
                g.gb.memory[g.symbol('hRandomAdd')[1]]=0
                n=roll
                for row in rows:
                    n-=row[0]
                    if n<0:break
                call_rom_routine(g,'ChooseWildEncounter_BugContest')
                assert species_word(g,g.read('wTempWildMonSpecies')[0])==row[1]
                assert row[2]<=g.read('wCurPartyLevel')[0]<=row[3]
        finally:g.gb.memory[bank,ptr:ptr+3]=saved


def test_contest_judging_decodes_word_species_and_original_scores(town_state):
    with Game() as g:
        g.load_state(town_state)
        flags=g.read('BugCatchingContestantEventFlagTable',20)
        b,a=g.symbol('wEventFlags')
        for n in range(0,len(flags),2):
            flag=int.from_bytes(flags[n:n+2],'little')
            g.gb.memory[b,a+flag//8]&=~(1<<(flag%8))
        for place in ['First','Second','Third']:
            g.write('wBugContest'+place+'PlaceScore',b'\x00\x00')
        call_rom_routine(g,'ComputeAIContestantScores',a=0)
        allowed=set()
        for hexdata in BASE['contestants']:
            row=bytes.fromhex(hexdata)
            for n in range(2,11,3):
                for delta in range(8):allowed.add((row[n],int.from_bytes(row[n+1:n+3],'little')+delta))
        for place in ['First','Second','Third']:
            species=species_word(g,g.read('wBugContest'+place+'PlaceMon')[0])
            score=int.from_bytes(g.read('wBugContest'+place+'PlaceScore',2),'big')
            assert (species,score) in allowed


def test_all_tree_selection_rolls_and_rare_skip_ignore_species_ff(town_state):
    with Game() as g:
        g.load_state(town_state)
        rb,ra=g.symbol('RandomRange');saved=bytes(g.gb.memory[rb,ra:ra+3])
        try:
            common_size=((len(bytes.fromhex(BASE['TreeMonSet_City'][0]))-1)//3)*4+1
            b,city=g.symbol('TreeMonSet_City');_,rock=g.symbol('TreeMonSet_Rock')
            for raw,address in [(BASE['TreeMonSet_City'][0],city),(BASE['TreeMonSet_City'][1],city+common_size),(BASE['TreeMonSet_Rock'][0],rock)]:
                old=bytes.fromhex(raw);rows=[old[n:n+3] for n in range(0,len(old)-1,3)]
                for roll in range(100):
                    g.gb.memory[rb,ra:ra+3]=[0x3e,roll,0xc9]
                    n=roll
                    for row in rows:
                        n-=row[0]
                        if n<0:break
                    call_rom_routine(g,'SelectTreeMon',hl=address)
                    assert g.gb.register_file.F&16
                    assert (species_word(g,g.read('wTempWildMonSpecies')[0]),g.read('wCurPartyLevel')[0])==tuple(row[1:])
            bank,entry=g.symbol('TreeMonSet_City')
            saved_data=bytes(g.gb.memory[bank,entry:entry+10])
            g.gb.memory[bank,entry:entry+10]=[100,255,0,15,255,100,1,0,20,255]
            g.gb.memory[rb,ra:ra+3]=[0x3e,0,0xc9]
            call_rom_routine(g,'GetTreeMon.skip',hl=entry)
            assert g.gb.register_file.F&16
            assert species_word(g,g.read('wTempWildMonSpecies')[0])==1
            assert g.read('wCurPartyLevel')==b'\x14'
            g.gb.memory[bank,entry:entry+10]=saved_data
        finally:g.gb.memory[rb,ra:ra+3]=saved


def test_contest_fallback_keeps_word_schema():
    old=bytes.fromhex(BASE['ContestFallback'])
    with Game() as g:
        bank,addr=g.symbol('ContestMons')
        offset=((len(bytes.fromhex(BASE['ContestMons'][0]))-1)//4)*5
        assert bytes(g.gb.memory[bank,addr+offset:addr+offset+5])==bytes([old[0],old[1],0,old[2],old[3]])
