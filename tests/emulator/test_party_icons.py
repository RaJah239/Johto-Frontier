"""Party menu icons bounce, except for fainted, asleep or paralyzed mons."""

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import Game
from test_battle import call_rom_routine, town_state  # noqa: F401 (fixture)

ANIM_SEQ_ID = 2  # SPRITEANIMSTRUCT_ANIM_SEQ_ID
FUNC_NULL, FUNC_PARTY_MON = 0, 1
SLP, PAR, PSN = 0x02, 0x40, 0x08


def first_icon_seq(game):
    bank, address = game.symbol("wSpriteAnimationStructs")
    assert game.gb.memory[bank, address] != 0  # the lead mon's icon is in use
    return game.gb.memory[bank, address + ANIM_SEQ_ID]


def open_party(game, *, status=0, hp=None):
    start_wild_battle(game, enemy_species=0xD9)
    game.tick(60)
    game.write("wPartyMon1Status", bytes((status,)))
    if hp is not None:
        game.write("wPartyMon1HP", hp)
    game.press("down", MENU_PRESS_FRAMES, 30)  # PKMN
    game.press("a", MENU_PRESS_FRAMES, 90)  # the party menu


def test_healthy_party_icon_bounces(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game)
        assert first_icon_seq(game) == FUNC_PARTY_MON


def test_poisoned_party_icon_still_bounces(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game, status=PSN)
        assert first_icon_seq(game) == FUNC_PARTY_MON


def test_asleep_party_icon_holds_still(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game, status=SLP)
        assert first_icon_seq(game) == FUNC_NULL


def test_paralyzed_party_icon_holds_still(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game, status=PAR)
        assert first_icon_seq(game) == FUNC_NULL


def test_fainted_party_icon_holds_still(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game, hp=b"\x00\x00")
        assert first_icon_seq(game) == FUNC_NULL


def test_unfreezing_the_icons_keeps_a_still_one_still(town_state):
    with Game() as game:
        game.load_state(town_state)
        open_party(game, status=PAR)
        call_rom_routine(game, "UnfreezeMonIcons")
        assert first_icon_seq(game) == FUNC_NULL
        game.write("wPartyMon1Status", b"\x00")
        call_rom_routine(game, "UnfreezeMonIcons")
        assert first_icon_seq(game) == FUNC_PARTY_MON
