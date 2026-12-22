"""Palette overrides are found by scanning entries for the species' 16-bit index
(low byte, then the flags byte with the high byte in bits 2-7); index 0 marks
an entry for removal."""

import pytest

from harness import Game

SIZE = 10
HIGH_SHIFT = 2
EGG = 0xFFFE  # its reserved index


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def entry(index, flags=0, colors=None):
    colors = colors if colors is not None else bytes(range(index & 0xFF, (index & 0xFF) + 8))
    return bytes([index & 0xFF, flags | (index >> 8) << HIGH_SHIFT]) + bytes(c & 0xFF for c in colors)


def store(*entries):
    data = b"".join(entries)
    return {"wMonPalOverrideCount": bytes([len(entries)]), "wMonPalOverrideEntries": data}


def entry_address(game, n):
    return game.symbol("wMonPalOverrideEntries")[1] + n * SIZE


def find(game, species, writes):
    return game.call("FindMonPalOverride", A=game.mon_id(species), B=0x12, C=0x34, wram_bank=5, writes=writes)


def test_find_compares_the_high_byte(game):
    # index 300 shares its low byte with species 44
    writes = store(entry(300, 1), entry(44, 2), entry(7))
    regs = find(game, 44, writes)
    assert not regs["carry"] and regs["HL"] == entry_address(game, 1)
    assert (regs["B"], regs["C"]) == (0x12, 0x34)
    regs = find(game, 7, writes)
    assert not regs["carry"] and regs["HL"] == entry_address(game, 2)


@pytest.mark.parametrize("species", [8, EGG, 0x2C + 1])
def test_find_misses(game, species):
    regs = find(game, species, store(entry(300), entry(7)))
    assert regs["carry"]
    assert (regs["B"], regs["C"]) == (0x12, 0x34)


def test_find_with_no_entries(game):
    assert find(game, 7, {"wMonPalOverrideCount": b"\0"})["carry"]


def test_remove_marked_keeps_index_256(game):
    writes = store(entry(256, 1), entry(0), entry(9))
    regs = game.call("MonPalOverrides_RemoveMarked", wram_bank=5, writes=writes,
                     reads=[("wMonPalOverrideCount", 1), ("wMonPalOverrideEntries", 2 * SIZE)])
    assert regs["wMonPalOverrideCount"][0] == 2
    assert regs["wMonPalOverrideEntries"] == entry(256, 1) + entry(9)


def test_palette_pointer_uses_the_override(game):
    writes = store(entry(300), entry(25))
    regs = game.call("_GetMonPalettePointer", A=game.mon_id(25), D=0x56, E=0x78, writes=writes)
    assert regs["HL"] == entry_address(game, 1) + 2
    assert (regs["A"], regs["D"], regs["E"]) == (game.mon_id(25), 0x56, 0x78)
    rom = game.call("GetMonROMPalettePointer", A=game.mon_id(26))["HL"]
    regs = game.call("_GetMonPalettePointer", A=game.mon_id(26), D=0x56, E=0x78, writes=writes)
    assert regs["HL"] == rom
    assert (regs["A"], regs["D"], regs["E"]) == (game.mon_id(26), 0x56, 0x78)


def test_ensure_entry_stores_the_index(game):
    regs = game.call("MonPalEdit_EnsureEntry", writes={**store(entry(300)), "wCurPartySpecies": bytes([200])},
                     reads=[("wMonPalOverrideCount", 1)])
    assert not regs["carry"]
    game.gb.memory[0xFF70] = 5
    data = bytes(game.gb.memory[entry_address(game, 1) + i] for i in range(2))
    assert regs["wMonPalOverrideCount"][0] == 2
    assert data == bytes([200, 0])
