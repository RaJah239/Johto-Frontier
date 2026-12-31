"""Home wrappers that switch to a routine's bank and back (home/*.asm), called directly.

Each wrapper is checked against its banked routine called straight: same
registers and memory out, and the caller's ROM bank restored."""

import pytest

from harness import Game



@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


REGS = ("A", "B", "C", "D", "E", "HL", "zero", "carry")


def compare(game, wrapper, routine, reads=(), raw_writes=None, wrapper_regs=None, **regs):
    """Call wrapper from another ROMX bank and routine directly; return both results."""
    assert game.symbol(wrapper)[1] < 0x4000, f"{wrapper} is not in ROM0"
    caller_bank = 2 if game.symbol(routine)[0] == 1 else 1
    via = game.call(wrapper, rom_bank=caller_bank, raw_writes=raw_writes,
                    reads=[*reads, ("hROMBank", 1)], **(wrapper_regs or regs))
    direct = game.call(routine, raw_writes=raw_writes, reads=list(reads), **regs)
    assert via["hROMBank"] == bytes([caller_bank]), f"{wrapper} left the bank switched"
    return via, direct


@pytest.mark.parametrize("angle", [0, 8, 16, 24, 40, 63])
def test_sine_returns_the_result_in_a(game, angle):
    # Sine used homecall, whose `pop af` returned the caller's bank in a
    via, direct = compare(game, "Sine", "_Sine", wrapper_regs={"A": angle, "D": 0x30},
                          E=angle, D=0x30)
    assert via["A"] == direct["A"]
    assert via["HL"] == direct["HL"]


def test_print_num(game):
    number, dest = "wStringBuffer1", "wStringBuffer2"
    writes = {number: bytes([0x01, 0xE2, 0x40]), dest: bytes([0x7F]) * 12}
    hl = game.symbol(dest)[1]
    de = game.symbol(number)[1]
    via, direct = compare(game, "PrintNum", "_PrintNum", reads=[(dest, 12)], raw_writes=writes,
                          HL=hl, D=de >> 8, E=de & 0xFF, B=3, C=6)
    assert via[dest] == direct[dest]
    assert via[dest] != bytes([0x7F]) * 12
    for reg in REGS:
        assert via[reg] == direct[reg], reg


def test_load_overworld_tilemap(game):
    via, direct = compare(game, "LoadOverworldTilemap", "_LoadOverworldTilemap",
                          reads=[("wTilemap", 20 * 18)])
    assert via["wTilemap"] == direct["wTilemap"]


STUB = "wDecompressScratch"  # WRAM bank 6: code is run from here
STUB_BANK = 6
OUT = 0xD100  # the stub's body writes what it saw here


def anon_stub(game, bank, prefix=b""):
    """prefix; call AnonBankPush; db bank; a body that records f, a, the ROM
    bank and hl at OUT, then returns a = $c3, carry set, hl = $1234."""
    push = game.symbol("AnonBankPush")[1]
    hrom = game.symbol("hROMBank")[1] & 0xFF
    body = bytes([
        0xE5,                    # push hl
        0xF5, 0xE1,              # push af / pop hl
        0x7D, 0xEA, 0x00, 0xD1,  # ld a, l / ld [OUT], a (f)
        0x7C, 0xEA, 0x01, 0xD1,  # ld a, h / ld [OUT + 1], a (a)
        0xF0, hrom, 0xEA, 0x02, 0xD1,  # ldh a, [hROMBank] / ld [OUT + 2], a
        0xE1,                    # pop hl
        0x7D, 0xEA, 0x03, 0xD1,  # ld a, l / ld [OUT + 3], a
        0x7C, 0xEA, 0x04, 0xD1,  # ld a, h / ld [OUT + 4], a
        0x3E, 0xC3, 0x37,        # ld a, $c3 / scf
        0x21, 0x34, 0x12,        # ld hl, $1234
        0xC9,                    # ret
    ])
    return prefix + bytes([0xCD, push & 0xFF, push >> 8, bank]) + body


