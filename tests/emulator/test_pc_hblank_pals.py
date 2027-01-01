"""Bill's PC H-Blank palette handlers write outside PPU mode 3.

Real CGBs (and BGB) ignore palette writes during mode 3. LCDBillsPC3 used to
run straight after LCDBillsPC2 overran its line, so its write of BG palette 3's
colour 0 (white behind the second party column) landed in mode 3 and the
column showed the theme's green. PyBoy accepts such writes, so this checks the
PPU mode at each write instead of the picture.
"""

from harness import Game
from opening import reach_town
from pc_setup import open_bills_pc

LDH_C_A = 0xE2  # ldh [c], a: each writes one byte to rBGPD
RETI = 0xD9
HANDLERS = {"LCDBillsPC1": 12, "LCDBillsPC2": 12, "LCDBillsPC3": 2}
WHITE_LO = 0xFF  # low byte of palred 31 + palgreen 31 + palblue 31


def write_offsets(game, name):
    bank, addr = game.symbol(name)
    mem = game.gb.memory
    offsets = []
    for off in range(256):
        byte = mem[bank, addr + off]
        if byte == RETI:
            break
        if byte == LDH_C_A:
            offsets.append(off)
    return offsets


def test_pc_hblank_palette_writes_avoid_mode_3():
    with Game() as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        open_bills_pc(game)
        game.tick(30)
        mem = game.gb.memory
        log = []
        for name, count in HANDLERS.items():
            offsets = write_offsets(game, name)
            assert len(offsets) == count, (name, offsets)
            bank, addr = game.symbol(name)
            for off in offsets:
                game.gb.hook_register(
                    bank, addr + off,
                    lambda ctx: log.append((ctx, mem[0xFF44], mem[0xFF41] & 3,
                                            game.gb.register_file.A)),
                    name)
        game.tick(3)

        assert log
        bad = [row for row in log if row[2] == 3]
        assert not bad, bad

        # LCDBillsPC3's colour-0 low bytes, one per run: white behind the
        # party rows, then the box background (BG0 colour 0) after the last.
        bg_lo = game.read("wBGPals1", 1)[0]
        assert bg_lo != WHITE_LO
        pc3 = [row[3] for row in log if row[0] == "LCDBillsPC3"][::2]
        assert len(pc3) >= 10, pc3
        frame = pc3.index(bg_lo)
        runs = pc3[frame + 1:frame + 6]
        assert runs == [WHITE_LO] * 4 + [bg_lo], pc3
