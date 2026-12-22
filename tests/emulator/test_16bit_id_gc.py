"""The ID tables' garbage collection keeps every species and move ID a battle holds.
When the table is full, allocating a new index frees each ID it does not find
in the RAM it scans; the battle's working species (wTempEnemyMonSpecies and
the rest) must be among them, or a mon in battle could lose its ID mid-battle.

Identity mode never allocates, so these call the table code directly."""

import pytest

from harness import Game

ENTRIES = 100  # MON_TABLE_ENTRIES
FAKE = 1000  # entry n holds index FAKE + n: no table data is read
TABLE_BANK = 7

# the battle's working species fields, each with an ID of its own
BATTLE_FIELDS = {
    "wTempEnemyMonSpecies": 37, "wTempBattleMonSpecies": 41, "wTempWildMonSpecies": 43,
    "wCurPartySpecies": 47, "wCurSpecies": 53, "wTempSpecies": 59, "wAIProtectMon": 61,
}


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def full_table(table="wPokemonIndexTable", entries=ENTRIES, locked=30, recent=8):
    data = b"".join((FAKE + n).to_bytes(2, "little") for n in range(1, entries + 1))
    return {
        f"{table}UsedSlots": bytes([entries]),
        f"{table}LastAllocatedIndex": b"\0",
        f"{table}Entries": data,
        f"{table}EntryCache": bytes(16),
        f"{table}LockedEntries": bytes(locked),
        f"{table}LastAllocated": bytes(recent),
    }


def entry(data, n):
    return int.from_bytes(data[2 * (n - 1):2 * n], "little")


def test_a_full_table_keeps_the_battle_species(game):
    writes = full_table()
    writes.update({name: bytes([n]) for name, n in BATTLE_FIELDS.items()})
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=writes, reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    new_id = regs["A"]
    assert entry(data, new_id) == 2000
    freed = [n for n in range(1, ENTRIES + 1) if entry(data, n) == 0]
    assert freed  # the collection ran and freed unused IDs
    for name, n in BATTLE_FIELDS.items():
        assert entry(data, n) == FAKE + n, name


MOVE_ENTRIES = 102  # MOVE_TABLE_ENTRIES
# the battle's move fields the scan gained, each with an ID of its own
BATTLE_MOVE_FIELDS = {
    "wBattleLastEnemyMove": 37, "wSwitchInSavedEnemyMove": 41, "wSwitchInSavedPlayerMove": 43,
    "wMagicBounceSavedMove": 47, "wCurMove": 53,
}


def test_a_full_move_table_keeps_the_battle_moves(game):
    writes = full_table("wMoveIndexTable", MOVE_ENTRIES, locked=18, recent=16)
    writes.update({name: bytes([n]) for name, n in BATTLE_MOVE_FIELDS.items()})
    regs = game.call("_GetMoveIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=writes, reads=[("wMoveIndexTableEntries", 2 * MOVE_ENTRIES)])
    data = regs["wMoveIndexTableEntries"]
    assert entry(data, regs["A"]) == 2000
    assert [n for n in range(1, MOVE_ENTRIES + 1) if entry(data, n) == 0]
    for name, n in BATTLE_MOVE_FIELDS.items():
        assert entry(data, n) == FAKE + n, name


@pytest.mark.parametrize("index", [1, 25, 251])
def test_harness_ids_round_trip(game, index):
    assert game.mon_index(game.mon_id(index)) == index
    assert game.move_index(game.move_id(index)) == index
    assert game.mon_id(0) == game.move_id(0) == 0


def test_harness_ids_keep_reserved_values(game):
    assert game.mon_id(0xFFFE) == 0xFE  # EGG
    assert game.mon_index(0xFE) == 0xFFFE


def test_harness_ids_match_the_game(game):
    for index in (25, 251):
        assert game.mon_id(index) == game.call("GetPokemonIDFromIndex", HL=index)["A"]
        assert game.move_id(index) == game.call("GetMoveIDFromIndex", HL=index)["A"]


def test_harness_allocates_indexes_above_255(game):
    if game.identity_ids:
        pytest.skip("identity mode: no index above 255 has an ID of its own")
    id_ = game.mon_id(300)
    assert game.mon_index(id_) == 300
    assert game.mon_id(300) == id_  # found in the table now
