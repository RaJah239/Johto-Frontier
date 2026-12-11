"""Actual isolated storage assembly, using disposable cartridge RAM only."""
import binascii
import re
import zlib

import pytest
from harness import Game, ROOT
from test_m3d2 import raw, staging, pack
from test_m2b import DOMAINS, p, state

ROM = ROOT / 'tests/storage/storage.gbc'


def invoke(g, name, data, *, hl=0xd600, a=0, de=0, bc=None, limit=200, ie=0):
    m, r = g.gb.memory, g.gb.register_file
    bank, address = g.symbol(name)
    m[0xff50] = 1  # direct probes must fetch our vectors, not the CGB boot ROM
    m[0xffff] = ie
    m[0xff70] = 5
    m[0x2000] = bank
    if data:
        m[hl:hl + len(data)] = data
    m[0, 0x180:0x182] = [0x18, 0xfe]
    m[0xc0fd:0xc0ff] = [0x80, 1]
    r.PC, r.SP, r.HL = address, 0xc0fd, hl
    if ie:
        m[0, 0x190:0x195] = [0xfb, 0, 0xc3, address & 255, address >> 8]
        m[0, 0x180:0x184] = [0xf3, 0xc3, 0x80, 1]
        m[0xff0f] = 0
        m[0xff40] = 0x91
        r.PC = 0x190
    value = len(data) if bc is None else bc
    r.B, r.C = value >> 8, value & 255
    r.A = a
    r.D, r.E = de >> 8, de & 255
    for _ in range(limit):
        g.tick(1)
        if r.PC == 0x180:
            assert r.SP == 0xc0ff
            assert m[0xff70] & 7 == 5 and m[0xffff] == ie
            return _ + 1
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
    assert not {'sGameData', 'sNewBoxMons1'}.intersection(new)
    # The Factory team now lives in the first working-data slot, shared with
    # the party staging area of the production cutover.
    assert new['sBattleFactoryTeam'] == (0, 0xbe4e)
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


def test_incremental_crc_matches_single_stream():
    with Game(ROM) as g:
        invoke(g, 'StorageCRC32Init', b'')
        chunks = [b'123', b'', b'456', b'789']
        for chunk in chunks:
            invoke(g, 'StorageCRC32Update', chunk)
        invoke(g, 'StorageCRC32Finish', b'')
        assert bytes(g.gb.memory[0xd542:0xd546]) == zlib.crc32(b''.join(chunks)).to_bytes(4, 'little')


@pytest.mark.parametrize('pool,count', [(0, 0), (1, 0), (0, 1), (1, 1), (0, 174), (1, 174)])
def test_pool_crc_parity_and_codec_validation_in_physical_order(pool, count):
    entries = [(pool, n) for n in reversed(range(1, count + 1))]
    with Game(ROM) as g:
        m = g.gb.memory
        data = directory(entries)
        m[1, 0xb84e:0xba5e] = data
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckReferences', b'', hl=0xb84e)
        assert not g.gb.register_file.F & 16
        stream, parity = bytearray(), bytearray(47)
        for n in range(1, count + 1):
            record = pack(raw(n), ((n % 253) + 1, 1, 42, 253, 0), n % 2)
            address = 0xa000 + (n - 1) * 47
            m[pool + 2, address:address + 47] = record
            stream += bytes([n]) + record
            for i, value in enumerate(record):
                parity[i] ^= value
        if count < 174:
            address = 0xa000 + count * 47
            m[pool + 2, address:address + 47] = bytes([0xff]) * 47
        invoke(g, 'StorageScanPool', b'', a=1, de=pool)
        assert not g.gb.register_file.F & 16
        assert bytes(m[0xd542:0xd546]) == zlib.crc32(stream).to_bytes(4, 'little')
        assert bytes(m[0xd4e7:0xd516]) == parity
        assert bytes(m[0xb84e:0xba5e]) == data  # image bank restored
        if count:
            m[pool + 2, 0xa000] ^= 1
            invoke(g, 'StorageScanPool', b'', a=1, de=pool)
            assert g.gb.register_file.F & 16


def seal_image(data):
    data[16:20] = zlib.crc32(data[32:]).to_bytes(4, 'little')
    data[28:30] = binascii.crc_hqx(data[:28], 0xffff).to_bytes(2, 'little')
    return data


def pc_image(records):
    data = envelope(7)
    data[0xe1c:0x102c] = directory(list(records))
    for pool in (0, 1):
        stream, parity = bytearray(), bytearray(47)
        for (p, entry), record in sorted(records.items()):
            if p != pool:
                continue
            stream += bytes([entry]) + record
            for i, byte in enumerate(record):
                parity[i] ^= byte
        data[20 + pool * 4:24 + pool * 4] = zlib.crc32(stream).to_bytes(4, 'little')
        data[0x17f0 + pool * 47:0x17f0 + (pool + 1) * 47] = parity
    return seal_image(data)


@pytest.mark.parametrize('damage', ['none', 'checksum', 'valid-wrong-record', 'parity', 'duplicate', 'dangling'])
def test_pc_integrity_combines_envelope_graph_and_both_pools(damage):
    records = {(0, 1): pack(raw(1), (1, 1, 42, 0, 253), 0),
               (0, 174): pack(raw(2), (253, 1, 42, 0, 253), 1),
               (1, 174): pack(raw(3), (42, 1, 42, 0, 253), 0)}
    image = pc_image(records)
    if damage == 'checksum':
        records[0, 1][0] ^= 1
    elif damage == 'valid-wrong-record':
        records[0, 1] = pack(raw(4), (2, 1, 42, 0, 253), 0)
    elif damage == 'parity':
        image[0x17f0] ^= 1
        seal_image(image)
    elif damage == 'duplicate':
        image[0xe1c + 1] = image[0xe1c]
        seal_image(image)
    elif damage == 'dangling':
        image[0xe1c + 1] = 173
        seal_image(image)
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        for (pool, entry), record in records.items():
            ptr = 0xa000 + (entry - 1) * 47
            m[pool + 2, ptr:ptr + 47] = record
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckPCIntegrity', b'', a=1, hl=0xa000)
        assert bool(g.gb.register_file.F & 16) == (damage != 'none')
        assert bytes(m[1, 0xa000:0xb84e]) == image


@pytest.mark.parametrize('pool', [0, 1])
@pytest.mark.parametrize('kind', ['checksum', 'valid-wrong-record', 'wrong-candidate', 'two-erasures'])
def test_read_only_candidate_reconstruction_verifies_crc_and_parity(pool, kind):
    originals = {(pool, n): pack(raw(n), (n % 253 + 1, 1, 42, 0, 253), n % 2)
                 for n in (1, 80, 174)}
    image = pc_image(originals)
    corrupted = {key: bytearray(value) for key, value in originals.items()}
    if kind == 'valid-wrong-record':
        corrupted[pool, 174] = pack(raw(99), (5, 1, 42, 0, 253), 0)
    else:
        corrupted[pool, 174][0] ^= 1
    if kind == 'two-erasures':
        corrupted[pool, 80][2] ^= 2
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        for (p, entry), record in corrupted.items():
            ptr = 0xa000 + (entry - 1) * 47
            m[p + 2, ptr:ptr + 47] = record
        m[0], m[0x4000] = 0x0a, 1
        candidate = 1 if kind == 'wrong-candidate' else 174
        invoke(g, 'StorageRecoverPoolCandidate', b'', a=1, de=pool, hl=0xa000, bc=candidate)
        assert bool(g.gb.register_file.F & 16) == (kind in ('wrong-candidate', 'two-erasures'))
        if kind not in ('wrong-candidate', 'two-erasures'):
            assert bytes(m[0xd4a7:0xd4d6]) == originals[pool, 174]
        assert bytes(m[1, 0xa000:0xb84e]) == image
        for (p, entry), record in corrupted.items():
            ptr = 0xa000 + (entry - 1) * 47
            assert bytes(m[p + 2, ptr:ptr + 47]) == record


@pytest.mark.parametrize('pool', [0, 1])
@pytest.mark.parametrize('kind', ['checksum', 'valid-wrong-record', 'two-erasures'])
def test_unique_erasure_search_uses_production_scratch_and_checks_every_member(pool, kind):
    originals = {(pool, n): pack(raw(n), (n % 253 + 1, 1, 42, 0, 253), n % 2)
                 for n in (1, 80, 174)}
    image = pc_image(originals)
    corrupted = {key: bytearray(value) for key, value in originals.items()}
    if kind == 'valid-wrong-record':
        corrupted[pool, 174] = pack(raw(99), (5, 1, 42, 0, 253), 0)
    else:
        corrupted[pool, 174][0] ^= 1
    if kind == 'two-erasures':
        corrupted[pool, 80][2] ^= 2
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        for (p, entry), record in corrupted.items():
            ptr = 0xa000 + (entry - 1) * 47
            m[p + 2, ptr:ptr + 47] = record
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckPCIntegrity', b'', a=1, hl=0xa000)
        assert g.gb.register_file.F & 16
        trials = []
        g.gb.hook_register(*g.symbol('StorageVerifyCandidate'),
                           lambda _: trials.append(m[0xd553]), None)
        invoke(g, 'StorageRecoverPoolUnique', b'', limit=2000)
        assert bool(g.gb.register_file.F & 16) == (kind == 'two-erasures')
        assert trials == [1, 80, 174]
        if kind != 'two-erasures':
            assert g.gb.register_file.A == 174
            assert bytes(m[0xd4a7:0xd4d6]) == originals[pool, 174]
        assert bytes(m[1, 0xa000:0xb84e]) == image
        for (p, entry), record in corrupted.items():
            ptr = 0xa000 + (entry - 1) * 47
            assert bytes(m[p + 2, ptr:ptr + 47]) == record


@pytest.mark.parametrize('bad_entry', [1, 174])
@pytest.mark.parametrize('ie', [0, 1])
def test_full_pool_unknown_erasure_with_interrupts_and_stack_canary(bad_entry, ie):
    originals = {(0, n): pack(raw(n), (n % 253 + 1, 1, 42, 0, 253), n % 2)
                 for n in range(1, 175)}
    image = pc_image(originals)
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        for (_, n), record in originals.items():
            ptr = 0xa000 + (n - 1) * 47
            m[2, ptr:ptr + 47] = record
        ptr = 0xa000 + (bad_entry - 1) * 47
        # Replacement has its own valid checksum: no checksum locator.
        replacement = pack(raw(199), (200, 1, 42, 0, 253), 0)
        m[2, ptr:ptr + 47] = replacement
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCheckPCIntegrity', b'', a=1, hl=0xa000)
        assert g.gb.register_file.F & 16
        trials = []
        if not ie:
            g.gb.hook_register(*g.symbol('StorageVerifyCandidate'),
                               lambda _: trials.append(m[0xd553]), None)
        g.write('wFrameCounter', bytes(2))
        late_flag = g.symbol('hDelayFrameLY')[1]
        m[late_flag] = 0
        m[0xc000:0xc0fd] = [0xa5] * 253
        start = g.gb._cycles()
        frames = invoke(g, 'StorageRecoverPoolUnique', b'', limit=20000, ie=ie)
        elapsed = g.gb._cycles() - start
        assert not g.gb.register_file.F & 16
        assert g.gb.register_file.A == bad_entry
        assert bytes(m[0xd4a7:0xd4d6]) == originals[0, bad_entry]
        if not ie:
            assert trials == list(range(1, 175))
        else:
            assert m[0xd554] == 175
        interrupts = int.from_bytes(g.read('wFrameCounter', 2), 'little')
        assert bool(interrupts) == bool(ie)
        assert m[late_flag] == 0
        depth = 255 - next(i for i, value in enumerate(m[0xc000:0xc0ff]) if value != 0xa5)
        assert depth < 128
        assert bytes(m[1, 0xa000:0xb84e]) == image
        assert bytes(m[2, ptr:ptr + 47]) == replacement
        print('unknown erasure', bad_entry, frames, 'frames', elapsed, 'cycles', depth,
              'stack bytes', interrupts, 'VBlanks on LY 144', 'IE', ie, flush=True)


def allocation_bits(entries):
    result = bytearray(44)
    for pool, entry in entries:
        index = pool * 22 + (entry - 1) // 8
        result[index] |= 1 << ((entry - 1) % 8)
    return result


@pytest.mark.parametrize('used', [[], [(0, n) for n in range(1, 175)] +
                                  [(1, n) for n in range(1, 147)]])
def test_cow_reservation_never_uses_roots_and_retains_slack(used):
    with Game(ROM) as g:
        m = g.gb.memory
        bits = allocation_bits(used)
        m[2, 0xd1d1] = 0x69
        m[2, 0xd1fe] = 0x96
        m[2, 0xd1d2:0xd1fe] = bits
        m[5, 0xd560] = 0x80  # private already-built allocation-map fixture
        reserved = []
        for _ in range(348 - len(used) - 10):
            invoke(g, 'StorageReserveCOWEntry', b'')
            assert not g.gb.register_file.F & 16
            pair = (g.gb.register_file.E, g.gb.register_file.A)
            assert pair not in used and pair not in reserved
            reserved.append(pair)
        before = bytes(m[2, 0xd1d2:0xd1fe])
        invoke(g, 'StorageReserveCOWEntry', b'')
        assert g.gb.register_file.F & 16 and g.gb.register_file.A == 1
        assert bytes(m[2, 0xd1d2:0xd1fe]) == before
        assert before == allocation_bits(used + reserved)
        assert m[2, 0xd1d1] == 0x69 and m[2, 0xd1fe] == 0x96


