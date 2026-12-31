"""text_farend (macros/scripts/text.asm): text_far with bit 15 of the address set
ends the text after the far text, in place of a following text_end (Polished
Crystal). TextCommand_FAR (home/text.asm) and FarCopyRadioText (home/battle.asm)
read it."""

import re
from pathlib import Path

import pytest

from harness import Game

ROOT = Path(__file__).resolve().parents[2]
STUB = "wDecompressScratch"  # WRAM bank 6: the text commands are read from here
STUB_BANK = 6
TEXT = "_NothingHereText"
TX_FAR, TX_START, TX_END = 0x16, 0x00, 0x50
TAIL = bytes([TX_START, 0x80, 0x81, 0x50, TX_END])  # more text after the far text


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


def far(game, end):
    bank, address = game.symbol(TEXT)
    return bytes([TX_FAR, address & 0xFF, address >> 8 | (0x80 if end else 0), bank])


def print_stub(game, code):
    tilemap = game.symbol("wTilemap")[1]
    out = game.call("DoTextUntilTerminator", wram_bank=STUB_BANK,
                    raw_writes={STUB: code, "wTextboxFlags": bytes([0]),
                                "wTilemap": bytes([0x7F]) * 360},
                    reads=[("wTilemap", 360), ("hROMBank", 1)],
                    HL=game.symbol(STUB)[1], B=(tilemap + 41) >> 8, C=(tilemap + 41) & 0xFF)
    return out


def test_farend_ends_the_text(game):
    plain = print_stub(game, far(game, end=False) + bytes([TX_END]))
    ended = print_stub(game, far(game, end=True) + TAIL)
    run_on = print_stub(game, far(game, end=False) + TAIL)
    assert plain["wTilemap"] != bytes([0x7F]) * 360, "the far text prints"
    assert ended["wTilemap"] == plain["wTilemap"], "nothing after text_farend prints"
    assert run_on["wTilemap"] != plain["wTilemap"], "text after a plain text_far prints"
    assert ended["HL"] == game.symbol("TextCommand_FAR.end")[1] + 1
    assert ended["hROMBank"] == plain["hROMBank"]


@pytest.mark.parametrize("end", [False, True])
def test_radio_copy_reads_farend(game, end):
    bank, address = game.symbol(TEXT)
    # the text_far is read before the copy overwrites it, so it can sit in wRadioText
    out = game.call("FarCopyRadioText", wram_bank=game.symbol("wRadioText")[0] or 1,
                    raw_writes={"wRadioText": far(game, end)},
                    reads=[("wRadioText", 40)], HL=game.symbol("wRadioText")[1])
    assert out["wRadioText"] == bytes(game.gb.memory[bank, address:address + 40])


def test_no_text_far_then_text_end():
    """text_farend replaces every text_far directly followed by text_end."""
    pair = re.compile(r"^[ \t]*text_far[ \t]+\S+[^\n]*\n[ \t]*text_end\b", re.M)
    found = [str(path.relative_to(ROOT)) for path in ROOT.glob("**/*.asm")
             if not path.is_relative_to(ROOT / ".claude") and pair.search(path.read_text(encoding="utf-8", errors="replace"))]
    assert not found
