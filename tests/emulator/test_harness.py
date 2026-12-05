"""Exercise bank selection and reversible state in the reusable harness."""

from pathlib import Path
from tempfile import TemporaryDirectory

from harness import Game


def test_banked_memory_and_state():
    with Game() as game:
        assert game.symbol("DoBattle") == (127, 0x4000)
        data = game.rom.read_bytes()
        assert game.gb.memory[127, 0x4000] == data[127 * 0x4000]
        assert game.gb.memory[1, 0x4000] == data[0x4000]
        assert game.symbol("wPokeAnimSceneIndex") == (2, 0xD168)
        assert game.symbol("wMapGroup") == (1, 0xDCB2)
        game.write("wPokeAnimSceneIndex", b"\x42")
        assert game.read("wPokeAnimSceneIndex") == b"\x42"
        assert game.gb.memory[1, 0xD168] != 0x42
        saved = game.save_state()
        game.hits.add("observation-after-snapshot")
        game.write("wPokeAnimSceneIndex", b"\x24")
        game.load_state(saved)
        assert not game.hits
        game.hook("_TitleScreen")
        game.hook("_TitleScreen")  # helper registration is idempotent
        assert game.read("wPokeAnimSceneIndex") == b"\x42"
        with TemporaryDirectory() as artifacts:
            screenshot = Path(artifacts) / "screen.png"
            game.screenshot(screenshot)
            assert screenshot.read_bytes().startswith(b"\x89PNG\r\n\x1a\n")
