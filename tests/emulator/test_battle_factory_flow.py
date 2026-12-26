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
    game.write("wScriptVar", b"\x00")
    game.call("BattleFactory_Start")
    assert get(game, "sBattleFactoryTeam", len(marker)) == marker
    assert game.read_raw("wPartyCount", 8) == party
    assert game.read("wScriptVar")[0] == 1  # resumed: receptionist talks first
    assert game.read_raw("wStringBuffer3", 2) == bytes((0xF6 + 3, 0x50))  # "3@"


@pytest.mark.parametrize("mode", (0, 1))
def test_saved_challenge_restores_its_factory_mode(game, mode):
    game.write("wBattleFactoryMode", bytes((mode,)))
    game.call("SaveBattleTowerLevelGroup")
    game.write("wBattleFactoryMode", bytes((1 - mode,)))  # game save predates the mode
    game.call("LoadBattleTowerLevelGroup")
    assert game.read("wBattleFactoryMode")[0] == mode


def test_tower_win_leaves_factory_offers_alone(game):
    marker = bytes(range(0x10, 0x30))
    put(game, "sBattleFactoryOffers", marker)
    put(game, "sFactoryOfferKind", b"\x00")
    game.write("wBattleFactoryMode", b"\x00")
    game.call("BattleFactory_SaveDefeatedOffers")
    assert get(game, "sBattleFactoryOffers", len(marker)) == marker
    assert get(game, "sFactoryOfferKind", 1) == b"\x00"


def test_factory_win_saves_beaten_team_as_offers(game):
    marker = bytes(range(0x10, 0x30))
    put(game, "sBattleFactoryOffers", marker)
    put(game, "sFactoryOfferKind", b"\x00")
    game.write("wBattleFactoryMode", b"\x01")
    game.call("BattleFactory_SaveDefeatedOffers")
    assert get(game, "sBattleFactoryOffers", 1) == b"\x06"  # six beaten mons
    assert get(game, "sBattleFactoryOffers", len(marker)) != marker
    assert get(game, "sFactoryOfferKind", 1) == b"\x01"
    game.write("wBattleFactoryMode", b"\x00")


def script(label):
    """Lines of the script block that starts at label, up to the next label."""
    lines = ROOM.read_text(encoding="utf-8").splitlines()
    start = lines.index(label + ":") + 1
    block = []
    for line in lines[start:]:
        if line and not line[0].isspace() and line.endswith(":"):
            break
        line = line.split(";")[0].strip()
        if line:
            block.append(line)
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
    assert "callasm BattleFactory_ExchangeSavedOffers" in block
    assert block[-1] == "sjump Script_BattleRoomNextOpponent"
    # both answers walk her back before the next opponent appears
    nxt = script("Script_BattleRoomNextOpponent")
    assert any("ReceptionistWalksAway" in line for line in nxt)
    assert nxt[-1] == "sjump Script_BattleRoomLoop"


def test_factory_win_saves_offers_before_the_prompts():
    room = ROOM.read_text(encoding="utf-8")
    win = room[room.index("ifequal BATTLETOWER_STREAK_LENGTH, Script_BeatenAllTrainers"):
               room.index("Script_ContinueBattleRoomChallenge:")]
    assert win.index("callasm BattleFactory_SaveDefeatedOffers") < win.index("Text_NextUpOpponentNo")


def test_resumed_factory_challenge_skips_heal_and_asks_to_modify():
    block = script("Script_BattleRoom")
    start = block.index("callasm BattleFactory_Start")
    resume = block[start + 1:]
    assert resume[0] == "iffalse Script_BattleRoomLoop"
    assert any("ReceptionistWalksToPlayer" in line for line in resume)
    assert "writetext Text_BattleFactoryNextUpOpponentNo" in resume
    assert not any("HEAL" in line or "Healed" in line for line in resume)
    assert resume[-1] == "sjump Script_ContinueBattleRoomChallenge"
    text = script("Text_BattleFactoryNextUpOpponentNo")
    assert "text_ram wStringBuffer3" in text


def test_declining_to_quit_still_reaches_the_modify_question():
    block = script("Script_DontSaveAndEndTheSession")
    assert block[2] == "iffalse Script_ContinueBattleRoomChallenge"


def test_modify_team_text_fits_the_box():
    block = script("Text_BattleFactoryModifyTeam")
    lines = [line.split('"')[1] for line in block if '"' in line]
    assert lines == ["Modify your", "present team?"]
    assert all(len(line) <= 18 for line in lines)
