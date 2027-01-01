"""Walking scrolls the screen every frame: no frame is dropped at a step's end.

The frame a step ends counts the step (CountStep) and starts the next one,
which loads the map for it (UpdateOverworldMap). The wild spawns' step work
(WildSpawnStep) runs a frame later, and a new spawn's search for a spot
(WILD_SPAWN_TRIES random spots) is spread over the frames after it, never on
the frame a step ends (WildSpawnFrame): all of it in one frame took more than
a frame."""

import pytest

from battle_setup import enter_route1_grass, remove_wild_spawns
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

PENDING_STEP, PENDING_RESET, PENDING_RESPAWN = 1 << 0, 1 << 1, 1 << 2
ROUND = 1 << 6
FRAME_TRIES, TRIES = 16, 48
OFFSCREEN_DISTANCE, NEAR_DISTANCE = 7, 4  # WILD_SPAWN_OFFSCREEN_DISTANCE, WILD_SPAWN_NEAR_DISTANCE
SPAWN_EMOTE, SPAWN_EMOTE_SHOWN = 0x26, 1 << 7  # wSpawnEmote: in the player's object struct
RESET_X_STEPS = 15  # WILD_SPAWN_RESET_X

SCX, SCY = 0xFF43, 0xFF42


def walk(game, button, frames):
    """Hold button; the background scroll each frame."""
    scroll = []
    game.gb.button_press(button)
    try:
        for _ in range(frames):
            game.tick(1)
            scroll.append((game.gb.memory[SCX], game.gb.memory[SCY]))
    finally:
        game.gb.button_release(button)
    game.tick(24)
    return scroll


def dropped(scroll):
    """Frames, between the first and last scroll change, that didn't scroll."""
    changes = [i for i in range(1, len(scroll)) if scroll[i] != scroll[i - 1]]
    return [i for i in range(changes[0], changes[-1] + 1) if scroll[i] == scroll[i - 1]]


