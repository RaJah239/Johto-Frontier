"""Small deterministic PyBoy harness for the built Johto Frontier ROM."""

import os
import functools
import re
import threading
from io import BytesIO
from pathlib import Path

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[2]
ROM = ROOT / "johtofrontier.gbc"


def _species():
    """{name: 16-bit index} from constants/pokemon_constants.asm, in order."""
    ids, value = {}, 0
    for line in (ROOT / "constants/pokemon_constants.asm").read_text(encoding="utf-8").splitlines():
        if line.startswith("DEF NUM_POKEMON"):
            return ids
        if line.strip().startswith("const_def"):
            value = 1
        elif m := re.match(r"\s*const\s+(\w+)", line):
            ids[m.group(1)] = value
            value += 1
    raise AssertionError("no NUM_POKEMON")


SPECIES = _species()  # species indexes by constant name


def _moves():
    """{name: 16-bit index} from constants/move_constants.asm, the release ROM's moves."""
    ids, value = {}, 0
    text = (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8")
    text = re.sub(r"^if DEF\(_DEBUG\)\n(?:.*\n)*?endc\n", "", text, flags=re.M)
    for line in text.splitlines():
        if line.startswith("DEF NUM_ATTACKS"):
            return ids
        if m := re.match(r"\s*const\s+(\w+)", line):
            ids[m.group(1)] = value
            value += 1
    raise AssertionError("no NUM_ATTACKS")


MOVES = _moves()  # move indexes by constant name (NO_MOVE is 0)


def moves(*names, length=4):
    """Move indexes by name, padded with 0 to length: a list, so any index fits."""
    return [MOVES[n] for n in names] + [0] * (length - len(names))
NUM_POKEMON = len(SPECIES)

# Species and move fields (symbol: bytes that are IDs). Through read and write
# (when no longer than the field and a list end),
# tests use indexes here (low bytes; 0 and the reserved IDs, such as EGG, pass as\n# they are); read_raw and
# write_raw see the IDs. Symbols a build lacks are never looked up.
SPECIES_FIELDS = {
    **{f"wPartyMon{n}Species": 1 for n in range(1, 7)},
    **{f"wOTPartyMon{n}Species": 1 for n in range(1, 7)},
    "wPartySpecies": 6, "wOTPartySpecies": 6,
    "wBattleMonSpecies": 1, "wEnemyMonSpecies": 1, "wTempEnemyMonSpecies": 1,
    "wTempBattleMonSpecies": 1, "wTempWildMonSpecies": 1, "wCurPartySpecies": 1,
    "wCurSpecies": 1, "wTempSpecies": 1, "wBufferMonSpecies": 1, "wTempMonSpecies": 1,
    "wAIProtectMon": 1, "wEggMonSpecies": 1, "wContestMon": 1, "wContestMonSpecies": 1,
    "wBugContestSecondPartySpecies": 1, "wFollowerSpecies": 1, "wEvolutionOldSpecies": 1,
    "wEvolutionNewSpecies": 1, "wBreedMon1Species": 1, "wBreedMon2Species": 1, "wPlayerTrademonSpecies": 1, "wOTTrademonSpecies": 1,
    **{f"wRoamMon{n}Species": 1 for n in range(1, 4)},
}
MOVE_FIELDS = {
    **{f"wPartyMon{n}Moves": 4 for n in range(1, 7)},
    **{f"wOTPartyMon{n}Moves": 4 for n in range(1, 7)},
    "wBattleMonMoves": 4, "wEnemyMonMoves": 4, "wWildMonMoves": 4,
    "wTempMonMoves": 4, "wBufferMonMoves": 4, "wEggMonMoves": 4, "wContestMonMoves": 4,
    "wBreedMon1Moves": 4, "wBreedMon2Moves": 4,
    **{name: 1 for name in (
        "wCurPlayerMove", "wCurEnemyMove", "wLastPlayerMove", "wLastEnemyMove",
        "wDisabledMove", "wEnemyDisabledMove", "wLastPlayerCounterMove",
        "wLastEnemyCounterMove", "wPlayerTrappingMove", "wEnemyTrappingMove",
        "wBattleLastEnemyMove", "wMagicBounceSavedMove", "wCurMove", "wPutativeTMHMMove",
        "wPlayerMoveStruct", "wEnemyMoveStruct")},  # MOVE_ANIM: the move ID
}
# Window stack low-water log (one hex address per Game), for sizing wWindowStack.
WINDOW_STACK_LOG = os.environ.get("JA_WINDOW_STACK_LOG")


def move_index_bits(game, moves):
    """The bits PackMonIndexes packs for move IDs `moves`: each one's index bit 8,
    at bits 3 to 6 (MON_INDEX_MOVE1_F + slot)."""
    return sum((game.move_index(m) >> 8 & 1) << 3 + n for n, m in enumerate(moves) if m)


def packed_index_high(game, mon):
    """The byte PackMonIndexes packs for a struct's first 6 bytes of IDs (species,
    item, moves): the species' index bits 8-10, then the move bits."""
    return (game.mon_index(mon[0]) >> 8 & 7) | move_index_bits(game, mon[2:6])


class LinkCable:
    """A link cable between two Games, each run in its own thread (see link_games).

    PyBoy's serial_shared_memory: each side writes the byte it sends into its slot,
    both meet at a barrier, then each reads the other's slot. A Game waits there
    until the other reaches the same transfer, as if one clocked the other. Save
    states cannot be taken or loaded while linked."""

    def __init__(self, timeout=120):
        self.slots = bytearray(2)
        self.barrier = threading.Barrier(2, timeout=timeout)
        self.connected = True

    def write(self, slot, value):
        self.slots[slot] = value

    def read(self, slot):
        return self.slots[slot] if self.connected else 0xFF

    def synchronize(self):
        if not self.connected:
            return
        try:
            self.barrier.wait()
        except threading.BrokenBarrierError:
            self.connected = False  # the other side stopped: carry on unplugged

    def unplug(self):
        self.connected = False
        self.barrier.abort()


def link_games(*drivers, rom=ROM, carts=(None, None), timeout=600):
    """Run two linked Games, each in its own thread: drivers[i](game) drives side i.

    carts gives each side's (ram, rtc) or None. Returns each driver's result, and
    raises the first error (the cable is unplugged so the other side cannot wait
    forever)."""
    cable = LinkCable()
    results, errors = [None, None], [None, None]

    def run(side):
        try:
            cart = carts[side] or (None, None)
            with Game(rom, ram=cart[0], rtc=cart[1], link=cable) as game:
                results[side] = drivers[side](game)
        except BaseException as error:  # noqa: B036 (re-raised in the main thread)
            errors[side] = error
            cable.unplug()

    threads = [threading.Thread(target=run, args=(side,), daemon=True) for side in (0, 1)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join(timeout)
    if any(thread.is_alive() for thread in threads):
        cable.unplug()
        raise AssertionError("a linked game did not finish")
    for error in errors:
        if error is not None:
            raise error
    return results


class Game:
    def __init__(self, rom=ROM, *, ram=None, rtc=None, link=None):
        self.rom = Path(rom)
        # A stream prevents PyBoy from reading or creating adjacent personal saves.
        # A link (LinkCable) connects the serial port to another Game's.
        self.gb = PyBoy(BytesIO(self.rom.read_bytes()),
                        symbols=str(self.rom.with_suffix(".sym")),
                        ram_file=BytesIO(ram) if ram is not None else None,
                        rtc_file=BytesIO(rtc) if rtc is not None else None,
                        window="null", cgb=True, fast_mode=False,
                        log_level="ERROR", serial_shared_memory=link,
                        serial_interrupt_based=link is not None)
        self.gb.set_emulation_speed(0)
        self.hits = set()
        self._identity = None
        self._ticking = 0  # inside gb.tick: hooks run, the game cannot be called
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
        MOVE_FIELDS) read as indexes: tests deal in indexes, the game in IDs.
        With an index past 255 they read as a list of indexes."""
        return self._from_ids(name, self.read_raw(name, length))

    def read_species(self, name, count=1):
        """The 16-bit species indexes at symbol name (any species, past 255 too)."""
        ids = self.read_raw(name, count)
        return [self.mon_index(i) for i in ids] if count > 1 else self.mon_index(ids[0])

    def write(self, name, data):
        """Store bytes at symbol name; species and move fields take indexes."""
        self.write_raw(name, self._to_ids(name, data))

    def read_raw(self, name, length=1):
        bank, address = self.symbol(name)
        if address >= 0xFF80:  # HRAM has no bank
            return bytes(self.gb.memory[address:address + length])
        return bytes(self.gb.memory[bank, address:address + length])

    def write_raw(self, name, data):
        bank, address = self.symbol(name)
        if address >= 0xFF80:  # HRAM has no bank
            self.gb.memory[address:address + len(data)] = data
            return
        self.gb.memory[bank, address:address + len(data)] = data

    def _id_field(self, name, data):
        """(mon_id or move_id, mon_index or move_index, length) for a species or
        move field, else None. Data longer than the field (and a list end) is a
        raw block, such as a whole mon struct: it is not translated."""
        if self.identity_ids:
            return None  # an ID is its index
        mon_byte_id = functools.partial(self.mon_id, exact=False)  # $fe/$ff: EGG, list end
        for fields, to_id, to_index in ((SPECIES_FIELDS, mon_byte_id, self.mon_index),
                                        (MOVE_FIELDS, self.move_id, self.move_index)):
            length = fields.get(name)
            if length is not None:
                return (to_id, to_index, length) if len(data) <= length + 1 else None
        return None

    def _to_ids(self, name, data):
        """A list or tuple holds 16-bit indexes (any species, $ffff the list end,
        $fffe EGG); bytes hold indexes' low bytes ($fe EGG, $ff the list end)."""
        field = self._id_field(name, data)
        if isinstance(data, (list, tuple)):
            if field is None:
                return bytes(data)
            to_id = self.mon_id if field[1] == self.mon_index else self.move_id
            return bytes(to_id(i, exact=True) if i < 0xFF00 else i & 0xFF for i in data)
        if field is None:
            return data
        to_id, _, length = field
        data = bytes(data)
        return bytes(to_id(b) for b in data[:length]) + data[length:]

    def _from_ids(self, name, data):
        field = self._id_field(name, data)
        if field is None:
            return data
        _, to_index, length = field
        indexes = [to_index(b) if b != 0xFF else b for b in data[:length]]
        indexes = [i & 0xFF if i >= 0xFF00 else i for i in indexes]
        if max(indexes, default=0) > 0xFF:  # not a byte: a list of indexes, then the rest
            return indexes + list(data[length:])
        return bytes(indexes) + data[length:]

    # 16-bit indexes and 8-bit IDs. In identity mode (GetPokemonIDFromIndex and
    # GetMoveIDFromIndex are one routine) an ID is the index's low byte, worked
    # out here with no emulation. Otherwise an index's ID comes from the live
    # table, or is allocated in a free entry; only a full table runs the game's
    # own routine (at the next DelayFrame, as call does), which collects garbage.
    # An ID's index is read from the table.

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

    def _id(self, index, table, routine, reserved, exact=False):
        # 0, reserved IDs given as bytes (EGG as $fe) and reserved indexes ($fffe)
        # are their own IDs; exact takes $fe and $ff as indexes (real species)
        if not index or index >= 0xFF00 or (reserved <= index <= 0xFF and not exact) \
                or self.identity_ids:
            return index & 0xFF
        for id_, entry in self._table_ids(table).items():
            if entry == index:
                return id_
        id_ = self._allocate(index, table)
        if id_:
            return id_
        if self._ticking:
            raise AssertionError(f"the table is full, and a hook cannot collect garbage: "
                                 f"get the ID of {index} before the hook runs")
        return self.call(routine, HL=index)["A"]  # the game collects garbage

    def _allocate(self, index, table):
        """Store index in a free entry, as the game's allocator would, and return
        its ID (0 if the table is full). No game code runs, so this works from a
        hook or after a routine probe that left the game unable to run."""
        bank, entries = self.symbol(f"{table}Entries")
        end = self.symbol(f"{table}EntriesEnd")[1]
        mem = self.gb.memory
        for n, address in enumerate(range(entries, end, 2), 1):
            if mem[bank, address] | mem[bank, address + 1] << 8 == 0:
                mem[bank, address] = index & 0xFF
                mem[bank, address + 1] = index >> 8
                used_bank, used = self.symbol(f"{table}UsedSlots")
                mem[used_bank, used] += 1
                self._set_presence(index, table)
                return n
        return 0

    def _set_presence(self, index, table):
        # the game skips its search for an index whose presence bit is clear
        try:
            bank, start = self.symbol(f"{table}Presence")
        except ValueError:
            return  # this table has none
        end = self.symbol(f"{table}PresenceEnd")[1]
        if index < 8 * (end - start):
            self.gb.memory[bank, start + (index >> 3)] |= 1 << (index & 7)

    def _index(self, id_, table, reserved):
        if not id_ or self.identity_ids:
            return 0xFF00 | id_ if id_ >= reserved else id_
        if id_ >= reserved:
            return 0xFF00 | id_
        index = self._table_ids(table).get(id_, 0)
        assert index, f"ID {id_:#x} is not in {table}"
        return index

    def mon_id(self, index, *, exact=True):
        """The 8-bit ID of species index (0 for 0), allocated if it has none.
        Species 254 and 255 are real: pass EGG as $fffe, or exact=False to take
        $fe and $ff as the reserved IDs (as a written species byte does)."""
        return self._id(index, "wPokemonIndexTable", "GetPokemonIDFromIndex", self._reserved("MON"), exact)

    def move_id(self, index, *, exact=False):
        """The 8-bit ID of move index (0 for 0), allocated if it has none. A real
        move's index is always an index ($ff too); exact takes $ff as one anyway."""
        exact = exact or index < len(MOVES)
        return self._id(index, "wMoveIndexTable", "GetMoveIDFromIndex", self._reserved("MOVE"), exact)

    def mon_index(self, id_):
        """The 16-bit index of species ID id_."""
        return self._index(id_, "wPokemonIndexTable", self._reserved("MON"))

    def move_index(self, id_):
        """The 16-bit index of move ID id_."""
        return self._index(id_, "wMoveIndexTable", self._reserved("MOVE"))

    @staticmethod
    @functools.cache
    def _reserved(kind):
        # MON/MOVE_TABLE_MINIMUM_RESERVED_INDEX, from the constants file
        text = (ROOT / "constants" / "16_bit_translation_constants.asm").read_text()
        m = re.search(rf"DEF {kind}_TABLE_MINIMUM_RESERVED_INDEX\s+EQU\s+(\$?\w+)", text)
        value = m.group(1)
        return int(value[1:], 16) if value.startswith("$") else int(value)

    def hook(self, name):
        if name not in self._hooks:
            self.gb.hook_register(*self.symbol(name), self.hits.add, name)
            self._hooks.add(name)

    def call(self, name, *, limit=600, rom_bank=None, wram_bank=1, writes=None, raw_writes=None,
             reads=(), **regs):
        """Run the routine `name` from the next DelayFrame call; return its registers.

        regs: A, B, C, D, E, HL (any subset). The routine is entered at DelayFrame's
        first instruction (the CPU is running there, never halted) and returns to it;
        WRAM bank 1 is mapped meanwhile. The game's registers, ROM and WRAM banks are
        then restored, so DelayFrame carries on. If the game has not called
        DelayFrame after two frames (a battle menu polls the joypad without it),
        the VBlank interrupt's entry ($0040) is used the same way.
        The routine must not call DelayFrame itself. rom_bank maps that ROMX bank
        instead (for ROM0 routines that read data in the current bank). writes maps
        symbols to bytes stored at entry, so game code cannot overwrite them first;
        raw_writes is the same, stored as given (for a species or move field holding
        something else, such as wCurSpecies holding a move).
        reads lists (symbol, length) pairs read at return into the result. wram_bank maps
        that WRAMX bank instead of bank 1 (for symbols in another bank)."""
        # IDs now: allocating one runs the game, which cannot happen inside the hook
        writes = {symbol: self._to_ids(symbol, data) for symbol, data in (writes or {}).items()}
        writes.update(raw_writes or {})
        bank, address = self.symbol(name)
        if rom_bank is not None:
            bank = rom_bank
        map_bank = rom_bank is not None or address >= 0x4000
        rf = self.gb.register_file
        hrom = self.symbol("hROMBank")[1]
        delay_frame = self.symbol("DelayFrame")
        vblank = (0, 0x0040)
        saved, out = {}, {}

        def at_entry(entry):
            if out or (saved and saved["entry"] != entry):
                return
            if not saved:  # enter the routine, returning to this entry
                saved.update(A=rf.A, F=rf.F, B=rf.B, C=rf.C, D=rf.D, E=rf.E, HL=rf.HL,
                             bank=self.gb.memory[hrom], wram=self.gb.memory[0xFF70],
                             entry=entry)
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
                data = self.read(symbol, length)
                out[symbol] = data if isinstance(data, list) else bytes(data)
            self.gb.memory[0xFF70] = saved["wram"]
            self.gb.memory[0x2000] = saved["bank"]
            self.gb.memory[hrom] = saved["bank"]
            for reg in ("A", "F", "B", "C", "D", "E", "HL"):
                setattr(rf, reg, saved[reg])

        entries = [delay_frame]
        self.gb.hook_register(*delay_frame, at_entry, delay_frame)
        try:
            for frame in range(limit):
                if frame == 2 and not saved:
                    self.gb.hook_register(*vblank, at_entry, vblank)
                    entries.append(vblank)
                self._tick(1)
                if out:
                    return out
        finally:
            for entry in entries:
                self.gb.hook_deregister(*entry)
        raise AssertionError(f"{name} did not return within {limit} frames")

    def sync_overworld_tilemap(self):
        """Redraw wTilemap/wAttrmap from the map, as the game does before it reads them.

        Walking streams the screen edge straight to VRAM (StreamOverworldEdge), so in
        the overworld these buffers can be steps behind the screen. Call this before
        snapshotting them as "the overworld screen"."""
        self.call("_LoadOverworldTilemap")

    def _tick(self, frames, render=False):
        self._ticking += 1
        try:
            self.gb.tick(frames, render)
        finally:
            self._ticking -= 1

    def tick(self, frames):
        if not 0 <= frames <= 20_000:
            raise ValueError("frame count must be bounded to 20,000")
        self._tick(frames)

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
        self._tick(1, True)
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
