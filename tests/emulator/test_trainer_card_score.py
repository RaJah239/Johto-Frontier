"""Trainer card page 1 shows the score under Play Time: PrintScoreRightAligned
(engine/items/score_card.asm) prints wScore with thousands separators so its
last tile is just left of de, clamping it to 9,999,999 first."""

import pytest

from harness import Game

SCREEN_WIDTH = 20
COMMA, DIGIT_0, BLANK = 0xF4, 0xF6, 0x7F
ROW, RIGHT = 15, 18  # trainer card: value ends at column 17


def tiles(text):
    return bytes(COMMA if ch == "," else DIGIT_0 + int(ch) for ch in text)


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.mark.parametrize("score,text", [
    (0, "0"),
    (7, "7"),
    (999, "999"),
    (1000, "1,000"),
    (123_456, "123,456"),
    (1_000_000, "1,000,000"),
    (9_999_999, "9,999,999"),
    (0xFFFFFF, "9,999,999"),  # garbage above the cap is clamped
])
def test_score_is_right_aligned(booted, score, text):
    with Game() as game:
        game.load_state(booted)
        tilemap = game.symbol("wTilemap")[1]
        end = tilemap + ROW * SCREEN_WIDTH + RIGHT
        regs = game.call("PrintScoreRightAligned", D=end >> 8, E=end & 0xFF,
                         writes={"wScore": score.to_bytes(3, "little"),
                                 "wTilemap": bytes([BLANK]) * (SCREEN_WIDTH * 18)},
                         reads=[("wTilemap", SCREEN_WIDTH * 18), ("wScore", 3)])
    row = regs["wTilemap"][ROW * SCREEN_WIDTH:(ROW + 1) * SCREEN_WIDTH]
    want = bytes([BLANK]) * (RIGHT - len(text)) + tiles(text)
    assert row[:RIGHT] == want
    assert row[RIGHT:] == bytes([BLANK]) * (SCREEN_WIDTH - RIGHT)
    # nothing else on screen is touched
    rest = regs["wTilemap"][:ROW * SCREEN_WIDTH] + regs["wTilemap"][(ROW + 1) * SCREEN_WIDTH:]
    assert rest == bytes([BLANK]) * len(rest)
    assert int.from_bytes(regs["wScore"], "little") == min(score, 9_999_999)
