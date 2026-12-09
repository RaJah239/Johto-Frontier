"""Small deterministic PyBoy harness for the built Johto Frontier ROM."""

from io import BytesIO
import os
import re
from pathlib import Path

from pyboy import PyBoy


ROOT = Path(__file__).resolve().parents[2]
# JF_ROM selects another build: johtofrontier_fixtures.gbc (production code plus
# the synthetic species words 254..260) or johtofrontier_static.gbc (the former
# static-ID build, a behaviour baseline). Default: the production ROM.
ROM = Path(os.environ.get("JF_ROM", ROOT / "johtofrontier.gbc"))
PRODUCTION = ROOT / "johtofrontier.gbc"
FIXTURES = ROOT / "johtofrontier_fixtures.gbc"
STATIC = ROOT / "johtofrontier_static.gbc"


def rom_has_symbol(rom, name):
    """Whether the build defines a label (read from its .sym file)."""
    try:
        text = Path(rom).with_suffix(".sym").read_text()
    except OSError:
        return False
    return any(line.endswith(" " + name) for line in text.splitlines())


def rom_is_dynamic(rom):
    """Live species bytes are runtime handles in this build."""
    return rom_has_symbol(rom, "SpeciesLiveWord")


def rom_has_fixtures(rom):
    """The build installs the synthetic species words 254..260."""
    return rom_has_symbol(rom, "FixtureNames")


IS_DYNAMIC = rom_is_dynamic(ROM)
HAS_FIXTURES = rom_has_fixtures(ROM)
HAS_MOVES = rom_has_symbol(ROM, "DynCpMove")  # the DYNAMIC_MOVES development build


# Tests written against static move IDs run through the handle adapters on the product
# build (JF_MOVE_TRANSLATE=0 turns that off). The extended-move fixture build keeps raw
# access unless JF_MOVE_TRANSLATE=1, because its tests drive handles directly.
TRANSLATE_MOVES = HAS_MOVES and os.environ.get("JF_MOVE_TRANSLATE", "0" if HAS_FIXTURES else "1") == "1"
MOVE_LABELS = (r"w(BattleMon|EnemyMon|PartyMon[1-6]|OTPartyMon[1-6]|TempMon|WildMon|EggMon|Breed(Mon[12]))Moves"
               r"|w(Cur(Player|Enemy)Move|CurMove|Last(Player|Enemy)(Counter)?Move|BattleLastEnemyMove"
               r"|(Enemy)?DisabledMove|PutativeTMHMMove|(Player|Enemy)TrappingMove)")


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
        # Translation follows this Game's ROM, so a static-move baseline Game opened next to a
        # handle build gets raw move bytes.
        self.translate = TRANSLATE_MOVES and rom_has_symbol(self.rom, "DynCpMove")
        self.hits = set()
        self._hooks = set()
        self.closed = False

    def __enter__(self):
        return self

    def __exit__(self, *_):
        if not self.closed:
            self.gb.stop(save=False)
            self.closed = True

    def symbol(self, name):
        return self.gb.symbol_lookup(name)

    def read(self, name, length=1):
        bank, address = self.symbol(name)
        if address < 0x8000 and address + length > 0x7fff:
            # PyBoy rejects a ROM-bank slice ending at 0x8000; read the last byte alone
            raw = bytes(self.gb.memory[bank, address:0x7fff]) + bytes([self.gb.memory[bank, 0x7fff]])
            raw = raw[:length]
        else:
            raw = bytes(self.gb.memory[bank, address:address + length])
        if self.translate and re.fullmatch(MOVE_LABELS, name):
            return bytes(self._move_static(b) for b in raw)
        return raw

    def write(self, name, data):
        bank, address = self.symbol(name)
        if self.translate and re.fullmatch(MOVE_LABELS, name):
            data = bytes(self._move_handle(b) for b in data)
        self.gb.memory[bank, address:address + len(data)] = data

    # JF_MOVE_TRANSLATE=1 lets the static battle tests run on the DYNAMIC_MOVES
    # build: moves they write are static IDs, and live moves there are handles. A
    # write binds a free handle (an unused, permuted slot) to the static word and a
    # read maps a handle back to its static ID, so the test body is unchanged.
    def _table(self):
        raw = self.read_raw("wMoveIndexTableEntries", 460)
        return [int.from_bytes(raw[i:i + 2], "little") for i in range(0, 460, 2)]

    def write_raw(self, name, data):
        """Write bytes untranslated (a handle, not a static move ID)."""
        bank, address = self.symbol(name)
        self.gb.memory[bank, address:address + len(data)] = data

    def read_raw(self, name, length=1):
        bank, address = self.symbol(name)
        return bytes(self.gb.memory[bank, address:address + length])

    def _move_handle(self, word):
        if word == 0 or word == 0xff:
            return word
        table = self._table()
        if word in table:
            return table.index(word) + 1
        # ready the table the first time (ROM states may not have bound anything yet)
        self.gb.memory[self.symbol("wIndexActiveTables")[0], self.symbol("wIndexActiveTables")[1]] = 0xa3
        for step in range(230):
            handle = (17 + 7 * step) % 230 + 1
            if table[handle - 1] == 0:
                bank, address = self.symbol("wMoveIndexTableEntries")
                self.gb.memory[bank, address + 2 * handle - 2:address + 2 * handle] = word.to_bytes(2, "little")
                used = self.symbol("wMoveIndexTableUsedSlots")
                if self.gb.memory[used[0], used[1]] < handle:
                    self.gb.memory[used[0], used[1]] = handle
                return handle
        raise AssertionError("no free move handle")

    def _move_static(self, handle):
        if handle == 0 or handle == 0xff or handle > 230:
            return handle
        word = self._table()[handle - 1]
        return word if word else handle

    def hook(self, name):
        if name not in self._hooks:
            self.gb.hook_register(*self.symbol(name), self.hits.add, name)
            self._hooks.add(name)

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


