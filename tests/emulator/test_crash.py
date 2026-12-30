"""The crash screen (Crash, engine/movie/crash.asm).

Executing $0000 (rst $00), rst $38 (an $ff byte) or a VBlank with sp outside
the stack's page stops the game on a screen that names the error. Each case
sends the game there from a running title screen and checks the screen in
VRAM, the LCD and that it stays there."""

import pytest

from harness import Game

BG_MAP = 0x9800
BG_MAP_WIDTH = 32
VBLANK = (0, 0x0040)  # the interrupt's entry: sp is checked before anything is popped
ERRORS = ["rst 00h", "rst 38h", "Stack overflow", "Stack underflow", "SRAM mismatch: the"]


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def charmap(game):
    """Text bytes for letters, digits and the few marks the screen uses."""
    table = {" ": 0x7F, ":": 0x9C, "-": 0xE3, ".": 0xE8}
    table.update({chr(ord("A") + i): 0x80 + i for i in range(26)})
    table.update({chr(ord("a") + i): 0xA0 + i for i in range(26)})
    table.update({str(i): 0xF6 + i for i in range(10)})
    return table


def text(game, s):
    table = charmap(game)
    return bytes(table[c] for c in s)


def row(game, y, x=1, length=20):
    return bytes(game.gb.memory[0, BG_MAP + y * BG_MAP_WIDTH + x:BG_MAP + y * BG_MAP_WIDTH + x + length])


def at_next_delay_frame(game, action, at=None):
    """Run action(register_file) at the next DelayFrame (or bank, address at), once."""
    done = []
    delay_frame = at or game.symbol("DelayFrame")

    def hook(_):
        if not done:
            done.append(True)
            action(game.gb.register_file)

    game.gb.hook_register(*delay_frame, hook, None)
    try:
        game.tick(4)
    finally:
        game.gb.hook_deregister(*delay_frame)
    assert done


def check_screen(game, code):
    game.tick(30)
    mem = game.gb.memory
    crash_bank = game.symbol("CrashScreen")[0]
    assert mem[game.symbol("hROMBank")[1]] == crash_bank
    assert mem[0xFF40] == 0x81  # LCD on, BG only
    assert mem[0xFF26] & 0x80 == 0  # sound off
    assert row(game, 2, 1, 16) == text(game, "  Johto Frontier")
    assert row(game, 11, 1, 8) == text(game, "Error: " + str(code))
    name = ERRORS[code]
    assert row(game, 13, 1, len(name)) == text(game, name)
    pc = game.gb.register_file.PC
    game.tick(30)
    assert game.gb.register_file.PC == pc  # halted in its loop
    assert row(game, 11, 1, 8) == text(game, "Error: " + str(code))


def test_rst_0(game):
    at_next_delay_frame(game, lambda rf: setattr(rf, "PC", 0x0000))
    check_screen(game, 0)


def test_rst_38(game):
    at_next_delay_frame(game, lambda rf: setattr(rf, "PC", 0x0038))
    check_screen(game, 1)


def test_jump_into_empty_memory(game):
    """Running into $ff bytes executes rst $38."""
    game.gb.memory[0xFF80 + 0x7F - 1] = 0xFF  # hram's last byte before IE: $fffe
    at_next_delay_frame(game, lambda rf: setattr(rf, "PC", 0xFFFE))
    check_screen(game, 1)


def test_stack_overflow(game):
    """VBlank's check (at its end, after the VRAM work) names a stack below its page."""
    at_next_delay_frame(game, lambda rf: setattr(rf, "SP", 0xBF80), at=game.symbol("VBlankMode.check_stack"))
    check_screen(game, 2)


def test_stack_overflow_in_play(game):
    """A real overflow: VBlank's own pushes and returns go to SRAM or the RTC
    below the stack, so it crashes before or at the check, on the crash screen."""
    at_next_delay_frame(game, lambda rf: setattr(rf, "SP", 0xBF80), at=VBLANK)
    game.tick(30)
    assert row(game, 2, 1, 16) == text(game, "  Johto Frontier")
    assert row(game, 11, 1, 7) == text(game, "Error: ")


def test_stack_underflow(game):
    at_next_delay_frame(game, lambda rf: setattr(rf, "SP", 0xC180), at=VBLANK)
    check_screen(game, 3)


def test_normal_play_has_no_crash(game):
    """The game keeps running normally: the title screen's VBlanks pass the stack check."""
    game.tick(300)
    assert row(game, 2, 1, 16) != text(game, "  Johto Frontier")


def sram_counts(game):
    return game.read_raw("wSRAMAccessCount")[0], game.read_raw("sSRAMAccessCount")[0]


def test_sram_counts_agree(game):
    """Each OpenSRAM adds 1 to both counts: wSRAMAccessCount = sSRAMAccessCount + 1."""
    w, s = sram_counts(game)
    assert w == (s + 1) & 0xFF
    for _ in range(3):
        game.call("OpenSRAM", A=1)
        game.call("CloseSRAM")
    assert sram_counts(game) == ((w + 3) & 0xFF, (s + 3) & 0xFF)


def test_empty_sram_keeps_counts_in_step(game):
    """Deleting the save empties every SRAM bank, the count too; it is set again."""
    game.call("EmptyAllSRAMBanks")
    w, s = sram_counts(game)
    assert w == (s + 1) & 0xFF
    game.call("OpenSRAM", A=1)
    game.call("CloseSRAM")
    assert sram_counts(game) == ((w + 1) & 0xFF, (s + 1) & 0xFF)


def test_swapped_sram_crashes(game):
    """SRAM that this session didn't write (the count is off) stops the game
    before it is read or written."""
    _, s = sram_counts(game)
    game.write_raw("sSRAMAccessCount", bytes([(s + 5) & 0xFF]))

    def open_sram(rf):
        rf.A = 1
        rf.PC = game.symbol("OpenSRAM")[1]

    at_next_delay_frame(game, open_sram)
    check_screen(game, 4)
