"""Loads each tileset's graphics the way map setup does and times it.

Boots a new game to the player's room, then for each TILESET_* constant runs
LoadMapTileset and LoadTilesetGFX directly, with interrupts and the LCD off
(both callers turn the LCD off first). VRAM is filled with a pattern before
each load, so a tile the loader misses shows. Shared by
test_tileset_gfx.py and tools/benchmark_tileset.py.
"""

import re

from harness import ROOT, Game

PATTERN = 0x5A
VTILES2 = 0x9000
BANK0_SLOTS = 0x7F  # tile $7f is the overworld font's space
BANK1_SLOTS = 0x80
ROOF_TILESETS = ("TILESET_JOHTO", "TILESET_JOHTO_MODERN", "TILESET_SAFARI_ROUTE",
                 "TILESET_BATTLE_TOWER_OUTSIDE")
ROOF_FIRST, ROOF_LENGTH = 0x0A, 9
# A 16-byte GDMA block halts the CPU for 8 single-speed M-cycles (32 T-cycles,
# in either speed mode). PyBoy copies it in no time, so this is added on.
GDMA_BLOCKS_PER_FRAME = 70224 / 32


def tilesets():
    """[(constant, value)] from constants/tileset_constants.asm."""
    text = (ROOT / "constants/tileset_constants.asm").read_text()
    names = re.findall(r"^\s*const (TILESET_\w+)", text, re.M)
    return [(name, value) for value, name in enumerate(names, 1)]


def gfx_files():
    """{TILESET_* constant: its .2bpp path}, from the Tilesets table and the
    tileset_gfx entries in gfx/tilesets.asm."""
    labels = re.findall(r"^\s*tileset (Tileset\w+)", (ROOT / "data/tilesets.asm").read_text(), re.M)[1:]
    text = (ROOT / "gfx/tilesets.asm").read_text()
    files = {}
    for gfx_labels, path in re.findall(r"^\ttileset_gfx \d+, \d+, (.+)\n\tINCBIN \"([^\"]+)\"", text, re.M):
        for label in gfx_labels.split(", "):
            files[label] = ROOT / path
    return {name: files[label + "GFX"] for (name, _), label in zip(tilesets(), labels)}


def used_tiles(constant):
    """Unified tile indexes (VRAM bank 1 tiles + $80) the tileset's metatiles use."""
    base = constant[len("TILESET_"):].lower()
    gfx = (ROOT / "gfx/tilesets.asm").read_text()
    attr = re.search(rf'INCBIN "(data/tilesets/\w+_attributes\.bin)"',
                     gfx[gfx.index(f"Tileset{camel(base)}Attr::"):]).group(1)
    meta = (ROOT / f"data/tilesets/{base}_metatiles.bin").read_bytes()
    attrs = (ROOT / attr).read_bytes()
    return {tile | (attrs[i] & 0x08) << 4 for i, tile in enumerate(meta)}


def camel(base):
    special = {"mountainside": "MountainSide"}
    return special.get(base) or "".join(word.capitalize() for word in base.split("_"))


class TilesetLab:
    def __init__(self, game):
        self.game = game
        gb = game.gb
        # returned routines land here: nop (the hook), then jr -2
        gb.memory[0, 0x100:0x103] = [0x00, 0x18, 0xFE]
        self.returned = None
        gb.hook_register(0, 0x100, self._landed, None)
        self.gdma_tiles = 0
        gb.hook_register(*game.symbol("SafeHDMATransfer"), self._gdma, None)

    def _landed(self, _):
        if self.returned is None:
            self.returned = self.game.gb._cycles()

    def _gdma(self, _):
        self.gdma_tiles += self.game.gb.register_file.C

    def frame_cycles(self):
        """CPU cycles in one frame (measured, so it follows the speed mode)."""
        gb = self.game.gb
        self.game.tick(1)
        start = gb._cycles()
        self.game.tick(1)
        return gb._cycles() - start

    def run(self, name, limit=600):
        """Call a routine with interrupts off; return the CPU cycles it took."""
        game, gb = self.game, self.game.gb
        mem, reg = gb.memory, gb.register_file
        bank, address = game.symbol(name)
        stack_top = game.symbol("wStackTop")[1]
        mem[0xFFFF] = 0
        mem[0xFF70] = 1
        if address >= 0x4000:
            mem[0x2000] = bank
            mem[game.symbol("hROMBank")[1]] = bank
        mem[stack_top - 2:stack_top] = [0, 1]
        reg.SP, reg.PC = stack_top - 2, address
        self.returned = None
        start = gb._cycles()
        for _ in range(limit):
            game._tick(1)
            if self.returned is not None:
                assert reg.SP == stack_top, name
                return self.returned - start
        raise AssertionError(f"{name} failed to return (PC {reg.PC:04x})")

    def load(self, value):
        """Load tileset value's graphics with the LCD off.
        Returns (CPU cycles, GDMA tiles, bank 0 tiles, bank 1 tiles)."""
        mem = self.game.gb.memory
        mem[0xFF40] = mem[0xFF40] & 0x7F
        for bank in (0, 1):
            for address in range(VTILES2, VTILES2 + 0x800):
                mem[bank, address] = PATTERN
        self.game.write_raw("wMapTileset", bytes((value,)))
        self.run("LoadMapTileset")
        self.gdma_tiles = 0
        cycles = self.run("LoadTilesetGFX")
        tiles = [bytes(mem[bank, VTILES2:VTILES2 + 0x800]) for bank in (0, 1)]
        return cycles, self.gdma_tiles, tiles[0], tiles[1]


def reach_overworld(game):
    """A new game, standing in the player's room."""
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
    game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
    game.tick(10)
