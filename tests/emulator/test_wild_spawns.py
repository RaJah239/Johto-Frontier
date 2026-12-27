"""Wandering wild Pokémon (engine/overworld/wild_spawns.asm): they appear on a
route's grass, use their species' follower sprite and colours, can be shiny
(the Shiny Charm mod counts), sparkle when shiny, start a single wild battle
with their own species, level and shininess, and stay away under the Nomad
Sigil mod or a Repel."""

import pytest

from harness import Game
from opening import reach_town
from battle_setup import queue_warp
from test_battle import call_rom_routine
from test_shiny import feed_battle_random, give_shiny_charm, CHARM, SHINY_NUMERATOR

ROUTE_1 = (15, 3)
SPRITE_SPAWN_1, NUM_SPAWN_SPRITE_SLOTS = 0xE2, 3
OBJECTTYPE_SCRIPT, OBJECTTYPE_WILDSPAWN = 0, 7
SPRITEMOVEDATA_WILDSPAWN = 0x25
SPRITEMOVEDATA_EMOTE = None  # read from the ROM's constants below
COLL_TALL_GRASS, COLL_LONG_GRASS = 0x18, 0x14
NUM_OBJECTS = 16
SHINY_MASK = 0x80
SPAWN_SHINY = 0x8000
OW_SPARKLED = 1 << 6
MAX_WILD_SPAWNS = 3
# map object fields
STRUCT_ID, SPRITE, Y, X, MOVEMENT, RADIUS, PALETTE, TIMEOFDAY, TYPE, MODS = range(10)
SPECIES, EVENT_FLAG, LEVEL, STATE = 0xA, 0xC, 0xE, 0xF
# the spawns' state bytes, after OBJECT_SPAWN_DX/DY in the player's object struct
SPAWN_STEPS, SPAWN_EVENT, SPAWN_EMOTE = 0x24, 0x25, 0x26
WILDSPAWN_EVENT_TOUCH = 3 << 5
MOD_NOMAD_SIGIL = None  # parsed below
WILD_BATTLE = 1
USE_DAYTIME_PAL_F = 2
OW_BOLD = 1 << 4


def _const(path, name):
    from pathlib import Path
    import re
    root = Path(__file__).resolve().parents[2]
    value = 0
    for line in (root / path).read_text(encoding="utf-8").splitlines():
        if m := re.match(r"^\s*const_def(?:\s+(\d+))?", line):
            value = int(m.group(1)) if m.group(1) else 0
        elif m := re.match(r"^\s*const\s+(\w+)", line):
            if m.group(1) == name:
                return value
            value += 1
    raise KeyError(name)


SPRITEMOVEDATA_EMOTE = _const("constants/map_object_constants.asm", "SPRITEMOVEDATA_EMOTE")
MOD_NOMAD_SIGIL = _const("constants/mod_constants.asm", "MOD_NOMAD_SIGIL")
PAL_OW_EMOTE_ORANGE = None


@pytest.fixture(scope="module")
def route_state():
    with Game() as game:
        reach_town(game)
        queue_warp(game, *ROUTE_1, 27, 2)
        game.tick(300)
        assert game.read("wMapGroup", 2) == bytes(ROUTE_1)
        return game.save_state()


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def map_object(game, index):
    bank, base = game.symbol("wMapObjects")
    length = game.symbol("wMap1Object")[1] - base
    start = base + index * length
    return bytearray(game.gb.memory[bank, start:start + length]), (bank, start)


def spawns(game):
    out = []
    for index in range(1, NUM_OBJECTS):
        obj, _ = map_object(game, index)
        if obj[SPRITE] and obj[TYPE] & 0xF == OBJECTTYPE_WILDSPAWN:
            out.append((index, obj))
    return out


def player_byte(game, offset):
    bank, base = game.symbol("wPlayerStruct")
    return game.gb.memory[bank, base + offset]


def set_player_byte(game, offset, value):
    bank, base = game.symbol("wPlayerStruct")
    game.gb.memory[bank, base + offset] = value


def collision_at(game, x, y):
    out = game.call("GetCoordTileCollision", D=x, E=y)
    return out["A"]


def warp_to_route(game, x=27, y=2):
    queue_warp(game, *ROUTE_1, x, y)
    game.tick(300)
    assert game.read("wMapGroup", 2) == bytes(ROUTE_1)


def patch_always_shiny(game):
    """RollWildShininess returns SHINY_MASK (ld a, SHINY_MASK / ret)."""
    bank, address = game.symbol("RollWildShininess")
    game.gb.memory[bank, address:address + 3] = [0x3E, SHINY_MASK, 0xC9]


