"""Scoped species GC. All dynamic calls use private PyBoy state."""
import pytest
from harness import HAS_FIXTURES, HAS_MOVES
from test_m2b import DOMAINS, p, state  # shared fixtures
from test_battle import call_rom_routine
from test_m3b_gifts import script_operand

MON = DOMAINS[0]
OWNERS = "Field PC Dex Battle Facility Link Hall Contest Mail OddEgg Capture Palette Tutorial Preview".split()
VISITS = (37, 61, 49, 61, 55, 59, 43, 36, 32, 32, 57, 33, 43, 35)
ACQUIRE = 'AcquireSpeciesHandle'
COLLECT = 'CollectSpeciesForOwner'
CHECK = 'CheckSpeciesBinding'


def roots(p, owner):
    bank, table = p.game.symbol('SpeciesOwnerPointers')
    mem = p.gb.memory
    offset = table + (owner - 1) * 2
    pos = int.from_bytes(mem[bank, offset:offset + 2], 'little')
    assert (bank, pos) == p.game.symbol('SpeciesRoots' + OWNERS[owner - 1])
    result = []
    for _ in range(64):
        b = mem[bank, pos]
        if b == 255:
            return result
        if b == 254:
            pos = p.game.symbol('SpeciesCommonRoots')[1]
            continue
        lo, hi, n, stride = mem[bank, pos + 1:pos + 5]
        for i in range(n):
            a = lo + 256 * hi + i * stride
            assert 0 <= b <= 7 and (0xD000 <= a < 0xE000 if b else 0xC100 <= a < 0xD000)
            assert b != 3 or 0xD100 <= a < 0xD291
            result.append((b, a))
        pos += 5
    pytest.fail('unterminated owner descriptors')


def fill(p, count=100):
    p.init()
    p.game.write('wPokemonIndexTableEntries',
                 b''.join(i.to_bytes(2, 'little') for i in range(1, count + 1)))
    p.game.write('wPokemonIndexTableUsedSlots', bytes([count]))


def saturate(p, owner):
    # Deliberately make even redundant list/struct copies and stale
    # scratch values distinct. This overestimates semantic liveness.
    fill(p)
    cells = roots(p, owner)
    assert len(cells) == len(set(cells))
    for i, cell in enumerate(cells, 1):
        p.gb.memory[cell] = i
    p.game.write('wPokemonIndexTableLockedEntries', bytes(range(62, 92)))
    p.game.write('wPokemonIndexTableLastAllocated', bytes(range(92, 100)))
    return cells


@pytest.mark.parametrize('owner', range(1, len(OWNERS) + 1), ids=OWNERS)
def test_adversarial_owner_bound_and_pending_allocation(p, owner):
    cells = saturate(p, owner)
    assert len(cells) + 30 + 8 + 1 <= 100
    h, _, failed = p.call(ACQUIRE, a=owner, hl=200)
    assert not failed and p.resolve(MON, h) == 200
    assert p.game.read('wPokemonIndexTableUsedSlots')[0] == len(cells) + 39
    for i in [*range(1, len(cells) + 1), *range(62, 100)]:
        assert p.resolve(MON, i) == i
    if owner in (2, 4):
        assert len(cells) == 61 and h == 100


def test_sole_roots_all_owners_and_raw_inventory(p):
    raw = {(b, a + i * s) for b, a, n, s in p.roots(MON) for i in range(n)}
    assert len(raw) == 153
    scoped = set()
    for owner in range(1, len(OWNERS) + 1):
        cells = roots(p, owner)
        assert len(cells) == VISITS[owner - 1]
        scoped.update(cells)
        assert set(cells) <= raw
        fill(p, 1)
        for cell in cells:
            p.gb.memory[cell] = 1
            assert not p.call(COLLECT, a=owner)[2]
            assert p.game.read('wPokemonIndexTableUsedSlots') == b'\x01', (owner, cell)
            p.gb.memory[cell] = 0
        assert not p.call(COLLECT, a=owner)[2]
        assert p.game.read('wPokemonIndexTableUsedSlots') == b'\x00'
    assert raw - scoped == {p.game.symbol('wPokeAnimSpeciesOrUnown')}


