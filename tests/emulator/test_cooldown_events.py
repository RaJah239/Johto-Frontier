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
SLOTS, SIZE = 7, 3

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
    "maps/cities/AzaleaTown/asm/KurtsHouse.asm": "ENGINE_KURT_MAKING_BALLS",
    "maps/cities/CianwoodCity/asm/CianwoodPhotoStudio.asm": "ENGINE_CIANWOOD_PHOTOGRAPH",
    "maps/areas/LakeOfRage/asm/LakeOfRage.asm": "ENGINE_MET_OTIS_TODAY",
    "maps/cities/GoldenrodCity/asm/GoldenrodDeptStore5F.asm": "ENGINE_GOLDENROD_DEPT_STORE_TM_GIVEAWAY",
}


def text(path):
    return (ROOT / path).read_text(encoding="utf-8")


@pytest.mark.parametrize("slot", EVENTS)
def test_event_checks_and_starts_its_slot(slot):
    checks, starts, old_flags = EVENTS[slot]
    for path in checks:
        assert re.search(rf"checkcooldown {slot}\b", text(path)), (slot, path)
    for path in starts:
        pattern = (rf"startcooldown {slot}\b" if path.endswith("mart.asm") is False
                   else rf"ld a, {slot}\s+farcall StartCooldown")
        assert re.search(pattern, text(path)), (slot, path)
    for path in set(checks + starts):
        body = text(path)
        for flag in old_flags:
            assert not re.search(rf"\b{flag}\b", body), (flag, path)


def test_slots_are_unique_and_fit_the_table():
    constants = text("constants/misc_constants.asm")
    names = re.findall(r"^\tconst (COOLDOWN_[A-Z_]+)$", constants, re.M)
    assert names == list(EVENTS)
    assert len(names) <= SLOTS
    assert f"DEF NUM_COOLDOWN_SLOTS EQU {SLOTS}" in constants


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
    game.write("wCooldowns", bytes(SLOTS * SIZE))
    status = game.read("wStatusFlags2")[0]
    bit = 1 << 2  # STATUSFLAGS2_BUG_CONTEST_TIMER_F
    game.write("wStatusFlags2", bytes(((status | bit) if contest_running
                                       else (status & ~bit),)))
    game.hook("PlayerEvents")
    queue_script(game, "Script_AbortBugContest")
    game.tick(300)  # the script runs, then the overworld loop resumes
    game.hits.clear()
    if contest_running:
        game.until(lambda: game.read("wCooldowns", SLOTS * SIZE) != bytes(SLOTS * SIZE),
                   limit=3000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
    return game.read("wCooldowns", SLOTS * SIZE)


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
