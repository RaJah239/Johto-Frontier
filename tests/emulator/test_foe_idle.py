"""The foe's pic loops its animation while the player picks a command or a move
(FoeIdle_*), stops when the turn starts, and never runs with the battle scene off."""

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

BATTLE_SCENE = 1 << 7  # wOptions: battle scene off
PIC_ROWS, PIC_COLS = range(0, 7), range(12, 19)


def foe_pic(game):
    """Tile numbers and attributes (VRAM bank) the foe pic is showing."""
    return tuple((game.gb.memory[bank, 0x9800 + y * 32 + x])
                 for bank in (0, 1) for y in PIC_ROWS for x in PIC_COLS)


def watch_foe(game, frames=300, step=3):
    seen = {foe_pic(game)}
    for _ in range(frames // step):
        game.tick(step)
        seen.add(foe_pic(game))
    return seen


def test_foe_loops_at_the_battle_menu(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        assert game.read("wFoeIdleActive") == b"\x01"
        assert len(watch_foe(game)) > 2  # more than the base pic


def test_foe_keeps_looping_in_move_selection(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        game.press("a", MENU_PRESS_FRAMES, 60)  # Fight
        assert game.read("wFoeIdleActive") == b"\x01"
        assert len(watch_foe(game)) > 2
        game.press("b", MENU_PRESS_FRAMES, 60)  # back to the battle menu
        assert game.read("wFoeIdleActive") == b"\x01"


def player_pic_attrs(game):
    # the attributes the screen shows (VRAM bank 1 of the BG map)
    return [game.gb.memory[1, 0x9800 + y * 32 + x] for y in range(4, 12) for x in range(10)]


def test_backing_out_of_the_move_menu_keeps_the_player_pic_palette(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0x81)
        game.write("wBattleWeather", b"\x00")
        game.tick(60)
        game.press("a", MENU_PRESS_FRAMES, 60)
        game.press("b", MENU_PRESS_FRAMES, 120)
        before = player_pic_attrs(game)
        for _ in range(3):
            game.press("a", MENU_PRESS_FRAMES, 60)  # Fight
            game.press("b", MENU_PRESS_FRAMES, 120)  # back: the move box's palette must not stay
            assert player_pic_attrs(game) == before


def foe_cells_off_base_pic(game):
    """Foe pic cells that show a tile outside the base pic ($00-$30) from VRAM
    bank 0: animation-frame tile numbers shown with the base pic's attributes
    are junk for the frames they are on screen."""
    bad = 0
    for y in PIC_ROWS:
        for x in PIC_COLS:
            tile = game.gb.memory[0, 0x9800 + y * 32 + x]
            attr = game.gb.memory[1, 0x9800 + y * 32 + x]
            if not attr & 8 and tile > 0x30:
                bad += 1
    return bad


def test_leaving_move_selection_never_shows_junk_foe_tiles(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0xF9)  # LUGIA: big frames
        game.tick(60)
        game.press("a", MENU_PRESS_FRAMES, 60)  # Fight
        game.press("down", MENU_PRESS_FRAMES, 30)  # a move with no animation of its own on the foe
        menu = game.save_state()
        for key in ("b", "a"):  # back out, or use the move
            for delay in (0, 13, 37, 61):  # exit at different animation phases
                game.load_state(menu)
                game.tick(delay)
                # Hold it a few frames (a shorter tap can miss a joypad read),
                # checking every frame from the press on.
                game.gb.button_press(key)
                for frame in range(40):
                    if frame == MENU_PRESS_FRAMES:
                        game.gb.button_release(key)
                    game.tick(1)
                    assert foe_cells_off_base_pic(game) == 0, (key, delay)
                if key == "a":  # the move was used: the turn stopped the loop
                    assert game.read("wFoeIdleActive") == b"\x00", delay


def test_foe_loop_stops_when_the_turn_starts(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 4)  # first move
        assert game.read("wFoeIdleActive") == b"\x00"


FOE_IDLE_OFF = 0x80  # wTextboxFrame bit 7: 0 = On


def test_foe_idle_option_defaults_on(town_state):
    with Game() as game:
        game.load_state(town_state)
        assert game.read("wTextboxFrame")[0] & FOE_IDLE_OFF == 0


def test_foe_does_not_loop_with_the_option_off(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wTextboxFrame", bytes((game.read("wTextboxFrame")[0] | FOE_IDLE_OFF,)))
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        assert game.read("wFoeIdleActive") == b"\x00"
        assert len(watch_foe(game, 120)) == 1


def test_option_toggles_on_left_or_right(town_state):
    D_RIGHT, D_LEFT = 0x10, 0x20
    with Game() as game:
        game.load_state(town_state)
        frame = game.read("wTextboxFrame")[0] & 7
        for press, off in ((D_RIGHT, True), (D_LEFT, False), (0, False)):
            game.gb.memory[game.symbol("hJoyPressed")[1]] = press
            call_rom_routine(game, "Options_FoeIdleAnim")
            value = game.read("wTextboxFrame")[0]
            assert bool(value & FOE_IDLE_OFF) == off
            assert value & 7 == frame  # the textbox frame is untouched


def test_frame_option_keeps_the_foe_idle_setting(town_state):
    D_RIGHT = 0x10
    with Game() as game:
        game.load_state(town_state)
        game.write("wTextboxFrame", b"\x82")  # Off, frame 3
        game.gb.memory[game.symbol("hJoyPressed")[1]] = D_RIGHT
        call_rom_routine(game, "Options_Frame")
        assert game.read("wTextboxFrame") == b"\x83"
        game.write("wTextboxFrame", b"\x87")  # frame 8 wraps to 1, still Off
        call_rom_routine(game, "Options_Frame")
        assert game.read("wTextboxFrame") == b"\x80"


def test_foe_holds_still_when_asleep_or_paralyzed(town_state):
    PSN, SLP, PAR = 0x08, 0x02, 0x40
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        for status, loops in ((PAR, False), (SLP, False), (PSN, True), (0, True)):
            game.write("wEnemyMonStatus", bytes((status,)))
            game.press("a", MENU_PRESS_FRAMES, 60)  # Fight, then back: the menu restarts
            game.press("b", MENU_PRESS_FRAMES, 60)  # the loop and checks the foe again
            assert (game.read("wFoeIdleActive") == b"\x01") == loops, status


def test_foe_does_not_loop_with_battle_scene_off(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions", bytes((game.read("wOptions")[0] | BATTLE_SCENE,)))
        start_wild_battle(game, enemy_species=0xD9)
        game.tick(60)
        assert game.read("wFoeIdleActive") == b"\x00"
        assert len(watch_foe(game, 120)) == 1