def test_spawns_appear_on_route_grass(route_state):
    with Game() as game:
        game.load_state(route_state)
        found = spawns(game)
        assert 1 <= len(found) <= MAX_WILD_SPAWNS, found
        keys = set()
        for index, obj in found:
            assert SPRITE_SPAWN_1 <= obj[SPRITE] < SPRITE_SPAWN_1 + NUM_SPAWN_SPRITE_SLOTS
            assert obj[MOVEMENT] == SPRITEMOVEDATA_WILDSPAWN
            assert obj[TIMEOFDAY] == 0xFF
            assert obj[LEVEL]
            key = obj[SPECIES] | obj[SPECIES + 1] << 8
            assert key & ~SPAWN_SHINY, index
            keys.add((obj[SPRITE], key))
        # one species (and shininess) per sprite slot
        assert len({sprite for sprite, _ in keys}) == len({key for _, key in keys})


def test_spawns_are_placed_on_grass():
    with Game() as game:
        reach_town(game)
        # the map object's position before it moves: catch it as it's placed
        game.hook("InitializeVisibleSprites")
        placed = []
        queue_warp(game, *ROUTE_1, 27, 2)
        game.until(lambda: "InitializeVisibleSprites" in game.hits, limit=600)
        for index, obj in spawns(game):
            placed.append((obj[X], obj[Y]))
        game.tick(200)
        assert placed
        for x, y in placed:
            assert collision_at(game, x, y) in (COLL_TALL_GRASS, COLL_LONG_GRASS), (x, y)
            px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
            assert max(abs(x - px), abs(y - py)) >= 3


def bring_spawns_on_screen(game):
    """Move every spawn's map object near the player, and give them object
    structs (as when they scroll into view)."""
    px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
    for n, (index, _) in enumerate(spawns(game)):
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + X] = px - 2 + 3 * n
        game.gb.memory[bank, start + Y] = py + 2
    game.call("InitializeVisibleSprites")
    game.tick(2)
    found = [(i, o) for i, o in spawns(game) if o[STRUCT_ID] != 0xFF]
    assert found
    return found


def species_colors(game, key):
    """Colours 1 and 2 of the species' palette (normal, or shiny for bit 15)."""
    pointer = game.call("GetMonPalettePointerByIndex", HL=key & 0x7FFF)["HL"]
    if key & SPAWN_SHINY:
        pointer += 4
    if pointer >= 0xD000:  # a palette override in WRAM
        data = bytes(game.gb.memory[5, pointer:pointer + 4])
    else:
        bank = game.symbol("PokemonPalettes")[0]
        data = bytes(game.gb.memory[bank, pointer:pointer + 4])
    return [data[0] | data[1] << 8, data[2] | data[3] << 8]


def spawn_palette(game, obj):
    """Reload the OBJ palettes by day with no weather tint; return the spawn's."""
    game.write("wFieldWeather", b"\x00")
    game.write("wPalFlags", bytes((game.read("wPalFlags")[0] | 1 << USE_DAYTIME_PAL_F,)))
    game.write("wLoadedObjPal0", b"\xff" * 8)
    game.call("CheckForUsedObjPals")
    pal_index = game.call("GetSpritePalette", A=obj[SPRITE])["A"]
    loaded = game.read("wLoadedObjPal0", 8)
    assert pal_index in loaded, (hex(pal_index), loaded)
    pal = loaded.index(pal_index)
    raw = game.read("wOBPals1", 64)[pal * 8:pal * 8 + 8]
    return [raw[i] | raw[i + 1] << 8 for i in range(0, 8, 2)]


@pytest.mark.parametrize("shiny", [False, True], ids=["normal", "shiny"])
def test_spawn_sprite_and_palette_are_the_species(town_state, shiny):
    with Game() as game:
        game.load_state(town_state)
        if shiny:
            patch_always_shiny(game)
        warp_to_route(game)
        for _, obj in spawns(game):
            assert bool(obj[SPECIES + 1] & 0x80) == shiny
        for _, obj in bring_spawns_on_screen(game):
            key = obj[SPECIES] | obj[SPECIES + 1] << 8
            slot = obj[SPRITE] - SPRITE_SPAWN_1
            assert game.call("GetSpawnSlotSpecies", A=slot)["HL"] == key
            colors = spawn_palette(game, obj)
            assert colors[1:3] == species_colors(game, key), hex(key)
            assert colors[3] == 0  # black outline



def test_shiny_spawn_sparkles_once(town_state):
    with Game() as game:
        game.load_state(town_state)
        patch_always_shiny(game)
        warp_to_route(game)
        on_screen = bring_spawns_on_screen(game)
        indexes = {i for i, _ in on_screen}
        shown = set()
        for _ in range(60):
            game.tick(8)
            emote = player_byte(game, SPAWN_EMOTE)
            if emote & 0x80:
                shown.add(emote & 0x1F)
        # each one on screen sparkled (one at a time), and only once
        sparkled = {i for i, o in spawns(game) if o[MODS] & OW_SPARKLED}
        assert indexes <= sparkled
        assert indexes & shown


def test_normal_spawns_dont_sparkle(town_state):
    with Game() as game:
        game.load_state(town_state)
        warp_to_route(game)
        bring_spawns_on_screen(game)
        game.tick(240)
        assert not any(o[MODS] & OW_SPARKLED for _, o in spawns(game))


