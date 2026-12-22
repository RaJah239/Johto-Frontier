"""Constant species loads in code take the species' ID from its 16-bit index
(ldspecies, through GetPokemonIDFromIndex). In identity mode `ld a, SPECIES`
still gives the right ID, so the static check is what catches a missed site."""

import re
from pathlib import Path

import pytest

from harness import Game
from test_16bit_move_checks import code_lines
from test_16bit_wild import species_ids

ROOT = Path(__file__).resolve().parents[2]
SPECIES = species_ids()


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def test_loadpikachudata(game):
    regs = game.call("Script_loadpikachudata", reads=[("wTempWildMonSpecies", 1), ("wCurPartyLevel", 1)])
    assert regs["wTempWildMonSpecies"] == bytes([SPECIES["PIKACHU"]])
    assert regs["wCurPartyLevel"] == bytes([5])


def test_ldspecies_macro(game):
    """ldspecies converts through GetPokemonIDFromIndex and keeps bc, de, hl."""
    text = (ROOT / "macros/code.asm").read_text(encoding="utf-8")
    body = text.split("MACRO ldspecies", 1)[1].split("ENDM", 1)[0]
    assert "GetPokemonIDFromIndex" in body and "push hl" in body and "pop hl" in body
    for species in ("SMEARGLE", "WOOPER", "UNOWN", "PIDGEOT", "HO_OH"):
        regs = game.call("GetPokemonIDFromIndex", HL=SPECIES[species])
        assert game.mon_index(regs["A"]) == SPECIES[species], species


def test_no_byte_species_loads_in_code():
    """No 8-bit load of a species constant is left in engine, home or map code
    (16-bit loads of an index into bc, de or hl are fine)."""
    names = "|".join(sorted(SPECIES, key=len, reverse=True))
    ld = re.compile(rf"^\s*(?:\.?\w+:+\s*)?ld\s+(\[hl\]|[abcdehl]),\s*[^;]*\b({names})\b")
    lb = re.compile(rf"^\s*(?:\.?\w+:+\s*)?lb\s[^;]*\b({names})\b")
    left = [f"{rel}:{n}: {code.strip()}" for rel, n, code, _ in code_lines(("engine", "home", "maps"))
            if ld.match(code) or lb.match(code)]
    assert not left, "\n".join(left)
