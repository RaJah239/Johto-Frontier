"""Evolutions, learnsets and egg moves with 16-bit species and moves (evo, learnset, dw).

Parses every mon's evos/attacks from ROM (4-byte evolutions, 5 for EVOLVE_STAT;
3-byte learnset entries) and calls the readers: SkipEvolutions, CheckHowToEvolve,
GetPreEvolution, FillMoves, the level-up move checks and GetRemindableMoves. Egg move lists (dw, end -1) go through
GetEggMove and GetRemindableEggMoves."""

import pytest

from harness import MOVES, Game, NUM_POKEMON

EVOLVE_LEVEL, EVOLVE_ITEM, EVOLVE_TRADE, EVOLVE_HAPPINESS, EVOLVE_STAT = 1, 2, 3, 4, 5


def parse(game):
    """(the tables' bank, {species: its data, with its bank})."""
    mem = game.gb.memory
    table_bank, table = game.symbol("EvosAttacksPointers")
    mons = {}
    for species in range(1, NUM_POKEMON + 1):
        entry = table + 3 * (species - 1)  # dba: bank, address
        bank = mem[table_bank, entry]
        word = lambda a, bank=bank: mem[bank, a] | mem[bank, a + 1] << 8
        start = q = mem[table_bank, entry + 1] | mem[table_bank, entry + 2] << 8
        evos = []
        while mem[bank, q]:
            method, params = mem[bank, q], [mem[bank, q + 1]]
            q += 2
            if method == EVOLVE_STAT:
                params.append(mem[bank, q])
                q += 1
            evos.append((method, params, word(q), q))
            q += 2
        q += 1
        learnset_start = q
        learnset = []
        while mem[bank, q]:
            learnset.append((mem[bank, q], word(q + 1)))
            q += 3
        mons[species] = dict(bank=bank, start=start, evos=evos, learnset_start=learnset_start,
                             learnset=learnset)
    return table_bank, mons


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture(scope="module")
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


@pytest.fixture(scope="module")
def data(game):
    bank, mons = parse(game)
    assert any(m["evos"] for m in mons.values())
    for m in mons.values():
        assert all(0 < sp <= NUM_POKEMON for *_, sp, _ in m["evos"])
        assert all(0 < mv < len(MOVES) for _, mv in m["learnset"])
    return bank, mons


def test_skip_evolutions_lands_on_learnset(game, data):
    _, mons = data
    for species, m in mons.items():
        regs = game.call("SkipEvolutions", HL=m["start"],
                         writes={"hEvosAttacksBank": bytes([m["bank"]])})
        assert regs["HL"] == m["learnset_start"], species


def evo_state(method, params):
    """Party mon 1 state that meets the evolution, as writes."""
    level, item, happiness = 1, 0, 0
    w = {"wLinkMode": bytes([0]), "wForceEvolution": bytes([0]), "wCurItem": bytes([0])}
    if method == EVOLVE_LEVEL:
        level = params[0]
    elif method == EVOLVE_ITEM:
        w["wForceEvolution"], w["wCurItem"] = bytes([1]), bytes([params[0]])
    elif method == EVOLVE_TRADE:
        w["wLinkMode"] = bytes([1])
        item = 0 if params[0] == 0xFF else params[0]
    elif method == EVOLVE_HAPPINESS:
        assert params[0] == 1  # TR_ANYTIME only: the test sets no time of day
        happiness = 255
    else:
        pytest.skip("no EVOLVE_STAT evolutions in the data")
    return level, item, happiness, w


@pytest.mark.parametrize("meets", [True, False])
def test_check_how_to_evolve_returns_target(game, data, meets):
    stale, mons = data  # the tables' bank: each routine must find the data's own
    for species, m in mons.items():
        if not m["evos"]:
            continue
        method, params, target, address = m["evos"][0]
        level, item, happiness, w = evo_state(method, params)
        if not meets:
            if method == EVOLVE_LEVEL:
                level -= 1
            elif method == EVOLVE_ITEM:
                w["wCurItem"] = bytes([params[0] ^ 1])
            elif method == EVOLVE_TRADE:
                w["wLinkMode"] = bytes([0])
            else:
                happiness = 0
        w.update({"wCurPartyMon": bytes([0]), "wMonType": bytes([0]),
                  "hEvosAttacksBank": bytes([stale]),
                  "wEvolutionOldSpecies": [species],
                  "wPartyMon1Species": [species], "wPartyMon1Item": bytes([item]),
                  "wPartyMon1Level": bytes([level]), "wPartyMon1Happiness": bytes([happiness])})
        regs = game.call("CheckHowToEvolve", writes=w)
        if meets:
            assert regs["A"] != 0 and regs["HL"] == address, species
        else:
            assert regs["A"] == 0, species  # z: only one evolution each, so the list ended


