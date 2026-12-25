"""Bill's PC with every box empty vs. all 320 slots full: box switching."""

from harness import SPECIES, Game
from opening import reach_town
from pc_setup import fill_pc, open_bills_pc, db_location, NUM_BOXES, MONS_PER_BOX


def icons(game):
    return [b for b in game.read("wBillsPC_BoxList", MONS_PER_BOX) if b]


def icon_indexes(game):
    """The box icons' species indexes (their 8-bit IDs are reallocated)."""
    return tuple(game.mon_index(b) for b in icons(game))


def filled_box(box):
    """The species indexes fill_pc puts in box (0-based)."""
    return tuple((box * MONS_PER_BOX + slot) % 251 + 1 for slot in range(MONS_PER_BOX))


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


ICON_TILE = 0x98  # the first box slot's 4 icon tiles in vTiles0, VRAM bank 1
UNOWN = SPECIES["UNOWN"]  # its index in this dex order


def expected_icon(game, index, form):
    """Frame 1 (4 tiles) of species index's mini, read from its pointer table."""
    if index == UNOWN:
        table, entry = game.symbol("MiniUnownPointers"), form
    else:
        table, entry = game.symbol("MiniIconPointers"), index
    mem = game.gb.memory
    at = table[1] + 3 * entry
    bank = mem[table[0], at]
    pointer = mem[table[0], at + 1] | mem[table[0], at + 2] << 8
    return bytes(mem[bank, pointer + i] for i in range(4 * 16))


def box_icon_tiles(game, slot):
    start = 0x8000 + (ICON_TILE + 4 * slot) * 16
    return bytes(game.gb.memory[1, start + i] for i in range(4 * 16))


def test_box_icons_reach_vram():
    """Every slot's tiles hold its mon's mini, an Unown's by its form, and
    empty slots are blank, also after a full box (icons are read, then copied)."""
    with Game() as game:
        game.gb.rtc_lock_experimental(True)
        reach_town(game)
        fill_pc(game)
        sym = game.symbol
        mem = game.gb.memory
        mon1 = sym("sNewBoxMons1Mon1Species")
        length = sym("sNewBoxMons1Mon2Species")[1] - mon1[1]
        form_off = sym("sNewBoxMons1Mon1DVs")[1] - mon1[1] - 1
        # fill_pc puts mon index i in box i // 20, PokeDB bank and entry per db_location
        unown_box, unown_slot = divmod(UNOWN - 1, MONS_PER_BOX)
        unown_db, unown_entry = db_location(UNOWN - 1)
        db = sym(f"sNewBoxMons{unown_db + 1}Mon1Species")
        form = 7  # H: the form byte holds the letter minus one
        mem[db[0], db[1] + (unown_entry - 1) * length + form_off] = form
        # the second box: empty every other slot
        entries, stride = sym("sNewBox1Entries"), sym("sNewBox2Entries")[1] - sym("sNewBox1Entries")[1]
        for slot in range(0, MONS_PER_BOX, 2):
            mem[entries[0], entries[1] + stride + slot] = 0
        open_bills_pc(game)
        game.press("up", 2, 20)
        for box in range(NUM_BOXES):
            if box:
                assert switch(game, "right")[1] == box
            if box not in (0, 1, 2, unown_box):
                continue
            for slot in range(MONS_PER_BOX):
                tiles = box_icon_tiles(game, slot)
                if box == 1 and slot % 2 == 0:
                    assert tiles == bytes(64), (box, slot)
                    continue
                index = (box * MONS_PER_BOX + slot) % 251 + 1
                assert tiles == expected_icon(game, index, form), (box, slot, index)
                assert any(tiles), (box, slot)
        # the form mattered: letter A's mini differs
        assert expected_icon(game, UNOWN, form) != expected_icon(game, UNOWN, 0)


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
            for step in range(NUM_BOXES):
                before, after = switch(game, "right")
                assert (before, after) == (step, (step + 1) % NUM_BOXES)
                assert len(icons(game)) == expected, (step, icons(game))
                if expected:  # every box shows its own mons, in every PokeDB bank
                    assert icon_indexes(game) == filled_box(after), after
            assert game.read("wCurBox")[0] == 0  # wrapped after NUM_BOXES switches
            # Left wraps backwards from box 1 to the last box.
            assert switch(game, "left")[1] == NUM_BOXES - 1
            assert len(icons(game)) == expected
