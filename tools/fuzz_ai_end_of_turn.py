"""Seeded end-of-turn fuzz (docs/engine_audit.md step 6.2): both sides' HP after 3 ends of turn, the engine's
(ResidualDamage, HandleBetweenTurnEffects) against the simulation's (test_battle_audit.end_of_turn), for random
species, statuses, held items, weather and several effects at once (Toxic, Leech Seed, Curse, Nightmare, Wrap).
Prints every gap (more than 1 HP apart). usage: python tools/fuzz_ai_end_of_turn.py N [seed] [jobs]"""
import itertools
import random
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests/emulator'))
from battle_lab import Lab, Mon, base_battle  # noqa: E402
from harness import ROM, SPECIES, Game  # noqa: E402
import test_battle_audit as A  # noqa: E402

STATUS = [None] * 4 + ["PSN", "BRN", "FRZ", "SLP"]
ITEMS = [None] * 4 + ["LEFTOVERS", "TOXIC_ORB", "FLAME_ORB", "BERRY", "GOLD_BERRY", "SILVER_BERRY", "MIRACLEBERRY",
                      "PSNCUREBERRY", "BURNT_BERRY", "ICE_BERRY", "MINT_BERRY"]
WEATHER = [{}] * 3 + list(A.WEATHER.values())


def cases(n, seed):
    rng = random.Random(seed)
    # (not Tenacity's Haxorus: its cure is a 1/3 roll each turn, which the simulation counts on the 3rd turn)
    species = sorted(s for s, i in SPECIES.items()
                     if i > 0 and not s.startswith(("EGG", "UNOWN_")) and s != "HAXORUS")
    out = []
    for _ in range(n):
        mons = [(rng.choice(species), rng.choice(STATUS), rng.choice(ITEMS), rng.choice((1.0, 0.7, 0.45, 0.2)))
                for _side in range(2)]
        extra = {k: rng.random() < 0.3 for k in ("toxic", "seed", "curse", "nightmare", "wrap", "enemy seed")}
        out.append((mons, extra, rng.randrange(len(WEATHER))))
    return out


def fields_for(mons, extra, w):
    f = dict(WEATHER[w])
    for side, (who, (_, status, _, _)) in enumerate(zip(("Player", "Enemy"), mons)):
        if extra["toxic"] and status == "PSN":
            f[f"w{who}SubStatus5"] = A.bit("SUBSTATUS_TOXIC")
            f[f"w{who}ToxicCount"] = 2
        if extra["nightmare"] and status == "SLP":
            f[f"w{who}SubStatus1"] = f.get(f"w{who}SubStatus1", 0) | A.bit("SUBSTATUS_NIGHTMARE")
    if extra["seed"]:
        f["wPlayerSubStatus4"] = A.bit("SUBSTATUS_LEECH_SEED")
    if extra["enemy seed"]:
        f["wEnemySubStatus4"] = A.bit("SUBSTATUS_LEECH_SEED")
    if extra["curse"]:
        f["wEnemySubStatus1"] = f.get("wEnemySubStatus1", 0) | A.bit("SUBSTATUS_CURSE")
    if extra["wrap"]:
        f.update(wPlayerWrapCount=5, wPlayerTrappingMove="WRAP")
    return f


def end_of_turn(lab, player, enemy, turns, **fields):
    """test_battle_audit.end_of_turn, stopping at a faint after each side's residual damage too (the battle checks
    for one in between; the simulation's residual returns the winner there)."""
    real, guess = [], []
    lab.setup([player], [enemy], **fields)
    for _ in range(turns):
        for side in (A.PLAYER, A.ENEMY):
            lab.run("ResidualDamage", turn=side)
            hp = lab.word("wBattleMonHP"), lab.word("wEnemyMonHP")
            if not all(hp):
                real.append(hp)
                break
        else:
            try:
                lab.run("HandleBetweenTurnEffects", limit=600)
            except AssertionError:
                # a faint here (sandstorm, Wrap) goes on into the faint and send-out flow, which waits for the
                # player: count it as the faint it is
                if all((lab.word("wBattleMonHP"), lab.word("wEnemyMonHP"))):
                    raise
                real.append((lab.word("wBattleMonHP"), lab.word("wEnemyMonHP")))
                break
            real.append((lab.word("wBattleMonHP"), lab.word("wEnemyMonHP")))
            continue
        break
    lab.setup([player], [enemy], **fields)
    lab.game.write_raw("wMSimT1Kind", b"\0")
    lab.game.write_raw("wMSimInflict", b"\0")
    lab.run("MSim_SetupActive")
    lab.run("MSim_SetupSides")
    for turn in range(turns):
        lab.game.write_raw("wMSimTurns", bytes([32 - turn]))
        for name in ("MSim_PlayerResidual", "MSim_EnemyResidual"):
            lab.run(name)
            hp = lab.word("wMSimPlayerHP"), lab.word("wMSimEnemyHP")
            if not all(hp):
                guess.append(hp)
                break
        else:
            lab.run("MSim_EndOfTurn")
            guess.append((lab.word("wMSimPlayerHP"), lab.word("wMSimEnemyHP")))
            continue
        break
    return real, guess


def run(job):
    todo, state = job
    gaps, errors = [], []
    with Game(ROM) as game:
        lab = Lab(game, state)
        lab.silence()
        for mons, extra, w in todo:
            try:
                p, e = (Mon(s, "SPLASH", item=item, status=status, hp=hp) for s, status, item, hp in mons)
                real, guess = end_of_turn(lab, p, e, 3, **fields_for(mons, extra, w))
            except Exception as ex:  # unknown names
                errors.append((mons, repr(ex)[:80]))
                continue
            # (up to the first faint: the battle's turn ends there; the helper's simulation steps go on)
            end = next((k + 1 for k, hp in enumerate(real) if 0 in hp), len(real))
            real, guess = real[:end], guess[:end]
            if any(abs(a - b) > 1 for r, g in itertools.zip_longest(real, guess, fillvalue=(0, 0)) for a, b in zip(r, g)):
                gaps.append((mons, {k for k, v in extra.items() if v}, w, real, guess))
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
    names = ["none", "none", "none", "sun", "rain", "sand", "snow"]
    for mons, extra, w, real, guess in gaps:
        print(f"GAP {mons} {sorted(extra)} weather={names[w]}: engine {real} sim {guess}")
    print(f"{len(todo)} cases, {len(gaps)} gaps, {len(errors)} errors")
    for e in errors[:10]:
        print("ERR", e)
