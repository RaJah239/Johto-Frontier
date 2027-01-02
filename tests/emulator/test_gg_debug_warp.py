"""Debug ROM Grand Gauntlet room-warp NPC in BattlePlazaGrandGauntlet."""

import re
import pytest

from harness import ROOT, Game
from test_battle import queue_warp
from test_debug_menu import DEBUG_ROM, needs_debug_rom, new_debug_game

RELEASE_SYM = ROOT / "johtofrontier.sym"


def _parse_map_const(name: str) -> tuple[int, int]:
    group = 0
    num = 0
    for line in (ROOT / "constants/map_constants.asm").read_text(encoding="utf-8").splitlines():
        if re.match(r"^\s*newgroup\b", line):
            group += 1
            num = 0
        elif m := re.match(r"^\s*map_const\s+([A-Z0-9_]+)\b", line):
            num += 1
            if m.group(1) == name:
                return group, num
    raise KeyError(name)


GG_GROUP, GG_LOBBY_MAP = _parse_map_const("BATTLE_PLAZA_GRAND_GAUNTLET")
_, GG_ROOM_1_MAP = _parse_map_const("BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1")
_, GG_ROOM_50_MAP = _parse_map_const("BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_50")


@pytest.fixture(scope="module")
def debug_lobby_state():
    with Game(rom=DEBUG_ROM) as game:
        new_debug_game(game)
        # Clear exp settings so we can verify SetGrandGauntletRun locks them.
        game.write("wOptions2", bytes((game.read("wOptions2")[0] & 0x7F,)))
        game.write("wTextboxFlags", bytes((game.read("wTextboxFlags")[0] & ~4,)))
        game.write("wExpShareToggle", b"\x00")
        queue_warp(game, GG_GROUP, GG_LOBBY_MAP, 5, 12)
        game.until(lambda: tuple(game.read("wMapGroup", 2)) == (GG_GROUP, GG_LOBBY_MAP), limit=4000)
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000)
        # Face up toward the debug NPC at (5, 11).
        game.press("up", 2, 12)
        return game.save_state()


def _open_warp_menu(game):
    game.hook("ScrollingMenu")
    game.hits.clear()
    game.press("a", 2, 30)
    game.until(lambda: "ScrollingMenu" in game.hits, limit=2000, button="a")
    game.tick(10)


def test_release_rom_has_no_debug_warp_npc():
    sym_text = RELEASE_SYM.read_text(encoding="utf-8")
    assert "BattlePlazaGrandGauntletDebugWarpScript" not in sym_text


@needs_debug_rom
def test_debug_npc_cancel_keeps_player_in_lobby(debug_lobby_state):
    with Game(rom=DEBUG_ROM) as game:
        game.load_state(debug_lobby_state)
        _open_warp_menu(game)
        game.press("b", 2, 40)
        assert tuple(game.read("wMapGroup", 2)) == (GG_GROUP, GG_LOBBY_MAP)
        assert game.read("wGrandGauntletRun") == b"\x00"


@needs_debug_rom
def test_debug_npc_warps_to_room_13_and_initializes_run(debug_lobby_state):
    with Game(rom=DEBUG_ROM) as game:
        game.load_state(debug_lobby_state)
        game.hook("PlayerEvents")
        _open_warp_menu(game)
        # Page down twice (scroll 0 -> 5 -> 10 => Room 11 at cursor 1), then down twice => Room 13.
        game.press("right", 2, 12)
        game.press("right", 2, 12)
        game.press("down", 2, 12)
        game.press("down", 2, 12)
        target_map = GG_ROOM_1_MAP + 12  # Room 13
        game.press("a", 2, 20)
        game.until(lambda: tuple(game.read("wMapGroup", 2)) == (GG_GROUP, target_map), limit=4000)
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000)
        assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) == (2, 5)
        assert game.read("wGrandGauntletRun") == b"\x01"
        assert game.read("wOptions2")[0] & 0x80  # Scaled Exp
        assert game.read("wExpShareToggle")[0] & 0x40  # Exp. Share On
        assert game.read("wGrandGauntletPrevExpMode") == b"\x00"
        assert game.read("wGrandGauntletPrevExpShare") == b"\x00"


@needs_debug_rom
def test_debug_npc_warps_to_room_1_and_50(debug_lobby_state):
    with Game(rom=DEBUG_ROM) as game:
        game.load_state(debug_lobby_state)
        game.hook("PlayerEvents")
        _open_warp_menu(game)
        # Default selection is Room 1.
        game.press("a", 2, 20)
        game.until(lambda: tuple(game.read("wMapGroup", 2)) == (GG_GROUP, GG_ROOM_1_MAP), limit=4000)
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000)
        assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) == (2, 5)
        assert game.read("wGrandGauntletRun") == b"\x01"

    with Game(rom=DEBUG_ROM) as game:
        game.load_state(debug_lobby_state)
        game.hook("PlayerEvents")
        _open_warp_menu(game)
        # Page down 10 times to clamp at bottom (Room 47, 48, 49, 50, Cancel).
        for _ in range(10):
            game.press("right", 2, 10)
        # Cursor is at row 1 (Room 47); move down 3 to Room 50.
        for _ in range(3):
            game.press("down", 2, 10)
        game.press("a", 2, 20)
        game.until(lambda: tuple(game.read("wMapGroup", 2)) == (GG_GROUP, GG_ROOM_50_MAP), limit=4000)
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000)
        assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) == (2, 5)
        assert game.read("wGrandGauntletRun") == b"\x01"
