"""Known-answer tests for dormant translation APIs through real newfarcall.

No game IDs are converted. Descriptors and synthetic roots are patched only
inside each disposable emulator, keeping release root coverage independently
testable. Every public call verifies the register/bank/stack contract.
"""
from dataclasses import dataclass
import random

import pytest

from harness import Game
from opening import reach_town


@dataclass(frozen=True)
class Domain:
    name: str
    entries: int
    locks: int
    recent: int
    reserved: int

    @property
    def table(self):
        return "w" + self.name + "IndexTable"


DOMAINS = [Domain("Pokemon", 100, 30, 8, 0xFE),
           Domain("Move", 230, 18, 16, 0xFF)]


class Probe:
    def __init__(self, state):
        self.game = Game()
        self.game.load_state(state)
        self.gb = self.game.gb
        self.max_frames = 0
        self.gb.memory[3, 0xD300:0xD623] = bytes(803)
        # Neutralize all conservative roots independently of game state.
        for d in DOMAINS:
            for bank, address, count, stride in self.roots(d):
                for i in range(count):
                    self.gb.memory[bank, address + i * stride] = 0
        self.gb.memory[3, 0xD2FF] = 0x69
        self.gb.memory[3, 0xD623] = 0x96

    def roots(self, d):
        bank, address = self.game.symbol(d.name + "IndexRoots")
        while self.gb.memory[bank, address] != 255:
            b, lo, hi, count, stride = self.gb.memory[bank, address:address + 5]
            yield b, lo | hi << 8, count, stride
            address += 5

    def call(self, name, a=0, hl=0, ie=0, wram=5, rom=0x41):
        bank, address = self.game.symbol(name)
        # di; newfarcall name; jr $ . The API itself never changes IME or IE.
        self.gb.memory[0, 0x100:0x107] = [
            0xF3, 0xDF, bank, address & 255, address >> 8, 0x18, 0xFE]
        self.gb.memory[0xFFFF] = ie
        self.gb.memory[0xFF0F] = 0
        self.gb.memory[0xFF70] = wram
        previous_wram = self.gb.memory[0xFF70]
        self.gb.memory[0x2000] = rom
        self.gb.memory[self.game.symbol("hROMBank")[1]] = rom
        r = self.gb.register_file
        r.PC, r.SP = 0x100, 0xC0F0
        r.A, r.F, r.B, r.C, r.D, r.E, r.HL = a, 0xB0, 0x13, 0x57, 0x24, 0x68, hl
        for frames in range(1, 21):
            self.gb.tick(1, False)
            if r.PC == 0x105:
                break
        else:
            raise AssertionError(f"{name} did not return within 20 frames")
        self.max_frames = max(self.max_frames, frames)
        assert (r.B, r.C, r.D, r.E, r.SP) == (0x13, 0x57, 0x24, 0x68, 0xC0F0), name
        assert self.gb.memory[0xFF70] == previous_wram, name
        assert self.gb.memory[0xFFFF] == ie, name
        assert self.gb.memory[self.game.symbol("hROMBank")[1]] == rom, name
        assert self.gb.memory[0x4000] == self.gb.memory[rom, 0x4000], name
        assert self.gb.memory[3, 0xD2FF] == 0x69, name
        assert self.gb.memory[3, 0xD623] == 0x96, name
        return r.A, r.HL, bool(r.F & 0x10)

    def init(self):
        assert not self.call("InitIndexTables")[2]

    def alloc(self, d, index):
        a, _, failed = self.call("Get" + d.name + "IDFromIndex", hl=index)
        assert not failed, (d, index)
        return a

    def resolve(self, d, handle):
        _, index, failed = self.call("Get" + d.name + "IndexFromID", a=handle)
        assert not failed, (d, handle)
        return index

    def collect(self, d):
        assert not self.call(d.name + "TableGarbageCollection")[2]

    def forget_recent(self, d):
        self.game.write(d.table + "LastAllocated", bytes(d.recent))

    def custom_roots(self, d, bank=6, address=0xD000, count=None):
        b, addr = self.game.symbol(d.name + "IndexRoots")
        self.gb.memory[b, addr:addr + 6] = [
            bank, address & 255, address >> 8, count or d.entries, 1, 255]

    def state(self):
        return bytes(self.gb.memory[3, 0xD300:0xD623])


@pytest.fixture(scope="module")
def state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


@pytest.fixture
def p(state):
    probe = Probe(state)
    try:
        yield probe
    finally:
        probe.game.__exit__()


