"""Stored mons keep 16-bit species and move indexes (Phase 5 of docs/16bit_upgrade_plan.md).

The saved party and Day-Care, newbox entries, the Hall of Fame and the Battle
Factory rentals store the low byte of each index in place of the ID and the high
bits packed in a byte (PackMonIndexes). fake_indexes maps species index 300 and
move index 301 to stand-in IDs, so every store and load here crosses 255.
"""

import re
from pathlib import Path

import pytest

import fake_indexes
from harness import SPECIES, Game, move_index_bits, packed_index_high
from opening import reach_town
from pc_setup import slot_db

ROOT = Path(__file__).resolve().parents[2]
EGG = 0xFE
TACKLE = 0x21
SPECIES_ID, SPECIES_INDEX = 0xF0, 300
MOVE_ID, MOVE_INDEX = 0xF1, 301
# PackMonIndexes: species bits 8-10 in bits 0-2, move n's bit 8 in bit 3 + n - 1
HIGH = (SPECIES_INDEX >> 8) | (MOVE_INDEX >> 8) << 3
STORED_MON = bytes((SPECIES_INDEX & 0xFF, 0, MOVE_INDEX & 0xFF, TACKLE, 0, 0))


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


@pytest.fixture
def game(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game)
        yield game


def address(game, name):
    return game.symbol(name)[1]


def mon_stride(game):
    return address(game, "wPartyMon2") - address(game, "wPartyMon1")


def sram(game, name, length, offset=0):
    bank, addr = game.symbol(name)
    return bytes(game.gb.memory[bank, addr + offset:addr + offset + length])


def fake_mon(game):
    """Species 300 with move 301 and Tackle, as IDs (stand-ins for the fakes)."""
    return bytes((SPECIES_ID, 0, MOVE_ID, game.move_id(TACKLE), 0, 0))


def as_indexes(game, mon):
    """A mon struct's first 6 bytes with its IDs as index low bytes."""
    return bytes((game.mon_index(mon[0]) & 0xFF, mon[1],
                  *(game.move_index(m) & 0xFF for m in mon[2:6])))


def give_fake_mons(game):
    """Party mon 2 is species 300 with move 301; party mon 3 is an Egg."""
    stride = mon_stride(game)
    mon2 = address(game, "wPartyMon1") + stride
    game.gb.memory[1, mon2:mon2 + 6] = fake_mon(game)
    species = bytearray(game.read_raw("wPartySpecies", 4))  # the stand-in is an ID
    species[1], species[2] = SPECIES_ID, EGG
    game.write_raw("wPartySpecies", bytes(species))
    return game.read("wPartyMon1Species")[0], game.read("wPartyMon3Species")[0]


def test_pack_and_unpack_mon_indexes(game):
    mon = address(game, "wPartyMon3")
    for ids, stored, high in (
            (fake_mon(game), STORED_MON, HIGH),
            (bytes((game.mon_id(0x19), 7, 0, 0, 0, MOVE_ID)), bytes((0x19, 7, 0, 0, 0, MOVE_INDEX & 0xFF)), 1 << 6),
            (bytes((EGG, 0, game.move_id(0xFE), 0, 0, 0)), bytes((EGG, 0, 0xFE, 0, 0, 0)), 0x07)):  # reserved $fffe
        game.gb.memory[1, mon:mon + 6] = ids
        out = game.call("PackMonIndexes", HL=mon)
        assert out["A"] == high
        assert out["HL"] == mon
        assert bytes(game.gb.memory[1, mon:mon + 6]) == stored
        out = game.call("UnpackMonIndexes", HL=mon, A=high)
        assert out["HL"] == mon
        assert bytes(game.gb.memory[1, mon:mon + 6]) == ids


