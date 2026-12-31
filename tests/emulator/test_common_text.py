"""Common text (data/text/common_*.asm): one ROMX section per text, as in Polished Crystal.

Each text is its own floating section so the linker can put it in any bank with
room. A text that ran on into the next one would break once they are placed
apart, so every text must end in a terminator; and since any bank can hold
them, code must reach them only through far references."""

import re
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
FILES = sorted((ROOT / "data/text").glob("common_*.asm"))
TERMINATORS = ("done", "prompt", "text_end")
FAR = re.compile(r"^\s*(text_far|text_farend|farwritetext|farjumptext|dba|farcall|farjp)\b")


def texts():
    """(file name, label, section name, code lines) for every text."""
    out = []
    for path in FILES:
        section, label, code = None, None, []
        for line in path.read_text(encoding="utf-8").splitlines():
            stripped = line.split(";")[0].strip()
            if match := re.match(r'^SECTION "(\w+)", ROMX$', stripped):
                section = match.group(1)
            elif match := re.match(r"^(\w+)::?$", stripped):
                if label:
                    out.append((path.name, label, previous, code))
                label, previous, code, section = match.group(1), section, [], None
            elif stripped:
                code.append(stripped)
        out.append((path.name, label, previous, code))
    return out


def test_one_section_per_text():
    found = texts()
    assert len(found) > 500
    for name, label, section, _ in found:
        assert section == label, f"{name}: {label} is not in its own section"


def test_every_text_ends():
    for name, label, _, code in texts():
        assert code and code[-1].split()[0] in TERMINATORS, f"{name}: {label} runs on ({code[-1:]})"


def test_texts_are_only_reached_far():
    labels = {label for _, label, _, _ in texts()}
    pattern = re.compile(r"\b(" + "|".join(map(re.escape, labels)) + r")\b")
    files = subprocess.run(["git", "ls-files", "*.asm"], cwd=ROOT, capture_output=True,
                           text=True, check=True).stdout.splitlines()
    near = []
    for file in files:
        if file.startswith(("data/text/common_", "files/")):
            continue
        for number, line in enumerate((ROOT / file).read_text(encoding="utf-8", errors="replace").splitlines(), 1):
            code = line.split(";")[0]
            if pattern.search(code) and not FAR.match(code):
                near.append(f"{file}:{number}: {code.strip()}")
    assert not near, "common text reached without its bank:\n" + "\n".join(near)
