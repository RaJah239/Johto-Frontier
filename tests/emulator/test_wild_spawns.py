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
RESET_Y, SPAWN_EVENT, SPAWN_EMOTE = 0x24, 0x25, 0x26  # RESET_Y: wWildSpawnResetY
WILDSPAWN_EVENT_TOUCH = 3 << 5
WILDSPAWN_EVENT_MOVE = 1 << 5
OW_HIDER, OW_TELEPORTER = 0xA, 0xB
RESET_X_STEPS, RESET_Y_STEPS = 15, 14  # WILD_SPAWN_RESET_X, WILD_SPAWN_RESET_Y
OW_RESET = 1 << 7  # OW_RESET_F
OW_TIMID = 1 << 5
PENDING_RESET, PENDING_RESPAWN = 1 << 1, 1 << 2  # WILD_SPAWN_PENDING_*_F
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


def warp_to_route(game, x=40, y=6):
    """By default, among Route 1's grass: spawns are placed only within
    SPAWN_AREA_SIZE / 2 steps of the player."""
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
            assert obj[TIMEOFDAY] & 0xF == 0xF  # always shown (ANYTIME)...
            assert obj[TIMEOFDAY] >> 4  # ...with ticks left (it ages while the player stands)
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


def keep_spawns_harmless(game):
    """Every spawn, and every new one, wanders and is Timid: none spots the
    player or walks into it to start a battle, whatever the RNG rolls."""
    make_wanderers(game)
    for index, _ in spawns(game):
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + MODS] |= OW_TIMID

    def wanderer(_):
        # SetSpawnBehavior.awake: e = the behavior, d = the modifiers
        rf = game.gb.register_file
        rf.E = 0  # OW_WANDERER
        rf.D |= OW_TIMID
    game.gb.hook_register(*game.symbol("SetSpawnBehavior.awake"), wanderer, None)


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


MOD_FRENZY_MUSK = _const("constants/mod_constants.asm", "MOD_FRENZY_MUSK")
FRENZY_MUSK_SLOTS = bytes((0, MOD_FRENZY_MUSK + 1, 0, 0))
OW_SKITTISH, OW_AGGRESSIVE, OW_SLEEPY, OW_HIT_AND_RUN = 1, 2, 3, 9
MORN_F, NITE_F = 0, 2


@pytest.mark.parametrize("time, plain", [(MORN_F, {OW_SLEEPY}), (NITE_F, {OW_SKITTISH, OW_HIT_AND_RUN})],
                         ids=["asleep", "awake"])
def test_frenzy_musk_makes_every_new_spawn_aggressive(route_state, time, plain):
    """Zubat: skittish or hit and run, and nocturnal (sleepy by day). With the
    Frenzy Musk it's aggressive, whatever the time."""
    from harness import SPECIES as SPECIES_INDEXES
    zubat = SPECIES_INDEXES["ZUBAT"].to_bytes(2, "little")
    with Game() as game:
        game.load_state(route_state)
        (index, _), *_ = spawns(game)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + SPECIES:start + SPECIES + 2] = list(zubat)

        def behaviors(slots):
            seen = set()
            for _ in range(24):
                game.call("SetSpawnBehavior", B=start >> 8, C=start & 0xFF,
                          writes={"wModSlots": slots, "wTimeOfDay": bytes((time,))})
                seen.add(map_object(game, index)[0][STATE] & 0xF)
            return seen

        assert behaviors(bytes(4)) == plain
        assert behaviors(FRENZY_MUSK_SLOTS) == {OW_AGGRESSIVE}


def test_frenzy_musk_spawns_are_all_aggressive_on_map_entry(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wModsOwned", (1 << MOD_FRENZY_MUSK).to_bytes(4, "little"))
        game.write("wModSlots", FRENZY_MUSK_SLOTS)
        warp_to_route(game)
        found = spawns(game)
        assert found
        assert {obj[STATE] & 0xF for _, obj in found} == {OW_AGGRESSIVE}


def test_repel_stops_spawns_on_map_entry(town_state):
    """A party higher than all of Route 1's Pokémon: none comes in."""
    with Game() as game:
        game.load_state(town_state)
        repel_on(game)
        warp_to_route(game)
        assert spawns(game) == []


def test_repel_takes_spawns_away_until_it_wears_off(route_state):
    """With a party higher than all of Route 1's Pokémon, a Repel keeps spawns
    away: the shown ones go (but the shiny ones) and none comes in until it
    wears off."""
    with Game() as game:
        game.load_state(route_state)
        found = spawns(game)
        assert len(found) >= 2
        for index, _ in found:
            take_off_screen(game, index)
        set_idle(game, 0)  # no tick of the game's own meanwhile
        shiny = found[0][0]
        make_shiny(game, shiny)
        spot = reset_spot(game)
        repel_on(game)
        step(game)
        assert [i for i, _ in spawns(game)] == [shiny]
        assert reset_spot(game) == spot  # not a reset: the count goes on
        assert step(game, 8) == 1  # none comes in
        game.write("wRepelEffect", b"\x00")
        assert step(game, 4) > 1  # worn off: they come back


EGG_ID = 0xFE  # EGG, in wPartySpecies
EGG = "egg"


def set_party(game, levels):
    """A party with these levels, each the first Pokémon's species: an entry
    (EGG, level) is an Egg, and (level, 0) one with no HP."""
    first = game.read_raw("wPartySpecies")[0]
    species = []
    for n, entry in enumerate(levels, 1):
        kind, level, hp = first, entry, 20
        if isinstance(entry, tuple):
            if entry[0] == EGG:
                kind, level = EGG_ID, entry[1]
            else:
                level, hp = entry
        species.append(kind)
        game.write(f"wPartyMon{n}Level", bytes((level,)))
        game.write(f"wPartyMon{n}HP", hp.to_bytes(2, "big"))
    game.write("wPartyCount", bytes((len(levels),)))
    game.write_raw("wPartySpecies", bytes(species + [0xFF]))


def repel_on(game, levels=(100,)):
    """A Repel, with a party whose highest level is max(levels)."""
    set_party(game, list(levels))
    game.write("wRepelEffect", b"\x32")


def equip_nomad_sigil(game):
    owned = bytearray(4)
    owned[MOD_NOMAD_SIGIL // 8] |= 1 << (MOD_NOMAD_SIGIL % 8)
    game.write("wModsOwned", bytes(owned))
    game.write("wModSlots", bytes((MOD_NOMAD_SIGIL + 1, 0, 0, 0)))


@pytest.mark.parametrize("keeper", ["repel", "nomad-sigil"])
def test_shiny_spawns_on_screen_stay_until_a_new_map(route_state, keeper):
    """A Repel or the Nomad Sigil takes the spawns on screen away with a puff,
    but not the shiny ones: they stay, through resets too, until the player
    goes to another map, which then has none."""
    with Game() as game:
        game.load_state(route_state)
        make_wanderers(game)  # none spots the player (its "!" is an emote too)
        for index, _ in spawns(game):  # nor walks into the player
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + MODS] = OW_TIMID | OW_SPARKLED  # (no sparkle in the way)
        on = bring_spawns_on_screen(game)
        assert len(on) >= 2
        shiny = on[0][0]
        make_shiny(game, shiny)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        set_player_byte(game, SPAWN_EMOTE, 0)
        if keeper == "repel":
            repel_on(game)  # higher than all of them
        else:
            equip_nomad_sigil(game)
        game.call("WildSpawnStep")
        assert game.read("wWildSpawnStepPending")[0] & PENDING_RESET
        game.until(lambda: not game.read("wWildSpawnStepPending")[0] & PENDING_RESET,
                   limit=60 * len(on) + 120, step=1)
        game.tick(60)  # the last puff's end
        left = spawns(game)
        assert [i for i, _ in left] == [shiny]
        assert left[0][1][STRUCT_ID] != 0xFF  # still shown
        # a reset doesn't take it either
        px, py = player_spot(game)
        set_reset_spot(game, px - RESET_X_STEPS, py)
        assert step(game, 4) == 1
        assert [i for i, _ in spawns(game)] == [shiny]
        # another map (here, Route 1 again by a warp): none at all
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


def reset_spot(game):
    return game.read("wWildSpawnResetX")[0], player_byte(game, RESET_Y)


def set_reset_spot(game, x, y):
    game.write("wWildSpawnResetX", bytes((x & 0xFF,)))
    set_player_byte(game, RESET_Y, y & 0xFF)


def player_spot(game):
    return game.read("wXCoord")[0], game.read("wYCoord")[0]


def test_map_entry_sets_the_reset_spot(route_state):
    with Game() as game:
        game.load_state(route_state)
        assert reset_spot(game) == player_spot(game)


def test_connection_sets_the_reset_spot(town_state):
    """Walking from New Bark Town into Route 1 (a connection) counts the next
    reset from where the player comes in, in Route 1's coordinates, and the
    spot is kept once the map is up."""
    from battle_setup import enter_route1_grass
    MAPSETUP_CONNECTION = 0xF7
    with Game() as game:
        game.load_state(town_state)
        set_reset_spot(game, 0x80, 0x80)  # nowhere near: a stale spot would show
        loads = []

        def loaded(_):
            loads.append((bytes(game.read("wMapGroup", 2)), game.gb.memory[game.symbol("hMapEntryMethod")[1]],
                          reset_spot(game), player_spot(game)))

        game.gb.hook_register(*game.symbol("InitializeVisibleSprites"), loaded, None)
        enter_route1_grass(game)
        arrivals = [load for load in loads if load[0] == bytes(ROUTE_1)]
        assert arrivals, loads
        _, method, spot, player = arrivals[-1]
        assert method == MAPSETUP_CONNECTION
        assert spot == player
        px, py = player_spot(game)
        assert abs(px - spot[0]) < RESET_X_STEPS and abs(py - spot[1]) < RESET_Y_STEPS  # no reset since
        assert reset_spot(game) == spot


@pytest.mark.parametrize("dx, dy, reset", [
    (RESET_X_STEPS - 1, 0, False),
    (RESET_X_STEPS, 0, True),
    (-RESET_X_STEPS, 0, True),
    (0, RESET_Y_STEPS - 1, False),
    (0, RESET_Y_STEPS, True),
    (0, -RESET_Y_STEPS, True),
    (RESET_X_STEPS - 1, RESET_Y_STEPS - 1, False),
], ids=["x-14", "x+15", "x-15", "y+13", "y+14", "y-14", "diagonal-short"])
def test_spawns_reset_a_screen_and_a_half_away(route_state, dx, dy, reset):
    """A screen and a half (15 steps across, 14 up or down) from the last
    reset, every spawn but the shiny ones goes; off screen, at once."""
    with Game() as game:
        game.load_state(route_state)
        found = spawns(game)
        assert len(found) >= 2
        for index, _ in found:
            take_off_screen(game, index)
        set_idle(game, 0)  # no tick of the game's own meanwhile
        shiny = found[0][0]
        make_shiny(game, shiny)
        before = spawn_keys(game)
        shiny_key = next(k for k in before if k[0] == shiny)
        px, py = player_spot(game)
        set_reset_spot(game, px - dx, py - dy)
        step(game)
        after = spawn_keys(game)
        if reset:
            assert reset_spot(game) == (px, py)
            assert shiny_key in after
            assert not (before - {shiny_key}) & after, after
        else:
            assert reset_spot(game) == ((px - dx) & 0xFF, (py - dy) & 0xFF)
            assert before <= after


def test_reset_puffs_on_screen_spawns_one_at_a_time(route_state):
    with Game() as game:
        game.load_state(route_state)
        full = fill(game)
        make_wanderers(game)  # none spots the player (its "!" is an emote too)
        for index, _ in spawns(game):  # nor walks into the player
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + MODS] = OW_TIMID
        on = {i for i, _ in bring_spawns_on_screen(game)}
        set_idle(game, 0)
        assert len(on) == full
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        set_player_byte(game, SPAWN_EMOTE, 0)
        puffs = [0]
        game.gb.hook_register(*game.symbol("ShowSpawnPoof"), lambda _: puffs.__setitem__(0, puffs[0] + 1), None)
        game.call("ResetWildSpawns")
        assert game.read("wWildSpawnStepPending")[0] & PENDING_RESET
        for _, obj in spawns(game):
            assert obj[MODS] & OW_RESET
        assert len(spawns(game)) == full  # all still there: on screen, they wait for a puff
        shown = []

        def done():
            set_idle(game, 0)  # no idle spawn (its tell and puff) meanwhile
            shown.append(len(emote_structs(game)))
            return not game.read("wWildSpawnStepPending")[0] & PENDING_RESET

        game.until(done, limit=60 * full + 120, step=1)
        game.tick(60)  # the last puff's end
        assert max(shown) == 1  # one puff at a time
        assert 1 <= puffs[0] <= full
        assert spawns(game) == []
        assert emote_structs(game) == []
        assert game.read("wBattleMode")[0] == 0


