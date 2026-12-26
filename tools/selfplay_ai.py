"""Strength by self-play (docs/engine_audit.md step 6.5): whole trainer battles in the engine (BattleTurn), the
trainer AI against a simple player: "random" (any move with PP) or "greedy" (its hardest hit by power, attack /
defence, STAB and type). The player only attacks; after a faint it sends out its next mon. Each pair of teams is
played twice, the AI with each team, so team strength cancels out. Battles are seeded: the same ROM gives the same
results, and two ROMs (an older build: --rom) can be compared on the same battles.

usage: python tools/selfplay_ai.py N [seed] [jobs] [--policy random|greedy] [--rom path/to/johtofrontier.gbc]
       [--dump file] (each battle's result, to compare two ROMs battle by battle)"""
import random
import re
import sys
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'tests/emulator'))
from battle_lab import SILENT, Lab, Mon, base_battle, type_id  # noqa: E402
from harness import MOVES, ROM, Game  # noqa: E402

FAST = {"Speed": 252, "Attack": 252, "SpclAtk": 252}
BULKY = {"HP": 252, "Defense": 128, "SpclDef": 128}
SETS = [
    ("GARCHOMP", ("EARTHQUAKE", "DRAGON_CLAW", "SWORDS_DANCE", "ROCK_SLIDE"), "LIFE_ORB", FAST),
    ("ALAKAZAM", ("PSYCHIC_M", "SHADOW_BALL", "CALM_MIND", "RECOVER"), None, FAST),
    ("SNORLAX", ("BODY_SLAM", "EARTHQUAKE", "REST", "CURSE"), "LEFTOVERS", BULKY),
    ("MILOTIC", ("SURF", "ICE_BEAM", "RECOVER", "TOXIC"), "LEFTOVERS", BULKY),
    ("SCIZOR", ("BULLET_PUNCH", "X_SCISSOR", "SWORDS_DANCE", "ROOST"), "CHOICE_BAND", FAST),
    ("GENGAR", ("SHADOW_BALL", "SLUDGE_BOMB", "THUNDERBOLT", "HYPNOSIS"), "LIFE_ORB", FAST),
    ("TYRANITAR", ("CRUNCH", "STONE_EDGE", "EARTHQUAKE", "DRAGON_DANCE"), "LEFTOVERS", FAST),
    ("JOLTEON", ("THUNDERBOLT", "SHADOW_BALL", "THUNDER_WAVE", "SUBSTITUTE"), None, FAST),
    ("MACHAMP", ("CLOSE_COMBAT", "STONE_EDGE", "BULLET_PUNCH", "EARTHQUAKE"), "CHOICE_BAND", FAST),
    ("GYARADOS", ("WATERFALL", "EARTHQUAKE", "DRAGON_DANCE", "ICE_FANG"), "LEFTOVERS", FAST),
    ("UMBREON", ("PURSUIT", "TOXIC", "PROTECT", "REST"), "LEFTOVERS", BULKY),
    ("STARMIE", ("SURF", "THUNDERBOLT", "ICE_BEAM", "RECOVER"), "LIFE_ORB", FAST),
    ("DRAGONITE", ("OUTRAGE", "EXTREMESPEED", "EARTHQUAKE", "DRAGON_DANCE"), "LEFTOVERS", FAST),
    ("SKARMORY", ("DRILL_PECK", "SPIKES", "TOXIC", "ROOST"), "LEFTOVERS", BULKY),
    ("CELEBI", ("GIGA_DRAIN", "PSYCHIC_M", "LEECH_SEED", "RECOVER"), "LEFTOVERS", BULKY),
    ("METAGROSS", ("METEOR_MASH", "EARTHQUAKE", "BULLET_PUNCH", "ZEN_HEADBUTT"), "LIFE_ORB", FAST),
]
TEAM_SIZE = 3
LIMIT = 30000  # frames for a whole battle: past it, a draw


