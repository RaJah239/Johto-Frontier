"""A near call, jump or jr into another switchable bank runs whatever that
bank's address holds in the bank that is mapped: RGBDS links it without a word.
Checks every one in the battle engine, the abilities and the AI against the
built ROM's .sym (F82: MSim_ChoiceLockSlot called MSim_HoldsChoiceItem after
it moved to engine/battle/ai/matchup_far.asm)."""

import re
from pathlib import Path

from harness import ROM

ROOT = Path(__file__).resolve().parents[2]
FOLDERS = ("engine/battle", "engine/abilities")
LABEL = re.compile(r"^(\w+):")
BRANCH = re.compile(r"^\s+(?:call|jmp|jp|jr)\s+(?:(?:nz|z|nc|c),\s*)?(\w+)\b")


def symbols():
    out = {}
    for line in ROM.with_suffix(".sym").read_text().splitlines():
        match = re.match(r"([0-9a-f]+):([0-9a-f]+) (\S+)", line)
        if match:
            out[match.group(3)] = (int(match.group(1), 16), int(match.group(2), 16))
    return out


def test_no_near_branch_into_another_bank():
    sym = symbols()
    bad = []
    for folder in FOLDERS:
        for path in sorted((ROOT / folder).rglob("*.asm")):
            here = None
            for number, line in enumerate(path.read_text(errors="replace").splitlines(), 1):
                label = LABEL.match(line)
                if label:
                    here = sym.get(label.group(1), here)
                    continue
                branch = BRANCH.match(line)
                if not branch or here is None or branch.group(1) not in sym:
                    continue
                bank, address = sym[branch.group(1)]
                if here[1] >= 0x4000 and address >= 0x4000 and bank != here[0]:
                    bad.append(f"{path.relative_to(ROOT)}:{number}: {line.strip()} (bank {here[0]:#x} -> {bank:#x})")
    assert not bad, "\n".join(bad)
