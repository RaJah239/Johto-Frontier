"""Keen Eye's popup and the Wide Lens / BrightPowder / Scope Lens animations
show only when that effect decided the outcome: the move would have missed
(Keen Eye, Wide Lens), would have hit (BrightPowder), or wouldn't have been a
critical hit (Scope Lens) without it, on the same roll. The AI's accuracy
estimate stays silent.

The popup and animation routines are stubbed in ROM to count their calls;
BattleRandom is fed through the link-battle queue."""

import re

import pytest

from battle_setup import start_wild_battle
from harness import MOVES, Game, ROOT
from opening import reach_town
from test_battle import call_rom_routine
from test_shiny import feed_battle_random

TACKLE = MOVES["TACKLE"]
BASE_STAGE = 7
NO_KEEN_EYE = 1 << 0
NO_LENS = 1 << 1
NO_BRIGHTPOWDER = 1 << 2
SCOPE_LENS_CUE = 1 << 3
SUBSTATUS_FOCUS_ENERGY = 1 << 2

# counters the stubs increment (unused WRAM0 bytes)
POPUP = "wUnusedBCDNumber"
USER_ITEM_ANIM = "wUnusedScriptByte"
TARGET_ITEM_ANIM = "wUnusedLinkAction"


def item(name):
    text = (ROOT / "constants/item_constants.asm").read_text()
    return int(re.search(rf"^\s*const {name}\s*; (\w+)", text, re.MULTILINE)[1], 16)


@pytest.fixture(scope="module")
def battle_state():
    with Game() as game:
        reach_town(game)
        start_wild_battle(game)
        return game.save_state()


def patch(game, name, data):
    bank, address = game.symbol(name)
    for i, byte in enumerate(data):
        game.gb.memory[bank, address + i] = byte


def stub_counter(game, routine, counter):
    bank, address = game.symbol(counter)
    assert bank in (0, 1) and address < 0xE000, counter
    patch(game, routine, (0x21, address & 0xFF, address >> 8, 0x34, 0xC9))  # ld hl; inc [hl]; ret
    game.write(counter, b"\x00")


def count(game, counter):
    return game.read(counter)[0]


def set_hram(game, name, value):
    game.gb.memory[game.symbol(name)[1]] = value


def setup(game, *, accuracy=0xFF, acc_stage=BASE_STAGE - 1, user_item=0,
          target_item=0, keen_eye=False):
    stub_counter(game, "ShowAbilityPopup", POPUP)
    stub_counter(game, "SwitchCoreItemCueAnim", USER_ITEM_ANIM)
    stub_counter(game, "ItemCueAnim", TARGET_ITEM_ANIM)
    if keen_eye:
        # the list is empty in the shipped data: make the lead its only entry
        # (a dw list of 16-bit indexes; the terminator covers the start of
        # KeenEyeText, unused here: ShowAbilityPopup is stubbed)
        species = game.read("wBattleMonSpecies")[0]
        patch(game, "KeenEyePokemon", (species, 0, 0xFF, 0xFF))
    set_hram(game, "hBattleTurn", 0)
    game.write("wPlayerMoveStruct", bytes((game.move_id(TACKLE), 0, 40, 0, accuracy, 35, 0)))
    game.write("wPlayerAccLevel", bytes((acc_stage,)))
    game.write("wEnemyEvaLevel", bytes((BASE_STAGE,)))
    game.write("wBattleMonItem", bytes((user_item,)))
    game.write("wEnemyMonItem", bytes((target_item,)))
    game.write("wEnemyMonStatus", b"\x00")
    game.write("wPlayerSubStatus4", b"\x00")
    game.write("wEnemySubStatus3", b"\x00")
    game.write("wHitCueFlags", b"\x00")
    game.write("wAttackMissed", b"\x00")
    return game.save_state()


def final_accuracy(game, skip=0):
    game.write("wPlayerMoveStructAccuracy", game.read("wHitCueBaseAcc"))
    game.write("wHitCueFlags", bytes((skip,)))
    call_rom_routine(game, "_BattleCommand_CheckHit.FinalAccuracy")
    game.write("wHitCueFlags", b"\x00")
    return game.gb.register_file.B


