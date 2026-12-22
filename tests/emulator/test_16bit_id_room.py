"""Room in the ID tables at their busiest: no collection may evict a live ID.

The scenario holds as many distinct species and moves at once as play can:
Bill's PC open on a full box (its party and box icon lists), a full party, a
6-mon trainer party (as in a battle), the Day-Care pair and its egg, the
roamers, the Pokedex grid's cursor mon and its pic animation, and the stale
mons a box view and earlier battles leave behind (wBufferMon, wTempMon, the
wild and contest mons, the last TM's move). Box view and battle never happen
at once, so this is beyond the worst case play reaches. Then hundreds of fresh
indexes are allocated, which collects garbage many times; every ID the
scenario holds must still name its index.

The live counts after a collection, the headroom, are printed (pytest -s) and
recorded in docs/16bit_upgrade_plan.md."""

import pytest

from harness import Game
from opening import reach_town
from pc_setup import fill_pc, open_bills_pc

MON_ENTRIES = 100  # MON_TABLE_ENTRIES
MOVE_ENTRIES = 102  # MOVE_TABLE_ENTRIES
PARTY = 6
FRESH = range(600, 1000)  # indexes no field holds: each one is allocated


def ids(game, name, length):
    return list(game.read_raw(name, length))


@pytest.fixture(scope="module")
def busiest():
    with Game() as game:
        if game.identity_ids:
            pytest.skip("identity mode allocates no IDs")
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        fill_pc(game)
        # a full party: copies of the starter, each a species and moves of its own
        mon1 = game.symbol("wPartyMon1")[1]
        length = game.symbol("wPartyMon2")[1] - mon1
        struct = game.read_raw("wPartyMon1", length)
        species = list(range(152, 152 + PARTY))
        for n in range(PARTY):
            game.write_raw(f"wPartyMon{n + 1}", struct)
            game.write(f"wPartyMon{n + 1}Species", bytes([species[n]]))
        game.write_raw("wPartySpecies", bytes(game.mon_id(s) for s in species) + b"\xff")
        game.write_raw("wPartyCount", bytes([PARTY]))
        party_moves = list(range(10, 10 + 4 * PARTY))  # real moves: the PC may name them
        for n in range(PARTY):
            game.write_raw(f"wPartyMon{n + 1}Moves",
                           bytes(game.move_id(m) for m in party_moves[4 * n:4 * n + 4]))
        game.write_raw("wFollowerSpecies", bytes([game.mon_id(species[0])]))
        open_bills_pc(game)  # box 1's 20 icons are listed now
        yield game


def test_no_collection_evicts_a_live_id(busiest):
    game = busiest
    # nothing on this screen reads these: any index will do, as long as it is new
    mons = iter(range(400, 500))
    moves = iter(range(300, 500))
    for n in range(1, PARTY + 1):
        game.write_raw(f"wOTPartyMon{n}Species", bytes([game.mon_id(next(mons))]))
        game.write_raw(f"wOTPartyMon{n}Moves", bytes(game.move_id(next(moves)) for _ in range(4)))
    for name in ("wBreedMon1Species", "wBreedMon2Species", "wEggMonSpecies",
                 "wRoamMon1Species", "wRoamMon2Species", "wRoamMon3Species",
                 "wDexGridSpecies", "wPokeAnimSpecies", "wTempMonSpecies", "wContestMonSpecies"):
        game.write_raw(name, bytes([game.mon_id(next(mons))]))
    for name in ("wBreedMon1Moves", "wBreedMon2Moves", "wEggMonMoves", "wBufferMonMoves",
                 "wTempMonMoves", "wWildMonMoves", "wContestMonMoves"):
        game.write_raw(name, bytes(game.move_id(next(moves)) for _ in range(4)))
    game.write_raw("wPutativeTMHMMove", bytes([game.move_id(next(moves))]))

    species_fields = {
        **{f"wPartyMon{n}Species": 1 for n in range(1, PARTY + 1)},
        **{f"wOTPartyMon{n}Species": 1 for n in range(1, PARTY + 1)},
        "wBillsPC_PartyList": PARTY, "wBillsPC_BoxList": 20, "wFollowerSpecies": 1,
        "wBreedMon1Species": 1, "wBreedMon2Species": 1, "wEggMonSpecies": 1,
        "wRoamMon1Species": 1, "wRoamMon2Species": 1, "wRoamMon3Species": 1,
        "wDexGridSpecies": 1, "wPokeAnimSpecies": 1, "wTempMonSpecies": 1,
        "wContestMonSpecies": 1, "wBufferMonSpecies": 1,
    }
    move_fields = {
        **{f"wPartyMon{n}Moves": 4 for n in range(1, PARTY + 1)},
        **{f"wOTPartyMon{n}Moves": 4 for n in range(1, PARTY + 1)},
        "wBreedMon1Moves": 4, "wBreedMon2Moves": 4, "wEggMonMoves": 4, "wBufferMonMoves": 4,
        "wTempMonMoves": 4, "wWildMonMoves": 4, "wContestMonMoves": 4, "wPutativeTMHMMove": 1,
    }
    held = {name: ids(game, name, n) for name, n in species_fields.items()}
    held_moves = {name: ids(game, name, n) for name, n in move_fields.items()}
    mon_ids = {i for v in held.values() for i in v if i}
    move_ids = {i for v in held_moves.values() for i in v if i}
    expect = {i: game.mon_index(i) for i in mon_ids}
    expect_moves = {i: game.move_index(i) for i in move_ids}
    assert len(mon_ids) >= 42 and len(move_ids) >= 77  # the scenario is distinct

    collections = {"mon": 0, "move": 0}
    for kind, routine in (("mon", "PokemonTableGarbageCollection"), ("move", "MoveTableGarbageCollection")):
        game.gb.hook_register(*game.symbol(routine),
                              lambda k: collections.__setitem__(k, collections[k] + 1), kind)
    for index in FRESH:
        game.call("GetPokemonIDFromIndex", HL=index)
        game.call("GetMoveIDFromIndex", HL=index)
    # each lap of the table collects once at least
    assert collections["mon"] >= len(FRESH) // MON_ENTRIES
    assert collections["move"] >= len(FRESH) // MOVE_ENTRIES

    for name, n in species_fields.items():
        assert ids(game, name, n) == held[name], name  # no game code changed them
    for name, n in move_fields.items():
        assert ids(game, name, n) == held_moves[name], name
    assert {i: game.mon_index(i) for i in mon_ids} == expect
    assert {i: game.move_index(i) for i in move_ids} == expect_moves

    # headroom: what one collection keeps, against the table sizes
    game.call("ForceGarbageCollection")
    live_mons = game.read_raw("wPokemonIndexTableUsedSlots")[0]
    live_moves = game.read_raw("wMoveIndexTableUsedSlots")[0]
    print(f"\nspecies: {len(mon_ids)} held, {live_mons} live of {MON_ENTRIES} "
          f"(headroom {MON_ENTRIES - live_mons}); moves: {len(move_ids)} held, "
          f"{live_moves} live of {MOVE_ENTRIES} (headroom {MOVE_ENTRIES - live_moves})")
    assert len(mon_ids) <= live_mons < MON_ENTRIES
    assert len(move_ids) <= live_moves < MOVE_ENTRIES
    assert {i: game.mon_index(i) for i in mon_ids} == expect
    assert {i: game.move_index(i) for i in move_ids} == expect_moves
