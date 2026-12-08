"""Grass/surf M3b schema and live adapter checks against approved M3a."""
import json
from pathlib import Path
import pytest
from harness import Game, IS_DYNAMIC, species_word
from opening import reach_town
from test_battle import call_rom_routine

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_wild_baseline.json').read_text())

@pytest.mark.parametrize('label', list(BASE))
def test_every_encounter_slot_preserves_map_rates_levels_and_species(label):
    spec=BASE[label]
    expected=bytearray()
    for row in spec['rows']:
        old=bytes.fromhex(row)
        expected.extend(old[:spec['header']])
        for n in range(spec['header'],len(old),2):
            expected.extend((old[n],old[n+1],0))
    expected.append(255)
    with Game() as g:
        assert g.read(label,len(expected))==expected


def test_static_bridge_word_validation_and_no_allocations(town_state):
    with Game() as g:
        g.load_state(town_state)
        before=g.read('wIndexInfrastructure',803)
        for index in [0,1,253,254,255,256,257,0x1ff,0xfffd,0xfffe,0xffff]:
            call_rom_routine(g,'GetStaticSpeciesID',hl=index)
            failed=bool(g.gb.register_file.F&16)
            if index in (0,1,253,0xfffe):
                assert not failed
                assert g.gb.register_file.A==(254 if index==0xfffe else index)
            else:
                assert failed and g.gb.register_file.A==0
        assert g.read('wIndexInfrastructure',803)==before


def test_area_slot_scanner_does_not_alias_high_byte_or_scan_payload_ff(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wCurSpecies',b'\x01')
        # Species word, next level, species word, next level.
        g.gb.memory[6,0x4000:0x4006]=[1,1,255,255,1,1]
        call_rom_routine(g,'FarFindCurSpeciesInSlots',a=6,hl=0x4000,bc=2)
        assert g.gb.register_file.A==1
        g.gb.memory[6,0x4003:0x4005]=[1,0]
        call_rom_routine(g,'FarFindCurSpeciesInSlots',a=6,hl=0x4000,bc=2)
        assert g.gb.register_file.A==0


def test_encounter_probability_boundaries_preserve_distribution():
    with Game() as g:
        for label,count in [('GrassMonProbTable',7),('WaterMonProbTable',3)]:
            raw=g.read(label,count*2)
            slots=[next(raw[i+1]//3 for i in range(0,len(raw),2) if value<=raw[i]) for value in range(1,101)]
            assert [slots.count(i) for i in range(count)]==([16,17,16,17,17,16,1] if count==7 else [34,33,33])


def test_all_fishing_rod_rows_and_time_records():
    spec=json.loads((Path(__file__).parent/'fixtures/m3b_fish_baseline.json').read_text())
    with Game() as g:
        for label,hexdata in spec['rods'].items():
            old=bytes.fromhex(hexdata)
            expected=bytes(v for n in range(0,len(old),3) for v in (old[n],old[n+1],0,old[n+2]))
            assert g.read(label,len(expected))==expected,label
        old=bytes.fromhex(spec['time'])
        expected=bytes(v for n in range(0,len(old),2) for v in (old[n],0,old[n+1]))
        assert g.read('TimeFishGroups',len(expected))==expected


def fish_word(g):
    # Fish returns a live handle on handle builds; compare the stable word.
    d=g.gb.register_file.D
    return species_word(g,d) if d and IS_DYNAMIC else d


def test_fishing_runtime_decodes_word_species_and_level(town_state):
    with Game() as g:
        g.load_state(town_state)
        bank,address=g.symbol('Random')
        saved=bytes(g.gb.memory[bank,address:address+3])
        g.gb.memory[bank,address:address+3]=[0x3e,0,0xc9]
        try:
            for rod in range(3):
                call_rom_routine(g,'Fish',de=(1<<8)|rod)
                # First row of Shore rods, unchanged from the frozen fixture.
                label=('FishGroups.Shore_Old','FishGroups.Shore_Good','FishGroups.Shore_Super')[rod]
                old=json.loads((Path(__file__).parent/'fixtures/m3b_fish_baseline.json').read_text())
                row=bytes.fromhex(old['rods'][label])[:3]
                assert (fish_word(g),g.gb.register_file.E)==(row[1],row[2])
        finally:
            g.gb.memory[bank,address:address+3]=saved


@pytest.fixture(scope="module")
def town_state():
    with Game() as snapshot:
        reach_town(snapshot)
        return snapshot.save_state()


def test_time_fishing_day_night_and_evening_use_word_rows(town_state):
    spec=json.loads((Path(__file__).parent/'fixtures/m3b_fish_baseline.json').read_text())
    old=bytes.fromhex(spec['rods']['FishGroups.Shore_Good'])
    rows=[old[n:n+3] for n in range(0,len(old),3)]
    idx=next(i for i,r in enumerate(rows) if r[1]==0)
    roll=(rows[idx-1][0]+1) if idx else 0
    row=rows[idx];time=bytes.fromhex(spec['time'])[row[2]*4:row[2]*4+4]
    with Game() as g:
        g.load_state(town_state)
        bank,addr=g.symbol('PartyHasSuctionCups');saved=bytes(g.gb.memory[bank,addr:addr+2])
        rb,ra=g.symbol('Random');random_saved=bytes(g.gb.memory[rb,ra:ra+3])
        g.gb.memory[bank,addr:addr+2]=[0x37,0xc9]
        g.gb.memory[rb,ra:ra+3]=[0x3e,roll,0xc9]
        try:
            for tod,offset in [(0,0),(2,2),(3,2)]:
                g.write('wTimeOfDay',bytes([tod]))
                call_rom_routine(g,'Fish',de=(1<<8)|1)
                assert (fish_word(g),g.gb.register_file.E)==tuple(time[offset:offset+2])
        finally:
            g.gb.memory[bank,addr:addr+2]=saved
            g.gb.memory[rb,ra:ra+3]=random_saved