def test_reset_never_takes_a_shiny(town_state):
    with Game() as game:
        game.load_state(town_state)
        patch_always_shiny(game)
        warp_to_route(game)
        for index, _ in spawns(game):
            take_off_screen(game, index)
        before = spawn_keys(game)
        assert before
        game.call("ResetWildSpawns")
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_RESET
        for _, obj in spawns(game):
            assert not obj[MODS] & OW_RESET
        step(game)
        assert before <= spawn_keys(game)  # (and a new one, if there's room)


def test_battle_keeps_the_reset_spot():
    """The reset spot is kept across a battle (the player's struct and WRAM
    bank 1 both stay), so a battle neither resets the spawns nor delays one."""
    with Game() as game:
        reach_town(game)
        warp_to_route(game)
        index, _ = spawns(game)[0]
        px, py = player_spot(game)
        set_reset_spot(game, px - 3, py + 2)
        game.hook("BattleMenu")
        game.hook("ExitBattle")
        set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
        game.until(lambda: "BattleMenu" in game.hits, limit=3000, button="a")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.until(lambda: "ExitBattle" in game.hits, limit=6000, button="a", step=30)
        game.until(lambda: game.read("wBattleMode")[0] == 0, limit=1200)
        game.tick(60)
        assert reset_spot(game) == ((px - 3) & 0xFF, (py + 2) & 0xFF)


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


@pytest.mark.parametrize("party, spawn, mods, repelled", [
    ([10], 9, 0, True),
    ([10], 10, 0, False),
    ([10], 12, 0, False),
    ([10], 5, OW_BOLD, True),
    ([5, 10], 9, 0, True),
    ([5, (10, 0)], 9, 0, True),
    ([5, (EGG, 50)], 9, 0, False),
], ids=["weaker", "same-level", "stronger", "bold", "highest-not-lead", "fainted-counts", "egg-skipped"])
def test_repel_keeps_weaker_spawns_from_starting_battles(route_state, party, spawn, mods, repelled):
    """By the party's highest level (an Egg's doesn't count), Bold or not."""
    with Game() as game:
        game.load_state(route_state)
        index, _ = spawns(game)[0]
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + LEVEL] = spawn
        game.gb.memory[bank, start + MODS] = mods
        set_party(game, party)
        game.write("wRepelEffect", b"\x10")
        out = game.call("WildSpawnBrain.Repelled", B=start >> 8, C=start & 0xFF)
        assert out["carry"] == repelled
        game.write("wRepelEffect", b"\x00")
        out = game.call("WildSpawnBrain.Repelled", B=start >> 8, C=start & 0xFF)
        assert not out["carry"]


@pytest.mark.parametrize("party, level", [
    ([5, 30, 12], 30),
    ([5, (30, 0)], 30),  # a fainted one counts
    ([5, (EGG, 50), 12], 12),  # an Egg doesn't
])
def test_repel_level_is_the_partys_highest(route_state, party, level):
    with Game() as game:
        game.load_state(route_state)
        set_party(game, party)
        game.write("wRepelEffect", b"\x10")
        assert game.call("GetRepelLevel")["A"] == level
        game.write("wRepelEffect", b"\x00")
        assert game.call("GetRepelLevel")["A"] == 0


def spawn_levels(game):
    return {index: obj[LEVEL] & 0x7F for index, obj in spawns(game)}  # SPAWN_LEVEL_MASK


def test_repel_takes_away_only_lower_spawns(route_state):
    """A step with a Repel takes away the spawns lower than the party's
    highest level, but not the shiny ones nor the ones as high or higher; a
    level up takes the newly lower ones away on the next step."""
    with Game() as game:
        game.load_state(route_state)
        for _ in range(12):  # three at least (random spots: some searches find no grass)
            if len(spawns(game)) >= 3:
                break
            game.call("AddWildSpawn", D=48, E=3)
        found = [i for i, _ in spawns(game)]
        assert len(found) >= 3
        low, high, shiny = found[:3]
        for index in found:
            take_off_screen(game, index)
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + LEVEL] = 20
        for index in found[3:]:
            game.call("RemoveWildSpawn", A=index)
        found = found[:3]
        for index, level in ((low, 9), (shiny, 9)):
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + LEVEL] = level
        make_shiny(game, shiny)
        set_idle(game, 0)
        repel_on(game, (10,))
        patch_add = game.symbol("AddWildSpawn")
        code = list(game.gb.memory[patch_add[0], patch_add[1]:patch_add[1] + 2])
        game.gb.memory[patch_add[0], patch_add[1]:patch_add[1] + 2] = [0x37, 0xC9]  # no new ones (scf / ret)
        step(game)
        assert sorted(spawn_levels(game)) == sorted((high, shiny))
        set_party(game, [5, 25])  # a level up (the highest needn't lead)
        step(game)
        assert list(spawn_levels(game)) == [shiny]
        game.gb.memory[patch_add[0], patch_add[1]:patch_add[1] + 2] = code


def test_repel_keeps_only_lower_spawns_from_coming_in(route_state):
    """While a Repel lasts, a spawn rolled lower than the party's highest
    level doesn't come in (no other roll); higher ones still do."""
    with Game() as game:
        game.load_state(route_state)

        def rolled_levels(tries):
            levels = []
            for _ in range(tries):
                for index, _ in spawns(game):
                    game.call("RemoveWildSpawn", A=index)
                out = game.call("AddWildSpawn", D=48, E=3)
                if not out["carry"]:
                    levels.append(map_object(game, out["A"])[0][LEVEL] & 0x7F)
            return levels

        plain = rolled_levels(40)
        assert len(set(plain)) > 1, plain
        cut = sorted(plain)[len(plain) // 2]
        repel_on(game, (cut,))
        repelled = rolled_levels(40)
        assert repelled and min(repelled) >= cut, (cut, repelled)
        assert len(repelled) < len(plain)  # the lower rolls added none
        repel_on(game, (100,))
        assert rolled_levels(10) == []


def test_idle_tick_takes_lower_spawns_away_under_a_repel(grass_state):
    """Standing still, the idle tick takes away the spawns that became lower
    than the party's highest level (say, after a swap), not the shiny ones."""
    with Game() as game:
        game.load_state(grass_state)
        found = [i for i, _ in spawns(game)]
        assert len(found) >= 2
        low, shiny = found[:2]
        for index in found:
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + LEVEL] = 30
        for index in (low, shiny):
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + LEVEL] = 5
        make_shiny(game, shiny)
        repel_on(game, (10,))
        set_idle(game, 119)  # WILD_SPAWN_IDLE_FRAMES - 1
        game.call("WildSpawnIdleFrame")
        mods = {i: map_object(game, i)[0][MODS] for i in found}
        assert mods[low] & OW_RESET
        assert not mods[shiny] & OW_RESET
        assert not any(mods[i] & OW_RESET for i in found[2:])


# respawns and take-aways (WildSpawnStep, WildSpawnResetFrame)
SPAWN_EMOTE_POOF = 3 << 5
SPAWN_EMOTE_SHOWN = 1 << 7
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
        for _ in range(NUM_OBJECTS + 3):  # a reset's take-aways, one a frame, then a respawn's 3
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


WILD_SPAWN_TRIES = 48


def test_spawns_come_back_one_a_step(route_state):
    """While the map has room, each step brings a new spawn (if it finds a
    spot), with no timer in between."""
    with Game() as game:
        game.load_state(route_state)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        tries = [0]
        game.gb.hook_register(*game.symbol("CheckSpawnSpot"), lambda _: tries.__setitem__(0, tries[0] + 1), None)
        counts = [0]
        while not no_room(game):
            counts.append(step(game))
            if len(counts) == 2:
                # the first step already searches: all its spots, unless it found one
                assert tries[0] == WILD_SPAWN_TRIES or counts[1] == 1, (tries, counts)
            assert len(counts) <= 4 * MAX_WILD_SPAWNS, counts
        assert all(b - a in (0, 1) for a, b in zip(counts, counts[1:])), counts
        assert reset_spot(game) == player_spot(game)  # no reset while standing


def test_no_spot_tries_again_next_step(route_state):
    with Game() as game:
        game.load_state(route_state)
        index, _ = spawns(game)[0]
        game.call("RemoveWildSpawn", A=index)
        before = len(spawns(game))
        size = game.read("wMapHeight", 2)  # wMapHeight, wMapWidth
        game.write("wMapHeight", b"\x00\x00")  # every spot is outside the map
        assert step(game) == before  # it gave up
        game.call("WildSpawnStep")
        assert game.read("wWildSpawnStepPending")[0] & PENDING_RESPAWN  # tried again
        game.write("wWildSpawnStepPending", b"\x00")
        game.write("wMapHeight", size)
        assert step(game, 4) > before


def test_full_map_keeps_its_spawns_between_resets(route_state):
    with Game() as game:
        game.load_state(route_state)
        full = fill(game)
        for index, _ in spawns(game):
            take_off_screen(game, index)
        before = spawn_keys(game)
        assert step(game, 40) == full
        assert spawn_keys(game) == before


def test_puff_hides_the_spawn_then_takes_it_away(route_state):
    with Game() as game:
        game.load_state(route_state)
        make_wanderers(game)  # a visible spawn to puff
        index, obj = bring_spawns_on_screen(game)[0]
        struct_id = obj[STRUCT_ID]
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + MODS] |= OW_RESET  # a reset's puff
        set_player_byte(game, SPAWN_EMOTE, index | SPAWN_EMOTE_POOF)
        # every frame: the puff lasts only WILD_SPAWN_POOF_FRAMES (16), the default poll step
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


def new_spawn_at(game, dx, dy):
    """Make room, add a spawn (a wanderer) with no object struct, and move it
    dx, dy steps from the player; returns its map object."""
    for index, _ in spawns(game):
        game.call("RemoveWildSpawn", A=index)
    for _ in range(4):  # random spots: some searches find no grass
        out = game.call("AddWildSpawn", D=48, E=3)
        if not out["carry"]:
            break
    assert not out["carry"]
    index = out["A"]
    _, (bank, start) = map_object(game, index)
    game.gb.memory[bank, start + STATE] &= ~0xF  # OW_WANDERER
    game.gb.memory[bank, start + X] = game.read("wXCoord")[0] + 4 + dx
    game.gb.memory[bank, start + Y] = game.read("wYCoord")[0] + 4 + dy
    assert map_object(game, index)[0][STRUCT_ID] == 0xFF
    return index


