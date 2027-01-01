"""The engine audit (docs/engine_audit.md): the engine's own rules, for both sides."""

import re

import pytest

from battle_lab import ENEMY, PLAYER, ROOT, Lab, base_battle
from harness import Game
from test_battle_audit import DAMAGE_CASES, HIGHEST_ROLL, LOWEST_ROLL, bit, mon


@pytest.fixture(scope="module")
def state():
    return base_battle()


@pytest.fixture(scope="module")
def shared(state):
    with Game() as game:
        yield Lab(game, state)


@pytest.fixture
def lab(shared):
    yield shared
    shared.unpatch()


# Damage: the same hit is the same for both sides

SIDE_WORDS = {"Player": "Enemy", "Enemy": "Player", "BattleMon": "EnemyMon", "EnemyMon": "BattleMon"}


def mirror(fields):
    """The same field with the sides swapped (wPlayerScreens <-> wEnemyScreens...)."""
    swap = lambda name: re.sub("Player|Enemy|BattleMon|EnemyMon", lambda m: SIDE_WORDS[m.group()], name)
    return {swap(name): value for name, value in fields.items()}


def hit(lab, attacker, defender, side, roll, crit, **fields):
    """HP the defender loses to the attacker's first move (no miss, no added effect)."""
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    foe, name = ("wEnemyMon", "wCurPlayerMove") if side == PLAYER else ("wBattleMon", "wCurEnemyMove")
    lab.setup(*teams, **{**fields, name: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    at = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0x3E, crit, 0xEA, at & 0xFF, at >> 8, 0xC9)))
    substatus4 = ("wPlayerSubStatus4", "wEnemySubStatus4")[side]
    lab.game.write_raw(substatus4, bytes([lab.game.read_raw(substatus4)[0] | bit("SUBSTATUS_X_ACCURACY")]))
    before = lab.word(f"{foe}HP")
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    return before - lab.word(f"{foe}HP")


def mirrored_damage(lab, cases, crit):
    out, hits = [], 0
    for attacker, defender, fields in cases:
        for roll in (LOWEST_ROLL, HIGHEST_ROLL):
            player = hit(lab, attacker, defender, PLAYER, roll, crit, **fields)
            enemy = hit(lab, attacker, defender, ENEMY, roll, crit, **mirror(fields))
            hits += player > 0
            if player != enemy:
                out.append((attacker, defender, fields, roll, player, enemy))
    return out, hits


def side_hit(lab, attacker, defender, side, crit=0, roll=HIGHEST_ROLL, **fields):
    """fields as if the player attacks; mirrored when the enemy does."""
    return hit(lab, attacker, defender, side, roll, crit, **(fields if side == PLAYER else mirror(fields)))


PHYSICAL, SPECIAL = ("MACHAMP", "TACKLE"), ("ALAKAZAM", "PSYCHIC_M")
REFLECT, LIGHT_SCREEN = bit("SCREENS_REFLECT"), bit("SCREENS_LIGHT_SCREEN")

# (name, attacker, held item, field (player attacking), crit, factor): the hit against the same without it.
# Sources: the comments in BattleCommand_DamageCalc (crits 1.5x, Life Orb 1.3x, Choice 1.5x, Muscle Band and
# Wise Glasses 1.1x), the item descriptions, and BattleCommand_DamageStats (screens double the defense, not on a crit).
FACTORS = [
    ("crit, physical", PHYSICAL, None, {}, 1, 1.5),
    ("crit, special", SPECIAL, None, {}, 1, 1.5),
    ("Life Orb", PHYSICAL, "LIFE_ORB", {}, 0, 1.3),
    ("Choice Band, physical", PHYSICAL, "CHOICE_BAND", {}, 0, 1.5),
    ("Choice Band, special", SPECIAL, "CHOICE_BAND", {}, 0, 1.0),
    ("Choice Specs, special", SPECIAL, "CHOICE_SPECS", {}, 0, 1.5),
    ("Choice Specs, physical", PHYSICAL, "CHOICE_SPECS", {}, 0, 1.0),
    ("Muscle Band, physical", PHYSICAL, "MUSCLE_BAND", {}, 0, 1.1),
    ("Muscle Band, special", SPECIAL, "MUSCLE_BAND", {}, 0, 1.0),
    ("Wise Glasses, special", SPECIAL, "WISE_GLASSES", {}, 0, 1.1),
    ("Wise Glasses, physical", PHYSICAL, "WISE_GLASSES", {}, 0, 1.0),
    ("Reflect, physical", PHYSICAL, None, dict(wEnemyScreens=REFLECT, wEnemyReflectCount=5), 0, 0.5),
    ("Reflect, special", SPECIAL, None, dict(wEnemyScreens=REFLECT, wEnemyReflectCount=5), 0, 1.0),
    ("Light Screen, special", SPECIAL, None, dict(wEnemyScreens=LIGHT_SCREEN, wEnemyLightScreenCount=5), 0, 0.5),
    ("Light Screen, physical", PHYSICAL, None, dict(wEnemyScreens=LIGHT_SCREEN, wEnemyLightScreenCount=5), 0, 1.0),
    ("Reflect on a crit", PHYSICAL, None, dict(wEnemyScreens=REFLECT, wEnemyReflectCount=5), 1, 1.5),
    ("Light Screen on a crit", SPECIAL, None, dict(wEnemyScreens=LIGHT_SCREEN, wEnemyLightScreenCount=5), 1, 1.5),
    ("own Reflect", PHYSICAL, None, dict(wPlayerScreens=REFLECT, wPlayerReflectCount=5), 0, 1.0),
    # Expert Belt: +20% on super and extremely effective hits only (its description, BattleCommand_Stab's comment)
    ("Expert Belt, super effective", ("MACHAMP", "KARATE_CHOP"), "EXPERT_BELT", {}, 0, 1.2),
    ("Expert Belt, neutral", PHYSICAL, "EXPERT_BELT", {}, 0, 1.0),
]
WEATHER_FACTORS = [  # data/battle/weather_modifiers.asm
    ("sun, Fire", ("CHARIZARD", "FLAMETHROWER"), "WEATHER_SUN", 1.5),
    ("sun, Water", ("STARMIE", "SURF"), "WEATHER_SUN", 0.5),
    ("rain, Water", ("STARMIE", "SURF"), "WEATHER_RAIN", 1.5),
    ("rain, Fire", ("CHARIZARD", "FLAMETHROWER"), "WEATHER_RAIN", 0.5),
    ("sandstorm, Fire", ("CHARIZARD", "FLAMETHROWER"), "WEATHER_SANDSTORM", 1.0),
    ("snow, Water", ("STARMIE", "SURF"), "WEATHER_SNOW", 1.0),
    # Solar Beam is halved in rain, snow and sandstorm (N2)
    ("rain, Solar Beam", ("VENUSAUR", "SOLARBEAM"), "WEATHER_RAIN", 0.5),
    ("snow, Solar Beam", ("VENUSAUR", "SOLARBEAM"), "WEATHER_SNOW", 0.5),
    ("sandstorm, Solar Beam", ("VENUSAUR", "SOLARBEAM"), "WEATHER_SANDSTORM", 0.5),
]


def close(got, base, factor):
    return abs(got - base * factor) <= 2 + base * factor / 50  # (rounding at each step)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case", FACTORS, ids=[c[0] for c in FACTORS])
def test_damage_factors(lab, side, case):
    _, (species, move), item, fields, crit, factor = case
    lab.silence()
    base = side_hit(lab, mon(species, move), mon("SNORLAX"), side)
    got = side_hit(lab, mon(species, move, item=item), mon("SNORLAX"), side, crit, **fields)
    assert base > 20 and close(got, base, factor), (base, got)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case", WEATHER_FACTORS, ids=[c[0] for c in WEATHER_FACTORS])
def test_weather_damage_factors(lab, side, case):
    from battle_lab import battle_const
    _, (species, move), weather, factor = case
    lab.silence()
    charged = dict(wPlayerSubStatus3=bit("SUBSTATUS_CHARGED")) if move == "SOLARBEAM" else {}  # (no charge turn)
    base = side_hit(lab, mon(species, move), mon("SNORLAX"), side, **charged)
    got = side_hit(lab, mon(species, move), mon("SNORLAX"), side, wBattleWeather=battle_const(weather), wWeatherCount=4,
                   **charged)
    assert base > 20 and close(got, base, factor), (base, got)


# Battle Info: what it shows is what's in force

def info_row_digits(lab, side, row):
    bank, tilemap = lab.game.symbol("wTilemap")
    start = tilemap + 20 * row + (1 if side == PLAYER else 11)
    tiles = lab.game.gb.memory[bank, start:start + 9]
    return "".join(str(t - 0xF6) for t in tiles if 0xF6 <= t <= 0xFF)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("count, shown", [(4, "4"), (255, "")])  # 255: a Choice item's lock, no countdown
def test_battle_info_encore_turns(lab, side, count, shown):
    who = ("Player", "Enemy")[side]
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")], wTrainerInfoEffectView=1,
              **{f"w{who}SubStatus5": bit("SUBSTATUS_ENCORED"), f"w{who}EncoreCount": count})
    lab.silence()
    lab.run("FieldStatusInfoBox")
    assert info_row_digits(lab, side, 10) == shown  # Encore's row (the 6th)


# Switching: nothing of the mon that left stays on the one that came in

SEND_OUT_SHOW = ("SlideBattlePicOut", "LoadStandardMenuHeader", "ShowSetEnemyMonAndSendOutAnimation", "ClearEnemyMonBox",
                 "EmptyBattleTextbox", "ClearBox", "SpikesDamage")


def test_roar_on_a_transformed_foe_brings_in_its_own_dvs(lab):
    # The foe Transformed (its own DVs, nature and Hidden Power type are in the backup), then is Roared out.
    from battle_lab import type_id
    lab.setup([mon("MACHAMP", "ROAR")], [mon("DITTO", "TRANSFORM"), mon("SNORLAX", "TACKLE")],
              wCurPlayerMove="ROAR", wEnemyGoesFirst=1, wEnemySubStatus5=bit("SUBSTATUS_TRANSFORMED"),
              wEnemyBackupAway=bytes([9, type_id("FIRE"), 0, 0x12, 0x34]))
    lab.silence()
    for name in SEND_OUT_SHOW:
        lab.patch(name, b"\xc9")
    lab.game.write_raw("wPlayerSubStatus4", bytes([bit("SUBSTATUS_X_ACCURACY")]))
    lab.run("DoPlayerTurn", limit=3000)
    game = lab.game
    assert game.read_raw("wCurOTMon")[0] == 1  # Snorlax came in
    assert game.read_raw("wEnemyMonDVs", 2) == game.read_raw("wOTPartyMon2DVs", 2)
    assert game.read_raw("wEnemyMonHiddenPowerType")[0] == type_id("ICE")
    assert game.read_raw("wEnemyMonAway")[0] == game.read_raw("wOTPartyMon2Away")[0]
    assert not game.read_raw("wEnemySubStatus5")[0] & bit("SUBSTATUS_TRANSFORMED")


MENU_SHOW = ("BattleMenuPKMN_Loop", "PlayerSwitch", "StdBattleTextbox", "ClearPalettes", "ClearSprites", "_LoadHPBar",
             "GetBattleMonBackpic", "CloseWindow", "GetMemSGBLayout", "SetDefaultBGPAndOBP", "WaitBGMap")


@pytest.mark.parametrize("turn", [0, 1])  # whoever moved last: the menu's check mustn't depend on it
@pytest.mark.parametrize("holder, free", [("MACHAMP", True), ("SNORLAX", False), (None, False)])
def test_run_away_frees_a_bound_mon_in_the_switch_menu(lab, turn, holder, free):
    # The player's Machamp is bound (Wrap): only its own Run Away lets it switch (TeleportUserTrapped's rule).
    lab.setup([mon("MACHAMP", "TACKLE"), mon("PIKACHU", "TACKLE")], [mon("SNORLAX", "TACKLE")],
              wPlayerWrapCount=3, wCurPartyMon=1, wBattlePlayerAction=0)
    lab.ability("RunAwayPokemon", *([holder] if holder else []))
    lab.silence()
    for name in MENU_SHOW:
        lab.patch(name, b"\xc9")
    lab.run("TryPlayerSwitch", turn=turn)
    assert (lab.game.read_raw("wBattlePlayerAction")[0] != 0) == free  # BATTLEPLAYERACTION_SWITCH
    lab.run("TeleportUserTrapped", turn=PLAYER)
    assert lab.carry() == (not free)


# Move selection: Struggle when no move can be picked

@pytest.mark.parametrize("moves, taunt, disable, struggle", [
    (("TOXIC", "PROTECT"), 0, 0, False),
    (("TOXIC", "PROTECT"), 3, 0, True),  # Taunt blocks both in the menu: nothing to pick, ever
    (("TOXIC", "TACKLE"), 3, 0, False),
    (("TOXIC", "TACKLE"), 3, 0x24, True),  # Tackle (slot 2) Disabled, Toxic Taunted
    (("TOXIC", "TACKLE"), 0, 0x24, False),
    (("TACKLE", "SEISMIC_TOSS"), 3, 0x14, False),  # variable power: Taunt doesn't block it
])
def test_struggle_when_no_move_can_be_picked(lab, moves, taunt, disable, struggle):
    lab.setup([mon("CHANSEY", *moves)], [mon("SNORLAX", "TACKLE")],
              wPlayerTauntCount=taunt, wPlayerDisableCount=disable)
    lab.silence()
    lab.patch("StdBattleTextbox", b"\xc9")
    lab.run("CheckPlayerHasUsableMoves")
    assert bool(lab.game.gb.register_file.F & 0x80) == struggle  # z: use Struggle


@pytest.mark.parametrize("case", ["active", "benched", "transformed"])
def test_party_move_screen_swap_follows_into_battle(lab, case):
    # In battle, PKMN > MOVES swaps the party mon's moves 1 and 2 (Toxic and Tackle): the mon that's out must follow,
    # or the menu shows the old order and PP is paid from the other move (PP is paid by slot, wCurMoveNum).
    from battle_lab import MOVES
    moves = ("TOXIC", "TACKLE", "PROTECT")
    lab.setup([mon("CHANSEY", *moves), mon("MACHAMP", "TACKLE", "KARATE_CHOP")], [mon("SNORLAX", "TACKLE")],
              wCurPartyMon=1 if case == "benched" else 0, wCurBattleMon=0, wMenuCursorY=2,
              wPlayerDisableCount=0x13, wCurMoveNum=0,
              wPlayerSubStatus5=bit("SUBSTATUS_TRANSFORMED") if case == "transformed" else 0)
    game = lab.game
    game.write_raw("wSwappingMove", b"\1")  # (setup takes a name ending in Move as a move)
    pp = bytes([10, 35, 10, 0])
    game.write_raw("wBattleMonPP", pp)
    game.write_raw("wPartyMon1PP", pp)
    lab.silence()
    lab.patch("MoveScreenLoop.swap_moves", b"\xc9")
    lab.run("MoveScreenLoop.place_move")
    swapped = case == "active"
    first, second = (MOVES["TACKLE"], MOVES["TOXIC"]) if swapped else (MOVES["TOXIC"], MOVES["TACKLE"])
    assert list(game.read("wBattleMonMoves", 3)) == [first, second, MOVES["PROTECT"]]
    assert game.read_raw("wBattleMonPP", 4) == (bytes([35, 10, 10, 0]) if swapped else pp)
    assert game.read_raw("wPlayerDisableCount")[0] == (0x23 if swapped else 0x13)  # Disable follows Toxic
    assert game.read_raw("wCurMoveNum")[0] == (1 if swapped else 0)  # so does an Encore's slot
    if case != "benched":
        assert list(game.read("wPartyMon1Moves", 3)) == [MOVES["TACKLE"], MOVES["TOXIC"], MOVES["PROTECT"]]


# Copied parties: the copy is the same mon (nature too, since it changes the stats)

def trainer_class(name):
    from battle_lab import ROOT
    text = (ROOT / "constants" / "trainer_constants.asm").read_text(encoding="utf-8")
    return re.findall(r"^\s*trainerclass (\w+)", text, re.M).index(name)


def test_copy_trainer_mirrors_the_players_nature(lab):
    # Cal's party is the player's own: same DVs, EVs, moves... and nature.
    from battle_lab import constants
    natures = constants("pokemon_data_constants.asm")
    stats = {}
    for nature in ("ADAMANT", "MODEST"):
        lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")],
                  wOtherTrainerClass=trainer_class("CAL"), wOtherTrainerID=1)
        game = lab.game
        game.write_raw("wPartyMon1Away", bytes([natures[nature] << 1]))
        lab.silence()
        lab.run("ReadPlayerPartyAsTrainerParty", limit=6000)
        assert game.read_raw("wOTPartyCount")[0] == 1
        assert (game.read_raw("wOTPartyMon1Away")[0] & 0x3E) >> 1 == natures[nature]
        stats[nature] = (lab.word("wOTPartyMon1Attack"), lab.word("wOTPartyMon1SpclAtk"))
    assert stats["ADAMANT"][0] > stats["MODEST"][0] and stats["ADAMANT"][1] < stats["MODEST"][1]


def test_borrowed_party_keeps_the_trainers_nature(lab):
    # A borrowed (copied) team takes the trainer's stats as they are: its nature must be the one they were made with.
    from battle_lab import constants
    adamant = constants("pokemon_data_constants.asm")["ADAMANT"]
    lab.setup([mon("PIKACHU", "TACKLE")], [mon("MACHAMP", "TACKLE"), mon("SNORLAX", "TACKLE")], wOtherTrainerType=0)
    game = lab.game
    stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
    bank, away = game.symbol("wOTPartyMon1Away")
    for slot in range(2):
        game.gb.memory[bank, away + slot * stride] = (adamant << 1) | 1
    lab.silence()
    lab.run("ReadCopyOfTrainerParty", limit=6000)
    assert game.read_raw("wPartyCount")[0] == 2
    bank, away = game.symbol("wPartyMon1Away")
    for slot in range(2):
        assert (game.gb.memory[bank, away + slot * stride] & 0x3E) >> 1 == adamant
    assert game.read_raw("wPartyMon1Attack", 2) == game.read_raw("wOTPartyMon1Attack", 2)


@pytest.mark.parametrize("group", DAMAGE_CASES)
@pytest.mark.parametrize("crit", [0, 1])
def test_damage_is_the_same_for_both_sides(lab, group, crit):
    lab.silence()
    out, hits = mirrored_damage(lab, DAMAGE_CASES[group], crit)
    assert out == []
    assert hits > len(DAMAGE_CASES[group])  # most of them hurt (some are immunities)


# Data: each move's description is its own


def test_every_move_shows_its_own_description(lab):
    """MoveDescriptions follows the move IDs (index 1 = the table's first entry)."""
    from battle_lab import ROOT
    norm = lambda s: re.sub(r"[^a-z0-9]", "", s.lower())
    consts = re.findall(r"^\s*const (\w+)", (ROOT / "constants" / "move_constants.asm").read_text(encoding="utf-8"), re.M)
    count = len(re.findall(r"^\s*move \w+,", (ROOT / "data" / "moves" / "moves.asm").read_text(encoding="utf-8").split("Moves::")[1], re.M))
    moves = consts[consts.index("NO_MOVE") + 1:][:count]
    bank, table = lab.game.symbol("MoveDescriptions")
    labels = {}
    for line in (ROOT / "johtofrontier.sym").read_text().splitlines():
        m = re.match(r"([0-9a-f]+):([0-9a-f]+) (\w+)[Dd]escription$", line)
        if m and int(m.group(1), 16) == bank:
            labels[norm(m.group(3))] = int(m.group(2), 16)
    mem = lab.game.gb.memory
    wrong, checked = [], 0
    for move_id, name in enumerate(moves, 1):
        if norm(name) not in labels:
            wrong.append(name + " (no label)")
            continue
        address = table + 2 * (move_id - 1)
        pointer = mem[bank, address] | mem[bank, address + 1] << 8
        checked += 1
        if pointer != labels[norm(name)]:
            wrong.append(name)
    assert checked > 300
    assert wrong == []


def test_entry_hazard_descriptions_say_switch_in():
    """Spikes, Toxic Spikes, Stealth Rock and Sticky Web all act as the foe comes in (SpikesDamage)."""
    from battle_lab import ROOT
    text = (ROOT / "data" / "moves" / "descriptions.asm").read_text(encoding="utf-8")
    for move in ("Spikes", "ToxicSpikes", "StealthRock", "StickyWeb"):
        body = text.split(f"\n{move}Description:\n", 1)[1].split("@", 1)[0]
        assert "switch in" in body and "switch out" not in body, move


def test_shard_descriptions_give_the_shards_weather_turns(lab):
    """The weather shards set the count StartWeatherItem gives (4 since 'Set "Shards" to last 4 turns')."""
    from battle_lab import ROOT
    lab.silence()
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")], wWeatherCount=0)
    lab.run("BattleCommand_ItemRain", turn=0)
    turns = lab.game.read("wWeatherCount")[0]
    assert turns > 0
    text = (ROOT / "data" / "items" / "descriptions.asm").read_text(encoding="utf-8")
    for shard in ("RainShard", "SunShard", "SandShard", "FrostShard"):
        body = text.split(f"\n{shard}Desc:\n", 1)[1].split("@", 1)[0]
        assert f"Sets {turns} turn" in body, shard


# Held items: when they trigger, and when they must not (both sides)

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, roll, count", [(None, r, r + 3) for r in range(4)] + [("GRIP_CLAW", 0, 8), ("GRIP_CLAW", 3, 8)])
def test_trap_count_and_grip_claw(lab, side, item, roll, count):
    """BattleCommand_TrapTarget: a count of 3-6 (2-5 hurting turns, see E4); Grip Claw 8 (its "7 turns")."""
    attacker, defender = mon("MACHAMP", "WRAP", item=item), mon("SNORLAX", "TACKLE")
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    lab.setup(*teams, wAttackMissed=0, **{("wCurPlayerMove", "wCurEnemyMove")[side]: "WRAP"})
    lab.silence()
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("BattleCommand_TrapTarget", turn=side)
    assert lab.game.read_raw(("wEnemyWrapCount", "wPlayerWrapCount")[side])[0] == count


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("pads, move, hurt", [(None, "TACKLE", True), ("PROTECT_PADS", "TACKLE", False), (None, "SURF", False)])
def test_rocky_helmet_and_protect_pads(lab, side, pads, move, hurt):
    """Rocky Helmet hurts a contact attacker; Protect Pads block it (its description); no contact, no hurt."""
    attacker = mon("MACHAMP", move, item=pads)
    lab.silence()
    hp = ("wBattleMonHP", "wEnemyMonHP")[side]
    damage = side_hit(lab, attacker, mon("SNORLAX", item="ROCKY_HELMET"), side)
    assert damage > 0
    assert (lab.word(hp) < lab.word(hp.replace("HP", "MaxHP"))) == hurt


