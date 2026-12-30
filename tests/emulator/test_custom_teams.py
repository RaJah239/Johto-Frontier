"""Dueling Book: registered opponent teams, stored in SRAM."""

import pytest

from battle_setup import queue_warp
from harness import SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine

PLAZA_GROUP = 17          # BATTLE_PLAZA
RAJA_HOUSE = 9            # BATTLE_PLAZA_RAJA_HOUSE
MON_LENGTH = 10           # CUSTOM_TEAM_MON_LENGTH: species, item, moves, hp type, form, DVs
HIGH_BITS = 12 + 6 * MON_LENGTH    # CUSTOM_TEAM_HIGH_BITS: a word per Pokemon
TEAM_LENGTH = HIGH_BITS + 6 * 2    # CUSTOM_TEAM_LENGTH
NUM_TEAMS = 90
SHINY_MASK = 0x80
EGG = 0xFE  # NUM_POKEMON + 1 in this hack
TOWER_STATE_BANK0 = ("sNrOfBeatenBattleTowerTrainers", "sBattleTowerChallengeState")


@pytest.fixture(scope="module")
def house_state():
    """Standing below RaJa's book, facing it."""
    with Game() as game:
        reach_town(game)
        queue_warp(game, PLAZA_GROUP, RAJA_HOUSE, 3, 6)
        game.tick(300)
        game.press("up", 20, 20)
        game.press("up", 4, 10)
        assert game.read("wMapGroup", 2) == bytes((PLAZA_GROUP, RAJA_HOUSE))
        return game.save_state()


def slot_address(game, slot):
    return game.symbol("sCustomTeams")[1] + slot * TEAM_LENGTH


def team(game, slot):
    start = slot_address(game, slot)
    return bytes(game.gb.memory[game.symbol("sCustomTeams")[0], start:start + TEAM_LENGTH])


def poke_team(game, slot, offset, data):
    start = slot_address(game, slot) + offset
    game.gb.memory[game.symbol("sCustomTeams")[0], start:start + len(data)] = list(data)


def wipe_check_byte(game):
    bank, address = game.symbol("sCustomTeamCheck")
    game.gb.memory[bank, address] = 0


def number_text(slot):
    """A slot's number (slot + 1) as the game prints it."""
    return bytes(0xF6 + int(digit) for digit in str(slot + 1))


def sram_outside_the_teams(game):
    """All of SRAM without the book: the save, its backup, the boxes, the Hall of Fame and the rest.
    sSRAMAccessCount is left out too: every OpenSRAM adds 1 to it."""
    book, start = game.symbol("sCustomTeamCheck")
    end = game.symbol("sCustomTeamsEnd")[1]
    count = game.symbol("sSRAMAccessCount")
    mem = game.gb.memory
    return bytes(mem[bank, a] for bank in range(8) for a in range(0xA000, 0xC000)
                 if (bank != book or not start <= a < end) and (bank, a) != count)


def party_field(game, index, name, length):
    """`length` bytes of party member `index`'s field `name` (as wPartyMon1...)."""
    stride = game.symbol("wPartyMon2Species")[1] - game.symbol("wPartyMon1Species")[1]
    start = game.symbol(name)[1] + index * stride
    return bytes(game.gb.memory[1, start:start + length])


def party_high_bits(game, index):
    """Party member `index`'s word of index bits 8-10, as a record stores it:
    the species' in bits 0-2, then each move's three bits in turn."""
    indexes = [game.mon_index(party_field(game, index, "wPartyMon1Species", 1)[0])]
    indexes += [game.move_index(m) for m in party_field(game, index, "wPartyMon1Moves", 4)]
    word = sum((value >> 8 & 7) << 3 * n for n, value in enumerate(indexes))
    return word.to_bytes(2, "little")


