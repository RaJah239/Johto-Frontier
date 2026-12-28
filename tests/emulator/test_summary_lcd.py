"""The summary screen's H-Blank handlers run from a copy in WRAM0
(engine/pokemon/summary_lcd.asm): SummaryScreen_InstallLCDCode copies them
there and points hFunctionTarget at the copy, and the handler addresses the
copy loads (ld hl, nn) are those of the copy, not of the ROM original."""

import pytest

from harness import Game

LD_HL = 0x21


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def rom_bytes(game, name, length):
    bank, address = game.symbol(name)
    offset = bank * 0x4000 + address - 0x4000 if address >= 0x4000 else address
    return game.rom.read_bytes()[offset:offset + length]


def test_install_copies_handlers_and_targets_the_copy(game):
    start = game.symbol("SummaryScreen_LCDCode")[1]
    size = game.symbol("SummaryScreen_LCDCode.End")[1] - start
    wram = game.symbol("wSummaryScreenLCDCode")[1]
    game.write_raw("wSummaryScreenLCDCode", bytes(size))

    game.call("SummaryScreen_InstallLCDCode")

    code = game.read_raw("wSummaryScreenLCDCode", size)
    assert code == rom_bytes(game, "SummaryScreen_LCDCode", size)
    lo, hi = game.read_raw("hFunctionTargetLo", 2)
    assert lo | hi << 8 == wram  # .HideWindow, the first handler

    # each handler address the copy sets is that handler's address in the copy
    wanted = {wram + game.symbol(f"SummaryScreen_LCDCode.{entry}")[1] - start
              for entry in ("HideWindow", "ShowWindow", "ScrollBackground")}
    loaded = {code[i + 1] | code[i + 2] << 8
              for i in range(size - 2) if code[i] == LD_HL}
    assert wanted <= loaded
    assert not any(start <= address < start + size for address in loaded)