def type_chart():
    """{(attacker, defender): multiplier / 10} from the regular chart (data/types/type_matchups.asm)."""
    text = (ROOT / "data/types/type_matchups.asm").read_text(encoding="utf-8")
    text = text[text.index("TypeMatchups:"):text.index("TypeMatchupsForesight:")]
    mult = {"SUPER_EFFECTIVE": 2, "EFFECTIVE": 1, "NOT_VERY_EFFECTIVE": 0.5, "NO_EFFECT": 0}
    return {(type_id(a), type_id(d)): mult[m]
            for a, d, m in re.findall(r"type_matchup\s+(\w+),\s*(\w+),\s*(\w+)", text)}


def teams(n, seed):
    rng = random.Random(seed)
    for _ in range(n):
        picks = rng.sample(SETS, TEAM_SIZE * 2)
        yield [[Mon(s, *moves, item=item, evs=evs) for s, moves, item, evs in picks[k:k + TEAM_SIZE]]
               for k in (0, TEAM_SIZE)], rng.randrange(1, 255), rng.randrange(1, 255)


class Player:
    """The player's side: hooks on the stubbed move menu and party menu."""

    def __init__(self, lab, team, policy, rng, chart):
        self.lab, self.policy, self.rng, self.chart = lab, policy, rng, chart
        self.turns, self.result = 0, None
        self.trace = None
        self.names = {lab.game.move_id(MOVES[m]): m for mon in team for m in mon.moves}

    def raw(self, name, size=1):
        return bytes(self.lab.game.read_raw(name, size))

    def word(self, name):
        return int.from_bytes(self.raw(name, 2), "big")

    def pick_move(self, _):
        self.turns += 1
        game = self.lab.game
        if self.trace is not None:  # the AI's decision this turn (it has thought by now), and both HPs
            self.trace.append((self.raw("wCurEnemyMove")[0], self.raw("wEnemyIsSwitching")[0],
                               self.raw("wEnemySwitchMonIndex")[0], self.raw("wCurOTMon")[0],
                               self.word("wEnemyMonHP"), self.raw("wCurBattleMon")[0], self.word("wBattleMonHP")))
        moves, pp = self.raw("wBattleMonMoves", 4), self.raw("wBattleMonPP", 4)
        slots = [n for n in range(4) if moves[n] and pp[n] & 0x3F]
        if not slots:
            slots = [0]
        if self.policy == "greedy":
            slot = max(slots, key=self.hit)
        else:
            slot = self.rng.choice(slots)
        game.write_raw("wCurMoveNum", bytes([slot]))
        game.write_raw("wCurPlayerMove", bytes([moves[slot]]))
        game.write_raw("wBattlePlayerAction", b"\0")

    def hit(self, slot):
        name = self.names.get(self.raw("wBattleMonMoves", 4)[slot])
        if name is None:
            return 0
        _anim, _effect, power, kind = self.lab.move_data(name)[:4]
        move_type, category = kind & 0x3F, kind & 0xC0
        if not power or category == 0xC0:
            return 0
        special = category == 0x80
        attack = self.word("wBattleMonSpclAtk" if special else "wBattleMonAttack")
        defence = self.word("wEnemyMonSpclDef" if special else "wEnemyMonDefense")
        user, target = self.raw("wBattleMonType", 2), self.raw("wEnemyMonType", 2)
        value = power * attack / max(defence, 1) * (1.5 if move_type in user else 1)
        for t in set(target):
            value *= self.chart.get((move_type, t), 1)
        return value

    def pick_mon(self, _):
        count = self.raw("wPartyCount")[0]
        current = self.raw("wCurBattleMon")[0]
        size = self.lab.party_struct
        hps = self.raw("wPartyMon1HP", size * count)
        for n in range(count):
            if n != current and (hps[n * size] or hps[n * size + 1]):
                self.lab.game.write_raw("wCurPartyMon", bytes([n]))
                return

    def won(self, _):
        self.result = "player"

    def lost(self, _):
        self.result = "ai"


STUBS = {"MoveSelectionScreen": b"\xaf\xc9",  # xor a / ret: the move hook chose
         "ForcePickPartyMonInBattle": b"\xa7\xc9",  # and a / ret: the party hook chose
         "SetUpBattlePartyMenu": b"\xc9", "GiveExperiencePoints": b"\xc9",
         "CallInSafeGFXMode": b"\xc9"}  # it waits on the LCD; interrupts are off