def live_species(game, static):
    """Static species ID -> live byte for the ROM under test.

    Static build: the ID itself. Dynamic builds (the production ROM too): the
    handle bound to that stable word, appended to the index table when absent
    (pure memory edit, safe in emulator hooks). EGG and zero pass through."""
    if not rom_is_dynamic(game.rom) or static in (0, 0xfe):
        return static
    n = game.read('wPokemonIndexTableUsedSlots')[0]
    raw = game.read('wPokemonIndexTableEntries', 2 * n)
    for i in range(n):
        if raw[2 * i] | raw[2 * i + 1] << 8 == static:
            return i + 1
    assert n < 100, 'handle table full'
    game.write('wPokemonIndexTableEntries', raw + static.to_bytes(2, 'little'))
    game.write('wPokemonIndexTableUsedSlots', bytes([n + 1]))
    return n + 1


def species_word(game, live):
    """Live species byte -> stable word (inverse of live_species). EGG, zero and
    static-build bytes pass through."""
    if not rom_is_dynamic(game.rom) or live in (0, 0xfe, 0xff):
        return live
    raw = game.read('wPokemonIndexTableEntries', 2 * live)
    return raw[2 * live - 2] | raw[2 * live - 1] << 8


def read_identity(game, name, size):
    """Read a field; a species-byte list (wPartySpecies) is returned as stable
    words, because handles are runtime values that a reload may renumber."""
    data = game.read(name, size)
    if name == "wPartySpecies":
        return tuple(species_word(game, b) for b in data)
    return data


def reminder_ordinals(game):
    """The Reminder / Egg Master list in wd002 (M6b): the 1-based source ordinals of the
    offered moves in order, with bit 7 set for an egg list. The list is a count, a kind
    byte and a bitmap of offered source entries; the menu's item N is the Nth of them."""
    raw = bytes(game.read('wd002', 34))
    if raw[0] == 0:  # nothing offered (or refused): the bitmap is not meaningful
        return []
    ordinals = [o + 1 | raw[1] for o in range(250) if raw[2 + o // 8] >> (o % 8) & 1]
    assert len(ordinals) == raw[0], (raw[0], ordinals)
    return ordinals