def type_boost_cases():
    """(item, its type's move, another type's move) for every type-boost item, from the item and move data."""
    from battle_lab import ROOT
    attrs = (ROOT / "data" / "items" / "attributes.asm").read_text(encoding="utf-8")
    items = re.findall(r"^\s*; (\w+)\n\s*item_attribute [^,]+, HELD_(\w+)_BOOST, (\d+)", attrs, re.M)
    moves = (ROOT / "data" / "moves" / "moves.asm").read_text(encoding="utf-8").split("Moves::")[1]
    simple = {"NORMAL_HIT", "BURN_HIT", "PARALYZE_HIT", "FREEZE_HIT", "POISON_HIT", "FLINCH_HIT", "CONFUSE_HIT", "ALWAYS_HIT"}
    best = {}
    for name, effect, power, typ, cat in re.findall(r"^\s*move (\w+),\s*EFFECT_(\w+),\s*(\d+),\s*(\w+),\s*(\w+)", moves, re.M):
        if effect in simple and cat != "STATUS" and 30 <= int(power) <= 80:
            typ = typ.replace("_TYPE", "")
            if typ not in best or int(power) < best[typ][1]:
                best[typ] = (name, int(power))
    return [(item, best[typ][0], best["FIRE" if typ == "NORMAL" else "NORMAL"][0], int(boost))
            for item, typ, boost in items]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, move, other, boost", type_boost_cases(), ids=[c[0] for c in type_boost_cases()])
def test_type_boost_items(lab, side, item, move, other, boost):
    """(100 + parameter)% on the item's type only (BattleCommand_DamageCalc, the descriptions)."""
    lab.silence()
    defender = mon("MACHAMP") if move in ("ASTONISH", "LICK", "SHADOW_SNEAK", "SHADOW_CLAW", "NIGHT_SHADE", "SHADOW_PUNCH") else mon("SNORLAX")
    for used, factor in ((move, 1 + boost / 100), (other, 1.0)):
        base = side_hit(lab, mon("MACHAMP", used), defender, side)
        got = side_hit(lab, mon("MACHAMP", used, item=item), defender, side)
        assert base > 10 and close(got, base, factor), (used, base, got)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, stat", [("HASTE_HERB", "Spd"), ("X_ACCURACY", "Acc")])
@pytest.mark.parametrize("sent_out", [False, True])
def test_end_of_turn_stat_up_items(lab, side, item, stat, sent_out):
    """X Accuracy: +1 at the end of a turn the holder started, then used up;
    not on the turn it was sent out (SentOutThisTurn). Haste Herb never here (CheckHasteHerbs),
    even at 30% HP."""
    holder = mon("MACHAMP", "TACKLE", item=item, hp=0.3 if item == "HASTE_HERB" else 1.0)
    other = mon("SNORLAX", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    who = ("Player", "Enemy")[side]
    lab.setup(*teams, **{"wPlayerTurnStartMon": 0, "wEnemyTurnStartMon": 0, f"w{who}TurnStartMon": 1 if sent_out else 0})
    lab.silence()
    lab.run("HandleStatBoostingHeldItems")
    level = lab.game.read_raw(f"w{who}{stat}Level")[0]
    held = lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[side])[0]
    used = not sent_out and item == "X_ACCURACY"
    assert (level, held == 0) == ((8, True) if used else (7, False))


def haste_herb_state(lab, side):
    """(the holder's Speed level, whether its Haste Herb is used up)."""
    level = lab.game.read_raw(("wPlayerSpdLevel", "wEnemySpdLevel")[side])[0]
    return level, lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[side])[0] == 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("hp, used", [("third", True), ("third+1", False), ("one", True), ("zero", False)])
def test_haste_herb_third_hp(lab, side, hp, used):
    """CheckHasteHerbs: only at 1/3 max HP (GetThirdMaxHP) or less, never on a fainted holder;
    keeps hBattleTurn and the move's results (wAttackMissed, wEffectFailed, wFailedMessage)."""
    holder, other = mon("MACHAMP", "TACKLE", item="HASTE_HERB"), mon("SNORLAX", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    mon_hp = ("wBattleMonHP", "wEnemyMonHP")[side]
    lab.setup(*teams, wAttackMissed=1, wEffectFailed=1, wFailedMessage=1)
    third = max(lab.word(mon_hp.replace("HP", "MaxHP")) // 3, 1)
    value = {"third": third, "third+1": third + 1, "one": 1, "zero": 0}[hp]
    lab.game.write_raw(mon_hp, value.to_bytes(2, "big"))
    lab.silence()
    lab.run("CheckHasteHerbs", turn=1 - side)
    assert haste_herb_state(lab, side) == ((8, True) if used else (7, False))
    assert lab.game.gb.memory[lab.game.symbol("hBattleTurn")[1]] == 1 - side
    assert [lab.game.read_raw(n)[0] for n in ("wAttackMissed", "wEffectFailed", "wFailedMessage")] == [1, 1, 1]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("hp, used", [(0.4, True), (1.0, False)])
def test_haste_herb_right_after_hit(lab, side, hp, used):
    """Haste Herb goes off right after the move that brings its holder to 1/3 HP or less
    (PlayerTurn_ / EnemyTurn_EndOpponentProtectEndureDestinyBond), not at the end of the turn."""
    attacker, holder = mon("MACHAMP", "TACKLE"), mon("SNORLAX", "TACKLE", item="HASTE_HERB", hp=hp)
    teams = ([attacker], [holder]) if side == PLAYER else ([holder], [attacker])
    holder_side, foe_hp = 1 - side, ("wEnemyMonHP", "wBattleMonHP")[side]
    lab.setup(*teams, wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", wBattlePlayerAction=0)
    lab.silence()
    lab.patch("BattleRandom", bytes((0x3E, HIGHEST_ROLL, 0xC9)))  # as hit(): no crit, no miss
    at = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0x3E, 0, 0xEA, at & 0xFF, at >> 8, 0xC9)))
    substatus4 = ("wPlayerSubStatus4", "wEnemySubStatus4")[side]
    lab.game.write_raw(substatus4, bytes([lab.game.read_raw(substatus4)[0] | bit("SUBSTATUS_X_ACCURACY")]))
    before = lab.word(foe_hp)
    lab.run(("PlayerTurn_EndOpponentProtectEndureDestinyBond", "EnemyTurn_EndOpponentProtectEndureDestinyBond")[side])
    after = lab.word(foe_hp)
    assert 0 < after < before
    assert (after <= lab.word(foe_hp.replace("HP", "MaxHP")) // 3) == used
    assert haste_herb_state(lab, holder_side) == ((8, True) if used else (7, False))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("routine", ["CheckFaint_PlayerThenEnemy", "CheckFaint_EnemyThenPlayer"])
@pytest.mark.parametrize("hp, used", [(0.3, True), (0.5, False)])
def test_haste_herb_after_residual_damage(lab, side, routine, hp, used):
    """HandleBetweenTurnEffects: right after each end-of-turn HP loss (its CheckFaint calls)."""
    holder, other = mon("MACHAMP", "TACKLE", item="HASTE_HERB", hp=hp), mon("SNORLAX", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    lab.setup(*teams)
    lab.silence()
    lab.run(routine)
    assert haste_herb_state(lab, side) == ((8, True) if used else (7, False))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("hp, used", [(0.3, True), (0.5, False)])
def test_haste_herb_on_entry(lab, side, hp, used):
    """RunEntryItems: a holder that comes in at 1/3 HP or less uses its Haste Herb at once."""
    holder, other = mon("MACHAMP", "TACKLE", item="HASTE_HERB", hp=hp), mon("SNORLAX", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    lab.setup(*teams)
    lab.silence()
    lab.run("RunEntryItems", a=side)
    assert haste_herb_state(lab, side) == ((8, True) if used else (7, False))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("roll, first", [(0, True), (59, True), (60, False), (255, False)])
def test_quick_claw(lab, side, roll, first):
    """Quick Claw (parameter 60): a slower holder moves first when BattleRandom < 60 (DetermineMoveOrder)."""
    holder, other = mon("SNORLAX", "TACKLE", item="QUICK_CLAW"), mon("MACHAMP", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    lab.setup(*teams, wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", wBattlePlayerAction=0)
    lab.silence()
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("DetermineMoveOrder")
    player_first = lab.carry()
    assert player_first == (first if side == PLAYER else not first)

def status_byte(name):
    from battle_lab import battle_const
    return 2 if name == "SLP" else 1 << battle_const(name)


# data/battle/held_heal_status.asm and the descriptions (Burnt Berry cures frostbite, Ice Berry a burn here)
BERRY_CURES = {"PSNCUREBERRY": {"PSN"}, "PRZCUREBERRY": {"PAR"}, "BURNT_BERRY": {"FRZ"}, "ICE_BERRY": {"BRN"},
               "MINT_BERRY": {"SLP"}, "MIRACLEBERRY": {"PSN", "PAR", "FRZ", "BRN", "SLP"}}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("berry", sorted(BERRY_CURES))
def test_status_berries(lab, side, berry):
    """UseHeldStatusHealingItem: each berry cures its own status (and is used up), and no other."""
    lab.silence()
    who = ("wBattleMon", "wEnemyMon")[side]
    wrong = []
    for status in ("PSN", "PAR", "FRZ", "BRN", "SLP"):
        holder, other = mon("SNORLAX", "TACKLE", item=berry), mon("MACHAMP", "TACKLE")
        teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
        lab.setup(*teams, **{f"{who}Status": status_byte(status)})
        lab.run("UseHeldStatusHealingItem", turn=1 - side)  # the holder is the opponent
        cured = lab.game.read_raw(f"{who}Status")[0] == 0
        used = lab.game.read_raw(f"{who}Item")[0] == 0
        if (cured, used) != ((status in BERRY_CURES[berry],) * 2):
            wrong.append((status, cured, used))
    assert wrong == []


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("berry, cures", [("BITTER_BERRY", True), ("MIRACLEBERRY", True), ("MINT_BERRY", False)])
def test_confusion_berries(lab, side, berry, cures):
    """UseConfusionHealingItem: Bitter Berry and MiracleBerry cure confusion and are used up."""
    lab.silence()
    who = ("Player", "Enemy")[side]
    holder, other = mon("SNORLAX", "TACKLE", item=berry), mon("MACHAMP", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    lab.setup(*teams, **{f"w{who}SubStatus3": bit("SUBSTATUS_CONFUSED"), f"w{who}ConfuseCount": 3})
    lab.run("UseConfusionHealingItem", turn=1 - side)
    confused = lab.game.read_raw(f"w{who}SubStatus3")[0] & bit("SUBSTATUS_CONFUSED")
    used = lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[side])[0] == 0
    assert (not confused, used) == (cures, cures)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, roll, flinch", [("KINGS_ROCK", 29, True), ("KINGS_ROCK", 30, False), (None, 0, False)])
def test_kings_rock(lab, side, item, roll, flinch):
    """BattleCommand_HeldFlinch: King's Rock (parameter 30) flinches the target when BattleRandom < 30."""
    attacker, defender = mon("MACHAMP", "TACKLE", item=item), mon("SNORLAX", "TACKLE")
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    lab.setup(*teams, wAttackMissed=0)
    lab.silence()
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("BattleCommand_HeldFlinch", turn=side)
    target = ("wEnemySubStatus3", "wPlayerSubStatus3")[side]
    assert bool(lab.game.read_raw(target)[0] & bit("SUBSTATUS_FLINCHED")) == flinch


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, roll, left", [("FOCUS_BAND", 29, 1), ("FOCUS_BAND", 30, 0), (None, 0, 0)])
def test_focus_band(lab, side, item, roll, left):
    """BattleCommand_ApplyDamage: Focus Band (parameter 30) leaves 1 HP from a KO when its roll < 30."""
    lab.silence()
    lab.patch("BattleCommand_ApplyDamage.focus_band", bytes((0x3E, roll, 0x00)))  # its own BattleRandom call
    side_hit(lab, mon("MACHAMP", "TACKLE"), mon("SNORLAX", item=item, hp=0.02), side)
    assert lab.word(("wEnemyMonHP", "wBattleMonHP")[side]) == left


# Move effects: what they change (real turns, both sides)

STATS = ("Atk", "Def", "Spd", "SAtk", "SDef", "Acc", "Eva")  # wPlayerStatLevels order


def stat_levels(lab, who):
    return list(lab.game.read_raw(f"w{who}StatLevels", 7))


def always_effect(lab):
    """BattleCommand_EffectChance always succeeds (xor a / ld [wEffectFailed], a / ret)."""
    at = lab.game.symbol("wEffectFailed")[1]
    lab.patch("BattleCommand_EffectChance", bytes((0xAF, 0xEA, at & 0xFF, at >> 8, 0xC9)))


# move: (user's changes, target's changes), from the effect names and the descriptions
STAT_EFFECTS = {
    "KINESIS": ({}, {"Acc": -1}), "MUD_SLAP": ({}, {"Acc": -1}),
    "ANCIENTPOWER": ({"Atk": 1, "Def": 1, "Spd": 1, "SAtk": 1, "SDef": 1}, {}),
    "STEEL_WING": ({"Atk": 1, "Def": 1}, {}), "CHARM": ({}, {"Atk": -2}), "AURORA_BEAM": ({}, {"Atk": -1}),
    "HOWL": ({"Atk": 1}, {}), "BULK_UP": ({"Atk": 1, "Def": 1}, {}), "LEER": ({}, {"Def": -1}),
    "SCREECH": ({}, {"Def": -2}), "METAL_SOUND": ({}, {"SDef": -2}), "WOOD_BASH": ({}, {"Def": -1}),
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", sorted(STAT_EFFECTS))
def test_stat_change_effects(lab, side, move):
    lab.silence()
    always_effect(lab)
    hit(lab, mon("MACHAMP", move), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0)
    user, target = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    want_user, want_target = STAT_EFFECTS[move]
    assert stat_levels(lab, user) == [7 + want_user.get(s, 0) for s in STATS]
    assert stat_levels(lab, target) == [7 + want_target.get(s, 0) for s in STATS]


# move: (target's status, target flinches/confused, user's HP change as a share of the damage), from the descriptions
SECONDARY_EFFECTS = {
    "CONFUSION": (None, "SUBSTATUS_CONFUSED", 0), "BLIZZARD": ("FRZ", None, 0),
    "FLARE_BLITZ": ("BRN", None, -1 / 3), "VOLT_TACKLE": ("PAR", None, -1 / 3), "WILD_CHARGE": ("PAR", None, -1 / 3),
    "SACRED_FIRE": ("BRN", None, 1 / 2),
    "FIRE_FANG": ("BRN", "SUBSTATUS_FLINCHED", 0), "ICE_FANG": ("FRZ", "SUBSTATUS_FLINCHED", 0),
    "THUNDER_FANG": ("PAR", "SUBSTATUS_FLINCHED", 0),
    "PHOTON_BLAST": ("BRN", None, 0),  # paralysis, burn or frostbite by roll: 0xFF picks the burn
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", sorted(SECONDARY_EFFECTS))
def test_secondary_effects(lab, side, move):
    from battle_lab import battle_const
    lab.silence()
    always_effect(lab)
    # the target moves after the attacker, so a flinch counts
    damage = hit(lab, mon("MACHAMP", move, hp=0.5), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0,
                 wEnemyGoesFirst=side)
    user, target = ("wBattleMon", "wEnemyMon") if side == PLAYER else ("wEnemyMon", "wBattleMon")
    status, substatus, share = SECONDARY_EFFECTS[move]
    assert lab.game.read_raw(f"{target}Status")[0] == (1 << battle_const(status) if status else 0)
    sub3 = lab.game.read_raw(("wEnemySubStatus3", "wPlayerSubStatus3")[side])[0]
    assert sub3 & (bit("SUBSTATUS_CONFUSED") | bit("SUBSTATUS_FLINCHED")) == (bit(substatus) if substatus else 0)
    change = lab.word(f"{user}HP") - lab.word(f"{user}MaxHP") // 2
    assert damage > 0 and abs(change - int(damage * share)) <= 1, (damage, change)


# move: {symbol (player using it): value}; the enemy's case uses the mirrored symbols. Sources: the descriptions.
FIELD_EFFECTS = {
    "PERISH_SONG": {"wPlayerPerishCount": 4, "wEnemyPerishCount": 4},
    "SAFEGUARD": {"wPlayerScreens": bit("SCREENS_SAFEGUARD"), "wPlayerSafeguardCount": 5, "wEnemyScreens": 0},
    "MIST": {"wPlayerScreens": bit("SCREENS_MIST"), "wEnemyScreens": 0},
    "DESTINY_BOND": {"wPlayerSubStatus5": bit("SUBSTATUS_DESTINY_BOND"), "wEnemySubStatus5": 0},
    "FORESIGHT": {"wEnemySubStatus1": bit("SUBSTATUS_IDENTIFIED"), "wPlayerSubStatus1": 0},
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", sorted(FIELD_EFFECTS))
def test_field_and_substatus_effects(lab, side, move):
    lab.silence()
    hit(lab, mon("MACHAMP", move), mon("GENGAR" if move == "FORESIGHT" else "SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0)
    want = FIELD_EFFECTS[move] if side == PLAYER else mirror(FIELD_EFFECTS[move])
    got = {name: lab.game.read_raw(name)[0] for name in want}
    if move == "PERISH_SONG":  # (it also sets SUBSTATUS_PERISH on both)
        assert all(lab.game.read_raw(f"w{who}SubStatus1")[0] & bit("SUBSTATUS_PERISH") for who in ("Player", "Enemy"))
    assert got == want


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_false_swipe(lab, side):
    """It leaves 1 HP, and it hits Ghost-types (its description)."""
    lab.silence()
    assert side_hit(lab, mon("MACHAMP", "FALSE_SWIPE"), mon("SNORLAX", hp=0.02), side) > 0
    assert lab.word(("wEnemyMonHP", "wBattleMonHP")[side]) == 1
    assert side_hit(lab, mon("MACHAMP", "FALSE_SWIPE"), mon("GENGAR"), side) > 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_pain_split(lab, side):
    """Both mons get the average of their HP (its description)."""
    lab.silence()
    side_hit(lab, mon("MACHAMP", "PAIN_SPLIT", hp=0.2), mon("SNORLAX"), side)
    user, target = ("wBattleMon", "wEnemyMon") if side == PLAYER else ("wEnemyMon", "wBattleMon")
    assert lab.word(f"{user}HP") == lab.word(f"{target}HP") == (39 + 266) // 2


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_gust_doubles_against_a_flying_target(lab, side):
    lab.silence()
    base = side_hit(lab, mon("MACHAMP", "GUST"), mon("SNORLAX"), side)
    flying = side_hit(lab, mon("MACHAMP", "GUST"), mon("SNORLAX"), side, wEnemySubStatus3=bit("SUBSTATUS_FLYING"))
    assert base > 5 and close(flying, base, 2.0), (base, flying)


def hit_can_miss(lab, attacker, defender, side, roll, no_variation=False, chosen=False, **fields):
    """hit() without X Accuracy: (the defender's HP lost, the attacker's HP lost). no_variation: skip the damage roll
    (BattleCommand_DamageVariation rerolls until the rotated roll is 217 or more, which a fixed roll may never be).
    chosen: the move struct loaded first, as choosing the move does (the move menu, ParseEnemyAction): CheckTurn
    reads it before DoTurn's UpdateMoveData."""
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    name = ("wCurPlayerMove", "wCurEnemyMove")[side]
    lab.setup(*teams, **{**fields, name: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    at = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0x3E, 0, 0xEA, at & 0xFF, at >> 8, 0xC9)))
    if no_variation:
        lab.patch("BattleCommand_DamageVariation", b"\xc9")
    if chosen:
        lab.run("UpdateMoveData", turn=side)
    user, foe = ("wBattleMon", "wEnemyMon") if side == PLAYER else ("wEnemyMon", "wBattleMon")
    before = lab.word(f"{foe}HP"), lab.word(f"{user}HP")
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    return before[0] - lab.word(f"{foe}HP"), before[1] - lab.word(f"{user}HP")


EVASIVE = {"wEnemyStatLevels": bytes([7, 7, 7, 7, 7, 7, 13])}  # +6 evasion (player attacking)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move, lands", [("SWIFT", True), ("AERIAL_ACE", True), ("TACKLE", False)])
def test_always_hit_moves_ignore_evasion(lab, side, move, lands):
    """EFFECT_ALWAYS_HIT: 'An attack that never misses.' (+6 evasion, the worst roll)."""
    lab.silence()
    fields = EVASIVE if side == PLAYER else mirror(EVASIVE)
    dealt, _ = hit_can_miss(lab, mon("MACHAMP", move), mon("SNORLAX"), side, 0xFF, **fields)
    assert (dealt > 0) == lands


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_jump_kick_crash(lab, side):
    """EFFECT_JUMP_KICK: 'May miss and hurt the user.' A miss costs the user HP; a hit doesn't."""
    lab.silence()
    fields = EVASIVE if side == PLAYER else mirror(EVASIVE)
    dealt, crash = hit_can_miss(lab, mon("MACHAMP", "HI_JUMP_KICK"), mon("SNORLAX"), side, 0xFF, **fields)
    assert dealt == 0 and crash > 0
    dealt, crash = hit_can_miss(lab, mon("MACHAMP", "HI_JUMP_KICK"), mon("SNORLAX"), side, 0xB3)
    assert dealt > 0 and crash == 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_disable_stops_the_targets_move(lab, side):
    """Disable: the target's last move is disabled, and it can't use it next (E15: the player's Disable
    wrote the enemy's move to wDisabledMove + 1, which is wWhichMonFaintedFirst, not wEnemyDisabledMove)."""
    lab.silence()
    last = {"wLastEnemyCounterMove": "THUNDERPUNCH"} if side == PLAYER else {"wLastPlayerCounterMove": "THUNDERPUNCH"}
    hit(lab, mon("MACHAMP", "DISABLE"), mon("SNORLAX", "TACKLE", "THUNDERPUNCH"), side, HIGHEST_ROLL, 0,
        wWhichMonFaintedFirst=0, **last)
    target = ("Enemy", "Player")[side]
    assert lab.game.read_raw(f"w{target}DisableCount")[0] >> 4 == 2  # slot 2 (1-based)
    slot2 = lab.game.read_raw(("wEnemyMonMoves", "wBattleMonMoves")[side], 2)[1]  # Thunderpunch's ID
    assert lab.game.read_raw(("wEnemyDisabledMove", "wDisabledMove")[side])[0] == slot2
    assert lab.game.read_raw("wWhichMonFaintedFirst")[0] == 0
    # the target tries it: no damage
    user_hp = ("wBattleMonHP", "wEnemyMonHP")[side]
    before = lab.word(user_hp)
    lab.game.write_raw(("wCurEnemyMove", "wCurPlayerMove")[side], lab.game.read_raw(("wEnemyDisabledMove", "wDisabledMove")[side]))
    lab.run(("DoEnemyTurn", "DoPlayerTurn")[side])
    assert lab.word(user_hp) == before


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["DISABLE", "SPITE"])
def test_disable_and_spite_fail_when_the_last_move_is_not_known(lab, side, move):
    """E16: a transformed Ditto's last move is Transform, which its copied moves don't have. Disable and
    Spite searched the moves with no end and disabled (or cut the PP of) whatever byte matched past them."""
    lab.silence()
    last = {"wLastEnemyCounterMove": "TRANSFORM"} if side == PLAYER else {"wLastPlayerCounterMove": "TRANSFORM"}
    hit(lab, mon("MACHAMP", move), mon("SNORLAX", "TACKLE", "THUNDERPUNCH"), side, HIGHEST_ROLL, 0, **last)
    target = ("Enemy", "Player")[side]
    assert lab.game.read_raw(f"w{target}DisableCount")[0] == 0
    assert list(lab.game.read_raw(("wEnemyMonPP", "wBattleMonPP")[side], 2)) == [10, 10]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("repeated", [False, True])
def test_kings_shield(lab, side, repeated):
    """King's Shield: Protect, and +2 Defense and Sp.Def (up to +2) when it works (BattleCommand_KingsShield);
    'Fails if repeated': then no Protect and no boost."""
    lab.silence()
    who = ("Player", "Enemy")[side]
    hit(lab, mon("MACHAMP", "KINGS_SHIELD"), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0,
        wEnemyGoesFirst=side, **{f"w{who}ProtectCount": 1 if repeated else 0})
    levels = stat_levels(lab, who)
    protected = lab.game.read_raw(f"w{who}SubStatus1")[0] & bit("SUBSTATUS_PROTECT")
    assert (bool(protected), levels[1], levels[4]) == ((False, 7, 7) if repeated else (True, 9, 9))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_heal_bell_cures_the_whole_party(lab, side):
    """'Eliminates team's status problems.': the user and its benched mons; not the foe."""
    from battle_lab import battle_const
    lab.silence()
    psn = 1 << battle_const("PSN")
    users = [mon("MACHAMP", "HEAL_BELL", status="PSN"), mon("GENGAR", "TACKLE", status="PAR")]
    foes = [mon("SNORLAX", "TACKLE", status="BRN")]
    teams = (users, foes) if side == PLAYER else (foes, users)
    who, foe, party = ("wBattleMon", "wEnemyMon", "wPartyMon") if side == PLAYER else ("wEnemyMon", "wBattleMon", "wOTPartyMon")
    lab.setup(*teams, **{("wCurPlayerMove", "wCurEnemyMove")[side]: "HEAL_BELL"})
    lab.game.write_raw(("wPlayerSubStatus4", "wEnemySubStatus4")[side], bytes([bit("SUBSTATUS_X_ACCURACY")]))
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    assert lab.game.read_raw(f"{who}Status")[0] == 0
    assert [lab.game.read_raw(f"{party}{n}Status")[0] for n in (1, 2)] == [0, 0]
    assert lab.game.read_raw(f"{foe}Status")[0] == 1 << battle_const("BRN")


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_rollout_doubles_each_hit(lab, side):
    """'Attacks 5 turns with rising power.': each hit in a row doubles (BattleCommand_RolloutPower)."""
    lab.silence()
    who = ("Player", "Enemy")[side]
    first = side_hit(lab, mon("MACHAMP", "ROLLOUT"), mon("SNORLAX"), side)
    sub1 = lab.game.read_raw(f"w{who}SubStatus1")[0]
    count = lab.game.read_raw(f"w{who}RolloutCount")[0]
    assert sub1 & bit("SUBSTATUS_ROLLOUT") and count == 1
    second = side_hit(lab, mon("MACHAMP", "ROLLOUT"), mon("SNORLAX"), side,
                      wPlayerSubStatus1=sub1, wPlayerRolloutCount=1)
    assert first > 5 and close(second, first, 2.0), (first, second)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_sketch_copies_the_foes_last_move(lab, side):
    """'Copies the foe's move permanently.': into Sketch's slot, in battle and in the party."""
    lab.silence()
    last = {"wLastEnemyCounterMove": "THUNDERPUNCH"} if side == PLAYER else {"wLastPlayerCounterMove": "THUNDERPUNCH"}
    hit(lab, mon("SMEARGLE", "SKETCH", "TACKLE"), mon("SNORLAX", "THUNDERPUNCH"), side, HIGHEST_ROLL, 0,
        wBattleMode=2, **last)
    battle = ("wBattleMonMoves", "wEnemyMonMoves")[side]
    party = ("wPartyMon1Moves", "wOTPartyMon1Moves")[side]
    tpunch = lab.game.read_raw(("wEnemyMonMoves", "wBattleMonMoves")[side])[0]
    assert lab.game.read_raw(battle)[0] == tpunch
    assert lab.game.read_raw(party)[0] == tpunch


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, stab", [("JOLTEON", 2.0), ("RAICHU", 1.5)])
def test_type_sync_stab(lab, side, species, stab):
    """Type Sync: STAB 2x instead of 1.5x (its list's comment). Thunderbolt against Flamethrower (same power,
    both neutral on Snorlax)."""
    lab.silence()
    other = side_hit(lab, mon(species, "FLAMETHROWER"), mon("SNORLAX"), side)
    own = side_hit(lab, mon(species, "THUNDERBOLT"), mon("SNORLAX"), side)
    assert other > 10 and close(own, other, stab), (other, own)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move, factor", [("MEGA_PUNCH", 1.2), ("THUNDERPUNCH", 1.2), ("DYNAMICPUNCH", 1.2), ("TACKLE", 1.0)])
def test_iron_fist(lab, side, move, factor):
    """Iron Fist (Metagross): +20% on PunchingMoves only (its list's comment): against the same hit
    with HandleIronFist turned off."""
    lab.silence()
    got = side_hit(lab, mon("METAGROSS", move), mon("SNORLAX"), side)
    lab.patch("HandleIronFist", bytes((0xC9,)))
    base = side_hit(lab, mon("METAGROSS", move), mon("SNORLAX"), side)
    assert base > 10 and close(got, base, factor), (base, got)


# Abilities: when they trigger, and when they must not (both sides; sources: the lists' comments)

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, recoil", [("AERODACTYL", False), ("MACHAMP", True)])
def test_rock_head_takes_no_recoil(lab, side, species, recoil):
    lab.silence()
    dealt, lost = hit_can_miss(lab, mon(species, "DOUBLE_EDGE"), mon("SNORLAX"), side, 0xB3,
                               **{("wPlayerSubStatus4", "wEnemySubStatus4")[side]: bit("SUBSTATUS_X_ACCURACY")})
    assert dealt > 0 and (lost > 0) == recoil


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, move, lands", [("AERODACTYL", "STONE_EDGE", True), ("AERODACTYL", "ROCK_SLIDE", True),
                                                  ("AERODACTYL", "ROCK_TOMB", True), ("AERODACTYL", "TACKLE", False),
                                                  ("MACHAMP", "STONE_EDGE", False), ("MACHAMP", "ROCK_SLIDE", False)])
def test_stonebound_never_miss(lab, side, species, move, lands):
    """Stonebound (Aerodactyl): its Rock moves never miss, its others can. +6 evasion, the worst roll."""
    lab.silence()
    dealt, _ = hit_can_miss(lab, mon(species, move), mon("SNORLAX"), side, 0xFF, **(EVASIVE if side == PLAYER else mirror(EVASIVE)))
    assert (dealt > 0) == lands


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("target, crit", [("OMASTAR", 0), ("SNORLAX", 1)])
def test_crit_guard(lab, side, target, crit):
    """Crit Guard (Omastar) can't be critically hit: the crit that would land is cancelled."""
    attacker, defender = mon("MACHAMP", "SLASH"), mon(target, "TACKLE")
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    lab.setup(*teams, wCriticalHit=0)
    lab.silence()
    lab.run("_BattleCommand_Critical.CritGuard", turn=side)
    assert lab.game.read_raw("wCriticalHit")[0] == crit


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, item, hurt", [("AGGRON", None, False), ("SNORLAX", "HEAVY_BOOTS", False), ("SNORLAX", None, True)])
def test_hazard_guard_and_heavy_boots(lab, side, species, item, hurt):
    """Hazard Guard (Aggron) and Heavy Boots: no entry hazard damage (Spikes and Stealth Rock up)."""
    holder, other = mon(species, "TACKLE", item=item), mon("MACHAMP", "TACKLE")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    who = ("wPlayerScreens", "wEnemyScreens")[side]
    lab.setup(*teams, **{who: bit("SCREENS_SPIKES") | bit("SCREENS_STEALTH_ROCK")})
    lab.silence()
    hp = ("wBattleMonHP", "wEnemyMonHP")[side]
    before = lab.word(hp)
    lab.run("SpikesDamage.Hazards", turn=side)
    assert (lab.word(hp) < before) == hurt


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, boost", [("SALAMENCE", 1), ("MACHAMP", 0)])
def test_bloodlust(lab, side, species, boost):
    """Bloodlust (Salamence): +1 Attack and Sp.Atk after a KO (its list's comment; KOBoost)."""
    user, other = mon(species, "TACKLE"), mon("SNORLAX", "TACKLE")
    teams = ([user], [other]) if side == PLAYER else ([other], [user])
    lab.setup(*teams)
    lab.silence()
    lab.run("KOBoost", turn=side, limit=6000)
    levels = stat_levels(lab, ("Player", "Enemy")[side])
    assert (levels[0], levels[3]) == (7 + boost, 7 + boost)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, move, first", [("BLASTOISE", "IRON_HEAD", True), ("BLASTOISE", "TACKLE", False),
                                                  ("HYPNO", "ZEN_HEADBUTT", True), ("MACHAMP", "IRON_HEAD", False)])
def test_preempt_moves_go_first(lab, side, species, move, first):
    """Preempt: Blastoise's Iron Head and Drowzee's / Hypno's Zen Headbutt get priority 2 (GetMovePriority)."""
    user, other = mon(species, move), mon("JOLTEON", "TACKLE")
    teams = ([user], [other]) if side == PLAYER else ([other], [user])
    mine, theirs = ("wCurPlayerMove", "wCurEnemyMove") if side == PLAYER else ("wCurEnemyMove", "wCurPlayerMove")
    lab.setup(*teams, wBattlePlayerAction=0, **{mine: move, theirs: "TACKLE"})
    lab.silence()
    lab.patch("BattleRandom", bytes((0x3E, 0xFF, 0xC9)))
    lab.run("DetermineMoveOrder")
    assert lab.carry() == (first if side == PLAYER else not first)


# End of turn (FarTurnEndEffects): side timers, both sides

SIDE_TIMERS = [("HandleSafeguard", "SCREENS_SAFEGUARD", "Safeguard"), ("HandleMist", "SCREENS_MIST", "Mist"),
               ("HandleScreens", "SCREENS_LIGHT_SCREEN", "LightScreen"), ("HandleScreens", "SCREENS_REFLECT", "Reflect")]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("routine, flag, name", SIDE_TIMERS)
@pytest.mark.parametrize("count", [1, 2])
def test_side_timers_count_down(lab, side, routine, flag, name, count):
    """Safeguard, Mist, Light Screen and Reflect count down at the end of each turn and end at 0,
    for that side only (the other side's same timer stays)."""
    who, other = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")],
              **{f"w{who}Screens": bit(flag), f"w{who}{name}Count": count,
                 f"w{other}Screens": bit(flag), f"w{other}{name}Count": 5})
    lab.silence()
    lab.run(routine, limit=6000)
    assert lab.game.read_raw(f"w{who}{name}Count")[0] == count - 1
    assert bool(lab.game.read_raw(f"w{who}Screens")[0] & bit(flag)) == (count > 1)
    assert lab.game.read_raw(f"w{other}{name}Count")[0] == 4
    assert lab.game.read_raw(f"w{other}Screens")[0] & bit(flag)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("count", [1, 2])
def test_perish_song_counts_down_and_faints(lab, side, count):
    """'Both mons faint in 3 turns.': the count goes down each turn; at 0 the mon faints, in battle and in the
    party (HandlePerishSong). Only a side with the Perish flag counts."""
    who = ("Player", "Enemy")[side]
    hp, party = (("wBattleMonHP", "wPartyMon1HP"), ("wEnemyMonHP", "wOTPartyMon1HP"))[side]
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")], wBattleMode=2,
              **{f"w{who}SubStatus1": bit("SUBSTATUS_PERISH"), f"w{who}PerishCount": count,
                 ("wEnemyPerishCount", "wPlayerPerishCount")[side]: 1})
    lab.silence()
    lab.run("HandlePerishSong", limit=6000)
    assert lab.game.read_raw(f"w{who}PerishCount")[0] == count - 1
    assert (lab.word(hp) == 0, lab.word(party) == 0) == ((count == 1),) * 2
    other_hp = ("wEnemyMonHP", "wBattleMonHP")[side]
    assert lab.word(other_hp) > 0


def avalanche_after(lab, side, earlier):
    """Avalanche's damage this turn, after the foe's Growl went first; earlier: what happened last turn.
    A real new turn (BattleTurn, up to the menu) runs between the two."""
    from harness import MOVES
    lab.silence()
    game = lab.game
    user, foe = mon("MACHAMP", "AVALANCHE", "ICICLE_SPEAR"), mon("SNORLAX", "GROWL", "TACKLE")
    teams = ([user], [foe]) if side == PLAYER else ([foe], [user])
    mine, theirs = ("wCurPlayerMove", "wCurEnemyMove") if side == PLAYER else ("wCurEnemyMove", "wCurPlayerMove")
    turn = ("DoPlayerTurn", "DoEnemyTurn")
    lab.setup(*teams, wEnemyGoesFirst=1 if side == PLAYER else 0)
    lab.patch("BattleRandom", bytes((0x3E, HIGHEST_ROLL, 0xC9)))
    at = game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0x3E, 0, 0xEA, at & 0xFF, at >> 8, 0xC9)))
    lab.patch("BattleMenu", bytes((0x37, 0xC9)))  # BattleTurn stops at the menu
    for name in ("wPlayerSubStatus4", "wEnemySubStatus4"):
        game.write_raw(name, bytes([bit("SUBSTATUS_X_ACCURACY")]))
    if earlier:
        game.write(*((theirs, [MOVES["TACKLE"]]) if earlier == "foe_hit" else (mine, [MOVES["ICICLE_SPEAR"]])))
        lab.run(turn[1 - side] if earlier == "foe_hit" else turn[side])
    lab.run("BattleTurn", limit=6000)
    game.write(theirs, [MOVES["GROWL"]])
    lab.run(turn[1 - side])
    game.write(mine, [MOVES["AVALANCHE"]])
    hp = ("wEnemyMonHP", "wBattleMonHP")[side]
    before = lab.word(hp)
    lab.run(turn[side])
    return before - lab.word(hp)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("earlier", ["foe_hit", "own_multi_hit"])