def party_mon(game, index):
    """species, item, moves, Unown form, DVs of party member `index` (0-based),
    as a record stores them."""
    def field(name, length):
        return party_field(game, index, name, length)

    away = field("wPartyMon1Away", 1)[0] & 0x3E
    hp = (field("wPartyMon1HiddenPowerType", 1)[0] & 0x1F) | ((away & 0x0E) << 4)
    form = (field("wPartyMon1UnownForm", 1)[0] & 0x9F) | ((away & 0x30) << 1)
    # a record stores the low bytes of the indexes (high bits kept apart)
    species = bytes((game.mon_index(field("wPartyMon1Species", 1)[0]) & 0xFF,))
    moves = bytes(game.move_index(m) & 0xFF for m in field("wPartyMon1Moves", 4))
    return (species + field("wPartyMon1Item", 1)
            + moves + bytes((hp, form))
            + field("wPartyMon1DVs", 2))


def register_slot_one(game, *, name_now=False):
    """The real script: open the book, pick team 1, Register, decline naming."""
    for _ in range(5):
        game.press("a", 2, 90)
    if not name_now:
        game.press("b", 2, 90)


def test_register_keeps_species_item_moves_and_dvs(house_state):
    with Game() as game:
        game.load_state(house_state)
        expected = [party_mon(game, i) for i in range(3)]
        register_slot_one(game)
        record = team(game, 0)
        assert record[0] == 3
        assert record[1:12] == bytes.fromhex("93a4a0ac7ff750505050" "50")  # "Team 1"
        for index, mon in enumerate(expected):
            start = 12 + index * MON_LENGTH
            assert record[start:start + MON_LENGTH] == mon
        assert record[12 + 3 * MON_LENGTH:HIGH_BITS] == bytes(HIGH_BITS - 12 - 3 * MON_LENGTH)
        assert record[HIGH_BITS:] == b"".join(party_high_bits(game, i) for i in range(3)) + bytes(6)
        assert game.read("sCustomTeamCheck") == b"\xc6"
        for slot in range(1, NUM_TEAMS):
            assert team(game, slot) == bytes(TEAM_LENGTH)


def test_registered_team_survives_changes_to_the_party_and_a_restart(house_state):
    with Game() as game:
        game.load_state(house_state)
        register_slot_one(game)
        stored = team(game, 0)
        # Release two, "evolve" one and give the survivor new moves/DVs/item.
        game.write("wPartyCount", b"\x01")
        game.write("wPartySpecies", bytes((0x99, 0xFF)))
        game.write("wPartyMon1Species", [SPECIES["CLOYSTER"]])
        game.write("wPartyMon1Item", b"\x01")
        game.write("wPartyMon1Moves", bytes((1, 2, 3, 4)))
        game.write("wPartyMon1DVs", b"\x12\x34")
        assert team(game, 0) == stored
        ram, rtc = game.export_cartridge()
    with Game(ram=ram, rtc=rtc) as game:
        assert team(game, 0) == stored
        assert game.read("sCustomTeamCheck") == b"\xc6"


def test_all_slots_are_separate(house_state):
    with Game() as game:
        game.load_state(house_state)
        outside = sram_outside_the_teams(game)
        call_rom_routine(game, "CustomTeams_Init")
        for slot in range(NUM_TEAMS):
            # Vary the party so each record is distinguishable.
            game.write("wPartyCount", bytes((1 + slot % 3,)))
            game.write("wPartyMon1Item", bytes((slot + 1,)))
            game.write("wCustomTeamSlot", bytes((slot,)))
            call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        for slot in range(NUM_TEAMS):
            record = team(game, slot)
            assert record[0] == 1 + slot % 3
            assert record[1:12] == (b"\x93\xa4\xa0\xac\x7f" + number_text(slot)).ljust(11, b"\x50")
            assert record[13] == slot + 1  # first Pokemon's held item
        assert slot_address(game, NUM_TEAMS) == game.symbol("sCustomTeamsEnd")[1]
        # Neither the wipe nor the last slots reach the rest of the save.
        assert sram_outside_the_teams(game) == outside
        ram, rtc = game.export_cartridge()
        teams = [team(game, slot) for slot in range(NUM_TEAMS)]
    with Game(ram=ram, rtc=rtc) as game:
        assert [team(game, slot) for slot in range(NUM_TEAMS)] == teams