@pytest.mark.parametrize('valid', [False, True])
def test_cow_reservation_rejects_unbuilt_or_full_map_without_mutation(valid):
    with Game(ROM) as g:
        m = g.gb.memory
        bits = allocation_bits([(pool, n) for pool in (0, 1) for n in range(1, 175)])
        m[2, 0xd1d2:0xd1fe] = bits
        m[5, 0xd560] = 0x80 if valid else 0
        invoke(g, 'StorageReserveCOWEntry', b'')
        assert g.gb.register_file.F & 16 and g.gb.register_file.A == 2
        assert bytes(m[2, 0xd1d2:0xd1fe]) == bits


@pytest.mark.parametrize('mask', [0, 1, 2, 3])
def test_allocation_union_includes_both_admitted_images_and_working(mask):
    a_records = {(0, 1): pack(raw(1), (1, 1, 42, 0, 253), 0)}
    b_records = {(1, 1): pack(raw(2), (2, 1, 42, 0, 253), 0)}
    work_entries = [(0, 174)]
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = pc_image(a_records)
        m[0, 0xa600:0xbe4e] = pc_image(b_records)
        for (pool, n), record in {**a_records, **b_records}.items():
            ptr = 0xa000 + (n - 1) * 47
            m[pool + 2, ptr:ptr + 47] = record
        m[1, 0xb84e:0xba5e] = directory(work_entries)
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageBuildAllocationMap', b'', a=mask, limit=2000)
        assert not g.gb.register_file.F & 16
        expected = work_entries + (list(a_records) if mask & 2 else []) + (list(b_records) if mask & 1 else [])
        assert bytes(m[2, 0xd1d2:0xd1fe]) == allocation_bits(expected)
        assert bytes(m[0xb84e:0xba5e]) == directory(work_entries)


@pytest.mark.parametrize('slot', [0, 19, 20, 255, 256, 319])
def test_cow_record_is_verified_before_working_pointer_publication(slot):
    old = pack(raw(1), (1, 1, 42, 0, 253), 0)
    new = pack(raw(2), (2, 1, 42, 0, 253), 0)
    image = pc_image({(0, 1): old})
    entries = [(0, 0)] * 320
    entries[slot] = (0, 1)
    work = directory(entries)
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        m[2, 0xa000:0xa02f] = old
        m[1, 0xb84e:0xba5e] = work
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageBuildAllocationMap', b'', a=2, limit=2000)
        assert not g.gb.register_file.F & 16
        published = []
        def before_publish(_):
            published.append(1)
            assert bytes(m[2, 0xa02f:0xa05e]) == new
            assert bytes(m[1, 0xb84e:0xba5e]) == work
        g.gb.hook_register(*g.symbol('StorageCOWPutRecord.publish_entry'), before_publish, None)
        invoke(g, 'StorageCOWPutRecord', new, hl=0xd4a7, bc=slot)
        assert not g.gb.register_file.F & 16
        assert (g.gb.register_file.E, g.gb.register_file.A) == (0, 2)
        assert published == [1]
        entries[slot] = (0, 2)
        assert bytes(m[0xb84e:0xba5e]) == directory(entries)
        assert bytes(m[1, 0xa000:0xb84e]) == image
        assert bytes(m[2, 0xa000:0xa02f]) == old


@pytest.mark.parametrize('failure', ['invalid-record', 'bad-slot', 'verify'])
def test_cow_failure_retains_old_pointer_record_and_allocation_ownership(failure):
    old = pack(raw(1), (1, 1, 42, 0, 253), 0)
    new = bytearray(pack(raw(2), (2, 1, 42, 0, 253), 0))
    image, work = pc_image({(0, 1): old}), directory([(0, 1)])
    with Game(ROM) as g:
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = image
        m[2, 0xa000:0xa02f] = old
        m[1, 0xb84e:0xba5e] = work
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageBuildAllocationMap', b'', a=2, limit=2000)
        before = bytes(m[2, 0xd1d2:0xd1fe])
        if failure == 'invalid-record':
            new[0] ^= 1
        elif failure == 'verify':
            g.gb.hook_register(*g.symbol('StorageCOWPutRecord.verify_record'),
                               lambda _: m.__setitem__((2, 0xa02f), m[2, 0xa02f] ^ 1), None)
        invoke(g, 'StorageCOWPutRecord', new, hl=0xd4a7, bc=320 if failure == 'bad-slot' else 0)
        assert g.gb.register_file.F & 16
        assert bytes(m[2, 0xd1d2:0xd1fe]) == before
        assert bytes(m[1, 0xb84e:0xba5e]) == work
        assert bytes(m[1, 0xa000:0xb84e]) == image
        assert bytes(m[2, 0xa000:0xa02f]) == old


def install_storage_catalog(g):
    # Disposable dense runs, with actual installed base-data records cloned
    # into otherwise unused ROM banks. No release roster/table is modified.
    bank, address = g.symbol('SpeciesBaseDataTable')
    original = bytes(g.gb.memory[bank, address:address + 7])
    stride = int.from_bytes(original[:2], 'little') & 0x7fff
    base_bank, base = g.symbol('BaseData')
    record = bytes(g.gb.memory[base_bank, base:base + stride])
    g.gb.memory[2, 0x4000:0x4000 + stride * 255] = record * 255
    g.gb.memory[3, 0x4000:0x4000 + stride * 4] = record * 4
    table = original[:6] + bytes([255, 2, 0, 0x40, 4, 3, 0, 0x40, 0])
    g.gb.memory[bank, address:address + len(table)] = table


@pytest.mark.parametrize('species', [1, 253, 254, 255, 256, 257, 511, 512, 513])
@pytest.mark.parametrize('extended', [False, True])
def test_pc_admission_uses_actual_shared_installed_data_predicate(species, extended):
    with Game(ROM) as g:
        if extended:
            install_storage_catalog(g)
        source = staging(raw(), (species, 1, 253, 0, 42))
        invoke(g, 'PackedPC_Encode', source)
        if species == 513:
            assert g.gb.register_file.F & 16
            return
        encoded = bytes(g.gb.memory[0xd600:0xd63a])
        invoke(g, 'PackedPC_Decode', encoded)
        decoded = bytes(g.gb.memory[0xd600:0xd63a])
        invoke(g, 'StorageCheckStagedPCIdentities', decoded, hl=0xd4a7)
        assert bool(g.gb.register_file.F & 16) == (species > (512 if extended else 253))


@pytest.mark.parametrize('mode', [0, 1])
@pytest.mark.parametrize('live', [0, 1, 7, 100, 101, 253, 254, 255])
def test_species_capture_resolves_nonidentity_bindings_without_allocation(mode, live):
    with Game(ROM) as g:
        install_storage_catalog(g)
        g.write('wIndexInfrastructure', bytes(803))
        g.write('wIndexActiveTables', b'\xa3')
        entries = bytearray(200)
        for handle, word in [(1, 257), (7, 512), (100, 1)]:
            entries[2*handle - 2:2*handle] = word.to_bytes(2, 'little')
        g.write('wPokemonIndexTableEntries', entries)
        g.gb.memory[5, 0xd54f] = mode
        before = g.read('wIndexInfrastructure', 803)
        invoke(g, 'StorageResolveSpeciesID', b'', a=live, bc=0x1357, de=0x2468)
        if live in (0, 254, 255):
            expected = {0: 0, 254: 65534, 255: 65535}[live]
        else:
            expected = live if not mode else {1: 257, 7: 512, 100: 1}.get(live)
        assert bool(g.gb.register_file.F & 16) == (expected is None)
        assert g.gb.register_file.HL == (expected or 0)
        r = g.gb.register_file
        assert (r.B, r.C, r.D, r.E) == (0x13, 0x57, 0x24, 0x68)
        assert g.read('wIndexInfrastructure', 803) == before


def live_factory_party(ids):
    data = bytearray(428)
    data[:8] = bytes([6, *ids, 255])
    for n, species in enumerate(ids):
        start = 8 + n * 48
        data[start:start + 48] = bytes((n * 31 + i * 7) & 255 for i in range(48))
        data[start] = species
        data[start + 2:start + 6] = bytes([1, 42, 253, 0])
        data[start + 18:start + 20] = b'\xa5\x5a'
    for n in range(12):
        data[296 + n * 11:296 + (n + 1) * 11] = bytes([0x80 + n]) * 10 + b'\x50'
    return data


def set_species_bindings(g, words):
    g.write('wIndexInfrastructure', bytes(803))
    g.write('wIndexActiveTables', b'\xa3')
    g.write('wPokemonIndexTableEntries', b''.join(n.to_bytes(2, 'little') for n in words))


@pytest.mark.parametrize('bank,kind', [(0, 0), (0, 1), (1, 0), (1, 1)])
@pytest.mark.parametrize('mode,source_name', [(0, 'wPartyCount'), (0, 'wOTPartyCount'),
                                           (1, 'wPartyCount'), (1, 'wOTPartyCount')])
def test_complete_factory_snapshot_capture_and_word_restore(bank, kind, mode, source_name):
    ids = list(range(1, 7))
    words = [1, 257, 254, 255, 256, 512] if mode else ids
    live = live_factory_party(ids)
    expected = bytearray(live)
    for n, word in enumerate(words):
        expected[n + 1] = word >> 8
        expected[8 + n * 48] = word & 255
        expected[8 + n * 48 + 18:8 + n * 48 + 20] = bytes(2)
    with Game(ROM) as g:
        install_storage_catalog(g)
        set_species_bindings(g, words)
        g.write(source_name, live)
        base = 0xa600 if bank == 0 else 0xa000
        target = base + 0x132d + kind * 428
        m = g.gb.memory
        original_image = bytearray([0x96]) * 6222
        original_image[31] = 0
        m[bank, base:base + 6222] = original_image
        m[0], m[0x4000] = 0x0a, bank
        before_map = g.read('wIndexInfrastructure', 803)
        invoke(g, 'StorageCaptureFactorySnapshot', b'', a=bank, bc=mode * 256 + kind,
               de=g.symbol(source_name)[1], limit=1000)
        assert not g.gb.register_file.F & 16
        original_image[0x132d + kind * 428:0x132d + (kind + 1) * 428] = expected
        assert bytes(m[bank, base:base + 6222]) == original_image
        assert g.read(source_name, 428) == live
        assert g.read('wIndexInfrastructure', 803) == before_map
        # Reset/recycle all translation bindings before querying the snapshot.
        set_species_bindings(g, [200, 201, 202, 203, 204, 205])
        invoke(g, 'StorageCheckFactorySnapshot', b'', a=bank, bc=kind)
        assert not g.gb.register_file.F & 16
        for n, word in enumerate(words):
            invoke(g, 'StorageReadFactoryMember', b'', a=bank, bc=kind, de=n)
            assert not g.gb.register_file.F & 16
            assert bytes(m[0xd4d7:0xd4d9]) == word.to_bytes(2, 'little')
            assert bytes(m[0xd4a7:0xd4d7]) == expected[8 + n * 48:8 + (n + 1) * 48]
        assert bytes(m[bank, target + 296:target + 428]) == live[296:428]


@pytest.mark.parametrize('failure', ['count', 'end', 'egg', 'duplicate', 'move', 'name', 'committed'])
def test_factory_capture_rejects_whole_source_before_destination_store(failure):
    live = live_factory_party(list(range(1, 7)))
    if failure == 'count':
        live[0] = 5
    elif failure == 'end':
        live[7] = 0
    elif failure == 'egg':
        live[6] = live[8 + 5 * 48] = 254
    elif failure == 'duplicate':
        live[6] = live[8 + 5 * 48] = 1
    elif failure == 'move':
        live[8 + 5 * 48 + 5] = 255
    elif failure == 'name':
        live[417:428] = bytes([0x80]) * 11
    with Game(ROM) as g:
        m = g.gb.memory
        g.write('wPartyCount', live)
        before = bytearray([0x69]) * 6222
        before[31] = 0xa5 if failure == 'committed' else 0
        m[1, 0xa000:0xb84e] = before
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCaptureFactorySnapshot', b'', a=1, de=g.symbol('wPartyCount')[1])
        assert g.gb.register_file.F & 16
        assert bytes(m[1, 0xa000:0xb84e]) == before
        assert g.read('wPartyCount', 428) == live