def test_avalanche_needs_a_hit_this_turn(lab, side, earlier):
    """'Damage doubles if user is hit first.': not for a hit on an earlier turn, nor for the user's own
    multi-hit count of last turn (BattleCommand_EndLoop keeps it in the same word)."""
    clean = avalanche_after(lab, side, None)
    got = avalanche_after(lab, side, earlier)
    assert clean > 10 and got == clean, (got, clean)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_avalanche_doubles_after_a_hit_this_turn(lab, side):
    """Hit first this turn (the damage it took): double."""
    lab.silence()
    order = {"wEnemyGoesFirst": 1 if side == PLAYER else 0}
    taken = {("wPlayerDamageTaken", "wEnemyDamageTaken")[side]: bytes((0, 20))}
    clean = hit(lab, mon("MACHAMP", "AVALANCHE"), mon("SNORLAX"), side, HIGHEST_ROLL, 0, **order)
    doubled = hit(lab, mon("MACHAMP", "AVALANCHE"), mon("SNORLAX"), side, HIGHEST_ROLL, 0, **order, **taken)
    assert clean > 10 and close(doubled, clean, 2.0), (clean, doubled)

# Switching: what a switch-in resets (NewBattleMonStatus / NewEnemyMonStatus), the same for both sides

SWITCH_RESETS = ["w{s}SubStatus1", "w{s}SubStatus2", "w{s}SubStatus3", "w{s}SubStatus4", "w{s}SubStatus5",
                 "w{s}DisableCount", "w{s}ProtectCount", "w{s}Minimized", "w{s}TauntCount", "w{s}TurnsTaken",
                 "wPlayerWrapCount", "wEnemyWrapCount", "wLastPlayerCounterMove", "wLastEnemyCounterMove", "wLast{s}Move"]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_switch_in_resets_the_same_for_both_sides(lab, side):
    s, o = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    names = [n.format(s=s) for n in SWITCH_RESETS] + [("wDisabledMove", "wEnemyDisabledMove")[side]]
    kept = [n.format(s=o) for n in ("w{s}SubStatus1", "w{s}DisableCount", "w{s}TauntCount", "w{s}TurnsTaken")]
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")])
    for n in names + kept:
        lab.game.write_raw(n, b"\x05")
    lab.game.write_raw(f"w{o}SubStatus5", bytes([bit("SUBSTATUS_CANT_RUN")]))
    lab.run(("NewBattleMonStatus", "NewEnemyMonStatus")[side])
    assert {n: lab.game.read_raw(n)[0] for n in names} == dict.fromkeys(names, 0)
    assert {n: lab.game.read_raw(n)[0] for n in kept} == dict.fromkeys(kept, 5)
    assert not lab.game.read_raw(f"w{o}SubStatus5")[0] & bit("SUBSTATUS_CANT_RUN")  # (Mean Look ends)


BATON_PASS_RESETS = ["w{s}Minimized", "w{s}TurnsTaken", "w{s}ProtectCount", "w{s}DisableCount"]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_baton_pass_recipient_starts_fresh(lab, side):
    """What Baton Pass doesn't pass, the same for both sides (the player's PassedBattleMonStatus): Minimize,
    turns taken (Fake Out works on the recipient's first turn), the Protect and Disable counts."""
    lab.silence()
    for name in ("SetUpBattlePartyMenu", "ForcePickSwitchMonInBattle", "LoadStandardMenuHeader", "CloseWindow",
                 "ClearPalettes", "_LoadBattleFontsHPBar", "GetSGBLayout", "SetDefaultBGPAndOBP", "SendOutMonText",
                 "SendOutPlayerMon", "SlideBattlePicOut", "ShowBattleTextEnemySentOut"):
        lab.patch(name, b"\xc9")
    lab.patch("ShowSetEnemyMonAndSendOutAnimation", bytes([0x3E, 1, 0xE0, lab.game.symbol("hBattleTurn")[1] & 0xFF, 0xC9]))
    s = ("Player", "Enemy")[side]
    names = [n.format(s=s) for n in BATON_PASS_RESETS]
    team = [mon("PIKACHU", "BATON_PASS"), mon("SNORLAX", "TACKLE")]
    lab.setup(*((team, [mon("MACHAMP", "TACKLE")]) if side == PLAYER else ([mon("MACHAMP", "TACKLE")], team)), wCurPartyMon=1)
    for n in names:
        lab.game.write_raw(n, b"\x03")
    lab.run("BattleCommand_BatonPass", turn=side, limit=6000)
    assert lab.game.read_raw(("wCurBattleMon", "wCurOTMon")[side])[0] == 1
    assert {n: lab.game.read_raw(n)[0] for n in names} == dict.fromkeys(names, 0)

# Fainting: both mons at once, whichever is checked first

def double_faint(lab, handler):
    lab.silence()
    lab.setup([mon("MACHAMP", "TACKLE", status="BRN"), mon("GENGAR", "TACKLE")], [mon("SNORLAX", "TACKLE")],
              wBattleMode=1, wBattleParticipantsNotFainted=1)
    for name in ("wBattleMonHP", "wPartyMon1HP", "wEnemyMonHP"):
        lab.game.write_raw(name, b"\0\0")
    happy = lab.game.read_raw("wPartyMon1Happiness")[0]
    lab.run(handler, limit=20000)
    return lab.game.read_raw("wBattleMonStatus")[0], lab.game.read_raw("wPartyMon1Happiness")[0] < happy


def test_a_double_faint_handles_the_players_mon_the_same_either_way(lab):
    """The player's fainted mon: status cleared, happiness down (UpdateFaintedPlayerMon),
    whether HandlePlayerMonFaint or HandleEnemyMonFaint (both fainted from one move: recoil, Rocky Helmet...) runs."""
    player_first = double_faint(lab, "HandlePlayerMonFaint")
    assert player_first == (0, True)
    assert double_faint(lab, "HandleEnemyMonFaint") == player_first


# Pairs: Substitute

