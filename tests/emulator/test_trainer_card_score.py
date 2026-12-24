"""Trainer card page 1 shows the score under Play Time: PrintScoreRightAligned
(engine/items/score.asm) prints wScore with thousands separators so its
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


@pytest.mark.parametrize("routine,score,want", [
    ("ScoreAddThree", 0, 3),
    ("ScoreAddThree", 0xFD, 0x100),          # carry into the middle byte
    ("ScoreAddThree", 0xFFFE, 0x10001),      # carry into the high byte
    ("ScoreAddThree", 9_999_996, 9_999_999),
    ("ScoreAddThree", 9_999_997, 9_999_999),  # clamped
    ("ScoreAddThree", 9_999_999, 9_999_999),
    ("ScoreAddThree", 0xFFFFFF, 9_999_999),   # garbage above the cap
    ("ScoreSubThree", 10, 7),
    ("ScoreSubThree", 0x100, 0xFD),          # borrow from the middle byte
    ("ScoreSubThree", 0x10001, 0xFFFE),      # borrow from the high byte
    ("ScoreSubThree", 3, 0),
    ("ScoreSubThree", 2, 0),                 # floored
    ("ScoreSubThree", 0, 0),
    ("ScoreSubThree", 9_999_999, 9_999_996),
])
def test_score_add_sub_three(booted, routine, score, want):
    with Game() as game:
        game.load_state(booted)
        regs = game.call(routine, writes={"wScore": score.to_bytes(3, "little")},
                         reads=[("wScore", 3)])
    assert int.from_bytes(regs["wScore"], "little") == want