@pytest.mark.parametrize('bank,kind,destination', [(0, 0, 'wPartyCount'), (1, 1, 'wOTPartyCount')])
@pytest.mark.parametrize('high', [False, True])
def test_factory_static_publication_preflights_all_words(bank, kind, destination, high):
    with Game(ROM) as g:
        install_storage_catalog(g)
        words = [1, 2, 3, 4, 5, 257 if high else 6]
        set_species_bindings(g, words)
        live = live_factory_party(list(range(1, 7)))
        g.write('wPartyCount', live)
        m = g.gb.memory
        base = 0xa600 if bank == 0 else 0xa000
        m[bank, base:base + 6222] = bytes(6222)
        m[0], m[0x4000] = 0x0a, bank
        invoke(g, 'StorageCaptureFactorySnapshot', b'', a=bank, bc=256 + kind,
               de=g.symbol('wPartyCount')[1])
        assert not g.gb.register_file.F & 16
        before = bytes([0x69]) * 428
        g.write(destination, before)
        set_species_bindings(g, [200, 201, 202, 203, 204, 205])
        invoke(g, 'StorageLoadFactorySnapshot', b'', a=bank, bc=kind,
               de=g.symbol(destination)[1])
        assert bool(g.gb.register_file.F & 16) == high
        expected = bytearray(live)
        for n in range(6):
            expected[8 + 48*n + 18:8 + 48*n + 20] = bytes(2)
        assert g.read(destination, 428) == (before if high else expected)


@pytest.mark.parametrize('phase,outgoing,incoming', [(0, 0, 0), (1, 0, 0), (1, 2, 0),
                                                     (2, 1, 0), (2, 1, 2), (3, 0, 0)])
def test_factory_controls_keep_legal_tentative_states(phase, outgoing, incoming):
    with Game(ROM) as g:
        m = g.gb.memory
        g.write('wPartyCount', live_factory_party(list(range(1, 7))))
        m[1, 0xa000:0xb84e] = bytes(6222)
        m[0], m[0x4000] = 0x0a, 1
        for kind in (0, 1):
            invoke(g, 'StorageCaptureFactorySnapshot', b'', a=1, bc=kind,
                   de=g.symbol('wPartyCount')[1])
            assert not g.gb.register_file.F & 16
        controls = bytes([0xbf, phase, 6, outgoing, incoming, 0, 5, 1, 4, 1, 3, 255])
        m[1, 0xb685:0xb691] = controls
        invoke(g, 'StorageCheckFactoryOwners', b'', a=1)
        assert not g.gb.register_file.F & 16
        # Every control field with a bounded domain is independently checked.
        for offset, bad in [(0, 1), (1, 4), (2, 8), (3, 3), (4, 3), (9, 2), (10, 4), (11, 6)]:
            m[1, 0xb685 + offset] = bad
            invoke(g, 'StorageCheckFactoryOwners', b'', a=1)
            assert g.gb.register_file.F & 16, offset
            m[1, 0xb685 + offset] = controls[offset]


def test_factory_inactive_ownership_is_canonical():
    with Game(ROM) as g:
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xb32d:0xb691] = bytes(868)
        invoke(g, 'StorageCheckFactoryOwners', b'', a=1)
        assert not g.gb.register_file.F & 16
        m[1, 0xb686] = 1
        invoke(g, 'StorageCheckFactoryOwners', b'', a=1)
        assert g.gb.register_file.F & 16


def game_owner_fixture(g, *, count=6, hidden=0, mode=0, daycare=0x61, lady=1):
    g.write('wPlayerData', bytes(2934))
    party = live_factory_party(list(range(1, 7)))
    party[0] = 1 if hidden else count
    party[1:8] = bytes([*range(1, 7), 255])
    if hidden:
        party[2] = 255
        if hidden < 6:
            party[1 + hidden] = 255
    elif count < 6:
        party[1 + count] = 255
    g.write('wPartyCount', party)
    g.write('wBugContestSecondPartySpecies', bytes([2 if hidden > 1 else 255]))
    g.write('wDayCareMan', bytes([daycare]))
    g.write('wDayCareLady', bytes([lady]))
    for n, name in enumerate(['wBreedMon1', 'wBreedMon2', 'wEggMon', 'wContestMon']):
        record = bytearray(48)
        record[0], record[1] = 7 + n, 255
        record[2:6] = bytes([253, 42, 0, 1])
        g.write(name, record[:32] if n < 3 else record)
        if n < 3:
            g.gb.memory[1, g.symbol(name)[1] - 22:g.symbol(name)[1]] = bytes([0x50]) * 22
    for n, name in enumerate(['wRoamMon1Species', 'wRoamMon2Species', 'wRoamMon3Species',
                              'wPokepicWildSpecies']):
        g.write(name, bytes([11 + n]))
    words = [1, 257, 254, 255, 256, 512, 511, 256, 257, 1, 254, 255, 256, 512]
    set_species_bindings(g, words)
    return words if mode else list(range(1, 15))


def game_fields(g):
    addresses = []
    for n in range(6):
        base = g.symbol('wPartyMon1')[1] + 48 * n
        addresses += [base, *range(base + 2, base + 6)]
    for name in ['wBreedMon1', 'wBreedMon2', 'wEggMon', 'wContestMon']:
        base = g.symbol(name)[1]
        addresses += [base, *range(base + 2, base + 6)]
    addresses += [g.symbol(name)[1] for name in ['wRoamMon1Species', 'wRoamMon2Species',
                                               'wRoamMon3Species', 'wBugContestSecondPartySpecies',
                                               'wPokepicWildSpecies']]
    return addresses


@pytest.mark.parametrize('mode', [0, 1])
@pytest.mark.parametrize('count,hidden,daycare,lady', [(6, 0, 0x61, 1), (1, 0, 0, 0),
                                                    (1, 1, 0x40, 0), (1, 2, 0x21, 1),
                                                    (1, 6, 1, 0), (0, 0, 0, 1)])
def test_game_owner_capture_and_restore_with_hidden_and_pending_owners(mode, count, hidden, daycare, lady):
    with Game(ROM) as g:
        install_storage_catalog(g)
        words = game_owner_fixture(g, count=count, hidden=hidden, mode=mode, daycare=daycare, lady=lady)
        before = g.read('wPlayerData', 2934)
        m = g.gb.memory
        m[1, 0xa000:0xb84e] = bytes(6222)
        m[0], m[0x4000] = 0x0a, 1
        invoke(g, 'StorageCaptureGame', b'', a=1, bc=mode * 256 + hidden, limit=1000)
        assert not g.gb.register_file.F & 16
        assert g.read('wPlayerData', 2934) == before
        fields = game_fields(g)
        base = g.symbol('wPlayerData')[1]
        serialized = bytes(m[1, 0xa027:0xab9d])
        actual = hidden or count
        for index, address in enumerate(fields):
            got = serialized[address - base] | serialized[0xdbc5 - base + index] << 8
            if index < 30:
                expected = words[index // 5] if index % 5 == 0 else [1, 42, 253, 0][index % 5 - 1]
                if index // 5 >= actual:
                    expected = 0
            elif index < 50:
                n, part = divmod(index - 30, 5)
                owned = [daycare & 1, lady & 1, daycare & 0x60, True][n]
                expected = (words[6 + n] if part == 0 else [253, 42, 0, 1][part - 1]) if owned else 0
            elif index == 53:
                expected = 0 if not hidden else (words[1] if hidden > 1 else 65535)
            else:
                expected = words[10 + (index - 50 if index < 53 else 3)]
            assert got == expected, (index, got, expected)
        set_species_bindings(g, [200] * 14)
        invoke(g, 'StorageCheckGame', b'', a=1, limit=1000)
        assert not g.gb.register_file.F & 16
        g.write('wPlayerData', bytes([0x69]) * 2934)
        invoke(g, 'StorageLoadGame', b'', a=1, limit=1000)
        assert bool(g.gb.register_file.F & 16) == bool(mode)
        if mode:
            assert g.read('wPlayerData', 2934) == bytes([0x69]) * 2934
        else:
            restored = g.read('wPlayerData', 2934)
            for index, address in enumerate(fields):
                assert restored[address - base] == serialized[address - base], index
            live_list = g.read('wPartySpecies', 7)
            assert live_list[:actual] == bytes([1, *([255] if hidden > 1 else [2]), 3, 4, 5, 6][:actual])


def test_game_hidden_egg_and_full_word_dex_flags():
    with Game(ROM) as g:
        install_storage_catalog(g)
        game_owner_fixture(g, hidden=2, mode=1)
        g.write('wBugContestSecondPartySpecies', b'\xfe')
        flags = bytearray(64)
        for species in (1, 257, 512):
            flags[(species - 1) // 8] |= 1 << ((species - 1) % 8)
        g.gb.memory[1, 0xdb85:0xdbc5] = flags
        g.gb.memory[1, 0xde99:0xded9] = flags
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f] = 0
        invoke(g, 'StorageCaptureGame', b'', a=1, bc=258, limit=1000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageReadGameWord', b'', bc=53)
        assert g.gb.register_file.HL == 65534
        game_base = g.symbol('wPlayerData')[1]
        for address in (0xdb85, 0xde99):
            assert bytes(m[1, 0xa027 + address - game_base:0xa027 + address - game_base + 64]) == flags
        # The same flag sets fail against the actual smaller release catalog.
        bank, address = g.symbol('SpeciesBaseDataTable')
        m[bank, address + 6] = 0
        invoke(g, 'StorageCheckGame', b'', a=1, limit=1000)
        assert g.gb.register_file.F & 16


@pytest.mark.parametrize('damage', ['inactive', 'species', 'move', 'tag', 'count', 'end',
                                   'second', 'name', 'flag'])
def test_game_preflight_rejects_invalid_owners_before_live_publication(damage):
    with Game(ROM) as g:
        game_owner_fixture(g, count=1, daycare=0, lady=0)
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f] = 0
        invoke(g, 'StorageCaptureGame', b'', a=1, limit=1000)
        assert not g.gb.register_file.F & 16
        base = g.symbol('wPlayerData')[1]
        address, value = {
            'inactive': (game_fields(g)[5], 1),
            'species': (game_fields(g)[0], 254),
            'move': (game_fields(g)[1], 254),
            'tag': (g.symbol('wPartySpecies')[1], 0),
            'count': (g.symbol('wPartyCount')[1], 7),
            'end': (g.symbol('wPartySpecies')[1] + 1, 1),
            'second': (g.symbol('wBugContestSecondPartySpecies')[1], 1),
            'name': (g.symbol('wPartyMon1Nickname')[1] + 10, 0x80),
            'flag': (0xdb85 + 31, 0x80),
        }[damage]
        m[1, 0xa027 + address - base] = value
        sentinel = bytes([0x69]) * 2934
        g.write('wPlayerData', sentinel)
        invoke(g, 'StorageLoadGame', b'', a=1, limit=1000)
        assert g.gb.register_file.F & 16
        assert g.read('wPlayerData', 2934) == sentinel


@pytest.mark.parametrize('high', [False, True])
def test_all_32_stable_palette_records_and_static_load_boundary(high):
    words = [1, 257, 256, 254, 255, 511, 512, *range(2, 27)] if high else list(range(1, 33))
    with Game(ROM) as g:
        install_storage_catalog(g)
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f] = 0
        g.write('wMonPalOverrideCount', bytes([32]))
        keys = b''.join(n.to_bytes(2, 'little') for n in words)
        g.write('wMonPalOverrideIndexKeys', keys)
        entries = b''.join(bytes([word & 255, n % 4]) + bytes(range(n, n + 8)) for n, word in enumerate(words))
        g.write('wMonPalOverrideEntries', entries)
        invoke(g, 'StorageCapturePalettes', b'', a=1)
        assert not g.gb.register_file.F & 16
        wire = bytes(m[1, 0xaba1:0xad03])
        assert wire[0] == 32
        assert wire[2:] == b''.join(word.to_bytes(2, 'little') + entries[n*10 + 1:(n+1)*10]
                                    for n, word in enumerate(words))
        before = bytes([0x69]) * 320
        g.write('wMonPalOverrideEntries', before)
        g.write('wMonPalOverrideIndexKeys', bytes(64))
        invoke(g, 'StorageLoadPalettes', b'', a=1)
        assert bool(g.gb.register_file.F & 16) == high
        assert g.read('wMonPalOverrideEntries', 320) == (before if high else entries)
        assert g.read('wMonPalOverrideIndexKeys', 64) == (bytes(64) if high else keys)
        # A duplicate full key is rejected while equal-low keys above passed.
        m[1, 0xabae:0xabb0] = wire[2:4]
        invoke(g, 'StorageCheckPalettes', b'', a=1)
        assert g.gb.register_file.F & 16


@pytest.mark.parametrize('slot', [0, 5, 6, 15])
@pytest.mark.parametrize('mode', [0, 1])
def test_mail_species_survives_independent_owner_and_table_reset(slot, mode):
    with Game(ROM) as g:
        install_storage_catalog(g)
        set_species_bindings(g, [256])
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f], m[1, 0xb14c] = 0, 10
        source = bytearray(range(47))
        source[32], source[40], source[45], source[46] = 0x50, 0x50, 1, 0x9e
        m[1, 0xd000:0xd02f] = source
        invoke(g, 'StorageCaptureMailMessage', b'', a=1, bc=mode*256 + slot, de=0xd000)
        assert not g.gb.register_file.F & 16
        address = 0xb02c + 48 * slot + (slot >= 6)
        expected = bytearray(source + bytes([mode]))
        expected[45] = 0 if mode else 1
        assert bytes(m[1, address:address + 48]) == expected
        set_species_bindings(g, [200])
        m[1, 0xd000:0xd02f] = bytes([0x69])*47
        invoke(g, 'StorageLoadMailMessage', b'', a=1, bc=slot, de=0xd000)
        assert bool(g.gb.register_file.F & 16) == bool(mode)
        assert bytes(m[1, 0xd000:0xd02f]) == (bytes([0x69])*47 if mode else source)
        if slot >= 6:
            m[1, 0xb14c] = slot - 6
            invoke(g, 'StorageCheckMail', b'', a=1)
            assert g.gb.register_file.F & 16


