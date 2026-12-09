"""Production preflight fixes and explicit, still-unresolved activation gates."""
import json
from pathlib import Path

import pytest

from harness import Game, IS_DYNAMIC, HAS_FIXTURES, HAS_MOVES, live_species, species_word
from battle_setup import queue_warp
from test_battle import call_rom_routine as call
from test_m2b import DOMAINS, p, state
from test_m3c import ui_interrupt_entry
from test_m3d4a import count_calls


# Canonical team/offers snapshots produced by the production generator and
# saver. The scoped commits at the Tower start validate them completely, so
# arbitrary sentinel bytes can no longer sit in the working rental slots.
TEMPLATES = json.loads((Path(__file__).parent / 'fixtures/m3d4b1_factory_templates.json').read_text())


def snapshot(party, g=None):
    # The stored list holds species high bytes; the records keep the low.
    # Handle builds store the stable word of each live handle.
    data = bytearray(party)
    data[1:7] = bytes(6)
    if IS_DYNAMIC:
        record_size = g.symbol('wPartyMon2')[1] - g.symbol('wPartyMon1')[1]
        base = g.symbol('wPartyMon1')[1] - g.symbol('wPartyCount')[1]
        for i in range(6):
            live = party[1 + i]
            word = species_word(g, live) if 0 < live < 0xfe else 0
            data[1 + i] = word >> 8
            data[base + i * record_size] = word & 255
            if HAS_MOVES:  # moves are stored as static IDs, never handles
                at = base + i * record_size + 2
                data[at:at + 4] = bytes(g._move_static(m) for m in data[at:at + 4])
    return bytes(data)


def record(flags, species=1):
    data = bytes([50]) + species.to_bytes(2, 'little')
    if flags & 4:
        data += b'\x80\x50'
    if flags & 8:
        data += b'\xff\xfe'
    if flags & 16:
        data += b'\xff' * 6
    if flags & 2:
        data += b'\xfe'
    if flags & 1:
        data += b'\x01\x00\x02\x00\x03\x00\x00\x00'  # four static move words (M5b); delimiters sit in the other fields
    return data


@pytest.mark.parametrize('flags', range(32))
def test_trainer_preflight_skips_payload_delimiters_and_preserves_cursor(state, flags):
    with Game() as g:
        g.load_state(state)
        g.write('wTrainerGroupBank', b'\x06')
        before = g.read('wIndexInfrastructure', 803)
        for species in (1, 253, 0, 257, 0xfffe, 0xffff):
            raw = record(flags) * 5 + record(flags, species) + b'\xff'
            g.gb.memory[6, 0x4000:0x4000 + len(raw)] = raw
            call(g, 'PreflightTrainerSpecies', a=flags, hl=0x4000,
                 bc=0x1357, de=0x2468)
            r = g.gb.register_file
            assert bool(r.F & 16) == (species not in (1, 253) and not (HAS_FIXTURES and species == 257))
            assert (r.B, r.C, r.D, r.E, r.HL) == (0x13, 0x57, 0x24, 0x68, 0x4000)
            assert g.read('wTrainerGroupBank') == b'\x06'
            assert g.gb.memory[0xff70] & 7 == 1
            assert g.read('wIndexInfrastructure', 803) == before


@pytest.mark.parametrize('flags', [0, 31, 64])
@pytest.mark.parametrize('species', [0, 257 if not HAS_FIXTURES else 0x1ff, 0xfffe, 0xffff])
def test_late_invalid_trainer_preserves_complete_original_party(state, flags, species):
    with Game() as g:
        g.load_state(state)
        # Whitney has no scaled-party override. Replace only disposable data,
        # then run the complete production loader, including its clear boundary.
        bank, addr = g.symbol('TrainerGroups')
        g.gb.memory[bank, addr + 3:addr + 6] = [6, 0, 0x40]
        raw = b'\x80\x50' + bytes([flags]) + record(flags) + record(flags, species) + b'\xff'
        g.gb.memory[6, 0x4000:0x4000 + len(raw)] = raw
        g.write('wOtherTrainerClass', b'\x02')
        g.write('wOtherTrainerID', b'\x01')
        g.write('wInBattleTowerBattle', b'\0')
        g.write('wLinkMode', b'\0')
        length = g.symbol('wOTPartyDataEnd')[1] - g.symbol('wOTPartyCount')[1]
        original = bytes((i * 13 + 7) & 255 for i in range(length))
        g.write('wOTPartyCount', original)
        g.write('wOtherTrainerType', b'\xa5')
        g.write('wCurPartyLevel', b'\x2a')
        g.write('wCurPartySpecies', b'\x2b')
        counts = count_calls(g, ['TryAddMonToParty', 'ShuffleOTParty', 'ComputeTrainerReward'])
        call(g, 'ReadTrainerParty')
        assert g.gb.register_file.F & 16
        assert g.read('wOTPartyCount', length) == original
        assert g.read('wOtherTrainerType') == b'\xa5'
        assert g.read('wCurPartyLevel') == b'\x2a'
        assert g.read('wCurPartySpecies') == b'\x2b'
        assert not counts


