"""Trainer card page 1 shows Battle Points (wBattlePoints) under Play Time,
right-aligned to column 17 on row 15."""

import pytest

from harness import Game

SCREEN_WIDTH = 20
DIGIT_0, BLANK = 0xF6, 0x7F


def tiles(text):
    out = []
    for ch in text:
        if ch == " ":
            out.append(BLANK)
        elif ch == "é":
            out.append(0xEA)
        elif "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(DIGIT_0 + int(ch))
        else:
            raise ValueError(f"unsupported char: {ch!r}")
    return bytes(out)


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.mark.parametrize("score,text", [
    (0, "      0"),
    (1234, "   1234"),
    (9_999_999, "9999999"),
])
def test_trainer_card_page1_layout(booted, score, text):
    with Game() as game:
        game.load_state(booted)
        dex_len = game.symbol("wEndPokedexCaught")[1] - game.symbol("wPokedexCaught")[1]
        caught = bytes([0x3F]) + bytes(dex_len - 1)  # 6 caught
        regs = game.call(
            "TrainerCard_Page1_PrintDexCaught_GameTime",
            writes={
                "wStatusFlags": bytes([1]),  # STATUSFLAGS_POKEDEX_F
                "wPokedexCaught": caught,
                "wGameTimeHours": (12).to_bytes(2, "big"),
                "wGameTimeMinutes": bytes([34]),
                "wBattlePoints": score.to_bytes(3, "little"),
                "wTilemap": bytes([BLANK]) * (SCREEN_WIDTH * 18),
            },
            reads=[("wTilemap", SCREEN_WIDTH * 18)],
        )
    tm = regs["wTilemap"]
    row = lambda r: tm[r * SCREEN_WIDTH:(r + 1) * SCREEN_WIDTH]

    # Row 9: blank margin under STATUS
    assert row(9)[2:18] == bytes([BLANK]) * 16
    # Row 10: Pokédex label at col 2, count right-aligned in cols 15..17
    assert row(10)[2:9] == tiles("Pokédex")
    assert row(10)[15:18] == tiles("  6")
    # Row 12: Play Time label at col 2, hours at 11..14, minutes at 16..17
    assert row(12)[2:11] == tiles("Play Time")
    assert row(12)[11:15] == tiles("  12")
    assert row(12)[16:18] == tiles("34")
    # Row 14: Battle Points label at col 2..14
    assert row(14)[2:15] == tiles("Battle Points")
    # Row 15: Battle Points value right-aligned to col 17 (cols 11..17)
    assert row(15)[11:18] == tiles(text)
    # Row 16: ←Badges→ left-aligned at col 2..9
    assert row(16)[3:9] == tiles("Badges")