@pytest.mark.parametrize('mode', [0, 1])
def test_tower_retains_all_eight_controls_and_six_history_words(mode):
    with Game(ROM) as g:
        install_storage_catalog(g)
        words = [1, 257, 256, 512, 511, 254] if mode else list(range(1, 7))
        set_species_bindings(g, words)
        source = bytes([2, 3, 1, 40, 69, 0xa5, 0x5a, 255, 1, 2, 3, 4, 5, 6])
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f] = 0
        m[1, 0xd000:0xd00e] = source
        invoke(g, 'StorageCaptureTower', b'', a=1, bc=mode*256, de=0xd000)
        assert not g.gb.register_file.F & 16
        assert bytes(m[1, 0xb691:0xb6a5]) == source[:8] + b''.join(n.to_bytes(2, 'little') for n in words)
        set_species_bindings(g, [200]*6)
        m[1, 0xd000:0xd00e] = bytes([0x69])*14
        invoke(g, 'StorageLoadTower', b'', a=1, de=0xd000)
        assert bool(g.gb.register_file.F & 16) == bool(mode)
        assert bytes(m[1, 0xd000:0xd00e]) == (bytes([0x69])*14 if mode else source)


@pytest.mark.parametrize('mode', [0, 1])
@pytest.mark.parametrize('team,count,win', [(0, 1, 1), (1, 6, 2), (0, 6, 200)])
def test_hall_first_latest_word_records_and_display_restore(mode, team, count, win):
    with Game(ROM) as g:
        install_storage_catalog(g)
        words = [1, 257, 256, 512, 511, 254] if mode else list(range(1, 7))
        set_species_bindings(g, words)
        source = bytearray(104)
        source[0] = win
        for n in range(count):
            source[1 + 17*n:18 + 17*n] = bytes([n + 1]) + bytes(range(n + 1, n + 17))
        source[1 + 17*count] = 255
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        m[1, 0xa01f] = 0
        m[1, 0xd000:0xd068] = source
        invoke(g, 'StorageCaptureHallTeam', b'', a=1, bc=mode*256 + team, de=0xd000)
        assert not g.gb.register_file.F & 16
        address = 0xb6a5 + 110*team
        expected = bytes([win]) + b''.join(words[n].to_bytes(2, 'little') + source[2 + 17*n:18 + 17*n]
                                          for n in range(count)) + bytes(18*(6-count)) + bytes([count])
        assert bytes(m[1, address:address + 110]) == expected
        set_species_bindings(g, [200]*6)
        m[1, 0xd000:0xd068] = bytes([0x69])*104
        invoke(g, 'StorageLoadHallTeam', b'', a=1, bc=team, de=0xd000)
        assert bool(g.gb.register_file.F & 16) == (mode and count > 1)
        assert bytes(m[1, 0xd000:0xd068]) == (bytes([0x69])*104 if mode and count > 1 else source)


def complete_image(generation=0, records=None):
    records = records or {}
    data = pc_image(records)
    data[32:0x17f0] = bytes(0x17f0 - 32)
    data[8:12] = generation.to_bytes(4, 'little')
    syms = symbols(ROM.with_suffix('.sym'))
    game = 0x27 - syms['wPlayerData'][1]
    party = game + syms['wPartySpecies'][1]
    data[party], data[party + 6] = 255, 255
    data[0xba2], data[0xd03], data[0xd16] = 99, 99, 0xa5
    data[0xe1c:0x102c] = directory(list(records))
    for box in range(16):
        data[0xe1c + 33*box + 23] = 0x50
    return seal_image(data)


def install_image(g, bank, data):
    base = 0xa600 if bank == 0 else 0xa000
    g.gb.memory[bank, base:base + 6222] = data
    g.gb.memory[0], g.gb.memory[0x4000] = 0x0a, bank


@pytest.mark.parametrize('bank', [0, 1])
def test_full_image_admission_and_disposable_working_restore(bank):
    with Game(ROM) as g:
        image = complete_image(42)
        # Fill opaque fields with distinct bytes; they must not drift.
        image[0x1781:0x17f0] = bytes(range(111))
        image = seal_image(image)
        install_image(g, bank, image)
        invoke(g, 'StorageCheckImage', b'', a=bank, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageRestoreWorking', b'', a=bank, limit=2000)
        assert not g.gb.register_file.F & 16
        m = g.gb.memory
        for offset, wb, address, length in [(0xe1c, 1, 0xb84e, 528), (0x102c, 1, 0xba5e, 769),
                                            (0x132d, 0, 0xbe4e, 428), (0x14d9, 1, 0xbd5f, 428),
                                            (0x1685, 1, 0xbf0b, 12), (0x1691, 1, 0xbf17, 20),
                                            (0x1781, 1, 0xbf2b, 96), (0x17e1, 1, 0xbf8b, 9),
                                            (0x17ea, 1, 0xbf94, 6)]:
            assert bytes(m[wb, address:address + length]) == image[offset:offset + length]
        draft = bytearray(image)
        draft[31] = 0
        install_image(g, bank ^ 1, draft)
        invoke(g, 'StorageCaptureWorking', b'', a=bank ^ 1, limit=2000)
        assert not g.gb.register_file.F & 16
        base = 0xa600 if bank ^ 1 == 0 else 0xa000
        assert bytes(m[bank ^ 1, base:base + 6222]) == draft


@pytest.mark.parametrize('generations,damage,expected', [((0, 0), None, 1), ((0xffffffff, 0), None, 1),
                                                       ((0, 0xffffffff), None, 0), ((40, 39), None, 0),
                                                       ((1, 2), 0, 1), ((1, 2), 1, 0),
                                                       ((0, 0x80000000), None, 2), ((4, 4), 'unequal', 2)])
def test_complete_selection_generation_wrap_and_ambiguity(generations, damage, expected):
    with Game(ROM) as g:
        for bank in (0, 1):
            image = complete_image(generations[bank])
            if damage == bank:
                image[31] = 0x5a
            if damage == 'unequal' and bank == 0:
                image[0x20] = 0x20
                seal_image(image)
            install_image(g, bank, image)
        before = bytes(g.gb.memory[1, 0xb84e:0xbf9c])
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        r = g.gb.register_file
        assert bool(r.F & 16) == (expected == 2)
        assert r.A == expected
        assert bytes(g.gb.memory[1, 0xb84e:0xbf9c]) == before


@pytest.mark.parametrize('generation', [0, 0xffffffff])
def test_end_to_end_scoped_save_commits_new_generation_and_identical_mirror(generation):
    with Game(ROM) as g:
        old = complete_image(generation)
        for bank in (0, 1):
            install_image(g, bank, old)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        assert not g.gb.register_file.F & 16
        assert g.gb.register_file.A == 0  # equal mirrors choose B for draft
        draft = bytearray(old)
        draft[31] = 0
        assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) == draft
        # An options-only consistency group retains game, party, mail, stash,
        # histories and rentals from the selected immutable serialized source.
        g.gb.memory[0, 0xa620] = 0x20
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=3000)
        assert not g.gb.register_file.F & 16
        expected = bytearray(old)
        expected[0x20] = 0x20
        expected[8:12] = ((generation + 1) & 0xffffffff).to_bytes(4, 'little')
        seal_image(expected)
        assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) == expected
        assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == expected
        assert g.gb.memory[5, 0xd560] == 0x83


@pytest.mark.parametrize('damage,value', [(0x4, 2), (0xc, 2), (0x1f, 0x7f), (0xe1c + 23, 0),
                                         (0xe1c + 32, 24), (0xba2, 0), (0xd16, 0), (0x102c + 288, 11)])
def test_envelope_valid_but_invalid_complete_image_never_authorizes_load(damage, value):
    with Game(ROM) as g:
        image = complete_image(1)
        if damage == 0xe1c + 23:
            image[damage:damage + 9] = bytes(9)
        else:
            image[damage] = value
        seal_image(image)
        install_image(g, 1, image)
        before = bytes([0x69]) * 7
        g.write('wOptions', before)
        invoke(g, 'StorageLoadExtras', b'', a=1, limit=2000)
        assert g.gb.register_file.F & 16
        assert g.read('wOptions', 7) == before


def install_pc_records(g, records):
    for (pool, entry), data in records.items():
        address = 0xa000 + 47*(entry - 1)
        g.gb.memory[pool + 2, address:address + 47] = data


def read_slot_record(g, bank, slot):
    base = 0xa600 if bank == 0 else 0xa000
    box, offset = divmod(slot, 20)
    entry = g.gb.memory[bank, base + 0xe1c + 33*box + offset]
    pool = (g.gb.memory[bank, base + 0xe1c + 33*box + 20 + offset//8] >> (offset % 8)) & 1
    address = 0xa000 + 47*(entry - 1)
    return bytes(g.gb.memory[pool + 2, address:address + 47]), (pool, entry)


@pytest.mark.parametrize('count,damaged', [(1, [(0, 1)]), (2, [(0, 174), (1, 174)]),
                                         (320, [(0, 1)]), (320, [(0, 174), (1, 146)])])
def test_recovery_publishes_unique_erasures_via_fresh_records_and_new_commit(count, damaged):
    if count == 1:
        pairs = [(0, 1)]
    elif count == 2:
        pairs = [(0, 174), (1, 174)]
    else:
        pairs = [(0, n) for n in range(1, 175)] + [(1, n) for n in range(1, 147)]
    records = {pair: pack(raw(n), ((n % 253) + 1, 1, 42, 253, 0), n % 2)
               for n, pair in enumerate(pairs)}
    with Game(ROM) as g:
        image = complete_image(42, records)
        for bank in (0, 1):
            install_image(g, bank, image)
        install_pc_records(g, records)
        bad = {}
        for pool, entry in damaged:
            address = 0xa000 + 47*(entry - 1)
            g.gb.memory[pool + 2, address] ^= 1
            bad[pool, entry] = bytes(g.gb.memory[pool + 2, address:address + 47])
        frames = invoke(g, 'StorageRepairAndRecover', b'', limit=16000)
        assert not g.gb.register_file.F & 16
        assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) == bytes(g.gb.memory[1, 0xa000:0xb84e])
        assert bytes(g.gb.memory[1, 0xa008:0xa00c]) == (43).to_bytes(4, 'little')
        for slot, (pair, record) in enumerate(records.items()):
            actual, pointer = read_slot_record(g, 1, slot)
            assert actual == record
            assert (pointer != pair) == (pair in damaged)
        for (pool, entry), damaged_bytes in bad.items():
            address = 0xa000 + 47*(entry - 1)
            assert bytes(g.gb.memory[pool + 2, address:address + 47]) == damaged_bytes
        for bank in (0, 1):
            invoke(g, 'StorageCheckImage', b'', a=bank, limit=2000)
            assert not g.gb.register_file.F & 16
        print('durable repair', count, damaged, frames, 'single-speed frames')


def test_two_erasure_failure_preserves_every_cartridge_byte():
    records = {(0, n): pack(raw(n), (n, 1, 42, 253, 0), 0) for n in range(1, 4)}
    with Game(ROM) as g:
        for bank in (0, 1):
            install_image(g, bank, complete_image(5, records))
        install_pc_records(g, records)
        g.gb.memory[2, 0xa000] ^= 1
        g.gb.memory[2, 0xa02f] ^= 2
        before = b''.join(bytes(g.gb.memory[b, 0xa000:0xbfff]) + bytes([g.gb.memory[b, 0xbfff]]) for b in range(4))
        invoke(g, 'StorageRepairAndRecover', b'', limit=3000)
        assert g.gb.register_file.F & 16
        after = b''.join(bytes(g.gb.memory[b, 0xa000:0xbfff]) + bytes([g.gb.memory[b, 0xbfff]]) for b in range(4))
        assert after == before


@pytest.mark.parametrize('kind,code', [('zero', 3), ('ff', 3), ('interrupted', 4), ('garbage', 6), ('future', 5)])
def test_unusable_media_diagnostics_and_no_automatic_overwrite(kind, code):
    with Game(ROM) as g:
        data = bytes([255 if kind == 'ff' else 0]) * 6222
        install_image(g, 0, data)
        install_image(g, 1, data)
        if kind in ('interrupted', 'future'):
            image = complete_image(1)
            image[31 if kind == 'interrupted' else 4] = 0 if kind == 'interrupted' else 2
            install_image(g, 1, image)
        elif kind == 'garbage':
            g.gb.memory[0, 0xa620] = 42
        before = bytes(g.gb.memory[0, 0xa600:0xbe4e]) + bytes(g.gb.memory[1, 0xa000:0xb84e])
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        assert g.gb.register_file.F & 16
        assert g.gb.register_file.A == code
        assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) + bytes(g.gb.memory[1, 0xa000:0xb84e]) == before


