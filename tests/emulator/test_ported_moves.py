"""Moves ported from chattycrystal: their effects in real wild battles, and the
tables that list moves by ID."""

import re

import pytest

from battle_setup import MENU_PRESS_FRAMES, start_wild_battle
from harness import MOVES, ROOT, Game
from opening import reach_town

SPLASH = MOVES["SPLASH"]
BASE_STAT_LEVEL = 7


def moves_with_effect(effect):
    text = (ROOT / "data/moves/moves.asm").read_text(encoding="utf-8")
    return re.findall(rf"^\tmove (\w+),\s*{effect},", text, re.M)


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def begin(game, state, *, moves, enemy_moves=(SPLASH,)):
    """A wild battle at its first menu: the player's lead knows moves, the foe
    enemy_moves, and both have plenty of HP."""
    game.load_state(state)
    game.write("wPartyMon1Moves", [MOVES[m] for m in moves] + [0] * (4 - len(moves)))
    game.write("wPartyMon1PP", bytes((20,) * len(moves)) + bytes(4 - len(moves)))
    game.write("wPartyMon1Status", b"\x00")
    start_wild_battle(game)
    game.write("wEnemyMonMoves", list(enemy_moves) + [0] * (4 - len(enemy_moves)))
    game.write("wEnemyMonPP", bytes((20,) * len(enemy_moves)) + bytes(4 - len(enemy_moves)))
    for mon in ("wBattleMon", "wEnemyMon"):
        game.write(f"{mon}HP", b"\x01\x2c")
        game.write(f"{mon}MaxHP", b"\x01\x2c")


def take_turn(game, slot=0):
    game.hits.discard("BattleMenu")
    game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
    for _ in range(slot):
        game.press("down", MENU_PRESS_FRAMES, 20)
    game.press("a", MENU_PRESS_FRAMES, 30)
    game.until(lambda: "BattleMenu" in game.hits, limit=6000, button="a")


def hp(game, name):
    return int.from_bytes(game.read(name, 2), "big")


def test_every_move_description_ends():
    # a description without its "@" runs on into the next one
    text = (ROOT / "data/moves/descriptions.asm").read_text(encoding="utf-8")
    blocks = re.findall(r"^(\w+Description):\n(?:\w+Description:\n)*((?:\t(?:db|line|next) .*\n)+)", text, re.M)
    assert len(blocks) > 150
    for label, block in blocks:
        assert block.rstrip().endswith('@"'), label


def test_every_trapping_move_has_its_trap_text():
    # BattleCommand_TrapTarget looks the move up in .Traps and assumes it's there
    text = (ROOT / "engine/battle/effect_commands.asm").read_text(encoding="utf-8")
    table = re.search(r"^\.Traps:\n((?:\tdw .*\n)+)", text, re.M).group(1)
    listed = re.findall(r"^\tdw (\w+),", table, re.M)
    assert set(moves_with_effect("EFFECT_TRAP_TARGET")) <= set(listed)


def count_calls(game, name):
    """A list that grows by one each time routine name runs."""
    calls = []
    game.gb.hook_register(*game.symbol(name), lambda _: calls.append(1), None)
    return calls


