"""overworldmon: shared pic + cry script for Pokemon NPCs.

Strawberry (Violet nickname house) runs the real script through the dispatcher.
The species is always marked as seen; the pic only appears with pokepics on.
"""

import pytest

from battle_setup import queue_script
from harness import SPECIES, Game, NUM_POKEMON
from opening import reach_town

PIDGEOTTO = SPECIES["PIDGEOTTO"]  # constants/pokemon_constants.asm
POKE_PICS = 1  # wOptions4 bit; set means the pic is skipped


@pytest.fixture(scope="module")
def town():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game, game.save_state()


def run_bird(game, snapshot, pics_skipped):
    game.load_state(snapshot)
    seen = bytearray(game.read("wPokedexSeen", (NUM_POKEMON + 7) // 8))
    seen[(PIDGEOTTO - 1) // 8] &= ~(1 << ((PIDGEOTTO - 1) % 8))
    game.write("wPokedexSeen", bytes(seen))
    options = game.read("wOptions4")[0]
    options = (options | (1 << POKE_PICS)) if pics_skipped else (options & ~(1 << POKE_PICS))
    game.write("wOptions4", bytes((options,)))
    game.hook("PlayerEvents")
    game.hook("Pokepic")
    game.hits.clear()
    queue_script(game, "VioletNicknameSpeechHouseBirdScript")
    game.tick(300)
    shown = "Pokepic" in game.hits
    game.hits.clear()
    game.until(lambda: "PlayerEvents" in game.hits, limit=3000, button="a")
    seen_after = game.read("wPokedexSeen", (NUM_POKEMON + 7) // 8)
    return shown, bool(seen_after[(PIDGEOTTO - 1) // 8] & (1 << ((PIDGEOTTO - 1) % 8)))


def test_pic_shown_and_species_seen_with_pokepics_on(town):
    game, snapshot = town
    shown, seen = run_bird(game, snapshot, pics_skipped=False)
    assert shown
    assert seen


def test_pic_skipped_but_species_seen_with_pokepics_off(town):
    game, snapshot = town
    shown, seen = run_bird(game, snapshot, pics_skipped=True)
    assert not shown
    assert seen
