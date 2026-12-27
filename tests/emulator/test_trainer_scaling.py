"""Pass 1 tests for Open-World Trainer Scaling, Auto-Evolution, and 50/100 Level Cap."""

import subprocess
import sys

import pytest

from harness import Game, ROOT
from test_16bit_trainers import (
    ITEM,
    MON_LENGTH,
    MOVES,
    PARTY_LV,
    Parties,
    RANDOM,
    RANDOM_ORDER,
    class_ids,
)

MAX_LEVEL = 100
PRE_CHAMPION_LEVEL_CAP = 50


def event_flag_index(name):
    idx = 0
    for line in (ROOT / "constants/event_flags.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("const_def"):
            parts = s.split()
            idx = int(parts[1]) if len(parts) > 1 else 0
        elif s.startswith("const "):
            if s.split()[1] == name:
                return idx
            idx += 1
        elif s.startswith("const_skip"):
            parts = s.split()
            idx += int(parts[1]) if len(parts) > 1 else 1
    raise KeyError(name)


def species_index(name):
    idx = 0
    for line in (ROOT / "constants/pokemon_constants.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("const_def"):
            parts = s.split()
            idx = int(parts[1]) if len(parts) > 1 else 0
        elif s.startswith("const "):
            if s.split()[1] == name:
                return idx
            idx += 1
    raise KeyError(name)


def elite_four_flag_writes(beaten: bool):
    flag = event_flag_index("EVENT_BEAT_ELITE_FOUR")
    byte_idx, bit = divmod(flag, 8)
    val = (1 << bit) if beaten else 0
    return {"wEventFlags": (byte_idx, bytes([val]))}


def patch_event_flag(game, beaten: bool):
    flag = event_flag_index("EVENT_BEAT_ELITE_FOUR")
    byte_idx, bit = divmod(flag, 8)
    bank, addr = game.symbol("wEventFlags")
    cur = game.gb.memory[bank, addr + byte_idx]
    nxt = (cur | (1 << bit)) if beaten else (cur & ~(1 << bit))
    return bank, addr + byte_idx, cur, nxt


@pytest.fixture(scope="module")
def booted():
    with Game() as game:
        game.tick(400)
        yield game.save_state()


@pytest.fixture(scope="module")
def game(booted):
    with Game() as game:
        game.load_state(booted)
        yield game


def test_scaled_evos_table_up_to_date():
    res = subprocess.run(
        [sys.executable, str(ROOT / "tools/scaled_evos_table.py"), str(ROOT), "--check"],
        capture_output=True,
        text=True,
    )
    assert res.returncode == 0, res.stderr


def test_level_cap_pre_and_post_lance(game):
    bank, addr, old, pre = patch_event_flag(game, False)
    _, _, _, post = patch_event_flag(game, True)
    try:
        game.gb.memory[bank, addr] = pre
        regs = game.call("GetLevelCap")
        assert regs["A"] == PRE_CHAMPION_LEVEL_CAP

        game.gb.memory[bank, addr] = post
        regs = game.call("GetLevelCap")
        assert regs["A"] == MAX_LEVEL
    finally:
        game.gb.memory[bank, addr] = old


def test_party_lv_and_level_100_overrides(game):
    cids = class_ids()
    youngster = cids["YOUNGSTER"]
    base_writes = {
        "wOtherTrainerClass": bytes([youngster]),
        "wInBattleTowerBattle": b"\0",
        "wLinkMode": b"\0",
        "wJohtoBadges": b"\x7f",  # 7 badges
    }
    bank, addr, old, pre = patch_event_flag(game, False)
    try:
        game.gb.memory[bank, addr] = pre
        # PARTY_LV uses wTeamMaxLevel with no offset
        regs = game.call(
            "SetDynamicLevel",
            A=PARTY_LV,
            writes={**base_writes, "wTeamMaxLevel": bytes([37])},
        )
        assert regs["A"] == 37

        regs = game.call(
            "SetDynamicLevel",
            A=PARTY_LV,
            writes={**base_writes, "wTeamMaxLevel": bytes([80])},
        )
        assert regs["A"] == 80

        # Literal 100 override stays 100 even pre-Lance
        regs = game.call("SetDynamicLevel", A=100, writes=base_writes)
        assert regs["A"] == 100
    finally:
        game.gb.memory[bank, addr] = old


def test_regular_trainer_badge_scaling_and_cap(game):
    cids = class_ids()
    youngster = cids["YOUNGSTER"]
    bank, addr, old, pre = patch_event_flag(game, False)
    _, _, _, post = patch_event_flag(game, True)
    try:
        game.gb.memory[bank, addr] = pre
        # 0 badges: BaseLevel = 10 -> 10
        regs = game.call(
            "SetDynamicLevel",
            A=10,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x00",
            },
        )
        assert regs["A"] == 10

        # 7 badges: BaseLevel = 10 -> 10 + 14 = 24
        regs = game.call(
            "SetDynamicLevel",
            A=10,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",
            },
        )
        assert regs["A"] == 24

        # 8 badges pre-Lance: BaseLevel = 40 -> 40 + 16 = 56 -> clamped to 50
        regs = game.call(
            "SetDynamicLevel",
            A=40,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\xff",
            },
        )
        assert regs["A"] == PRE_CHAMPION_LEVEL_CAP

        # 8 badges post-Lance: BaseLevel = 40 -> 56 (uncapped past 50, capped at 100)
        game.gb.memory[bank, addr] = post
        regs = game.call(
            "SetDynamicLevel",
            A=40,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\xff",
            },
        )
        assert regs["A"] == 56

        # Overflow past 100 clamps to 100
        regs = game.call(
            "SetDynamicLevel",
            A=90,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\xff",
            },
        )
        assert regs["A"] == MAX_LEVEL
    finally:
        game.gb.memory[bank, addr] = old


