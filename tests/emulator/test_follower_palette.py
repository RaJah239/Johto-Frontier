"""The party follower has an OBJ palette of its own, built from the species'
colours (normal or shiny) after a white."""

import re

import pytest

from harness import Game, ROOT
from opening import reach_town
from test_battle import call_rom_routine

USE_DAYTIME_PAL_F = 2
NUM_OVERWORLD_OBJ_PALETTES = 8
# Shininess is MON_SHINY_F of the Unown form byte before the DVs; the DVs
# (even the old shiny pattern, def 10 and spd/spc 15) don't decide it.
SHINY_MASK = 0x80
OLD_SHINY_DVS = bytes((0xAA, 0xFF))
NORMAL_DVS = bytes((0x55, 0x55))
DAY_WHITE = (27 << 0) | (31 << 5) | (27 << 10)
NO_COLOR_VARY = 1 << 6  # wOptions3
WEATHER_NONE = 0


def set_daytime_untinted(game):
    # The town's weather is rolled; a weather tint shifts every colour.
    game.write("wFieldWeather", bytes((WEATHER_NONE,)))
    flags = game.read("wPalFlags")[0] | 1 << USE_DAYTIME_PAL_F
    game.write("wPalFlags", bytes((flags,)))


def follower_pal_index():
    # PAL_OW_FOLLOWER follows every palette in sprite_data_constants.asm.
    text = (ROOT / "constants/sprite_data_constants.asm").read_text()
    return len(re.findall(r"^\s*ow_npc_pal_const\s", text, re.MULTILINE))


def species_colors(game, species, shiny):
    bank, address = game.symbol("PokemonPalettes")
    start = address + species * 8 + (4 if shiny else 0)
    data = bytes(game.gb.memory[bank, start:start + 4])
    return tuple(data[i] | data[i + 1] << 8 for i in (0, 2))


def load_follower(game, party_slot, dvs, form=0):
    """form: the Unown form byte (letter and shiny bit) written before dvs."""
    game.write("wSelectedFollower", bytes((party_slot,)))
    mon = game.symbol("wPartyMon1UnownForm")
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    start = mon[1] + stride * (party_slot - 1)
    game.gb.memory[mon[0], start:start + 3] = bytes((form,)) + dvs
    call_rom_routine(game, "LoadPartyFollower")
    species = game.read("wFollowerSpecies")[0]
    slot = game.read("wFollowerPalette")[0]
    loaded = game.read("wLoadedObjPal0", NUM_OVERWORLD_OBJ_PALETTES)
    pals = game.read("wOBPals1", 8 * 8)
    colors = None
    if slot < NUM_OVERWORLD_OBJ_PALETTES:
        raw = pals[slot * 8:slot * 8 + 8]
        colors = tuple(raw[i] | raw[i + 1] << 8 for i in range(0, 8, 2))
    return species, slot, loaded, colors


def test_follower_palette_is_built_from_species_colors():
    pal_index = follower_pal_index()
    with Game() as game:
        reach_town(game)
        game.tick(60)
        set_daytime_untinted(game)
        # Plain species colours: DV colour variation (test_color_variation) off.
        options = game.read("wOptions3")[0] | NO_COLOR_VARY
        game.write("wOptions3", bytes((options,)))
        seen = set()
        for party_slot in (1, 2, 3):
            for shiny, dvs, form in ((False, NORMAL_DVS, 0),
                                     (False, OLD_SHINY_DVS, 0),
                                     (True, NORMAL_DVS, SHINY_MASK)):
                species, slot, loaded, colors = load_follower(
                    game, party_slot, dvs, form)
                assert species, party_slot
                assert slot < NUM_OVERWORLD_OBJ_PALETTES, (party_slot, slot)
                assert loaded[slot] == pal_index, (party_slot, loaded)
                assert colors[1] == DAY_WHITE
                assert colors[2:] == species_colors(game, species, shiny)
                seen.add(colors[2:])
        # Different species and shininess give different colours.
        assert len(seen) > 3, seen


def test_follower_slot_has_poke_ball_colors_while_ball_is_shown():
    pal_index = follower_pal_index()
    with Game() as game:
        reach_town(game)
        game.tick(60)
        set_daytime_untinted(game)
        species, slot, _, species_pal = load_follower(game, 1, NORMAL_DVS)
        assert slot < NUM_OVERWORLD_OBJ_PALETTES

        def slot_colors():
            raw = game.read("wOBPals1", 8 * 8)[slot * 8:slot * 8 + 8]
            return tuple(raw[i] | raw[i + 1] << 8 for i in range(0, 8, 2))

        game.write("wFollowerBallTimer", b"\x0c")
        call_rom_routine(game, "RefreshFollowerPal")
        ball = slot_colors()
        assert ball[1] == DAY_WHITE
        assert ball[2] == 31 | 7 << 5 | 1 << 10  # day poke ball red
        assert ball != species_pal
        assert game.read("wLoadedObjPal0", 8)[slot] == pal_index

        game.write("wFollowerBallTimer", b"\x00")
        call_rom_routine(game, "RefreshFollowerPal")
        assert slot_colors() == species_pal


