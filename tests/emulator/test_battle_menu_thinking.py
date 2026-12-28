"""The trainer AI thinks behind the open battle menu (BattleMenu, BattleMenuThinkingJoypad).

Each case runs BattleTurn in real frames, interrupts on, until an option is chosen."""

import re

import pytest

from battle_lab import Lab, Mon, base_battle, battle_const
from harness import MOVES, ROOT, Game

BULKY = {"HP": 252, "Defense": 128, "SpclDef": 128}
FAST = {"Speed": 252, "SpclAtk": 252}


def wall(species, *moves):
    return Mon(species, *moves, item="LEFTOVERS", evs=BULKY)


# a long decision (over 2 seconds): nothing wins, six mons to compare
WALLS = [wall("MILOTIC", "RECOVER", "TOXIC", "SURF", "PROTECT"), wall("UMBREON", "TOXIC", "REST", "PURSUIT", "CONFUSE_RAY"),
         wall("SNORLAX", "CURSE", "REST", "BODY_SLAM", "SLEEP_TALK"), wall("CLEFABLE", "CALM_MIND", "SOFTBOILED", "MOONBLAST", "SUBSTITUTE"),
         wall("BLISSEY", "TOXIC", "SOFTBOILED", "SEISMIC_TOSS", "PROTECT"), wall("SKARMORY", "SPIKES", "TOXIC", "DRILL_PECK", "REST")]
SETTERS = [Mon("CELEBI", "NASTY_PLOT", "GIGA_DRAIN", "LEECH_SEED", "RECOVER", item="LEFTOVERS", evs=BULKY),
           Mon("DRAGONITE", "DRAGON_DANCE", "OUTRAGE", "EARTHQUAKE", "EXTREMESPEED", item="LEFTOVERS", evs=FAST)]
SHORT = [Mon("ALAKAZAM", "PSYCHIC_M", "SHADOW_BALL", evs=FAST)], [Mon("GARCHOMP", "EARTHQUAKE", "OUTRAGE", evs=FAST)]
DECISION = ("wCurEnemyMove", "wCurEnemyMoveNum", "wAITeleportPlan", "wEnemySwitchMonIndex", "wEnemyIsSwitching")
THINKING = 0x80  # BATTLE_MENU_THINKING
FIGHT, QUIT, PKMN, INFO = 1, 2, 3, 4
HOOKS = ("PrepareThinkingMoveList", "OpenTrainerBattleMenu", "BattleMenuThinkingPress", "ResumeTrainerBattleMenu", "BattleMenu.next", "LoadBattleMenu",
         "DisplayEnemyTypes", "ShowBattleTypeChart", "ParsePlayerAction", "MoveSelectionScreen",
         "MoveSelectionScreen.interpret_joypad", "MoveSelectionScreen.use_move", "MoveSelectionScreen.start_swap",
         "MoveSelectionScreen.no_pp_left", "MoveSelectionScreen.move_disabled", "MoveSelectionScreen.taunted",
         "MoveSelectionScreen.vest", "MoveSelectionScreen.skip2",
         "CheckPlayerHasUsableMoves.force_struggle", "ShowBattleMoveInfo", "BattleMenu", "DetermineMoveOrder")


@pytest.fixture(scope="module")
def live():
    state = base_battle()
    with Game() as game:
        lab = Lab(game, state)
        for name in HOOKS:
            game.hook(name)
        yield lab
        lab.unpatch()


def battle_const_equ(name):
    """A DEF name EQU number of battle_constants.asm."""
    text = (ROOT / "constants/battle_constants.asm").read_text(encoding="utf-8")
    return int(re.search(rf"^DEF {name}\s+EQU (\d+)", text, re.M).group(1))


