"""Shininess is MON_SHINY_F (bit 7) of the Unown form byte before the DVs, not
a DV pattern. Wild and given mons are shiny 1/4096 (2/4096 with the Shiny
Charm mod equipped), Battle Tower and Factory mons 1/256. Eggs are 8/4096,
doubled by each shiny parent and by the Shiny Charm mod."""

import re

import pytest

from harness import SPECIES, Game, ROOT
from opening import reach_town
from test_battle import call_rom_routine

SHINY_MASK = 0x80
UNOWN_FORM_MASK = 0x1F
NUM_UNOWN = 26
SHINY_NUMERATOR = 16  # of 65536: a 16-bit roll (high byte first) below this
ITEM_88 = 0x88  # placeholder: was the Shiny Charm item
MOD_HEALER_CHARM = 0
MOD_SHINY_CHARM = 1
MAGIKARP = SPECIES["MAGIKARP"]
GYARADOS = SPECIES["GYARADOS"]
UNOWN = SPECIES["UNOWN"]
DITTO = SPECIES["DITTO"]
CARRY = 0x10
OLD_SHINY_DVS = b"\xaa\xff"  # the DV pattern that used to mean shiny


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def trainer_class(name):
    text = (ROOT / "constants/trainer_constants.asm").read_text()
    classes = re.findall(r"^\s*trainerclass\s+(\w+)", text, re.MULTILINE)
    return classes.index(name)


def feed_battle_random(game, values):
    """Make BattleRandom return `values` in order: in a link battle it reads
    them from wLinkBattleRNs (the queue holds 9 before it regenerates)."""
    assert len(values) <= 9
    game.write("wLinkMode", b"\x01")
    game.write("wLinkBattleRNCount", b"\x00")
    game.write("wLinkBattleRNs", bytes(values))


def give_shiny_charm(game, slots):
    """The Shiny Charm is a mod: owned always, and equipped in wModSlots `slots`.
    The old Shiny Charm item (now the ITEM_88 placeholder) is in the bag too, and
    must not count."""
    game.write("wModsOwned", bytes((1 << MOD_SHINY_CHARM, 0, 0, 0)))
    game.write("wModSlots", bytes(slots))
    game.write("wNumKeyItems", b"\x01")
    game.write("wKeyItems", bytes((ITEM_88, 0xFF)))


def roll(game, values):
    feed_battle_random(game, values)
    call_rom_routine(game, "RollShininess", bc=0x1234, de=0x5678, hl=0x9ABC)
    regs = game.gb.register_file
    assert (regs.B, regs.C, regs.D, regs.E, regs.HL) == (0x12, 0x34, 0x56, 0x78, 0x9ABC)
    return regs.A


CHARM = MOD_SHINY_CHARM + 1  # a wModSlots value
OTHER = MOD_HEALER_CHARM + 1


@pytest.mark.parametrize("slots, numerator", [
    ((0, 0, 0, 0), SHINY_NUMERATOR),
    ((OTHER, 0, 0, 0), SHINY_NUMERATOR),
    ((CHARM, 0, 0, 0), 2 * SHINY_NUMERATOR),
    ((OTHER, 0, 0, CHARM), 2 * SHINY_NUMERATOR),
], ids=["not-equipped", "other-mod", "charm-slot-1", "charm-slot-4"])
def test_roll_odds_are_numerator_over_4096(town_state, slots, numerator):
    with Game() as game:
        game.load_state(town_state)
        give_shiny_charm(game, slots)
        game.write("wCurItem", b"\x2b")
        # The 1/256 gate: any first roll but 0 is never shiny.
        for gate in (1, 0x80, 0xFF):
            assert roll(game, (gate, 0)) == 0
        # Then a second roll below the numerator: numerator/256 of 1/256.
        assert roll(game, (0, 0)) == SHINY_MASK
        assert roll(game, (0, numerator - 1)) == SHINY_MASK
        assert roll(game, (0, numerator)) == 0
        assert roll(game, (0, 0xFF)) == 0
        assert game.read("wCurItem") == b"\x2b"  # untouched


