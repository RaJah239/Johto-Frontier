"""Battle animations started from a move write the move's whole 16-bit index to
wFXAnimID: the Bind release (HandleWrap), Substitute raise/lower and the other
constant animations (ldanim), and the weather item animations. In identity mode
the high byte is 0 either way, so the tests preset it to $aa, and the static
checks catch a missed site."""

import re
from pathlib import Path

import pytest

from harness import Game
from test_16bit_move_checks import MOVES, code_lines

ROOT = Path(__file__).resolve().parents[2]
SUBSTATUS_SUBSTITUTE = 4
BATTLE_SCENE = 7


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def anim_played(game, routine, *, writes=None, **regs):
    """Run `routine` until it reaches PlayBattleAnim; return wFXAnimID as a
    word. Stops there, so the animation and anything after it (text, HP bars)
    never run."""
    gb, rf, mem = game.gb, game.gb.register_file, game.gb.memory
    seen = []
    delay = game.symbol("DelayFrame")[1]

    def at_anim(_):
        if seen:
            return
        # drop the routine's frames: find the return address game.call pushed
        # (its entry: DelayFrame, or the VBlank interrupt at $0040), a byte at a
        # time: a farcall's return bank leaves it at an odd offset. With none,
        # this is the game's own animation before the routine started: skip it.
        sp = rf.SP
        while (entry := mem[sp] | mem[sp + 1] << 8) not in (delay, VBLANK):
            sp += 1
            if sp >= min(rf.SP + 0x100, 0x10000 - 2):
                return
        lo, hi = game.read("wFXAnimID", 2)
        seen.append(lo | hi << 8)
        rf.SP = sp + 2
        rf.PC = entry  # "return" to the harness's entry

    mem[game.symbol("hBattleTurn")[1]] = 0  # the player's turn (HRAM: not a writes entry)
    anim = game.symbol("PlayBattleAnim")
    gb.hook_register(*anim, at_anim, None)
    try:
        game.call(routine, writes=writes, **regs)
    finally:
        gb.hook_deregister(*anim)
    assert seen, f"{routine} played no animation"
    return seen[0]


def call_at(game, symbol, offset, **kw):
    """game.call for the code `offset` bytes from `symbol` (an unlabelled entry)."""
    bank, address = game.symbol(symbol)
    real = game.symbol

    def patched(name):
        if name == "@entry":
            return bank, address + offset
        return real(name)

    game.symbol = patched
    try:
        return anim_played(game, "@entry", **kw)
    finally:
        game.symbol = real


VBLANK = 0x0040  # the VBlank interrupt's entry, game.call's other return point
BASE = {"wOptions": b"\x00", "wFXAnimID": b"\x00\xaa"}


def test_bind_release_anim_is_trapping_move_index(game):
    for move in ("WRAP", "FIRE_SPIN", "WHIRLPOOL"):
        writes = dict(BASE, wPlayerWrapCount=b"\x02", wPlayerTrappingMove=[MOVES[move]],
                      wPlayerSubStatus3=b"\x00", wPlayerSubStatus4=b"\x00",
                      wEnemySubStatus3=b"\x00", wEnemySubStatus4=b"\x00")
        assert anim_played(game, "HandleWrap.do_it", writes=writes) == MOVES[move], move


def test_raise_sub_anim_is_substitute_index(game):
    writes = dict(BASE, wPlayerSubStatus4=bytes([1 << SUBSTATUS_SUBSTITUTE]))
    assert anim_played(game, "BattleCommand_RaiseSub", writes=writes) == MOVES["SUBSTITUTE"]


@pytest.mark.parametrize("label,move", [
    ("HandleWeatherItem.SunAnim", "SUNNY_DAY"),
    ("HandleWeatherItem.SnowAnim", "SNOW"),
    ("HandleWeatherItem.SandstormAnim", "SANDSTORM"),
])
def test_weather_item_anims(game, label, move):
    assert anim_played(game, label, writes=dict(BASE)) == MOVES[move]


def test_rain_item_anim(game):
    # the rain branch is unlabelled: it is the block before .SunAnim, the same size
    sun = game.symbol("HandleWeatherItem.SunAnim")[1]
    snow = game.symbol("HandleWeatherItem.SnowAnim")[1]
    assert call_at(game, "HandleWeatherItem.SunAnim", sun - snow, writes=dict(BASE)) == MOVES["RAIN_DANCE"]


# --- static checks --------------------------------------------------------

ANIM_PLAYERS = re.compile(r"\b(call|jmp|jp|farcall|farjp)\s+(?:nz,\s*|z,\s*)?"
                          r"(LoadAnim|BattleItemAnimCommon|\.LoadAimFarcall|\.PlayWeatherAnim)\s*$")
BODIES = {"LoadAnim", "BattleItemAnimCommon"}
# local helpers that play the animation their callers set: check the callers instead
RELAYS = {".LoadAimFarcall", ".PlayWeatherAnim:"}


def test_constant_anims_use_ldanim():
    """Every LoadAnim / BattleItemAnimCommon call sets the animation with ldanim
    (high byte included) in the lines before it."""
    left = []
    for rel, n, code, lines in code_lines(("engine", "home")):
        if rel.startswith("engine/battle_anims/") or not ANIM_PLAYERS.search(code):
            continue
        label = next((l.split(";")[0].strip() for l in reversed(lines[max(0, n - 6):n - 1])
                      if l.split(";")[0].strip() and not l.lstrip().startswith(";")), "")
        if label in RELAYS:
            continue  # its callers are checked
        before = " ".join(l.split(";")[0] for l in lines[max(0, n - 5):n - 1])
        if "ldanim" not in before:
            left.append(f"{rel}:{n}: {code.strip()}")
    assert not left, "\n".join(left)


def test_fx_anim_id_writes_set_both_bytes():
    """Each write of wFXAnimID's low byte has a high-byte write next to it
    (ldanim counts), outside LoadAnim and BattleItemAnimCommon themselves."""
    low = re.compile(r"^\s*ld \[wFXAnimID\], a\s*$")
    left = []
    for rel, n, code, lines in code_lines(("engine", "home")):
        if rel.startswith("engine/battle_anims/") or not low.match(code):
            continue
        labels = {l.split(":")[0].strip() for l in lines[max(0, n - 4):n - 1] if ":" in l.split(";")[0]}
        if labels & BODIES:
            continue
        near = " ".join(l.split(";")[0] for l in lines[max(0, n - 6):n + 5])
        if "wFXAnimID + 1" not in near and "ldanim" not in near:
            left.append(f"{rel}:{n}: {code.strip()}")
    assert not left, "\n".join(left)