def test_walking_drops_no_frames(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(60)
        x = game.read("wXCoord")[0]
        stalls = []
        for _ in range(6):  # 54 steps: respawn tries come up
            for button in ("left", "right"):
                stalls += dropped(walk(game, button, 5 * 16 + 8))
        assert game.read("wXCoord")[0] == x + 1  # it walked (4 left, then 5 right)
        assert stalls == []


def test_spawn_step_runs_the_frame_after_the_step(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(60)
        game.hook("WildSpawnStep")
        game.hook("CountStep")
        step_frame = spawn_frame = None
        game.gb.button_press("left")
        try:
            for frame in range(40):
                game.hits.clear()
                game.tick(1)
                if "CountStep" in game.hits and step_frame is None:
                    step_frame = frame
                    assert "WildSpawnStep" not in game.hits
                    assert game.read("wWildSpawnStepPending")[0] & PENDING_STEP
                if "WildSpawnStep" in game.hits and spawn_frame is None:
                    spawn_frame = frame
        finally:
            game.gb.button_release("left")
        assert step_frame is not None
        assert spawn_frame == step_frame + 1
        assert not game.read("wWildSpawnStepPending")[0] & PENDING_STEP


@pytest.fixture(scope="module")
def route_grass_state(town_state):
    """In Route 1's grass, with no grass battles: the wild spawns stay."""
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)
        for name in ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate"):
            game.write(name, b"\x00")
        game.tick(60)
        return game.save_state()


def test_walking_on_a_route_with_spawns_drops_no_frames(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        stalls = []
        for _ in range(8):  # with the spawns' respawns
            for button in ("left", "right"):
                stalls += dropped(walk(game, button, 4 * 16 + 8))
        assert not game.read("wBattleMode")[0]
        assert stalls == []


def test_walking_through_a_reset_drops_no_frames(route_grass_state):
    """The step that resets the spawns, and the frames that take them away
    and bring new ones, scroll like any other."""
    with Game() as game:
        game.load_state(route_grass_state)
        x = game.read("wXCoord")[0]
        game.write("wWildSpawnResetX", bytes((x + RESET_X_STEPS - 2,)))  # the 2nd step left resets
        stalls = dropped(walk(game, "left", 4 * 16 + 8))
        assert game.read("wXCoord")[0] <= x - 2
        assert game.read("wWildSpawnResetX")[0] == x - 2  # reset there
        stalls += dropped(walk(game, "right", 4 * 16 + 8))  # (a new spawn may stand in the way)
        assert not game.read("wBattleMode")[0]
        assert stalls == []


def count_tries(game):
    """Count the spots tried (CheckSpawnSpot) into the returned list's item."""
    tries = [0]
    game.gb.hook_register(*game.symbol("CheckSpawnSpot"), lambda _: tries.__setitem__(0, tries[0] + 1), None)
    return tries


def test_a_respawn_searches_a_third_of_its_spots_a_frame(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        remove_wild_spawns(game)  # room for one
        # standing still: each frame searches; every spot is outside the map
        game.write("wMapWidth", b"\x00")
        game.write("wMapHeight", b"\x00")
        tries = count_tries(game)
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN,)))
        counts = []
        for _ in range(5):
            tries[0] = 0
            game.tick(1)
            counts.append(tries[0])
        assert counts == [FRAME_TRIES] * (TRIES // FRAME_TRIES) + [0, 0]
        assert game.read("wWildSpawnStepPending")[0] == 0  # it gave up (the next step tries again)


def test_a_respawn_rolls_its_species_once_it_has_a_spot(route_grass_state):
    """Regression: on a map with one ground, each round rolled the species
    before its spots, so a round with no spot rolled for nothing: a respawn's
    frame ran past the frame. Now the spot comes first, as with both grounds."""
    with Game() as game:
        game.load_state(route_grass_state)
        remove_wild_spawns(game)  # room for one
        assert game.read("wWildSpawnGround")[0] == 1  # SPAWN_ON_LAND: one ground
        width, height = game.read("wMapWidth")[0], game.read("wMapHeight")[0]
        game.write("wMapWidth", b"\x00")  # every spot is outside the map
        game.write("wMapHeight", b"\x00")
        rolls = [0]
        game.gb.hook_register(*game.symbol("ChooseWildSpawnMon"), lambda _: rolls.__setitem__(0, rolls[0] + 1), None)
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN,)))
        game.tick(5)
        assert rolls[0] == 0
        # with spots, it rolls (and the search ends)
        game.write("wMapWidth", bytes((width,)))
        game.write("wMapHeight", bytes((height,)))
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN,)))
        game.until(lambda: rolls[0] and not game.read("wWildSpawnStepPending")[0] & PENDING_RESPAWN,
                   limit=12, step=1)


@pytest.mark.parametrize("busy", [None, "wLandmarkSignTimer", "emote"])
def test_a_respawns_last_round_searches_nearer(route_grass_state, busy):
    """Off screen first; the last round may be nearer (under a puff), so a
    small patch of grass around the player still refills; not while an emote
    or the map name sign is up."""
    with Game() as game:
        game.load_state(route_grass_state)
        game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=600)
        remove_wild_spawns(game)  # room for one
        game.write("wMapWidth", b"\x00")  # every spot is outside the map
        game.write("wMapHeight", b"\x00")
        if busy == "emote":
            bank, base = game.symbol("wPlayerStruct")
            game.gb.memory[bank, base + SPAWN_EMOTE] = 1 | SPAWN_EMOTE_SHOWN  # a sparkle up...
            game.gb.memory[bank, base + SPAWN_EMOTE + 1] = 0x7F  # ...for a while (wSpawnEmoteTimer)
        elif busy:
            game.write(busy, b"\x7f")
        distances = []
        game.gb.hook_register(*game.symbol("CheckSpawnSpot"),
                              lambda _: distances.append(game.gb.register_file.C), None)
        game.write("wWildSpawnStepPending", bytes((PENDING_RESPAWN,)))
        game.tick(5)
        last = TRIES - FRAME_TRIES
        near = OFFSCREEN_DISTANCE if busy else NEAR_DISTANCE
        assert distances == [OFFSCREEN_DISTANCE] * last + [near] * FRAME_TRIES


