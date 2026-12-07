"""PyBoy 2.9 helper that boots a ROM to the main menu and calls ROM routines.

Shared by the tools tests. Legacy save compatibility is not supported.
"""

from io import BytesIO
from pathlib import Path

from pyboy import PyBoy


class Game:
    def __init__(self, rom, ram=None):
        self.gb = PyBoy(
            BytesIO(rom.read_bytes()), symbols=str(rom.with_suffix(".sym")),
            ram_file=BytesIO(ram) if ram is not None else None,
            window="null", cgb=True, fast_mode=False, log_level="ERROR",
        )
        self.gb.set_emulation_speed(0)
        self.visited = set()
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "Continue",
                     "PlayerEvents", "StartMenu"):
            self.gb.hook_register(*self.gb.symbol_lookup(name), self.visited.add, name)

    def reach(self, name, button):
        for _ in range(360):
            if name in self.visited:
                return
            self.gb.button(button, 2)
            self.gb.tick(24, False)
        raise AssertionError(f"Failed to reach {name} using {button}")

    def boot(self, menu_action):
        self.reach("_TitleScreen", "a")
        self.reach("MainMenuJoypadLoop", "start")
        self.reach(menu_action, "a")
        self.reach("PlayerEvents", "a")

    def read(self, name, length):
        bank, addr = self.gb.symbol_lookup(name)
        return bytes(self.gb.memory[bank, addr:addr + length])

    def write(self, name, data):
        bank, addr = self.gb.symbol_lookup(name)
        self.gb.memory[bank, addr:addr + len(data)] = data

    def call(self, routine):
        # Use the game's stack and bank shadow. The header is idle after boot,
        # so its in-memory copy can hold a two-byte loop as the return target.
        gb = self.gb
        bank, addr = gb.symbol_lookup(routine)
        top = gb.symbol_lookup("wStackTop")[1]
        gb.memory[0xffff] = 0
        gb.memory[0xff70] = 1
        gb.memory[0x2000] = bank
        gb.memory[gb.symbol_lookup("hROMBank")[1]] = bank
        gb.memory[0, 0x100:0x102] = [0x18, 0xfe]
        gb.memory[top - 2:top] = [0, 1]
        gb.register_file.SP = top - 2
        gb.register_file.PC = addr
        for _ in range(200):
            gb.tick(1, False)
            if gb.register_file.PC == 0x100:
                assert gb.register_file.SP == top, routine
                return gb.register_file.F
        raise AssertionError(f"{routine} failed to return")
