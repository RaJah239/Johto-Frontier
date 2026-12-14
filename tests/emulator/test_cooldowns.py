"""Phase 2: persistent 24 hour reward cooldowns driven by the raw RTC.

Routine probes run with "Real Time Clock: Off" so hRTC* is under test control;
the save/reload test uses the real RTC path.
"""

import random

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

NO_RTC_BIT = 1 << 4
CYCLE = 140 * 1440
CARRY = 0x10
SLOTS = 13
SIZE = 3


TABLES = (("wCooldowns", 7), ("wCooldowns2", 5), ("wCooldowns3", 1))


def read_table(game):
    """All cooldown records in slot order, joined across the three tables."""
    return b"".join(game.read(name, count * SIZE) for name, count in TABLES)


def write_table(game, data):
    data = bytes(data).ljust(SLOTS * SIZE, b"\0")
    offset = 0
    for name, count in TABLES:
        game.write(name, data[offset:offset + count * SIZE])
        offset += count * SIZE


def hram_write(game, name, value):
    game.gb.memory[game.symbol(name)[1]] = value


def hram(game, name):
    return game.gb.memory[game.symbol(name)[1]]


def set_raw(game, day, hour, minute, second=0):
    for name, value in zip(("hRTCDayLo", "hRTCHours", "hRTCMinutes",
                            "hRTCSeconds"), (day, hour, minute, second)):
        hram_write(game, name, value)


def claim(game, slot):
    call_rom_routine(game, "StartCooldown", a=slot)


def check(game, slot):
    """Return minutes left, or None when the reward is available."""
    call_rom_routine(game, "CheckCooldown", a=slot)
    regs = game.gb.register_file
    return regs.HL if regs.F & CARRY else None


def record(game, slot):
    return read_table(game)[slot * SIZE:(slot + 1) * SIZE]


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


def test_new_game_has_no_cooldowns(town):
    game, snapshot = town
    game.load_state(snapshot)
    assert read_table(game) == bytes(SLOTS * SIZE)


def test_exactly_24_hours(game):
    set_raw(game, 10, 12, 0, 0)
    claim(game, 2)
    assert check(game, 2) == 1440
    set_raw(game, 11, 11, 59, 59)
    assert check(game, 2) == 1  # 23:59:59 later: still locked
    set_raw(game, 11, 12, 0, 0)
    assert check(game, 2) is None  # 24:00:00 later: available


def test_claim_is_rounded_up_never_early(game):
    set_raw(game, 10, 12, 0, 30)
    claim(game, 0)
    set_raw(game, 11, 12, 0, 59)  # 23:59:59 + 30 s after the claim minute
    assert check(game, 0) == 1
    set_raw(game, 11, 12, 1, 0)
    assert check(game, 0) is None  # at most 59 s late, never early


def test_slots_are_independent(game):
    set_raw(game, 3, 8, 0, 0)
    claim(game, 0)
    set_raw(game, 3, 9, 0, 0)
    claim(game, 3)
    assert check(game, 1) is None and check(game, 2) is None
    set_raw(game, 3, 12, 0, 0)
    assert check(game, 0) == 1440 - 240
    assert check(game, 3) == 1440 - 180
    set_raw(game, 4, 8, 0, 0)
    assert check(game, 0) is None
    assert check(game, 3) == 60


def test_cycle_wrap_does_not_release_early(game):
    set_raw(game, 139, 23, 0, 0)
    claim(game, 5)
    set_raw(game, 0, 22, 59, 59)  # day counter wrapped 139 -> 0
    assert check(game, 5) == 1
    set_raw(game, 0, 23, 0, 0)
    assert check(game, 5) is None


def test_game_clock_edits_cannot_change_a_cooldown(game):
    set_raw(game, 20, 6, 15, 0)
    claim(game, 1)
    before = record(game, 1)
    set_raw(game, 20, 18, 15, 0)
    expected = check(game, 1)
    assert expected == 1440 - 12 * 60
    rng = random.Random(7)
    for _ in range(100):
        game.write("wStartDay", bytes((rng.randrange(7), rng.randrange(24),
                                       rng.randrange(60), rng.randrange(60))))
        assert check(game, 1) == expected
        assert record(game, 1) == before


def test_rtc_set_back_never_extends_beyond_a_day(game):
    set_raw(game, 10, 12, 0, 0)
    claim(game, 4)
    set_raw(game, 8, 12, 0, 0)  # RTC rolled back two days
    assert check(game, 4) is None
    assert record(game, 4) == bytes(SIZE)  # stale record cleared


def test_invalid_records_never_lock_longer_than_a_day(game):
    rng = random.Random(99)
    for _ in range(150):
        set_raw(game, rng.randrange(140), rng.randrange(24), rng.randrange(60))
        raw = bytes(rng.randrange(256) for _ in range(SIZE))
        write_table(game, raw)
        left = check(game, 0)
        assert left is None or 1 <= left <= 1441, raw.hex()


def test_sweep_clears_expired_and_invalid_only(game):
    set_raw(game, 50, 12, 0, 0)
    claim(game, 4)
    set_raw(game, 50, 13, 0, 0)
    claim(game, 5)
    write_table(game, read_table(game)[:6 * SIZE]
                + bytes((0xFF, 0xFF, 0xFF)))
    set_raw(game, 51, 12, 30, 0)  # slot 4 expired, slot 5 has 30 min left
    call_rom_routine(game, "SweepCooldowns")
    assert record(game, 4) == bytes(SIZE)
    assert record(game, 5) != bytes(SIZE)
    assert record(game, 6) == bytes(SIZE)  # invalid record cleared
    assert check(game, 5) == 30