def test_future_committed_mirror_is_preserved_even_with_a_healthy_supported_image():
    with Game(ROM) as g:
        install_image(g, 0, complete_image(1))
        future = complete_image(2)
        future[4] = 2
        seal_image(future)
        install_image(g, 1, future)
        before = bytes(g.gb.memory[0, 0xa600:0xbe4e]) + bytes(g.gb.memory[1, 0xa000:0xb84e])
        for entry in ('StorageBeginTransaction', 'StorageRepairAndRecover', 'StorageLoadSelectedStatic'):
            invoke(g, entry, b'', limit=2000)
            assert g.gb.register_file.F & 16
            assert g.gb.register_file.A == 5
            assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) + bytes(g.gb.memory[1, 0xa000:0xb84e]) == before


def test_first_save_from_explicit_authorized_draft_and_full_static_reload():
    with Game(ROM) as g:
        m = g.gb.memory
        m[0], m[0x4000] = 0x0a, 1
        game_owner_fixture(g, count=1, daycare=0, lady=0)
        g.write('wMonPalOverrideCount', b'\0')
        g.write('wGGBagStash', bytes(261))
        g.write('wOptions', bytes([0x30, 1, 2, 3, 4, 5, 6]))
        g.write('wOptions5', b'\x5a')
        clock = bytes([1, 1, 0, 0, 0])
        addr = g.symbol('hRTCDayHi')[1]
        m[addr:addr + 5] = clock
        invoke(g, 'StorageInitializeAuthorizedDraft', b'', limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageInitializeWorking', b'')
        invoke(g, 'StorageCaptureWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageCaptureGame', b'', a=1, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCapturePalettes', b'', a=1)
        invoke(g, 'StorageCaptureExtras', b'', a=1, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=1, limit=3000)
        assert not g.gb.register_file.F & 16
        image = bytes(m[1, 0xa000:0xb84e])
        assert image[8:12] == bytes(4)
        assert image[0x20] == 0x20
        assert image[0x17eb:0x17f0] == clock
        g.write('wPlayerData', bytes([0x69]) * 2934)
        g.write('wOptions', bytes([0x69]) * 7)
        m[1, 0xb84e:0xbf9a] = bytes([0x69]) * (0xbf9a - 0xb84e)
        m[0, 0xbe4e:0xbffa] = bytes([0x69]) * 428
        invoke(g, 'StorageLoadSelectedStatic', b'', limit=4000)
        assert not g.gb.register_file.F & 16
        assert g.read('wPartyCount') == b'\1'
        assert g.read('wPartySpecies', 2) == b'\1\xff'
        assert g.read('wOptions', 7) == bytes([0x20, 1, 2, 3, 4, 5, 6])
        assert g.read('wOptions5') == b'\x5a'
        assert bytes(m[addr:addr + 5]) == clock
        assert bytes(m[1, 0xb84e:0xba5e]) == image[0xe1c:0x102c]


def test_committed_factory_words_outlive_recycled_handles_without_replacing_saved_player():
    with Game(ROM) as g:
        install_storage_catalog(g)
        image = complete_image(7)
        image[31] = 0
        install_image(g, 1, image)
        g.write('wPartyCount', live_factory_party(list(range(1, 7))))
        words = [257, 1, 256, 254, 255, 512]
        set_species_bindings(g, words)
        for kind in (0, 1):
            invoke(g, 'StorageCaptureFactorySnapshot', b'', a=1, bc=256 + kind,
                   de=g.symbol('wPartyCount')[1])
            assert not g.gb.register_file.F & 16
        g.gb.memory[1, 0xb685:0xb691] = bytes([0xbf, 0, 6, 0, 0, 255, 255, 255, 255, 0, 0, 255])
        invoke(g, 'StorageCommitDraft', b'', a=1, limit=3000)
        assert not g.gb.register_file.F & 16
        set_species_bindings(g, [258, 2, 3, 4, 5, 6])
        before = bytes(g.gb.memory[1, 0xa000:0xb84e])
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageReadFactoryMember', b'', a=1, bc=0, de=0)
        assert bytes(g.gb.memory[0xd4d7:0xd4d9]) == (257).to_bytes(2, 'little')
        sentinel = bytes([0x69]) * 2934
        g.write('wPlayerData', sentinel)
        invoke(g, 'StorageLoadSelectedStatic', b'', limit=3000)
        assert g.gb.register_file.F & 16
        assert g.read('wPlayerData', 2934) == sentinel
        assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == before
        # The saved player remains the original empty party, even though
        # all live party records held rentals at commit time.
        party_offset = 0x27 + g.symbol('wPartyCount')[1] - g.symbol('wPlayerData')[1]
        assert before[party_offset] == 0


def cartridge(g):
    m = g.gb.memory
    return b''.join(bytes(m[b, 0xa000:0xbfff]) + bytes([m[b, 0xbfff]]) for b in range(4))


class StoreTrace:
    """Trace real SRAM stores; replay coverage is checked against all 32KiB."""
    def __init__(self, g):
        self.g, self.initial, self.writes, self.cuts = g, cartridge(g), [], {}
        target = lambda: g.gb.memory[5, 0xd547]
        working = lambda: g.gb.memory[5, 0xd4af]
        pool = lambda: g.gb.memory[5, 0xd552] + 2
        specs = {
            'StorageCopySelectedToDraft.invalidate': ('HL', 'A', target),
            'StorageCopySelectedToDraft.write': ('DE', 'A', target),
            'StorageInitializeAuthorizedDraft.invalidate': ('HL', 'A', target),
            'StorageInitializeAuthorizedDraft.write': ('HL', 'A', target),
            'StorageInitializeAuthorizedDraft.generation': ('HL', 'A', target),
            'StorageInitializeAuthorizedDraft.write_prefix': ('HL', 'A', target),
            'StorageInitializeAuthorizedDraft.write_generation': ('DE', 'A', target),
            'StorageTransferExtraSpans.write_capture': ('HL', 'A', target),
            'StorageCaptureExtras.normalize': ('HL', 'normalize', target),
            'StorageCaptureExtras.cursor_check': ('HL', 99, target),
            'StorageCaptureExtras.options5_check': ('HL', 'A', target),
            'StorageGeneratePoolMetadata.write_crc': ('HL', 'A', target),
            'StorageGeneratePoolMetadata.write_parity': ('HL', 'A', target),
            'StorageSealDraft.write_prefix': ('HL', 'A', target),
            'StorageSealDraft.increment': ('HL', 'increment', target),
            'StorageSealDraft.write_schema': ('HL', 1, target),
            'StorageSealDraft.schema_zero': ('HL', 'A', target),
            'StorageSealDraft.write_body_crc': ('HL', 'A', target),
            'StorageSealDraft.write_header_crc_low': ('HL', 'E', target),
            'StorageSealDraft.write_header_crc_high': ('HL', 'D', target),
            'StorageSealDraft.write_guard': ('HL', 0x5a, target),
            'StorageCommitDraft.commit': ('HL', 'A', target),
            'StorageMirrorVerifiedImage.invalidate': ('HL', 'A', target),
            'StorageMirrorVerifiedImage.write': ('DE', 'A', target),
            'StorageMirrorVerifiedImage.commit': ('HL', 'A', target),
            'StorageCOWPutRecord.write_record': ('HL', 'A', pool),
            'StorageCOWPutRecord.publish_entry': ('HL', 'A', lambda: 1),
            'StorageCOWPutRecord.publish_selector': ('HL', 'A', lambda: 1),
            'StorageTransferWorkingSpans.write': ('HL', 'A', working),
            'StorageCaptureGame.write_game': ('DE', 'A', target),
            'StorageCaptureGame.write_tag_value': ('HL', 'B', target),
            'StorageCaptureGame.zero_loop': ('HL', 'A', target),
            'StorageWriteGameWord.write_low': ('HL', 'E', target),
            'StorageWriteGameWord.write_high': ('HL', 'D', target),
            'StorageCapturePalettes.zero': ('HL', 'A', target),
        }
        # The zero-palette first-save fixture only writes count/check once.
        # The two instructions are observed below through named labels.
        specs['StorageCapturePalettes.write_count'] = ('HL', 'A', target)
        specs['StorageCapturePalettes.write_check'] = ('HL', 99, target)
        specs['StorageCaptureOptions.write_options'] = ('HL', 'normalize', target)
        specs['StorageCaptureOptions.write_options5'] = ('HL', 'A', target)
        specs['StorageCaptureClock.write_status'] = ('HL', 'B', target)
        specs['StorageCapturePokemonMailGroup.write'] = ('DE', 'A', target)
        specs['StoragePublishWorkingPointer.publish_entry'] = ('HL', 'A', lambda: 1)
        specs['StoragePublishWorkingPointer.publish_selector'] = ('HL', 'A', lambda: 1)
        specs['StorageCaptureInventoryGroup.write_bag'] = ('DE', 'A', target)
        specs['StorageCaptureInventoryGroup.write_cursor_check'] = ('HL', 99, target)
        specs['StorageCaptureTowerRewardGroup.write_points'] = ('HL', 'B', target)
        # Register additional unrolled SRAM store sites (M8e-2e Candidates B & E).
        unrolled_sites = [
            ('StorageCopySelectedToDraft.write64', 8, 3, 'DE', 'A', target),
            ('StorageCaptureGame.write_game', 8, 3, 'DE', 'A', target),
            ('StorageCaptureGame.copy_tail', 1, 0, 'DE', 'A', target),  # ld [de], a is at +1
            ('StorageTransferWorkingSpans.flush48', 8, 3, 'HL', 'A', working),  # ld [hli], a is at +2
        ]
        for label, (register, value, bank) in specs.items():
            def before(_, label=label, register=register, value=value, bank=bank):
                r, m = g.gb.register_file, g.gb.memory
                address = (r.D << 8 | r.E) if register == 'DE' else r.HL
                b = bank()
                if not 0xa000 <= address < 0xc000:
                    return
                v = getattr(r, value) if isinstance(value, str) and value not in ('increment', 'normalize') else value
                if value == 'increment':
                    v = (m[b, address] + 1) & 255
                elif value == 'normalize':
                    v = m[b, address] & ~16
                n = len(self.writes)
                if label not in self.cuts or n in (1, 2, 46, 47, 48, 6220, 6221, 6222, 12444):
                    self.cuts.setdefault(label if label not in self.cuts else f'prefix{n}', cartridge(g))
                self.writes.append((b, address, v))
            g.gb.hook_register(*g.symbol(label), before, None)
        for label, count, stride, register, value, bank in unrolled_sites:
            sym_bank, sym_addr = g.symbol(label)
            base_off = 1 if label.endswith('.copy_tail') else (2 if label.endswith('.flush48') else 0)
            start_i = 1 if label == 'StorageCaptureGame.write_game' else 0
            for i in range(start_i, count):
                addr_i = sym_addr + base_off + i * stride
                def before_u(_, label=label, register=register, value=value, bank=bank):
                    r = g.gb.register_file
                    address = (r.D << 8 | r.E) if register == 'DE' else r.HL
                    b = bank()
                    if not 0xa000 <= address < 0xc000:
                        return
                    v = getattr(r, value)
                    n = len(self.writes)
                    if label not in self.cuts or n in (1, 2, 46, 47, 48, 6220, 6221, 6222, 12444):
                        self.cuts.setdefault(label if label not in self.cuts else f'prefix{n}', cartridge(g))
                    self.writes.append((b, address, v))
                g.gb.hook_register(sym_bank, addr_i, before_u, None)

    def verify_coverage(self):
        result = bytearray(self.initial)
        for bank, address, value in self.writes:
            result[bank*8192 + address - 0xa000] = value
        assert result == cartridge(self.g), 'untraced or incorrectly observed SRAM store'
        self.cuts['finished'] = cartridge(self.g)


def valid_envelope_host(data):
    return (data[:8] == b'JF16\x01\0N\x18' and data[12:16] == b'\1\0\0\0'
            and data[30:32] == b'\x5a\xa5'
            and data[28:30] == binascii.crc_hqx(data[:28], 0xffff).to_bytes(2, 'little')
            and data[16:20] == zlib.crc32(data[32:]).to_bytes(4, 'little'))


def assert_every_prefix_exposes_complete_images(trace, allowed, *, empty_allowed=False):
    model = bytearray(trace.initial)
    for n, (bank, address, value) in enumerate(trace.writes):
        model[bank*8192 + address - 0xa000] = value
        valid = [bytes(model[start:start + 6222]) for start in (0x600, 8192)
                 if valid_envelope_host(model[start:start + 6222])]
        assert valid or empty_allowed, n
        assert all(image in allowed for image in valid), n
    print('actual assembly store prefixes', len(trace.writes), 'fresh-reset cuts', len(trace.cuts))


def assert_fresh_partial_cuts_select_only_saved_images(trace, allowed, labels):
    for label in labels:
        media = trace.cuts[label]
        with Game(ROM, ram=media) as fresh:
            fresh.gb.memory[0] = 0x0a
            invoke(fresh, 'StorageSelectCommittedImage', b'', limit=3000)
            assert not fresh.gb.register_file.F & 16, label
            bank = fresh.gb.register_file.A
            base = 0xa600 if bank == 0 else 0xa000
            assert bytes(fresh.gb.memory[bank, base:base + 6222]) in allowed, label
            assert cartridge(fresh) == media


@pytest.mark.parametrize('kind', ['normal', 'first', 'overwrite'])
def test_all_actual_store_prefixes_and_fresh_resets_across_save_phases(kind):
    first = kind == 'first'
    reset = kind != 'normal'
    with Game(ROM) as g:
        m = g.gb.memory
        records = {(0, 174): pack(raw(1), (1, 1, 42, 253, 0), 0)} if kind == 'overwrite' else {}
        old = complete_image(0xffffffff, records)
        if not first:
            for bank in (0, 1):
                install_image(g, bank, old)
            install_pc_records(g, records)
            invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        if reset:
            m[0], m[0x4000] = 0x0a, 1
            invoke(g, 'StorageInitializeWorking', b'')
            g.write('wPlayerData', bytes(2934))
            g.write('wPartySpecies', b'\xff\0\0\0\0\0\xff')
            g.write('wMonPalOverrideCount', b'\0')
        g.write('wOptions', bytes([0x30, 1, 2, 3, 4, 5, 6]))
        g.write('wOptions5', b'\x5a')
        g.write('wGGBagStash', bytes(261))
        trace = StoreTrace(g)
        invoke(g, 'StorageInitializeAuthorizedDraft' if reset else 'StorageBeginTransaction', b'', limit=2000)
        assert not g.gb.register_file.F & 16
        target = g.gb.register_file.A
        if reset:
            for operation in ('StorageCaptureWorking', 'StorageCaptureGame', 'StorageCapturePalettes'):
                invoke(g, operation, b'', a=target, limit=2000)
                assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCaptureExtras', b'', a=target, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=target, limit=3000)
        assert not g.gb.register_file.F & 16
        new = bytes(m[1, 0xa000:0xb84e])
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (old, new), empty_allowed=first)
        cuts = list(trace.cuts.items())
    for label, media in cuts:
        with Game(ROM, ram=media) as fresh:
            before = cartridge(fresh)
            fresh.gb.memory[0] = 0x0a
            invoke(fresh, 'StorageSelectCommittedImage', b'', limit=3000)
            if fresh.gb.register_file.F & 16:
                assert first, label
            else:
                bank = fresh.gb.register_file.A
                base = 0xa600 if bank == 0 else 0xa000
                assert bytes(fresh.gb.memory[bank, base:base + 6222]) in (old, new), label
            assert cartridge(fresh) == before


def test_options_only_transaction_never_resamples_other_opaque_or_game_owners():
    with Game(ROM) as g:
        old = complete_image(4)
        for bank in (0, 1):
            install_image(g, bank, old)
        g.write('wPlayerData', bytes([0x69]) * 2934)
        g.write('wGGBagStash', bytes([0x69]) * 261)
        g.write('wOptions', bytes([0x30, 1, 2, 3, 4, 5, 6]))
        g.write('wOptions5', b'\x4a')
        trace = StoreTrace(g)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        invoke(g, 'StorageCaptureOptions', b'', a=0)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=3000)
        assert not g.gb.register_file.F & 16
        expected = bytearray(old)
        expected[8:12] = (5).to_bytes(4, 'little')
        expected[0x20:0x27] = bytes([0x20, 1, 2, 3, 4, 5, 6])
        expected[0xd15:0xd17] = b'\x4a\xef'
        seal_image(expected)
        assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == expected
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (old, bytes(expected)))
        assert_fresh_partial_cuts_select_only_saved_images(trace, (old, bytes(expected)),
            ['StorageCaptureOptions.write_options', 'StorageCaptureOptions.write_options5',
             'StorageCommitDraft.commit', 'StorageMirrorVerifiedImage.write'])


