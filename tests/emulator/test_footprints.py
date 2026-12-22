"""The Pokédex footprint (Pokedex_LoadAnyFootprint) is found by the species'
16-bit index, not its 8-bit ID: Footprints has an entry per index from 1."""

import pytest

from harness import Game
from test_16bit_wild import SPECIES

FOOTPRINT_SIZE = 4 * 8  # 4 1bpp tiles


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.mark.parametrize("name", ["QUILAVA", "MEWTWO", list(SPECIES)[-1]])
def test_footprint_is_the_species_own(booted, name):
    index = SPECIES[name]
    with Game() as game:
        game.load_state(booted)
        for other in range(1, 41):  # give IDs out first, so the ID is not the index
            if other != index:
                game.mon_id(other)
        id_ = game.mon_id(index)
        assert id_ != index or game.identity_ids
        requests = []
        regs = game.gb.register_file
        game.gb.hook_register(*game.symbol("Request1bpp"),
                              lambda _: requests.append((regs.B, regs.C, regs.D << 8 | regs.E)), None)
        game.call("Pokedex_LoadAnyFootprint", limit=60, raw_writes={"wTempSpecies": bytes((id_,))})
        bank, table = game.symbol("Footprints")
        assert requests[0] == (bank, 4, table + FOOTPRINT_SIZE * (index - 1))