@pytest.mark.parametrize("d", DOMAINS)
def test_initialization_empty_invalid_and_reserved(p, d):
    assert p.call("Get" + d.name + "IDFromIndex", hl=0x1234)[2]
    p.init()
    assert p.state()[:800] == bytes(800)
    assert p.game.read("wIndexActiveTables") == b"\xa3"
    assert p.game.read("wIndexCollectionGuard") == b"\x00"
    for handle in range(1, 256):
        if handle >= d.reserved:
            assert p.resolve(d, handle) == 0xFF00 | handle
            assert p.alloc(d, 0xFF00 | handle) == handle
        else:
            assert p.call("Get" + d.name + "IndexFromID", a=handle) == (0, 0, True)
    assert p.resolve(d, 0) == 0
    assert p.alloc(d, 0) == 0
    assert p.game.read(d.table + "UsedSlots") == b"\x00"


@pytest.mark.parametrize("d", DOMAINS)
def test_roundtrips_collisions_cache_and_ring(p, d):
    p.init()
    values = [1, 0x101, 0x201, 0xFD, 0xFE, 0xFF, 0x100, 0xFFFF - (256 - d.reserved)]
    handles = []
    for index in values:
        h = p.alloc(d, index)
        handles.append(h)
        assert p.resolve(d, h) == index
        assert p.alloc(d, index) == h
    assert len(set(handles)) == len(values)
    # Many global indexes intentionally share a cache bucket.
    for index in range(0x1000, 0x1010):
        assert p.resolve(d, p.alloc(d, index)) == index
    for cycle in range(d.recent * 2 + 1):
        h = p.alloc(d, 0x2000 + cycle)
        cursor = p.game.read(d.table + "LastAllocatedIndex")[0]
        assert 0 <= cursor < d.recent
        assert p.game.read(d.table + "LastAllocated", d.recent)[cursor] == h
    # Stale cache points at a different live index. Verify both index bytes.
    h1, h2 = handles[:2]
    p.game.write(d.table + "EntryCache", bytes([h2]) * 16)
    assert p.alloc(d, 1) == h1
    assert p.resolve(d, h2) == 0x101
    # Out-of-range and unallocated cache slots must fall back to the scan.
    for bad in (255, d.entries):
        p.game.write(d.table + "EntryCache", bytes([bad]) * 16)
        assert p.alloc(d, 1) == h1


@pytest.mark.parametrize("d", DOMAINS)
def test_lock_unlock_and_sole_lock(p, d):
    p.init()
    h = p.alloc(d, 0x1234)
    p.forget_recent(d)
    for pos in (0, d.locks - 1):
        assert p.call("Lock" + d.name + "ID", a=h, hl=pos)[0::2] == (h, False)
        assert p.call("GetLocked" + d.name + "ID", hl=pos)[0::2] == (h, False)
    p.collect(d)
    assert p.resolve(d, h) == 0x1234
    for handle, pos in ((d.entries, 0), (255, 0), (h, d.locks), (h, 255)):
        before = p.state()
        assert p.call("Lock" + d.name + "ID", a=handle, hl=pos) == (0, 0, True)
        assert p.state() == before
    for pos in (0, d.locks - 1):
        assert not p.call("Lock" + d.name + "ID", a=0, hl=pos)[2]
        assert p.call("GetLocked" + d.name + "ID", hl=pos)[0::2] == (0, False)
    p.collect(d)
    assert p.call("Get" + d.name + "IndexFromID", a=h) == (0, 0, True)
    assert p.game.read(d.table + "UsedSlots") == b"\x00"


@pytest.mark.parametrize("d", DOMAINS)
def test_every_descriptor_as_sole_root(p, d):
    p.init()
    h = p.alloc(d, 0xABCD)
    p.forget_recent(d)
    roots = list(p.roots(d))
    for bank, address, count, stride in roots:
        for i in range(count):
            # Only one source location is nonzero. The namespace must survive.
            p.gb.memory[bank, address + i * stride] = h
            p.game.write("wConversionTableBitmap", bytes([255]) * 32)
            p.collect(d)
            assert p.resolve(d, h) == 0xABCD
            p.gb.memory[bank, address + i * stride] = 0
    p.collect(d)
    assert p.call("Get" + d.name + "IndexFromID", a=h)[2]


