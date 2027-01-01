"""OW Turbo A option: while no button is held, the overworld acts as if A
is pressed every 8 frames (OWTurboA via CheckAPressOW), and so do a
script's text prompts (OWTurboA_TextFrame) and yes/no boxes
(OWTurboA_YesNoFrame)."""

import pytest

from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)
from test_gender_changer import changer_state  # noqa: F401 (fixture)

TURBO_A = 1 << 7  # wTextboxFrame
D_RIGHT, D_LEFT = 0x10, 0x20


def turbo_on(game, on=True):
    value = game.read("wTextboxFrame")[0] & ~TURBO_A
    game.write("wTextboxFrame", bytes((value | (TURBO_A if on else 0),)))


def watch_presses(game, frames):
    """Return the frames on which the A-press checks ran."""
    hits, frame = [], [0]
    game.gb.hook_register(*game.symbol("CheckAPressOW.pressed"),
                          lambda _: hits.append(frame[0]), None)
    for frame[0] in range(1, frames + 1):
        game.tick(1)
    game.gb.hook_deregister(*game.symbol("CheckAPressOW.pressed"))
    return hits


def test_idle_player_presses_a_every_8_frames(town_state):
    with Game() as game:
        game.load_state(town_state)
        turbo_on(game)
        hits = watch_presses(game, 100)
        assert len(hits) >= 11, hits
        assert [b - a for a, b in zip(hits, hits[1:])] == [8] * (len(hits) - 1)


