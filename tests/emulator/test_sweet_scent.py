"""Sweet Scent in the field (SweetScentSpawns): no battle, but wandering wild
Pokémon come out on screen around the player, up to the map's room for them
(MAX_WILD_SPAWNS), each with its tell, then its puff, as a standing player's
idle ones do. The ones already there stay."""

from battle_setup import queue_script, spawns_busy
from harness import Game
from test_wild_spawns import (  # noqa: F401 (fixtures)
    LEVEL, LIFETIME, MAX_WILD_SPAWNS, MODS, MOVEMENT, OW_RESET, SPAWN_TELL, SPRITEMOVEDATA_WILDSPAWN, STRUCT_ID,
    TIMEOFDAY, X, Y, collision_at, equip_nomad_sigil, fill, grass_state, no_room, on_screen, player_distance,
    repel_on, route_state, spawns,
)
from test_wild_spawns import COLL_LONG_GRASS, COLL_TALL_GRASS

NO_WILD_ENCOUNTERS = 0x20  # STATUSFLAGS_NO_WILD_ENCOUNTERS_F, in wStatusFlags


def keep_one(game):
    """Take away all but the first spawn; returns (index, its map object)."""
    found = spawns(game)
    assert found
    for index, _ in found[1:]:
        game.call("RemoveWildSpawn", A=index)
    return found[0]


def sweet_scent(game):
    """SweetScentSpawns: whether any came (wScriptVar)."""
    game.call("SweetScentSpawns")
    return game.read("wScriptVar")[0]


def test_sweet_scent_fills_the_room_on_screen(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        kept, before = keep_one(game)
        assert sweet_scent(game) == 1
        assert no_room(game)  # as many as the map has room for
        found = dict(spawns(game))
        assert 1 < len(found) <= MAX_WILD_SPAWNS
        assert found[kept] == before  # not replaced
        for index, obj in found.items():
            if index == kept:
                continue
            x, y = obj[X], obj[Y]
            assert on_screen(game, x, y), (x, y)
            assert player_distance(game, x, y) >= 3, (x, y)
            assert collision_at(game, x, y) in (COLL_TALL_GRASS, COLL_LONG_GRASS), (x, y)
            assert obj[MOVEMENT] == SPRITEMOVEDATA_WILDSPAWN  # on land, as the player
            assert obj[LEVEL] & SPAWN_TELL  # its tell, then its puff
            assert obj[STRUCT_ID] == 0xFF  # its sprite is built on later frames
            assert obj[TIMEOFDAY] >> 4 == LIFETIME  # it ages as an idle one does
        assert len({(o[X], o[Y]) for o in found.values()}) == len(found)


def test_sweet_scent_does_nothing_with_no_room(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        fill(game)
        before = spawns(game)
        assert sweet_scent(game) == 0
        assert spawns(game) == before


def test_sweet_scent_brings_none_where_spawns_are_kept_away(grass_state):
    for keep_away in ("flag", "sigil"):
        with Game() as game:
            game.load_state(grass_state)
            keep_one(game)
            if keep_away == "flag":
                game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | NO_WILD_ENCOUNTERS,)))
            else:
                equip_nomad_sigil(game)
            assert sweet_scent(game) == 0, keep_away
            assert len(spawns(game)) == 1, keep_away


def test_sweet_scent_under_a_repel_brings_only_higher_levels(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        keep_one(game)
        (_, obj), = spawns(game)
        cut = (obj[LEVEL] & 0x7F) + 1  # Route 1's wild levels are close together
        repel_on(game, (cut,))
        sweet_scent(game)
        new = [o[LEVEL] & 0x7F for _, o in spawns(game)[1:]]
        assert all(level >= cut for level in new), (cut, new)
    with Game() as game:
        game.load_state(grass_state)
        keep_one(game)
        repel_on(game, (100,))
        assert sweet_scent(game) == 0  # every roll is lower: nothing here


def test_sweet_scent_script_brings_them_out_with_no_battle(grass_state):
    with Game() as game:
        game.load_state(grass_state)
        keep_one(game)
        game.hook("StartBattle")
        game.hits.discard("StartBattle")
        queue_script(game, "SweetScentFromMenu.skip")
        game.until(lambda: len(spawns(game)) > 1, limit=120, step=2)
        # each in turn shows its tell, then comes in under its puff
        game.until(lambda: not spawns_busy(game) and not any(o[LEVEL] & SPAWN_TELL for _, o in spawns(game)),
                   limit=1800, step=10)
        assert "StartBattle" not in game.hits
        assert game.read("wBattleMode") == b"\x00"
        assert all(o[STRUCT_ID] != 0xFF for _, o in spawns(game))
        assert not any(o[MODS] & OW_RESET for _, o in spawns(game))


def test_old_sweet_scent_encounter_code_is_gone():
    with Game() as game:
        for name in ("SweetScentEncounter", "CanEncounterWildMon", "GetMapEncounterRate",
                     "ChooseWildEncounter_Safari", "BugCatchingContestBattleScript", "LoadWildMonData",
                     "CheckGrassCollision", "wMornEncounterRate"):
            try:
                game.symbol(name)
            except Exception:
                continue
            raise AssertionError(name)