@pytest.mark.parametrize('size', [0, 1, 2, 3, 7])
def test_random_preflight_checks_whole_pool_without_consuming_randomness(state, size):
    with Game() as g:
        g.load_state(state)
        bank, addr = g.symbol('RandomTrainerPools')
        g.gb.memory[bank, addr:addr + 3] = [7, 0, 0x40]
        g.gb.memory[6, 0x4000:0x4003] = [size, 0, 255]
        raw = b'\x02' + record(0) + b'\xfe' + record(0, 0x1ff if HAS_FIXTURES else 257) + b'\xfe\xff'
        g.gb.memory[7, 0x4000:0x4000 + len(raw)] = raw
        g.write('wTrainerGroupBank', b'\x06')
        counts = count_calls(g, ['RandomRange', 'TryAddMonToParty'])
        before = g.read('wRandomTrainerRandomNumbers', 6)
        call(g, 'PreflightTrainerSpecies', a=32, hl=0x4000, bc=0x1357, de=0x2468)
        assert g.gb.register_file.F & 16
        assert g.read('wTrainerGroupBank') == b'\x06'
        assert g.read('wRandomTrainerRandomNumbers', 6) == before
        assert not counts
        # A complete installed pool succeeds only for an admissible size.
        g.gb.memory[7, 0x4006] = 2
        g.gb.memory[7, 0x4007] = 0
        call(g, 'PreflightTrainerSpecies', a=32, hl=0x4000)
        assert bool(g.gb.register_file.F & 16) == (size not in (1, 2))


@pytest.mark.parametrize('species', [0, 257 if not HAS_FIXTURES else 0x1ff, 0xfffe, 0xffff])
def test_invalid_evolution_does_not_publish_level_or_attempt(state, species):
    with Game() as g:
        g.load_state(state)
        bank, addr = g.symbol('QuilavaEvosAttacks')
        g.gb.memory[bank, addr + 2:addr + 4] = list(species.to_bytes(2, 'little'))
        g.write('wCurPartyLevel', b'\x2a')
        g.write('wMonTriedToEvolve', b'\xa5')
        g.write('wEvolutionNewSpecies', b'\x2b')
        counts = count_calls(g, ['EvolutionAnimation', 'GetPokemonName'])
        call(g, 'TryToEvolve', hl=addr + 2)
        assert g.gb.register_file.F & 16
        assert g.read('wCurPartyLevel') == b'\x2a'
        assert g.read('wMonTriedToEvolve') == b'\xa5'
        assert g.read('wEvolutionNewSpecies') == b'\x2b'
        assert not counts


