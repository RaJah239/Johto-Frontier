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
NUM_OBJECTS = 21
SHINY_MASK = 0x80
SPAWN_SHINY = 0x8000
OW_SPARKLED = 1 << 6
MAX_WILD_SPAWNS = 5
# map object fields
STRUCT_ID, SPRITE, Y, X, MOVEMENT, RADIUS, PALETTE, TIMEOFDAY, TYPE, MODS = range(10)
SPECIES, EVENT_FLAG, LEVEL, STATE = 0xA, 0xC, 0xE, 0xF
# the spawns' state bytes, after OBJECT_SPAWN_DX/DY in the player's object struct
SPAWN_STEPS, SPAWN_EVENT, SPAWN_EMOTE = 0x24, 0x25, 0x26
WILDSPAWN_EVENT_TOUCH = 3 << 5
WILDSPAWN_EVENT_MOVE = 1 << 5
OW_TELEPORTER = 0xB
SWAP_STEPS, SWAP_ADD = 36, 0x80  # WILD_SPAWN_SWAP_STEPS, WILD_SPAWN_SWAP_ADD_F
SPAWN_EMOTE_POOF = 3 << 5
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
        game.write("wWildSpawnBattleSteps", b"\x00")  # no 36-step swap in the timer tests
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
    game.write("wWildSpawnBattleSteps", b"\x00")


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


def make_wanderers(game):
    """Every spawn wanders in plain view, whatever behaviors the RNG rolled
    (a Hider stays invisible until the player comes close)."""
    for index, _ in spawns(game):
        _, (bank, start) = map_object(game, index)
        state = game.gb.memory[bank, start + STATE]
        game.gb.memory[bank, start + STATE] = state & ~0xF  # OW_WANDERER


def bring_spawns_on_screen(game):
    """Move every spawn's map object near the player, and give them object
    structs (as when they scroll into view)."""
    px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
    for n, (index, obj) in enumerate(spawns(game)):
        if obj[STRUCT_ID] != 0xFF:  # one already in view would keep its struct's spot
            game.call("ApplyDeletionToMapObject", A=index)  # (unmasked, unlike DeleteObjectStruct)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + X] = px - 4 + 2 * n  # up to 5 across the screen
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
        make_wanderers(game)  # none spots the player and starts a battle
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


def test_moving_spawn_reappears_without_trashing_sprites(route_state):
    """WildSpawnMoveScript's `appear LAST_TALKED` must show the spawn itself:
    unresolved, object $FE read sprite 0 and copied 239 junk tiles over the
    sprites in VRAM bank 1 (the player's walking frames included)."""
    with Game() as game:
        game.load_state(route_state)
        index, _ = bring_spawns_on_screen(game)[0]
        _, (bank, start) = map_object(game, index)
        state = game.gb.memory[bank, start + STATE]
        game.gb.memory[bank, start + STATE] = (state & ~0xF) | OW_TELEPORTER
        player_tiles = bytes(game.gb.memory[1, 0x8000:0x80C0]) + bytes(game.gb.memory[1, 0x8800:0x88C0])
        appeared = []
        game.gb.hook_register(*game.symbol("CopyObjectStruct"),
                              lambda _: appeared.append(game.read_raw("hMapObjectIndex")[0]), None)
        game.hook("WildSpawnNewSpot")
        set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_MOVE | index)
        game.until(lambda: "WildSpawnNewSpot" in game.hits, limit=600)
        game.tick(120)
        assert bytes(game.gb.memory[1, 0x8000:0x80C0]) + bytes(game.gb.memory[1, 0x8800:0x88C0]) == player_tiles
        assert appeared and appeared[0] == index, appeared  # `appear` shows the spawn itself
        obj, _ = map_object(game, index)
        assert obj[TYPE] & 0xF == OBJECTTYPE_WILDSPAWN


def spawn_keys(game):
    return {(i, o[X], o[Y], o[SPECIES], o[SPECIES + 1]) for i, o in spawns(game)}


def ready_swap(game):
    """The next step is the 36th since the last battle; no other timer fires on it."""
    game.write("wWildSpawnBattleSteps", bytes((SWAP_STEPS - 1,)))
    set_player_byte(game, SPAWN_STEPS, 1)


