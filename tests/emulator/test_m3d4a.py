"""Production boundaries under isolated translation pressure. No release hooks."""
from collections import Counter
from pathlib import Path

import pytest
from battle_setup import queue_warp
from harness import Game, IS_DYNAMIC
from test_battle import call_rom_routine
from test_m2b import p, state
from test_m3d3 import ACQUIRE, CHECK, COLLECT, fill, saturate

TRY = 'TryAcquireSpeciesHandle'


def count_calls(g, names):
    counts = Counter()

    def record(name):
        counts[name] += 1

    for name in names:
        g.gb.hook_register(*g.symbol(name), record, name)
    return counts


def test_release_call_inventory():
    root = Path(__file__).resolve().parents[2]
    calls = Counter()
    for folder in ('engine', 'home'):
        for path in (root / folder).rglob('*.asm'):
            if path.parent == root / 'engine/index':
                continue
            for line in path.read_text(encoding='utf8').splitlines():
                words = line.partition(';')[0].split()
                if not words:
                    continue
                assert not set(words).intersection({
                    TRY, ACQUIRE, CHECK, COLLECT, 'InitIndexTables', 'GetPokemonIDFromIndex',
                    'GetPokemonIndexFromID', 'PokemonTableGarbageCollection',
                    'PinSpeciesHandle', 'UnpinSpeciesHandle', 'LockPokemonID'})
                for op in ('read_species', 'GetFarSpeciesID', 'GetScriptSpecies',
                           'GetStaticSpeciesID', 'Pokedex_SetSelectedIndex'):
                    if op in words:
                        calls[op] += 1
                if 'call_far_species_live' in words:  # the dex pages' macro
                    calls['GetFarSpeciesID'] += 1
    # 25 release sites plus the dynamic-only GetFarSpeciesIDLive bridge call.
    assert calls == dict(read_species=10, GetFarSpeciesID=26, GetScriptSpecies=8,
                         GetStaticSpeciesID=3, Pokedex_SetSelectedIndex=2)


@pytest.mark.parametrize('owner', range(1, 15))
def test_full_miss_defers_without_mutation_then_owner_safe_retry(p, owner):
    cells = saturate(p, owner)
    gc = '_PokemonTableGarbageCollection'
    counts = count_calls(p.game, [gc])
    assert p.call(TRY, a=owner, hl=1)[0] == 1
    before = p.state()
    for index, profile, ie in [(200, owner, 0), (513, owner, 0), (200, 0, 0), (200, owner, 1)]:
        assert p.call(TRY, a=profile, hl=index, ie=ie) == (0, 0, True)
        assert bool(p.gb.register_file.F & 128) == bool(ie or not profile or index == 513)
        assert p.state() == before and counts[gc] == 0
    # Caller retains the word, never a partially published handle.
    assert not p.call(COLLECT, a=owner)[2]
    h, _, bad = p.call(TRY, a=owner, hl=200)
    assert not bad and counts[gc] == 1
    assert p.call(CHECK, a=h, hl=200) == (h, 200, False)
    assert all(p.gb.memory[cell] == i for i, cell in enumerate(cells, 1))
    assert p.game.read('wPokemonIndexTableUsedSlots')[0] == len(cells) + 39


def measure(p, name, a, hl):
    # Measure the complete newfarcall, including dispatch and bank restore.
    g, gb = p.game, p.gb
    m, r = gb.memory, gb.register_file
    bank, addr = g.symbol(name)
    m[0, 0x100:0x109] = [0xf3, 0, 0xdf, bank, addr & 255, addr >> 8, 0, 0x18, 0xfe]
    m[0xffff] = 0
    m[0xff70] = 5
    m[0x2000] = m[g.symbol('hROMBank')[1]] = 0x41
    m[0xc000:0xc0ff] = [0xa5] * 255
    times = []
    for pos in (0x102, 0x106):
        gb.hook_register(0, pos, lambda _: times.append(gb._cycles()), None)
    r.PC, r.SP, r.A, r.HL = 0x100, 0xc0ff, a, hl
    r.B, r.C, r.D, r.E = 1, 2, 3, 4
    gb.tick(2, False)
    for pos in (0x102, 0x106):
        gb.hook_deregister(0, pos)
    assert (r.PC, r.SP, r.B, r.C, r.D, r.E) == (0x107, 0xc0ff, 1, 2, 3, 4)
    assert m[0xffff] == 0 and m[0xff70] & 7 == 5 and m[0xff4d] & 128
    assert m[g.symbol('hROMBank')[1]] == 0x41 and m[0x4000] == m[0x41, 0x4000]
    assert g.read('wIndexCollectionGuard') == b'\0'
    depth = 255 - next(i for i, v in enumerate(m[0xc000:0xc0ff]) if v != 0xa5)
    assert len(times) == 2 and depth <= 48
    return times[1] - times[0], depth, r.A, bool(r.F & 16)


