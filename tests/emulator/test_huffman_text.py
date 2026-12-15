"""Huffman text compression (engine/text/huffman.asm, home/text.asm).

Compressed text in ROM prints the same characters as the decoder tables give.
A "<CTXT>" or "<HFCONT>" byte in a RAM string is a plain tile: the string prints
up to its "@" and the routine returns.
"""
import os
import re
import sys

import pytest

from harness import ROM, Game

sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "..", "tools"))
import huffman  # noqa: E402

SYM = os.path.splitext(ROM)[0] + ".sym"
CTXT, HFCONT, END, SPACE = 0x01, 0x02, 0x50, 0x7F
A, B = 0x80, 0x81


def place_string(game, string_address, rom_bank, tilemap_offset=0):
    """Run PlaceString on the string at string_address (in rom_bank), writing to
    the tilemap at tilemap_offset. Isolated routine probe: reload afterwards."""
    gb = game.gb
    stack_top = game.symbol("wStackTop")[1]
    tilemap = game.symbol("wTilemap")[1] + tilemap_offset
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = rom_bank
    gb.memory[game.symbol("hROMBank")[1]] = rom_bank
    gb.memory[0, 0x100:0x102] = [0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0, 1]
    gb.register_file.SP = stack_top - 2
    gb.register_file.PC = game.symbol("PlaceString")[1]
    gb.register_file.D, gb.register_file.E = string_address >> 8, string_address & 0xFF
    gb.register_file.HL = tilemap
    for _ in range(400):
        gb.tick(1, False)
        if gb.register_file.PC == 0x100:
            return True
    return False


@pytest.fixture(scope="module")
def game():
    with Game() as g:
        g.tick(120)
        yield g


def row(game, offset, length=20):
    return list(game.read("wTilemap", offset + length)[offset:])


@pytest.mark.parametrize("marker", [CTXT, HFCONT])
def test_markers_in_a_ram_string_are_tiles(game, marker):
    game.write("wTilemap", bytes([SPACE]) * 360)
    game.write("wStringBuffer1", bytes([A, marker, B, END]))
    assert place_string(game, game.symbol("wStringBuffer1")[1], 1), "PlaceString did not return"
    assert row(game, 0)[:5] == [A, marker, B, SPACE, SPACE]


def compressed_labels():
    rom = open(ROM, "rb").read()
    for line in open(SYM):
        m = re.match(r"^([0-9a-f]{2}):([0-9a-f]{4}) ([^.\s]*Text)$", line)
        if not m:
            continue
        bank, addr = int(m.group(1), 16), int(m.group(2), 16)
        if addr < 0x4000 or bank == 0:
            continue
        off = bank * 0x4000 + addr - 0x4000
        if rom[off] == 0x00 and rom[off + 1] == CTXT:
            yield m.group(3), bank, addr, off, rom


def test_compressed_rom_text_prints_what_the_tables_decode(game):
    tables = huffman.load_tables()
    snapshot = game.save_state()
    checked = 0
    for label, bank, addr, off, rom in compressed_labels():
        decoded, _ = tables.decode(rom[off + 1:off + 400] + bytes(8), 0)
        plain = []
        for byte in decoded:
            if byte != SPACE and not 0x80 <= byte <= 0xFF:
                break
            plain.append(byte)
        plain = plain[:18]
        if len(plain) < 6:
            continue
        game.load_state(snapshot)  # the previous probe may not have returned
        game.write("wTilemap", bytes([SPACE]) * 360)
        place_string(game, addr + 1, bank)  # long texts wait for a button: no return check
        assert row(game, 0)[:len(plain)] == plain, label
        checked += 1
        if checked == 25:
            break
    assert checked >= 10, checked
