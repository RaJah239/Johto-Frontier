"""Reproducible normal-play route to New Bark Town after Elm's starters."""


def advance_text(game, count):
    for _ in range(count):
        game.press("a", 2, 22)


def reach_town(game):
    """The starter route depends on boot timing, which a rebuild can shift:
    retry from the pristine state with a small title-screen skew."""
    base = game.save_state()
    failure = None
    for skew in (0, 37, 11, 23, 53, 71):
        try:
            return _reach_town(game, skew)
        except AssertionError as error:
            failure = error
            game.load_state(base)
            game.hits.clear()
    raise failure


def _reach_town(game, skew):
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    game.tick(skew)
    game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
               button="start")
    game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
    assert game.read("wMapGroup", 2) == bytes((15, 7))
    assert game.read("wPartyCount") == b"\x00"

    game.press("right", 60, 30)
    game.press("up", 60, 30)
    assert game.read("wMapGroup", 2) == bytes((15, 6))
    advance_text(game, 100)
    for button, frames in (("down", 35), ("left", 30), ("down", 45)):
        game.press(button, frames, 30)
    assert game.read("wMapGroup", 2) == bytes((15, 4))

    for button, frames in (("left", 100), ("up", 60), ("left", 16),
                           ("up", 16)):
        game.press(button, frames, 30)
    assert game.read("wMapGroup", 2) == bytes((15, 5))
    advance_text(game, 100)
    assert game.read("wPartyCount") == b"\x00"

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

    for _ in range(100):
        game.press("b", 2, 22)
    before = game.read("wYCoord")[0]
    game.press("down", 45, 20)
    assert game.read("wYCoord")[0] > before

    game.press("down", 90, 25)
    advance_text(game, 50)
    game.press("down", 100, 25)
    assert game.read("wMapGroup", 2) == bytes((15, 4))