class Turn:
    """BattleTurn from its first instruction. Buttons are held between press() and release()."""

    def __init__(self, lab, player=SETTERS, enemy=WALLS, **fields):
        self.lab, self.game, self.mem = lab, lab.game, lab.game.gb.memory
        for button in ("a", "b", "start", "select", "up", "down", "left", "right"):
            self.game.gb.button_release(button)
        lab.setup(player, enemy, **{"seen": 0b111111, **fields})
        self.game.hits.clear()
        bank, address = self.game.symbol("BattleTurn")
        top = self.game.symbol("wStackTop")[1]
        self.mem[self.game.symbol("wStackBottom")[1]:top - 2] = [0xA5] * (top - 2 - self.game.symbol("wStackBottom")[1])
        self.mem[0, 0x140:0x144] = [0xFB, 0xC3, address & 0xFF, address >> 8]  # ei, then jp
        self.mem[0x2000] = self.mem[self.game.symbol("hROMBank")[1]] = bank
        self.mem[0xFF70] = 1
        # (the save state may be in the middle of a sprite update, which this jump abandons, and
        # remembers the buttons held then: they are all released, as above)
        for name in ("hOAMUpdate", "hJoypadDown", "hJoypadPressed", "hJoypadReleased", "hJoyDown", "hJoyPressed",
                     "hJoyReleased", "hJoyLast"):
            self.mem[self.game.symbol(name)[1]] = 0
        self.game.gb.register_file.SP, self.game.gb.register_file.PC = top - 2, 0x140
        self.frames = 0

    def tick(self, frames=1):
        for _ in range(frames):
            self.game._tick(1)
        self.frames += frames
        return self

    def until(self, name, limit=400):
        for _ in range(limit):
            if name in self.game.hits:
                return self
            self.tick()
        raise AssertionError(f"{name} not reached")

    def open(self):
        return self.until("BattleMenuThinkingPress", 20)

    def tap(self, button, frames=3):
        self.game.gb.button_press(button)
        self.tick(frames)
        self.game.gb.button_release(button)
        self.tick(frames)
        return self

    def thinking(self):
        return bool(self.game.read_raw("wBattleMenuThinking")[0] & THINKING)

    def list_open(self):
        """The move list is open while the AI thinks."""
        return self.game.read_raw("wBattleMenuThinking")[0] == THINKING | 1 << battle_const_equ("BATTLE_MENU_LIST_F")

    def list_cursor(self, tile="▶"):
        """The list's cursor as the player sees it: move slots (from 0)."""
        code = {"▶": 0xED, "▷": 0xEC}[tile]
        return [slot for slot in range(4) if self.mem[0, 0x9800 + 32 * (13 + slot) + 5] == code]

    def screen(self):
        """What the player sees: BG tiles and attributes, the sprites on screen, their colors and tiles."""
        cells = lambda bank: [bytes(self.mem[bank, 0x9800 + 32 * y:0x9814 + 32 * y]) for y in range(18)]
        sprites = [bytes(self.mem[0xFE00 + 4 * n:0xFE04 + 4 * n]) for n in range(40)]
        shown = {n: sprite for n, sprite in enumerate(sprites) if 0 < sprite[0] < 160}
        looks = {}
        for n, (_, _, tile, flags) in shown.items():
            colors = []
            for at in range(8 * (flags & 7), 8 * (flags & 7) + 8):
                self.mem[0xFF6A] = at
                colors.append(self.mem[0xFF6B])
            looks[n] = bytes(self.mem[flags >> 3 & 1, 0x8000 + 16 * tile:0x8010 + 16 * tile]), bytes(colors)
        return {"tiles": cells(0), "attributes": cells(1), "sprites": shown, "looks": looks}

    def cursor(self, tile="▶"):
        """(column, row) of the cursor as the player sees it, in the BG map."""
        code = {"▶": 0xED, "▷": 0xEC}[tile]
        return [(x, y) for y, row in enumerate((14, 16), 1) for x, col in enumerate((8, 14), 1)
                if self.mem[0, 0x9800 + 32 * row + col] == code]

    def choice(self):
        self.until("BattleMenu.next")
        return self.game.read_raw("wBattleMenuCursorPosition")[0]

    def decision(self):
        seed = self.game.symbol("hRandomState")[1]
        return [self.game.read_raw(name)[0] for name in DECISION] + list(self.mem[seed:seed + 4])