SUBSTITUTE_CASES = [  # move, the target's status / Attack stage that must not change
    "TOXIC", "THUNDER_WAVE", "GROWL", "THUNDERBOLT", "LEECH_SEED",
]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", SUBSTITUTE_CASES)
def test_substitute_blocks_status_drops_and_added_effects(lab, side, move):
    """'Makes a decoy with 1/4 of max HP.': the decoy takes the hit; the mon behind it gets no status, stat drop,
    added effect or Leech Seed, and loses no HP (only the decoy's HP)."""
    lab.silence()
    always_effect(lab)
    target = ("Enemy", "Player")[side]
    mon_name = ("wEnemyMon", "wBattleMon")[side]
    fields = {f"w{target}SubStatus4": bit("SUBSTATUS_SUBSTITUTE"), f"w{target}SubstituteHP": 200}
    hit(lab, mon("JOLTEON", move), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0, **fields)
    full = lab.word(f"{mon_name}MaxHP")
    assert lab.word(f"{mon_name}HP") == full
    assert lab.game.read_raw(f"{mon_name}Status")[0] == 0
    assert stat_levels(lab, target)[0] == 7
    assert not lab.game.read_raw(f"w{target}SubStatus4")[0] & bit("SUBSTATUS_LEECH_SEED")
    sub_hp = lab.game.read_raw(f"w{target}SubstituteHP")[0]
    assert (sub_hp < 200) == (move == "THUNDERBOLT")


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["TACKLE", "TOXIC", "GROWL", "SWIFT", "SWORDS_DANCE"])
def test_protect_blocks_moves_aimed_at_it(lab, side, move):
    """'Prevents attacks for one turn.': no damage, status or drop through Protect (Swift too); the user's own
    boost still works."""
    lab.silence()
    user, target = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    mon_name = ("wEnemyMon", "wBattleMon")[side]
    lost = hit(lab, mon("JOLTEON", move), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0,
               **{f"w{target}SubStatus1": bit("SUBSTATUS_PROTECT")})
    assert (lost, lab.game.read_raw(f"{mon_name}Status")[0], stat_levels(lab, target)[0]) == (0, 0, 7)
    assert stat_levels(lab, user)[0] == (9 if move == "SWORDS_DANCE" else 7)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_transform_copies_the_target(lab, side):
    """'Transforms into the foe.': species, moves (full PP), both types, stats but HP, stat stages, and Hidden
    Power type, Unown form and DVs (transform.asm's comment), not the nature; HP and max HP stay the user's.
    The enemy keeps its own nature, Hidden Power type, form and DVs in wEnemyBackupAway (5 bytes, as
    item_effects.asm and the restore in core.asm read them)."""
    lab.silence()
    user, target = ("BattleMon", "EnemyMon") if side == PLAYER else ("EnemyMon", "BattleMon")
    us, them = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    g = lab.game
    teams = ([mon("DITTO", "TRANSFORM")], [mon("GYARADOS", "TACKLE", "EARTHQUAKE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]), **{f"w{them}AtkLevel": 9})
    g.write_raw(f"w{user}Away", bytes((0x11, 0x22, 0x33, 0x44, 0x55)))
    g.write_raw(f"w{target}Away", bytes((0x66, 0x77, 0x88, 0x99, 0xAA)))
    hp, max_hp = lab.word(f"w{user}HP"), lab.word(f"w{user}MaxHP")
    g.write_raw(f"w{us}SubStatus4", bytes([bit("SUBSTATUS_X_ACCURACY")]))
    from harness import MOVES
    g.write(("wCurPlayerMove", "wCurEnemyMove")[side], [MOVES["TRANSFORM"]])
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    assert g.read_raw(f"w{user}Species")[0] == g.read_raw(f"w{target}Species")[0]
    assert g.read_raw(f"w{user}Moves", 4) == g.read_raw(f"w{target}Moves", 4)
    assert g.read_raw(f"w{user}Type1", 2) == g.read_raw(f"w{target}Type1", 2)
    assert g.read_raw(f"w{user}Attack", 10) == g.read_raw(f"w{target}Attack", 10)
    assert g.read_raw(f"w{us}StatLevels", 7) == g.read_raw(f"w{them}StatLevels", 7)
    assert (lab.word(f"w{user}HP"), lab.word(f"w{user}MaxHP")) == (hp, max_hp)
    assert g.read_raw(f"w{user}Away", 5) == bytes((0x11, 0x77, 0x88, 0x99, 0xAA))
    pp = [p & 0x3F for p in g.read_raw(f"w{user}PP", 2)]
    assert pp[0] > 5 and pp[1] > 5
    assert g.read_raw(f"w{us}SubStatus5")[0] & bit("SUBSTATUS_TRANSFORMED")
    if side == ENEMY:
        assert g.read_raw("wEnemyBackupAway", 5) == bytes((0x11, 0x22, 0x33, 0x44, 0x55))

# Pairs: Mold Breaker (Haxorus) against the abilities it ignores, both sides

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("attacker, move, target, lands", [
    ("HAXORUS", "EARTHQUAKE", "MEW", True), ("MACHAMP", "EARTHQUAKE", "MEW", False),          # Levitate
    ("HAXORUS", "THUNDERBOLT", "JOLTEON", True), ("MACHAMP", "THUNDERBOLT", "JOLTEON", False),  # Grounded
])
def test_mold_breaker_ignores_immunity_abilities(lab, side, attacker, move, target, lands):
    """mold_breaker_mons.asm: its moves ignore the target's Levitate and Grounded (among others)."""
    lab.silence()
    lost = hit(lab, mon(attacker, move), mon(target, "TACKLE"), side, HIGHEST_ROLL, 0)
    assert (lost > 0) == lands, lost


# Turn order: Speed, Trick Room and Quick Claw (DetermineMoveOrder; carry = the player first)

@pytest.mark.parametrize("trick_room", [0, 3])
@pytest.mark.parametrize("player, enemy, item, player_first", [
    ("JOLTEON", "SNORLAX", None, True), ("SNORLAX", "JOLTEON", None, False),
    ("SNORLAX", "JOLTEON", "player", True), ("JOLTEON", "SNORLAX", "enemy", False),
])
def test_turn_order(lab, trick_room, player, enemy, item, player_first):
    """The faster mon moves first; in Trick Room the slower one ('Reverses the move order for 5 turns.').
    Quick Claw (it activates: roll 0) puts its holder first either way."""
    lab.silence()
    lab.setup([mon(player, "TACKLE", item="QUICK_CLAW" if item == "player" else None)],
              [mon(enemy, "TACKLE", item="QUICK_CLAW" if item == "enemy" else None)],
              wTrickRoomCount=trick_room, wBattlePlayerAction=0, wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE")
    lab.patch("BattleRandom", bytes((0x3E, 0, 0xC9)))
    lab.run("DetermineMoveOrder")
    expected = player_first if (item or not trick_room) else not player_first
    assert lab.carry() == expected


# Send-outs: each entry hazard on its own (SpikesDamage.Hazards), both sides
# (flag, species, HP lost as a share of max HP, status set, Speed stage, hazard still down)
HAZARD_CASES = [
    ("SCREENS_SPIKES", "SNORLAX", 1 / 8, 0, 7, True), ("SCREENS_SPIKES", "GYARADOS", 0, 0, 7, True),
    ("SCREENS_SPIKES", "MEW", 0, 0, 7, True),
    ("SCREENS_STEALTH_ROCK", "SNORLAX", 1 / 8, 0, 7, True), ("SCREENS_STEALTH_ROCK", "GYARADOS", 1 / 4, 0, 7, True),
    ("SCREENS_STEALTH_ROCK", "MACHAMP", 1 / 16, 0, 7, True),
    ("SCREENS_TOXIC_SPIKES", "SNORLAX", 0, "PSN", 7, True), ("SCREENS_TOXIC_SPIKES", "GYARADOS", 0, 0, 7, True),
    ("SCREENS_TOXIC_SPIKES", "STEELIX", 0, 0, 7, True), ("SCREENS_TOXIC_SPIKES", "NIDOKING", 0, 0, 7, False),
    ("SCREENS_STICKY_WEB", "SNORLAX", 0, 0, 6, True), ("SCREENS_STICKY_WEB", "GYARADOS", 0, 0, 7, True),
    ("SCREENS_STICKY_WEB", "MEW", 0, 0, 7, True),
]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("flag, species, share, status, speed, stays", HAZARD_CASES)
def test_entry_hazards(lab, side, flag, species, share, status, speed, stays):
    """Spikes 1/8 (not Flying or Levitate); Stealth Rock 1/8 by Rock's effectiveness (x2: 1/4, x0.5: 1/16);
    Toxic Spikes poison (not Flying or Steel; a grounded Poison type absorbs them); Sticky Web -1 Speed
    (not Flying or Levitate). 'Hurts / Poisons / Slows foes when they switch in.'"""
    from battle_lab import battle_const
    lab.silence()
    who, foe = mon(species, "TACKLE"), mon("MACHAMP" if species != "MACHAMP" else "SNORLAX", "TACKLE")
    screens = ("wPlayerScreens", "wEnemyScreens")[side]
    lab.setup(*(([who], [foe]) if side == PLAYER else ([foe], [who])), **{screens: bit(flag)})
    name, s = ("wBattleMon", "Player") if side == PLAYER else ("wEnemyMon", "Enemy")
    max_hp = lab.word(f"{name}MaxHP")
    lab.run("SpikesDamage.Hazards", turn=side, limit=6000)
    assert max_hp - lab.word(f"{name}HP") == int(max_hp * share)
    assert lab.game.read_raw(f"{name}Status")[0] == (1 << battle_const(status) if status else 0)
    assert stat_levels(lab, s)[2] == speed
    assert bool(lab.game.read_raw(screens)[0] & bit(flag)) == stays


# Send-outs: entry ability, then hazard damage, then entry item (SpikesDamage), both sides

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, weather", [("RAIN_SHARD", "WEATHER_RAIN"), (None, "WEATHER_SANDSTORM")])
def test_send_out_order_ability_hazard_item(lab, side, item, weather):
    """A switch-in mid-battle: its entry ability (Sand Stream: sandstorm), then the hazard (Stealth Rock hurts
    it), then its entry item (Rain Shard: rain) - the last one's weather stays."""
    from battle_lab import battle_const
    lab.silence()
    who, foe = mon("TYRANITAR", "TACKLE", item=item), mon("MACHAMP", "TACKLE")
    screens = ("wPlayerScreens", "wEnemyScreens")[side]
    lab.setup(*(([who], [foe]) if side == PLAYER else ([foe], [who])), wBattleHasJustStarted=0,
              wBattleWeather=0, wEntryAbilitiesPending=0, **{screens: bit("SCREENS_STEALTH_ROCK")})
    name = ("wBattleMon", "wEnemyMon")[side]
    max_hp = lab.word(f"{name}MaxHP")
    lab.run("SpikesDamage", turn=side, limit=20000)
    assert lab.word(f"{name}HP") == max_hp - max_hp // 8   # (Rock on Rock/Dark: neutral)
    assert lab.game.read_raw("wBattleWeather")[0] == battle_const(weather)
    assert lab.game.read_raw("wEntryAbilitiesPending")[0] == 0


# Entry abilities that mons have, through a real switch-in (SpikesDamage), both sides
ENTRY_CASES = [  # species, foe, (whose, stat index, stage), foe leech seeded
    ("SALAMENCE", "MACHAMP", ("foe", 0, 6), False),     # Intimidate: foe's Attack -1
    ("FEAROW", "MACHAMP", ("foe", 0, 6), False),        # Menace: foe's Attack -1
    ("FEAROW", "MACHAMP", ("foe", 2, 6), False),        # Menace: and its Speed -1
    ("PORYGON2", "SNORLAX", ("own", 0, 8), False),      # Download: Defense < Sp.Def: Attack +1
    ("PORYGON2", "STEELIX", ("own", 3, 8), False),      # Download: else Sp.Atk +1
    ("CRADILY", "MACHAMP", None, True),                 # Seedfall: Leech Seed on entry
    ("CRADILY", "VENUSAUR", None, False),               # (not a Grass type)
]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, foe, stage, seeded", ENTRY_CASES)
def test_entry_abilities(lab, side, species, foe, stage, seeded):
    """The ability lists' comments: Intimidate, Download (the foe's weaker defense), Seedfall."""
    lab.silence()
    us, them = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    who, other = mon(species, "TACKLE"), mon(foe, "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0)
    lab.run("SpikesDamage", turn=side, limit=20000)
    if stage:
        whose, index, level = stage
        assert stat_levels(lab, us if whose == "own" else them)[index] == level
    assert bool(lab.game.read_raw(f"w{them}SubStatus4")[0] & bit("SUBSTATUS_LEECH_SEED")) == seeded


MENACE_CASES = {  # foe's ability, its fields, (its Attack, Speed stages after), popups (Menace's included)
    "plain": (None, {}, (6, 6), 1),
    "Scrappy": ("Scrappy", {}, (7, 6), 2),              # keeps its Attack, not its Speed
    "Oblivious": ("Oblivious", {}, (7, 6), 2),
    "Attack at its lowest": (None, {"StatLevels": bytes([1, 7, 7, 7, 7, 7, 7])}, (1, 6), 1),
    "Substitute": (None, {"SubStatus4": bit("SUBSTATUS_SUBSTITUTE"), "SubstituteHP": 40}, (7, 7), 1),
    "Resilience": ("Resilience", {}, (7, 7), 2),        # its popup shows once
    "Contrary": ("Contrary", {}, (8, 8), 3),            # both raised: its popup per stat
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case", MENACE_CASES)
def test_menace(lab, side, case):
    """Menace (Fearow): the foe's Attack and Speed -1 as it comes in; Scrappy and Oblivious keep the Attack only,
    a Substitute or Resilience both, and Attack already at -6 doesn't stop the Speed drop."""
    lab.silence()
    ability, fields, (attack, speed), popups = MENACE_CASES[case]
    us, them = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    if ability:
        lab.ability(f"{ability}Pokemon", "MACHAMP")
    who, other = mon("FEAROW", "TACKLE"), mon("MACHAMP", "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, **{f"w{them}{name}": value for name, value in fields.items()})
    shown = []
    popup = lab.game.symbol("ShowAbilityPopupCore")
    lab.game.gb.hook_register(*popup, lambda _: shown.append(1), None)
    try:
        lab.run("SpikesDamage", turn=side, limit=20000)
    finally:
        lab.game.gb.hook_deregister(*popup)
    levels = stat_levels(lab, them)
    assert (levels[0], levels[2]) == (attack, speed)
    assert stat_levels(lab, us) == [7] * 7
    assert len(shown) == popups


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("rain", [False, True])
def test_swift_swim_and_hydration(lab, side, rain):
    """Swift Swim (Omastar): Speed x2 in rain (move_order.asm), so it outruns Gyarados only then.
    Hydration (Vaporeon): cures its status at the end of the turn in rain."""
    from battle_lab import battle_const
    lab.silence()
    weather = {"wBattleWeather": battle_const("WEATHER_RAIN") if rain else 0, "wWeatherCount": 4}
    teams = ([mon("OMASTAR", "TACKLE")], [mon("GYARADOS", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wBattlePlayerAction=0, wCurPlayerMove="TACKLE",
              wCurEnemyMove="TACKLE", **weather)
    lab.run("DetermineMoveOrder")
    assert lab.carry() == (rain if side == PLAYER else not rain)
    teams = ([mon("VAPOREON", "TACKLE", status="BRN")], [mon("SNORLAX", "TACKLE", status="BRN")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]), **weather)
    lab.run("TurnEndAbilities", limit=20000)
    own, other = ("wBattleMonStatus", "wEnemyMonStatus")[::1 if side == PLAYER else -1]
    assert (lab.game.read_raw(own)[0] == 0) == rain
    assert lab.game.read_raw(other)[0] != 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_metronome_uses_the_random_move(lab, side):
    """'Uses a random move.': the roll picks Flamethrower, which runs (the foe is hurt, the move in
    play is Flamethrower); Metronome's own PP goes down by 1."""
    from harness import MOVES
    lab.silence()
    user = ("wBattleMon", "wEnemyMon")[side]
    teams = ([mon("CLEFABLE", "METRONOME")], [mon("SNORLAX", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]))
    pp = lab.game.read_raw(f"{user}PP")[0] & 0x3F
    # its roll: call BattleRandom / ld c, a / call BattleRandom / and 1 -> ld a, lo / ld c, a / ld a, hi / and 1
    move = MOVES["FLAMETHROWER"]
    lab.patch("BattleCommand_Metronome.GetMove", bytes((0x3E, move & 0xFF, 0x00, 0x4F, 0x3E, move >> 8, 0x00, 0xE6, 0x01)))
    lost = hit(lab, mon("CLEFABLE", "METRONOME"), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0)
    assert lost > 0
    excluded = re.findall(r"dw (\w+)", (ROOT / "data/moves/metronome_exception_moves.asm").read_text(encoding="utf-8"))
    assert {"PROTECT", "KINGS_SHIELD"} <= set(excluded)  # (N13: like Protect)
    assert lab.game.read(("wCurPlayerMove", "wCurEnemyMove")[side], 1)[0] == MOVES["FLAMETHROWER"]
    assert lab.game.read_raw(f"{user}PP")[0] & 0x3F == pp - 1


@pytest.mark.parametrize("trainer_id, music", [("RIVAL2_1_CHIKORITA", "MUSIC_RIVAL_BATTLE"),
                                               ("RIVAL2_2_CHIKORITA", "MUSIC_CHAMPION_BATTLE"),
                                               ("RIVAL2_2_CYNDAQUIL", "MUSIC_CHAMPION_BATTLE"),
                                               ("RIVAL2_2_TOTODILE", "MUSIC_CHAMPION_BATTLE")])
def test_rival_at_indigo_plateau_gets_the_champion_theme(lab, trainer_id, music):
    """PlayBattleMusic's comment: the rival from RIVAL2_2_CHIKORITA on is the one at Indigo Plateau, whichever
    starter he took."""
    from battle_lab import ROOT, constants
    classes, ids, count = {}, {}, 0
    for line in (ROOT / "constants/trainer_constants.asm").read_text(encoding="utf-8").splitlines():
        words = line.split(";")[0].split()
        if words[:1] == ["trainerclass"]:  # (TRAINER_NONE is 0; the files' hex comments are stale)
            current, index = words[1], 1
            classes[current], count = count, count + 1
        elif words[:1] == ["const"] and classes.get("RIVAL2") and current == "RIVAL2":
            ids[words[1]], index = index, index + 1
    lab.silence()
    lab.setup([mon("MACHAMP", "TACKLE")], [mon("SNORLAX", "TACKLE")], wInBattleTowerBattle=0,
              wPersistentBattleMusicOverride=b"\0\0", wOtherTrainerClass=classes["RIVAL2"],
              wOtherTrainerID=ids[trainer_id])
    store = lab.game.symbol("wStringBuffer1")[1]
    lab.patch("PlayMusic", bytes((0x7B, 0xEA, store & 0xFF, store >> 8, 0xC9)))  # ld a, e / ld [store], a / ret
    for name in ("SaveMusic", "DelayFrame", "MaxVolume"):
        lab.patch(name, b"\xc9")
    lab.run("PlayBattleMusic")
    assert lab.game.read_raw("wStringBuffer1")[0] == constants("music_constants.asm")[music]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("berry, heal", [("BERRY", lambda m: 10), ("BERRY_JUICE", lambda m: 20), ("GOLD_BERRY", lambda m: m // 3),
                                         ("SILVER_BERRY", lambda m: m // 4)])
@pytest.mark.parametrize("share", [0.4, 0.8])
def test_healing_berries(lab, side, berry, heal, share):
    """'A self-restore item. (10HP)', 'Self-restore item. (1/3 max HP)', '(1/4 max HP)': used at the end of the
    turn at half HP or less (HandleHealingItems), and used up; not above half."""
    lab.silence()
    holder, other = mon("SNORLAX", "TACKLE", item=berry, hp=share), mon("MACHAMP", "TACKLE")
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])))
    name = ("wBattleMon", "wEnemyMon")[side]
    before, max_hp = lab.word(f"{name}HP"), lab.word(f"{name}MaxHP")
    lab.run("HandleHealingItems", limit=20000)
    used = share < 0.5
    assert lab.word(f"{name}HP") - before == (heal(max_hp) if used else 0)
    assert (lab.game.read_raw(f"{name}Item")[0] == 0) == used


def test_inverse_chart_is_the_normal_one_flipped():
    """Inverse battles: every matchup of the normal chart flipped (super effective <-> not very effective; no effect
    becomes super effective), and no other (N10)."""
    text = (ROOT / "data/types/type_matchups.asm").read_text(encoding="utf-8")
    normal_part = text.split("TypeMatchups:", 1)[1].split("db -1", 1)[0]  # (with the Foresight part)
    inverse_part = text.split("InverseTypeMatchups:", 1)[1].split("db -1", 1)[0]
    entry = re.compile(r"^\s*type_matchup\s+(\w+),\s*(\w+),\s*(\w+)", re.M)
    flip = {"SUPER_EFFECTIVE": "NOT_VERY_EFFECTIVE", "NOT_VERY_EFFECTIVE": "SUPER_EFFECTIVE",
            "NO_EFFECT": "SUPER_EFFECTIVE"}
    normal = {(a, d): flip[m] for a, d, m in entry.findall(normal_part)}
    inverse = {(a, d): m for a, d, m in entry.findall(inverse_part)}
    assert inverse == normal, (sorted(set(inverse.items()) - set(normal.items())),
                               sorted(set(normal.items()) - set(inverse.items())))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("count", [3, 1])
def test_bind_counts_down_behind_a_substitute(lab, side, count):
    """A bound mon that makes a Substitute takes no bind damage, but the bind still counts down and frees it (N5)."""
    lab.silence()
    us, them = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    lab.setup([mon("SNORLAX", "TACKLE")], [mon("MACHAMP", "TACKLE")], **{
        f"w{us}WrapCount": count, f"w{us}TrappingMove": "WRAP", f"w{us}SubStatus4": bit("SUBSTATUS_SUBSTITUTE"),
        f"w{them}WrapCount": 0})
    name = ("wBattleMon", "wEnemyMon")[side]
    before = lab.word(f"{name}HP")
    lab.run("HandleWrap", limit=20000)
    assert lab.game.read_raw(f"w{us}WrapCount")[0] == count - 1
    assert lab.word(f"{name}HP") == before


RUN_AWAY_TRAPS = {"bound": "WrapCount", "Mean Look": "CANT_RUN"}


def trap_fields(trapped, how):
    """The fields that trap `trapped` (Player/Enemy): a bind on it, or Mean Look's mark on its foe."""
    foe = "Enemy" if trapped == "Player" else "Player"
    if how == "bound":
        return {f"w{trapped}WrapCount": 3, f"w{trapped}TrappingMove": "WRAP"}
    return {f"w{foe}SubStatus5": bit("SUBSTATUS_CANT_RUN")}


@pytest.mark.parametrize("how", RUN_AWAY_TRAPS)
@pytest.mark.parametrize("run_away", [False, True])
def test_run_away_frees_the_ais_mon(lab, how, run_away):
    """IsEnemyTrapped: Run Away lets the AI's mon switch out of a bind or Mean Look, as TeleportUserTrapped and the
    player's switch menu do."""
    lab.silence()
    lab.setup([mon("SNORLAX", "TACKLE")], [mon("MEOWTH", "TACKLE"), mon("MACHAMP", "TACKLE")],
              **trap_fields("Enemy", how))
    if run_away:
        lab.ability("RunAwayPokemon", "MEOWTH")
    lab.run("IsEnemyTrapped", limit=20000)
    assert lab.carry() == (not run_away)


@pytest.mark.parametrize("how", RUN_AWAY_TRAPS)
@pytest.mark.parametrize("run_away", [False, True])
def test_run_away_lets_a_wild_mon_flee(lab, how, run_away):
    """TryEnemyFlee: a wild mon with Run Away can flee though bound or Mean Looked (silence: the 30% roll passes)."""
    lab.silence()
    lab.setup([mon("SNORLAX", "TACKLE")], [mon("MEOWTH", "TACKLE")], wBattleMode=1,
              **trap_fields("Enemy", how))
    if run_away:
        lab.ability("RunAwayPokemon", "MEOWTH")
    lab.run("TryEnemyFlee", limit=20000)
    assert lab.carry() == run_away


@pytest.mark.parametrize("how", RUN_AWAY_TRAPS)
@pytest.mark.parametrize("run_away", [False, True])
def test_run_away_lets_the_player_flee(lab, how, run_away):
    """TryToRunAwayFromBattle (wild): the player's mon with Run Away gets away though bound or Mean Looked; without it
    Mean Look stops it, and a bind does not (it never did)."""
    lab.silence()
    lab.setup([mon("STARMIE", "TACKLE")], [mon("SNORLAX", "TACKLE")], wBattleMode=1, wBattleType=0, wLinkMode=0,
              **trap_fields("Player", how))
    if run_away:
        lab.ability("RunAwayPokemon", "STARMIE")
    lab.run("TryToRunAwayFromBattle", hl=lab.game.symbol("wBattleMonSpeed")[1],
            de=lab.game.symbol("wEnemyMonSpeed")[1], limit=40000)
    assert lab.carry() == (run_away or how == "bound")


@pytest.mark.parametrize("item, moves, pickable", [
    ("ASSAULT_VEST", ("GROWL", "TACKLE"), True), ("ASSAULT_VEST", ("GROWL", "LEER"), False), (None, ("GROWL", "LEER"), True)])
def test_assault_vest_leaves_only_attacks_to_pick(lab, item, moves, pickable):
    """PlayerHasPickableMove: with an Assault Vest the menu offers no status move, like Taunt; none left: Struggle (N7)."""
    lab.silence()
    lab.setup([mon("SNORLAX", *moves, item=item)], [mon("MACHAMP", "TACKLE")], wPlayerTauntCount=0, wPlayerDisableCount=0)
    lab.run("PlayerHasPickableMove", limit=20000)
    assert (lab.game.gb.register_file.F & 0x80 == 0) == pickable  # nz: a move to pick


ITEM_MOVES = [  # (whose turn, command, the player's item, the foe's, battle mode, the player's item after the battle)
    ("enemy Knock Off", ENEMY, "BattleCommand_KnockOff", "LEFTOVERS", None, 2, "LEFTOVERS"),
    ("enemy Thief", ENEMY, "BattleCommand_Thief", "LEFTOVERS", None, 2, "LEFTOVERS"),
    ("player's Trick", PLAYER, "BattleCommand_Trick", "LEFTOVERS", "CHOICE_SCARF", 2, "LEFTOVERS"),
    ("enemy Trick, wild", ENEMY, "BattleCommand_Trick", "LEFTOVERS", "CHOICE_SCARF", 1, "LEFTOVERS"),
    ("player's Thief, trainer", PLAYER, "BattleCommand_Thief", None, "LEFTOVERS", 2, None),
    ("player's Thief, wild: kept", PLAYER, "BattleCommand_Thief", None, "LEFTOVERS", 1, "LEFTOVERS"),
]


@pytest.mark.parametrize("case", ITEM_MOVES, ids=[c[0] for c in ITEM_MOVES])
def test_moved_items_come_back_after_the_battle(lab, case):
    """N3: what Knock Off, Thief and Trick take from or swap with the player's mon comes back after the battle
    (ReturnLentItems, from ExitBattle); an item the player's Thief takes from a wild mon is kept."""
    from battle_lab import item_id
    _, side, command, ours, theirs, mode, after = case
    lab.silence()
    lab.setup([mon("SNORLAX", "TACKLE", item=ours), mon("MACHAMP", "TACKLE")],
              [mon("MACHAMP", "TACKLE", item=theirs)], wBattleMode=mode, wLinkMode=0, wEffectFailed=0, wAttackMissed=0)
    lab.run("InitLentItems", limit=20000)
    lab.run(command, turn=side, limit=60000)
    assert lab.game.read_raw("wPartyMon1Item")[0] != item_id(ours)  # (it moved)
    lab.run("ReturnLentItems", limit=20000)
    assert lab.game.read_raw("wPartyMon1Item")[0] == item_id(after)
    assert lab.game.read_raw("wPartyItemsLent")[0] == 0


@pytest.mark.parametrize("mode, link, given_back", [(1, 0, False), (2, 0, True), (2, 1, False)],
                         ids=["wild", "trainer", "link"])
def test_an_item_used_up_comes_back_only_after_a_trainer_battle(lab, mode, link, given_back):
    """A Berry eaten in battle stays used after a wild or link battle (only moved items come back); after a trainer
    battle every held item comes back (InitLentItems), the benched mons' too."""
    from battle_lab import item_id
    lab.silence()
    lab.setup([mon("SNORLAX", "TACKLE", item="GOLD_BERRY", hp=0.3), mon("MACHAMP", "TACKLE", item="LEFTOVERS")],
              [mon("MACHAMP", "TACKLE")], wBattleMode=mode, wLinkMode=link)
    lab.run("InitLentItems", limit=20000)
    assert lab.game.read_raw("wPartyItemsLent")[0] == (0x3f if given_back else 0)
    lab.run("HandleHealingItems", limit=20000)
    assert lab.game.read_raw("wPartyMon1Item")[0] == 0
    lab.game.write_raw("wPartyMon2Item", b"\0")  # (as if it had used its item too)
    lab.run("ReturnLentItems", limit=20000)
    assert lab.game.read_raw("wPartyMon1Item")[0] == (item_id("GOLD_BERRY") if given_back else 0)
    assert lab.game.read_raw("wPartyMon2Item")[0] == (item_id("LEFTOVERS") if given_back else 0)
    assert lab.game.read_raw("wPartyItemsLent")[0] == 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("item, pending, icon", [("RAIN_SHARD", True, False), ("RAIN_SHARD", False, True),
                                                 ("LEFTOVERS", True, True)])
def test_hud_hides_a_weather_shard_about_to_be_used(lab, side, item, pending, icon):
    """The HUD's held-item icon: not for a weather shard its mon uses as it comes in (PrintPlayerHUD's comment;
    E25: the foe's HUD alike)."""
    lab.silence()
    holder, other = mon("SNORLAX", "TACKLE", item=item), mon("MACHAMP", "TACKLE")
    flag = (2, 3)[side]  # ENTRY_ITEM_PLAYER_F, ENTRY_ITEM_ENEMY_F
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])),
              wEntryAbilitiesPending=(1 << flag) if pending else 0)
    lab.run("DrawPlayerHUD" if side == PLAYER else "DrawEnemyHUD", limit=200000)
    x, y = (10, 8) if side == PLAYER else (1, 1)
    tile = lab.game.read_raw("wTilemap", 20 * 18)[y * 20 + x]
    assert (tile == 0x70) == icon, hex(tile)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("into", ["levitating", "grounded"])
def test_hud_float_icon_follows_transform(lab, side, into):
    """The HUD's float icon (Levitate) follows the species the engine reads abilities from: a mon that Transforms
    into a Levitate mon floats (GetCurrentMon: the copied species), so its HUD shows the icon; one that Transforms
    out of Levitate doesn't (E26)."""
    lab.silence()
    g = lab.game
    user, target = ("DITTO", "GENGAR") if into == "levitating" else ("GENGAR", "DITTO")
    teams = ([mon(user, "TRANSFORM")], [mon(target, "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]))
    lab.ability("LevitatePokemon", "GENGAR")
    us = ("Player", "Enemy")[side]
    g.write_raw(f"w{us}SubStatus4", bytes([bit("SUBSTATUS_X_ACCURACY")]))
    from harness import MOVES
    g.write(("wCurPlayerMove", "wCurEnemyMove")[side], [MOVES["TRANSFORM"]])
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    lab.run("DrawPlayerHUD" if side == PLAYER else "DrawEnemyHUD", limit=200000)
    x, y = (18, 8) if side == PLAYER else (9, 1)
    tile = g.read_raw("wTilemap", 20 * 18)[y * 20 + x]
    assert (tile == 0x72) == (into == "levitating"), hex(tile)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, user_dvs, target_dvs, oblivious, falls", [
    ("opposite genders", 0xFF, 0x00, False, True), ("both male", 0xFF, 0xFF, False, False),
    ("both female", 0x00, 0x00, False, False), ("Oblivious target", 0xFF, 0x00, True, False)])
def test_attract(lab, side, case, user_dvs, target_dvs, oblivious, falls):
    """'Makes the opposite gender infatuated.': genders from the DVs (Snorlax: female with an Attack DV under 2);
    not the same gender; Oblivious can't be infatuated."""
    lab.silence()
    g = lab.game
    lab.setup([mon("SNORLAX", "ATTRACT")], [mon("SNORLAX", "ATTRACT")])
    if oblivious:
        lab.ability("ObliviousPokemon", "SNORLAX")
    player_dvs, enemy_dvs = (user_dvs, target_dvs) if side == PLAYER else (target_dvs, user_dvs)
    g.write_raw("wPartyMon1DVs", bytes([player_dvs, player_dvs]))
    g.write_raw("wBattleMonDVs", bytes([player_dvs, player_dvs]))
    g.write_raw("wEnemyMonDVs", bytes([enemy_dvs, enemy_dvs]))
    us, them = ("Player", "Enemy")[side], ("Enemy", "Player")[side]
    g.write_raw(f"w{us}SubStatus4", bytes([bit("SUBSTATUS_X_ACCURACY")]))
    g.write_raw(f"w{them}SubStatus1", b"\0")
    from harness import MOVES
    g.write(("wCurPlayerMove", "wCurEnemyMove")[side], [MOVES["ATTRACT"]])
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    assert bool(g.read_raw(f"w{them}SubStatus1")[0] & bit("SUBSTATUS_IN_LOVE")) == falls


MAGIC_GUARD_CASES = {  # fields as for the player's mon (mirrored for the foe), the routine, the holder's item
    "poison": (dict(status="PSN"), "ResidualDamage", None),
    "burn": (dict(status="BRN"), "ResidualDamage", None),
    "Leech Seed": (dict(wPlayerSubStatus4=bit("SUBSTATUS_LEECH_SEED")), "ResidualDamage", None),
    "Curse": (dict(wPlayerSubStatus1=bit("SUBSTATUS_CURSE")), "ResidualDamage", None),
    "sandstorm": (dict(wBattleWeather="WEATHER_SANDSTORM", wWeatherCount=4), "HandleWeather", None),
    "Stealth Rock": (dict(wPlayerScreens=bit("SCREENS_STEALTH_ROCK")), "SpikesDamage", None),
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("guard", [False, True])
@pytest.mark.parametrize("case", MAGIC_GUARD_CASES)
def test_magic_guard_takes_no_indirect_damage(lab, side, guard, case):
    """Magic Guard ('immune to residual damage', magic_guard_mons.asm): no poison, burn, Leech Seed, Curse,
    sandstorm or Stealth Rock damage; without it, each hurts."""
    fields, routine, item = MAGIC_GUARD_CASES[case]
    lab.silence()
    status = fields.get("status")
    from battle_lab import battle_const
    fields = {"wBattleWeather": 0, **{k: battle_const(v) if isinstance(v, str) else v for k, v in fields.items() if k != "status"}}
    holder, other = mon("SNORLAX", "TACKLE", item=item, status=status, hp=0.8), mon("MACHAMP", "TACKLE")
    if guard:
        lab.ability("MagicGuardPokemon", "SNORLAX")
    teams = ([holder], [other]) if side == PLAYER else ([other], [holder])
    lab.setup(*teams, **(fields if side == PLAYER else mirror(fields)))
    if guard:
        lab.ability("MagicGuardPokemon", "SNORLAX")
    name = ("wBattleMon", "wEnemyMon")[side]
    before = lab.word(f"{name}HP")
    lab.run(routine, turn=side, limit=60000)
    assert (lab.word(f"{name}HP") < before) == (not guard), (before, lab.word(f"{name}HP"))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("guard", [False, True])
@pytest.mark.parametrize("case, move, item, foe_item", [
    ("Life Orb", "TACKLE", "LIFE_ORB", None), ("Rocky Helmet", "TACKLE", None, "ROCKY_HELMET"),
    ("recoil move", "DOUBLE_EDGE", None, None), ("Struggle", "STRUGGLE", None, None)])
def test_magic_guard_against_hit_side_damage(lab, side, guard, case, move, item, foe_item):
    """The attacker's own cost of a hit: Life Orb's 1/10 and Rocky Helmet skip Magic Guard (their code comments);
    a recoil move's recoil (Double-Edge) too (N14); Struggle's recoil hurts it either way."""
    lab.silence()
    if guard:
        lab.ability("MagicGuardPokemon", "SNORLAX")
    name = ("wBattleMon", "wEnemyMon")[side]
    attacker = mon("SNORLAX", move, item=item, hp=0.8)
    hit(lab, attacker, mon("MACHAMP", "TACKLE", item=foe_item), side, HIGHEST_ROLL, 0)
    after, full = lab.word(f"{name}HP"), lab.word(f"{name}MaxHP")
    hurt = after < int(full * 0.8) - 1
    assert hurt == (case == "Struggle" or not guard), (after, full)


# Solar Power (solar_power_mons.asm: 'when in sun gain 50% boost to special attacks but loose 1/8 max hp at the end
# of each turn'; the lists are empty, so via lab.ability)

def suppressed(side):
    """wNeutralizingGas with side's ability suppressed (bit 0: the player's, bit 1: the enemy's)."""
    return 1 << side


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, attacker, weather, gas, factor", [
    ("special, sun", SPECIAL, "WEATHER_SUN", False, 1.5), ("physical, sun", PHYSICAL, "WEATHER_SUN", False, 1.0),
    ("special, rain", SPECIAL, "WEATHER_RAIN", False, 1.0), ("special, sun, suppressed", SPECIAL, "WEATHER_SUN", True, 1.0)])
def test_solar_power_boost(lab, side, case, attacker, weather, gas, factor):
    """In sun its special moves x1.5, not its physical ones, not in other weather, not under Neutralizing Gas."""
    from battle_lab import battle_const
    lab.silence()
    species, move = attacker
    fields = dict(wBattleWeather=battle_const(weather), wWeatherCount=4, wNeutralizingGas=suppressed(side) if gas else 0)
    base = hit(lab, mon(species, move), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0, **fields)
    lab.ability("SolarPowerPokemon", species)
    got = hit(lab, mon(species, move), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0, **fields)
    assert close(got, base, factor), (base, got)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("weather, gas, loses", [
    ("WEATHER_SUN", False, True), ("WEATHER_RAIN", False, False), (None, False, False), ("WEATHER_SUN", True, False)])
def test_solar_power_hp_loss(lab, side, weather, gas, loses):
    """At the end of a sunny turn the holder loses 1/8 of its max HP (HandleSolarPowerHPLoss), the foe nothing;
    not in other weather, not under Neutralizing Gas."""
    from battle_lab import battle_const
    lab.silence()
    holder, other = mon("CHARIZARD", "TACKLE", hp=0.8), mon("SNORLAX", "TACKLE", hp=0.8)
    lab.ability("SolarPowerHPLossPokemon", "CHARIZARD")
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])),
              wBattleWeather=battle_const(weather) if weather else 0, wWeatherCount=4,
              wNeutralizingGas=suppressed(side) if gas else 0)
    name, foe = ("wBattleMon", "wEnemyMon")[::1 if side == PLAYER else -1]
    before, full, foe_before = lab.word(f"{name}HP"), lab.word(f"{name}MaxHP"), lab.word(f"{foe}HP")
    lab.run("HandleSolarPowerHPLoss", limit=60000)
    assert lab.word(f"{name}HP") == (before - full // 8 if loses else before)
    assert lab.word(f"{foe}HP") == foe_before


# Quick Draw (quick_draw_mons.asm: '1/3 the chance to go first every turn'; DetermineMoveOrder: not when
# paralysed, the foe at +2 Speed or more, or its own Speed at -2 or less; the roll is BattleRandom < 33 percent + 1)
QUICK_DRAW_CASES = {  # the holder's fields (as for the player's mon), the roll, the holder first
    "roll 84": ({}, 84, True),
    "roll 85": ({}, 85, False),
    "paralysed": (dict(status="PAR"), 0, False),
    "foe at +2 Speed": (dict(wEnemySpdLevel=9), 0, False),
    "foe at +1 Speed": (dict(wEnemySpdLevel=8), 0, True),
    "own Speed -2": (dict(wPlayerSpdLevel=5), 0, False),
    "own Speed -1": (dict(wPlayerSpdLevel=6), 0, True),
    "suppressed": (dict(gas=True), 0, False),
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case", QUICK_DRAW_CASES)
def test_quick_draw(lab, side, case):
    """A slow Quick Draw mon (Snorlax) against Jolteon, equal priority: first only when the roll lands."""
    fields, roll, first = QUICK_DRAW_CASES[case]
    fields = dict(fields)
    status, gas = fields.pop("status", None), fields.pop("gas", False)
    lab.silence()
    lab.ability("QuickDrawPokemon", "SNORLAX")
    holder, other = mon("SNORLAX", "TACKLE", status=status), mon("JOLTEON", "TACKLE")
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])), wBattlePlayerAction=0,
              wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", wNeutralizingGas=suppressed(side) if gas else 0,
              **(fields if side == PLAYER else mirror(fields)))
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("DetermineMoveOrder", limit=60000)
    assert lab.carry() == (first if side == PLAYER else not first)


