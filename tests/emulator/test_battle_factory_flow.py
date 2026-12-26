"""Battle Factory between battles: Tower heal and continue/save/quit prompts,
then the team-modify question, and saved rentals kept when a challenge resumes."""

from pathlib import Path

import pytest

from harness import Game
from opening import reach_town

ROOM = (Path(__file__).resolve().parents[2]
        / "maps/areas/BattleTower/asm/BattleTowerBattleRoom.asm")


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        reach_town(game)
        game.tick(60)
        yield game


def put(game, name, data):
    bank, address = game.symbol(name)
    game.gb.memory[bank, address:address + len(data)] = list(data)


def get(game, name, length):
    bank, address = game.symbol(name)
    return bytes(game.gb.memory[bank, address:address + length])


def test_resumed_factory_challenge_keeps_saved_rentals(game):
    marker = bytes(range(0x40, 0x60))
    put(game, "sBattleFactoryTeam", marker)
    put(game, "sNrOfBeatenBattleTowerTrainers", b"\x02")
    party = game.read_raw("wPartyCount", 8)
    game.call("BattleFactory_Start")
    assert get(game, "sBattleFactoryTeam", len(marker)) == marker
    assert game.read_raw("wPartyCount", 8) == party


def script(label):
    """Lines of the script block that starts at label, up to the next label."""
    lines = ROOM.read_text(encoding="utf-8").splitlines()
    start = lines.index(label + ":") + 1
    block = []
    for line in lines[start:]:
        if line and not line[0].isspace() and line.endswith(":"):
            break
        if line.strip():
            block.append(line.strip())
    return block


def test_factory_wins_get_the_tower_heal_and_continue_prompt():
    room = ROOM.read_text(encoding="utf-8")
    win = room[room.index("ifequal BATTLETOWER_STREAK_LENGTH, Script_BeatenAllTrainers"):
               room.index("Script_ContinueBattleRoomChallenge:")]
    assert "wBattleFactoryMode" not in win  # no Factory-only shortcut
    order = ("ReceptionistWalksToPlayer", "Text_YourMonWillBeHealedToFullHealth",
             "MUSIC_HEAL", "Text_NextUpOpponentNo",
             "iffalse Script_DontBattleNextOpponent")
    positions = [win.index(step) for step in order]
    assert positions == sorted(positions)


def test_continue_asks_factory_to_modify_team_then_receptionist_returns():
    block = script("Script_ContinueBattleRoomChallenge")
    assert block[:5] == ["readmem wBattleFactoryMode",
                         "iffalse Script_ContinueAndBattleNextOpponent",
                         "writetext Text_BattleFactoryModifyTeam",
                         "yesorno",
                         "iffalse Script_ContinueAndBattleNextOpponent"]
    assert "callasm BattleFactory_ExchangeDefeatedTeam" in block
    assert block[-1] == "sjump Script_BattleRoomNextOpponent"
    # both answers walk her back before the next opponent appears
    nxt = script("Script_BattleRoomNextOpponent")
    assert any("ReceptionistWalksAway" in line for line in nxt)
    assert nxt[-1] == "sjump Script_BattleRoomLoop"


def test_declining_to_quit_still_reaches_the_modify_question():
    block = script("Script_DontSaveAndEndTheSession")
    assert block[2] == "iffalse Script_ContinueBattleRoomChallenge"


def test_modify_team_text_fits_the_box():
    block = script("Text_BattleFactoryModifyTeam")
    lines = [line.split('"')[1] for line in block if '"' in line]
    assert lines == ["Modify your", "present team?"]
    assert all(len(line) <= 18 for line in lines)