def test_turbo_a_is_off_by_default(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert not game.read("wTextboxFrame")[0] & TURBO_A
        assert watch_presses(game, 60) == []
        assert game.read("wOWTurboATimer") == b"\x00"


@pytest.mark.parametrize("button", ("b", "select", "left"))
def test_holding_any_button_stops_turbo_a(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        turbo_on(game)
        game.gb.button_press(button)
        try:
            assert watch_presses(game, 60) == []
        finally:
            game.gb.button_release(button)
        game.tick(40)  # settle any step or menu
        if game.read("wScriptRunning") == b"\x00":
            assert watch_presses(game, 30) != []  # released: it presses again


def face_elms_lab_sign(game):
    """Walk from (6, 5) to (3, 5) in New Bark Town and face Elm's Lab sign."""
    assert game.read("wMapGroup", 2) == bytes((15, 4))
    assert game.read("wXCoord", 2) == bytes((6, 5))
    for button in ("left", "left", "left", "up"):
        game.press(button, 16, 30)
    assert game.read("wXCoord", 2) == bytes((3, 5))
    assert (game.read("wPlayerDirection")[0] >> 2) & 3 == 1  # UP


def test_turbo_a_reads_the_faced_sign_without_a_press(town_state):
    with Game() as game:
        game.load_state(town_state)
        face_elms_lab_sign(game)
        game.hook("BGEventJumptable.jumptext")
        game.hits.discard("BGEventJumptable.jumptext")
        game.tick(40)
        assert "BGEventJumptable.jumptext" not in game.hits  # option off
        turbo_on(game)
        game.until(lambda: "BGEventJumptable.jumptext" in game.hits, limit=20, step=1)
        assert "BGEventJumptable.jumptext" in game.hits
        assert game.read("wXCoord", 2) == bytes((3, 5))  # it never moved


def test_holding_a_direction_walks_away_from_the_sign(town_state):
    with Game() as game:
        game.load_state(town_state)
        face_elms_lab_sign(game)
        turbo_on(game)
        game.hook("BGEventJumptable.jumptext")
        game.hits.discard("BGEventJumptable.jumptext")
        game.gb.button_press("right")
        try:
            game.tick(60)
        finally:
            game.gb.button_release("right")
        assert "BGEventJumptable.jumptext" not in game.hits
        assert game.read("wXCoord")[0] > 3  # it walked off


def test_turbo_a_and_the_frame_option_are_independent(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wTextboxFrame", bytes((TURBO_A | 2,)))
        for press, on in ((D_RIGHT, False), (0, False), (D_LEFT, True)):
            game.gb.memory[game.symbol("hJoyPressed")[1]] = press
            call_rom_routine(game, "Options_OWTurboA")
            value = game.read("wTextboxFrame")[0]
            assert bool(value & TURBO_A) == on
            assert value & ~TURBO_A == 2  # the frame untouched
        game.write("wTextboxFrame", bytes((TURBO_A | 7,)))  # frame 8 wraps to 1
        game.gb.memory[game.symbol("hJoyPressed")[1]] = D_RIGHT
        call_rom_routine(game, "Options_Frame")
        assert game.read("wTextboxFrame") == bytes((TURBO_A,))


def open_gender_changer_box(game):
    """Talk to the Pokecenter 2F gender changer up to its yes/no box."""
    game.hook("YesNoBox")
    game.hook("YesNoToScriptVar")
    game.hits.discard("YesNoBox")
    game.hits.discard("YesNoToScriptVar")
    game.until(lambda: "YesNoBox" in game.hits, limit=1000, button="a", step=8)
    assert game.read("wPlayerGender")[0] & 1 == 0


def finish_script(game):
    game.until(lambda: not game.read("wScriptRunning")[0], limit=2000, button="a")


def test_turbo_a_answers_a_script_yes_no_box(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        turbo_on(game)
        open_gender_changer_box(game)
        game.until(lambda: "YesNoToScriptVar" in game.hits, limit=60, step=1)
        assert "YesNoToScriptVar" in game.hits
        assert game.read("wScriptVar") == b"\x01"  # Yes, the cursor's default
        assert game.read("wOWTurboAYesNo") == b"\x00"  # disarmed after the box
        finish_script(game)
        assert game.read("wPlayerGender")[0] & 1 == 1


def test_yes_no_box_waits_with_turbo_a_off(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        open_gender_changer_box(game)
        game.tick(90)
        assert "YesNoToScriptVar" not in game.hits
        assert game.read("wOWTurboAYesNo") == b"\x00"


def test_turbo_a_runs_a_whole_conversation_without_a_press(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        game.hook("YesNoBox")
        game.hits.discard("YesNoBox")
        turbo_on(game)
        # turbo talks, advances the intro text, answers Yes and closes the text
        game.until(lambda: game.read("wPlayerGender")[0] & 1, limit=2000, step=4)
        assert "YesNoBox" in game.hits
        game.until(lambda: not game.read("wScriptRunning")[0], limit=2000, step=4)


def test_turbo_a_text_waits_once_another_button_is_pressed(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        turbo_on(game)
        game.hook("OWTurboA_TextFrame")
        game.hits.discard("OWTurboA_TextFrame")
        game.until(lambda: "OWTurboA_TextFrame" in game.hits, limit=300, step=1)
        game.press("select", 2, 0)  # take the conversation back at a prompt
        assert game.read("wOWTurboAManual") != b"\x00"
        game.tick(400)
        assert game.read("wScriptRunning")[0]  # the text waits for the player
        assert game.read("wPlayerGender")[0] & 1 == 0
        game.press("b", 2, 30)  # no forced take-over from B
        finish_script(game)
        game.tick(20)
        assert game.read("wOWTurboAManual") == b"\x00"  # back in the overworld


def text_frames(game, **writes):
    """Call OWTurboA_TextFrame per frame; return the calls that pressed A."""
    base = {"wTextboxFrame": bytes((TURBO_A,)), "wScriptRunning": b"\x01",
            "wBattleMode": b"\x00", "wOWTurboAManual": b"\x00",
            "wOWTurboATimer": b"\x00", "hJoyDown": b"\x00"}
    base.update(writes)
    presses = []
    for n in range(1, 25):
        regs = game.call("OWTurboA_TextFrame", writes=base if n == 1 else
                         {"hJoyDown": base["hJoyDown"]})
        if regs["carry"]:
            presses.append(n)
    return presses


def test_text_frame_presses_a_every_8_idle_frames(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert text_frames(game) == [8, 16, 24]


@pytest.mark.parametrize("writes", (
    {"wTextboxFrame": b"\x00"},  # option off
    {"wScriptRunning": b"\x00"},  # not a script's text
    {"wBattleMode": b"\x01"},  # battle text
    {"wOWTurboAManual": b"\x01"},  # the player took over
    {"hJoyDown": b"\x01"},  # A held: a real press advances it
))
def test_text_frame_never_presses(town_state, writes):
    with Game() as game:
        game.load_state(town_state)
        assert text_frames(game, **writes) == []


def test_any_other_button_hands_the_yes_no_box_back(changer_state):
    with Game() as game:
        game.load_state(changer_state)
        turbo_on(game)
        open_gender_changer_box(game)
        game.gb.button_press("select")
        try:
            game.tick(30)
        finally:
            game.gb.button_release("select")
        game.tick(90)
        assert "YesNoToScriptVar" not in game.hits  # still waiting for the player
        game.press("b", 2, 20)  # B answers No
        assert "YesNoToScriptVar" in game.hits
        assert game.read("wScriptVar") == b"\x00"
        finish_script(game)
        assert game.read("wPlayerGender")[0] & 1 == 0
