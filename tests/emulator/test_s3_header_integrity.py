"""Core header generation/epoch/pool metadata must retain intended checksums."""
import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import invoke_v2, read_sram, read_wram5
from test_s2e_domains_2pc import clear_all_sram


@pytest.mark.parametrize("previous,scoped", [(0, False), (1, False), (2, False), (1, True), (2, True)])
@pytest.mark.parametrize("offset", [0, 4, 8, 12, 20, 24])
def test_core_late_header_fault_cannot_be_resealed(previous, scoped, offset):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        for _ in range(previous):
            assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        target = "sV2CoreImageB" if previous == 1 else "sV2CoreImageA"
        source = "sV2CoreImageA" if previous == 1 else "sV2CoreImageB"
        bank, address = g.symbol(target)
        old = read_sram(g, *g.symbol(source), 5381)
        hits = []
        def corrupt(_):
            # This boundary does not depend on the caller's selected SRAM bank.
            g.gb.memory[0x4000] = bank
            g.gb.memory[address + offset] ^= 1
            hits.append(address)
        point = g.symbol("StorageV2_CommitD3.capture_done")
        g.gb.hook_register(*point, corrupt, None)
        try:
            name = "StorageV2_CommitD3ScopedCaptured" if scoped else "StorageV2_CommitD3"
            c, a, *_ = invoke_v2(g, name, hl=0)
        finally:
            g.gb.hook_deregister(*point)
        assert hits == [address]
        assert c and a == 4
        assert read_wram5(g, g.symbol("wStorageSessionFlags")[1], 1) == b"\0"
        assert read_sram(g, bank, address + 31, 1) == b"\0"
        assert read_sram(g, *g.symbol(source), 5381) == old
        assert not invoke_v2(g, "StorageV2_CommitD3")[0]


@pytest.mark.parametrize("previous", [0, 1, 2])
def test_core_late_unchecksummed_flags_are_checked_before_publication(previous):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        for _ in range(previous):
            assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        target = "sV2CoreImageB" if previous == 1 else "sV2CoreImageA"
        bank, address = g.symbol(target)
        hits = []
        def corrupt(_):
            if g.gb.register_file.HL == address + 32 and g.gb.memory[address + 31] == 0:
                g.gb.memory[address + 30] = 1
                hits.append(address)
        point = g.symbol("StorageCRC32")
        g.gb.hook_register(*point, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD3")
        finally:
            g.gb.hook_deregister(*point)
        assert hits == [address] and c and a == 4
        assert read_sram(g, bank, address + 31, 1) == b"\0"


@pytest.mark.parametrize("previous", [0, 1, 2])
@pytest.mark.parametrize("bump", [0, 1])
def test_facility_late_unchecksummed_flags_match_intended_value(previous, bump):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        invoke_v2(g, "StorageV2_InitBoxes")
        invoke_v2(g, "StorageV2_CommitD3")
        for _ in range(previous):
            assert not invoke_v2(g, "StorageV2_CommitD2")[0]
        target = "sV2TFImageB" if previous == 1 else "sV2TFImageA"
        source = "sV2TFImageA" if previous == 1 else "sV2TFImageB"
        bank, address = g.symbol(target)
        old = read_sram(g, *g.symbol(source), 916)
        hits = []
        def corrupt(_):
            g.gb.memory[0x4000] = bank
            g.gb.memory[address + 18] ^= 1
            hits.append(address)
        point = g.symbol("StorageV2_CommitD2.capture_done")
        g.gb.hook_register(*point, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD2", a=bump)
        finally:
            g.gb.hook_deregister(*point)
        assert hits == [address] and c and a == 4
        assert read_sram(g, bank, address + 19, 1) == b"\0"
        assert read_sram(g, *g.symbol(source), 916) == old
        assert not invoke_v2(g, "StorageV2_CommitD2", a=bump)[0]
