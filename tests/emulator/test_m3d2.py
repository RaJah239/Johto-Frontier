"""Independent word-record oracle. No runtime handle or production save writer."""
import random
import json
from pathlib import Path
import pytest
from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

def checksum(record):
    return (127 + sum((i+1)*v for i,v in enumerate(record[:30]))
            + sum((i+32)*(v & 127) for i,v in enumerate(record[30:47]))) & 65535

def seal(record):
    r=bytearray(record)
    value=checksum(r)
    for i in range(17):
        r[30+i]=(r[30+i]&127) | (((value>>(15-i))&1)<<7 if i<16 else 0)
    return r

def pack(template, indexes, egg):
    r=bytearray(template[:47])
    r[0]=indexes[0]&255
    r[2:6]=bytes(v&255 for v in indexes[1:])
    r[18]=(indexes[1]>>8)|((indexes[2]>>8)<<4)
    r[19]=(indexes[3]>>8)|((indexes[4]>>8)<<4)
    r[29]=(indexes[0]>>8)|(egg<<4)
    escapes={127:70,80:71,0:72}
    r[30:47]=bytes(escapes.get(v,v&127) for v in r[30:47])
    return seal(r)

def raw(seed=1):
    r=bytearray(random.Random(seed).randbytes(47))
    r[30:47]=bytes([0,80,127,128,129,197,201,255,224,225,226,227,228,229,230,231,232])
    return r

def staging(r, ids=(1,0,1,255,253),egg=0):
    result=bytearray(r)+b''.join(v.to_bytes(2,'little') for v in ids)+bytes([egg])
    result[29]=254 if egg else ids[0]&255
    return result

@pytest.fixture(scope='module')
def town():
    with Game() as g:
        reach_town(g)
        return g.save_state()

@pytest.fixture
def game(town):
    with Game() as g:
        g.load_state(town)
        yield g

def invoke(g, name, data, *, bank=5, address=0xD4A7,ie=0):
    gb=g.gb
    gb.memory[0xFF70]=bank
    gb.memory[address-1:address+len(data)+1]=bytes([0x69])+bytes(data)+bytes([0x96])
    target,pc=g.symbol(name)
    gb.memory[0,0x100:0x107]=[0xF3,0xDF,target,pc&255,pc>>8,0x18,0xFE]
    gb.memory[0xFFFF]=ie
    gb.memory[0xFF0F]=0
    gb.memory[0xFF70]=bank
    gb.memory[0x2000]=0x41
    gb.memory[g.symbol('hROMBank')[1]]=0x41
    r=gb.register_file
    gb.memory[0xC080:0xC0F0]=bytes([0xCD])*112
    r.PC,r.SP=0x100,0xC0F0
    r.B,r.C,r.D,r.E,r.HL=0x13,0x57,0x24,0x68,address
    for frames in range(1,21):
        gb.tick(1,False)
        if r.PC==0x105:
            break
    else:
        pytest.fail('codec exceeded 20 frames')
    assert (r.B,r.C,r.D,r.E,r.HL,r.SP)==(0x13,0x57,0x24,0x68,address,0xC0F0)
    assert gb.memory[0xFF70]&7==bank
    assert gb.memory[0xFFFF]==ie
    assert gb.memory[g.symbol('hROMBank')[1]]==0x41
    assert gb.memory[0x4000]==gb.memory[0x41,0x4000]
    watermark=bytes(gb.memory[0xC080:0xC0F0])
    assert watermark[:48]==bytes([0xCD])*48
    g.codec_depth=112-next(i for i,v in enumerate(watermark) if v!=0xCD)
    assert (gb.memory[address-1],gb.memory[address+len(data)])==(0x69,0x96)
    return bytes(gb.memory[address:address+len(data)]),r.A,bool(r.F&16)

def cycle(g, ids,egg=0,seed=1):
    data=staging(raw(seed),ids,egg)
    expected=pack(data,ids,egg)
    encoded,status,carry=invoke(g,'PackedPC_Encode',data)
    assert (status,carry)==(0,False)
    assert encoded[:47]==expected
    assert encoded[47:]==data[47:]
    decoded,status,carry=invoke(g,'PackedPC_Decode',encoded)
    assert (status,carry)==(0,False)
    canonical=bytearray(data)
    canonical[0]=ids[0]&255
    canonical[2:6]=bytes(v&255 for v in ids[1:])
    canonical[18:20]=bytes(2)
    canonical[29]=254 if egg else ids[0]&255
    assert decoded==canonical
    again,status,carry=invoke(g,'PackedPC_Encode',decoded)
    assert (status,carry)==(0,False)
    assert again==encoded

def test_all_existing_species_and_moves(game):
    for n in range(1,254):
        cycle(game,(n,n,254-n,n,0),n&1,n)

