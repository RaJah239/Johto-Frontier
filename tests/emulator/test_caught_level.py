"""Caught level >= 64 regression tests: MON_CAUGHTTIME stored in bits 6-7 of MON_AWAY,
full 8-bit MON_CAUGHTLEVEL, 4th stat page display, Poke Seer, and PC box round-trip."""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

SCREEN_WIDTH = 20

MON_AWAY_F = 0x01
MON_NATURE_MASK = 0x3E
CAUGHT_TIME_MASK = 0xC0

MORN_F = 0
DAY_F = 1
NITE_F = 2
EVE_F = 3

TIME_LABELS = {
    MORN_F: ("Morn", "Morning"),
    DAY_F: ("Day", "Day"),
    NITE_F: ("Nite", "Night"),
    EVE_F: ("Eve", "Evening"),
}

LV_TILE = 0x6E
SPACE_TILE = 0x7F
TERM_TILE = 0x50


def _encode(s: str) -> bytes:
    out = bytearray()
    for ch in s:
        if "A" <= ch <= "Z":
            out.append(0x80 + (ord(ch) - ord("A")))
        elif "a" <= ch <= "z":
            out.append(0xA0 + (ord(ch) - ord("a")))
        elif "0" <= ch <= "9":
            out.append(0xF6 + (ord(ch) - ord("0")))
        elif ch == ":":
            out.append(0x9C)
        elif ch == " ":
            out.append(SPACE_TILE)
        elif ch == "@":
            out.append(TERM_TILE)
        else:
            raise ValueError(f"Unsupported char: {ch!r}")
    return bytes(out)


def _tilemap_at(game, x, y, length):
    bank, base = game.symbol("wTilemap")
    addr = base + y * SCREEN_WIDTH + x
    return bytes(game.gb.memory[bank, addr + i] for i in range(length))


def _clear_tilemap_row(game, y):
    bank, base = game.symbol("wTilemap")
    addr = base + y * SCREEN_WIDTH
    for i in range(SCREEN_WIDTH):
        game.gb.memory[bank, addr + i] = SPACE_TILE


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_set_caught_data_high_levels_and_preserves_away_and_nature(town_state):
    """SetCaughtData stores full 8-bit caught level (>= 64) and writes caught time
    into bits 6-7 of MON_AWAY without disturbing MON_AWAY_F or nature."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyCount", bytes((1,)))
        base_away = (15 << 1) | MON_AWAY_F  # Modest + away bit set

        for time_of_day in (MORN_F, DAY_F, NITE_F, EVE_F):
            expected_time_bits = (((time_of_day + 1) & 3) << 6)
            for level in (5, 63, 64, 65, 66, 99, 100):
                game.write("wPartyMon1Away", bytes((base_away,)))
                game.write("wTimeOfDay", bytes((time_of_day,)))
                game.write("wCurPartyLevel", bytes((level,)))
                call_rom_routine(game, "SetCaughtData")

                assert game.read("wPartyMon1CaughtLevel")[0] == level
                away_after = game.read("wPartyMon1Away")[0]
                assert (away_after & CAUGHT_TIME_MASK) == expected_time_bits
                assert (away_after & (MON_AWAY_F | MON_NATURE_MASK)) == base_away

        # Gift mon clears caught level and caught time while preserving away/nature
        game.write("wPartyMon1Away", bytes((base_away | CAUGHT_TIME_MASK,)))
        call_rom_routine(game, "SetGiftPartyMonCaughtData", bc=0x0000)
        assert game.read("wPartyMon1CaughtLevel")[0] == 0
        assert game.read("wPartyMon1Away")[0] == base_away


def test_stats_screen_fourth_page_high_caught_levels(town_state):
    """4th stat page displays caught time and level accurately for levels 64, 65, 100
    (not blank/unknown, not 'Hatched:', not level mod 64, not corrupted time of day)."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyCount", bytes((1,)))
        game.write("wPartyMon1Away", bytes(((3 << 1) | MON_AWAY_F,)))  # Adamant + away

        for time_of_day, (short_time, _) in TIME_LABELS.items():
            for level in (64, 65, 100):
                game.write("wTimeOfDay", bytes((time_of_day,)))
                game.write("wCurPartyLevel", bytes((level,)))
                call_rom_routine(game, "SetCaughtData")

                # Copy party mon 1 into wTempMon
                mon_bytes = game.read("wPartyMon1", 48)
                game.write("wTempMon", mon_bytes)

                _clear_tilemap_row(game, 8)
                _clear_tilemap_row(game, 9)
                call_rom_routine(game, "StatsScreen_placeCaughtTime")
                call_rom_routine(game, "StatsScreen_placeCaughtLocation")
                call_rom_routine(game, "StatsScreen_placeCaughtLevel")

                assert _tilemap_at(game, 1, 8, 4) == _encode("Met:")
                assert _tilemap_at(game, 6, 8, len(short_time)) == _encode(short_time)
                assert _tilemap_at(game, 11, 8, 1) == bytes((LV_TILE,))
                lv_str = str(level)
                assert _tilemap_at(game, 12, 8, len(lv_str)) == _encode(lv_str)

        # Hatched egg (level 1) still displays "Hatched:" and time at col 10
        game.write("wCurPartyMon", bytes((0,)))
        game.write("wTimeOfDay", bytes((NITE_F,)))
        call_rom_routine(game, "SetEggMonCaughtData")
        game.write("wTempMon", game.read("wPartyMon1", 48))
        _clear_tilemap_row(game, 8)
        call_rom_routine(game, "StatsScreen_placeCaughtTime")
        call_rom_routine(game, "StatsScreen_placeCaughtLocation")
        call_rom_routine(game, "StatsScreen_placeCaughtLevel")
        assert _tilemap_at(game, 1, 8, 8) == _encode("Hatched:")
        assert _tilemap_at(game, 10, 8, 4) == _encode("Nite")