def test_follower_palette_uses_its_preferred_slot():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        _, slot, _, _ = load_follower(game, 1, NORMAL_DVS)
        assert slot == 6


SCAN_OBJECTS_FIRST_F = 1  # wPalFlags
PAL_OW_EMOTE_GRAY = 0x12


def test_loading_a_palette_marks_only_its_slot():
    """MarkUsedPal built the slot's bit with rla, after .LoadSlot left carry
    set (CopySpritePal returned with af and hl swapped, so it depended on the
    slot): the slot below was marked used too. With every slot then taken,
    the follower had none and hid (when a spawn's puff or a shaking patch of
    grass came in). Only the slot loaded is marked, whichever it is."""
    with Game() as game:
        reach_town(game)
        flags = game.read("wPalFlags")[0] & ~(1 << SCAN_OBJECTS_FIRST_F)
        for slot in range(1, NUM_OVERWORLD_OBJ_PALETTES):
            out = game.call("MarkUsedPal", A=PAL_OW_EMOTE_GRAY, writes={
                "wHeldObjectPals": bytes(((1 << slot) - 1,)),  # the slots below are free, but held
                "wPalFlags": bytes((flags,)),
                "wUsedObjectPals": bytes((0,)),
                "wLoadedObjPal0": bytes((0xFF,) * NUM_OVERWORLD_OBJ_PALETTES),
            })
            assert out["A"] == slot
            assert game.read("wLoadedObjPal0", NUM_OVERWORLD_OBJ_PALETTES)[slot] == PAL_OW_EMOTE_GRAY
            assert game.read("wUsedObjectPals")[0] == 1 << slot, slot


def test_copy_sprite_pal_preserves_registers():
    """CopySpritePal saved af, bc, hl and de, but popped them back in the
    wrong order: it returned hl's value in af and af's in hl."""
    with Game() as game:
        reach_town(game)
        dest = game.symbol("wOBPals1")[1] + 4 * 8
        out = game.call("CopySpritePal", A=0x5A, B=0x12, C=0x34, D=dest >> 8, E=dest & 0xFF, HL=0xC0DE,
                        writes={"wNeededPalIndex": bytes((PAL_OW_EMOTE_GRAY,))})
        assert (out["A"], out["B"], out["C"], out["HL"]) == (0x5A, 0x12, 0x34, 0xC0DE)


PAL_OW_COPY_BG_GREEN = 0x1B


def test_effects_leave_the_follower_its_slot():
    """An effect object (a spawn's puff or sparkle, a grass shake) takes a
    palette only if it's loaded or a slot nobody holds is free: with every
    other slot used, it took the follower's held slot and the follower hid."""
    with Game() as game:
        reach_town(game)
        loaded = bytes((0, 1, 2, 3, 4, 5, 0xFF, 7))  # slot 6 free (the follower's)

        def check(pal, used, held):
            return game.call("CheckFreeObjPal", A=pal, writes={
                "wUsedObjectPals": bytes((used,)), "wHeldObjectPals": bytes((held,)),
                "wLoadedObjPal0": loaded})["carry"]

        assert check(PAL_OW_COPY_BG_GREEN, 0xBF, 0x40)  # only the held slot is free
        assert not check(PAL_OW_COPY_BG_GREEN, 0xBF, 0x00)  # nobody holds it
        assert not check(PAL_OW_COPY_BG_GREEN, 0x3F, 0x40)  # slot 7 is free too
        assert not check(3, 0xBF, 0x40)  # already loaded: shared


PAL_OW_FOLLOWER = 0x21
PAL_OW_EMOTE_BLACK = 0x13
EMOTE_OBJECT = 0x80  # OBJECT_FLAGS1
NUM_OBJECT_STRUCTS = 13


@pytest.mark.parametrize("flags1, free_slot7, slot", [
    (EMOTE_OBJECT, False, 0),  # borrows the player's palette
    (EMOTE_OBJECT, True, 7),  # a free slot nobody holds
    (0, False, 6),  # a map object still comes before the follower
])
def test_effect_struct_borrows_the_players_palette(flags1, free_slot7, slot):
    """With every slot used but the follower's, a spawn's "!" (or the shadow
    of a ledge jump) took the follower's held slot: the follower turned black
    for a frame, then hid until a slot came free."""
    with Game() as game:
        reach_town(game)
        bank, base = game.symbol("wObjectStructs")
        length = game.symbol("wObject1Struct")[1] - base
        structs = bytearray(NUM_OBJECT_STRUCTS * length)
        struct = 3 * length
        structs[struct + 0x00] = 1  # OBJECT_SPRITE
        structs[struct + 0x04] = flags1  # OBJECT_FLAGS1
        structs[struct + 0x06] = 5  # OBJECT_PALETTE
        structs[struct + 0x21] = PAL_OW_EMOTE_BLACK  # OBJECT_PAL_INDEX
        flags = game.read("wPalFlags")[0] & ~(1 << SCAN_OBJECTS_FIRST_F)
        game.call("ScanObjectStructPals", writes={
            "wObjectStructs": bytes(structs),
            "wPalFlags": bytes((flags,)),
            "wUsedObjectPals": bytes((0x3F if free_slot7 else 0xBF,)),
            "wHeldObjectPals": bytes((0x40,)),  # the follower's
            "wLoadedObjPal0": bytes((0, 1, 2, 3, 4, 5, PAL_OW_FOLLOWER, 0xFF if free_slot7 else 7)),
        })
        assert game.gb.memory[bank, base + struct + 0x06] & 7 == slot
        follower_kept = game.read("wLoadedObjPal0", NUM_OVERWORLD_OBJ_PALETTES)[6] == PAL_OW_FOLLOWER
        assert follower_kept == (slot != 6)


