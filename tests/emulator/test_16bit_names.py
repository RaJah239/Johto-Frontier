"""Mon names, move names and move descriptions found by 16-bit index.

GetPokemonName (fixed 10-byte names), GetMoveName / GetName MOVE_NAME (string list,
scanned from the nearest MoveNameSkips entry) and PrintMoveDescription (pointer table), including EGG,
the reserved IDs and ID 0. As in CSE, index 0, -1 and EGG (-2) read the entries just
above a table indexed from 1."""

import pytest

from harness import Game, NUM_POKEMON

NUM_ATTACKS, EGG = 253, 0xFE
TERM = 0x50


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def strings(game, label, count):
    mem = game.gb.memory
    bank, a = game.symbol(label)
    out = []
    for _ in range(count):
        s = bytearray()
        while (c := mem[bank, a]) != TERM:
            s.append(c)
            a += 1
        a += 1
        out.append(bytes(s))
    return out, a


def text(raw):
    return raw.split(bytes([TERM]))[0]


@pytest.mark.parametrize("species", list(range(1, NUM_POKEMON + 1)) + [EGG, 0xFF, 0])
def test_pokemon_name(game, species):
    mem = game.gb.memory
    bank, table = game.symbol("PokemonNames")
    index = {EGG: -2, 0xFF: -1}.get(species, species)
    entry = table + 10 * (index - 1)
    want = text(bytes(mem[bank, entry + i] for i in range(10)))
    id_ = species if species in (EGG, 0xFF) else game.mon_id(species)
    regs = game.call("GetPokemonName", writes={"wNamedObjectIndex": bytes([id_])},
                     reads=[("wStringBuffer1", 11)])
    assert text(regs["wStringBuffer1"]) == want
    if species == EGG:
        assert want == b"\x84\x86\x86"  # "EGG"


def test_move_names(game):
    names, _ = strings(game, "MoveNames", 256)
    for move in list(range(1, NUM_ATTACKS + 1)) + [0]:
        regs = game.call("GetMoveName", writes={"wNamedObjectIndex": bytes([game.move_id(move)])},
                         reads=[("wStringBuffer1", 13)])
        want = (names[(move - 1) & 0xFF] + bytes([TERM]))[:13]  # 13 bytes are copied
        assert regs["wStringBuffer1"][:len(want)] == want, move


def test_get_name_move_type(game):
    """ListMoves calls GetName with MOVE_NAME directly."""
    names, _ = strings(game, "MoveNames", NUM_ATTACKS)
    move_name = 2
    for move in (1, 57, NUM_ATTACKS):
        regs = game.call("GetName", writes={"wNamedObjectType": bytes([move_name])},
                         raw_writes={"wCurSpecies": bytes([game.move_id(move)])},
                         reads=[("wStringBuffer1", 13)])
        assert text(regs["wStringBuffer1"]) == names[move - 1]


def test_move_name_skips(game):
    """MoveNameSkips points at every 64th name, where lookups start scanning."""
    mem = game.gb.memory
    bank, skips = game.symbol("MoveNameSkips")
    for n in range((NUM_ATTACKS + 63) // 64):
        _, want = strings(game, "MoveNames", n * 64)
        assert mem[bank, skips + 2 * n] | mem[bank, skips + 2 * n + 1] << 8 == want, n


def test_move_descriptions(game):
    mem = game.gb.memory
    bank, table = game.symbol("MoveDescriptions")
    _, coord = game.symbol("wTilemap")
    for move in list(range(1, NUM_ATTACKS + 1, 9)) + [NUM_ATTACKS, 0xFE, 0xFF, 0]:
        id_ = move if move >= 0xFE else game.move_id(move)
        index = game.call("GetMoveIndexFromID", A=id_)["HL"]
        index -= 0x10000 if index >= 0x8000 else 0  # reserved: -1, read above the table
        e = table + 2 * (index - 1)
        ptr = mem[bank, e] | mem[bank, e + 1] << 8
        want = bytearray()
        while (c := mem[bank, ptr + len(want)]) >= 0x7F:  # printable tiles, up to a control code
            want.append(c)
        regs = game.call("PrintMoveDescription", HL=coord + 20 * 15 + 1,
                         reads=[("wTilemap", 20 * 18)],
                         raw_writes={"wCurSpecies": bytes([id_])})
        want = bytes(want[:17])  # the first line (the row wraps after 18 tiles)
        got = regs["wTilemap"][20 * 15 + 1:20 * 15 + 1 + len(want)]
        assert got == want, move
