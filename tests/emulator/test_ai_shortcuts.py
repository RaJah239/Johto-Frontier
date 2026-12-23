"""The trainer AI's time savers must never change what it does.

Kept hits (engine/battle/ai/hits_memo.asm) and plain fights played out in their own loop
(engine/battle/ai/plain_fight.asm) are each switched off with a ROM patch; the AI's choice,
its random rolls and how its last simulated fight ended must stay the same."""

import random
import re

import pytest

from battle_lab import Lab, Mon, base_battle
from harness import ROOT, Game

BULKY = {"HP": 252, "Defense": 128, "SpclDef": 128}
FAST = {"Speed": 252, "SpclAtk": 252}
STRONG = {"Attack": 252, "HP": 252}
SPECIES_POOL = ("BLISSEY", "SKARMORY", "MILOTIC", "UMBREON", "SNORLAX", "CLEFABLE", "DRAGONITE", "SCIZOR", "GYARADOS",
                "CELEBI", "GARCHOMP", "ALAKAZAM", "STARMIE", "MACHAMP", "TYRANITAR", "GENGAR", "AEGISLASH")
# heals, drains, priority, recoil, traps, recharge, set-up, statuses: what the plain loop must know or refuse
MOVE_POOL = ("RECOVER", "REST", "SOFTBOILED", "TOXIC", "WILL_O_WISP", "LEECH_SEED", "GIGA_DRAIN", "DRAIN_KISS", "SURF",
             "EARTHQUAKE", "BODY_SLAM", "DOUBLE_EDGE", "EXTREMESPEED", "QUICK_ATTACK", "HYPER_BEAM", "WRAP", "SEISMIC_TOSS",
             "SWORDS_DANCE", "DRAGON_DANCE", "CALM_MIND", "CURSE", "PSYCHIC_M", "SHADOW_BALL", "KNOCK_OFF", "SUBSTITUTE")
ITEM_POOL = ("LEFTOVERS", "LEFTOVERS", "LIFE_ORB", "CHOICE_BAND", "FOCUS_SASH", "ROCKY_HELMET", "GOLD_BERRY", "TOXIC_ORB", None)
# long, plain fights
WALL_SPECIES = ("BLISSEY", "MILOTIC", "UMBREON", "SNORLAX", "CLEFABLE", "CELEBI")
WALL_MOVES = ("RECOVER", "REST", "SOFTBOILED", "TOXIC", "GIGA_DRAIN", "DRAIN_KISS", "SURF", "BODY_SLAM", "SEISMIC_TOSS", "PSYCHIC_M")
BLOCKS = {"wCurEnemyMove": 1, "wCurEnemyMoveNum": 1, "wAITeleportPlan": 1, "wEnemySwitchMonIndex": 1, "wEnemyAIMoveScores": 4,
          "wMSimEnemyHP": 2, "wMSimPlayerHP": 2, "wMSimTurns": 1, "wMSimEnemySleep": 1, "wMSimPlayerSleep": 1,
          "wMSimEnemyToxic": 1, "wMSimPlayerToxic": 1}


def battle_equ(name):
    text = (ROOT / "constants" / "battle_constants.asm").read_text(encoding="utf-8")
    return int(re.search(rf"^DEF {name}\s+EQU (\d+)", text, re.M)[1])


def turns():
    rng = random.Random(20)

    def mon(wall):
        if wall:
            return Mon(rng.choice(WALL_SPECIES), *rng.sample(WALL_MOVES, 4), item=rng.choice(("LEFTOVERS", None)), evs=BULKY,
                       hp=rng.choice((1, 0.6)), status=rng.choice((None, None, "PSN", "BRN", "SLP")))
        return Mon(rng.choice(SPECIES_POOL), *rng.sample(MOVE_POOL, 4), item=rng.choice(ITEM_POOL),
                   evs=rng.choice((BULKY, BULKY, FAST, STRONG)), hp=rng.choice((1, 1, 0.6, 0.3)),
                   status=rng.choice((None, None, None, "PSN", "BRN", "PAR", "SLP")))
    for n in range(60):
        wall = n % 2 == 1
        size = rng.choice((1, 2, 3))
        yield ([mon(wall) for _ in range(size)], [mon(wall) for _ in range(size)],
               {"seen": 0b111111, "wBattleWeather": 0 if wall else rng.choice((0, 0, 0, 1, 2, 3)),
                "wTrickRoomCount": 0 if wall else rng.choice((0, 0, 0, 3)),
                "wPlayerSubStatus5": rng.choice((0, 0, 1)), "wEnemySubStatus5": rng.choice((0, 0, 1))})


@pytest.fixture(scope="module")
def lab():
    state = base_battle()
    with Game() as game:
        lab = Lab(game, state)
        yield lab
        lab.unpatch()


def think(lab):
    choice, _ = lab.think()
    game = lab.game
    rolls = game.symbol("hRandomState")[1]
    return (tuple(choice), bytes(game.gb.memory[rolls:rolls + 4]),
            {name: bytes(game.read_raw(name, size)) for name, size in BLOCKS.items()})


def hits_worked_out_fresh(lab):
    address = lab.game.symbol("MemoWorkOut")[1]
    lab.patch("MSim_MemoHits", bytes([0x47, 0xC3, address & 0xFF, address >> 8]))  # ld b, a / jp MemoWorkOut


def every_fight_turn_by_turn(lab):
    lab.patch("MSim_PlainFight", b"\xa7\xc9")  # and a / ret: never plain


@pytest.mark.parametrize("switch_off, saver", [(hits_worked_out_fresh, "MemoWorkOut"), (every_fight_turn_by_turn, "PlainSetup")])
def test_a_time_saver_never_changes_the_decision(lab, switch_off, saver):
    cases, used = list(turns()), []
    where = lab.game.symbol(saver)
    lab.game.gb.hook_register(*where, used.append, None)
    try:
        fast = []
        for player, enemy, fields in cases:
            lab.setup(player, enemy, **fields)
            fast.append(think(lab))
        saved = len(used)
        used.clear()
        switch_off(lab)
        for (player, enemy, fields), expected in zip(cases, fast):
            lab.setup(player, enemy, **fields)
            assert think(lab) == expected, (player, enemy, fields)
    finally:
        lab.unpatch()
        lab.game.gb.hook_deregister(*where)
    if saver == "MemoWorkOut":
        assert saved < len(used) * 0.9  # (some hits were kept, not worked out)
    else:
        assert saved > 60 and not used


def test_kept_hits_do_not_last_into_the_next_turn(lab):
    """Wrong hits left over from an earlier turn, under the very same state, are never used."""
    key = battle_equ("MSIM_MEMO_KEY")
    entry, entries = key + 31, battle_equ("MSIM_MEMO_ENTRIES")  # MSIM_MEMO_ENTRY
    player, enemy, fields = next(turns())
    lab.setup(player, enemy, **fields)
    expected = think(lab)
    mem = lab.game.gb.memory
    bank, memo = lab.game.symbol("wMSimMemo")
    count, following = (lab.game.symbol(name)[1] for name in ("wMSimMemoCount", "wMSimMemoNext"))
    kept, filled = bytearray(mem[bank, memo:memo + entry * entries]), mem[bank, count]
    assert filled
    for n in range(filled):
        kept[n * entry + key + 1:(n + 1) * entry] = b"\xff" * (entry - key - 1)
        kept[n * entry + key] = 3  # both sides' hits
    lab.setup(player, enemy, **fields)
    mem[bank, memo:memo + len(kept)] = list(kept)
    mem[bank, count], mem[bank, following] = filled, 0
    assert think(lab) == expected
