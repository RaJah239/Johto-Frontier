"""Small deterministic PyBoy harness for the built Johto Frontier ROM."""

import os
from io import BytesIO
from pathlib import Path

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[2]
ROM = ROOT / "johtofrontier.gbc"

# Window stack low-water log (one hex address per Game), for sizing wWindowStack.
WINDOW_STACK_LOG = os.environ.get("JA_WINDOW_STACK_LOG")


class Game:
    def __init__(self, rom=ROM, *, ram=None, rtc=None):
        self.rom = Path(rom)
        # A stream prevents PyBoy from reading or creating adjacent personal saves.
        self.gb = PyBoy(BytesIO(self.rom.read_bytes()),
                        symbols=str(self.rom.with_suffix(".sym")),
                        ram_file=BytesIO(ram) if ram is not None else None,
                        rtc_file=BytesIO(rtc) if rtc is not None else None,
                        window="null", cgb=True, fast_mode=False,
                        log_level="ERROR")
        self.gb.set_emulation_speed(0)
        self.hits = set()
        self._hooks = set()
        self.closed = False
        # Lowest window stack address written so far (the stack grows down).
        self.window_stack_limit = self.symbol("wWindowStack")[1]
        self.window_stack_bottom = self.symbol("wWindowStackBottom")[1]
        self.window_stack_low = self.window_stack_bottom
        self.gb.hook_register(*self.symbol("_PushWindow.done"), self._track_window_stack, None)

    def _track_window_stack(self, _):
        # At .done, de is the next free byte; two more bytes are written below it.
        rf = self.gb.register_file
        low = (rf.D << 8 | rf.E) - 1
        if low < self.window_stack_low:
            self.window_stack_low = low
            if low < self.window_stack_limit:
                raise AssertionError(f"window stack overflow: wrote ${low:04x}, "
                                     f"limit ${self.window_stack_limit:04x}")

    def __enter__(self):
        return self

    def __exit__(self, *_):
        if WINDOW_STACK_LOG and self.window_stack_low < self.window_stack_bottom:
            with open(WINDOW_STACK_LOG, "a") as log:
                log.write(f"{self.window_stack_low:04x}\n")
        if not self.closed:
            self.gb.stop(save=False)
            self.closed = True

    def symbol(self, name):
        return self.gb.symbol_lookup(name)

    def read(self, name, length=1):
        bank, address = self.symbol(name)
        return bytes(self.gb.memory[bank, address:address + length])

    def write(self, name, data):
        bank, address = self.symbol(name)
        self.gb.memory[bank, address:address + len(data)] = data

    def hook(self, name):
        if name not in self._hooks:
            self.gb.hook_register(*self.symbol(name), self.hits.add, name)
            self._hooks.add(name)

    def call(self, name, *, limit=600, rom_bank=None, wram_bank=1, writes=None, reads=(), **regs):
        """Run the routine `name` from the next DelayFrame call; return its registers.

        regs: A, B, C, D, E, HL (any subset). The routine is entered at DelayFrame's
        first instruction (the CPU is running there, never halted) and returns to it;
        WRAM bank 1 is mapped meanwhile. The game's registers, ROM and WRAM banks are
        then restored, so DelayFrame carries on.
        The routine must not call DelayFrame itself. rom_bank maps that ROMX bank
        instead (for ROM0 routines that read data in the current bank). writes maps
        symbols to bytes stored at entry, so game code cannot overwrite them first;
        reads lists (symbol, length) pairs read at return into the result. wram_bank maps
        that WRAMX bank instead of bank 1 (for symbols in another bank)."""
        bank, address = self.symbol(name)
        if rom_bank is not None:
            bank = rom_bank
        map_bank = rom_bank is not None or address >= 0x4000
        rf = self.gb.register_file
        hrom = self.symbol("hROMBank")[1]
        entry = self.symbol("DelayFrame")
        saved, out = {}, {}

        def at_delay_frame(_):
            if out:
                return
            if not saved:  # enter the routine, returning to DelayFrame
                saved.update(A=rf.A, F=rf.F, B=rf.B, C=rf.C, D=rf.D, E=rf.E, HL=rf.HL,
                             bank=self.gb.memory[hrom], wram=self.gb.memory[0xFF70])
                self.gb.memory[0xFF70] = wram_bank  # rSVBK: symbols' WRAMX bank
                if map_bank:
                    self.gb.memory[0x2000] = bank
                    self.gb.memory[hrom] = bank
                for symbol, data in (writes or {}).items():
                    self.write(symbol, data)
                for reg, value in regs.items():
                    setattr(rf, reg, value)
                rf.SP -= 2
                self.gb.memory[rf.SP] = entry[1] & 0xFF
                self.gb.memory[rf.SP + 1] = entry[1] >> 8
                rf.PC = address
                return
            out.update(A=rf.A, B=rf.B, C=rf.C, D=rf.D, E=rf.E, HL=rf.HL,
                       carry=bool(rf.F & 0x10), zero=bool(rf.F & 0x80))
            for symbol, length in reads:
                out[symbol] = bytes(self.read(symbol, length))
            self.gb.memory[0xFF70] = saved["wram"]
            self.gb.memory[0x2000] = saved["bank"]
            self.gb.memory[hrom] = saved["bank"]
            for reg in ("A", "F", "B", "C", "D", "E", "HL"):
                setattr(rf, reg, saved[reg])

        self.gb.hook_register(*entry, at_delay_frame, None)
        try:
            for _ in range(limit):
                self.gb.tick(1, False)
                if out:
                    return out
        finally:
            self.gb.hook_deregister(*entry)
        raise AssertionError(f"{name} did not return within {limit} frames")

    def tick(self, frames):
        if not 0 <= frames <= 20_000:
            raise ValueError("frame count must be bounded to 20,000")
        self.gb.tick(frames, False)

    def press(self, button, frames=2, settle=0):
        self.gb.button_press(button)
        try:
            self.tick(frames)
        finally:
            self.gb.button_release(button)
        self.tick(settle)

    def until(self, predicate, *, limit, button=None, step=24):
        if not 0 < limit <= 20_000 or not 0 < step <= limit:
            raise ValueError("invalid frame bound")
        for elapsed in range(0, limit, step):
            if predicate():
                return elapsed
            width = min(step, limit - elapsed)
            if button:
                self.press(button, min(2, width), max(0, width - 2))
            else:
                self.tick(width)
        if predicate():
            return limit
        raise AssertionError(f"condition not reached after {limit} frames; "
                             f"map={self.read('wMapGroup', 2).hex()} "
                             f"xy={self.read('wXCoord').hex()},{self.read('wYCoord').hex()} "
                             f"hits={sorted(self.hits)}")

    def screenshot(self, path):
        self.gb.tick(1, True)
        self.gb.screen.image.save(path)

    def save_state(self):
        state = BytesIO()
        self.gb.save_state(state)
        return state.getvalue()

    def load_state(self, data):
        self.gb.load_state(BytesIO(data))
        # Python-side observations are not restored by PyBoy's state loader.
        self.hits.clear()

    def export_cartridge(self):
        """Close and return disposable in-memory cartridge RAM and RTC images."""
        ram, rtc = BytesIO(), BytesIO()
        self.gb.stop(ram_file=ram, rtc_file=rtc)
        self.closed = True
        return ram.getvalue(), rtc.getvalue()