@pytest.mark.parametrize("dx, dy", [
    (-2, 2),
    (0, -4),  # the screen's top row: no room above for a sparkle, but a puff is drawn over it
    (5, 4),  # the bottom right corner
])
def test_respawn_on_screen_comes_in_under_a_puff(route_state, dx, dy):
    """A respawn near enough to be seen (WILD_SPAWN_NEAR_DISTANCE) gets its
    object struct at once, hidden under a puff, then shows: it doesn't pop in."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, dx, dy)
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE  # hidden at once
        assert player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF  # its puff asked for
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=10, step=1)
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        game.tick(4)
        puffs = emote_structs(game)
        assert len(puffs) == 1 and not puffs[0][OBJECT_FLAGS1] & INVISIBLE
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=40, step=1)
        assert spawns(game) and spawns(game)[0][0] == index  # still there...
        assert not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE  # ...and shown
        assert emote_structs(game) == []


SPAWN_AREA_HALF, CULL_DISTANCE = 8, 10  # SPAWN_AREA_SIZE / 2, WILD_SPAWN_CULL_DISTANCE


def test_spawns_are_placed_around_the_screen(route_state):
    """Not all over the map: within SPAWN_AREA_SIZE / 2 steps of the player,
    on map entry and as they come back."""
    with Game() as game:
        game.load_state(route_state)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        for _ in range(4):
            game.call("SpawnWildMons")  # (the map's entry fill: a warp's, not a connection's)
            fill(game)
            found = spawns(game)
            assert found
            for index, obj in found:
                assert -SPAWN_AREA_HALF <= obj[X] - px < SPAWN_AREA_HALF, (index, obj[X], px)
                assert -SPAWN_AREA_HALF <= obj[Y] - py < SPAWN_AREA_HALF, (index, obj[Y], py)
                game.call("RemoveWildSpawn", A=index)


@pytest.mark.parametrize("dx, dy, shiny, shown, culled", [
    (CULL_DISTANCE + 1, 0, False, False, True),
    (0, CULL_DISTANCE + 1, False, False, True),
    (CULL_DISTANCE, CULL_DISTANCE, False, False, False),  # not past it
    (CULL_DISTANCE + 1, 0, True, False, False),  # a shiny stays until the player leaves
    (6, 0, False, True, False),  # one with an object struct (in view) stays
])
def test_far_spawns_are_taken_away(route_state, dx, dy, shiny, shown, culled):
    with Game() as game:
        game.load_state(route_state)
        index = new_spawn_at(game, dx, dy)
        if shiny:
            make_shiny(game, index)
        if shown:
            game.call("ShowNewWildSpawn", A=index)
            assert map_object(game, index)[0][STRUCT_ID] != 0xFF
        game.call("CullFarWildSpawns")
        assert (map_object(game, index)[0][SPRITE] == 0) == culled


def test_walking_away_takes_spawns_away_and_brings_new_ones(route_state):
    """Spawns left behind go, and the step brings new ones near the player."""
    with Game() as game:
        game.load_state(route_state)
        fill(game)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        for index, _ in spawns(game):
            take_off_screen(game, index)
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + X] = px + CULL_DISTANCE + 3  # left behind
        set_reset_spot(game, *player_spot(game))  # no reset
        count = step(game)
        assert count <= 1  # all taken away; maybe one new already
        for index, obj in spawns(game):
            assert abs(obj[X] - px) <= SPAWN_AREA_HALF and abs(obj[Y] - py) <= SPAWN_AREA_HALF


PENDING_SHOW = 1 << 3  # WILD_SPAWN_PENDING_SHOW_F
BUILD_DECOMPRESSED, BUILD_READY, BUILD_STAGE = 1 << 5, 2 << 5, 3 << 5  # WILD_SPAWN_BUILD_*
SPAWN_BUILD, SPAWN_BUILD_FRAME = 0x22, 0x23  # wSpawnBuild, wSpawnBuildFrame: in the player's object struct


def built_tiles(game):
    """SPAWN_MASK_BUFFER: the 24 tiles LoadSpawnSprite copies."""
    bank, base = game.symbol("wDecompressScratch")
    start = base + 2 * 32 * 32 + 24 * 16
    return bytes(game.gb.memory[bank, start:start + 24 * 16])


WEATHER_FADE_ACTIVE = 1 << 2  # wWeatherFlags


def test_spawn_sprite_is_built_a_stage_a_frame(route_state):
    """A spawn that enters the object structs' range (off screen) gets its
    sprite over three frames: decompressed, then masked and reordered, then
    copied by its new object struct. On one frame it took most of it."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, 6, 0)  # in range, a step outside the screen
        game.hook("FarDecompress")
        game.hook("LoadSpawnSprite")
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        frames = []
        for _ in range(8):
            game.hits.clear()
            game.tick(1)
            frames.append((player_byte(game, SPAWN_BUILD), sorted(game.hits), map_object(game, index)[0][STRUCT_ID]))
        # each stage on its own frame (one may take a frame and a bit: then its
        # routine was hit on one frame and its state is seen on the next; the
        # rain's cost, which the RNG sets, moves where a frame's work ends)
        stages, last = [], 0
        for i, (state, hits, struct_id) in enumerate(frames):
            if hits and state == last and i + 1 < len(frames):
                state, struct_id = frames[i + 1][0], frames[i + 1][2]
            if hits or state != last:
                stages.append((state, hits, struct_id))
                last = state
        assert stages[0] == (index | BUILD_DECOMPRESSED, ["FarDecompress"], 0xFF), frames
        assert stages[1] == (index | BUILD_READY, [], 0xFF), frames
        assert stages[2][:2] == (0, ["LoadSpawnSprite"]) and stages[2][2] != 0xFF, frames  # no decompress
        struct_id = stages[2][2]
        assert not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE  # off screen: no puff
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_SHOW
        staged = built_tiles(game)
        assert any(staged)
        # the same tiles as built at once
        game.call("ApplyDeletionToMapObject", A=index)
        game.call("UnmaskObject", A=index)
        bank, base = game.symbol("wDecompressScratch")
        start = base + 2 * 32 * 32
        game.gb.memory[bank, start:start + 48 * 16] = [0] * (48 * 16)
        game.call("ShowNewWildSpawn", A=index)
        assert built_tiles(game) == staged


def test_stale_spawn_build_starts_again(route_state):
    """A stage more than WILD_SPAWN_BUILD_MAX_FRAMES after the last (the
    buffer may have been used meanwhile) starts the build again."""
    with Game() as game:
        game.load_state(route_state)
        index = new_spawn_at(game, 6, 0)
        game.hook("FarDecompress")
        counter = game.read("hVBlankCounter")[0]
        set_player_byte(game, SPAWN_BUILD, index | BUILD_READY)
        set_player_byte(game, SPAWN_BUILD_FRAME, (counter - 5) & 0xFF)
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        # (the decompress may take a frame and a bit, as in
        # test_spawn_sprite_is_built_a_stage_a_frame)
        game.tick(1)
        game.until(lambda: player_byte(game, SPAWN_BUILD), limit=1, step=1)
        assert player_byte(game, SPAWN_BUILD) == index | BUILD_DECOMPRESSED
        assert "FarDecompress" in game.hits
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF


@pytest.mark.parametrize("delay", (2, 3))  # the rain's ticks, every other frame
def test_spawn_build_keeps_the_frame_rate_in_a_weather_fade(route_state, delay):
    """In a lightning fade (all 16 palettes) in the rain, a spawn's sprite
    build drops no more frames than with no weather: only the decompress runs
    a frame and a bit. The fade waits on the other stages' frames, then
    carries on."""
    with Game() as game:
        game.load_state(route_state)
        game.write("wFieldWeather", b"\x01")  # WEATHER_RAIN
        index = new_spawn_at(game, 6, 0)
        game.call("RainLightning")
        game.tick(delay)  # past the white flash's hold frame
        assert game.read("wWeatherFlags")[0] & WEATHER_FADE_ACTIVE
        frames = []
        game.gb.hook_register(*game.symbol("UpdateOverworldWeatherFrame"),
                              lambda _: frames.append(game.read("hVBlankCounter")[0]), None)
        game.hook("FarDecompress")
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        game.tick(10)
        assert "FarDecompress" in game.hits
        assert map_object(game, index)[0][STRUCT_ID] != 0xFF  # built
        gaps = [(b - a) & 0xFF for a, b in zip(frames, frames[1:])]
        assert max(gaps) <= 2 and gaps.count(2) <= 1, frames  # the decompress's
        game.until(lambda: not game.read("wWeatherFlags")[0] & WEATHER_FADE_ACTIVE, limit=120, step=1)


FADE_STEPS = 15  # WEATHER_FADE_STEPS
FADE_WAIT, FADE_MAX_WAITS = 1 << 2, 2  # WEATHER_FADE_WAIT, WEATHER_FADE_MAX_WAITS


def fade_step(game, steps, frame, build=0, pending=0, **pals):
    """WeatherFadeStep on a plain (BG-only) fade: wWeatherFadeFrame and
    wBGPals2's first 8 palettes after it. pals: palette symbols' bytes, stored
    at entry (the game's own fade frames run between calls)."""
    set_player_byte(game, SPAWN_BUILD, build)
    out = game.call("WeatherFadeStep", writes={
        "wWeatherFlags": bytes((WEATHER_FADE_ACTIVE,)), "wWeatherFadeSteps": bytes((steps,)),
        "wWeatherFadeFrame": bytes((frame,)), "wWildSpawnStepPending": bytes((pending,)), **pals},
        reads=(("wWeatherFadeFrame", 1), ("wBGPals2", 64)))
    game.write("wWildSpawnStepPending", b"\x00")
    set_player_byte(game, SPAWN_BUILD, 0)
    return out["wWeatherFadeFrame"][0], out["wBGPals2"]


def test_weather_fade_matches_the_rounded_lerp(route_state):
    """Each channel is start + (target - start) * (k * 256 / 15) / 256,
    rounded, on step k; the last step is the target."""
    import random
    rng = random.Random(7)
    start = bytes(rng.randrange(256) if i % 2 == 0 else rng.randrange(128) for i in range(64))
    target = bytearray(rng.randrange(256) if i % 2 == 0 else rng.randrange(128) for i in range(64))
    target[0:2] = start[0:2]  # a colour that stays
    target[2] = (start[2] & ~31) | (target[2] & 31)  # only red changes...
    target[3] = start[3]

    def channels(lo, hi):
        color = lo | hi << 8
        return [color >> shift & 31 for shift in (0, 5, 10)]

    def lerp(s, t, steps):
        progress = (FADE_STEPS + 1 - steps) * 256 // FADE_STEPS
        if s > t:
            return s - ((s - t) * progress + 128) // 256
        return s + ((t - s) * progress + 128) // 256

    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)  # (it copies palettes)
        for steps in range(FADE_STEPS, 0, -1):
            for quarter in range(2):
                frame, pals = fade_step(game, steps, quarter,
                                        wWeatherFadeStartPalettes=start, wBGPals1=bytes(target))
                assert frame == quarter + 1
                for i in range(quarter * 32, quarter * 32 + 32, 2):
                    got = channels(pals[i], pals[i + 1])
                    want = channels(target[i], target[i + 1]) if steps == 1 else [
                        lerp(s, t, steps) for s, t in zip(channels(start[i], start[i + 1]),
                                                          channels(target[i], target[i + 1]))]
                    assert got == want, (steps, i)
                    assert not pals[i + 1] & 0x80


def test_weather_fade_waits_for_a_spawn_build_twice_at_most(route_state):
    """With a spawn's sprite build part done, a fade frame waits (its next
    stage needs the time), but never more than WEATHER_FADE_MAX_WAITS in a
    row: a build held for an emote can't stop the fade. With no build, or
    none pending, it doesn't wait."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        blank = bytes(64)
        building = dict(build=1 | BUILD_READY, pending=PENDING_SHOW, wBGPals2=blank)
        _, before = fade_step(game, FADE_STEPS, 0, wBGPals2=blank)
        assert before[:32] != blank[:32]
        frame = 0
        for wait in range(1, FADE_MAX_WAITS + 1):
            frame, pals = fade_step(game, FADE_STEPS, frame, **building)
            assert frame == wait * FADE_WAIT and pals == blank  # nothing faded
        frame, pals = fade_step(game, FADE_STEPS, frame, **building)
        assert frame == 1 and pals[:32] == before[:32]  # the first quarter, waits reset
        assert fade_step(game, FADE_STEPS, 0, build=1 | BUILD_READY)[0] == 1  # not pending
        assert fade_step(game, FADE_STEPS, 0, pending=PENDING_SHOW)[0] == 1  # no build


def test_scrolling_in_leaves_a_spawns_sprite_to_later_frames(route_state):
    """CheckObjectEnteringVisibleRange (on the frame a step ends, which loads
    the map too) gives a spawn no object struct: WildSpawnShowFrame does."""
    with Game() as game:
        game.load_state(route_state)
        index = new_spawn_at(game, 6, 0)  # the column that enters on a step right
        game.write("wWildSpawnStepPending", b"\x00")
        game.hook("CopyObjectStruct")
        game.call("CheckObjectEnteringVisibleRange", raw_writes={
            "wPlayerStepDirection": bytes((3,)), "wWildSpawnStepPending": b"\x00"})  # RIGHT
        assert "CopyObjectStruct" not in game.hits
        assert game.read("wWildSpawnStepPending")[0] & PENDING_SHOW


def test_on_screen_spawn_waits_for_an_emote_to_go(route_state):
    """On screen, it comes in under a puff: not while an emote is up."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, -2, 2)
        set_player_byte(game, SPAWN_EMOTE, SPAWN_EMOTE_SHOWN | 1)  # a sparkle up...
        set_player_byte(game, SPAWN_EMOTE + 1, 30)  # ...for 30 frames (wSpawnEmoteTimer)
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        game.tick(10)
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF
        assert player_byte(game, SPAWN_BUILD) == 0  # not started
        assert game.read("wWildSpawnStepPending")[0] & PENDING_SHOW  # still waits
        game.until(lambda: map_object(game, index)[0][STRUCT_ID] != 0xFF, limit=60, step=1)
        assert player_byte(game, SPAWN_EMOTE) & ~SPAWN_EMOTE_SHOWN == index | SPAWN_EMOTE_POOF
        assert object_struct(game, map_object(game, index)[0][STRUCT_ID])[OBJECT_FLAGS1] & INVISIBLE


def test_respawn_out_of_view_gets_no_struct_yet(route_state):
    with Game() as game:
        game.load_state(route_state)
        index = new_spawn_at(game, 8, 0)
        game.call("ShowNewWildSpawn", A=index)
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF
        assert player_byte(game, SPAWN_EMOTE) == 0


def test_respawn_just_outside_the_screen_gets_no_puff(route_state):
    """In the object structs' range but not on screen: its struct, shown, and
    no puff (it scrolls in)."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, 6, 0)
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        assert not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        assert player_byte(game, SPAWN_EMOTE) == 0


def test_hider_respawn_stays_unseen_with_no_puff(route_state):
    """A Hider is unseen until the player comes close: no puff for it, and
    nothing to show when one would end."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, -3, 3)  # out of its hide range (2)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + STATE] = OW_HIDER
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        assert player_byte(game, SPAWN_EMOTE) == 0
        for _ in range(30):
            game.tick(1)
            assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        assert emote_structs(game) == []


