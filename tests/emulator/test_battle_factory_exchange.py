"""Battle Factory exchange screen: your rentals beside the offers, swaps with A,
the two-swap limit, Select reordering, Start summaries and B's "Finished?"."""

import os
import re
from pathlib import Path

import pytest

from harness import Game
from opening import reach_town

ROOT = Path(__file__).resolve().parents[2]
WIDTH = 20
SHOTS = os.environ.get("FACTORY_SHOTS")  # a folder for screenshots, when set


def _charmap():
    chars = {}
    for line in (ROOT / "constants/charmap.asm").read_text(encoding="utf-8").splitlines():
        m = re.match(r'\s*charmap "(.)",\s*\$([0-9a-fA-F]{2})', line)
        if m and int(m.group(2), 16) not in chars:
            chars[int(m.group(2), 16)] = m.group(1)
    return chars


CHARS = _charmap()


def rows(game):
    data = game.read_raw("wTilemap", WIDTH * 18)
    return ["".join(CHARS.get(t, "#") for t in data[y * WIDTH:(y + 1) * WIDTH]) for y in range(18)]


def put(game, name, data):
    bank, address = game.symbol(name)
    game.gb.memory[bank, address:address + len(data)] = list(data)


def get(game, name, length):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def shot(game, name):
    if SHOTS:
        game.screenshot(str(Path(SHOTS) / f"{name}.png"))


