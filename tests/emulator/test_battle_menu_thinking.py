"""The trainer AI thinks behind the open battle menu (BattleMenu, BattleMenuThinkingJoypad).

Each case runs BattleTurn in real frames, interrupts on, until an option is chosen."""

import pytest

from battle_lab import Lab, Mon, base_battle, battle_const
from harness import Game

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
HOOKS = ("OpenTrainerBattleMenu", "BattleMenuThinkingPress", "ResumeTrainerBattleMenu", "BattleMenu.next", "LoadBattleMenu",
         "DisplayEnemyTypes", "ShowBattleTypeChart", "ParsePlayerAction")


@pytest.fixture(scope="module")
def live():
    state = base_battle()
    with Game() as game:
        lab = Lab(game, state)
        for name in HOOKS:
            game.hook(name)
        yield lab
        lab.unpatch()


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
        self.game.gb.register_file.SP, self.game.gb.register_file.PC = top - 2, 0x140
        self.frames = 0

    def tick(self, frames=1):
        for _ in range(frames):
            self.game._tick(1)
        self.frames += frames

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
        return self.game.read_raw("wBattleMenuThinking")[0] == THINKING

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
    assert turn.frames <= 10 and turn.thinking()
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
