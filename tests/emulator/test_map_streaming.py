"""Walking streams only the entering screen edge (StreamOverworldEdge).

The VRAM BG map is the overworld screen while walking; wTilemap/wAttrmap are
not kept up to date. After every step the visible BG map (tiles and attributes)
must still match a full rebuild of the screen (_LoadOverworldTilemap), in all
four directions, on both halves of a metatile, across a map connection and the
map border, and after a menu has been opened and closed."""

from battle_setup import enter_route1_grass
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

SCY, SCX = 0xFF42, 0xFF43
VBGMAP0 = 0x9800
WIDTH, HEIGHT = 20, 18


def visible_bg(game):
    """The 20x18 BG tiles and attributes on screen, read from VRAM."""
    mem = game.gb.memory
    scx, scy = mem[SCX], mem[SCY]
    assert scx % 8 == 0 and scy % 8 == 0, (scx, scy)  # standing still
    col, row = scx // 8, scy // 8
    planes = []
    for bank in (0, 1):
        planes.append(bytes(
            mem[bank, VBGMAP0 + ((row + y) % 32) * 32 + (col + x) % 32]
            for y in range(HEIGHT) for x in range(WIDTH)))
    return planes


def rebuilt_screen(game):
    """The 20x18 screen a full rebuild draws (wTilemap, wAttrmap)."""
    out = game.call("_LoadOverworldTilemap",
                    reads=(("wTilemap", WIDTH * HEIGHT), ("wAttrmap", WIDTH * HEIGHT)))
    return out["wTilemap"], out["wAttrmap"]


def assert_screen_streamed(game, where):
    game.tick(4)  # let the last edge upload
    tiles, attrs = visible_bg(game)
    want_tiles, want_attrs = rebuilt_screen(game)
    bad = [(i % WIDTH, i // WIDTH) for i in range(WIDTH * HEIGHT)
           if tiles[i] != want_tiles[i] or attrs[i] != want_attrs[i]]
    assert not bad, f"{where}: {len(bad)} tiles differ, first at {bad[:6]}"


# (button, steps) from the town state's start, outside Elm's lab
TOWN_WALK = [("down", 2), ("left", 4), ("up", 4), ("down", 4), ("right", 4), ("up", 2)]


def test_every_step_matches_a_full_redraw(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(30)
        steps = 0
        for button, count in TOWN_WALK:
            for _ in range(count):
                xy = game.read("wXCoord")[0], game.read("wYCoord")[0]
                game.press(button, 16, 12)
                assert (game.read("wXCoord")[0], game.read("wYCoord")[0]) != xy, button
                steps += 1
                assert_screen_streamed(game, f"step {steps} ({button})")
        assert steps == sum(count for _, count in TOWN_WALK)


def test_crossing_a_connection_matches_a_full_redraw(town_state):
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)  # crosses New Bark Town's connection to Route 1
        assert_screen_streamed(game, "Route 1")
        for button in ("right", "up", "left", "down"):
            game.press(button, 16, 12)
            assert_screen_streamed(game, f"Route 1 ({button})")


def test_menu_after_walking_restores_the_screen(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.tick(30)
        for button, count in (("down", 2), ("left", 3)):
            game.press(button, 16 * count, 12)
        game.hook("StartMenu")
        game.press("start", 2, 40)
        assert "StartMenu" in game.hits
        game.press("b", 2, 60)
        assert_screen_streamed(game, "after the Start menu")
        game.press("up", 16, 12)
        assert_screen_streamed(game, "a step after the Start menu")