def test_save_and_reload_party_and_day_care(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game)
        first, third = give_fake_mons(game)
        party_high = bytes((packed_index_high(game, game.read_raw("wPartyMon1", 6)), HIGH,
                            packed_index_high(game, game.read_raw("wPartyMon3", 6))))
        breed = address(game, "wBreedMon1")
        game.gb.memory[1, breed:breed + 6] = fake_mon(game)
        game.write("wDayCareMan", bytes((game.read("wDayCareMan")[0] | 1,)))
        game.hook("SaveBackupChecksum")
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))  # quick-save
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000, button="a")
        game.tick(120)

        stride = mon_stride(game)
        mons = address(game, "wPartyMons") - address(game, "wPokemonData")
        high = address(game, "wPartyMonIndexHigh") - address(game, "wPokemonData")
        breed_high = address(game, "wBreedMonIndexHigh") - address(game, "wPokemonData")
        breed_off = breed - address(game, "wPokemonData")
        for copy in ("sPokemonData", "sBackupPokemonData"):
            assert sram(game, copy, 6, mons + stride) == STORED_MON, copy
            assert sram(game, copy, 3, high) == party_high, copy
            assert sram(game, copy, 6, breed_off) == STORED_MON, copy
            assert sram(game, copy, 1, breed_high)[0] == HIGH, copy
            assert sram(game, copy, 1, mons)[0] == first, copy
        # the live party keeps its IDs
        assert game.read_raw("wPartyMon2Species")[0] == SPECIES_ID
        assert game.read_raw("wPartyMon2Moves")[0] == MOVE_ID
        ram, rtc = game.export_cartridge()
        checksum_bank, checksum_address = game.symbol("sChecksum")

    damaged = bytearray(ram)
    damaged[checksum_bank * 0x2000 + checksum_address - 0xA000] ^= 1
    for image, backup in ((ram, False), (bytes(damaged), True)):
        with Game(ram=image, rtc=rtc) as game:
            fake_indexes.install(game)
            for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                         "PlayerEvents", "TryLoadSaveFile.backup"):
                game.hook(name)
            game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
            game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
            game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
            game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
            assert ("TryLoadSaveFile.backup" in game.hits) == backup
            assert game.read_raw("wPartySpecies", 4) == bytes((game.mon_id(first), SPECIES_ID, EGG, 0xFF))
            assert game.read("wPartyMon2", 6) == fake_mon(game)
            assert game.read("wPartyMon3Species")[0] == third
            assert game.read("wBreedMon1", 6) == fake_mon(game)


def box_entry(game, slot):
    """Bytes of box 1 slot `slot`'s pokedb entry."""
    entry = sram(game, "sNewBox1Entries", 1, slot - 1)[0]
    assert entry
    base = f"sNewBoxMons{slot_db(game, 0, slot - 1) + 1}Mon1Species"
    length = address(game, "sNewBoxMons1Mon2Species") - address(game, "sNewBoxMons1Mon1Species")
    return sram(game, base, length, (entry - 1) * length)


def test_box_deposit_and_withdraw(game):
    first, third = give_fake_mons(game)
    egg_moves = move_index_bits(game, game.read_raw("wPartyMon3Moves", 4))
    alt = address(game, "sNewBoxMons1Mon1AltSpecies") - address(game, "sNewBoxMons1Mon1Species")
    assert game.call("SwapStorageBoxSlots", D=0, E=2, B=1, C=1)["A"] == 0
    stored = box_entry(game, 1)
    assert stored[:6] == STORED_MON
    assert stored[alt] == HIGH
    assert game.read_raw("wPartySpecies", 3) == bytes((game.mon_id(first), EGG, 0xFF))

    game.call("GetStorageIconMon", B=1, C=1)
    assert game.read("wBufferMonAltSpecies")[0] == SPECIES_ID
    out = game.call("GetStorageBoxMon", B=1, C=1)
    assert not out["carry"] and not out["zero"]  # valid checksum
    assert game.read("wBufferMon", 6) == fake_mon(game)
    assert game.read("wBufferMonAltSpecies")[0] == SPECIES_ID

    # an Egg keeps its species, with the Egg bit in AltSpecies
    assert game.call("SwapStorageBoxSlots", D=0, E=2, B=1, C=2)["A"] == 0
    stored = box_entry(game, 2)
    assert stored[0] == third and stored[alt] == 0x80 | egg_moves
    game.call("GetStorageIconMon", B=1, C=2)
    assert game.read("wBufferMonAltSpecies")[0] == EGG

    assert game.call("SwapStorageBoxSlots", D=1, E=1, B=0, C=0)["A"] == 0
    assert game.read_raw("wPartySpecies", 3) == bytes((game.mon_id(first), SPECIES_ID, 0xFF))
    assert game.read("wPartyMon2", 6) == fake_mon(game)
    assert game.call("SwapStorageBoxSlots", D=1, E=2, B=0, C=0)["A"] == 0
    assert game.read_raw("wPartySpecies", 4) == bytes((game.mon_id(first), SPECIES_ID, EGG, 0xFF))
    assert game.read("wPartyMon3Species")[0] == third