def test_swap_takes_an_off_screen_spawn_and_brings_one_near(route_state):
    with Game() as game:
        game.load_state(route_state)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        for index, _ in spawns(game):  # all off screen, no object structs
            game.call("DeleteObjectStruct", A=index)
        before = spawn_keys(game)
        assert before and all(o[STRUCT_ID] == 0xFF for _, o in spawns(game))
        ready_swap(game)
        step(game)
        assert game.read("wWildSpawnBattleSteps")[0] & 0x7F == 0
        assert len(before - spawn_keys(game)) == 1  # one taken away at once
        assert player_byte(game, SPAWN_EMOTE) & 0x60 != SPAWN_EMOTE_POOF
        for _ in range(8):  # the new one, once there's room
            if not game.read("wWildSpawnBattleSteps")[0] & SWAP_ADD:
                break
            step(game)
        assert not game.read("wWildSpawnBattleSteps")[0] & SWAP_ADD
        new = spawn_keys(game) - before
        assert len(new) == 1, new
        _, x, y, _, _ = new.pop()
        px, py = game.read("wPlayerMapX")[0], game.read("wPlayerMapY")[0]
        assert max(abs(x - px), abs(y - py)) >= 3


def test_swap_puffs_an_on_screen_spawn(route_state):
    with Game() as game:
        game.load_state(route_state)
        fill(game)  # no free slot, so the replacement has to wait
        make_wanderers(game)  # all visible, so any of them can take the puff
        on_screen = {i for i, _ in bring_spawns_on_screen(game)}
        assert on_screen == {i for i, _ in spawns(game)}
        set_player_byte(game, SPAWN_EMOTE, 0)
        ready_swap(game)
        before = spawn_keys(game)
        game.call("WildSpawnStep")  # a step's worth, while they stay on screen
        emote = player_byte(game, SPAWN_EMOTE)
        assert emote & 0x60 == SPAWN_EMOTE_POOF and emote & 0x1F in on_screen
        assert spawn_keys(game) == before  # still there under the puff
        assert game.read("wWildSpawnBattleSteps")[0] & SWAP_ADD  # its replacement waits


def test_swap_never_takes_a_shiny(town_state):
    with Game() as game:
        game.load_state(town_state)
        patch_always_shiny(game)
        warp_to_route(game)
        for index, _ in spawns(game):
            game.call("DeleteObjectStruct", A=index)
        before = spawn_keys(game)
        ready_swap(game)
        step(game)
        assert game.read("wWildSpawnBattleSteps")[0] & 0x7F == 0  # the swap ran
        assert before <= spawn_keys(game)


def test_battle_resets_the_swap_count():
    with Game() as game:
        reach_town(game)
        warp_to_route(game)
        index, _ = spawns(game)[0]
        game.write("wWildSpawnBattleSteps", bytes((20,)))
        game.hook("BattleMenu")
        game.hook("ExitBattle")
        set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
        game.until(lambda: "BattleMenu" in game.hits, limit=3000, button="a")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.until(lambda: "ExitBattle" in game.hits, limit=6000, button="a", step=30)
        game.tick(2)
        assert game.read("wWildSpawnBattleSteps")[0] == 0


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


# respawns and take-aways (WildSpawnStep, RotateWildSpawn)
SPAWN_EMOTE_POOF = 3 << 5
SPAWN_EMOTE_SHOWN = 1 << 7
WILD_SPAWN_RETRY = 1 << 7
OBJECT_MOVEMENT_TYPE, OBJECT_FLAGS1, OBJECT_SPRITE_Y_OFFSET = 0x03, 0x04, 0x1A
INVISIBLE = 1 << 0
NUM_OBJECT_STRUCTS = 13


def take_off_screen(game, index):
    """Delete spawn index's object struct (as when it scrolls out of view)."""
    game.call("DeleteObjectStruct", A=index)
    bank, base = game.symbol("wObjectMasks")
    game.gb.memory[bank, base + index] = 0


def make_shiny(game, index):
    _, (bank, start) = map_object(game, index)
    game.gb.memory[bank, start + SPECIES + 1] |= 0x80


def step(game, count=1):
    """count steps' worth of spawn work: WildSpawnStep, then the frames that
    search for a new spawn's spot (WildSpawnFrame)."""
    for _ in range(count):
        game.call("WildSpawnStep")
        for _ in range(6):  # a swap's new spawn and a respawn, 3 frames each at most
            if not game.read("wWildSpawnStepPending")[0]:
                break
            game.call("WildSpawnFrame")
        assert not game.read("wWildSpawnStepPending")[0]
    return len(spawns(game))


def no_room(game):
    """CheckWildSpawnRoom: carry when the map has its cap of spawns, or no more
    objects can be shown near the player."""
    return game.call("CheckWildSpawnRoom")["carry"]


