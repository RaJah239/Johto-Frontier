"""Reproducible normal-play route to New Bark Town after Elm's starters."""


def advance_text(game, count):
    for _ in range(count):
        game.press("a", 2, 22)


def take_starter(game, party_count, presses=200):
    """Mash A until the starter is in the party and its script has ended.

    Stops as soon as the player is idle: an A press into a free player talks to
    the follower, which restarts a script and makes later movement depend on
    frame phase.
    """
    def done():
        if (game.read("wPartyCount")[0] != party_count
                or game.read("wScriptMode") != b"\x00"):
            return False
        game.tick(30)  # an A press just before the end may start a new script
        return game.read("wScriptMode") == b"\x00"

    for _ in range(presses):
        if done():
            return
        game.gb.button_press("a")
        game.tick(2)
        game.gb.button_release("a")
        for _ in range(11):
            if done():
                return
            game.tick(2)
    raise AssertionError(f"starter {party_count} not taken after {presses} presses")


def reach_town(game):
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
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
    take_starter(game, 1)
    for count in (2, 3):
        game.press("right", 16, 20)
        game.press("up", 2, 5)
        take_starter(game, count)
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