# Neutralizing Gas (neutralizing_gas.asm, ultimate.asm NeutralizingGasBits: it suppresses the other mon's ability while
# it stands; two cancel out; Ultimate beats it; when it leaves, the freed side's entry abilities go off)

@pytest.mark.parametrize("player, enemy, bits", [
    ("GENGAR", "OMASTAR", 0b10), ("OMASTAR", "GENGAR", 0b01), ("GENGAR", "GENGAR", 0), ("OMASTAR", "SNORLAX", 0),
    ("MEWTWO", "GENGAR", 0b10), ("GENGAR", "MEWTWO", 0b01)])
def test_neutralizing_gas_suppresses_the_other_side(lab, player, enemy, bits):
    lab.silence()
    lab.ability("NeutralizingGasPokemon", "GENGAR")
    lab.setup([mon(player, "TACKLE")], [mon(enemy, "TACKLE")], wNeutralizingGas=0, wEntryAbilitiesPending=0)
    lab.run("UpdateNeutralizingGas", limit=60000)
    assert lab.game.read_raw("wNeutralizingGas")[0] == bits
    assert lab.game.read_raw("wEntryAbilitiesPending")[0] == 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_neutralizing_gas_leaving_queues_the_freed_sides_entry_abilities(lab, side):
    lab.silence()
    lab.ability("NeutralizingGasPokemon", "GENGAR")
    lab.setup([mon("SNORLAX", "TACKLE")], [mon("OMASTAR", "TACKLE")], wNeutralizingGas=suppressed(side),
              wEntryAbilitiesPending=0)
    lab.run("UpdateNeutralizingGas", limit=60000)
    assert lab.game.read_raw("wNeutralizingGas")[0] == 0
    flag = side  # ENTRY_ABILITIES_PLAYER_F 0, ENTRY_ABILITIES_ENEMY_F 1 (constants/battle_constants.asm)
    assert lab.game.read_raw("wEntryAbilitiesPending")[0] == 1 << flag


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("gas, gas_mon_hp, doubled", [(False, True, True), (True, True, False), (True, False, True)])
def test_neutralizing_gas_turns_off_swift_swim(lab, side, gas, gas_mon_hp, doubled):
    """A popup-less ability (Swift Swim: Omastar outruns Gyarados in rain) is simply off while the gas mon stands
    (IsSideSuppressed), and back once it has fainted."""
    from battle_lab import battle_const
    lab.silence()
    teams = ([mon("OMASTAR", "TACKLE")], [mon("GYARADOS", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wBattlePlayerAction=0, wCurPlayerMove="TACKLE",
              wCurEnemyMove="TACKLE", wBattleWeather=battle_const("WEATHER_RAIN"), wWeatherCount=4,
              wNeutralizingGas=suppressed(side) if gas else 0)
    if not gas_mon_hp:
        lab.game.write_raw(("wEnemyMonHP", "wBattleMonHP")[side], b"\0\0")
    lab.run("DetermineMoveOrder", limit=60000)
    assert lab.carry() == (doubled if side == PLAYER else not doubled)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("foe, stage", [("MACHAMP", 6), ("GENGAR", 7)])
def test_neutralizing_gas_stops_intimidate_on_entry(lab, side, foe, stage):
    """Salamence comes in against a Neutralizing Gas mon: its Intimidate doesn't go off (its own popup is
    Neutralizing Gas's); against Machamp it does."""
    lab.silence()
    lab.ability("NeutralizingGasPokemon", "GENGAR")
    them = ("Enemy", "Player")[side]
    who, other = mon("SALAMENCE", "TACKLE"), mon(foe, "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=0)
    lab.run("SpikesDamage", turn=side, limit=60000)
    assert stat_levels(lab, them)[0] == stage


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("was_suppressed, stage", [(True, 6), (False, 7)])
def test_intimidate_goes_off_when_the_gas_leaves(lab, side, was_suppressed, stage):
    """Salamence was out under the gas; the gas mon is replaced by Machamp: Salamence's Intimidate goes off then
    ('the foe's mon "comes in" again'). Without the gas before, a foe coming in doesn't set it off."""
    lab.silence()
    lab.ability("NeutralizingGasPokemon", "GENGAR")
    us, them = ("Player", "Enemy")[::1 if side == PLAYER else -1]
    who, other = mon("SALAMENCE", "TACKLE"), mon("MACHAMP", "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=suppressed(side) if was_suppressed else 0)
    lab.run("SpikesDamage", turn=1 - side, limit=60000)   # Machamp's side sends it out
    assert stat_levels(lab, them)[0] == stage


# Damage abilities (boosting_abilities.asm: CheckBoostingAbilities scales the damage; the lists' comments)

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, target, user_dvs, target_dvs, gas, factor", [
    ("both male", "SNORLAX", 0xFF, 0xFF, False, 1.25), ("both female", "SNORLAX", 0x00, 0x00, False, 1.25),
    ("opposite genders", "SNORLAX", 0xFF, 0x00, False, 0.75), ("genderless target", "STARMIE", 0xFF, 0xFF, False, 1.0),
    ("both male, suppressed", "SNORLAX", 0xFF, 0xFF, True, 1.0),
    ("opposite genders, suppressed", "SNORLAX", 0xFF, 0x00, True, 1.0)])
def test_rivalry(lab, side, case, target, user_dvs, target_dvs, gas, factor):
    """Rivalry (rivalry_mons.asm): 'attacks do 1.25x on same gender targets and 0.75x on opposite gender' (genders
    from the DVs, as for Attract: Snorlax is female with an Attack DV under 2); a genderless target neither; nothing
    under Neutralizing Gas."""
    lab.silence()
    player_dvs, enemy_dvs = (user_dvs, target_dvs) if side == PLAYER else (target_dvs, user_dvs)
    fields = dict(wPartyMon1DVs=bytes([player_dvs] * 2), wBattleMonDVs=bytes([player_dvs] * 2),
                  wEnemyMonDVs=bytes([enemy_dvs] * 2), wNeutralizingGas=suppressed(side) if gas else 0)
    base = hit(lab, mon("SNORLAX", "TACKLE"), mon(target, "TACKLE"), side, HIGHEST_ROLL, 0, **fields)
    lab.ability("RivalryPokemon", "SNORLAX")
    got = hit(lab, mon("SNORLAX", "TACKLE"), mon(target, "TACKLE"), side, HIGHEST_ROLL, 0, **fields)
    assert base > 10 and close(got, base, factor), (base, got)


# (case, list, attacker, move, defender, the holder, field, the defender's HP, crit, factor): against the same hit
# without the ability. "last": the attacker moves after the foe (wEnemyGoesFirst); "gas": the holder suppressed.
DAMAGE_ABILITIES = [
    # Analytic: 'attacks do 1.3x when they move last in a turn'
    ("Analytic, last", "AnalyticPokemon", "SNORLAX", "TACKLE", "MACHAMP", "attacker", "last", 1, 0, 1.3),
    ("Analytic, first", "AnalyticPokemon", "SNORLAX", "TACKLE", "MACHAMP", "attacker", None, 1, 0, 1.0),
    ("Analytic, last, suppressed", "AnalyticPokemon", "SNORLAX", "TACKLE", "MACHAMP", "attacker", "last gas", 1, 0, 1.0),
    # Iron Arm: 'steel attacks get boosted by 50 percent'; Zen Focus: the same for psychic attacks
    ("Iron Arm, Steel", "IronArmPokemon", "SNORLAX", "IRON_HEAD", "MACHAMP", "attacker", None, 1, 0, 1.5),
    ("Iron Arm, Normal", "IronArmPokemon", "SNORLAX", "TACKLE", "MACHAMP", "attacker", None, 1, 0, 1.0),
    ("Zen Focus, Psychic", "ZenFocusPokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Zen Focus, Ice", "ZenFocusPokemon", "ALAKAZAM", "ICE_BEAM", "SNORLAX", "attacker", None, 1, 0, 1.0),
    # Technician: 'a move of 60 power or less, boost it by 50%'
    ("Technician, 40", "TechnicianPokemon", "SNORLAX", "QUICK_ATTACK", "MACHAMP", "attacker", None, 1, 0, 1.5),
    ("Technician, 60", "TechnicianPokemon", "SNORLAX", "BITE", "MACHAMP", "attacker", None, 1, 0, 1.5),
    ("Technician, 70", "TechnicianPokemon", "SNORLAX", "HEADBUTT", "MACHAMP", "attacker", None, 1, 0, 1.0),
    ("Technician, suppressed", "TechnicianPokemon", "SNORLAX", "QUICK_ATTACK", "MACHAMP", "attacker", "gas", 1, 0, 1.0),
    # Sand Force: 'Ground, Rock and Steel type moves raises by 30% during a sandstorm' (not STAB moves: its code comment)
    ("Sand Force, Rock", "SandForcePokemon", "MACHAMP", "ROCK_SLIDE", "SNORLAX", "attacker", "sand", 1, 0, 1.3),
    ("Sand Force, Ground", "SandForcePokemon", "MACHAMP", "EARTHQUAKE", "SNORLAX", "attacker", "sand", 1, 0, 1.3),
    ("Sand Force, Steel", "SandForcePokemon", "MACHAMP", "IRON_HEAD", "SNORLAX", "attacker", "sand", 1, 0, 1.3),
    ("Sand Force, Normal", "SandForcePokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", "sand", 1, 0, 1.0),
    ("Sand Force, no sandstorm", "SandForcePokemon", "MACHAMP", "ROCK_SLIDE", "SNORLAX", "attacker", None, 1, 0, 1.0),
    ("Sand Force, STAB", "SandForcePokemon", "TYRANITAR", "ROCK_SLIDE", "SNORLAX", "attacker", "sand", 1, 0, 1.0),
    # Rain Surge: 'when in rain gain 50% boost to special attacks'
    ("Rain Surge, special", "RainSurgePokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "attacker", "rain", 1, 0, 1.5),
    ("Rain Surge, physical", "RainSurgePokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", "rain", 1, 0, 1.0),
    ("Rain Surge, sun", "RainSurgePokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "attacker", "sun", 1, 0, 1.0),
    # Sharpness, Ballistics, Strong Jaw: 50% on their moves (not STAB moves: HandleMoveEnchancingAbilities' comment)
    ("Sharpness, Slash", "SharpnessPokemon", "MACHAMP", "SLASH", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Sharpness, X-Scissor", "SharpnessPokemon", "MACHAMP", "X_SCISSOR", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Sharpness, Tackle", "SharpnessPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 0, 1.0),
    ("Sharpness, STAB", "SharpnessPokemon", "SCIZOR", "X_SCISSOR", "SNORLAX", "attacker", None, 1, 0, 1.0),
    ("Ballistics, Ice Beam", "BallisticsPokemon", "MACHAMP", "ICE_BEAM", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Ballistics, Flash Cannon", "BallisticsPokemon", "MACHAMP", "FLASH_CANNON", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Ballistics, Tackle", "BallisticsPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 0, 1.0),
    ("Strong Jaw, Crunch", "StrongJawPokemon", "MACHAMP", "CRUNCH", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Strong Jaw, Bite", "StrongJawPokemon", "MACHAMP", "BITE", "SNORLAX", "attacker", None, 1, 0, 1.5),
    ("Strong Jaw, Tackle", "StrongJawPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 0, 1.0),
    # Huge Power: 'double attack in battle' (not special moves: its file comment)
    ("Huge Power, physical", "HugePowerPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 0, 2.0),
    ("Huge Power, special", "HugePowerPokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "attacker", None, 1, 0, 1.0),
    ("Huge Power, suppressed", "HugePowerPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", "gas", 1, 0, 1.0),
    # Sniper: 'critical hits do 2.25x' (1.5x more than a plain crit)
    ("Sniper, crit", "SniperPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 1, 1.5),
    ("Sniper, no crit", "SniperPokemon", "MACHAMP", "TACKLE", "SNORLAX", "attacker", None, 1, 0, 1.0),
    # the target's: Thick Fat 'fire and ice type moves deal damage with halve offensive stat'; Multiscale 'at full HP,
    # damage taken from attacks is halved'; Pillow Fort '75% damage from all physical moves'; Chrysalis Hide '50%
    # damage from all special attacks'; Mold Breaker (Haxorus) ignores them
    ("Thick Fat, Fire", "ThickFatPokemon", "CHARIZARD", "FLAMETHROWER", "SNORLAX", "defender", None, 1, 0, 0.5),
    ("Thick Fat, Ice", "ThickFatPokemon", "WEAVILE", "ICE_BEAM", "SNORLAX", "defender", None, 1, 0, 0.5),
    ("Thick Fat, Normal", "ThickFatPokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", None, 1, 0, 1.0),
    ("Thick Fat, Mold Breaker", "ThickFatPokemon", "HAXORUS", "FLAMETHROWER", "SNORLAX", "defender", None, 1, 0, 1.0),
    ("Thick Fat, suppressed", "ThickFatPokemon", "CHARIZARD", "FLAMETHROWER", "SNORLAX", "defender", "gas", 1, 0, 1.0),
    ("Multiscale, full HP", "MultiscalePokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", None, 1, 0, 0.5),
    ("Multiscale, hurt", "MultiscalePokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", None, 0.8, 0, 1.0),
    ("Multiscale, Mold Breaker", "MultiscalePokemon", "HAXORUS", "TACKLE", "SNORLAX", "defender", None, 1, 0, 1.0),
    ("Multiscale, suppressed", "MultiscalePokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", "gas", 1, 0, 1.0),
    ("Pillow Fort, physical", "PillowFortPokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", None, 1, 0, 0.75),
    ("Pillow Fort, special", "PillowFortPokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "defender", None, 1, 0, 1.0),
    ("Chrysalis Hide, special", "ChrysalisHidePokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "defender", None, 1, 0, 0.5),
    ("Chrysalis Hide, physical", "ChrysalisHidePokemon", "MACHAMP", "TACKLE", "SNORLAX", "defender", None, 1, 0, 1.0),
    ("Chrysalis Hide, suppressed", "ChrysalisHidePokemon", "ALAKAZAM", "PSYCHIC_M", "SNORLAX", "defender", "gas", 1, 0, 1.0),
]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case", DAMAGE_ABILITIES, ids=[c[0] for c in DAMAGE_ABILITIES])
def test_damage_abilities(lab, side, case):
    """Each damage ability's factor, from its list's comment (side: the attacker's)."""
    from battle_lab import battle_const
    _, label, attacker, move, defender, holder, field, hp, crit, factor = case
    lab.silence()
    field = field or ""
    weather = {"sand": "WEATHER_SANDSTORM", "rain": "WEATHER_RAIN", "sun": "WEATHER_SUN"}
    fields = dict(wBattleWeather=next((battle_const(w) for k, w in weather.items() if k in field), 0), wWeatherCount=4,
                  wEnemyGoesFirst=int(("last" in field) == (side == PLAYER)),
                  wNeutralizingGas=suppressed(side if holder == "attacker" else 1 - side) if "gas" in field else 0)
    run = lambda: hit(lab, mon(attacker, move), mon(defender, "TACKLE", hp=hp), side, HIGHEST_ROLL, crit, **fields)
    base = run()
    lab.ability(label, attacker if holder == "attacker" else defender)
    got = run()
    assert base > 10 and close(got, base, factor), (base, got)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("roll, first", [(0, True), (85, False)])
def test_quick_draw_in_trick_room(lab, side, roll, first):
    """N15: Quick Draw works in Trick Room, as Quick Claw does: a fast Quick Draw mon (Jolteon) goes first against
    Snorlax when its roll lands, and moves last (Trick Room) when it doesn't."""
    lab.silence()
    lab.ability("QuickDrawPokemon", "JOLTEON")
    holder, other = mon("JOLTEON", "TACKLE"), mon("SNORLAX", "TACKLE")
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])), wBattlePlayerAction=0,
              wCurPlayerMove="TACKLE", wCurEnemyMove="TACKLE", wTrickRoomCount=3)
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("DetermineMoveOrder", limit=60000)
    assert lab.carry() == (first if side == PLAYER else not first)


# Ultimate (Mewtwo), N16: it takes no Life Orb cost and no recoil from recoil moves, its own Toxic / Flame Orb
# doesn't status it, and it can Rest.

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, ultimate", [("MEWTWO", True), ("ALAKAZAM", False)])
@pytest.mark.parametrize("case, move, item", [("Life Orb", "PSYCHIC_M", "LIFE_ORB"), ("recoil move", "DOUBLE_EDGE", None)])
def test_ultimate_takes_no_recoil_or_life_orb_cost(lab, side, species, ultimate, case, move, item):
    lab.silence()
    name = ("wBattleMon", "wEnemyMon")[side]
    hit(lab, mon(species, move, item=item, hp=0.8), mon("SNORLAX", "TACKLE"), side, HIGHEST_ROLL, 0)
    after, full = lab.word(f"{name}HP"), lab.word(f"{name}MaxHP")
    assert (after < int(full * 0.8) - 1) == (not ultimate), (after, full)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("species, ultimate", [("MEWTWO", True), ("SNORLAX", False)])
@pytest.mark.parametrize("item, routine", [("FLAME_ORB", "HandleFlameOrb"), ("TOXIC_ORB", "HandleToxicOrb")])
def test_ultimate_isnt_statused_by_its_own_orb(lab, side, species, ultimate, item, routine):
    lab.silence()
    holder, other = mon(species, "TACKLE", item=item), mon("MACHAMP", "TACKLE")
    lab.setup(*(([holder], [other]) if side == PLAYER else ([other], [holder])))
    lab.run(routine, limit=60000)
    status = lab.game.read_raw(("wBattleMonStatus", "wEnemyMonStatus")[side])[0]
    assert (status != 0) == (not ultimate), status


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_ultimate_can_rest(lab, side):
    lab.silence()
    user, other = mon("MEWTWO", "REST", hp=0.5), mon("MACHAMP", "TACKLE")
    lab.setup(*(([user], [other]) if side == PLAYER else ([other], [user])),
              **{("wCurPlayerMove", "wCurEnemyMove")[side]: "REST"})
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side], limit=200000)
    name = ("wBattleMon", "wEnemyMon")[side]
    assert lab.word(f"{name}HP") == lab.word(f"{name}MaxHP")
    assert lab.game.read_raw(f"{name}Status")[0] & 7  # asleep (SLP_MASK)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("mist", [True, False])
@pytest.mark.parametrize("effect", ["EFFECT_NORMAL_HIT", "EFFECT_ATTACK_DOWN"])
def test_mist_stops_intimidate(lab, side, mist, effect):
    """D12 (docs/battle_audit.md): the foe's Mist always stops Intimidate, whatever move was used last
    (CheckMist read the stale move effect)."""
    from battle_lab import constants
    lab.silence()
    them = ("Enemy", "Player")[side]
    who, other = mon("SALAMENCE", "TACKLE"), mon("MACHAMP", "TACKLE")
    struct = ("wPlayerMoveStructEffect", "wEnemyMoveStructEffect")[side]
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=0,
              **{("wEnemyScreens", "wPlayerScreens")[side]: bit("SCREENS_MIST") if mist else 0})
    lab.game.write_raw(struct, bytes([constants("move_effect_constants.asm")[effect]]))
    lab.run("SpikesDamage", turn=side, limit=60000)
    assert stat_levels(lab, them)[0] == (7 if mist else 6)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("mist", [True, False])
@pytest.mark.parametrize("effect", ["EFFECT_NORMAL_HIT", "EFFECT_SPEED_DOWN"])
def test_mist_stops_sticky_web(lab, side, mist, effect):
    """D12: Mist on the side coming in always stops Sticky Web's Speed drop."""
    from battle_lab import constants
    lab.silence()
    who, foe = mon("SNORLAX", "TACKLE"), mon("MACHAMP", "TACKLE")
    screens = ("wPlayerScreens", "wEnemyScreens")[side]
    lab.setup(*(([who], [foe]) if side == PLAYER else ([foe], [who])),
              **{screens: bit("SCREENS_STICKY_WEB") | (bit("SCREENS_MIST") if mist else 0)})
    lab.game.write_raw(("wEnemyMoveStructEffect", "wPlayerMoveStructEffect")[side],
                       bytes([constants("move_effect_constants.asm")[effect]]))
    lab.run("SpikesDamage.Hazards", turn=side, limit=6000)
    assert stat_levels(lab, ("Player", "Enemy")[side])[2] == (7 if mist else 6)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("types", [("STEEL", "POISON"), ("POISON", "STEEL"), ("POISON", "POISON"), ("STEEL", "STEEL")])
def test_steel_poison_absorbs_toxic_spikes(lab, side, types):
    """D7 (docs/battle_audit.md): a grounded mon with a Poison type absorbs Toxic Spikes whatever its other type,
    Steel first too; a Steel type without Poison neither absorbs nor is poisoned by them."""
    from battle_lab import type_id
    lab.silence()
    who, foe = mon("SNORLAX", "TACKLE"), mon("MACHAMP", "TACKLE")
    screens = ("wPlayerScreens", "wEnemyScreens")[side]
    lab.setup(*(([who], [foe]) if side == PLAYER else ([foe], [who])), **{screens: bit("SCREENS_TOXIC_SPIKES")})
    name = ("wBattleMon", "wEnemyMon")[side]
    lab.game.write_raw(f"{name}Type1", bytes([type_id(types[0]), type_id(types[1])]))
    lab.run("SpikesDamage.Hazards", turn=side, limit=6000)
    assert lab.game.read_raw(f"{name}Status")[0] == 0
    assert bool(lab.game.read_raw(screens)[0] & bit("SCREENS_TOXIC_SPIKES")) == ("POISON" not in types)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_rapid_spin_clears_only_the_users_side(lab, side):
    """D6 (docs/battle_audit.md): Rapid Spin clears the hazards on its user's side only; the foe's stay."""
    lab.silence()
    hazards = bit("SCREENS_SPIKES") | bit("SCREENS_STEALTH_ROCK") | bit("SCREENS_TOXIC_SPIKES") | bit("SCREENS_STICKY_WEB")
    own, foe = ("wPlayerScreens", "wEnemyScreens")[::1 if side == PLAYER else -1]
    lab.setup([mon("STARMIE", "RAPID_SPIN")], [mon("STARMIE", "RAPID_SPIN")], wPlayerWrapCount=0, wEnemyWrapCount=0,
              **{own: hazards | bit("SCREENS_REFLECT"), foe: hazards})
    lab.run("BattleCommand_ClearHazards", turn=side)
    assert lab.game.read_raw(own)[0] == bit("SCREENS_REFLECT")
    assert lab.game.read_raw(foe)[0] == hazards


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("sub", [True, False])
def test_transform_fails_against_a_substitute(lab, side, sub):
    """D11 (docs/battle_audit.md): Transform fails against a mon behind a Substitute."""
    lab.silence()
    user, target = mon("DITTO", "TRANSFORM"), mon("SNORLAX", "TACKLE")
    them = ("wEnemy", "wPlayer")[side]
    lab.setup(*(([user], [target]) if side == PLAYER else ([target], [user])),
              **({f"{them}SubStatus4": bit("SUBSTATUS_SUBSTITUTE"), f"{them}SubstituteHP": 40} if sub else {}))
    lab.run("BattleCommand_Transform", turn=side, limit=200000)
    transformed = lab.game.read_raw(("wPlayerSubStatus5", "wEnemySubStatus5")[side])[0] & bit("SUBSTATUS_TRANSFORMED")
    assert bool(transformed) == (not sub)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("unburden, stage", [(True, 9), (False, 7)])
def test_unburden_doubles_speed(lab, side, unburden, stage):
    """D9 (docs/battle_audit.md): an Unburden mon that loses its held item gets +2 Speed stages (doubled, as Agility)."""
    lab.silence()
    if unburden:
        lab.ability("UnburdenPokemon", "MILOTIC")
    who, other = mon("MILOTIC", "TACKLE", item="LEFTOVERS"), mon("SNORLAX", "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wNeutralizingGas=0)
    lab.run("UnburdenRecordSide", turn=side)
    lab.game.write_raw(("wBattleMonItem", "wEnemyMonItem")[side], b"\0")
    lab.run("CheckUnburdenSide", turn=side, a=side, limit=100000)  # (a = the side)
    assert stat_levels(lab, ("Player", "Enemy")[side])[2] == stage


@pytest.mark.parametrize("rain, pointer, fled", [(True, "wBattleMonSpeed", True), (False, "wBattleMonSpeed", False),
                                                 (True, "wPartyMon1Speed", False)])
def test_fleeing_uses_the_battle_speeds(lab, rain, pointer, fled):
    """D10 (docs/battle_audit.md): running from a wild mon compares the Speeds as the turn order has them (here Swift
    Swim's doubling in the rain: 120 x2 outruns 200); the lead's plain Speed (no mon out: wPartyMon1Speed) stays
    plain. The roll is made to fail (BattleRandom $ff), so only outrunning it escapes."""
    from battle_lab import battle_const
    lab.silence()
    lab.ability("SwiftSwimPokemon", "MILOTIC")
    lab.setup([mon("MILOTIC", "TACKLE")], [mon("SNORLAX", "TACKLE")], wNumFleeAttempts=0, wNeutralizingGas=0,
              wBattleWeather=battle_const("WEATHER_RAIN") if rain else 0)
    for name in ("wBattleMonSpeed", "wPartyMon1Speed"):
        lab.game.write_raw(name, (120).to_bytes(2, "big"))
    lab.game.write_raw("wEnemyMonSpeed", (200).to_bytes(2, "big"))
    lab.patch("BattleRandom", bytes((0x3E, 0xFF, 0xC9)))
    hl = lab.game.symbol(pointer)[1]
    lab.run("TryWildFleeBattle", hl=hl, de=lab.game.symbol("wEnemyMonSpeed")[1], limit=200000)
    assert lab.carry() == fled


# Accuracy abilities (accuracy_abilities/*.asm; _BattleCommand_CheckHit)
SUREFIRE = [  # list, its move ('whose <move> never misses'), a status move (sleep) or not
    ("TrueHornPokemon", "MEGAHORN", False), ("TrueHornPokemon", "HORN_ATTACK", False),
    ("StormboundPokemon", "THUNDER", False),
    ("TrueFlamePokemon", "FIRE_BLAST", False), ("FrostLockPokemon", "BLIZZARD", False),
    ("HydroAimPokemon", "HYDRO_PUMP", False), ("IronWillPokemon", "METEOR_MASH", False),
    ("IronWillPokemon", "IRON_HEAD", False),
    # Drowsy Aura: all its sleep moves (EFFECT_SLEEP)
    ("DrowsyAuraPokemon", "HYPNOSIS", True), ("DrowsyAuraPokemon", "SING", True),
    ("DrowsyAuraPokemon", "SLEEP_POWDER", True), ("DrowsyAuraPokemon", "DARK_VOID", True),
]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, move, sleeps", SUREFIRE, ids=[c[1] for c in SUREFIRE])
@pytest.mark.parametrize("holder", ["listed", "not listed", "other move", "suppressed"])
def test_surefire_abilities(lab, side, label, move, sleeps, holder):
    """Each '<move> never misses' ability (Machamp against Snorlax at +6 evasion, the worst roll): its move lands;
    without it, or another of the holder's moves (Tackle), or under Neutralizing Gas, they miss."""
    lab.silence()
    if holder != "not listed":
        lab.ability(label, "MACHAMP")
    fields = EVASIVE if side == PLAYER else mirror(EVASIVE)
    if holder == "suppressed":
        fields = {**fields, "wNeutralizingGas": suppressed(side)}
    used = "TACKLE" if holder == "other move" else move
    dealt, _ = hit_can_miss(lab, mon("MACHAMP", used), mon("SNORLAX"), side, 0xFF, **fields)
    lands = holder == "listed"
    if sleeps and used == move:
        status = lab.game.read_raw(("wEnemyMonStatus", "wBattleMonStatus")[side])[0]
        assert bool(status & 7) == lands  # SLP_MASK
    else:
        assert (dealt > 0) == lands


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, fields, roll, plain, keen", [
    ("85%, roll 230", {}, 230, False, True),             # 216 -> 255 (capped: a sure hit)
    ("85%, roll 255", {}, 255, False, True),
    ("+6 evasion, roll 80", EVASIVE, 80, False, True),   # 216/3 = 72 -> 93
    ("+6 evasion, roll 100", EVASIVE, 100, False, False),
])
def test_keen_eye(lab, side, case, fields, roll, plain, keen):
    """Keen Eye (keen_eye_mons.asm): 'all of their moves have 1.3x accuracy (after the accuracy and evasion stages;
    capped at 100%)': Mega Punch (85%) from Machamp; not under Neutralizing Gas."""
    lab.silence()
    fields = fields if side == PLAYER else mirror(fields)
    hits = lambda **more: hit_can_miss(lab, mon("MACHAMP", "MEGA_PUNCH"), mon("SNORLAX"), side, roll, no_variation=True, **fields, **more)[0] > 0
    assert hits() == plain
    lab.ability("KeenEyePokemon", "MACHAMP")
    assert hits() == keen
    assert hits(wNeutralizingGas=suppressed(side)) == plain


# Critical-hit abilities (critical_hit_abilities/*.asm; _BattleCommand_Critical). Rolls: $28 crits at +1 only
# (40 % 24 = 16; 40 & 7 = 0), $a9 below +3 never (169 % 24 = 1; 169 & 7 = 1; bit 7 set).

def crit_roll(lab, attacker, defender, side, roll, **fields):
    """The attacker's move with every roll = roll (X Accuracy, no damage variation): 1 if it was a critical hit
    (CriticialHitLoaded ran: wCriticalHit is cleared by the turn's end)."""
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    lab.setup(*teams, **{**fields, ("wCurPlayerMove", "wCurEnemyMove")[side]: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.patch("BattleCommand_DamageVariation", b"\xc9")
    substatus4 = ("wPlayerSubStatus4", "wEnemySubStatus4")[side]
    lab.game.write_raw(substatus4, bytes([lab.game.read_raw(substatus4)[0] | bit("SUBSTATUS_X_ACCURACY")]))
    crits = []
    gb, at = lab.game.gb, lab.game.symbol("CriticialHitLoaded")
    gb.hook_register(*at, lambda _: crits.append(1), None)
    try:
        lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    finally:
        gb.hook_deregister(*at)
    return int(bool(crits))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, roll, crit", [("listed", 0x28, 1), ("listed", 0xA9, 0), ("not listed", 0x28, 0),
                                              ("suppressed", 0x28, 0)])
def test_super_luck(lab, side, case, roll, crit):
    """Super Luck: 'an innate +1 critical hit stage' (1/8); not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("SuperLuckPokemon", "MACHAMP")
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    assert crit_roll(lab, mon("MACHAMP", "TACKLE"), mon("SNORLAX"), side, roll, **fields) == crit


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, move", [("SlashCritsPokemon", "SLASH"), ("LeafBladeCritsPokemon", "LEAF_BLADE")])
@pytest.mark.parametrize("case, crit", [("listed", 1), ("not listed", 0), ("other move", 0), ("Crit Guard", 0),
                                        ("suppressed", 0)])
def test_always_crit_abilities(lab, side, label, move, case, crit):
    """Slash Crits / Leaf Blade Crits: 'whose <move> always lands a critical hit' (the never-crit roll); not their
    other moves, not into Crit Guard, not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability(label, "MACHAMP")
    if case == "Crit Guard":
        lab.ability("CritGuardPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    used = "TACKLE" if case == "other move" else move
    assert crit_roll(lab, mon("MACHAMP", used), mon("SNORLAX"), side, 0xA9, **fields) == crit


# Defensive abilities (defensive_abilities/*.asm), both sides

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, attacker, move, immune", [
    ("FlameWardPokemon", "CHARIZARD", "FLAMETHROWER", True), ("FlameWardPokemon", "BLASTOISE", "SURF", False),
    ("WaterproofPokemon", "BLASTOISE", "SURF", True), ("WaterproofPokemon", "CHARIZARD", "FLAMETHROWER", False),
    ("ImmunityPokemon", "GENGAR", "SLUDGE_BOMB", True), ("ImmunityPokemon", "BLASTOISE", "SURF", False)])
@pytest.mark.parametrize("case", ["listed", "not listed", "suppressed"])
def test_type_immunity_abilities(lab, side, label, attacker, move, immune, case):
    """Flame Ward / Waterproof / Immunity: 'unaffected by fire / water / poison attacks' (no damage); other types
    hit; not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability(label, "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    dealt = hit(lab, mon(attacker, move), mon("SNORLAX"), side, HIGHEST_ROLL, 0, **fields)
    assert (dealt == 0) == (immune and case == "listed")


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move, contact", [("TACKLE", True), ("EARTHQUAKE", False)])
@pytest.mark.parametrize("case", ["listed", "not listed", "suppressed"])
def test_rough_skin(lab, side, move, contact, case):
    """Rough Skin: 'hurt the foe that hits them with a contact move'; 1/8 of its max HP; not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("RoughSkinPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    dealt, lost = hit_can_miss(lab, mon("MACHAMP", move), mon("SNORLAX"), side, 0, no_variation=True, **fields)
    max_hp = lab.word(("wBattleMonMaxHP", "wEnemyMonMaxHP")[side])
    assert dealt > 0
    assert lost == (max_hp // 8 if contact and case == "listed" else 0)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("hp, case, left", [(10, "listed", 1), (9, "listed", 0), (10, "not listed", 0),
                                            (10, "suppressed", 0)])
def test_sturdy(lab, side, hp, case, left):
    """Sturdy: 'when at full HP, survives one hit with at least 1 HP' (10 max HP, a far bigger hit); not below full
    HP, not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("SturdyPokemon", "SNORLAX")
    them = ("wEnemyMon", "wBattleMon")[side]
    fields = {f"{them}HP": hp.to_bytes(2, "big"), f"{them}MaxHP": (10).to_bytes(2, "big")}
    if case == "suppressed":
        fields["wNeutralizingGas"] = suppressed(1 - side)
    hit(lab, mon("MACHAMP", "CLOSE_COMBAT"), mon("SNORLAX"), side, HIGHEST_ROLL, 0, **fields)
    assert lab.word(("wEnemyMonHP", "wBattleMonHP")[side]) == left


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, flinched", [("listed", False), ("not listed", True), ("suppressed", True)])
def test_unshaken(lab, side, case, flinched):
    """Unshaken: 'can't be flinched' (Headbutt's 30%, the best roll, before the target moves); not under
    Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("UnshakenPokemon", "SNORLAX")
    fields = {"wEnemyGoesFirst": 1 if side == ENEMY else 0}
    if case == "suppressed":
        fields["wNeutralizingGas"] = suppressed(1 - side)
    dealt, _ = hit_can_miss(lab, mon("MACHAMP", "HEADBUTT"), mon("SNORLAX"), side, 0, no_variation=True, **fields)
    assert dealt > 0
    target = ("wEnemySubStatus3", "wPlayerSubStatus3")[side]
    assert bool(lab.game.read_raw(target)[0] & bit("SUBSTATUS_FLINCHED")) == flinched


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["KNOCK_OFF", "COVET", "TRICK"])
@pytest.mark.parametrize("case, kept", [("listed", True), ("not listed", False), ("suppressed", False)])
def test_sticky_hold(lab, side, move, case, kept):
    """Sticky Hold: 'held item can't be taken by the foe's moves' (Knock Off, Covet (EFFECT_THIEF), Trick); not under Neutralizing
    Gas."""
    from battle_lab import item_id
    lab.silence()
    if case != "not listed":
        lab.ability("StickyHoldPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    held = "CHOICE_BAND" if move == "TRICK" else None
    hit_can_miss(lab, mon("MACHAMP", move, item=held), mon("SNORLAX", item="LEFTOVERS"), side, 1, no_variation=True,
                 **fields)
    item = lab.game.read_raw(("wEnemyMonItem", "wBattleMonItem")[side])[0]
    assert (item == item_id("LEFTOVERS")) == kept


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["THUNDER_WAVE", "TOXIC", "WILL_O_WISP", "HYPNOSIS", "BODY_SLAM"])
@pytest.mark.parametrize("case, statused", [("listed", False), ("not listed", True), ("suppressed", True)])
def test_serenity(lab, side, move, case, statused):
    """Serenity: 'immune to all status problems' (status moves, and a hit's added effect: Body Slam's paralysis);
    not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("SerenityPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    hit_can_miss(lab, mon("GENGAR", move), mon("SNORLAX"), side, 1, no_variation=True, **fields)
    assert bool(lab.game.read_raw(("wEnemyMonStatus", "wBattleMonStatus")[side])[0]) == statused


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["STUN_SPORE", "SLEEP_POWDER", "SPORE"])
@pytest.mark.parametrize("case, statused", [("listed", False), ("not listed", True), ("suppressed", True)])
def test_overcoat_stops_powder_moves(lab, side, move, case, statused):
    """Overcoat: 'immune to powder moves'; not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("OvercoatPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    hit_can_miss(lab, mon("VENUSAUR", move), mon("SNORLAX"), side, 1, no_variation=True, **fields)
    assert bool(lab.game.read_raw(("wEnemyMonStatus", "wBattleMonStatus")[side])[0]) == statused



# Entry abilities against their descriptions (entry_abilities/*.asm; SpikesDamage sends the mon in), both sides.
# sides: (us, them) = ("Player", "Enemy") or the other way; a case: (list, the field set up as for the player's mon
# coming in, check(lab, us, them) -> did it happen)

def _screens(lab, who):
    return lab.game.read_raw(f"w{who}Screens")[0]


def _levels(lab, who):
    return stat_levels(lab, who)


def _substatus(lab, who, n):
    return lab.game.read_raw(f"w{who}SubStatus{n}")[0]


def _item(lab, who):
    return lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[who == "Enemy"])[0]


ENTRY_CASES = {
    "BattleDrive": ({}, lambda lab, us, them: _levels(lab, us)[0] == 8),
    "FadeIn": ({}, lambda lab, us, them: _levels(lab, us)[6] == 8),
    "InfernalHowl": ({}, lambda lab, us, them: _levels(lab, them)[3] == 6),
    "StiflingAura": ({}, lambda lab, us, them: _levels(lab, them)[2] == 6),
    "Caltropper": ({}, lambda lab, us, them: bool(_screens(lab, them) & bit("SCREENS_SPIKES"))),
    "RockSnare": ({}, lambda lab, us, them: bool(_screens(lab, them) & bit("SCREENS_STEALTH_ROCK"))),
    "SilkSnare": ({}, lambda lab, us, them: bool(_screens(lab, them) & bit("SCREENS_STICKY_WEB"))),
    "VenomField": ({}, lambda lab, us, them: bool(_screens(lab, them) & bit("SCREENS_TOXIC_SPIKES"))),
    "ChronoShift": ({}, lambda lab, us, them: lab.game.read_raw("wTrickRoomCount")[0] > 0),
    "Sanctuary": ({}, lambda lab, us, them: bool(_screens(lab, us) & bit("SCREENS_SAFEGUARD"))),
    "Provocateur": ({}, lambda lab, us, them: lab.game.read_raw(f"w{them}TauntCount")[0] > 0),
    "TrueSight": ({}, lambda lab, us, them: bool(_substatus(lab, them, 1) & bit("SUBSTATUS_IDENTIFIED"))),
    "Siegebreaker": ({"wEnemyScreens": bit("SCREENS_REFLECT") | bit("SCREENS_LIGHT_SCREEN"), "wEnemyReflectCount": 5,
                      "wEnemyLightScreenCount": 5},
                     lambda lab, us, them: not _screens(lab, them) & (bit("SCREENS_REFLECT") | bit("SCREENS_LIGHT_SCREEN"))),
    "CleanSweep": ({"wEnemyScreens": bit("SCREENS_SPIKES") | bit("SCREENS_REFLECT"), "wEnemyReflectCount": 5},
                   lambda lab, us, them: _screens(lab, them) & (bit("SCREENS_SPIKES") | bit("SCREENS_REFLECT")) == 0),
    "FogOfWar": ({"wEnemyStatLevels": bytes([9, 9, 9, 7, 7, 7, 7])},
                 lambda lab, us, them: _levels(lab, them)[:3] == [7, 7, 7]),
    "Disarm": ({}, lambda lab, us, them: _item(lab, them) == 0),
    "Imposter": ({}, lambda lab, us, them: bool(_substatus(lab, us, 5) & bit("SUBSTATUS_TRANSFORMED"))),
    "SpinGuard": ({"wPlayerScreens": bit("SCREENS_SPIKES") | bit("SCREENS_STEALTH_ROCK")},
                  lambda lab, us, them: _screens(lab, us) & (bit("SCREENS_SPIKES") | bit("SCREENS_STEALTH_ROCK")) == 0),
}


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("ability", ENTRY_CASES)
@pytest.mark.parametrize("foe, works", [("MACHAMP", True), ("GENGAR", False)])
def test_entry_abilities_do_what_they_say(lab, side, ability, foe, works):
    """Each entry ability (its list's description) as its mon comes in; against a Neutralizing Gas foe (Gengar)
    nothing happens. The foe holds Leftovers (for Disarm)."""
    lab.silence()
    lab.ability(f"{ability}Pokemon", "MILOTIC")
    lab.ability("NeutralizingGasPokemon", "GENGAR")
    fields, check = ENTRY_CASES[ability]
    us, them = ("Player", "Enemy") if side == PLAYER else ("Enemy", "Player")
    who, other = mon("MILOTIC", "TACKLE"), mon(foe, "TACKLE", item="LEFTOVERS")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=0, wTrickRoomCount=0,
              **(fields if side == PLAYER else mirror(fields)))
    lab.run("SpikesDamage", turn=side, limit=60000)
    assert bool(check(lab, us, them)) == works



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, foe, foe_dvs, loved", [
    ("opposite genders", "SNORLAX", 0x00, True), ("same gender", "SNORLAX", 0xFF, False),
    ("genderless foe", "STARMIE", 0xFF, False), ("Oblivious foe", "SNORLAX", 0x00, False)])
