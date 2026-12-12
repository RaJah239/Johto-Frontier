"""Real split D1 options/clock adapter; synthetic SRAM only, no game UI."""
import zlib

import pytest

from harness import Game
from test_s2c_alloc_cow import (V2_STAGE, make_test_mon, read_sram, write_sram,
                              read_wram5, write_wram5)
from test_s2e_domains_2pc import clear_all_sram, snapshot_all_sram
from test_s3_game_owner import ROM, call


OLD = bytes([0x21, 2, 3, 4, 5, 6, 7, 3, 3 ^ 0xA5, 0x20, 11, 12, 13, 14, 15, 0x9A])
NEW = bytes([0xF5, 8, 9, 10, 11, 12, 13])
CLOCK = bytes([0x40, 21, 22, 23, 24, 25])


def seed(g, body=OLD):
    write_wram5(g, 0xD600, body)
    assert not call(g, "StorageV2_CommitD1", hl=0xD600)[0]


def live(g, option5=3):
    g.write("wOptions", NEW)
    g.write("wOptions5", bytes([option5]))
    write_sram(g, *g.symbol("sV2StorageRTC"), CLOCK)
    clock = g.symbol("hRTCDayHi")[1]
    g.gb.memory[clock:clock + 5] = CLOCK[1:]


def rewrite(g, name, edit):
    raw = bytearray(read_sram(g, *g.symbol(name), 32))
    edit(raw)
    raw[10:14] = zlib.crc32(raw[:10] + raw[16:]).to_bytes(4, "little")
    write_sram(g, *g.symbol(name), raw)


@pytest.mark.parametrize("previous", [0, 1, 2])
@pytest.mark.parametrize("force,toggle", [(0, False), (0, True), (1, False)])
def test_options_clock_capture_preserves_scope_and_frozen_sources(previous, force, toggle):
    with Game(ROM) as g:
        clear_all_sram(g)
        call(g, "StorageV2_InitBoxes")
        call(g, "StorageV2_CommitD3")
        call(g, "StorageV2_WriteBoxSlot", bc=0x1214, hl=V2_STAGE, data=make_test_mon(512))
        for _ in range(previous):
            seed(g)
        live(g, 3 ^ (16 if toggle else 0))
        before = snapshot_all_sram(g)
        witness = read_wram5(g, g.symbol("wStorageSessionGen")[1], 8)
        selectors = read_wram5(g, 0xD55C, 2)
        status = read_wram5(g, 0xD560, 1)
        # Deliberately forget D1 selection: this entry must admit it itself.
        write_wram5(g, 0xD55B, b"\0")
        assert not call(g, "StorageV2_SaveOptions", a=force)[0]
        name = "sV2OptImageB" if previous == 1 else "sV2OptImageA"
        raw = read_sram(g, *g.symbol(name), 32)
        expected = bytearray(OLD if previous else bytes(16))
        expected[:7] = bytes([NEW[0] & ~16]) + NEW[1:]
        expected[7:9] = bytes([3 ^ (16 if toggle else 0), (3 ^ (16 if toggle else 0)) ^ 0xA5])
        if not previous or force or toggle:
            expected[9:15] = CLOCK
        assert raw[16:] == expected
        assert int.from_bytes(raw[10:14], "little") == zlib.crc32(raw[:10] + raw[16:])
        after = snapshot_all_sram(g)
        # Only the two options images may change; unsaved W and all other domains survive.
        start = g.symbol("sV2OptImageA")[1] - 0xA000
        after[0] = after[0][:start] + before[0][start:start + 64] + after[0][start + 64:]
        assert after == before
        assert read_wram5(g, g.symbol("wStorageSessionGen")[1], 8) == witness
        assert read_wram5(g, 0xD55C, 2) == selectors
        assert read_wram5(g, 0xD560, 1) == status
        assert g.read("wOptions", 7) == NEW
        assert g.read("wOptions5", 1) == bytes([expected[7]])
        assert not call(g, "StorageV2_CommitD3")[0]


@pytest.mark.parametrize("clock", [False, True])
def test_options_preview_and_clock_restore_have_distinct_publication(clock):
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        live(g, 0x15)
        name = "StorageV2_LoadOptionsClock" if clock else "StorageV2_LoadOptions"
        assert not call(g, name)[0]
        assert g.read("wOptions", 7) == OLD[:7]
        assert g.read("wOptions5", 1) == OLD[7:8]
        expected_clock = bytes([OLD[9] | (CLOCK[0] & 0xE0)]) + OLD[10:15] if clock else CLOCK
        assert read_sram(g, *g.symbol("sV2StorageRTC"), 6) == expected_clock


@pytest.mark.parametrize("damage", ["crc", "scroll", "options5"])
def test_options_falls_back_from_newest_invalid_envelope_or_semantics(damage):
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        newer = bytearray(OLD)
        newer[1] = 0x99
        seed(g, newer)
        if damage == "crc":
            bank, base = g.symbol("sV2OptImageB")
            write_sram(g, bank, base + 17, b"\x77")
        else:
            rewrite(g, "sV2OptImageB", lambda raw: raw.__setitem__(16 if damage == "scroll" else 24,
                     raw[16] | 16 if damage == "scroll" else 0))
        live(g)
        assert not call(g, "StorageV2_LoadOptions")[0]
        assert g.read("wOptions", 7) == OLD[:7]
        assert read_wram5(g, 0xD55B, 1) == b"\1"


