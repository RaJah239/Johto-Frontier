"""Individual Pokémon natures: storage in MON_AWAY, stat modifiers, stats screen UI,
Battle Tower / trainer party overrides, PC boxes, and Dueling Book custom teams."""

import struct

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine, queue_warp
from test_shiny import SHINY_MASK, feed_battle_random

MAGIKARP = SPECIES["MAGIKARP"]
GYARADOS = SPECIES["GYARADOS"]
MEWTWO = SPECIES["MEWTWO"]
FAIRY = 28
ICE = 25

MON_NATURE_MASK = 0x3E
MON_AWAY_F = 1
NUM_NATURES = 25
RANDOM_NATURE = 0xFF

HARDY = 0    # neutral
ADAMANT = 3  # +Atk, -SpAtk
TIMID = 10   # +Spd, -Atk
MODEST = 15  # +SpAtk, -Atk
CAREFUL = 23 # +SpDef, -SpAtk
QUIRKY = 24  # neutral

UP_ARROW = 0xD8    # "▲"
DOWN_ARROW = 0xEE  # "▼"
SCREEN_WIDTH = 20

# Stat tilemap rows on Blue page (col 11)
ROW_ATK = 8
ROW_DEF = 10
ROW_SATK = 12
ROW_SDEF = 14
ROW_SPD = 16


def _tilemap_at(game, x, y, length=1):
    bank, base = game.symbol("wTilemap")
    addr = base + y * SCREEN_WIDTH + x
    return bytes(game.gb.memory[bank, addr + i] for i in range(length))


def _decode_nature(away_byte):
    return (away_byte & MON_NATURE_MASK) >> 1


def _read_u16_be(data, offset=0):
    return struct.unpack(">H", data[offset : offset + 2])[0]


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_generate_nature_covers_all_25_and_rejects_out_of_range(town_state):
    """GenerateNature maps rolls 0..24 to (n << 1), rejects 25..31, leaves bit 0 clear."""
    with Game() as game:
        game.load_state(town_state)
        seen = []
        for roll in range(NUM_NATURES):
            feed_battle_random(game, (25 + (roll % 7), roll))
            call_rom_routine(game, "GenerateNature", bc=0x1234, de=0x5678, hl=0x9ABC)
            rf = game.gb.register_file
            assert (rf.B << 8 | rf.C) == 0x1234
            assert (rf.D << 8 | rf.E) == 0x5678
            assert rf.HL == 0x9ABC
            assert (rf.A & 1) == 0
            assert rf.A == (roll << 1)
            seen.append(_decode_nature(rf.A))
        assert seen == list(range(NUM_NATURES))


