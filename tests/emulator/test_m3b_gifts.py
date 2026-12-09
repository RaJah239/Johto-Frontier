"""Script word operands and ROM gift/trade source schemas."""
import pytest
from pathlib import Path
import json
from harness import Game, IS_DYNAMIC, HAS_MOVES, HAS_FIXTURES, live_species, species_word
from opening import reach_town
from test_battle import call_rom_routine

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_gifts_baseline.json').read_text())


def script_operand(g,raw):
    g.gb.memory[6,0x4000:0x4000+len(raw)]=raw
    g.write('wScriptBank',b'\x06')
    g.write('wScriptPos',b'\x00\x40')
    g.write('wScriptMode',b'\x01')
    g.write('wScriptRunning',b'\x01')
    g.write('wScriptFlags',b'\x01')
    g.write('wScriptStackSize',b'\x02')


def test_script_species_full_word_reserved_and_explicit_stop(town_state):
    with Game() as g:
        g.load_state(town_state)
        for value in [0,1,253,254,255,256,257,0x1ff,0xfffe,0xffff]:
            script_operand(g,[value&255,value>>8,0xaa])
            before=g.read('wIndexInfrastructure',803)
            call_rom_routine(g,'GetScriptSpecies',bc=0x1357,de=0x2468,hl=0x3333)
            valid=value in (0,1,253,0xfffe) or (HAS_FIXTURES and value in (254,255,256,257)) # installed fixture words
            assert bool(g.gb.register_file.F&16)!=valid,value
            # handle builds return the live byte bound to the word
            got=species_word(g,g.gb.register_file.A) if valid else g.gb.register_file.A
            assert got==(254 if value==0xfffe else value if valid else 0)
            assert g.read('wScriptPos')==b'\x02' and g.read('wScriptPos',2)==b'\x02\x40'
            assert g.gb.register_file.HL==0x3333
            assert (g.gb.register_file.B,g.gb.register_file.C,g.gb.register_file.D,g.gb.register_file.E)==(0x13,0x57,0x24,0x68)
            if not valid or not IS_DYNAMIC or value in (0,0xfffe):
                assert g.read('wIndexInfrastructure',803)==before
            if not valid:
                assert g.read('wScriptMode')==b'\x00'
                assert g.read('wScriptRunning')==b'\x00'
                assert g.read('wScriptStackSize')==b'\x00'


def test_script_encounter_name_and_query_record_alignment(town_state):
    with Game() as g:
        g.load_state(town_state)
        script_operand(g,[1,0,33,0xaa])
        call_rom_routine(g,'Script_loadwildmon')
        assert g.read('wTempWildMonSpecies')==bytes([live_species(g,1)])
        assert g.read('wCurPartyLevel')==b'\x21'
        assert g.read('wScriptPos',2)==b'\x03\x40'
        script_operand(g,[1,0,2,0xaa]) # species + string-buffer number
        call_rom_routine(g,'Script_getmonname')
        assert g.read('wScriptPos',2)==b'\x03\x40'
        assert g.read('wStringBuffer1',10)==bytes.fromhex(json.loads((Path(__file__).parent/'fixtures/m3a_baseline.json').read_text())['species'][0]['Name'])
        species=species_word(g,g.read('wPartySpecies')[0])
        script_operand(g,[species,0,0xaa])
        call_rom_routine(g,'Script_checkpoke')
        assert g.read('wScriptVar')==b'\x01'
        assert g.read('wScriptPos',2)==b'\x02\x40'


def test_trade_source_fields_and_word_attributes(town_state):
    old=bytes.fromhex(BASE['NPCTrades'])
    expected=bytes(v for n in range(0,len(old),32) for v in (old[n],old[n+1],0,old[n+2],0,*old[n+3:n+32]))
    with Game() as g:
        g.load_state(town_state)
        assert g.read('NPCTrades',len(expected))==expected
        for index in range(4):
            g.write('wJumptableIndex',bytes([index]))
            for field,offset in [(1,1),(3,2)]:
                call_rom_routine(g,'GetTradeSpecies',de=field,bc=0x1357)
                assert not g.gb.register_file.F&16
                assert species_word(g,g.gb.register_file.A)==old[index*32+offset]
                assert (g.gb.register_file.B,g.gb.register_file.C)==(0x13,0x57)
        bank,address=g.symbol('NPCTrades')
        g.gb.memory[bank,address+1:address+3]=[0xff,1]
        g.write('wJumptableIndex',b'\x00')
        call_rom_routine(g,'GetTradeSpecies',de=1)
        assert g.gb.register_file.F&16 and g.gb.register_file.A==0