@pytest.mark.parametrize('name,owner,inactive', [
    ('wMSimSavedStruct', 4, 2), ('wMSimSavedPlayerMon', 4, 3),
    ('wAIProtectMon', 4, 1), ('wAISwitchedVs', 4, 2),
    ('wBillsPC_HeldIcon', 2, 3), ('wBillsPC_QuickIcon', 2, 1),
    ('wBufferMonAltSpecies', 2, 8), ('wDexGridCellMon', 3, 2),
    ('wBT_OTTempMon1Species', 5, 4), ('wBT_OTMon1Species', 4, 1),
    ('wLinkPlayerPartyMon6Species', 6, 2), ('wOTTrademonSpecies', 6, 3),
    ('wOddEggSpecies', 10, 1), ('wHallOfFameTempMon6Species', 7, 3),
    ('wOTPartyMon1Species', 4, 13), ('wTempMailSpecies', 9, 8),
    ('wDebugColorCurMon', 12, 2), ('wBugContestTempMon', 8, 2)])
def test_active_then_inactive_union(p, name, owner, inactive):
    fill(p, 1)
    p.game.write(name, b'\x01')
    assert not p.call(COLLECT, a=owner)[2]
    assert p.resolve(MON, 1) == 1
    assert not p.call(COLLECT, a=inactive)[2]
    assert p.call(CHECK, a=1, hl=1) == (0, 0, True)


def test_full_six_member_facility_transfer_and_dex_canaries(p):
    fill(p, 12)
    g = p.game
    base = g.symbol('wBT_OTMon1Species')[1]
    temp = g.symbol('wBT_OTTempMon1Species')[1]
    assert (base, temp) == (0xD10B, 0xC613)
    for i in range(6):
        p.gb.memory[3, base + 59 * i] = i + 1
        p.gb.memory[0, temp + 59 * i] = 7 + i
    before = bytes(p.gb.memory[3, 0xD100:0xD291])
    dex = bytes(p.gb.memory[3, 0xDBFC:0xDFFE])
    assert not p.call(COLLECT, a=5)[2]
    assert all(p.resolve(MON, i) == i for i in range(1, 13))
    assert bytes(p.gb.memory[3, 0xD100:0xD291]) == before
    assert bytes(p.gb.memory[3, 0xDBFC:0xDFFE]) == dex
    call_rom_routine(g, 'CopyBTTrainer_FromBT_OT_TowBT_OTTemp')
    assert g.read('wBT_OTTemp', 401) == before
    assert not p.call(COLLECT, a=5)[2]
    assert g.read('wPokemonIndexTableUsedSlots') == b'\x06'


def test_hidden_register_pin_and_stale_binding_after_reuse(p):
    fill(p, 1)
    assert not p.call('LockPokemonID', a=1, hl=29)[2]
    assert not p.call(COLLECT, a=4)[2]
    assert p.call(CHECK, a=1, hl=1) == (1, 1, False)
    assert not p.call('LockPokemonID', a=0, hl=29)[2]
    assert not p.call(COLLECT, a=4)[2]
    assert p.call(CHECK, a=1, hl=1) == (0, 0, True)
    assert p.call(ACQUIRE, a=4, hl=2)[0] == 1
    assert p.call(CHECK, a=1, hl=1) == (0, 0, True)
    assert p.call(CHECK, a=1, hl=2) == (1, 2, False)