def test_allure(lab, side, case, foe, foe_dvs, loved):
    """Allure (allure_mons.asm): 'uses attract's effect on turn 1': a foe of the opposite gender is infatuated as the
    mon comes in (genders from the DVs: Snorlax with DVs $ff male, $00 female); not the same gender, a genderless
    foe, nor an Oblivious one."""
    lab.silence()
    lab.ability("AllurePokemon", "SNORLAX")
    if case == "Oblivious foe":
        lab.ability("ObliviousPokemon", "SNORLAX")  # (both mons are Snorlax: the foe's Oblivious is what counts)
    ours, theirs = 0xFF, foe_dvs
    player_dvs, enemy_dvs = (ours, theirs) if side == PLAYER else (theirs, ours)
    who, other = mon("SNORLAX", "TACKLE"), mon(foe, "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=0, wPartyMon1DVs=bytes([player_dvs] * 2),
              wBattleMonDVs=bytes([player_dvs] * 2), wEnemyMonDVs=bytes([enemy_dvs] * 2))
    lab.run("SpikesDamage", turn=side, limit=60000)
    them = ("Enemy", "Player")[side]
    assert bool(lab.game.read_raw(f"w{them}SubStatus1")[0] & bit("SUBSTATUS_IN_LOVE")) == loved


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("roll", [0x00, 0x55, 0xAA, 0xFF])
def test_chaotic_boost(lab, side, roll):
    """Chaotic Boost (chaotic_boost_mons.asm): 'a random stat boost on turn 1': some stage of its own rises as it
    comes in, whatever the roll; none of the foe's change."""
    lab.silence()
    lab.ability("ChaoticBoostPokemon", "MILOTIC")
    who, other = mon("MILOTIC", "TACKLE"), mon("MACHAMP", "TACKLE")
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), wBattleHasJustStarted=0,
              wEntryAbilitiesPending=0, wNeutralizingGas=0)
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.patch("Random", bytes((0x3E, roll, 0xC9)))
    lab.run("SpikesDamage", turn=side, limit=60000)
    us, them = ("Player", "Enemy")[::1 if side == PLAYER else -1]
    mine = stat_levels(lab, us)
    assert sum(mine) > 7 * 7 and all(level >= 7 for level in mine), mine
    assert stat_levels(lab, them) == [7] * 7



