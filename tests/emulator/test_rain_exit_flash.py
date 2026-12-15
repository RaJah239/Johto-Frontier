"""Exiting a building in rain must not flash unfaded sprite palettes."""

from harness import Game
from opening import reach_town


def test_rain_building_exit_has_no_sprite_flash():
    with Game() as game:
        reach_town(game)
        game.write("wGroupWeather", b"\x01")
        game.write("wFieldWeather", b"\x01")
        game.press("up", 40, 60)
        assert game.read("wMapGroup", 2) == bytes((15, 5))
        game.gb.button_press("down")
        flashes = []
        for frame in range(80):
            game.gb.tick(1, True)
            if frame == 40:
                game.gb.button_release("down")
            colors = {p for p in game.gb.screen.image.convert("RGB").getdata()}
            # while the screen is (nearly) white, no sprite-gray may show
            if len(colors) <= 2 and (168, 160, 160) in colors:
                flashes.append(frame)
        game.gb.button_release("down")
        assert game.read("wMapGroup", 2) == bytes((15, 4))
        assert not flashes, f"gray sprite flash on frames {flashes}"
