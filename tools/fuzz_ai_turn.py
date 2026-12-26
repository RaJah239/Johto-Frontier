"""Seeded whole-turn fuzz (docs/engine_audit.md step 6.2): one turn in the engine (DetermineMoveOrder, each side's
move and residual damage, the end of the turn) against the simulation's (MSim_ChooseActions, MSim_PlayTurn): both
mons' HP after it, so KOs too (test_battle_audit.whole_turn). Random species (their abilities), one damaging move
each (draining and recoil moves too), held items (Life Orb, Focus Sash...), HP, statuses and weather. As the
simulation assumes: the enemy's lowest roll, the player's highest, no crits, every move hits. Speed ties are skipped
(the engine flips a coin); so are moves that lower the user's own stats (not played out: files/BATTLE AI.md).
Prints every gap. usage: python tools/fuzz_ai_turn.py N [seed] [jobs]"""
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests/emulator'))
sys.path.insert(0, str(ROOT / 'tools'))
from battle_lab import Lab, Mon, base_battle  # noqa: E402
from harness import ROM, SPECIES, Game  # noqa: E402
import test_battle_audit as A  # noqa: E402
import fuzz_ai_damage  # noqa: E402

SELF_DROPS = {"CLOSE_COMBAT", "SUPERPOWER", "OVERHEAT", "LEAF_STORM", "DRACO_METEOR", "HAMMER_ARM", "ICE_HAMMER"}
MOVES = [m for m in fuzz_ai_damage.MOVES if m not in SELF_DROPS] + ["GIGA_DRAIN", "DRAIN_PUNCH", "DOUBLE_EDGE",
                                                                     "FLARE_BLITZ"]
ITEMS = [None] * 5 + ["LEFTOVERS", "LIFE_ORB", "FOCUS_SASH", "CHOICE_BAND", "CHOICE_SPECS", "EXPERT_BELT",
                      "ROCKY_HELMET", "MUSCLE_BAND"]
STATUS = [None] * 6 + ["PSN", "BRN", "PAR"]
WEATHER = [{}] * 3 + list(A.WEATHER.values())


def cases(n, seed):
    rng = random.Random(seed)
    species = sorted(s for s, i in SPECIES.items()
                     if i > 0 and not s.startswith(("EGG", "UNOWN_")) and s != "HAXORUS")
    return [(tuple((rng.choice(species), rng.choice(MOVES), rng.choice(ITEMS), rng.choice(STATUS),
                    rng.choice((1.0, 1.0, 0.7, 0.4, 0.15))) for _side in range(2)), rng.randrange(len(WEATHER)))
            for _ in range(n)]


def run(job):
    todo, state = job
    gaps, errors, ties = [], [], 0
    with Game(ROM) as game:
        lab = Lab(game, state)
        lab.silence()
        for mons, w in todo:
            try:
                p, e = (Mon(s, move, item=item, status=status, hp=h) for s, move, item, status, h in mons)
                real, guess = A.whole_turn(lab, p, e, **WEATHER[w])
            except Exception as ex:  # unknown names
                errors.append((mons, w, repr(ex)[:90]))
                continue
            finally:
                lab.unpatch()
                lab.silence()
            if real is None:
                ties += 1
            elif any(abs(a - b) > 2 + max(a, b) // 50 for a, b in zip(real, guess)) or (0 in real) != (0 in guess):
                gaps.append((mons, w, real, guess))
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
    for mons, w, real, guess in gaps:
        print(f"GAP {mons} weather={names[w]}: engine {real} sim {guess}")
    print(f"{len(todo)} cases, {len(gaps)} gaps, {sum(p[2] for p in parts)} ties skipped, {len(errors)} errors")
    for e in errors[:12]:
        print("ERR", e)
