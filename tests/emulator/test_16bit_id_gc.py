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
    raw = {name: bytes([n]) for name, n in BATTLE_FIELDS.items()}  # IDs
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=writes, raw_writes=raw, reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    new_id = regs["A"]
    assert entry(data, new_id) == 2000
    freed = [n for n in range(1, ENTRIES + 1) if entry(data, n) == 0]
    assert freed  # the collection ran and freed unused IDs
    for name, n in BATTLE_FIELDS.items():
        assert entry(data, n) == FAKE + n, name


# species fields outside battle that hold an ID across allocations (two in
# other WRAM banks)
OTHER_FIELDS = {
    "wFollowerSpecies": 37, "wEvolutionOldSpecies": 41, "wEvolutionNewSpecies": 43,
    "wPokeAnimSpecies": 47, "wDexGridSpecies": 53,
}


def test_a_full_table_keeps_the_species_outside_battle(game):
    raw = {name: bytes([n]) for name, n in OTHER_FIELDS.items()}  # IDs
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table(), raw_writes=raw,
                     reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    assert entry(data, regs["A"]) == 2000
    assert [n for n in range(1, ENTRIES + 1) if entry(data, n) == 0]
    for name, n in OTHER_FIELDS.items():
        assert entry(data, n) == FAKE + n, name


BILLS_PC_OPEN = 1 << 2  # wStateFlags: BILLS_PC_OPEN_F


@pytest.mark.parametrize("pc_open", [True, False])
def test_a_full_table_keeps_the_bills_pc_icons_only_while_it_is_open(game, pc_open):
    # wBillsPC_PartyList to wBillsPC_QuickIcon (the overworld map's union)
    icons = bytes(range(70, 70 + 28))
    flags = game.read("wStateFlags")[0] & ~BILLS_PC_OPEN
    raw = {"wBillsPC_PartyList": icons,
           "wStateFlags": bytes([flags | (BILLS_PC_OPEN if pc_open else 0)])}
    raw.update({name: b"\0" for name in BATTLE_FIELDS})
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table(), raw_writes=raw,
                     reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    kept = [entry(data, n) == FAKE + n for n in icons if n != regs["A"]]
    assert all(kept) if pc_open else not any(kept)


BT_RECORDS = 1 << 3  # wStateFlags: BT_RECORDS_F
BT_RECORD_COUNT = 6  # BATTLETOWER_ENEMY_PARTY_LENGTH


def bt_records(game, kind, ids):
    """raw_writes giving the six records of wBT_OTTrainer (bank 3; only three
    have labels), then wBT_OTTempMon1 (the scratch one is built in), the
    species or moves in ids (1 or 4 per record, in order); the bytes between
    the records are zeroed."""
    width = 4 if kind == "Moves" else 1
    ids = iter(ids)
    stride = game.symbol("wBT_OTMon2")[1] - game.symbol("wBT_OTMon1")[1]
    block = bytearray((BT_RECORD_COUNT - 1) * stride + width)
    for n in range(BT_RECORD_COUNT):
        for m in range(width):
            block[n * stride + m] = next(ids)
    return {"wBT_OTMon1" + kind: bytes(block),
            "wBT_OTTempMon1" + kind: bytes(next(ids) for _ in range(width))}


@pytest.mark.parametrize("kept", [True, False])
def test_a_full_table_keeps_the_battle_tower_records_only_while_flagged(game, kept):
    # 7 records' species, IDs 40-46; the flag is cleared once the battle's party has them
    count = BT_RECORD_COUNT + 1
    flags = game.read("wStateFlags")[0] & ~BT_RECORDS
    # zeros first: wBT_OTTemp shares the battle's union, and the records win
    raw = {name: b"\0" for name in BATTLE_FIELDS}
    raw.update({"wStateFlags": bytes([flags | (BT_RECORDS if kept else 0)]),
                **bt_records(game, "Species", range(40, 40 + count))})
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table(), raw_writes=raw,
                     reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    held = [entry(data, 40 + n) == FAKE + 40 + n for n in range(count) if 40 + n != regs["A"]]
    assert all(held) if kept else not any(held)


@pytest.mark.parametrize("kept", [True, False])
def test_a_full_move_table_keeps_the_battle_tower_records_only_while_flagged(game, kept):
    count = 4 * (BT_RECORD_COUNT + 1)  # 7 records x 4 moves: IDs 30-57
    flags = game.read("wStateFlags")[0] & ~BT_RECORDS
    raw = {name: b"\0" for name in BATTLE_MOVE_FIELDS}  # zeros first, as above
    raw.update({"wStateFlags": bytes([flags | (BT_RECORDS if kept else 0)]),
                **bt_records(game, "Moves", range(30, 30 + count))})
    regs = game.call("_GetMoveIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table("wMoveIndexTable", MOVE_ENTRIES, locked=18, recent=16),
                     raw_writes=raw, reads=[("wMoveIndexTableEntries", 2 * MOVE_ENTRIES)])
    data = regs["wMoveIndexTableEntries"]
    ids = [i for i in range(30, 30 + count) if i != regs["A"]]
    held = [entry(data, i) == FAKE + i for i in ids]
    if kept:
        assert all(held)
    else:
        # other roots may hold a few of these IDs by chance; most must be freed
        assert sum(held) < len(ids) // 2


# species and move fields the roots check (test_16bit_gc_roots.py) found unscanned
TRADE_FIELDS = {
    "wPlayerTrademonSpecies": 37, "wOTTrademonSpecies": 41, "wLinkTradeSendmonSpecies": 43,
    "wLinkTradeGetmonSpecies": 47, "wOverworldMoveSpecies": 53,
}