def test_no_spawn_search_on_the_frame_a_step_ends(route_grass_state):
    with Game() as game:
        game.load_state(route_grass_state)
        remove_wild_spawns(game)  # room for one
        # every spot is outside the map: the game's own run before the call's
        # can't finish the search, so the call's run has its share to do
        game.write("wMapWidth", b"\x00")
        game.write("wMapHeight", b"\x00")
        tries = count_tries(game)
        game.call("WildSpawnFrame", raw_writes={  # PLAYERSTEP_STOP: a step just ended
            "wWildSpawnStepPending": bytes((PENDING_RESPAWN,)), "wPlayerStepFlags": bytes((1 << 6,))})
        assert tries[0] == 0
        assert game.read("wWildSpawnStepPending")[0] == PENDING_RESPAWN
        game.write("wPlayerStepFlags", b"\x00")
        # The game's own WildSpawnFrame may run (and search) before the call's, as the
        # call waits for DelayFrame: count each run's tries apart.
        runs = []
        game.gb.hook_register(*game.symbol("WildSpawnFrame"), lambda _: runs.append(tries[0]), None)
        game.call("WildSpawnFrame")  # any other frame: its share of the search
        counts = [b - a for a, b in zip(runs, runs[1:] + [tries[0]])]
        assert 0 < counts[-1] <= FRAME_TRIES  # the call's run
        assert all(count <= FRAME_TRIES for count in counts)


SPECIES_TRIES, ROLL_SPOTS = 8, 6  # SPAWN_SPECIES_TRIES, SPAWN_ROLL_SPOTS
LOAD_BUDGET = TRIES + (SPECIES_TRIES - 1) * ROLL_SPOTS
XOR_A_RET, SCF_RET = [0xAF, 0xC9], [0x37, 0xC9]


def choose_spawn_mon(game, budget, shown, free):
    """ChooseSpawnMon for a free map object with d = budget; FindSpawnSlotWithKey
    and FindUnusedSpawnSprite patched to find a slot (shown, free) or not.
    Returns (rolls made, carry, d)."""
    for name, found in (("FindSpawnSlotWithKey", shown), ("FindUnusedSpawnSprite", free)):
        bank, address = game.symbol(name)
        game.gb.memory[bank, address:address + 2] = XOR_A_RET if found else SCF_RET
    rolls = [0]
    game.gb.hook_register(*game.symbol("ChooseWildSpawnMon"), lambda _: rolls.__setitem__(0, rolls[0] + 1), None)
    bank, base = game.symbol("wMapObjects")
    length = game.symbol("wMap1Object")[1] - base
    index = next(i for i in range(20, 0, -1) if not game.gb.memory[bank, base + i * length + 1])
    obj = base + index * length
    out = game.call("ChooseSpawnMon", D=budget, B=obj >> 8, C=obj & 0xFF)
    return rolls[0], out["carry"], out["D"]


@pytest.mark.parametrize("shown, free, budget, rolls, spots", [
    # a free slot at once: one roll, every spot
    (False, True, FRAME_TRIES, 1, FRAME_TRIES),
    (False, True, LOAD_BUDGET, 1, TRIES),
    # shown species while a slot is free: rolls again for another, then shares
    (True, True, FRAME_TRIES, 3, FRAME_TRIES - 2 * ROLL_SPOTS),
    (True, True, LOAD_BUDGET, SPECIES_TRIES, TRIES),
])
def test_species_rolls_take_their_time_from_the_spots(route_grass_state, shown, free, budget, rolls, spots):
    """Regression: with every sprite slot in use (more than 3 spawns), a
    respawn's frame rolled up to 8 species on top of its 16 spots and dropped
    a frame. Each roll past the first now takes SPAWN_ROLL_SPOTS of the spots;
    a map load's search keeps all its rolls and WILD_SPAWN_TRIES spots."""
    with Game() as game:
        game.load_state(route_grass_state)
        assert choose_spawn_mon(game, budget, shown, free) == (rolls, False, spots)


@pytest.mark.parametrize("budget, rolls", [(FRAME_TRIES, 3), (LOAD_BUDGET, SPECIES_TRIES)])
def test_no_species_found_stops_at_the_frames_rolls(route_grass_state, budget, rolls):
    with Game() as game:
        game.load_state(route_grass_state)
        made, carry, _ = choose_spawn_mon(game, budget, shown=False, free=False)
        assert (made, carry) == (rolls, True)