def test_reset_puffs_a_spawn_on_the_top_row(route_state):
    """A reset's take-away puffs one on the top row too, instead of waiting."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, 0, -4)
        game.call("ShowNewWildSpawn", A=index)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=60, step=1)  # in, shown
        game.call("MarkWildSpawns")
        game.call("WildSpawnResetFrame")
        # asked for its puff (maybe shown already: a frame runs before the read)
        assert player_byte(game, SPAWN_EMOTE) & ~SPAWN_EMOTE_SHOWN == index | SPAWN_EMOTE_POOF
        game.until(lambda: map_object(game, index)[0][SPRITE] == 0, limit=60, step=1)


def test_reset_during_a_respawns_puff_takes_it_away(route_state):
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, 2, -2)
        game.call("ShowNewWildSpawn", A=index)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=10, step=1)
        game.call("MarkWildSpawns")
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=40, step=1)
        assert map_object(game, index)[0][SPRITE] == 0


def test_a_respawns_puff_comes_before_a_sparkle(route_state):
    """A shiny on screen that hasn't sparkled yet doesn't take the puff's
    place: the respawn would stay hidden."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, -2, 2)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + SPECIES + 1] |= 0x80  # shiny, not sparkled yet
        game.call("ShowNewWildSpawn", A=index)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=10, step=1)
        assert player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF | SPAWN_EMOTE_SHOWN
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=40, step=1)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        # then its sparkle
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_SHOWN, limit=30, step=1)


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
        assert step(game, 31) == MAX_WILD_SPAWNS  # never more


def test_npcs_near_the_player_leave_less_room(route_state):
    """Route 1's NPCs: no spawn past the objects shown near the player that
    the object structs can hold (the player's and an emote's kept free)."""
    with Game() as game:
        game.load_state(route_state)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        # (they're farther than SPAWN_AREA_SIZE / 2 from this spot: bring them near)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        bank, base = game.symbol("wObjectMasks")
        npcs = 0
        for index in range(1, NUM_OBJECTS):
            obj, (obank, start) = map_object(game, index)
            if not obj[SPRITE] or obj[TYPE] & 0xF == OBJECTTYPE_WILDSPAWN or game.gb.memory[bank, base + index]:
                continue
            game.gb.memory[obank, start + X] = px - 3 + npcs % 7
            game.gb.memory[obank, start + Y] = py + 3
            npcs += 1
        room = NUM_OBJECT_STRUCTS - 2 - npcs  # the player's and an emote's kept free
        assert room < MAX_WILD_SPAWNS, npcs
        full = fill(game)
        assert full == room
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

OBJECT_LAST_MAP_X, OBJECT_LAST_MAP_Y = 0x12, 0x13
DOWN, UP, LEFT, RIGHT = range(4)
COLL_HOP_RIGHT = 0xA0
LEDGE = (46, 13)  # Route 1: a ledge along the cliff, with grass to its left


def test_spawn_never_steps_onto_a_ledge(route_state):
    """A ledge tile lets objects onto it, but a spawn on one walks along the
    cliff's edge, or back up it: its step (MovementFunction_WildSpawn) is
    blocked there, while one onto the grass beside it is taken."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game, 44, 12)  # the ledge on screen (a spawn stays on it)
        x, y = LEDGE
        assert collision_at(game, x, y) == COLL_HOP_RIGHT
        assert collision_at(game, x - 1, y) in (COLL_TALL_GRASS, COLL_LONG_GRASS)
        assert collision_at(game, x - 2, y) in (COLL_TALL_GRASS, COLL_LONG_GRASS)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        index = new_spawn_at(game, x - 1 - px, y - py)
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        bank, base = game.symbol("wObjectStructs")
        address = base + struct_id * (game.symbol("wObject1Struct")[1] - base)
        regs = {"B": address >> 8, "C": address & 0xFF,  # (as ObjectStep runs it: its own struct skipped)
                "raw_writes": {"hMapObjectIndex": bytes((struct_id,))}}
        assert game.call("MovementFunction_WildSpawn.Try", A=RIGHT, **regs)["carry"]  # the ledge
        assert not game.call("MovementFunction_WildSpawn.Try", A=LEFT, **regs)["carry"]  # the grass
        s = object_struct(game, struct_id)
        assert (s[OBJECT_LAST_MAP_X], s[OBJECT_LAST_MAP_Y]) == (x - 1, y)


def test_spawn_waits_while_something_stands_on_its_spot(route_state):
    """A spawn with no object struct yet (it waits for an emote, or its sprite
    is still being built) has no collision, so the player can walk onto its
    spot. It doesn't come in there, on the player: it waits until the spot is
    free."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, -2, 2)
        _, (bank, start) = map_object(game, index)
        spot = bytes(game.gb.memory[bank, start + Y:start + X + 1])
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        game.gb.memory[bank, start + Y:start + X + 1] = [py, px]  # under the player
        assert game.call("ShowNewWildSpawn", A=index)["carry"]
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF
        assert player_byte(game, SPAWN_EMOTE) == 0  # no puff on the player
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        game.tick(10)
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF
        assert player_byte(game, SPAWN_BUILD) == 0  # not even started
        assert game.read("wWildSpawnStepPending")[0] & PENDING_SHOW  # still waits
        game.gb.memory[bank, start + Y:start + X + 1] = list(spot)  # the player went
        game.until(lambda: map_object(game, index)[0][STRUCT_ID] != 0xFF, limit=60, step=1)


PLAYER_BIKE = 1
WILDSPAWN_WAIT_SLOW = 0x80


def patch_returns(game, routine, code):
    bank, address = game.symbol(routine)
    game.gb.memory[bank, address:address + len(code)] = code


def test_biking_into_a_spawn_starts_its_battle(route_state):
    """A spawn ahead scrolls into the object structs' range while the player
    bikes at it (a step about every 4 frames, its sprite built over 3): it's
    solid and shown before the player gets there, the bump starts its battle,
    and no step takes longer than the others (no dropped frame)."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game, 16, 14)  # an open row of grass and floor to the right
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        px, py = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4
        dx = 9  # well outside the object structs' range
        for x in range(px + 1, px + dx + 1):
            assert collision_at(game, x, py) in (0, COLL_TALL_GRASS, COLL_LONG_GRASS), x
        index = new_spawn_at(game, dx, 0)  # (the others taken away)
        patch_returns(game, "AddWildSpawn", [0x37, 0xC9])  # no respawn in the way (scf / ret)
        patch_returns(game, "WildSpawnBrain", [0x3E, WILDSPAWN_WAIT_SLOW, 0xC9])  # it stands still
        game.write("wPlayerState", bytes((PLAYER_BIKE,)))
        game.hook("StartBattle")
        game.hits.clear()
        steps, shown_at = [], None
        game.gb.button_press("right")
        try:
            last = game.read("wXCoord")[0]
            for frame in range(200):
                game.tick(1)
                x = game.read("wXCoord")[0]
                if x != last:
                    steps.append(frame)
                    last = x
                if shown_at is None and map_object(game, index)[0][STRUCT_ID] != 0xFF:
                    shown_at = x + 4
                if "StartBattle" in game.hits:
                    break
        finally:
            game.gb.button_release("right")
        assert "StartBattle" in game.hits, steps
        assert game.read("wXCoord")[0] + 4 == px + dx - 1  # stopped next to it, never on it
        assert shown_at is not None and shown_at <= px + dx - 3, (shown_at, px + dx)
        assert len(steps) == dx - 1, steps
        gaps = [b - a for a, b in zip(steps, steps[1:])]
        assert max(gaps) - min(gaps) <= 1, gaps
        assert max(gaps) <= 5, gaps


@pytest.mark.parametrize("reload", [False, True])
def test_follower_reload_drops_a_spawn_build(route_state, reload):
    """LoadPartyFollower decompresses into the buffer a spawn's sprite is
    built in: a build in progress is dropped (wSpawnBuild cleared), so the
    spawn starts again rather than copying the follower's tiles. Triggered in
    the game: a step with a different lead reloads the follower."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game, 16, 14)  # open floor to the right
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        patch_returns(game, "AddWildSpawn", [0x37, 0xC9])  # no respawn: nothing else builds
        game.write("wWildSpawnStepPending", b"\x00")
        species = game.read("wFollowerSpecies")[0]
        assert species
        if reload:
            game.write("wFollowerSpecies", bytes(((species + 1) & 0xFF,)))  # as if the lead changed
        set_player_byte(game, SPAWN_BUILD, 1 | BUILD_READY)
        game.hook("LoadPartyFollower")
        game.hits.discard("LoadPartyFollower")
        x = game.read("wXCoord")[0]
        game.press("right", 20, 30)
        assert game.read("wXCoord")[0] == x + 1
        assert ("LoadPartyFollower" in game.hits) == reload
        assert game.read("wFollowerSpecies")[0] == species
        assert player_byte(game, SPAWN_BUILD) == (0 if reload else 1 | BUILD_READY)


def test_no_free_object_struct_leaves_the_spawn_for_later(route_state):
    """With every object struct taken (CopyObjectStruct overflows), a spawn's
    finished build gets none: it stays a map object with no struct, nothing is
    left half done (no build, no puff), and the show is no longer pending. Once
    one is free, the next show gives it one."""
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        index = new_spawn_at(game, 6, 0)  # in range, a step outside the screen
        bank, address = game.symbol("CopyObjectStruct")
        code = list(game.gb.memory[bank, address:address + 2])
        game.gb.memory[bank, address:address + 2] = [0x37, 0xC9]  # scf / ret: overflow
        game.hook("ShowNewWildSpawn")
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        game.until(lambda: "ShowNewWildSpawn" in game.hits, limit=12, step=1)
        game.tick(2)
        assert map_object(game, index)[0][STRUCT_ID] == 0xFF
        assert player_byte(game, SPAWN_BUILD) == 0
        assert player_byte(game, SPAWN_EMOTE) == 0
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_SHOW
        assert spawns(game) and spawns(game)[0][0] == index  # still there
        game.gb.memory[bank, address:address + 2] = code
        game.write("wWildSpawnStepPending", bytes((PENDING_SHOW,)))
        game.until(lambda: map_object(game, index)[0][STRUCT_ID] != 0xFF, limit=12, step=1)


OBJECT_SPRITE_X, OBJECT_MAP_X, OBJECT_MAP_Y, OBJECT_WALKING = 0x17, 0x10, 0x11, 0x07
OBJECT_SPRITE_X_OFFSET = 0x19


def drawn_x_offset(game, struct_id):
    """How far right of the player the struct is drawn, in pixels, less where
    its tile is: 0 when it's drawn on its tile."""
    s, p = object_struct(game, struct_id), object_struct(game, 0)
    drawn = (s[OBJECT_SPRITE_X] + s[OBJECT_SPRITE_X_OFFSET]) - (p[OBJECT_SPRITE_X] + p[OBJECT_SPRITE_X_OFFSET])
    return (drawn - 16 * (s[OBJECT_MAP_X] - p[OBJECT_MAP_X]) + 128) % 256 - 128


