"""Real Game-owner serializer on the V2 layout; static/mapped fixture, no UI."""
import zlib

import pytest

from harness import Game, ROOT
from test_s2c_alloc_cow import invoke_v2, read_sram, write_wram5
from test_s2e_domains_2pc import clear_all_sram
from test_storage_images import game_owner_fixture, game_fields, install_storage_catalog, set_species_bindings

ROM = ROOT / "tests/storage/storage_v2_game.gbc"


def call(g, name, **kwargs):
    # Direct invocation must establish the real bank bookkeeping used by the
    # production BetterFarCall code linked into this fixture.
    bank, _ = g.symbol(name)
    g.gb.memory[g.symbol("hROMBank")[1]] = bank
    return invoke_v2(g, name, limit=1000, double_speed=True, **kwargs)


@pytest.mark.parametrize("mode", [0, 1])
@pytest.mark.parametrize("count,hidden,daycare,lady", [(6, 0, 0x61, 1), (1, 0, 0, 0),
                                                     (1, 1, 0x40, 0), (1, 2, 0x21, 1),
                                                     (1, 6, 1, 0), (0, 0, 0, 1)])
def test_s3_game_owner_roundtrip_and_full_word_identity_oracle(mode, count, hidden, daycare, lady):
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        call(g, "StorageV2_CommitD3")
        install_storage_catalog(g)
        words = game_owner_fixture(g, count=count, hidden=hidden, mode=mode, daycare=daycare, lady=lady)
        before = g.read("wPlayerData", 2934)
        write_wram5(g, 0xD601, bytes([mode, hidden]))
        _, capture = g.symbol("StorageV2_TestGameCapture")
        result = call(g, "StorageV2_CommitD3Captured", hl=capture)
        assert not result[0], result
        assert g.read("wPlayerData", 2934) == before
        bank, base = g.symbol("sV2CoreImageB")
        body = read_sram(g, bank, base + 32, 5349)
        assert read_sram(g, bank, base + 16, 4) == zlib.crc32(body).to_bytes(4, "little")
        serialized = body[:2934]
        origin = g.symbol("wPlayerData")[1]
        fields = game_fields(g)
        actual = hidden or count
        intended = bytearray(before)
        high_offset = 0xDBC5 - origin
        intended[high_offset:high_offset + 55] = bytes(55)
        for index, address in enumerate(fields):
            got = serialized[address - origin] | serialized[0xDBC5 - origin + index] << 8
            if index < 30:
                expected = words[index // 5] if index % 5 == 0 else [1, 42, 253, 0][index % 5 - 1]
                if index // 5 >= actual:
                    expected = 0
            elif index < 50:
                owner, field = divmod(index - 30, 5)
                owned = [daycare & 1, lady & 1, daycare & 0x60, True][owner]
                expected = (words[6 + owner] if field == 0 else [253, 42, 0, 1][field - 1]) if owned else 0
            elif index == 53:
                expected = 0 if not hidden else (words[1] if hidden > 1 else 65535)
            else:
                expected = words[10 + (index - 50 if index < 53 else 3)]
            assert got == expected, (index, got, expected)
            intended[address - origin] = expected & 255
            intended[high_offset + index] = expected >> 8
        tags = g.symbol("wPartySpecies")[1] - origin
        for index in range(7):
            if index == 6 or index == actual or (hidden and index == 1):
                intended[tags + index] = 255
            elif index > actual:
                intended[tags + index] = 0
            else:
                intended[tags + index] = 1
        assert serialized == intended
        set_species_bindings(g, [200] * 14)
        assert not call(g, "StorageCheckGame", a=0)[0]
        g.write("wPlayerData", bytes([0x69]) * 2934)
        refused = call(g, "StorageLoadGame", a=0)[0]
        assert refused == bool(mode)  # this fixture has the static loader
        if mode:
            assert g.read("wPlayerData", 2934) == bytes([0x69]) * 2934
        else:
            restored = g.read("wPlayerData", 2934)
            for index, address in enumerate(fields):
                assert restored[address - origin] == serialized[address - origin], index


@pytest.mark.parametrize("damage", ["count", "party_tag", "name"])
def test_s3_game_owner_failure_keeps_committed_source_and_refuses_publication(damage):
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        call(g, "StorageV2_CommitD3")
        install_storage_catalog(g)
        game_owner_fixture(g)
        if damage == "count":
            g.write("wPartyCount", b"\7")
        elif damage == "party_tag":
            g.write("wPartySpecies", b"\x7E")
        else:
            g.write("wPartyMon1Nickname", bytes([0x80]) * 11)
        frozen = g.read("wPlayerData", 2934)
        source = read_sram(g, 1, 0xA000, 5381)
        write_wram5(g, 0xD601, bytes(2))
        _, capture = g.symbol("StorageV2_TestGameCapture")
        assert call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        bank, base = g.symbol("sV2CoreImageB")
        assert read_sram(g, bank, base + 31, 1) == b"\0"
        assert read_sram(g, 1, 0xA000, 5381) == source
        assert g.read("wPlayerData", 2934) == frozen