def test_calc_mon_stats_uses_15_for_every_dv(town_state):
    """CalcMonStats uses a DV of 15 for every stat, whatever the mon's DVs."""
    level, ev = 50, 100
    with Game() as game:
        game.load_state(town_state)
        game.write("wCurSpecies", [MEWTWO])
        game.write("wCurPartySpecies", [MEWTWO])
        game.write("wCurPartyLevel", bytes((level,)))
        call_rom_routine(game, "GetBaseData")
        base = game.read("wBaseStats", 6)
        results = set()
        for dvs in (b"\x00\x00", b"\x5A\xA5", b"\xFF\xFF"):
            game.write("wTempMonEVs", bytes([ev] * 6))
            game.write("wTempMonAway", bytes((HARDY << 1,)))
            game.write("wTempMonDVs", dvs)
            hl = game.symbol("wTempMonEVs")[1] - 1
            de = game.symbol("wTempMonMaxHP")[1]
            call_rom_routine(game, "CalcMonStats", bc=0x0100, de=de, hl=hl)
            raw = game.read("wTempMonMaxHP", 12)
            results.add(tuple(_read_u16_be(raw, i * 2) for i in range(6)))
        assert len(results) == 1, results
        core = [((b + 15) * 2 + ev // 4) * level // 100 for b in base]
        assert results.pop() == (core[0] + level + 10, *(s + 5 for s in core[1:]))


def test_calc_mon_stats_applies_nature_modifiers_and_ignores_away_bit(town_state):
    """CalcMonStats applies +10% / -10% to non-HP stats and ignores MON_AWAY_F (bit 0)."""
    def calc_stats(game, nature, away_bit=0):
        game.write("wCurSpecies", [MEWTWO])
        game.write("wCurPartySpecies", [MEWTWO])
        game.write("wCurPartyLevel", bytes((50,)))
        call_rom_routine(game, "GetBaseData")
        game.write("wTempMonEVs", bytes([100] * 6))
        game.write("wTempMonAway", bytes(((nature << 1) | away_bit,)))
        game.write("wTempMonDVs", b"\xFF\xFF")
        hl = game.symbol("wTempMonEVs")[1] - 1
        de = game.symbol("wTempMonMaxHP")[1]
        call_rom_routine(game, "CalcMonStats", bc=0x0100, de=de, hl=hl)
        raw = game.read("wTempMonMaxHP", 12)
        return tuple(_read_u16_be(raw, i * 2) for i in range(6))

    with Game() as game:
        game.load_state(town_state)
        hp0, atk0, def0, spd0, satk0, sdef0 = calc_stats(game, HARDY)
        assert calc_stats(game, HARDY, away_bit=MON_AWAY_F) == (hp0, atk0, def0, spd0, satk0, sdef0)

        hp, atk, df, spd, satk, sdef = calc_stats(game, ADAMANT, away_bit=MON_AWAY_F)
        assert hp == hp0
        assert atk == (atk0 * 11) // 10
        assert df == def0
        assert spd == spd0
        assert satk == (satk0 * 9) // 10
        assert sdef == sdef0

        hp, atk, df, spd, satk, sdef = calc_stats(game, TIMID)
        assert hp == hp0
        assert atk == (atk0 * 9) // 10
        assert df == def0
        assert spd == (spd0 * 11) // 10
        assert satk == satk0
        assert sdef == sdef0


def test_stats_screen_pink_mood_and_blue_nature_arrows(town_state):
    """Pink page shows Mood/ at (0, 16) and value at (0, 17); Blue page shows
    Nature/ at (0, 15) and ▲ / ▼ at col 11 on the boosted/lowered stat rows
    (none for neutral)."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wTempMonSpecies", [GYARADOS])
        game.write("wCurSpecies", [GYARADOS])
        game.write("wCurPartySpecies", [GYARADOS])
        call_rom_routine(game, "GetBaseData")
        game.write("wTempMonLevel", bytes((50,)))
        game.write("wTempMonHappiness", bytes((120,)))  # Average
        game.write("wTempMonHP", b"\x00\x64")
        game.write("wTempMonMaxHP", b"\x00\x64")
        game.write("wTempMonAttack", b"\x00\x80")
        game.write("wTempMonDefense", b"\x00\x70")
        game.write("wTempMonSpeed", b"\x00\x60")
        game.write("wTempMonSpclAtk", b"\x00\x50")
        game.write("wTempMonSpclDef", b"\x00\x58")
        game.write("wMonType", bytes((0,)))

        # Pink page: Mood/ label at (0, 16) and mood value ("Average") at (0, 17)
        game.write("wTilemap", b"\x7F" * (20 * 18))
        call_rom_routine(game, "LoadPinkPage")
        # "Mood/" = M(8C) o(AE) o(AE) d(A3) /(F3)
        assert _tilemap_at(game, 0, 16, 5) == bytes((0x8C, 0xAE, 0xAE, 0xA3, 0xF3))
        # "Average" = A(80) v(B5) e(A4) r(B1) a(A0) g(A6) e(A4)
        assert _tilemap_at(game, 0, 17, 7) == bytes((0x80, 0xB5, 0xA4, 0xB1, 0xA0, 0xA6, 0xA4))

        # Blue page with Timid (+Spd, -Atk): ▲ at (11, ROW_SPD), ▼ at (11, ROW_ATK)
        game.write("wTempMonAway", bytes((TIMID << 1,)))
        game.write("wTilemap", b"\x7F" * (20 * 18))
        call_rom_routine(game, "LoadBluePage")
        # "Nature/" = N(8D) a(A0) t(B3) u(B4) r(B1) e(A4) /(F3)
        assert _tilemap_at(game, 0, 15, 7) == bytes((0x8D, 0xA0, 0xB3, 0xB4, 0xB1, 0xA4, 0xF3))
        assert _tilemap_at(game, 11, ROW_SPD)[0] == UP_ARROW
        assert _tilemap_at(game, 11, ROW_ATK)[0] == DOWN_ARROW
        assert _tilemap_at(game, 11, ROW_DEF)[0] == 0x7F
        assert _tilemap_at(game, 11, ROW_SATK)[0] == 0x7F
        assert _tilemap_at(game, 11, ROW_SDEF)[0] == 0x7F

        # Blue page with Hardy (neutral): no arrows
        game.write("wTempMonAway", bytes((HARDY << 1,)))
        game.write("wTilemap", b"\x7F" * (20 * 18))
        call_rom_routine(game, "LoadBluePage")
        for row in (ROW_ATK, ROW_DEF, ROW_SATK, ROW_SDEF, ROW_SPD):
            assert _tilemap_at(game, 11, row)[0] == 0x7F


def test_battle_tower_compact_mon_explicit_and_random_nature(town_state):
    """ExpandBattleTowerCompactMonToTemp applies explicit nature (arg 7) and
    rolls a valid random nature when RANDOM_NATURE ($FF)."""
    with Game() as game:
        game.load_state(town_state)
        buf = game.symbol("wTilemap")[1]
        # Compact bt_mon: 16-bit species, item, 4 16-bit moves, nature, hp_type
        game.write("wTilemap", bytes((GYARADOS, 0, 0, 33, 0, 0, 0, 0, 0, 0, 0, ADAMANT, ICE)))
        call_rom_routine(game, "ExpandBattleTowerCompactMonToTemp", bc=0x0100, hl=buf)
        assert _decode_nature(game.read("wBT_OTTempMon1Away")[0]) == ADAMANT
        assert game.read("wBT_OTTempMon1HiddenPowerType")[0] == ICE

        game.write("wTilemap", bytes((GYARADOS, 0, 0, 33, 0, 0, 0, 0, 0, 0, 0, RANDOM_NATURE, 0)))
        call_rom_routine(game, "ExpandBattleTowerCompactMonToTemp", bc=0x0100, hl=buf)
        assert 0 <= _decode_nature(game.read("wBT_OTTempMon1Away")[0]) < NUM_NATURES


def test_trainer_party_traits_and_default_random_nature(town_state):
    """TRAINERTYPE_TRAITS reads a 2nd byte for nature (or RANDOM_NATURE), while
    normal trainers roll a random nature."""
    flags = 0x80  # TRAINERTYPE_TRAITS
    mons = (
        (GYARADOS, 0, ADAMANT),
        (GYARADOS, SHINY_MASK | ICE, MODEST),
        (GYARADOS, 0, RANDOM_NATURE),
    )
    # level, 16-bit species index, traits, nature
    data = b"".join(bytes((50, sp, 0, traits, nat)) for sp, traits, nat in mons)
    with Game() as game:
        game.load_state(town_state)
        buf = game.symbol("wTilemap")[1]
        game.write("wTilemap", data + b"\xff")
        game.write("wOtherTrainerType", bytes((flags,)))
        game.write("wOTPartyCount", b"\x00\xff")
        call_rom_routine(game, "ReadTrainerPartyPieces", a=flags, de=buf)
        assert game.read("wOTPartyCount")[0] == len(mons)

        stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
        bank, away_base = game.symbol("wOTPartyMon1Away")
        _, atk_base = game.symbol("wOTPartyMon1Attack")

        nat0 = _decode_nature(game.gb.memory[bank, away_base + 0 * stride])
        nat1 = _decode_nature(game.gb.memory[bank, away_base + 1 * stride])
        nat2 = _decode_nature(game.gb.memory[bank, away_base + 2 * stride])
        assert nat0 == ADAMANT
        assert nat1 == MODEST
        assert 0 <= nat2 < NUM_NATURES

        # Adamant Gyarados has higher Attack than Modest Gyarados at identical level/DVs
        atk0 = _read_u16_be(bytes(game.gb.memory[bank, atk_base + i] for i in range(2)))
        atk1 = _read_u16_be(bytes(game.gb.memory[bank, atk_base + stride + i] for i in range(2)))
        assert atk0 > atk1


def test_pc_box_preserves_nature_and_away_bit(town_state):
    """EncodeBufferMon / DecodeBufferMon preserves both MON_AWAY_F and nature."""
    with Game() as game:
        game.load_state(town_state)
        away_val = (CAREFUL << 1) | MON_AWAY_F
        game.write("wBufferMonSpecies", [GYARADOS])
        game.write("wBufferMonAway", bytes((away_val,)))
        call_rom_routine(game, "EncodeBufferMon")
        call_rom_routine(game, "DecodeBufferMon")
        assert game.read("wBufferMonAway")[0] == away_val


def test_custom_teams_preserve_nature_hp_form_and_shiny(town_state):
    """Dueling Book custom teams pack and unpack all 5 nature bits cleanly
    alongside Hidden Power type, Unown letter, and shininess."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyCount", bytes((1,)))
        game.write("wPartySpecies", bytes((GYARADOS, 0xFF)))
        game.write("wPartyMon1Species", [GYARADOS])
        game.write("wPartyMon1Moves", bytes((33, 0, 0, 0)))
        game.write("wPartyMon1DVs", b"\xAB\xCD")

        for nat in (HARDY, ADAMANT, TIMID, CAREFUL, QUIRKY):
            game.write("wPartyMon1Away", bytes(((nat << 1) | MON_AWAY_F,)))
            game.write("wPartyMon1HiddenPowerType", bytes((FAIRY,)))
            game.write("wPartyMon1UnownForm", bytes((SHINY_MASK | 17,)))
            game.write("wCustomTeamSlot", bytes((0,)))
            call_rom_routine(game, "CustomTeams_WritePartyToSlot")
            call_rom_routine(game, "CustomTeams_LoadOpponent")
            assert _decode_nature(game.read("wBT_OTMon1Away")[0]) == nat
            assert game.read("wBT_OTMon1HiddenPowerType")[0] == FAIRY
            assert game.read("wBT_OTMon1UnownForm")[0] == (SHINY_MASK | 17)
            assert game.read("wBT_OTMon1DVs", 2) == b"\xAB\xCD"


BATTLE_PLAZA_GROUP = 17
BATTLE_PLAZA_MART_MAP = 5
CRYSTAL_ITEM = 0x78


def _encode_menu_text(s: str) -> bytes:
    out = bytearray()
    for ch in s:
        if "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(0xF6 + ord(ch) - ord("0"))
        elif ch == " ":
            out.append(0x7F)
        elif ch == "×":
            out.append(0xF1)
        elif ch == "▲":
            out.append(UP_ARROW)
        elif ch == "▼":
            out.append(DOWN_ARROW)
        else:
            raise ValueError(f"Unsupported char: {ch!r}")
    return bytes(out)


def _set_crystals(game: Game, qty: int) -> None:
    if qty > 0:
        game.write("wNumItems", bytes((1, CRYSTAL_ITEM, qty, 0xFF)))
    else:
        game.write("wNumItems", bytes((0, 0xFF)))


def _crystal_count(game: Game) -> int:
    num = game.read("wNumItems")[0]
    items = game.read("wItems", num * 2)
    for i in range(0, len(items), 2):
        if items[i] == CRYSTAL_ITEM:
            return items[i + 1]
    return 0


@pytest.fixture(scope="module")
def plaza_mart_state(town_state):
    """Standing directly below the Battle Plaza Mart Nature Changer NPC at (7, 5)."""
    with Game() as game:
        game.load_state(town_state)
        queue_warp(game, BATTLE_PLAZA_GROUP, BATTLE_PLAZA_MART_MAP, 7, 6)
        game.tick(300)
        assert game.read("wMapGroup", 2) == bytes((BATTLE_PLAZA_GROUP, BATTLE_PLAZA_MART_MAP))
        game.press("up", 2, 15)
        return game.save_state()


def test_nature_changer_npc_changes_nature_and_recalcs_stats(plaza_mart_state):
    """Battle Plaza Mart Nature Changer shows Option A list with all 25 natures,
    supports Left/Right paging, charges 10 Crystals, preserves MON_AWAY_F, and
    recalculates stats without modifying current HP."""
    with Game() as game:
        # Compute baseline level-50 Hardy stats in an isolated probe, then reload
        # plaza_mart_state so gameplay execution context is intact.
        game.load_state(plaza_mart_state)
        game.write("wPartyMon1Level", bytes((50,)))
        game.write("wPartyMon1Away", bytes(((HARDY << 1) | MON_AWAY_F,)))
        game.write("wCurSpecies", game.read("wPartyMon1Species"))
        game.write("wCurPartyLevel", bytes((50,)))
        call_rom_routine(game, "GetBaseData")
        hl = game.symbol("wPartyMon1EVs")[1] - 1
        de = game.symbol("wPartyMon1MaxHP")[1]
        call_rom_routine(game, "CalcMonStats", bc=0x0100, de=de, hl=hl)
        orig_atk = _read_u16_be(game.read("wPartyMon1Attack", 2))
        orig_satk = _read_u16_be(game.read("wPartyMon1SpclAtk", 2))

        game.load_state(plaza_mart_state)
        _set_crystals(game, 15)
        game.write("wPartyMon1Level", bytes((50,)))
        game.write("wPartyMon1Away", bytes(((HARDY << 1) | MON_AWAY_F,)))
        game.write("wPartyMon1HP", bytes((0, 25)))

        # Talk -> intro line1-2 -> cont -> para + Yes/No -> Yes -> "Which #mon?" -> party menu -> lead mon
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 90)
        game.press("a", 2, 90)

        # Verify top boxes and first 6 inline rows
        assert _encode_menu_text("Cost×10") in _tilemap_at(game, 0, 1, 9)
        assert _encode_menu_text("Now") in _tilemap_at(game, 10, 0, 10)
        assert _encode_menu_text("Hardy") in _tilemap_at(game, 10, 1, 10)
        expected_page1 = [
            (5, "Lonely  ▲Atk ▼Def"),
            (7, "Adamant ▲Atk ▼SpA"),
            (9, "Naughty ▲Atk ▼SpD"),
            (11, "Brave   ▲Atk ▼Spe"),
            (13, "Hardy   Neutral"),
            (15, "Bold    ▲Def ▼Atk"),
        ]
        for row, text in expected_page1:
            assert _tilemap_at(game, 2, row, len(text)) == _encode_menu_text(text)

        # Right pages down 6 rows -> Impish, Lax, Relaxed, Docile visible on page 2
        game.press("right", 2, 30)
        assert _tilemap_at(game, 2, 5, 17) == _encode_menu_text("Impish  ▲Def ▼SpA")
        assert _tilemap_at(game, 2, 7, 17) == _encode_menu_text("Lax     ▲Def ▼SpD")
        assert _tilemap_at(game, 2, 9, 17) == _encode_menu_text("Relaxed ▲Def ▼Spe")
        assert _tilemap_at(game, 2, 11, 15) == _encode_menu_text("Docile  Neutral")

        # Left pages back to page 1, move down 1 to Adamant, confirm
        game.press("left", 2, 30)
        game.press("down", 2, 15)
        game.press("a", 2, 90)   # confirm Adamant -> SFX + page 1
        game.press("a", 2, 60)   # cont "Adamant!"
        game.press("a", 2, 60)   # close textbox

        assert game.read("wPartyMon1Away")[0] == ((ADAMANT << 1) | MON_AWAY_F)
        assert _crystal_count(game) == 5
        assert _read_u16_be(game.read("wPartyMon1Attack", 2)) > orig_atk
        assert _read_u16_be(game.read("wPartyMon1SpclAtk", 2)) < orig_satk
        assert _read_u16_be(game.read("wPartyMon1HP", 2)) == 25
        assert game.read("wScriptRunning")[0] == 0


