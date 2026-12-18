"""Regression test for Goldenrod Dept Store 5F Mystery Gift animation."""

from pathlib import Path

from battle_setup import queue_warp
from harness import Game
from opening import reach_town

GOLDENROD_GROUP = 9
GOLDENROD_DEPT_STORE_5F = 15
CARRIE_STAND_X = 9
CARRIE_STAND_Y = 2
TILEMAP_WIDTH = 20


def tile_at(game, x, y):
    return game.read("wTilemap", TILEMAP_WIDTH * 18)[y * TILEMAP_WIDTH + x]


def total_bag_items(game):
    """Count total item quantities across Item and Ball pockets."""
    total = 0
    for name in ("wNumItems", "wNumBalls"):
        data = game.read(name, 64)
        count = data[0]
        for i in range(count):
            total += data[1 + i * 2 + 1]
    return total


def test_mystery_gift_animation_and_items(tmp_path):
    with Game() as game:
        reach_town(game)
        game.tick(30)

        queue_warp(game, GOLDENROD_GROUP, GOLDENROD_DEPT_STORE_5F,
                   CARRIE_STAND_X, CARRIE_STAND_Y)
        game.tick(90)
        assert game.read("wMapGroup", 2) == bytes((GOLDENROD_GROUP, GOLDENROD_DEPT_STORE_5F))

        before_items = total_bag_items(game)

        # Face Carrie (at 9, 1) and talk to her
        game.press("up", 2, 10)
        game.press("a", 2, 20)

        # Advance through intro dialogue, Yes to Mystery Gift, Yes to save,
        # save confirmation, and "Okay! Let's link up for a sec!"
        saw_layout = False
        saw_link_complete = False
        anim_shot = None

        for _ in range(120):
            # Check if Mystery Gift layout is on screen:
            # top-left IR icon ($00, $01), logo start ($12 at 7,1), inner corner ($39 at 2,6)
            if (tile_at(game, 0, 0) == 0x00
                    and tile_at(game, 1, 0) == 0x01
                    and tile_at(game, 7, 1) == 0x12
                    and tile_at(game, 2, 6) == 0x39):
                if not saw_layout:
                    saw_layout = True
                    # Let the dot animation progress a bit, then snapshot
                    game.tick(45)
                    anim_shot = tmp_path / "mystery_gift_linking.png"
                    game.screenshot(anim_shot)
                # Wait for animation to reach "Link complete!" and finish
                for _ in range(40):
                    game.tick(10)
                    if tile_at(game, 0, 0) != 0x00:
                        saw_link_complete = True
                        break
                break
            game.press("a", 2, 15)

        assert saw_layout, "Mystery Gift layout never appeared before items"
        assert saw_link_complete, "Mystery Gift animation did not return to overworld"
        assert anim_shot is not None and anim_shot.exists()

        # Finish receiving the 3 items and closing Carrie's final dialogue
        for _ in range(60):
            game.press("a", 2, 15)

        after_items = total_bag_items(game)
        assert after_items == before_items + 3, (
            f"Expected 3 Mystery Gift items, got {after_items - before_items}"
        )

        # Verify overworld restored cleanly on Goldenrod Dept Store 5F
        assert game.read("wMapGroup", 2) == bytes((GOLDENROD_GROUP, GOLDENROD_DEPT_STORE_5F))