def test_dual_chop_hits_twice(town_state):
    with Game() as game:
        begin(game, town_state, moves=("DUAL_CHOP",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        hits = count_calls(game, "BattleCommand_ApplyDamage")
        before = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert len(hits) == 2
        assert hp(game, "wEnemyMonHP") < before


@pytest.mark.parametrize("sleep, hurts", [(0, False), (3, True)])
def test_snore_works_only_while_asleep(town_state, sleep, hurts):
    with Game() as game:
        begin(game, town_state, moves=("SNORE",))
        game.write("wBattleMonStatus", bytes((sleep,)))
        game.write("wPartyMon1Status", bytes((sleep,)))
        before = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert (hp(game, "wEnemyMonHP") < before) == hurts


def test_fake_out_flinches_only_on_the_first_turn(town_state):
    with Game() as game:
        begin(game, town_state, moves=("FAKE_OUT",))
        game.write("wEnemyMonMoves", [game.move_id(MOVES["ACID"]), 0, 0, 0])
        foe, me = hp(game, "wEnemyMonHP"), hp(game, "wBattleMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe and hp(game, "wBattleMonHP") == me  # hit, and the foe flinched
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") >= foe and hp(game, "wBattleMonHP") < me  # failed (the foe may heal)


@pytest.mark.parametrize("start, works", [(300, True), (151, True), (150, False)])
def test_belly_drum_pays_half_for_max_attack(town_state, start, works):
    with Game() as game:
        begin(game, town_state, moves=("BELLY_DRUM",))
        game.write("wBattleMonHP", start.to_bytes(2, "big"))
        game.write("wBattleMonItem", b"\x00")  # no berry
        take_turn(game)
        assert hp(game, "wBattleMonHP") == (start - 150 if works else start)
        assert game.read("wPlayerAtkLevel")[0] == (13 if works else BASE_STAT_LEVEL)


def test_superpower_lowers_its_users_defense_and_speed(town_state):
    with Game() as game:
        begin(game, town_state, moves=("SUPERPOWER",))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe
        assert game.read("wPlayerDefLevel")[0] == BASE_STAT_LEVEL - 1
        assert game.read("wPlayerSpdLevel")[0] == BASE_STAT_LEVEL - 1
        assert game.read("wPlayerAtkLevel")[0] == BASE_STAT_LEVEL

@pytest.mark.parametrize("move", moves_with_effect("EFFECT_SELF_SPATK_DN_2_HIT"))
def test_self_sp_atk_drop_hits_sharply_lower_their_user(town_state, move):
    with Game() as game:
        begin(game, town_state, moves=(move,))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe
        assert game.read("wPlayerSAtkLevel")[0] == BASE_STAT_LEVEL - 2

@pytest.mark.parametrize("move", moves_with_effect("EFFECT_SELF_SPEED_DOWN_HIT"))
def test_self_speed_drop_hits_lower_their_user(town_state, move):
    with Game() as game:
        begin(game, town_state, moves=(move,))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe
        assert game.read("wPlayerSpdLevel")[0] == BASE_STAT_LEVEL - 1

def test_magnitude_rolls_its_power(town_state):
    with Game() as game:
        begin(game, town_state, moves=("MAGNITUDE",))
        # the roll, as BattleCommand_Magnitude reads it: hl = its power, then magnitude
        # (wTextDecimalByte is a union slot that later text reuses, so read it here)
        bank, _ = game.symbol("MagnitudePower")
        rolls = []
        game.gb.hook_register(*game.symbol("BattleCommand_Magnitude.got_magnitude"), lambda _: rolls.append(
            tuple(game.gb.memory[bank, game.gb.register_file.HL + i] for i in range(2))), None)
        text = game.symbol("MagnitudeText")[1]
        shown = []
        game.gb.hook_register(*game.symbol("StdBattleTextbox"), lambda _: shown.append(
            game.read("wTextDecimalByte")[0]) if game.gb.register_file.HL == text else None, None)
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe
        assert len(rolls) == 1
        power, magnitude = rolls[0]
        assert (power, magnitude) in {(10, 4), (30, 5), (50, 6), (70, 7), (90, 8), (110, 9), (150, 10)}
        assert game.read("wPlayerMoveStruct", 3)[2] == power  # MOVE_POWER
        assert shown == [magnitude]

def test_grass_knot_hits(town_state):
    with Game() as game:
        begin(game, town_state, moves=("GRASS_KNOT",))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe

def test_gyro_ball_hits(town_state):
    with Game() as game:
        begin(game, town_state, moves=("GYRO_BALL",))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe

def test_dive_hides_underwater_then_hits(town_state):
    with Game() as game:
        begin(game, town_state, moves=("DIVE",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        foe = hp(game, "wEnemyMonHP")
        seen = set()

        def watch():
            seen.add((game.read("wPlayerSubStatus3")[0] & 1 << 5, game.read("wPlayerSubStatus2")[0] & 1 << 1))
            return "BattleMenu" in game.hits

        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Dive: its second turn needs no menu
        game.until(watch, limit=8000, button="a")
        assert (1 << 5, 1 << 1) in seen  # SUBSTATUS_UNDERGROUND and SUBSTATUS_UNDERWATER
        assert hp(game, "wEnemyMonHP") < foe
        assert not game.read("wPlayerSubStatus3")[0] & 1 << 5

@pytest.mark.parametrize("move", ["POWER_WHIP", "EXTRASENSORY", "CROSS_POISON"])
def test_plain_ported_hits_hit(town_state, move):
    with Game() as game:
        begin(game, town_state, moves=(move,))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe

@pytest.mark.parametrize("move", ["SNARL", "SPIRIT_BREAK"])
def test_sp_atk_drop_hits_always_lower_it(town_state, move):
    with Game() as game:
        begin(game, town_state, moves=(move,))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe
        assert game.read("wEnemySAtkLevel")[0] == BASE_STAT_LEVEL - 1

def test_foul_play_hits(town_state):
    with Game() as game:
        begin(game, town_state, moves=("FOUL_PLAY",))
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe

@pytest.mark.parametrize("move, weather, stages", [("WORK_UP", 0, 1), ("WORK_UP", 2, 1), ("GROWTH", 2, 2)])
def test_work_up_raises_attack_and_sp_atk(town_state, move, weather, stages):
    # (unlike Growth, no more in the sun)
    with Game() as game:
        begin(game, town_state, moves=(move,))
        game.write("wBattleWeather", [weather])
        game.write("wWeatherCount", [5])
        take_turn(game)
        assert game.read("wPlayerAtkLevel")[0] == game.read("wPlayerSAtkLevel")[0] == BASE_STAT_LEVEL + stages

@pytest.mark.parametrize("atk, acc, rises", [(7, 7, (1, 1)), (13, 7, (0, 1)), (7, 13, (1, 0)), (13, 13, (0, 0))])
def test_hone_claws_raises_attack_and_accuracy(town_state, atk, acc, rises):
    # either stat alone at +6 still lets the other rise
    with Game() as game:
        begin(game, town_state, moves=("HONE_CLAWS",))
        game.write("wPlayerAtkLevel", [atk])
        game.write("wPlayerAccLevel", [acc])
        take_turn(game)
        assert game.read("wPlayerAtkLevel")[0] == atk + rises[0]
        assert game.read("wPlayerAccLevel")[0] == acc + rises[1]

@pytest.mark.parametrize("move, toxic", [("POISON_FANG", True), ("POISON_STING", False)])
def test_poison_fang_poisons_badly(town_state, move, toxic):
    with Game() as game:
        begin(game, town_state, moves=(move,))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        game.write("wEnemyMonType1", b"\x00\x00")  # Normal: it can be poisoned
        game.write("wEnemyMonItem", b"\x00")  # no berry to cure it
        hook = game.symbol("BattleCommand_PoisonTarget")
        game.gb.hook_register(*hook, lambda _: game.write("wEffectFailed", b"\x00"), None)  # the chance hits
        take_turn(game)
        assert game.read("wEnemyMonStatus")[0] & 1 << 3  # PSN
        assert bool(game.read("wEnemySubStatus5")[0] & 1) == toxic  # SUBSTATUS_TOXIC

@pytest.mark.parametrize("missed, mist, drops", [(False, False, 1), (True, False, 0), (False, True, 0)])
def test_tickle_lowers_attack_and_defense(town_state, missed, mist, drops):
    with Game() as game:
        begin(game, town_state, moves=("TICKLE",))
        game.write("wPlayerAccLevel", bytes((13,)))
        if missed:  # checkhit missed: neither stat drops
            hook = game.symbol("BattleCommand_Tickle")
            game.gb.hook_register(*hook, lambda _: game.write("wAttackMissed", b"\x01"), None)
        if mist:
            game.write("wEnemyScreens", bytes((1 << 1,)))  # SCREENS_MIST
        take_turn(game)
        atk, dfn = game.read("wEnemyAtkLevel", 2)
        assert atk == dfn == BASE_STAT_LEVEL - drops

def test_aqua_ring_heals_every_turn(town_state):
    with Game() as game:
        begin(game, town_state, moves=("AQUA_RING",))
        game.write("wBattleMonHP", (100).to_bytes(2, "big"))
        game.write("wBattleMonItem", b"\x00")  # no Leftovers
        take_turn(game)
        assert game.read("wPlayerSubStatus5")[0] & 1 << 1  # SUBSTATUS_AQUA_RING
        assert hp(game, "wBattleMonHP") == 100 + 300 // 16
        take_turn(game)  # it fails, and still heals
        assert hp(game, "wBattleMonHP") == 100 + 2 * (300 // 16)

def test_crystal_bolt_hits_a_ground_type(town_state):
    with Game() as game:
        begin(game, town_state, moves=("CRYSTAL_BOLT",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        game.write("wEnemyMonType1", bytes((4, 4)))  # GROUND
        foe = hp(game, "wEnemyMonHP")
        take_turn(game)
        assert hp(game, "wEnemyMonHP") < foe

@pytest.mark.parametrize("amulet", [False, True])
def test_pay_day_money_is_picked_up_after_winning(town_state, amulet):
    with Game() as game:
        begin(game, town_state, moves=("PAY_DAY",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        game.write("wEnemyMonHP", b"\x00\x01")  # it KOs
        MOD_AMULET_COIN = 12
        game.write("wModSlots", bytes((0, MOD_AMULET_COIN + 1 if amulet else 0, 0, 0)))
        money = int.from_bytes(game.read("wMoney", 3), "big")
        coins = 2 * game.read("wBattleMonLevel")[0]
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.until(lambda: game.read("wPayDayMoney", 3) != bytes(3), limit=3000, button="a")  # Pay Day
        game.until(lambda: game.read("wBattleMode") == b"\x00", limit=6000, button="b")
        assert int.from_bytes(game.read("wMoney", 3), "big") == money + coins * (1 + amulet)

def test_flip_turn_hits(town_state):
    with Game() as game:
        begin(game, town_state, moves=("FLIP_TURN",))
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss
        foe = hp(game, "wEnemyMonHP")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)
        # (as U-turn: no other mon to switch to, so no menu to wait for)
        game.until(lambda: hp(game, "wEnemyMonHP") < foe, limit=3000, button="a")
        assert game.read("wBattleMode") == b"\x01"

def frameset_bounds():
    """(FIRST_OAMSET2_FRAMESET, FIRST_DYNAMIC_FRAMESET)"""
    text = (ROOT / "constants/battle_anim_constants.asm").read_text(encoding="utf-8")
    block = text[text.index("\tconst BATTLE_ANIM_FRAMESET_"):text.index("DEF NUM_BATTLE_ANIM_FRAMESETS")]
    first = len(re.findall(r"^\tconst ", block[:block.index("DEF FIRST_OAMSET2_FRAMESET")], re.M))
    dynamic = re.findall(r"^\tconst (\w+)", block, re.M).index("BATTLE_ANIM_FRAMESET_POISON_JAB")
    return first, dynamic


@pytest.mark.parametrize("table", ["BattleAnimOAMData", "BattleAnimOAMData2"])
def test_framesets_pick_their_oamset_table(town_state, table):
    first, dynamic = frameset_bounds()
    # frameset IDs are 16-bit: $100 + first has a low byte in the second table's range
    framesets = {"BattleAnimOAMData": (first - 1, dynamic, 0x100 + first, 0x1FF),
                 "BattleAnimOAMData2": (first, dynamic - 1)}[table]
    if first == dynamic and table == "BattleAnimOAMData2":
        pytest.skip("no framesets use BattleAnimOAMData2 yet")
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        bank, base = game.symbol(table)
        for frameset in framesets:
            regs = game.call("GetBattleAnimOAMPointer", A=5, B=struct >> 8, C=struct & 0xFF,
                             wram_bank=ANIM_WRAM_BANK, raw_writes={"wActiveAnimObjects": anim_struct(
                                 o3=frameset & 0xFF, o13=frameset >> 8)})
            assert regs["HL"] == base + 5 * 4, hex(frameset)
            assert regs["A"] == 5


FRAMESET_HI = 0x13  # BATTLEANIMSTRUCT_FRAMESET_HI
ANIM_WRAM_BANK = 5  # wActiveAnimObjects's WRAMX bank
DURATION, FRAME, VAR3 = 0x0C, 0x0D, 0x11


def anim_struct(**fields):
    """A blank battle_anim_struct with the given byte offsets set ({"o3": 1})."""
    data = bytearray(0x18)
    for key, value in fields.items():
        data[int(key[1:], 16)] = value
    return bytes(data)


def test_reinit_frameset_entry_points_set_the_high_byte(town_state):
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        bc = dict(B=struct >> 8, C=struct & 0xFF)
        data = anim_struct(o3=0x77, oc=5, od=3)
        for name, a, hi in (("ReinitBattleAnimFramesetPage1", 0x12, 1),
                            ("ReinitBattleAnimFramesetSamePage", 0x34, 1),
                            ("ReinitBattleAnimFrameset", 0x56, 0),
                            ("ReinitBattleAnimFramesetSamePage", 0x78, 0)):
            data = game.call(name, A=a, wram_bank=ANIM_WRAM_BANK, raw_writes={"wActiveAnimObjects": data},
                             reads=(("wActiveAnimObjects", 0x18),), **bc)["wActiveAnimObjects"]
            assert (data[3], data[FRAMESET_HI]) == (a, hi), name
            assert (data[DURATION], data[FRAME]) == (0, 0xFF), name
            data = data[:DURATION] + b"\x05\x03" + data[FRAME + 1:]


def test_frame_pointer_uses_the_frameset_high_byte(town_state):
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        bank, table = game.symbol("BattleAnimFrameData")
        for frameset in (0x02, 0x102):
            regs = game.call("GetBattleAnimFrame.GetPointer", B=struct >> 8, C=struct & 0xFF, wram_bank=ANIM_WRAM_BANK,
                             raw_writes={"wActiveAnimObjects": anim_struct(
                                 o3=frameset & 0xFF, o13=frameset >> 8, od=1)})
            entry = table + 2 * frameset
            pointer = game.gb.memory[bank, entry] | game.gb.memory[bank, entry + 1] << 8
            assert regs["HL"] == pointer + 2, hex(frameset)  # frame 1


def test_dynamic_framesets_past_255(town_state):
    """IDs from FIRST_DYNAMIC_FRAMESET up, 16-bit, take VAR3's tile offset."""
    first, dynamic = frameset_bounds()
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        for frameset, offset in ((dynamic - 1, 0), (dynamic, 8), (0x100, 8), (0x100 + first, 8)):
            regs = game.call("BattleAnim_SetDynamicTileData", B=struct >> 8, C=struct & 0xFF, wram_bank=ANIM_WRAM_BANK,
                             raw_writes={"wActiveAnimObjects": anim_struct(
                                 o3=frameset & 0xFF, o13=frameset >> 8, o11=1),  # VAR3 1: NW, +8
                                 "wBattleAnimTempTileID": b"\x10"},
                             reads=(("wBattleAnimTempTileID", 1),))
            assert regs["wBattleAnimTempTileID"] == bytes([0x10 + offset]), hex(frameset)


@pytest.mark.parametrize("obj", [1, "last"])
def test_init_copies_the_frameset_high_byte(town_state, obj):
    with Game() as game:
        game.load_state(town_state)
        struct = game.symbol("wActiveAnimObjects")[1]
        bank, objects = game.symbol("BattleAnimObjects")
        count = len(re.findall(r"^\s*battleanimobj ", (ROOT / "data/battle_anims/objects.asm")
                               .read_text(encoding="utf-8"), re.M))
        index = count - 1 if obj == "last" else obj
        data = game.call("InitBattleAnimation", B=struct >> 8, C=struct & 0xFF, D=index >> 8,
                         wram_bank=ANIM_WRAM_BANK, reads=(("wActiveAnimObjects", 0x18),),
                         raw_writes={"wActiveAnimObjects": anim_struct(o13=0xFF),
                                     "wBattleObjectTempID": bytes([index & 0xFF])})["wActiveAnimObjects"]
        row = bytes(game.gb.memory[bank, objects + 7 * index:objects + 7 * index + 7])
        assert (data[3], data[FRAMESET_HI]) == (row[2], row[6])


def gfx_ids():
    """{BATTLE_ANIM_GFX_* name: (index, tile count)}"""
    text = (ROOT / "constants/battle_anim_constants.asm").read_text(encoding="utf-8")
    block = text[text.index("\tconst BATTLE_ANIM_GFX_HIT"):text.index("DEF NUM_BATTLE_ANIM_GFX")]
    names = re.findall(r"^\s*const (\w+)", block, re.M)
    counts = re.findall(r"^\s*anim_obj_gfx\s+(\d+),", (ROOT / "data/battle_anims/object_gfx.asm").read_text(encoding="utf-8"), re.M)
    return {n: (i + 1, int(counts[i + 1])) for i, n in enumerate(names)}


def extra_sheet_moves():
    """(move, extra gfx) for each move whose animation loads an _EXTRA sheet."""
    anims = (ROOT / "data/moves/animations.asm").read_text(encoding="utf-8")
    pointers = re.findall(r"^\tdba BattleAnim_(\w+)", (ROOT / "data/moves/animation_pointers.asm").read_text(encoding="utf-8"), re.M)
    moves = re.findall(r"^\tconst (\w+)", (ROOT / "constants/move_constants.asm").read_text(encoding="utf-8"), re.M)
    out = []
    for label, body in re.findall(r"^BattleAnim_(\w+):\n(.*?)(?=^\S)", anims + "\nX", re.M | re.S):
        for gfx in sorted(set(re.findall(r"\b(BATTLE_ANIM_GFX_\w+_EXTRA)\b", body))):
            if label in pointers:
                out.append((moves[pointers.index(label)], gfx))
    return out


@pytest.mark.parametrize("move, gfx", extra_sheet_moves())
def test_animation_draws_its_extra_sheet(town_state, move, gfx):
    # the particles chattycrystal draws from tiles JA's own sheets lack
    index, count = gfx_ids()[gfx]
    with Game() as game:
        begin(game, town_state, moves=(move,))
        game.write("wOptions", bytes((game.read("wOptions")[0] & 0x7F,)))  # battle scene on
        game.write("wPlayerAccLevel", bytes((13,)))  # it can't miss (no animation)
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 2)
        drawn = False
        for frame in range(3000):
            game.tick(1)
            if frame % 24 == 23:
                game.press("a", 2)
            tiles = game.read("wBattleAnimTileDict", 10)
            offsets = [tiles[k + 1] for k in range(0, 10, 2) if tiles[k] == index]
            if offsets:
                first = 7 * 7 + offsets[0]  # BATTLEANIM_BASE_TILE
                oam = game.read("wShadowOAM", 160)
                drawn |= any(first <= oam[k + 2] < first + count for k in range(0, 160, 4) if oam[k])
            if drawn or "BattleMenu" in game.hits:
                break
        assert drawn