@pytest.mark.parametrize("bike, frames", [(False, 3), (False, 9), (False, 14), (True, 1), (True, 2)])
def test_spawn_made_mid_step_is_drawn_on_its_tile(route_state, bike, frames):
    """WildSpawnShowFrame gives a spawn its object struct on a frame between
    the player's steps, with the screen part of the way scrolled: the sprite
    was placed as at a step's end, so it was drawn up to a tile beside where it
    is, and the player walked over it. It's drawn on its tile."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game, 16, 14)  # an open row to the right
        index = new_spawn_at(game, 6, 1)  # in range, a step outside the screen
        patch_returns(game, "AddWildSpawn", [0x37, 0xC9])  # no respawn
        patch_returns(game, "WildSpawnBrain", [0x3E, WILDSPAWN_WAIT_SLOW, 0xC9])  # it stands still
        game.write("wWildSpawnStepPending", b"\x00")
        game.write("wPlayerState", bytes((PLAYER_BIKE if bike else 0,)))
        x = game.read("wXCoord")[0]
        game.gb.button_press("right")
        game.until(lambda: game.read("wPlayerStepFlags")[0] & 0x80, limit=20, step=1)  # PLAYERSTEP_START_F
        game.gb.button_release("right")
        game.tick(frames - 1)
        assert game.read("wPlayerStepFlags")[0] & 0x60 == 0x20  # mid-step (CONTINUE, not STOP)
        assert game.read("wXCoord")[0] == x
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        game.until(lambda: object_struct(game, 0)[OBJECT_WALKING] == 0xFF
                   and not game.read("wPlayerStepFlags")[0], limit=60, step=1)
        assert game.read("wXCoord")[0] == x + 1
        assert drawn_x_offset(game, struct_id) == 0


OBJECT_SPRITE_TILE, OBJECT_FACING = 0x02, 0x0D
FACING_STEP_DOWN_0, FACING_STEP_UP_1 = 0x00, 0x05
VRAM_BANK_1 = 0x08


@pytest.mark.parametrize("vram0, facing, tiles", [
    (True, FACING_STEP_UP_1, (0x10, 0x11, 0x12, 0x13)),  # its standing frame, up
    (False, FACING_STEP_UP_1, (0x90, 0x91, 0x92, 0x93)),  # bank 1 has walking frames
    (True, FACING_STEP_DOWN_0, (0x0C, 0x0D, 0x0E, 0x0F)),
])
def test_bank_0_struct_walks_on_its_standing_frame(town_state, vram0, facing, tiles):
    """Object structs in VRAM bank 0 (the last ones: a spawn there when many
    objects are out) have no walking frames: tile + $80 there is the font,
    and a walking spawn was drawn as a blue QRST square. They walk on their
    standing frames; bank 1 structs keep theirs."""
    with Game() as game:
        game.load_state(town_state)
        start = game.symbol("wObject11Struct")[1]
        struct = bytearray(0x28)
        struct[0x00] = 1  # a sprite
        struct[OBJECT_SPRITE_TILE] = 12 | (0x80 if vram0 else 0)
        struct[OBJECT_FACING] = facing
        oam = game.call("InitSprites.InitSprite", B=start >> 8, C=start & 0xFF,
                        writes={"hUsedSpriteIndex": b"\x00", "wObject11Struct": bytes(struct)},
                        reads=[("wShadowOAM", 16)])["wShadowOAM"]
        assert tuple(oam[i + 2] for i in range(0, 16, 4)) == tiles
        assert all(bool(oam[i + 3] & VRAM_BANK_1) != vram0 for i in range(0, 16, 4))


# Spawns on water (Cherrygrove City has water wild Pokémon and no land ones;
# Route 6 has both)
CHERRYGROVE, ROUTE_6 = (16, 3), (9, 1)
SPRITEMOVEDATA_WILDSPAWN_SWIM = _const("constants/map_object_constants.asm", "SPRITEMOVEDATA_WILDSPAWN_SWIM")
SPAWN_ON_LAND, SPAWN_ON_WATER = 1 << 0, 1 << 1  # wWildSpawnGround
COLL_FLOOR, COLL_WATER, COLL_WHIRLPOOL, COLL_WATERFALL = 0x00, 0x29, 0x24, 0x33
SWIMMING = 1 << 5  # OBJECT_PALETTE
OBJECT_PALETTE, OBJECT_MAP_X, OBJECT_MAP_Y = 0x06, 0x10, 0x11
CHERRYGROVE_WATER_MONS = {_const("constants/pokemon_constants.asm", name) for name in ("CHINCHOU", "LANTURN")}


def warp_to_shore(game, map_id, grass=False):
    """Warp to the land tile by water (and grass, if asked) with the most of
    it within the spawns' area, not too near (WILD_SPAWN_MIN_DISTANCE)."""
    queue_warp(game, *map_id, 2, 2)
    game.tick(300)
    assert game.read("wMapGroup", 2) == bytes(map_id)
    w, h = game.read("wMapWidth")[0], game.read("wMapHeight")[0]
    coll = {(x, y): collision_at(game, x, y) for y in range(4, 4 + 2 * h) for x in range(4, 4 + 2 * w)}
    land = (COLL_FLOOR, COLL_TALL_GRASS, COLL_LONG_GRASS)

    def count(p, kinds):
        return sum(1 for (x, y), c in coll.items() if c in kinds and 3 <= max(abs(x - p[0]), abs(y - p[1])) <= 6)

    def score(p):
        water = count(p, (COLL_WATER,))
        return min(water, count(p, land[1:])) if grass else water

    shore = [(x, y) for (x, y), c in coll.items() if c in land
             and any(coll.get(q) == COLL_WATER for q in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)))]
    x, y = max(shore, key=score)
    assert score((x, y)) >= 4
    queue_warp(game, *map_id, x - 4, y - 4)
    game.tick(300)
    assert game.read("wMapGroup", 2) == bytes(map_id)
    assert (game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4) == (x, y)


@pytest.fixture(scope="module")
def shore_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        warp_to_shore(game, CHERRYGROVE)
        return game.save_state()

