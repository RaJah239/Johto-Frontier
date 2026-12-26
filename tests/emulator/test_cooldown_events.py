"""Phase 3: events use the reward cooldown slots they were assigned.

Source checks pin which script reads and starts each slot; the Bug Contest abort
script is also run through the real script dispatcher.
"""

import re
from pathlib import Path

import pytest

from battle_setup import queue_script
from harness import Game
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
SLOTS, SIZE = 13, 3
TABLES = (("wCooldowns", 7), ("wCooldowns2", 5), ("wCooldowns3", 1))


def read_table(game):
    return b"".join(game.read(name, count * SIZE) for name, count in TABLES)


def write_table(game, data):
    offset = 0
    for name, count in TABLES:
        game.write(name, data[offset:offset + count * SIZE])
        offset += count * SIZE


# slot -> (files that check it, files that start it, old flags that must be gone)
EVENTS = {
    "COOLDOWN_MYSTERY_GIFT": (
        ["maps/cities/GoldenrodCity/asm/GoldenrodDeptStore5F.asm"],
        ["maps/cities/GoldenrodCity/asm/GoldenrodDeptStore5F.asm"],
        ["ENGINE_DAILY_MYSTERY_GIFT"]),
    "COOLDOWN_CLEFAIRY_MOON_STONE": (
        ["maps/areas/MountMortar/asm/MountMortarSquare.asm"],
        ["maps/areas/MountMortar/asm/MountMortarSquare.asm"],
        ["ENGINE_MT_MOON_SQUARE_CLEFAIRY"]),
    "COOLDOWN_UNION_CAVE_LAPRAS": (
        ["maps/areas/UnionCave/asm/UnionCaveB2F.asm"],
        ["maps/areas/UnionCave/asm/UnionCaveB2F.asm"],
        ["ENGINE_UNION_CAVE_LAPRAS"]),
    "COOLDOWN_BUG_CONTEST": (
        ["maps/routes/asm/Route7NationalParkGate.asm",
         "maps/routes/asm/Route8NationalParkGate.asm"],
        ["engine/events/misc_scripts.asm", "engine/events/std_scripts.asm"],
        ["ENGINE_DAILY_BUG_CONTEST"]),
    "COOLDOWN_BARGAIN_MERCHANT": (
        ["maps/cities/GoldenrodCity/asm/GoldenrodUnderground.asm"],
        ["engine/items/mart.asm"],
        ["DAILYFLAGS1_GOLDENROD_UNDERGROUND_BARGAIN_F",
         "ENGINE_GOLDENROD_UNDERGROUND_MERCHANT_CLOSED"]),
    "COOLDOWN_HAIRCUT": (
        ["maps/cities/GoldenrodCity/asm/GoldenrodUnderground.asm"],
        ["maps/cities/GoldenrodCity/asm/GoldenrodUnderground.asm"],
        ["ENGINE_GOLDENROD_UNDERGROUND_GOT_HAIRCUT"]),
    "COOLDOWN_BUENAS_PASSWORD": (
        ["maps/cities/GoldenrodCity/asm/RadioTower2F.asm"],
        ["maps/cities/GoldenrodCity/asm/RadioTower2F.asm"],
        ["ENGINE_BUENAS_PASSWORD_2"]),
    "COOLDOWN_KURT_BALLS": (
        ["maps/cities/AzaleaTown/asm/KurtsHouse.asm"],
        ["maps/cities/AzaleaTown/asm/KurtsHouse.asm"],
        ["ENGINE_KURT_MAKING_BALLS"]),
    "COOLDOWN_SHUCKIE": (
        ["maps/cities/CianwoodCity/asm/ManiasHouse.asm"],
        ["engine/events/shuckle.asm"],
        ["ENGINE_GOT_SHUCKIE_TODAY", "DAILYFLAGS1_GOT_SHUCKIE_TODAY_F"]),
    "COOLDOWN_OTIS": (
        ["maps/areas/LakeOfRage/asm/LakeOfRage.asm", "maps/routes/asm/Route4.asm",
         "maps/routes/asm/Route7.asm", "maps/routes/asm/Route13.asm",
         "maps/routes/asm/Route17.asm"],
        ["maps/areas/LakeOfRage/asm/LakeOfRage.asm", "maps/routes/asm/Route4.asm",
         "maps/routes/asm/Route7.asm", "maps/routes/asm/Route13.asm",
         "maps/routes/asm/Route17.asm"],
        ["ENGINE_MET_OTIS_TODAY"]),
    "COOLDOWN_SWARM": (
        ["engine/overworld/wildmons.asm", "engine/pokedex/pokedex.asm",
         "engine/pokegear/pokegear.asm", "maps/cities/GoldenrodCity/asm/GoldenrodPokeBrosHouse.asm"],
        ["engine/events/specials.asm"],
        ["DAILYFLAGS1_SWARM_F", "ENGINE_SWARM"]),
    "COOLDOWN_PHOTOGRAPH": (
        ["maps/cities/CianwoodCity/asm/CianwoodPhotoStudio.asm"],
        ["maps/cities/CianwoodCity/asm/CianwoodPhotoStudio.asm"],
        ["ENGINE_CIANWOOD_PHOTOGRAPH"]),
}