def thought_first(lab, player, enemy):
    """The decision without any menu, interrupts off, as BattleTurn used to make it."""
    lab.setup(player, enemy, seen=0b111111)
    lab.think()
    seed = lab.game.symbol("hRandomState")[1]
    return [lab.game.read_raw(name)[0] for name in DECISION] + list(lab.game.gb.memory[seed:seed + 4])


MASHING = {
    "nothing": (),
    "a at once": (("a", 0),),
    "cursor all over": tuple((button, 7) for button in ("down", "right", "up", "left") * 5),
    "every button": (("down", 5), ("select", 9), ("start", 3), ("b", 4), ("a", 8), ("up", 2)),
    "b then a": (("b", 11), ("a", 11)),
}


@pytest.mark.parametrize("mashing", MASHING)
@pytest.mark.parametrize("teams", [(SETTERS, WALLS), (WALLS[2:], SETTERS), SHORT], ids=["long", "setup", "short"])
def test_the_buttons_pressed_meanwhile_never_change_the_ais_choice(live, teams, mashing):
    expected = thought_first(live, *teams)
    turn = Turn(live, *teams).open()
    for button, wait in MASHING[mashing]:
        turn.tap(button).tick(wait)
    turn.until("ResumeTrainerBattleMenu")
    assert turn.decision() == expected


def test_the_menu_opens_before_the_ai_has_thought(live):
    turn = Turn(live).open()
    assert turn.frames <= 13 and turn.thinking()  # (4 or 5 of them prepare the move list)
    turn.tick(4)
    assert turn.cursor() == [(1, 1)]
    turn.until("ResumeTrainerBattleMenu")
    assert turn.frames > 60  # (long enough for the other tests to press buttons meanwhile)


def test_the_cursor_moves_while_the_ai_thinks(live):
    turn = Turn(live).open()
    turn.tick(4)
    for button, at in (("down", (1, 2)), ("right", (2, 2)), ("up", (2, 1)), ("up", (2, 2)), ("left", (1, 2)), ("b", (2, 2))):
        turn.game.gb.button_press(button)
        turn.tick(4)
        turn.game.gb.button_release(button)
        assert turn.cursor() == [at], button
        turn.tick(2)
    assert turn.thinking()
    # and it stays there once the AI is done
    turn.until("ResumeTrainerBattleMenu").tick(12)
    assert turn.cursor() == [(2, 2)]
    assert "BattleMenu.next" not in turn.game.hits
    turn.tap("up")
    turn.tick(4)
    assert turn.cursor() == [(2, 1)]


@pytest.mark.parametrize("moves, position", [((), FIGHT), (("right",), QUIT), (("down",), PKMN), (("b",), INFO)])
def test_an_early_press_chooses_the_option_under_the_cursor(live, moves, position):
    turn = Turn(live).open()
    for button in moves:
        turn.tap(button)
    turn.tap("a")
    if position == FIGHT:  # (the move list opens instead: see below)
        assert turn.thinking() and turn.list_open()
    else:
        assert turn.thinking() and len(turn.cursor("▷")) == 1 and turn.cursor() == []
    turn.tap("down").tap("right")  # too late
    assert turn.choice() == position
    assert turn.game.read_raw("wBattleMenuPress") == b"\0"


def test_a_press_as_the_menu_opens_counts(live):
    turn = Turn(live)
    turn.tick(2)
    turn.game.gb.button_press("a")
    assert turn.choice() == FIGHT


def test_start_goes_to_the_party_when_the_ai_is_done(live):
    assert Turn(live).open().tap("start").choice() == PKMN


def test_start_and_up_still_open_the_type_chart(live):
    turn = Turn(live).open().tap("start")
    turn.game.gb.button_press("up")
    turn.until("ShowBattleTypeChart")
    turn.game.gb.button_release("up")
    assert "BattleMenu.next" not in turn.game.hits


