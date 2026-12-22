"""Dueling Book: registered opponent teams, stored in SRAM bank 0."""

import pytest

from battle_setup import queue_warp
from harness import SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine

PLAZA_GROUP = 17          # BATTLE_PLAZA
RAJA_HOUSE = 9            # BATTLE_PLAZA_RAJA_HOUSE
MON_LENGTH = 10           # CUSTOM_TEAM_MON_LENGTH: species, item, moves, hp type, form, DVs
TEAM_LENGTH = 12 + 6 * MON_LENGTH  # CUSTOM_TEAM_LENGTH
NUM_TEAMS = 6
NUM_TEAMS_LOW = 4         # NUM_CUSTOM_TEAMS_LOW: records in the first SRAM gap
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


def sram(game, address, length):
    return bytes(game.gb.memory[0, address:address + length])


def slot_address(game, slot):
    if slot < NUM_TEAMS_LOW:
        return game.symbol("sCustomTeams")[1] + slot * TEAM_LENGTH
    return game.symbol("sCustomTeamsHigh")[1] + (slot - NUM_TEAMS_LOW) * TEAM_LENGTH


def team(game, slot):
    return sram(game, slot_address(game, slot), TEAM_LENGTH)


def party_mon(game, index):
    """species, item, moves, Unown form, DVs of party member `index` (0-based),
    as a record stores them."""
    stride = game.symbol("wPartyMon2Species")[1] - game.symbol("wPartyMon1Species")[1]
    base = game.symbol("wPartyMon1Species")[1] + index * stride

    def field(name, length):
        start = base + game.symbol(name)[1] - game.symbol("wPartyMon1Species")[1]
        return bytes(game.gb.memory[1, start:start + length])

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
        assert record[12 + 3 * MON_LENGTH:] == bytes(TEAM_LENGTH - 12 - 3 * MON_LENGTH)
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


def test_all_six_slots_are_separate(house_state):
    with Game() as game:
        game.load_state(house_state)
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
            assert record[1:12].startswith(b"\x93\xa4\xa0\xac\x7f" + bytes((0xF7 + slot,)))
            assert record[13] == slot + 1  # first Pokemon's held item
        # The fifth and sixth records are in the second SRAM gap, apart from
        # the first four.
        assert slot_address(game, 4) > slot_address(game, 3) + TEAM_LENGTH
        assert slot_address(game, 5) == slot_address(game, 4) + TEAM_LENGTH
        assert slot_address(game, 5) + TEAM_LENGTH <= 0xC000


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
        assert record[12 + MON_LENGTH:] == bytes(TEAM_LENGTH - 12 - MON_LENGTH)  # stale entries cleared
        assert game.read("wCustomTeamIndex") == b"\x00"


def test_delete_and_erased_sram_reset_the_book(house_state):
    with Game() as game:
        game.load_state(house_state)
        register_slot_one(game)
        assert team(game, 0)[0] == 3
        # Wiping bank 0 (EmptyAllSRAMBanks) drops the check byte, so the book
        # starts clean instead of trusting garbage.
        game.gb.memory[0, game.symbol("sCustomTeamCheck")[1]] = 0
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
        game.gb.memory[0, slot_address(game, 3)] = 9  # size past six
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


HIGH_BITS_LENGTH = NUM_TEAMS * 6 * 2  # sCustomTeamHighBits: one word per Pokemon


def high_bits(game):
    return sram(game, game.symbol("sCustomTeamHighBits")[1], HIGH_BITS_LENGTH)


def test_index_high_bits_are_kept_per_slot(house_state):
    """Register, delete and a wiped book all reset that team's index bits 8-10."""
    with Game() as game:
        game.load_state(house_state)
        call_rom_routine(game, "CustomTeams_Init")
        assert high_bits(game) == bytes(HIGH_BITS_LENGTH)
        start = game.symbol("sCustomTeamHighBits")[1]
        game.gb.memory[0, start:start + HIGH_BITS_LENGTH] = [0xFF] * HIGH_BITS_LENGTH
        game.write("wCustomTeamSlot", b"\x01")
        call_rom_routine(game, "CustomTeams_WritePartyToSlot")
        # Every species and move index is below 256 today, so team 2's words are 0.
        assert high_bits(game) == b"\xff" * 12 + bytes(12) + b"\xff" * 48
        game.gb.memory[0, start + 12:start + 24] = [0xFF] * 12
        game.write("wCustomTeamSlot", b"\x05")
        game.gb.memory[0x4000] = 0  # SRAM bank 0, opened as Delete does
        game.gb.memory[0x0000] = 0x0A
        call_rom_routine(game, "CustomTeams_ClearHighBits")
        assert high_bits(game)[60:] == bytes(12) and high_bits(game)[:60] == b"\xff" * 60
        game.gb.memory[0, game.symbol("sCustomTeamCheck")[1]] = 0
        call_rom_routine(game, "CustomTeams_Init")
        assert high_bits(game) == bytes(HIGH_BITS_LENGTH)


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
        assert (rf.D << 8 | rf.E, rf.HL) == (0, game.symbol("wPartyMon1")[1])


def test_species_high_bits_are_read_per_position(house_state):
    """A species index past NUM_POKEMON (high bits set) drops only that Pokemon."""
    with Game() as game:
        game.load_state(house_state)
        expected = [party_mon(game, i) for i in range(3)]
        register_slot_one(game)
        start = game.symbol("sCustomTeamHighBits")[1]
        game.gb.memory[0, start + 2] = 0b111  # team 1, second Pokemon: species index + 00
        assert build_opponent(game, 0)
        assert game.read("wCustomTeamCount") == b"\x02"
        bank, base = game.symbol("wBT_OTMon1Species")
        stride = game.symbol("wBT_OTMon2Species")[1] - base
        mem = game.gb.memory
        loaded = [mem[bank, base + i * stride] for i in range(3)]
        assert [game.mon_index(s) & 0xFF if s else 0 for s in loaded] == [expected[0][0], expected[2][0], 0]