def test_separate_lookup_allocation_and_sweep_costs(p):
    costs = {}

    def sample(label, api, a, word, fail=False):
        cycles, depth, result, carry = measure(p, api, a, word)
        assert carry == fail
        costs[label] = (cycles, depth)
        return result

    p.init()
    assert sample('first', TRY, 4, 1) == 1
    assert sample('cached', TRY, 4, 1) == 1
    assert sample('binding', CHECK, 1, 1) == 1
    fill(p, 99)
    assert sample('last_free', TRY, 4, 200) == 100
    saturate(p, 4)
    assert sample('linear_hit', TRY, 4, 100) == 100
    sample('defer', TRY, 4, 200, True)
    sample('sweep', COLLECT, 4, 0)
    assert sample('retry', TRY, 4, 200) == 100
    saturate(p, 4)
    assert sample('inline', ACQUIRE, 4, 200) == 100
    print('T-cycles/stack', costs)
    assert costs['cached'][0] < costs['linear_hit'][0] < costs['last_free'][0]
    assert costs['defer'][0] < 9120 < costs['sweep'][0] < costs['inline'][0] < 140448


def test_tower_and_battle_demand(state, p):
    with Game() as g:
        g.load_state(state)
        gb = g.gb
        words = []
        gb.hook_register(*g.symbol('GetStaticSpeciesID'),
                         lambda _: words.append(gb.register_file.HL), None)
        counts = count_calls(g, ['BattleMenu', 'AIChooseMove', 'VBlank', 'UpdateSound',
                                 'UpdateJoypad', 'PlayBattleAnim', ACQUIRE, TRY,
                                 '_PokemonTableGarbageCollection'])
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('wPartyMon1Moves', bytes([0x97, 0, 0, 0]))
        g.write('wPartyMon1PP', bytes([5, 0, 0, 0]))
        g.write('wPartyMon1Speed', (1000).to_bytes(2, 'big'))
        bank, addr = g.symbol('BattleTowerHallway_MapEvents')
        group, number = gb.memory[bank, addr + 9:addr + 11]
        queue_warp(g, group, number, 3, 7)
        g.until(lambda: counts['BattleMenu'], limit=12000, button='a')
        split = len(words)
        assert split >= 12
        g.until(lambda: counts['BattleMenu'] >= 2, limit=6000, button='a')
        print('Tower/turn', split, len(words) - split, len(set(words)), counts)
        assert counts['AIChooseMove'] and counts['UpdateSound'] and counts['UpdateJoypad']
        assert not (counts[ACQUIRE] or counts[TRY] or counts['_PokemonTableGarbageCollection'])
    # Replay actual demand with all distinct candidates pinned, then with
    # the table prefilled. A loading boundary is simulated between calls.
    for used in (0, 100):
        if used:
            fill(p, used)
        else:
            p.init()
        pins = {}
        sweeps = 0
        for word in words[:split]:
            assert 1 <= word <= 253
            handle, _, failed = p.call(TRY, a=5, hl=word)
            if failed:
                assert not p.gb.register_file.F & 128
                assert not p.call(COLLECT, a=5)[2]
                sweeps += 1
                handle, _, failed = p.call(TRY, a=5, hl=word)
            assert not failed
            if word not in pins:
                h, slot, bad = p.call('PinSpeciesHandle', a=handle, hl=word)
                assert not bad
                pins[word] = h, slot
            assert pins[word][0] == handle
        print('Tower replay', used, sweeps, len(pins))
        assert sweeps == int(used == 100 and any(w > 100 for w in words[:split]))
        for word, (h, slot) in pins.items():
            assert not p.call(CHECK, a=h, hl=word)[2]
            assert not p.call('UnpinSpeciesHandle', a=h, hl=slot)[2]


