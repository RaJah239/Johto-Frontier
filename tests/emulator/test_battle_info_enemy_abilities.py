"""Battle info page 4 (Enemy Info, Ability view) lists all of the foe's
abilities with an inverted highlight bar, divider + counter, and 3-line
description, cycled via UP/DOWN."""

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
from test_battle import town_state  # noqa: F401 (fixture)

CURSOR_TILE = 0xED  # "▶"
DIVIDER_TILE = 0xBB  # "─"
DIGIT_0 = 0xF6
SLASH_TILE = 0xF3  # "/"
ABILITY_SEL_PAL = 6


def _bg_tiles(game, x, y, count):
    addr = 0x9800 + y * 32 + x
    return bytes(game.gb.memory[0, addr:addr + count])


def _bg_attrs(game, x, y, count):
    addr = 0x9800 + y * 32 + x
    return bytes(game.gb.memory[1, addr:addr + count])


def _ascii_tiles(text):
    out = []
    for ch in text:
        if "A" <= ch <= "Z":
            out.append(0x80 + ord(ch) - ord("A"))
        elif "a" <= ch <= "z":
            out.append(0xA0 + ord(ch) - ord("a"))
        elif "0" <= ch <= "9":
            out.append(DIGIT_0 + ord(ch) - ord("0"))
        elif ch == " ":
            out.append(0x7F)
        elif ch == ":":
            out.append(0x9C)
        elif ch == "/":
            out.append(SLASH_TILE)
        else:
            raise ValueError(f"Unsupported char: {ch!r}")
    return bytes(out)


def test_battle_info_enemy_abilities_layout_and_cycling(town_state):
    with Game() as game:
        game.load_state(town_state)

        # Tyranitar (species $163: Sand Stream, No Guard).
        start_wild_battle(game, enemy_species=0x163)

        game.tick(60)
        # Trainer mode with 1 living enemy party mon so RUN/INFO opens TrainerBattleInfo.
        game.write("wBattleMode", bytes((2,)))
        game.write("wOTPartyCount", bytes((1,)))
        game.write("wOTPartyMon1HP", bytes((0, 100)))

        # Open Battle Info (bottom-right of battle menu).
        game.press("down", MENU_PRESS_FRAMES, 15)
        game.press("right", MENU_PRESS_FRAMES, 15)
        game.press("a", MENU_PRESS_FRAMES, 45)

        # Page 4/4 (Enemy Info, View 1: Ability) via LEFT wrap from Page 1.
        game.press("left", MENU_PRESS_FRAMES, 30)

        # Header rows: "Foe: Tyranitar" on row 1, "Foes:1" and "Turn:" on row 2.
        assert _bg_tiles(game, 1, 1, 4) == _ascii_tiles("Foe:")
        assert _bg_tiles(game, 6, 1, 9) == _ascii_tiles("Tyranitar")
        assert _bg_tiles(game, 1, 2, 6) == _ascii_tiles("Foes:1")
        assert _bg_tiles(game, 9, 2, 5) == _ascii_tiles("Turn:")

        # Ability 1 (row 4) selected with cursor and inverted palette 6.
        assert _bg_tiles(game, 1, 4, 1) == bytes((CURSOR_TILE,))
        assert _bg_tiles(game, 2, 4, 11) == _ascii_tiles("Sand Stream")
        assert all((a & 0x07) == ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 4, 18))

        # Ability 2 (row 5) unselected.
        assert _bg_tiles(game, 1, 5, 1) == bytes((0x7F,))
        assert _bg_tiles(game, 2, 5, 8) == _ascii_tiles("No Guard")
        assert all((a & 0x07) != ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 5, 18))

        # Divider at row 6 with " 1/2" counter at cols 15..18.
        assert _bg_tiles(game, 1, 6, 14) == bytes((DIVIDER_TILE,)) * 14
        assert _bg_tiles(game, 15, 6, 4) == _ascii_tiles(" 1/2")

        # Description starts at row 7 ("Entry: summons").
        desc_row7_first = _bg_tiles(game, 1, 7, 6)
        assert desc_row7_first == _ascii_tiles("Entry:")

        # Press DOWN: moves selection to Ability 2 (No Guard), counter " 2/2", desc updates.
        game.press("down", MENU_PRESS_FRAMES, 20)
        assert _bg_tiles(game, 1, 4, 1) == bytes((0x7F,))
        assert all((a & 0x07) != ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 4, 18))
        assert _bg_tiles(game, 1, 5, 1) == bytes((CURSOR_TILE,))
        assert all((a & 0x07) == ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 5, 18))
        assert _bg_tiles(game, 15, 6, 4) == _ascii_tiles(" 2/2")
        assert _bg_tiles(game, 1, 7, 6) != desc_row7_first

        # Press UP: returns to Ability 1 (Sand Stream), counter " 1/2".
        game.press("up", MENU_PRESS_FRAMES, 20)
        assert _bg_tiles(game, 1, 4, 1) == bytes((CURSOR_TILE,))
        assert _bg_tiles(game, 15, 6, 4) == _ascii_tiles(" 1/2")
        assert _bg_tiles(game, 1, 7, 6) == desc_row7_first

        # Page 3/4 (Player Info, View 1: Ability) with Tyranitar as active player mon.
        game.write("wBattleMonSpecies", game.read("wEnemyMonSpecies"))
        game.press("left", MENU_PRESS_FRAMES, 30)

        assert _bg_tiles(game, 1, 1, 7) == _ascii_tiles("Player:")
        assert _bg_tiles(game, 9, 1, 9) == _ascii_tiles("Tyranitar")
        party_count = game.read("wPartyCount")[0]
        assert _bg_tiles(game, 1, 2, 7) == _ascii_tiles(f"Party:{party_count}")
        assert _bg_tiles(game, 9, 2, 5) == _ascii_tiles("Turn:")

        assert _bg_tiles(game, 1, 4, 1) == bytes((CURSOR_TILE,))
        assert _bg_tiles(game, 2, 4, 11) == _ascii_tiles("Sand Stream")
        assert all((a & 0x07) == ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 4, 18))
        assert _bg_tiles(game, 2, 5, 8) == _ascii_tiles("No Guard")
        assert _bg_tiles(game, 15, 6, 4) == _ascii_tiles(" 1/2")

        game.press("down", MENU_PRESS_FRAMES, 20)
        assert _bg_tiles(game, 1, 5, 1) == bytes((CURSOR_TILE,))
        assert all((a & 0x07) == ABILITY_SEL_PAL for a in _bg_attrs(game, 1, 5, 18))
        assert _bg_tiles(game, 15, 6, 4) == _ascii_tiles(" 2/2")
        assert _bg_tiles(game, 1, 7, 6) != desc_row7_first

