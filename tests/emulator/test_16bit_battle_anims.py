"""Battle animation IDs: moves use their 16-bit index, special animations count
down from -1 ($ffff) so no move index reaches them.

Calls GetBattleAnimEntry for every move and every special ID and checks that the
entry points at the right BattleAnim_* script."""

import re

import pytest

from harness import Game, ROOT

from test_16bit_move_checks import NUM_ATTACKS  # the release ROM's moves
# special animations whose script label is not BattleAnim_ + the CamelCase name
LABELS = {"ANIM_BATTLE_MISS": "BattleAnim_AnimBattleMiss", "ANIM_FLINCH": "BattleAnim_BattleFlinch"}


def specials():
    text = (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8")
    block = text.split("const_def -1, -1", 1)[1].split("DEF NUM_BATTLE_ANIMS", 1)[0]
    names = re.findall(r"^\s*const (ANIM_\w+)", block, re.M)
    return {name: 0xFFFF - i for i, name in enumerate(names)}


def label(name):
    return LABELS.get(name) or "BattleAnim_" + "".join(
        w.capitalize() for w in name[len("ANIM_"):].split("_"))


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def entry(game, anim):
    regs = game.call("GetBattleAnimEntry", writes={"wFXAnimID": bytes([anim & 0xFF, anim >> 8])})
    bank, _ = game.symbol("BattleAnimations")
    mem = game.gb.memory
    a = regs["HL"]
    return a, (mem[bank, a], mem[bank, a + 1] | mem[bank, a + 2] << 8)


def test_move_animations(game):
    _, table = game.symbol("BattleAnimations")
    for move in range(NUM_ATTACKS + 1):
        assert entry(game, move)[0] == table + 3 * move, move


def test_special_animations(game):
    anims = specials()
    assert len(anims) == 26 and anims["ANIM_MISS"] == 0xFFFD  # with the Safari Rock and Bait
    # wNumHits (BATTLEANIM_*) counts up from ANIM_MISS
    for name in ("ANIM_ENEMY_DAMAGE", "ANIM_PLAYER_DAMAGE"):
        assert anims[name] == anims["ANIM_MISS"] + 1 + ["ANIM_ENEMY_DAMAGE",
                                                       "ANIM_PLAYER_DAMAGE"].index(name)
    _, table = game.symbol("SpecialBattleAnimations")
    for name, anim in anims.items():
        address, target = entry(game, anim)
        assert address == table + 3 * (0xFFFF - anim), name
        assert target == game.symbol(label(name)), name
