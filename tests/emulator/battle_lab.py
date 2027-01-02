"""Any two teams in a trainer battle, for engine / AI comparisons and AI timing.

A Lab holds one real wild battle at its first menu, turned into a trainer battle.
setup() writes both teams (real species, base stats and moves from the ROM) and
clears everything else, so each case starts from the same field. run() calls one
routine and returns its emulated CPU cycles.
"""

import functools
import re
import sys

from battle_setup import start_wild_battle
from harness import MOVES, NUM_POKEMON, ROOT, SPECIES, Game
from opening import reach_town

sys.path.insert(0, str(ROOT / "tools"))
import ability_table as _ability_table  # noqa: E402


@functools.cache
def _ability_id_map():
    text = (ROOT / _ability_table.CONST_OUT).read_text(encoding="utf-8")
    id_by_name = {m.group(1).lower(): int(m.group(2))
                  for m in re.finditer(r"^\s*const\s+ABILITY_(\w+)\s*;\s*(\d+)", text, re.M)}
    name_by_id = {v: k for k, v in id_by_name.items()}
    return id_by_name, name_by_id


def _label_to_ability(label):
    """Map an ability list label (e.g. SolarPowerPokemon, Core_GutsPokemon) to its ability_table name, or None."""
    id_by_name, _ = _ability_id_map()
    s = label
    if s.startswith("Core_"):
        s = s[5:]
    for suffix in ("_AI", "HPLossPokemon", "Pokemon"):
        if s.endswith(suffix):
            s = s[: -len(suffix)]
    snake = re.sub(r"(?<!^)(?=[A-Z])", "_", s).lower()
    if snake in id_by_name:
        return snake
    return None

STATS = ("Attack", "Defense", "Speed", "SpclAtk", "SpclDef")
BASE_STAT_ORDER = ("HP",) + STATS
SIDES = ("Player", "Enemy")
PLAYER, ENEMY = 0, 1
SILENT = ("DelayFrame", "DelayFrames", "StdBattleTextbox", "PlayBattleAnim", "AnimateCurrentMove", "AnimateFailedMove",
          "RefreshBattleHuds", "UpdateBattleHuds", "WaitBGMap", "PlayStereoCry", "PlaySFX", "WaitSFX", "PrintText",
          "BattleTextbox", "UpdateEnemyHUD", "UpdatePlayerHUD", "ApplyTilemap",
          "ShowAbilityPopupCore")
WATCHED = {"wBattleMonStatus": 1, "wBattleMonItem": 1, "wBattleMonPP": 4, "wBattleMonHP": 2, "wPlayerScreens": 1,
           "wPlayerDisableCount": 1, "wPlayerTauntCount": 1, "wPlayerEncoreCount": 1, "wPlayerConfuseCount": 1,
           "wPlayerSubStatus1": 5, "wPlayerStatLevels": 7, "wEnemyMonHP": 2, "wEnemySubStatus5": 1}


@functools.cache
def constants(path):
    """{name: value} of the const lists in a constants file."""
    values, value = {}, 0
    for line in (ROOT / "constants" / path).read_text(encoding="utf-8").splitlines():
        words = line.split(";")[0].replace(",", " ").split()
        if words[:1] == ["const_def"]:
            value = int(words[1]) if len(words) > 1 else 0
        elif words[:1] == ["const_next"]:
            value = int(words[1])
        elif words[:1] == ["const_skip"]:
            value += int(words[1]) if len(words) > 1 else 1
        elif words[:1] == ["const"]:
            values[words[1]] = value
            value += 1
    return values


def item_id(name):
    return constants("item_constants.asm")[name] if name else 0


def battle_const(name):
    return constants("battle_constants.asm")[name]


def type_id(name):
    return constants("type_constants.asm")[name]


STATUS = {None: 0, "SLP": 3, "PSN": 8, "BRN": 16, "FRZ": 32, "PAR": 64}


class Mon:
    """One mon: species, up to 4 moves, item, and optional HP share, status, EVs."""

    def __init__(self, species, *moves, item=None, level=50, evs=None, hp=1.0, status=None, pp=None):
        self.species, self.moves, self.item, self.level = species, moves, item, level
        self.evs = evs or {"HP": 252, "Speed": 4}
        self.hp, self.status = hp, status
        self.pp = pp or [10] * len(moves)

    def __repr__(self):
        return f"{self.species}@{self.item}({', '.join(self.moves)})"