def battle(lab, player_team, ai_team, policy, add, sub, chart, trace=None):
    game = lab.game
    # (a real trainer: its name is looked up when it sends a mon out)
    lab.setup(player_team, ai_team, wOtherTrainerClass=1, wOtherTrainerID=1)
    for name in SILENT:
        lab.patch(name, b"\xc9")
    for name, code in STUBS.items():
        lab.patch(name, code)
    # BattleMenu: the AI thinks (as behind the open menu), then the player fights
    think = game.symbol("AI_Think")[1]
    lab.patch("BattleMenu", bytes([0xCD, think & 0xFF, think >> 8, 0xAF, 0xC9]))
    ended = game.symbol("wBattleEnded")[1]
    for name in ("WinTrainerBattle", "LostBattle"):  # ld a, 1 / ld [wBattleEnded], a / ret
        lab.patch(name, bytes([0x3E, 1, 0xEA, ended & 0xFF, ended >> 8, 0xC9]))
    player = Player(lab, player_team, policy, random.Random(add * 256 + sub), chart)
    player.trace = trace
    hooks = [("MoveSelectionScreen", player.pick_move), ("ForcePickPartyMonInBattle", player.pick_mon),
             ("WinTrainerBattle", player.won), ("LostBattle", player.lost)]
    for name, fn in hooks:
        game.gb.hook_register(*game.symbol(name), fn, None)
    lab.seed(add, sub)
    # the RNG's own state (home/random.asm): the same for each battle on any ROM
    state = game.symbol("hRandomState")[1]
    game.gb.memory[state:state + 4] = [add, sub, add ^ 0x5A, sub ^ 0xA5]
    try:
        lab.run("BattleTurn", limit=LIMIT)
    except AssertionError:
        pass
    finally:
        for name, _ in hooks:
            game.gb.hook_deregister(*game.symbol(name))
        lab.unpatch()
    return player.result or "draw", player.turns


def run(job):
    todo, state, policy, rom = job
    chart = type_chart()
    out = []
    with Game(rom) as game:
        lab = Lab(game, state)
        for (a, b), add, sub in todo:
            for player_team, ai_team in ((a, b), (b, a)):
                out.append(battle(lab, player_team, ai_team, policy, add, sub, chart))
    return out


if __name__ == '__main__':
    args = sys.argv[1:]
    policy = "random"
    rom = ROM
    if "--policy" in args:
        i = args.index("--policy"); policy = args[i + 1]; del args[i:i + 2]
    dump = None
    if "--dump" in args:
        i = args.index("--dump"); dump = args[i + 1]; del args[i:i + 2]
    if "--rom" in args:
        i = args.index("--rom"); rom = Path(args[i + 1]); del args[i:i + 2]
    n = int(args[0]); seed = int(args[1]) if len(args) > 1 else 1
    jobs = int(args[2]) if len(args) > 2 else 4
    todo = list(teams(n, seed))
    state = base_battle(rom.resolve())
    with ProcessPoolExecutor(jobs) as pool:
        parts = list(pool.map(run, [(todo[k::jobs], state, policy, rom) for k in range(jobs)]))
    results = [r for p in parts for r in p]
    if dump:  # one line a battle, in the order of the teams: compare two ROMs' files line by line
        order = [k for j in range(jobs) for k in range(j, len(todo), jobs)]
        lines = {}
        for (k, part) in zip(order, (r for p in parts for r in zip(p[0::2], p[1::2]))):
            lines[k] = part
        with open(dump, "w") as f:
            for k in sorted(lines):
                (r1, t1), (r2, t2) = lines[k]
                f.write(f"{k} {r1} {t1} {r2} {t2}\n")
    wins = sum(r == "ai" for r, _ in results)
    draws = sum(r == "draw" for r, _ in results)
    turns = sum(t for _, t in results) / max(len(results), 1)
    print(f"{len(results)} battles vs {policy}: AI won {wins} ({100 * wins / len(results):.1f}%), "
          f"lost {len(results) - wins - draws}, {draws} draws; {turns:.1f} player turns a battle")
