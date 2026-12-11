"""M3d-4b.2b: targeted fault injection into the real Factory scoped commit."""
import pytest

from harness import Game
from battle_setup import queue_warp
from test_m2b import p, state  # noqa: F401
from test_m3d4a import count_calls
from test_m3d4b1 import TEMPLATES


# (label inside StorageProdSaveTowerFactory/Commit, offset of the instruction that
# tests carry, which scoped call in the flow to fail). The first commit is the
# ordinary room save; the Factory's own scoped save is the second.
@pytest.mark.parametrize('where,offset,nth', [('StorageProdSaveTowerFactory.body', 16, 1),
                                              ('StorageScopedCommit', 6, 2)])
def test_failed_factory_scoped_commit_recovers_and_flow_continues(state, where, offset, nth):
    with Game() as g:
        g.load_state(state)
        m, r = g.gb.memory, g.gb.register_file
        g.write('wBTChoiceOfLvlGroup', b'\x01')
        g.write('wBattleFactoryMode', b'\x01')
        length = g.symbol('wPartyMonNicknamesEnd')[1] - g.symbol('wPartyCount')[1]
        g.write('wPartyEnd', b'\xff')
        team, offers = bytes.fromhex(TEMPLATES['team']), bytes.fromhex(TEMPLATES['offers'])
        g.write('sBattleFactoryTeam', team)
        g.write('sBattleFactoryOffers', offers)
        g.write('sBattleFactoryCheck', b'\xbf')
        g.write('sFactoryOfferKind', b'\x01')
        counts = count_calls(g, ['BattleFactory_SaveTeam', 'BattleFactory_Menu',
                                 'Init', 'StorageRecoverCommitted'])
        seen, injected = [], []

        def fail(_):
            seen.append(1)
            if len(seen) == nth:
                injected.append(1)
                r.A = 1
                r.F = r.F | 0x10

        bank, addr = g.symbol(where)
        g.gb.hook_register(bank, addr + offset, fail, None)
        bank, addr = g.symbol('BattleTowerHallway_MapEvents')
        group, number = m[bank, addr + 9:addr + 11]
        queue_warp(g, group, number, 3, 7)
        bank, addr = g.symbol('ScriptCommandTable')
        dispatch = bytes(m[bank, addr:addr + 512])
        target = g.symbol('Script_callasm')[1].to_bytes(2, 'little')
        opcode = next(i for i in range(256) if dispatch[2*i:2*i+2] == target)
        bank, addr = g.symbol('SaveGameData')
        m[0, 0x104:0x10e] = [opcode, bank, addr & 255, addr >> 8, *m[0, 0x104:0x10a]]
        g.until(lambda: counts['BattleFactory_Menu'], limit=5000, button='a', step=1)
        for _ in range(4):
            g.press('a', 2, 40)
        g.tick(600)
        assert injected and counts['StorageRecoverCommitted'] == 1
        assert not counts['Init']  # no reset
        assert counts['BattleFactory_SaveTeam'] == counts['BattleFactory_Menu'] == 1
        assert g.read('sBattleFactoryTeam', length) == team
        assert g.read('sBattleFactoryOffers', length) == offers
        assert g.read('sBattleFactoryCheck') == b'\xbf'