@pytest.mark.parametrize('api', [TRY, ACQUIRE])
def test_pending_vblank_and_stat_service_after_restore(p, api):
    # Deterministically queue both requests at the start of the mask.
    # Minimal RETI vectors measure service entry without handler work.
    saturate(p, 4)
    gb, g = p.gb, p.game
    r, m = gb.register_file, gb.memory
    bank, addr = g.symbol(api)
    code = [0xf3, 0xaf, 0xe0, 0xff, 0xfb, 0, 0x3e, 3, 0xe0, 0x0f,
            0x3e, 4, 0xdf, bank, addr & 255, addr >> 8, 0xf5,
            0x3e, 3, 0xe0, 0xff, 0xf1, 0xf3, 0x18, 0xfe]
    m[0, 0x100:0x100 + len(code)] = code
    events = []

    def record(pos):
        events.append((pos, gb._cycles(), m[0xffff], m[0xff70] & 7,
                       m[g.symbol('hROMBank')[1]]))

    for pos in (0x40, 0x48):
        m[0, pos] = 0xd9
    for pos in (0x10a, 0x110, 0x40, 0x48):
        gb.hook_register(0, pos, record, pos)
    m[0x2000] = m[g.symbol('hROMBank')[1]] = 0x41
    m[0xff70] = 5
    r.PC, r.SP, r.HL = 0x100, 0xc0ff, 200
    gb.tick(2, False)
    assert [e[0] for e in events] == [0x10a, 0x110, 0x40, 0x48]
    assert [e[2] for e in events] == [0, 0, 3, 3]
    assert all(e[3:] == (5, 0x41) for e in events)
    assert (r.PC, r.SP, m[0xffff]) == (0x117, 0xc0ff, 3)
    assert bool(r.F & 16) == (api == TRY)
    delay = events[2][1] - events[0][1]
    print(api, 'queued IRQ delay', delay)
    assert (delay < 9120) == (api == TRY)


@pytest.mark.parametrize('script', [True, False])
def test_real_decoders_do_not_publish_on_deferral(p, script):
    from test_m3b_gifts import script_operand
    fill(p)
    g, m = p.game, p.gb.memory
    bank, static = g.symbol('GetStaticSpeciesID')
    api_bank, api = g.symbol(TRY)
    assert bank == api_bank
    # Preserve the original bridge HL contract and force a miss.
    if script and IS_DYNAMIC:
        # The script reader acquires directly (static_to_live or DynAcquireWord),
        # so refuse every acquisition instead of stubbing the decoder.
        g.write('wIndexCollectionGuard', b'\x01')
    else:
        m[bank, static:static + 8] = [0xe5, 0x3e, 1 if script else 5, 0xcd,
                                     api & 255, api >> 8, 0xe1, 0xc9]
    before = p.state()
    if script:
        script_operand(g, [200, 0, 33])
        g.write('wTempWildMonSpecies', b'\x0b')
        call_rom_routine(g, 'Script_loadwildmon')
        assert g.read('wScriptRunning') == b'\0'
        assert g.read('wScriptPos', 2) == b'\x02\x40'
        assert g.read('wTempWildMonSpecies') == b'\x0b'
    else:
        m[6, 0x4000:0x4007] = [200, 0, 1, 2, 3, 4, 5]
        original = g.read('wBT_OTTemp', 401)
        call_rom_routine(g, 'ExpandBattleTowerCompactMonToTemp', bc=6 << 8,
                         hl=0x4000, wram_bank=5)
        assert g.read('wBT_OTTemp', 401) == original
    assert p.gb.register_file.F & 16 and p.state() == before