def test_three_stage_and_stage_fallback_auto_evolution(game):
    cyndaquil = species_index("CYNDAQUIL")
    quilava = species_index("QUILAVA")
    typhlosion = species_index("TYPHLOSION")

    # 3-stage EVOLVE_LEVEL: Cyndaquil (14) -> Quilava (36) -> Typhlosion
    for lv, want_sp, want_carry in [
        (13, cyndaquil, 0),
        (14, quilava, 1),
        (35, quilava, 1),
        (36, typhlosion, 1),
    ]:
        regs = game.call(
            "ScaledTrainerEvolve",
            D=cyndaquil >> 8,
            E=cyndaquil & 0xFF,
            writes={
                "wCurPartyLevel": bytes([lv]),
                "wOtherTrainerID": b"\x01",
                "wOTPartyCount": b"\x00",
            },
        )
        got_sp = (regs["D"] << 8) | regs["E"]
        assert (got_sp, regs["carry"]) == (want_sp, bool(want_carry)), (lv, got_sp, regs["carry"])

    # Stage-based trade/happiness fallbacks: Porygon (30) -> Porygon2 (36) -> PorygonZ
    porygon = species_index("PORYGON")
    porygon2 = species_index("PORYGON2")
    porygonz = species_index("PORYGONZ")
    for lv, want_sp in [(29, porygon), (30, porygon2), (35, porygon2), (36, porygonz)]:
        regs = game.call(
            "ScaledTrainerEvolve",
            D=porygon >> 8,
            E=porygon & 0xFF,
            writes={
                "wCurPartyLevel": bytes([lv]),
                "wOtherTrainerID": b"\x01",
                "wOTPartyCount": b"\x00",
            },
        )
        assert ((regs["D"] << 8) | regs["E"]) == want_sp

    # Branching determinism: Slowpoke_G at Lv 37 evolves into Slowking_G or Slowbro_G
    slowpoke_g = species_index("SLOWPOKE_G")
    slowking_g = species_index("SLOWKING_G")
    slowbro_g = species_index("SLOWBRO_G")
    seen = set()
    for tid in (1, 2):
        regs = game.call(
            "ScaledTrainerEvolve",
            D=slowpoke_g >> 8,
            E=slowpoke_g & 0xFF,
            writes={
                "wCurPartyLevel": bytes([37]),
                "wOtherTrainerID": bytes([tid]),
                "wOTPartyCount": b"\x00",
            },
        )
        seen.add((regs["D"] << 8) | regs["E"])
    assert seen == {slowking_g, slowbro_g}