def test_check_shininess_follows_the_bit_not_the_dvs(town_state):
    with Game() as game:
        game.load_state(town_state)
        form = game.symbol("wTempMonUnownForm")[1]
        dvs = game.symbol("wTempMonDVs")[1]
        assert dvs == form + 1
        for form_byte, dv_bytes, shiny in ((0, OLD_SHINY_DVS, False),
                                           (0, b"\xff\xff", False),
                                           (SHINY_MASK, b"\x00\x00", True),
                                           (SHINY_MASK | 25, b"\x55\x55", True),
                                           (25, b"\x55\x55", False)):
            game.write("wTempMonUnownForm", bytes((form_byte,)) + dv_bytes)
            call_rom_routine(game, "CheckShininess", bc=dvs)
            assert bool(game.gb.register_file.F & CARRY) == shiny, (form_byte, dv_bytes)


@pytest.mark.parametrize("letter", [0, 1, 13, 25])
@pytest.mark.parametrize("form_bits", [0, SHINY_MASK], ids=["normal", "shiny"])
def test_shiny_bit_never_changes_the_unown_letter(town_state, letter, form_bits):
    with Game() as game:
        game.load_state(town_state)
        game.write("wTempMonUnownForm", bytes((form_bits | letter,)))
        call_rom_routine(game, "GetUnownLetter", hl=game.symbol("wTempMonDVs")[1])
        assert game.read("wUnownLetter")[0] == letter + 1