def test_nature_changer_npc_same_nature_and_insufficient_crystals(plaza_mart_state):
    """Selecting the current nature prompts again without charging; having fewer
    than 10 Crystals refuses the change without modifying MON_AWAY or Crystals."""
    with Game() as game:
        game.load_state(plaza_mart_state)
        lonely = 1
        game.write("wPartyMon1Away", bytes((lonely << 1,)))
        _set_crystals(game, 9)

        # Talk -> intro -> cont -> Yes/No -> Yes -> party menu -> lead mon -> pick Lonely (same) -> prompt -> reopens
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 90)
        game.press("a", 2, 90)

        game.press("a", 2, 60)   # pick Lonely (already Lonely)
        game.press("a", 2, 60)   # cont
        game.press("a", 2, 60)   # dismiss -> reopens menu

        # Move down to Adamant and confirm with only 9 Crystals -> refused
        game.press("down", 2, 15)
        game.press("a", 2, 60)   # "You don't have enough Crystals..."
        game.press("a", 2, 60)   # close textbox

        assert _decode_nature(game.read("wPartyMon1Away")[0]) == lonely
        assert _crystal_count(game) == 9
        assert game.read("wScriptRunning")[0] == 0


def test_battle_info_stats_nature_summary(town_state):
    """Battle Info Stats page prints bottom nature summary (rows 13-14)
    for both player and enemy without altering stat rows."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wTrainerInfoStatsView", b"\x00")
        game.write("wBattleWeather", b"\x00")
        game.write("wBattleMonSpecies", [GYARADOS])
        game.write("wBattleMonItem", b"\x00")
        game.write("wBattleMonMaxHP", struct.pack(">6H", 150, 120, 80, 90, 60, 100))
        game.write("wBattleMonAway", bytes((ADAMANT << 1,)))
        game.write("wEnemyMonSpecies", [MEWTWO])
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemyMonMaxHP", struct.pack(">6H", 180, 95, 90, 130, 154, 90))
        game.write("wEnemyMonAway", bytes((TIMID << 1,)))
        game.write("wTilemap", b"\x7F" * (20 * 18))

        call_rom_routine(game, "StatsInfoBox")

        assert _tilemap_at(game, 1, 13, 4) == _encode_menu_text("▲Atk")
        assert _tilemap_at(game, 1, 14, 5) == _encode_menu_text("▼SAtk")
        assert _tilemap_at(game, 11, 13, 4) == _encode_menu_text("▲Spe")
        assert _tilemap_at(game, 11, 14, 4) == _encode_menu_text("▼Atk")

        game.write("wBattleMonAway", bytes((HARDY << 1,)))
        game.write("wEnemyMonAway", bytes((QUIRKY << 1,)))
        game.write("wTilemap", b"\x7F" * (20 * 18))
        call_rom_routine(game, "StatsInfoBox")

        assert _tilemap_at(game, 1, 13, 7) == _encode_menu_text("Neutral")
        assert _tilemap_at(game, 1, 14, 7) == b"\x7F" * 7
        assert _tilemap_at(game, 11, 13, 7) == _encode_menu_text("Neutral")
        assert _tilemap_at(game, 11, 14, 7) == b"\x7F" * 7
