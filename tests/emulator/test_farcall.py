"""Far calls (home/farcall.asm): registers and flags pass both ways, any bank, farjp, WRAM bank calls.
Also the callers the old 6-byte farcall got wrong (it gave the callee a = bank, hl = itself, and the caller
a = the callee's c)."""

import pytest

from harness import ROM, Game
from opening import reach_town
from test_battle import call_rom_routine
from test_mbc30 import BANK, patched

NO_RTC_BIT = 1 << 4  # wOptions5: hRTC* under test control
COLL_WALL = 0x07  # not in TileCollisionStdScripts, not a cut tree or whirlpool

CALLER, TARGET = 0x85, 0x86  # high banks: past a 7-bit bank register's reach

def rst_opcode(address):
    """The `rst` instruction calling vector address ($c7 + address)."""
    assert address % 8 == 0 and address < 0x40
    return 0xC7 + address

# bank $86 $4000: inc a/b/c/d/e/h/l, scf, ret
BUMP = b"\x3c\x04\x0c\x14\x1c\x24\x2c\x37\xc9"
# bank $86 $4010: ld b, 0 / rl b / ret (b = carry on entry)
CARRY_TO_B = b"\x06\x00\xcb\x10\xc9"


def stub(data, bank, address, code):
    data[bank * BANK + address - 0x4000:bank * BANK + address - 0x4000 + len(code)] = code


@pytest.fixture(scope="module")
def game(tmp_path_factory):
    data = bytearray(ROM.read_bytes())
    with Game(ROM) as plain:
        wram_call = plain.symbol("StackCallInWRAMBankA")
        farcall = plain.symbol("BetterFarCall")
    assert wram_call[0] == 0 and farcall[0] == 0
    RST_FARCALL = rst_opcode(farcall[1])  # noqa: N806
    stub(data, TARGET, 0x4000, BUMP)
    stub(data, TARGET, 0x4010, CARRY_TO_B)
    # farcall $86:$4000 / ret
    stub(data, CALLER, 0x4000, bytes([RST_FARCALL, 0x00, 0x40, TARGET, 0xC9]))
    # farjp $86:$4000 / ld b, $99 / ret (never reached)
    stub(data, CALLER, 0x4010, bytes([RST_FARCALL, 0x00, 0xC0, TARGET, 0x06, 0x99, 0xC9]))
    # ld a, 3 / call StackCallInWRAMBankA / ldh a, [rSVBK] / ld b, a / inc d / inc h / ret
    stub(data, CALLER, 0x4020, bytes([0x3E, 0x03, 0xCD, wram_call[1] & 0xFF, wram_call[1] >> 8,
                                      0xF0, 0x70, 0x47, 0x14, 0x24, 0xC9]))
    # farcall $86:$4010 / ret
    stub(data, CALLER, 0x4030, bytes([RST_FARCALL, 0x10, 0x40, TARGET, 0xC9]))
    with Game(patched(tmp_path_factory.mktemp("farcall"), data)) as g:
        g.hook("TryLoadSaveData")
        g.until(lambda: "TryLoadSaveData" in g.hits, limit=2000)  # past the boot ROM
        yield g


def run(game, bank, address, *, a=0, bc=0, de=0, hl=0, f=0):
    """Run bank:address with these registers until it returns; same scaffold as call_rom_routine."""
    gb = game.gb
    stack_top = game.symbol("wStackTop")[1]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF70] = 1
    gb.memory[0x2000] = bank
    gb.memory[game.symbol("hROMBank")[1]] = bank
    gb.memory[0, 0x100:0x102] = [0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0, 1]
    regs = gb.register_file
    regs.SP = stack_top - 2
    regs.PC = address
    regs.A, regs.F = a, f
    regs.B, regs.C, regs.D, regs.E = bc >> 8, bc & 0xFF, de >> 8, de & 0xFF
    regs.HL = hl
    for _ in range(400):
        gb.tick(1, False)
        if regs.PC == 0x100:
            assert regs.SP == stack_top
            return regs
    raise AssertionError(f"{bank:02x}:{address:04x} failed to return")


def bank_now(game):
    return game.gb.memory[game.symbol("hROMBank")[1]]


def assert_bumped(regs, a, bc, de, hl):
    assert (regs.A, regs.B, regs.C, regs.D, regs.E, regs.HL) == (
        a + 1, (bc >> 8) + 1, (bc & 0xFF) + 1, (de >> 8) + 1, (de & 0xFF) + 1, hl + 0x101)
    assert regs.F & 0x10  # the callee's carry comes back


def test_farcall_passes_every_register_both_ways_and_restores_the_bank(game):
    regs = run(game, CALLER, 0x4000, a=0x10, bc=0x2030, de=0x4050, hl=0x6070)
    assert_bumped(regs, 0x10, 0x2030, 0x4050, 0x6070)
    assert bank_now(game) == CALLER


@pytest.mark.parametrize("carry", (0, 1))
def test_farcall_passes_the_callers_flags(game, carry):
    regs = run(game, CALLER, 0x4030, f=carry << 4)
    assert regs.B == carry


def test_farjp_reaches_a_high_bank_and_returns_to_the_callers_caller(game):
    regs = run(game, CALLER, 0x4010, a=0x10, bc=0x2030, de=0x4050, hl=0x6070)
    assert regs.B != 0x99
    assert_bumped(regs, 0x10, 0x2030, 0x4050, 0x6070)
    assert bank_now(game) == CALLER


