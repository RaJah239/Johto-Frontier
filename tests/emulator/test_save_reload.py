"""Save through the overworld quick-save path and continue from cartridge RAM.

Exercises the production storage: an atomic save into the older image, then a
cold load, and recovery when one complete image is damaged."""

from harness import Game, read_identity
from opening import reach_town

IMAGE_A = 1 * 0x2000
IMAGE_B = 0 * 0x2000 + 0x600
COMMIT_MARKER = 0x1f
EXPECTED_FIELDS = (
    ("wPlayerID", 2), ("wPlayerName", 11), ("wPartySpecies", 4),
    ("wMoney", 3), ("wMapGroup", 2), ("wXCoord", 1),
    ("wYCoord", 1), ("wOptions3", 1))


def _continue(game):
    for name in ("_TitleScreen", "MainMenuJoypadLoop", "Continue",
                 "PlayerEvents", "StorageProdLoad", "StorageRepairAndRecover"):
        game.hook(name)
    game.until(lambda: "_TitleScreen" in game.hits, limit=4000, button="a")
    game.until(lambda: "MainMenuJoypadLoop" in game.hits, limit=2000,
               button="start")
    game.until(lambda: "Continue" in game.hits, limit=2000, button="a")
    game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")


def test_save_reload():
    with Game() as game:
        reach_town(game)
        game.hook("SaveGameData")
        game.hook("StorageCommitDraft")
        # Enable the existing quick-save option, then hold Start for 30+ frames.
        game.write("wOptions3", bytes((game.read("wOptions3")[0] | 8,)))
        game.press("start", 60, 100)
        game.until(lambda: "StorageCommitDraft" in game.hits, limit=4000,
                   button="a")
        assert "SaveGameData" in game.hits
        game.tick(120)
        assert game.read("wSaveFileExists") == b"\x01"
        expected = {name: read_identity(game, name, size) for name, size in EXPECTED_FIELDS}
        ram, rtc = game.export_cartridge()
    assert len(ram) == 4 * 0x2000
    assert rtc
    # Both images are complete and committed after the mirror.
    assert ram[IMAGE_A + COMMIT_MARKER] == 0xA5
    assert ram[IMAGE_B + COMMIT_MARKER] == 0xA5

    with Game(ram=ram, rtc=rtc) as game:
        _continue(game)
        assert "StorageProdLoad" in game.hits
        assert "StorageRepairAndRecover" not in game.hits
        for name, value in expected.items():
            assert read_identity(game, name, len(value)) == value, name

    # Damage the primary image body: the identical peer must carry the load.
    damaged = bytearray(ram)
    damaged[IMAGE_A + 0x100] ^= 1
    with Game(ram=bytes(damaged), rtc=rtc) as game:
        _continue(game)
        for name, value in expected.items():
            assert read_identity(game, name, len(value)) == value, name