@pytest.mark.parametrize("prefix, carry", [(b"\x37", True), (b"\xb7", False)])  # scf / or a
def test_anon_bank_push(game, prefix, carry):
    target, caller = 0x21, 0x05
    code = anon_stub(game, target, prefix)
    out = game.call(STUB, rom_bank=caller, wram_bank=STUB_BANK,
                    raw_writes={STUB: code}, reads=[(STUB, 0x110), ("hROMBank", 1)],
                    A=0x5A, B=0x11, C=0x22, D=0x33, E=0x44, HL=0xBEEF)
    seen = out[STUB][OUT - 0xD000:OUT - 0xD000 + 5]
    assert seen[1] == 0x5A, "a reaches the body"
    assert bool(seen[0] & 0x10) == carry, "flags reach the body"
    assert seen[2] == target, "the body runs in the bank after the call"
    assert seen[3] | seen[4] << 8 == 0xBEEF, "hl reaches the body"
    assert out["hROMBank"] == bytes([caller]), "ret restores the caller's bank"
    assert (out["A"], out["carry"], out["HL"]) == (0xC3, True, 0x1234), "af and hl come back"
    assert (out["B"], out["C"], out["D"], out["E"]) == (0x11, 0x22, 0x33, 0x44)


def call_from(game, name, bank=1, reads=(), **kwargs):
    out = game.call(name, rom_bank=bank, reads=[*reads, ("hROMBank", 1)], **kwargs)
    assert out["hROMBank"] == bytes([bank]), f"{name} left the bank switched"
    return out


def test_get_base_data(game):
    out = call_from(game, "GetBaseData", writes={"wCurSpecies": bytes([25])},
                    reads=[("wBaseDexNo", 1), ("wCurBaseData", 4)], B=1, C=2, D=3, E=4, HL=0x5678)
    assert out["wBaseDexNo"] == game.read_raw("wCurSpecies")
    assert out["wCurBaseData"][1:4] != bytes(3)  # base stats
    assert (out["B"], out["C"], out["D"], out["E"], out["HL"]) == (1, 2, 3, 4, 0x5678)


def test_get_pokemon_name(game):
    out = call_from(game, "GetPokemonName", writes={"wNamedObjectIndex": bytes([25])},
                    reads=[("wStringBuffer1", 11)], HL=0x5678)
    name = out["wStringBuffer1"]
    assert name[10] == 0x50 and name[0] not in (0x50, 0)  # "@"
    assert out["HL"] == 0x5678
    assert out["D"] << 8 | out["E"] == game.symbol("wStringBuffer1")[1]


def test_get_map_scene_id(game):
    out = call_from(game, "GetMapSceneID", B=0xFE, C=0xFE)  # no such map
    assert out["carry"]
    assert (out["B"], out["C"]) == (0xFE, 0xFE)


def test_get_any_map_field(game):
    out = call_from(game, "GetAnyMapAttributesBank", B=1, C=1, HL=0x5678, D=9, E=8)
    assert out["A"] != 0
    assert (out["HL"], out["D"], out["E"]) == (0x5678, 9, 8)


AUDIO_REGS = {"A": 0x5A, "B": 0x11, "C": 0x22, "HL": 0xBEEF}


def assert_kept(out, d, e):
    assert (out["A"], out["B"], out["C"], out["HL"]) == (0x5A, 0x11, 0x22, 0xBEEF)
    assert (out["D"], out["E"]) == (d, e)


@pytest.mark.parametrize("song", [0, 7])
def test_play_music(game, song):
    out = call_from(game, "PlayMusic", reads=[("wMusicID", 2)], D=0x99, E=song, **AUDIO_REGS)
    assert out["wMusicID"] == bytes([song, 0])
    assert_kept(out, 0, song)  # PlayMusic clears d


def test_play_cry(game):
    out = call_from(game, "PlayCry", reads=[("wCryLength", 2)], D=0, E=24, **AUDIO_REGS)
    assert out["wCryLength"] != bytes(2)
    assert_kept(out, 0, 24)


def test_play_sfx_and_init_sound(game):
    out = call_from(game, "PlaySFX", reads=[("wCurSFX", 1)], D=0, E=3, **AUDIO_REGS)
    assert out["wCurSFX"] == bytes([3])
    assert_kept(out, 0, 3)
    assert_kept(call_from(game, "InitSound", D=7, E=8, **AUDIO_REGS), 7, 8)


def test_load_cry(game):
    species = game.mon_id(25)
    out = call_from(game, "LoadCry", reads=[("wCryLength", 2)], A=species)
    assert not out["carry"]
    assert out["wCryLength"] != bytes(2)