def test_installed_membership_owner_and_interrupt_rejection(p):
    p.init()
    # The fixture species words (254..260, 331, 512) are installed in the
    # fixtures and development move builds: only the others are invalid there.
    fixtures = HAS_FIXTURES or HAS_MOVES
    for invalid in (0, 254, 255, 256, 257, 512, 513, 0xfffd, 0xfffe, 0xffff):
        if fixtures and invalid in (254, 255, 256, 257, 512):
            continue
        before = p.state()
        assert p.call(ACQUIRE, a=1, hl=invalid) == (0, 0, True)
        assert p.state() == before
    for bad in (0, 15, 255):
        before = p.state()
        for name in (ACQUIRE, COLLECT):
            assert p.call(name, a=bad, hl=1) == (0, 0, True)
            assert p.state() == before
    for name in (ACQUIRE, COLLECT, CHECK, 'PinSpeciesHandle', 'UnpinSpeciesHandle'):
        for ie in (1, 2, 4, 8, 16, 31):
            before = p.state()
            assert p.call(name, a=1, hl=1, ie=ie) == (0, 0, True)
            assert p.state() == before
    for n in range(1, 254):
        h, _, bad = p.call(ACQUIRE, a=1, hl=n)
        assert not bad and p.call(CHECK, a=h, hl=n) == (h, n, False)
    bank, t = p.game.symbol('SpeciesBaseDataTable')
    # Private extra run 254..257. Check the full binding against index 1.
    mem = p.gb.memory
    mem[bank, t + 6:t + 11] = [4, *mem[bank, t + 3:t + 6], 0]
    first = p.call(ACQUIRE, a=1, hl=1)[0]
    other = p.call(ACQUIRE, a=1, hl=257)[0]
    assert first and other and first != other
    assert p.call(CHECK, a=other, hl=1)[2]
    assert p.call(CHECK, a=other, hl=257) == (other, 257, False)
    # Extend to 513 so the wire ceiling rejects even a mapped 513.
    ptr = mem[bank, t + 3:t + 6]
    mem[bank, t + 6:t + 15] = [253, *ptr, 7, *ptr, 0]
    high, _, failed = p.call(ACQUIRE, a=1, hl=512)
    assert not failed and p.call(CHECK, a=high, hl=512) == (high, 512, False)
    assert p.call(ACQUIRE, a=1, hl=513) == (0, 0, True)
    for dest in ([0, 0, 0], [1, 0, 0], [1, 255, 127], [128, 0, 64]):
        mem[bank, t + 7:t + 10] = dest
        before = p.state()
        assert p.call(ACQUIRE, a=1, hl=254) == (0, 0, True)
        assert p.state() == before


def test_forced_exhaustion_and_reentrancy(p):
    fill(p)
    bank, pos = p.game.symbol('SpeciesRootsField')
    p.gb.memory[bank, pos:pos + 6] = [6, 0, 0xd0, 100, 1, 255]
    p.gb.memory[6, 0xd000:0xd064] = bytes(range(1, 101))
    before = p.game.read('wPokemonIndexTableEntries', 200)
    assert p.call(ACQUIRE, a=1, hl=200) == (0, 0, True)
    assert p.game.read('wPokemonIndexTableEntries', 200) == before
    # A script must stop before publishing a species or consuming the level.
    # Substitute a tiny owner-selecting thunk at the static lookup in this VM.
    g = p.game
    bank, static = g.symbol('GetStaticSpeciesID')
    api_bank, api = g.symbol(ACQUIRE)
    assert bank == api_bank
    p.gb.memory[bank, static:static + 5] = [0x3e, 1, 0xc3, api & 255, api >> 8]
    script_operand(g, [200, 0, 33, 0xaa])
    g.write('wTempWildMonSpecies', b'\x17')
    g.write('wCurPartyLevel', b'\x32')
    call_rom_routine(g, 'Script_loadwildmon')
    assert g.read('wScriptPos', 2) == b'\x02\x40'
    for field in ('wScriptRunning', 'wScriptStackSize', 'wScriptMode', 'wScriptVar'):
        assert g.read(field) == b'\x00'
    assert g.read('wTempWildMonSpecies') == b'\x17'
    assert g.read('wCurPartyLevel') == b'\x32'
    assert g.read('wPokemonIndexTableEntries', 200) == before
    p.game.write('wIndexCollectionGuard', b'\x05')
    before = p.state()
    for name in (COLLECT, ACQUIRE, CHECK, 'PinSpeciesHandle', 'UnpinSpeciesHandle'):
        assert p.call(name, a=1, hl=1) == (0, 0, True)
        assert p.state() == before