def test_farcall_de_calls_a_de_and_restores_the_bank(game):
    bank, address = game.symbol("FarCall_de")
    game.gb.memory[0x2000] = bank
    regs = run(game, bank, address, a=TARGET, bc=0x2030, de=0x4000, hl=0x6070)
    assert_bumped(regs, TARGET, 0x2030, 0x4000, 0x6070)
    assert bank_now(game) == bank


@pytest.fixture(scope="module")
def town():
    with Game() as g:
        reach_town(g)
        yield g, g.save_state()


def test_pokerus_tick_counts_days_since_the_stored_day(town):
    """CheckPokerusTick: RawDaysSince reads and updates wTimerEventStartDay (hl), and its a decides."""
    game, state = town
    game.load_state(state)
    game.write("wOptions5", bytes((game.read("wOptions5")[0] | NO_RTC_BIT,)))
    days = []
    rf = game.gb.register_file
    bonus = game.symbol("DayCareXPBonus")
    game.gb.hook_register(*bonus, lambda _: days.append(rf.B), None)
    day_lo = game.symbol("hRTCDayLo")[1]
    try:
        game.write("wTimerEventStartDay", b"\x0a")
        game.gb.memory[day_lo] = 10
        call_rom_routine(game, "CheckPokerusTick")
        assert days == [] and game.read("wTimerEventStartDay")[0] == 10  # same day: nothing
        game.gb.memory[day_lo] = 12
        call_rom_routine(game, "CheckPokerusTick")
        assert days == [2] and game.read("wTimerEventStartDay")[0] == 12  # two days on, stored
    finally:
        game.gb.hook_deregister(*bonus)


def test_tile_collision_checks_the_facing_tile_for_a_cut_tree(town):
    """TryTileCollisionEvent: CheckCutTreeTile gets a = the facing tile after CheckFacingTileForStdScript."""
    game, state = town
    game.load_state(state)
    rf = game.gb.register_file
    seen = []

    def facing(_):  # whatever the player faces: a plain wall
        rf.A = COLL_WALL

    bank, address = game.symbol("TryTileCollisionEvent")
    assert game.gb.memory[bank, address] == 0xCD  # call GetFacingTileCoord
    after_call = (bank, address + 3)
    cut_check = game.symbol("CheckCutTreeTile")
    game.gb.hook_register(*after_call, facing, None)
    game.gb.hook_register(*cut_check, lambda _: seen.append(rf.A), None)
    try:
        call_rom_routine(game, "TryTileCollisionEvent")
    finally:
        game.gb.hook_deregister(*after_call)
        game.gb.hook_deregister(*cut_check)
    assert seen == [COLL_WALL]


def test_gg_bag_stash_loads_from_the_slot_in_hl(town):
    """GGBagStash_LoadFromSRAM takes the save slot in hl (the old farcall needed it in de)."""
    game, state = town
    game.load_state(state)
    gb = game.gb
    sram_bank, slot = game.symbol("sBackupGGBagStash")
    pattern = bytes(range(0x30, 0x40))
    gb.memory[0x0000] = 0x0A  # SRAM on
    gb.memory[0x4000] = sram_bank
    gb.memory[slot:slot + len(pattern)] = pattern
    game.write_raw("wGGBagStash", bytes(len(pattern)))
    call_rom_routine(game, "GGBagStash_LoadFromSRAM", hl=slot, de=0)
    assert game.read_raw("wGGBagStash", len(pattern)) == pattern


def type_index(t):
    """GetMonTypeIndex: type label index (BIRD and the unused types $0a-$12 have none)."""
    bird, unused_types = 6, 10  # constants/type_constants.asm
    return t if t < bird else t - 1 if t < unused_types else t - 1 - unused_types


def test_dex_grid_type_indexes_pass_the_type_in_a(town):
    """DexGrid_GetTypeIndexes: c = type 1's label index, b = type 2's (GetMonTypeIndex takes a)."""
    game, state = town
    game.load_state(state)
    gb, rf = game.gb, game.gb.register_file
    bank, address = game.symbol("DexGrid_GetTypeIndexes")
    after_base_data = address + 16
    assert gb.memory[bank, after_base_data - 3] == 0xCD  # call GetBaseData
    types = [t for t in range(30) if t != 6 and not 10 <= t < 19]  # no BIRD, no unused slots
    pair = []

    def set_types(_):  # the species' types, as GetBaseData left them
        game.write_raw("wBaseType1", bytes(pair))

    gb.hook_register(bank, after_base_data, set_types, None)
    try:
        for type1, type2 in zip(types, types[3:] + types[:3]):
            pair[:] = (type1, type2)
            call_rom_routine(game, "DexGrid_GetTypeIndexes")
            assert (rf.C, rf.B) == (type_index(type1), type_index(type2)), pair
    finally:
        gb.hook_deregister(bank, after_base_data)


def test_stack_call_in_wram_bank_a_switches_and_restores(game):
    regs = run(game, CALLER, 0x4020, bc=0x2030, de=0x4050, hl=0x6070)
    assert regs.B & 7 == 3  # the body ran in WRAM bank 3
    assert (regs.D, regs.E, regs.HL) == (0x41, 0x50, 0x6170)  # de and hl reached it
    assert game.gb.memory[0xFF70] & 7 == 1
    assert bank_now(game) == CALLER