def base_battle(rom=None):
    """The save state every Lab starts from (about a minute of emulated play)."""
    with (Game(rom) if rom else Game()) as game:
        reach_town(game)
        start_wild_battle(game)
        return game.save_state()


OAM = 0xFE00
MENU_TOP = 128  # the battle menu's own icons sit below this row


def play_anim(game, move, turn, frames):
    """Play move's battle animation from the next VBlank interrupt; return each
    frame's (wBGP, sprites above the menu as (x, y)).

    The battle menu polls the joypad without DelayFrame, so the animation is entered
    at the VBlank entry ($0040) and returns there. Interrupts are off inside the
    handler, but the animation waits on VBlank, so it starts through a stub on the
    stack: ei, jp PlayBattleAnim."""
    gb, rf = game.gb, game.gb.register_file
    vblank = (0, 0x0040)
    bank, address = game.symbol("PlayBattleAnim")
    hrom = game.symbol("hROMBank")[1]
    entered = []

    def enter(_):
        if entered:
            return
        entered.append(1)
        game.write_raw("wFXAnimID", MOVES[move].to_bytes(2, "little"))
        gb.memory[game.symbol("hBattleTurn")[1]] = turn
        rf.SP -= 2
        gb.memory[rf.SP] = vblank[1] & 0xFF
        gb.memory[rf.SP + 1] = vblank[1] >> 8
        gb.memory[0x2000] = bank
        gb.memory[hrom] = bank
        stub = rf.SP - 8  # below the return address; overwritten once it has run
        for i, byte in enumerate((0xFB, 0xC3, address & 0xFF, address >> 8)):
            gb.memory[stub + i] = byte
        rf.PC = stub

    out = []
    gb.hook_register(*vblank, enter, None)
    try:
        for _ in range(frames):
            game._tick(1)
            sprites = [(gb.memory[OAM + i * 4 + 1] - 8, gb.memory[OAM + i * 4] - 16)
                       for i in range(40)
                       if 0 < gb.memory[OAM + i * 4] < MENU_TOP
                       and 0 < gb.memory[OAM + i * 4 + 1] < 168]
            out.append((game.read("wBGP")[0], sprites))
    finally:
        gb.hook_deregister(*vblank)
    assert entered and any(s for _, s in out), f"{move} drew no sprites"
    return out