def test_evolution_commits_animated_target_without_a_second_read(state):
    with Game() as g:
        g.load_state(state)
        g.write('wPartyCount', b'\x01')
        one = live_species(g, 1)
        g.write('wPartySpecies', bytes((one, 0xff)))
        g.write('wPartyMon1Species', bytes((one,)))
        g.write('wPartyMon1Level', b'\x24')
        g.write('wPartyMon1Item', b'\0')
        for name in ('wCurPartyMon', 'wLinkMode', 'wBattleMode', 'wForceEvolution'):
            g.write(name, b'\0')
        bank, target = g.symbol('QuilavaEvosAttacks')
        names = (['GetFarSpeciesInstalled', 'GetFarSpeciesLive'] if IS_DYNAMIC else ['GetFarSpeciesID'])
        counts = count_calls(g, names + ['EvolutionAnimation'])
        # Inject a source failure after animation. Committing must use the
        # already validated root, not turn a later failed read into species 0.
        def invalidate(_):
            g.gb.memory[bank, target + 2:target + 4] = [1, 1]
        g.gb.hook_register(*g.symbol('TryToEvolve.evolved'), invalidate, None)
        ui_interrupt_entry(g, 'EvolvePokemon')
        m, r = g.gb.memory, g.gb.register_file
        entry_bank, entry = g.symbol('EvolvePokemon')
        top = g.symbol('wStackTop')[1]
        m[0xffff] = 0
        m[0xff70] = 1
        m[0x2000] = m[g.symbol('hROMBank')[1]] = entry_bank
        m[0, 0x120:0x127] = [0xf3, 0xaf, 0xe0, 0xff, 0xc3, 0x20, 1]
        m[top - 2:top] = [0x20, 1]
        r.SP, r.PC = top - 2, entry
        for frame in range(3000):
            if frame % 20 == 0:
                g.gb.button_press('a')
            elif frame % 20 == 2:
                g.gb.button_release('a')
            g.tick(1)
            if r.PC == 0x120:
                break
        else:
            pytest.fail('evolution failed to return')
        assert r.SP == top
        # one non-allocating validation, one acquisition of the root, one animation
        if IS_DYNAMIC:
            assert counts == {'GetFarSpeciesInstalled': 1, 'GetFarSpeciesLive': 1, 'EvolutionAnimation': 1}
        else:
            assert counts == {'GetFarSpeciesID': 2, 'EvolutionAnimation': 1}
        assert g.read('wPartySpecies', 2)[1] == 0xff
        assert species_word(g, g.read('wPartySpecies')[0]) == 2
        assert species_word(g, g.read('wPartyMon1Species')[0]) == 2
        assert species_word(g, g.read('wEvolutionNewSpecies')[0]) == 2


