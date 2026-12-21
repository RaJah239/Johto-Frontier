"""Wild area special moves: Ruins of Alph wild Eevee always knows Growth last."""

from pathlib import Path
import re
import pytest

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine, queue_warp

ROOT = Path(__file__).resolve().parents[2]

WILD_BATTLE = 1
TRAINER_BATTLE = 2

RUINS_OF_ALPH_OUTSIDE = (3, 22)
RUINS_OF_ALPH_INNER_CHAMBER = (3, 27)
ROUTE_1 = (15, 3)
ECRUTEAK_POKECENTER_1F = (4, 3)
SCREEN_WIDTH = 20


def _parse_const(rel_path: str, name: str) -> int:
    value = 0
    const_re = re.compile(r"^\s*const\s+([A-Z0-9_]+)\b")
    def_re = re.compile(r"^\s*const_def(?:\s+(\d+))?")
    skip_re = re.compile(r"^\s*const_skip(?:\s+(\d+))?")
    for line in (ROOT / rel_path).read_text(encoding="utf-8").splitlines():
        if m := def_re.match(line):
            value = int(m.group(1)) if m.group(1) else 0
        elif m := skip_re.match(line):
            value += int(m.group(1)) if m.group(1) else 1
        elif m := const_re.match(line):
            if m.group(1) == name:
                return value
            value += 1
    raise KeyError(f"{name} not found in {rel_path}")


LANDMARK_RUINS_OF_ALPH = _parse_const("constants/landmark_constants.asm", "LANDMARK_RUINS_OF_ALPH")
EEVEE = _parse_const("constants/pokemon_constants.asm", "EEVEE")
SMEARGLE = _parse_const("constants/pokemon_constants.asm", "SMEARGLE")
GROWTH = _parse_const("constants/move_constants.asm", "GROWTH")
ABSORB = _parse_const("constants/move_constants.asm", "ABSORB")
ACID = _parse_const("constants/move_constants.asm", "ACID")
AGILITY = _parse_const("constants/move_constants.asm", "AGILITY")
BITE = _parse_const("constants/move_constants.asm", "BITE")


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def _load_wild_enemy(game, map_pair, species, level):
    group, number = map_pair
    game.write("wMapGroup", bytes((group, number)))
    game.write("wBattleMode", bytes((WILD_BATTLE,)))
    game.write("wEnemySubStatus5", b"\x00")
    game.write("wTempEnemyMonSpecies", bytes((species,)))
    game.write("wCurPartySpecies", bytes((species,)))
    game.write("wCurPartyLevel", bytes((level,)))
    call_rom_routine(game, "LoadEnemyMon")
    moves = list(game.read("wEnemyMonMoves", 4))
    pps = list(game.read("wEnemyMonPP", 4))
    return moves, pps


def test_table_contains_ruins_of_alph_growth_eevee(town_state):
    with Game() as game:
        game.load_state(town_state)
        bank, addr = game.symbol("WildAreaSpecialMoves")
        entries = []
        while True:
            landmark = game.gb.memory[bank, addr]
            if landmark == 0xFF:
                break
            # db landmark, dw species index, dw move index
            mem = [game.gb.memory[bank, addr + i] for i in range(1, 5)]
            species = mem[0] | mem[1] << 8
            move = mem[2] | mem[3] << 8
            entries.append((landmark, species, move))
            addr += 5
        assert (LANDMARK_RUINS_OF_ALPH, EEVEE, GROWTH) in entries


@pytest.mark.parametrize("map_pair", (RUINS_OF_ALPH_OUTSIDE, RUINS_OF_ALPH_INNER_CHAMBER))
@pytest.mark.parametrize("level", (5, 50))
def test_load_enemy_mon_ruins_of_alph_eevee_gets_growth_last(town_state, map_pair, level):
    with Game() as game:
        game.load_state(town_state)
        baseline_moves, _ = _load_wild_enemy(game, ROUTE_1, EEVEE, level)
        assert GROWTH not in baseline_moves

        moves, pps = _load_wild_enemy(game, map_pair, EEVEE, level)
        nonzero = [m for m in moves if m != 0]
        assert nonzero[-1] == GROWTH
        assert moves.count(GROWTH) == 1
        growth_idx = moves.index(GROWTH)
        assert pps[growth_idx] > 0

        baseline_nonzero = [m for m in baseline_moves if m != 0]
        if len(baseline_nonzero) < 4:
            assert nonzero == baseline_nonzero + [GROWTH]
        else:
            assert moves == baseline_moves[1:] + [GROWTH]