def test_every_odd_egg_record_and_decoder_preserves_live_layout(town_state):
    old=bytes.fromhex(BASE['OddEggs'])
    size=BASE['party_length']
    expected=bytes(v for n in range(0,len(old),size) for v in (old[n],0,*old[n+1:n+size]))
    with Game() as g:
        g.load_state(town_state)
        assert g.read('OddEggs',len(expected))==expected
        assert g.read('OddEggProbabilities',28)==bytes.fromhex(BASE['OddEggProbabilities'])
        bank,address=g.symbol('OddEggs')
        for index in range(14):
            call_rom_routine(g,'DecodeOddEgg',hl=address+index*(size+1))
            assert not g.gb.register_file.F&16
            want=bytearray(old[index*size:index*size+size]);want[0]=live_species(g,want[0])
            assert g.read('wOddEgg',size)==bytes(want)
        before=g.read('wOddEgg',size)
        g.gb.memory[bank,address:address+2]=[0xff,1]
        call_rom_routine(g,'DecodeOddEgg',hl=address)
        assert g.gb.register_file.F&16
        assert g.read('wOddEgg',size)==before


def test_givepoke_optional_names_and_giveegg_consume_complete_records(town_state):
    with Game() as g:
        g.load_state(town_state)
        count=g.read('wPartyCount')[0]
        nickname=bytes.fromhex(json.loads((Path(__file__).parent/'fixtures/m3a_baseline.json').read_text())['species'][0]['Name'])+b'\x50'
        ot=g.read('wPlayerName',11)
        g.gb.memory[6,0x4100:0x410b]=nickname
        g.gb.memory[6,0x4120:0x412b]=ot
        script_operand(g,[2,0,20,7,1,0,0x41,0x20,0x41,0xaa])
        call_rom_routine(g,'Script_givepoke',ie=1 if HAS_MOVES else 0)
        assert g.read('wPartyCount')[0]==count+1
        assert species_word(g,g.read('wPartySpecies',count+1)[count])==2
        assert g.read('wScriptPos',2)==b'\x09\x40'
        assert g.read('wPartyMon'+str(count+1)+'Item')==b'\x07'
        assert species_word(g,g.read('wPartyMon'+str(count+1)+'Species')[0])==2
        assert g.read('wPartyMonNicknames',(count+1)*11)[count*11:(count+1)*11]==nickname
        script_operand(g,[3,0,5,0xaa])
        call_rom_routine(g,'Script_giveegg',ie=1 if HAS_MOVES else 0)
        assert g.read('wPartyCount')[0]==count+2
        assert g.read('wPartySpecies',count+2)[count+1]==254
        assert species_word(g,g.read('wPartyMon'+str(count+2)+'Species')[0])==3
        assert g.read('wScriptPos',2)==b'\x03\x40'
        script_operand(g,[0xff,1,20,0,0,0xaa])
        before=g.read('wPartyCount')
        call_rom_routine(g,'Script_givepoke',ie=1 if HAS_MOVES else 0)
        assert g.read('wPartyCount')==before
        assert g.read('wScriptMode')==b'\x00'


def test_script_macros_emit_word_species_and_byte_other_fields(tmp_path):
    import subprocess
    from harness import ROOT
    source=tmp_path/'species_scripts.asm'
    source.write_text('''SECTION "Script Word Fixture", ROM0
	checkpoke $0101
	checkpokelevel $00ff, 50
	givepoke $0100, 20, 7, FALSE
	givepoke $0101, 30, 1, TRUE, $1234, $5678
	giveegg $0102, 1
	getmonname 1, $0101
	pokepic EGG
	pokepic $00fe
	loadwildmon $0101, 50
	cry EGG
''')
    obj=tmp_path/'scripts.o';rom=tmp_path/'scripts.gb'
    subprocess.run(['rgbasm','-P','includes.asm','-o',str(obj),str(source)],cwd=ROOT,check=True,capture_output=True)
    subprocess.run(['rgblink','-o',str(rom),str(obj)],cwd=ROOT,check=True,capture_output=True)
    expected=bytes.fromhex('2c0101 2dff0032 2e0001140700 2e01011e010134127856 2f020101 41010101 57feff 57fe00 5e010132 85feff')
    assert rom.read_bytes()[:len(expected)]==expected


def test_actual_trade_replaces_selected_mon_with_unchanged_offer_fields(town_state):
    old=bytes.fromhex(BASE['NPCTrades'])
    with Game() as g:
        g.load_state(town_state)
        count=g.read('wPartyCount')[0]
        for index in range(4):
            row=old[index*32:index*32+32]
            g.write('wJumptableIndex',bytes([index]))
            g.write('wCurPartyMon',b'\x00')
            give=live_species(g,row[1])
            g.write('wCurPartySpecies',bytes([give]))
            g.write('wPartyMon1Species',bytes([give]))
            members=bytearray(g.read('wPartySpecies',count+1));members[0]=give
            g.write('wPartySpecies',members)
            call_rom_routine(g,'DoNPCTrade')
            assert g.read('wPartyCount')[0]==count
            assert species_word(g,g.read('wPartySpecies',count)[count-1])==row[2]
            assert g.read('wPartyMon'+str(count)+'Item')[0]==row[16]
            assert g.read('wPartyMonNicknames',count*11)[(count-1)*11:count*11]==row[3:14]


@pytest.fixture(scope="module")
def town_state():
    with Game() as snapshot:
        reach_town(snapshot)
        return snapshot.save_state()
