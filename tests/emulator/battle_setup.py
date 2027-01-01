"""Normal-play route and small fixtures for Route 1 wild battles."""

from opening import advance_text


def queue_script(game, name):
    """Schedule a real script through the overworld event dispatcher."""
    bank, address = game.symbol(name)
    game.write("wMapReentryScriptQueueFlag",
               bytes((1, bank, address & 0xff, address >> 8)))


def queue_warp(game, group, number, x, y):
    """Reuse the Tower arrival fixture's real warp-opcode setup."""
    bank, address = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, address:address + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2)
                    if dispatch[i:i + 2] == pointer)

    game.gb.memory[0, 0x104:0x10a] = [opcode("warp"), group, number, x, y, opcode("end")]
    game.write("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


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
    # the map's weather is rolled at random on entry: battles start clear
    # (callers that test weather write wFieldWeather after this)
    game.write("wGroupWeather", b"\x00")
    game.write("wFieldWeather", b"\x00")


def traverse_route1_grass(game, *, enemy_species=None, expect_encounter=True,
                          menu_step=24, exact=True):
    """Walk into grass and touch a wild spawn there; return whether battle began.

    There are no random step encounters (wild Pokémon only wander), so the
    battle is a spawn's (WildSpawnScript, as when the player walks into it).
    With none on the map, Sweet Scent's script (SweetScentFromMenu.skip)
    brings some out first.

    menu_step is the frame granularity of the wait for the first battle menu.\n    A is pressed to get through the intro text, but not once the auto wild AI\n    has taken over (a real press would hand the battle back to the player).
    """

    # the ID now: a hook cannot run the game to allocate one
    # (exact: $fe and $ff are species indexes, as the debug placeholders, not EGG)
    enemy_id = None if enemy_species is None else game.mon_id(enemy_species, exact=exact)

    def on_start(_):
        game.hits.add("StartBattle")
        if enemy_id is not None:
            game.write_raw("wTempWildMonSpecies", bytes((enemy_id,)))

    if getattr(game, "_wild_start_hook", False):
        game.gb.hook_deregister(*game.symbol("StartBattle"))
    game.gb.hook_register(*game.symbol("StartBattle"), on_start, None)
    game._wild_start_hook = True
    game.hits.discard("StartBattle")
    game.hits.discard("BattleMenu")
    game.hits.discard("AutoWild_BattleStart")
    track_battle_menu_input(game)
    game.hits.discard("BattleMenuInput")
    game.hook("BattleMenu")
    game.hook("AutoWild_BattleStart")
    game.press("left", 300, 30)
    if "StartBattle" not in game.hits:
        y = game.read("wYCoord")[0]
        game.press("down", 32, 30)
        # two steps down, into the grass: a wild spawn under its puff (going
        # away, as at a reset) can block a step for a moment
        for _ in range(4):
            if "StartBattle" in game.hits or game.read("wYCoord")[0] >= y + 2:
                break
            game.press("down", 16, 5)
    if "StartBattle" not in game.hits and not wild_spawn_indexes(game):
        queue_script(game, "SweetScentFromMenu.skip")
        # until their tells and puffs are done (none may come: expect_encounter=False)
        for _ in range(100):
            if "StartBattle" in game.hits or (wild_spawn_indexes(game) and not spawns_busy(game)):
                break
            game.tick(4)
    if "StartBattle" not in game.hits and wild_spawn_indexes(game):  # (a spawn may have started one)
        touch_wild_spawn(game, wild_spawn_indexes(game)[0])
        for _ in range(60):
            if "StartBattle" in game.hits:
                break
            game.tick(4)
    if not expect_encounter:
        assert "StartBattle" not in game.hits
        return False
    assert "StartBattle" in game.hits, (
        f"no grass battle near Route 1 x={game.read('wXCoord').hex()} "
        f"y={game.read('wYCoord').hex()}")
    # A is pressed to get through the intro text, unless the auto wild AI has
    # armed: it advances the text itself, and a real press would take over.
    # With the option on, the AI arms at the start of the intro. Never press
    # A before then: a press in the frames before it arms hands the battle back.
    # Once it has had its chance, an inactive AI (a shiny foe gives the battle
    # to the player) leaves the text to the player's presses.
    auto_wild = (game.read("wOptions5")[0] & 0x80) or (10 in game.read("wModSlots", 4))
    for _ in range(5000 // menu_step):
        if "BattleMenu" in game.hits:
            break
        may_press = not auto_wild or "AutoWild_BattleStart" in game.hits
        if game.read("wAutoWildActive")[0] == 0 and may_press:
            game.press("a", min(2, menu_step), max(0, menu_step - 2))
        else:
            game.tick(menu_step)
    game.until(lambda: "BattleMenu" in game.hits, limit=100, step=1)
    assert game.read("wBattleMode") == b"\x01"  # wild battle
    if game.read("wAutoWildActive")[0] == 0:
        wait_for_battle_menu_input(game)
    assert game.read_raw("wEnemyMonSpecies") != b"\x00"
    return True


# Hold battle menu presses this many frames, so a press can't fall between
# two joypad reads and be lost. D-pad presses only repeat after 15 frames
# held, so 4 is still a single step.
MENU_PRESS_FRAMES = 4


def track_battle_menu_input(game):
    """Mark "BattleMenuInput" while the battle menu reads the joypad.

    BattleMenu is hit a few frames before the menu is drawn and polls the
    joypad (LoadBattleMenu, then Get2DMenuSelection). A short press in that
    gap is lost. The mark is set when the menu starts polling and cleared
    once an option is chosen (BattleMenu.next), so it is never stale.
    """
    if getattr(game, "_menu_input_hook", False):
        return
    game.gb.hook_register(*game.symbol("Get2DMenuSelection"),
                          lambda _: game.hits.add("BattleMenuInput"), None)
    game.gb.hook_register(*game.symbol("BattleMenu.next"),
                          lambda _: game.hits.discard("BattleMenuInput"), None)
    game._menu_input_hook = True


def wait_for_battle_menu_input(game, limit=600):
    """Wait until the battle menu reads the joypad, so a press registers."""
    track_battle_menu_input(game)
    game.until(lambda: "BattleMenuInput" in game.hits, limit=limit, step=1)


def start_wild_battle(game, *, enemy_species=None, menu_step=24, exact=True):
    """Visit Mom, walk into Route 1 grass, and reach the first battle menu."""
    enter_route1_grass(game)
    traverse_route1_grass(game, enemy_species=enemy_species,
                          menu_step=menu_step, exact=exact)


OBJECTTYPE_WILDSPAWN = 7
WILDSPAWN_EVENT_TOUCH = 3 << 5
PLAYER_SPAWN_EVENT, PLAYER_SPAWN_EMOTE = 0x25, 0x26  # wWildSpawnEvent, wSpawnEmote: in the player's object struct
SHOW_PENDING = 1 << 3  # WILD_SPAWN_PENDING_SHOW_F


def wild_spawn_indexes(game):
    """The map objects that are wild spawns."""
    bank, base = game.symbol("wMapObjects")
    length = game.symbol("wMap1Object")[1] - base
    sprite, objtype = 1, 8  # MAPOBJECT_SPRITE, MAPOBJECT_TYPE
    return [index for index in range(1, 21)  # NUM_OBJECTS
            if game.gb.memory[bank, base + index * length + sprite]
            and game.gb.memory[bank, base + index * length + objtype] & 0xF == OBJECTTYPE_WILDSPAWN]


def spawns_busy(game):
    """A spawn's sprite is still to be built, or an emote (a tell, a puff) is up."""
    bank, base = game.symbol("wPlayerStruct")
    return bool(game.read("wWildSpawnStepPending")[0] & SHOW_PENDING
                or game.gb.memory[bank, base + PLAYER_SPAWN_EMOTE])


def touch_wild_spawn(game, index):
    """Ask for spawn index's battle, as when the player walks into it
    (WildSpawnBumpCheck): PlayerEvents runs WildSpawnScript."""
    bank, base = game.symbol("wPlayerStruct")
    game.gb.memory[bank, base + PLAYER_SPAWN_EVENT] = WILDSPAWN_EVENT_TOUCH | index


def remove_wild_spawns(game):
    """Take away the map's visible wild spawns (engine/overworld/wild_spawns.asm):
    an aggressive one that spots the player starts a battle of its own, so a test
    of grass encounters doesn't depend on where the RNG put them."""
    bank, base = game.symbol("wMapObjects")
    length = game.symbol("wMap1Object")[1] - base
    sprite, objtype = 1, 8  # MAPOBJECT_SPRITE, MAPOBJECT_TYPE
    for index in range(1, 21):  # NUM_OBJECTS
        start = base + index * length
        if game.gb.memory[bank, start + sprite] and game.gb.memory[bank, start + objtype] & 0xF == 7:
            game.call("RemoveWildSpawn", A=index)  # OBJECTTYPE_WILDSPAWN


def block_wild_spawns(game):
    """No visible wild spawns, and none comes in: every free map object slot
    holds a hidden (masked) object, so AddWildSpawn finds no slot. For tests of
    grass encounters, where walking into a spawn would start its own battle."""
    remove_wild_spawns(game)
    bank, base = game.symbol("wMapObjects")
    length = game.symbol("wMap1Object")[1] - base
    masks = game.symbol("wObjectMasks")[1]
    for index in range(1, 21):  # NUM_OBJECTS
        start = base + index * length
        if not game.gb.memory[bank, start + 1]:  # MAPOBJECT_SPRITE
            game.gb.memory[bank, start + 1] = 1
            game.gb.memory[bank, masks + index] = 0xFF  # masked: never shown
