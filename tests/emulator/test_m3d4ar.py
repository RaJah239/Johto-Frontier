"""Interruptible species operations. Only disposable ROM copies dispatch them."""
from pathlib import Path

import pytest
from battle_setup import queue_warp
from harness import Game
from test_m2b import p, state
from test_m3b_gifts import script_operand
from test_m3d3 import OWNERS, fill, roots, saturate

ACQUIRE = 'MainlineAcquireSpecies'
BORROW = 'MainlineBorrowSpecies'
DROP = 'MainlineUnpinSpecies'
READ = 'MainlineSpeciesIndex'
GC = 'MainlineCollectSpecies'
FAIL = (0, 0, True)


def normal(p):
    m = p.gb.memory
    for name in ('hVBlank', 'hVBlankHookFunction', 'hDMATransfer', 'wLinkMode',
                 'wRequested1bppSize', 'wRequested2bppSize'):
        m[p.game.symbol(name)[1]] = 0
    m[p.game.symbol('hFunctionInstruction')[1]] = 0xd9
    m[p.game.symbol('hSerialConnectionStatus')[1]] = 255
    m[0xff02] = 0


def test_no_release_dispatch():
    root = Path(__file__).resolve().parents[2]
    for folder in ('engine', 'home', 'audio'):
        for src in (root / folder).rglob('*.asm'):
            if src.name not in ('runtime_species.asm', 'runtime_moves.asm', 'move_live.asm'):
                assert 'Mainline' not in ''.join(line.split(';')[0] for line in
                                                 src.read_text(encoding='utf8').splitlines()), src


def test_mode_rejection_and_binding(p):
    fill(p, 1)
    normal(p)
    m, g = p.gb.memory, p.game
    assert p.call(READ, a=1, ie=15)[1:] == (1, False)
    before = p.state()
    for key in ('hVBlank', 'hVBlankHookFunction', 'hDMATransfer', 'wLinkMode',
                'wRequested1bppSize', 'wRequested2bppSize', 'hFunctionInstruction',
                'hSerialConnectionStatus', 'rSC'):
        addr = 0xff02 if key == 'rSC' else g.symbol(key)[1]
        m[addr] = 0x81
        assert p.call(BORROW, a=1, hl=7, ie=15) == FAIL, key
        normal(p)
    for h in (0, 2, 101, 254, 255):
        assert p.call(READ, a=h, ie=15) == FAIL
    for ie in (0, 2):
        assert p.call(ACQUIRE, a=1, hl=2, ie=ie) == FAIL
    assert p.call('MainlinePinSpecies', a=1, hl=2, ie=15) == FAIL
    assert p.state() == before
    g.write('wIndexCollectionGuard', b'\x05')
    assert p.call(GC, a=4, ie=15) == FAIL
    assert g.read('wIndexCollectionGuard') == b'\x05'


@pytest.mark.parametrize('owner', range(1, 15), ids=OWNERS)
def test_borrow_preflight_pressure_and_rollback(p, owner):
    cells = saturate(p, owner)
    normal(p)
    locks = 'wPokemonIndexTableLockedEntries'
    before = p.state()
    assert p.call(BORROW, a=owner, hl=200, ie=15) == FAIL
    assert p.state() == before
    # Six scratch identities can be staged even for Battle and PC. Each
    # occupies an existing lock, never a second set of unpublished roots.
    original = bytes(range(62, 86)) + bytes(6)
    p.game.write(locks, original)
    for abort in (True, False):
        staged = []
        for word in range(200, 206):
            if abort and word == 205:
                assert p.call(BORROW, a=owner, hl=513, ie=15) == FAIL
                break
            h, slot, bad = p.call(BORROW, a=owner, hl=word, ie=15)
            assert not bad and slot == 24 + len(staged)
            staged.append((h, slot, word))
            assert not p.call(GC, a=owner, ie=15)[2]
        for h, slot, word in reversed(staged):
            assert p.call(READ, a=h, ie=15)[1:] == (word, False)
            assert not p.call(DROP, a=h, hl=slot, ie=15)[2]
        assert p.game.read(locks, 30) == original
        assert all(p.gb.memory[cell] == i for i, cell in enumerate(cells, 1))
        entries = p.game.read('wPokemonIndexTableEntries', 200)
        for h in (*range(1, len(cells) + 1), *range(62, 86)):
            assert entries[2*h-2:2*h] == bytes([h, 0])


