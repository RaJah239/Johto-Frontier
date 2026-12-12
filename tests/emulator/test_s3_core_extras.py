"""Opaque Core owners: independent payload/CRC, bounded load and scope checks."""
import random
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import read_sram, write_sram, read_wram5, write_wram5
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s3_core_overlay import prepare
from test_s3_game_owner import ROM, call


def live_fields(g, marker=99):
    rng = random.Random(0x53_E3)
    values = {"hRandomState": rng.randbytes(4), "wBagCursors": rng.randbytes(17),
              "wGGBagStash": bytes([marker]) + rng.randbytes(260),
              "wCrystalData": rng.randbytes(7)}
    for name, data in values.items():
        if name == "hRandomState":
            address = g.symbol(name)[1]
            g.gb.memory[address:address + 4] = data
        else:
            g.write(name, data)
    return values


def intended(body, values):
    result = bytearray(body)
    for offset, data in ((2966, values["hRandomState"]),
                         (3324, b"\x63" + values["wBagCursors"]),
                         (3342, values["wGGBagStash"]),
                         (5283, values["wCrystalData"])):
        result[offset - 32:offset - 32 + len(data)] = data
    return result


@pytest.mark.parametrize("extra", [0, 1])
@pytest.mark.parametrize("marker", [0, 99])
def test_core_extras_commit_payload_nonmutation_and_roundtrip(extra, marker):
    with Game(ROM) as g:
        clear_all_sram(g)
        assert not call(g, "StorageV2_InitBoxes")[0]
        assert not call(g, "StorageV2_CommitD3")[0]
        if extra:
            assert not call(g, "StorageV2_CommitD3")[0]
        source = "sV2CoreImageB" if extra else "sV2CoreImageA"
        target = "sV2CoreImageA" if extra else "sV2CoreImageB"
        old = read_sram(g, *g.symbol(source), 5381)
        values = live_fields(g, marker)
        g.write("wOptions", bytes([0x6A]) * 7)
        g.write("wOptions5", b"\xA6")
        canary = bytes(range(64))
        g.gb.memory[0xC000:0xC040] = canary
        _, capture = g.symbol("StorageV2_TestCoreExtrasCapture")
        assert not call(g, "StorageV2_CommitD3ScopedCaptured", hl=capture, wram_bank=3)[0]
        assert bytes(g.gb.memory[0xC000:0xC040]) == canary
        raw = read_sram(g, *g.symbol(target), 5381)
        expected = intended(old[32:], values)
        assert raw[32:] == expected
        assert int.from_bytes(raw[16:20], "little") == zlib.crc32(expected)
        assert read_sram(g, *g.symbol(source), 5381) == old
        for name, data in values.items():
            actual = (bytes(g.gb.memory[g.symbol(name)[1]:g.symbol(name)[1] + 4])
                      if name == "hRandomState" else g.read(name, len(data)))
            assert actual == data
            if name == "hRandomState":
                address = g.symbol(name)[1]
                g.gb.memory[address:address + 4] = bytes(4)
            else:
                g.write(name, bytes(len(data)))
        assert not call(g, "StorageV2_ValidateD3", a=extra ^ 1)[0]
        bank = g.symbol(target)[0]
        assert not call(g, "StorageV2_LoadCoreExtras", a=bank)[0]
        for name, data in values.items():
            actual = (bytes(g.gb.memory[g.symbol(name)[1]:g.symbol(name)[1] + 4])
                      if name == "hRandomState" else g.read(name, len(data)))
            assert actual == data
        assert g.read("wOptions", 7) == bytes([0x6A]) * 7
        assert g.read("wOptions5", 1) == b"\xA6"


def test_core_extras_preserve_both_nonzero_gs_flags_and_independent_crc():
    with Game(ROM) as g:
        bank, base, expected = prepare(g)
        for offset, value in ((5282, 0xA3), (5290, 0x5C)):
            write_sram(g, bank, base + offset, bytes([value]))
            expected[offset - 32] = value
        write_wram5(g, g.symbol("wStorageDraftCRC")[1],
                    (zlib.crc32(expected) ^ 0xFFFFFFFF).to_bytes(4, "little"))
        values = live_fields(g)
        assert not call(g, "StorageV2_CaptureCoreExtras", a=bank)[0]
        expected = intended(expected, values)
        assert read_sram(g, bank, base + 32, 5349) == expected
        crc = int.from_bytes(read_wram5(g, g.symbol("wStorageDraftCRC")[1], 4), "little")
        assert crc ^ 0xFFFFFFFF == zlib.crc32(expected)
        assert not call(g, "StorageV2_SealStreamedD3", a=1)[0]


@pytest.mark.parametrize("marker", [1, 98, 255])
def test_core_extras_bad_live_stash_cannot_publish(marker):
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        call(g, "StorageV2_CommitD3")
        live_fields(g, marker)
        old = read_sram(g, *g.symbol("sV2CoreImageA"), 5381)
        _, capture = g.symbol("StorageV2_TestCoreExtrasCapture")
        assert call(g, "StorageV2_CommitD3ScopedCaptured", hl=capture)[0]
        assert read_sram(g, *g.symbol("sV2CoreImageA"), 5381) == old
        assert read_sram(g, 0, g.symbol("sV2CoreImageB")[1] + 31, 1) == b"\0"


@pytest.mark.parametrize("offset,value", [(3324, 0), (3342, 1)])
def test_core_extras_semantic_preflight_precedes_all_live_publication(offset, value):
    with Game(ROM) as g:
        bank, base, _ = prepare(g)
        live_fields(g)
        assert not call(g, "StorageV2_CaptureCoreExtras", a=bank)[0]
        assert not call(g, "StorageV2_SealStreamedD3", a=1)[0]
        # Deliberately bypass envelope admission to isolate semantic preflight.
        write_sram(g, bank, base + offset, bytes([value]))
        before = live_fields(g, marker=0)
        sram = snapshot_all_sram(g)
        assert call(g, "StorageV2_LoadCoreExtras", a=bank)[0]
        assert snapshot_all_sram(g) == sram
        for name, data in before.items():
            actual = (bytes(g.gb.memory[g.symbol(name)[1]:g.symbol(name)[1] + 4])
                      if name == "hRandomState" else g.read(name, len(data)))
            assert actual == data
