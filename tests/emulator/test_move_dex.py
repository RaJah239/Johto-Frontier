"""Move Dex previews: B stops the animation and returns to the move list."""

import pytest

from harness import MOVES, Game
from test_battle import town_state  # noqa: F401 (fixture)
from test_dex_options import open_move_dex, open_options

FIELD_GUIDE = 0x43  # was the Move Dex item, then a placeholder
ABSORB, DIG, FLY = MOVES["ABSORB"], MOVES["DIG"], MOVES["FLY"]
SPACE = 0x7F
PAL_BATTLE_BG_PLAYER = 0


@pytest.fixture(scope="module")
def move_list_state(town_state):
    # The Move Dex is the last entry of the Pokédex option screen.
    with Game() as game:
        game.load_state(town_state)
        open_options(game)
        open_move_dex(game)
        return game.save_state()


def test_old_move_dex_item_is_the_field_guide():
    # the Move Dex is only on the Pokedex option screen now
    with Game() as game:
        table = game.read("ItemEffects", FIELD_GUIDE * 2)
        entry = table[(FIELD_GUIDE - 1) * 2:]
        assert int.from_bytes(entry, "little") == game.symbol("FieldGuideEffect")[1]


def count_calls(game, name):
    calls = []

    def record(_):
        calls.append(name)
        game.hits.add(name)

    game.gb.hook_register(*game.symbol(name), record, None)
    return calls


def back_at_list(game):
    game.hits.discard("MoveDetailsMenu_Run.input_loop")
    game.until(lambda: "MoveDetailsMenu_Run.input_loop" in game.hits, limit=3000)


def test_preview_plays_both_sides_without_b(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        cancels = count_calls(game, "RunMoveDexBattleAnimScript.wait_release")
        game.press("a", 2, 0)  # view Absorb
        back_at_list(game)
        assert len(anims) == 2
        assert not cancels


def test_b_stops_preview_and_stays_on_list(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        for name in ("MoveDetailsMenu_Run.input_loop", "MoveDetailsMenu_Run.carry"):
            game.hook(name)
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        cancels = count_calls(game, "RunMoveDexBattleAnimScript.wait_release")
        game.press("a", 2, 0)
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.tick(10)  # mid-animation on the player's side
        # Hold B past the cancel: the held press must not also close the list.
        game.press("b", 30, 0)
        back_at_list(game)
        game.tick(60)
        assert cancels
        assert len(anims) == 1  # the enemy side was skipped
        assert "MoveDetailsMenu_Run.carry" not in game.hits
        for name in ("hLCDCPointer", "hSCX", "hSCY"):
            assert game.gb.memory[game.symbol(name)[1]] == 0, name

        # The list still works afterwards: a fresh B closes it.
        game.press("b", 2, 30)
        assert "MoveDetailsMenu_Run.carry" in game.hits


def test_preview_pads_hidden_bg_map_with_black(move_list_state):
    # Regression: shakes (Earthquake, Giga Impact) scrolled columns 20-31 into
    # view, whose attributes kept a palette with a white background.
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("PlayMoveDexBattleAnim")
        game.press("a", 2, 0)
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        m = game.gb.memory
        base = m[game.symbol("hBGMapAddress")[1] + 1] << 8
        for row in range(32):
            cols = range(20, 32) if row < 18 else range(32)
            addrs = [base + row * 32 + x for x in cols]
            assert all(m[0, a] == SPACE for a in addrs), row
            assert all(m[1, a] == PAL_BATTLE_BG_PLAYER for a in addrs), row
        # The padding's blank colour matches the visible background's.
        pals = game.read("wBGPals2", 8 * 8)
        shown = m[1, base] & 7
        assert pals[PAL_BATTLE_BG_PLAYER * 8:][:2] == pals[shown * 8:][:2]


def preview_fly(game):
    # The list is on Absorb; swap in Fly, which plays a charge phase first.
    # The caller saves and restores wMenuSelection around the preview.
    fly = bytes((game.move_id(FLY),))  # wMenuSelection holds the move ID
    game.gb.hook_register(*game.symbol("MoveDetailsMenu_PreviewMove"),
                          lambda _: game.write_raw("wMenuSelection", fly), None)
    game.press("a", 2, 0)


def test_fly_preview_plays_both_phases_on_both_sides(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        preview_fly(game)
        back_at_list(game)
        assert len(anims) == 4


def test_energy_ball_preview_finishes_on_both_sides(move_list_state):
    # Regression: its Solar Beam charge orbs left through a near jump into
    # another bank, corrupting the BG effects and hanging the preview.
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        energy_ball = bytes((game.move_id(MOVES["ENERGY_BALL"]),))
        game.gb.hook_register(*game.symbol("MoveDetailsMenu_PreviewMove"),
                              lambda _: game.write_raw("wMenuSelection", energy_ball), None)
        game.press("a", 2, 0)
        back_at_list(game)
        assert len(anims) == 2


def test_b_during_charge_phase_skips_the_rest(move_list_state):
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        anims = count_calls(game, "PlayMoveDexBattleAnim")
        preview_fly(game)
        game.until(lambda: "PlayMoveDexBattleAnim" in game.hits, limit=300, step=1)
        game.tick(10)
        game.press("b", 8, 0)
        back_at_list(game)
        assert len(anims) == 1
        assert game.read("wMenuSelection") == bytes((game.move_id(ABSORB),))


def test_dig_preview_detaches_target_rows_despite_pokedex_order(move_list_state):
    # Regression: wEnemySubStatus3 shares $c670 with wPokedexOrder[0]. When the
    # first listed species has SUBSTATUS_FLYING / SUBSTATUS_UNDERGROUND bits set
    # ($60), BattleBGEffect_BattlerObj_2Row skipped detaching the opposing
    # Smeargle's bottom 2 rows and Dig's LY scroll dragged them down.
    with Game() as game:
        game.load_state(move_list_state)
        game.hook("MoveDetailsMenu_Run.input_loop")
        game.write("wEnemySubStatus3", bytes((0x60,)))
        game.write("wEnemySubStatus5", bytes((0x55,)))
        game.write("wPlayerSubStatus3", bytes((0x60,)))

        checked = []

        def check_detached(_):
            m = game.gb.memory
            turn = m[game.symbol("hBattleTurn")[1]] & 1
            base = m[game.symbol("hBGMapAddress")[1] + 1] << 8
            if turn == 0:
                rows, cols = range(5, 7), range(12, 19)
            else:
                rows, cols = range(6, 8), range(2, 8)
            tiles = [m[0, base + r * 32 + c] for r in rows for c in cols]
            checked.append((turn, all(t == SPACE for t in tiles)))

        dig = bytes((game.move_id(DIG),))
        game.gb.hook_register(*game.symbol("MoveDetailsMenu_PreviewMove"),
                              lambda _: game.write_raw("wMenuSelection", dig), None)
        game.gb.hook_register(*game.symbol("BattleBGEffect_Dig.zero"),
                              check_detached, None)

        game.press("a", 2, 0)
        back_at_list(game)

        assert checked == [(0, True), (1, True)]
        assert game.read("wEnemySubStatus3") == bytes((0x60,))
        assert game.read("wEnemySubStatus5") == bytes((0x55,))
        assert game.read("wPlayerSubStatus3") == bytes((0x60,))
