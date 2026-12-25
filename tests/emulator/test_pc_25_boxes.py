"""25 PC boxes over 3 PokeDB banks (SRAM banks 2, 3 and 5).

Each box slot keeps its PokeDB bank - 1 in 2 bits (newbox Banks and BanksHi).
Checks the bank round trip, garbage banks, allocation and counting in the third
bank, flushing of the backup boxes, a deposit and withdraw through bank 3, and the
default box names and themes.
"""

import pytest

from harness import Game
from opening import reach_town
from pc_setup import MONDB_ENTRIES, MONS_PER_BOX, NUM_BOXES, slot_db

NUM_DBS = 3
FLAG_BYTES = (MONDB_ENTRIES + 7) // 8


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


@pytest.fixture
def game(town):
    with Game() as game:
        game.load_state(town)
        yield game


def used_flags(count):
    """Used-entry flags with the first count entries in use."""
    data = bytearray(FLAG_BYTES)
    for n in range(count):
        data[n // 8] |= 1 << (n % 8)
    return bytes(data)


def set_used(game, *counts):
    for n, count in enumerate(counts):
        game.write(f"wPokeDB{n + 1}UsedEntries", used_flags(count))


def test_bank_round_trip(game):
    """Every bank in every slot position reads back, without touching its neighbours."""
    for box in (1, 13, NUM_BOXES):
        for slot in range(1, MONS_PER_BOX + 1):
            db = (box + slot) % NUM_DBS + 1
            game.call("SetStorageBoxPointer", B=box, C=slot, D=db, E=slot)
        for slot in range(1, MONS_PER_BOX + 1):
            out = game.call("GetStorageBoxPointer", B=box, C=slot)
            assert (out["D"], out["E"]) == ((box + slot) % NUM_DBS + 1, slot), (box, slot)
            assert slot_db(game, box - 1, slot - 1) == (box + slot) % NUM_DBS


def test_bank_past_the_last_reads_empty(game):
    """Both bank bits set (bank 4, garbage SRAM) reads as an empty slot."""
    game.call("SetStorageBoxPointer", B=2, C=5, D=4, E=9)
    out = game.call("GetStorageBoxPointer", B=2, C=5)
    assert out["E"] == 0
    assert game.call("GetStorageBoxMon", B=2, C=5)["zero"]


def test_new_pointer_uses_third_bank(game):
    set_used(game, MONDB_ENTRIES, MONDB_ENTRIES, 3)
    out = game.call("NewStoragePointer")
    assert not out["carry"]
    assert (out["D"], out["E"]) == (3, 4)


def test_free_entries_count_all_banks(game):
    number_bank, number = game.symbol("wNumSetBits")
    word = game.symbol("wNumSetBitsWord")[1]
    flags_bank = game.symbol("wPokeDB1UsedEntries")[0]
    mem = game.gb.memory
    for counts, free in (((0, 0, 0), 255),
                         ((MONDB_ENTRIES, MONDB_ENTRIES, 10), MONDB_ENTRIES - 10),
                         ((MONDB_ENTRIES, MONDB_ENTRIES, 0), MONDB_ENTRIES),
                         ((MONDB_ENTRIES, 100, MONDB_ENTRIES), 74),
                         ((MONDB_ENTRIES,) * 3, 0)):
        set_used(game, *counts)
        # the count must not write into the flags' WRAM bank
        before = [mem[flags_bank, a] for a in (number, word, word + 1)]
        assert game.call("_CheckFreeDatabaseEntries")["A"] == free, counts
        assert [mem[flags_bank, a] for a in (number, word, word + 1)] == before
    assert number_bank != flags_bank


def test_flush_marks_backup_box_entries(game):
    """FlushStorageSystem walks all 25 boxes and their 25 backups."""
    set_used(game, 0, 0, 0)
    game.call("SetStorageBoxPointer", B=NUM_BOXES, C=MONS_PER_BOX, D=3, E=MONDB_ENTRIES)
    # box NUM_BOXES * 2 is the last backup box
    game.call("SetStorageBoxPointer", B=NUM_BOXES * 2, C=MONS_PER_BOX, D=3, E=7)
    game.call("FlushStorageSystem")
    flags = game.read("wPokeDB3UsedEntries", FLAG_BYTES)
    expected = bytearray(FLAG_BYTES)
    for entry in (7, MONDB_ENTRIES):
        expected[(entry - 1) // 8] |= 1 << ((entry - 1) % 8)
    assert flags == bytes(expected)
    for n in (1, 2):
        assert game.read(f"wPokeDB{n}UsedEntries", FLAG_BYTES) == bytes(FLAG_BYTES)


def test_deposit_and_withdraw_through_bank_3(game):
    """With banks 1 and 2 in use, a deposit to box 25 lands in bank 3 and comes back."""
    assert game.read("wPartyCount")[0] >= 2
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    mon2 = game.symbol("wPartyMon1")[1] + stride
    # species, item and moves; HP and stats are recomputed from the stored form
    original = bytes(game.gb.memory[1, mon2:mon2 + 6])
    set_used(game, MONDB_ENTRIES, MONDB_ENTRIES, 0)
    count = game.read("wPartyCount")[0]

    assert game.call("SwapStorageBoxSlots", D=0, E=2, B=NUM_BOXES, C=MONS_PER_BOX)["A"] == 0
    assert game.read("wPartyCount")[0] == count - 1
    assert slot_db(game, NUM_BOXES - 1, MONS_PER_BOX - 1) == 2  # bank 3
    out = game.call("GetStorageBoxMon", B=NUM_BOXES, C=MONS_PER_BOX)
    assert not out["carry"] and not out["zero"]  # valid checksum
    assert game.read_raw("wBufferMon", 6) == original

    assert game.call("SwapStorageBoxSlots", D=NUM_BOXES, E=MONS_PER_BOX, B=0, C=0)["A"] == 0
    assert game.read("wPartyCount")[0] == count
    last = mon2 + (count - 2) * stride  # appended at the party's end
    assert bytes(game.gb.memory[1, last:last + 6]) == original


def box_name_bytes(number):
    text = f"BOX {number}"
    table = {"B": 0x81, "O": 0x8E, "X": 0x97, " ": 0x7F}
    return bytes(table[c] if c in table else 0xF6 + int(c) for c in text) + b"\x50"


def test_default_box_names_and_themes(game):
    game.call("InitializeBoxes", limit=3000)
    for number in (1, 9, 10, 16, 17, 19, 20, 25):
        game.call("GetBoxName", B=number)
        name = box_name_bytes(number)
        assert game.read_raw("wStringBuffer1", len(name)) == name, number

    bank, themes = game.symbol("BillsPC_DefaultBoxThemes")
    table = [game.gb.memory[bank, themes + n] for n in range(NUM_BOXES)]
    assert table[16:] == table[:NUM_BOXES - 16]  # boxes 17-25 repeat box 1's order
    assert game.gb.memory[bank, themes + NUM_BOXES] == 0xFF  # end
    for box in range(NUM_BOXES):
        game.write("wCurBox", bytes((box,)))
        assert game.call("GetBoxTheme")["A"] == table[box], box
