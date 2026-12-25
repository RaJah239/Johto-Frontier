"""A Day-Care egg whose species index is above 255 (Phase 5 of docs/16bit_upgrade_plan.md).

fake_indexes maps species index 300 to Eevee's ID for the storage code only, so
breeding still reads Eevee's data while the egg it lays is stored as index 300.
"""

import re
from pathlib import Path

import pytest

import fake_indexes
from harness import NUM_POKEMON, SPECIES, Game, move_index_bits, packed_index_high
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
EEVEE, DITTO, EGG = SPECIES["EEVEE"], SPECIES["DITTO"], 0xFE
INDEX = 300


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


@pytest.fixture
def game(town):
    with Game() as game:
        game.load_state(town)
        fake_indexes.install(game, species={INDEX: game.mon_id(EEVEE)}, moves={})
        yield game


def address(game, name):
    return game.symbol(name)[1]


def sram(game, name, length, offset=0):
    bank, addr = game.symbol(name)
    return bytes(game.gb.memory[bank, addr + offset:addr + offset + length])


def test_is_ditto(game):
    for species, ditto in ((DITTO, True), (EEVEE, False), (DITTO % NUM_POKEMON + 1, False), (0, False)):
        id_ = game.mon_id(species)
        out = game.call("IsDitto", A=id_, HL=0x1234)
        assert out["zero"] == ditto and out["A"] == id_ and out["HL"] == 0x1234


def test_day_care_egg_stored_by_index(game):
    length = address(game, "wBreedMon2") - address(game, "wBreedMon1")
    mon = bytearray(game.read("wPartyMon1", length))
    mon[0] = game.mon_id(EEVEE)  # a raw struct: IDs
    game.write("wBreedMon1", bytes(mon))
    mon[0] = game.mon_id(DITTO)
    mon[6] ^= 0xFF  # another trainer's ID
    game.write("wBreedMon2", bytes(mon))
    game.write("wDayCareMan", b"\x01")
    game.write("wDayCareLady", b"\x01")
    game.call("DayCare_InitBreeding", limit=60)
    assert game.read("wBreedingCompatibility")[0] != 0
    assert game.read_species("wEggMonSpecies") == EEVEE
    party = game.read_species("wPartySpecies", 3)
    assert not game.call("DayCare_GiveEgg", limit=60)["carry"]
    assert game.read_species("wPartySpecies", 3) == party
    assert game.read_raw("wPartySpecies", 5)[3:] == bytes((EGG, 0xFF))
    assert game.read_species("wPartyMon4Species") == EEVEE

    # saved: index 300's low byte, its high bit in wPartyMonIndexHigh; Day-Care mons too
    # (with each mon's move index bits)
    party_high = [packed_index_high(game, game.read_raw(f"wPartyMon{n}", 6)) for n in (1, 2, 3)]
    egg_moves = move_index_bits(game, game.read_raw("wPartyMon4Moves", 4))
    breed_moves = [move_index_bits(game, game.read_raw(f"wBreedMon{n}Moves", 4)) for n in (1, 2)]
    game.call("SavePokemonData")
    base = address(game, "wPokemonData")
    stride = address(game, "wPartyMon2") - address(game, "wPartyMon1")
    mon4 = address(game, "wPartyMon1") + 3 * stride - base
    high = address(game, "wPartyMonIndexHigh") - base
    assert sram(game, "sPokemonData", 1, mon4)[0] == INDEX & 0xFF
    assert sram(game, "sPokemonData", 4, high) == bytes((*party_high, INDEX >> 8 | egg_moves))
    assert sram(game, "sPokemonData", 1, address(game, "wBreedMon1") - base)[0] == INDEX & 0xFF
    assert sram(game, "sPokemonData", 2, address(game, "wBreedMonIndexHigh") - base) == bytes((1 | breed_moves[0], DITTO >> 8 | breed_moves[1]))
    game.write("wPartyMon4Species", b"\x00")
    game.write("wBreedMon1Species", b"\x00")
    game.call("LoadPokemonData")
    assert game.read_species("wPartyMon4Species") == EEVEE
    assert game.read_raw("wPartySpecies", 5)[3:] == bytes((EGG, 0xFF))
    assert game.read_species("wBreedMon1Species") == EEVEE
    assert game.read_species("wBreedMon2Species") == DITTO

    # deposited: the Egg bit and index 300's high bit in AltSpecies
    assert game.call("SwapStorageBoxSlots", D=0, E=4, B=1, C=1)["A"] == 0
    entry = sram(game, "sNewBox1Entries", 1)[0]
    alt = address(game, "sNewBoxMons1Mon1AltSpecies") - address(game, "sNewBoxMons1Mon1Species")
    length = address(game, "sNewBoxMons1Mon2Species") - address(game, "sNewBoxMons1Mon1Species")
    stored = sram(game, "sNewBoxMons1Mon1Species", length, (entry - 1) * length)
    assert stored[0] == INDEX & 0xFF and stored[alt] == 0x80 | INDEX >> 8 | egg_moves
    assert game.call("SwapStorageBoxSlots", D=1, E=1, B=0, C=0)["A"] == 0
    assert game.read_species("wPartyMon4Species") == EEVEE
    assert game.read_raw("wPartySpecies", 5)[3:] == bytes((EGG, 0xFF))


def species_constants():
    text = (ROOT / "constants/pokemon_constants.asm").read_text()
    names = re.findall(r"^\s*const (\w+)", text.split("const_def 1", 2)[1], re.M)
    return set(names) - {"EGG"}


def test_static_no_byte_species_compares():
    species = species_constants()
    assert {"DITTO", "EEVEE"} <= species
    for rel in ("engine/pokemon/breeding.asm", "engine/events/daycare.asm",
                "engine/events/odd_egg.asm"):
        for n, line in enumerate((ROOT / rel).read_text().splitlines(), 1):
            m = re.match(r"\s*(?:cp|ld a,|ld \[\w+\], ?)\s*(\w+)\s*(?:;|$)", line)
            assert not (m and m.group(1) in species), f"{rel}:{n}: {line.strip()}"