def test_a_full_table_keeps_the_traded_and_field_move_species(game):
    raw = {name: bytes([n]) for name, n in TRADE_FIELDS.items()}
    raw.update({name: b"\0" for name in BATTLE_FIELDS})
    regs = game.call("_GetPokemonIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table(), raw_writes=raw,
                     reads=[("wPokemonIndexTableEntries", 2 * ENTRIES)])
    data = regs["wPokemonIndexTableEntries"]
    for name, n in TRADE_FIELDS.items():
        assert entry(data, n) == FAKE + n, name


def test_a_full_move_table_keeps_the_odd_egg_and_tm_pocket_moves(game):
    raw = {"wOddEggMoves": bytes([61, 67, 71, 73]), "wTMHMDisplayedMove": bytes([79])}
    raw.update({name: b"\0" for name in BATTLE_MOVE_FIELDS})
    regs = game.call("_GetMoveIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=full_table("wMoveIndexTable", MOVE_ENTRIES, locked=18, recent=16),
                     raw_writes=raw, reads=[("wMoveIndexTableEntries", 2 * MOVE_ENTRIES)])
    data = regs["wMoveIndexTableEntries"]
    for n in (61, 67, 71, 73, 79):
        assert entry(data, n) == FAKE + n, n


MOVE_ENTRIES = 102  # MOVE_TABLE_ENTRIES
# the battle's move fields the scan gained, each with an ID of its own
BATTLE_MOVE_FIELDS = {
    "wBattleLastEnemyMove": 37, "wSwitchInSavedEnemyMove": 41, "wSwitchInSavedPlayerMove": 43,
    "wMagicBounceSavedMove": 47, "wCurMove": 53,
}


def test_a_full_move_table_keeps_the_battle_moves(game):
    writes = full_table("wMoveIndexTable", MOVE_ENTRIES, locked=18, recent=16)
    raw = {name: bytes([n]) for name, n in BATTLE_MOVE_FIELDS.items()}  # IDs
    regs = game.call("_GetMoveIDFromIndex", HL=2000, wram_bank=TABLE_BANK, limit=600,
                     writes=writes, raw_writes=raw, reads=[("wMoveIndexTableEntries", 2 * MOVE_ENTRIES)])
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


PRESENCE_LIMIT = 512  # MON_TABLE_PRESENCE_LIMIT


def presence(game):
    data = game.read_raw("wPokemonIndexTablePresence", PRESENCE_LIMIT // 8)
    return {i for i in range(PRESENCE_LIMIT) if data[i >> 3] >> (i & 7) & 1}


def table_indexes(game):
    data = game.read_raw("wPokemonIndexTableEntries", 2 * ENTRIES)
    return {entry(data, n) for n in range(1, ENTRIES + 1)} - {0}


def searches(game):
    calls = []
    game.gb.hook_register(*game.symbol("_GetPokemonIDFromIndex.search_loop"),
                          lambda _: calls.append(1), None)
    return calls


def test_presence_bits_follow_the_table(game):
    # a new index below the limit is allocated without a search, and gets its
    # bit; one at or past the limit is searched for, and has none
    scanned = searches(game)
    before = table_indexes(game)
    assert presence(game) == {i for i in before if i < PRESENCE_LIMIT}
    for index in (300, 511):
        assert index not in before
        game.call("_GetPokemonIDFromIndex", HL=index, wram_bank=TABLE_BANK)
        assert not scanned, index
    regs = game.call("_GetPokemonIDFromIndex", HL=512, wram_bank=TABLE_BANK)
    assert scanned
    assert presence(game) == {i for i in table_indexes(game) if i < PRESENCE_LIMIT}
    assert {300, 511} <= presence(game) and 512 not in presence(game)
    # found again, not allocated twice
    used = game.read_raw("wPokemonIndexTableUsedSlots")[0]
    for index in (300, 511, 512):
        game.write_raw("wPokemonIndexTableEntryCache", bytes(16))  # make it search
        again = game.call("_GetPokemonIDFromIndex", HL=index, wram_bank=TABLE_BANK)
        assert entry(game.read_raw("wPokemonIndexTableEntries", 2 * ENTRIES), again["A"]) == index
    assert regs["A"] and game.read_raw("wPokemonIndexTableUsedSlots")[0] == used


def test_garbage_collection_rebuilds_the_presence_bits(game):
    # a full table of indexes below the limit, none in use: collection frees
    # them all, and their bits go with them
    data = b"".join((100 + n).to_bytes(2, "little") for n in range(1, ENTRIES + 1))
    writes = {**full_table(), "wPokemonIndexTableEntries": data,
              "wPokemonIndexTablePresence": bytes([0xFF]) * (PRESENCE_LIMIT // 8)}
    raw = {name: b"\0" for name in BATTLE_FIELDS}
    regs = game.call("_GetPokemonIDFromIndex", HL=50, wram_bank=TABLE_BANK, limit=600,
                     writes=writes, raw_writes=raw)
    assert entry(game.read_raw("wPokemonIndexTableEntries", 2 * ENTRIES), regs["A"]) == 50
    assert presence(game) == {i for i in table_indexes(game) if i < PRESENCE_LIMIT}
    assert 50 in presence(game)


def test_harness_allocation_sets_the_presence_bit(game):
    id_ = game.mon_id(400)
    assert 400 in presence(game)
    regs = game.call("_GetPokemonIDFromIndex", HL=400, wram_bank=TABLE_BANK)
    assert regs["A"] == id_