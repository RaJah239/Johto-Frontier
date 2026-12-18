"""Hidden Power type storage (independent of DVs, all 17 non-Normal types)."""

import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine
from test_shiny import SHINY_MASK, feed_battle_random

MAGIKARP = 129
GYARADOS = 130
DITTO = 132

# Type constants (constants/type_constants.asm)
NORMAL = 0
FIGHTING = 1
FLYING = 2
POISON = 3
GROUND = 4
ROCK = 5
BIRD = 6
BUG = 7
GHOST = 8
STEEL = 9
CURSE_TYPE = 19
FIRE = 20
WATER = 21
GRASS = 22
ELECTRIC = 23
PSYCHIC_TYPE = 24
ICE = 25
DRAGON = 26
DARK = 27
FAIRY = 28
ICE2 = 29

VALID_HP_TYPES = (
    FIGHTING, FLYING, POISON, GROUND, ROCK, BUG, GHOST, STEEL,
    FIRE, WATER, GRASS, ELECTRIC, PSYCHIC_TYPE, ICE, DRAGON, DARK, FAIRY,
)
TYPE_MASK = 0x3F
SPECIAL = 0x80


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def test_generate_hidden_power_type_maps_all_17_non_normal_types(town_state):
    """GenerateHiddenPowerType maps rolls 0..16 to all 17 non-Normal types
    (including Fairy), rejects 17..31, and preserves bc/de/hl."""
    with Game() as game:
        game.load_state(town_state)
        seen = []
        for roll in range(17):
            # Prefix with a rejected roll (17..31) to exercise rejection sampling.
            feed_battle_random(game, (17 + (roll % 15), roll))
            call_rom_routine(
                game, "GenerateHiddenPowerType",
                bc=0x1234, de=0x5678, hl=0x9ABC,
            )
            regs = game.gb.register_file
            assert (regs.B, regs.C, regs.D, regs.E, regs.HL) == (
                0x12, 0x34, 0x56, 0x78, 0x9ABC
            )
            seen.append(regs.A)
        assert tuple(seen) == VALID_HP_TYPES
        for forbidden in (NORMAL, BIRD, CURSE_TYPE, ICE2):
            assert forbidden not in seen