def test_hall_of_fame(game):
    first, _ = give_fake_mons(game)
    game.write("wHallOfFameCount", b"\x01")  # a stored team has a nonzero count
    game.call("GetHallOfFameParty")
    mon_length = address(game, "wHallOfFamePokemonListMon2") - address(game, "wHallOfFamePokemonListMon1")
    team = game.read("wHallOfFamePokemonList", 1 + 3 * mon_length)
    assert team[1:3] == bytes((0, first))  # index, high byte first
    assert team[1 + mon_length:3 + mon_length] == SPECIES_INDEX.to_bytes(2, "big")
    assert team[1 + 2 * mon_length] == 0xFF  # the Egg is left out

    bank, hof = game.symbol("sHallOfFame")
    game.gb.memory[bank, hof] = 0
    game.call("AddHallOfFameEntry")
    assert sram(game, "sHallOfFame", len(team)) == team
    game.write("wJumptableIndex", b"\x00")
    assert not game.call("LoadHOFTeam")["carry"]
    mon2 = address(game, "wHallOfFameTempMon2")
    out = game.call("HOF_ReadSpecies", HL=mon2)
    assert out["A"] == SPECIES_ID and out["HL"] == mon2 + 2
    out = game.call("HOF_ReadSpecies", HL=address(game, "wHallOfFameTempMon1"))
    assert out["A"] == game.mon_id(first)


def test_battle_factory_rentals(game):
    first, third = give_fake_mons(game)
    party = address(game, "wPartyCount")
    mons = address(game, "wPartyMons") - party
    high = address(game, "wPartyMonIndexHigh") - party
    stride = mon_stride(game)
    party_high = bytes((packed_index_high(game, game.read_raw("wPartyMon1", 6)), HIGH,
                        packed_index_high(game, game.read_raw("wPartyMon3", 6))))
    for save, copy in (("BattleFactory_SaveTeam", "sBattleFactoryTeam"),
                       ("BattleFactory_SaveOffers", "sBattleFactoryOffers")):
        game.call(save)
        assert sram(game, copy, 6, mons + stride) == STORED_MON, copy
        assert sram(game, copy, 3, high) == party_high, copy
    assert game.read("wPartyMon2", 6) == fake_mon(game)

    game.write("wPartyMon2", bytes(6))
    game.call("BattleFactory_LoadTeam")
    assert game.read("wPartyMon2", 6) == fake_mon(game)
    assert game.read_raw("wPartySpecies", 4) == bytes((game.mon_id(first), SPECIES_ID, EGG, 0xFF))

    # the exchange screen holds the offers in the enemy party, as IDs
    game.call("BattleFactory_LoadExchange")
    assert game.read("wOTPartyMon2", 6) == fake_mon(game)
    assert game.read_raw("wOTPartySpecies", 2)[1] == SPECIES_ID
    assert game.read("wPartyMon2", 6) == fake_mon(game)


def rom_patch(game, name, data, offset=0):
    bank, addr = game.symbol(name)
    game.gb.memory[bank, addr + offset:addr + offset + len(data)] = list(data)


def test_odd_egg_image(game):
    count = game.read("wPartyCount")[0]
    rom_patch(game, "OddEggProbabilities", b"\xff\xff")  # always the first egg
    bank, odd = game.symbol("OddEggs")
    real = bytes(game.gb.memory[bank, odd:odd + 6])
    game.call("GiveOddEgg", limit=2000)
    assert game.read("wPartyCount")[0] == count + 1
    assert game.read_raw("wPartySpecies", count + 2)[count:] == bytes((EGG, 0xFF))
    mon = address(game, "wPartyMon1") + count * mon_stride(game)
    assert as_indexes(game, game.gb.memory[1, mon:mon + 6]) == real

    # a stored-form image above 255 comes out as IDs
    rom_patch(game, "OddEggs", STORED_MON)
    rom_patch(game, "OddEggIndexHigh", bytes((HIGH,)))
    game.write("wPartyCount", bytes((count,)))
    game.call("GiveOddEgg", limit=2000)
    assert bytes(game.gb.memory[1, mon:mon + 6]) == fake_mon(game)
    assert game.read("wOddEgg", 6) == fake_mon(game)


