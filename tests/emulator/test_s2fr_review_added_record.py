"""Independent S2f-R review: CRC16-valid corruption before pool publication."""

import pytest

from harness import Game
from test_s2a_packed45 import ref_crc16
from test_s2b_layout_pools import V2_ROM
from test_s2c_alloc_cow import (
    V2_STAGE, invoke_v2, make_test_mon, read_sram, ref_pool_phys_addr, write_sram,
)
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram


@pytest.mark.xfail(strict=True, reason="S2f-R blocker: new CRC16-valid damage is sealed into pool metadata")
@pytest.mark.parametrize("fresh", [False, True], ids=["incremental", "first-save"])
def test_added_crc16_collision_must_not_be_legitimized(fresh):
    with Game(V2_ROM) as g:
        clear_all_sram(g)
        assert not invoke_v2(g, "StorageV2_InitBoxes")[0]
        if not fresh:
            assert not invoke_v2(g, "StorageV2_CommitD3")[0]
        assert not invoke_v2(
            g, "StorageV2_WriteBoxSlot", bc=0x0101,
            hl=V2_STAGE, data=make_test_mon(200),
        )[0]
        bank, addr = ref_pool_phys_addr(0, 1)
        original = read_sram(g, bank, addr, 45)
        damaged = bytearray(original)
        # CRC16 generator x^16 + x^12 + x^5 + 1: a four-bit payload
        # error with unchanged checksum bytes. No checksum is rewritten.
        for offset, mask in ((4, 0x01), (5, 0x10), (6, 0x21)):
            damaged[offset] ^= mask
        assert damaged != original
        assert damaged[43:] == original[43:]
        assert ref_crc16(damaged[:43]) == ref_crc16(original[:43])
        write_sram(g, bank, addr, damaged)
        carry, code, *_ = invoke_v2(g, "StorageV2_CommitD3")
        if carry:
            return  # Safe refusal is acceptable.
        assert code == 0
        # Pool verification currently treats the damaged bytes as healthy.
        carry, code, *_ = invoke_v2(g, "StorageV2_VerifyAndRecoverPool", a=int(not fresh), bc=0)
        assert not carry and code == 0
        saved = snapshot_all_sram(g)

    # New emulator and entirely cleared volatile RAM; retain only test SRAM.
    with Game(V2_ROM) as rebooted:
        for ram_bank, data in enumerate(saved):
            write_sram(rebooted, ram_bank, 0xA000, data)
        rebooted.gb.memory[0xC000:0xD000] = bytes(0x1000)
        for ram_bank in range(1, 8):
            rebooted.gb.memory[0xFF70] = ram_bank
            rebooted.gb.memory[0xD000:0xE000] = bytes(0x1000)
        carry, code, *_ = invoke_v2(rebooted, "StorageV2_ColdLoadSelect")
        directory_bank, directory_addr = rebooted.symbol("sV2StorageDirectory")
        loaded_entry = read_sram(rebooted, directory_bank, directory_addr, 1)[0]
        assert carry or loaded_entry == 0 or read_sram(rebooted, bank, addr, 45) == original, (
            f"CRC16-valid damaged record accepted after cold boot: A={code}; "
            "pool CRC32 and parity were generated from damaged SRAM"
        )