def queue_callasm(game, routine):
    """Run routine from a queued map script (it may call DelayFrame)."""
    bank, table = game.symbol("ScriptCommandTable")
    dispatch = bytes(game.gb.memory[bank, table:table + 512])

    def opcode(name):
        pointer = game.symbol("Script_" + name)[1].to_bytes(2, "little")
        return next(i // 2 for i in range(0, len(dispatch), 2) if dispatch[i:i + 2] == pointer)

    rbank, address = game.symbol(routine)
    script = bytes((opcode("callasm"), rbank)) + address.to_bytes(2, "little") + bytes((opcode("end"),))
    game.gb.memory[0, 0x104:0x104 + len(script)] = script
    game.write_raw("wMapReentryScriptQueueFlag", bytes((1, 1, 4, 1)))


def species(game):
    return game.read_raw("wPartySpecies", 6), game.read_raw("wOTPartySpecies", 6)


def masks(game):
    return game.read_raw("wFactoryNewMask")[0], game.read_raw("wFactoryGaveMask")[0]


def cursor(game):
    return game.read_raw("wFactoryCursor")[0]


def tap(game, button, settle=6):
    game.press(button, 2, settle)


def move_to(game, slot):
    """Walk the cursor to a slot (0-5 yours, 6-11 offers)."""
    while cursor(game) // 6 != slot // 6:
        tap(game, "right" if slot >= 6 else "left")
    while cursor(game) != slot:
        tap(game, "down")


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        put(game, "sNrOfBeatenBattleTowerTrainers", b"\x00")
        game.hook("FactoryMenu_LoadScreen")
        game.hook("BattleFactory_SaveExchange")
        queue_callasm(game, "BattleFactory_Start")
        game.until(lambda: "FactoryMenu_LoadScreen" in game.hits, limit=3000)
        game.tick(60)
        yield game


@pytest.fixture
def menu(game):
    """The screen as it opened, with no exchanges."""
    state = getattr(menu, "state", None)
    if state is None:
        menu.state = state = game.save_state()
    game.load_state(state)
    return game


def free_offer(game, slot):
    """An offer slot whose species could join in place of your slot."""
    yours, offers = species(game)
    others = set(yours[:slot] + yours[slot + 1:])
    gave = masks(game)[1]
    return next(j for j in range(6) if offers[j] not in others and not gave >> j & 1)


def test_both_teams_on_one_screen(menu):
    shot(menu, "open")
    screen = rows(menu)
    assert screen[0].startswith(" Yours") and screen[0][11:18] == "Rentals"
    assert screen[1][0] == "▶"
    yours, offers = species(menu)
    assert len(set(yours)) == 6 and 0xFF not in offers
    # every name, cut to seven letters, beside its mini
    for slot in range(6):
        for nicknames, x in (("wPartyMonNicknames", 3), ("wOTPartyMonNicknames", 13)):
            bank, base = menu.symbol(nicknames)
            raw = menu.gb.memory[bank, base + slot * 11:base + slot * 11 + 11]
            name = "".join(CHARS.get(t, "#") for t in raw).split("@")[0][:7]
            assert screen[1 + 2 * slot][x:x + len(name)] == name
    # the offers' minis are background tiles, each in its own palette
    tilemap = menu.read_raw("wTilemap", WIDTH * 18)
    attrmap = menu.read_raw("wAttrmap", WIDTH * 18)
    frame = menu.read_raw("wFactoryMiniFrame")[0]
    for slot in range(6):
        top = (1 + 2 * slot) * WIDTH + 11
        assert [tilemap[top], tilemap[top + 1], tilemap[top + 20], tilemap[top + 21]] == \
            [8 * slot + 4 * frame + k for k in range(4)]
        assert {attrmap[top], attrmap[top + 1], attrmap[top + 20], attrmap[top + 21]} == {slot + 1}
    assert any(menu.gb.memory[0, 0x9000:0x9000 + 6 * 64])  # the minis' tiles are loaded
    assert "Swaps:2" in screen[14]
    assert screen[16][1:19].strip() in ("A:Swap  B:Exit", "Sel:Order St:Info")


def test_swap_is_immediate(menu):
    slot = 2
    move_to(menu, slot)
    offer = free_offer(menu, slot)
    yours, offers = species(menu)
    tap(menu, "a")
    assert menu.read_raw("wFactoryPending")[0] == slot
    assert cursor(menu) == 6 + slot  # crossed to the offers
    assert rows(menu)[2 + 2 * slot][3:6] == "Out"
    move_to(menu, 6 + offer)
    menu.press("a", 2, 0)
    menu.tick(3)  # the data, tilemap and minis all change within a few frames
    new_yours, new_offers = species(menu)
    assert new_yours[slot] == offers[offer] and new_offers[offer] == yours[slot]
    assert masks(menu) == (1 << slot, 1 << offer)
    screen = rows(menu)
    assert screen[2 + 2 * slot][3:6] == "New"
    assert screen[2 + 2 * offer][13:17] == "Gave"
    assert "Swaps:1" in screen[14]
    shot(menu, "swapped")
    # the mini and its colors followed the incoming Pokemon
    assert menu.read_raw("wCurIcon")[0] == new_yours[slot]


def frames_until_on_screen(game, x, y, char, limit=10):
    """Frames until tile (x, y) of the shown BG map holds char."""
    tile = next(k for k, v in CHARS.items() if v == char)
    for frame in range(limit):
        base = 0x9C00 if game.gb.memory[0xFF40] & 0x08 else 0x9800
        scx, scy = game.gb.memory[0xFF43], game.gb.memory[0xFF42]
        address = base + ((y + scy // 8) % 32) * 32 + (x + scx // 8) % 32
        if game.gb.memory[0, address] == tile:
            return frame
        game.tick(1)
    return limit


def shown_map(game, x, y, width=1):
    base = 0x9C00 if game.gb.memory[0xFF40] & 0x08 else 0x9800
    return list(game.gb.memory[0, base + y * 32 + x:base + y * 32 + x + width])


def test_offers_minis_animate_like_your_sprites(menu):
    # both frames of each offer are loaded, and differ
    vram = menu.gb.memory[0, 0x9000:0x9000 + 6 * 128]
    assert any(vram[k * 128:k * 128 + 64] != vram[k * 128 + 64:k * 128 + 128] for k in range(6))
    seen = set()
    for _ in range(40):
        rows_ = [tuple(shown_map(menu, 11, 1 + r, 2)) for r in range(12)]
        frame = rows_[0][0] >> 2 & 1
        # every offer shows the same frame, its own tiles, in tilemap and VRAM alike
        expected = [tuple(8 * (r // 2) + 4 * frame + 2 * (r % 2) + k for k in range(2)) for r in range(12)]
        if rows_ == expected:
            seen.add(frame)
        menu.tick(1)
    assert seen == {0, 1}
    tilemap = menu.read_raw("wTilemap", WIDTH * 18)
    frame = menu.read_raw("wFactoryMiniFrame")[0]
    assert tilemap[WIDTH + 11] == 4 * frame  # the buffer follows, for later whole-map copies
    # animating never moves the cursor or the input timing
    assert frames_until_on_screen(menu, 0, 1, "▶") == 0


def sprite_frame(game):
    """The frame your first rental's sprite shows: its top-left tile is 0 or 4."""
    oam = game.gb.memory[0xFE00:0xFEA0]
    tiles = [oam[k + 2] for k in range(0, 160, 4) if oam[k] == 24 and oam[k + 1] == 16]
    assert tiles, "first rental's sprite not found"
    return tiles[0] >> 2 & 1


def drawn_frames(game, count):
    """(sprites, offers) frames of each drawn frame. A tick stops in VBlank, after
    the OAM DMA and before the main loop writes the offers' tiles (from line 0,
    ahead of their rows): frame k shows tick k-1's OAM with tick k's BG map."""
    game.tick(1)
    oam = sprite_frame(game)
    frames = []
    for _ in range(count):
        game.tick(1)
        frames.append((oam, shown_map(game, 11, 1)[0] >> 2 & 1))
        oam = sprite_frame(game)
    return frames


def test_both_sides_change_frames_together(menu):
    frames = drawn_frames(menu, 48)
    assert all(a == b for a, b in frames), frames
    assert {a for a, _ in frames} == {0, 1}
    # still together after a swap and after the summary rebuilt the screen
    offer = free_offer(menu, 0)
    swap(menu, 0, offer)
    frames = drawn_frames(menu, 24)
    assert all(a == b for a, b in frames), frames
    tap(menu, "start", 60)
    menu.until(lambda: rows(menu)[0].startswith(" Yours"), limit=600, button="b", step=30)
    menu.tick(10)
    frames = drawn_frames(menu, 24)
    assert all(a == b for a, b in frames), frames


def test_input_reaches_the_screen_within_a_few_frames(menu):
    menu.press("down", 1, 0)
    assert frames_until_on_screen(menu, 0, 3, "▶") <= 3
    offer = free_offer(menu, 1)
    tap(menu, "a")
    move_to(menu, 6 + offer)
    menu.press("a", 1, 0)
    assert frames_until_on_screen(menu, 3, 4, "N") <= 3  # "New" under the incoming mon


def swap(game, slot, offer):
    move_to(game, slot)
    tap(game, "a")
    move_to(game, 6 + offer)
    tap(game, "a")


def test_third_offer_is_refused_but_a_swap_back_is_not(menu):
    yours, offers = species(menu)
    picks = []
    for slot in (0, 1):
        offer = free_offer(menu, slot)
        swap(menu, slot, offer)
        picks.append(offer)
    assert bin(masks(menu)[0]).count("1") == 2
    before = species(menu)
    slot = 3
    offer = next(j for j in range(6) if j not in picks)
    swap(menu, slot, offer)
    assert species(menu) == before
    assert rows(menu)[16][1:19].strip() == "No swaps left!"
    assert "Swaps:0" in rows(menu)[14]
    # your rental back for the offer that replaced it: a swap returns
    tap(menu, "a")  # unmark the refused offer
    swap(menu, 0, picks[0])
    assert species(menu)[0][0] == yours[0]
    assert "Swaps:1" in rows(menu)[14]


def test_species_already_on_team_is_refused(menu):
    yours, offers = species(menu)
    # make offer 0 the same species as your rental 1, then offer it for rental 0
    put_offers = bytearray(offers)
    put_offers[0] = yours[1]
    menu.write_raw("wOTPartySpecies", bytes(put_offers))
    swap(menu, 0, 0)
    assert species(menu)[0] == yours
    assert masks(menu) == (0, 0)
    assert rows(menu)[16][1:19].strip() == "Already on team!"
    menu.write_raw("wOTPartySpecies", offers)


def test_select_reorders_your_side_with_its_marks(menu):
    offer = free_offer(menu, 0)
    swap(menu, 0, offer)
    yours = species(menu)[0]
    move_to(menu, 0)
    tap(menu, "select")
    assert menu.read_raw("wFactoryMoveSlot")[0] == 0
    assert rows(menu)[1][0] == "▶" and rows(menu)[16][1:19].strip() == "Sel:Drop  B:Exit"
    tap(menu, "right")  # a lifted rental stays on your side
    assert cursor(menu) == 0
    tap(menu, "down")
    tap(menu, "down")
    assert rows(menu)[1][0] == "▷"
    tap(menu, "select")
    after = species(menu)[0]
    assert after[0] == yours[2] and after[2] == yours[0]
    assert masks(menu)[0] == 1 << 2  # "New" moved with it
    assert rows(menu)[6][3:6] == "New"
    # Select on the offers does nothing
    tap(menu, "right")
    tap(menu, "select")
    assert menu.read_raw("wFactoryMoveSlot")[0] == 0xFF and species(menu)[0] == after


def test_b_asks_finished_and_no_stays(menu):
    tap(menu, "b", 20)
    screen = rows(menu)
    assert screen[15][1:10] == "Finished?"
    assert "YES" in screen[14].upper() or "Yes" in "".join(screen[13:18])
    shot(menu, "finished")
    tap(menu, "b", 20)  # B answers No
    assert "BattleFactory_SaveExchange" not in menu.hits
    assert "Swaps:2" in rows(menu)[14]
    tap(menu, "down")
    assert cursor(menu) == 1  # still on the screen


def test_yes_saves_both_teams_and_the_round_budget(menu):
    offer = free_offer(menu, 4)
    swap(menu, 4, offer)
    expected = species(menu), masks(menu)
    tap(menu, "b", 20)
    tap(menu, "a", 20)  # Yes
    menu.until(lambda: "BattleFactory_SaveExchange" in menu.hits, limit=200)
    menu.tick(120)
    assert get(menu, "sFactoryNewMask", 2) == bytes(expected[1])
    # reopening the exchange restores both teams and keeps the swap spent
    menu.call("BattleFactory_LoadExchange", limit=600)
    assert species(menu) == expected[0]
    assert masks(menu) == expected[1]
    menu.hits.discard("BattleFactory_SaveExchange")


def test_summary_of_an_offer_returns_to_the_screen(menu):
    offer = free_offer(menu, 1)
    swap(menu, 1, offer)
    state = masks(menu)
    move_to(menu, 6 + 3)
    menu.hits.discard("FactoryMenu_LoadScreen")
    tap(menu, "start", 90)
    assert menu.read_raw("wMonType")[0] == 1  # OTPARTYMON
    shot(menu, "summary")
    menu.until(lambda: "FactoryMenu_LoadScreen" in menu.hits, limit=600, button="b", step=30)
    menu.tick(60)
    assert masks(menu) == state
    assert cursor(menu) // 6 == 1
    assert rows(menu)[0].startswith(" Yours")


def test_new_offers_reset_the_round_budget(game):
    put(game, "sFactoryNewMask", b"\x03")
    put(game, "sFactoryGaveMask", b"\x05")
    game.write("wBattleFactoryMode", b"\x01")
    game.call("BattleFactory_SaveDefeatedOffers", limit=2000)
    assert get(game, "sFactoryNewMask", 2) == b"\x00\x00"
    game.write("wBattleFactoryMode", b"\x00")


def test_masks_from_another_layout_lend_no_swaps(game):
    for new, gave in ((0x07, 0x07), (0x41, 0x01), (0x01, 0x03)):
        put(game, "sFactoryNewMask", bytes((new, gave)))
        game.call("BattleFactory_LoadExchange", limit=600)
        assert masks(game) == (0, 0)
    put(game, "sFactoryNewMask", b"\x0a\x30")
    game.call("BattleFactory_LoadExchange", limit=600)
    assert masks(game) == (0x0A, 0x30)