@pytest.mark.parametrize('species',[1,253,254,255,256,257,511,512])
@pytest.mark.parametrize('egg',[0,1])
def test_high_words(game,species,egg):
    cycle(game,(species,255,256,257,4095),egg,species)

def test_every_high_nibble_and_pp_up_pattern(game):
    for n in range(256):
        data=raw(n)
        data[6:18]=bytes([n])*12
        data[20:29]=bytes([n])*9
        ids=(1+(n*2)%512, n*16,4095-n,n,256+n)
        encoded,status,carry=invoke(game,'PackedPC_Encode',staging(data,ids,n&1))
        assert not carry and status==0
        assert encoded[:47]==pack(data,ids,n&1)
        decoded,status,carry=invoke(game,'PackedPC_Decode',encoded)
        assert not carry and decoded[23]==n
        assert decoded[6:18]==data[6:18]
        assert decoded[20:29]==data[20:29]
        assert decoded[30:47]==data[30:47]

@pytest.mark.parametrize('position,value',[(0,0),(0,513),(0,4095),(0,0xFFFE),(0,0xFFFF),
                                           (1,4096),(2,0xFFFF),(3,0xFFFE),(4,65535)])
def test_bad_indexes_atomic(game,position,value):
    ids=[1,0,0,0,0]; ids[position]=value
    data=staging(raw(),ids)
    result,status,carry=invoke(game,'PackedPC_Encode',data)
    assert carry and status==2 and result==data

@pytest.mark.parametrize('egg',[2,16,254,255])
def test_bad_egg_atomic(game,egg):
    data=staging(raw(),egg=egg)
    result,status,carry=invoke(game,'PackedPC_Encode',data)
    assert carry and status==3 and result==data

def test_character_domain_exhaustive(game):
    for char in range(256):
        data=staging(raw())
        data[30]=char
        result,status,carry=invoke(game,'PackedPC_Encode',data)
        valid=char in (0,80,127) or char>=128 and char not in (198,199,200)
        assert carry != valid
        if valid:
            assert result[:47]==pack(data,(1,0,1,255,253),0)
        else:
            assert status==4 and result==data

