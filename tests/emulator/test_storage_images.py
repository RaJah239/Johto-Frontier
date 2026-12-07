"""Actual isolated storage assembly, using disposable cartridge RAM only."""
import binascii
import re
import zlib

import pytest
from harness import Game, ROOT
from test_m3d2 import raw, staging, pack

ROM = ROOT / 'tests/storage/storage.gbc'


def invoke(g, name, data, *, hl=0xd600, a=0, de=0):
    m, r = g.gb.memory, g.gb.register_file
    bank, address = g.symbol(name)
    m[0xffff] = 0
    m[0xff70] = 5
    m[0x2000] = bank
    if data:
        m[hl:hl + len(data)] = data
    m[0, 0x180:0x182] = [0x18, 0xfe]
    m[0xc0fd:0xc0ff] = [0x80, 1]
    r.PC, r.SP, r.HL = address, 0xc0fd, hl
    r.B, r.C = len(data) >> 8, len(data) & 255
    r.A = a
    r.D, r.E = de >> 8, de & 255
    for _ in range(200):
        g.tick(1)
        if r.PC == 0x180:
            assert r.SP == 0xc0ff
            assert m[0xff70] & 7 == 5 and m[0xffff] == 0
            return
    pytest.fail(f'{name} did not return: PC={r.PC:04x} SP={r.SP:04x} BC={r.B:02x}{r.C:02x} HL={r.HL:04x}')


@pytest.mark.parametrize('data', [b'', b'123456789', bytes(range(256)), bytes(512)])
def test_crc_assembly_matches_independent_vectors(data):
    with Game(ROM) as g:
        invoke(g, 'StorageCRC32', data)
        assert bytes(g.gb.memory[0xd542:0xd546]) == zlib.crc32(data).to_bytes(4, 'little')
        invoke(g, 'StorageCRC16', data)
        r = g.gb.register_file
        assert r.D << 8 | r.E == binascii.crc_hqx(data, 0xffff)


def symbols(path):
    found = {}
    for line in path.read_text().splitlines():
        m = re.match(r'([0-9a-f]+):([0-9a-f]+) (.+)', line)
        if m:
            found[m[3]] = (int(m[1], 16), int(m[2], 16))
    return found


def test_exclusive_layout_and_unchanged_live_ram():
    new = symbols(ROM.with_suffix('.sym'))
    old = symbols(ROOT / 'johtofrontier.sym')
    for name, (bank, address) in old.items():
        if 0xc000 <= address < 0xe000 or 0xff80 <= address <= 0xfffe:
            assert new[name] == (bank, address), name
    assert not {'sGameData', 'sBattleFactoryTeam', 'sNewBoxMons1'}.intersection(new)
    assert new['sImageA'] == (1, 0xa000)
    assert new['sImageB'] == (0, 0xa600)
    assert new['sImageAEnd'] == (1, 0xb84e)
    assert new['sImageBEnd'] == (0, 0xbe4e)
    assert new['sStorageStack'] == (1, 0xbf9a)
    assert new['sStoragePool2'] == (2, 0xa000)
    assert new['sStoragePool3'] == (3, 0xa000)
    # Exact sum is also asserted by the assembler; check every SRAM section.
    text = ROM.with_suffix('.map').read_text().split('SRAM bank #0:')[1].split('WRAM')[0]
    assert sum(int(n, 16) for n in re.findall(r'SECTION:.*?\(\$([0-9a-f]+) bytes\)', text)) == 32634


def test_isolated_target_reuses_packed_codec():
    with Game(ROM) as g:
        ids = (257, 1, 253, 0, 42)
        source = raw()
        invoke(g, 'PackedPC_Encode', staging(source, ids))
        assert not g.gb.register_file.F & 16
        assert bytes(g.gb.memory[0xd600:0xd62f]) == pack(source, ids, 0)
        encoded = bytes(g.gb.memory[0xd600:0xd63a])
        invoke(g, 'PackedPC_Decode', encoded)
        assert bytes(g.gb.memory[0xd62f:0xd639]) == b''.join(i.to_bytes(2, 'little') for i in ids)


