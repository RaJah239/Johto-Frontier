"""Seeded move-order fuzz (docs/engine_audit.md step 6.2): DetermineMoveOrder against the AI's DoesAIOutSpeedPlayer
for random species (so their speed abilities), Choice Scarf / Quick Claw, paralysis, Speed stages, weather and Trick Room. Both
mons use Tackle (equal priority); BattleRandom returns 255, so no Quick Claw / Quick Draw roll lands (the AI counts
on neither) and a speed tie is skipped (the AI calls it a sure thing neither way). Prints every gap.
usage: python tools/fuzz_ai_order.py N [seed] [jobs]"""
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests/emulator'))
from battle_lab import Lab, Mon, base_battle, battle_const  # noqa: E402
from harness import ROM, SPECIES, Game  # noqa: E402
import test_battle_audit as A  # noqa: E402

ITEMS = [None] * 6 + ["CHOICE_SCARF", "QUICK_CLAW", "LEFTOVERS"]
STATUS = [None] * 4 + ["PAR"]
WEATHER = [{}] * 3 + list(A.WEATHER.values())


def cases(n, seed):
    rng = random.Random(seed)
    species = sorted(s for s, i in SPECIES.items() if i > 0 and not s.startswith(("EGG", "UNOWN_")))
    out = []
    for _ in range(n):
        out.append(tuple((rng.choice(species), rng.choice(ITEMS), rng.choice(STATUS), rng.randint(3, 11))
                         for _side in range(2)) + (rng.randrange(len(WEATHER)), rng.choice((0, 0, 3))))
    return out


def run(job):
    todo, state = job
    gaps, errors, ties = [], [], 0
    with Game(ROM) as game:
        lab = Lab(game, state)
        lab.silence()
        for player, enemy, w, trick_room in todo:
            try:
                mons = [Mon(s, "TACKLE", item=item, status=status) for s, item, status, _ in (player, enemy)]
                lab.setup([mons[0]], [mons[1]], wBattlePlayerAction=0, wCurPlayerMove="TACKLE",
                          wCurEnemyMove="TACKLE", wTrickRoomCount=trick_room, **WEATHER[w])
            except Exception as e:  # unknown item names
                errors.append((player, enemy, repr(e)[:80]))
                continue
            for side, (_, _, _, stage) in enumerate((player, enemy)):
                lab.game.write_raw(("wPlayerSpdLevel", "wEnemySpdLevel")[side], bytes([stage]))
                lab.run(("ApplyStatusEffectOnPlayerStats", "ApplyStatusEffectOnEnemyStats")[side], turn=side)
                lab.run(("CalcPlayerStats", "CalcEnemyStats")[side], turn=side)
            lab.run("GetBattleSpeeds")
            r = lab.game.gb.register_file
            hl, de = r.HL, r.D << 8 | r.E
            if hl == de:
                ties += 1
                continue
            lab.patch("BattleRandom", b"\x3e\xff\xc9")
            lab.run("DetermineMoveOrder", limit=60000)
            player_first = lab.carry()
            lab.unpatch()
            lab.run("DoesAIOutSpeedPlayer", turn=1)
            if lab.carry() == player_first:
                gaps.append((player, enemy, w, trick_room, de, hl, player_first))
    return gaps, errors, ties


if __name__ == '__main__':
    n = int(sys.argv[1]); seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    jobs = int(sys.argv[3]) if len(sys.argv) > 3 else 4
    todo = cases(n, seed)
    state = base_battle(ROM.resolve())
    with ProcessPoolExecutor(jobs) as pool:
        parts = list(pool.map(run, [(todo[k::jobs], state) for k in range(jobs)]))
    gaps = [g for p in parts for g in p[0]]
    errors = [e for p in parts for e in p[1]]
    names = ["none", "none", "none", "sun", "rain", "sand", "snow"]
    for player, enemy, w, tr, de, hl, first in gaps:
        print(f"GAP player {player} enemy {enemy} weather={names[w]} trick_room={tr} speeds {de}/{hl}: engine "
              f"{'player' if first else 'enemy'} first, the AI says the other")
    print(f"{len(todo)} cases, {len(gaps)} gaps, {sum(p[2] for p in parts)} ties skipped, {len(errors)} errors")
    for e in errors[:10]:
        print("ERR", e)
