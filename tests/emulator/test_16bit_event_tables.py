"""Species tables outside battle hold 16-bit indexes (Phase 6 of docs/16bit_upgrade_plan.md):
follower interactions, Elm's starters for the follower's home, and legendary battle music."""

import re
from pathlib import Path

import pytest

from harness import Game
from test_16bit_wild import species_ids

ROOT = Path(__file__).resolve().parents[2]
WIDTH = 7  # FOLLOWER_INTERACTION_WIDTH


@pytest.fixture(scope="module")
def game():
    with Game() as game:
        game.tick(400)
        yield game


def rom(game, label, length):
    bank, addr = game.symbol(label)
    return bytes(game.gb.memory[bank, addr:addr + length])


def interactions(game):
    rows, data = [], rom(game, "FollowerInteractions", 128 * WIDTH)
    for off in range(0, len(data), WIDTH):
        row = data[off:off + WIDTH]
        if row[0] == 0:
            return rows
        rows.append((row[0], row[1], row[2] | row[3] << 8, row[4], row[5] | row[6] << 8))
    raise AssertionError("FollowerInteractions has no end")


def expected_script(rows, landmark, map_number, species, types, default):
    for lm, mp, sp, ty, script in rows:
        if lm != landmark or (mp and mp != map_number):
            continue
        if sp:
            if sp == species:
                return script
        elif ty in types:
            return script
    return default


def test_follower_interaction_rows_match_source(game):
    ids = species_ids()
    lines = (ROOT / "engine/events/follower.asm").read_text(encoding="utf-8").splitlines()
    names = [m.group(1) for line in lines
             if (m := re.match(r"\tfollower_interaction \w+, \w+, (\w+), \w+$", line))]
    rows = interactions(game)
    assert len(rows) == len(names) > 0
    assert [sp for _, _, sp, _, _ in rows] == [0 if n == "0" else ids[n] for n in names]


def test_follower_interaction_lookup(game):
    rows = interactions(game)
    default = game.symbol("DefaultInteraction")[1]
    cases = []
    for lm, mp, sp, ty, _ in rows:
        for map_number in {mp, (mp or 1) + 1}:
            if sp:
                cases += [(lm, map_number, sp, (0x7F, 0x7F)), (lm, map_number, sp + 1, (0x7F, 0x7F))]
            else:
                cases += [(lm, map_number, 1, (ty, 0x7F)), (lm, map_number, 1, (0x7F, ty))]
    for landmark, map_number, species, types in cases:
        regs = game.call("TryTalkToFollower.location", writes={
            "wCurLandmark": bytes((landmark,)), "wMapNumber": bytes((map_number,)),
            "wFollowerSpecies": bytes((species,)), "wBaseType1": bytes(types)})
        assert regs["HL"] == expected_script(rows, landmark, map_number, species, types, default), \
            (landmark, map_number, species, types)


def test_follower_starters_home(game):
    ids = species_ids()
    starters = {ids[n] for n in ("BAYLEEF", "MEGANIUM", "QUILAVA", "TYPHLOSION", "CROCONAW", "FERALIGATR")}
    bank, addr = game.symbol("GetMonHomeLandmark.Starters")
    words = rom(game, "GetMonHomeLandmark.Starters", 2 * 7)
    assert [words[i] | words[i + 1] << 8 for i in range(0, 14, 2)] == [
        ids[n] for n in ("BAYLEEF", "MEGANIUM", "QUILAVA", "TYPHLOSION", "CROCONAW", "FERALIGATR")] + [0xFFFF]
    for species in (*starters, ids["UNOWN"], ids["PIKACHU"]):
        regs = game.call("IsInSpeciesList", A=game.mon_id(species), HL=addr, rom_bank=bank)
        assert regs["carry"] == (species in starters), species


def test_legendary_battle_music(game):
    ids = species_ids()
    lines = (ROOT / "data/battle/music.asm").read_text(encoding="utf-8").splitlines()
    start = lines.index("BattleMusic_Legendaries:")
    legendaries = [m.group(1) for line in lines[start + 1:]
                   if (m := re.match(r"\tdwb (\w+), MUSIC_\w+$", line))]
    assert legendaries
    data = rom(game, "BattleMusic_Legendaries", 3 * len(legendaries) + 2)
    music = {data[i] | data[i + 1] << 8: data[i + 2] for i in range(0, 3 * len(legendaries), 3)}
    assert list(music) == [ids[n] for n in legendaries]
    assert data[-2:] == b"\xff\xff"
    for species in range(1, 254):
        regs = game.call("PlayBattleMusic.legendary", E=0x55,
                         writes={"wTempEnemyMonSpecies": bytes((species,))})
        assert regs["carry"] == (species in music), species
        assert regs["E"] == music.get(species, 0x55), species