def envelope(generation=0):
    body = bytes((i * 17 + i // 256 + generation) & 255 for i in range(0x182e))
    header = bytearray(b'JF16\x01\x00\x4e\x18')
    header += generation.to_bytes(4, 'little') + (1).to_bytes(4, 'little')
    header += zlib.crc32(body).to_bytes(4, 'little') + bytes(8)
    header += binascii.crc_hqx(header, 0xffff).to_bytes(2, 'little')
    return header + b'\x5a\xa5' + body


@pytest.mark.parametrize('bank,base', [(0, 0xa600), (1, 0xa000)])
@pytest.mark.parametrize('damage', [None, 0, 4, 6, 12, 16, 20, 28, 30, 31, 32, 0x184d])
def test_envelope_validation_rejects_damage_without_mutation(bank, base, damage):
    with Game(ROM) as g:
        data = envelope(0xffffffff)
        if damage is not None:
            data[damage] ^= 1
        m = g.gb.memory
        m[bank, base:base + len(data)] = data
        m[0] = 0x0a
        m[0x4000] = bank
        invoke(g, 'StorageCheckEnvelope', b'', hl=base)
        assert bool(g.gb.register_file.F & 16) == (damage is not None)
        assert bytes(m[bank, base:base + len(data)]) == data


def test_uncommitted_envelope_is_only_precommit_validation():
    with Game(ROM) as g:
        data = envelope()
        data[31] = 0
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = data
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckEnvelope', b'', hl=0xa000)
        assert g.gb.register_file.F & 16
        invoke(g, 'StorageCheckUncommittedEnvelope', b'', hl=0xa000)
        assert not g.gb.register_file.F & 16


@pytest.mark.parametrize('bank', [0, 1])
def test_mirror_copies_frozen_envelope_and_commits_last(bank):
    with Game(ROM) as g:
        m = g.gb.memory
        source, dest = (0xa600, 0xa000) if bank == 0 else (0xa000, 0xa600)
        data = envelope(123)
        m[bank, source:source + len(data)] = data
        m[bank ^ 1, dest:dest + len(data)] = bytes([0xcc]) * len(data)
        m[0], m[0x4000] = 0x0a, bank
        writes = []
        def record(label):
            writes.append(label)
            assert bytes(m[bank, source:source + len(data)]) == data
            assert m[bank ^ 1, dest + 31] == (0xcc if label == 'invalidate' else 0)
        for label in ('invalidate', 'write', 'commit'):
            g.gb.hook_register(*g.symbol('StorageMirrorVerifiedImage.' + label), record, label)
        invoke(g, 'StorageMirrorVerifiedImage', b'', a=bank)
        assert not g.gb.register_file.F & 16
        assert writes == ['invalidate'] + ['write'] * 6221 + ['commit']
        assert bytes(m[bank ^ 1, dest:dest + len(data)]) == data
        # The function restored source selection, not merely its bytes.
        assert m[source + 31] == 0xa5


@pytest.mark.parametrize('cut', [1, 2, 31, 32, 33, 1000, 6190, 6222, 6223])
def test_mirror_actual_store_cuts_leave_source_and_no_torn_committed_envelope(cut):
    source, previous = envelope(1), envelope(0)
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = source
        m[0, 0xa600:0xbe4e] = previous
        m[0], m[0x4000] = 0x0a, 1
        seen, snapshots = [], []
        def stop(_):
            seen.append(1)
            if len(seen) == cut:
                # CPU execution is paused inside this callback. Capture the
                # actual cartridge at this store boundary, before later writes.
                snapshots.append(b''.join(bytes(m[b, 0xa000:0xbfff]) + bytes([m[b, 0xbfff]])
                                          for b in range(4)))
        for phase in ('invalidate', 'write', 'commit'):
            g.gb.hook_register(*g.symbol('StorageMirrorVerifiedImage.' + phase), stop, None)
        invoke(g, 'StorageMirrorVerifiedImage', b'', a=1)
        assert len(snapshots) == 1
        cartridge = snapshots[0]
    # A fresh emulator instance has no prior registers, stack or work RAM.
    # This tests envelope copying only; full recovery/selection is separate.
    with Game(ROM, ram=cartridge) as fresh:
        m = fresh.gb.memory
        assert bytes(m[1, 0xa000:0xb84e]) == source
        m[0], m[0x4000] = 0x0a, 1
        invoke(fresh, 'StorageCheckEnvelope', b'', hl=0xa000)
        assert not fresh.gb.register_file.F & 16
        m[0x4000] = 0
        invoke(fresh, 'StorageCheckEnvelope', b'', hl=0xa600)
        if not fresh.gb.register_file.F & 16:
            assert bytes(m[0, 0xa600:0xbe4e]) in (source, previous)


@pytest.mark.parametrize('first,second', [(0, 0), (1, 0), (0, 1),
    (0, 0xffffffff), (0xffffffff, 0), (0x80000000, 0), (0, 0x80000000),
    (0x7fffffff, 0), (0x80000001, 0), (0x80000080, 0), (0x80800000, 0),
    (0xffffffff, 0xffffffff), (0, 0x7fffffff)])
def test_unsigned_generation_wrap_and_half_range(first, second):
    with Game(ROM) as g:
        data = first.to_bytes(4, 'little') + second.to_bytes(4, 'little')
        invoke(g, 'StorageCompareGenerations', data, de=0xd604)
        delta = (first - second) & 0xffffffff
        assert bool(g.gb.register_file.F & 16) == (delta == 0x80000000)
        if delta != 0x80000000:
            assert g.gb.register_file.A == (0 if not delta else 1 if delta < 0x80000000 else 2)


@pytest.mark.parametrize('species', [1, 253, 254, 255, 256, 257, 511, 512])
def test_factory_member_stable_words_and_exact_stats(species):
    with Game(ROM) as g:
        original = bytearray((i * 19 + 3) & 255 for i in range(48))
        original[18:20] = bytes(2)
        ids = [species, 1, 253, 0, 4095]
        source = original + b''.join(n.to_bytes(2, 'little') for n in ids) + b'\0'
        invoke(g, 'StorageFactoryEncodeMember', source, hl=0xd4a7)
        assert not g.gb.register_file.F & 16
        wire = bytearray(g.gb.memory[0xd4a7:0xd4e2])
        assert wire[0] == species & 255 and wire[58] == species >> 8
        assert wire[2:6] == bytes([1, 253, 0, 255])
        assert wire[18:20] == bytes([0, 0xf0])
        untouched = set(range(48)) - {0, 2, 3, 4, 5, 18, 19}
        assert all(wire[n] == original[n] for n in untouched)
        # Serialized bytes are independent of transient table contents.
        g.write('wIndexInfrastructure', bytes([0x96]) * 803)
        invoke(g, 'StorageFactoryDecodeMember', wire, hl=0xd4a7)
        assert not g.gb.register_file.F & 16
        decoded = bytes(g.gb.memory[0xd4a7:0xd4e2])
        assert decoded[48:58] == source[48:58]
        assert decoded[18:20] == bytes(2)
        assert all(decoded[n] == original[n] for n in untouched)


@pytest.mark.parametrize('species,move', [(0, 1), (513, 1), (65534, 1), (65535, 1),
                                       (1, 4096), (1, 65535)])
def test_factory_member_rejection_is_atomic(species, move):
    with Game(ROM) as g:
        data = bytes(range(48)) + b''.join(n.to_bytes(2, 'little')
                                         for n in (species, move, 0, 0, 0)) + b'\xa5'
        invoke(g, 'StorageFactoryEncodeMember', data, hl=0xd4a7)
        assert g.gb.register_file.F & 16
        assert bytes(g.gb.memory[0xd4a7:0xd4e2]) == data


def directory(entries):
    data = bytearray(528)
    for slot, (pool, entry) in enumerate(entries):
        box, offset = divmod(slot, 20)
        data[box * 33 + offset] = entry
        data[box * 33 + 20 + offset // 8] |= pool << (offset % 8)
    return data


@pytest.mark.parametrize('kind', ['full', 'empty', 'duplicate', 'range', 'empty-bank', 'unused-bits'])
def test_directory_reference_bounds_and_uniqueness(kind):
    entries = [(0, n) for n in range(1, 175)] + [(1, n) for n in range(1, 147)]
    if kind == 'empty':
        entries = []
    elif kind == 'duplicate':
        entries[-1] = entries[0]
    elif kind == 'range':
        entries[-1] = (1, 175)
    elif kind == 'empty-bank':
        entries[-1] = (1, 0)
    data = directory(entries)
    if kind == 'unused-bits':
        data[-11] |= 0x80
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xb84e:0xba5e] = data
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckReferences', b'', hl=0xb84e)
        assert bool(g.gb.register_file.F & 16) == (kind not in ('full', 'empty'))
        assert bytes(m[1, 0xb84e:0xba5e]) == data
        if kind == 'full':
            assert bytes(m[0xd516:0xd542]) == b'\xff' * 21 + b'\x3f' + b'\xff' * 18 + b'\x03\0\0\0'
        elif kind == 'empty':
            assert bytes(m[0xd516:0xd542]) == bytes(44)
