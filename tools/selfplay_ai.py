"""Strength by self-play (docs/engine_audit.md step 6.5): whole trainer battles in the engine (BattleTurn), the
trainer AI against a scripted player:
  random  any move with PP
  greedy  its hardest hit (power, attack / defence, STAB, type)
  smart   a KO when it moves first (priority too), a heal when low and safe, a set-up move or status move when the
          foe can't hurt it much, else its hardest hit by the damage formula (stat stages, items, fixed damage);
          after a faint, the mon with the best matchup (its hit on the foe against the foe's on it, speed)
The player never switches by choice. Each pair of teams is played twice, the AI with each team, so team strength
cancels out. Battles are seeded: the same ROM gives the same results, and two ROMs (an older build: --rom) can be
compared on the same battles.

usage: python tools/selfplay_ai.py N [seed] [jobs] [--policy random|greedy|smart] [--sets 16|all]
       [--rom path/to/johtofrontier.gbc] [--dump file] (each battle's result, to compare two ROMs battle by battle)"""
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
EXTRA_SETS = [  # (--sets all: 40 sets)
    ("BLISSEY", ("SEISMIC_TOSS", "SOFTBOILED", "TOXIC", "THUNDER_WAVE"), "LEFTOVERS", BULKY),
    ("CLEFABLE", ("MOONBLAST", "CALM_MIND", "SOFTBOILED", "FLAMETHROWER"), "LEFTOVERS", BULKY),
    ("HERACROSS", ("CLOSE_COMBAT", "MEGAHORN", "STONE_EDGE", "EARTHQUAKE"), "CHOICE_BAND", FAST),
    ("ZAPDOS", ("THUNDERBOLT", "HURRICANE", "ROOST", "HEAT_WAVE"), "LEFTOVERS", FAST),
    ("ARCANINE_H", ("FLARE_BLITZ", "EXTREMESPEED", "WILD_CHARGE", "CLOSE_COMBAT"), "LIFE_ORB", FAST),
    ("LAPRAS", ("ICE_BEAM", "SURF", "THUNDERBOLT", "REST"), "LEFTOVERS", BULKY),
    ("ESPEON", ("PSYCHIC_M", "SHADOW_BALL", "CALM_MIND", "RECOVER"), "LIFE_ORB", FAST),
    ("VAPOREON", ("SURF", "ICE_BEAM", "REST", "TOXIC"), "LEFTOVERS", BULKY),
    ("RHYDON", ("EARTHQUAKE", "STONE_EDGE", "MEGAHORN", "SWORDS_DANCE"), "LEFTOVERS", FAST),
    ("KINGDRA", ("SURF", "DRAGON_PULSE", "ICE_BEAM", "DRAGON_DANCE"), "LIFE_ORB", FAST),
    ("AERODACTYL", ("STONE_EDGE", "EARTHQUAKE", "AERIAL_ACE", "CRUNCH"), "CHOICE_BAND", FAST),
    ("HOUNDOOM", ("FLAMETHROWER", "DARK_PULSE", "NASTY_PLOT", "SLUDGE_BOMB"), "LIFE_ORB", FAST),
    ("STEELIX", ("EARTHQUAKE", "IRON_HEAD", "STEALTH_ROCK", "ROAR"), "LEFTOVERS", BULKY),
    ("POLIWRATH", ("WATERFALL", "CLOSE_COMBAT", "BULK_UP", "ICE_PUNCH"), "LEFTOVERS", FAST),
    ("AMPHAROS", ("THUNDERBOLT", "FOCUS_BLAST", "THUNDER_WAVE", "DRAGON_PULSE"), "LEFTOVERS", BULKY),
    ("URSARING", ("BODY_SLAM", "CLOSE_COMBAT", "SWORDS_DANCE", "CRUNCH"), "LIFE_ORB", FAST),
    ("CROBAT", ("SLUDGE_BOMB", "AERIAL_ACE", "U_TURN", "ROOST"), "LEFTOVERS", FAST),
    ("SUICUNE", ("SURF", "ICE_BEAM", "CALM_MIND", "REST"), "LEFTOVERS", BULKY),
    ("ENTEI", ("FLARE_BLITZ", "EXTREMESPEED", "STONE_EDGE", "CRUNCH"), "CHOICE_BAND", FAST),
    ("RAIKOU", ("THUNDERBOLT", "SHADOW_BALL", "CALM_MIND", "HIDDEN_POWER"), "LEFTOVERS", FAST),
    ("FERROTHORN", ("SPIKES", "LEECH_SEED", "TOXIC", "IRON_HEAD"), "LEFTOVERS", BULKY),
    ("BLAZIKEN", ("FLARE_BLITZ", "CLOSE_COMBAT", "SWORDS_DANCE", "STONE_EDGE"), "LIFE_ORB", FAST),
    ("SALAMENCE", ("OUTRAGE", "EARTHQUAKE", "DRAGON_DANCE", "FLAMETHROWER"), "LIFE_ORB", FAST),
    ("LUCARIO", ("CLOSE_COMBAT", "EXTREMESPEED", "SWORDS_DANCE", "CRUNCH"), "LIFE_ORB", FAST),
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


def teams(n, seed, sets=SETS):
    rng = random.Random(seed)
    for _ in range(n):
        picks = rng.sample(sets, TEAM_SIZE * 2)
        yield [[Mon(s, *moves, item=item, evs=evs) for s, moves, item, evs in picks[k:k + TEAM_SIZE]]
               for k in (0, TEAM_SIZE)], rng.randrange(1, 255), rng.randrange(1, 255)


class Player:
    """The player's side: hooks on the stubbed move menu and party menu."""

    def __init__(self, lab, team, policy, rng, chart, foes=()):
        self.lab, self.team, self.policy, self.rng, self.chart = lab, team, policy, rng, chart
        self.turns, self.result = 0, None
        self.trace = None
        self.names = {lab.game.move_id(MOVES[m]): m for mon in list(team) + list(foes) for m in mon.moves}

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
        elif self.policy == "smart":
            slot = Smart(self).pick([self.names.get(moves[n]) for n in range(4)], slots)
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
        alive = [n for n in range(count) if n != current and (hps[n * size] or hps[n * size + 1])]
        if alive and self.policy == "smart":
            alive.sort(key=lambda n: -Smart(self).matchup(self.team[n], int.from_bytes(hps[n * size:n * size + 2], "big")))
        if alive:
            self.lab.game.write_raw("wCurPartyMon", bytes([alive[0]]))

    def won(self, _):
        self.result = "player"

    def lost(self, _):
        self.result = "ai"


PRIORITY = {"BULLET_PUNCH", "EXTREMESPEED", "MACH_PUNCH", "SUCKER_PUNCH", "AQUA_JET", "QUICK_ATTACK", "ICE_SHARD",
            "SHADOW_SNEAK", "VACUUM_WAVE"}
HEALS = {"RECOVER", "ROOST", "SOFTBOILED", "SLACK_OFF", "MILK_DRINK", "REST"}
SETUP = {"SWORDS_DANCE": 0, "DRAGON_DANCE": 0, "CURSE": 0, "BULK_UP": 0, "CALM_MIND": 3, "NASTY_PLOT": 3}  # stat
STATUS_MOVES = {"TOXIC": ("POISON", "STEEL"), "THUNDER_WAVE": ("GROUND", "ELECTRIC"), "HYPNOSIS": ()}
FIXED = {"SEISMIC_TOSS", "NIGHT_SHADE"}
ITEM_BOOST = {"LIFE_ORB": (1.3, 1.3), "CHOICE_BAND": (1.5, 1), "CHOICE_SPECS": (1, 1.5)}  # (physical, special)


def stage(level):
    s = level - 7
    return (2 + s) / 2 if s >= 0 else 2 / (2 - s)


class Smart:
    """The "smart" player's choices, from the battle state (both sides' moves, stats, stages, HP)."""

    def __init__(self, player):
        self.p, self.lab = player, player.lab

    def side(self, who):
        """(stats [atk, def, spd, satk, sdef] with stages, types, HP, max HP, item, level, status) of a side's mon."""
        p = self.p
        mon, levels = ("wBattleMon", "wPlayerStatLevels") if who == 0 else ("wEnemyMon", "wEnemyStatLevels")
        raw = p.raw(mon + "Attack", 10)
        lv = p.raw(levels, 5)
        stats = [int.from_bytes(raw[2 * k:2 * k + 2], "big") * stage(lv[k]) for k in range(5)]
        status = p.raw(mon + "Status")[0]
        if status & 0x40:  # paralysis
            stats[2] /= 2
        item = self.item_name(p.raw(mon + "Item")[0])
        return dict(stats=stats, types=p.raw(mon + "Type", 2), hp=p.word(mon + "HP"), max=p.word(mon + "MaxHP"),
                    item=item, level=p.raw(mon + "Level")[0], status=status, stages=lv)

    def item_name(self, item):
        from battle_lab import item_id
        for name in ITEM_BOOST:
            try:
                if item_id(name) == item:
                    return name
            except Exception:
                pass
        return None

    def damage(self, name, user, target):
        """The damage formula's middle roll (no crits; burn halves physical)."""
        if name is None:
            return 0
        if name in FIXED:
            return user["level"]
        _anim, _effect, power, kind = self.lab.move_data(name)[:4]
        move_type, category = kind & 0x3F, kind & 0xC0
        if not power or category == 0xC0:
            return 0
        special = category == 0x80
        attack = user["stats"][3 if special else 0]
        defence = target["stats"][4 if special else 1]
        base = (2 * user["level"] // 5 + 2) * power * attack / max(defence, 1) / 50 + 2
        if move_type in user["types"]:
            base *= 1.5
        for t in set(target["types"]):
            base *= self.p.chart.get((move_type, t), 1)
        base *= ITEM_BOOST.get(user["item"], (1, 1))[special]
        if not special and user["status"] & 0x10:  # burn
            base /= 2
        return base * 0.925

    def foe_best(self, me, foe):
        moves = self.p.raw("wEnemyMonMoves", 4)
        return max([self.damage(self.p.names.get(m), foe, me) for m in moves if m] + [0])

    def pick(self, names, slots):
        me, foe = self.side(0), self.side(1)
        faster = me["stats"][2] > foe["stats"][2]
        hits = {n: self.damage(names[n], me, foe) for n in slots}
        threat = self.foe_best(me, foe)
        kos = [n for n in slots if hits[n] * 0.92 >= foe["hp"]]
        first = [n for n in kos if faster or names[n] in PRIORITY]
        if first:
            return max(first, key=lambda n: hits[n])
        for n in slots:
            if names[n] in HEALS and me["hp"] * 100 < me["max"] * (35 if names[n] == "REST" else 45) \
                    and threat < me["max"] * 0.5:
                return n
        for n in slots:
            if names[n] in SETUP and me["stages"][SETUP[names[n]]] < 9 and me["hp"] * 10 >= me["max"] * 6 \
                    and threat * 2 < me["hp"]:
                return n
        if not foe["status"] and threat * 2.5 < me["hp"]:
            for n in slots:
                immune = STATUS_MOVES.get(names[n])
                if immune is not None and not any(type_id(t) in foe["types"] for t in immune):
                    return n
        return max(slots, key=lambda n: hits[n])

    def matchup(self, mon, hp):
        """A bench mon against the foe that's out: its best hit's share of the foe's HP, less the foe's on it, and
        a little for moving first."""
        foe = self.side(1)
        stats = self.lab.stats(mon)
        me = dict(stats=[stats[s] for s in ("Attack", "Defense", "Speed", "SpclAtk", "SpclDef")],
                  types=self.lab.types(mon), hp=hp, max=stats["HP"], item=mon.item, level=mon.level, status=0)
        mine = max(self.damage(m, me, foe) for m in mon.moves) / max(foe["hp"], 1)
        theirs = self.foe_best(me, foe) / max(hp, 1)
        return min(mine, 1.5) - min(theirs, 1.5) + (0.25 if me["stats"][2] > foe["stats"][2] else 0)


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
    player = Player(lab, player_team, policy, random.Random(add * 256 + sub), chart, ai_team)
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
    sets = SETS + EXTRA_SETS
    if "--sets" in args:
        i = args.index("--sets"); sets = SETS if args[i + 1] == "16" else sets; del args[i:i + 2]
    if "--rom" in args:
        i = args.index("--rom"); rom = Path(args[i + 1]); del args[i:i + 2]
    n = int(args[0]); seed = int(args[1]) if len(args) > 1 else 1
    jobs = int(args[2]) if len(args) > 2 else 4
    todo = list(teams(n, seed, sets))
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
    print(f"{len(results)} battles ({len(sets)} sets) vs {policy}: AI won {wins} ({100 * wins / len(results):.1f}%), "
          f"lost {len(results) - wins - draws}, {draws} draws; {turns:.1f} player turns a battle")