def thresholds(game, state, skip):
    """(accuracy with every effect, without the one in skip)"""
    game.load_state(state)
    game.write("wHitCueBaseAcc", game.read("wPlayerMoveStructAccuracy"))
    full = final_accuracy(game)
    without = final_accuracy(game, skip)
    return full, without


def check_hit(game, state, rolls):
    game.load_state(state)
    feed_battle_random(game, rolls)
    call_rom_routine(game, "_BattleCommand_CheckHit")
    assert game.read("wHitCueFlags")[0] & (NO_KEEN_EYE | NO_LENS | NO_BRIGHTPOWDER) == 0
    return game.read("wAttackMissed")[0] != 0


def test_keen_eye_pops_up_only_when_it_decides_the_hit(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game, keen_eye=True)
        full, without = thresholds(game, state, NO_KEEN_EYE)
        assert without < full < 0xFF
        for roll, missed, popups in ((without, False, 1), (full - 1, False, 1),
                                     (without - 1, False, 0), (full, True, 0)):
            assert check_hit(game, state, (roll,)) is missed, roll
            assert count(game, POPUP) == popups, roll
            assert count(game, USER_ITEM_ANIM) == count(game, TARGET_ITEM_ANIM) == 0
        # the move struct keeps the full stat-modified accuracy (Keen Eye in),
        # as one .FinalAccuracy run leaves it
        check_hit(game, state, (without,))
        after_cues = game.read("wPlayerMoveStructAccuracy")
        game.load_state(state)
        game.write("wHitCueBaseAcc", game.read("wPlayerMoveStructAccuracy"))
        final_accuracy(game)
        assert after_cues == game.read("wPlayerMoveStructAccuracy")


