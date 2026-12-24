"""Pic animation tables read by 16-bit species index: AnimationPointers,
AnimationIdlePointers, FramesPointers (and the Kanto/Johto frames bank split)
and BitmasksPointers. Unown still indexes its own tables by letter."""

import re

import pytest

from harness import ROOT, SPECIES, Game, NUM_POKEMON



@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


@pytest.fixture(scope="module")
def ids():
    return SPECIES


def word(mem, bank, addr):
    return mem[bank, addr] | mem[bank, addr + 1] << 8


def run(game, routine, species, index, idle=0, reads=()):
    bank = game.symbol("wPokeAnimSpecies")[0]
    id_ = game.mon_id(species)
    index = id_ if index == species else index  # else an Unown letter
    return game.call(routine, wram_bank=bank, reads=reads, writes={
        "wPokeAnimSpecies": bytes([id_]),
        "wPokeAnimSpeciesOrUnown": bytes([index]),
        "wPokeAnimIdleFlag": bytes([idle]),
    })


def cases(ids):
    unown = ids["UNOWN"]
    return [(s, s, s) for s in range(1, NUM_POKEMON + 1) if s != unown] + \
        [(unown, letter, letter) for letter in (1, 2, 26)]


@pytest.mark.parametrize("idle", [0, 1])
def test_anim_pointer(game, ids, idle):
    mem = game.gb.memory
    for species, index, entry in cases(ids):
        unown = species == ids["UNOWN"]
        name = ("Unown" if unown else "") + ("AnimationIdlePointers" if idle else "AnimationPointers")
        bank, table = game.symbol(name)
        regs = run(game, "GetMonAnimPointer", species, index, idle,
                   reads=[("wPokeAnimPointerBank", 1), ("wPokeAnimPointerAddr", 2)])
        assert regs["wPokeAnimPointerBank"][0] == bank, species
        assert int.from_bytes(regs["wPokeAnimPointerAddr"], "little") == \
            word(mem, bank, table + 2 * (entry - 1)), (species, index)


def test_frames_pointer(game, ids):
    mem = game.gb.memory
    # the bank each species' frames were placed in (KantoFrames, JohtoFrames or Frames3)
    text = (ROOT / "gfx/pokemon/frame_pointers.asm").read_text(encoding="utf-8")
    labels = [None, *re.findall(r"^\s*dw (\w+)", text, re.M)]
    assert len({game.symbol(label)[0] for label in labels[1:]}) == 3
    for species, index, entry in cases(ids):
        unown = species == ids["UNOWN"]
        bank, table = game.symbol("UnownFramesPointers" if unown else "FramesPointers")
        regs = run(game, "GetMonFramesPointer", species, index,
                   reads=[("wPokeAnimFramesBank", 1), ("wPokeAnimFramesAddr", 2)])
        if unown:
            want_bank = game.symbol("UnownsFrames")[0]
        else:
            want_bank = game.symbol(labels[species])[0]
        assert regs["wPokeAnimFramesBank"][0] == want_bank, species
        assert int.from_bytes(regs["wPokeAnimFramesAddr"], "little") == \
            word(mem, bank, table + 2 * (entry - 1)), (species, index)


def test_bitmask_pointer(game, ids):
    mem = game.gb.memory
    for species, index, entry in cases(ids):
        unown = species == ids["UNOWN"]
        bank, table = game.symbol("UnownBitmasksPointers" if unown else "BitmasksPointers")
        regs = run(game, "GetMonBitmaskPointer", species, index,
                   reads=[("wPokeAnimBitmaskBank", 1), ("wPokeAnimBitmaskAddr", 2)])
        assert regs["wPokeAnimBitmaskBank"][0] == bank, species
        assert int.from_bytes(regs["wPokeAnimBitmaskAddr"], "little") == \
            word(mem, bank, table + 2 * (entry - 1)), (species, index)
