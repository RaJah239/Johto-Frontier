"""Pokedex seen/caught flags by 16-bit species index (Phase 5 of docs/16bit_upgrade_plan.md).

wPokedexCaught and wPokedexSeen hold a flag per index - 1 for MAX_DEX_ORDER_LENGTH
(512) species. The home routines take the species ID; PokedexFlagAction takes
the index in bc and the action in d.
"""

import re
from pathlib import Path

import pytest

from harness import Game

ROOT = Path(__file__).resolve().parents[2]
MAX_DEX = 512
RESET, SET, CHECK = 0, 1, 2
EGG = 0xFE


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        for name in ("wPokedexCaught", "wPokedexSeen"):
            game.write(name, bytes(MAX_DEX // 8))
        yield game


def flags(game, name):
    data = game.read(name, MAX_DEX // 8)
    return {i + 1 for i in range(MAX_DEX) if data[i // 8] >> (i % 8) & 1}


def test_flag_arrays_are_saved_and_sized(game):
    for name, first, end in (("wPokedexCaught", "wPlayerData", "wPlayerDataEnd"),
                             ("wPokedexSeen", "wPokemonData", "wPokemonDataEnd")):
        bank, addr = game.symbol(name)
        assert game.symbol("wEnd" + name[1:])[1] - addr == MAX_DEX // 8
        assert bank == game.symbol(first)[0] == 1
        assert game.symbol(first)[1] <= addr and addr + MAX_DEX // 8 <= game.symbol(end)[1]


def test_pokedex_flag_action_by_index(game):
    caught = game.symbol("wPokedexCaught")[1]
    for index in (1, 255, 256, 300, MAX_DEX):
        out = game.call("PokedexFlagAction", HL=caught, B=index >> 8, C=index & 0xFF, D=SET, E=0x5A)
        assert out["D"] == SET and out["E"] == 0x5A  # de preserved
    assert flags(game, "wPokedexCaught") == {1, 255, 256, 300, MAX_DEX}
    assert flags(game, "wPokedexSeen") == set()
    for index, expected in ((300, True), (299, False), (MAX_DEX, True)):
        out = game.call("PokedexFlagAction", HL=caught, B=index >> 8, C=index & 0xFF, D=CHECK)
        assert (not out["zero"]) == expected and bool(out["A"]) == expected and bool(out["C"]) == expected
    game.call("PokedexFlagAction", HL=caught, B=1, C=300 & 0xFF, D=RESET)
    assert flags(game, "wPokedexCaught") == {1, 255, 256, MAX_DEX}
    # index 0, past the flags or reserved: nothing written, never set
    before = game.read("wPokedexCaught", MAX_DEX // 8 + 8)
    for index in (0, MAX_DEX + 1, 0xFF00 | EGG, 0xFFFF):
        out = game.call("PokedexFlagAction", HL=caught, B=index >> 8, C=index & 0xFF, D=SET)
        out = game.call("PokedexFlagAction", HL=caught, B=index >> 8, C=index & 0xFF, D=CHECK)
        assert out["zero"] and out["A"] == 0 and out["C"] == 0, hex(index)
    assert game.read("wPokedexCaught", MAX_DEX // 8 + 8) == before


def test_species_id_routines(game):
    game.call("SetSeenAndCaughtMon", A=game.mon_id(0x19))
    game.call("SetSeenMon", A=game.mon_id(1))
    game.call("SetSeenMon", A=game.mon_id(252))
    assert flags(game, "wPokedexCaught") == {0x19}
    assert flags(game, "wPokedexSeen") == {1, 0x19, 252}
    assert not game.call("CheckCaughtMon", A=game.mon_id(0x19), E=0x33)["zero"]
    assert game.call("CheckCaughtMon", A=game.mon_id(1))["zero"]
    out = game.call("CheckSeenMon", A=game.mon_id(252), D=0x44, E=0x33)
    assert not out["zero"] and out["E"] == 0x33
    assert game.call("CheckSeenMon", A=game.mon_id(2))["zero"]
    assert game.call("CheckSeenMon", A=EGG)["zero"]
    game.call("SetSeenMon", A=EGG)
    assert flags(game, "wPokedexSeen") == {1, 0x19, 252}


FLAG_CALLS = r"(?:call|jmp|jp|jr)\s+(?:SetSeenAndCaughtMon|SetSeenMon|CheckCaughtMon|CheckSeenMon)\b"


def test_static_no_old_flag_convention():
    for path in (ROOT / "engine").rglob("*.asm"):
        rel = path.relative_to(ROOT).as_posix()
        lines = path.read_text(errors="replace").splitlines()
        code = [(n, l.split(";")[0].strip()) for n, l in enumerate(lines, 1)]
        code = [(n, l) for n, l in code if l]
        for (n, line), (_, prev) in zip(code[1:], code):
            if re.match(FLAG_CALLS, line):
                assert prev != "dec a", f"{rel}:{n}: species ID - 1 passed to a dex flag routine"
        text = "\n".join(l for _, l in code)
        # the flag arrays are only counted, or set through the home routines
        for m in re.finditer(r"ld hl, (wPokedex(?:Caught|Seen))\n(.*)\n(.*)", text):
            assert m.group(2) == f"ld b, wEnd{m.group(1)[1:]} - {m.group(1)}" or \
                m.group(2).startswith("ld d, "), f"{rel}: {m.group(0)}"
    assert "NUM_POKEMON" not in (ROOT / "engine/menus/intro_menu.asm").read_text().split(
        "Continue_DisplayPokedexNumCaught:")[1].split("Continue_DisplayGameTime")[0]


@pytest.mark.parametrize("bits", [0, 1, 200, 255, 256, 300, 512])
def test_count_set_bits_is_16bit(bits):
    flags = bytearray(64)
    for i in range(bits):
        flags[i // 8] |= 1 << (i % 8)
    with Game() as game:
        game.tick(400)
        regs = game.call("CountSetBits", HL=game.symbol("wPokedexCaught")[1], B=64, E=0x5A,
                         writes={"wPokedexCaught": bytes(flags)},
                         reads=[("wNumSetBitsWord", 2)])
    assert (regs["B"] << 8 | regs["C"]) == bits
    assert regs["wNumSetBitsWord"] == bits.to_bytes(2, "big")
    assert regs["A"] == min(bits, 255)
    assert regs["E"] == 0x5A


@pytest.mark.parametrize("number", [0, 7, 99, 100, 255, 256, 300, 512, 999])
def test_dex_grid_number_string_is_16bit(number):
    with Game() as game:
        game.tick(400)
        bank = game.symbol("wDexGridNumBuf")[0]
        zero = game.call("DexGrid_NumberString16", B=0, C=0, wram_bank=bank or 1,
                         reads=[("wDexGridNumBuf", 4)])["wDexGridNumBuf"][0]
        regs = game.call("DexGrid_NumberString16", B=number >> 8, C=number & 0xFF,
                         wram_bank=bank or 1, reads=[("wDexGridNumBuf", 4)])
    digits = bytes(zero + int(d) for d in f"{number:03}")
    assert regs["wDexGridNumBuf"][:3] == digits


DIGIT_0, TERMINATOR = 0xF6, 0x50


@pytest.mark.parametrize("caught", [7, 255, 300])
def test_continue_screen_prints_a_16bit_caught_count(caught):
    flags = bytearray(64)
    for i in range(caught):
        flags[i // 8] |= 1 << (i % 8)
    with Game() as game:
        game.tick(400)
        tilemap = game.symbol("wTilemap")[1]
        status = game.read("wStatusFlags")[0] | 1  # STATUSFLAGS_POKEDEX_F
        regs = game.call("Continue_DisplayPokedexNumCaught", HL=tilemap,
                         writes={"wPokedexCaught": bytes(flags), "wStatusFlags": bytes([status]),
                                 "wTilemap": bytes(3)},
                         reads=[("wTilemap", 3)])
    assert regs["wTilemap"] == f"{caught:>3}".encode().translate(
        bytes.maketrans(b" 0123456789", bytes([0] + [DIGIT_0 + d for d in range(10)])))


@pytest.mark.parametrize("seen,caught", [(9, 3), (300, 256)])
def test_oaks_pc_prints_16bit_counts(seen, caught):
    with Game() as game:
        game.tick(400)
        regs = game.call("Rate.UpdateRatingBuffers",
                         writes={"wTempPokedexSeenCount": seen.to_bytes(2, "big"),
                                 "wTempPokedexCaughtCount": caught.to_bytes(2, "big")},
                         reads=[("wStringBuffer3", 4), ("wStringBuffer4", 4)])
    for name, n in (("wStringBuffer3", seen), ("wStringBuffer4", caught)):
        text = bytes(DIGIT_0 + int(d) for d in str(n)) + bytes([TERMINATOR])
        assert regs[name][:len(text)] == text, name


def test_trainer_card_prints_the_16bit_caught_count():
    # the count is printed inside the card's drawing: check the print reads the word
    card = (ROOT / "engine/menus/trainer_card.asm").read_text()
    assert re.search(r"call CountSetBits\n\tld de, wNumSetBitsWord\n\thlcoord 15, 10\n"
                     r"\tlb bc, 2, 3\n", card)