def test_bad_egg_image(game):
    give_fake_mons(game)
    assert game.call("SwapStorageBoxSlots", D=0, E=2, B=1, C=1)["A"] == 0
    # damage the stored entry so its checksum fails
    entry = sram(game, "sNewBox1Entries", 1)[0]
    base = f"sNewBoxMons{slot_db(game, 0, 0) + 1}Mon1Species"
    length = address(game, "sNewBoxMons1Mon2Species") - address(game, "sNewBoxMons1Mon1Species")
    bank, addr = game.symbol(base)
    ot_id = addr + (entry - 1) * length + 6
    game.gb.memory[bank, ot_id] ^= 0xFF

    bank, bad = game.symbol("BadEgg")
    real = bytes(game.gb.memory[bank, bad:bad + 6])
    assert real[0] == SPECIES["DITTO"] & 0xFF  # stored form: the low byte
    out = game.call("GetStorageBoxMon", B=1, C=1)
    assert out["carry"]
    assert as_indexes(game, game.read("wBufferMon", 6)) == real
    assert game.read("wBufferMonAltSpecies")[0] == EGG

    # a stored-form Bad Egg above 255 comes out as IDs
    rom_patch(game, "BadEgg", STORED_MON)
    alt = address(game, "wBufferMonAltSpecies") - address(game, "wBufferMon")
    rom_patch(game, "BadEgg", bytes((0x80 | HIGH,)), alt)
    out = game.call("GetStorageBoxMon", B=1, C=1)
    assert out["carry"]
    assert game.read("wBufferMon", 6) == fake_mon(game)
    assert game.read("wBufferMonAltSpecies")[0] == EGG


def source(path):    return (ROOT / path).read_text()


def test_static_storage_sites():
    # Every copy of the saved party goes through the pack/unpack routines.
    save = source("engine/menus/save.asm")
    for copy in ("sPokemonData", "sBackupPokemonData"):
        store = re.findall(rf"ld de, {copy}\n(?:\t.*\n){{2}}\tld hl, {copy}\n\tnewfarcall PackSavedPokemonData", save)
        load = re.findall(rf"ld hl, {copy}\n\tld de, wPokemonData\n(?:\t.*\n){{2}}\tcall CloseSRAM\n\tfarjp UnpackSavedPokemonData", save)
        assert len(store) == 1 and len(load) == 1, copy
    names = ("sPokemonData", "sBackupPokemonData", "sBattleFactoryTeam", "sBattleFactoryOffers",
             "SAVEMON_ALTSPECIES", "wEncodedBufferMonAltSpecies", "wPartyMonIndexHigh")
    allowed = {"engine/menus/save.asm", "engine/events/battle_tower/factory.asm",
               "engine/pc/bills_pc.asm", "engine/pokemon/stored_indexes.asm"}
    for path in ROOT.glob("*/**/*.asm"):
        rel = path.relative_to(ROOT).as_posix()
        # (not other checkouts in hidden folders: .claude/worktrees/...)
        if rel.startswith((".", "constants/", "ram/", "macros/")) or rel in allowed:
            continue
        text = path.read_text(errors="replace")
        for name in names:
            assert name not in text, f"{rel} uses {name}"
    # Newbox reads AltSpecies only through the helpers.
    pc = source("engine/pc/bills_pc.asm")
    assert "SAVEMON_ALTSPECIES" not in pc
    assert pc.count("wEncodedBufferMonAltSpecies") == 2  # the encode shift length, the decode copy
    # Hall of Fame species are read through HOF_ReadSpecies only.
    hof = source("engine/events/halloffame.asm")
    assert hof.count("call HOF_ReadSpecies") == 2
    assert "GetHallOfFameParty:" not in hof
    # Factory rentals: saved through PackPartyImage, loaded through UnpackPartyImage.
    factory = source("engine/events/battle_tower/factory.asm")
    assert "newfarcall PackPartyImage" in factory and "farjp UnpackPartyImage" in factory
    # the exchange screen reads the offers whole, through the same loader
    assert "UnpackMonIndexes" not in factory
    exchange = factory[factory.index("BattleFactory_LoadExchange::"):]
    assert exchange.index("call BattleFactory_LoadOffers") < exchange.index("call BattleFactory_LoadTeam")
    # The save version moved past the 8-bit layout (127), so old saves read as missing.
    assert re.search(r"DEF SAVE_CHECK_VALUE_2 EQU (\d+)", source("constants/misc_constants.asm")).group(1) != "127"
    # Odd eggs and the Bad Egg are stored-form images.
    assert "newfarcall UnpackMonIndexes" in source("engine/events/odd_egg.asm")
    odd = source("data/events/odd_eggs.asm")
    assert odd.count("\todd_egg_ids ") == 14 and not re.search(r"\tdb [A-Z_]+\n\tdb NO_ITEM", odd)
    bad = source("data/pc/bad_egg.asm")
    assert "stored_mon_ids DITTO" in bad and "(1 << SAVEMON_EGG_F) | BAD_EGG_INDEX_HIGH" in bad
