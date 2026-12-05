"""Normal-play route and small fixtures for Route 1 wild battles."""

from opening import advance_text


def enter_route1_grass(game):
    """Visit Mom and reach the first grass patch on Route 1."""
    assert game.read("wMapGroup", 2) == bytes((15, 4))
    for button, frames in (("down", 16), ("right", 100), ("down", 18),
                           ("right", 18), ("up", 45)):
        game.press(button, frames, 30)
    assert game.read("wMapGroup", 2) == bytes((15, 6))
    for button, frames in (("up", 30), ("right", 16), ("up", 2)):
        game.press(button, frames, 20)
    advance_text(game, 50)
    for _ in range(30):
        game.press("b", 2, 22)
    for button, frames in (("down", 60), ("left", 170), ("down", 32),
                           ("left", 90)):
        game.press(button, frames, 30)
    assert game.read("wMapGroup", 2) == bytes((15, 3))  # Route 1


def traverse_route1_grass(game, *, enemy_species=None, expect_encounter=True):
    """Force the encounter rate and traverse grass; return whether battle began."""

    def on_start(_):
        game.hits.add("StartBattle")
        if enemy_species is not None:
            game.write("wTempWildMonSpecies", bytes((enemy_species,)))

    game.gb.hook_register(*game.symbol("StartBattle"), on_start, None)
    game.hook("BattleMenu")
    # Force the encounter rate, not the encounter result. Grass collision and
    # the game's wild encounter script still decide when a battle starts.
    for name in ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate"):
        game.write(name, b"\xff")
    game.press("left", 300, 30)
    if "StartBattle" not in game.hits:
        game.press("down", 32, 30)
    for attempt in range(24):
        if "StartBattle" in game.hits:
            break
        game.press("up" if attempt % 2 == 0 else "down", 16, 5)
    if not expect_encounter:
        assert "StartBattle" not in game.hits
        return False
    assert "StartBattle" in game.hits, (
        f"no grass battle near Route 1 x={game.read('wXCoord').hex()} "
        f"y={game.read('wYCoord').hex()}")
    game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
    assert game.read("wBattleMode") == b"\x01"  # wild battle
    assert game.read("wEnemyMonSpecies") != b"\x00"
    return True


def start_wild_battle(game, *, enemy_species=None):
    """Visit Mom, walk into Route 1 grass, and reach the first battle menu."""
    enter_route1_grass(game)
    traverse_route1_grass(game, enemy_species=enemy_species)
