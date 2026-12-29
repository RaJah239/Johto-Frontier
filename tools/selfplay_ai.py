"""Strength by self-play (docs/engine_audit.md step 6.5): whole trainer battles in the engine (BattleTurn), the
trainer AI against a scripted player:
  random  any move with PP
  greedy  its hardest hit (power, attack / defence, STAB, type)
  smart   a KO when it moves first (priority too), a heal when low and safe, a set-up move or status move when the
          foe can't hurt it much, else its hardest hit by the damage formula (stat stages, items, fixed damage);
          after a faint, the mon with the best matchup (its hit on the foe against the foe's on it, speed)
  lookahead  plays out the next two turns in a model of the two mons that are out (Lookahead) for each move and each
          switch, against each of the foe's moves, and takes the best worst case; it also switches by choice (the
          battle menu's patch goes to PlayerSwitch), and after a faint sends out the mon with the best two turns
The other players never switch by choice. Each pair of teams is played twice, the AI with each team, so team strength
cancels out. Battles are seeded: the same ROM gives the same results, and two ROMs (an older build: --rom) can be
compared on the same battles.

usage: python tools/selfplay_ai.py N [seed] [jobs] [--policy random|greedy|smart|lookahead] [--sets 16|all]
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
        self.planned = None  # (lookahead: the move slot it chose in the battle menu)
        self.switches = 0
        self.names = {lab.game.move_id(MOVES[m]): m for mon in list(team) + list(foes) for m in mon.moves}
        self.struggle = lab.game.move_id(MOVES["STRUGGLE"])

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
        if not slots:  # no PP left: Struggle (as CheckPlayerHasUsableMoves, which the stubbed menu skips)
            self.planned = None
            game.write_raw("wCurMoveNum", b"\0")
            game.write_raw("wCurPlayerMove", bytes([self.struggle]))
            game.write_raw("wBattlePlayerAction", b"\0")
            return
        if self.policy == "greedy":
            slot = max(slots, key=self.hit)
        elif self.policy == "smart":
            slot = Smart(self).pick([self.names.get(moves[n]) for n in range(4)], slots)
        elif self.policy == "lookahead":
            slot = self.planned if self.planned is not None else \
                Lookahead(self).plan([self.names.get(moves[n]) for n in range(4)], slots, False)[0]
            self.planned = None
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
        elif alive and self.policy == "lookahead":
            alive = [Lookahead(self).pick_after_faint(alive)]
        if alive:
            self.lab.game.write_raw("wCurPartyMon", bytes([alive[0]]))

    def battle_menu(self, _):
        """(lookahead, the AI has thought) A move for the move hook, or a switch: BattleMenu's patch then goes to
        PlayerSwitch, as TryPlayerSwitch does after the party menu."""
        self.planned = None
        moves, pp = self.raw("wBattleMonMoves", 4), self.raw("wBattleMonPP", 4)
        slots = [n for n in range(4) if moves[n] and pp[n] & 0x3F] or [0]
        look = Lookahead(self)
        slot, switch = look.plan([self.names.get(moves[n]) for n in range(4)], slots, look.may_switch())
        if switch is None:
            self.planned = slot
            return
        game = self.lab.game
        count = min(255, self.raw("wAIPlayerSwitchCount")[0] + 1)
        game.write_raw("wAIPlayerSwitchCount", bytes([count]))
        game.write_raw("wLastPlayerMon", self.raw("wCurBattleMon"))
        game.write_raw("wCurPartyMon", bytes([switch]))
        game.write_raw("wCurBattleMon", bytes([switch]))
        game.write_raw("wBattlePlayerAction", b"\2")
        self.switches += 1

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


RECOIL = {"FLARE_BLITZ": 1 / 3, "DOUBLE_EDGE": 1 / 3, "WILD_CHARGE": 1 / 4}
BOOSTS = {"SWORDS_DANCE": {0: 2}, "DRAGON_DANCE": {0: 1, 2: 1}, "CURSE": {0: 1, 1: 1, 2: -1}, "BULK_UP": {0: 1, 1: 1},
          "CALM_MIND": {3: 1, 4: 1}, "NASTY_PLOT": {3: 2}}  # stat index: stages
DROPS = {"CLOSE_COMBAT": {1: -1, 4: -1}, "SUPERPOWER": {1: -1, 2: -1}}  # on the user
SLP, PSN, BRN, PAR = 0x07, 0x08, 0x10, 0x40


class Mind:
    """One side's mon in the lookahead's model: stats without stages, stages, HP, status and a few volatile flags."""
    __slots__ = ("stats", "stages", "types", "hp", "max", "item", "level", "status", "toxic", "seeded", "moves", "slot")

    def __init__(self, **kw):
        for k in self.__slots__:
            setattr(self, k, kw.get(k))

    def copy(self):
        m = Mind.__new__(Mind)
        for k in self.__slots__:
            setattr(m, k, getattr(self, k))
        m.stages = list(self.stages)
        return m

    def view(self):
        """The dict Smart.damage reads."""
        stats = [s * stage(self.stages[k]) for k, s in enumerate(self.stats)]
        if self.status & PAR:
            stats[2] /= 2
        return dict(stats=stats, types=self.types, level=self.level, item=self.item, status=self.status)


class Lookahead(Smart):
    """The "lookahead" player: plays out the next two turns in a model of the two mons that are out (damage by the
    formula, priority and speed, heals, set-up, Toxic / paralysis / sleep, Leech Seed, Protect, recoil, Life Orb,
    Leftovers) for each of its moves and each switch, against each of the foe's moves, and takes the one with the best
    worst case (mixed with the average). The value is both teams' HP shares (fainted 0), boosts and status."""
    WORST = 0.7  # weight of the foe's best reply against its average one

    def mind(self, who):
        p = self.p
        mon, levels, sub = ("wBattleMon", "wPlayerStatLevels", "wPlayer") if who == 0 else \
            ("wEnemyMon", "wEnemyStatLevels", "wEnemy")
        raw = p.raw(mon + "Attack", 10)
        status = p.raw(mon + "Status")[0]
        names = [p.names.get(m) for m in p.raw(mon + "Moves", 4)]
        if who == 1:  # (a lock: Choice items and Encore set the Encore bit)
            if p.raw(sub + "SubStatus5")[0] & 0x10:
                last = p.names.get(p.raw("wLastEnemyMove")[0])
                if last in names:
                    names = [last]
        toxic = p.raw(sub + "ToxicCount")[0] if p.raw(sub + "SubStatus5")[0] & 1 else 0
        return Mind(stats=[int.from_bytes(raw[2 * k:2 * k + 2], "big") for k in range(5)],
                    stages=list(p.raw(levels, 5)), types=p.raw(mon + "Type", 2), hp=p.word(mon + "HP"),
                    max=p.word(mon + "MaxHP"), item=self.item_name(p.raw(mon + "Item")[0]),
                    level=p.raw(mon + "Level")[0], status=status, toxic=toxic,
                    seeded=bool(p.raw(sub + "SubStatus4")[0] & 0x80), moves=[n for n in names if n])

    def bench(self, n, hp, status):
        mon = self.p.team[n]
        stats = self.lab.stats(mon)
        return Mind(stats=[stats[s] for s in ("Attack", "Defense", "Speed", "SpclAtk", "SpclDef")], stages=[7] * 5,
                    types=self.lab.types(mon), hp=hp, max=stats["HP"], item=mon.item, level=mon.level,
                    status=status, toxic=0, seeded=False, moves=list(mon.moves))

    def accuracy(self, name):
        if name is None:
            return 0
        return self.lab.move_data(name)[4] / 255

    def act(self, user, target, name, protected):
        """user uses name on target (the model). Returns True if target is protected this turn."""
        if user.status & SLP:
            user.status -= 1
            return False
        if name == "PROTECT":
            return True

        if name in HEALS:
            if name == "REST":
                user.hp, user.status, user.toxic = user.max, 2, 0
            else:
                user.hp = min(user.max, user.hp + user.max // 2)
            return False
        if name in BOOSTS:
            for k, d in BOOSTS[name].items():
                user.stages[k] = max(1, min(13, user.stages[k] + d))
            return False
        if protected:
            return False
        if name in STATUS_MOVES:
            immune = STATUS_MOVES[name]
            if not target.status and not any(type_id(t) in target.types for t in immune):
                if name == "TOXIC":
                    target.status, target.toxic = PSN, 1
                elif name == "THUNDER_WAVE":
                    target.status = PAR
                else:  # (Hypnosis: the chance to hit is in the value, see value)
                    target.status = 3
            return False
        if name == "LEECH_SEED":
            if type_id("GRASS") not in target.types:
                target.seeded = True
            return False
        dmg = self.damage(name, user.view(), target.view())
        if dmg <= 0:
            return False
        acc = self.accuracy(name)
        if acc < 0.95:
            dmg *= acc
        dmg = min(dmg, target.hp)
        target.hp -= dmg
        if name in RECOIL:
            user.hp = max(0, user.hp - dmg * RECOIL[name])
        if name == "GIGA_DRAIN":
            user.hp = min(user.max, user.hp + dmg / 2)
        if user.item == "LIFE_ORB":
            user.hp = max(0, user.hp - user.max / 10)
        for k, d in DROPS.get(name, {}).items():
            user.stages[k] = max(1, user.stages[k] + d)
        return False

    @staticmethod
    def end_of_turn(mon, foe):
        if mon.hp <= 0:
            return
        if mon.item == "LEFTOVERS":
            mon.hp = min(mon.max, mon.hp + mon.max / 16)
        if mon.status & PSN:
            mon.hp -= mon.max * (mon.toxic / 16 if mon.toxic else 1 / 8)
            if mon.toxic:
                mon.toxic += 1
        if mon.status & BRN:
            mon.hp -= mon.max / 8
        if mon.seeded and foe.hp > 0:
            drain = min(mon.hp, mon.max / 8)
            mon.hp -= drain
            foe.hp = min(foe.max, foe.hp + drain)
        mon.hp = max(0, mon.hp)

    def order(self, me, foe, mine, theirs):
        """True if me moves first."""
        def prio(name):
            return 4 if name == "PROTECT" else 2 if name == "EXTREMESPEED" else 1 if name in PRIORITY else 0
        if prio(mine) != prio(theirs):
            return prio(mine) > prio(theirs)
        return me.view()["stats"][2] >= foe.view()["stats"][2]

    def turn(self, me, foe, mine, theirs):
        me, foe = me.copy(), foe.copy()
        if mine is None:  # (switched in: only takes the hit)
            self.act(foe, me, theirs, False)
        elif self.order(me, foe, mine, theirs):
            guard = self.act(me, foe, mine, False)
            if foe.hp > 0:
                self.act(foe, me, theirs, guard)
        else:
            guard = self.act(foe, me, theirs, False)
            if me.hp > 0:
                self.act(me, foe, mine, guard)
        self.end_of_turn(me, foe)
        self.end_of_turn(foe, me)
        return me, foe

    def value(self, me, foe, rest):
        """rest: the other mons' HP shares, (mine, theirs)."""
        def mon(m):
            if m.hp <= 0:
                return 0
            v = m.hp / m.max
            v += 0.08 * sum(s - 7 for k, s in enumerate(m.stages) if k != 1 and k != 4 and s > 7)
            v += 0.04 * sum(s - 7 for k, s in enumerate(m.stages) if k in (1, 4) and s > 7)
            if m.status & SLP:
                v -= 0.25
            elif m.status & (PAR | BRN):
                v -= 0.15
            elif m.status & PSN:
                v -= 0.1 + 0.03 * (m.toxic or 0)
            if m.seeded:
                v -= 0.1
            return max(v, 0.05)
        return mon(me) + rest[0] - mon(foe) - rest[1]

    def reply(self, me, foe, mine, rest, depth):
        """The value of my move (None: just switched in) against the foe's replies."""
        out = []
        for theirs in foe.moves or [None]:
            a, b = self.turn(me, foe, mine, theirs)
            if depth > 1 and a.hp > 0 and b.hp > 0:
                v = max(self.reply(a, b, m, rest, depth - 1) for m in a.moves)
            else:
                v = self.value(a, b, rest)
            if theirs == "HYPNOSIS" and a.status & SLP and not me.status & SLP:
                miss = self.turn(me, foe, mine, None)  # (a miss: as if it did nothing)
                acc = self.accuracy("HYPNOSIS")
                v = acc * v + (1 - acc) * self.value(*miss, rest)
            out.append(v)
        return self.WORST * min(out) + (1 - self.WORST) * sum(out) / len(out)

    def rest(self, skip):
        """The HP shares of the mons not in the model: mine (all but skip), the foe's (all but the one out)."""
        p = self.p
        size = self.lab.party_struct
        count = p.raw("wPartyCount")[0]
        hps = p.raw("wPartyMon1HP", size * count)
        maxes = p.raw("wPartyMon1MaxHP", size * count)
        mine = sum(int.from_bytes(hps[n * size:n * size + 2], "big") / max(1, int.from_bytes(maxes[n * size:n * size + 2], "big"))
                   for n in range(count) if n not in skip)
        count = p.raw("wOTPartyCount")[0]
        out = p.raw("wCurOTMon")[0]
        hps = p.raw("wOTPartyMon1HP", size * count)
        maxes = p.raw("wOTPartyMon1MaxHP", size * count)
        theirs = sum(int.from_bytes(hps[n * size:n * size + 2], "big") / max(1, int.from_bytes(maxes[n * size:n * size + 2], "big"))
                     for n in range(count) if n != out)
        return mine, theirs

    def party(self):
        p = self.p
        size = self.lab.party_struct
        count = p.raw("wPartyCount")[0]
        hps = p.raw("wPartyMon1HP", size * count)
        status = p.raw("wPartyMon1Status", size * count)
        return [(n, int.from_bytes(hps[n * size:n * size + 2], "big"), status[n * size]) for n in range(count)]

    def plan(self, names, slots, may_switch):
        """(slot, None) for a move or (None, party index) for a switch. (The party's HP for the mon that's out can be
        stale: its HP comes from the battle mon.)"""
        me, foe = self.mind(0), self.mind(1)
        current = self.p.raw("wCurBattleMon")[0]
        if self.p.raw("wPlayerSubStatus5")[0] & 0x10:  # (locked: Choice items and Encore)
            last = self.p.names.get(self.p.raw("wLastPlayerMove")[0])
            if last in names:
                slots = [names.index(last)]
        me.moves = [names[n] for n in slots]
        rest = self.rest({current})
        best = max(((self.reply(me, foe, names[n], rest, 2), n) for n in slots), key=lambda x: x[0])
        choice = (best[1], None)
        if may_switch:
            for n, hp, status in self.party():
                if n == current or not hp:
                    continue
                them = self.bench(n, hp, status)
                mine, theirs = self.rest({n, current})
                rest2 = (mine + me.hp / me.max, theirs)
                v = self.reply(them, foe, None, rest2, 2) - 0.05  # (a switch gives the foe a free turn)
                if v > best[0]:
                    best, choice = (v, n), (None, n)
        return choice

    def pick_after_faint(self, alive):
        foe = self.mind(1)
        party = {n: (hp, status) for n, hp, status in self.party()}
        current = self.p.raw("wCurBattleMon")[0]

        def score(n):
            them = self.bench(n, *party[n])
            rest = self.rest({n, current})
            return max(self.reply(them, foe, m, rest, 2) for m in them.moves)
        return max(alive, key=score)

    def may_switch(self):
        p = self.p
        return not (p.raw("wPlayerSubStatus3")[0] & 0x02 or p.raw("wPlayerSubStatus4")[0] & 0x20
                    or p.raw("wPlayerSubStatus5")[0] & 0x02 or p.raw("wPlayerWrapCount")[0]
                    or p.raw("wEnemySubStatus5")[0] & 0x80)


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
    menu = game.symbol("BattleMenu")
    if policy == "lookahead":  # (then a switch: ld a, [wBattlePlayerAction] / cp SWITCH / jp z, PlayerSwitch)
        action, switch = game.symbol("wBattlePlayerAction")[1], game.symbol("PlayerSwitch")
        assert switch[0] == menu[0] or switch[1] < 0x4000
        lab.patch("BattleMenu", bytes([0xCD, think & 0xFF, think >> 8, 0xFA, action & 0xFF, action >> 8, 0xFE, 2,
                                       0xCA, switch[1] & 0xFF, switch[1] >> 8, 0xAF, 0xC9]))
    else:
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
    if policy == "lookahead":  # (after AI_Think's call)
        game.gb.hook_register(menu[0], menu[1] + 3, player.battle_menu, None)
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
        if policy == "lookahead":
            game.gb.hook_deregister(menu[0], menu[1] + 3)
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
    # draws (stalemates run to LIMIT) apart: one would swamp the average
    draw_turns = sorted(t for r, t in results if r == "draw")
    draws = len(draw_turns)
    decided = [t for r, t in results if r != "draw"]
    turns = sum(decided) / max(len(decided), 1)
    print(f"{len(results)} battles ({len(sets)} sets) vs {policy}: AI won {wins} ({100 * wins / len(results):.1f}%), "
          f"lost {len(results) - wins - draws}, {draws} draws; {turns:.1f} player turns a decided battle"
          + (f"; draws' turns {draw_turns}" if draws else ""))
