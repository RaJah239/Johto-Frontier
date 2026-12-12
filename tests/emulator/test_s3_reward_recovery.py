"""Regression: old claimable D2 must not accompany a Core containing its payout.

This executes the assembled split-domain protocol and real Game serializer/
static loader. It does not execute the map script or claim full-game UI coverage.
"""
from harness import Game
import pytest
from test_s2c_alloc_cow import read_sram, read_wram5, write_sram, write_wram5
from test_s2e_domains_2pc import clear_all_sram
from test_s2e_r_verify import full_cold_reboot
from test_s3_game_owner import ROM, call
from test_storage_images import game_owner_fixture, install_storage_catalog


@pytest.mark.parametrize("epoch", [1, 0xFFFFFFFF])
@pytest.mark.parametrize("old_state", [1, 2, 3])
@pytest.mark.parametrize("fault,expected", [("latest_d2", (1, 4)), ("before_core", (0, 3)),
                                          ("latest_core", (0, 3)), ("both_d2", (1, 0))])
def test_s3_reward_recovery_keeps_payout_and_claim_state_consistent(epoch, old_state, fault, expected):
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        install_storage_catalog(g)
        game_owner_fixture(g)
        g.write("wBattlePoints", b"\0")
        write_wram5(g, 0xD601, bytes(2))
        _, capture = g.symbol("StorageV2_TestGameCapture")
        assert not call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        if epoch != 1:
            bank, base = g.symbol("sV2CoreImageA")
            write_sram(g, bank, base + 12, epoch.to_bytes(4, "little"))
            assert not call(g, "StorageV2_SealAndPublishD3", a=0)[0]
        tower_bank, tower = g.symbol("sV2StorageTower")
        write_sram(g, tower_bank, tower, bytes([old_state]))
        assert not call(g, "StorageV2_CommitD2")[0]
        g.write("wBattlePoints", b"\1")  # the actual Core payout field
        write_sram(g, tower_bank, tower, b"\4")  # RECEIVED_REWARD
        assert not call(g, "StorageV2_CommitD2", a=1)[0]
        if fault != "before_core":
            assert not call(g, "StorageV2_CommitD3Captured", a=1, hl=capture)[0]
        names = {"latest_d2": ["sV2TFImageB"], "both_d2": ["sV2TFImageA", "sV2TFImageB"],
                 "latest_core": ["sV2CoreImageB"], "before_core": []}[fault]
        for name in names:
            bank, base = g.symbol(name)
            offset = 32 if name.startswith("sV2Core") else 20
            old = read_sram(g, bank, base + offset, 1)[0]
            write_sram(g, bank, base + offset, bytes([old ^ 1]))
        assert not full_cold_reboot(g)[0]
        selector = read_wram5(g, 0xD55D, 1)[0]
        core_bank = 0 if selector & 0x80 else 1
        assert not call(g, "StorageLoadGame", a=core_bank)[0]
        points = g.read("wBattlePoints", 1)[0]
        challenge = read_sram(g, tower_bank, tower, 1)[0]
        # BattleTower1FReceptionistScript branches on state 3 directly to
        # Script_GivePlayerPointsThenPrize. A paid Core must not reopen it.
        assert not (points == 1 and challenge == 3), (points, challenge, selector)
        assert (points, challenge) == ((0, old_state) if expected[0] == 0 else expected)
