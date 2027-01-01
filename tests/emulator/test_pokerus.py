"""Pokerus in MON_CAUGHTBALL bits 7-5: bit 7 = has had it, bits 6-5 = days left
(1-3 infected, 0 cured). New infections (1/256 after a battle), spread to a
neighbour (1/3), the daily countdown, the nurse's check and the EV boost's bit."""

import pytest

from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

POKERUS_F = 0x80
DAY = 0x20  # one day in bits 6-5
BALL = 0x01  # CAUGHT_POKE_BALL, kept in bits 4-0 through every change
CLEAN = BALL
CURED = POKERUS_F | BALL


def infected(days, ball=BALL):
    return POKERUS_F | days * DAY | ball


def set_party(game, balls):
    game.write("wPartyCount", bytes((len(balls),)))
    for n, ball in enumerate(balls, 1):
        game.write(f"wPartyMon{n}CaughtBall", bytes((ball,)))


def party(game, count):
    return [game.read(f"wPartyMon{n}CaughtBall")[0] for n in range(1, count + 1)]


def feed_random(game, values):
    """Make Random return `values` in order (in a, hRandomAdd and hRandomSub),
    from a queue in wTilemap."""
    queue = game.symbol("wTilemap")[1]
    ptr, data = queue, queue + 2
    game.gb.memory[queue:data + len(values)] = [data & 0xFF, data >> 8, *values]
    add, sub = game.symbol("hRandomAdd")[1] & 0xFF, game.symbol("hRandomSub")[1] & 0xFF
    lo, hi = ptr & 0xFF, ptr >> 8
    stub = (0xE5, 0x21, lo, hi,  # push hl / ld hl, ptr
            0x2A, 0x66, 0x6F,  # ld a, [hli] / ld h, [hl] / ld l, a
            0x2A, 0xE0, add, 0xE0, sub,  # ld a, [hli] / ldh [hRandomAdd], a / ldh [hRandomSub], a
            0xF5, 0x7D, 0xEA, lo, hi, 0x7C, 0xEA, (ptr + 1) & 0xFF, (ptr + 1) >> 8,  # store hl back
            0xF1, 0xE1, 0xC9)  # pop af / pop hl / ret
    bank, address = game.symbol("Random")
    game.gb.memory[bank, address:address + len(stub)] = list(stub)

    def used():
        p = game.gb.memory[ptr] | game.gb.memory[ptr + 1] << 8
        return p - data
    return used


NO_JUICE = 0xFF  # ConvertBerriesToBerryJuice's 1/16 roll fails


def after_battle(game, balls, rolls):
    set_party(game, balls)
    used = feed_random(game, (NO_JUICE, *rolls))
    call_rom_routine(game, "GivePokerusAndConvertBerries")
    assert used() == 1 + len(rolls)
    return party(game, len(balls))


@pytest.mark.parametrize("days, before, after", [
    (1, [infected(3), infected(1, 2), CURED, CLEAN], [infected(2), POKERUS_F | 2, CURED, CLEAN]),
    (2, [infected(3), infected(2, 0x10)], [infected(1), POKERUS_F | 0x10]),
    (139, [infected(3), CURED], [CURED, CURED]),
], ids=["one_day", "two_days", "many_days"])
def test_daily_tick_counts_down_and_keeps_ball_and_immunity(town_state, days, before, after):
    with Game() as game:
        game.load_state(town_state)
        set_party(game, before)
        call_rom_routine(game, "ApplyPokerusTick", bc=days << 8)
        assert party(game, len(before)) == after


@pytest.mark.parametrize("balls, has", [
    ([CLEAN, CLEAN], False),
    ([CLEAN, CURED], False),
    ([CURED, infected(1)], True),
], ids=["clean", "cured_only", "infected"])
def test_nurse_check_needs_days_left(town_state, balls, has):
    with Game() as game:
        game.load_state(town_state)
        set_party(game, balls)
        call_rom_routine(game, "_CheckPokerus")
        assert bool(game.gb.register_file.F & 0x10) == has


def test_new_infection_is_1_in_256(town_state):
    with Game() as game:
        game.load_state(town_state)
        # roll 0 hits; slot roll 1 -> the 2nd mon; days roll 0 is rejected, then 2 days
        assert after_battle(game, [CLEAN] * 3, (0, 1, 0x00, 2 * DAY)) == [CLEAN, infected(2), CLEAN]
        # any other roll misses
        assert after_battle(game, [CLEAN] * 3, (1,)) == [CLEAN] * 3


def test_new_infection_skips_an_immune_mon(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert after_battle(game, [CLEAN, CURED], (0, 1)) == [CLEAN, CURED]


def test_spread_forward_to_the_next_clean_mon(town_state):
    with Game() as game:
        game.load_state(town_state)
        # spread roll 0 (< 1/3), direction roll $ff (forwards), 1 day
        assert after_battle(game, [infected(3), CLEAN, CLEAN], (0, 0xFF, DAY)) == \
            [infected(3), infected(1), CLEAN]


def test_spread_passes_infected_mons(town_state):
    with Game() as game:
        game.load_state(town_state)
        # a mon with 2 days left (old 4-day mons stopped the search)
        assert after_battle(game, [infected(1), infected(2), CLEAN], (0, 0xFF, 3 * DAY)) == \
            [infected(1), infected(2), infected(3)]


def test_spread_stops_at_a_cured_mon(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert after_battle(game, [infected(1), CURED, CLEAN], (0, 0xFF)) == [infected(1), CURED, CLEAN]


def test_spread_from_the_last_mon_goes_backwards(town_state):
    with Game() as game:
        game.load_state(town_state)
        # no direction roll: nothing follows the last mon
        assert after_battle(game, [CLEAN, CLEAN, infected(2)], (0, DAY)) == [CLEAN, infected(1), infected(2)]


def test_spread_is_1_in_3_and_blocks_new_infections(town_state):
    with Game() as game:
        game.load_state(town_state)
        # a failed spread roll ends it: no new-infection roll while one is infected
        assert after_battle(game, [CLEAN, infected(1), CLEAN], (0xFF,)) == [CLEAN, infected(1), CLEAN]


def test_one_mon_cannot_spread(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert after_battle(game, [infected(1)], (0,)) == [infected(1)]