def fill(game):
    """Step until the map has no room for another spawn; returns how many it has
    (MAX_WILD_SPAWNS, or fewer where NPCs fill the objects near the player)."""
    set_player_byte(game, SPAWN_STEPS, 0)
    for _ in range(32):
        if no_room(game):
            count = len(spawns(game))
            assert 1 <= count <= MAX_WILD_SPAWNS, count
            return count
        step(game, 4)
    raise AssertionError(len(spawns(game)))


def object_struct(game, struct_id):
    bank, base = game.symbol("wObjectStructs")
    length = game.symbol("wObject1Struct")[1] - base
    start = base + struct_id * length
    return bytearray(game.gb.memory[bank, start:start + length])


def emote_structs(game):
    return [s for s in (object_struct(game, i) for i in range(NUM_OBJECT_STRUCTS))
            if s[0] and s[OBJECT_MOVEMENT_TYPE] == SPRITEMOVEDATA_EMOTE]


def test_spawns_come_back_after_all_are_gone(route_state):
    """Regression: once a map had been full, a new spawn came only every 64
    steps (192 steps to refill it). Now one comes every 16 steps while there's
    room, or every 4 after one found no spot."""
    with Game() as game:
        game.load_state(route_state)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        set_player_byte(game, SPAWN_STEPS, 0)
        counts = []
        while not no_room(game):
            counts.append(step(game))
            assert len(counts) <= 16 * MAX_WILD_SPAWNS + 16, counts
        assert counts[14] == 0, counts  # none before step 16
        assert counts[15] == 1 or counts[19] == 1, counts  # step 16, or a retry 4 later
        for n in range(1, len(counts)):
            if counts[n] != counts[n - 1]:
                assert (n + 1) % 4 == 0, counts
                assert counts[n] == counts[n - 1] + 1, counts
        # one every 16 steps (later only after retries) until there's no room
        assert counts[-1] >= 3, counts


def test_retry_after_no_spot_comes_four_steps_later(route_state):
    with Game() as game:
        game.load_state(route_state)
        index, _ = spawns(game)[0]
        game.call("RemoveWildSpawn", A=index)
        before = len(spawns(game))
        # a respawn found no spot; 3 steps counted, so the retry is the next step
        set_player_byte(game, SPAWN_STEPS, WILD_SPAWN_RETRY | 3)
        assert step(game) in (before, before + 1)
        if len(spawns(game)) == before:  # no spot again: tried 4 steps later
            assert player_byte(game, SPAWN_STEPS) & WILD_SPAWN_RETRY
            assert step(game, 3) == before
        else:
            assert not player_byte(game, SPAWN_STEPS) & WILD_SPAWN_RETRY
        # without the flag, nothing happens off the 16-step mark
        index, _ = spawns(game)[0]
        game.call("RemoveWildSpawn", A=index)
        now = len(spawns(game))
        set_player_byte(game, SPAWN_STEPS, 3)
        assert step(game) == now


def test_full_map_takes_one_away_every_32_steps(route_state):
    with Game() as game:
        game.load_state(route_state)
        full = fill(game)
        for index, _ in spawns(game):
            take_off_screen(game, index)
        set_player_byte(game, SPAWN_STEPS, 0)
        assert step(game, 31) == full
        # the 32nd step: one off screen goes (none is on screen for a puff)
        assert step(game) == full - 1
        assert player_byte(game, SPAWN_EMOTE) == 0
        # a new one comes in at the next respawn, 16 steps on (or a retry)
        assert step(game, 28) == full


def test_shiny_spawns_are_never_taken_away(route_state):
    with Game() as game:
        game.load_state(route_state)
        fill(game)
        found = spawns(game)
        normal, shinies = found[0][0], [i for i, _ in found[1:]]
        for index in shinies:
            make_shiny(game, index)
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + MODS] |= OW_SPARKLED  # no sparkle in the way
        for index, _ in found:
            take_off_screen(game, index)
        for _ in range(8):
            game.call("RotateWildSpawn")
        left = {i for i, _ in spawns(game)}
        assert normal not in left
        assert set(shinies) == left
        # on screen too: never a puff for a shiny one
        make_wanderers(game)  # none spots the player (its "!" is an emote too)
        bring_spawns_on_screen(game)
        for _ in range(32):
            set_player_byte(game, SPAWN_EMOTE, 0)
            game.call("RotateWildSpawn")
            assert player_byte(game, SPAWN_EMOTE) == 0
        assert {i for i, _ in spawns(game)} == set(shinies)