def test_script_wrappers_report_time_left(game):
    set_raw(game, 10, 12, 0, 0)
    game.write("wScriptVar", bytes((2,)))
    call_rom_routine(game, "StartCooldownScript")
    set_raw(game, 10, 23, 25, 0)  # 11 h 25 min later: 12 hrs 35 mins left
    game.write("wScriptVar", bytes((2,)))
    call_rom_routine(game, "CheckCooldownScript")
    assert game.read("wScriptVar") == b"\x01"
    assert tuple(game.read("wStringBuffer2", 2)) == (12, 35)
    game.write("wScriptVar", bytes((3,)))
    call_rom_routine(game, "CheckCooldownScript")
    assert game.read("wScriptVar") == b"\x00"


def test_cooldown_survives_saving_resetting_and_loading():
    with Game() as game:
        reach_town(game)
        game.tick(120)
        now = (hram(game, "hRTCDayLo") * 1440 + hram(game, "hRTCHours") * 60 +
               hram(game, "hRTCMinutes"))
        expiry = (now + 600) % CYCLE
        slot = bytes((expiry & 0xFF, (expiry >> 8) & 0xFF,
                      (expiry >> 16) | 0x80))
        cooldowns = bytes(3 * SIZE) + slot + bytes((SLOTS - 4) * SIZE)
        write_table(game, cooldowns)
        game.hook("SaveGameData")
        game.hook("SaveBackupChecksum")
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000,
                   button="a")
        game.tick(120)
        assert read_table(game) == cooldowns
        ram, rtc = game.export_cartridge()
        checksum_bank, checksum_address = game.symbol("sChecksum")

    def reload(ram_image):
        with Game(ram=ram_image, rtc=rtc) as loaded:
            for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                         "PlayerEvents"):
                loaded.hook(name)
            loaded.until(lambda: "_TitleScreen" in loaded.hits, limit=4000,
                         button="a")
            loaded.until(lambda: "MainMenuJoypadLoop" in loaded.hits,
                         limit=2000, button="start")
            loaded.until(lambda: "Continue" in loaded.hits, limit=2000,
                         button="a")
            loaded.until(lambda: "PlayerEvents" in loaded.hits, limit=3000,
                         button="a")
            assert read_table(loaded) == cooldowns
            call_rom_routine(loaded, "CheckCooldown", a=3)
            regs = loaded.gb.register_file
            assert regs.F & CARRY and 590 <= regs.HL <= 601

    reload(ram)  # normal continue
    damaged = bytearray(ram)  # primary checksum broken: backup copy is used
    damaged[checksum_bank * 0x2000 + checksum_address - 0xA000] ^= 1
    reload(bytes(damaged))


def raw_days_since(game, stored, today):
    address = game.symbol("wTimerEventStartDay")[1]
    game.write("wTimerEventStartDay", bytes((stored,)))
    hram_write(game, "hRTCDayLo", today)
    call_rom_routine(game, "RawDaysSince", hl=address)
    return game.gb.register_file.A, game.read("wTimerEventStartDay")[0]


def test_daycare_days_count_raw_rtc_days_only(game):
    assert raw_days_since(game, 8, 10) == (2, 10)
    assert raw_days_since(game, 138, 1) == (3, 1)  # 140 day wrap
    assert raw_days_since(game, 5, 5) == (0, 5)
    rng = random.Random(3)
    for _ in range(50):  # the game clock cannot make days pass or un-pass
        game.write("wStartDay", bytes((rng.randrange(7), rng.randrange(24),
                                       rng.randrange(60), rng.randrange(60))))
        game.write("wCurDay", bytes((rng.randrange(140),)))
        assert raw_days_since(game, 20, 21) == (1, 21)


def test_every_slot_has_its_own_record(game):
    set_raw(game, 20, 8, 0, 0)
    for slot in range(SLOTS):
        claim(game, slot)
        table = read_table(game)
        assert [table[i * SIZE:(i + 1) * SIZE] != bytes(SIZE)
                for i in range(SLOTS)] == [i <= slot for i in range(SLOTS)]
    for slot in range(SLOTS):
        assert check(game, slot) == 1440
    set_raw(game, 21, 8, 0, 0)
    for slot in range(SLOTS):
        assert check(game, slot) is None
    assert read_table(game) == bytes(SLOTS * SIZE)


def test_remaining_text_strings_are_terminated_before_each_number():
    """A string followed by a text_decimal needs its own "@": without it the text
    engine reads on into the next command's bytes and prints them as letters."""
    import re as _re
    from pathlib import Path
    root = Path(__file__).resolve().parents[2]
    source = (root / "engine/overworld/cooldown.asm").read_text(encoding="utf-8")
    block = source[source.index("CooldownRemainingText::"):]
    lines = [ln.strip() for ln in block.splitlines()[1:12]]
    for i, line in enumerate(lines):
        if line.startswith("text_decimal") and i > 0:
            assert lines[i - 1].endswith('@"'), lines[i - 1]