def test_pokemon_mail_scope_preserves_player_map_and_independent_pokepic_owner():
    with Game(ROM) as g:
        old = complete_image(6)
        money = 0x27 + g.symbol('wMoney')[1] - g.symbol('wPlayerData')[1]
        old[money:money + 3] = b'\1\2\3'
        seal_image(old)
        for bank in (0, 1):
            install_image(g, bank, old)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        game_owner_fixture(g, count=1, daycare=0, lady=0)
        g.write('wMoney', b'\4\5\6')
        trace = StoreTrace(g)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        invoke(g, 'StorageCapturePokemonMailGroup', b'', a=0, limit=3000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=3000)
        assert not g.gb.register_file.F & 16
        new = bytes(g.gb.memory[1, 0xa000:0xb84e])
        base = g.symbol('wPlayerData')[1]
        game_start = 0x27
        seen_start = game_start + 0xdb85 - base
        reserve_end = game_start + 0xdbfc - base
        pokemon = game_start + g.symbol('wPokemonData')[1] - base
        assert new[game_start:seen_start] == old[game_start:seen_start]
        assert new[reserve_end:pokemon] == old[reserve_end:pokemon]
        assert new[reserve_end - 1] == old[reserve_end - 1]
        assert new[pokemon] == 1
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (old, new))
        assert_fresh_partial_cuts_select_only_saved_images(trace, (old, new),
            ['StorageCaptureGame.write_game', 'StorageCapturePokemonMailGroup.write',
             'StorageTransferWorkingSpans.write', 'StorageCommitDraft.commit'])


@pytest.mark.parametrize('first,second', [(0, 319), (19, 20), (255, 256), (319, 319)])
def test_working_move_swap_release_and_invalid_slot_are_bounded(first, second):
    records = {(0, 174): pack(raw(1), (1, 1, 42, 253, 0), 0),
               (1, 174): pack(raw(2), (2, 1, 42, 253, 0), 0)}
    if first == second:
        records.pop((1, 174))
    with Game(ROM) as g:
        image = complete_image(8, records)
        for box in range(16):
            image[0xe1c + 33*box:0xe1c + 33*box + 23] = bytes(23)
        for slot, (pool, entry) in zip((first, second), records):
            box, offset = divmod(slot, 20)
            image[0xe1c + 33*box + offset] = entry
            image[0xe1c + 33*box + 20 + offset//8] |= pool << (offset % 8)
        seal_image(image)
        for bank in (0, 1):
            install_image(g, bank, image)
        install_pc_records(g, records)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageBuildAllocationMap', b'', a=3, limit=2000)
        before = bytearray(g.gb.memory[1, 0xb84e:0xba5e])
        # Selector bit numbering restarts at each 20-slot box.
        def decode(data):
            result = []
            for slot in range(320):
                box, offset = divmod(slot, 20)
                result.append((data[33*box + offset], (data[33*box + 20 + offset//8] >> (offset % 8)) & 1))
            return result
        expected = decode(before)
        expected[first], expected[second] = expected[second], expected[first]
        expected[second] = (0, 0)
        trace = StoreTrace(g)
        invoke(g, 'StorageSwapWorkingSlots', b'', bc=first, de=second)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageReleaseWorkingSlot', b'', bc=second)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCheckReferences', b'', hl=0xb84e)
        assert not g.gb.register_file.F & 16
        working = bytes(g.gb.memory[1, 0xb84e:0xba5e])
        assert decode(working) == expected
        invoke(g, 'StorageSwapWorkingSlots', b'', bc=0, de=320)
        assert g.gb.register_file.F & 16
        assert bytes(g.gb.memory[1, 0xb84e:0xba5e]) == working
        assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == image
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (bytes(image),))


def full_pc_fixture(g):
    pairs = [(0, n) for n in range(1, 175)] + [(1, n) for n in range(1, 147)]
    records = {pair: pack(raw(n), ((n % 253) + 1, 1, 42, 253, 0), n % 2)
               for n, pair in enumerate(pairs)}
    image = complete_image(10, records)
    for bank in (0, 1):
        install_image(g, bank, image)
    install_pc_records(g, records)
    invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
    invoke(g, 'StorageBuildAllocationMap', b'', a=3, limit=2000)
    assert not g.gb.register_file.F & 16
    return image, records


def test_full_pc_dirty_exhaustion_forced_save_and_repeated_modifications():
    with Game(ROM) as g:
        old, records = full_pc_fixture(g)
        expected = list(records.values())
        trace = StoreTrace(g)
        for slot in range(18):
            expected[slot] = pack(raw(500 + slot), (42, 1, 42, 253, 0), 0)
            invoke(g, 'StorageCOWPutRecord', expected[slot], hl=0xd4a7, bc=slot)
            assert not g.gb.register_file.F & 16
        before = cartridge(g)
        invoke(g, 'StorageCOWPutRecord', expected[0], hl=0xd4a7, bc=18)
        assert g.gb.register_file.F & 16 and g.gb.register_file.A == 1
        assert cartridge(g) == before
        invoke(g, 'StorageBeginTransaction', b'', limit=3000)
        invoke(g, 'StorageCaptureWorking', b'', a=0, limit=2000)
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=4000)
        assert not g.gb.register_file.F & 16
        new = bytes(g.gb.memory[1, 0xa000:0xb84e])
        for slot, record in enumerate(expected):
            assert read_slot_record(g, 1, slot)[0] == record
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (bytes(old), new))
        assert_fresh_partial_cuts_select_only_saved_images(trace, (bytes(old), new),
            ['StorageCOWPutRecord.write_record', 'StorageCOWPutRecord.publish_entry',
             'StorageCOWPutRecord.publish_selector', 'StorageCommitDraft.commit'])
        # Reclaim only exclusively working records after each complete
        # handoff. Repeated changes fit without overwriting committed roots.
        for n in range(32):
            record = pack(raw(1000 + n), (43, 1, 42, 253, 0), 0)
            invoke(g, 'StorageCOWPutRecord', record, hl=0xd4a7, bc=319)
            assert not g.gb.register_file.F & 16
            invoke(g, 'StorageBuildAllocationMap', b'', a=3, limit=2000)
            assert not g.gb.register_file.F & 16
        assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == new
        assert bytes(g.gb.memory[0, 0xa600:0xbe4e]) == new


def test_fresh_reset_during_repair_restarts_from_complete_virtual_or_new_image():
    records = {(0, 174): pack(raw(1), (1, 1, 42, 253, 0), 0),
               (1, 174): pack(raw(2), (2, 1, 42, 253, 0), 0)}
    with Game(ROM) as g:
        old = complete_image(40, records)
        for bank in (0, 1):
            install_image(g, bank, old)
        install_pc_records(g, records)
        for pool in (0, 1):
            g.gb.memory[pool + 2, 0xa000 + 173*47] ^= 1
        trace = StoreTrace(g)
        invoke(g, 'StorageRepairAndRecover', b'', limit=4000)
        assert not g.gb.register_file.F & 16
        new = bytes(g.gb.memory[1, 0xa000:0xb84e])
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (bytes(old), new))
        cuts = list(trace.cuts.items())
    for label, media in cuts:
        with Game(ROM, ram=media) as fresh:
            fresh.gb.memory[0] = 0x0a
            invoke(fresh, 'StorageRepairAndRecover', b'', limit=4000)
            assert not fresh.gb.register_file.F & 16, label
            for slot, record in enumerate(records.values()):
                assert read_slot_record(fresh, 1, slot)[0] == record, label
            assert bytes(fresh.gb.memory[1, 0xa008:0xa00c]) == (41).to_bytes(4, 'little'), label


def test_real_production_factory_handle_recycling_cannot_change_new_snapshot_identity(p):
    from test_battle import call_rom_routine
    p.init()
    words = [257, 1, 256, 254, 255, 512]
    handles = [p.alloc(DOMAINS[0], word) for word in words]
    live = live_factory_party(handles)
    p.game.write('wPartyCount', live)
    call_rom_routine(p.game, 'BattleFactory_SaveTeam')
    original_table = p.game.read('wIndexInfrastructure', 803)
    with Game(ROM) as g:
        install_storage_catalog(g)
        image = complete_image(7)
        image[31] = 0
        install_image(g, 1, image)
        g.write('wPartyCount', live)
        g.write('wIndexInfrastructure', original_table)
        invoke(g, 'StorageCaptureFactorySnapshot', b'', a=1, bc=256,
               de=g.symbol('wPartyCount')[1])
        assert not g.gb.register_file.F & 16
        p.game.write('wPartyCount', bytes(428))
        p.forget_recent(DOMAINS[0])
        assert not p.call('CollectSpeciesForOwner', a=1)[2]
        assert [p.alloc(DOMAINS[0], 258 + n) for n in range(6)] == handles
        call_rom_routine(p.game, 'BattleFactory_LoadTeam')
        assert p.resolve(DOMAINS[0], handles[0]) == 258  # demonstrated legacy failure
        g.write('wIndexInfrastructure', p.game.read('wIndexInfrastructure', 803))
        invoke(g, 'StorageCheckFactorySnapshot', b'', a=1, bc=0)
        assert not g.gb.register_file.F & 16
        for n, word in enumerate(words):
            invoke(g, 'StorageReadFactoryMember', b'', a=1, bc=0, de=n)
            assert bytes(g.gb.memory[0xd4d7:0xd4d9]) == word.to_bytes(2, 'little')


