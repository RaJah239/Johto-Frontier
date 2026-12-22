"""Bill's PC with every box empty vs. all 320 slots full: box switching."""

from harness import Game
from opening import reach_town
from pc_setup import fill_pc, open_bills_pc, NUM_BOXES, MONS_PER_BOX


def icons(game):
    return [b for b in game.read("wBillsPC_BoxList", MONS_PER_BOX) if b]


def switch(game, button):
    """Press button; once the box changes, wait until the screen reads input
    again (ManageBoxes.loop; loading a box takes a varying number of frames),
    then as long as the joypad delay lasts."""
    before = game.read("wCurBox")[0]
    loops = []
    bank, address = game.symbol("ManageBoxes")
    game.gb.hook_register(bank, address, lambda _: loops.append(1), None)
    try:
        game.press(button, 2, 0)
        game.until(lambda: game.read("wCurBox")[0] != before, limit=300, step=1)
        loops.clear()
        game.until(lambda: loops, limit=300, step=1)
    finally:
        game.gb.hook_deregister(bank, address)
    game.tick(20)
    return before, game.read("wCurBox")[0]


def test_switch_all_boxes_empty_and_full():
    with Game() as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        empty = game.save_state()
        fill_pc(game)
        full = game.save_state()

        for state, expected in ((empty, 0), (full, MONS_PER_BOX)):
            game.load_state(state)
            open_bills_pc(game)
            game.press("up", 2, 20)
            assert game.read("wBillsPC_CursorPos")[0] < 0x10
            seen = []
            for step in range(NUM_BOXES):
                before, after = switch(game, "right")
                assert (before, after) == (step, (step + 1) % NUM_BOXES)
                assert len(icons(game)) == expected, (step, icons(game))
                seen.append(tuple(icons(game)))
            assert game.read("wCurBox")[0] == 0  # wrapped after 16 switches
            if expected:
                assert len(set(seen)) == NUM_BOXES  # every box shows other mons
            # Left wraps backwards from box 1 to the last box.
            assert switch(game, "left")[1] == NUM_BOXES - 1
            assert len(icons(game)) == expected
