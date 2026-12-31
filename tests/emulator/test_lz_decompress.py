"""LZP decompression (home/decompress.asm, Polished Crystal's format from
tools/lzpcompress): every INCBIN'd .lz asset decodes in the game to its source file."""

import re
import subprocess
from collections import Counter

import pytest

from harness import ROM, ROOT, Game

CHUNKS = 8
INCBIN = re.compile(r'^(\w+)::?\s*(?:INCBIN "([^"]+)")?\s*(?:;.*)?$')


def lz_assets():
    """[(label, source path)] for each labelled INCBIN of a .lz file whose label
    names one symbol (two files may each have a local label of the same name)."""
    names = Counter(line.split()[1] for line in ROM.with_suffix(".sym").read_text().splitlines()
                    if line[:1] not in ("", ";"))
    tracked = subprocess.run(["git", "ls-files", "-z", "*.asm"], cwd=ROOT, check=True,
                             capture_output=True, text=True).stdout.split("\0")
    assets, pending = [], []
    for name in sorted(filter(None, tracked)):
        if name.startswith("files/"):
            continue
        for line in (ROOT / name).read_text(errors="replace").splitlines():
            if m := INCBIN.match(line):
                pending.append(m.group(1))
                if m.group(2):
                    if m.group(2).endswith(".lz"):
                        assets += [(label, m.group(2)[:-len(".lz")]) for label in pending]
                    pending = []
            elif (m := re.match(r'\s+INCBIN "([^"]+)"\s*(?:;.*)?$', line)) and pending:
                if m.group(1).endswith(".lz"):
                    assets += [(label, m.group(1)[:-len(".lz")]) for label in pending]
                pending = []
            elif line.strip() and not line.lstrip().startswith(";"):
                pending = []
    return [(label, source) for label, source in assets if names[label] == 1]


def walk(stream):
    """Decode only the command headers: (commands seen, output length, stream length)."""
    seen, out, i = set(), 0, 0
    while (b := stream[i]) != 0xFF:
        i += 1
        if b >= 0xFC:  # special: an 8-bit length, then one nibble an output byte
            seen.add(b)
            n = stream[i] + 1
            i += 1 + (n + 1) // 2
            out += n
            continue
        cmd = b >> 5
        if cmd == 7:  # long: %111_ccc_0n %nnnnnnnn
            seen.add("long")
            cmd = (b >> 2) & 7
            n = ((b & 1) << 8 | stream[i]) + 1
            i += 1
        else:
            n = (b & 0x1F) + 1
        seen.add(cmd)
        # repeat writes its byte, then fills n more; alternate writes its two, then copies n
        out += n + (cmd if cmd in (1, 2) else 0)
        if cmd == 0:
            i += n  # literal data
        elif cmd in (1, 2):
            i += cmd  # repeat one byte, alternate two
        elif cmd >= 4:
            i += 1 if stream[i] & 0x80 else 2  # copy: relative or 15-bit absolute offset
    return seen, out, i + 1


ASSETS = lz_assets()


def test_assets_found():
    assert len(ASSETS) > 1500


def test_every_command_is_used():
    """The ROM's data covers all seven commands, long lengths and the $fc-$fe specials."""
    rom = ROM.read_bytes()
    with Game() as game:
        seen = set()
        for label, source in ASSETS:
            bank, address = game.symbol(label)
            offset = bank * 0x4000 + address - (0x4000 if bank else 0)
            commands, size, _ = walk(rom[offset:])
            assert size == (ROOT / source).stat().st_size, label
            seen |= commands
    assert seen >= {0, 1, 2, 3, 4, 5, 6, "long", 0xFC, 0xFD, 0xFE}


@pytest.mark.parametrize("chunk", range(CHUNKS))
def test_assets_decompress_to_their_source(chunk):
    rom = ROM.read_bytes()
    with Game() as game:
        scratch_bank, scratch = game.symbol("wDecompressScratch")
        for label, source in ASSETS[chunk::CHUNKS]:
            expected = (ROOT / source).read_bytes()
            bank, address = game.symbol(label)
            offset = bank * 0x4000 + address - (0x4000 if bank else 0)
            _, _, stream_length = walk(rom[offset:])
            # fill first, so bytes the decoder leaves alone cannot match by luck
            fill = bytes([0xA5]) * len(expected)
            out = game.call("Decompress", rom_bank=bank or None, wram_bank=scratch_bank,
                            raw_writes={"wDecompressScratch": fill},
                            HL=address, D=scratch >> 8, E=scratch & 0xFF,
                            reads=[("wDecompressScratch", len(expected))])
            assert out["wDecompressScratch"] == expected, label
            assert (out["D"] << 8 | out["E"]) == scratch + len(expected), label  # de: past the output
            assert out["HL"] == address + stream_length, label  # hl: past LZ_END
