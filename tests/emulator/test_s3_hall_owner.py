"""Hall first/latest serialization on the split Core, using real owner code."""
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import read_sram, read_wram5, write_wram5
from test_s2e_domains_2pc import clear_all_sram
from test_s3_game_owner import ROM, call
from test_storage_images import install_storage_catalog, set_species_bindings


def display(win, count):
    source = bytearray(104)
    source[0] = win
    for member in range(count):
        source[1 + 17 * member:18 + 17 * member] = bytes([member + 1]) + bytes(range(member + 1, member + 17))
    source[1 + 17 * count] = 255
    return source


def encoded(source, words, count):
    return (source[:1] + b"".join(words[n].to_bytes(2, "little") + source[2 + 17 * n:18 + 17 * n]
                                  for n in range(count)) + bytes(18 * (6 - count)) + bytes([count]))


def setup(g, mode=0, extra=0):
    clear_all_sram(g)
    call(g, "StorageV2_InitBoxes")
    call(g, "StorageV2_CommitD3")
    if extra:
        call(g, "StorageV2_CommitD3")
    install_storage_catalog(g)
    words = [1, 257, 256, 512, 511, 254] if mode else list(range(1, 7))
    set_species_bindings(g, words)
    return words


def selected(g):
    return "sV2CoreImageB" if read_wram5(g, 0xD55D, 1)[0] & 0x80 else "sV2CoreImageA"


@pytest.mark.parametrize("mode", [0, 1])
@pytest.mark.parametrize("team,count,win", [(0, 1, 1), (1, 6, 1), (0, 6, 200)])
@pytest.mark.parametrize("extra", [0, 1])
def test_s3_hall_team_wire_and_static_display_boundary(mode, team, count, win, extra):
    with Game(ROM) as g:
        words = setup(g, mode, extra)
        source = display(win, count)
        g.write("wOTPartyMons", source)
        write_wram5(g, 0xD603, bytes([team, mode]))
        _, capture = g.symbol("StorageV2_TestHallCapture")
        c, a, *_ = call(g, "StorageV2_CommitD3Captured", hl=capture)
        assert not c, a
        name = selected(g)
        bank, base = g.symbol(name)
        hall = g.symbol(name + "Hall")[1]
        assert read_sram(g, bank, hall + 110 * team, 110) == encoded(source, words, count)
        body = read_sram(g, bank, base + 32, 5349)
        assert int.from_bytes(read_sram(g, bank, base + 16, 4), "little") == zlib.crc32(body)
        assert g.read("wOTPartyMons", 104) == source
        g.gb.memory[0xFF70] = 1
        g.gb.memory[0xD000:0xD068] = bytes([0x69]) * 104
        g.gb.memory[0xFF70] = 5
        refused = call(g, "StorageLoadHallTeam", a=bank, bc=team, de=0xD000)[0]
        assert refused == bool(mode and count > 1)
        g.gb.memory[0xFF70] = 1
        assert bytes(g.gb.memory[0xD000:0xD068]) == (bytes([0x69]) * 104 if refused else source)


@pytest.mark.parametrize("mode", [0, 1])
def test_s3_hall_inductions_keep_first_and_latest_and_reject_201(mode):
    with Game(ROM) as g:
        words = setup(g, mode)
        first = encoded(display(1, 6), words, 6)
        write_wram5(g, 0xD604, bytes([mode]))
        _, capture = g.symbol("StorageV2_TestHallInduction")
        for win in (1, 2, 3, 200):
            g.write("wOTPartyMons", display(win, 6))
            assert not call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
            name = selected(g)
            bank, base = g.symbol(name)
            hall = g.symbol(name + "Hall")[1]
            assert read_sram(g, bank, hall, 110) == encoded(display(win, 6), words, 6)
            assert read_sram(g, bank, hall + 110, 110) == (bytes(110) if win == 1 else first)
            assert not call(g, "StorageCheckHall", a=bank)[0]
        name = selected(g)
        original = read_sram(g, *g.symbol(name), 5381)
        g.write("wOTPartyMons", display(201, 6))
        assert call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        assert read_sram(g, *g.symbol(name), 5381) == original


def test_s3_late_corruption_of_inherited_hall_cannot_be_legitimised_by_relocation():
    with Game(ROM) as g:
        setup(g)
        write_wram5(g, 0xD604, b"\0")
        _, capture = g.symbol("StorageV2_TestHallInduction")
        g.write("wOTPartyMons", display(1, 6))
        assert not call(g, "StorageV2_CommitD3Captured", hl=capture)[0]
        name = selected(g)
        original = read_sram(g, *g.symbol(name), 5381)
        g.write("wOTPartyMons", display(2, 6))
        bank, pc = g.symbol("StorageV2_CopyHallDraftSpan")
        hits = []
        def corrupt(_):
            # Mutate opaque data, retaining valid species/count semantics.
            source = g.gb.register_file.HL
            g.gb.memory[source + 5] ^= 1
            hits.append(source)
        g.gb.hook_register(bank, pc, corrupt, None)
        try:
            c, a, *_ = call(g, "StorageV2_CommitD3Captured", hl=capture)
        finally:
            g.gb.hook_deregister(bank, pc)
        assert len(hits) == 1 and c and a == 4
        assert read_sram(g, *g.symbol(name), 5381) == original