def test_select_shows_the_enemys_types_when_the_ai_is_done(live):
    turn = Turn(live).open().tap("select")
    assert "DisplayEnemyTypes" not in turn.game.hits  # (the simulation has the battle structs)
    turn.until("DisplayEnemyTypes").tick(20)
    assert "BattleMenu.next" not in turn.game.hits
    assert turn.tap("a").choice() == FIGHT


def test_a_button_held_as_the_ai_finishes_moves_the_cursor_once(live):
    turn = Turn(live).open()
    turn.tick(30)
    turn.game.gb.button_press("down")
    turn.until("ResumeTrainerBattleMenu").tick(12)
    assert turn.cursor() == [(1, 2)]


def test_the_cursor_starts_on_the_last_option(live):
    turn = Turn(live, wBattleMenuCursorPosition=PKMN).open()
    turn.tick(4)
    assert turn.cursor() == [(1, 2)]
    assert turn.tap("a").choice() == PKMN


def test_a_locked_in_player_gets_no_menu_and_the_ai_still_thinks(live):
    expected = thought_first(live, *SHORT)
    turn = Turn(live, *SHORT, wPlayerSubStatus4=1 << battle_const("SUBSTATUS_RECHARGE"))
    turn.until("ParsePlayerAction")
    assert not {"OpenTrainerBattleMenu", "LoadBattleMenu"} & turn.game.hits
    assert turn.decision()[0] in turn.game.read_raw("wEnemyMonMoves", 4) and expected[0]
    assert turn.game.read_raw("wBattleMenuThinking") == b"\0"


def test_a_wild_battle_opens_the_ordinary_menu(live):
    turn = Turn(live, *SHORT, wBattleMode=1)
    turn.until("LoadBattleMenu", 30)
    assert "OpenTrainerBattleMenu" not in turn.game.hits
    turn.tick(12)
    assert turn.tap("a").choice() == FIGHT


def test_thinking_behind_the_menu_leaves_the_stack_room(live):
    turn = Turn(live).open()
    turn.until("ResumeTrainerBattleMenu")
    bottom, top = (live.game.symbol(name)[1] for name in ("wStackBottom", "wStackTop"))
    used = top - next(at for at in range(bottom, top) if turn.mem[at] != 0xA5)
    # (a wild battle in the grass reaches BattleTurn with 36 of the 256 bytes in use)
    assert used <= 160


# The move list, opened while the AI thinks (engine/battle/thinking_list.asm)

def rotated(team, n):
    return team[n:] + team[:n]


VARIED = [Mon("STARMIE", "SURF", "COUNTER", "HIDDEN_POWER", "RECOVER", item="LIFE_ORB", evs=FAST)] + SETTERS
ODD = [Mon("MACHAMP", "SEISMIC_TOSS", "FLAIL", "SUPER_FANG", "RETURN", evs=FAST)] + SETTERS
WEATHER = [Mon("ZAPDOS", "THUNDER", "HURRICANE", "MIRROR_COAT", "VOLT_SWITCH", evs=FAST)] + SETTERS
# (player, enemy, fields): matchups the AI thinks about long enough to look at every move
SCREENS = {
    "varied": (VARIED, rotated(WALLS, 5), {}),
    "odd damage": (ODD, rotated(WALLS, 2), {}),  # (Super Fang played out when it lands, F84: WALLS was too short)
    "rain": (WEATHER, rotated(WALLS, 2), {"wBattleWeather": 1}),
    "sun": (WEATHER, rotated(WALLS, 2), {"wBattleWeather": 2}),
    "snow at night": (WEATHER, rotated(WALLS, 2), {"wBattleWeather": 4, "wBattleTint": 2}),
    "disabled": (SETTERS, WALLS, {"wPlayerDisableCount": 0x23}),
    "no pp": ([Mon("CELEBI", "NASTY_PLOT", "GIGA_DRAIN", "LEECH_SEED", "RECOVER", pp=[0, 3, 0, 1], evs=BULKY)] + SETTERS, rotated(WALLS, 3), {}),
    "two moves": ([Mon("CELEBI", "GIGA_DRAIN", "RECOVER", evs=BULKY)] + SETTERS, rotated(WALLS, 3), {}),
    "one move": ([wall("SKARMORY", "DRILL_PECK")] + WALLS[:4], rotated(WALLS, 5), {}),
    "transformed": (SETTERS, WALLS, {"wPlayerSubStatus5": 1 << battle_const("SUBSTATUS_TRANSFORMED"),
                              "wBattleMonMoves": [MOVES[m] for m in ("SURF", "REST", "BODY_SLAM", "CURSE")],
                              "wBattleMonPP": (5, 5, 5, 5)}),
}