def test_hall_of_fame_entries_leave_the_teams_alone(house_state):
    with Game() as game:
        game.load_state(house_state)
        for slot in range(NUM_TEAMS):
            poke_team(game, slot, 0, bytes((slot + 1,)) * TEAM_LENGTH)
        teams = [team(game, slot) for slot in range(NUM_TEAMS)]
        check = game.read("sCustomTeamCheck")
        for count in range(1, 5):
            length = game.symbol("sHallOfFame2")[1] - game.symbol("sHallOfFame")[1]
            game.write("wHallOfFamePokemonList", bytes((count,)) * length)
            call_rom_routine(game, "AddHallOfFameEntry")
        assert [team(game, slot) for slot in range(NUM_TEAMS)] == teams
        assert game.read("sCustomTeamCheck") == check


def screen(game):
    data = game.read("wTilemap", 20 * 18)
    return [data[row * 20:row * 20 + 20] for row in range(18)]


def open_slot(game, slot):
    """From the book's list, scroll to a slot. The list must show its number and name."""
    for _ in range(slot):
        game.press("down", 2, 12)
    game.tick(10)
    assert game.read("wMenuSelection")[0] == slot


@pytest.mark.parametrize("slot", (8, 9, 21, 89))
def test_book_menus_reach_every_slot(house_state, slot):
    """Scroll the real list to a slot, register, battle-check, then delete it."""
    with Game() as game:
        game.load_state(house_state)
        game.hook("CustomTeams_SlotMenu")
        game.until(lambda: "CustomTeams_SlotMenu" in game.hits, limit=900, button="a", step=30)
        game.tick(60)
        open_slot(game, slot)
        label = number_text(slot).rjust(2, b"\x7f") + b"\x7f"
        assert any(label + b"\xe3\x7f\x84" in row for row in screen(game)), screen(game)  # "- E"
        game.press("a", 2, 60)  # the empty slot's menu
        game.hook("CustomTeams_WritePartyToSlot")
        game.press("a", 2, 90)  # Register
        assert "CustomTeams_WritePartyToSlot" in game.hits
        assert team(game, slot)[0] == 3
        assert all(team(game, other) == bytes(TEAM_LENGTH) for other in range(NUM_TEAMS) if other != slot)
        game.hits.discard("CustomTeams_SlotMenu")
        game.until(lambda: "CustomTeams_SlotMenu" in game.hits, limit=900, button="b", step=30)
        game.tick(60)
        # The cursor is back on the team, now listed by name.
        assert game.read("wMenuSelection")[0] == slot
        name = b"\x93\xa4\xa0\xac\x7f" + number_text(slot)
        assert any(label + name in row for row in screen(game)), screen(game)
        game.press("a", 2, 60)
        for _ in range(3):
            game.press("down", 2, 12)
        game.hook("CustomTeams_Delete")
        game.press("a", 2, 60)  # Delete
        assert "CustomTeams_Delete" in game.hits
        game.hits.discard("CustomTeams_SlotMenu")
        game.until(lambda: "CustomTeams_SlotMenu" in game.hits, limit=900, button="a", step=30)
        assert team(game, slot) == bytes(TEAM_LENGTH)


CANCEL = 0xFF


def selected_row(game):
    """The row the cursor is on, as drawn."""
    rows = [row for row in screen(game)[1:11] if row[1] == 0xED]  # the cursor
    assert len(rows) == 1, screen(game)
    return rows[0][2:]


def check_selected(game, slot, step):
    assert game.read("wMenuSelection")[0] == slot, step
    label = b"\x82\xa0\xad\xa2\xa4\xab" if slot == CANCEL else number_text(slot).rjust(2, b"\x7f") + b"\x7f"
    assert selected_row(game).startswith(label), (step, screen(game))


@pytest.fixture(scope="module")
def list_state(house_state):
    """The book's list, just opened."""
    with Game() as game:
        game.load_state(house_state)
        game.hook("CustomTeams_SlotMenu")
        game.until(lambda: "CustomTeams_SlotMenu" in game.hits, limit=900, button="a", step=30)
        game.tick(60)
        check_selected(game, 0, "opened")
        return game.save_state()