@pytest.mark.parametrize('failure', [None, 1, 6, 7, 12])
def test_factory_entry_stages_both_teams_before_snapshots(state, failure):
    with Game() as g:
        g.load_state(state)
        m, r = g.gb.memory, g.gb.register_file
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('wBattleFactoryMode', b'\x01')
        g.write('wBattleTowerNormalPoints', bytes(range(10, 22)))
        length = g.symbol('wPartyMonNicknamesEnd')[1] - g.symbol('wPartyCount')[1]
        g.write('wPartyEnd', b'\xff')  # the storage restore writes this canonically
        original = g.read('wPartyCount', length)
        team, offers = bytes.fromhex(TEMPLATES['team']), bytes.fromhex(TEMPLATES['offers'])
        assert len(team) == len(offers) == length
        g.write('sBattleFactoryTeam', team)
        g.write('sBattleFactoryOffers', offers)
        g.write('sBattleFactoryCheck', b'\xbf')
        g.write('sFactoryOfferKind', b'\x01')
        counts = count_calls(g, ['BattleFactory_SaveTeam',
                                'BattleFactory_Menu', 'BattleTowerBattle',
                                'BattleTowerAction_SetByteToCancelChallenge', 'Script_warpfacing'])
        expansions, staged, saves = [], [], []
        timings, interrupt_lines = [], []

        def start(_):
            m[0xc000:r.SP] = [0xa5] * (r.SP - 0xc000)
            timings.append(g.gb._cycles())

        def copy(_):
            if not staged:
                staged.append(g.read('wPartyCount', length))
                # Canaries around the actual OT staging span.
                m[1, g.symbol('wOTPartyCount')[1] - 1] = 0x3c
                m[1, g.symbol('wOTPartyDataEnd')[1]] = 0xc3
            else:
                assert g.read('wOTPartyCount', length) == staged[0]

        def expand(_):
            expansions.append(1)
            if len(expansions) > 6:
                assert g.read('wOTPartyCount', length) == staged[0]
            if len(expansions) == failure:
                # Inject an unavailable ordinary word at the real decoder's
                # input. No call operand or return address is redirected.
                m[126, 0x4000:0x4002] = [1, 1]
                r.B, r.HL = 126, 0x4000

        def saved_offers(_):
            counts['BattleFactory_SaveOffers'] += 1
            saves.append(g.read('wPartyCount', length))

        def irq(_):
            if timings and not counts['BattleFactory_Menu']:
                interrupt_lines.append(m[0xff44])

        for label, callback in [('BattleFactory_Start', start),
                                ('BattleFactory_CopyInitialTeam', copy),
                                ('ExpandBattleTowerCompactMonToTemp', expand),
                                ('BattleFactory_SaveOffers', saved_offers), ('VBlank', irq)]:
            g.gb.hook_register(*g.symbol(label), callback, None)
        bank, addr = g.symbol('BattleTowerHallway_MapEvents')
        group, number = m[bank, addr + 9:addr + 11]
        queue_warp(g, group, number, 3, 7)
        # Normal save, followed by the actual room script and Factory entry.
        bank, addr = g.symbol('ScriptCommandTable')
        dispatch = bytes(m[bank, addr:addr + 512])
        target = g.symbol('Script_callasm')[1].to_bytes(2, 'little')
        opcode = next(i for i in range(256) if dispatch[2*i:2*i+2] == target)
        bank, addr = g.symbol('SaveGameData')
        m[0, 0x104:0x10e] = [opcode, bank, addr & 255, addr >> 8, *m[0, 0x104:0x10a]]
        end = 'Script_warpfacing' if failure else 'BattleFactory_Menu'
        g.until(lambda: counts[end], limit=5000, button='a', step=1)
        if failure:
            g.tick(120)
            assert len(expansions) == failure
            assert not counts['BattleFactory_SaveTeam'] and not counts['BattleFactory_SaveOffers']
            assert not counts['BattleFactory_Menu'] and not counts['BattleTowerBattle']
            assert counts['BattleTowerAction_SetByteToCancelChallenge'] == 1
            assert g.read('sBattleFactoryTeam', length) == team
            assert g.read('sBattleFactoryOffers', length) == offers
            assert g.read('sBattleFactoryCheck') == b'\xbf'
            assert g.read('sFactoryOfferKind') == b'\x01'
            assert g.read('wPartyCount', length) == original
            assert g.read('wBattleTowerNormalPoints', 12) == bytes(range(10, 22))
        else:
            assert len(expansions) == 12
            assert counts['BattleFactory_SaveTeam'] == counts['BattleFactory_SaveOffers'] == 1
            assert g.read('sBattleFactoryTeam', length) == snapshot(staged[0], g)
            assert g.read('sBattleFactoryOffers', length) == snapshot(saves[0], g)
            assert g.read('wOTPartyCount', length) == staged[0]
            assert m[1, g.symbol('wOTPartyCount')[1] - 1] == 0x3c
            assert m[1, g.symbol('wOTPartyDataEnd')[1]] == 0xc3
            # Handle acquisition masks interrupts briefly, so a handler may start a
            # few lines late; it must still run inside the VBlank period.
            assert interrupt_lines and (set(interrupt_lines) == {144} if not IS_DYNAMIC
                                        else all(144 <= n <= 148 for n in interrupt_lines))
            depth = 255 - next(i for i, value in enumerate(m[0xc000:0xc0ff]) if value != 0xa5)
            print('Factory initial teams', g.gb._cycles() - timings[0], 'cycles;', depth,
                  'stack bytes;', len(interrupt_lines), 'VBlanks on LY 144')


def test_factory_snapshot_is_static_and_independent_of_lookups(p):
    # The persistence gate is resolved by static gameplay IDs: the saved list
    # holds the zero high word and the restore reads the record, never a
    # handle, a stable word or a lookup map. Rebinding the handle is harmless.
    p.init()
    h = p.alloc(DOMAINS[0], 257)
    g = p.game
    length = g.symbol('wPartyMonNicknamesEnd')[1] - g.symbol('wPartyCount')[1]
    g.write('wPartyCount', bytes(length))
    g.write('wPartyCount', bytes([1, h, 255]))
    g.write('wPartyMon1Species', bytes([h]))
    call(g, 'BattleFactory_SaveTeam')
    assert g.read('sBattleFactoryTeam', 3) == bytes([1, 0, 0])
    g.write('wPartyCount', bytes(length))
    p.forget_recent(DOMAINS[0])
    assert not p.call('CollectSpeciesForOwner', a=1)[2]
    assert p.alloc(DOMAINS[0], 258) == h
    call(g, 'BattleFactory_LoadTeam')
    assert g.read('wPartySpecies') == bytes([h])
    assert p.resolve(DOMAINS[0], h) == 258