def next_to_land(game, x, y):
    """A spot by land (any side, not diagonally) or by a spot with no block:
    a player who isn't surfing could stand there and face a spawn on x, y."""
    bank, address = game.symbol("CollisionPermissionTable")
    perms = game.gb.memory[bank, address:address + 256]
    sides = (collision_at(game, x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
    return any(c == 0xFF or perms[c] & 0xF == 0 for c in sides)  # LAND_TILE


def open_water(game):
    """A water spot with no land on any side."""
    w, h = game.read("wMapWidth")[0], game.read("wMapHeight")[0]
    for y in range(4, 4 + 2 * h):
        for x in range(4, 4 + 2 * w):
            if collision_at(game, x, y) == COLL_WATER and not next_to_land(game, x, y):
                return x, y
    raise AssertionError("no open water")


def test_map_ground_follows_its_wild_tables(route_state, town_state):
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wWildSpawnGround")[0] == SPAWN_ON_WATER
        game.load_state(route_state)
        assert game.read("wWildSpawnGround")[0] & SPAWN_ON_LAND


@pytest.mark.parametrize("coll, ground, ok", [
    (COLL_WATER, SPAWN_ON_WATER, True),
    (COLL_WATER, SPAWN_ON_LAND, False),
    (COLL_WATER, SPAWN_ON_LAND | SPAWN_ON_WATER, True),
    (COLL_TALL_GRASS, SPAWN_ON_LAND, True),
    (COLL_TALL_GRASS, SPAWN_ON_WATER, False),
    (COLL_WHIRLPOOL, SPAWN_ON_WATER, False),
    (COLL_WATERFALL, SPAWN_ON_WATER, False),
])
def test_spawn_ground_is_land_or_plain_water(shore_state, coll, ground, ok):
    with Game() as game:
        game.load_state(shore_state)
        x, y = open_water(game)
        game.write("wWildSpawnGround", bytes((ground,)))
        assert game.call("IsSpawnGround", A=coll, D=x, E=y)["zero"] == ok


def test_shore_water_is_no_spawn_ground(shore_state):
    """Not water by land (IsOpenWater), where a player who isn't surfing
    could face a spawn: by the player, it's the water they face."""
    with Game() as game:
        game.load_state(shore_state)
        game.write("wWildSpawnGround", bytes((SPAWN_ON_WATER,)))
        x, y = game.read("wXCoord")[0] + 4, game.read("wYCoord")[0] + 4  # on land, by water
        checked = 0
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            if collision_at(game, x + dx, y + dy) == COLL_WATER:
                assert not game.call("IsSpawnGround", A=COLL_WATER, D=x + dx, E=y + dy)["zero"]
                checked += 1
        assert checked
        w, h = game.read("wMapWidth")[0], game.read("wMapHeight")[0]
        water = [(x, y) for y in range(4, 4 + 2 * h, 3) for x in range(4, 4 + 2 * w, 3)
                 if collision_at(game, x, y) == COLL_WATER]
        assert any(next_to_land(game, *p) for p in water) and not all(next_to_land(game, *p) for p in water)
        for x, y in water:
            assert game.call("IsOpenWater", D=x, E=y)["carry"] == next_to_land(game, x, y), (x, y)


def test_spawns_come_on_water_with_water_species(shore_state):
    with Game() as game:
        game.load_state(shore_state)
        found = spawns(game)
        assert found
        for index, obj in found:
            assert obj[MOVEMENT] == SPRITEMOVEDATA_WILDSPAWN_SWIM, index
            assert collision_at(game, obj[X], obj[Y]) == COLL_WATER, (obj[X], obj[Y])
            assert not next_to_land(game, obj[X], obj[Y]), (obj[X], obj[Y])
            assert (obj[SPECIES] | obj[SPECIES + 1] << 8) & ~SPAWN_SHINY in CHERRYGROVE_WATER_MONS


def test_spawns_on_a_map_with_both_take_their_spots_ground(town_state):
    """On a map with land and water wild Pokémon, each spawn swims if it came
    on water, and walks if on grass."""
    kinds = set()
    with Game() as game:
        game.load_state(town_state)
        for _ in range(3):
            warp_to_shore(game, ROUTE_6, grass=True)
            for index, obj in spawns(game):
                coll = collision_at(game, obj[X], obj[Y])
                if obj[MOVEMENT] == SPRITEMOVEDATA_WILDSPAWN_SWIM:
                    assert coll == COLL_WATER, (obj[X], obj[Y])
                else:  # (it may have walked off its grass)
                    assert obj[MOVEMENT] == SPRITEMOVEDATA_WILDSPAWN
                    assert coll != COLL_WATER, (obj[X], obj[Y])
                kinds.add(obj[MOVEMENT])
    assert kinds == {SPRITEMOVEDATA_WILDSPAWN, SPRITEMOVEDATA_WILDSPAWN_SWIM}

def test_water_spawns_stay_on_water(shore_state):
    """A spawn on water swims (SWIMMING) and never steps onto land, nor onto
    a whirlpool, waterfall or current, nor next to land: a player who isn't
    surfing can never face it."""
    with Game() as game:
        game.load_state(shore_state)
        make_wanderers(game)  # none charges the player and starts a battle
        bank, base = game.symbol("wObjectStructs")
        length = game.symbol("wObject1Struct")[1] - base
        seen = set()
        moved = False
        for _ in range(240):
            game.tick(4)
            for index, obj in spawns(game):
                if obj[STRUCT_ID] == 0xFF:
                    continue
                struct = game.gb.memory[bank, base + obj[STRUCT_ID] * length:base + (obj[STRUCT_ID] + 1) * length]
                if not struct[0]:
                    continue  # one whose time is up, caught mid-removal (the calls here make frames run long)
                assert struct[OBJECT_PALETTE] & SWIMMING
                spot = (struct[OBJECT_MAP_X], struct[OBJECT_MAP_Y])
                assert collision_at(game, *spot) == COLL_WATER, spot
                assert not next_to_land(game, *spot), spot
                moved |= (index, spot) not in seen and any(i == index for i, _ in seen)
                seen.add((index, spot))
        assert not game.read("wBattleMode")[0]
        assert moved, seen  # one did swim about


@pytest.mark.parametrize("swim", [True, False], ids=["water", "land"])
def test_a_spawn_moving_away_keeps_its_ground(town_state, swim):
    """A teleporter's new spot (WildSpawnNewSpot) is on its own ground, though
    the map has both: water for one on water, land for one on land."""
    with Game() as game:
        game.load_state(town_state)
        warp_to_shore(game, ROUTE_6, grass=True)
        assert game.read("wWildSpawnGround")[0] == SPAWN_ON_LAND | SPAWN_ON_WATER
        index, _ = spawns(game)[0]
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + MOVEMENT] = SPRITEMOVEDATA_WILDSPAWN_SWIM if swim else SPRITEMOVEDATA_WILDSPAWN
        game.gb.memory[bank, start + STATE] = game.gb.memory[bank, start + STATE] & ~0xF | OW_TELEPORTER
        land = {COLL_TALL_GRASS, COLL_LONG_GRASS}
        moved = 0
        for _ in range(12):
            before = map_object(game, index)[0]
            game.call("WildSpawnNewSpot", writes={"hLastTalked": bytes((index,))})
            obj = map_object(game, index)[0]
            assert game.read("wWildSpawnGround")[0] == SPAWN_ON_LAND | SPAWN_ON_WATER  # put back
            if (obj[X], obj[Y]) != (before[X], before[Y]):
                moved += 1
                coll = collision_at(game, obj[X], obj[Y])
                assert coll == COLL_WATER if swim else coll in land, (obj[X], obj[Y], hex(coll))
                assert not (swim and next_to_land(game, obj[X], obj[Y])), (obj[X], obj[Y])
        assert moved


# the ground quota (GetQuotaSpawnGround, CullOffGroundSpawns): on a map with
# both, at most MAX_OFF_GROUND_SPAWNS spawns are on the ground the player isn't on
MAX_OFF_GROUND_SPAWNS = 1
SPAWN_PLAYER_ON_WATER = 1 << 2


@pytest.fixture(scope="module")
def both_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        warp_to_shore(game, ROUTE_6, grass=True)
        assert game.read("wWildSpawnGround")[0] == SPAWN_ON_LAND | SPAWN_ON_WATER
        return game.save_state()


def set_player_on(game, water):
    """GetPlayerSpawnGround returns water or land (ld a, n / ret)."""
    patch_returns(game, "GetPlayerSpawnGround", [0x3E, SPAWN_ON_WATER if water else SPAWN_ON_LAND, 0xC9])


def test_player_ground_is_the_maps_tile_at_their_spot(shore_state):
    """From the map, not wPlayerTileCollision (stale on map entry)."""
    with Game() as game:
        game.load_state(shore_state)
        assert not game.read("wWildSpawnGround")[0] & SPAWN_PLAYER_ON_WATER  # noted on entry: land
        game.write("wPlayerTileCollision", bytes((COLL_WATER,)))
        assert game.call("GetPlayerSpawnGround")["A"] == SPAWN_ON_LAND
        x, y = open_water(game)
        game.write("wXCoord", bytes((x - 4,)))
        game.write("wYCoord", bytes((y - 4,)))
        game.write("wPlayerTileCollision", bytes((COLL_FLOOR,)))
        out = game.call("GetPlayerSpawnGround", D=0x12, E=0x34, HL=0x5678)
        assert out["A"] == SPAWN_ON_WATER
        assert (out["D"], out["E"], out["HL"]) == (0x12, 0x34, 0x5678)


def set_ground(game, index, water):
    _, (bank, start) = map_object(game, index)
    game.gb.memory[bank, start + MOVEMENT] = SPRITEMOVEDATA_WILDSPAWN_SWIM if water else SPRITEMOVEDATA_WILDSPAWN


def off_ground(game, water):
    """The spawns not going away on the ground the player isn't on."""
    other = SPRITEMOVEDATA_WILDSPAWN if water else SPRITEMOVEDATA_WILDSPAWN_SWIM
    return [i for i, o in spawns(game) if o[MOVEMENT] == other and not o[MODS] & OW_RESET]


@pytest.mark.parametrize("water", [False, True], ids=["on_land", "on_water"])
def test_quota_ground_is_the_players_once_one_is_on_the_other(both_state, water):
    mine, other = (SPAWN_ON_WATER, SPAWN_ON_LAND) if water else (SPAWN_ON_LAND, SPAWN_ON_WATER)
    with Game() as game:
        game.load_state(both_state)
        set_player_on(game, water)
        found = [i for i, _ in spawns(game)]
        assert len(found) >= 2
        for index in found:
            set_ground(game, index, water)
        assert game.call("GetQuotaSpawnGround")["A"] == mine | other
        set_ground(game, found[0], not water)
        assert game.call("GetQuotaSpawnGround")["A"] == mine
        _, (bank, start) = map_object(game, found[0])
        game.gb.memory[bank, start + MODS] |= OW_RESET  # going away: doesn't count
        assert game.call("GetQuotaSpawnGround")["A"] == mine | other
        # a map with one ground has no quota
        game.gb.memory[bank, start + MODS] &= ~OW_RESET
        game.write("wWildSpawnGround", bytes((other,)))
        assert game.call("GetQuotaSpawnGround")["A"] == other


def test_quota_keeps_off_ground_spawns_to_one(both_state):
    """Coming in, at most one spawn is on water while the player is on land,
    and at most one on land while they're on water."""
    with Game() as game:
        game.load_state(both_state)
        assert len(off_ground(game, False)) <= MAX_OFF_GROUND_SPAWNS
        for water in (False, True):
            for index, _ in spawns(game):
                game.call("RemoveWildSpawn", A=index)
            set_player_on(game, water)
            game.call("CullOffGroundSpawns")  # (none to cull: it notes the ground)
            mine = 0
            for _ in range(40):
                step(game)
                assert len(off_ground(game, water)) <= MAX_OFF_GROUND_SPAWNS
                mine = max(mine, len(spawns(game)) - len(off_ground(game, water)))
            assert mine >= 2, water


def test_surfing_culls_off_screen_spawns_on_the_other_ground(both_state):
    """A step after the player's ground changes, the spawns off screen on the
    ground they left go, but not shiny ones, nor ones in view, nor ones on the
    new ground; the ground is noted, so the next step culls none."""
    with Game() as game:
        game.load_state(both_state)
        fill(game)
        found = [i for i, _ in bring_spawns_on_screen(game)]
        assert len(found) >= 4, found
        shown, gone, shiny, swimmer = found[:4]
        for index in found:
            set_ground(game, index, False)
        set_ground(game, swimmer, True)
        for index in (gone, shiny, swimmer):
            take_off_screen(game, index)
        make_shiny(game, shiny)
        assert not game.read("wWildSpawnGround")[0] & SPAWN_PLAYER_ON_WATER
        set_player_on(game, True)
        game.call("WildSpawnStep")
        left = {i for i, _ in spawns(game)}
        assert gone not in left
        assert {shown, shiny, swimmer} <= left
        assert game.read("wWildSpawnGround")[0] & SPAWN_PLAYER_ON_WATER
        # noted: another off-screen land spawn stays
        take_off_screen(game, shown)
        game.call("CullOffGroundSpawns")
        assert shown in {i for i, _ in spawns(game)}
        # back on land: the off-screen swimmer goes, the shiny land one stays
        set_player_on(game, False)
        game.call("CullOffGroundSpawns")
        left = {i for i, _ in spawns(game)}
        assert swimmer not in left and {shown, shiny} <= left
        assert not game.read("wWildSpawnGround")[0] & SPAWN_PLAYER_ON_WATER


def test_one_ground_map_culls_nothing_on_a_ground_change(shore_state):
    """Cherrygrove has only water wild Pokémon: no quota, so stopping surfing
    takes none of them away."""
    with Game() as game:
        game.load_state(shore_state)
        found = [i for i, _ in spawns(game)]
        assert found
        for index, obj in spawns(game):
            if obj[STRUCT_ID] != 0xFF:
                take_off_screen(game, index)
        set_player_on(game, True)
        game.call("CullOffGroundSpawns")
        set_player_on(game, False)
        game.call("CullOffGroundSpawns")
        assert [i for i, _ in spawns(game)] == found
        assert game.read("wWildSpawnGround")[0] == SPAWN_ON_WATER


# idle spawns (WildSpawnIdleFrame): while the player takes no step
IDLE_FRAMES, TELL_FRAMES, DIVE_FRAMES, POOF_FRAMES = 120, 60, 24, 16  # WILD_SPAWN_*_FRAMES
LIFETIME, AGE = 15, 0x10  # WILD_SPAWN_LIFETIME, WILD_SPAWN_AGE (MAPOBJECT_TIMEOFDAY's high nibble)
PENDING_IDLE = 1 << 4  # WILD_SPAWN_PENDING_IDLE_F
SPAWN_TELL = 1 << 7  # SPAWN_TELL_F, in MAPOBJECT_SPAWN_LEVEL
SPOT_ON_SCREEN = 1 << 7  # SPAWN_SPOT_ON_SCREEN_F, in FindSpawnSpot's e
SPAWN_EMOTE_TIMER = 0x27  # wSpawnEmoteTimer
SPAWN_EMOTE_TILE = 0xF8


def emote_tiles(game):
    """The spawn emote's 4 tiles (LoadSpawnEmoteGFX), in VRAM bank 1."""
    start = 0x8000 + SPAWN_EMOTE_TILE * 16
    return bytes(game.gb.memory[1, start:start + 4 * 16])


def emote_gfx(name):
    from pathlib import Path
    return (Path(__file__).resolve().parents[2] / "gfx" / "emotes" / f"{name}.2bpp").read_bytes()


def on_screen(game, x, y):
    """Map object coordinates x, y are on screen (SpawnPuffOnScreen's)."""
    left, top = game.read("wXCoord")[0], game.read("wYCoord")[0]
    return left <= x <= left + 9 and top <= y <= top + 8


def player_distance(game, x, y):
    return max(abs(x - game.read("wXCoord")[0] - 4), abs(y - game.read("wYCoord")[0] - 4))


def set_idle(game, frames):
    game.write("hWildSpawnIdle", bytes((frames,)))


@pytest.fixture(scope="module")
def grass_state(route_state):
    """Standing among Route 1's grass, with the map name sign gone."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        return game.save_state()


def test_idle_spots_are_on_screen_away_from_the_player(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        found = 0
        for _ in range(40):
            out = game.call("FindSpawnSpot", D=16, E=3 | SPOT_ON_SCREEN)
            if out["carry"]:
                continue
            found += 1
            x, y = out["D"], out["E"]
            assert on_screen(game, x, y), (x, y)
            assert player_distance(game, x, y) >= 3, (x, y)
            assert collision_at(game, x, y) in (COLL_TALL_GRASS, COLL_LONG_GRASS), (x, y)
        assert found


def test_idle_tick_ages_the_spawns_and_asks_for_one_on_screen(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        for index, _ in spawns(game)[1:]:
            game.call("RemoveWildSpawn", A=index)
        set_idle(game, 0)
        (index, obj), = spawns(game)

        def idle_frame(frames, pending=0):
            # (stored at entry: the game's own frames count too)
            return game.call("WildSpawnIdleFrame", reads=(("hWildSpawnIdle", 1), ("wWildSpawnStepPending", 1)),
                             writes={"hWildSpawnIdle": bytes((frames,)), "wWildSpawnStepPending": bytes((pending,))})

        out = idle_frame(50)
        assert out["hWildSpawnIdle"][0] == 51 and out["wWildSpawnStepPending"][0] == 0
        assert map_object(game, index)[0][TIMEOFDAY] == obj[TIMEOFDAY]
        out = idle_frame(IDLE_FRAMES - 1)
        assert out["hWildSpawnIdle"][0] == 0
        assert out["wWildSpawnStepPending"][0] == PENDING_RESPAWN | PENDING_IDLE
        assert map_object(game, index)[0][TIMEOFDAY] == obj[TIMEOFDAY] - AGE
        # a search already going is left as it is (it ages all the same)
        out = idle_frame(IDLE_FRAMES - 1, PENDING_RESPAWN)
        assert out["wWildSpawnStepPending"][0] == PENDING_RESPAWN
        assert map_object(game, index)[0][TIMEOFDAY] == obj[TIMEOFDAY] - 2 * AGE
        # no room: none asked for
        game.write("wWildSpawnStepPending", b"\x00")
        fill(game)
        out = idle_frame(IDLE_FRAMES - 1)
        assert out["wWildSpawnStepPending"][0] == 0


def test_frenzy_musk_asks_for_an_idle_spawn_twice_as_often(grass_state):
    """Halfway through the count, one more is asked for with the Frenzy Musk;
    the spawns still age only once a full count (they last as long)."""
    with Game() as game:
        game.load_state(grass_state)
        for index, _ in spawns(game)[1:]:
            game.call("RemoveWildSpawn", A=index)
        (index, obj), = spawns(game)

        def idle_frame(frames, slots):
            return game.call("WildSpawnIdleFrame", reads=(("hWildSpawnIdle", 1), ("wWildSpawnStepPending", 1)),
                             writes={"hWildSpawnIdle": bytes((frames,)), "wWildSpawnStepPending": b"\x00",
                                     "wModSlots": slots})

        half = IDLE_FRAMES // 2 - 1
        out = idle_frame(half, bytes(4))
        assert out["hWildSpawnIdle"][0] == half + 1 and out["wWildSpawnStepPending"][0] == 0
        out = idle_frame(half, FRENZY_MUSK_SLOTS)
        assert out["hWildSpawnIdle"][0] == half + 1  # the count goes on
        assert out["wWildSpawnStepPending"][0] == PENDING_RESPAWN | PENDING_IDLE
        assert map_object(game, index)[0][TIMEOFDAY] == obj[TIMEOFDAY]  # no age
        out = idle_frame(IDLE_FRAMES - 1, FRENZY_MUSK_SLOTS)
        assert out["hWildSpawnIdle"][0] == 0
        assert out["wWildSpawnStepPending"][0] == PENDING_RESPAWN | PENDING_IDLE
        assert map_object(game, index)[0][TIMEOFDAY] == obj[TIMEOFDAY] - AGE


def test_a_step_starts_the_idle_count_again(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        out = game.call("WildSpawnStep", reads=(("hWildSpawnIdle", 1), ("wWildSpawnStepPending", 1)),
                        writes={"hWildSpawnIdle": b"\x64",
                                "wWildSpawnStepPending": bytes((PENDING_RESPAWN | PENDING_IDLE,))})
        assert out["hWildSpawnIdle"][0] == 0
        assert not out["wWildSpawnStepPending"][0] & PENDING_IDLE  # a walking one's search now


def test_walking_brings_no_idle_ticks(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        repel_on(game)  # no spawn in the way (the ticks count all the same)
        ticks = [0]
        game.gb.hook_register(*game.symbol("AgeWildSpawns"), lambda _: ticks.__setitem__(0, ticks[0] + 1), None)
        spots = [game.read("wXCoord")[0]]
        for button in ("right", "left") * 3:
            game.gb.button_press(button)
            game.tick(64)  # 4 steps
            game.gb.button_release(button)
            spots.append(game.read("wXCoord")[0])
        game.tick(8)
        assert all(a != b for a, b in zip(spots, spots[1:])), spots  # it walked each way
        assert game.read("wBattleMode")[0] == 0
        assert ticks[0] == 0


def test_standing_still_brings_a_spawn_with_a_tell_then_a_puff(grass_state):
    """Every IDLE_FRAMES frames of standing, one more comes in on screen:
    hidden, first its tell (a rustle, TELL_FRAMES), then its puff."""
    with Game() as game:
        game.load_state(grass_state)
        make_wanderers(game)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        set_idle(game, IDLE_FRAMES - 3)
        game.until(lambda: spawns(game), limit=IDLE_FRAMES, step=1)
        (index, obj), = spawns(game)
        assert obj[LEVEL] & SPAWN_TELL
        assert on_screen(game, obj[X], obj[Y]) and player_distance(game, obj[X], obj[Y]) >= 3
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF | SPAWN_EMOTE_SHOWN,
                   limit=30, step=1)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        assert emote_tiles(game) == emote_gfx("rustle")
        assert player_byte(game, SPAWN_EMOTE_TIMER) >= TELL_FRAMES - 2
        game.tick(3)
        assert len(emote_structs(game)) == 1
        frames = game.until(lambda: player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF,
                            limit=TELL_FRAMES + 10, step=1)
        assert frames >= TELL_FRAMES - 5
        assert not map_object(game, index)[0][LEVEL] & SPAWN_TELL
        assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE  # still hidden for its puff
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=10, step=1)
        assert emote_tiles(game) == emote_gfx("puff")
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=POOF_FRAMES + 10, step=1)
        assert not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE  # shown
        assert emote_structs(game) == []
        assert game.read("wBattleMode")[0] == 0


def test_no_battle_until_the_rustle_and_puff_have_shown_the_spawn(grass_state):
    """Touching a new spawn while it is hidden for its tell (the rustle) or
    puff starts no battle; once it is in view, touching it does."""
    with Game() as game:
        game.load_state(grass_state)
        make_wanderers(game)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        set_idle(game, IDLE_FRAMES - 3)
        game.until(lambda: spawns(game), limit=IDLE_FRAMES, step=1)
        (index, _), = spawns(game)
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + MODS] |= OW_TIMID  # it doesn't walk into the player itself
        game.hook("StartBattle")
        hidden = 0
        while map_object(game, index)[0][STRUCT_ID] == 0xFF:  # its sprite is built a stage a frame
            assert hidden < 10  # (nothing to touch yet: no object struct)
            game.tick(1)
            hidden += 1
        struct_id = map_object(game, index)[0][STRUCT_ID]
        bank, base = game.symbol("wObjectStructs")
        struct = base + struct_id * (game.symbol("wObject1Struct")[1] - base)

        def bump():
            game.call("WildSpawnBumpCheck", B=struct >> 8, C=struct & 0xFF)

        while object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE:
            assert hidden < TELL_FRAMES + POOF_FRAMES + 40
            bump()  # (the game runs to its next frame first: it may show it meanwhile)
            shown = not object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
            assert player_byte(game, SPAWN_EVENT) == (WILDSPAWN_EVENT_TOUCH | index if shown else 0)
            set_player_byte(game, SPAWN_EVENT, 0)
            hidden += 1
        assert hidden >= TELL_FRAMES  # the whole rustle, then the puff
        game.tick(2)
        assert "StartBattle" not in game.hits
        assert [i for i, _ in spawns(game)] == [index]
        bump()  # in view: now it does
        assert player_byte(game, SPAWN_EVENT) == WILDSPAWN_EVENT_TOUCH | index
        game.until(lambda: "StartBattle" in game.hits, limit=600)


def test_pressing_a_on_a_hidden_spawn_starts_no_battle(route_state):
    with Game() as game:
        game.load_state(route_state)
        _, obj = bring_spawns_on_screen(game)[0]
        struct_id = obj[STRUCT_ID]
        bank, base = game.symbol("wObjectStructs")
        flags = base + struct_id * (game.symbol("wObject1Struct")[1] - base) + OBJECT_FLAGS1
        game.gb.memory[bank, flags] |= INVISIBLE
        call = dict(writes={"hObjectStructIndex": bytes((struct_id,))})
        assert not game.call("ObjectEventTypeArray.wildspawn", **call)["carry"]
        game.gb.memory[bank, flags] &= ~INVISIBLE
        assert game.call("ObjectEventTypeArray.wildspawn", **call)["carry"]


def test_standing_still_fills_the_map_a_spawn_a_tick(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        make_wanderers(game)
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        spot = player_spot(game)
        counts = []
        for _ in range(8):
            game.tick(IDLE_FRAMES)
            counts.append(len(spawns(game)))
        assert all(b - a in (0, 1) for a, b in zip([0] + counts, counts)), counts
        assert counts[-1] >= 3, counts
        assert player_spot(game) == spot  # no step taken


def test_idle_respawn_waits_while_an_emote_is_up(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        found = spawns(game)
        # the puff goes on one in view (one off screen has none: its emote is dropped)
        shown = next(i for i, obj in found if obj[STRUCT_ID] != 0xFF)
        index = next(i for i, _ in found if i != shown)
        game.call("RemoveWildSpawn", A=index)
        before = len(spawns(game))
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN | PENDING_IDLE,)))
        set_player_byte(game, SPAWN_EMOTE, shown | SPAWN_EMOTE_POOF)
        tries = [0]
        game.gb.hook_register(*game.symbol("CheckSpawnSpot"), lambda _: tries.__setitem__(0, tries[0] + 1), None)
        for _ in range(4):
            game.call("WildSpawnFrame")
        assert game.read("wWildSpawnStepPending")[0] == PENDING_RESPAWN | PENDING_IDLE  # no round spent
        assert tries[0] == 0 and len(spawns(game)) == before
        set_player_byte(game, SPAWN_EMOTE, 0)
        for _ in range(3):
            game.call("WildSpawnFrame")
            if not game.read("wWildSpawnStepPending")[0] & PENDING_RESPAWN:
                break
        assert not game.read("wWildSpawnStepPending")[0] & (PENDING_RESPAWN | PENDING_IDLE)
        assert tries[0]


def test_spawns_go_after_their_lifetime_but_shiny_ones_stay(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        found = spawns(game)
        assert len(found) >= 2
        set_idle(game, 0)  # no tick of the game's own meanwhile
        shiny = found[0][0]
        make_shiny(game, shiny)
        for index, _ in found:
            _, (bank, start) = map_object(game, index)
            game.gb.memory[bank, start + TIMEOFDAY] = 0xFF  # as new: all its ticks left, always shown
        game.write("wWildSpawnStepPending", b"\x00")
        for _ in range(LIFETIME - 1):
            game.call("AgeWildSpawns", writes={"hWildSpawnIdle": b"\x00"})  # (no tick of the game's own)
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_RESET
        for index, _ in found[1:]:
            obj = map_object(game, index)[0]
            assert obj[TIMEOFDAY] == AGE | 0xF and not obj[MODS] & OW_RESET
        game.call("AgeWildSpawns", writes={"hWildSpawnIdle": b"\x00"})
        assert game.read("wWildSpawnStepPending")[0] & PENDING_RESET
        for index, _ in found[1:]:
            obj = map_object(game, index)[0]
            assert obj[TIMEOFDAY] == 0xF and obj[MODS] & OW_RESET
        obj = map_object(game, shiny)[0]
        assert obj[TIMEOFDAY] == 0xFF and not obj[MODS] & OW_RESET
        game.call("AgeWildSpawns", writes={"hWildSpawnIdle": b"\x00"})  # going already: left as it is
        for index, _ in found[1:]:
            assert map_object(game, index)[0][TIMEOFDAY] == 0xF


@pytest.mark.parametrize("water", [False, True], ids=["land", "water"])
@pytest.mark.parametrize("tell", [False, True], ids=["going", "tell"])
def test_water_spawns_dive_and_ripple(grass_state, shore_state, water, tell):
    """A spawn going away puffs, or dives (a ripple) on water; a standing
    player's new one shows a rustle, or a ripple on water, before its puff."""
    with Game() as game:
        game.load_state(shore_state if water else grass_state)
        keep_spawns_harmless(game)  # no battle holds the emote up
        if water:
            game.until(lambda: any(o[STRUCT_ID] != 0xFF for _, o in spawns(game)), limit=600)
            index = next(i for i, o in spawns(game) if o[STRUCT_ID] != 0xFF)
        else:
            index, _ = bring_spawns_on_screen(game)[0]
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        _, (bank, start) = map_object(game, index)
        if tell:
            game.gb.memory[bank, start + LEVEL] |= SPAWN_TELL
        else:
            game.gb.memory[bank, start + MODS] |= OW_RESET
        set_player_byte(game, SPAWN_EMOTE, index | SPAWN_EMOTE_POOF)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=10, step=1)
        gfx = ("ripple" if water else "rustle") if tell else ("ripple" if water else "puff")
        frames = TELL_FRAMES if tell else DIVE_FRAMES if water else POOF_FRAMES
        assert emote_tiles(game) == emote_gfx(gfx)
        assert frames - 2 <= player_byte(game, SPAWN_EMOTE_TIMER) <= frames
        game.until(lambda: not player_byte(game, SPAWN_EMOTE) & SPAWN_EMOTE_SHOWN, limit=frames + 10, step=1)
        obj = map_object(game, index)[0]
        if tell:
            assert obj[SPRITE] and player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_POOF  # its puff next
        else:
            assert obj[SPRITE] == 0  # gone


