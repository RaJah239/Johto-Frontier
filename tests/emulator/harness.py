"""Small deterministic PyBoy harness for the built Johto Frontier ROM."""

import os
import re
from io import BytesIO
from pathlib import Path

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[2]
ROM = ROOT / "johtofrontier.gbc"

# Species and move fields (symbol: bytes that are IDs). Through read and write,
# tests use indexes here (low bytes; 0 and $ff pass as they are); read_raw and
# write_raw see the IDs. Symbols a build lacks are never looked up.
SPECIES_FIELDS = {
    **{f"wPartyMon{n}Species": 1 for n in range(1, 7)},
    **{f"wOTPartyMon{n}Species": 1 for n in range(1, 7)},
    "wPartySpecies": 6, "wOTPartySpecies": 6,
    "wBattleMonSpecies": 1, "wEnemyMonSpecies": 1, "wTempEnemyMonSpecies": 1,
    "wTempBattleMonSpecies": 1, "wTempWildMonSpecies": 1, "wCurPartySpecies": 1,
    "wCurSpecies": 1, "wTempSpecies": 1, "wBufferMonSpecies": 1, "wTempMonSpecies": 1,
    "wAIProtectMon": 1,
}
MOVE_FIELDS = {
    **{f"wPartyMon{n}Moves": 4 for n in range(1, 7)},
    **{f"wOTPartyMon{n}Moves": 4 for n in range(1, 7)},
    "wBattleMonMoves": 4, "wEnemyMonMoves": 4, "wWildMonMoves": 4,
    "wTempMonMoves": 4, "wBufferMonMoves": 4,
    **{name: 1 for name in (
        "wCurPlayerMove", "wCurEnemyMove", "wLastPlayerMove", "wLastEnemyMove",
        "wDisabledMove", "wEnemyDisabledMove", "wLastPlayerCounterMove",
        "wLastEnemyCounterMove", "wPlayerTrappingMove", "wEnemyTrappingMove",
        "wBattleLastEnemyMove", "wMagicBounceSavedMove", "wCurMove", "wPutativeTMHMMove")},
}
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
        self._identity = None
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
        """Bytes at symbol name. Species and move fields (SPECIES_FIELDS,
        MOVE_FIELDS) read as indexes: tests deal in indexes, the game in IDs."""
        return self._from_ids(name, self.read_raw(name, length))

    def write(self, name, data):
        """Store bytes at symbol name; species and move fields take indexes."""
        self.write_raw(name, self._to_ids(name, data))

    def read_raw(self, name, length=1):
        bank, address = self.symbol(name)
        return bytes(self.gb.memory[bank, address:address + length])

    def write_raw(self, name, data):
        bank, address = self.symbol(name)
        if address >= 0xFF80:  # HRAM has no bank
            self.gb.memory[address:address + len(data)] = data
            return
        self.gb.memory[bank, address:address + len(data)] = data

    def _id_field(self, name):
        """(mon_id or move_id, mon_index or move_index, length) for a species or
        move field, else None."""
        if self.identity_ids:
            return None  # an ID is its index
        if name in SPECIES_FIELDS:
            return self.mon_id, self.mon_index, SPECIES_FIELDS[name]
        if name in MOVE_FIELDS:
            return self.move_id, self.move_index, MOVE_FIELDS[name]
        return None

    def _to_ids(self, name, data):
        field = self._id_field(name)
        if field is None:
            return data
        to_id, _, length = field
        data = bytes(data)
        return bytes(to_id(b) if b != 0xFF else b for b in data[:length]) + data[length:]

    def _from_ids(self, name, data):
        field = self._id_field(name)
        if field is None:
            return data
        _, to_index, length = field
        # an index past 255 cannot be a byte: bytes() raises (read_raw sees the ID)
        indexes = (to_index(b) if b != 0xFF else b for b in data[:length])
        return bytes(i & 0xFF if i >= 0xFF00 else i for i in indexes) + data[length:]

    # 16-bit indexes and 8-bit IDs. In identity mode (GetPokemonIDFromIndex and
    # GetMoveIDFromIndex are one routine) an ID is the index's low byte, worked
    # out here with no emulation. Otherwise an index's ID comes from the live
    # table, or the game's own routine allocates one (it runs at the next
    # DelayFrame, as call does); an ID's index is read from the table.

    @property
    def identity_ids(self):
        if self._identity is None:
            self._identity = self.symbol("GetPokemonIDFromIndex") == self.symbol("GetMoveIDFromIndex")
        return self._identity

    def _table_ids(self, table):
        bank, entries = self.symbol(f"{table}Entries")
        end = self.symbol(f"{table}EntriesEnd")[1]
        data = bytes(self.gb.memory[bank, entries:end])
        return {n + 1: data[2 * n] | data[2 * n + 1] << 8 for n in range(len(data) // 2)}

    def _id(self, index, table, routine):
        if not index or index >= 0xFF00 or self.identity_ids:
            return index & 0xFF
        for id_, entry in self._table_ids(table).items():
            if entry == index:
                return id_
        return self.call(routine, HL=index)["A"]

    def _index(self, id_, table, reserved):
        if not id_ or self.identity_ids:
            return 0xFF00 | id_ if id_ >= reserved else id_
        if id_ >= reserved:
            return 0xFF00 | id_
        index = self._table_ids(table).get(id_, 0)
        assert index, f"ID {id_:#x} is not in {table}"
        return index

    def mon_id(self, index):
        """The 8-bit ID of species index (0 for 0), allocated if it has none."""
        return self._id(index, "wPokemonIndexTable", "GetPokemonIDFromIndex")

    def move_id(self, index):
        """The 8-bit ID of move index (0 for 0), allocated if it has none."""
        return self._id(index, "wMoveIndexTable", "GetMoveIDFromIndex")

    def mon_index(self, id_):
        """The 16-bit index of species ID id_."""
        return self._index(id_, "wPokemonIndexTable", self._reserved("MON"))

    def move_index(self, id_):
        """The 16-bit index of move ID id_."""
        return self._index(id_, "wMoveIndexTable", self._reserved("MOVE"))

    def _reserved(self, kind):
        # MON/MOVE_TABLE_MINIMUM_RESERVED_INDEX, from the constants file
        text = (ROOT / "constants" / "16_bit_translation_constants.asm").read_text()
        m = re.search(rf"DEF {kind}_TABLE_MINIMUM_RESERVED_INDEX\s+EQU\s+(\$?\w+)", text)
        value = m.group(1)
        return int(value[1:], 16) if value.startswith("$") else int(value)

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
        # IDs now: allocating one runs the game, which cannot happen inside the hook
        writes = {symbol: self._to_ids(symbol, data) for symbol, data in (writes or {}).items()}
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
                for symbol, data in writes.items():
                    self.write_raw(symbol, data)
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
