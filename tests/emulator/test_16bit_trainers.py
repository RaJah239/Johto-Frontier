"""Trainer parties with 16-bit species and moves (trmon level, species[, item, moves]).

Loads every trainer through ReadTrainerParty, GetTrainerName and
SetTrainerBattleLevel and checks the result against the parties parsed from
ROM. The readers skip trainers field by field, so this also checks that every
skip lands on the right trainer."""

from collections import Counter

import pytest

from harness import Game, ROOT

MOVES, ITEM, NICK, DVS, EVS, RANDOM, RANDOM_ORDER, TRAITS = 1, 2, 4, 8, 16, 32, 64, 128
MON_LENGTH = 47  # PARTYMON_STRUCT_LENGTH
PARTY_LV, MAX_LEVEL = 220, 100
PLAYER_LEVEL = 20


def symbols():
    out = {}
    for line in (ROOT / "johtofrontier.sym").read_text().splitlines():
        p = line.split()
        if len(p) == 2 and ":" in p[0]:
            b, a = p[0].split(":")
            out[p[1]] = (int(b, 16), int(a, 16))
    return out


def class_ids():
    ids = []
    for line in (ROOT / "constants/trainer_constants.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("trainerclass "):
            ids.append(s.split()[1])
    return {name: i for i, name in enumerate(ids)}


def class_sizes():
    sizes = []
    for line in (ROOT / "constants/trainer_constants.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("DEF NUM_TRAINER_CLASSES"):
            break
        if s.startswith("trainerclass "):
            sizes.append(0)
        elif s.startswith("const ") and sizes:
            sizes[-1] += 1
    return sizes[1:]  # trainerclass TRAINER_NONE holds phone contacts


class Parties:
    def __init__(self, game):
        self.mem = game.gb.memory
        self.syms = symbols()

    def byte(self, bank, a):
        return self.mem[bank, a]

    def word(self, bank, a):
        return self.mem[bank, a] | self.mem[bank, a + 1] << 8

    def mon(self, bank, a, kind):
        level = self.byte(bank, a)
        mon = {"level": level, "species": self.word(bank, a + 1)}
        a += 3
        if kind & TRAITS:
            a += 2
        if kind & NICK:
            while self.byte(bank, a) != 0x50:
                a += 1
            a += 1
        a += 2 if kind & DVS else 0
        a += 6 if kind & EVS else 0
        if kind & ITEM:
            mon["item"] = self.byte(bank, a)
            a += 1
        if kind & MOVES:
            mon["moves"] = [self.word(bank, a + 2 * i) for i in range(4)]
            a += 8
        return mon, a

    def trainer(self, bank, a):
        name = []
        while (c := self.byte(bank, a)) != 0x50:
            name.append(c)
            a += 1
        a += 1
        kind = self.byte(bank, a)
        a += 1
        t = {"name": bytes(name), "kind": kind, "mons": []}
        if kind & RANDOM:
            t["random"] = (self.byte(bank, a), self.byte(bank, a + 1))
            a += 2
        while (b := self.byte(bank, a)) != 0xFF:
            min_badges = 0
            if b == 0xFE:
                min_badges = self.byte(bank, a + 1)
                a += 2
            mon, a = self.mon(bank, a, kind)
            if min_badges == 0:
                t["mons"].append(mon)
        return t, a + 1

    def all(self):
        """{(class, id): trainer} for every trainer that has a party."""
        bank, table = self.syms["TrainerGroups"]
        out = {}
        for cls, count in enumerate(class_sizes(), 1):
            p = table + (cls - 1) * 3
            tb, ta = self.byte(bank, p), self.word(bank, p + 1)
            end = min((a for n, (b, a) in self.syms.items() if b == tb and a > ta and "." not in n),
                      default=0x8000)
            for tid in range(1, count + 1):
                if ta >= end:
                    break
                out[cls, tid], ta = self.trainer(tb, ta)
        return out

    def scaled(self, level):
        """{(class, id): trainer} for the scaled parties used at this player level."""
        bank, a = self.syms["ScaledTrainerPartyTable"]
        out = {}
        while (cls := self.byte(bank, a)) != 0xFF:
            tid, lb, la = self.byte(bank, a + 1), self.byte(bank, a + 2), self.word(bank, a + 3)
            a += 5
            chosen = None
            while (top := self.byte(lb, la)) != 0xFF:
                chosen = (self.byte(lb, la + 1), self.word(lb, la + 2))
                la += 4
                if level <= top:
                    break
            out[cls, tid] = self.trainer(*chosen)[0]
        return out


def dynamic(level, team_max):
    if level == PARTY_LV:
        return min(team_max, MAX_LEVEL)
    return min(level, MAX_LEVEL)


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
def trainers(game):
    parties = Parties(game)
    found = parties.all()
    assert len(found) > 300
    found.update(parties.scaled(PLAYER_LEVEL))
    return found


def battle_state(cls, tid):
    return {"wOtherTrainerClass": bytes([cls]), "wOtherTrainerID": bytes([tid]),
            "wInBattleTowerBattle": b"\0", "wLinkMode": b"\0",
            "wPartyCount": bytes([1]), "wPartyMon1Level": bytes([PLAYER_LEVEL])}


def test_read_trainer_party_loads_every_trainer(game, trainers):
    checked = 0
    for (cls, tid), t in trainers.items():
        if t["kind"] & RANDOM:
            continue
        regs = game.call("ReadTrainerParty", limit=60, writes=battle_state(cls, tid),
                         reads=[("wOTPartyCount", 1), ("wOTPartyMon1Species", MON_LENGTH * 6)])
        count = regs["wOTPartyCount"][0]
        assert count == len(t["mons"]), (cls, tid, t["name"])
        party = regs["wOTPartyMon1Species"]
        got = []
        for i in range(count):
            mon = party[i * MON_LENGTH:(i + 1) * MON_LENGTH]
            got.append((game.mon_index(mon[0]), mon[1] if t["kind"] & ITEM else None,
                        tuple(map(game.move_index, mon[2:6])) if t["kind"] & MOVES else None))
        want = [(m["species"], m.get("item"), tuple(m["moves"]) if "moves" in m else None) for m in t["mons"]]
        if t["kind"] & RANDOM_ORDER:
            assert Counter(got) == Counter(want), (cls, tid)
        else:
            assert got == want, (cls, tid, t["name"])
        checked += 1
    assert checked > 300


def test_random_trainer_party_comes_from_its_list(game, trainers):
    mem = game.gb.memory
    bank, table = game.symbol("RandomPartyLists")
    for (cls, tid), t in trainers.items():
        if not t["kind"] & RANDOM:
            continue
        size, number = t["random"]
        a = mem[bank, table + 2 * number] | mem[bank, table + 2 * number + 1] << 8
        total, a, pool = mem[bank, a], a + 1, []
        parties = Parties(game)
        for _ in range(total):
            mon, a = parties.mon(bank, a, t["kind"])
            assert mem[bank, a] == 0xFE
            a += 1
            pool.append((mon["species"], tuple(mon["moves"])))
        regs = game.call("ReadTrainerParty", limit=60, writes=battle_state(cls, tid),
                         reads=[("wOTPartyCount", 1), ("wOTPartyMon1Species", MON_LENGTH * 6)])
        assert regs["wOTPartyCount"][0] == size
        party = regs["wOTPartyMon1Species"]
        got = [(game.mon_index(party[i * MON_LENGTH]),
                tuple(map(game.move_index, party[i * MON_LENGTH + 2:i * MON_LENGTH + 6])))
               for i in range(size)]
        assert all(g in pool for g in got), (cls, tid)
        assert len(set(got)) == len(got) or len(set(pool)) < len(pool)


def test_trainer_name_and_battle_level(game, trainers):
    team_max = PLAYER_LEVEL
    rivals = {class_ids()[n] for n in ("RIVAL1", "RIVAL2")}  # named by wRivalName
    for (cls, tid), t in trainers.items():
        if (cls, tid) in Parties(game).scaled(PLAYER_LEVEL):
            continue  # names come from the base party; levels from the scaled one
        regs = game.call("GetTrainerName", B=tid, C=cls, reads=[("wStringBuffer1", 16)])
        name = regs["wStringBuffer1"]
        assert cls in rivals or name[:len(t["name"]) + 1] == t["name"] + b"\x50", (cls, tid)
        if t["kind"] & RANDOM or not t["mons"]:
            continue
        regs = game.call("SetTrainerBattleLevel", writes={**battle_state(cls, tid),
                                                         "wTeamMaxLevel": bytes([team_max])},
                         reads=[("wCurPartyLevel", 1)])
        assert regs["wCurPartyLevel"][0] == dynamic(t["mons"][0]["level"], team_max), (cls, tid)


EV_STEPS = [(9, 31), (14, 63), (19, 95), (24, 127), (30, 159), (34, 191), (38, 223), (42, 252)]


def auto_ev(level):
    return max((ev for lv, ev in EV_STEPS if level >= lv), default=0)


def test_trainer_auto_evs_follow_each_mons_own_level(game, trainers):
    """Trainers without set EVs get them by each mon's own level (.TrainerLevelEVValues), whatever the party's
    order (N9: not the highest level read so far). Every party in the data has one level, so the level reader
    is made to hand out 42, 26, 10: ace first."""
    base = game.symbol("wOTPartyMon1Species")[1]
    evs, level = game.symbol("wOTPartyMon1EVs")[1] - base, game.symbol("wOTPartyMon1Level")[1] - base
    cls, tid = next(k for k, t in trainers.items() if not t["kind"] & (RANDOM | EVS | RANDOM_ORDER)
                    and len(t["mons"]) == 3)
    count = game.symbol("wOTPartyCount")[1]
    bank, address = game.symbol("SetDynamicLevel")
    mem = game.gb.memory
    code = [0xFA, count & 0xFF, count >> 8, 0xCB, 0x37, 0x2F, 0xC6, 0x2B, 0xC9]  # a = 42 - 16 * party count
    old = list(mem[bank, address:address + len(code)])
    mem[bank, address:address + len(code)] = code
    try:
        regs = game.call("ReadTrainerParty", limit=60, writes=battle_state(cls, tid),
                         reads=[("wOTPartyMon1Species", MON_LENGTH * 3)])
    finally:
        mem[bank, address:address + len(code)] = old
    party = regs["wOTPartyMon1Species"]
    got = [(party[i * MON_LENGTH + level], list(party[i * MON_LENGTH + evs:i * MON_LENGTH + evs + 6])) for i in range(3)]
    assert [lv for lv, _ in got] == [42, 26, 10]
    assert all(ev == [auto_ev(lv)] * 6 for lv, ev in got), got