"""Battle Tower room menu: Champ level is locked until the player is Champion."""

import pytest

from harness import Game
from opening import reach_town
from test_battle_tower_streak import event_index, row

CHAMPION_EVENT = "EVENT_PLAYER_IS_THE_POKEMON_LEAGUE_CHAMPION"
CHALLENGE_ELITE = 1
CHALLENGE_CHAMP = 2
CANCELLED = 0x0A


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


@pytest.fixture
def game(town):
    game, snapshot = town
    game.load_state(snapshot)
    return game


def set_champion(game, is_champion):
    flags = bytearray(game.read("wEventFlags", 0x100))
    idx = event_index(CHAMPION_EVENT)
    if is_champion:
        flags[idx // 8] |= 1 << (idx % 8)
    else:
        flags[idx // 8] &= ~(1 << (idx % 8))
    game.write("wEventFlags", bytes(flags))


def open_room_menu(game):
    """Queue a tiny script that calls BattleTowerRoomMenu and stop at its loop."""
    bank, address = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, address:address + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2)
                    if dispatch[i:i + 2] == pointer)

    fn_bank, fn_addr = game.symbol("BattleTowerRoomMenu")
    game.gb.memory[0, 0x104:0x109] = [
        opcode("callasm"), fn_bank, fn_addr & 0xFF, fn_addr >> 8, opcode("end")
    ]
    game.hits.discard("BattleTowerRoomMenu_UpdatePickLevelMenu")
    game.hits.discard("BattleTowerRoomMenu_Cleanup")
    game.hook("BattleTowerRoomMenu_UpdatePickLevelMenu")
    game.hook("BattleTowerRoomMenu_Cleanup")
    game.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))
    game.until(lambda: "BattleTowerRoomMenu_UpdatePickLevelMenu" in game.hits,
               limit=600)
    game.tick(4)


def displayed_choice(game):
    return row(game, 9)[13:19].strip()


def test_champ_is_locked_before_becoming_champion(game):
    set_champion(game, False)
    open_room_menu(game)

    assert game.read("wcd4a")[0] == 2
    assert displayed_choice(game) == "Elite"

    game.press("up", 2, 6)
    assert displayed_choice(game) == "Cancel"

    game.press("up", 2, 6)
    assert displayed_choice(game) == "Elite"

    game.press("down", 2, 6)
    assert displayed_choice(game) == "Cancel"

    # Selecting Cancel enters the Yes/No confirmation and exits as cancelled.
    game.press("a", 2, 20)
    game.until(lambda: "BattleTowerRoomMenu_Cleanup" in game.hits,
               limit=600, button="a")
    game.tick(10)
    assert game.read("wScriptVar")[0] == CANCELLED


def test_elite_can_still_be_selected_before_becoming_champion(game):
    set_champion(game, False)
    open_room_menu(game)

    assert displayed_choice(game) == "Elite"
    game.press("a", 2, 10)
    game.until(lambda: "BattleTowerRoomMenu_Cleanup" in game.hits, limit=600)
    game.tick(10)
    assert game.read("wScriptVar")[0] == 0
    assert game.read("wBTChoiceOfLvlGroup")[0] == CHALLENGE_ELITE


def test_champ_unlocks_after_becoming_champion(game):
    set_champion(game, True)
    open_room_menu(game)

    assert game.read("wcd4a")[0] == 3
    assert displayed_choice(game) == "Elite"

    game.press("up", 2, 6)
    assert displayed_choice(game) == "Champ"

    game.press("up", 2, 6)
    assert displayed_choice(game) == "Cancel"

    game.press("down", 2, 6)
    assert displayed_choice(game) == "Champ"

    game.press("a", 2, 10)
    game.until(lambda: "BattleTowerRoomMenu_Cleanup" in game.hits, limit=600)
    game.tick(10)
    assert game.read("wScriptVar")[0] == 0
    assert game.read("wBTChoiceOfLvlGroup")[0] == CHALLENGE_CHAMP