def test_list_loops_and_left_right_jump_five_teams(list_state):
    steps = (
        ("up", CANCEL), ("down", 0),                    # loops both ways
        ("down", 1), ("right", 6), ("right", 11), ("left", 6), ("left", 1),
        ("left", 0), ("left", 0),                       # stops at the first team
        ("down", 1), ("down", 2), ("left", 0),
        ("up", CANCEL), ("right", CANCEL),              # Cancel stays put
        ("left", 85), ("right", 89), ("right", 89),     # stops at the last team
        ("up", 88), ("up", 87), ("right", 89),
        ("down", CANCEL), ("down", 0), ("right", 5),
    )
    with Game() as game:
        game.load_state(list_state)
        for number, (button, slot) in enumerate(steps):
            game.press(button, 2, 20)
            check_selected(game, slot, (number, button))
        game.press("a", 2, 60)
        assert game.read("wCustomTeamSlot")[0] == 5  # the jump picks the team it shows


def test_jumps_reach_every_team_from_every_row(list_state):
    with Game() as game:
        game.load_state(list_state)
        for row in range(5):
            for slot in range(row + 5, NUM_TEAMS, 5):
                game.press("right", 2, 14)
                check_selected(game, slot, (row, "right"))
            for slot in range(NUM_TEAMS - 10 + row, -1, -5):
                game.press("left", 2, 14)
                check_selected(game, slot, (row, "left"))
            game.press("down", 2, 14)


def test_save_without_the_new_sram_banks_gets_an_empty_book(house_state):
    """An emulator can pad an older 32 KB save with $ff: the save loads, the book is wiped."""
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "SaveGameData")
        ram, rtc = game.export_cartridge()
    assert len(ram) == 8 * 0x2000
    with Game(ram=ram[:4 * 0x2000] + b"\xff" * (4 * 0x2000), rtc=rtc) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue", "PlayerEvents", "TryLoadSaveFile.backup"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
        game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
        assert "TryLoadSaveFile.backup" not in game.hits
        assert game.read("wMapGroup", 2) == bytes((PLAZA_GROUP, RAJA_HOUSE))
        before = sram_outside_the_teams(game)
        call_rom_routine(game, "CustomTeams_Init")
        assert game.read("sCustomTeamCheck") == b"\xc6"
        assert all(team(game, slot) == bytes(TEAM_LENGTH) for slot in range(NUM_TEAMS))
        assert sram_outside_the_teams(game) == before


def test_last_slot_battles_with_its_own_team(house_state):
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_Init")
        expected = [party_mon(game, i) for i in range(3)]
        game.write("wCustomTeamSlot", bytes((NUM_TEAMS - 1,)))
        call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        assert build_opponent(game, NUM_TEAMS - 1)
        assert game.read("wCustomTeamCount") == b"\x03"
        bank, base = game.symbol("wBT_OTMon1Species")
        stride = game.symbol("wBT_OTMon2Species")[1] - base
        for index, mon in enumerate(expected):
            assert game.mon_index(game.gb.memory[bank, base + index * stride]) & 0xFF == mon[0]
        name = game.symbol("wBT_OTName")[1]
        assert bytes(game.gb.memory[bank, name:name + 8]) == b"\x93\xa4\xa0\xac\x7f" + number_text(NUM_TEAMS - 1) + b"\x50"


def test_eggs_are_not_registered_and_overwriting_keeps_the_name(house_state):
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_Init")
        game.write("wPartySpecies", bytes((1, EGG, 5, 0xFF)))
        game.write("wCustomTeamSlot", b"\x02")
        call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        record = team(game, 2)
        assert record[0] == 2
        # the Egg's slot (3) was skipped
        assert record[12:13 + MON_LENGTH:MON_LENGTH] == party_mon(game, 0)[:1] + party_mon(game, 2)[:1]
        assert game.read("wCustomTeamIndex") == b"\x01"  # new team, default name

        name = record[1:12]
        game.write("wPartyCount", b"\x01")
        call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        record = team(game, 2)
        assert record[0] == 1 and record[1:12] == name
        # stale entries cleared
        assert record[12 + MON_LENGTH:HIGH_BITS] == bytes(HIGH_BITS - 12 - MON_LENGTH)
        assert record[HIGH_BITS:] == party_high_bits(game, 0) + bytes(10)
        assert game.read("wCustomTeamIndex") == b"\x00"