def test_corrupt_each_wire_bit_atomic(game):
    data=staging(raw(),(512,4095,256,257,511),1)
    data[:47]=pack(data,(512,4095,256,257,511),1)
    for bit in range(47*8):
        bad=data.copy(); bad[bit//8]^=1<<(bit%8)
        result,status,carry=invoke(game,'PackedPC_Decode',bad)
        assert carry and status==5 and result==bad,bit

@pytest.mark.parametrize('species,tag',[(0,0),(513,2),(1,0x20),(1,0x80),(1,0xFF)])
def test_checksum_valid_invalid_structure(game,species,tag):
    data=staging(raw())
    data[:47]=pack(data,(1,0,0,0,0),0)
    data[0]=species&255
    data[29]=tag
    data[:47]=seal(data[:47])
    result,status,carry=invoke(game,'PackedPC_Decode',data)
    assert carry and status in (2,6) and result==data

@pytest.mark.parametrize('bank',range(1,8))
@pytest.mark.parametrize('ie',[0,31])
def test_banks_interrupts_and_stack(game,bank,ie):
    data=staging(raw(),(512,4095,1,257,0),1)
    result,status,carry=invoke(game,'PackedPC_Encode',data,bank=bank,address=0xD900,ie=ie)
    assert not carry and result[:47]==pack(data,(512,4095,1,257,0),1)

@pytest.mark.parametrize('address',[0xDFC6,0xDFC7,0xDFE0])
def test_window_boundary(game,address):
    data=staging(raw())
    # Invalid starts still reside in addressable RAM for the atomicity probe.
    result,status,carry=invoke(game,'PackedPC_Encode',data,address=address)
    assert carry==(address!=0xDFC6)
    if carry: assert status==1 and result==data

def test_frozen_design_vector(game):
    v=json.loads((Path(__file__).parent/'fixtures/m3d2_codec.json').read_text())
    data=staging(bytes.fromhex(v['raw']),v['indexes'],v['egg'])
    expected=bytes.fromhex(v['wire'])
    assert pack(data,v['indexes'],v['egg'])==expected
    assert checksum(expected)==v['checksum']
    result,status,carry=invoke(game,'PackedPC_Encode',data)
    assert (status,carry)==(0,False) and result[:47]==expected
    assert game.codec_depth<=64
    print('codec stack watermark including newfarcall',game.codec_depth)

def test_codec_is_only_reached_through_the_storage_adapters_and_stays_interrupt_safe():
    from pathlib import Path
    root=Path(__file__).resolve().parents[2]
    for path in [*root.glob('engine/**/*.asm'),*root.glob('home/**/*.asm')]:
        if path.name=='packed_codec.asm' or (path.parent.name=='pc' and path.name.startswith('storage_')):
            continue
        # The production adapter in engine/pc owns every codec call.
        assert 'PackedPC_' not in path.read_text(), path
    release=(root/'johtofrontier.sym').read_text()
    for symbol in ('StorageCRC32', 'StorageCOWPutRecord', 'StorageCaptureGame',
                   'StorageCaptureFactorySnapshot', 'StorageProdLoad',
                   'StorageProdSaveFull', 'StorageProdWriteRecord'):
        assert symbol in release, symbol
    for legacy in ('ChecksumBufferMon', 'EncodeBufferMon', 'DecodeBufferMon',
                   'VerifyChecksum', 'SaveBackupData'):
        assert ' '+legacy+'\n' not in release, legacy
    text=(root/'engine/pc/packed_codec.asm').read_text()
    for line in text.splitlines():
        instruction=line.split(';')[0].strip().lower()
        assert instruction not in ('di','ei','reti')

@pytest.mark.parametrize('egg,tag',[(0,2),(1,1),(1,255)])
def test_divergent_list_tag_atomic(game,egg,tag):
    data=staging(raw(),egg=egg)
    data[29]=tag
    result,status,carry=invoke(game,'PackedPC_Encode',data)
    assert carry and status==7 and result==data

def test_interrupts_can_run_and_translation_state_is_untouched(game):
    g=game; gb=g.gb; address=0xD4A7
    data=staging(raw(),(512,4095,257,256,0),1)
    gb.memory[5,address:address+58]=data
    sentinel=bytes((i*17+3)&255 for i in range(803))
    gb.memory[3,0xD300:0xD623]=sentinel
    target,pc=g.symbol('PackedPC_Encode')
    # EI; newfarcall; DI; JR self. Private ISR preserves AF/HL, counts entries.
    gb.memory[0,0x100:0x108]=[0xFB,0xDF,target,pc&255,pc>>8,0xF3,0x18,0xFE]
    gb.memory[0,0x40:0x43]=[0xC3,0x20,1]
    gb.memory[0,0x120:0x12A]=[0xF5,0xE5,0x21,0,0xC1,0x34,0xE1,0xF1,0xD9,0]
    gb.memory[0xC100]=0
    gb.memory[0xFF70]=5
    gb.memory[0x2000]=0x41
    gb.memory[g.symbol('hROMBank')[1]]=0x41
    gb.memory[0xFFFF]=1; gb.memory[0xFF0F]=1
    r=gb.register_file
    r.PC,r.SP,r.HL=0x100,0xC0F0,address
    for _ in range(20):
        gb.tick(1,False)
        if r.PC==0x106: break
    else: pytest.fail('interrupt probe timeout')
    assert gb.memory[0xC100]>0
    assert r.SP==0xC0F0 and r.HL==address and not r.F&16
    assert bytes(gb.memory[5,address:address+47])==pack(data,(512,4095,257,256,0),1)
    assert bytes(gb.memory[3,0xD300:0xD623])==sentinel

def test_legacy_pc_healing_is_independent_of_padding(game):
    g=game
    outputs=[]
    for padding in (bytes(2),b'\xab\xcd'):
        call_rom_routine(g,'CopyBetweenPartyAndTemp',bc=0x0101)
        g.write('wBufferMonPadding',padding)
        g.write('wBufferMonPP',bytes([0xC1])*4)
        g.write('wBufferMonStatus',b'\xff')
        g.write('wBufferMonHP',bytes(2))
        call_rom_routine(g,'EncodeBufferMonLayout')
        call_rom_routine(g,'DecodeBufferMonLayout')
        assert not g.gb.register_file.F&16
        assert g.read('wBufferMonStatus')==b'\x00'
        assert g.read('wBufferMonHP',2)==g.read('wBufferMonMaxHP',2)
        assert g.read('wBufferMonPadding',2)==padding
        result=bytearray(g.read('wBufferMon',48))
        result[18:20]=bytes(2)
        outputs.append(result)
    assert outputs[0]==outputs[1]

def test_capture_and_deposit_padding_writers(town,monkeypatch):
    import test_battle as battle
    observations=[]
    class WatchedGame(Game):
        def __init__(self):
            super().__init__()
            def encoded(_):
                species=self.read('wBufferMonSpecies')[0]
                tag=self.read('wBufferMonAltSpecies')[0]
                padding=self.read('wBufferMonPadding',2)
                observations.append((species,tag,padding))
            self.gb.hook_register(*self.symbol('EncodeBufferMonLayout'),encoded,None)
    monkeypatch.setattr(battle,'Game',WatchedGame)
    battle.test_full_party_capture_stores_mon_in_pc(town)
    assert observations
    assert all(tag==species and padding==bytes(2)
               for species,tag,padding in observations)

def test_trade_constructor_clears_padding(town,monkeypatch):
    import test_m3b_gifts as gifts
    original=gifts.call_rom_routine
    observations=[]
    def watched(g,name,**kwargs):
        if name=='DoNPCTrade':
            count=g.read('wPartyCount')[0]
            g.write('wPartyMon'+str(count)+'Padding',b'\xab\xcd')
        original(g,name,**kwargs)
        if name=='DoNPCTrade':
            value=g.read('wPartyMon'+str(count)+'Padding',2)
            observations.append(value)
            assert value==bytes(2)
    monkeypatch.setattr(gifts,'call_rom_routine',watched)
    gifts.test_actual_trade_replaces_selected_mon_with_unchanged_offer_fields(town)
    assert len(observations)==4

def test_contest_hidden_egg_and_hatch_step_preserve_padding(game):
    g=game
    g.write('wPartyCount',b'\x02')
    g.write('wPartySpecies',bytes([1,254,255,0,0,0,255]))
    for n in (1,2):
        g.write('wPartyMon'+str(n)+'Species',b'\x01')
        g.write('wPartyMon'+str(n)+'Padding',b'\xab\xcd')
        g.write('wPartyMon'+str(n)+'HP',b'\x00\x10')
    g.write('wPartyMon2Happiness',b'\x02')
    call_rom_routine(g,'ContestDropOffMons')
    assert g.read('wPartyCount')==b'\x01'
    assert g.read('wBugContestSecondPartySpecies')==b'\xfe'
    call_rom_routine(g,'ContestReturnMons')
    assert g.read('wPartyCount')==b'\x02'
    assert g.read('wPartySpecies',3)==bytes([1,254,255])
    call_rom_routine(g,'DoEggStep')
    assert g.read('wPartyMon2Happiness')==b'\x01'
    assert all(g.read('wPartyMon'+str(n)+'Padding',2)==b'\xab\xcd' for n in (1,2))


def test_checksum_running_sum_oracle_boundaries_and_weights(game):
    """Verify PackedPC_Checksum directly against the independent host oracle across
    all 47 byte positions/weights, bit-7 text masking, overflow/wraparound and random records."""
    g = game
    gb = g.gb
    bank, pc = g.symbol('PackedPC_Checksum')
    address = 0xD4A7

    def run_checksum(rec):
        assert len(rec) == 47
        gb.memory[0xFF70] = 5
        gb.memory[address - 1:address + 48] = bytes([0x69]) + bytes(rec) + bytes([0x96])
        gb.memory[0, 0x100:0x107] = [0xF3, 0xDF, bank, pc & 255, pc >> 8, 0x18, 0xFE]
        gb.memory[0xFFFF] = 0
        gb.memory[0xFF0F] = 0
        gb.memory[0x2000] = 0x41
        gb.memory[g.symbol('hROMBank')[1]] = 0x41
        r = gb.register_file
        r.PC, r.SP, r.HL = 0x100, 0xC0F0, address
        for _ in range(10):
            gb.tick(1, False)
            if r.PC == 0x105:
                break
        else:
            pytest.fail('PackedPC_Checksum exceeded 10 frames')
        assert r.HL == address and r.SP == 0xC0F0
        assert bytes(gb.memory[address:address + 47]) == bytes(rec)
        assert (gb.memory[address - 1], gb.memory[address + 47]) == (0x69, 0x96)
        return (r.D << 8) | r.E

    vectors = [
        bytes(47),
        bytes([0xFF] * 47),
        bytes([0x7F] * 47),
        bytes([0x80] * 47),
        bytes([0x55 if i % 2 == 0 else 0xAA for i in range(47)]),
        bytes(range(47)),
        bytes(255 - i for i in range(47)),
    ]
    # Single-byte impulses at every position 0..46 to verify every weight (1..30, 32..48) and bit-7 mask
    for i in range(47):
        for val in (0x01, 0x7F, 0x80, 0xFF):
            buf = bytearray(47)
            buf[i] = val
            vectors.append(bytes(buf))
    # 16-bit wraparound boundary cases (sum near 0xFFFF / 0x0000 / 0x0001)
    # 255 * (1+..+30) = 118575 = 0x1CF2F; adjust byte 0 (weight 1) to hit exact boundaries
    base = bytearray([0xFF] * 30 + [0x00] * 17)
    base_sum = checksum(base)
    for target in (0xFFFE, 0xFFFF, 0x0000, 0x0001, 0x0002):
        delta = (target - base_sum) & 0xFFFF
        if delta <= 0xFF:
            buf = bytearray(base)
            buf[0] = (buf[0] + delta) & 0xFF
            vectors.append(bytes(buf))
    rng = random.Random(20261210)
    for _ in range(64):
        vectors.append(bytes(rng.randrange(256) for _ in range(47)))

    for rec in vectors:
        assert run_checksum(rec) == checksum(rec), rec.hex()