@pytest.mark.parametrize('phase,code', [('precommit', 1), ('mirror', 2)])
def test_readback_failure_preserves_source_and_disables_further_pc_writes(phase, code):
    with Game(ROM) as g:
        old = complete_image(10)
        for bank in (0, 1):
            install_image(g, bank, old)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        g.gb.memory[0, 0xa620] = 0x20
        checks = []
        def corrupt(_):
            checks.append(1)
            if len(checks) == (1 if phase == 'precommit' else 2):
                target = g.gb.memory[5, 0xd547]
                base = 0xa600 if target == 0 else 0xa000
                g.gb.memory[target, base + 0x20] ^= 0x20
        g.gb.hook_register(*g.symbol('StorageCheckUncommittedEnvelope'), corrupt, None)
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=3000)
        assert g.gb.register_file.F & 16
        assert g.gb.register_file.A == code
        assert g.gb.memory[5, 0xd560] == 0
        before = cartridge(g)
        invoke(g, 'StorageCOWPutRecord', pack(raw(), (1, 1, 42, 253, 0), 0), hl=0xd4a7, bc=0)
        assert g.gb.register_file.F & 16
        assert cartridge(g) == before
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert not g.gb.register_file.F & 16
        assert g.gb.register_file.A == (1 if phase == 'precommit' else 0)
        if phase == 'precommit':
            assert bytes(g.gb.memory[1, 0xa000:0xb84e]) == old
        else:
            invoke(g, 'StorageRecoverCommitted', b'', limit=3000)
            assert not g.gb.register_file.F & 16
            assert g.gb.memory[5, 0xd560] == 0x83
            assert bytes(g.gb.memory[1, 0xa008:0xa00c]) == (11).to_bytes(4, 'little')


def test_all_six_party_and_ten_mailbox_messages_round_trip_together():
    with Game(ROM) as g:
        image = complete_image(1)
        image[31], image[0x102c + 288] = 0, 10
        install_image(g, 1, image)
        expected = []
        for slot in range(16):
            source = bytearray([0x80 + slot]) * 47
            source[32], source[40], source[45], source[46] = 0x50, 0x50, slot + 1, 0x9e
            g.gb.memory[1, 0xd000:0xd02f] = source
            invoke(g, 'StorageCaptureMailMessage', b'', a=1, bc=slot, de=0xd000)
            assert not g.gb.register_file.F & 16
            expected.append(bytes(source))
        invoke(g, 'StorageCommitDraft', b'', a=1, limit=3000)
        assert not g.gb.register_file.F & 16
        for slot, source in enumerate(expected):
            g.gb.memory[1, 0xd000:0xd02f] = bytes(47)
            invoke(g, 'StorageLoadMailMessage', b'', a=1, bc=slot, de=0xd000)
            assert not g.gb.register_file.F & 16
            assert bytes(g.gb.memory[1, 0xd000:0xd02f]) == source


@pytest.mark.parametrize('operation', ['StorageLoadSelectedStatic', 'StorageTestSaveFrozenAll',
                                      'StorageRestoreWorking', 'StorageTestForcedOptions',
                                      'StorageRepairAndRecover'])
def test_complete_operations_remain_interruptible_and_inside_existing_memory(operation):
    with Game(ROM) as g:
        image, records = full_pc_fixture(g)
        m = g.gb.memory
        # Populate live saved-player/opaque owners for the full capture path.
        invoke(g, 'StorageLoadGame', b'', a=1, limit=2000)
        g.write('wOptions', bytes(7))
        g.write('wOptions5', b'\0')
        g.write('wGGBagStash', bytes(261))
        m[5, 0xd000:0xe000] = bytes([0x96])*4096
        g.write('wMonPalOverrideCount', b'\0')
        # Validation/loading do not initialize or allocate from handle tables.
        g.write('wIndexInfrastructure', bytes([0x69])*803)
        before_table = g.read('wIndexInfrastructure', 803)
        m[2, 0xd1d0:0xd1d2], m[2, 0xd1fe:0xd200] = b'\x69\x96', b'\x96\x69'
        tails = [(0, 0xbffa, 6), (1, 0xbf9c, 100), (2, 0xbff2, 14), (3, 0xbff2, 14)]
        for bank, address, length in tails:
            for i in range(length):
                m[bank, address + i] = 0x69
        if operation == 'StorageRepairAndRecover':
            for pool, entry in [(0, 174), (1, 146)]:
                m[pool + 2, 0xa000 + 47*(entry - 1)] ^= 1
        g.write('wFrameCounter', bytes(2))
        late = g.symbol('hDelayFrameLY')[1]
        m[late] = 0
        m[0xc000:0xc0fd] = bytes([0xa5])*253
        start = g.gb._cycles()
        frames = invoke(g, operation, b'', a=1, limit=20000, ie=1)
        cycles = g.gb._cycles() - start
        assert not g.gb.register_file.F & 16
        interrupts = int.from_bytes(g.read('wFrameCounter', 2), 'little')
        assert frames - 3 <= interrupts <= frames + 1
        assert m[late] == 0
        depth = 255 - next(i for i, value in enumerate(m[0xc000:0xc0ff]) if value != 0xa5)
        assert depth < 128
        assert bytes(m[0xc000:0xc020]) == bytes([0xa5])*32
        assert g.read('wIndexInfrastructure', 803) == before_table
        observed = bytes(m[5, 0xd000:0xdfff]) + bytes([m[5, 0xdfff]])
        changed = {i + 0xd000 for i, value in enumerate(observed) if value != 0x96}
        allowed = set(range(0xd4a7, 0xd561)) | {g.symbol('wMonPalOverrideCount')[1]}
        if operation == 'StorageLoadSelectedStatic':
            allowed |= set(range(0xd463, 0xd4a3)) | set(range(0xd561, 0xd6a1))
        assert changed <= allowed
        assert bytes(m[2, 0xd1d0:0xd1d2]) == b'\x69\x96'
        assert bytes(m[2, 0xd1fe:0xd200]) == b'\x96\x69'
        for bank, address, length in tails:
            assert all(m[bank, address + i] == 0x69 for i in range(length))
        assert bytes(m[0xa000:0xa004]) == b'JF16'  # declared image-A return selection
        print('complete operation', operation, frames, 'frames', cycles, 'cycles',
              depth, 'stack bytes', interrupts, 'VBlanks on LY144')


def test_isolated_fast_checksum_matches_frozen_oracle_for_all_static_species():
    with Game(ROM) as g:
        for n in range(1, 254):
            ids = (n, (n*17) & 4095, 4095, 0, 253)
            original = raw(n)
            expected = pack(original, ids, n % 2)
            invoke(g, 'PackedPC_Encode', staging(original, ids, n % 2))
            assert not g.gb.register_file.F & 16
            assert bytes(g.gb.memory[0xd600:0xd62f]) == expected
            invoke(g, 'PackedPC_Decode', expected)
            assert not g.gb.register_file.F & 16
            assert bytes(g.gb.memory[0xd62f:0xd639]) == b''.join(i.to_bytes(2, 'little') for i in ids)


def test_hall_inductions_preserve_first_latest_and_bound_display_requests():
    with Game(ROM) as g:
        for bank in (0, 1):
            install_image(g, bank, complete_image(10))
        for win in (1, 2, 3, 200):
            source = bytearray(104)
            source[0], source[1], source[18] = win, win % 253 + 1, 255
            source[2:18] = bytes(range(16))
            g.gb.memory[1, 0xd000:0xd068] = source
            invoke(g, 'StorageBeginTransaction', b'', limit=2000)
            target = g.gb.register_file.A
            invoke(g, 'StorageStageHallInduction', b'', a=target, de=0xd000)
            assert not g.gb.register_file.F & 16
            invoke(g, 'StorageCommitDraft', b'', a=target, limit=3000)
            assert not g.gb.register_file.F & 16
            assert g.gb.memory[1, 0xb6a5] == win
            assert g.gb.memory[1, 0xb713] == (0 if win == 1 else 1)
        sentinel = bytes([0x69])*104
        g.gb.memory[1, 0xd000:0xd068] = sentinel
        invoke(g, 'StorageLoadHallTeam', b'', a=1, bc=2, de=0xd000)
        assert g.gb.register_file.F & 16
        assert bytes(g.gb.memory[1, 0xd000:0xd068]) == sentinel


def test_reward_and_gauntlet_inventory_commit_as_one_group_without_rental_party_drift():
    with Game(ROM) as g:
        old = complete_image(10)
        for bank in (0, 1):
            install_image(g, bank, old)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        # Distinct current bag and original stash; no item widening occurs.
        bag_start, bag_end = g.symbol('wTMsHMs')[1], g.symbol('wNumPCItems')[1]
        bag = bytes((i*7) & 255 for i in range(bag_end - bag_start))
        g.gb.memory[1, bag_start:bag_end] = bag
        stash = bytes([99]) + bytes((i*11) & 255 for i in range(260))
        g.write('wGGBagStash', stash)
        g.write('wBattlePoints', b'\x55')
        g.write('wPartyCount', live_factory_party(list(range(1, 7))))
        g.gb.memory[1, 0xbf17] = 4  # durable received-reward/challenge state
        trace = StoreTrace(g)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        target = g.gb.register_file.A
        invoke(g, 'StorageCaptureTowerRewardGroup', b'', a=target, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=target, limit=3000)
        assert not g.gb.register_file.F & 16
        new = bytes(g.gb.memory[1, 0xa000:0xb84e])
        game = 0x27 - g.symbol('wPlayerData')[1]
        assert new[game + bag_start:game + bag_end] == bag
        assert new[0xd17:0xe1c] == stash
        assert new[game + g.symbol('wBattlePoints')[1]] == 0x55
        assert new[0x1691] == 4
        assert new[game + g.symbol('wPartyCount')[1]] == 0
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (bytes(old), new))


def test_empty_mail_ignores_stale_unmapped_identity_and_clears_complete_record():
    with Game(ROM) as g:
        install_image(g, 1, bytearray(6222))
        source = bytearray([255])*47
        source[46] = 0
        g.gb.memory[1, 0xd000:0xd02f] = source
        g.write('wIndexInfrastructure', bytes(803))
        invoke(g, 'StorageCaptureMailMessage', b'', a=1, bc=256, de=0xd000)
        assert not g.gb.register_file.F & 16
        assert bytes(g.gb.memory[1, 0xb02c:0xb05c]) == bytes(48)


