"""The party menu hides the follower marker and its Start toggle while the
party holds Battle Factory rentals, and the player's choice comes back with
their own party."""

from harness import Game
from opening import reach_town
from test_battle import call_rom_routine

PARTY_MENU_FOLLOWER_TILE = 0x5D
SCREEN_WIDTH = 20
Z_FLAG = 0x80


def marker_rows(game):
    count = game.read("wPartyCount")[0]
    tilemap = game.read("wTilemap", SCREEN_WIDTH * 12)
    return [slot for slot in range(count)
            if tilemap[(1 + 2 * slot) * SCREEN_WIDTH + 2]
            == PARTY_MENU_FOLLOWER_TILE]


def can_choose_follower(game):
    call_rom_routine(game, "PartyMenuCanChooseFollower")
    return bool(game.gb.register_file.F & Z_FLAG)


def test_borrowed_team_hides_follower_and_keeps_selection():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        game.write("wSelectedFollower", b"\x01")
        game.write("wPartyMenuActionText", b"\x00")
        game.write("wBattleMode", b"\x00")
        game.write("wLinkMode", b"\x00")

        game.write("wCopyEnemyParty", b"\x00")
        call_rom_routine(game, "PlacePartyMenuFollowerIcon")
        assert marker_rows(game) == [0]
        assert can_choose_follower(game)

        game.write("wCopyEnemyParty", b"\x01")
        call_rom_routine(game, "PlacePartyMenuFollowerIcon")
        assert marker_rows(game) == []
        assert not can_choose_follower(game)
        assert game.read("wSelectedFollower")[0] == 1

        # Leaving the facility gives the player's own party and choice back.
        game.write("wCopyEnemyParty", b"\x00")
        call_rom_routine(game, "PlacePartyMenuFollowerIcon")
        assert marker_rows(game) == [0]
        call_rom_routine(game, "LoadPartyFollower")
        assert game.read("wFollowerSpecies")[0] == game.read("wPartySpecies")[0]