def test_poke_seer_reads_high_caught_levels_and_time(town_state):
    """Poke Seer formats caught levels >= 64 and reads caught time from MON_CAUGHTTIME."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyCount", bytes((1,)))
        game.write("wCurPartyMon", bytes((0,)))

        for time_of_day, (_, full_time) in TIME_LABELS.items():
            for level in (64, 65, 100):
                game.write("wTimeOfDay", bytes((time_of_day,)))
                game.write("wCurPartyLevel", bytes((level,)))
                call_rom_routine(game, "SetCaughtData")
                call_rom_routine(game, "ReadCaughtData")

                lv_str = str(level)
                assert game.read("wSeerCaughtLevelString", len(lv_str)) == _encode(lv_str)
                assert game.read("wSeerTimeOfDay", len(full_time)) == _encode(full_time)


def test_pc_box_preserves_high_caught_level_and_time(town_state):
    """EncodeBufferMon / DecodeBufferMon preserves full caught level, caught time,
    nature, and MON_AWAY_F."""
    with Game() as game:
        game.load_state(town_state)
        base_away = (23 << 1) | MON_AWAY_F  # Careful + away bit
        game.write("wBufferMonSpecies", bytes((150,)))
        game.write("wBufferMonAway", bytes((base_away,)))
        game.write("wTimeOfDay", bytes((DAY_F,)))
        game.write("wCurPartyLevel", bytes((100,)))

        hl = game.symbol("wBufferMonCaughtData")[1]
        call_rom_routine(game, "SetBoxmonOrEggmonCaughtData", hl=hl)

        expected_away = base_away | (((DAY_F + 1) & 3) << 6)
        assert game.read("wBufferMonCaughtLevel")[0] == 100
        assert game.read("wBufferMonAway")[0] == expected_away

        call_rom_routine(game, "EncodeBufferMon")
        call_rom_routine(game, "DecodeBufferMon")

        assert game.read("wBufferMonCaughtLevel")[0] == 100
        assert game.read("wBufferMonAway")[0] == expected_away