class Lab:
    def __init__(self, game, state):
        self.game, self.state = game, state
        self.returned = None
        self.patched = {}
        self.lists = {}  # (bank, address) of an ability list: its test copy
        self.rom_bank = game.symbol("hROMBank")[1]
        mem = game.gb.memory
        bank, table = game.symbol("BaseData")
        size = game.symbol("wCurBaseDataEnd")[1] - game.symbol("wCurBaseData")[1]

        @functools.cache
        def base(species):
            at = table + size * (SPECIES[species] - 1)
            return bytes(mem[bank, at:at + size])
        self.base = base
        self.type_at = game.symbol("wBaseType1")[1] - game.symbol("wCurBaseData")[1]
        self.party_struct = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
        bank_moves, moves = game.symbol("Moves")

        @functools.cache
        def move_data(name):
            at = moves + 7 * (MOVES[name] - 1)
            return bytes(mem[bank_moves, at:at + 7])
        self.move_data = move_data
        # returned routines land here: nop (the hook: once, not in the loop), then jr -2
        mem[0, 0x100:0x103] = [0x00, 0x18, 0xFE]
        game.gb.hook_register(0, 0x100, self._landed, None)

    def _landed(self, _):
        if self.returned is None:
            self.returned = self.game.gb._cycles()

    # ROM patches (kept across load_state; undo with unpatch)

    def patch(self, name, code):
        bank, address = self.game.symbol(name)
        mem = self.game.gb.memory
        self.patched.setdefault((bank, address), []).append(bytes(mem[bank, address:address + len(code)]))
        mem[bank, address:address + len(code)] = list(code)

    def unpatch(self):
        for (bank, address), olds in self.patched.items():
            for old in reversed(olds):
                self.game.gb.memory[bank, address:address + len(old)] = list(old)
        self.patched.clear()
        if self.lists:
            self.game.gb.hook_deregister(*self.game.symbol("IsInSpeciesList"))
            self.lists.clear()
        self.game.write_raw("wPlayerAbilityCache", b"\0" * 10)

    def silence(self):
        """No text, animations, sounds or waits, so whole moves run with interrupts off. Every move
        hits, and other random rolls get 1."""
        for name in SILENT:
            self.patch(name, b"\xc9")
        self.patch("BattleRandom", b"\x3e\x01\xc9")

    def enemy_uses(self, move):
        """The engine's whole move. Returns what it changed on the field: {symbol: (before, after)}."""
        self.game.write("wCurEnemyMove", [MOVES[move]])
        before = {name: self.game.read_raw(name, size) for name, size in WATCHED.items()}
        self.run("DoEnemyTurn")
        after = {name: self.game.read_raw(name, size) for name, size in WATCHED.items()}
        return {name: (before[name], after[name]) for name in WATCHED if before[name] != after[name]}

    def ability(self, label, *species):
        """Make species (names) the only ones in an ability list, wherever it's read.
        Updates both SpeciesAbilities (for table/cache lookups) and the ROM-header
        IsInSpeciesList hook (for any remaining list lookups)."""
        mem = self.game.gb.memory
        ab_name = _label_to_ability(label)
        if ab_name is not None:
            id_by_name, name_by_id = _ability_id_map()
            ab_id = id_by_name[ab_name]
            bank, base = self.game.symbol("SpeciesAbilities")
            targets = {SPECIES[s] for s in species}
            for idx in range(1, NUM_POKEMON + 1):
                off = base + idx * 4
                ab1, ab2 = mem[bank, off], mem[bank, off + 1]
                cur = [x for x in (ab1, ab2) if x]
                had = ab_id in cur
                want = idx in targets
                if had == want:
                    continue
                if had:
                    cur = [x for x in cur if x != ab_id]
                if want:
                    if len(cur) >= 2:
                        cur = [cur[0], ab_id]
                    else:
                        cur.append(ab_id)
                cur.sort()
                new_ab1 = cur[0] if len(cur) >= 1 else 0
                new_ab2 = cur[1] if len(cur) >= 2 else 0
                lo = hi = 0
                for x in cur:
                    n_lo, n_hi = _ability_table.category_masks(name_by_id[x])
                    lo |= n_lo
                    hi |= n_hi
                new_bytes = bytes([new_ab1, new_ab2, lo, hi])
                self.patched.setdefault((bank, off), []).append(bytes(mem[bank, off:off + 4]))
                mem[bank, off:off + 4] = list(new_bytes)
            self.game.write_raw("wPlayerAbilityCache", b"\0" * 10)

        try:
            sym = self.game.symbol(label)
        except ValueError:
            return
        at = 0x104 + sum(len(words) for words, _ in set(self.lists.values()))
        words = b"".join(SPECIES[s].to_bytes(2, "little") for s in species) + b"\xff\xff"
        assert at + len(words) <= 0x134, "too many lists"
        mem[0, at:at + len(words)] = list(words)
        if not self.lists:
            self.game.gb.hook_register(*self.game.symbol("IsInSpeciesList"), self._list_lookup, None)
        self.lists[sym] = words, at
        copy = self.game.gb.symbol_lookup
        try:
            self.lists[copy(label + "_AI")] = words, at  # the AI's own copy of the list
        except ValueError:
            pass

    def _list_lookup(self, _):
        reg = self.game.gb.register_file
        found = self.lists.get((self.game.gb.memory[self.rom_bank] if reg.HL >= 0x4000 else 0, reg.HL))
        if found:
            reg.HL = found[1]

    # the field

    def stats(self, mon):
        base = self.base(mon.species)
        out = {}
        for n, stat in enumerate(BASE_STAT_ORDER):
            value = ((base[1 + n] + 15) * 2 + mon.evs.get(stat, 0) // 4) * mon.level // 100
            out[stat] = value + (mon.level + 10 if stat == "HP" else 5)
        return out

    def types(self, mon):
        return bytes(self.base(mon.species)[self.type_at:self.type_at + 2])

    def _moves(self, mon):
        ids = [self.game.move_id(MOVES[m]) for m in mon.moves]
        return bytes(ids + [0] * (4 - len(ids))), bytes(list(mon.pp) + [0] * (4 - len(mon.pp)))

    def _put_party(self, prefix, team):
        game = self.game
        ids = [game.mon_id(SPECIES[mon.species]) for mon in team]
        game.write_raw(f"w{prefix}PartyCount", bytes([len(team)]))
        game.write_raw(f"w{prefix}PartySpecies", bytes(ids + [0xFF]))
        for n, mon in enumerate(team, 1):
            name = f"w{prefix}PartyMon{n}"
            stats = self.stats(mon)
            moves, pp = self._moves(mon)
            game.write_raw(f"{name}Species", bytes(self.party_struct))
            fields = {"Species": [ids[n - 1]], "Item": [item_id(mon.item)], "Moves": moves, "PP": pp,
                      "HPEV": [mon.evs.get(s, 0) for s in BASE_STAT_ORDER], "DVs": [255, 255],
                      "Happiness": [255], "Level": [mon.level], "Status": [STATUS[mon.status]],
                      "HiddenPowerType": [type_id("ICE")]}
            for field, data in fields.items():
                game.write_raw(name + field, bytes(data))
            game.write_raw(name + "HP", self._hp(mon).to_bytes(2, "big"))
            game.write_raw(name + "MaxHP", b"".join(stats[s].to_bytes(2, "big") for s in BASE_STAT_ORDER))

    def _hp(self, mon):
        return max(int(self.stats(mon)["HP"] * mon.hp), 1 if mon.hp else 0)

    def _put_active(self, side, mon):
        game = self.game
        name = ("wBattleMon", "wEnemyMon")[side]
        stats = self.stats(mon)
        moves, pp = self._moves(mon)
        battle_stats = b"".join(stats[s].to_bytes(2, "big") for s in STATS)
        species = bytes([game.mon_id(SPECIES[mon.species])])
        fields = {"Species": species, "Item": [item_id(mon.item)], "Moves": moves, "PP": pp, "Away": [0],
                  "HiddenPowerType": [type_id("ICE")], "UnownForm": [0], "DVs": [255, 255], "Happiness": [255],
                  "Level": [mon.level], "Status": [STATUS[mon.status], 0], "HP": self._hp(mon).to_bytes(2, "big"),
                  "MaxHP": stats["HP"].to_bytes(2, "big"), "Attack": battle_stats, "Type": self.types(mon)}
        for field, data in fields.items():
            game.write_raw(name + field, bytes(data))
        game.write_raw(("wPlayerStats", "wEnemyStats")[side], battle_stats)
        if side == ENEMY:
            game.write_raw("wTempEnemyMonSpecies", species)

    def setup(self, player, enemy, *, seen=None, **fields):
        """Fresh field: both teams' first mons out, then fields (symbol=bytes or int)."""
        game = self.game
        game.load_state(self.state)
        self.player, self.enemy = player, enemy
        zero = lambda first, last: game.write_raw(
            first, bytes(game.symbol(last)[1] - game.symbol(first)[1]))
        zero("wCriticalHit", "wBattleReward")
        zero("wPlayerRolloutCount", "wPlayerDamageTaken")
        zero("wDisabledMove", "wLoweredStat")
        zero("wTrickRoomCount", "wBattleEnded")
        zero("wLastPlayerMon", "wExpShare")
        zero("wAIPlayerHabits", "wAIPlayerHabitsEnd")
        for name in ("wCurOTMon", "wCurBattleMon", "wBattleMonPartySlot", "wBattleType", "wNeutralizingGas",
                     "wEnemyGoesFirst", "wEnemyIsSwitching", "wPlayerIsSwitching", "wMSimJustSwitched",
                     "wMSimMoveWinsVs", "wMSimActiveCached", "wAIBatonPass", "wMSimMode", "wAISwitchCount",
                     "wAIPlayerSwitchCount", "wAIProtectMon", "wAIProtectHist", "wAITeleportPlan", "wLinkMode",
                     "wPlayerSubstituteHP", "wEnemySubstituteHP", "wEffectFailed", "wHalfDamage", "wEnemyTurnsTaken",
                     "wPlayerTurnsTaken", "wTempBattleMonSpecies", "wEntryAbilitiesPending", "wInBattleTowerBattle"):
            game.write_raw(name, b"\0")
        game.write_raw("wAISwitchedFrom", b"\xff\xff\0")
        game.write_raw("wPlayerStatLevels", b"\7" * 7)
        game.write_raw("wEnemyStatLevels", b"\7" * 7)
        game.write_raw("wBattleMode", b"\2")
        game.write_raw("wTrainerClass", b"\1")
        self._put_party("", player)
        self._put_party("OT", enemy)
        self._put_active(PLAYER, player[0])
        self._put_active(ENEMY, enemy[0])
        game.write_raw("wTempBattleMonSpecies", bytes([game.mon_id(SPECIES[player[0].species])]))
        game.write_raw("wAIPlayerSeenMons", bytes([1 if seen is None else seen]))
        game.write_raw("wBattleParticipantsNotFainted", b"\1")
        for name, data in fields.items():
            if name.endswith("Moves") or name.endswith("Move"):
                self.game.write(name, [MOVES[data]] if isinstance(data, str) else data)
            else:
                game.write_raw(name, bytes([data]) if isinstance(data, int) else bytes(data))
        self.seed(23, 83)

    def seed(self, add, sub):
        """Seed Random: its xorshift state (hRandomAdd / hRandomSub alone are
        overwritten by the next call), never zero, which would reseed from the
        divider."""
        mem = self.game.gb.memory
        mem[self.game.symbol("hRandomAdd")[1]] = add
        mem[self.game.symbol("hRandomSub")[1]] = sub
        state = self.game.symbol("hRandomState")[1]
        mem[state:state + 4] = [add, sub, add ^ 0x5A, sub | 1]

    def word(self, name):
        return int.from_bytes(self.game.read_raw(name, 2), "big")

    def run(self, name, *, a=None, bc=None, de=None, hl=None, turn=None, limit=1200):
        """Call a routine with interrupts off; return the CPU cycles it took.
        carry() and the registers are valid after it."""
        gb, game = self.game.gb, self.game
        bank, address = game.symbol(name)
        stack_top = game.symbol("wStackTop")[1]
        mem, reg = gb.memory, gb.register_file
        mem[0xFFFF] = 0
        mem[0xFF70] = 1
        if address >= 0x4000:
            mem[0x2000] = bank
            mem[game.symbol("hROMBank")[1]] = bank
        if turn is not None:
            mem[game.symbol("hBattleTurn")[1]] = turn
        mem[stack_top - 2:stack_top] = [0, 1]
        reg.SP, reg.PC = stack_top - 2, address
        if a is not None:
            reg.A = a
        if bc is not None:
            reg.B, reg.C = bc >> 8, bc & 0xFF
        if de is not None:
            reg.D, reg.E = de >> 8, de & 0xFF
        if hl is not None:
            reg.HL = hl
        self.returned = None
        start = gb._cycles()
        for _ in range(limit):
            game._tick(1)
            if self.returned is not None:
                assert reg.SP == stack_top, name
                return self.returned - start
        raise AssertionError(f"{name} failed to return (PC {mem[0xFF70]:x}:{reg.PC:04x})")

    def carry(self):
        return bool(self.game.gb.register_file.F & 0x10)

    def think(self):
        """The AI's whole decision, as BattleTurn makes it: (move, plan, cycles)."""
        chosen = []  # the move AIChooseMove chose (AI_PlanSwitch may change it for a pivot)
        gb = self.game.gb
        gb.hook_register(*self.game.symbol("AI_PlanSwitch"),
                         lambda _: chosen or chosen.append(self.game.read_raw("wCurEnemyMoveNum")[0]), None)
        try:
            cycles = self.run("AI_Think")
        finally:
            gb.hook_deregister(*self.game.symbol("AI_PlanSwitch"))
        move = chosen[0]
        plan = self.game.read_raw("wAITeleportPlan")[0]
        name = self.enemy[0].moves[move] if move < len(self.enemy[0].moves) else None
        switch = self.game.read_raw("wEnemySwitchMonIndex")[0]
        if plan == battle_const("AI_TELEPORT_PLAN_SWITCH"):
            return ("switch", self.enemy[switch - 1].species if switch else None), cycles
        return ("move", name), cycles
