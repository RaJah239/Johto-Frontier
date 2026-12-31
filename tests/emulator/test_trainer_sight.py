"""CheckTrainerBattle: a trainer facing the player within its sight range, and
not yet beaten, starts a battle. The trainer's event flag is read from the
map's scripts bank (the check runs in ROMX, not with that bank switched in)."""

import pytest

from harness import Game
from opening import reach_town

OBJECTTYPE_GENERICTRAINER = 3
OW_DOWN, OW_UP = 0 << 2, 1 << 2
MAPOBJECT_OBJECT_STRUCT_ID, MAPOBJECT_SPRITE = 0, 1
MAPOBJECT_TYPE, MAPOBJECT_SIGHT_RANGE, MAPOBJECT_SCRIPT_POINTER = 8, 9, 10
OBJECT_DIRECTION, OBJECT_MAP_X, OBJECT_MAP_Y = 0x08, 0x10, 0x11
TRAINER = "TrainerCooltrainermDarin"  # a generictrainer header: its flag word first


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        yield game.save_state()


def address(game, name):
    return game.symbol(name)[1]


def check(game, *, distance, facing, beaten, sight=3):
    mem = game.gb.memory
    bank, header = game.symbol(TRAINER)
    flag = mem[bank, header] | mem[bank, header + 1] << 8
    px, py = game.read("wPlayerMapX")[0], game.read("wPlayerMapY")[0]
    # only map object 1 is a trainer: object struct 1, `distance` tiles above the player
    first = address(game, "wMap1Object")
    length = address(game, "wMap2Object") - first
    for n in range(2, 16):
        mem[1, first + (n - 1) * length + MAPOBJECT_SPRITE] = 0
    obj = bytearray(game.read_raw("wMap1Object", length))
    obj[MAPOBJECT_OBJECT_STRUCT_ID] = 1
    obj[MAPOBJECT_SPRITE] = 1
    obj[MAPOBJECT_TYPE] = OBJECTTYPE_GENERICTRAINER
    obj[MAPOBJECT_SIGHT_RANGE] = sight
    obj[MAPOBJECT_SCRIPT_POINTER:MAPOBJECT_SCRIPT_POINTER + 2] = header.to_bytes(2, "little")
    struct = address(game, "wObject1Struct")
    mem[1, struct + OBJECT_MAP_X] = px
    mem[1, struct + OBJECT_MAP_Y] = py - distance
    mem[1, struct + OBJECT_DIRECTION] = facing
    flags = bytearray(game.read_raw("wEventFlags", flag // 8 + 1))
    flags[flag // 8] = flags[flag // 8] | 1 << (flag % 8) if beaten else \
        flags[flag // 8] & ~(1 << (flag % 8))
    regs = game.call("CheckTrainerBattle", wram_bank=1,
                     raw_writes={"wMap1Object": bytes(obj), "wMapScriptsBank": bytes((bank,)),
                                 "wEventFlags": bytes(flags)},
                     reads=[("wSeenTrainerDistance", 2), ("wTempTrainer", 2)])
    return regs["carry"], regs, flag


def test_a_trainer_facing_the_player_in_range_battles(town):
    with Game() as game:
        game.load_state(town)
        seen, regs, flag = check(game, distance=2, facing=OW_DOWN, beaten=False)
        assert seen
        assert regs["wSeenTrainerDistance"] == bytes((2, OW_DOWN))  # distance, direction
        assert int.from_bytes(regs["wTempTrainer"], "little") == flag


@pytest.mark.parametrize("distance,facing,beaten", [
    (2, OW_DOWN, True),   # already beaten
    (2, OW_UP, False),    # facing away
    (4, OW_DOWN, False),  # past its sight range of 3
])
def test_no_battle(town, distance, facing, beaten):
    with Game() as game:
        game.load_state(town)
        seen, _, _ = check(game, distance=distance, facing=facing, beaten=beaten)
        assert not seen


OBJECT_SPRITE, OBJECT_MOVEMENT_TYPE, OBJECT_FLAGS1 = 0x00, 0x03, 0x04
OBJECT_LAST_MAP_X, OBJECT_LAST_MAP_Y = 0x12, 0x13
SPRITEMOVEDATA_WILDSPAWN, SPRITEMOVEDATA_STANDING_DOWN = 0x25, 0x06


@pytest.mark.parametrize("movement, seen", [
    (SPRITEMOVEDATA_WILDSPAWN, False),  # a wild spawn blocks its sight
    (SPRITEMOVEDATA_STANDING_DOWN, True),  # other objects don't, as before
])
def test_a_spawn_between_blocks_the_trainers_sight(town, movement, seen):
    """A wild spawn standing between a trainer and the player hides the
    player: the trainer used to see through it and walk over it."""
    with Game() as game:
        game.load_state(town)
        mem = game.gb.memory
        px, py = game.read("wPlayerMapX")[0], game.read("wPlayerMapY")[0]
        struct = address(game, "wObject2Struct")
        mem[1, struct + OBJECT_SPRITE] = 1
        mem[1, struct + OBJECT_MOVEMENT_TYPE] = movement
        mem[1, struct + OBJECT_FLAGS1] = 0
        for x, y in ((OBJECT_MAP_X, OBJECT_MAP_Y), (OBJECT_LAST_MAP_X, OBJECT_LAST_MAP_Y)):
            mem[1, struct + x] = px
            mem[1, struct + y] = py - 1
        assert check(game, distance=3, facing=OW_DOWN, beaten=False)[0] == seen