def set_info(on):
    """Battle Info (DAMAGE_INFO_F) on or off, as a field for Turn."""
    return {"wTextboxFlags": on << 6}


def normal_list(turn):
    """The usual way: wait for the AI, then choose Fight."""
    turn.until("ResumeTrainerBattleMenu").tick(6)
    turn.tap("a", 4).until("MoveSelectionScreen.interpret_joypad").tick(8)
    return turn


def early_list(turn):
    turn.open().tap("a")
    assert turn.list_open()
    return turn


@pytest.mark.parametrize("info", [0, 1], ids=["info off", "info on"])
@pytest.mark.parametrize("name", SCREENS)
def test_every_move_looks_as_in_the_usual_list(live, name, info):
    player, enemy, fields = SCREENS[name]
    fields = {**fields, **set_info(info)}
    count = 4 if name == "transformed" else len(player[0].moves)
    turn = normal_list(Turn(live, player, enemy, **fields))
    usual = []
    for slot in range(count):
        assert turn.list_cursor() == [slot]
        usual.append(turn.screen())
        turn.tap("down", 6).tick(4)
    assert turn.list_cursor() == [0]  # (wrapped)

    turn = early_list(Turn(live, player, enemy, **fields))
    for slot in range(count):
        assert turn.list_open() and turn.list_cursor() == [slot]
        seen = turn.screen()
        for part in usual[slot]:
            assert seen[part] == usual[slot][part], (slot, part)
        turn.tap("down", 2)
    assert turn.list_cursor() == [0]
    turn.tap("up", 2)
    assert turn.list_open() and turn.list_cursor() == [count - 1]
    assert turn.screen() == usual[-1]
    # and the usual screen takes over without any change
    turn.until("ResumeTrainerBattleMenu")
    while "MoveSelectionScreen.interpret_joypad" not in turn.game.hits:
        turn.tick()
        assert turn.screen() == usual[-1], turn.frames
    for _ in range(12):
        turn.tick()
        assert turn.screen() == usual[-1], turn.frames
    if count > 1:
        turn.tap("up", 5).tick(4)
        assert turn.list_cursor() == [count - 2]


PRESSES = ("a", "b", "select", "start")
OUTCOMES = ("MoveSelectionScreen.use_move", "MoveSelectionScreen.start_swap", "ShowBattleMoveInfo",
            "MoveSelectionScreen.no_pp_left", "MoveSelectionScreen.move_disabled", "MoveSelectionScreen.skip2")
STATE = ("wCurMoveNum", "wCurPlayerMove", "wSwappingMove", "wNumFleeAttempts", "wBattleMenuCursorPosition",
         "wBattlePlayerAction", "wCurrentBattleWindow", "wWindowStackSize")


def outcome(turn):
    """What a button did in the list, once the AI was done."""
    turn.tick(24)
    return ({name for name in OUTCOMES if name in turn.game.hits}, [turn.game.read_raw(name)[0] for name in STATE],
            turn.game.read_raw("wBattleMonMoves", 4), turn.game.read_raw("wBattleMonPP", 4))