def test_delete_and_erased_sram_reset_the_book(house_state):
    with Game() as game:
        game.load_state(house_state)
        register_slot_one(game)
        assert team(game, 0)[0] == 3
        # Wiping SRAM (EmptyAllSRAMBanks) drops the check byte, so the book
        # starts clean instead of trusting garbage.
        wipe_check_byte(game)
        call_rom_routine(game, "CustomTeams_Init")
        assert game.read("sCustomTeamCheck") == b"\xc6"
        assert team(game, 0) == bytes(TEAM_LENGTH)


@pytest.mark.parametrize("level, ev", [(1, 7), (10, 52), (50, 252), (51, 252), (100, 252)])
def test_evs_are_derived_from_the_level(house_state, level, ev):
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_LevelToEV", a=level)
        assert game.gb.register_file.A == ev


def build_opponent(game, slot):
    game.write("wCustomTeamSlot", bytes((slot,)))
    call_rom_routine(game, "CustomTeams_LoadOpponent")
    return not game.gb.register_file.F & 0x10  # carry means unusable


def test_opponent_is_level_50_with_stored_moves_item_and_dvs(house_state):
    with Game() as game:
        game.load_state(house_state)
        # A shiny second mon (MON_SHINY_F): its opponent copy is shiny too.
        form = game.symbol("wPartyMon2UnownForm")
        game.gb.memory[form[0], form[1]] = SHINY_MASK
        expected = [party_mon(game, i) for i in range(3)]
        assert (expected[1][7] & 0x9F) == SHINY_MASK
        register_slot_one(game)
        assert build_opponent(game, 0)
        assert game.read("wCustomTeamCount") == b"\x03"
        bank, base = game.symbol("wBT_OTMon1Species")
        stride = game.symbol("wBT_OTMon2Species")[1] - base
        level_offset = game.symbol("wBT_OTTempMon1Level")[1] - game.symbol("wBT_OTTempMon1Species")[1]
        evs_offset = game.symbol("wBT_OTTempMon1EVs")[1] - game.symbol("wBT_OTTempMon1Species")[1]
        dvs_offset = game.symbol("wBT_OTTempMon1DVs")[1] - game.symbol("wBT_OTTempMon1Species")[1]
        hp_type_offset = dvs_offset - 2
        hp_offset = game.symbol("wBT_OTTempMon1MaxHP")[1] - game.symbol("wBT_OTTempMon1Species")[1]
        mem = game.gb.memory
        for index, mon in enumerate(expected):
            start = base + index * stride
            # species, item, moves (loaded as IDs; the record holds index low bytes)
            loaded = bytes(mem[bank, start:start + 6])
            assert bytes((game.mon_index(loaded[0]) & 0xFF, loaded[1])) + bytes(
                game.move_index(m) & 0xFF for m in loaded[2:]) == mon[:6]
            hp_unpacked = mon[6] & 0x1F
            form_unpacked = mon[7] & 0x9F
            away_unpacked = ((mon[6] & 0xE0) >> 4) | ((mon[7] & 0x60) >> 1)
            assert mem[bank, start + hp_type_offset - 1] == away_unpacked  # nature
            assert bytes(mem[bank, start + hp_type_offset:start + dvs_offset + 2]) == bytes((hp_unpacked, form_unpacked)) + mon[8:]
            assert mem[bank, start + level_offset] == 50
            assert bytes(mem[bank, start + evs_offset:start + evs_offset + 6]) == b"\xfc" * 6
            assert int.from_bytes(mem[bank, start + hp_offset:start + hp_offset + 2], "big") > 0
        # Name and class are set; unused entries stay empty.
        name = game.symbol("wBT_OTName")[1]
        assert bytes(mem[bank, name:name + 6]) == bytes.fromhex("93a4a0ac7ff7")
        assert mem[bank, base + 3 * stride] == 0


def test_empty_or_corrupt_slots_cannot_be_battled(house_state):
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_Init")
        assert not build_opponent(game, 3)
        poke_team(game, 3, 0, b"\x09")  # size past six
        assert not build_opponent(game, 3)


