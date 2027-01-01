"""Pokerus in MON_CAUGHTBALL bits 7-5: bit 7 = has had it, bits 6-5 = days left
(1-3 infected, 0 cured). New infections (1/256 after a battle), spread to a
neighbour (1/3), the daily countdown, the nurse's check and the EV boost's bit;
then the real paths: the summary and PC icons, and the Pokecenter nurse's warning
with Elm's call after it."""

import pytest

from battle_setup import queue_warp
from harness import Game
from pc_setup import open_bills_pc
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)
from test_summary_screen import open_summary, window_row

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


def with_pokerus(game, n, bits):
    """Party mon n's CaughtBall with Pokerus bits 7-5 set to `bits`, its ball kept."""
    ball = game.read(f"wPartyMon{n}CaughtBall")[0] & 0x1F
    game.write(f"wPartyMon{n}CaughtBall", bytes((ball | bits,)))
    return ball | bits


SUMMARY_TILE_POKERUS, SUMMARY_TILE_POKERUS_CURED, SUMMARY_PAL_SHINY_POKERUS = 0x3F, 0x40, 4
WINDOW_MAP = 0x9C00


def test_summary_shows_infected_and_cured_icons(town_state):
    oams = []
    for bits, tile in ((POKERUS_F | 2 * DAY, SUMMARY_TILE_POKERUS), (POKERUS_F, SUMMARY_TILE_POKERUS_CURED),
                       (0, None)):
        with Game() as game:
            game.load_state(town_state)
            with_pokerus(game, 1, bits)
            open_summary(game)
            row = window_row(game, 5)
            shown = game.gb.memory[0, WINDOW_MAP + 5 * 32]  # the window map on screen
            if tile:
                assert (row[0], row[16], shown) == (tile, SUMMARY_PAL_SHINY_POKERUS, tile)
            else:
                assert row[0] not in (SUMMARY_TILE_POKERUS, SUMMARY_TILE_POKERUS_CURED)
                assert shown == row[0]
            oams.append(bytes(game.read("wShadowOAM", 40 * 4)))
    # the caught ball's sprites (and every other sprite) don't see the Pokerus bits
    assert oams[0] == oams[1] == oams[2]


PC_RS, PC_DOT = 0x40, 0xE8
BG_MAP = 0x9800


def pc_pokerus_tile(game):
    """The PC info panel's Pokerus mark (after level, gender and shiny), in
    wTilemap and on the BG map."""
    tile = game.read("wTilemap", 20 * 18)[8 * 20 + 6]
    assert game.gb.memory[0, BG_MAP + 8 * 32 + 6] == tile
    return tile


def test_pc_shows_rs_and_dot_and_the_box_keeps_the_bits(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wPartyCount")[0] >= 3
        infected_ball = with_pokerus(game, 2, POKERUS_F | DAY)
        cured_ball = with_pokerus(game, 3, POKERUS_F)
        # deposit both into box 1 slots 1 and 2 (the party closes up after the first)
        for slot in (1, 2):
            assert game.call("SwapStorageBoxSlots", D=0, E=2, B=1, C=slot)["A"] == 0
        for slot, ball in ((1, infected_ball), (2, cured_ball)):
            out = game.call("GetStorageBoxMon", B=1, C=slot)
            assert not out["carry"] and not out["zero"]  # valid checksum
            assert game.read("wBufferMonCaughtBall")[0] == ball
        open_bills_pc(game)
        assert game.read("wBillsPC_CursorPos")[0] == 0x12  # box slot 1
        assert pc_pokerus_tile(game) == PC_RS
        game.press("right", 2, 40)
        assert game.read("wBillsPC_CursorPos")[0] == 0x13
        assert pc_pokerus_tile(game) == PC_DOT
        game.press("right", 2, 40)  # an empty slot: no mark
        assert pc_pokerus_tile(game) not in (PC_RS, PC_DOT)


CHERRYGROVE, CHERRYGROVE_POKECENTER_1F = 16, 5
STATUSFLAGS_CAUGHT_POKERUS = 1 << 3
SPECIALCALL_POKERUS = 1
PHONECONTACT_ELM = 4


def heal_at_the_nurse(game):
    """Walk into Cherrygrove's Pokecenter, talk to the nurse, let the script end."""
    queue_warp(game, CHERRYGROVE, CHERRYGROVE_POKECENTER_1F, 3, 3)
    game.tick(200)
    assert game.read("wMapGroup", 2) == bytes((CHERRYGROVE, CHERRYGROVE_POKECENTER_1F))
    game.hook("HealParty")
    game.press("up", 2, 30)  # face the nurse across the counter
    game.until(lambda: "HealParty" in game.hits, limit=1200, button="a")
    game.until(lambda: False if game.read("wScriptRunning")[0] else True, limit=3000, button="b")


def caught_pokerus_flag(game):
    return bool(game.read("wStatusFlags")[0] & STATUSFLAGS_CAUGHT_POKERUS)


def test_nurse_warns_once_then_elm_calls(town_state):
    with Game() as game:
        game.load_state(town_state)
        home = game.read("wMapGroup", 2), game.read("wXCoord")[0], game.read("wYCoord")[0]
        assert not caught_pokerus_flag(game)
        ball = with_pokerus(game, 1, POKERUS_F | 3 * DAY)
        heal_at_the_nurse(game)
        assert caught_pokerus_flag(game)
        assert game.read("wSpecialPhoneCallID")[0] == SPECIALCALL_POKERUS
        assert game.read("wPartyMon1CaughtBall")[0] == ball  # healing doesn't cure Pokerus

        # Elm calls only outside: back in town, the next step rings
        (group, x, y) = home
        queue_warp(game, group[0], group[1], x, y)
        game.tick(200)
        callers = []
        rf = game.gb.register_file
        game.gb.hook_register(*game.symbol("LoadCallerScript"), lambda _: callers.append(rf.E), None)
        for button in ("left", "right", "down", "up"):
            if not callers:
                game.press(button, 16, 30)
        assert callers and callers[0] == PHONECONTACT_ELM
        # his Pokerus script (not the Master Ball gift) clears the call
        game.until(lambda: game.read("wSpecialPhoneCallID")[0] == 0, limit=3000, button="a")
        game.tick(120)


@pytest.mark.parametrize("bits", [0, POKERUS_F], ids=["clean", "cured_only"])
def test_nurse_says_nothing_without_an_infection(town_state, bits):
    with Game() as game:
        game.load_state(town_state)
        with_pokerus(game, 1, bits)
        heal_at_the_nurse(game)
        assert not caught_pokerus_flag(game)
        assert game.read("wSpecialPhoneCallID")[0] == 0