PAL_OW_SPAWN_1 = PAL_OW_FOLLOWER + 1
DISABLE_DYN_PAL_F = 3  # wPalFlags
SCAN_SPAWNS_F = 4
SPAWN_PAL_PENDING_F = 5
WEATHER_PAL_SLOT_NONE = 0xFF


@pytest.mark.parametrize("loaded, slot", [
    ((0, 1, 2, PAL_OW_SPAWN_1, 4, 5, PAL_OW_SPAWN_1 + 2, 7), 6),  # the highest spawn's
    ((0, 1, 2, PAL_OW_SPAWN_1, 4, 5, 6, 7), 3),
    ((0, 1, 2, 3, 4, 5, 6, 0xFF), 0xFF),  # NPCs (and weather) only: hidden
])
def test_follower_takes_a_spawns_slot_when_none_is_free(loaded, slot):
    """With every OBJ slot used, the follower hid: wild spawns (up to three
    species, each with its own palette) took the slots, and kept them. It takes
    a spawn's slot instead, never an NPC's or the weather's."""
    with Game() as game:
        reach_town(game)
        load_follower(game, 1, NORMAL_DVS)  # (destroys the execution context)
        game.write("wPlayerState", b"\x00")
        game.write("wFollowerEmote", b"\x00")
        game.write("wUsedObjectPals", b"\xff")
        game.write("wLoadedObjPal0", bytes(loaded))
        call_rom_routine(game, "AllocateFollowerPalette")
        assert game.read("wFollowerPalette")[0] == slot
        after = game.read("wLoadedObjPal0", NUM_OVERWORLD_OBJ_PALETTES)
        if slot == 0xFF:
            assert after == bytes(loaded)
        else:
            assert after[slot] == PAL_OW_FOLLOWER
            assert after[:slot] + after[slot + 1:] == bytes(loaded[:slot] + loaded[slot + 1:])
            assert game.read("wUsedObjectPals")[0] == 0xFF
            assert game.read("wHeldObjectPals")[0] == 1 << slot


def test_spawns_load_after_the_follower():
    """A full scan with eight palettes for eight objects, three of them wild
    spawns, and the follower's not loaded: the follower takes the highest
    spawn's slot, and that spawn borrows the player's palette."""
    with Game() as game:
        reach_town(game)
        load_follower(game, 1, NORMAL_DVS)
        bank, base = game.symbol("wObjectStructs")
        length = game.symbol("wObject1Struct")[1] - base
        structs = bytearray(NUM_OBJECT_STRUCTS * length)
        pals = (0, 1, 2, 3, 4, PAL_OW_SPAWN_1, PAL_OW_SPAWN_1 + 1, PAL_OW_SPAWN_1 + 2)
        for i, pal in enumerate(pals):
            structs[i * length + 0x00] = 1  # OBJECT_SPRITE
            structs[i * length + 0x06] = i  # OBJECT_PALETTE: the slot it had
            structs[i * length + 0x21] = pal  # OBJECT_PAL_INDEX
        flags = game.read("wPalFlags")[0] & ~(1 << DISABLE_DYN_PAL_F | 1 << SCAN_SPAWNS_F | 1 << SPAWN_PAL_PENDING_F)

        game.write("wObjectStructs", bytes(structs))
        game.write("wPalFlags", bytes((flags,)))
        game.write("wPlayerState", b"\x00")
        game.write("wFollowerEmote", b"\x00")
        game.write("wWeatherPalSlot", bytes((WEATHER_PAL_SLOT_NONE,)))
        game.write("wLoadedObjPal0", bytes(pals))

        def scan():
            call_rom_routine(game, "CheckForUsedObjPals")
            return [game.gb.memory[bank, base + i * length + 0x06] & 7 for i in range(len(pals))]

        assert scan() == [0, 1, 2, 3, 4, 5, 6, 0]
        assert game.read("wFollowerPalette")[0] == 7
        assert game.read("wLoadedObjPal0", NUM_OVERWORLD_OBJ_PALETTES) == bytes(pals[:7] + (PAL_OW_FOLLOWER,))
        assert game.read("wPalFlags")[0] & (1 << SCAN_SPAWNS_F | 1 << SPAWN_PAL_PENDING_F) == 0
        # The next scan keeps it so.
        assert scan() == [0, 1, 2, 3, 4, 5, 6, 0]
        assert game.read("wFollowerPalette")[0] == 7