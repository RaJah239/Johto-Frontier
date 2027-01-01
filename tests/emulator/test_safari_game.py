"""The Safari Game in the Johto Safari Zone (engine/events/safari_zone/safari.asm,
SafariBattleTurn in engine/battle/core.asm, maps/areas/SafariZone/asm/SafariZoneEntrance.asm).

The entrance officer takes the fee and gives 30 Safari Balls and 500 steps.
Steps count down in the areas and rest houses; at 0, or with no balls left, the
PA ends the game and the player is back at the entrance. Leaving through the
entrance asks first. Every wild battle in a game is a Safari battle: no
Pokemon is sent out, and the menu is Bait / Ball / Rock / Run. The wild
Pokemon flees when its patience (12 turns, 24 if shiny) runs out, never by
chance. A Rock doubles the catch rate for 2 extra patience; Bait gives 1 back
but halves it (not a shiny's). Each missed Ball adds to the next one's chance,
and a Safari Ball bounces off a Pokemon above the party's highest level. Caught Pokemon keep the Safari Ball and
give no Exp.
"""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, queue_script, queue_warp
from harness import SPECIES, Game
from opening import reach_town
from test_quests import CHAR_MAP, encode_text
from test_safari_zone_maps import CONSTS, ROOT, collision_at, warps

CHAR_MAP.setdefault(":", 0x9C)
CHAR_MAP.setdefault("-", 0xE3)

SAFARI_GAME_F = 1 << 1  # STATUSFLAGS2_SAFARI_GAME_F
CAUGHT_SAFARI_BALL = 0x10
CAUGHT_BALL_MASK = 0x1F
BAIT, BALL, ROCK, RUN = 1, 2, 3, 4  # 2x2 menu: Bait Ball / Rock Run
WILD = SPECIES["TAUROS"]
DIRECTIONS = {"up": (0, -1), "down": (0, 1), "left": (-1, 0), "right": (1, 0)}
SAFARI = {name: int(value) for name, value in re.findall(
    r"DEF (SAFARI_\w+) EQU (\d+)", (ROOT / "constants/script_constants.asm").read_text(encoding="utf-8"))}


def battle_type(name):
    text = (ROOT / "constants/battle_constants.asm").read_text(encoding="utf-8")
    block = text.split("; battle types (wBattleType values)")[1].split("\n\n")[0]
    return re.findall(r"\tconst (BATTLETYPE_\w+)", block).index(name)


def on_map(game, name):
    return game.read("wMapGroup", 2) == bytes(CONSTS[name][:2])


def idle(game):
    return game.read_raw("wScriptMode") == b"\x00" and game.read_raw("wMapReentryScriptQueueFlag")[0] == 0


def word(game, name):
    return int.from_bytes(game.read(name, 2), "big")


def xy(game):
    return game.read("wXCoord")[0], game.read("wYCoord")[0]


def in_game(game):
    return bool(game.read("wStatusFlags2")[0] & SAFARI_GAME_F)