def swim_ripple_gfx(game):
    """SwimRippleGFX: the last 4 rows of the bottom tiles (left, right) as it
    stands, then as it walks or bobs."""
    bank, address = game.symbol("SwimRippleGFX")
    gfx = bytes(game.gb.memory[bank, address:address + 2 * 16])
    return gfx[:16], gfx[16:]


def with_ripple(tiles, ripple):
    """A swimming spawn's 24 tiles (AddSwimRipple) from a land one's: 3/4 of
    it shows (12 rows), over the ripple."""
    out = bytearray(tiles)
    stand, walk = ripple
    for d in range(3):  # down, up, side
        s, w = d * 4 * 16, (12 + d * 4) * 16
        for col in range(2):
            bottom = s + 32 + col * 16
            out[bottom + 8:bottom + 16] = stand[col * 8:col * 8 + 8]
            # its walking frame, a pixel lower
            top, bottom = w + col * 16, w + 32 + col * 16
            out[bottom:bottom + 16] = bytes(tiles[top + 14:top + 16]) + bytes(tiles[bottom:bottom + 14])
            out[top:top + 16] = b"\x00\x00" + bytes(tiles[top:top + 14])
            out[bottom + 8:bottom + 16] = walk[col * 8:col * 8 + 8]
    return bytes(out)


def test_swimming_spawn_sprite_has_its_ripple(town_state):
    """A spawn on water shows 3/4 of itself over a white ripple, and its
    walking frames sit a pixel lower over the ripple's second frame (its bob);
    a land spawn's tiles are unchanged."""
    key = min(CHERRYGROVE_WATER_MONS)
    with Game() as game:
        game.load_state(town_state)
        ripple = swim_ripple_gfx(game)
        assert ripple[0] != ripple[1] and any(ripple[0]) and any(ripple[1])
        built = {}
        for movement in (SPRITEMOVEDATA_WILDSPAWN, SPRITEMOVEDATA_WILDSPAWN_SWIM):
            game.call("DecompressSpawnSprite", HL=key)
            game.call("FinishSpawnSprite", A=movement)
            built[movement] = built_tiles(game)
        land = built[SPRITEMOVEDATA_WILDSPAWN]
        assert any(land[2 * 16:4 * 16])  # its bottom half has pixels to hide
        assert built[SPRITEMOVEDATA_WILDSPAWN_SWIM] == with_ripple(land, ripple)


def test_swimming_spawn_in_vram_has_its_ripple(shore_state):
    with Game() as game:
        game.load_state(shore_state)
        make_wanderers(game)
        game.until(lambda: any(o[STRUCT_ID] != 0xFF for _, o in spawns(game)), limit=600)
        stand, walk = swim_ripple_gfx(game)
        checked = 0
        for _, obj in spawns(game):
            if obj[STRUCT_ID] == 0xFF:
                continue
            tile = object_struct(game, obj[STRUCT_ID])[OBJECT_SPRITE_TILE]
            if tile & 0x80:
                continue  # VRAM bank 0: no walking frames
            for d in range(3):
                for col in range(2):  # its bottom tiles' last 4 rows
                    start = 0x8000 + (tile + d * 4 + 2 + col) * 16 + 8
                    assert bytes(game.gb.memory[1, start:start + 8]) == stand[col * 8:col * 8 + 8]
                    start += 0x800  # its walking frame (vTiles1)
                    assert bytes(game.gb.memory[1, start:start + 8]) == walk[col * 8:col * 8 + 8]
            checked += 1
        assert checked


def test_land_and_water_spawns_dont_share_a_sprite_slot(route_state):
    """A spawn on water doesn't share a land spawn's sprite slot (its tiles
    have no ripple), even of the same species."""
    with Game() as game:
        game.load_state(route_state)
        index, obj = spawns(game)[0]
        key = obj[SPECIES] | obj[SPECIES + 1] << 8
        free = game.call("FindFreeSpawnSlot")["A"]
        assert free != index
        _, (bank, start) = map_object(game, free)
        for movement, shared in ((SPRITEMOVEDATA_WILDSPAWN, True), (SPRITEMOVEDATA_WILDSPAWN_SWIM, False)):
            game.gb.memory[bank, start + MOVEMENT] = movement
            out = game.call("FindSpawnSlotWithKey", B=start >> 8, C=start & 0xFF, D=key >> 8, E=key & 0xFF)
            assert out["carry"] != shared
            if shared:
                assert out["A"] == obj[SPRITE] - SPRITE_SPAWN_1