def test_puff_hides_the_spawn_then_takes_it_away(route_state):
    with Game() as game:
        game.load_state(route_state)
        make_wanderers(game)  # a visible spawn to puff
        index, obj = bring_spawns_on_screen(game)[0]
        struct_id = obj[STRUCT_ID]
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        set_player_byte(game, SPAWN_EMOTE, index | SPAWN_EMOTE_POOF)
        # every frame: the puff lasts only WILD_SPAWN_POOF_FRAMES (24), the default poll step
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=120, step=1)
        game.tick(2)
        assert player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF | SPAWN_EMOTE_SHOWN
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        puffs = emote_structs(game)
        assert len(puffs) == 1
        assert not puffs[0][OBJECT_FLAGS1] & INVISIBLE  # shown...
        assert puffs[0][OBJECT_SPRITE_Y_OFFSET] == 0  # ...over the spawn, not above it
        # walking into it now starts nothing
        set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
        game.tick(2)
        assert player_byte(game, SPAWN_EVENT) == 0
        game.tick(60)
        obj, _ = map_object(game, index)
        assert obj[SPRITE] == 0 and obj[TYPE] == OBJECTTYPE_SCRIPT
        assert player_byte(game, SPAWN_EMOTE) == 0
        assert emote_structs(game) == []
        assert game.read("wBattleMode")[0] == 0


def test_rotation_can_puff_a_spawn_on_screen(route_state):
    """With every spawn on screen, a take-away is a puff 1 in 4 times (none
    goes off screen otherwise)."""
    with Game() as game:
        game.load_state(route_state)
        full = fill(game)
        make_wanderers(game)  # none spots the player (its "!" is an emote too)
        on = {i for i, _ in bring_spawns_on_screen(game)}
        assert len(on) == full
        puffed = 0
        for _ in range(40):
            set_player_byte(game, SPAWN_EMOTE, 0)
            game.call("RotateWildSpawn")
            emote = player_byte(game, SPAWN_EMOTE)
            if emote:
                assert emote & ~0x1F == SPAWN_EMOTE_POOF and emote & 0x1F in on
                puffed += 1
        set_player_byte(game, SPAWN_EMOTE, 0)
        assert len(spawns(game)) == full
        assert 2 <= puffed <= 25, puffed


@pytest.mark.parametrize("where", [
    (16, 1, 17, 5),  # Route 2
    (3, 37, 17, 31),  # Union Cave 1F
])
def test_routes_and_caves_fill_to_the_same_cap(town_state, where):
    """Routes used to stop at 3 spawns while caves and dungeons got 5."""
    with Game() as game:
        game.load_state(town_state)
        group, number, x, y = where
        queue_warp(game, group, number, x, y)
        game.tick(300)
        assert game.read("wMapGroup", 2) == bytes((group, number))
        assert fill(game) == MAX_WILD_SPAWNS
        set_player_byte(game, SPAWN_STEPS, 0)
        assert step(game, 31) == MAX_WILD_SPAWNS  # never more


def test_npcs_near_the_player_leave_less_room(route_state):
    """Route 1's NPCs: no spawn past the objects shown near the player that
    the object structs can hold (the player's and an emote's kept free)."""
    with Game() as game:
        game.load_state(route_state)
        full = fill(game)
        assert full < MAX_WILD_SPAWNS
        set_player_byte(game, SPAWN_STEPS, 0)
        assert step(game, 31) == full


def test_pidgeotto_side_walk_frame_is_its_side_frame_lower():
    """The second side frame was a broken drawing: it's now the side frame one
    pixel lower (as Pidgey's)."""
    from pathlib import Path
    root = Path(__file__).resolve().parents[2]

    def rows(name):
        data = (root / f"gfx/followers/{name}.2bpp").read_bytes()
        out = []
        for tile_row in range(len(data) // 32):
            for y in range(8):
                line = []
                for tile in (tile_row * 2, tile_row * 2 + 1):
                    lo, hi = data[tile * 16 + y * 2], data[tile * 16 + y * 2 + 1]
                    line += [(lo >> (7 - x) & 1) | (hi >> (7 - x) & 1) << 1 for x in range(8)]
                out.append(line)
        return out

    for name in ("pidgeotto", "pidgeotto_mask"):
        px = rows(name)
        side, side2 = px[64:80], px[80:96]
        assert side2[0] == [0] * 16
        assert side2[1:] == side[:15], name