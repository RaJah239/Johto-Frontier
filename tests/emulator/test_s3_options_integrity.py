"""D1 must checksum intended options, never legitimise a late draft fault."""
import zlib

import pytest

from harness import Game
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import invoke_v2, read_sram, write_wram5
from test_s2e_domains_2pc import clear_all_sram


@pytest.mark.parametrize("previous", [0, 1, 2])
@pytest.mark.parametrize("offset", [0, 4, 6, 14, 16, 31])
def test_d1_late_draft_fault_cannot_be_resealed(previous, offset):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        write_wram5(g, 0xD600, bytes(range(16)))
        for _ in range(previous):
            assert not invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)[0]
        target = "sV2OptImageB" if previous == 1 else "sV2OptImageA"
        old_name = "sV2OptImageA" if previous == 1 else "sV2OptImageB"
        old = read_sram(g, *g.symbol(old_name), 32)
        address = g.symbol(target)[1]
        hits = []
        def corrupt(_):
            if (not hits and g.gb.register_file.HL == address
                    and g.gb.memory[address + 15] == 0):
                g.gb.memory[address + offset] ^= 1
                hits.append(address)
        point = g.symbol("StorageV2_ComputeD1CRC32")
        g.gb.hook_register(*point, corrupt, None)
        try:
            c, a, *_ = invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)
        finally:
            g.gb.hook_deregister(*point)
        assert hits == [address]
        assert c and a == 4
        assert read_sram(g, 0, address + 15, 1) == b"\0"
        assert read_sram(g, *g.symbol(old_name), 32) == old
        # A clean retry must still commit the intended body and CRC.
        assert not invoke_v2(g, "StorageV2_CommitD1", hl=0xD600)[0]
        raw = read_sram(g, 0, address, 32)
        assert raw[16:] == bytes(range(16))
        assert int.from_bytes(raw[10:14], "little") == zlib.crc32(raw[:10] + raw[16:])