def test_naturally_exhausted_union_recovers_capacity_after_mirroring_newer_source():
    with Game(ROM) as g:
        pairs = [(p, n) for p in (0, 1) for n in range(1, 175)]
        all_records = {pair: pack(raw(i), (i % 253 + 1, 1, 42, 253, 0), 0)
                       for i, pair in enumerate(pairs)}
        newer = dict(list(all_records.items())[:320])
        older = dict(list(all_records.items())[28:])
        install_image(g, 1, complete_image(20, newer))
        install_image(g, 0, complete_image(19, older))
        install_pc_records(g, all_records)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageBuildAllocationMap', b'', a=3, limit=2000)
        assert not g.gb.register_file.F & 16
        before = cartridge(g)
        record = pack(raw(500), (42, 1, 42, 253, 0), 0)
        invoke(g, 'StorageCOWPutRecord', record, hl=0xd4a7, bc=0)
        assert g.gb.register_file.F & 16
        assert cartridge(g) == before
        invoke(g, 'StorageRecoverCommitted', b'', limit=3000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCOWPutRecord', record, hl=0xd4a7, bc=0)
        assert not g.gb.register_file.F & 16
        assert bytes(g.gb.memory[1, 0xa008:0xa00c]) == (20).to_bytes(4, 'little')


def test_completed_factory_exchange_group_and_offer_latency_with_interrupts():
    with Game(ROM) as g:
        full_pc_fixture(g)
        image = bytearray(g.gb.memory[1, 0xa000:0xb84e])
        image[31] = 0
        install_image(g, 1, image)
        for kind, ids in [(0, list(range(1, 7))), (1, list(range(7, 13)))]:
            g.write('wPartyCount', live_factory_party(ids))
            invoke(g, 'StorageCaptureFactorySnapshot', b'', a=1, bc=kind,
                   de=g.symbol('wPartyCount')[1])
            assert not g.gb.register_file.F & 16
        g.gb.memory[1, 0xb685:0xb691] = bytes([0xbf, 0, 6, 0, 0, 255, 255, 255, 255, 0, 0, 255])
        invoke(g, 'StorageCommitDraft', b'', a=1, limit=3000)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        old = bytes(g.gb.memory[1, 0xa000:0xb84e])
        m = g.gb.memory
        # Exact completed incoming records, OTs and nicknames; offers stay
        # frozen as in the production exchange path. Saved player is intact.
        for outgoing, incoming in [(0, 1), (5, 4)]:
            m[0, 0xbe4e + 1 + outgoing] = m[1, 0xbd5f + 1 + incoming]
            for offset, length in [(8, 48), (296, 11), (362, 11)]:
                dst = 0xbe4e + offset + length*outgoing
                src = 0xbd5f + offset + length*incoming
                m[0, dst:dst + length] = m[1, src:src + length]
        expected = bytes(m[0, 0xbe4e:0xbffa])
        m[1, 0xbf0b:0xbf17] = bytes([0xbf, 3, 6, 0, 0, 255, 255, 255, 255, 1, 0, 255])
        g.write('wFrameCounter', bytes(2))
        late = g.symbol('hDelayFrameLY')[1]
        m[late] = 0
        start = g.gb._cycles()
        frames = invoke(g, 'StorageTestCommitFacility', b'', limit=4000, ie=1)
        cycles = g.gb._cycles() - start
        assert not g.gb.register_file.F & 16
        assert m[late] == 0
        assert frames - 3 <= int.from_bytes(g.read('wFrameCounter', 2), 'little') <= frames + 1
        assert bytes(m[1, 0xb32d:0xb4d9]) == expected
        assert bytes(m[1, 0xa027:0xab9d]) == old[0x27:0xb9d]
        leaf = invoke(g, 'StorageReadFactoryMember', b'', a=1, bc=0, de=5, ie=1)
        assert not g.gb.register_file.F & 16
        assert bytes(m[0xd4d7:0xd4d9]) == (11).to_bytes(2, 'little')
        print('facility group', frames, 'frames', cycles, 'cycles; offer read', leaf, 'frame')


@pytest.mark.parametrize('before,after', [(0, 16), (16, 0)])
def test_clock_mode_switch_commits_staged_rollover_and_status_without_resampling_prng(before, after):
    with Game(ROM) as g:
        old = complete_image(10)
        old[0xd15:0xd17] = bytes([before, before ^ 0xa5])
        old[0xb9d:0xba1] = b'\x01\x23\x45\x67'
        old[0x17ea:0x17f0] = bytes([0x22, 0, 255, 23, 59, 59])
        seal_image(old)
        for bank in (0, 1):
            install_image(g, bank, old)
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        g.write('wOptions5', bytes([after]))
        clock = bytes([1, 0, 0, 0, 0])
        address = g.symbol('hRTCDayHi')[1]
        g.gb.memory[address:address + 5] = clock
        rng = g.symbol('hRandomState')[1]
        g.gb.memory[rng:rng + 4] = bytes([0x69])*4
        g.gb.memory[1, 0xbf94] = 0x44
        trace = StoreTrace(g)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        invoke(g, 'StorageCaptureOptions', b'', a=0, limit=2000)
        assert not g.gb.register_file.F & 16
        invoke(g, 'StorageCommitDraft', b'', a=0, limit=3000)
        assert not g.gb.register_file.F & 16
        new = bytes(g.gb.memory[1, 0xa000:0xb84e])
        assert new[0x17ea:0x17f0] == bytes([0x44]) + clock
        assert new[0xd15:0xd17] == bytes([after, after ^ 0xa5])
        assert new[0xb9d:0xba1] == old[0xb9d:0xba1]
        trace.verify_coverage()
        assert_every_prefix_exposes_complete_images(trace, (bytes(old), new))
        assert_fresh_partial_cuts_select_only_saved_images(trace, (bytes(old), new),
            ['StorageCaptureClock.write_status', 'StorageCommitDraft.commit'])


@pytest.mark.parametrize('compatible', [0, 1])
def test_authorized_new_game_preserves_compatible_source_beside_unsupported_peer(compatible):
    with Game(ROM) as g:
        old = complete_image(50)
        # Existing first/latest data must be reset in the new game target.
        old[0x16a5] = 3
        old[0x16a6:0x16b8] = b'\1\0' + bytes(16)
        old[0x1712] = 1
        old[0x1713] = 1
        old[0x1714:0x1726] = b'\2\0' + bytes(16)
        old[0x1780] = 1
        seal_image(old)
        future = complete_image(51)
        future[4] = 2
        seal_image(future)
        install_image(g, compatible, old)
        install_image(g, compatible ^ 1, future)
        trace = StoreTrace(g)
        invoke(g, 'StorageInitializeAuthorizedDraft', b'', limit=3000)
        assert not g.gb.register_file.F & 16
        target = g.gb.register_file.A
        assert target == compatible ^ 1
        source_base = 0xa600 if compatible == 0 else 0xa000
        target_base = 0xa600 if target == 0 else 0xa000
        assert bytes(g.gb.memory[compatible, source_base:source_base + 6222]) == old
        assert bytes(g.gb.memory[target, target_base + 8:target_base + 12]) == (50).to_bytes(4, 'little')
        assert bytes(g.gb.memory[target, target_base + 0x16a5:target_base + 0x1781]) == bytes(220)
        trace.verify_coverage()
        # After explicit overwrite invalidation, every recognized source cut
        # still has the complete compatible old image. The initial unsupported
        # peer remains protected until that explicit authorization executes.
        assert_fresh_partial_cuts_select_only_saved_images(trace, (bytes(old),),
            ['StorageInitializeAuthorizedDraft.write', 'StorageInitializeAuthorizedDraft.write_prefix',
             'StorageInitializeAuthorizedDraft.write_generation'])


@pytest.mark.parametrize('latest,first', [(1, 1), (2, 0), (201, 1)])
def test_hall_policy_and_actual_200_win_cap_are_checked_before_publication(latest, first):
    with Game(ROM) as g:
        image = complete_image(1)
        for offset, win in [(0x16a5, latest), (0x1713, first)]:
            if win:
                image[offset] = win
                image[offset + 1:offset + 19] = b'\1\0' + bytes(16)
                image[offset + 109] = 1
        seal_image(image)
        install_image(g, 1, image)
        invoke(g, 'StorageCheckImage', b'', a=1, limit=2000)
        assert g.gb.register_file.F & 16


# ---- M8a-2 adversarial tests for scan/envelope reuse and validation ----

def test_m8a2_identical_mirror_fast_path_rejects_corrupt_pc_record():
    """Byte-for-byte identical A and B mirrors with a corrupt referenced PC record
    must still be rejected (code 6), never admitted by envelope equality alone."""
    with Game(ROM) as g:
        records = {(0, 1): pack(raw(1), (1, 1, 2, 3, 0), 0),
                   (1, 1): pack(raw(2), (4, 5, 6, 7, 0), 0)}
        img = complete_image(7, records)
        for bank in (0, 1):
            install_image(g, bank, img)
        install_pc_records(g, records)
        # Corrupt 1 byte of the referenced pool-0 record in SRAM bank 2
        g.gb.memory[2, 0xa000] ^= 0x01
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert g.gb.register_file.F & 16
        assert g.gb.register_file.A == 6


def test_m8a2_generation_ordered_selection_falls_back_when_newer_pc_payload_corrupt():
    """When A (gen N+1) and B (gen N) both have valid envelopes but A references a
    corrupt PC record while B references a healthy one, selection must fall back to B."""
    with Game(ROM) as g:
        rec_b = {(0, 1): pack(raw(1), (1, 1, 2, 3, 0), 0)}
        rec_a = {(0, 2): pack(raw(2), (4, 5, 6, 7, 0), 0)}
        img_b = complete_image(10, rec_b)
        img_a = complete_image(11, rec_a)
        install_image(g, 0, img_b)
        install_image(g, 1, img_a)
        install_pc_records(g, {**rec_b, **rec_a})
        # Corrupt slot 2 (referenced only by A), leaving slot 1 (referenced by B) intact
        g.gb.memory[2, 0xa000 + 47] ^= 0x40
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert not (g.gb.register_file.F & 16)
        assert g.gb.register_file.A == 0  # fell back to older healthy B


def test_m8a2_equal_generation_mismatch_distinguishes_ambiguous_vs_single_valid():
    """Equal-generation A and B with differing bytes: two valid payloads return
    ambiguous (2), while one corrupt payload selects the healthy peer."""
    with Game(ROM) as g:
        rec_b = {(0, 1): pack(raw(1), (1, 1, 2, 3, 0), 0)}
        rec_a = {(0, 2): pack(raw(2), (4, 5, 6, 7, 0), 0)}
        install_image(g, 0, complete_image(20, rec_b))
        install_image(g, 1, complete_image(20, rec_a))
        install_pc_records(g, {**rec_b, **rec_a})
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert (g.gb.register_file.F & 16) and g.gb.register_file.A == 2
        # Corrupt A's referenced record -> B is now the sole valid image
        g.gb.memory[2, 0xa000 + 47] ^= 0x04
        invoke(g, 'StorageSelectCommittedImage', b'', limit=2000)
        assert not (g.gb.register_file.F & 16) and g.gb.register_file.A == 0


def test_m8a2_per_pool_reuse_rescans_modified_pool_and_skips_unchanged_pool():
    """Modifying only pool 0 in a transaction must rescan pool 0 (and reject if the
    new pool-0 record is corrupt) while skipping pool 1."""
    with Game(ROM) as g:
        rec_p0_old = pack(raw(1), (1, 1, 2, 3, 0), 0)
        rec_p0_new = pack(raw(3), (7, 8, 9, 10, 0), 0)
        rec_p1 = pack(raw(2), (4, 5, 6, 7, 0), 0)
        initial = {(0, 1): rec_p0_old, (1, 1): rec_p1}
        img = complete_image(30, initial)
        for bank in (0, 1):
            install_image(g, bank, img)
        install_pc_records(g, {**initial, (0, 2): rec_p0_new})
        invoke(g, 'StorageRestoreWorking', b'', a=1, limit=2000)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        assert not (g.gb.register_file.F & 16)
        draft = g.gb.register_file.A
        assert draft == 0
        # Update draft's box 1 slot 1 (pool 0, offset 0) to point to physical slot 2
        g.gb.memory[draft, 0xa600 + 0xe1c + 0] = 2
        scanned_pools = []
        g.gb.hook_register(
            *g.symbol('StorageScanPool'),
            lambda _: scanned_pools.append(g.gb.register_file.E),
            None,
        )
        invoke(g, 'StorageCommitDraft', b'', a=draft, limit=3000)
        assert not (g.gb.register_file.F & 16)
        assert scanned_pools == [0]  # only modified pool 0 was rescanned; pool 1 reused
        # Token cleared after commit
        assert g.gb.memory[5, 0xd553] == 0
        # Verify committed image A and B both pass full independent StorageCheckImage
        for bank in (0, 1):
            invoke(g, 'StorageCheckImage', b'', a=bank, limit=2000)
            assert not (g.gb.register_file.F & 16)


def test_m8a2_per_pool_reuse_rejects_corrupt_new_record_in_modified_pool():
    """A corrupted new record referenced by a modified pool must fail commit cleanly."""
    with Game(ROM) as g:
        rec_p0_old = pack(raw(1), (1, 1, 2, 3, 0), 0)
        rec_p0_bad = bytearray(pack(raw(3), (7, 8, 9, 10, 0), 0))
        rec_p0_bad[10] ^= 0x80  # break PackedPC_Checksum
        rec_p1 = pack(raw(2), (4, 5, 6, 7, 0), 0)
        initial = {(0, 1): rec_p0_old, (1, 1): rec_p1}
        img = complete_image(40, initial)
        for bank in (0, 1):
            install_image(g, bank, img)
        install_pc_records(g, {**initial, (0, 2): bytes(rec_p0_bad)})
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        draft = g.gb.register_file.A
        g.gb.memory[draft, 0xa600 + 0xe1c + 0] = 2
        invoke(g, 'StorageCommitDraft', b'', a=draft, limit=3000)
        assert (g.gb.register_file.F & 16) and g.gb.register_file.A == 1
        assert g.gb.memory[5, 0xd553] == 0


def test_m8a2_tampered_draft_pool_crc_or_parity_forces_rescan():
    """Even when STORAGE_TX_PC_VALID is active and the PC directory is unchanged,
    tampering with the draft's stored pool CRC or parity forces a rescan and repairs it."""
    with Game(ROM) as g:
        records = {(0, 1): pack(raw(1), (1, 1, 2, 3, 0), 0),
                   (1, 1): pack(raw(2), (4, 5, 6, 7, 0), 0)}
        img = complete_image(50, records)
        for bank in (0, 1):
            install_image(g, bank, img)
        install_pc_records(g, records)
        invoke(g, 'StorageBeginTransaction', b'', limit=2000)
        draft = g.gb.register_file.A
        # Tamper with draft's pool-0 CRC ($14) and pool-1 parity ($181f)
        g.gb.memory[draft, 0xa600 + 0x14] ^= 0xff
        g.gb.memory[draft, 0xa600 + 0x17f0 + 47] ^= 0xff
        scanned_pools = []
        g.gb.hook_register(
            *g.symbol('StorageScanPool'),
            lambda _: scanned_pools.append(g.gb.register_file.E),
            None,
        )
        invoke(g, 'StorageCommitDraft', b'', a=draft, limit=3000)
        assert not (g.gb.register_file.F & 16)
        assert scanned_pools == [0, 1]  # both tampered pools forced a rescan
        for bank in (0, 1):
            invoke(g, 'StorageCheckImage', b'', a=bank, limit=2000)
            assert not (g.gb.register_file.F & 16)