def test_get_pre_evolution(game, data):
    _, mons = data
    pre = {}
    for species, m in mons.items():
        for *_, target, _ in m["evos"]:
            pre.setdefault(target, species)
    for species in mons:
        regs = game.call("GetPreEvolution", writes={"wCurPartySpecies": [species]},
                         reads=[("wCurPartySpecies", 1)])
        assert regs["carry"] == (species in pre), species
        assert regs["wCurPartySpecies"][0] == pre.get(species, species), species


def expected_moves(learnset, level):
    moves = [0] * 4
    for lv, mv in learnset:
        if lv > level:
            break
        if mv in moves:
            continue
        if 0 in moves:
            moves[moves.index(0)] = mv
        else:
            moves = moves[1:] + [mv]
    return moves


@pytest.mark.parametrize("level", [1, 16, 31, 50])
def test_fill_moves(game, data, level):
    stale, mons = data  # the tables' bank: each routine must find the data's own
    _, de = game.symbol("wTempMonMoves")
    for species, m in mons.items():
        regs = game.call("FillMoves", D=de >> 8, E=de & 0xFF,
                         writes={"wTempMonMoves": bytes(4), "wCurPartySpecies": [species],
                                 "wCurPartyLevel": bytes([level]),
                                 "wSkipMovesBeforeLevelUp": bytes([0]),
                                 "hEvosAttacksBank": bytes([stale])},
                         reads=[("wTempMonMoves", 4)])
        assert list(regs["wTempMonMoves"]) == expected_moves(m["learnset"], level), species


@pytest.mark.parametrize("routine", ["OW_CheckLvlUpMoves", "CheckLvlUpMoves"])
def test_level_up_move_check(game, booted, data, routine):
    stale, mons = data  # the tables' bank: each routine must find the data's own
    for species, m in mons.items():
        game.load_state(booted)  # fresh ID tables: a full one would collect a probe's ID
        learnable = {mv for _, mv in m["learnset"]}
        other = next(mv for mv in range(1, 0xFE) if mv not in learnable)
        for move in sorted(learnable) + [other]:
            regs = game.call(routine, A=game.move_id(move),
                             writes={"wCurPartySpecies": [species], "hEvosAttacksBank": bytes([stale])})
            assert regs["carry"] == (move not in learnable), (species, move)


@pytest.mark.parametrize("level", [1, 20, 50])
def test_remindable_moves(game, booted, data, level):
    stale, mons = data  # the tables' bank: each routine must find the data's own
    for species, m in mons.items():
        game.load_state(booted)  # fresh ID tables: a full one would collect a probe's ID
        known = expected_moves(m["learnset"], level)[:2] + [0, 0]
        want = []
        for lv, mv in m["learnset"]:
            if lv <= level and mv not in want and mv not in known:
                want.append(mv)
        regs = game.call("GetRemindableMoves", reads=[("wd002", len(want) + 2)],
                         writes={"wCurPartyMon": bytes([0]), "wPartyMon1Species": [species],
                                 "wPartyMon1Level": bytes([level]),
                                 "wPartyMon1Moves": list(known),
                                 "hEvosAttacksBank": bytes([stale])})
        raw = regs["wd002"]
        got = [game.move_index(m) for m in raw[1:1 + len(want)]] if raw[0] == len(want) else None
        assert got == want, species
        assert raw[1 + len(want)] == 0xFF


@pytest.fixture(scope="module")
def egg_moves(game):
    mem = game.gb.memory
    bank, table = game.symbol("EggMovePointers")
    data_bank, _ = game.symbol("NoEggMoves")
    word = lambda b, a: mem[b, a] | mem[b, a + 1] << 8
    lists = {}
    for species in range(1, NUM_POKEMON + 1):
        q, moves = word(bank, table + 2 * (species - 1)), []
        while (m := word(data_bank, q)) != 0xFFFF:
            assert 0 < m < len(MOVES)
            moves.append(m)
            q += 2
        lists[species] = moves
    assert any(lists.values())
    return lists


def test_get_egg_move_finds_each_egg_move(game, egg_moves):
    _, de = game.symbol("wTempMonMoves")
    for species, moves in egg_moves.items():
        for move in moves:
            regs = game.call("GetEggMove", D=de >> 8, E=de & 0xFF,
                             writes={"wEggMonSpecies": [species],
                                     "wTempMonMoves": [move]})
            assert regs["carry"], (species, move)


def test_remindable_egg_moves(game, booted, egg_moves):
    for species, moves in egg_moves.items():
        game.load_state(booted)  # fresh ID tables: a full one would collect a probe's ID
        known = (moves[:1] + [0, 0, 0])[:4]
        want = [m for i, m in enumerate(moves) if m not in known and m not in moves[:i]]
        regs = game.call("GetRemindableEggMoves", reads=[("wd002", len(want) + 2)],
                         writes={"wCurPartyMon": bytes([0]), "wPartyMon1Species": [species],
                                 "wPartyMon1Moves": list(known)})
        raw = regs["wd002"]
        got = [game.move_index(m) for m in raw[1:1 + len(want)]] if raw[0] == len(want) else None
        assert got == want, species
        assert raw[1 + len(want)] == 0xFF