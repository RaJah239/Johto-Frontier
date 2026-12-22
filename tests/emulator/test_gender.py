"""GetGender compares Attack (high nibble) and Speed (low nibble) DVs against
the species' BASE_GENDER ratio constant (pokecrystal formula)."""

import pytest

from harness import SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine

ZERO = 0x80
CARRY = 0x10

PARTYMON = 0
OTPARTYMON = 1
BOXMON = 2
TEMPMON = 3
WILDMON = 4
BUFFERMON = 5

TOGEPI = SPECIES["TOGEPI"]   # GENDER_F12_5 ($1f)
PIKACHU = SPECIES["PIKACHU"]  # GENDER_F50   ($7f)
MAGMAR = SPECIES["MAGMAR"]   # GENDER_F25   ($3f)
MILTANK = SPECIES["MILTANK"]  # GENDER_F100  ($fe)
TAUROS = SPECIES["TAUROS"]   # GENDER_F0    ($00)
DITTO = SPECIES["DITTO"]    # GENDER_UNKNOWN ($ff)


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def get_gender(game, species, mon_type, dv_addr, dvs, party_index=0):
    game.write("wCurPartySpecies", bytes((species,)))
    game.write("wMonType", bytes((mon_type,)))
    game.write("wCurPartyMon", bytes((party_index,)))
    game.write(dv_addr, bytes(dvs))
    call_rom_routine(game, "GetGender")
    regs = game.gb.register_file
    if regs.F & CARRY:
        return "genderless"
    if regs.F & ZERO:
        assert regs.A == 0
        return "female"
    assert regs.A == 1
    return "male"


@pytest.mark.parametrize("species, dvs, expected", [
    # GENDER_F0: always male
    (TAUROS, (0x00, 0x00), "male"),
    (TAUROS, (0xFF, 0xFF), "male"),
    # GENDER_F12_5 ($1f): <= $1f female, >= $20 male; low nibbles (Def/Spc) ignored
    (TOGEPI, (0x00, 0x00), "female"),
    (TOGEPI, (0x1F, 0xFF), "female"),  # Atk=1, Spd=15 -> $1f
    (TOGEPI, (0x20, 0x0F), "male"),    # Atk=2, Spd=0  -> $20
    (TOGEPI, (0xFF, 0xFF), "male"),
    # GENDER_F25 ($3f): <= $3f female, >= $40 male
    (MAGMAR, (0x3F, 0xFF), "female"),  # Atk=3, Spd=15 -> $3f
    (MAGMAR, (0x40, 0x0F), "male"),    # Atk=4, Spd=0  -> $40
    # GENDER_F50 ($7f): <= $7f female, >= $80 male
    (PIKACHU, (0x7F, 0xFF), "female"),  # Atk=7, Spd=15 -> $7f
    (PIKACHU, (0x80, 0x0F), "male"),    # Atk=8, Spd=0  -> $80
    # GENDER_F100: always female
    (MILTANK, (0x00, 0x00), "female"),
    (MILTANK, (0xFF, 0xFF), "female"),
    # GENDER_UNKNOWN: always genderless
    (DITTO, (0x00, 0x00), "genderless"),
    (DITTO, (0xFF, 0xFF), "genderless"),
])
def test_gender_ratios(town_state, species, dvs, expected):
    with Game() as game:
        game.load_state(town_state)
        assert get_gender(game, species, TEMPMON, "wTempMonDVs", dvs) == expected


def test_gender_mon_types(town_state):
    with Game() as game:
        game.load_state(town_state)
        cases = [
            (PARTYMON, "wPartyMon2DVs", 1),
            (OTPARTYMON, "wOTPartyMon2DVs", 1),
            (BOXMON, "wBufferMonDVs", 0),
            (TEMPMON, "wTempMonDVs", 0),
            (WILDMON, "wEnemyMonDVs", 0),
            (BUFFERMON, "wBufferMonDVs", 0),
        ]
        for mon_type, dv_sym, idx in cases:
            assert get_gender(game, PIKACHU, mon_type, dv_sym, (0x70, 0xF0), idx) == "female"
            assert get_gender(game, PIKACHU, mon_type, dv_sym, (0x80, 0x00), idx) == "male"