@pytest.mark.parametrize("ga,gb,expected", [(0xFFFFFFFF, 0, 0x83), (0, 0xFFFFFFFF, 3), (7, 7, 3)])
def test_options_admission_generation_rollover_and_equality(ga, gb, expected):
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        seed(g)
        for name, generation in (("sV2OptImageA", ga), ("sV2OptImageB", gb)):
            rewrite(g, name, lambda raw, gen=generation: raw.__setitem__(slice(6, 10), gen.to_bytes(4, "little")))
        assert not call(g, "StorageV2_AdmitOptions")[0]
        assert read_wram5(g, 0xD55B, 1) == bytes([expected])


@pytest.mark.parametrize("name", ["StorageV2_SaveOptions", "StorageV2_LoadOptions", "StorageV2_LoadOptionsClock"])
@pytest.mark.parametrize("core,signature,error", [("sV2CoreImageA", b"JF16", 7),
                                                 ("sV2CoreImageB", b"JF16", 7),
                                                 ("sV2CoreImageA", b"JF2C\2\1\5\x15", 10),
                                                 ("sV2CoreImageB", b"JF2C\3\0\5\x15", 10)])
def test_options_entries_refuse_incompatible_core_without_any_sram_or_live_write(name, core, signature, error):
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        live(g)
        write_sram(g, *g.symbol(core), signature)
        before = snapshot_all_sram(g)
        c, a, *_ = call(g, name)
        assert c and a == error
        assert snapshot_all_sram(g) == before
        assert g.read("wOptions", 7) == NEW
        assert g.read("wOptions5", 1) == b"\3"


def test_options_missing_domain_does_not_publish_live_bytes():
    with Game(ROM) as g:
        clear_all_sram(g)
        live(g)
        before = snapshot_all_sram(g)
        c, a, *_ = call(g, "StorageV2_LoadOptionsClock")
        assert c and a == 9
        assert snapshot_all_sram(g) == before
        assert g.read("wOptions", 7) == NEW


def test_options_clock_destination_fault_precedes_option_publication():
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        live(g)
        bank, pc = g.symbol("StorageV2_LoadOptionsClock.rtc")
        assert bytes(g.gb.memory[bank, pc:pc + 3]) == b"\x1A\x77\xBE"
        hits = []
        def corrupt(_):
            if not hits:
                g.gb.memory[g.gb.register_file.HL] ^= 1
                hits.append(True)
        g.gb.hook_register(bank, pc + 2, corrupt, None)
        try:
            c, a, *_ = call(g, "StorageV2_LoadOptionsClock")
        finally:
            g.gb.hook_deregister(bank, pc + 2)
        assert hits and c and a == 4
        assert g.read("wOptions", 7) == NEW
        assert g.read("wOptions5", 1) == b"\3"
        assert read_sram(g, *g.symbol("sV2OptImageA"), 32)[16:] == OLD


@pytest.mark.parametrize("offset", [0, 16, 31])
def test_options_draft_write_fault_is_returned_without_losing_prior_options(offset):
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        live(g)
        original = read_sram(g, *g.symbol("sV2OptImageA"), 32)
        target = g.symbol("sV2OptImageB")[1]
        bank, pc = g.symbol("StorageV2_WriteCheckedHLI")
        hits = []
        def corrupt(_):
            if g.gb.register_file.HL == target + offset:
                g.gb.memory[target + offset] ^= 1
                hits.append(True)
        g.gb.hook_register(bank, pc + 1, corrupt, None)
        try:
            c, a, *_ = call(g, "StorageV2_SaveOptions")
        finally:
            g.gb.hook_deregister(bank, pc + 1)
        assert hits and c and a == 4
        assert read_sram(g, *g.symbol("sV2OptImageA"), 32) == original
        assert read_sram(g, 0, target + 15, 1) == b"\0"
        assert g.read("wOptions", 7) == NEW
        assert not call(g, "StorageV2_SaveOptions")[0]


def test_options_owner_instruction_cuts_recover_complete_old_or_new_in_fresh_emulators():
    states, hooks = [], []
    with Game(ROM) as g:
        clear_all_sram(g)
        seed(g)
        live(g)
        def snapshot(_):
            states.append([bytes(g.gb.memory[b, 0xA000:0xBFFF]) + bytes([g.gb.memory[b, 0xBFFF]])
                           for b in range(4)])
        for label in ("StorageV2_CommitD1.invalidate_target", "StorageV2_CommitD1.wr_body",
                      "StorageV2_CommitD1.wr_crc", "StorageV2_CommitD1.store_sel"):
            point = g.symbol(label)
            g.gb.hook_register(*point, snapshot, None)
            hooks.append(point)
        try:
            assert not call(g, "StorageV2_SaveOptions")[0]
        finally:
            for point in hooks:
                g.gb.hook_deregister(*point)
    assert len(states) == 22
    expected_new = bytes([NEW[0] & ~16]) + NEW[1:]
    for state in states:
        with Game(ROM) as cold:
            for b, data in enumerate(state):
                write_sram(cold, b, 0xA000, data)
            for b in range(1, 8):
                cold.gb.memory[0xFF70] = b
                cold.gb.memory[0xD000:0xE000] = bytes(0x1000)
            cold.gb.memory[0xFF70] = 5
            assert not call(cold, "StorageV2_LoadOptions")[0]
            assert cold.read("wOptions", 7) in (OLD[:7], expected_new)
            assert cold.read("wOptions5", 1) == OLD[7:8]
