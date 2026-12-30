"""The Safari Game in the Johto Safari Zone (engine/events/safari_zone/safari.asm,
SafariBattleTurn in engine/battle/core.asm, maps/areas/SafariZone/asm/SafariZoneEntrance.asm).

The entrance officer takes the fee and gives 30 Safari Balls and 500 steps.
Steps count down in the areas and rest houses; at 0, or with no balls left, the
PA ends the game and the player is back at the entrance. Leaving through the
entrance asks first. Every wild battle in a game is a Safari battle: no
Pokemon is sent out, and the menu is Bait / Ball / Rock / Run. A Rock doubles
the catch rate and angers, Bait halves it and feeds; caught Pokemon keep the
Safari Ball and give no Exp.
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


def test_no_visible_wild_spawns_in_a_game(game):
    start_game_in_area_1(game)
    assert game.call("CheckWildSpawnsAllowed")["carry"]  # no spawns


class SafariBattle:
    """A wild battle in a game, through the real Safari menu."""

    def __init__(self, game, *, start_type=None):
        self.game = game
        game.hook("InitBattleMon")
        game.hits.discard("InitBattleMon")
        game.gb.hook_register(*game.symbol("SafariBattleTurn"), self._turn, None)
        game.gb.hook_register(*game.symbol("Get2DMenuSelection"), self._menu, None)
        game.hits.discard("SafariMenu")
        if start_type is not None:
            game.write("wBattleType", bytes((start_type,)))
        run_script(game, ("loadwildmon", WILD.to_bytes(2, "little") + bytes((2,))),
                   ("startbattle", b""), ("reloadmapafterbattle", b""), ("end", b""))
        self.wait_for_menu()

    def _turn(self, _):
        self.game.write("wEnemyMonSpeed", b"\x00\x00")  # it never flees by chance

    def _menu(self, _):
        if self.game.read_raw("wBattleMode") != b"\x00":
            self.game.hits.add("SafariMenu")

    def close(self):
        for name in ("SafariBattleTurn", "Get2DMenuSelection"):
            self.game.gb.hook_deregister(*self.game.symbol(name))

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
    base = game.read("wEnemyMonCatchRate")[0]
    party_exp = game.read("wPartyMon1Exp", 3)

    # Rock: twice the catch rate, angry for 1-5 turns after this one, not eating
    battle.choose(ROCK)
    battle.wait_for_menu()
    assert 1 <= game.read("wSafariMonAngerCount")[0] <= 5 and game.read("wSafariMonEating")[0] == 0
    assert game.read("wEnemyMonCatchRate")[0] == min(base * 2, 255)

    # Bait: half the base catch rate (the anger it stops takes the Rock's
    # doubling with it), eating for 1-5 turns after this one, not angry
    battle.choose(BAIT)
    battle.wait_for_menu()
    assert 1 <= game.read("wSafariMonEating")[0] <= 5 and game.read("wSafariMonAngerCount")[0] == 0
    assert game.read("wEnemyMonCatchRate")[0] == max(base // 2, 1)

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


@pytest.mark.parametrize("speed, eating, anger, roll, fled", [
    (50, 0, 0, 99, True), (50, 0, 0, 100, False),     # 2 * Speed
    (50, 1, 0, 24, True), (50, 1, 0, 25, False),      # a quarter while eating
    (50, 0, 1, 199, True), (50, 0, 1, 200, False),    # twice while angry
    (128, 0, 0, 0, True), (128, 0, 0, 255, True),     # 2 * Speed from 256: always
    (200, 1, 0, 99, True), (200, 1, 0, 100, False),   # eating before that cap
    (100, 0, 1, 255, True),                           # angry, past 255: always
    (300, 0, 0, 255, True), (300, 1, 0, 149, True),   # the high byte counts
    (300, 1, 0, 150, False),
])
def test_safari_flee_chance(game, speed, eating, anger, roll, fled):
    undo = [patch_rom(game, "BattleRandom", (0x3E, roll, 0xC9)),  # ld a, roll / ret
            patch_rom(game, "WildFled_EnemyFled_LinkBattleCanceled", (0x37, 0xC9))]  # scf / ret
    try:
        out = game.call("CheckSafariMonRan", writes={
            "wSafariBallsRemaining": b"\x01", "wEnemyMonSpeed": speed.to_bytes(2, "big"),
            "wSafariMonEating": bytes((eating,)), "wSafariMonAngerCount": bytes((anger,))})
    finally:
        for u in undo:
            u()
    assert out["carry"] == fled


def test_safari_mon_always_flees_with_no_balls(game):
    undo = [patch_rom(game, "BattleRandom", (0x3E, 0xFF, 0xC9)),
            patch_rom(game, "WildFled_EnemyFled_LinkBattleCanceled", (0x37, 0xC9))]
    try:
        out = game.call("CheckSafariMonRan", writes={
            "wSafariBallsRemaining": b"\x00", "wEnemyMonSpeed": b"\x00\x00",
            "wSafariMonEating": b"\x00", "wSafariMonAngerCount": b"\x00"})
    finally:
        for u in undo:
            u()
    assert out["carry"]


def test_bait_and_rock_turns_start_after_the_throw(game):
    # The lowest roll is still a whole turn after the throw's own: the throw's
    # flee check is eating or angry, and the next Ball gets a Rock's doubling.
    # Bait after Rocks halves the base rate: the doubling ends with the anger.
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    base = game.read("wEnemyMonCatchRate")[0]
    undo = patch_rom(game, "BattleRandom", (0xAF, 0xC9))  # xor a / ret: the lowest roll
    seen = []
    flee = game.symbol("CheckSafariMonRan")
    game.gb.hook_register(*flee, lambda _: seen.append(
        (game.read("wSafariMonEating")[0], game.read("wSafariMonAngerCount")[0])), None)
    try:
        battle.choose(ROCK)
        battle.wait_for_menu()
        assert seen[-1] == (0, 2)
        assert game.read("wSafariMonAngerCount")[0] == 1
        assert game.read("wEnemyMonCatchRate")[0] == min(base * 2, 255)

        battle.choose(ROCK)
        battle.wait_for_menu()
        assert seen[-1] == (0, 3)
        assert game.read("wEnemyMonCatchRate")[0] == min(base * 4, 255)

        battle.choose(BAIT)
        battle.wait_for_menu()
        assert seen[-1] == (2, 0)
        assert game.read("wSafariMonEating")[0] == 1
        assert game.read("wEnemyMonCatchRate")[0] == max(base // 2, 1)
    finally:
        game.gb.hook_deregister(*flee)
        undo()
        battle.close()


def test_safari_turn_count_down(game):
    start_game_in_area_1(game)
    battle = SafariBattle(game)
    try:
        base = game.read("wEnemyMonCatchRate")[0]
        reads = (("wSafariMonEating", 1), ("wSafariMonAngerCount", 1), ("wEnemyMonCatchRate", 1))
        # the last angry turn over: the base catch rate again
        out = game.call("CountDownSafariAngerEating", reads=reads, writes={
            "wSafariMonEating": b"\x00", "wSafariMonAngerCount": b"\x01", "wEnemyMonCatchRate": b"\x63"})
        assert (out["wSafariMonAngerCount"][0], out["wEnemyMonCatchRate"][0]) == (0, base)
        # angry turns left: the rate stays
        out = game.call("CountDownSafariAngerEating", reads=reads, writes={
            "wSafariMonEating": b"\x00", "wSafariMonAngerCount": b"\x02", "wEnemyMonCatchRate": b"\x63"})
        assert (out["wSafariMonAngerCount"][0], out["wEnemyMonCatchRate"][0]) == (1, 0x63)
        # eating: only it counts down, the rate stays
        out = game.call("CountDownSafariAngerEating", reads=reads, writes={
            "wSafariMonEating": b"\x01", "wSafariMonAngerCount": b"\x00", "wEnemyMonCatchRate": b"\x63"})
        assert (out["wSafariMonEating"][0], out["wEnemyMonCatchRate"][0]) == (0, 0x63)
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