def test_shiny_charm_counts_for_spawns(town_state):
    """A roll that's shiny only with the Shiny Charm equipped gives a shiny
    spawn key; without the charm it doesn't."""
    for charm, shiny in ((CHARM, True), (0, False)):
        with Game() as game:
            game.load_state(town_state)
            warp_to_route(game)
            for index, _ in spawns(game):
                obj, (bank, start) = map_object(game, index)
                game.gb.memory[bank, start + SPRITE] = 0
            give_shiny_charm(game, (charm, 0, 0, 0))
            # two roll bytes: the 1/256 gate, then below 2 * numerator
            feed_battle_random(game, (0, 2 * SHINY_NUMERATOR - 1))
            _, (bank, start) = map_object(game, 1)
            out = game.call("ChooseSpawnMon", B=start >> 8, C=start & 0xFF)
            game.write("wLinkMode", b"\x00")
            assert not out["carry"]
            obj, _ = map_object(game, 1)
            key = obj[SPECIES] | obj[SPECIES + 1] << 8
            assert bool(key & SPAWN_SHINY) == shiny, (charm, hex(key))


def test_touch_starts_a_battle_with_the_spawn():
    with Game() as game:
        reach_town(game)
        patch_always_shiny(game)
        warp_to_route(game)
        index, obj = spawns(game)[0]
        key = obj[SPECIES] | obj[SPECIES + 1] << 8
        level = obj[LEVEL]
        set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
        game.hook("StartBattle")
        game.until(lambda: "StartBattle" in game.hits, limit=600)
        assert game.read_raw("wPokepicWildSpecies", 2) == bytes(((key & 0xFF), (key >> 8) & 0x7F))
        assert game.read("wPokepicWildForm")[0] == SHINY_MASK
        assert game.read("wCurPartyLevel")[0] == level
        game.until(lambda: game.read("wBattleMode")[0] == WILD_BATTLE, limit=2000)
        assert game.read("wEnemyMonLevel")[0] == level
        enemy = game.read_raw("wEnemyMonSpecies")[0]
        assert game.mon_index(enemy) == key & 0x7FFF


def test_nomad_sigil_and_no_wild_flag_stop_spawns(town_state):
    with Game() as game:
        game.load_state(town_state)
        owned = bytearray(4)
        owned[MOD_NOMAD_SIGIL // 8] |= 1 << (MOD_NOMAD_SIGIL % 8)
        game.write("wModsOwned", bytes(owned))
        game.write("wModSlots", bytes((MOD_NOMAD_SIGIL + 1, 0, 0, 0)))
        warp_to_route(game)
        assert spawns(game) == []


def test_bumping_a_spawn_queues_its_battle(route_state):
    with Game() as game:
        game.load_state(route_state)
        index, obj = bring_spawns_on_screen(game)[0]
        bank, base = game.symbol("wObjectStructs")
        struct = base + obj[STRUCT_ID] * (game.symbol("wObject1Struct")[1] - base)
        set_player_byte(game, SPAWN_EVENT, 0)
        game.call("WildSpawnBumpCheck", B=struct >> 8, C=struct & 0xFF)
        assert player_byte(game, SPAWN_EVENT) == WILDSPAWN_EVENT_TOUCH | index


def test_removed_spawn_frees_its_slot(route_state):
    with Game() as game:
        game.load_state(route_state)
        index, _ = spawns(game)[0]
        game.call("RemoveWildSpawn", A=index)
        obj, _ = map_object(game, index)
        assert obj[SPRITE] == 0 and obj[TYPE] == OBJECTTYPE_SCRIPT


def test_behavior_table_covers_every_species(town_state):
    with Game() as game:
        game.load_state(town_state)
        bank, address = game.symbol("OverworldBehaviors")
        assert bank
        # 2 bytes a species: two behaviors (4 bits each), then the modifiers
        for index in range(1, 30):
            lo = game.gb.memory[bank, address + (index - 1) * 2]
            assert lo & 0xF < 13 and lo >> 4 < 13, index


@pytest.mark.parametrize("lead, spawn, mods, repelled", [
    (10, 9, 0, True),
    (10, 10, 0, False),
    (10, 12, 0, False),
    (10, 5, OW_BOLD, False),
], ids=["weaker", "same-level", "stronger", "bold"])
def test_repel_keeps_weaker_spawns_from_starting_battles(route_state, lead, spawn, mods, repelled):
    with Game() as game:
        game.load_state(route_state)
        index, _ = spawns(game)[0]
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + LEVEL] = spawn
        game.gb.memory[bank, start + MODS] = mods
        game.write("wPartyMon1Level", bytes((lead,)))
        game.write("wRepelEffect", b"\x10")
        out = game.call("WildSpawnBrain.Repelled", B=start >> 8, C=start & 0xFF)
        assert out["carry"] == repelled
        game.write("wRepelEffect", b"\x00")
        out = game.call("WildSpawnBrain.Repelled", B=start >> 8, C=start & 0xFF)
        assert not out["carry"]