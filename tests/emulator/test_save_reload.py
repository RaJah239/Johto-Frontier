"""Save through the overworld quick-save path and continue from cartridge RAM."""

from harness import Game
from opening import reach_town


def test_save_reload():
    with Game() as game:
        reach_town(game)
        game.hook("SaveGameData")
        game.hook("SaveBackupChecksum")
        # Enable the existing quick-save option, then hold Start for 30+ frames.
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "SaveBackupChecksum" in game.hits, limit=2000,
                   button="a")
        assert "SaveGameData" in game.hits
        assert game.read("wSaveFileExists") == b"\x01"
        game.tick(120)
        expected = {name: game.read(name, size) for name, size in (
            ("wPlayerID", 2), ("wPlayerName", 11), ("wPartySpecies", 4),
            ("wMoney", 3), ("wMapGroup", 2), ("wXCoord", 1),
            ("wYCoord", 1), ("wOptions3", 1))}
        ram, rtc = game.export_cartridge()
        checksum_bank, checksum_address = game.symbol("sChecksum")
    assert len(ram) == 4 * 0x2000
    assert rtc

    with Game(ram=ram, rtc=rtc) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                     "PlayerEvents", "TryLoadSaveFile.backup"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
                   button="start")
        game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
        assert "TryLoadSaveFile.backup" not in game.hits
        for name, value in expected.items():
            assert game.read(name, len(value)) == value, name

    # Damage the primary checksum while retaining the just-written backup.
    damaged_ram = bytearray(ram)
    damaged_offset = checksum_bank * 0x2000 + checksum_address - 0xA000
    damaged_ram[damaged_offset] ^= 1
    with Game(ram=bytes(damaged_ram), rtc=rtc) as game:
        for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                     "PlayerEvents", "TryLoadSaveFile.backup"):
            game.hook(name)
        game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
        game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
                   button="start")
        game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
        assert "TryLoadSaveFile.backup" in game.hits
        for name, value in expected.items():
            assert game.read(name, len(value)) == value, name