# Knock-out abilities (knock_out_abilities/*.asm): 'when knocks out or a foe faints in front of it'. KOBoost runs as
# the foe's faint is shown (FaintEnemyPokemon / FaintYourPokemon), whichever side's turn it was: its own hit, or the
# foe fainting on its own turn (recoil, poison...).

KO_BOOSTS = {"MoxiePokemon": 0, "FlashStepPokemon": 2, "IgnisPokemon": 3}


def faint_foe(lab, side, turn, **fields):
    """The foe of side's mon (MILOTIC) faints with hBattleTurn = turn."""
    who, other = mon("MILOTIC", "TACKLE"), mon("MACHAMP", "TACKLE")
    foe = ("wEnemyMonHP", "wBattleMonHP")[side]
    lab.setup(*(([who], [other]) if side == PLAYER else ([other], [who])), **{foe: bytes(2), **fields})
    lab.run(("FaintEnemyPokemon", "FaintYourPokemon")[side], turn=turn, limit=200000)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("whose_turn", ["its own", "the foe's"])
@pytest.mark.parametrize("label", KO_BOOSTS)
@pytest.mark.parametrize("level, raised", [(7, True), (9, True), (10, False)])
def test_ko_stat_boosts(lab, side, whose_turn, label, level, raised):
    """Moxie / Flash Step / Ignis: +1 Attack / Speed / Sp. Atk when the foe faints in front of it, up to +3."""
    lab.silence()
    lab.ability(label, "MILOTIC")
    us = ("Player", "Enemy")[side]
    levels = [7] * 7
    levels[KO_BOOSTS[label]] = level
    turn = side if whose_turn == "its own" else 1 - side
    faint_foe(lab, side, turn, **{f"w{us}StatLevels": bytes(levels)})
    assert stat_levels(lab, us)[KO_BOOSTS[label]] == level + raised


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("whose_turn", ["its own", "the foe's"])
def test_life_drain_and_renewal_on_a_ko(lab, side, whose_turn):
    """Life Drain: 'recover HP by 1/8 of its max hp'; Renewal: 'recovers from status problems' (as the foe faints)."""
    lab.silence()
    lab.ability("LifeDrainPokemon", "MILOTIC")
    us = ("wBattleMon", "wEnemyMon")[side]
    turn = side if whose_turn == "its own" else 1 - side
    faint_foe(lab, side, turn, **{f"{us}HP": (10).to_bytes(2, "big")})
    assert lab.word(f"{us}HP") == 10 + lab.word(f"{us}MaxHP") // 8
    lab.unpatch()
    lab.silence()
    lab.ability("RenewalPokemon", "MILOTIC")
    faint_foe(lab, side, turn, **{f"{us}Status": bytes([1 << 3])})  # poisoned
    assert lab.game.read_raw(f"{us}Status")[0] == 0



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, knocked_out, hurt", [("listed", True, True), ("listed", False, False),
                                                     ("not listed", True, False), ("suppressed", True, False)])
def test_aftermath(lab, side, case, knocked_out, hurt):
    """Aftermath: 'hurt the foe that knocks them out with a move' (1/4 of its max HP, aftermath.asm); not a hit
    that doesn't knock it out; not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("AftermathPokemon", "SNORLAX")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    if knocked_out:
        fields[("wEnemyMonHP", "wBattleMonHP")[side]] = (1).to_bytes(2, "big")
    dealt, lost = hit_can_miss(lab, mon("MACHAMP", "TACKLE"), mon("SNORLAX"), side, 0, no_variation=True, **fields)
    assert dealt > 0
    assert lost == (lab.word(("wBattleMonMaxHP", "wEnemyMonMaxHP")[side]) // 4 if hurt else 0)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move, case, paid", [("TACKLE", "listed", 2), ("TACKLE", "not listed", 1),
                                              ("TACKLE", "suppressed", 1), ("SWORDS_DANCE", "listed", 1)])
def test_pressure(lab, side, move, case, paid):
    """Pressure: 'moves used on them lose one more PP' (not a move on the user itself: Swords Dance); not under
    Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("PressurePokemon", "SNORLAX")
    attacker, defender = mon("MACHAMP", move), mon("SNORLAX", "TACKLE")
    fields = {"wNeutralizingGas": suppressed(1 - side)} if case == "suppressed" else {}
    lab.setup(*(([attacker], [defender]) if side == PLAYER else ([defender], [attacker])),
              **{**fields, ("wCurPlayerMove", "wCurEnemyMove")[side]: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, 0, 0xC9)))
    lab.patch("BattleCommand_DamageVariation", b"\xc9")
    pp = ("wBattleMonPP", "wEnemyMonPP")[side]
    before = lab.game.read_raw(pp)[0] & 0x3F
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    assert before - (lab.game.read_raw(pp)[0] & 0x3F) == paid