# One-time rewards: their EVENT_ flags must keep gating them.
ONE_TIME = {
    "maps/areas/LakeOfRage/asm/LakeOfRage.asm": "EVENT_GOT_BLACKBELT_FROM_WESLEY",
    "maps/routes/asm/Route12.asm": "EVENT_GOT_SHARP_BEAK_FROM_MONICA",
    "maps/routes/asm/Route1.asm": "EVENT_GOT_PINK_BOW_FROM_TUSCANY",
    "maps/cities/BlackthornCity/asm/BlackthornCity.asm": "EVENT_GOT_SPELL_TAG_FROM_SANTOS",
    "maps/cities/GoldenrodCity/asm/GoldenrodDeptStore5F.asm": "EVENT_TM_DARK_PULSE",
}

# Daily systems that stay on the game day.
STAY_ON_GAME_DAY = {
    "maps/cities/GoldenrodCity/asm/GoldenrodDeptStore5F.asm": "ENGINE_GOLDENROD_DEPT_STORE_TM_GIVEAWAY",
}


def text(path):
    return (ROOT / path).read_text(encoding="utf-8")


@pytest.mark.parametrize("slot", EVENTS)
def test_event_checks_and_starts_its_slot(slot):
    checks, starts, old_flags = EVENTS[slot]
    for path in checks:
        pattern = (r"farcall IsSwarmActive" if path.startswith("engine/")
                   else rf"checkcooldown {slot}\b")
        assert re.search(pattern, text(path)), (slot, path)
    for path in starts:
        pattern = (rf"ld a, {slot}\s+farjp StartCooldown" if path.endswith("specials.asm")
                   else rf"ld a, {slot}\s+farcall StartCooldown"
                   if path.endswith((".asm",)) and path.startswith("engine/items")
                   or path.endswith("shuckle.asm")
                   else rf"startcooldown {slot}\b")
        assert re.search(pattern, text(path)), (slot, path)
    for path in set(checks + starts):
        body = text(path)
        for flag in old_flags:
            assert not re.search(rf"\b{flag}\b", body), (flag, path)


def test_slots_are_unique_and_fit_the_table():
    constants = text("constants/misc_constants.asm")
    names = re.findall(r"^\tconst (COOLDOWN_[A-Z_]+)\b", constants, re.M)
    # COOLDOWN_FRUIT_TREES is covered by test_regrow.py
    assert sorted(names) == sorted([*EVENTS, "COOLDOWN_FRUIT_TREES"])
    assert names[:7] == list(EVENTS)[:7]
    assert len(names) <= SLOTS
    assert "DEF NUM_COOLDOWN_SLOTS EQU COOLDOWN_TABLE1_SLOTS + COOLDOWN_TABLE2_SLOTS + COOLDOWN_TABLE3_SLOTS" in constants
    assert ("COOLDOWN_TABLE1_SLOTS EQU 7" in constants and "COOLDOWN_TABLE2_SLOTS EQU 5" in constants
            and "COOLDOWN_TABLE3_SLOTS EQU 1" in constants)


def test_one_time_rewards_and_game_day_systems_are_untouched():
    for path, flag in {**ONE_TIME, **STAY_ON_GAME_DAY}.items():
        assert re.search(rf"\b{flag}\b", text(path)), (flag, path)


