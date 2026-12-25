"""Using an item from the Pack fades the map straight in, not the Start menu."""

from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_start_menu_daytime import ICON_TILE, ICON_TILES, SCREEN_WIDTH, move_to_entry

POCKET_PC = 0x42
KEY_ITEM_POCKET = 2
STARTMENUITEM_PACK = 2


def test_pocket_pc_fades_in_the_map_without_the_start_menu(town_state):
    # regression: the item's script ran only after ExitAllMenus had faded the
    # Start menu's screen back in, its day/weather/time box redrawn, which
    # flashed up for a moment before the Pocket PC
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumKeyItems", b"\x01")
        game.write("wKeyItems", bytes((POCKET_PC, 0xFF)))
        game.write("wLastPocket", bytes((KEY_ITEM_POCKET,)))
        game.write("wKeyItemsPocketCursor", b"\x00")
        game.write("wKeyItemsPocketScrollPosition", b"\x00")
        game.press("start", 2, 60)
        move_to_entry(game, STARTMENUITEM_PACK)
        game.press("a", 2, 150)
        assert game.read("wCurPocket")[0] == KEY_ITEM_POCKET

        fading = []
        game.gb.hook_register(
            *game.symbol("FadeInPalettes_EnableDynNoApply"),
            lambda _: fading.append(game.read("wTilemap", SCREEN_WIDTH * 18)), None)
        game.hook("PocketPCFunction")
        for _ in range(3):  # the item, then its Use entry
            if "PocketPCFunction" in game.hits:
                break
            game.press("a", 2, 90)
        assert "PocketPCFunction" in game.hits
        game.tick(120)
        assert fading, "no fade-in on the way out of the Pack"
        icons = set(range(ICON_TILE, ICON_TILE + ICON_TILES))
        assert not icons & set(fading[0]), "the Start menu's day/time box faded in"