@pytest.mark.parametrize("button", PRESSES)
@pytest.mark.parametrize("moves", [(), ("down",), ("up",), ("down", "down", "up")], ids=lambda moves: "-".join(moves) or "still")
def test_an_early_button_does_what_it_does_in_the_usual_list(live, moves, button):
    turn = normal_list(Turn(live))
    for move in moves:
        turn.tap(move, 6)
    usual = outcome(turn.tap(button))
    turn = early_list(Turn(live))
    for move in moves:
        turn.tap(move)
    turn.tap(button)
    assert turn.list_open()
    cursor = turn.list_cursor("▷" if button == "a" else "▶")
    assert len(cursor) == 1
    turn.tap("down").tap("b")  # too late
    assert turn.list_cursor("▷" if button == "a" else "▶") == cursor
    assert not set(OUTCOMES) & turn.game.hits
    turn.until("MoveSelectionScreen.interpret_joypad")
    assert outcome(turn) == usual


BLOCKED = {
    "no pp": ({}, "MoveSelectionScreen.no_pp_left"),
    "disabled": ({"wPlayerDisableCount": 0x13}, "MoveSelectionScreen.move_disabled"),
    "taunt": ({"wPlayerTauntCount": 3}, "MoveSelectionScreen.taunted"),  # (N6: its own message)
    "assault vest": ({}, "MoveSelectionScreen.vest"),  # (N7: blocked in the menu, like Taunt)
}


@pytest.mark.parametrize("name", BLOCKED)
def test_a_move_that_cant_be_used_gets_its_usual_message(live, name):
    fields, label = BLOCKED[name]
    player = [Mon("CELEBI", "NASTY_PLOT", "GIGA_DRAIN", "LEECH_SEED", "RECOVER", evs=BULKY,
                  pp=[0 if name == "no pp" else 5, 5, 5, 5], item="ASSAULT_VEST" if name == "assault vest" else None)] + SETTERS
    turn = early_list(Turn(live, player, **fields)).tap("a")
    assert label not in turn.game.hits
    turn.until(label)
    assert "MoveSelectionScreen.skip2" not in turn.game.hits
    turn.game.hits.discard("MoveSelectionScreen")
    for _ in range(12):  # past the message, back to the list
        turn.tap("b", 5)
        if "MoveSelectionScreen" in turn.game.hits:
            break
    turn.tick(12)
    assert turn.list_cursor() == [0]


@pytest.mark.parametrize("fields", [{"wBattleMonPP": (0, 0, 0, 0)}, {"wBattleMonPP": (0, 5, 0, 0), "wPlayerDisableCount": 0x23}],
                         ids=["no pp", "disabled"])
def test_struggle_waits_for_the_ai_as_before(live, fields):
    turn = Turn(live, **fields).open().tap("a")
    assert turn.thinking() and not turn.list_open() and turn.cursor("▷") == [(1, 1)]
    turn.until("CheckPlayerHasUsableMoves.force_struggle")
    assert turn.game.read_raw("wBattleMenuList") == b"\0"


def test_encore_waits_for_the_ai_as_before(live):
    turn = Turn(live, wPlayerSubStatus5=1 << battle_const("SUBSTATUS_ENCORED"), wLastPlayerMove="GIGA_DRAIN").open().tap("a")
    assert not turn.list_open()
    turn.until("DetermineMoveOrder")
    assert "MoveSelectionScreen" not in turn.game.hits


LIST_MASHING = {
    "fight": (),
    "fight and a move": (("a", 0),),
    "up and down": (("down", 1), ("up", 0), ("up", 3)) * 6,
    "b": (("down", 2), ("b", 0)),
    "select": (("select", 2), ("down", 0), ("a", 0)),
    "start": (("up", 2), ("start", 0)),
}


@pytest.mark.parametrize("mashing", LIST_MASHING)
@pytest.mark.parametrize("teams", [(SETTERS, WALLS), (WALLS[2:], SETTERS), (VARIED, rotated(WALLS, 5))], ids=["long", "setup", "varied"])
def test_the_list_never_changes_the_ais_choice(live, teams, mashing):
    expected = thought_first(live, *teams)
    turn = early_list(Turn(live, *teams))
    for button, wait in LIST_MASHING[mashing]:
        if turn.thinking():
            turn.tap(button).tick(wait)
    turn.until("ResumeTrainerBattleMenu")
    assert turn.decision() == expected


