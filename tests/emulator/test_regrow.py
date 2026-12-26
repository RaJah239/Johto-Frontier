"""Fruit trees and Ilex Forest mushrooms regrow on one shared 24 hour cooldown
(COOLDOWN_FRUIT_TREES), not every 1000 steps."""

import re
from contextlib import contextmanager
from pathlib import Path

import pytest

from battle_setup import queue_warp
from harness import Game
from opening import reach_town
from test_battle import call_rom_routine
from test_cooldowns import (CARRY, NO_RTC_BIT, SIZE, SLOTS, read_table,
                            record, set_raw, write_table)

ROOT = Path(__file__).resolve().parents[2]
SLOT = 12  # COOLDOWN_FRUIT_TREES


def text(path):
    return (ROOT / path).read_text(encoding="utf-8")


def event_numbers():
    numbers, value = {}, 0
    for line in text("constants/event_flags.asm").splitlines():
        if m := re.match(r"\tconst_next (\d+)", line):
            value = int(m.group(1))
        elif m := re.match(r"\tconst (\w+)", line):
            numbers[m.group(1)] = value
            value += 1
    return numbers


EVENTS = event_numbers()
FIRST = EVENTS["EVENT_ILEX_FOREST_TINY_MUSHROOM1"]
LAST = EVENTS["EVENT_ROUTE_20_APRICORN_2"]


