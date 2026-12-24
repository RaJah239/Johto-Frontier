"""Moves ported from chattycrystal: their effects in real wild battles, and the
tables that list moves by ID."""

import re

from harness import ROOT


def moves_with_effect(effect):
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    return re.findall(rf"^\tmove (\w+),\s*{effect},", text, re.M)


def test_every_trapping_move_has_its_trap_text():
    # BattleCommand_TrapTarget looks the move up in .Traps and assumes it's there
    text = (ROOT / "engine/battle/effect_commands.asm").read_text(encoding="utf-8")
    table = re.search(r"^\.Traps:\n((?:\tdw .*\n)+)", text, re.M).group(1)
    listed = re.findall(r"^\tdw (\w+),", table, re.M)
    assert set(moves_with_effect("EFFECT_TRAP_TARGET")) <= set(listed)
