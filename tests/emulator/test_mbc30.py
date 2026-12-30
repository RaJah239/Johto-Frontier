"""The 4 MB ROM: header, high banks, and the startup check for emulators without an MBC30."""

import re
import shutil

import pytest

from harness import ROM, ROOT, Game
from test_battle import call_rom_routine

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"
BANK = 0x4000
MB = 1024 * 1024


def patched(tmp_path, data):
    """A Game's ROM file with data, beside the built ROM's symbols."""
    rom = tmp_path / "patched.gbc"
    rom.write_bytes(data)
    shutil.copy(ROM.with_suffix(".sym"), rom.with_suffix(".sym"))
    return rom


def masked_to_7_bits(data):
    """Bank n reads as bank n & $7f, as on Gambatte."""
    return data[:2 * MB] * 2


def cut_to_2_mb(data):
    """A plain 2 MB MBC3 ROM: PyBoy itself then uses a 7-bit bank register."""
    rom = bytearray(data[:2 * MB])
    rom[0x148] = 6
    rom[0x149] = 3  # 32 KB of SRAM
    rom[0x14D] = (rom[0x14D] + 1 + 2) & 0xFF  # header checksum
    return bytes(rom)


@pytest.mark.parametrize("path", (ROM, DEBUG_ROM), ids=("release", "debug"))
def test_header_is_a_4_mb_mbc3_with_rtc(path):
    data = path.read_bytes()
    assert len(data) == 4 * MB
    assert data[0x147] == 0x10  # MBC3+TIMER+RAM+BATTERY, an MBC30 by its size
    assert data[0x148] == 7     # 4 MB
    assert data[0x149] == 5     # 64 KB of SRAM
    header = 0
    for byte in data[0x134:0x14D]:
        header = (header - byte - 1) & 0xFF
    assert data[0x14D] == header
    assert int.from_bytes(data[0x14E:0x150], "big") == (sum(data) - data[0x14E] - data[0x14F]) & 0xFFFF


@pytest.mark.parametrize("path", (ROM, DEBUG_ROM), ids=("release", "debug"))
def test_marker_differs_from_the_bank_a_7_bit_register_reads(path):
    text = (ROOT / "constants/hardware_constants.asm").read_text(encoding="utf-8")
    marker = int(re.search(r"DEF MBC30_MARKER EQU \$(\w+)", text).group(1), 16).to_bytes(2, "little")
    data = path.read_bytes()
    assert data[255 * BANK:255 * BANK + 2] == marker
    assert data[127 * BANK:127 * BANK + 2] != marker
    assert b"\0\0" != marker != b"\xff\xff"  # unmapped banks


def test_farcall_reaches_a_high_bank_and_returns(tmp_path):
    data = bytearray(ROM.read_bytes())
    # bank $85: ld b, $85 / ret. Bank $05, which a 7-bit register reads, differs.
    data[0x85 * BANK:0x85 * BANK + 3] = b"\x06\x85\xc9"
    assert data[0x05 * BANK:0x05 * BANK + 3] != b"\x06\x85\xc9"
    with Game(patched(tmp_path, data)) as game:
        game.hook("TryLoadSaveData")
        game.until(lambda: "TryLoadSaveData" in game.hits, limit=2000)  # past the boot ROM
        call_rom_routine(game, "FarCall_hl", a=0x85, hl=0x4000)
        assert game.gb.register_file.B == 0x85
        # FarCall_hl put back the bank it was called from
        assert game.gb.memory[game.symbol("hROMBank")[1]] == game.symbol("FarCall_hl")[0]
        call_rom_routine(game, "GetFarWord", a=0x85, hl=0x4000)
        assert game.gb.register_file.HL == 0x8506


def test_supported_emulator_boots_past_the_check():
    with Game() as game:
        for name in ("CheckMBC30", "CheckMBC30.unsupported", "TryLoadSaveData", "_TitleScreen"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        assert {"CheckMBC30", "TryLoadSaveData"} <= game.hits
        assert "CheckMBC30.unsupported" not in game.hits


@pytest.mark.parametrize("break_rom", (masked_to_7_bits, cut_to_2_mb))
def test_unsupported_emulator_shows_the_message_and_keeps_the_save(tmp_path, break_rom):
    rom = break_rom(ROM.read_bytes())
    save = bytes(range(256)) * ({3: 4, 5: 8}[rom[0x149]] * 0x2000 // 256)
    with Game(patched(tmp_path, rom), ram=save) as game:
        for name in ("CheckMBC30.unsupported", "TryLoadSaveData", "_TitleScreen"):
            game.hook(name)
        game.until(lambda: "CheckMBC30.unsupported" in game.hits, limit=2000)
        game.tick(60)
        check_page(game, PAGE_1, tmp_path / "page1.png")
        game.press("start", 2, 30)  # only A turns the page
        check_page(game, PAGE_1, tmp_path / "page1.png")
        game.press("a", 60, 30)  # once per press, however long
        check_page(game, PAGE_2, tmp_path / "page2.png")
        game.press("a", 2, 30)
        check_page(game, PAGE_1, tmp_path / "page1.png")
        for _ in range(60):  # buttons do not get past it
            game.press("a", 2, 8)
            game.press("start", 2, 8)
        assert game.hits == {"CheckMBC30.unsupported"}
        ram, _ = game.export_cartridge()
    # Init clears the first 32 bytes of sScratch on every boot; nothing else changes.
    assert ram[32:] == save[32:]


PAGE_1 = ("This emulator or", "flashcart does not", "support the MBC30", "cartridge type.", "",
          "Please switch to", "one that does.", "", "A: Next page")
PAGE_2 = ("Try SameBoy, mGBA,", "BGB or any other", "that supports", "MBC30.", "",
          "In RetroArch, use", "the mGBA or", "SameBoy core.", "A: Previous page")


def check_page(game, lines, png):
    """Exactly these lines are on the tilemap and the visible background map, in dark on light."""
    expected = "".join(" " * 20 + f" {line}".ljust(20) for line in lines)
    expected = bytes(charmap(c) for c in expected)
    assert game.read("wTilemap", 20 * 18) == expected
    for y in range(18):
        row = 0x9800 + 32 * y
        assert bytes(game.gb.memory[0, row:row + 20]) == expected[20 * y:20 * y + 20]
    game.screenshot(png)  # renders a frame
    levels = [level for _, level in game.gb.screen.image.convert("L").getcolors()]
    assert min(levels) < 64 and max(levels) > 192


def charmap(char):
    if char.isupper():
        return 0x80 + ord(char) - ord("A")
    if char.islower():
        return 0xA0 + ord(char) - ord("a")
    if char.isdigit():
        return 0xF6 + int(char)
    return {" ": 0x7F, ":": 0x9C, ".": 0xE8, ",": 0xF4}[char]


def test_farjp_flag_is_in_the_address_not_the_bank():
    """farjp marks bit 15 of the address, so the bank byte is free for all 256 banks."""
    text = (ROOT / "macros/farcall.asm").read_text(encoding="utf-8")
    body = re.search(r"MACRO farjp\b.*?ENDM", text, re.S).group(0)
    assert "dwb \\1 | $8000, BANK(\\1)" in body
    assert "< $80" not in text