def flags(game, first, last):
    bank, addr = game.symbol("wEventFlags")
    return [bool(game.gb.memory[bank, addr + f // 8] & (1 << (f % 8)))
            for f in range(first, last + 1)]


def set_flags(game, first, last):
    bank, addr = game.symbol("wEventFlags")
    for f in range(first, last + 1):
        game.gb.memory[bank, addr + f // 8] |= 1 << (f % 8)


def regrow(game):
    """Return True if everything grew back (carry clear)."""
    call_rom_routine(game, "RegrowItemsIfReady")
    return not game.gb.register_file.F & CARRY


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


@pytest.fixture
def game(town):
    game, snapshot = town
    game.load_state(snapshot)
    game.write("wOptions5", bytes((game.read("wOptions5")[0] | NO_RTC_BIT,)))
    write_table(game, bytes(SLOTS * SIZE))
    return game


def test_first_pick_starts_the_cooldown_and_later_picks_do_not_delay_it(game):
    set_raw(game, 10, 12, 0)
    call_rom_routine(game, "StartRegrowCooldown")
    started = record(game, SLOT)
    assert started[2] & 0x80
    assert read_table(game)[:SLOT * SIZE] == bytes(SLOT * SIZE)  # no other slot
    set_raw(game, 10, 20, 30)
    call_rom_routine(game, "StartRegrowCooldown")
    assert record(game, SLOT) == started


def test_everything_regrows_after_exactly_24_hours(game):
    set_flags(game, FIRST - 1, LAST + 1)
    set_raw(game, 10, 12, 0)
    call_rom_routine(game, "StartRegrowCooldown")
    set_raw(game, 11, 11, 59)
    assert not regrow(game)
    assert all(flags(game, FIRST, LAST))
    set_raw(game, 11, 12, 0)
    assert regrow(game)
    assert not any(flags(game, FIRST, LAST))
    # the neighbouring flags are not part of the range
    assert flags(game, FIRST - 1, FIRST - 1) == [True]
    assert flags(game, LAST + 1, LAST + 1) == [True]


def test_regrow_script_reports_the_time_left(game):
    set_flags(game, FIRST, LAST)
    set_raw(game, 10, 12, 0)
    call_rom_routine(game, "StartRegrowCooldown")
    set_raw(game, 10, 14, 30)
    call_rom_routine(game, "RegrowItemsScript")
    assert game.read("wScriptVar") == b"\x01"
    assert game.read("wStringBuffer2", 2) == bytes((21, 30))
    assert all(flags(game, FIRST, LAST))
    set_raw(game, 11, 12, 0)
    call_rom_routine(game, "RegrowItemsScript")
    assert game.read("wScriptVar") == b"\x00"
    assert not any(flags(game, FIRST, LAST))


def warp_here(game):
    group, number = game.read("wMapGroup", 2)
    x, y = game.read("wXCoord")[0], game.read("wYCoord")[0]
    game.hook("RegrowItemsIfReady")
    game.hits.clear()
    queue_warp(game, group, number, x, y)
    game.until(lambda: "RegrowItemsIfReady" in game.hits, limit=4000, button="a")
    game.hits.clear()
    game.hook("PlayerEvents")
    game.until(lambda: "PlayerEvents" in game.hits, limit=4000, button="a")


def test_map_load_regrows_only_when_the_cooldown_is_over(town):
    game, snapshot = town
    game.load_state(snapshot)  # real RTC
    write_table(game, bytes(SLOTS * SIZE))
    set_flags(game, FIRST, LAST)
    game.call("StartRegrowCooldown")
    warp_here(game)
    assert all(flags(game, FIRST, LAST))
    write_table(game, bytes(SLOTS * SIZE))  # cooldown over
    warp_here(game)
    assert not any(flags(game, FIRST, LAST))


def test_steps_no_longer_regrow_anything(town):
    game, snapshot = town
    game.load_state(snapshot)
    write_table(game, bytes(SLOTS * SIZE))
    game.call("StartRegrowCooldown")
    set_flags(game, FIRST, LAST)
    for count in (0xE7, 0xFF):  # the old 1000th step, and the 256-step wrap
        game.write("wStepCount", bytes((count,)))
        game.until(lambda: game.read("wStepCount") != bytes((count,)),
                   limit=400, button="down")  # one step
        assert game.read("wStepCount") == bytes(((count + 1) & 0xFF,))
        assert all(flags(game, FIRST, LAST))
        game.press("up", 2, 40)


ROUTE_1 = (15, 3)
APRICORN_YX = (2 + 4, 12 + 4)  # Route1PinkApricornTree, as stored in wMapObjects
NUM_OBJECTS, MAPOBJECT_LENGTH = 18, 16


def apricorn_struct_id(game):
    """The Route 1 apricorn's object struct, or 0xFF while it is not shown."""
    objects = game.read("wMapObjects", NUM_OBJECTS * MAPOBJECT_LENGTH)
    for i in range(1, NUM_OBJECTS):
        obj = objects[i * MAPOBJECT_LENGTH:(i + 1) * MAPOBJECT_LENGTH]
        if (obj[2], obj[3]) == APRICORN_YX:
            return obj[0]
    raise AssertionError("no apricorn on this map")


def saved_on_route_1_after_a_pick(keep_cooldown):
    """Save on Route 1 with its apricorn picked; return the cartridge.

    Without keep_cooldown the save looks as it will 24 hours later: the tree flag
    is still set and the object hidden, but the cooldown is over."""
    with Game() as game:
        reach_town(game)
        game.tick(60)
        write_table(game, bytes(SLOTS * SIZE))
        game.call("StartRegrowCooldown")
        set_flags(game, EVENTS["EVENT_ROUTE_1_APRICORN"], EVENTS["EVENT_ROUTE_1_APRICORN"])
        game.hook("PlayerEvents")
        queue_warp(game, *ROUTE_1, 11, 4)
        game.until(lambda: tuple(game.read("wMapGroup", 2)) == ROUTE_1,
                   limit=4000, button="a")
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=4000, button="a")
        assert apricorn_struct_id(game) == 0xFF
        if not keep_cooldown:
            write_table(game, bytes(SLOTS * SIZE))
        game.hook("SaveBackupChecksum")
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000, button="a")
        game.tick(120)
        return game.export_cartridge()


@contextmanager
def continue_game(ram, rtc):
    with Game(ram=ram, rtc=rtc) as loaded:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue", "PlayerEvents"):
            loaded.hook(name)
        loaded.until(lambda: "_TitleScreen" in loaded.hits, limit=4000, button="a")
        loaded.until(lambda: "MainMenuJoypadLoop" in loaded.hits, limit=2000,
                     button="start")
        loaded.until(lambda: "Continue" in loaded.hits, limit=2000, button="a")
        loaded.until(lambda: "PlayerEvents" in loaded.hits, limit=3000, button="a")
        yield loaded


@pytest.mark.parametrize("keep_cooldown", [False, True])
def test_continue_shows_items_that_grew_back_while_off(keep_cooldown):
    with continue_game(*saved_on_route_1_after_a_pick(keep_cooldown)) as game:
        assert tuple(game.read("wMapGroup", 2)) == ROUTE_1
        shown = apricorn_struct_id(game) != 0xFF
        assert shown == (not keep_cooldown)
        assert flags(game, EVENTS["EVENT_ROUTE_1_APRICORN"],
                     EVENTS["EVENT_ROUTE_1_APRICORN"]) == [keep_cooldown]


def test_sources_use_the_shared_cooldown():
    assert "ResetEventRange" not in text("engine/overworld/events.asm")
    assert "wStepCountHi" not in text("ram/wram.asm")
    assert re.search(r"LoadMapObjects:\n\tfarcall RegrowItemsIfReady",
                     text("engine/overworld/map_setup.asm"))
    std = text("engine/events/std_scripts.asm")
    assert re.search(r"disappear LAST_TALKED\n\tcallasm StartRegrowCooldown", std)
    assert re.search(r"NoBerryOrFruitScript:.*?callasm RegrowItemsScript.*?"
                     r"farwritetext CooldownRemainingText", std, re.S)
    ilex = text("maps/areas/IlexForest/asm/IlexForest.asm")
    assert re.search(r"IlexForestGiveMushroom:\n\tdisappear LAST_TALKED\n"
                     r"\tcallasm StartRegrowCooldown", ilex)
    for x, y in ((3, 40), (1, 7), (26, 22)):  # each mushroom has an empty spot
        assert re.search(rf"bg_event +{x}, +{y}, BGEVENT_READ, IlexForestNoMushroomScript", ilex)
    # every regrowing object is a tree or a mushroom inside the range
    names = [n for n, v in EVENTS.items() if FIRST <= v <= LAST]
    assert len(names) == LAST - FIRST + 1