@pytest.mark.parametrize("swim, vram0, counter, tiles", [
    (True, False, 0x10, (0x8C, 0x8D, 0x8E, 0x8F)),  # bobbing: its walking frame
    (True, False, 0x00, (0x0C, 0x0D, 0x0E, 0x0F)),
    (False, False, 0x10, (0x0C, 0x0D, 0x0E, 0x0F)),  # a land one stands still
    (True, True, 0x10, (0x0C, 0x0D, 0x0E, 0x0F)),  # bank 0: no walking frames
])
def test_swimming_spawn_bobs_as_it_stands(town_state, swim, vram0, counter, tiles):
    with Game() as game:
        game.load_state(town_state)
        start = game.symbol("wObject11Struct")[1]
        struct = bytearray(0x28)
        struct[0x00] = 1  # a sprite
        struct[OBJECT_MOVEMENT_TYPE] = SPRITEMOVEDATA_WILDSPAWN_SWIM if swim else SPRITEMOVEDATA_WILDSPAWN
        struct[OBJECT_SPRITE_TILE] = 12 | (0x80 if vram0 else 0)
        struct[OBJECT_FACING] = FACING_STEP_DOWN_0
        oam = game.call("InitSprites.InitSprite", B=start >> 8, C=start & 0xFF,
                        writes={"hUsedSpriteIndex": b"\x00", "hVBlankCounter": bytes((counter,)),
                                "wObject11Struct": bytes(struct)},
                        reads=[("wShadowOAM", 16)])["wShadowOAM"]
        assert tuple(oam[i + 2] for i in range(0, 16, 4)) == tiles


def test_a_tell_doesnt_change_the_spawns_level(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        index, _ = spawns(game)[0]
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + LEVEL] = 9 | SPAWN_TELL
        game.gb.memory[bank, start + MODS] = 0
        game.call("WildSpawnLoadBattle", writes={"hLastTalked": bytes((index,))})
        assert game.read("wCurPartyLevel")[0] == 9
        set_party(game, [10])
        game.write("wRepelEffect", b"\x10")
        assert game.call("WildSpawnBrain.Repelled", B=start >> 8, C=start & 0xFF)["carry"]  # weaker, as 9


def test_a_spawn_shown_with_no_puff_drops_its_tell(route_state):
    with Game() as game:
        game.load_state(route_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        index = new_spawn_at(game, 6, 0)  # in the structs' range, off screen
        _, (bank, start) = map_object(game, index)
        game.gb.memory[bank, start + LEVEL] |= SPAWN_TELL
        game.call("ShowNewWildSpawn", A=index)
        assert map_object(game, index)[0][STRUCT_ID] != 0xFF
        assert not map_object(game, index)[0][LEVEL] & SPAWN_TELL
        assert player_byte(game, SPAWN_EMOTE) == 0

SPAWN_EMOTE_QUESTION = 2 << 5


def test_no_emote_is_set_up_on_the_frame_a_sprite_was_copied(route_state):
    """The copy stage (WildSpawnShowFrame) with a weather fade took most of a
    frame: an emote asked for then (a respawn's puff) waits for the next."""
    with Game() as game:
        game.load_state(route_state)
        make_wanderers(game)
        index, _ = bring_spawns_on_screen(game)[0]
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        request = index | SPAWN_EMOTE_QUESTION
        bank, base = game.symbol("wPlayerStruct")
        for frame, shown in ((0x40, False), (0x3F, True)):
            struct = bytearray(game.gb.memory[bank, base:base + 0x28])
            struct[SPAWN_EMOTE], struct[SPAWN_BUILD], struct[SPAWN_BUILD_FRAME] = request, 0, frame
            # (stored at entry: else the game's own frame shows it first)
            game.call("WildSpawnEmoteRequest", raw_writes={"wPlayerStruct": bytes(struct), "hVBlankCounter": b"\x40"})
            if shown:
                assert player_byte(game, SPAWN_EMOTE) == index | SPAWN_EMOTE_SHOWN
            else:
                assert player_byte(game, SPAWN_EMOTE) == request  # still asked for

PLAYERSTEP_CONTINUE = 1 << 5  # PLAYERSTEP_CONTINUE_F, in wPlayerStepFlags


@pytest.mark.parametrize("where, walking, gone", [
    ("off-screen", False, True),  # in the structs' range, just outside the screen
    ("hider", False, True),  # on screen, but unseen: no puff for it
    ("off-screen", True, False),  # mid-step, the scroll may show it: it waits
])
def test_a_going_spawn_with_no_puff_goes_at_once_while_standing(grass_state, where, walking, gone):
    """One whose time is up (or a reset's) but can't have a puff isn't seen
    while the player stands: it goes at once, and doesn't hold up the idle
    spawns' search (WildSpawnFrame waits while any marked one is left)."""
    with Game() as game:
        game.load_state(grass_state)
        game.until(lambda: player_byte(game, SPAWN_EMOTE) == 0, limit=200, step=1)
        index = new_spawn_at(game, 6 if where == "off-screen" else -3, 0 if where == "off-screen" else 2)
        _, (bank, start) = map_object(game, index)
        if where == "hider":
            game.gb.memory[bank, start + STATE] = OW_HIDER  # unseen until the player comes close
        game.call("ShowNewWildSpawn", A=index)
        struct_id = map_object(game, index)[0][STRUCT_ID]
        assert struct_id != 0xFF
        assert player_byte(game, SPAWN_EMOTE) == 0  # no puff for either
        if where == "hider":
            assert object_struct(game, struct_id)[OBJECT_FLAGS1] & INVISIBLE
        game.gb.memory[bank, start + MODS] |= OW_RESET
        out = game.call("WildSpawnResetFrame", reads=(("wWildSpawnStepPending", 1),),
                        writes={"wWildSpawnStepPending": bytes((PENDING_RESET,)),
                                "wPlayerStepFlags": bytes((PLAYERSTEP_CONTINUE if walking else 0,))})
        assert (map_object(game, index)[0][SPRITE] == 0) == gone
        assert out["carry"] == gone


def test_standing_still_keeps_bringing_spawns_past_their_lifetime(grass_state):
    """Spawns go after their lifetime and new ones keep coming: one that went
    off screen or hid once its time was up held up the rest for good (the
    search waits while a marked one is left)."""
    with Game() as game:
        game.load_state(grass_state)
        keep_spawns_harmless(game)  # new ones too: no battle
        placed = [0]
        game.gb.hook_register(*game.symbol("PlaceWildSpawn"), lambda _: placed.__setitem__(0, placed[0] + 1), None)
        spot = player_spot(game)
        # ticks each spawn has stayed marked to go (ones that came a tick apart
        # also go a tick apart, so a reset can be pending tick after tick)
        marked = {}
        for _ in range(3 * LIFETIME):  # 3 lifetimes, a tick at a time
            game.tick(IDLE_FRAMES)
            marked = {i: marked.get(i, 0) + 1 for i, obj in spawns(game) if obj[MODS] & OW_RESET}
            assert max(marked.values(), default=0) < 3, (marked, placed)
        assert placed[0] >= 2 * MAX_WILD_SPAWNS, placed
        assert not game.read("wBattleMode")[0]
        assert player_spot(game) == spot


# The Bug-Catching Contest: its Pokémon (ContestMons) wander like other spawns,
# with no random step encounters, and a battle with one is a contest battle.
BUG_CONTEST_F = 1 << 2  # STATUSFLAGS2_BUG_CONTEST_TIMER_F
BATTLETYPE_CONTEST = 5


def _map_id(name):
    from test_safari_zone_maps import CONSTS
    return CONSTS[name][:2]


def contest_mons(game):
    """[(species index, min, max)] of ContestMons"""
    bank, p = game.symbol("ContestMons")
    mem, out = game.gb.memory, []
    while mem[bank, p] != 0xFF:
        out.append((mem[bank, p + 1] | mem[bank, p + 2] << 8, mem[bank, p + 3], mem[bank, p + 4]))
        p += 5
    return out


PARK_GRASS = (20, 27)  # tall grass in the middle of the park


def no_contest_time_limit(game):
    """CheckBugContestTimer never runs out (and a, ret): the contest's timer
    isn't what's tested here."""
    bank, address = game.symbol("CheckBugContestTimer")
    game.gb.memory[bank, address:address + 2] = [0xA7, 0xC9]


@pytest.fixture(scope="module")
def contest_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        no_contest_time_limit(game)
        park = _map_id("NATIONAL_PARK_BUG_CONTEST")
        queue_warp(game, *park, *PARK_GRASS)
        game.tick(300)
        assert game.read("wMapGroup", 2) == bytes(park)
        assert collision_at(game, PARK_GRASS[0] + 4, PARK_GRASS[1] + 4) in (COLL_TALL_GRASS, COLL_LONG_GRASS)
        assert not spawns(game)  # the park has no wild Pokémon of its own
        # the contest starts here: its Pokémon fill the park as on entry
        game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | BUG_CONTEST_F,)))
        game.write("wParkBallsRemaining", bytes((20,)))
        game.call("SpawnWildMons")
        game.tick(60)
        return game.save_state()


def load_contest(game, state):
    game.load_state(state)
    no_contest_time_limit(game)  # (the ROM isn't in the save state)


def test_contest_spawns_are_contest_mons(contest_state):
    with Game() as game:
        load_contest(game, contest_state)
        assert game.read("wWildSpawnGround")[0] == SPAWN_ON_LAND
        assert not game.call("CheckWildSpawnsAllowed")["carry"]
        found = spawns(game)
        assert found
        table = contest_mons(game)
        for _, obj in found:
            key = (obj[SPECIES] | obj[SPECIES + 1] << 8) & ~SPAWN_SHINY
            level = obj[LEVEL] & 0x7F  # SPAWN_LEVEL_MASK
            assert any(sp == key and lo <= level <= hi for sp, lo, hi in table), (hex(key), level)


def touch_first_spawn(game):
    index, obj = spawns(game)[0]
    set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
    return index, obj


def test_contest_spawn_battle_is_a_contest_battle(contest_state):
    with Game() as game:
        load_contest(game, contest_state)
        _, obj = touch_first_spawn(game)
        game.hook("StartBattle")
        game.until(lambda: "StartBattle" in game.hits, limit=600)
        assert game.read("wBattleType")[0] == BATTLETYPE_CONTEST
        assert game.read("wCurPartyLevel")[0] == obj[LEVEL] & 0x7F


@pytest.mark.parametrize("balls, over", [(0, True), (5, False)])
def test_contest_ends_after_a_spawn_battle_with_no_balls_left(contest_state, balls, over):
    with Game() as game:
        load_contest(game, contest_state)
        # the battle itself is skipped: StartBattle wins at once
        bank, address = game.symbol("StartBattle")
        result = game.symbol("wBattleResult")[1]
        game.gb.memory[bank, address:address + 5] = [0xAF, 0xEA, result & 0xFF, result >> 8, 0xC9]
        game.write("wParkBallsRemaining", bytes((balls,)))
        index, _ = touch_first_spawn(game)
        park = bytes(_map_id("NATIONAL_PARK_BUG_CONTEST"))
        if over:
            game.until(lambda: game.read("wMapGroup", 2) != park, limit=1500, button="a")
            return
        game.until(lambda: map_object(game, index)[0][SPRITE] == 0, limit=600)  # it's gone
        game.tick(600)
        assert game.read("wMapGroup", 2) == park
        assert game.read("wStatusFlags2")[0] & BUG_CONTEST_F


def test_save_continue_keeps_and_respawns_wild_mons(route_state):
    """Saving and restarting (Continue) restores unsaved wild spawn state
    (wWildSpawnGround, wWildSpawnResetX) so existing spawns don't reset on the
    first step at X >= 15 and new spawns continue to appear."""
    with Game() as game:
        game.load_state(route_state)
        warp_to_route(game, x=40, y=6)
        assert game.read("wXCoord")[0] >= RESET_X_STEPS
        before_ground = game.read("wWildSpawnGround")[0]
        assert before_ground & SPAWN_ON_LAND
        before_spawns = spawns(game)
        assert before_spawns

        game.hook("SaveBackupChecksum")
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000, button="a")
        game.tick(120)
        ram, rtc = game.export_cartridge()

    with Game(ram=ram, rtc=rtc) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue", "PlayerEvents"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
        game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
        game.tick(60)

        assert game.read("wWildSpawnGround")[0] == before_ground
        assert game.read("wWildSpawnResetX")[0] == game.read("wXCoord")[0]
        assert player_byte(game, RESET_Y) == game.read("wYCoord")[0]
        assert len(spawns(game)) == len(before_spawns)

        # Taking a step at X >= 15 must not trigger ResetWildSpawns.
        game.hook("ResetWildSpawns")
        game.hits.clear()
        game.press("left", 16, 40)
        assert "ResetWildSpawns" not in game.hits
        assert spawns(game)

        # Clearing existing spawns and waiting idle must spawn new wild mons.
        for index, _ in spawns(game):
            game.call("RemoveWildSpawn", A=index)
        assert not spawns(game)
        game.until(lambda: len(spawns(game)) > 0, limit=1200)
        assert spawns(game)