def start_battle_from_the_book(game):
    """Register team 1 through the book, then battle it. Stops at the first menu."""
    for name in ("BattleMenu", "LostBattle", "GiveExperiencePoints", "CustomTeams_RestoreParty",
                 "BattleTowerText", "PrintBattleTowerOrCustomText"):
        game.hook(name)
    register_slot_one(game)
    game.press("a", 2, 90)  # team 1 again, now registered
    game.press("a", 2, 90)  # Battle
    game.press("a", 2, 90)  # Yes
    game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")


def snapshot_player(game):
    return {
        "money": game.read("wMoney", 3),
        "exp": [game.read(f"wPartyMon{i}Exp", 3) for i in (1, 2, 3)],
        "tower": [game.read(name) for name in TOWER_STATE_BANK0],
        "mon_count": game.read("wPartyCount"),
    }


def finish_battle(game):
    game.until(lambda: "CustomTeams_RestoreParty" in game.hits, limit=12000, button="a", step=30)
    game.tick(300)


def test_lost_battle_is_not_a_whiteout_and_the_party_is_put_back(house_state):
    with Game() as game:
        game.load_state(house_state)
        game.write("wPartyMon1Item", b"\x2b")
        game.write("wPartyMon1Happiness", b"\xc8")
        before = snapshot_player(game)
        start_battle_from_the_book(game)
        assert game.read("wOTPartyCount") == b"\x03"
        assert game.read("wOTPartyMon1Level") == b"\x32"
        assert game.read("wInBattleTowerBattle") == b"\x03"  # Tower battle + book battle
        # The battle costs the lead its item and happiness, and knocks the party out.
        game.write("wPartyMon1Item", b"\x00")
        game.write("wPartyMon1Happiness", b"\x96")
        for index in (1, 2, 3):
            game.write(f"wPartyMon{index}HP", b"\x00\x00")
        game.write("wBattleMonHP", b"\x00\x00")
        finish_battle(game)
        assert "LostBattle" in game.hits
        # Book opponents have no Tower speech data: reading it showed "?????".
        assert "PrintBattleTowerOrCustomText" in game.hits
        assert "BattleTowerText" not in game.hits
        assert game.read("wBattleResult") != b"\x00"
        assert game.read("wMapGroup", 2) == bytes((PLAZA_GROUP, RAJA_HOUSE))  # no whiteout
        assert snapshot_player(game) == before
        assert game.read("wPartyMon1Item") == b"\x2b"
        assert game.read("wPartyMon1Happiness") == b"\xc8"
        for index in (1, 2, 3):  # fully healed afterwards
            assert game.read(f"wPartyMon{index}HP", 2) == game.read(f"wPartyMon{index}MaxHP", 2)
        assert game.read("wInBattleTowerBattle") == b"\x00"


BALL_NORMAL, BALL_STATUSED, BALL_FAINTED, BALL_EMPTY = 0x31, 0x32, 0x33, 0x34
PARTY_LENGTH = 6


def foe_ball_tiles(game):
    """The tile of each of the foe's six party ball sprites (after the player's six)."""
    start = game.symbol("wShadowOAMSprite00")[1] + PARTY_LENGTH * 4
    mem = game.gb.memory
    return [mem[start + 4 * n + 2] for n in range(PARTY_LENGTH)]


SCREEN_WIDTH = 20
BLANK = 0x7F
# The foe's HUD (rows 0-3, columns 1-11) with only the balls' bracket left
BALLS_HUD = [[BLANK] * 11, [BLANK] * 11, [0x6D] + [BLANK] * 10, [0x74] + [0x76] * 8 + [0x78]]


def foe_hud(game):
    """Rows 0-3 of the tilemap, columns 1-11 (row 3: 1-10, the bracket's width)."""
    start = game.symbol("wTilemap")[1]
    mem = game.gb.memory
    return [[mem[start + SCREEN_WIDTH * row + col] for col in range(1, 11 if row == 3 else 12)]
            for row in range(4)]


def watch_loss(game):
    """{routine: (frame, foe ball tiles, foe HUD)} at the entry of each step of a loss."""
    seen = {}

    def hit(name):
        game.hits.add(name)
        seen.setdefault(name, (game.gb.frame_count, foe_ball_tiles(game), foe_hud(game)))
    for name in ("ShowFoeMonsRemainingOnLoss", "BattleWinSlideInEnemyTrainerFrontpic",
                 "PrintBattleTowerOrCustomText"):
        game.gb.hook_register(*game.symbol(name), hit, name)
        game._hooks.add(name)  # game.hook() leaves these to us
    return seen


