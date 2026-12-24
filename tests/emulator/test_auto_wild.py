"""Auto wild battle prototype: the AI plays the lead mon through the real menus."""

import pytest

from battle_setup import start_wild_battle
from harness import MOVES, SPECIES, Game
from opening import reach_town
from test_battle import call_rom_routine

GROWL, TACKLE, HYPER_BEAM, SURF = (MOVES[m] for m in ("GROWL", "TACKLE", "HYPER_BEAM", "SURF"))
VULPIX, MAGIKARP = SPECIES["VULPIX"], SPECIES["MAGIKARP"]
AUTO_WILD = 0x80  # wOptions5 bit 7


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def lead_moves(game, moves):
    game.write("wPartyMon1Moves", list(moves))
    game.write("wPartyMon1PP", bytes((10, 10, 10, 10)))


def wait_for_stream(game):
    # the menu is drawn first; the AI queues its presses just before polling
    game.until(lambda: game.read("wInputType") == b"\xff", limit=120, step=1)


def pp(game):
    return list(game.read("wBattleMonPP", 4))


def test_ai_picks_the_strongest_move_and_presses_the_real_menus(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        assert game.read("wAutoWildActive") == b"\x01"
        assert game.read("wInputType") == b"\xff"  # stream running
        game.write("wBattleMonSpeed", b"\xff\xff")  # first to act
        game.write("wEnemyMonHP", b"\xff\x03")  # survives
        cursor_rows = []
        for _ in range(300):
            row = game.read("wMenuCursorY")[0]
            if row and (not cursor_rows or cursor_rows[-1] != row):
                cursor_rows.append(row)
            if pp(game)[2] == 9:
                break
            game.tick(1)
        # the cursor visibly walked from Growl down to Hyper Beam
        # (the last row is the chosen slot: the menu decrements it on A)
        assert cursor_rows[-2:] == [3, 2], cursor_rows
        assert pp(game) == [10, 10, 9, 10]
        # the AI keeps control: no real press was needed
        assert game.read("wAutoWildActive") == b"\x01"


def test_real_button_press_hands_control_back(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        assert game.read("wInputType") == b"\xff"
        game.press("b", 6, 0)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(400)
        # the AI never fought, and stays out of the next menus too
        assert pp(game) == [10, 10, 10, 10]
        assert game.read("wInputType") == b"\x00"


def test_wild_appeared_text_advances_without_a_press(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        # start_wild_battle presses A through the intro only while the AI is
        # unarmed; the AI arms at the start of the intro and no press is made
        start_wild_battle(game, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x01"  # armed and never taken over


BUTTONS = ("a", "b", "start", "select", "up", "down", "left", "right")


@pytest.mark.parametrize("button", BUTTONS)
def test_any_button_takes_over_from_the_menu_stream(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        game.press(button, 6, 0)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"


@pytest.mark.parametrize("button", BUTTONS)
def test_any_button_takes_over_while_text_waits(town_state, button):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (TACKLE, TACKLE, TACKLE, TACKLE))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\xff\x03")
        # the move runs and its text waits on the AI; press during the text
        game.until(lambda: pp(game)[0] == 9, limit=600, step=1)
        game.press(button, 1, 0)  # a one-frame tap is enough
        # the tap is noticed at the next check: the next menu is the player's
        game.tick(600)
        assert game.read("wAutoWildActive") == b"\x00"
        assert pp(game)[0] == 9  # the AI chose no second move


def test_level_up_stats_box_advances_without_a_press(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (TACKLE, 0, 0, 0))  # room for new moves
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.write("wEnemyMonLevel", b"\x32")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=6000)
        assert game.read("wPartyMon1Level")[0] > 5  # it levelled up and the battle ended


def test_learning_a_move_with_full_moves_gives_the_player_control(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (TACKLE, GROWL, HYPER_BEAM, SURF))  # all four slots full
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.hook("ForgetMove")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")  # one hit finishes it
        game.write("wEnemyMonLevel", b"\x32")  # a big EXP gain: levels with new moves
        game.until(lambda: "ForgetMove" in game.hits, limit=4000, step=1)
        # the AI let go before the "forget a move?" choice
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(300)
        assert "ForgetMove" in game.hits and game.read("wBattleMode") == b"\x01"  # still waiting on the player


def make_next_foe_shiny(game):
    """Make the wild foe shiny (MON_SHINY_F) as its battle intro starts."""
    def shiny(_):
        game.write("wEnemyMonUnownForm", b"\x80")
    game.gb.hook_register(*game.symbol("BattleStartMessage"), shiny, None)


def test_shiny_foe_gives_the_player_control(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        make_next_foe_shiny(game)
        start_wild_battle(game, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(400)
        assert pp(game) == [10, 10, 10, 10]  # the AI never fought


def test_manual_mode_leaves_the_menus_alone(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        start_wild_battle(game, menu_step=3)
        assert game.read("wAutoWildActive") == b"\x00"
        assert game.read("wInputType") == b"\x00"
        game.tick(300)
        assert pp(game) == [10, 10, 10, 10]


def press_option(game, button):
    game.gb.memory[game.symbol("hJoyPressed")[1]] = button
    call_rom_routine(game, "Options_WildEncounters")


def option_state(game):
    return (game.read("wOptions5")[0] & AUTO_WILD, game.read("wAutoWildRun")[0])


@pytest.mark.parametrize("button, start, expected", [
    (0x10, (0, 0), (AUTO_WILD, 0)),          # right: Manual -> Auto
    (0x10, (AUTO_WILD, 0), (AUTO_WILD, 1)),  # Auto -> Run
    (0x10, (AUTO_WILD, 1), (0, 0)),          # Run -> Manual
    (0x20, (0, 0), (AUTO_WILD, 1)),          # left: Manual -> Run
    (0x20, (AUTO_WILD, 1), (AUTO_WILD, 0)),  # Run -> Auto
    (0x20, (AUTO_WILD, 0), (0, 0)),          # Auto -> Manual
    (0x00, (AUTO_WILD, 1), (AUTO_WILD, 1)),  # no press: unchanged
], ids=["r-manual", "r-auto", "r-run", "l-manual", "l-run", "l-auto", "no-press"])
def test_wild_encounters_option_cycles_manual_auto_run(town_state, button, start, expected):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions5", bytes((start[0],)))
        game.write("wAutoWildRun", bytes((start[1],)))
        press_option(game, button)
        assert option_state(game) == expected
        assert game.read("wOptions5")[0] & ~AUTO_WILD == 0  # other options untouched


def test_run_setting_is_saved_with_the_options(town_state):
    with Game() as game:
        game.load_state(town_state)
        bank, address = game.symbol("sOptions5")
        game.write("wOptions5", bytes((AUTO_WILD,)))
        game.write("wAutoWildRun", b"\x01")
        call_rom_routine(game, "OpenSRAM", a=bank)
        call_rom_routine(game, "SaveOptions5", hl=address)
        game.write("wOptions5", b"\x00")
        game.write("wAutoWildRun", b"\x00")
        call_rom_routine(game, "LoadOptions5", hl=address)
        assert option_state(game) == (AUTO_WILD, 1)
        # an old save leaves other bytes after the check byte: that reads as "not Run"
        game.gb.memory[bank, address + 2] = 0xFF
        call_rom_routine(game, "LoadOptions5", hl=address)
        assert option_state(game) == (AUTO_WILD, 0)


def test_run_mode_starts_on_run_and_runs_away(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        game.write("wAutoWildRun", b"\x01")
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")  # a sure escape
        game.write("wEnemyMonSpeed", b"\x00\x01")
        wait_for_stream(game)
        cursor = []  # (menu position, cursor row and column) and the frame it began
        frames = 0
        while game.read("wBattleMode") == b"\x01" and frames < 1500:
            state = (game.read("wBattleMenuCursorPosition")[0],
                     game.read("wMenuCursorY")[0], game.read("wMenuCursorX")[0])
            if not cursor or cursor[-1][0] != state:
                cursor.append((state, frames))
            game.tick(1)
            frames += 1
        assert game.read("wBattleMode") == b"\x00", "it ran away"
        assert pp(game) == [10, 10, 10, 10]  # it never fought
        # the cursor starts on RUN (row 2, column 2) and never visits FIGHT or PKMN
        cells = [state[1:] for state, _ in cursor if state[1]]
        assert cells[0] == (2, 2), cursor
        assert (1, 1) not in cells and (2, 1) not in cells, cursor
        assert cursor[-1][0][0] == 4, cursor  # RUN


def test_run_mode_takes_over_on_any_button(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        game.write("wAutoWildRun", b"\x01")
        start_wild_battle(game, menu_step=3)
        wait_for_stream(game)
        game.press("start", 3, 0)
        assert game.read("wAutoWildActive") == b"\x00"
        game.tick(400)
        assert game.read("wBattleMode") == b"\x01"  # still in battle: the player's turn

# constants/battle_constants.asm BATTLETYPE_* order
BATTLETYPE_NORMAL, BATTLETYPE_CANLOSE, BATTLETYPE_FISH, BATTLETYPE_CONTEST, BATTLETYPE_TREE = 0, 1, 4, 5, 7


@pytest.mark.parametrize("battle_type, run, expected", [
    (BATTLETYPE_NORMAL, 0, 1),
    (BATTLETYPE_TREE, 0, 1),   # Headbutt
    (BATTLETYPE_TREE, 1, 2),
    (BATTLETYPE_FISH, 0, 1),   # fishing
    (BATTLETYPE_FISH, 1, 2),
    (BATTLETYPE_CANLOSE, 0, 0),
    (BATTLETYPE_CONTEST, 1, 0),
], ids=["normal", "tree-auto", "tree-run", "fish-auto", "fish-run", "canlose", "contest"])
def test_battle_start_arms_for_tree_and_fish_battles(town_state, battle_type, run, expected):
    with Game() as game:
        game.load_state(town_state)
        out = game.call("AutoWild_BattleStart", reads=[("wAutoWildActive", 1)], writes={
            "wOptions5": bytes((game.read("wOptions5")[0] | AUTO_WILD,)),
            "wAutoWildRun": bytes((run,)),
            "wBattleType": bytes((battle_type,)),
            "wBattleMode": b"\x01",  # WILD_BATTLE
            "wLinkMode": b"\x00",
        })
        assert out["wAutoWildActive"] == bytes((expected,))


def test_run_mode_runs_from_a_tree_battle(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        game.write("wAutoWildRun", b"\x01")
        # the grass battle becomes a Headbutt one before the AI decides to arm
        game.gb.hook_register(*game.symbol("InitEnemy"),
                              lambda _: game.write("wBattleType", bytes((BATTLETYPE_TREE,))), None)
        start_wild_battle(game, menu_step=3)
        assert game.read("wBattleType")[0] == BATTLETYPE_TREE
        assert game.read("wAutoWildActive") == b"\x02"
        game.write("wBattleMonSpeed", b"\xff\xff")  # a sure escape
        game.write("wEnemyMonSpeed", b"\x00\x01")
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=1500)
        assert pp(game) == [10, 10, 10, 10]  # it ran, never fought


def test_ai_advances_text_and_finishes_the_battle_without_presses(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\x00\x01")  # one hit finishes it
        game.write("wEnemyMonLevel", b"\x02")  # no level-up move prompt
        # no button is ever pressed from here: the AI picks, fights, and the
        # win text, EXP text and exit all advance by themselves
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=3000)
        assert game.read("wEnemyMonHP", 2) == b"\x00\x00"  # it was knocked out
        assert game.read("wOptions5")[0] & AUTO_WILD


def test_ai_advances_text_between_turns(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, TACKLE, HYPER_BEAM, GROWL))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\xff\x03")  # survives
        game.write("wEnemyMonMoves", [TACKLE] * 4)
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.hits.discard("BattleMenu")
        game.until(lambda: "BattleMenu" in game.hits, limit=1500, step=1)
        # a whole turn ran, text included, and the AI is still in charge
        assert pp(game)[2] == 9
        assert game.read("wAutoWildActive") == b"\x01"

def add_bench_mon(game, species, moves):
    """Copy the lead into slot 2 with another species and moves."""
    memory = game.gb.memory
    bank, base = game.symbol("wPartyMons")
    size = game.symbol("wPartyMon2")[1] - base
    mon = bytearray(memory[bank, base:base + size])
    moves_at = game.symbol("wPartyMon1Moves")[1] - base
    pp_at = game.symbol("wPartyMon1PP")[1] - base
    mon[0] = game.mon_id(species)
    mon[moves_at:moves_at + 4] = bytes(game.move_id(move) for move in moves)
    mon[pp_at:pp_at + 4] = bytes(10 if move else 0 for move in moves)
    memory[bank, base + size:base + 2 * size] = bytes(mon)
    for name in ("wPartyMonOTs", "wPartyMonNicknames"):
        bank, address = game.symbol(name)
        memory[bank, address + 11:address + 22] = bytes(memory[bank, address:address + 11])
    game.write("wPartySpecies", [game.read_species("wPartySpecies"), species, 0xFFFF])
    game.write("wPartyCount", b"\x02")


def test_ai_switches_out_of_a_bad_matchup(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, GROWL, GROWL, GROWL))  # can't hurt a Fire foe
        add_bench_mon(game, MAGIKARP, (SURF, 0, 0, 0))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        assert game.read_species("wEnemyMonSpecies") == VULPIX
        # no press: the AI goes to the party menu and sends the Water mon out
        game.until(lambda: game.read("wCurBattleMon") == b"\x01", limit=2500)
        assert game.read("wAutoWildActive") == b"\x01"


def test_ai_does_not_switch_when_it_can_knock_out(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (HYPER_BEAM, HYPER_BEAM, HYPER_BEAM, HYPER_BEAM))
        add_bench_mon(game, MAGIKARP, (SURF, 0, 0, 0))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        game.write("wEnemyMonHP", b"\x00\x01")  # one hit finishes it
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=3000)
        assert game.read("wCurBattleMon") == b"\x00"


def test_ai_picks_a_replacement_after_a_faint(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (GROWL, GROWL, GROWL, GROWL))
        game.write("wPartyMon1HP", b"\x00\x01")
        add_bench_mon(game, MAGIKARP, (SURF, 0, 0, 0))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, enemy_species=VULPIX, menu_step=3)
        game.write("wEnemyMonMoves", [TACKLE, 0, 0, 0])
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wEnemyMonSpeed", b"\xff\x00")
        game.write("wPlayerWrapCount", b"\x05")  # trapped: no voluntary switch
        # the lead faints; the AI answers "Use next?" and picks the Water mon
        game.until(lambda: game.read("wCurBattleMon") == b"\x01", limit=3500)
        assert game.read("wPartyMon1HP", 2) == b"\x00\x00"  # it really fainted
        assert game.read("wAutoWildActive") == b"\x01"

def test_ai_keeps_fighting_for_several_turns(town_state):
    with Game() as game:
        game.load_state(town_state)
        lead_moves(game, (TACKLE, TACKLE, TACKLE, TACKLE))
        game.write("wOptions5", bytes((game.read("wOptions5")[0] | AUTO_WILD,)))
        start_wild_battle(game, menu_step=3)
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonHP", b"\xff\x03")  # survives many hits
        game.write("wEnemyMonMoves", [GROWL, 0, 0, 0])
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.hits.discard("BattleMenu")
        for turn in range(3):
            game.hits.discard("BattleMenu")
            game.until(lambda: "BattleMenu" in game.hits, limit=1500, step=1)
            assert game.read("wAutoWildActive") == b"\x01"
        game.tick(300)
        assert pp(game)[0] <= 7  # three Tackles spent, with no press