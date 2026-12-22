"""Animation scripts that draw the Zzz object must load its STATUS tiles first.

Regression: BattleAnim_SleepTalk spawned BATTLE_ANIM_OBJ_ASLEEP without
anim_1gfx BATTLE_ANIM_GFX_STATUS, so no Zzz appeared over the user."""

import re

from harness import ROOT


def scripts():
    text = (ROOT / "data/moves/animations.asm").read_text(encoding="utf-8")
    return re.split(r"^(?=BattleAnim_\w+:)", text, flags=re.M)


def test_asleep_obj_loads_status_gfx():
    checked = 0
    for block in scripts():
        if "BATTLE_ANIM_OBJ_ASLEEP" not in block:
            continue
        name = block.split(":", 1)[0]
        head = block.split("BATTLE_ANIM_OBJ_ASLEEP", 1)[0]
        assert re.search(r"anim_\dgfx\b[^\n]*BATTLE_ANIM_GFX_STATUS\b", head), name
        checked += 1
    assert checked >= 2  # Slp/Rest and SleepTalk