def test_generated_unown_keeps_letter_and_shininess_apart(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wCurPartySpecies", [UNOWN])
        for values in ((0, 0), (1,)):
            feed_battle_random(game, values)
            call_rom_routine(game, "GenerateUnownForm")
            form = game.gb.register_file.A
            assert form & SHINY_MASK == (SHINY_MASK if values == (0, 0) else 0)
            assert form & ~SHINY_MASK & 0xFF < NUM_UNOWN
        game.write("wCurPartySpecies", [MAGIKARP])
        feed_battle_random(game, (0, 0))
        call_rom_routine(game, "GenerateUnownForm")
        assert game.gb.register_file.A == SHINY_MASK  # letter 0 for others


@pytest.mark.parametrize("name, shiny", [("FALKNER", False), ("INSAF", True), ("GREEN", True)])
def test_trainer_shiny_flag_marks_the_whole_party(town_state, name, shiny):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOtherTrainerClass", bytes((trainer_class(name),)))
        game.write("wOtherTrainerID", b"\x01")
        game.write("wPartyMon1Level", b"\x32")
        call_rom_routine(game, "ReadTrainerParty")
        count = game.read("wOTPartyCount")[0]
        assert count >= 1
        bank, base = game.symbol("wOTPartyMon1UnownForm")
        stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
        forms = [game.gb.memory[bank, base + i * stride] for i in range(count)]
        assert forms == [SHINY_MASK if shiny else 0] * count


def test_trainer_shiny_byte_is_per_pokemon(town_state):
    """TRAINERTYPE_TRAITS (TRAINERTYPE_SHINY) reads a traits byte per mon after
    the species, before the nickname; bit 7 is shininess and the DVs after it
    must stay aligned."""
    nickname_dvs_shiny = 0x04 | 0x08 | 0x80
    mons = ((MAGIKARP, SHINY_MASK, 0x12), (GYARADOS, 0, 0x34), (DITTO, SHINY_MASK, 0x56))
    # level, 16-bit species index, traits, nature, nickname, DVs
    data = b"".join(bytes((10, species & 0xFF, species >> 8, shiny, 0xFF, 0x50, dv, dv)) for species, shiny, dv in mons)
    with Game() as game:
        game.load_state(town_state)
        buffer = game.symbol("wTilemap")[1]  # WRAM0: readable whatever the ROM bank
        game.write("wTilemap", data + b"\xff")
        game.write("wOtherTrainerType", bytes((nickname_dvs_shiny,)))
        game.write("wOTPartyCount", b"\x00\xff")
        call_rom_routine(game, "ReadTrainerPartyPieces", a=nickname_dvs_shiny, de=buffer)
        assert game.read("wOTPartyCount")[0] == len(mons)
        bank, base = game.symbol("wOTPartyMon1UnownForm")
        stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
        for i, (species, shiny, dv) in enumerate(mons):
            mon = game.symbol("wOTPartyMon1")[1] + i * stride
            assert game.mon_index(game.gb.memory[bank, mon]) == species
            assert game.gb.memory[bank, base + i * stride] == (SHINY_MASK if shiny else 0)
            assert game.gb.memory[bank, base + i * stride + 1] == dv


def test_shiny_ball_sets_the_bit(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wEnemyMonUnownForm", b"\x05")  # Unown F
        game.write("wEnemyMonDVs", b"\x12\x34")
        call_rom_routine(game, "ShinyBallMultiplier")
        assert game.read("wEnemyMonUnownForm") == bytes((SHINY_MASK | 5,))
        assert game.read("wEnemyMonDVs", 2) == b"\x12\x34"


@pytest.mark.parametrize("values, form", [((0, 0), SHINY_MASK), ((7,), 0)],
                         ids=["shiny", "normal"])
def test_pokepic_preroll_rolls_the_shiny_bit(town_state, values, form):
    with Game() as game:
        game.load_state(town_state)
        game.write("wScriptVar", bytes((game.mon_id(MAGIKARP),)))
        game.write("wBattleType", b"\x00")
        feed_battle_random(game, values + (0x12, 0x34))
        call_rom_routine(game, "PrerollWildPokepic")
        assert game.read("wPokepicWildSpecies", 2) == MAGIKARP.to_bytes(2, "little")
        assert game.read("wPokepicWildForm")[0] == form


def test_battle_tower_mons_are_shiny_about_one_in_256(town_state):
    with Game() as game:
        game.load_state(town_state)
        species = game.symbol("wPartyMon1Species")[1]
        trials, shiny = 4096, 0
        for _ in range(trials):
            call_rom_routine(game, "ExpandBattleTowerCompactMonToTemp", bc=0x0100, hl=species)
            form = game.read("wBT_OTTempMon1UnownForm")[0]
            assert form in (0, SHINY_MASK)
            shiny += form == SHINY_MASK
        # 16 expected; the bounds are far outside what 1/4096 or 1/16 give.
        assert 4 <= shiny <= 40, shiny


@pytest.mark.parametrize("values, form", [((0, 0), SHINY_MASK), ((9,), 0)],
                         ids=["shiny", "normal"])
def test_eggs_roll_their_own_shininess(town_state, values, form):
    with Game() as game:
        game.load_state(town_state)
        game.write("wDayCareLady", b"\x01")
        game.write("wDayCareMan", b"\x01")
        game.write("wBreedMon1Species", [MAGIKARP])
        game.write("wBreedMon2Species", [DITTO])
        # Neither parent is shiny: the base 8/4096 odds.
        game.write("wBreedMon1UnownForm", b"\x00")
        game.write("wBreedMon2UnownForm", b"\x00")
        game.write("wEggMonUnownForm", b"\x7f")
        feed_battle_random(game, values)
        call_rom_routine(game, "DayCare_InitBreeding")
        assert game.read("wDayCareMan")[0] & 1 << 5  # DAYCAREMAN_MONS_COMPATIBLE_F
        assert game.read("wEggMonUnownForm")[0] == form


EGG_SHINY_NUMERATOR = 8  # of 4096: a 1/16 gate, then a roll below this


def roll_egg(game, values):
    feed_battle_random(game, values)
    call_rom_routine(game, "RollEggShininess", bc=0x1234, de=0x5678, hl=0x9ABC)
    regs = game.gb.register_file
    assert (regs.B, regs.C, regs.D, regs.E, regs.HL) == (0x12, 0x34, 0x56, 0x78, 0x9ABC)
    return regs.A


@pytest.mark.parametrize("charm", [False, True], ids=["no-charm", "charm"])
@pytest.mark.parametrize("forms, shiny_parents", [
    ((0, 0), 0),
    ((25, 0), 0),  # an Unown letter isn't the shiny bit
    ((SHINY_MASK, 0), 1),
    ((0, SHINY_MASK | 5), 1),
    ((SHINY_MASK, SHINY_MASK), 2),
], ids=["none", "unown-letter", "parent1", "parent2", "both"])
def test_egg_odds_double_per_shiny_parent_and_charm(town_state, forms, shiny_parents, charm):
    """Eggs are 8/4096, doubled by each shiny parent (Ditto included) and by
    the Shiny Charm mod: 8, 16, 32 and 64/4096."""
    numerator = EGG_SHINY_NUMERATOR << (shiny_parents + charm)
    with Game() as game:
        game.load_state(town_state)
        give_shiny_charm(game, (OTHER, CHARM if charm else 0, 0))
        game.write("wBreedMon1Species", [MAGIKARP])
        game.write("wBreedMon2Species", [DITTO])
        game.write("wBreedMon1UnownForm", bytes((forms[0],)))
        game.write("wBreedMon2UnownForm", bytes((forms[1],)))
        # The 1/16 gate: only a first roll with a low nibble of 0 can pass.
        for gate in (1, 0x0F, 0x81):
            assert roll_egg(game, (gate, 0)) == 0
        for gate in (0, 0x10, 0xF0):
            assert roll_egg(game, (gate, 0)) == SHINY_MASK
        # Then a second roll below the numerator: numerator/256 of 1/16.
        assert roll_egg(game, (0, numerator - 1)) == SHINY_MASK
        assert roll_egg(game, (0, numerator)) == 0
        assert roll_egg(game, (0, 0xFF)) == 0


def test_egg_from_two_shiny_parents_uses_the_boosted_odds(town_state):
    """Through the Day-Care: 32/4096 with two shiny parents, so a second roll
    of 31 is shiny (it wasn't with the base 8/4096)."""
    with Game() as game:
        game.load_state(town_state)
        give_shiny_charm(game, (0, 0, 0))
        game.write("wDayCareLady", b"\x01")
        game.write("wDayCareMan", b"\x01")
        game.write("wBreedMon1Species", [MAGIKARP])
        game.write("wBreedMon2Species", [DITTO])
        game.write("wBreedMon1UnownForm", bytes((SHINY_MASK,)))
        game.write("wBreedMon2UnownForm", bytes((SHINY_MASK,)))
        game.write("wEggMonUnownForm", b"\x7f")
        feed_battle_random(game, (0, 31))
        call_rom_routine(game, "DayCare_InitBreeding")
        assert game.read("wDayCareMan")[0] & 1 << 5  # DAYCAREMAN_MONS_COMPATIBLE_F
        assert game.read("wEggMonUnownForm")[0] == SHINY_MASK


@pytest.mark.parametrize("parent", [MAGIKARP, GYARADOS], ids=["base", "evolved"])
def test_egg_is_the_mothers_base_species(town_state, parent):
    """Regression: every egg was species EGG_LEVEL (1) after the Nidoran
    check, which reloaded the species, was removed."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wDayCareLady", b"\x01")
        game.write("wDayCareMan", b"\x01")
        game.write("wBreedMon1Species", [parent])
        game.write("wBreedMon2Species", [DITTO])
        call_rom_routine(game, "DayCare_InitBreeding")
        assert game.read("wDayCareMan")[0] & 1 << 5  # DAYCAREMAN_MONS_COMPATIBLE_F
        assert game.read_species("wEggMonSpecies") == MAGIKARP
