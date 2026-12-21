"""16-bit species/move index tables (Phase 1 of docs/16bit_upgrade_plan.md).

The home routines run in identity mode (ID = low byte of index) while the engine
is converted; the real conversion tables are exercised by calling their ROMX
routines directly: allocation, lookup, reserved IDs, locking and garbage collection."""

import pytest

from harness import Game

EGG = 0xFE
MON_ENTRIES = 100
MON_RECENT = 8
MOVE_ENTRIES = 102
MOVE_RECENT = 16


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


def used_slots(game, table):
    return game.read(f"{table}UsedSlots")[0]


def entry(game, table, id_):
    bank, address = game.symbol(f"{table}Entries")
    lo, hi = game.gb.memory[bank, address + 2 * (id_ - 1):address + 2 * id_]
    return lo | hi << 8


def to_id(game, kind, index):
    return game.call(f"_Get{kind}IDFromIndex", HL=index)["A"]


def to_index(game, kind, id_):
    return game.call(f"_Get{kind}IndexFromID", A=id_)["HL"]


def test_identity_home_routines(game):
    for index in (1, 25, 0xFD):
        assert game.call("GetPokemonIDFromIndex", HL=index)["A"] == index
        assert game.call("GetPokemonIndexFromID", A=index)["HL"] == index
        assert game.call("GetMoveIDFromIndex", HL=index)["A"] == index
        assert game.call("GetMoveIndexFromID", A=index)["HL"] == index
    assert game.call("GetPokemonIndexFromID", A=0)["HL"] == 0
    assert game.call("GetPokemonIndexFromID", A=EGG)["HL"] == 0xFF00 | EGG
    assert game.call("GetPokemonIDFromIndex", HL=0xFF00 | EGG)["A"] == EGG
    assert game.call("GetMoveIndexFromID", A=0xFF)["HL"] == 0xFFFF
    # identity-mode locks accept any species ID and read back through GetLockedPokemonID
    game.call("LockPokemonID", A=0xFD, HL=3)
    assert game.call("GetLockedPokemonID", A=3)["A"] == 0xFD
    assert used_slots(game, "wPokemonIndexTable") == 0


@pytest.mark.parametrize("kind,table", [("Pokemon", "wPokemonIndexTable"),
                                        ("Move", "wMoveIndexTable")])
def test_round_trip_and_reserved(game, kind, table):
    a = to_id(game, kind, 300)
    b = to_id(game, kind, 0x1234)
    assert 1 <= a and 1 <= b and a != b
    assert to_id(game, kind, 300) == a  # found again, not reallocated
    assert to_index(game, kind, a) == 300
    assert to_index(game, kind, b) == 0x1234
    assert used_slots(game, table) == 2
    assert to_id(game, kind, 0) == 0
    assert to_index(game, kind, 0) == 0
    assert to_id(game, kind, 0xFFFF) == 0xFF
    assert to_index(game, kind, 0xFF) == 0xFFFF
    assert used_slots(game, table) == 2


def test_mon_garbage_collection_keeps_live_ids(game):
    table = "wPokemonIndexTable"
    ids = [to_id(game, "Pokemon", 1000 + i) for i in range(MON_ENTRIES)]
    assert sorted(ids) == list(range(1, MON_ENTRIES + 1))
    assert used_slots(game, table) == MON_ENTRIES
    party_id, locked_id, free_id = ids[10], ids[20], ids[30]
    game.write("wPartyMon1Species", bytes([party_id]))
    assert game.call("_LockPokemonID", HL=locked_id << 8 | 0)["carry"] is False

    new_id = to_id(game, "Pokemon", 5000)  # table full: collects garbage first
    assert used_slots(game, table) < MON_ENTRIES
    assert to_index(game, "Pokemon", new_id) == 5000
    assert entry(game, table, party_id) == 1010
    assert entry(game, table, locked_id) == 1020
    for i in range(MON_ENTRIES - MON_RECENT, MON_ENTRIES):  # recent allocations survive
        assert entry(game, table, ids[i]) == 1000 + i
    assert entry(game, table, free_id) in (0, 5000)
    # an evicted index is allocated again on demand
    assert to_index(game, "Pokemon", to_id(game, "Pokemon", 1030)) == 1030


def test_move_garbage_collection_keeps_live_ids(game):
    table = "wMoveIndexTable"
    ids = [to_id(game, "Move", 2000 + i) for i in range(MOVE_ENTRIES)]
    assert sorted(ids) == list(range(1, MOVE_ENTRIES + 1))
    party_id, free_id = ids[5], ids[40]
    game.write("wPartyMon1Moves", bytes([party_id]))

    new_id = to_id(game, "Move", 6000)
    assert used_slots(game, table) < MOVE_ENTRIES
    assert to_index(game, "Move", new_id) == 6000
    assert entry(game, table, party_id) == 2005
    for i in range(MOVE_ENTRIES - MOVE_RECENT, MOVE_ENTRIES):
        assert entry(game, table, ids[i]) == 2000 + i
    assert entry(game, table, free_id) in (0, 6000)


def test_lock_rejects_bad_slot_or_id(game):
    assert game.call("_LockPokemonID", HL=1 << 8 | 30)["carry"] is True  # slot out of range
    assert game.call("_LockPokemonID", HL=(MON_ENTRIES + 1) << 8 | 0)["carry"] is True
