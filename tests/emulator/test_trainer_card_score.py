"""Trainer card page 1 shows the score under Play Time: PrintScoreRightAligned
(engine/items/score.asm) prints wScore with thousands separators so its
last tile is just left of de, clamping it to 9,999,999 first."""

import pytest

from harness import Game

SCREEN_WIDTH = 20
COMMA, DIGIT_0, BLANK = 0xF4, 0xF6, 0x7F
ROW, RIGHT = 15, 18  # trainer card: value ends at column 17


def tiles(text):
    out = []
    for ch in text:
        if ch == " ":
            out.append(BLANK)
        elif ch == ",":
            out.append(COMMA)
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


def test_trainer_card_page1_layout(booted):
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
                "wScore": (9_999_999).to_bytes(3, "little"),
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
    # Row 15: Battle Points value right-aligned to col 17 (no overlap)
    assert row(15)[9:18] == tiles("9,999,999")
    # Row 16: ←Badges→ left-aligned at col 2..9
    assert row(16)[3:9] == tiles("Badges")