def run_script(game, *commands):
    """Queue a script of (command, argument bytes) pairs, run from ROM0's spare header."""
    bank, table = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, table:table + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)

    script = b"".join(bytes((opcode(name),)) + args for name, args in commands)
    game.gb.memory[0, 0x104:0x104 + len(script)] = script
    game.write_raw("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


@pytest.fixture
def game(town):
    game, snapshot = town
    game.load_state(snapshot)
    return game


def warp_to(game, map_name, x, y):
    group, number = CONSTS[map_name][:2]
    queue_warp(game, group, number, x, y)
    game.until(lambda: on_map(game, map_name) and idle(game), limit=4000)
    game.tick(60)


def talk_to_entrance_officer(game, money):
    game.write("wMoney", money.to_bytes(3, "big"))
    warp_to(game, "SAFARI_ZONE_ENTRANCE", 3, 3)
    game.press("up", 2, 20)  # face the officer at the desk
    game.press("a", 2, 20)


def start_game_in_area_1(game, balls=30, steps=500):
    """A game already running, without the entrance."""
    game.write("wStatusFlags2", bytes((game.read("wStatusFlags2")[0] | SAFARI_GAME_F,)))
    game.write("wSafariBallsRemaining", bytes((balls,)))
    game.write("wSafariStepsRemaining", steps.to_bytes(2, "big"))
    warp_to(game, "SAFARI_ZONE_AREA_1", 18, 24)


def step(game, map_name):
    """Take one step onto open floor (no grass). Tries each open direction (the
    follower may stand on one), so the step taken may not be the first."""
    x, y = xy(game)
    for button, (dx, dy) in DIRECTIONS.items():
        if collision_at(map_name, x + dx, y + dy) == 0:
            game.press(button, 20, 12)
            if xy(game) != (x, y):
                assert xy(game) == (x + dx, y + dy)
                return
    raise AssertionError(f"no step from {(x, y)} on {map_name}")


def back_at_entrance(game):
    """The game is over and the officer is done with the player."""
    game.until(lambda: on_map(game, "SAFARI_ZONE_ENTRANCE") and xy(game) == (3, 3) and idle(game),
               limit=6000, button="a")
    game.tick(30)
    assert not in_game(game)
    assert game.read("wSafariZoneEntranceSceneID") == b"\x00"


def test_officer_takes_the_fee_and_gives_balls_and_steps(game):
    talk_to_entrance_officer(game, 10000)
    game.until(lambda: on_map(game, "SAFARI_ZONE_AREA_1"), limit=6000, button="a")
    game.until(lambda: idle(game), limit=600)
    assert in_game(game)
    assert game.read("wSafariBallsRemaining") == bytes((30,))
    assert word(game, "wSafariStepsRemaining") == 500
    assert int.from_bytes(game.read("wMoney", 3), "big") == 10000 - 500
    assert xy(game) == warps("SAFARI_ZONE_AREA_1")[0][:2]


def test_no_entry_without_the_fee(game):
    talk_to_entrance_officer(game, 499)
    game.until(lambda: idle(game), limit=3000, button="a")
    game.tick(60)
    assert on_map(game, "SAFARI_ZONE_ENTRANCE")
    assert not in_game(game)
    assert int.from_bytes(game.read("wMoney", 3), "big") == 499


def test_steps_count_down_and_the_game_ends_at_zero(game):
    start_game_in_area_1(game, steps=3)
    step(game, "SAFARI_ZONE_AREA_1")
    assert word(game, "wSafariStepsRemaining") == 2
    game.write("wSafariStepsRemaining", (1).to_bytes(2, "big"))
    step(game, "SAFARI_ZONE_AREA_1")
    back_at_entrance(game)


def test_the_game_ends_with_no_balls_left(game):
    start_game_in_area_1(game, balls=0)
    step(game, "SAFARI_ZONE_AREA_1")
    back_at_entrance(game)


def test_leaving_early_asks_first(game):
    start_game_in_area_1(game)
    group, number = CONSTS["SAFARI_ZONE_ENTRANCE"][:2]
    # No (B): back into the Safari Zone, the game still on
    queue_warp(game, group, number, 3, 0)
    game.until(lambda: on_map(game, "SAFARI_ZONE_ENTRANCE"), limit=4000)
    game.until(lambda: on_map(game, "SAFARI_ZONE_AREA_1") and idle(game), limit=6000, button="b")
    assert in_game(game)
    # Yes (A): the game is over
    queue_warp(game, group, number, 3, 0)
    game.until(lambda: on_map(game, "SAFARI_ZONE_ENTRANCE"), limit=4000)
    back_at_entrance(game)


def test_quit_ends_the_game(game):
    start_game_in_area_1(game)
    queue_script(game, "SafariZoneEntrance_GameOverScript")
    back_at_entrance(game)


def test_leaving_the_safari_zone_another_way_ends_the_game(game):
    # (Fly, Teleport, an Escape Rope): the first step outside ends it
    start_game_in_area_1(game)
    warp_to(game, "SAFARI_ZONE_GATE", 5, 10)
    step(game, "SAFARI_ZONE_GATE")
    assert not in_game(game)
    assert word(game, "wSafariStepsRemaining") == 500  # not counted outside


def test_start_menu_box_shows_steps_and_balls(game):
    start_game_in_area_1(game, balls=7, steps=123)
    game.call("StartMenu_PrintSafariZoneStatus")
    tilemap = game.read("wTilemap", 20 * 3)
    assert tilemap[20 + 1:20 + 15] == encode_text("Steps: 123/500")
    assert tilemap[40 + 1:40 + 9] == encode_text("Balls: 7")


def area_1_species(game):
    """{species id: levels} of Area 1's lists for now and its surf list"""
    from test_safari_mons import LISTS, allowed_levels
    time = game.read("wTimeOfDay")[0]
    name = ("Morn", "Day", "Nite", "Day")[time]
    allowed = allowed_levels(LISTS[("SAFARI_ZONE_AREA_1", name)])
    for species, levels in allowed_levels(LISTS[("SAFARI_ZONE_AREA_1", "Surf")]).items():
        allowed.setdefault(species, set()).update(levels)
    return allowed


def test_wild_spawns_in_a_game_are_the_area_mons(game):
    from test_wild_spawns import LEVEL, SPAWN_SHINY, SPECIES as SPAWN_SPECIES, spawns
    start_game_in_area_1(game)
    assert not game.call("CheckWildSpawnsAllowed")["carry"]
    found = spawns(game)
    assert found
    allowed = area_1_species(game)
    for _, obj in found:
        key = (obj[SPAWN_SPECIES] | obj[SPAWN_SPECIES + 1] << 8) & ~SPAWN_SHINY  # species index
        assert obj[LEVEL] & 0x7F in allowed.get(key, ()), (hex(key), obj[LEVEL])


def test_touching_a_wild_spawn_in_a_game_starts_a_safari_battle(game):
    from test_wild_spawns import SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH, set_player_byte, spawns
    start_game_in_area_1(game)
    index, _ = spawns(game)[0]
    set_player_byte(game, SPAWN_EVENT, WILDSPAWN_EVENT_TOUCH | index)
    game.until(lambda: game.read_raw("wBattleMode") != b"\x00", limit=2000)
    # StartBattle makes it a Safari battle after the intro's text
    game.until(lambda: game.read("wBattleType")[0] == battle_type("BATTLETYPE_SAFARI"), limit=2000, button="b")


class SafariBattle:
    """A wild battle in a game, through the real Safari menu."""

    def __init__(self, game, *, start_type=None):
        self.game = game
        game.hook("InitBattleMon")
        game.hits.discard("InitBattleMon")
        game.gb.hook_register(*game.symbol("Get2DMenuSelection"), self._menu, None)
        game.hits.discard("SafariMenu")
        if start_type is not None:
            game.write("wBattleType", bytes((start_type,)))
        run_script(game, ("loadwildmon", WILD.to_bytes(2, "little") + bytes((2,))),
                   ("startbattle", b""), ("reloadmapafterbattle", b""), ("end", b""))
        self.wait_for_menu()

    def _menu(self, _):
        if self.game.read_raw("wBattleMode") != b"\x00":
            self.game.hits.add("SafariMenu")

    def close(self):
        self.game.gb.hook_deregister(*self.game.symbol("Get2DMenuSelection"))

    def wait_for_menu(self):
        # B is ignored by the menu, so it only gets through the text
        self.game.until(lambda: "SafariMenu" in self.game.hits, limit=6000, button="b")
        self.game.tick(10)

    def choose(self, option):
        """Move the open menu's cursor to option and pick it."""
        row, column = divmod(self.game.read("wBattleMenuCursorPosition")[0] - 1, 2)
        to_row, to_column = divmod(option - 1, 2)
        if row != to_row:
            self.game.press("down", MENU_PRESS_FRAMES, 10)
        if column != to_column:
            self.game.press("right", MENU_PRESS_FRAMES, 10)
        self.game.hits.discard("SafariMenu")
        self.game.press("a", MENU_PRESS_FRAMES, 10)

    def finish(self):
        self.game.until(lambda: self.game.read_raw("wBattleMode") == b"\x00" and idle(self.game),
                        limit=8000, button="b")
        self.game.tick(30)
        self.close()


def test_safari_battle_options(game):
    start_game_in_area_1(game)
    # every wild battle in a game is a Safari battle, a fishing one too
    battle = SafariBattle(game, start_type=battle_type("BATTLETYPE_FISH"))
    assert game.read("wBattleType")[0] == battle_type("BATTLETYPE_SAFARI")
    assert "InitBattleMon" not in game.hits  # no Pokemon was sent out
    assert game.read("wBattleMenuCursorPosition")[0] == BALL
    assert game.read("wSafariMonShiny")[0] == 0
    assert game.read("wSafariMonPatience")[0] == SAFARI["SAFARI_PATIENCE"]
    assert game.read("wSafariCatchBonus")[0] == 0
    base = game.read("wEnemyMonCatchRate")[0]
    party_exp = game.read("wPartyMon1Exp", 3)

    # Rock: twice the catch rate, for 2 patience on top of the turn's 1
    battle.choose(ROCK)
    battle.wait_for_menu()
    patience = SAFARI["SAFARI_PATIENCE"] - 1 - SAFARI["SAFARI_ROCK_PATIENCE_COST"]
    assert game.read("wSafariMonPatience")[0] == patience
    assert game.read("wEnemyMonCatchRate")[0] == min(base * 2, 255)

    # Bait: half the catch rate, its 1 patience back pays for the turn
    battle.choose(BAIT)
    battle.wait_for_menu()
    assert game.read("wSafariMonPatience")[0] == patience - 1 + SAFARI["SAFARI_BAIT_PATIENCE"]
    assert game.read("wEnemyMonCatchRate")[0] == max(min(base * 2, 255) // 2, 1)

    # Ball: caught, in a Safari Ball, with no Exp. for the party
    count = game.read("wPartyCount")[0]
    game.write("wEnemyMonCatchRate", b"\xff")
    game.write("wEnemyMonHP", (1).to_bytes(2, "big"))
    battle.choose(BALL)
    battle.finish()
    assert game.read("wSafariBallsRemaining") == bytes((29,))
    assert game.read("wPartyCount")[0] == count + 1
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    caught = game.read("wPartyMon1CaughtBall", stride * count + 1)[-1]
    assert caught & CAUGHT_BALL_MASK == CAUGHT_SAFARI_BALL
    assert game.read("wPartyMon1Exp", 3) == party_exp
    assert in_game(game)  # the game goes on


def patch_rom(game, name, code):
    """Overwrite the start of routine name; returns a function that undoes it."""
    bank, address = game.symbol(name)
    old = list(game.gb.memory[bank, address:address + len(code)])
    game.gb.memory[bank, address:address + len(code)] = list(code)

    def undo():
        game.gb.memory[bank, address:address + len(old)] = old
    return undo


@pytest.mark.parametrize("patience, balls, left, said", [
    (12, 1, 11, "IsWatching"), (5, 1, 4, "IsWatching"),
    (4, 1, 3, "IsRestless"), (3, 1, 2, "IsRestless"),
    (2, 1, 1, "IsReadyToBolt"),
    (1, 1, 0, None), (0, 1, 0, None),  # at 0 it flees: no chance in it
    (12, 0, 12, None),                 # and always once the balls are gone
])
def test_each_turn_costs_one_patience(game, patience, balls, left, said):
    undo = [patch_rom(game, "WildFled_EnemyFled_LinkBattleCanceled", (0x37, 0xC9)),  # scf / ret
            patch_rom(game, "StdBattleTextbox", (0xA7, 0xC9)),  # and a / ret: hl is the text
            patch_rom(game, "SafeLoadTempTilemapToTilemap", (0xC9,))]
    try:
        out = game.call("SafariTurnPassed", reads=(("wSafariMonPatience", 1),), writes={
            "wSafariBallsRemaining": bytes((balls,)), "wSafariMonPatience": bytes((patience,))})
    finally:
        for u in undo:
            u()
    assert out["carry"] == (said is None)  # fled
    assert out["wSafariMonPatience"][0] == left
    if said:
        assert out["HL"] == game.symbol("BattleText_WildMon" + said)[1]


def test_safari_mon_flees_when_patience_runs_out(game):
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    game.write("wSafariMonPatience", bytes((SAFARI["SAFARI_ROCK_PATIENCE_COST"] + 1,)))
    battle.choose(ROCK)  # 3 - 2 - 1: gone this turn
    battle.finish()
    assert game.read("wSafariBallsRemaining") == bytes((30,))
    assert on_map(game, "SAFARI_ZONE_AREA_1") and in_game(game)


def test_shiny_has_more_patience_and_bait_keeps_its_catch_rate(game):
    start_game_in_area_1(game)
    undo = patch_rom(game, "RollWildShininess", (0x3E, 0x80, 0xC9))  # ld a, SHINY_MASK / ret
    try:
        battle = SafariBattle(game)
    finally:
        undo()
    assert game.read("wSafariMonShiny")[0] != 0
    assert game.read("wSafariMonPatience")[0] == SAFARI["SAFARI_SHINY_PATIENCE"]
    rate = game.read("wEnemyMonCatchRate")[0]
    battle.choose(BAIT)
    battle.wait_for_menu()
    assert game.read("wEnemyMonCatchRate")[0] == rate
    assert game.read("wSafariMonPatience")[0] == SAFARI["SAFARI_SHINY_PATIENCE"]
    battle.close()


@pytest.mark.parametrize("battle_name, shiny, before, after", [
    ("BATTLETYPE_SAFARI", 0, 0, 3), ("BATTLETYPE_SAFARI", 1, 0, 5),
    ("BATTLETYPE_SAFARI", 0, 254, 255),  # at most 255
    ("BATTLETYPE_NORMAL", 0, 0, 0),      # only in the Safari Game
])
def test_a_missed_ball_adds_to_the_catch_bonus(game, battle_name, shiny, before, after):
    out = game.call("AddSafariMissBonus", reads=(("wSafariCatchBonus", 1),), writes={
        "wBattleType": bytes((battle_type(battle_name),)), "wSafariMonShiny": bytes((shiny,)),
        "wSafariCatchBonus": bytes((before,))})
    assert out["wSafariCatchBonus"][0] == after
    assert (SAFARI["SAFARI_MISS_BONUS"], SAFARI["SAFARI_SHINY_MISS_BONUS"]) == (3, 5)


def highest_party_level(game):
    count = game.read("wPartyCount")[0]
    return max(game.read(f"wPartyMon{i}Level")[0] for i in range(1, count + 1))


def test_catch_bonus_counts_at_the_party_level(game):
    # catch rate 1 at full HP: a final rate of 1, so a roll of 150 catches only
    # with the bonus; the party's highest level is not too strong
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    count = game.read("wPartyCount")[0]
    game.write("wEnemyMonLevel", bytes((highest_party_level(game),)))
    game.write("wEnemyMonCatchRate", b"\x01")
    game.write("wSafariCatchBonus", bytes((200,)))
    undo = patch_rom(game, "Random", (0x3E, 150, 0xC9))  # ld a, 150 / ret
    try:
        battle.choose(BALL)
        battle.finish()
    finally:
        undo()
    assert game.read("wPartyCount")[0] == count + 1


def test_ball_bounces_off_a_mon_above_the_party_level(game):
    # the usual "too strong" rule: no catch, the Ball isn't used, the turn is
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    count = game.read("wPartyCount")[0]
    game.write("wEnemyMonLevel", bytes((highest_party_level(game) + 1,)))
    game.write("wEnemyMonCatchRate", b"\xff")
    try:
        battle.choose(BALL)
        battle.wait_for_menu()
        assert game.read("wPartyCount")[0] == count
        assert game.read("wSafariBallsRemaining") == bytes((30,))
        assert game.read("wSafariMonPatience")[0] == SAFARI["SAFARI_PATIENCE"] - 1
    finally:
        battle.close()


@pytest.mark.parametrize("option", [BAIT, ROCK, RUN])
def test_the_time_icon_leaves_with_the_menu(game, option):
    # its four sprites stayed over "threw a rock" and the like
    icon = {(0x80, 0x14), (0x80, 0x1c), (0x88, 0x14), (0x88, 0x1c)}  # y, x

    def icon_sprites():
        oam = game.read_raw("wShadowOAMSprite00", 4 * 40)
        return {(oam[i], oam[i + 1]) for i in range(0, len(oam), 4)} & icon

    start_game_in_area_1(game)
    battle = SafariBattle(game)
    try:
        assert icon_sprites() == icon
        battle.choose(option)
        game.tick(8)
        assert not icon_sprites()
    finally:
        battle.close()


def test_box_text_after_a_nickname_is_over_the_frontpic(game):
    # With a full party, the caught mon's "sent to BOX" text was printed over
    # the naming screen it left behind, with its graphics still loaded.
    start_game_in_area_1(game)
    stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
    game.write("wPartyCount", bytes((6,)))
    game.write("wPartySpecies", game.read("wPartySpecies", 1) * 6 + b"\xff")
    game.write("wPartyMon1", game.read("wPartyMon1", stride) * 6)
    battle = SafariBattle(game)
    game.hook("NamingScreen")
    game.hits.discard("NamingScreen")
    try:
        game.write("wEnemyMonCatchRate", b"\xff")
        battle.choose(BALL)
        # A through the catch (and any Pokedex page), Yes to a nickname
        game.until(lambda: "NamingScreen" in game.hits, limit=6000, button="a")
        game.tick(60)
        border = 0xD7  # NAMINGSCREEN_BORDER, over the font's tile
        border_gfx = bytes(game.gb.memory[0, 0x8000 + border * 16:0x8000 + (border + 1) * 16])
        assert border in game.read("wTilemap", 20 * 18)
        game.press("start", MENU_PRESS_FRAMES, 20)  # to END
        game.press("a", MENU_PRESS_FRAMES, 1)
        sent = encode_text("sent to BOX")
        game.until(lambda: sent in game.read("wTilemap", 20 * 18), limit=2000)
        game.tick(30)
        tilemap = game.read("wTilemap", 20 * 18)
        assert border not in tilemap
        # the frontpic's 7x7 tiles in the top-left corner, columns first
        for row in range(7):
            assert tilemap[20 * (row + 1) + 1:20 * (row + 1) + 8] == bytes(range(row, 49, 7))
        assert bytes(game.gb.memory[0, 0x8000 + border * 16:0x8000 + (border + 1) * 16]) != border_gfx
    finally:
        battle.close()


def test_nickname_yes_keeps_the_dex_screen(game):
    # Yes at the nickname prompt redrew the enemy HUD (the main battle menu's
    # type box refresh) over the Pokedex's frontpic, in the fonts' tiles.
    start_game_in_area_1(game)
    # a new Pokedex entry: the flag per species index - 1
    flag = WILD - 1
    caught = game.read("wPokedexCaught", flag // 8 + 1)
    game.write("wPokedexCaught", caught[:-1] + bytes((caught[-1] & ~(1 << flag % 8) & 0xFF,)))
    battle = SafariBattle(game)
    for name in ("YesNoBox", "NamingScreen", "UpdateEnemyHUD"):
        game.hook(name)
        game.hits.discard(name)
    # The Pokedex screen stayed in the BG map while the naming screen was set
    # up with the LCD off, and flashed in its palettes for a frame after.
    bg_map = []
    init_text = game.symbol("NamingScreen_InitText")
    game.gb.hook_register(*init_text, lambda _: bg_map.append(
        bytes(game.gb.memory[0, 0x9800 + 32 * row + col] for row in range(18) for col in range(20))), None)
    try:
        game.write("wEnemyMonCatchRate", b"\xff")
        battle.choose(BALL)
        game.until(lambda: "YesNoBox" in game.hits, limit=6000, button="a")
        game.hits.discard("UpdateEnemyHUD")
        game.tick(30)
        game.until(lambda: "NamingScreen" in game.hits, limit=600, button="a")
        assert "UpdateEnemyHUD" not in game.hits
        tilemap = game.read("wTilemap", 20 * 18)
        for row in range(7):
            assert tilemap[20 * (row + 1) + 1:20 * (row + 1) + 8] == bytes(range(row, 49, 7))
        game.tick(60)
        assert bg_map and bg_map[0] == encode_text(" ") * (20 * 18)
    finally:
        game.gb.hook_deregister(*init_text)
        battle.close()


def test_safari_battle_run_always_escapes(game):
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    battle.choose(RUN)
    battle.finish()
    assert game.read("wSafariBallsRemaining") == bytes((30,))
    assert on_map(game, "SAFARI_ZONE_AREA_1") and in_game(game)


@pytest.mark.parametrize("start_type", [None, "BATTLETYPE_FISH", "BATTLETYPE_TREE"])
def test_last_ball_ends_the_battle_then_the_game_at_once(game, start_type):
    # any wild battle script (walking, fishing, Headbutt, ...): no step needed
    start_game_in_area_1(game, balls=1)
    steps = word(game, "wSafariStepsRemaining")
    battle = SafariBattle(game, start_type=start_type and battle_type(start_type))
    game.write("wEnemyMonCatchRate", b"\x01")  # a miss, all but surely
    battle.choose(BALL)
    battle.finish()
    assert game.read("wSafariBallsRemaining") == b"\x00"
    assert word(game, "wSafariStepsRemaining") == steps
    back_at_entrance(game)


def item_id(name):
    text = (ROOT / "constants/item_constants.asm").read_text(encoding="utf-8")
    return int(re.search(rf"\tconst {name}\s*; (\w+)", text).group(1), 16)


def has_item(game, name):
    _, items = game.symbol("wNumItems")
    return game.call("CheckItem", writes={"wCurItem": bytes((item_id(name),))}, HL=items)["carry"]


def talk_to_baoba(game):
    warp_to(game, "SAFARI_ZONE_ENTRANCE", 7, 6)
    game.press("right", 2, 20)  # face Baoba
    game.press("a", 2, 30)
    game.until(lambda: idle(game), limit=3000, button="a")
    game.tick(30)


def test_baoba_gives_a_lucky_egg_once(game):
    assert not has_item(game, "LUCKY_EGG")
    talk_to_baoba(game)
    assert has_item(game, "LUCKY_EGG")
    pocket = game.read_raw("wNumItems", 1 + 2 * 20)
    talk_to_baoba(game)  # only his greeting now
    assert game.read_raw("wNumItems", 1 + 2 * 20) == pocket


AREA_SIGNS = {1: "Area 1 - Plains", 2: "Area 2 - Desert", 3: "Area 3 - Marshland", 4: "Area 4 - Peaks"}


def signs_on_warp(game, map_name, x, y):
    """The map sign names shown while warping to map_name."""
    shown = []

    def placed(_):
        shown.append(game.read_raw("wStringBuffer1", 20).split(b"\x50")[0])

    game.until(lambda: game.read("wLandmarkSignTimer")[0] == 0, limit=1200)
    bank, address = game.symbol("PlaceMapNameCenterAlign.GetNameLength")
    game.gb.hook_register(bank, address, placed, None)
    try:
        warp_to(game, map_name, x, y)
        game.tick(120)
    finally:
        game.gb.hook_deregister(bank, address)
    return shown


def test_each_area_shows_its_own_sign(game):
    from test_safari_zone_maps import arrival
    warp_to(game, "SAFARI_ZONE_ENTRANCE", 3, 3)
    for area in (1, 2, 3, 4, 1):  # every move between areas, though one landmark
        name = f"SAFARI_ZONE_AREA_{area}"
        assert signs_on_warp(game, name, *arrival(name)) == [bytes(encode_text(AREA_SIGNS[area]))]


def test_no_sign_back_from_a_rest_house(game):
    from test_safari_zone_maps import arrival
    warp_to(game, "SAFARI_ZONE_AREA_2", *arrival("SAFARI_ZONE_AREA_2"))
    assert signs_on_warp(game, "SAFARI_REST_HOUSE_AREA_2", *arrival("SAFARI_REST_HOUSE_AREA_2")) == []
    assert signs_on_warp(game, "SAFARI_ZONE_AREA_2", *arrival("SAFARI_ZONE_AREA_2")) == []
    # the gate outside keeps the plain landmark sign
    gate = signs_on_warp(game, "SAFARI_ZONE_GATE", 5, 10)
    assert gate == [bytes(encode_text("Safari Zone"))]