def test_keen_eye_making_a_move_sure_rolls_for_its_popup(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        # 90% at neutral stages: Keen Eye caps it at 100%
        state = setup(game, accuracy=230, acc_stage=BASE_STAGE, keen_eye=True)
        full, without = thresholds(game, state, NO_KEEN_EYE)
        assert full == 0xFF and without == 230
        assert check_hit(game, state, (230,)) is False
        assert count(game, POPUP) == 1
        assert check_hit(game, state, (229,)) is False
        assert count(game, POPUP) == 0


def test_sure_hit_without_any_cue_consumes_no_roll(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game, acc_stage=BASE_STAGE, keen_eye=True)
        assert check_hit(game, state, (0xFF,)) is False
        assert game.read("wLinkBattleRNCount")[0] == 0
        assert count(game, POPUP) == 0


def test_wide_lens_animates_only_when_it_decides_the_hit(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game, user_item=item("WIDE_LENS"))
        full, without = thresholds(game, state, NO_LENS)
        assert without < full < 0xFF
        for roll, missed, anims in ((without, False, 1), (full - 1, False, 1),
                                    (without - 1, False, 0), (full, True, 0)):
            assert check_hit(game, state, (roll,)) is missed, roll
            assert count(game, USER_ITEM_ANIM) == anims, roll
            assert count(game, POPUP) == count(game, TARGET_ITEM_ANIM) == 0


def test_no_lens_no_animation(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game)
        full, without = thresholds(game, state, NO_LENS)
        assert full == without
        assert check_hit(game, state, (full - 1,)) is False
        assert check_hit(game, state, (full,)) is True
        assert count(game, USER_ITEM_ANIM) == count(game, TARGET_ITEM_ANIM) == 0


def test_brightpowder_animates_only_when_it_decides_the_miss(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game, target_item=item("BRIGHTPOWDER"))
        full, without = thresholds(game, state, NO_BRIGHTPOWDER)
        assert full < without
        for roll, missed, anims in ((full, True, 1), (without - 1, True, 1),
                                    (without, True, 0), (full - 1, False, 0)):
            assert check_hit(game, state, (roll,)) is missed, roll
            assert count(game, TARGET_ITEM_ANIM) == anims, roll
            assert count(game, POPUP) == count(game, USER_ITEM_ANIM) == 0


def test_ai_accuracy_estimate_is_silent(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        setup(game, keen_eye=True, target_item=item("BRIGHTPOWDER"))
        game.write("wEnemyMonItem", bytes((item("WIDE_LENS"),)))
        game.write("wEnemyMoveStruct", bytes((game.move_id(TACKLE), 0, 40, 0, 200, 35, 0)))
        call_rom_routine(game, "AI_EnemyMoveAccuracy")
        assert count(game, POPUP) == count(game, USER_ITEM_ANIM) == 0
        assert count(game, TARGET_ITEM_ANIM) == 0
        assert game.read("wHitCueFlags")[0] == 0


def critical(game, state, rolls):
    game.load_state(state)
    feed_battle_random(game, rolls)
    call_rom_routine(game, "_BattleCommand_Critical")
    return game.read("wCriticalHit")[0], bool(game.read("wHitCueFlags")[0] & SCOPE_LENS_CUE)


@pytest.mark.parametrize("focus_energy, roll, crit, cue", [
    # +1 with the lens (1/8: low 3 bits clear), else the base 1/24 of 0..239
    (False, 8, 1, True),
    (False, 0, 1, False),     # 0 % 24 == 0: a crit without the lens too
    (False, 248, 1, True),    # 240+ would have been rerolled: credited to it
    (False, 1, 0, False),
    # +3 with the lens (sure), else +2 (1/2: bit 7 clear)
    (True, 0x80, 1, True),
    (True, 0x00, 1, False),
], ids=["plus1-lens", "plus1-anyway", "plus1-reroll", "plus1-none",
        "plus3-lens", "plus3-anyway"])
def test_scope_lens_cue_only_when_its_stage_made_the_crit(battle_state, focus_energy,
                                                         roll, crit, cue):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game, user_item=item("SCOPE_LENS"))
        game.load_state(state)
        game.write("wPlayerSubStatus4", bytes((SUBSTATUS_FOCUS_ENERGY if focus_energy else 0,)))
        state = game.save_state()
        assert critical(game, state, (roll,)) == (crit, cue)


def test_no_scope_lens_no_cue(battle_state):
    with Game() as game:
        game.load_state(battle_state)
        state = setup(game)
        for roll in (0, 8, 24):
            assert critical(game, state, (roll,))[1] is False


@pytest.mark.parametrize("routine, clears", [("ItemCueAnim", 0), ("ItemRecoveryAnim", 1)])
def test_cue_animation_keeps_the_used_move_text(battle_state, routine, clears):
    """The cues' animation leaves "X used Y!" up; recovery items still clear it."""
    with Game() as game:
        game.load_state(battle_state)
        stub_counter(game, "EmptyBattleTextbox", POPUP)
        stub_counter(game, "PlayBattleAnim", USER_ITEM_ANIM)
        game.write("wEnemyMonItem", bytes((item("BRIGHTPOWDER"),)))
        set_hram(game, "hBattleTurn", 0)
        call_rom_routine(game, routine)
        assert count(game, POPUP) == clears
        assert count(game, USER_ITEM_ANIM) == 1
        assert game.gb.memory[game.symbol("hBattleTurn")[1]] == 0


@pytest.mark.parametrize("flags, anims", [(SCOPE_LENS_CUE, 1), (0, 0)],
                         ids=["cue", "no-cue"])
def test_critical_text_plays_scope_lens_animation(battle_state, flags, anims):
    with Game() as game:
        game.load_state(battle_state)
        setup(game, user_item=item("SCOPE_LENS"))
        patch(game, "StdBattleTextbox", (0xC9,))
        game.write("wCriticalHit", b"\x01")
        game.write("wHitCueFlags", bytes((flags,)))
        call_rom_routine(game, "BattleCommand_CriticalText")
        assert count(game, USER_ITEM_ANIM) == anims
        assert game.read("wCriticalHit")[0] == 0
