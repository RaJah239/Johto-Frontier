"""Ultimate (engine/abilities/ultimate.asm) in real wild battles."""

import pytest

from battle_setup import start_wild_battle, MENU_PRESS_FRAMES
from harness import MOVES, SPECIES, Game
from opening import reach_town

MEWTWO, SALAMENCE = SPECIES["MEWTWO"], SPECIES["SALAMENCE"]
GROWL, HAZE, KNOCK_OFF, ROAR = (MOVES[m] for m in ("GROWL", "HAZE", "KNOCK_OFF", "ROAR"))
SEISMIC_TOSS, SPLASH, TACKLE = (MOVES[m] for m in ("SEISMIC_TOSS", "SPLASH", "TACKLE"))
THUNDER_WAVE, TOXIC = MOVES["THUNDER_WAVE"], MOVES["TOXIC"]
WEATHER_SANDSTORM = 3
BASE_STAT_LEVEL = 7
LEFTOVERS = 0x92


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def as_mewtwo(game):
    """Make the player's lead a Mewtwo (its stats are kept)."""
    game.write("wPartySpecies", [MEWTWO])
    game.write("wPartyMon1Species", [MEWTWO])


def begin(game, state, *, moves, enemy_moves=(SPLASH,), enemy=None,
          player_mewtwo=False):
    game.load_state(state)
    game.write("wPartyMon1Moves", list(moves) + [0] * (4 - len(moves)))
    game.write("wPartyMon1PP", bytes((20,) * len(moves)) + bytes(4 - len(moves)))
    game.write("wPartyMon1Status", b"\x00")
    if player_mewtwo:
        as_mewtwo(game)
    start_wild_battle(game, enemy_species=enemy)
    game.write("wEnemyMonMoves", list(enemy_moves) + [0] * (4 - len(enemy_moves)))
    game.write("wEnemyMonPP", bytes((20,) * len(enemy_moves)) + bytes(4 - len(enemy_moves)))


def take_turn(game, slot=0):
    game.hits.discard("BattleMenu")
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    for _ in range(slot):
        game.press("down", MENU_PRESS_FRAMES, 20)
    game.press("a", MENU_PRESS_FRAMES, 30)
    game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")


def hp(game, name):
    return int.from_bytes(game.read(name, 2), "big")


def test_wild_mewtwo_shows_its_popup_on_entry(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.hook("AnnounceNeutralizingGas.ultimate")
        start_wild_battle(game, enemy_species=MEWTWO)
        assert game.read_species("wEnemyMonSpecies") == MEWTWO
        assert "AnnounceNeutralizingGas.ultimate" in game.hits
        assert game.read("wNeutralizingGas") == b"\x01"  # the player's suppressed


@pytest.mark.parametrize("move", (GROWL, THUNDER_WAVE, TOXIC, SEISMIC_TOSS, ROAR),
                         ids=["growl", "thunder-wave", "toxic", "seismic-toss", "roar"])
def test_blocked_moves_fail_against_mewtwo(town_state, move):
    with Game() as game:
        begin(game, town_state, moves=(move,), enemy=MEWTWO)
        game.hook("UltimateMoveCheck.blocked")
        before = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert "UltimateMoveCheck.blocked" in game.hits
        assert game.read("wBattleMode") == b"\x01"  # Roar didn't end it
        assert game.read_species("wEnemyMonSpecies") == MEWTWO
        assert game.read("wEnemyMonStatus") == b"\x00"
        assert game.read("wEnemyAtkLevel") == bytes((BASE_STAT_LEVEL,))
        assert hp(game, "wEnemyMonHP") == before


def test_damaging_move_still_hits_mewtwo(town_state):
    with Game() as game:
        begin(game, town_state, moves=(TACKLE,), enemy=MEWTWO)
        game.hook("UltimateMoveCheck.blocked")
        before = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert "UltimateMoveCheck.blocked" not in game.hits
        assert hp(game, "wEnemyMonHP") < before


def test_knock_off_keeps_mewtwos_item(town_state):
    with Game() as game:
        begin(game, town_state, moves=(KNOCK_OFF,), enemy=MEWTWO)
        game.write("wEnemyMonItem", bytes((LEFTOVERS,)))
        # survives a critical Knock Off: a KO would end the battle before the menu
        game.write("wEnemyMonHP", (200).to_bytes(2, "big"))
        game.write("wEnemyMonMaxHP", (200).to_bytes(2, "big"))
        game.hook("UltimateKeepsItem")
        take_turn(game)
        assert game.read("wEnemyMonItem") == bytes((LEFTOVERS,))


def test_foes_growl_and_haze_leave_player_mewtwo_alone(town_state):
    with Game() as game:
        begin(game, town_state, moves=(SPLASH,), enemy_moves=(GROWL,),
              player_mewtwo=True)
        take_turn(game)
        assert game.read("wPlayerAtkLevel") == bytes((BASE_STAT_LEVEL,))

        game.write("wPlayerAtkLevel", bytes((BASE_STAT_LEVEL + 2,)))
        game.write("wEnemyMonMoves", [HAZE, 0, 0, 0])
        take_turn(game)
        assert game.read("wPlayerAtkLevel") == bytes((BASE_STAT_LEVEL + 2,))


def test_player_mewtwo_suppresses_intimidate(town_state):
    with Game() as game:
        game.load_state(town_state)
        as_mewtwo(game)
        start_wild_battle(game, enemy_species=SALAMENCE)
        assert game.read_species("wEnemyMonSpecies") == SALAMENCE
        assert game.read("wNeutralizingGas") == b"\x02"  # the enemy's suppressed
        assert game.read("wPlayerAtkLevel") == bytes((BASE_STAT_LEVEL,))


def test_player_mewtwo_takes_no_sandstorm_damage(town_state):
    with Game() as game:
        begin(game, town_state, moves=(SPLASH,), player_mewtwo=True)
        game.write("wBattleWeather", bytes((WEATHER_SANDSTORM,)))
        game.write("wWeatherCount", b"\x05")
        game.write("wEnemyMonType1", bytes((0,)) * 2)  # NORMAL: sand hurts it
        player, enemy = hp(game, "wBattleMonHP"), hp(game, "wEnemyMonHP")
        game.hook("ShowAbilityPopupCore")
        take_turn(game)
        assert hp(game, "wBattleMonHP") == player
        assert hp(game, "wEnemyMonHP") < enemy
        assert "ShowAbilityPopupCore" not in game.hits  # silent: no popup each turn


def test_wild_ai_skips_moves_blocked_by_ultimate(town_state):
    with Game() as game:
        begin(game, town_state, moves=(SPLASH,), enemy_moves=(GROWL, TACKLE),
              player_mewtwo=True)
        game.hook("UltimateMoveCheck.blocked")
        for _ in range(4):
            take_turn(game)
        assert "UltimateMoveCheck.blocked" not in game.hits


def test_seismic_toss_deals_its_level_to_a_non_ultimate_mon(town_state):
    # UltimateFixedDamage once lost the damage's high byte (left the species
    # there): Seismic Toss hit for species * 256 + level.
    with Game() as game:
        begin(game, town_state, moves=(SEISMIC_TOSS,), enemy=SALAMENCE)
        game.write("wEnemyMonType", b"\x00\x00")  # Normal: Fighting hits it
        level = game.read("wBattleMonLevel")[0]
        before = hp(game, "wEnemyMonHP")
        assert before > level
        game.hook("UltimateMoveCheck.blocked")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") == before - level