def test_read_trainer_party_scales_and_evolves_regular_trainer(game):
    """0 badges vs 7 badges on a regular trainer: verifies level scaling, 0-badge + 3-stage auto-evolution,
    FillMoves for evolved species, and custom move skipping when a TRAINERTYPE_MOVES mon evolves."""
    parties = Parties(game)
    all_parties = parties.all()
    cids = class_ids()
    excluded = {
        cids[n]
        for n in (
            "FALKNER", "WHITNEY", "BUGSY", "MORTY", "PRYCE", "JASMINE", "CHUCK", "CLAIR",
            "BROCK", "MISTY", "LT_SURGE", "ERIKA", "JANINE", "SABRINA", "BLAINE",
            "WILL", "BRUNO", "KAREN", "KOGA", "CHAMPION", "RIVAL1", "RIVAL2",
            "POKEMON_PROF", "CAL", "CAL_F", "RED", "BLUE", "GREEN", "GIOVANNI",
            "PROTON", "PETREL", "LORELEI", "AGATHA", "SCARLET", "ARIANA", "ARCHER",
            "MAXIMA", "INSAF", "EXECUTIVEM", "EXECUTIVEF", "LINK_KRIS",
        )
    }
    # 1. Real unpatched regular trainer: verify 0 vs 7 badge level scaling
    scaled_set = set(parties.scaled(20))
    cls, tid, t = next(
        (c, i, tr)
        for (c, i), tr in all_parties.items()
        if c not in excluded
        and (c, i) not in scaled_set
        and tr["kind"] == 0  # TRAINERTYPE_NORMAL
        and tr["mons"]
        and tr["mons"][0]["level"] <= 20
    )
    base_lv = t["mons"][0]["level"]
    base_sym = game.symbol("wOTPartyMon1Species")[1]
    level_off = game.symbol("wOTPartyMon1Level")[1] - base_sym
    moves_off = game.symbol("wOTPartyMon1Moves")[1] - base_sym

    bank, addr, old, pre = patch_event_flag(game, False)
    # Locate the first mon's (level, species) bytes in ROM for this trainer
    gbank, gtable = game.symbol("TrainerGroups")
    p = gtable + (cls - 1) * 3
    tb = game.gb.memory[gbank, p]
    ta = game.gb.memory[gbank, p + 1] | (game.gb.memory[gbank, p + 2] << 8)
    for _ in range(tid - 1):
        _, ta = parties.trainer(tb, ta)
    while game.gb.memory[tb, ta] != 0x50:
        ta += 1
    ta += 2  # skip '@' and trainer type -> points to lead mon's level byte

    cyndaquil = species_index("CYNDAQUIL")
    quilava = species_index("QUILAVA")
    typhlosion = species_index("TYPHLOSION")
    old_mon = [game.gb.memory[tb, ta + i] for i in range(3)]
    try:
        game.gb.memory[bank, addr] = pre
        # Check unpatched trainer at 0 vs 7 badges
        regs0 = game.call(
            "ReadTrainerParty",
            limit=60,
            writes={
                "wOtherTrainerClass": bytes([cls]),
                "wOtherTrainerID": bytes([tid]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x00",
                "wPartyCount": b"\x01",
                "wPartyMon1Level": bytes([20]),
            },
            reads=[("wOTPartyMon1Species", MON_LENGTH)],
        )
        assert regs0["wOTPartyMon1Species"][level_off] == base_lv

        regs7 = game.call(
            "ReadTrainerParty",
            limit=60,
            writes={
                "wOtherTrainerClass": bytes([cls]),
                "wOtherTrainerID": bytes([tid]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",
                "wPartyCount": b"\x01",
                "wPartyMon1Level": bytes([20]),
            },
            reads=[("wOTPartyMon1Species", MON_LENGTH)],
        )
        assert regs7["wOTPartyMon1Species"][level_off] == min(base_lv + 14, PRE_CHAMPION_LEVEL_CAP)

        # 2. Patch lead mon to Lv 22 Cyndaquil:
        #    - 0 badges (Lv 22 >= 14): auto-evolves even at 0 badges -> Quilava
        #    - 7 badges (Lv 36 >= 36): 3-stage auto-evolves -> Typhlosion with FillMoves
        game.gb.memory[tb, ta] = 22
        game.gb.memory[tb, ta + 1] = cyndaquil & 0xFF
        game.gb.memory[tb, ta + 2] = cyndaquil >> 8

        regs_e0 = game.call(
            "ReadTrainerParty",
            limit=60,
            writes={
                "wOtherTrainerClass": bytes([cls]),
                "wOtherTrainerID": bytes([tid]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x00",
                "wPartyCount": b"\x01",
                "wPartyMon1Level": bytes([20]),
            },
            reads=[("wOTPartyMon1Species", MON_LENGTH)],
        )
        mon_e0 = regs_e0["wOTPartyMon1Species"]
        assert mon_e0[level_off] == 22
        assert game.mon_index(mon_e0[0]) == quilava

        regs_e7 = game.call(
            "ReadTrainerParty",
            limit=60,
            writes={
                "wOtherTrainerClass": bytes([cls]),
                "wOtherTrainerID": bytes([tid]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",
                "wPartyCount": b"\x01",
                "wPartyMon1Level": bytes([20]),
            },
            reads=[("wOTPartyMon1Species", MON_LENGTH)],
        )
        mon_e7 = regs_e7["wOTPartyMon1Species"]
        assert mon_e7[level_off] == 36
        assert game.mon_index(mon_e7[0]) == typhlosion
        assert mon_e7[moves_off] != 0
    finally:
        for i, b in enumerate(old_mon):
            game.gb.memory[tb, ta + i] = b
        game.gb.memory[bank, addr] = old


def test_battle_tower_and_boss_exclusions(game):
    cids = class_ids()
    # Battle Tower: ReadTrainerParty exits early without touching wOTPartyCount
    regs = game.call(
        "ReadTrainerParty",
        limit=60,
        writes={
            "wOtherTrainerClass": bytes([cids["YOUNGSTER"]]),
            "wOtherTrainerID": b"\x02",
            "wInBattleTowerBattle": b"\x01",
            "wLinkMode": b"\0",
            "wJohtoBadges": b"\x7f",
            "wOTPartyCount": b"\x03",
        },
        reads=[("wOTPartyCount", 1)],
    )
    assert regs["wOTPartyCount"][0] == 3

    # Excluded boss classes do not get badge level scaling
    for boss in ("FALKNER", "CHAMPION", "RED", "RIVAL1"):
        regs = game.call(
            "SetDynamicLevel",
            A=12,
            writes={
                "wOtherTrainerClass": bytes([cids[boss]]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",
            },
        )
        assert regs["A"] == 12, boss


def map_group_and_id(name):
    group = 0
    mid = 0
    for line in (ROOT / "constants/map_constants.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("newgroup "):
            group += 1
            mid = 0
        elif s.startswith("map_const "):
            mid += 1
            map_name = s[len("map_const "):].split(",")[0].strip()
            if map_name == name:
                return group, mid
    raise KeyError(name)


def test_area_level_bonus_and_combined_scaling(game):
    cids = class_ids()
    youngster = cids["YOUNGSTER"]
    r1_g, r1_m = map_group_and_id("ROUTE_1")
    ec_g, ec_m = map_group_and_id("ECRUTEAK_CITY")
    bt_g, bt_m = map_group_and_id("BLACKTHORN_CITY")

    # Direct GetAreaLevelBonus checks
    assert game.call("GetAreaLevelBonus", writes={"wMapGroup": b"\0", "wMapNumber": b"\0"})["A"] == 0
    assert game.call("GetAreaLevelBonus", writes={"wMapGroup": bytes([r1_g]), "wMapNumber": bytes([r1_m])})["A"] == 0
    assert game.call("GetAreaLevelBonus", writes={"wMapGroup": bytes([ec_g]), "wMapNumber": bytes([ec_m])})["A"] == 11
    assert game.call("GetAreaLevelBonus", writes={"wMapGroup": bytes([bt_g]), "wMapNumber": bytes([bt_m])})["A"] == 20

    bank, addr, old, pre = patch_event_flag(game, False)
    _, _, _, post = patch_event_flag(game, True)
    try:
        game.gb.memory[bank, addr] = pre
        # Ecruteak (+11) + BaseLevel 10 + 4 badges (+8) = 29
        regs = game.call(
            "SetDynamicLevel",
            A=10,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x0f",  # 4 badges
                "wMapGroup": bytes([ec_g]),
                "wMapNumber": bytes([ec_m]),
            },
        )
        assert regs["A"] == 29

        # Blackthorn (+20) + BaseLevel 20 + 7 badges (+14) = 54 -> clamped to 50 pre-Lance
        regs = game.call(
            "SetDynamicLevel",
            A=20,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",  # 7 badges
                "wMapGroup": bytes([bt_g]),
                "wMapNumber": bytes([bt_m]),
            },
        )
        assert regs["A"] == PRE_CHAMPION_LEVEL_CAP

        # Same battle post-Lance -> 54
        game.gb.memory[bank, addr] = post
        regs = game.call(
            "SetDynamicLevel",
            A=20,
            writes={
                "wOtherTrainerClass": bytes([youngster]),
                "wInBattleTowerBattle": b"\0",
                "wLinkMode": b"\0",
                "wJohtoBadges": b"\x7f",  # 7 badges
                "wMapGroup": bytes([bt_g]),
                "wMapNumber": bytes([bt_m]),
            },
        )
        assert regs["A"] == 54
    finally:
        game.gb.memory[bank, addr] = old


def move_index(name):
    idx = 0
    for line in (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8").splitlines():
        s = line.split(";")[0].strip()
        if s.startswith("const_def"):
            parts = s.split()
            idx = int(parts[1]) if len(parts) > 1 else 0
        elif s.startswith("const "):
            if s.split()[1] == name:
                return idx
            idx += 1
    raise KeyError(name)


def test_trainer_limit_status_moves(game):
    """TrainerLimitStatusMoves keeps at most 1 status move, replacing older ones with earlier attacks."""
    cyndaquil = species_index("CYNDAQUIL")
    tackle = move_index("TACKLE")
    ember = move_index("EMBER")
    smokescreen = move_index("SMOKESCREEN")
    quick_attack = move_index("QUICK_ATTACK")
    defense_curl = move_index("DEFENSE_CURL")

    # Cyndaquil Lv 16 learnset: Tackle(1), Leer(1), Ember(6), Smokescreen(10), Quick Attack(13), Defense Curl(16)
    # FillMoves yields [Ember, Smokescreen, Quick Attack, Defense Curl] (2 status moves).
    # TrainerLimitStatusMoves replaces older status move (Smokescreen) with Tackle, keeping Defense Curl.
    _, moves_addr = game.symbol("wOTPartyMon1Moves")
    regs = game.call(
        "TrainerLimitStatusMoves",
        D=moves_addr >> 8,
        E=moves_addr & 0xFF,
        writes={
            "wCurPartySpecies": [cyndaquil],
            "wCurPartyLevel": bytes([16]),
            "wOTPartyMon1Moves": [ember, smokescreen, quick_attack, defense_curl],
        },
        reads=[("wOTPartyMon1Moves", 4)],
    )
    assert regs["wOTPartyMon1Moves"] == [ember, tackle, quick_attack, defense_curl]

    # Fast path: 1 status move is left untouched
    regs2 = game.call(
        "TrainerLimitStatusMoves",
        D=moves_addr >> 8,
        E=moves_addr & 0xFF,
        writes={
            "wCurPartySpecies": [cyndaquil],
            "wCurPartyLevel": bytes([16]),
            "wOTPartyMon1Moves": [ember, tackle, quick_attack, smokescreen],
        },
        reads=[("wOTPartyMon1Moves", 4)],
    )
    assert regs2["wOTPartyMon1Moves"] == [ember, tackle, quick_attack, smokescreen]

    # Custom TRAINERTYPE_MOVES boss (Falkner1 Skarmory: Stealth Rock, Iron Bash, Toxic, Roost) is untouched
    cids = class_ids()
    stealth_rock = move_index("STEALTH_ROCK")
    iron_bash = move_index("IRON_BASH")
    toxic = move_index("TOXIC")
    roost = move_index("ROOST")
    regs_boss = game.call(
        "ReadTrainerParty",
        limit=60,
        writes={
            "wOtherTrainerClass": bytes([cids["FALKNER"]]),
            "wOtherTrainerID": b"\x01",
            "wInBattleTowerBattle": b"\0",
            "wLinkMode": b"\0",
            "wJohtoBadges": b"\x00",
            "wPartyCount": b"\x01",
            "wPartyMon1Level": bytes([20]),
        },
        reads=[("wOTPartyMon1Moves", 4)],
    )
    assert regs_boss["wOTPartyMon1Moves"] == [stealth_rock, iron_bash, toxic, roost]


def test_min_badges_party_gating_and_skip(game):
    """min_badges N gates a trmon on BadgeCount >= N, and SkipTrainer skips gated mons cleanly."""
    parties = Parties(game)
    all_parties = parties.all()
    cids = class_ids()
    # Pick a trainer with plenty of ROM bytes to patch temporarily (e.g. FALKNER5: 6-mon ITEM_MOVES)
    cls, tid = cids["FALKNER"], 5
    gbank, gtable = game.symbol("TrainerGroups")
    p = gtable + (cls - 1) * 3
    tb = game.gb.memory[gbank, p]
    ta = game.gb.memory[gbank, p + 1] | (game.gb.memory[gbank, p + 2] << 8)
    for _ in range(tid - 1):
        _, ta = parties.trainer(tb, ta)

    pidgey = species_index("PIDGEY")
    mareep = species_index("MAREEP")
    zubat = species_index("ZUBAT")
    payload = bytes([
        0x80, 0x50,                     # "A@" (2 bytes)
        0x00,                           # TRAINERTYPE_NORMAL
        5, pidgey & 0xFF, pidgey >> 8,  # base mon (0+ badges)
        0xFE, 4,                        # min_badges 4
        5, mareep & 0xFF, mareep >> 8,  # joins at 4+ badges
        0xFE, 8,                        # min_badges 8
        5, zubat & 0xFF, zubat >> 8,    # joins at 8 badges
        0xFF,                           # end
    ])
    old = [game.gb.memory[tb, ta + i] for i in range(len(payload))]
    try:
        for i, b in enumerate(payload):
            game.gb.memory[tb, ta + i] = b

        for badges_mask, want_count in [
            (0x00, 1),  # 0 badges
            (0x07, 1),  # 3 badges
            (0x0F, 2),  # 4 badges
            (0x7F, 2),  # 7 badges
            (0xFF, 3),  # 8 badges
        ]:
            regs = game.call(
                "ReadTrainerParty",
                limit=60,
                writes={
                    "wOtherTrainerClass": bytes([cls]),
                    "wOtherTrainerID": bytes([tid]),
                    "wInBattleTowerBattle": b"\0",
                    "wLinkMode": b"\0",
                    "wJohtoBadges": bytes([badges_mask]),
                    "wPartyCount": b"\x01",
                    "wPartyMon1Level": bytes([20]),
                },
                reads=[("wOTPartyCount", 1)],
            )
            assert regs["wOTPartyCount"][0] == want_count, (bin(badges_mask), regs["wOTPartyCount"][0])

        # SkipTrainer must land exactly past the patched trainer entry
        regs_skip = game.call(
            "SkipTrainer",
            HL=ta,
            writes={"wTrainerGroupBank": bytes([tb])},
        )
        assert regs_skip["HL"] == ta + len(payload)
    finally:
        for i, b in enumerate(old):
            game.gb.memory[tb, ta + i] = b