@pytest.mark.parametrize('caller,owner', [
    ('GetScriptSpecies', 1), ('Pokedex_SetSelectedIndex', 3),
    ('GetScriptSpecies', 4)])
@pytest.mark.parametrize('cold', [False, True], ids=['hit', 'force_gc'])
def test_caller_mask_duration_and_stack(p, caller, owner, cold):
    """Redirect just the ordinary word lookup in two real callers, in RAM-only tests."""
    saturate(p, owner)
    gb, g = p.gb, p.game
    mem, r = gb.memory, gb.register_file
    target = 200 if cold else 1
    if not cold:
        assert p.call(ACQUIRE, a=owner, hl=target)[0] == 1
    if caller == 'GetScriptSpecies':
        script_operand(g, [target, 0, 0xaa])
    bank, entry = g.symbol(caller)
    api_bank, api = g.symbol(ACQUIRE)
    static_bank, static = g.symbol('GetStaticSpeciesID')
    assert api_bank == static_bank
    offset = bytes(mem[bank, entry:entry + 32]).index(
        bytes([0xdf, static_bank, static & 255, static >> 8]))
    stub = 0x7d00
    mem[bank, entry + offset + 2:entry + offset + 4] = stub.to_bytes(2, 'little')
    # Save HL, save/zero IE, call, save AF in HL, restore IE, AF, HL.
    code = [0xe5, 0xf0, 0xff, 0xf5, 0xaf, 0xe0, 0xff,
            0x3e, owner, 0xcd, api & 255, api >> 8,
            0xf5, 0xe1, 0xf1, 0xe0, 0xff, 0xe5, 0xf1, 0xe1, 0xc9]
    mem[api_bank, stub:stub + len(code)] = code
    stamps = {}

    def stamp(label):
        assert label not in stamps
        stamps[label] = gb._cycles(), mem[0xffff]

    for label, addr in [('mask', stub + 7), ('restore', stub + 17),
                        ('gc', g.symbol('_PokemonTableGarbageCollection')[1]),
                        ('retry', g.symbol('_GetPokemonIDFromIndex.retry')[1])]:
        gb.hook_register(api_bank, addr, stamp, label)
    mem[0, 0x100:0x10a] = [0xf3, 0x3e, 31, 0xe0, 0xff, 0xcd,
                            entry & 255, entry >> 8, 0x18, 0xfe]
    mem[0x2000] = mem[g.symbol('hROMBank')[1]] = bank
    mem[0xff70] = 1
    mem[0xc000:0xc0ff] = bytes([0xa5]) * 255
    r.PC, r.SP, r.B, r.C = 0x100, 0xc0ff, 0, target
    gb.tick(3, False)
    assert (r.PC, r.SP, mem[0xffff], mem[0xff70] & 7) == (0x108, 0xc0ff, 31, 1)
    assert mem[g.symbol('hROMBank')[1]] == bank
    assert mem[0x4000] == mem[bank, 0x4000]
    handle = r.A
    assert not r.F & 16
    if caller == 'GetScriptSpecies':
        assert g.read('wScriptPos', 2) == b'\x02\x40'
    else:
        assert g.read('wTempSpecies') == bytes([handle])
    depth = 255 - next(i for i, v in enumerate(mem[0xc000:0xc0ff]) if v != 0xa5)
    elapsed = stamps['restore'][0] - stamps['mask'][0]
    gc = stamps['retry'][0] - stamps['gc'][0] if cold else 0
    print(caller, owner, target, elapsed, gc, depth, mem[0xff4d] & 128)
    assert set(stamps) == ({'mask', 'gc', 'retry', 'restore'} if cold else {'mask', 'restore'})
    assert all(ie == (31 if key == 'restore' else 0) for key, (_, ie) in stamps.items())
    assert 0 < depth <= 64
    assert 0 <= gc < elapsed < (140448 if cold else 8000)
    assert p.resolve(MON, handle) == target