@pytest.mark.parametrize('owner,width', [(2, 20), (3, 15)])
def test_sequential_roster_pages(p, owner, width):
    # Keep visible cells rooted across replacement and check every binding.
    from test_m3d3 import roots
    cells = roots(p, owner)
    start = 6 if owner == 2 else 0
    cells = cells[start:start + width]
    p.init()
    active = {}
    deferred = []
    for word in range(1, 254):
        h, _, failed = p.call(TRY, a=owner, hl=word)
        if failed:
            assert not p.gb.register_file.F & 128
            deferred.append(word)
            assert not p.call(COLLECT, a=owner)[2]
            for cell, old in active.items():
                assert not p.call(CHECK, a=p.gb.memory[cell], hl=old)[2]
            h, _, failed = p.call(TRY, a=owner, hl=word)
        assert not failed
        cell = cells[(word - 1) % width]
        p.gb.memory[cell] = h
        active[cell] = word
    print('pages', owner, deferred)
    assert deferred == [101, 201 - width]


def replace(g, name, code):
    bank, addr = g.symbol(name)
    g.gb.memory[bank, addr:addr + len(code)] = code


@pytest.mark.parametrize('failure', ['PickRandomBattleTowerCompactMon',
                                     'ExpandBattleTowerCompactMonToTemp'])
def test_factory_rejects_partial_team_before_snapshot(p, failure):
    g = p.game
    g.write('wBTChoiceOfLvlGroup', b'\x01')
    g.write('sBattleFactoryCheck', b'\0')
    original = g.read('sBattleFactoryTeam', 64)
    g.write('wBT_OTTempMon1Species', b'\x64')
    replace(g, failure, [0x37, 0xc9])  # scf, ret
    counts = count_calls(g, ['BattleFactory_SaveTeam', 'BattleFactory_SaveOffers',
                             'BattleFactory_LoadTeam', 'BattleFactory_Menu'])
    call_rom_routine(g, 'BattleFactory_LoadBattleParty', wram_bank=5)
    assert p.gb.register_file.F & 16 and p.gb.memory[0xff70] & 7 == 5
    assert g.read('wPartyCount', 2) == b'\0\xff'
    assert not counts and g.read('sBattleFactoryTeam', 64) == original
    # Skip fades and the actual save reload in the isolated startup probe.
    for name in ('ReanchorMap', 'FadeToMenu', 'BattleFactory_RestorePlayer'):
        replace(g, name, [0xc9])
    g.write('wScriptVar', b'\x01')
    call_rom_routine(g, 'BattleFactory_Start')
    assert g.read('wScriptVar') == b'\0' and not counts


def test_tower_rejects_expansion_before_sprite(p):
    g = p.game
    g.write('wBTChoiceOfLvlGroup', b'\x01')
    g.write('sBTTrainers', b'\xff' * 7)
    g.write('sNrOfBeatenBattleTowerTrainers', b'\0')
    g.write('wScriptVar', b'\x01')
    g.write('wBTTempOTSprite', b'\xa5')
    replace(g, 'ExpandBattleTowerCompactMonToTemp', [0x37, 0xc9])
    call_rom_routine(g, 'LoadOpponentTrainerAndPokemonWithOTSprite')
    assert g.read('wScriptVar') == b'\0'
    assert g.read('wBTTempOTSprite') == b'\xa5'
    assert p.gb.memory[0xff70] & 7 == 1


def test_nest_compares_decoded_identity_not_rom_low_byte(p):
    g, m = p.game, p.gb.memory
    bank, _ = g.symbol('FindNest.SearchMapForMon')
    m[bank, 0x7fc0:0x7fc3] = [5, 1, 1]
    g.write('wNamedObjectIndex', b'\x01')
    # Return handle 7 for word 257. Handle 1 must not match it.
    replace(g, 'GetStaticSpeciesID', [0x3e, 7, 0xa7, 0xc9])
    call_rom_routine(g, 'FindNest.SearchMapForMon', a=1, hl=0x7fc0)
    assert not p.gb.register_file.F & 16
    assert p.gb.register_file.HL == 0x7fc4