def test_collectors_clear_independently_and_preserve_recent(p):
    p.init()
    mon, move = DOMAINS
    h1, h2 = p.alloc(mon, 0x123), p.alloc(move, 0x234)
    p.forget_recent(mon)
    p.game.write("wConversionTableBitmap", b"\xff" * 32)
    p.collect(mon)
    assert p.call("GetPokemonIndexFromID", a=h1)[2]
    # Move collector has its own clear/seed phase, retaining its recent handle.
    p.collect(move)
    assert p.resolve(move, h2) == 0x234
    p.forget_recent(move)
    p.game.write("wConversionTableBitmap", b"\xff" * 32)
    p.collect(move)
    assert p.call("GetMoveIndexFromID", a=h2)[2]
    assert p.game.read("wConversionTableBitmap", 32) == bytes(32)


@pytest.mark.parametrize("d", DOMAINS)
def test_full_live_exhaustion_and_reuse(p, d):
    p.init()
    p.custom_roots(d)
    handles = [p.alloc(d, 0x1000 + i) for i in range(d.entries)]
    p.gb.memory[6, 0xD000:0xD000 + d.entries] = handles
    assert len(set(handles)) == d.entries
    entries = p.game.read(d.table + "Entries", 2 * d.entries)
    # All slots live. Exactly one GC attempt, then bounded explicit failure.
    visits = []
    p.gb.hook_register(*p.game.symbol("_" + d.name + "TableGarbageCollection"),
                       lambda _: visits.append(1), None)
    assert p.call("Get" + d.name + "IDFromIndex", hl=0x7777) == (0, 0, True)
    assert len(visits) == 1
    assert p.game.read(d.table + "Entries", 2 * d.entries) == entries
    for i, handle in enumerate(handles):
        assert p.resolve(d, handle) == 0x1000 + i
    # Remove the oldest sole root; its cache entry still exists.
    p.gb.memory[6, 0xD000] = 0
    replacement = p.alloc(d, 0x7777)
    assert replacement == handles[0]
    assert p.resolve(d, replacement) == 0x7777
    assert p.game.read(d.table + "UsedSlots")[0] == d.entries


@pytest.mark.parametrize("d", DOMAINS)
def test_rejections_bank_and_register_contracts(p, d):
    p.init()
    calls = [("Get" + d.name + "IDFromIndex", 0, 0x4567),
             ("Get" + d.name + "IndexFromID", 0, 0),
             ("Lock" + d.name + "ID", 0, 0),
             ("GetLocked" + d.name + "ID", 0, 0),
             (d.name + "TableGarbageCollection", 0, 0),
             ("InitIndexTables", 0, 0)]
    for name, a, hl in calls:
        for ie in (1, 2, 4, 8, 16, 31):
            before = p.state()
            assert p.call(name, a=a, hl=hl, ie=ie) == (0, 0, True)
            assert p.state() == before
        p.game.write("wIndexCollectionGuard", b"\x01")
        before = p.state()
        assert p.call(name, a=a, hl=hl) == (0, 0, True)
        assert p.state() == before
        p.game.write("wIndexCollectionGuard", b"\x00")
    for wram in range(8):
        for rom in (1, 0x41, 0x7F):
            a, _, failed = p.call("Get" + d.name + "IDFromIndex",
                                  hl=0x3456, wram=wram, rom=rom)
            assert not failed
            assert p.resolve(d, a) == 0x3456


@pytest.mark.parametrize("d", DOMAINS)
def test_seeded_random_reference_model(p, d):
    p.init()
    rng = random.Random(901)
    model = {}
    for _ in range(80):
        index = rng.choice([rng.randrange(1, 0xFF00), 0x101, 0x201])
        handle = p.alloc(d, index)
        model[index] = handle
        assert p.resolve(d, handle) == index
        assert len(set(model.values())) == len(model)
    assert p.game.read(d.table + "UsedSlots")[0] == len(model)
    p.init()
    assert p.game.read(d.table + "UsedSlots") == b"\x00"


@pytest.mark.parametrize("d", DOMAINS)
def test_nested_api_rejected_during_collection(p, d):
    p.init()
    h = p.alloc(d, 0x4321)
    p.game.write_raw("wPartyMon1Species" if d.name == "Pokemon" else "wPartyMon1Moves",
                     bytes([h]))  # a live handle, never translated
    bank, mark = p.game.symbol("_" + d.name + "TableGarbageCollection.mark")
    original = bytes(p.gb.memory[bank, mark:mark + 4])
    assert original == bytes.fromhex("d5 5f f0 70")
    api_bank, api = p.game.symbol("Get" + d.name + "IDFromIndex")
    stub = 0x7E00
    code = bytearray([0xF5, 0xC5, 0xD5, 0xE5, 0x21, 0x34, 0x12,
                      0xDF, api_bank, api & 255, api >> 8, 0x00,
                      0xE1, 0xD1, 0xC1, 0xF1])
    code.extend(original)
    code.extend([0xC3, (mark + 4) & 255, (mark + 4) >> 8])
    p.gb.memory[bank, stub:stub + len(code)] = code
    p.gb.memory[bank, mark:mark + 4] = [0xC3, stub & 255, stub >> 8, 0x00]
    results = []
    def record(_):
        r = p.gb.register_file
        results.append((r.A, r.HL, bool(r.F & 16)))
    p.gb.hook_register(bank, stub + 11, record, None)
    p.collect(d)
    assert results and set(results) == {(0, 0, True)}
    assert p.resolve(d, h) == 0x4321
    assert p.game.read(d.table + "UsedSlots") == b"\x01"
    assert p.game.read("wIndexCollectionGuard") == b"\x00"


