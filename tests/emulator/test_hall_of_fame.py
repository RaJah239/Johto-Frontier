"""AddHallOfFameEntry keeps the first and the latest team, intact."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine


def team(game, win_count, fill):
    length = game.symbol("wHallOfFamePokemonListEnd")[1] - game.symbol(
        "wHallOfFamePokemonList")[1] + 1
    data = bytes((win_count,)) + bytes((fill,)) * (length - 1)
    game.write("wHallOfFamePokemonList", data)
    return data


def add(game, data):
    call_rom_routine(game, "AddHallOfFameEntry")
    return len(data)


def test_hall_of_fame_keeps_first_and_latest_team():
    with Game() as game:
        reach_town(game)
        bank, address = game.symbol("sHallOfFame")
        slot = game.symbol("sHallOfFame2")[1] - address
        game.gb.memory[bank, address:address + slot * 2] = bytes(slot * 2)
        # what follows the two slots (the Dueling Book) must stay as it is
        end = game.symbol("sHallOfFameEnd")[1]
        assert end == address + slot * 2
        after = bytes(game.gb.memory[bank, a] for a in range(end, 0xC000))

        def stored(n):
            return bytes(game.gb.memory[bank, address + slot * n:
                                        address + slot * n + slot])

        first = team(game, 1, 0x11)
        add(game, first)
        assert stored(0) == first
        assert stored(1)[0] == 0

        second = team(game, 2, 0x22)
        add(game, second)
        assert stored(0) == second
        assert stored(1) == first  # the very first team moved to slot 1

        third = team(game, 3, 0x33)
        add(game, third)
        assert stored(0) == third
        assert stored(1) == first  # slot 1 untouched, not blanked
        assert bytes(game.gb.memory[bank, a] for a in range(end, 0xC000)) == after