def test_real_interrupt_rejects_valid_request(p):
    p.init()
    before = p.state()
    gb, mem = p.gb, p.gb.memory
    bank, api = p.game.symbol(ACQUIRE)
    # Trigger a real VBlank interrupt with valid owner and installed word.
    mem[0, 0x40:0x43] = [0xc3, 0x20, 1]
    code = [0xf5, 0xc5, 0xd5, 0xe5, 0x21, 1, 0, 0x3e, 1,
            0xdf, bank, api & 255, api >> 8, 0, 0xe1, 0xd1, 0xc1, 0xf1, 0xd9]
    mem[0, 0x120:0x120 + len(code)] = code
    results = []
    r = gb.register_file
    gb.hook_register(0, 0x12d, lambda _: results.append((r.A, r.HL, r.F & 16)), None)
    mem[0, 0x100:0x10b] = bytes.fromhex('f3 3e 01 e0 ff e0 0f fb 00 18 fe')
    mem[0xff70] = 5
    mem[0x2000] = mem[p.game.symbol('hROMBank')[1]] = 0x41
    r.PC, r.SP = 0x100, 0xc0f0
    gb.tick(2, False)
    assert results and set(results) == {(0, 0, 16)}
    assert r.SP == 0xc0f0 and p.state() == before
    assert mem[0xff70] & 7 == 5 and mem[0xffff] == 1
    assert mem[p.game.symbol('hROMBank')[1]] == 0x41


def test_tower_dialogue_does_not_overwrite_fifth_opponent(p):
    g, mem = p.game, p.gb.memory
    # Run the real intro and paired outcomes, skipping text rendering only.
    bank, render = g.symbol('PrintTextboxTextAt')
    mem[bank, render] = 0xc9
    fifth = g.symbol('wBT_OTMon1Exp')[1] + 4 * 59 + 1
    assert fifth == 0xd200
    mem[3, fifth] = 0xa5
    g.write('wBT_OTTrainerClass', b'\x01')
    g.write('wBT_OTName', b'\x01' * 10)
    before = bytes(mem[3, 0xd100:0xd291])
    for mode in (1, 2, 3):
        call_rom_routine(g, 'BattleTowerText', bc=mode)
        assert bytes(mem[3, 0xd100:0xd291]) == before
        if mode == 1:
            greeting = g.read('wBT_TrainerTextIndex')[0]
            assert greeting < 25
        assert g.read('wBT_TrainerTextIndex')[0] == greeting
        assert mem[0xff70] & 7 == 1


def test_ai_hidden_originals_across_real_save_collect_restore(p):
    fill(p)
    gb, g = p.gb, p.game
    mem, r = gb.memory, gb.register_file
    g.write('wBattleMonSpecies', b'\x01')
    g.write('wEnemyMonSpecies', b'\x02')
    # MSim_Begin leaves eight words on the stack for MSim_End.
    # Keep that exact frame while both active records are replaced.
    code = bytearray([0xf3])
    for name in ('MSim_Begin', 'MSim_SavePlayerMon'):
        bank, address = g.symbol(name)
        assert bank == g.symbol('MSim_End')[0]
        code.extend([0xcd, address & 255, address >> 8])
    for handle, name in enumerate(('wBattleMonSpecies', 'wEnemyMonSpecies'), 3):
        addr = g.symbol(name)[1]
        code.extend([0x3e, handle, 0xea, addr & 255, addr >> 8])
    api_bank, api = g.symbol(ACQUIRE)
    code.extend([0x3e, 4, 0x21, 200, 0, 0xdf, api_bank, api & 255, api >> 8])
    probe = 0x100 + len(code)
    for name in ('MSim_PutBackPlayer', 'MSim_End'):
        address = g.symbol(name)[1]
        code.extend([0xcd, address & 255, address >> 8])
    code.extend([0x18, 0xfe])
    mem[0, 0x100:0x100 + len(code)] = code
    sample = []
    gb.hook_register(0, probe, lambda _: sample.append((r.A, r.F & 16, r.SP)), None)
    mem[0x2000] = mem[g.symbol('hROMBank')[1]] = bank
    mem[0xff70] = 1
    r.PC, r.SP = 0x100, 0xc0ff
    gb.tick(3, False)
    assert (r.PC, r.SP) == (0x100 + len(code) - 2, 0xc0ff)
    assert sample == [(5, 0, 0xc0ef)]
    assert g.read('wBattleMonSpecies') == b'\x01'
    assert g.read('wEnemyMonSpecies') == b'\x02'
    assert [p.resolve(MON, h) for h in range(1, 6)] == [1, 2, 3, 4, 200]
    assert g.read('wPokemonIndexTableUsedSlots') == b'\x05'