def test_weekday_rules_are_kept():
    assert "readvar VAR_WEEKDAY" in text("maps/areas/MountMortar/asm/MountMortarSquare.asm")
    assert "ifequal FRIDAY" in text("maps/areas/UnionCave/asm/UnionCaveB2F.asm")
    underground = text("maps/cities/GoldenrodCity/asm/GoldenrodUnderground.asm")
    assert "ifequal MONDAY, .CheckMorn" in underground
    assert "ifequal TUESDAY, .DoHaircut" in underground


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


def run_abort_bug_contest(game, snapshot, contest_running):
    game.load_state(snapshot)
    write_table(game, bytes(SLOTS * SIZE))
    status = game.read("wStatusFlags2")[0]
    bit = 1 << 2  # STATUSFLAGS2_BUG_CONTEST_TIMER_F
    game.write("wStatusFlags2", bytes(((status | bit) if contest_running
                                       else (status & ~bit),)))
    game.hook("PlayerEvents")
    queue_script(game, "Script_AbortBugContest")
    game.tick(300)  # the script runs, then the overworld loop resumes
    game.hits.clear()
    if contest_running:
        game.until(lambda: read_table(game) != bytes(SLOTS * SIZE),
                   limit=3000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
    return read_table(game)


def test_abort_without_a_contest_does_not_start_the_cooldown(town):
    game, snapshot = town
    table = run_abort_bug_contest(game, snapshot, contest_running=False)
    assert table == bytes(SLOTS * SIZE)


def test_finished_contest_starts_only_the_bug_contest_cooldown(town):
    game, snapshot = town
    table = run_abort_bug_contest(game, snapshot, contest_running=True)
    slot = 3  # COOLDOWN_BUG_CONTEST
    assert table[slot * SIZE + 2] & 0x80
    assert table[:slot * SIZE] == bytes(slot * SIZE)
    assert table[(slot + 1) * SIZE:] == bytes((SLOTS - slot - 1) * SIZE)


def test_swarm_lasts_24_real_hours(town):
    from test_battle import call_rom_routine
    game, snapshot = town
    game.load_state(snapshot)
    game.write("wOptions5", bytes((game.read("wOptions5")[0] | 0x10,)))
    write_table(game, bytes(SLOTS * SIZE))
    bank, address = game.symbol("SwarmGrassWildMons")
    group, number = game.gb.memory[bank, address], game.gb.memory[bank, address + 1]
    game.write("wSwarmMapGroup", bytes((group,)))
    game.write("wSwarmMapNumber", bytes((number,)))

    def raw(day, hour, minute):
        for name, value in (("hRTCDayLo", day), ("hRTCHours", hour),
                            ("hRTCMinutes", minute), ("hRTCSeconds", 0)):
            game.gb.memory[game.symbol(name)[1]] = value

    def swarm_found():
        # Pokegear path: a real farcall chain; carry set means a swarm is running.
        call_rom_routine(game, "GetActiveSwarmSpeciesAndMap")
        return bool(game.gb.register_file.F & 0x10)

    raw(10, 6, 0)
    assert not swarm_found()
    call_rom_routine(game, "StoreSwarmMapIndices", de=(group << 8) | number)
    raw(10, 6, 0)
    assert swarm_found()
    raw(11, 5, 59)  # the game clock is irrelevant: only 23 h 59 min of real time
    assert swarm_found()
    raw(11, 6, 0)
    assert not swarm_found()


@pytest.mark.parametrize("path", ["maps/routes/asm/Route7NationalParkGate.asm",
                                  "maps/routes/asm/Route8NationalParkGate.asm"])
def test_contest_guards_say_their_line_then_the_time_left(path):
    assert re.search(r"over\. We hope you.*?done\s+promptbutton\s+farwritetext CooldownRemainingText",
                     text(path), re.S)


def test_kurt_and_mania_say_their_line_then_the_time_left():
    mania = text("maps/cities/CianwoodCity/asm/ManiasHouse.asm")
    assert re.search(r"iffalse \.returnshuckie\s+writetext ManiaText_TakeCareOfShuckle\s+"
                     r"promptbutton\s+farwritetext CooldownRemainingText", mania)
    kurt = text("maps/cities/AzaleaTown/asm/KurtsHouse.asm")
    assert re.search(r"I'm working!.*?done\s+promptbutton\s+farwritetext CooldownRemainingText",
                     kurt, re.S)