@pytest.mark.parametrize('src,dst', [(1, i) for i in range(2, 15)] + [(5, 4), (4, 14)])
def test_suspended_owner_survives_union_replacement(p, src, dst):
    cells = saturate(p, src)
    normal(p)
    g = p.game
    g.write('wPokemonIndexTableLockedEntries', bytes(30))
    # Model suspension before destructive overlay. Save each private
    # value separately. Pinning a handle alone cannot restore a union.
    common = set(roots(p, 1)).intersection(*(roots(p, i) for i in range(2, 15)))
    saved = [(cell, p.gb.memory[cell]) for cell in cells if cell not in common]
    assert len(saved) <= 30
    pins = []
    for cell, h in saved:
        result, slot, bad = p.call('MainlinePinSpecies', a=h, hl=h, ie=15)
        assert not bad and result == h
        pins.append((h, slot))
    for cell, _ in saved:
        p.gb.memory[cell] = 0
    for cell in roots(p, dst):
        if cell not in common:
            p.gb.memory[cell] = 0
    assert not p.call(ACQUIRE, a=dst, hl=200, ie=15)[2]
    assert not p.call(GC, a=dst, ie=15)[2]
    for cell, h in saved:
        p.gb.memory[cell] = h
    for h, slot in reversed(pins):
        assert p.call(READ, a=h, ie=15)[1:] == (h, False)
        assert not p.call(DROP, a=h, hl=slot, ie=15)[2]
    assert not p.call(GC, a=src, ie=15)[2]
    assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)
    assert g.read('wPokemonIndexTableEntries', 2 * len(cells)) == b''.join(
        bytes([h, 0]) for h in range(1, len(cells) + 1))


@pytest.mark.parametrize('trial', ['observe', 'full', 'abort'])
def test_tower_loading_context(state, p, trial):
    # Preserve the static consumers downstream. In private trials only,
    # round-trip each word before publication, dropping the pin as soon
    # as the stable result is back. Do not change IE or the display mode.
    with Game() as g:
        g.load_state(state)
        # The Tower flow's sweep must straddle a frame boundary for the IRQ
        # observation below; the species sequence follows the PRNG, whose
        # boot seed varies with start-up timing. Pin it, and the list's
        # hidden second end, which the storage restore writes canonically.
        seed = g.symbol('hRandomState')[1]
        g.gb.memory[seed:seed + 4] = (305419896).to_bytes(4, 'little')
        g.write('wPartyEnd', b'\xff')
        m, r = g.gb.memory, g.gb.register_file
        seen, sweeps, sp, interrupts, service = [], [], [], [], []
        if trial != 'observe':
            fill(p)
            g.write('wIndexInfrastructure', p.state())
            bank, entry = g.symbol('GetStaticSpeciesID')

            def call(name):
                b, a = g.symbol(name)
                assert b == bank
                return [0xcd, a & 255, a >> 8]

            # Save DE/HL, borrow under Facility, preserve the pin token,
            # resolve to DE, unpin, check both bytes against the input.
            code = [0xd5, 0xe5, 0x3e, 5, *call(BORROW), 0x38, 25,
                    0xf5, 0xe5, *call(READ), 0x54, 0x5d, 0xe1, 0xf1,
                    *call(DROP), 0x38, 11, 0xe1, 0x7a, 0xbc, 0x20, 7,
                    0x7b, 0xbd, 0x20, 3, 0xd1, 0xc9,
                    0xe1, 0xd1, 0xaf, 0x37, 0xc9]
            assert not any(m[bank, 0x7f00:0x7f00 + len(code)])
            m[bank, 0x7f00:0x7f00 + len(code)] = code
            m[bank, entry:entry + 3] = [0xc3, 0, 0x7f]
            g.gb.hook_register(*g.symbol('_PokemonTableGarbageCollection'),
                               lambda _: sweeps.append(len(seen)), None)
            for label in ('_PokemonTableGarbageCollection.set_bit', 'SpeciesCheckMembership',
                          '_PokemonTableGarbageCollection.sweep', 'MainlineUnpinSpecies'):
                g.gb.hook_register(*g.symbol(label), lambda _: sp.append(r.SP), None)

            def irq(_):
                if m[3, 0xd622]:
                    interrupts.append((m[0xff44], r.SP))

            g.gb.hook_register(*g.symbol('VBlank'), irq, None)

            def phase(name):
                if m[3, 0xd622]:
                    service.append((name, m[0xff44]))

            for name in ('AnimateTileset', 'UpdateBGMap', 'UpdateJoypad', '_UpdateSound'):
                g.gb.hook_register(*g.symbol(name), phase, name)

        def snapshot(_):
            # Fill only unused stack on first entry. Sample through the
            # next selection/expansion, including nested interrupt work.
            if not seen:
                m[0xc000:r.SP] = [0xa5] * (r.SP - 0xc000)
            else:
                sp.append(0xc000 + next(i for i, v in enumerate(m[0xc000:0xc0ff])
                                         if v != 0xa5))
            fields = ('hVBlank', 'hVBlankHookFunction', 'hFunctionInstruction',
                      'hDMATransfer', 'wRequested1bppSize', 'wRequested2bppSize',
                      'wLinkMode', 'hSerialConnectionStatus')
            mode = tuple(m[g.symbol(k)[1]] for k in fields)
            seen.append((g.gb.register_file.HL, g.gb.register_file.SP, m[0xffff],
                         m[0xff70] & 7, m[0xff02] & 128, mode))
            if trial == 'abort' and len(seen) == 11:
                r.HL = 513

        g.gb.hook_register(*g.symbol('GetStaticSpeciesID'), snapshot, None)
        g.hook('BattleMenu')
        g.hook('BattleTowerAction_SetByteToCancelChallenge')
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        party = g.read('wPartyCount', g.symbol('wPartyMonNicknamesEnd')[1]
                       - g.symbol('wPartyCount')[1])
        history = g.read('sBTMonPrevTrainer1', 6)
        bank, addr = g.symbol('BattleTowerHallway_MapEvents')
        group, number = m[bank, addr + 9:addr + 11]
        queue_warp(g, group, number, 3, 7)
        g.until(lambda: bool(g.hits & {'BattleMenu', 'BattleTowerAction_SetByteToCancelChallenge'}),
                limit=12000, button='a')
        print('Tower', trial, [s[0] for s in seen], sweeps, interrupts, service,
              0xc0ff - min(sp, default=0xc0ff))
        assert all(s[2:] == (15, 3, 0, (0, 0, 0xd9, 0, 0, 0, 0, 255)) for s in seen)
        assert all(1 <= s[0] <= 253 for s in seen)
        if trial != 'observe':
            assert len(sweeps) == 1 and min(sp) > 0xc000
            assert interrupts and all(line == 144 for line, _ in interrupts)
            assert [name for name, _ in service] == [
                'AnimateTileset', 'UpdateBGMap', 'UpdateJoypad', '_UpdateSound'] * len(interrupts)
            assert g.read('wPokemonIndexTableLockedEntries', 30) == bytes(30)
            assert g.read('wIndexCollectionGuard') == b'\0'
        if trial == 'abort':
            assert len(seen) == 11 and 'BattleMenu' not in g.hits
            assert g.read('wPartyCount', len(party)) == party
            assert g.read('sBTMonPrevTrainer1', 6) == history
        else:
            assert 'BattleMenu' in g.hits
            assert len(seen) >= 12 and len({s[0] for s in seen}) >= 6