@pytest.mark.parametrize("hp_type", [FIGHTING, ICE, DARK, FAIRY])
def test_get_hidden_power_type_reads_stored_byte_not_dvs(town_state, hp_type):
    """GetHiddenPowerTypeInB returns MON_HIDDEN_POWER regardless of DVs."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wCurPartyMon", b"\x00")
        game.write("wPartyMon1DVs", b"\x00\x00")
        game.write("wPartyMon1HiddenPowerType", bytes((hp_type,)))
        call_rom_routine(game, "GetHiddenPowerTypeInB")
        assert game.gb.register_file.B == hp_type
        # Changing DVs must not affect the returned type.
        game.write("wPartyMon1DVs", b"\xff\xff")
        call_rom_routine(game, "GetHiddenPowerTypeInB")
        assert game.gb.register_file.B == hp_type


@pytest.mark.parametrize("turn, hp_type", [(0, FAIRY), (1, ICE)])
def test_hidden_power_damage_uses_battle_struct_type(town_state, turn, hp_type):
    """HiddenPowerDamage sets the move type from wBattleMon/wEnemyMonHiddenPowerType,
    ignoring DVs (including Fairy)."""
    with Game() as game:
        game.load_state(town_state)
        game.gb.memory[game.symbol("hBattleTurn")[1]] = turn
        game.write("wBattleMonDVs", b"\x00\x00")
        game.write("wEnemyMonDVs", b"\x00\x00")
        game.write("wBattleMonHiddenPowerType", bytes((hp_type if turn == 0 else FIRE,)))
        game.write("wEnemyMonHiddenPowerType", bytes((hp_type if turn == 1 else GRASS,)))
        game.write("wPlayerMoveStructType", b"\x00")
        game.write("wEnemyMoveStructType", b"\x00")
        call_rom_routine(game, "HiddenPowerDamage")
        sym = "wPlayerMoveStructType" if turn == 0 else "wEnemyMoveStructType"
        assert game.read(sym)[0] == (hp_type | SPECIAL)


def test_trainer_traits_sets_hidden_power_and_shiny_per_mon(town_state):
    """TRAINERTYPE_TRAITS sets per-mon Hidden Power type (bits 0-5) and
    shininess (bit 7) independently, while 0 leaves random HP + non-shiny."""
    flags = 0x04 | 0x08 | 0x80  # NICKNAME | DVS | TRAITS
    mons = (
        (MAGIKARP, ICE, 0x12),
        (GYARADOS, SHINY_MASK | FAIRY, 0x34),
        (DITTO, SHINY_MASK, 0x56),
        (MAGIKARP, 0, 0x78),
    )
    data = b"".join(bytes((10, sp, traits, 0x50, dv, dv)) for sp, traits, dv in mons)
    with Game() as game:
        game.load_state(town_state)
        buf = game.symbol("wTilemap")[1]
        game.write("wTilemap", data + b"\xff")
        game.write("wOtherTrainerType", bytes((flags,)))
        game.write("wOTPartyCount", b"\x00\xff")
        call_rom_routine(game, "ReadTrainerPartyPieces", a=flags, de=buf)
        assert game.read("wOTPartyCount")[0] == len(mons)

        stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
        bank, hp_base = game.symbol("wOTPartyMon1HiddenPowerType")
        _, form_base = game.symbol("wOTPartyMon1UnownForm")
        _, dv_base = game.symbol("wOTPartyMon1DVs")

        for i, (sp, traits, dv) in enumerate(mons):
            hp = game.gb.memory[bank, hp_base + i * stride]
            form = game.gb.memory[bank, form_base + i * stride]
            got_dv = game.gb.memory[bank, dv_base + i * stride]
            assert got_dv == dv
            assert form == (SHINY_MASK if (traits & SHINY_MASK) else 0)
            if traits & TYPE_MASK:
                assert hp == (traits & TYPE_MASK)
            else:
                assert hp in VALID_HP_TYPES


def test_battle_tower_compact_mon_explicit_and_random_hp(town_state):
    """ExpandBattleTowerCompactMonToTemp uses the 7th byte when non-zero and
    rolls a valid non-Normal Hidden Power type when 0."""
    with Game() as game:
        game.load_state(town_state)
        buf = game.symbol("wTilemap")[1]
        # Compact bt_mon: species, item, 4 moves, hidden power type
        game.write("wTilemap", bytes((MAGIKARP, 0, 33, 0, 0, 0, FAIRY)))
        call_rom_routine(game, "ExpandBattleTowerCompactMonToTemp", bc=0x0100, hl=buf)
        assert game.read("wBT_OTTempMon1HiddenPowerType")[0] == FAIRY

        game.write("wTilemap", bytes((MAGIKARP, 0, 33, 0, 0, 0, 0)))
        call_rom_routine(game, "ExpandBattleTowerCompactMonToTemp", bc=0x0100, hl=buf)
        assert game.read("wBT_OTTempMon1HiddenPowerType")[0] in VALID_HP_TYPES


def test_pc_box_encode_decode_preserves_hidden_power(town_state):
    """EncodeBufferMon / DecodeBufferMon preserves MON_HIDDEN_POWER in-place."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wBufferMonSpecies", bytes((MAGIKARP,)))
        game.write("wBufferMonHiddenPowerType", bytes((FAIRY,)))
        game.write("wBufferMonUnownForm", bytes((SHINY_MASK | 3,)))
        game.write("wBufferMonDVs", b"\x12\x34")
        hp_off = game.symbol("wBufferMonHiddenPowerType")[1] - game.symbol("wBufferMon")[1]
        enc_bank, enc_base = game.symbol("wEncodedBufferMon")
        call_rom_routine(game, "EncodeBufferMon")
        assert game.gb.memory[enc_bank, enc_base + hp_off] == FAIRY
        call_rom_routine(game, "DecodeBufferMon")
        assert game.read("wBufferMonHiddenPowerType")[0] == FAIRY
        assert game.read("wBufferMonUnownForm")[0] == (SHINY_MASK | 3)
        assert game.read("wBufferMonDVs", 2) == b"\x12\x34"


@pytest.mark.parametrize(
    "hp_type, label",
    [
        (BUG, "_MoveInfoBox.half_damage"),
        (FIRE, "_MoveInfoBox.double_damage"),
        (ROCK, "_MoveInfoBox.quadruple_damage"),
        (GROUND, "_MoveInfoBox.zero_damage"),
    ],
)
def test_battle_menu_shows_hidden_power_effectiveness(town_state, hp_type, label):
    """_MoveInfoBox resolves Hidden Power's stored type before checking
    type/ability effectiveness (e.g. HP Bug vs Bug/Flying Yanma -> x1/2)."""
    HIDDEN_POWER = 96  # constants/move_constants.asm
    YANMA = 193
    with Game() as game:
        game.load_state(town_state)
        game.write("wMenuCursorY", b"\x01")
        game.write("wCurBattleMon", b"\x00")
        game.write("wPlayerDisableCount", b"\x00")
        game.write("wTextboxFlags", b"\x00")
        game.write("wBattleMonMoves", bytes((HIDDEN_POWER, 0, 0, 0)))
        game.write("wBattleMonPP", b"\x0f\x00\x00\x00")
        game.write("wBattleMonHiddenPowerType", bytes((hp_type,)))
        game.write("wEnemyMonSpecies", bytes((YANMA,)))
        game.write("wEnemyMonType1", bytes((BUG, FLYING)))
        game.write("wEnemyMonStatus", b"\x00")
        call_rom_routine(game, "_MoveInfoBox")
        # Effectiveness string is placed at hlcoord 8, 9 (row 9, col 8).
        tilemap = game.symbol("wTilemap")[1]
        got = bytes(game.gb.memory[0, tilemap + 9 * 20 + 8 : tilemap + 9 * 20 + 10])
        bank, addr = game.symbol(label)
        expected = bytes(game.gb.memory[bank, addr : addr + 2])
        assert got == expected
