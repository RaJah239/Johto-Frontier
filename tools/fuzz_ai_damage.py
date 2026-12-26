"""Seeded damage fuzz (docs/engine_audit.md step 6.2): the engine's hit against the AI's prediction
(test_battle_audit.damage_differences: the enemy's lowest roll, the player's highest, no crit) for random species
(so their abilities), plain damaging moves, held items and weather. Prints every gap.
usage: python tools/fuzz_ai_damage.py N [seed] [jobs]"""
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests/emulator'))
from battle_lab import Lab, Mon, base_battle  # noqa: E402
from harness import ROM, SPECIES, Game  # noqa: E402
import test_battle_audit as A  # noqa: E402

MOVES = ["TACKLE", "BODY_SLAM", "EARTHQUAKE", "FLAMETHROWER", "SURF", "THUNDERBOLT", "ICE_BEAM", "PSYCHIC_M",
         "SHADOW_BALL", "CRUNCH", "CLOSE_COMBAT", "STONE_EDGE", "X_SCISSOR", "SLUDGE_BOMB", "ENERGY_BALL",
         "DRILL_PECK", "IRON_HEAD", "MOONBLAST", "DRAGON_CLAW", "WATERFALL", "FIRE_PUNCH", "ICE_PUNCH",
         "THUNDERPUNCH", "BULLET_PUNCH", "EXTREMESPEED", "MACH_PUNCH", "HURRICANE", "GIGA_DRAIN", "BUG_BUZZ",
         "DOUBLE_EDGE", "FIRE_BLAST", "HYDRO_PUMP", "THUNDER", "BLIZZARD", "PSYCHO_CUT", "AERIAL_ACE",
         "HEADBUTT", "CUT", "BITE", "QUICK_ATTACK", "KNOCK_OFF", "SEED_BOMB"]
ITEMS = [None] * 6 + ["LEFTOVERS", "LIFE_ORB", "CHOICE_BAND", "CHOICE_SPECS", "MUSCLE_BAND", "WISE_GLASSES",
                      "EVERSTONE", "CHARCOAL", "MYSTIC_WATER", "MAGNET", "BLACKBELT_I", "EXPERT_BELT", "ASSAULT_VEST"]
WEATHER = [{}] * 3 + list(A.WEATHER.values())


_engine_damage = A.engine_damage


def engine_damage(lab, attacker, defender, side, roll, **fields):
    # the move struct loaded first, as choosing the move does (CheckTurn's Taunt / Assault Vest checks read it)
    real_run = lab.run

    def run(name, *args, **kw):
        if name in ("DoPlayerTurn", "DoEnemyTurn"):
            real_run("UpdateMoveData", turn=side)
        return real_run(name, *args, **kw)
    lab.run = run
    try:
        return _engine_damage(lab, attacker, defender, side, roll, **fields)
    finally:
        lab.run = real_run


A.engine_damage = engine_damage


def cases(n, seed):
    rng = random.Random(seed)
    species = sorted(s for s, i in SPECIES.items() if 0 < i < 0xFE and not s.startswith(("EGG", "UNOWN_")))
    out = []
    for _ in range(n):
        out.append((rng.choice(species), rng.choice(MOVES), rng.choice(ITEMS), rng.choice(species),
                    rng.choice(ITEMS), rng.randrange(len(WEATHER))))
    return out


def run(job):
    todo, state = job
    gaps, errors = [], []
    with Game(ROM) as game:
        lab = Lab(game, state)
        lab.silence()
        for a, move, ai, d, di, w in todo:
            try:
                got = A.damage_differences(lab, [(Mon(a, move, item=ai), Mon(d, "SPLASH", item=di), WEATHER[w])])
            except Exception as e:  # unknown move / item names
                errors.append((a, move, ai, d, di, w, repr(e)[:80]))
                continue
            for att, dfn, fields, side, real, guess in got:
                gaps.append((a, move, ai, d, di, w, side, real, guess))
    return gaps, errors


if __name__ == '__main__':
    n = int(sys.argv[1]); seed = int(sys.argv[2]) if len(sys.argv) > 2 else 1
    jobs = int(sys.argv[3]) if len(sys.argv) > 3 else 4
    todo = cases(n, seed)
    state = base_battle(ROM.resolve())
    with ProcessPoolExecutor(jobs) as pool:
        parts = list(pool.map(run, [(todo[k::jobs], state) for k in range(jobs)]))
    gaps = [g for p in parts for g in p[0]]
    errors = [e for p in parts for e in p[1]]
    names = ["normal", "sun", "rain", "sand", "snow"]
    for a, move, ai, d, di, w, side, real, guess in gaps:
        wn = "none" if w < 3 else names[w - 2]
        print(f"GAP {side:6} {a}@{ai} {move} -> {d}@{di} weather={wn}: engine {real} sim {guess}")
    print(f"{len(todo)} cases, {len(gaps)} gaps, {len(errors)} errors")
    for e in errors[:10]:
        print("ERR", e)