@pytest.mark.parametrize('api', [None, TRY, ACQUIRE])
def test_real_vblank_service_at_scanline_boundary(p, api):
    """Queue hardware VBlank one line after a private mainline call starts."""
    saturate(p, 4)
    g, gb = p.game, p.gb
    r, m = gb.register_file, gb.memory
    stamps = {}

    def record(name):
        stamps.setdefault(name, (m[0xff44], gb._cycles()))

    for name in ('VBlank', 'AnimateTileset', 'UpdateBGMap', 'UpdateJoypad', '_UpdateSound'):
        gb.hook_register(*g.symbol(name), record, name)
    m[g.symbol('hVBlank')[1]] = 0
    # DI, IE=0, wait for LY=143, clear pending IF, EI, then start call.
    code = [0xf3, 0xaf, 0xe0, 0xff, 0xf0, 0x44, 0xfe, 143, 0x20, 0xfa,
            0xaf, 0xe0, 0x0f, 0xfb, 0, 0x3e, 4]
    if api:
        bank, addr = g.symbol(api)
        code.extend([0xdf, bank, addr & 255, addr >> 8])
    else:
        # Match the real call site but do no work. Wait until LY=144.
        code.extend([0xf0, 0x44, 0xfe, 144, 0x20, 0xfa])
    code.extend([0x3e, 1, 0xe0, 0xff, 0, 0xf3, 0x18, 0xfe])
    m[0, 0x100:0x100 + len(code)] = code
    gb.hook_register(0, 0x10f, record, 'start')
    m[0x2000] = m[g.symbol('hROMBank')[1]] = 0x41
    m[0xff70] = 1
    r.PC, r.SP, r.HL = 0x100, 0xc0ff, 200
    gb.tick(4, False)
    assert (r.PC, r.SP) == (0x100 + len(code) - 2, 0xc0ff)
    assert m[0xff70] & 7 == 1 and m[g.symbol('hROMBank')[1]] == 0x41
    assert stamps['start'][0] == 143
    print('service', api, {k: (ly, t - stamps['start'][1]) for k, (ly, t) in stamps.items()})
    assert stamps['UpdateJoypad'][1] < stamps['_UpdateSound'][1]
    assert 'AnimateTileset' in stamps
    ly = stamps['VBlank'][0]
    if api is None:
        assert ly == 144
    elif api == TRY:
        assert 149 <= ly <= 153 and 'UpdateBGMap' not in stamps
    else:
        assert ly < 144 and stamps['VBlank'][1] - stamps['start'][1] > 60000


@pytest.mark.parametrize('factory', [False, True])
def test_failed_generation_cancels_without_loss_or_partial_rentals(state, factory):
    with Game() as g:
        g.load_state(state)
        g.write('wPartyEnd', b'\xff')  # the storage restore writes this canonically
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('wBattleFactoryMode', bytes([factory]))
        points = bytes(range(10, 22))
        g.write('wBattleTowerNormalPoints', points)
        party = g.read('wPartyCount', g.symbol('wPartyMonNicknamesEnd')[1]
                       - g.symbol('wPartyCount')[1])
        replace(g, 'ExpandBattleTowerCompactMonToTemp', [0x37, 0xc9])
        counts = count_calls(g, ['BattleTowerAction_SetByteToCancelChallenge',
                                 'BattleFactory_SaveTeam', 'BattleFactory_SaveOffers',
                                 'BattleTowerBattle', 'BattleFactory_Start', 'Script_warpfacing'])
        bank, addr = g.symbol('BattleTowerHallway_MapEvents')
        group, number = g.gb.memory[bank, addr + 9:addr + 11]
        queue_warp(g, group, number, 3, 7)
        # Save the party through the normal command before entering rentals.
        m = g.gb.memory
        bank, addr = g.symbol('ScriptCommandTable')
        dispatch = bytes(m[bank, addr:addr + 512])
        target = g.symbol('Script_callasm')[1]
        opcode = next(i for i in range(256)
                      if dispatch[2 * i:2 * i + 2] == target.to_bytes(2, 'little'))
        bank, addr = g.symbol('SaveGameData')
        m[0, 0x104:0x10e] = [opcode, bank, addr & 255, addr >> 8, *m[0, 0x104:0x10a]]
        g.until(lambda: counts['Script_warpfacing'], limit=5000, button='a')
        g.tick(120)
        assert counts['BattleTowerAction_SetByteToCancelChallenge'] == 1
        assert counts['BattleFactory_Start'] == int(factory)
        assert not counts['BattleTowerBattle']
        assert not counts['BattleFactory_SaveTeam'] and not counts['BattleFactory_SaveOffers']
        assert g.read('wPartyCount', len(party)) == party
        assert g.read('wBattleTowerNormalPoints', 12) == points
        assert g.read('wCopyEnemyParty') == b'\0'
        assert g.read('sBattleTowerChallengeState') == b'\0'