# scratch that preparing the list may leave changed: math, far calls, the joypad, sound, the frame and timers
SCRATCH = ("hTempBank", "hROMBank", "hROMBankBackup", "hFarCallSavedA", "hFarCallSavedL", "hFarCallSavedH", "wFarCallBC", "wBattleMenuList")


@pytest.mark.parametrize("info", [0, 1], ids=["info off", "info on"])
@pytest.mark.parametrize("name", SCREENS)
def test_preparing_the_list_changes_nothing_else(live, name, info):
    player, enemy, fields = SCREENS[name]
    live.setup(player, enemy, **{**fields, **set_info(info)})
    game, mem = live.game, live.game.gb.memory
    live.run("LoadTilemapToTempTilemap")
    regions = ((0, 0xC100, 0xCFFF), (1, 0xD000, 0xDFFF), (5, 0xD000, 0xDFFF), (7, 0xD000, 0xDFFF), (0, 0xFF80, 0xFFFE))
    read = lambda: [bytes(mem[start:end]) if start >= 0xFF80 else bytes(mem[bank, start:end]) for bank, start, end in regions]
    before = read()
    live.run("PrepareThinkingMoveList")
    assert game.read_raw("wBattleMenuList") == b"\1"
    after = read()
    allowed = {game.symbol(symbol)[1] + n for symbol in SCRATCH for n in range(2 if symbol == "wFarCallBC" else 1)}
    math = game.symbol("hMultiplicand")[1] - 1
    allowed |= set(range(math, math + 10)) | {game.symbol("hCGBPalUpdate")[1], game.symbol("hBGMapMode")[1]}
    palette = game.symbol("wMoveIconSavedPalette")[1]
    changed = [(bank, hex(start + n)) for (bank, start, _), old, new in zip(regions, before, after)
               for n in range(len(old)) if old[n] != new[n] and start + n not in allowed
               and not (bank == 5 and palette <= start + n < palette + 8)]
    assert changed == []


def test_the_list_is_sent_within_one_vblank(live):
    """Video memory can only be written until line 153 ends, and no VBlank (so no music) may be missed."""
    lines = []
    live.game.gb.hook_register(*live.game.symbol("MoveListSend.sent"), lambda _: lines.append(live.game.gb.memory[0xFF44]), None)
    try:
        for name in ("odd damage", "snow at night", "transformed"):
            player, enemy, fields = SCREENS[name]
            turn = early_list(Turn(live, player, enemy, **{**fields, **set_info(1)}))
            counter = live.game.symbol("hVBlankCounter")[1]
            while turn.thinking():
                before = turn.mem[counter]
                turn.tap("down", 1)
                # (a tap the thinking ends in reaches the menu's VBlank mode, which
                # does not count VBlanks; the list is sent only while thinking)
                if turn.thinking():
                    assert (turn.mem[counter] - before) % 256 == 2
    finally:
        live.game.gb.hook_deregister(*live.game.symbol("MoveListSend.sent"))
    assert len(lines) > 60 and min(lines) >= 144 and max(lines) <= 151


def test_the_ai_leaves_the_prepared_list_alone(live):
    turn = Turn(live, VARIED, rotated(WALLS, 5)).open()
    bank, start = live.game.symbol("wMoveListIconTiles")
    end = live.game.symbol("wMoveListCursor")[1]
    prepared = bytes(turn.mem[bank, start:end])
    turn.until("ResumeTrainerBattleMenu")
    assert bytes(turn.mem[bank, start:end]) == prepared and any(prepared)


@pytest.mark.parametrize("info", [0, 1], ids=["info off", "info on"])
def test_the_list_leaves_the_stack_room(live, info):
    for wait in range(3):
        turn = Turn(live, VARIED, rotated(WALLS, 5), **set_info(info)).open().tick(wait)
        turn = early_list(turn)
        while turn.thinking():
            turn.tap("down", 2)
            if not turn.thinking():
                break
        bottom, top = (live.game.symbol(name)[1] for name in ("wStackBottom", "wStackTop"))
        used = top - next(at for at in range(bottom, top) if turn.mem[at] != 0xA5)
        assert used <= 160
