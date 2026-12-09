"""Evolution word targets and byte learnsets, including breeding consumers."""
import pytest
from pathlib import Path
import json
from harness import Game, live_species, species_word, HAS_FIXTURES, HAS_MOVES
from opening import reach_town
from test_battle import call_rom_routine

BASE=json.loads((Path(__file__).parent/'fixtures/m3b_evos_baseline.json').read_text())


def wordify_learnset(raw,skip):
    """Baseline (e2c61bd37) learnsets are level,move byte pairs; M5b stores the
    move as a word. Evolutions and the terminators are unchanged."""
    out=bytearray(raw[:skip]);i=skip
    while raw[i]:
        out+=bytes([raw[i],raw[i+1],0]);i+=2
    out.append(0)
    assert i+1==len(raw),'baseline record must end at its terminator'
    return bytes(out)


def test_all_evolution_targets_and_learnsets_and_skips(town_state):
    with Game() as g:
        g.load_state(town_state)
        bank,base=g.symbol('EvosAttacksPointers')
        for i,spec in enumerate(BASE):
            if (HAS_FIXTURES or HAS_MOVES) and i+1==8:
                continue  # the fixture builds replace record 8 (extended evolutions)
            data=bytes(g.gb.memory[bank,base+i*2:base+i*2+2])
            address=int.from_bytes(data,'little')
            expected=wordify_learnset(bytes.fromhex(spec['data']),spec['skip'])
            assert bytes(g.gb.memory[bank,address:address+len(expected)])==expected,i+1
            call_rom_routine(g,'SkipSpeciesEvolutions',a=bank,hl=address,bc=0x1357,de=0x2468,wram_bank=5)
            assert g.gb.register_file.HL==address+spec['skip']
            assert (g.gb.register_file.B,g.gb.register_file.C,g.gb.register_file.D,g.gb.register_file.E)==(0x13,0x57,0x24,0x68)
            assert g.gb.memory[0xFF70]&7==5


def test_method_boundary_skips_zero_parameters_and_high_word_payloads(town_state):
    with Game() as g:
        g.load_state(town_state)
        # level 0 -> 0100; item ff -> 01ff; happiness 0 -> 0101;
        # stat method with extra zero comparison; then sentinel + byte learnset.
        raw=[1,0,0,1,2,255,255,1,4,0,1,1,5,20,0,254,1,0,1,42,0]
        g.gb.memory[6,0x4000:0x4000+len(raw)]=raw
        call_rom_routine(g,'SkipSpeciesEvolutions',a=6,hl=0x4000)
        assert g.gb.register_file.HL==0x4012
        assert g.gb.memory[6,g.gb.register_file.HL]==1


def test_level_evolution_threshold_and_target_word(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wCurPartyMon',b'\x00')
        g.write('wEvolutionOldSpecies',bytes([live_species(g,1)]))
        g.write('wPartyMon1Species',bytes([live_species(g,1)]))
        g.write('wPartyMon1Item',b'\x00')
        g.write('wForceEvolution',b'\x00')
        g.write('wLinkMode',b'\x00')
        for level,eligible in [(35,False),(36,True)]:
            g.write('wPartyMon1Level',bytes([level]))
            call_rom_routine(g,'CheckHowToEvolve')
            assert bool(g.gb.register_file.F&0x80)!=eligible
            if eligible:assert g.gb.register_file.A==2  # low byte of the target word, not a handle


def test_preevolution_breeding_lookup_and_no_high_byte_alias(town_state):
    with Game() as g:
        g.load_state(town_state)
        g.write('wCurPartySpecies',bytes([live_species(g,2)]))
        call_rom_routine(g,'GetPreEvolution')
        assert g.gb.register_file.F&16
        assert species_word(g,g.read('wCurPartySpecies')[0])==1
        bank,address=g.symbol('QuilavaEvosAttacks')
        old=bytes(g.gb.memory[bank,address+2:address+4])
        g.gb.memory[bank,address+2:address+4]=[2,1]
        try:
            g.write('wCurPartySpecies',bytes([live_species(g,2)]))
            call_rom_routine(g,'GetPreEvolution')
            assert not g.gb.register_file.F&16
            assert species_word(g,g.read('wCurPartySpecies')[0])==2
        finally:g.gb.memory[bank,address+2:address+4]=old


def test_breeding_levelup_inheritance_walks_word_evolutions(town_state):
    with Game() as g:
        g.load_state(town_state)
        one=bytes([live_species(g,1)])
        g.write('wEggMonSpecies',one)
        g.write('wBreedMon1Species',one)
        g.write('wBreedMon2Species',one)
        g.write('wBreedMotherOrNonDitto',b'\x00')
        g.write('wBreedMon1Moves',b'\xde\x00\x00\x00')
        g.write('wBreedMon2Moves',b'\xde\x00\x00\x00')
        bank,address=g.symbol('EggMovePointers')
        old=bytes(g.gb.memory[bank,address:address+2])
        # Force the level-up inheritance branch rather than the egg-move branch.
        g.gb.memory[bank,address:address+2]=[0,0x7f]
        g.gb.memory[bank,0x7f00]=255
        g.hook('SkipSpeciesEvolutions')
        try:
            call_rom_routine(g,'GetEggMove',de=g.symbol('wBreedMon2Moves')[1])
            assert g.gb.register_file.F&16
            assert 'SkipSpeciesEvolutions' in g.hits
            assert g.read('wBreedMon1Moves')==b'\xde'
            assert g.read('wBreedMon2Moves')==b'\xde'
        finally:g.gb.memory[bank,address:address+2]=old


@pytest.fixture(scope="module")
def town_state():
    with Game() as snapshot:
        reach_town(snapshot)
        return snapshot.save_state()