def staged_hit(lab, attacker, defender, side, owner, stat, **fields):
    """HP the defender loses to the attacker's first move (no miss, crit or variation) with owner's ("attacker" or
    "target") stat (0 Attack, 1 Defense) at +6: the stage and the stage-applied stat (4x, up to 999)."""
    teams = ([attacker], [defender]) if side == PLAYER else ([defender], [attacker])
    foe, name = ("wEnemyMon", "wCurPlayerMove") if side == PLAYER else ("wBattleMon", "wCurEnemyMove")
    lab.setup(*teams, **{**fields, name: attacker.moves[0]})
    lab.patch("BattleRandom", bytes((0x3E, HIGHEST_ROLL, 0xC9)))
    at = lab.game.symbol("wCriticalHit")[1]
    lab.patch("_BattleCommand_Critical", bytes((0x3E, 0, 0xEA, at & 0xFF, at >> 8, 0xC9)))
    owner_side = side if owner == "attacker" else 1 - side
    who, mon_ = (("Player", "wBattleMon"), ("Enemy", "wEnemyMon"))[owner_side]
    levels = bytearray([7] * 7)
    levels[stat] = 13
    lab.game.write_raw(f"w{who}StatLevels", bytes(levels))
    plain = lab.game.read_raw(f"w{who}{('Attack', 'Defense')[stat]}", 2)
    lab.game.write_raw(f"{mon_}{('Attack', 'Defense')[stat]}", min(999, 4 * int.from_bytes(plain, "big")).to_bytes(2, "big"))
    substatus4 = ("wPlayerSubStatus4", "wEnemySubStatus4")[side]
    lab.game.write_raw(substatus4, bytes([lab.game.read_raw(substatus4)[0] | bit("SUBSTATUS_X_ACCURACY")]))
    before = lab.word(f"{foe}HP")
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    return before - lab.word(f"{foe}HP")


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("holder", ["target", "attacker"])
@pytest.mark.parametrize("case", ["listed", "not listed", "suppressed"])
def test_unaware(lab, side, holder, case):
    """Unaware: 'ignore the other Pokemon's stat stages when attacking or being attacked': the attacker's +6 Attack
    (an Unaware target) or the target's +6 Defense (an Unaware attacker) changes nothing; not under Neutralizing
    Gas."""
    lab.silence()
    attacker, defender = mon("MACHAMP", "TACKLE"), mon("SNORLAX", "TACKLE")
    base = side_hit(lab, attacker, defender, side)
    if case != "not listed":
        lab.ability("UnawarePokemon", "SNORLAX" if holder == "target" else "MACHAMP")
    holder_side = 1 - side if holder == "target" else side
    gas = {"wNeutralizingGas": suppressed(holder_side)} if case == "suppressed" else {}
    # the other mon's stage: the attacker's Attack against an Unaware target, the target's Defense for an Unaware one
    got = staged_hit(lab, attacker, defender, side, "attacker" if holder == "target" else "target",
                     0 if holder == "target" else 1, **gas)
    assert (got == base) == (case == "listed"), (base, got)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, rampage", [("listed", False), ("not listed", True), ("suppressed", True)])
def test_feral_mind(lab, side, case, rampage):
    """Feral Mind: 'can freely use rampage moves' (Outrage doesn't lock it in); not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("FeralMindPokemon", "DRAGONITE")
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    dealt, _ = hit_can_miss(lab, mon("DRAGONITE", "OUTRAGE"), mon("SNORLAX"), side, 0, no_variation=True, **fields)
    assert dealt > 0
    own = ("wPlayerSubStatus3", "wEnemySubStatus3")[side]
    assert bool(lab.game.read_raw(own)[0] & bit("SUBSTATUS_RAMPAGE")) == rampage


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, attacker, move, other", [("KindlePokemon", "CHARIZARD", "FLAMETHROWER", "FIRE_BLAST"),
                                                          ("SureShockPokemon", "RAICHU", "THUNDERBOLT", "THUNDERPUNCH")])
@pytest.mark.parametrize("case, statused", [("listed", True), ("not listed", False), ("other move", False),
                                            ("suppressed", False)])
def test_sure_status_abilities(lab, side, label, attacker, move, other, case, statused):
    """Kindle / Sure Shock: '100% burn with flamethrower' / '100% paralysis with thunderbolt' (a roll that misses
    the 10% chance); not their other moves, not under Neutralizing Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability(label, attacker)
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    used = other if case == "other move" else move
    dealt, _ = hit_can_miss(lab, mon(attacker, used), mon("SNORLAX"), side, 0x80, no_variation=True, **fields)
    assert dealt > 0
    assert bool(lab.game.read_raw(("wEnemyMonStatus", "wBattleMonStatus")[side])[0]) == statused


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, sun, roll, regrown", [
    ("listed", False, 0x10, True), ("listed", False, 0xF0, False), ("listed", True, 0xF0, True),
    ("not listed", True, 0x10, False), ("suppressed", True, 0x10, False)])
def test_harvest(lab, side, case, sun, roll, regrown):
    """Harvest: 'may regrow the Berry they used at the end of each turn' (50%, always in the sun); not under
    Neutralizing Gas."""
    from battle_lab import battle_const, item_id
    lab.silence()
    if case != "not listed":
        lab.ability("HarvestPokemon", "EXEGGUTOR")
    teams = ([mon("EXEGGUTOR", "TACKLE")], [mon("SNORLAX", "TACKLE")])
    fields = {"wBattleWeather": battle_const("WEATHER_SUN"), "wWeatherCount": 5} if sun else {}
    if case == "suppressed":
        fields["wNeutralizingGas"] = suppressed(side)
    berries = [0, 0]
    berries[side] = item_id("GOLD_BERRY")
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wHarvestBerries=bytes(berries), **fields)
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("TurnEndAbilities", limit=60000)
    held = lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[side])[0]
    assert (held == item_id("GOLD_BERRY")) == regrown



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, moves_last", [("listed", True), ("listed, +2 Speed", True), ("not listed", False),
                                              ("suppressed", False)])
def test_stall(lab, side, case, moves_last):
    """Stall: 'Speed is 0 in battle' (ApplyStatusEffectOnStats, as the mon's stats are worked out; again after a
    stage change: CalcPlayerStats / CalcEnemyStats): a fast Jolteon moves after a Slowbro; not under Neutralizing
    Gas."""
    lab.silence()
    if case != "not listed":
        lab.ability("StallPokemon", "JOLTEON")
    teams = ([mon("JOLTEON", "TACKLE")], [mon("SLOWBRO", "TACKLE")])
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wBattlePlayerAction=0, wCurPlayerMove="TACKLE",
              wCurEnemyMove="TACKLE", **fields)
    lab.run("ApplyStatusEffectOnPlayerStats")
    lab.run("ApplyStatusEffectOnEnemyStats")
    if case == "listed, +2 Speed":
        us = ("Player", "Enemy")[side]
        lab.game.write_raw(f"w{us}StatLevels", bytes([7, 7, 9, 7, 7, 7, 7]))
        lab.run(f"Calc{us}Stats", turn=side)
    lab.run("DetermineMoveOrder")
    jolteon_first = lab.carry() == (side == PLAYER)
    assert jolteon_first != moves_last


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("weather", ["WEATHER_SANDSTORM"])  # (snow does no damage: HandleWeather)
@pytest.mark.parametrize("case, hurt", [("listed", False), ("not listed", True), ("suppressed", True)])
def test_overcoat_takes_no_weather_damage(lab, side, weather, case, hurt):
    """Overcoat: 'immune to Sandstorm damage' (the foe still takes it); not under Neutralizing Gas."""
    from battle_lab import battle_const
    lab.silence()
    if case != "not listed":
        lab.ability("OvercoatPokemon", "SNORLAX")
    teams = ([mon("SNORLAX", "TACKLE")], [mon("MACHAMP", "TACKLE")])
    fields = {"wNeutralizingGas": suppressed(side)} if case == "suppressed" else {}
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wBattleWeather=battle_const(weather), wWeatherCount=4,
              **fields)
    own, other = ("wBattleMon", "wEnemyMon")[::1 if side == PLAYER else -1]
    before = lab.word(f"{own}HP"), lab.word(f"{other}HP")
    lab.run("HandleWeather", limit=100000)
    assert (lab.word(f"{own}HP") < before[0]) == hurt
    assert lab.word(f"{other}HP") < before[1]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("case, raised", [("snow", True), ("no snow", False), ("suppressed", False),
                                          ("not listed", False)])
def test_snow_cloak(lab, side, case, raised):
    """Snow Cloak: 'the first time they're out in snow, increase evasion by 1 stage' (once: checked again, still
    +1); not under Neutralizing Gas."""
    from battle_lab import battle_const
    lab.silence()
    if case != "not listed":
        lab.ability("SnowCloakPokemon", "SNORLAX")
    teams = ([mon("SNORLAX", "TACKLE")], [mon("MACHAMP", "TACKLE")])
    fields = {} if case == "no snow" else {"wBattleWeather": battle_const("WEATHER_SNOW"), "wWeatherCount": 4}
    if case == "suppressed":
        fields["wNeutralizingGas"] = suppressed(side)
    lab.setup(*(teams if side == PLAYER else teams[::-1]), **fields)
    us, them = ("Player", "Enemy")[::1 if side == PLAYER else -1]
    for _ in range(2):
        lab.run("SnowCloakCheck", limit=100000)
        assert stat_levels(lab, us)[6] == 7 + raised
        assert stat_levels(lab, them)[6] == 7



# Pairs: Mold Breaker (Haxorus) against the empty-list abilities it ignores (mold_breaker.asm: 'ignore the target's
# Levitate, Sturdy, Unaware, Multiscale, Flame Ward, Grounded, Waterproof, Immunity, Thick Fat, Pillow Fort and
# Chrysalis Hide'; Leaf Guard: leaf_guard.asm), both sides: Haxorus's hit is the same with and without them.

@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, move", [("FlameWardPokemon", "FLAMETHROWER"), ("WaterproofPokemon", "SURF"),
                                         ("ImmunityPokemon", "SLUDGE_BOMB"), ("PillowFortPokemon", "TACKLE"),
                                         ("ChrysalisHidePokemon", "SURF")])
def test_mold_breaker_ignores_the_empty_list_abilities(lab, side, label, move):
    lab.silence()
    plain = hit(lab, mon("HAXORUS", move), mon("SNORLAX"), side, HIGHEST_ROLL, 0)
    other = hit(lab, mon("MACHAMP", move), mon("SNORLAX"), side, HIGHEST_ROLL, 0)
    lab.ability(label, "SNORLAX")
    assert plain > 0
    assert hit(lab, mon("HAXORUS", move), mon("SNORLAX"), side, HIGHEST_ROLL, 0) == plain
    assert hit(lab, mon("MACHAMP", move), mon("SNORLAX"), side, HIGHEST_ROLL, 0) < other  # (it works on others)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_mold_breaker_ignores_sturdy(lab, side):
    """A Sturdy mon at full HP (10) still faints to Haxorus's hit."""
    lab.silence()
    lab.ability("SturdyPokemon", "SNORLAX")
    them = ("wEnemyMon", "wBattleMon")[side]
    fields = {f"{them}HP": (10).to_bytes(2, "big"), f"{them}MaxHP": (10).to_bytes(2, "big")}
    hit(lab, mon("HAXORUS", "CLOSE_COMBAT"), mon("SNORLAX"), side, HIGHEST_ROLL, 0, **fields)
    assert lab.word(f"{them}HP") == 0


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
def test_mold_breaker_ignores_unaware(lab, side):
    """Haxorus's +6 Attack counts against an Unaware target."""
    lab.silence()
    boosted = staged_hit(lab, mon("HAXORUS", "TACKLE"), mon("SNORLAX"), side, "attacker", 0)
    other = staged_hit(lab, mon("MACHAMP", "TACKLE"), mon("SNORLAX"), side, "attacker", 0)
    lab.ability("UnawarePokemon", "SNORLAX")
    assert staged_hit(lab, mon("HAXORUS", "TACKLE"), mon("SNORLAX"), side, "attacker", 0) == boosted
    assert staged_hit(lab, mon("MACHAMP", "TACKLE"), mon("SNORLAX"), side, "attacker", 0) < other  # (it works on others)


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["THUNDER_WAVE", "BODY_SLAM"])
@pytest.mark.parametrize("attacker, statused", [("HAXORUS", True), ("MACHAMP", False)])
def test_mold_breaker_ignores_leaf_guard(lab, side, move, attacker, statused):
    """Leaf Guard 'can't be statused while the sun is out', unless the attacker has Mold Breaker (leaf_guard.asm)."""
    from battle_lab import battle_const
    lab.silence()
    lab.ability("LeafGuardPokemon", "SNORLAX")
    sun = {"wBattleWeather": battle_const("WEATHER_SUN"), "wWeatherCount": 4}
    hit_can_miss(lab, mon(attacker, move), mon("SNORLAX"), side, 1, no_variation=True, **sun)
    assert bool(lab.game.read_raw(("wEnemyMonStatus", "wBattleMonStatus")[side])[0]) == statused



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("target_has_it", [True, False])
def test_transform_takes_the_targets_stat_ability(lab, side, target_has_it):
    """Abilities follow the species the engine reads (GetCurrentMon: the copied one, E26): a Ditto that Transforms
    into a Super Luck Snorlax crits at +1 (the roll that crits only at +1); into a plain one it doesn't."""
    from harness import MOVES
    lab.silence()
    if target_has_it:
        lab.ability("SuperLuckPokemon", "SNORLAX")
    teams = ([mon("DITTO", "TRANSFORM")], [mon("SNORLAX", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]))
    g = lab.game
    us = ("Player", "Enemy")[side]
    g.write_raw(f"w{us}SubStatus4", bytes([bit("SUBSTATUS_X_ACCURACY")]))
    g.write(("wCurPlayerMove", "wCurEnemyMove")[side], [MOVES["TRANSFORM"]])
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    assert g.read_raw(f"w{us}SubStatus5")[0] & bit("SUBSTATUS_TRANSFORMED")
    lab.patch("BattleRandom", bytes((0x3E, 0x28, 0xC9)))
    lab.patch("BattleCommand_DamageVariation", b"\xc9")
    g.write(("wCurPlayerMove", "wCurEnemyMove")[side], [MOVES["TACKLE"]])
    crits = []
    gb, at = g.gb, g.symbol("CriticialHitLoaded")
    gb.hook_register(*at, lambda _: crits.append(1), None)
    try:
        lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    finally:
        gb.hook_deregister(*at)
    assert bool(crits) == target_has_it


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("label, stat", [("BattleDrivePokemon", 0), ("FadeInPokemon", 6)])
def test_baton_pass_into_an_entry_stat_ability_stacks(lab, side, label, stat):
    """Baton Pass passes the stages, then the recipient's entry ability raises its stat once more (+2 passed, +1:
    Battle Drive's Attack, Fade In's evasion)."""
    lab.silence()
    for name in ("SetUpBattlePartyMenu", "ForcePickSwitchMonInBattle", "LoadStandardMenuHeader", "CloseWindow",
                 "ClearPalettes", "_LoadBattleFontsHPBar", "GetSGBLayout", "SetDefaultBGPAndOBP", "SendOutMonText",
                 "SendOutPlayerMon", "SlideBattlePicOut", "ShowBattleTextEnemySentOut"):
        lab.patch(name, b"\xc9")
    lab.patch("ShowSetEnemyMonAndSendOutAnimation", bytes([0x3E, 1, 0xE0, lab.game.symbol("hBattleTurn")[1] & 0xFF, 0xC9]))
    lab.ability(label, "MILOTIC")
    us = ("Player", "Enemy")[side]
    team = [mon("PIKACHU", "BATON_PASS"), mon("MILOTIC", "TACKLE")]
    levels = [7] * 7
    levels[stat] = 9
    lab.setup(*((team, [mon("MACHAMP", "TACKLE")]) if side == PLAYER else ([mon("MACHAMP", "TACKLE")], team)),
              wCurPartyMon=1, wBattleHasJustStarted=0, wEntryAbilitiesPending=0, wNeutralizingGas=0,
              **{f"w{us}StatLevels": bytes(levels)})
    lab.run("BattleCommand_BatonPass", turn=side, limit=60000)
    assert lab.game.read_raw(("wCurBattleMon", "wCurOTMon")[side])[0] == 1
    assert stat_levels(lab, us)[stat] == 10



# Rules table (docs/engine_audit.md "Rules"): the rows that had no test

WEATHER_HEAL = [(None, 2), ("WEATHER_SUN", 1.5), ("WEATHER_RAIN", 3), ("WEATHER_SANDSTORM", 3), ("WEATHER_SNOW", 3)]


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["HEALING_LIGHT"])  # (EFFECT_WEATHER_HEAL)
@pytest.mark.parametrize("weather, divisor", WEATHER_HEAL, ids=[w or "clear" for w, _ in WEATHER_HEAL])
def test_weather_based_heals(lab, side, move, weather, divisor):
    """BattleCommand_WeatherBasedHeal (Healing Light): 1/2 of max HP; 2/3 in the sun; 1/3 in rain, sandstorm and snow (N1)."""
    from battle_lab import battle_const
    lab.silence()
    us = ("wBattleMon", "wEnemyMon")[side]
    fields = {f"{us}HP": (1).to_bytes(2, "big")}
    if weather:
        fields.update(wBattleWeather=battle_const(weather), wWeatherCount=4)
    teams = ([mon("VENUSAUR", move)], [mon("SNORLAX", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]),
              **{**fields, ("wCurPlayerMove", "wCurEnemyMove")[side]: teams[0][0].moves[0]})
    lab.run(("DoPlayerTurn", "DoEnemyTurn")[side])
    max_hp = lab.word(f"{us}MaxHP")
    assert abs(lab.word(f"{us}HP") - 1 - max_hp / divisor) <= 1, (max_hp, lab.word(f"{us}HP"))


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("roll, count", [(0x00, 3), (0x01, 4), (0x02, 5), (0x03, 6), (0xFF, 6), (0xFC, 3)])
def test_encore_count(lab, side, roll, count):
    """Encore: a count of 3-6 (BattleRandom & 3, + 3; 'repeat 2-6 times': a turn of it can pass before the foe
    moves)."""
    lab.silence()
    teams = ([mon("CLEFABLE", "ENCORE")], [mon("SNORLAX", "TACKLE")])
    them = ("Enemy", "Player")[side]
    from harness import MOVES
    lab.setup(*(teams if side == PLAYER else teams[::-1]))
    lab.game.write(("wLastEnemyMove", "wLastPlayerMove")[side], [MOVES["TACKLE"]])
    lab.patch("BattleRandom", bytes((0x3E, roll, 0xC9)))
    lab.run("BattleCommand_Encore", turn=side, limit=200000)
    assert lab.game.read_raw(f"w{them}SubStatus5")[0] & bit("SUBSTATUS_ENCORED")
    assert lab.game.read_raw(f"w{them}EncoreCount")[0] == count


@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("move", ["KNOCK_OFF", "COVET"])
@pytest.mark.parametrize("count, locked_after", [(255, False), (3, True)])
def test_losing_the_choice_item_ends_the_lock(lab, side, move, count, locked_after):
    """The Choice lock (Encore's bit with count 255) ends when the item goes: Knock Off, Covet (EFFECT_THIEF); a
    real Encore (count 3) stays."""
    lab.silence()
    them = ("Enemy", "Player")[side]
    fields = {f"w{them}SubStatus5": bit("SUBSTATUS_ENCORED"), f"w{them}EncoreCount": count}
    hit_can_miss(lab, mon("MACHAMP", move), mon("SNORLAX", "TACKLE", item="CHOICE_BAND"), side, 1, no_variation=True,
                 **fields)
    assert lab.game.read_raw(("wEnemyMonItem", "wBattleMonItem")[side])[0] == 0
    assert bool(lab.game.read_raw(f"w{them}SubStatus5")[0] & bit("SUBSTATUS_ENCORED")) == locked_after



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("count", [3, 1])
@pytest.mark.parametrize("move, blocked", [("SWORDS_DANCE", True), ("TACKLE", False), ("SEISMIC_TOSS", False)])
def test_taunt(lab, side, count, move, blocked):
    """Taunt (CheckPlayerTurn / CheckEnemyTurn): its count goes down each time the mon tries to move, before the
    move; while it's up, a power-0 move is blocked; damaging moves, variable-power ones too (power 1: Seismic Toss),
    still go. On its last turn (count 1) it ends first, so the status move goes too."""
    lab.silence()
    us = ("Player", "Enemy")[side]
    dealt, _ = hit_can_miss(lab, mon("MACHAMP", move), mon("SNORLAX"), side, 1, no_variation=True, chosen=True,
                            **{f"w{us}TauntCount": count})
    assert lab.game.read_raw(f"w{us}TauntCount")[0] == count - 1
    if move == "SWORDS_DANCE":
        raised = stat_levels(lab, us)[0] > 7
        assert raised == (count == 1)
    else:
        assert dealt > 0



@pytest.mark.parametrize("side", [PLAYER, ENEMY])
@pytest.mark.parametrize("berry", ["BITTER_BERRY", "MIRACLEBERRY"])
def test_a_confusion_berry_can_be_harvested(lab, side, berry):
    """F75 (docs/battle_audit.md): a Bitter Berry or Miracleberry used up curing confusion (UseConfusionHealingItem)
    is remembered for Harvest (wHarvestBerries: the player's, then the enemy's), as ConsumeHeldItem does for every
    other Berry."""
    from battle_lab import item_id
    lab.silence()
    holder = ("Player", "Enemy")[side]
    teams = ([mon("SNORLAX", "TACKLE", item=berry)], [mon("MACHAMP", "TACKLE")])
    lab.setup(*(teams if side == PLAYER else teams[::-1]), wHarvestBerries=bytes(2),
              **{f"w{holder}SubStatus3": bit("SUBSTATUS_CONFUSED")})
    lab.run("UseConfusionHealingItem", turn=1 - side, limit=200000)
    assert not lab.game.read_raw(f"w{holder}SubStatus3")[0] & bit("SUBSTATUS_CONFUSED")
    assert lab.game.read_raw(("wBattleMonItem", "wEnemyMonItem")[side])[0] == 0
    assert lab.game.read_raw("wHarvestBerries", 2)[side] == item_id(berry)
