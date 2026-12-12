"""Palette owner serialization and mapped semantic pointers on split domains."""
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import read_sram, write_sram
from test_s2e_domains_2pc import clear_all_sram
from test_s3_game_owner import ROM, call
from test_storage_images import install_storage_catalog


def setup(g, extra=0):
    clear_all_sram(g)
    call(g, "StorageV2_InitBoxes")
    call(g, "StorageV2_CommitD3")
    if extra:
        call(g, "StorageV2_CommitD3")
    install_storage_catalog(g)


@pytest.mark.parametrize("count", [0, 1, 2, 32])
@pytest.mark.parametrize("high", [False, True])
@pytest.mark.parametrize("extra", [0, 1])
def test_s3_palette_intended_payload_and_static_load_boundary(count, high, extra):
    with Game(ROM) as g:
        setup(g, extra)
        words = [1, 257, 256, 254, 255, 511, 512, *range(2, 27)] if high else list(range(1, 33))
        keys = b"".join(word.to_bytes(2, "little") for word in words[:count]) + bytes((32 - count) * 2)
        entries = b"".join(bytes([word & 255, index % 4]) + bytes(range(index, index + 8))
                           for index, word in enumerate(words[:count])) + bytes([0xCC] * ((32 - count) * 10))
        g.write("wMonPalOverrideCount", bytes([count]))
        g.write("wMonPalOverrideIndexKeys", keys)
        g.write("wMonPalOverrideEntries", entries)
        g.write("wMonPalEditSpeciesIndex", b"\xCD\xAB")
        _, capture = g.symbol("StorageV2_TestPaletteCapture")
        assert not call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        name = "sV2CoreImageA" if extra else "sV2CoreImageB"
        bank, base = g.symbol(name)
        body = read_sram(g, bank, base + 32, 5349)
        wire = b"".join(word.to_bytes(2, "little") + entries[index * 10 + 1:(index + 1) * 10]
                        for index, word in enumerate(words[:count])) + bytes((32 - count) * 11)
        expected = bytes([count, 99]) + wire
        offset = g.symbol(name + "Palettes")[1] - base - 32
        assert body[offset:offset + 354] == expected
        assert int.from_bytes(read_sram(g, bank, base + 16, 4), "little") == zlib.crc32(body)
        assert g.read("wMonPalOverrideIndexKeys", 64) == keys
        assert g.read("wMonPalOverrideEntries", 320) == entries
        assert g.read("wMonPalEditSpeciesIndex", 2) == b"\xCD\xAB"
        g.write("wMonPalOverrideCount", b"\0")
        g.write("wMonPalOverrideIndexKeys", bytes(64))
        g.write("wMonPalOverrideEntries", bytes([0x69]) * 320)
        refused = call(g, "StorageLoadPalettes", a=bank)[0]
        expect_refusal = high and count >= 2
        assert refused == expect_refusal
        if expect_refusal:
            assert g.read("wMonPalOverrideCount", 1) == b"\0"
            assert g.read("wMonPalOverrideEntries", 320) == bytes([0x69]) * 320
        else:
            assert g.read("wMonPalOverrideCount", 1) == bytes([count])
            assert g.read("wMonPalOverrideIndexKeys", 64) == keys
            assert g.read("wMonPalOverrideEntries", 320) == entries[:count * 10] + bytes((32 - count) * 10)


@pytest.mark.parametrize("box", [17, 18])
def test_s3_owner_metadata_checker_covers_new_boxes(box):
    with Game(ROM) as g:
        setup(g)
        assert not call(g, "StorageSelectImage", a=1)[0]
        assert not call(g, "StorageCheckDirectoryMetadata", a=1)[0]
        base = g.symbol("sV2CoreImageADirectory")[1]
        write_sram(g, 1, base + (box - 1) * 33 + 23, bytes([0x80]) * 9)
        # This semantic gate is independent of the envelope CRC gate.
        assert call(g, "StorageCheckDirectoryMetadata", a=1)[0]


@pytest.mark.parametrize("damage", ["count", "duplicate", "flags"])
def test_s3_invalid_palette_source_cannot_be_published(damage):
    with Game(ROM) as g:
        setup(g)
        g.write("wMonPalOverrideCount", bytes([33 if damage == "count" else 2]))
        g.write("wMonPalOverrideIndexKeys", b"\1\0\1\0" if damage == "duplicate" else b"\1\0\2\0")
        entries = bytearray(320)
        if damage == "flags":
            entries[1] = 4
        g.write("wMonPalOverrideEntries", entries)
        source = read_sram(g, *g.symbol("sV2CoreImageA"), 5381)
        _, capture = g.symbol("StorageV2_TestPaletteCapture")
        assert call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        assert read_sram(g, *g.symbol("sV2CoreImageA"), 5381) == source
        bank, base = g.symbol("sV2CoreImageB")
        assert read_sram(g, bank, base + 31, 1) == b"\0"


@pytest.mark.parametrize("slot", [0, 5, 6, 15])
@pytest.mark.parametrize("high", [False, True])
def test_s3_mail_word_read_and_static_publication_use_new_core_offsets(slot, high):
    with Game(ROM) as g:
        setup(g)
        source = bytearray(range(47))
        source[32], source[40], source[45], source[46] = 0x50, 0x50, 0 if high else 1, 0x9E
        canonical = source + bytes([1 if high else 0])
        bank, mail = g.symbol("sV2StorageMail")
        write_sram(g, bank, mail + 288, b"\x0A")
        write_sram(g, bank, mail + slot * 48 + (slot >= 6), canonical)
        assert not call(g, "StorageV2_CommitD3")[0]
        assert not call(g, "StorageCheckMail", a=0)[0]
        g.gb.memory[0xFF70] = 1
        g.gb.memory[0xD000:0xD02F] = bytes([0x69]) * 47
        g.gb.memory[0xFF70] = 5
        refused = call(g, "StorageLoadMailMessage", a=0, bc=slot, de=0xD000)[0]
        assert refused == high
        g.gb.memory[0xFF70] = 1
        assert bytes(g.gb.memory[0xD000:0xD02F]) == (bytes([0x69]) * 47 if high else bytes(source))


@pytest.mark.parametrize("extra", [0, 1])
def test_s3_tower_history_reader_selects_tf_domain_without_word_truncation(extra):
    with Game(ROM) as g:
        setup(g)
        words = [1, 257, 256, 512, 511, 254]
        bank, tower = g.symbol("sV2StorageTower")
        payload = bytes([3, 4, 1, 2, 3, 4, 5, 6]) + b"".join(word.to_bytes(2, "little") for word in words)
        write_sram(g, bank, tower, payload)
        assert not call(g, "StorageV2_CommitD2")[0]
        if extra:
            assert not call(g, "StorageV2_CommitD2")[0]
        name = "sV2TFImageB" if extra else "sV2TFImageA"
        bank, base = g.symbol(name)
        assert not call(g, "StorageCheckTower", a=bank)[0]
        _, _, pointer, *_ = call(g, "StorageOffsetPointer", de=0x1699)
        assert pointer == base + 896
        assert read_sram(g, bank, pointer, 12) == payload[8:]
        write_sram(g, bank, pointer, (513).to_bytes(2, "little"))
        assert call(g, "StorageCheckTower", a=bank)[0]
