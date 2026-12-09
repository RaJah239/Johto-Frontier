"""Saving after the debug gift in the player's room (the radio on the 2F).

The radio's script gives a Magikarp and sets its four moves. In the move-handle builds a
live move byte is a handle, so the moves must be acquired, not written as raw static IDs: the
save refused an unbound handle ("Couldn't save! Nothing changed."). The route is the real one:
new game, first save before any Pokemon, face the radio, press A, save from the Start menu,
save again, then cold-reload and compare the party.
"""
import pytest

from harness import Game, ROOT, read_identity, rom_has_symbol

DEBUG_ROM = ROOT / "johtofrontier_debug.gbc"
pytestmark = pytest.mark.skipif(
    not DEBUG_ROM.exists() or not rom_has_symbol(DEBUG_ROM, "DebugGiveTenOfEachTM"),
    reason="needs the debug build (make johtofrontier_debug.gbc)")

SAVE_ENTRY = 4  # wMenuSelection of the Start menu's Save entry
MOVES = bytes((0xfd, 0xcb, 0x78, 0x3d))  # ZEN_HEADBUTT, SPLASH, LOVELY_KISS, EXTREMESPEED


def screen(game):
    base = game.symbol("wTilemap")[1]
    return bytes(game.gb.memory[base + i] for i in range(360))


def save_from_start_menu(game):
    """Start menu -> Save -> Yes. Returns 'saved' or 'failed' from the on-screen text."""
    for _ in range(40):
        game.press("b", 2, 22)
    game.press("start", 2, 40)
    for _ in range(12):
        if game.read("wMenuSelection")[0] == SAVE_ENTRY:
            break
        game.press("down", 2, 20)
    assert game.read("wMenuSelection")[0] == SAVE_ENTRY
    game.press("a", 2, 60)
    game.press("a", 2, 5)
    for _ in range(80):
        game.tick(10)
        text = screen(game)
        if bytes((0xae, 0xb4, 0xab, 0xa3, 0xad)) in text:  # "ouldn" of "Couldn't"
            return "failed"
        if bytes((0xb2, 0xa0, 0xb5, 0xa4, 0xa3)) in text:  # "saved"
            return "saved"
    raise AssertionError("neither save message appeared")


def move_pp(game, ids):
    """Maximum PP from the ROM move records (static IDs)."""
    bank, addr = game.symbol("Moves")
    return bytes(game.gb.memory[bank, addr + (m - 1) * 7 + 5] for m in ids)


def continue_game(game):
    """Title screen -> Continue, through the real menus."""
    for name in ("StorageProdLoad", "StorageRepairAndRecover", "PlayerEvents"):
        game.hook(name)
    for _ in range(400):
        if "PlayerEvents" in game.hits:
            break
        game.press("start", 2, 20)
        game.press("a", 2, 30)
    assert "StorageProdLoad" in game.hits and "PlayerEvents" in game.hits
    assert "StorageRepairAndRecover" not in game.hits


def party_state(game):
    n = game.read("wPartyCount")[0]
    return (n, read_identity(game, "wPartySpecies", 2), game.read("wPartyMon1Moves", 4),
            game.read("wPartyMon1PP", 4), game.read("wPartyMon1Level"))


def test_radio_gift_then_save_repeat_save_and_cold_reload():
    with Game(DEBUG_ROM, ram=b"\xff" * 0x8000) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "NewGame", "PlayerEvents",
                     "StorageProdSaveFull"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000, button="start")
        game.until(lambda: "NewGame" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=9000, button="a")
        assert game.read("wMapGroup", 2) == bytes((15, 7)) and game.read("wPartyCount") == b"\x00"
        assert save_from_start_menu(game) == "saved"  # before any Pokemon

        for _ in range(40):
            game.press("b", 2, 22)
        # the player stands under the radio: face it and press A (the real interaction)
        assert game.read("wXCoord")[0] == 3 and game.read("wYCoord")[0] == 2
        game.press("up", 8, 20)
        game.press("a", 2, 40)
        for _ in range(40):
            game.press("a", 2, 30)
        for _ in range(40):
            game.press("b", 2, 22)
        assert save_from_start_menu(game) == "saved"
        state = party_state(game)
        assert state[0] == 1 and state[2] == MOVES and state[3] == move_pp(game, MOVES) and state[4] == b"\x31"
        assert save_from_start_menu(game) == "saved"  # repeated save
        assert party_state(game) == state
        ram, rtc = game.export_cartridge()

    with Game(DEBUG_ROM, ram=ram, rtc=rtc) as game:
        continue_game(game)
        game.tick(60)
        assert party_state(game) == state  # species word, the four moves, PP and level survive
