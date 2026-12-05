"""Play the normal opening through the first controllable outdoor map."""

from harness import Game


def advance_text(game, count):
    for _ in range(count):
        game.press("a", 2, 22)


def test_new_game_starters_and_movement():
    with Game() as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
                   button="start")
        game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
        assert game.read("wMapGroup", 2) == bytes((15, 7))  # player's room
        assert game.read("wPartyCount") == b"\x00"

        # Leave the bedroom, complete Mom's Pokegear and clock conversation.
        game.press("right", 60, 30)
        game.press("up", 60, 30)
        assert game.read("wMapGroup", 2) == bytes((15, 6))
        advance_text(game, 100)
        game.press("down", 35, 30)
        game.press("left", 30, 30)
        game.press("down", 45, 30)
        assert game.read("wMapGroup", 2) == bytes((15, 4))  # New Bark Town

        # Walk to Elm's lab and advance his introduction.
        for button, frames in (("left", 100), ("up", 60), ("left", 16),
                               ("up", 16)):
            game.press(button, frames, 30)
        assert game.read("wMapGroup", 2) == bytes((15, 5))
        advance_text(game, 100)
        assert game.read("wPartyCount") == b"\x00"

        # Accept the three starter balls on the table in order.
        game.press("right", 30, 20)
        game.press("up", 2, 5)
        advance_text(game, 50)
        assert game.read("wPartyCount") == b"\x01"
        for _ in range(4):
            game.press("right", 16, 20)
            game.press("up", 2, 5)
            advance_text(game, 50)
        assert game.read("wPartyCount") == b"\x03"
        species = game.read("wPartySpecies", 4)
        assert len(set(species[:3])) == 3 and species[3] == 0xFF, species

        # B clears any remaining dialogue without starting another interaction.
        for _ in range(100):
            game.press("b", 2, 22)
        before = game.read("wYCoord")[0]
        game.press("down", 45, 20)
        after = game.read("wYCoord")[0]
        assert after > before, f"player did not move: y={before}"

        # Receive the aide's Pokeballs, return outside, and move again.
        game.press("down", 90, 25)
        advance_text(game, 50)
        game.press("down", 100, 25)
        assert game.read("wMapGroup", 2) == bytes((15, 4))
        before = game.read("wYCoord")[0]
        game.press("down", 16, 20)
        assert game.read("wYCoord")[0] > before, "outdoor movement failed"