def lose_book_battle(game, house_state, foe_hp):
    game.load_state(house_state)
    seen = watch_loss(game)
    start_battle_from_the_book(game)
    for index, hp in enumerate(foe_hp, 1):
        game.write(f"wOTPartyMon{index}HP", hp.to_bytes(2, "big"))
    for index in (1, 2, 3):
        game.write(f"wPartyMon{index}HP", b"\x00\x00")
    game.write("wBattleMonHP", b"\x00\x00")
    return seen


def test_lost_battle_shows_the_foes_balls_before_the_slide_in(house_state):
    with Game() as game:
        seen = lose_book_battle(game, house_state, (40, 40, 0))
        game.write("wOTPartyMon2Status", b"\x08")  # poisoned
        # The active foe's HP lives in the battle struct, not yet in its party slot.
        game.write("wEnemyMonHP", b"\x00\x14")
        finish_battle(game)
        assert "LostBattle" in game.hits
        shown, _, _ = seen["ShowFoeMonsRemainingOnLoss"]
        slide, tiles, hud = seen["BattleWinSlideInEnemyTrainerFrontpic"]
        expected = [BALL_NORMAL, BALL_STATUSED, BALL_FAINTED] + [BALL_EMPTY] * 3
        assert tiles == expected
        assert hud == BALLS_HUD  # name, level and HP bar gone; the bracket stays
        assert 90 <= slide - shown <= 92  # shown at once, held 90 frames, then the slide-in
        # balls and bracket still up through the trainer's text
        _, tiles, hud = seen["PrintBattleTowerOrCustomText"]
        assert tiles == expected
        assert hud == BALLS_HUD


def test_tied_battle_shows_every_foe_ball_fainted(house_state):
    with Game() as game:
        seen = lose_book_battle(game, house_state, (40, 0, 0))
        game.write("wEnemyMonHP", b"\x00\x00")  # the last foe goes down with the player
        finish_battle(game)
        assert "LostBattle" in game.hits
        assert seen["BattleWinSlideInEnemyTrainerFrontpic"][1] == [BALL_FAINTED] * 3 + [BALL_EMPTY] * 3


def test_wild_loss_shows_no_balls(house_state):
    with Game() as game:
        game.load_state(house_state)
        before = foe_ball_tiles(game)
        game.hook("EnemySwitch_TrainerHud")
        game.call("ShowFoeMonsRemainingOnLoss", raw_writes={"wBattleMode": b"\x01"})
        assert "EnemySwitch_TrainerHud" not in game.hits
        assert foe_ball_tiles(game) == before


def test_won_battle_gives_no_exp_or_money_and_tower_progress_is_untouched(house_state):
    with Game() as game:
        game.load_state(house_state)
        before = snapshot_player(game)
        start_battle_from_the_book(game)
        # Leave every opposing Pokemon one hit from fainting, and give the
        # lead a fast, reliable Tackle.
        for index in (1, 2, 3):
            game.write(f"wOTPartyMon{index}HP", b"\x00\x01")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.write("wBattleMonMoves", bytes((33, 0, 0, 0)))  # Tackle
        game.write("wBattleMonPP", bytes((35, 0, 0, 0)))
        game.write("wBattleMonSpeed", b"\x03\xe7")
        game.write("wBattleMonAttack", b"\x03\xe7")
        game.write("wBattleMonHP", b"\x03\xe7")
        game.write("wBattleMonMaxHP", b"\x03\xe7")
        finish_battle(game)
        assert "BattleTowerText" not in game.hits
        assert "GiveExperiencePoints" in game.hits  # the engine asked for EXP...
        assert game.read("wBattleResult") == b"\x00"  # ...we won...
        assert snapshot_player(game) == before  # ...and nothing was gained
        assert game.read("wMapGroup", 2) == bytes((PLAZA_GROUP, RAJA_HOUSE))