def test_pin_entire_suspended_owner_then_collect_at_capacity(p):
    # The 30 positions outside the common set of a suspended battle can
    # all be borrowed simultaneously. Leave no remaining transient pins.
    battle = roots(p, 4)[:30]
    pc = roots(p, 2)
    assert len(set(battle) - set(pc)) == 30
    fill(p)
    for i, cell in enumerate(battle, 62):
        p.gb.memory[cell] = i
        assert p.call('PinSpeciesHandle', a=i, hl=i) == (i, i - 62, False)
        p.gb.memory[cell] = 0
    before = p.state()
    for api, handle, arg in [('PinSpeciesHandle', 1, 1), ('PinSpeciesHandle', 62, 63),
                             ('UnpinSpeciesHandle', 63, 0), ('UnpinSpeciesHandle', 62, 256),
                             ('UnpinSpeciesHandle', 62, 30), ('UnpinSpeciesHandle', 0, 0)]:
        assert p.call(api, a=handle, hl=arg) == (0, 0, True)
        assert p.state() == before
    for i, cell in enumerate(pc, 1):
        p.gb.memory[cell] = i
    p.game.write('wPokemonIndexTableLastAllocated', bytes(range(92, 100)))
    assert p.call(ACQUIRE, a=2, hl=200)[0] == 100
    for i, cell in enumerate(battle, 62):
        assert p.call(CHECK, a=i, hl=i) == (i, i, False)
        p.gb.memory[cell] = i
        assert not p.call('UnpinSpeciesHandle', a=i, hl=i - 62)[2]
    assert not p.call(COLLECT, a=4)[2]
    assert all(p.resolve(MON, h) == h for h in range(62, 92))


def test_nested_borrowers_and_mismatched_pin(p):
    fill(p, 1)
    assert p.call('PinSpeciesHandle', a=1, hl=2) == (0, 0, True)
    assert p.call('PinSpeciesHandle', a=1, hl=1) == (1, 0, False)
    assert p.call('PinSpeciesHandle', a=1, hl=1) == (1, 1, False)
    for slot in (1, 0):
        assert not p.call('UnpinSpeciesHandle', a=1, hl=slot)[2]
        assert p.call('UnpinSpeciesHandle', a=1, hl=slot)[2]
        assert not p.call(COLLECT, a=1)[2]
        assert p.call(CHECK, a=1, hl=1)[2] == (slot == 0)


def test_unscoped_diagnostic_inventory_can_exhaust(p):
    fill(p)
    raw = sorted({(b, a + i * s) for b, a, n, s in p.roots(MON) for i in range(n)})
    assert len(raw) > 100
    for i, cell in enumerate(raw[:100], 1):
        p.gb.memory[cell] = i
    assert p.call('GetPokemonIDFromIndex', hl=200) == (0, 0, True)
    assert p.game.read('wPokemonIndexTableUsedSlots') == b'\x64'
    assert all(p.resolve(MON, h) == h for h in range(1, 101))
