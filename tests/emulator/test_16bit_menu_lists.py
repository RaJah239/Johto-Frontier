"""Species/move lists stored as 16-bit indexes and read through the ID lookup:
Buena's password options, MonMenuOptions field moves, SpriteMons and the
pager card icons."""

import pytest

from harness import Game, NUM_POKEMON

BUENA_MON, BUENA_ITEM, BUENA_MOVE = 0, 1, 2
NUM_PASSWORD_CATEGORIES = 11
MONMENU_FIELD_MOVE = 0


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def word(mem, bank, addr):
    return mem[bank, addr] | mem[bank, addr + 1] << 8


def read_string(game, addr, bank=1):
    mem, out = game.gb.memory, []
    while (c := mem[bank, addr] if addr >= 0xD000 else mem[addr]) != 0x50 and len(out) < 20:
        out.append(c)
        addr += 1
    return bytes(out)


def name_of(game, routine, value):
    _, buf = game.symbol("wStringBuffer1")
    to_id = {"GetPokemonName": game.mon_id, "GetMoveName": game.move_id}.get(routine, int)
    game.call(routine, writes={"wNamedObjectIndex": bytes([to_id(value)])})
    return read_string(game, buf)


def test_buenas_password_options(game):
    mem = game.gb.memory
    bank, table = game.symbol("BuenasPasswordTable")
    checked = 0
    for group in range(NUM_PASSWORD_CATEGORIES):
        row = word(mem, bank, table + 2 * group)
        kind = mem[bank, row]
        if kind not in (BUENA_MON, BUENA_ITEM, BUENA_MOVE):
            continue
        for option in range(3):
            value = word(mem, bank, row + 2 + 2 * option)
            routine = {BUENA_MON: "GetPokemonName", BUENA_ITEM: "GetItemName",
                       BUENA_MOVE: "GetMoveName"}[kind]
            want = name_of(game, routine, value if kind != BUENA_ITEM else value & 0xFF)
            regs = game.call("GetBuenasPassword", C=group << 4 | option)
            assert read_string(game, regs["D"] << 8 | regs["E"]) == want, (group, option)
            checked += 1
    assert checked >= 18


def test_mon_menu_field_move_names(game):
    mem = game.gb.memory
    bank, table = game.symbol("MonMenuOptions")
    entry = table
    seen = 0
    while mem[bank, entry] == MONMENU_FIELD_MOVE:
        item, move = mem[bank, entry + 1], word(mem, bank, entry + 2)
        want = name_of(game, "GetMoveName", move)
        regs = game.call("GetMonMenuString", A=item)
        assert read_string(game, regs["D"] << 8 | regs["E"]) == want, item
        entry += 4
        seen += 1
    assert seen == 7


@pytest.mark.parametrize("table,count", [("SpriteMons", 9), ("PagerCardIconSpecies", 10)])
def test_species_word_lists(game, table, count):
    """Every entry is a real species index (1 to NUM_POKEMON), not two packed IDs."""
    mem = game.gb.memory
    bank, addr = game.symbol(table)
    for i in range(count):
        assert 1 <= word(mem, bank, addr + 2 * i) <= NUM_POKEMON, (table, i)


def test_battle_plaza_tutor_list(game):
    """The tutor menu lists positions 1-30; .TutorMoves gives each its move."""
    mem = game.gb.memory
    script = "BattlePlazaMartTutorScript"
    bank, items = game.symbol(f"{script}.FullMoveList")
    _, moves = game.symbol(f"{script}.TutorMoves")
    count = mem[bank, items]
    assert count == 30
    for pos in range(1, count + 1):
        assert mem[bank, items + 1 + 2 * (pos - 1)] == pos
        regs = game.call(f"{script}.GetSelectedMove", A=pos, D=0x56, E=0x78)
        assert game.move_index(regs["A"]) == word(mem, bank, moves + 2 * (pos - 1)), pos
        assert (regs["D"], regs["E"]) == (0x56, 0x78)
    assert mem[bank, items + 1 + 2 * count] == 0xFF