def test_opponent_items_come_back_for_the_next_battle(house_state):
    with Game() as game:
        game.load_state(house_state)
        start_battle_from_the_book(game)
        # Consume the opposing lead's held item mid-battle ...
        game.write("wOTPartyMon1Item", b"\x00")
        game.write("wEnemyMonItem", b"\x00")
        stored_item = team(game, 0)[13]
        assert stored_item != 0
        for index in (1, 2, 3):
            game.write(f"wPartyMon{index}HP", b"\x00\x00")
        game.write("wBattleMonHP", b"\x00\x00")
        finish_battle(game)
        # ... the team is rebuilt from SRAM for each fight, so it is intact.
        assert team(game, 0)[13] == stored_item
        game.hits.discard("BattleMenu")
        game.hits.discard("CustomTeams_RestoreParty")
        game.press("a", 2, 90)  # open the book again
        game.press("a", 2, 90)  # team 1
        game.press("a", 2, 90)  # Battle
        game.press("a", 2, 90)  # Yes
        game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")
        assert game.read("wOTPartyMon1Item")[0] == stored_item


def high_bits(game, slot):
    return team(game, slot)[HIGH_BITS:]


def test_index_high_bits_are_kept_per_slot(house_state):
    """Register, delete and a wiped book all reset that team's index bits 8-10."""
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_Init")
        for slot in range(NUM_TEAMS):
            assert high_bits(game, slot) == bytes(12)
            poke_team(game, slot, HIGH_BITS, b"\xff" * 12)
        for slot in (1, 21, NUM_TEAMS - 1):
            game.write("wCustomTeamSlot", bytes((slot,)))
            call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        # those teams' words hold the party's index bits 8-10 (some moves are past 255)
        party = b"".join(party_high_bits(game, i) for i in range(3)) + bytes(6)
        assert party != bytes(12)
        for slot in range(NUM_TEAMS):
            expected = party if slot in (1, 21, NUM_TEAMS - 1) else b"\xff" * 12
            assert high_bits(game, slot) == expected, slot
        wipe_check_byte(game)
        call_rom_routine(game, "CustomTeams_Init")
        assert all(team(game, slot) == bytes(TEAM_LENGTH) for slot in range(NUM_TEAMS))


def test_read_index_unpacks_three_bits_per_field(house_state):
    with Game() as game:
        game.load_state(house_state)
        buf = game.symbol("wTilemap")[1]
        game.write("wTilemap", bytes((0x34, 0x56)))
        packed = 0b110_011  # species bits 8-10 = 3, move 1 = 6
        call_rom_routine(game, "CustomTeams_ReadIndex", de=packed, hl=buf)
        rf = game.gb.register_file
        assert (rf.B, rf.C, rf.HL, rf.D << 8 | rf.E) == (3, 0x34, buf + 1, 0b110)
        call_rom_routine(game, "CustomTeams_ReadIndex", de=0b110, hl=buf + 1)
        assert (rf.B, rf.C, rf.D << 8 | rf.E) == (6, 0x56, 0)


def test_pack_high_bits_of_a_party_mon(house_state):
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_PackHighBits", hl=game.symbol("wPartyMon1")[1])
        rf = game.gb.register_file
        word = int.from_bytes(party_high_bits(game, 0), "little")
        assert (rf.D << 8 | rf.E, rf.HL) == (word, game.symbol("wPartyMon1")[1])


def test_species_high_bits_are_read_per_position(house_state):
    """A species index past NUM_POKEMON (high bits set) drops only that Pokemon."""
    with Game() as game:
        game.load_state(house_state)
        expected = [party_mon(game, i) for i in range(3)]
        register_slot_one(game)
        poke_team(game, 0, HIGH_BITS + 2, b"\x07")  # second Pokemon: species index + $700
        assert build_opponent(game, 0)
        assert game.read("wCustomTeamCount") == b"\x02"
        bank, base = game.symbol("wBT_OTMon1Species")
        stride = game.symbol("wBT_OTMon2Species")[1] - base
        mem = game.gb.memory
        loaded = [mem[bank, base + i * stride] for i in range(3)]
        assert [game.mon_index(s) & 0xFF if s else 0 for s in loaded] == [expected[0][0], expected[2][0], 0]
