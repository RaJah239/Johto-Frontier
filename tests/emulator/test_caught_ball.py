"""Regression tests for storing MON_CAUGHTBALL as a 5-bit ball number."""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NUM_CAUGHT_BALLS = 17  # 0 = none, 1..16 = catchable balls
CAUGHT_BALL_DEFAULT = 1  # CAUGHT_POKE_BALL
POKE_BALL = 0x05
MASTER_BALL = 0x01
GAUNTLET_BALL = 0x7F
SAFARI_BALL = 0x45
SUMMARY_BALL_TILE = 0x6C  # SUMMARY_TILE_OAM_BALL, in vTiles0


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def _caught_ball_items(game):
    bank, addr = game.symbol("CaughtBallItems")
    return bytes(game.gb.memory[bank, addr:addr + NUM_CAUGHT_BALLS])


def test_caught_ball_round_trip_and_register_preservation(town_state):
    with Game() as game:
        game.load_state(town_state)
        items = _caught_ball_items(game)
        assert items[0] == 0
        assert items[CAUGHT_BALL_DEFAULT] == POKE_BALL
        assert items[4] == MASTER_BALL
        assert items[15] == GAUNTLET_BALL
        assert items[16] == SAFARI_BALL
        assert len(set(items[1:])) == NUM_CAUGHT_BALLS - 1

        for ball_num in range(1, NUM_CAUGHT_BALLS):
            item_id = items[ball_num]
            call_rom_routine(
                game,
                "CaughtBallItemToNumber",
                a=item_id,
                bc=0x1234,
                de=0x5678,
                hl=0x9ABC,
            )
            regs = game.gb.register_file
            assert regs.A == ball_num, (ball_num, item_id)
            assert (regs.B << 8 | regs.C) == 0x1234
            assert (regs.D << 8 | regs.E) == 0x5678
            assert regs.HL == 0x9ABC

            for upper in (0x00, 0x20, 0x40, 0x80, 0xE0):
                call_rom_routine(
                    game,
                    "CaughtBallNumberToItem",
                    a=ball_num | upper,
                    bc=0x2345,
                    de=0x6789,
                    hl=0xABCD,
                )
                regs = game.gb.register_file
                assert regs.A == item_id, (ball_num, upper)
                assert (regs.B << 8 | regs.C) == 0x2345
                assert (regs.D << 8 | regs.E) == 0x6789
                assert regs.HL == 0xABCD


def test_caught_ball_invalid_inputs_fall_back_to_poke_ball(town_state):
    with Game() as game:
        game.load_state(town_state)
        valid_items = set(_caught_ball_items(game)[1:])

        for bad_item in (0x00, 0x03, 0x10, 0x73, 0xA3, 0xFF):
            assert bad_item not in valid_items
            call_rom_routine(game, "CaughtBallItemToNumber", a=bad_item)
            assert game.gb.register_file.A == CAUGHT_BALL_DEFAULT

        for bad_num in (0, NUM_CAUGHT_BALLS, 31, 0x80, 0xE0, 0xE0 | NUM_CAUGHT_BALLS, 0xFF):
            call_rom_routine(game, "CaughtBallNumberToItem", a=bad_num)
            assert game.gb.register_file.A == POKE_BALL


def test_summary_caught_ball_loads_matching_tiles_and_ignores_upper_bits(town_state):
    with Game() as game:
        game.load_state(town_state)
        gfx_bank, gfx_addr = game.symbol("CaughtBallsGFX")
        vram_addr = 0x8000 + SUMMARY_BALL_TILE * 16

        for raw_byte, expected_group in (
            (0, 0),
            (1, 0),
            (4, 3),
            (15, 14),
            (15 | 0xE0, 14),
            (16, 15),
            (16 | 0xE0, 15),
            (NUM_CAUGHT_BALLS, 0),
            (0xFF, 0),
        ):
            game.gb.memory[0xFF40] = 0  # LCD off so Request2bpp copies synchronously without VBlank
            game.write("wTempMonCaughtBall", bytes((raw_byte,)))
            call_rom_routine(game, "LoadSummaryCaughtBall")
            expected = bytes(
                game.gb.memory[gfx_bank, gfx_addr + expected_group * 64:gfx_addr + (expected_group + 1) * 64]
            )
            actual = bytes(game.gb.memory[0, vram_addr:vram_addr + 64])
            assert actual == expected, (raw_byte, expected_group)
