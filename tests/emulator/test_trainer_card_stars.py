"""Trainer card stars: the name sits at column 2 with no "Name/" label, and five
star objects follow its 7 letters (columns 9-13 of row 2): red, blue, yellow,
silver, gold, each lit by its event, else a grey outline."""

import pytest

from harness import Game
from test_trainer_card_score import SCREEN_WIDTH, BLANK, tiles

NUM_STARS = 5
STAR_TILE = 44  # after the 44 badge tiles
LOCKED_TILE, LOCKED_PAL = STAR_TILE + 2, 0
# lit (tile, palette): red, blue, yellow, silver, gold
LIT = [(STAR_TILE, 1), (STAR_TILE + 1, 3), (STAR_TILE, 5), (STAR_TILE, 0), (STAR_TILE + 1, 5)]


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


def star_events(game):
    bank, address = game.symbol("TrainerCard_PlaceStars.Stars")
    data = bytes(game.gb.memory[bank, address:address + NUM_STARS * 5])
    return [int.from_bytes(data[i * 5:i * 5 + 2], "little") for i in range(NUM_STARS)]


def event_flags(game, events):
    """wEventFlags up to the stars' byte, with only these star events set."""
    stars = star_events(game)
    flags = bytearray(game.read("wEventFlags", stars[-1] // 8 + 1))
    for event in stars:
        flags[event // 8] &= ~(1 << event % 8) & 0xFF
    for event in events:
        flags[event // 8] |= 1 << event % 8
    return bytes(flags)


def test_star_events_are_consecutive(booted):
    with Game() as game:
        events = star_events(game)
    assert events == list(range(events[0], events[0] + NUM_STARS))


@pytest.mark.parametrize("lit", [(), (0, 2, 4), (1, 3), tuple(range(NUM_STARS))])
def test_stars_lit_by_their_events(booted, lit):
    with Game() as game:
        game.load_state(booted)
        events = star_events(game)
        regs = game.call(
            "TrainerCard_PlaceStars",
            writes={"wEventFlags": event_flags(game, [events[i] for i in lit])},
            reads=[("wShadowOAMSprite32", NUM_STARS * 4)],
        )
    oam = regs["wShadowOAMSprite32"]
    for i in range(NUM_STARS):
        y, x, tile, attr = oam[i * 4:i * 4 + 4]
        assert (y, x) == (2 * 8 + 16, (9 + i) * 8 + 8), i
        assert (tile, attr) == (LIT[i] if i in lit else (LOCKED_TILE, LOCKED_PAL)), i


def test_name_at_column_2_without_label(booted):
    name = "Aaaaaaa"
    with Game() as game:
        game.load_state(booted)
        regs = game.call(
            "TrainerCard_PrintTopHalfOfCard",
            writes={"wPlayerName": tiles(name) + b"\x50",
                    "wTilemap": bytes([BLANK]) * (SCREEN_WIDTH * 18)},
            reads=[("wTilemap", SCREEN_WIDTH * 18)],
        )
    tm = regs["wTilemap"]
    row = lambda r: tm[r * SCREEN_WIDTH:(r + 1) * SCREEN_WIDTH]
    assert row(2)[2:9] == tiles(name)
    assert row(2)[9:14] == bytes([BLANK]) * 5  # the stars' space
    assert row(6)[2:7] == tiles("Money")


def test_stars_palette_and_mineralbadge_shares_zephyrs(booted):
    with Game() as game:
        bank, oam = game.symbol("TrainerCard_JohtoBadgesOAM")
        data = bytes(game.gb.memory[bank, oam + 2:oam + 2 + 8 * 11])
    palettes = [data[i * 11 + 2] for i in range(8)]  # badge order of the table
    assert palettes == [0, 1, 2, 3, 0, 4, 6, 7]  # Mineralbadge (5th) uses Zephyr's
    assert 5 not in palettes


def _white_middle_black(four_bytes):
    return b"\xff\x7f" + four_bytes + b"\x00\x00"


@pytest.mark.parametrize("gender", [0, 1])
@pytest.mark.parametrize("lit", [
    (),
    (4,),               # 1 star (out of order) -> red
    (1, 3),             # 2 stars -> blue
    (0, 2, 4),          # 3 stars -> silver
    (0, 1, 2, 3),       # 4 stars -> gold
    tuple(range(5)),    # 5 stars -> black-ish
])
def test_card_color_follows_star_count(booted, gender, lit):
    with Game() as game:
        game.load_state(booted)
        events = star_events(game)
        bank, star_pals_addr = game.symbol("_CGB_TrainerCard.StarCardPalettes")
        star_pals = bytes(game.gb.memory[bank, star_pals_addr:star_pals_addr + NUM_STARS * 4])
        badge_bank, badge_addr = game.symbol("_CGB_TrainerCard.BadgePalettes")
        expected_obpals = bytes(game.gb.memory[badge_bank, badge_addr:badge_addr + 64])
        regs = game.call(
            "_CGB_TrainerCard",
            writes={
                "wPlayerGender": bytes([gender]),
                "wEventFlags": event_flags(game, [events[i] for i in lit]),
            },
            reads=[
                ("wBGPals1", 64),
                ("wOBPals1", 64),
                ("wAttrmap", SCREEN_WIDTH * 18),
            ],
        )

    bgpals = regs["wBGPals1"]
    card_pal = bgpals[6 * 8:7 * 8]
    if not lit:
        # 0 stars: opposite-gender default (Chris -> Kris/pal 1, Kris -> Chris/pal 0)
        default_slot = 1 if gender == 0 else 0
        assert card_pal == bgpals[default_slot * 8:(default_slot + 1) * 8]
    else:
        idx = len(lit) - 1
        assert card_pal == _white_middle_black(star_pals[idx * 4:(idx + 1) * 4])

    # Badge/star OBJ palettes stay intact
    assert regs["wOBPals1"] == expected_obpals

    # Attrmap: border & top-right corner use pal 6; player sprite uses gender pal;
    # Jasmine shares Chuck's pal 5; Clair uses Falkner/Kris's pal 1 for both genders.
    attrs = regs["wAttrmap"]
    at = lambda x, y: attrs[y * SCREEN_WIDTH + x]
    assert at(0, 0) == 6
    assert at(18, 1) == 6
    assert at(14, 1) == gender
    assert at(17, 7) == gender
    expected_leaders = [
        (3, 10, 1),   # Falkner
        (7, 10, 2),   # Bugsy
        (11, 10, 3),  # Whitney
        (15, 10, 4),  # Morty
        (3, 13, 5),   # Chuck
        (7, 13, 5),   # Jasmine (shares Chuck)
        (11, 13, 7),  # Pryce
        (15, 13, 1),  # Clair
    ]
    for lx, ly, pal in expected_leaders:
        assert at(lx, ly) == pal, (lx, ly)