def test_load_enemy_mon_non_matching_area_or_species_unchanged(town_state):
    with Game() as game:
        game.load_state(town_state)
        route1_eevee_moves, _ = _load_wild_enemy(game, ROUTE_1, EEVEE, 5)
        assert GROWTH not in route1_eevee_moves

        ruins_smeargle_moves, _ = _load_wild_enemy(game, RUINS_OF_ALPH_OUTSIDE, SMEARGLE, 25)
        assert GROWTH not in ruins_smeargle_moves


def test_apply_special_move_shift_duplicate_and_mode_guards(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wMapGroup", bytes(RUINS_OF_ALPH_OUTSIDE))
        game.write("wCurPartySpecies", bytes((EEVEE,)))

        # Full 4-move set shifts left so Growth lands in slot 4.
        game.write("wBattleMode", bytes((WILD_BATTLE,)))
        game.write("wEnemyMonMoves", bytes((ABSORB, ACID, AGILITY, BITE)))
        call_rom_routine(game, "ApplyWildAreaSpecialMove")
        assert list(game.read("wEnemyMonMoves", 4)) == [ACID, AGILITY, BITE, GROWTH]

        # Already knowing Growth does not add a duplicate.
        existing = [GROWTH, ABSORB, 0, 0]
        game.write("wEnemyMonMoves", bytes(existing))
        call_rom_routine(game, "ApplyWildAreaSpecialMove")
        assert list(game.read("wEnemyMonMoves", 4)) == existing

        # Non-wild modes (gift/overworld = 0, trainer = 2) are untouched.
        for mode in (0, TRAINER_BATTLE):
            game.write("wBattleMode", bytes((mode,)))
            initial = [ABSORB, ACID, 0, 0]
            game.write("wEnemyMonMoves", bytes(initial))
            call_rom_routine(game, "ApplyWildAreaSpecialMove")
            assert list(game.read("wEnemyMonMoves", 4)) == initial


def _encode_text(text: str) -> bytes:
    out = bytearray()
    for ch in text:
        if "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif ch == " ":
            out.append(0x7F)
        elif ch == ":":
            out.append(0x9C)
        else:
            raise ValueError(f"Unsupported char {ch!r}")
    return bytes(out)


def _tilemap_at(game, x, y, length):
    bank, base = game.symbol("wTilemap")
    addr = base + y * SCREEN_WIDTH + x
    return bytes(game.gb.memory[bank, addr + i] for i in range(length))


def test_ecruteak_pokecenter_scientist_wild_area_special_moves_menu(town_state):
    """Ecruteak Pokecenter Scientist opens WildAreaSpecialMovesMenu showing
    landmarks in the scrolling list and species/move in the detail box."""
    with Game() as game:
        game.load_state(town_state)
        group, number = ECRUTEAK_POKECENTER_1F
        queue_warp(game, group, number, 5, 4)
        game.tick(300)
        assert game.read("wMapGroup", 2) == bytes((group, number))
        game.press("up", 2, 15)

        # Talk -> intro text (cont, para, waitbutton) -> WildAreaSpecialMovesMenu
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)
        game.press("a", 2, 60)

        # Verify title box, list rows, and detail box for Ruins Of Alph / Eevee / Growth
        assert _tilemap_at(game, 1, 1, 18) == _encode_text("WILD SPECIAL MOVES")
        assert _tilemap_at(game, 2, 4, 13) == _encode_text("Ruins Of Alph")
        assert _tilemap_at(game, 2, 6, 6) == _encode_text("Cancel")
        assert _tilemap_at(game, 1, 15, 5) == _encode_text("Eevee")
        assert _tilemap_at(game, 1, 16, 12) == _encode_text("Move: Growth")

        # Pressing A on an entry keeps the browser open
        game.press("a", 2, 30)
        assert _tilemap_at(game, 1, 1, 18) == _encode_text("WILD SPECIAL MOVES")

        # Moving down to Cancel clears the detail box
        game.press("down", 2, 30)
        assert _tilemap_at(game, 1, 15, 18) == b"\x7f" * 18
        assert _tilemap_at(game, 1, 16, 18) == b"\x7f" * 18

        # Moving back up restores the entry details
        game.press("up", 2, 30)
        assert _tilemap_at(game, 1, 15, 5) == _encode_text("Eevee")
        assert _tilemap_at(game, 1, 16, 12) == _encode_text("Move: Growth")

        # Pressing B exits cleanly and restores the overworld
        game.press("b", 2, 60)
        assert _tilemap_at(game, 1, 1, 18) != _encode_text("WILD SPECIAL MOVES")