@pytest.mark.parametrize('op,line', [('read', 20), ('cached', 20), ('last', 20),
                                     ('read', 143), ('cached', 143), ('collect', 122),
                                     ('collect', 20), ('forced', 20), ('forced', 143),
                                     ('last', 142), ('script', 133), ('script', 112)])
def test_interruptible_call_chain(p, op, line):
    g, gb = p.game, p.gb
    m, r = gb.memory, gb.register_file
    owner = 1 if op == 'script' else 4
    if op == 'last':
        fill(p, 99)
    else:
        saturate(p, owner)
    normal(p)
    api = dict(read=READ, collect=GC, script='Script_loadwildmon').get(op, ACQUIRE)
    word = 1 if op == 'cached' else 200
    if op == 'cached':
        assert p.call(ACQUIRE, a=owner, hl=1, ie=15)[0] == 1
    if op == 'script':
        script_operand(g, [200, 0, 42])
        bank, addr = g.symbol('GetStaticSpeciesID')
        b, target = g.symbol(ACQUIRE)
        assert bank == b
        m[bank, addr:addr + 7] = [0xe5, 0x3e, owner, 0xcd, target & 255, target >> 8, 0xe1]
        m[bank, addr + 7] = 0xc9
    for name, value in [('wBattleMode', 1), ('wCurrentBattleWindow', 0),
                        ('wJoypadDisable', 0), ('wGameLogicPaused', 0), ('wOptions3', 16)]:
        g.write(name, bytes([value]))
    m[g.symbol('hMapAnims')[1]] = 1
    m[g.symbol('hTileAnimFrame')[1]] = 0
    m[g.symbol('hBGMapMode')[1]] = 3
    m[g.symbol('hBGMapHalf')[1]] = 0
    g.write('wTilemap', bytes([0x71]) * 180)
    m[0, 0x9c00] = 0
    assert g.read('wMusicPlaying')[0]
    m[g.symbol('hBHoldFrames')[1]] = 4
    gb.button_press('b')
    bank, addr = g.symbol(api)
    # Synchronize before the call. No IE or IME changes during dispatch.
    code = [0xf3, 0xaf, 0xe0, 0xff, 0xf0, 0x44, 0xfe, line, 0x20, 0xfa,
            0xaf, 0xe0, 0x0f, 0x3e, 15, 0xe0, 0xff, 0xfb, 0, 0x3e,
            1 if op == 'read' else owner, 0xdf, bank, addr & 255, addr >> 8,
            0, 0xf3, 0x18, 0xfe]
    m[0, 0x100:0x100 + len(code)] = code
    stamps = {}

    def record(label):
        assert label not in stamps
        stamps[label] = (gb._cycles(), m[0xff44], m[0xff70] & 7)
        assert m[0xffff] == 15

    for name in ('VBlank', '_AnimateTileset', 'UpdateBGMap', 'UpdateJoypad', '_UpdateSound',
                 'GameTimer', '_PokemonTableGarbageCollection'):
        gb.hook_register(*g.symbol(name), record, name)
    for pos, label in ((0x115, 'start'), (0x119, 'end'), (0x40, 'vector')):
        gb.hook_register(0, pos, record, label)
    sync = []
    gb.hook_register(0, 0x10a, lambda _: sync.append(gb._cycles()), None)
    m[0x2000] = m[g.symbol('hROMBank')[1]] = 0x41
    caller_bank = 5 if op == 'collect' else 1
    m[0xff70] = caller_bank
    m[0xc000:0xc0ff] = [0xa5] * 255
    r.PC, r.SP, r.HL = 0x100, 0xc0ff, word
    r.B, r.C, r.D, r.E = 1, 2, 3, 4
    gb.tick(4, False)
    depth = 255 - next(i for i, v in enumerate(m[0xc000:0xc0ff]) if v != 0xa5)
    start = stamps['start'][0]
    print(op, line, depth, {k: (t - start, ly, b) for k, (t, ly, b) in stamps.items()})
    assert (r.PC, r.SP, m[0xffff], m[0xff70] & 7) == (0x11b, 0xc0ff, 15, caller_bank)
    assert m[g.symbol('hROMBank')[1]] == 0x41 and m[0x4000] == m[0x41, 0x4000]
    assert g.read('wIndexCollectionGuard') == b'\0'
    assert (m[3, 0xd2ff], m[3, 0xd623]) == (0x69, 0x96)
    assert depth < 128
    assert ('_PokemonTableGarbageCollection' in stamps) == (op in ('forced', 'collect', 'script'))
    if op == 'script':
        assert g.read('wCurPartyLevel') == bytes([42])
        h = g.read('wTempWildMonSpecies')[0]
        assert p.call(READ, a=h, ie=15)[1:] == (200, False)
    else:
        assert (r.B, r.C, r.D, r.E) == (1, 2, 3, 4)
        assert not r.F & 16
        if op == 'read':
            assert r.HL == 1
        elif op != 'collect':
            assert r.A == (1 if op == 'cached' else 100)
    if line == 20:
        assert 'vector' not in stamps
    else:
        assert stamps['vector'][1] == stamps['VBlank'][1] == 144
        # LY polling takes 32 cycles per miss, 28 on the hit. Include
        # one additional instruction for the hardware read phase.
        delay = stamps['vector'][0] - sync[0] - (144 - line) * 912
        print('vector latency upper bound', delay + 72)
        assert 0 <= delay + 72 <= 96
        assert stamps['_AnimateTileset'][1] <= stamps['UpdateBGMap'][1] < 149
        assert m[g.symbol('hBGMapHalf')[1]] == 1
        assert m[0, 0x9c00] == m[0, 0x9c00 + 8*32 + 19] == 0x71
        assert m[g.symbol('hTileAnimFrame')[1]] == 1
        assert stamps['UpdateJoypad'][0] < stamps['_UpdateSound'][0] < stamps['GameTimer'][0]
        assert stamps['UpdateJoypad'][1] <= 151 and stamps['_UpdateSound'][1] <= 152
        assert stamps['GameTimer'][0] - stamps['vector'][0] < 16 * 912
        assert stamps['GameTimer'][0] < stamps['end'][0]
        assert m[g.symbol('hBHoldFrames')[1]] == 0
        assert m[g.symbol('hJoypadDown')[1]] & 2
