"""Protect turn equivalence between ROMs: the event sequence, results and the
duration as a function of the input phase (the benchmark presses A on a fixed
period, so the text waits quantize the duration).

Run with JF_ROM=<rom>; prints a JSON report."""
import argparse
import hashlib
import importlib.metadata
import json
from pathlib import Path
import platform
import statistics
import subprocess
import sys
import time

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tests/emulator"))
from harness import Game, ROM, rom_is_dynamic, HAS_MOVES
from opening import reach_town
from battle_setup import queue_warp


class RoutineTimer:
    """Observe real CALL/RET boundaries, checking the returned stack depth."""
    def __init__(self, game, name, end=None):
        self.game, self.name = game, name
        self.result = None
        self.return_hook = None
        self.end = end
        self.start = None
        game.gb.hook_register(*game.symbol(name), self.enter, None)
        if end:
            game.gb.hook_register(*game.symbol(end), self.leave, None)

    def enter(self, _):
        if self.return_hook is not None or self.result is not None:
            return
        gb = self.game.gb
        if self.end:
            if self.start is None:
                self.start = gb.frame_count
            return
        sp = gb.register_file.SP
        address = gb.memory[sp] | gb.memory[sp + 1] << 8
        # FarCall wrappers return into fixed ROM; ordinary calls use this bank.
        bank = 0 if address < 0x4000 else gb.memory[self.game.symbol("hROMBank")[1]]
        assert 0 < address < 0x8000, (self.name, address)
        self.start = gb.frame_count
        self.expected_sp = sp + 2
        self.return_hook = bank, address
        gb.hook_register(bank, address, self.leave, None)

    def leave(self, _):
        gb = self.game.gb
        if self.start is not None and self.result is None and (self.end or gb.register_file.SP == self.expected_sp):
            self.result = gb.frame_count - self.start

    def reset(self):
        if self.return_hook:
            self.game.gb.hook_deregister(*self.return_hook)
        self.return_hook = None
        self.result = None
        self.start = None

    def close(self):
        self.reset()
        self.game.gb.hook_deregister(*self.game.symbol(self.name))
        if self.end:
            self.game.gb.hook_deregister(*self.game.symbol(self.end))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def run(phases=(0, 7, 15)):
    with Game() as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        town = game.save_state()
        # A real Tower opponent initializes trainer class, team and AI normally.
        game.write("wBTChoiceOfLvlGroup", b"\x01")
        game.write("wPartyMon1Moves", b"\x97\x00\x00\x00")  # Protect
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        game.write("wPartyMon1Speed", (1000).to_bytes(2, "big"))
        bank, address = game.symbol("BattleTowerHallway_MapEvents")
        group, number = game.gb.memory[bank, address + 9:address + 11]
        game.hook("BattleMenu")
        queue_warp(game, group, number, 3, 7)
        game.until(lambda: "BattleMenu" in game.hits, limit=12000, button="a")
        assert game.read("wBattleMode") == b"\x02"
        assert game.read("wOTPartyCount")[0] > 0
        game.gb.hook_deregister(*game.symbol("BattleMenu"))
        game.gb.memory[game.symbol("hRandomAdd")[1]] = 23
        game.gb.memory[game.symbol("hRandomSub")[1]] = 83
        # Boot RNG phase gives each build different IDs, DVs and opponent stats; load the
        # same complete battle data so builds are compared under equivalent conditions.
        for label, data in json.loads((ROOT / "tests/emulator/fixtures/bench_battle.json").read_text()).items():
            game.write(label, bytes.fromhex(data))
        if rom_is_dynamic(ROM):
            # The fixture holds static IDs; the dynamic build keeps handles.
            from harness import live_species
            for label in ("wBattleMonSpecies", "wEnemyMonSpecies"):
                game.write(label, bytes((live_species(game, game.read(label)[0]),)))
            for label in ("wPartyCount", "wOTPartyCount"):
                base = game.symbol(label)[1]
                for offset in [1 + i for i in range(6)] + [8 + 48 * i for i in range(6)]:
                    cell = game.gb.memory[1, base + offset]
                    if cell not in (0, 0xff):
                        game.gb.memory[1, base + offset] = live_species(game, cell)
        if HAS_MOVES:
            # The fixture holds static move IDs; the move build keeps handles.
            def bind_moves(label, count):
                bank, address = game.symbol(label)
                for i in range(count):
                    for j in range(4):
                        value = game.gb.memory[bank, address + i * 48 + j]
                        if value:
                            game.gb.memory[bank, address + i * 48 + j] = game._move_handle(value)
            bind_moves("wBattleMonMoves", 1)
            bind_moves("wEnemyMonMoves", 1)
            bind_moves("wPartyMon1Moves", 6)
            bind_moves("wOTPartyMon1Moves", 6)
        battle = game.save_state()
        durations = {}
        for phase in phases:
            timer = RoutineTimer(game, "DoPlayerTurn")
            game.load_state(battle)
            game.tick(phase)
            game.press("a", 2, 30)
            game.press("a", 2, 30)
            for _ in range(250):
                if timer.result is not None:
                    break
                game.press("a", 2, 22)
            durations[phase] = timer.result
            timer.close()
        # Event sequence of one turn: routine names and printed strings.
        events = []
        started = [False]
        def rec(name):
            def hook(_):
                if not started[0]:
                    return
                extra = ""
                if name == "PlaceString":
                    r = game.gb.register_file
                    de = r.D << 8 | r.E
                    extra = bytes(game.gb.memory[de + i] for i in range(24)).split(b"\x50")[0].hex()
                events.append([name, extra])
            return hook
        for n in ("PlaceString", "PlaySFX", "BattleCommand_Protect", "PlayBattleAnim", "WaitSFX", "GetMoveName",
                  "UpdatePlayerHUD", "UpdateEnemyHUD", "ResidualDamage", "DoEnemyTurn"):
            game.gb.hook_register(*game.symbol(n), rec(n), n)
        game.gb.hook_register(*game.symbol("DoPlayerTurn"), lambda _: started.__setitem__(0, True), None)
        game.load_state(battle)
        game.press("a", 2, 30)
        game.press("a", 2, 30)
        for _ in range(250):
            if any(e[0] == "DoEnemyTurn" for e in events):
                break
            game.press("a", 2, 22)
        return {"durations": durations, "events": events,
                "player_hp": game.read("wBattleMonHP", 2).hex(), "enemy_hp": game.read("wEnemyMonHP", 2).hex(),
                "protect_count": game.read("wPlayerProtectCount").hex()}


if __name__ == "__main__":
    print(json.dumps(run(range(24))))