@pytest.mark.parametrize("d", DOMAINS)
def test_interrupt_context_allocation_rejected(p, d):
    p.init()
    before = p.state()
    bank, api = p.game.symbol("Get" + d.name + "IDFromIndex")
    # Interrupt entry calls the real banked API with rIE still enabled.
    p.gb.memory[0, 0x40:0x43] = [0xC3, 0x20, 1]
    code = [0xF5, 0xC5, 0xD5, 0xE5, 0x21, 0xEF, 0xBE,
            0xDF, bank, api & 255, api >> 8, 0x00,
            0xE1, 0xD1, 0xC1, 0xF1, 0xD9]
    p.gb.memory[0, 0x120:0x120 + len(code)] = code
    results = []
    def record(_):
        r = p.gb.register_file
        results.append((r.A, r.HL, bool(r.F & 16)))
    p.gb.hook_register(0, 0x12B, record, None)
    # di; set IE and IF to VBlank; ei; nop; endless jr.
    p.gb.memory[0, 0x100:0x10B] = bytes.fromhex("f3 3e 01 e0 ff e0 0f fb 00 18 fe")
    p.gb.memory[0xFF70] = 5
    p.gb.memory[0x2000] = 0x41
    p.gb.memory[p.game.symbol("hROMBank")[1]] = 0x41
    r = p.gb.register_file
    r.PC, r.SP = 0x100, 0xC0F0
    p.gb.tick(2, False)
    assert results and set(results) == {(0, 0, True)}
    assert r.SP == 0xC0F0
    assert p.state() == before
    assert p.gb.memory[0xFF70] & 7 == 5
    assert p.gb.memory[p.game.symbol("hROMBank")[1]] == 0x41


@pytest.mark.parametrize("d", DOMAINS)
def test_gc_stack_watermark_and_other_banks(p, d):
    p.init()
    p.custom_roots(d)
    handles = [p.alloc(d, 0x2000 + i) for i in range(d.entries)]
    p.gb.memory[6, 0xD000:0xD000 + d.entries] = handles
    # Every bank except the infrastructure, including both adjacent bytes.
    def outside():
        # PyBoy's banked slice rejects the exclusive E000 endpoint.
        def bank_bytes(b, start):
            return bytes(p.gb.memory[b, start:0xDFFF]) + bytes([p.gb.memory[b, 0xDFFF]])
        return [bank_bytes(b, 0xD000) for b in (1, 2, 4, 5, 6, 7)] + [
            bytes(p.gb.memory[3, 0xD000:0xD300]),
            bank_bytes(3, 0xD623)]
    before = outside()
    depths = []
    p.gb.hook_register(*p.game.symbol("_" + d.name + "TableGarbageCollection.set_bit"),
                       lambda _: depths.append(p.gb.register_file.SP), None)
    p.gb.memory[0xC000:0xC0F0] = [0xA6] * 0xF0
    assert p.call("Get" + d.name + "IDFromIndex", hl=0x7777)[2]
    assert min(depths) == 0xC0F0 - 42
    assert bytes(p.gb.memory[0xC000:0xC0F0 - 42]) == b"\xa6" * (0xF0 - 42)
    assert outside() == before
    assert p.max_frames <= 20


@pytest.mark.parametrize("d", DOMAINS)
def test_lock_reader_rejects_bad_position_and_corrupt_slot(p, d):
    p.init()
    before = p.state()
    assert p.call("GetLocked" + d.name + "ID", hl=d.locks) == (0, 0, True)
    assert p.state() == before
    for handle in (1, 255):
        p.game.write(d.table + "LockedEntries", bytes([handle]))
        assert p.call("GetLocked" + d.name + "ID", hl=0) == (0, 0, True)
