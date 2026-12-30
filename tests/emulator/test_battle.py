"""Initial Phase 2 battle regressions on disposable emulator instances."""

from pathlib import Path
import re

import pytest

from battle_setup import (enter_route1_grass, start_wild_battle, traverse_route1_grass, queue_script,
                          queue_warp, block_wild_spawns, remove_wild_spawns, wait_for_battle_menu_input, MENU_PRESS_FRAMES)
from harness import MOVES, ROOT, SPECIES, Game, moves as move_list
from opening import reach_town


@pytest.fixture(scope="module")
def town_state():
    with Game() as game:
        reach_town(game)
        return game.save_state()


def residual_hp_pair(game):
    samples = []

    def record(stage):
        if game.gb.memory[game.symbol("hBattleTurn")[1]] == 0:
            samples.append((stage, int.from_bytes(game.read("wBattleMonHP", 2), "big")))

    game.gb.hook_register(*game.symbol("ResidualDamage"), record, "before")
    game.gb.hook_register(*game.symbol("ResidualDamage.did_psn_brn"), record, "after")
    game.until(lambda: any(stage == "after" for stage, _ in samples),
               limit=5000, button="a")
    return (next(hp for stage, hp in samples if stage == "before"),
            next(hp for stage, hp in samples if stage == "after"))


def call_rom_routine(game, name, *, a=None, bc=None, de=None, hl=None, wram_bank=1):
    """Isolated routine probe; destroys execution context. Reload before gameplay.

    This is unit-level coverage, not evidence of the normal caller path.
    """
    gb = game.gb
    bank, address = game.symbol(name)
    stack_top = game.symbol("wStackTop")[1]
    gb.memory[0xFFFF] = 0
    gb.memory[0xFF70] = wram_bank
    gb.memory[0x2000] = bank
    gb.memory[game.symbol("hROMBank")[1]] = bank
    gb.memory[0, 0x100:0x102] = [0x18, 0xFE]
    gb.memory[stack_top - 2:stack_top] = [0, 1]
    gb.register_file.SP = stack_top - 2
    gb.register_file.PC = address
    if a is not None:
        gb.register_file.A = a
    if bc is not None:
        gb.register_file.B = bc >> 8
        gb.register_file.C = bc & 0xFF
    if de is not None:
        gb.register_file.D = de >> 8
        gb.register_file.E = de & 0xFF
    if hl is not None:
        gb.register_file.HL = hl
    for _ in range(200):
        gb.tick(1, False)
        if gb.register_file.PC == 0x100:
            assert gb.register_file.SP == stack_top, name
            return
    raise AssertionError(f"{name} failed to return")


def switch_to_second_party_member(game):
    game.hits.discard("SpikesDamage")
    game.hits.discard("BattleMenu")
    game.press("down", MENU_PRESS_FRAMES, 30)  # Pokemon
    game.press("a", MENU_PRESS_FRAMES, 30)
    game.press("down", MENU_PRESS_FRAMES, 30)  # second party member
    game.press("a", MENU_PRESS_FRAMES, 30)
    game.press("a", MENU_PRESS_FRAMES, 30)  # Switch
    game.until(lambda: "SpikesDamage" in game.hits, limit=5000, button="a")
    game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
    wait_for_battle_menu_input(game)


def test_real_wild_battle_damages_enemy(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")
        maximum = int.from_bytes(game.read("wEnemyMonMaxHP", 2), "big")
        assert 0 < enemy_hp <= maximum
        assert game.read("wBattleMonMoves", 4) != b"\x00" * 4
        game.until(lambda: int.from_bytes(game.read("wEnemyMonHP", 2), "big")
                   < enemy_hp, limit=5000, button="a")
        assert game.read("wBattleTurnCount", 2) != b"\x00\x00"


def test_no_wild_encounters_flag_suppresses_grass_battles(town_state):
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)
        game.write("wStatusFlags", bytes((game.read("wStatusFlags")[0] | 0x20,)))
        remove_wild_spawns(game)  # grass battles only (the flag keeps new spawns away)
        assert not traverse_route1_grass(game, expect_encounter=False)


@pytest.mark.parametrize("party_level, expect_encounter", [(50, False), (1, True)],
                         ids=["repel-suppresses-lower-wild", "repel-allows-higher-wild"])
def test_repel_checks_lead_level_against_wild(town_state, party_level, expect_encounter):
    with Game() as game:
        game.load_state(town_state)
        enter_route1_grass(game)
        game.write("wPartyMon1Level", bytes((party_level,)))
        game.write("wRepelEffect", b"\x64")
        block_wild_spawns(game)  # grass encounters only (the player may walk into a spawn)
        assert traverse_route1_grass(game, expect_encounter=expect_encounter) is expect_encounter


def test_cleanse_tag_halves_encounter_rate(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyCount", b"\x01")
        game.write("wPartyMon1Item", b"\x00")
        call_rom_routine(game, "ApplyCleanseTagEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 100

        game.write("wPartyMon1Item", b"\x5e")  # CLEANSE_TAG
        call_rom_routine(game, "ApplyCleanseTagEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 50


def test_encounter_rate_movement_and_music_modifiers(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPlayerState", b"\x00")  # on foot
        game.write("wPlayerRunning", b"\x00")
        call_rom_routine(game, "ApplyMovementEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 100

        game.write("wPlayerState", b"\x01")  # bike doubles the rate
        call_rom_routine(game, "ApplyMovementEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 200
        game.write("wPlayerState", b"\x00")
        game.write("wPlayerRunning", b"\x01")
        call_rom_routine(game, "ApplyMovementEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 200

        game.write("wMapMusic", b"\x46")  # MUSIC_POKEMON_LULLABY
        assert game.read("wMapMusic") == b"\x46"
        call_rom_routine(game, "ApplyMusicEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 50
        game.write("wMapMusic", b"\x47")  # MUSIC_POKEMON_MARCH
        call_rom_routine(game, "ApplyMusicEffectOnEncounterRate", bc=0x6400)
        assert game.gb.register_file.B == 200


def test_wild_encounter_rate_has_expected_statistical_frequency(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPlayerState", b"\x00")
        game.write("wPlayerTileCollision", b"\x00")
        game.write("wTimeOfDay", b"\x01")
        for slot in range(1, game.read("wPartyCount")[0] + 1):
            game.write(f"wPartyMon{slot}Item", b"\x00")
        for name in ("wMornEncounterRate", "wDayEncounterRate", "wNiteEncounterRate"):
            game.write(name, b"\x40")
        game.write("wMapMusic", b"\x00")
        game.write("wPlayerRunning", b"\x00")
        game.write("wPartyMon1Item", b"\x00")
        encounters = 0
        samples = 512

        for _ in range(samples):
            call_rom_routine(game, "TryWildEncounter.EncounterRate")
            encounters += bool(game.gb.register_file.F & 0x10)

        # A 64/256 encounter threshold over 512 rolls has mean 128; this wide
        # fixed bound tolerates RNG variance while catching major rate errors.
        assert 88 <= encounters <= 168, encounters


def test_grand_gauntlet_entry_locks_settings_and_give_up_restores_state(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumItems", b"\x01")
        game.write("wItems", b"\x12\x03\xff")
        game.write("wOptions2", bytes((game.read("wOptions2")[0] & 0x7f,)))
        game.write("wTextboxFlags", bytes((game.read("wTextboxFlags")[0] & 0xfb,)))
        game.write("wExpShareToggle", b"\x00")
        game.write("wGrandGauntletRun", b"\x00")
        bag_start = game.symbol("wTMsHMs")
        bag_end = game.symbol("wNumPCItems")
        assert bag_start[0] == bag_end[0]
        bag_length = bag_end[1] - bag_start[1]
        player_bag = game.read("wTMsHMs", bag_length)

        call_rom_routine(game, "SetGrandGauntletRun")
        assert game.read("wGrandGauntletRun") == b"\x01"
        assert game.read("wOptions2")[0] & 0x80
        assert game.read("wExpShareToggle")[0] & 0x40
        assert game.read("wGGBagStashCheck") == b"\x63"
        assert game.read("wItems", 1) == b"\xff"
        game.write("wNumItems", b"\x01")
        game.write("wItems", b"\x13\x01\xff")  # loot collected in the run
        run_with_loot = game.save_state()
        party_before_finish = game.read("wPartySpecies", 7)

        call_rom_routine(game, "FinishGrandGauntlet")
        assert game.read("wGrandGauntletRun") == b"\x00"
        assert game.read("wTMsHMs", bag_length) == player_bag
        assert game.read("wPartySpecies", 7) == party_before_finish

        game.load_state(run_with_loot)

        call_rom_routine(game, "GrandGauntletGiveUpPenalty")
        assert game.read("wGrandGauntletRun") == b"\x00"
        assert game.read("wOptions2")[0] & 0x80 == 0
        assert game.read("wExpShareToggle")[0] & 0x40 == 0
        assert game.read("wPartyCount") == b"\x01"
        assert game.read_species("wPartyMon1Species") == SPECIES["FEEBAS"]  # FEEBAS penalty
        assert game.read("wPartyMon1Level") == b"\x32"  # level 50
        assert game.read("wTMsHMs", bag_length) == player_bag
        assert game.read("wGGBagStashCheck") == b"\x00"


def test_grand_gauntlet_room_chain_covers_all_fifty_floors():
    root = Path(__file__).resolve().parents[2]
    rooms = root / "maps/areas/BattlePlaza/asm"
    lobby = (rooms / "BattlePlazaGrandGauntlet.asm").read_text()
    assert "warp BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1, 2, 5" in lobby

    for floor in range(1, 50):
        source = (rooms / f"BattlePlazaGrandGauntletBattleRoom{floor}.asm").read_text()
        trainer_macros = [line for line in source.splitlines()
                          if line.strip().startswith("gg_trainer")]
        assert len(trainer_macros) == 3, floor
        assert source.count("gg_room_crystal ") == 1, floor
        assert (f"BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_{floor + 1},"
                in source), floor

    final_room = (rooms / "BattlePlazaGrandGauntletBattleRoom50.asm").read_text()
    assert len([line for line in final_room.splitlines()
                if line.strip().startswith("gg_trainer")]) == 3
    assert "givemoney YOUR_MONEY, MAX_MONEY" in final_room
    assert "callasm FinishGrandGauntlet" in final_room
    assert "warp BATTLE_PLAZA_GRAND_GAUNTLET, 3, 13" in final_room


@pytest.mark.parametrize("exit_script", [
    "GGR50Crystal",
    "GrandGauntletGiveUpScript",
])
def test_gauntlet_settings_through_entry_and_exit_scripts(town_state, exit_script):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOptions2", bytes((game.read("wOptions2")[0] & 0x7f,)))
        game.write("wTextboxFlags", bytes((game.read("wTextboxFlags")[0] & ~4,)))
        game.write("wExpShareToggle", b"\x00")
        game.hook("PlayerEvents")
        # Start at the receptionist's accepted-team script. All subsequent
        # callbacks, fades, warps and lobby scripts execute in the game loop.
        queue_script(game, "BattlePlazaGrandGauntletReceptionistScript.KeepTeam")
        game.until(lambda: game.read("wGrandGauntletRun") == b"\x01",
                   limit=10000, button="a")
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=3000)
        assert game.read("wOptions2")[0] & 0x80
        assert game.read("wExpShareToggle")[0] & 0x40
        assert game.read("wGrandGauntletPrevExpMode") == b"\x00"
        assert game.read("wGrandGauntletPrevExpShare") == b"\x00"
        if exit_script == "GGR50Crystal":
            # Floors are contiguous; the route test checks their chain. Skip
            # the battles, but load the real final map before its crystal.
            final_floor = game.read("wMapNumber")[0] + 49
            queue_warp(game, game.read("wMapGroup")[0], final_floor, 2, 5)
            game.until(lambda: game.read("wMapNumber")[0] == final_floor, limit=4000)
            game.hits.clear()
            game.until(lambda: "PlayerEvents" in game.hits, limit=4000)
        queue_script(game, exit_script)
        game.until(lambda: game.read("wGrandGauntletRun") == b"\x00",
                   limit=10000, button="a")
        game.hits.clear()
        game.until(lambda: "PlayerEvents" in game.hits, limit=4000, button="b")
        assert game.read("wMapNumber") == b"\x0d"  # Gauntlet lobby
        restored = (game.read("wOptions2")[0] & 0x80, game.read("wExpShareToggle")[0])
        assert restored == (0, 0)


def test_falkner_scaled_party_tracks_players_highest_level(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wOtherTrainerClass", b"\x01")  # FALKNER
        game.write("wOtherTrainerID", b"\x01")  # first Falkner fight
        game.write("wPartyMon1Level", b"\x05")
        call_rom_routine(game, "ReadTrainerParty")
        low_level_party_count = game.read("wOTPartyCount")[0]
        assert low_level_party_count == 1

        game.write("wPartyMon1Level", b"\x0b")
        call_rom_routine(game, "ReadTrainerParty")
        high_level_party_count = game.read("wOTPartyCount")[0]
        assert high_level_party_count == 3


def ot_party_dvs(game):
    bank, base = game.symbol("wOTPartyMon1DVs")
    stride = game.symbol("wOTPartyMon2")[1] - game.symbol("wOTPartyMon1")[1]
    return [bytes(game.gb.memory[bank, base + i * stride + j] for j in range(2))
            for i in range(game.read("wOTPartyCount")[0])]


def test_trainer_mons_roll_their_own_dvs(town_state):
    """Trainer mons without TRAINERTYPE_DVS roll random DVs each, not one set per
    class; specified DVs are kept; a borrowed party copies the trainer's DVs."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wOtherTrainerClass", b"\x01")  # FALKNER (no TRAINERTYPE_DVS)
        game.write("wOtherTrainerID", b"\x01")
        game.write("wPartyMon1Level", b"\x0b")  # 3 mons
        call_rom_routine(game, "ReadTrainerParty")
        first = ot_party_dvs(game)
        assert len(first) == 3 and len(set(first)) > 1, first
        call_rom_routine(game, "ReadTrainerParty")
        assert ot_party_dvs(game) != first

        call_rom_routine(game, "OverridePlayerParty")
        borrowed = ot_party_dvs(game)
        bank, base = game.symbol("wPartyMon1DVs")
        stride = game.symbol("wPartyMon2")[1] - game.symbol("wPartyMon1")[1]
        assert [bytes(game.gb.memory[bank, base + i * stride + j] for j in range(2))
                for i in range(len(borrowed))] == borrowed

        game.load_state(town_state)
        classes = re.findall(r"^\s*trainerclass\s+(\w+)",
                             (ROOT / "constants/trainer_constants.asm").read_text(), re.MULTILINE)
        game.write("wOtherTrainerClass", bytes((classes.index("INSAF"),)))  # TRAINERTYPE_DVS: $ff, $ff
        game.write("wOtherTrainerID", b"\x01")
        game.write("wPartyMon1Level", b"\x32")
        call_rom_routine(game, "ReadTrainerParty")
        assert ot_party_dvs(game) == [b"\xff\xff"] * game.read("wOTPartyCount")[0]


def test_species_and_move_tables_resolve_all_valid_ids(town_state):
    with Game() as game:
        game.load_state(town_state)
        move_dest = game.symbol("wPlayerMoveStruct")[1]
        for species in range(1, 0xfe):  # 1..253; 0xfe is EGG
            regs = game.call("GetBaseData", writes={"wCurSpecies": [species]},
                             reads=[("wBaseDexNo", 1), ("wBaseHP", 1)])
            assert regs["wBaseDexNo"] == bytes((game.mon_id(species),)), species
            assert regs["wBaseHP"][0] > 0, species

        for move in range(1, len(MOVES)):  # every move: indexes are contiguous through ZEN_HEADBUTT
            id_ = game.move_id(move)
            regs = game.call("GetMoveData", A=id_, D=move_dest >> 8, E=move_dest & 0xFF,
                             reads=[("wPlayerMoveStruct", 1)])
            assert list(regs["wPlayerMoveStruct"]) == [move], move  # MOVE_ANIM, read as an index


def test_frostbite_stats_and_residual(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        normal_sp_atk = int.from_bytes(game.read("wBattleMonSpclAtk", 2), "big")
        normal_before, normal_after = residual_hp_pair(game)
        assert normal_before == normal_after
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Status", b"\x20")  # FRZ bit means frostbite
        start_wild_battle(game)
        assert game.read("wBattleMonStatus") == b"\x20"
        frost_sp_atk = int.from_bytes(game.read("wBattleMonSpclAtk", 2), "big")
        assert frost_sp_atk == max(1, normal_sp_atk // 2)

        before, after = residual_hp_pair(game)
        maximum = int.from_bytes(game.read("wBattleMonMaxHP", 2), "big")
        assert before - after == max(1, maximum // 16), (before, after)


def test_resilience_blocks_frostbite_special_attack_drop(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["METAGROSS"], 0xFFFF])  # METAGROSS, Resilience
        game.write("wPartyMon1Species", [SPECIES["METAGROSS"]])
        game.write("wPartyMon1Status", b"\x20")  # FRZ / frostbite
        expected_sp_atk = int.from_bytes(game.read("wPartyMon1SpclAtk", 2), "big")
        start_wild_battle(game)

        assert game.read_species("wBattleMonSpecies") == SPECIES["METAGROSS"]
        assert game.read("wBattleMonStatus") == b"\x20"
        assert int.from_bytes(game.read("wBattleMonSpclAtk", 2), "big") == expected_sp_atk
        before, after = residual_hp_pair(game)
        maximum = int.from_bytes(game.read("wBattleMonMaxHP", 2), "big")
        assert before - after == max(1, maximum // 16)


def test_sand_stream_on_enemy_entry(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.hook("HandleSandStream")
        start_wild_battle(game, enemy_species=SPECIES["TYRANITAR"])
        assert game.read_species("wEnemyMonSpecies") == SPECIES["TYRANITAR"]
        assert "HandleSandStream" in game.hits
        assert game.read("wBattleWeather") == b"\x03"  # SANDSTORM
        assert game.read("wWeatherCount") == b"\xff"

        # Ability weather is permanent: turn ends never count it down.
        game.hook("HandleWeather")
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # first move
        game.until(lambda: "HandleWeather" in game.hits
                   and "BattleMenu" in game.hits,
                   limit=5000, button="a")
        assert game.read("wBattleWeather") == b"\x03"
        assert game.read("wWeatherCount") == b"\xff"


def test_swift_swim_changes_move_order_in_rain(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("GROWL"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game, enemy_species=SPECIES["OMASTAR"])  # OMASTAR, Swift Swim
        assert game.read_species("wEnemyMonSpecies") == SPECIES["OMASTAR"]
        game.write("wEnemyMonMoves", move_list("TACKLE"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\x00\x64")
        game.write("wEnemyMonSpeed", b"\x00\x4b")
        menu_state = game.save_state()
        order = []
        game.gb.hook_register(*game.symbol("Battle_EnemyFirst"),
                              lambda _: order.append("enemy"), None)
        game.gb.hook_register(*game.symbol("Battle_PlayerFirst"),
                              lambda _: order.append("player"), None)

        def first_action(weather):
            game.load_state(menu_state)
            game.write("wBattleWeather", bytes((weather,)))
            game.write("wWeatherCount", b"\x05")
            game.hits.discard("BattleMenu")
            order.clear()
            game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
            game.press("a", MENU_PRESS_FRAMES, 30)  # Growl, same priority as Tackle
            game.until(lambda: "BattleMenu" in game.hits,
                       limit=5000, button="a")
            return order.copy()

        clear_weather_order = first_action(0)
        rain_order = first_action(1)
        assert clear_weather_order[0] == "player"
        assert rain_order[0] == "enemy"  # Swift Swim


def test_choice_scarf_changes_move_order(town_state):
    with Game() as game:
        order = []
        game.gb.hook_register(*game.symbol("Battle_EnemyFirst"),
                              lambda _: order.append("enemy"), None)
        game.gb.hook_register(*game.symbol("Battle_PlayerFirst"),
                              lambda _: order.append("player"), None)

        # Supply the unmodified enemy Speed immediately before the game's
        # status/item initialization, rather than overwrite its final result.
        def enemy_speed(_):
            game.write("wEnemyMonSpeed", (120).to_bytes(2, "big"))

        game.gb.hook_register(*game.symbol("ApplyStatusEffectOnEnemyStats"),
                              enemy_speed, None)
        for item, speed, first in ((0, 100, "enemy"), (0xbc, 150, "player")):
            game.load_state(town_state)
            game.write("wPartyMon1Speed", (100).to_bytes(2, "big"))
            game.write("wPartyMon1Status", b"\x00")
            game.write("wPartyMon1Item", bytes((item,)))
            game.write("wPartyMon1Moves", move_list("GROWL"))
            game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
            start_wild_battle(game)
            assert int.from_bytes(game.read("wBattleMonSpeed", 2), "big") == speed
            assert int.from_bytes(game.read("wEnemyMonSpeed", 2), "big") == 120
            game.write("wEnemyMonMoves", move_list("GROWL"))
            game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
            game.hits.discard("BattleMenu")
            order.clear()
            game.press("a", MENU_PRESS_FRAMES, 30)
            game.press("a", MENU_PRESS_FRAMES, 30)
            game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
            assert order == [first], (item, order)



def test_salamence_intimidate_lowers_players_attack_on_entry(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.hook("HandleIntimidate")
        start_wild_battle(game, enemy_species=SPECIES["SALAMENCE"])
        assert game.read_species("wEnemyMonSpecies") == SPECIES["SALAMENCE"]
        assert "HandleIntimidate" in game.hits
        assert game.read("wPlayerAtkLevel") == b"\x06"


def test_grounded_ability_blocks_electric_attack(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("THUNDERBOLT"))
        game.write("wPartyMon1PP", b"\x0f\x00\x00\x00")
        start_wild_battle(game, enemy_species=SPECIES["JOLTEON"])  # Grounded
        assert game.read_species("wEnemyMonSpecies") == SPECIES["JOLTEON"]
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x00\x01")
        game.hook("HandleGrounded")
        game.hits.discard("BattleMenu")
        enemy_hp = game.read("wEnemyMonHP", 2)

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Thunderbolt
        game.until(lambda: "BattleMenu" in game.hits,
                   limit=5000, button="a")
        assert "HandleGrounded" in game.hits
        assert game.read("wBattleMonPP")[0] == 14
        assert game.read("wEnemyMonHP", 2) == enemy_hp


def test_mold_breaker_bypasses_grounded_immunity(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["HAXORUS"]])  # HAXORUS, Mold Breaker
        game.write("wPartyMon1Species", [SPECIES["HAXORUS"]])
        game.write("wPartyMon1Moves", move_list("THUNDERBOLT"))
        game.write("wPartyMon1PP", b"\x0f\x00\x00\x00")
        start_wild_battle(game, enemy_species=SPECIES["JOLTEON"])  # Grounded
        assert game.read_species("wBattleMonSpecies") == SPECIES["HAXORUS"]
        assert game.read_species("wEnemyMonSpecies") == SPECIES["JOLTEON"]
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x00\x01")
        game.hook("HandleGrounded")
        game.hits.discard("BattleMenu")
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Thunderbolt
        game.until(lambda: int.from_bytes(game.read("wEnemyMonHP", 2), "big") < enemy_hp,
                   limit=5000, button="a")
        assert "HandleGrounded" in game.hits


def test_trick_room_sets_five_turn_counter(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Give the lead mon a usable Trick Room as a deterministic battle fixture.
        game.write("wPartyMon1Moves", move_list("TRICK_ROOM"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert list(game.read("wBattleMonMoves")) == move_list("TRICK_ROOM", length=1)
        assert game.read("wTrickRoomCount") == b"\x00"

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Trick Room
        game.until(lambda: game.read("wTrickRoomCount") == b"\x05",
                   limit=5000, button="a")
        assert game.read("wTrickRoomCount") == b"\x05"


@pytest.mark.parametrize("item, remaining_turns", [(0, 4), (0xa2, 15)],
                         ids=["normal", "weather-rock"])
def test_snow_move_sets_and_advances_weather_duration(town_state, item, remaining_turns):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("SNOW"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        game.write("wPartyMon1Item", bytes((item,)))
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Snow
        game.until(lambda: "BattleMenu" in game.hits,
                   limit=5000, button="a")
        assert game.read("wBattleWeather") == b"\x04"  # WEATHER_SNOW
        assert game.read("wWeatherCount") == bytes((remaining_turns,))


def test_mystic_dance_raises_special_attack_and_speed(town_state):
    with Game() as game:
        game.load_state(town_state)
        # Give the lead mon a usable Mystic Dance as a deterministic fixture.
        game.write("wPartyMon1Moves", move_list("MYSTIC_DANCE"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert list(game.read("wBattleMonMoves")) == move_list("MYSTIC_DANCE", length=1)
        assert game.read("wPlayerSpdLevel") == b"\x07"
        assert game.read("wPlayerSAtkLevel") == b"\x07"

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Mystic Dance
        game.until(lambda: game.read("wPlayerSpdLevel") == b"\x08"
                   and game.read("wPlayerSAtkLevel") == b"\x08",
                   limit=5000, button="a")
        assert game.read("wPlayerSpdLevel") == b"\x08"
        assert game.read("wPlayerSAtkLevel") == b"\x08"


def test_protect_blocks_once_and_fails_when_repeated(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("TACKLE", "TACKLE", "TACKLE", "TACKLE"))  # TACKLE
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x01\x00")
        assert list(game.read("wBattleMonMoves")) == move_list("PROTECT", length=1)
        game.hits.discard("BattleMenu")

        def use_protect():
            game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
            game.press("a", MENU_PRESS_FRAMES, 30)  # Protect
            game.until(lambda: "BattleMenu" in game.hits,
                       limit=5000, button="a")
            game.hits.discard("BattleMenu")

        initial_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        use_protect()
        assert int.from_bytes(game.read("wBattleMonHP", 2), "big") == initial_hp
        assert game.read("wPlayerProtectCount") == b"\x01"

        use_protect()
        assert int.from_bytes(game.read("wBattleMonHP", 2), "big") < initial_hp
        assert game.read("wPlayerProtectCount") == b"\x00"


@pytest.mark.parametrize("quantity", [1, 2], ids=["last-ball", "remaining-stack"])
def test_master_ball_capture_adds_mon_to_party(town_state, quantity):
    with Game() as game:
        game.load_state(town_state)
        initial_party_count = game.read("wPartyCount")[0]
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", bytes((1, quantity, 0xff)))
        start_wild_battle(game)
        wild_species = game.read("wEnemyMonSpecies")[0]
        caught_start = game.symbol("wPokedexCaught")[1]
        caught_end = game.symbol("wEndPokedexCaught")[1]
        caught_before = bytes(game.gb.memory[1, caught_start:caught_end])
        game.write("wEnemyMonHP", b"\x00\x01")
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("PokeBallEffect.ThrowBallAnim")

        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits,
                   limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.press("a", MENU_PRESS_FRAMES, 30)  # Use
        game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits,
                   limit=2000, button="a")
        game.until(lambda: game.read("wPartyCount")[0] > initial_party_count,
                   limit=5000, button="a")
        # Registration precedes the nickname prompt and inventory decrement.
        game.until(lambda: game.read("wBattleMode") == b"\x00",
                   limit=6000, button="b")
        assert game.read("wNumBalls")[0] == (quantity > 1)
        if quantity == 1:
            assert game.read("wBalls") == b"\xff"
        else:
            assert game.read("wBalls", 3) == bytes((1, quantity - 1, 0xff))

        assert game.read("wPartyCount")[0] == initial_party_count + 1
        assert wild_species in game.read("wPartySpecies", 7)
        assert bytes(game.gb.memory[1, caught_start:caught_end]) != caught_before


def test_full_party_capture_stores_mon_in_pc(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", b"\x01\x01")  # one Master Ball
        party = game.read("wPartySpecies", 3)
        game.write("wPartySpecies", party + party)
        game.write("wPartyCount", b"\x06")
        # Populate every declared slot, not just the species list.
        struct_length = (game.symbol("wPartyMon2Species")[1]
                         - game.symbol("wPartyMon1Species")[1])
        for slot in range(4, 7):
            original = slot - 3
            game.write(f"wPartyMon{slot}Species",
                       game.read(f"wPartyMon{original}Species", struct_length))
        game.write("wPartySpecies", party + party + b"\xff")
        initial_box = game.read("sNewBox1Entries", 20)
        start_wild_battle(game)
        wild_species = game.read("wEnemyMonSpecies")[0]
        game.write("wEnemyMonHP", b"\x00\x01")
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("PokeBallEffect.ThrowBallAnim")
        game.hook("UpdateStorageBoxMonFromTemp")

        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits,
                   limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.press("a", MENU_PRESS_FRAMES, 30)  # Use
        game.until(lambda: "PokeBallEffect.ThrowBallAnim" in game.hits,
                   limit=2000, button="a")
        game.until(lambda: "UpdateStorageBoxMonFromTemp" in game.hits,
                   limit=5000, button="a")
        game.until(lambda: game.read("wBattleMode") == b"\x00",
                   limit=6000, button="b")

        assert game.read("wPartyCount") == b"\x06"
        assert game.read("sNewBox1Entries", 20) != initial_box
        assert game.read("wBufferMonSpecies") == bytes((wild_species,))


@pytest.mark.parametrize("substatus3", [0x20, 0x40],
                         ids=["underground", "flying"])
def test_ball_menu_quit_only_vs_semi_invulnerable_wild(town_state, substatus3):
    with Game() as game:
        game.load_state(town_state)
        game.write("wNumBalls", b"\x01")
        game.write("wBalls", b"\x01\x01\xff")  # one Master Ball
        start_wild_battle(game)
        game.write("wEnemySubStatus3", bytes((substatus3,)))
        game.hook("BattlePack.BallsPocketMenu")
        game.hook("TMHMSubmenu.NoUse")
        game.hook("PokeBallEffect")

        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattlePack.BallsPocketMenu" in game.hits,
                   limit=2000)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Master Ball
        game.until(lambda: "TMHMSubmenu.NoUse" in game.hits, limit=500)
        game.press("a", MENU_PRESS_FRAMES, 30)  # Quit (only option)
        game.press("b", MENU_PRESS_FRAMES, 60)  # leave pack
        assert "PokeBallEffect" not in game.hits
        assert game.read("wBalls", 3) == b"\x01\x01\xff"
        assert game.read("wBattleMode") == b"\x01"


def test_tyranitar_no_guard_hits_underground_target(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["TYRANITAR"]])
        game.write("wPartyMon1Species", [SPECIES["TYRANITAR"]])
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemySubStatus3", b"\x40")  # SUBSTATUS_UNDERGROUND
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: int.from_bytes(game.read("wEnemyMonHP", 2), "big")
                   < enemy_hp, limit=5000, button="a")
        assert int.from_bytes(game.read("wEnemyMonHP", 2), "big") < enemy_hp


def arm_trainer_ai_next_turn(game):
    """Run the next turn's AIChooseMove as a trainer's (first class, which
    enables AI_FINAL_ATTACK). This turn's choice was already made in wild mode:
    switching mode before it ends would leave the foe with no move."""

    def on_choose_move(_):
        game.write("wBattleMode", b"\x02")
        game.write("wTrainerClass", b"\x01")

    game.gb.hook_register(*game.symbol("AIChooseMove"), on_choose_move, None)


def test_trainer_ai_chooses_attack_when_player_can_ko(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        arm_trainer_ai_next_turn(game)
        # Put the stall move in the seeded random tie-break slot. The final
        # attack layer must raise its score so TACKLE wins instead.
        game.write("wEnemyMonMoves", move_list("TACKLE", "GROWL"))
        game.write("wEnemyMonPP", b"\x20\x20\x00\x00")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect, so the foe remains at KO range
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert list(game.read("wCurEnemyMove")) == move_list("TACKLE", length=1)  # TACKLE, not GROWL


def test_trainer_ai_attacks_instead_of_setting_up_before_ko(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        arm_trainer_ai_next_turn(game)
        game.write("wEnemyMonMoves", move_list("TACKLE", "SWORDS_DANCE"))
        game.write("wEnemyMonPP", b"\x20\x20\x00\x00")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert list(game.read("wCurEnemyMove")) == move_list("TACKLE", length=1)  # TACKLE, not setup


def test_trainer_ai_favors_recovery_at_critical_hp(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        arm_trainer_ai_next_turn(game)
        game.write("wEnemyMonMoves", move_list("RECOVER", "TACKLE"))
        game.write("wEnemyMonPP", b"\x20\x20\x00\x00")
        game.write("wEnemyMonHP", b"\x00\x01")
        game.hook("AI_Smart_Heal")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert "AI_Smart_Heal" in game.hits
        recover_score, tackle_score = game.read("wEnemyAIMoveScores", 2)
        assert recover_score < tackle_score, (recover_score, tackle_score)


TACKLE, STONE_EDGE, SURF, FIRE_BLAST, RETURN = (MOVES[m] for m in ("TACKLE", "STONE_EDGE", "SURF", "FIRE_BLAST", "RETURN"))
GROWL, SWORDS_DANCE, TOXIC = (MOVES[m] for m in ("GROWL", "SWORDS_DANCE", "TOXIC"))
NORMAL, FIGHTING, GRASS = 0x00, 0x01, 0x16
MSIM_MAX_TURNS = 32


def trainer_ai_turn(town_state, enemy_moves, *, enemy_type=FIGHTING,
                    player_type=NORMAL, player_moves=(GROWL,), hp=None,
                    on_choose=None, hooks=()):
    """The trainer AI's (1-on-1 sim) choice of enemy_moves. Turn 1 is a
    Protect (its foe's move was picked in wild mode); as turn 2's choice
    starts, both sides get the given types, the player's mon player_moves
    (None: its own; in the sim Protect would stop a hit) and hp, and
    on_choose(game) runs. hooks: (symbol, callback(game)). Returns the
    choice and the first-turn damage the sim gives each attack."""
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", list(enemy_moves) + [0] * (4 - len(enemy_moves)))
        game.write("wEnemyMonPP", bytes(10 for _ in enemy_moves).ljust(4, b"\x00"))
        own_moves = game.read("wBattleMonMoves", 4)

        def on_choose_move(_):
            game.write("wBattleMode", b"\x02")
            game.write("wTrainerClass", b"\x01")
            game.write("wEnemyMonType", bytes((enemy_type, enemy_type)))
            game.write("wBattleMonType", bytes((player_type, player_type)))
            moves = own_moves if player_moves is None else list(player_moves) + [0] * (4 - len(player_moves))
            game.write("wBattleMonMoves", moves)
            game.write("wBattleMonPP", bytes(20 if m else 0 for m in moves))
            if hp is not None:
                game.write("wBattleMonHP", hp.to_bytes(2, "big"))
            if on_choose:
                on_choose(game)

        damage = {}

        def on_run(_):
            move = game.read("wEnemyMoveStruct")[0]
            damage.setdefault(move, int.from_bytes(game.read("wMSimT1Dmg", 2), "big"))

        game.gb.hook_register(*game.symbol("AIChooseMove"), on_choose_move, None)
        game.gb.hook_register(*game.symbol("MSim_EvalSlotFree.run"), on_run, None)
        for name, callback in hooks:
            game.gb.hook_register(*game.symbol(name), lambda _, cb=callback: cb(game), None)
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        return game.read("wCurEnemyMove")[0], damage


def fixed_stats(game):
    """Both sides' levels and stats, the same whatever wild mon the RNG gave, so a
    calibration run and the run it calibrates face the same numbers."""
    word = lambda value: value.to_bytes(2, "big")  # noqa: E731
    game.write("wEnemyMonLevel", b"\x32")
    game.write("wBattleMonLevel", b"\x32")
    for name, value in (("Attack", 120), ("Defense", 100), ("Speed", 100), ("SpclAtk", 120), ("SpclDef", 100)):
        game.write(f"wEnemyMon{name}", word(value))
        game.write(f"wBattleMon{name}", word(value - 20))
    for name, value in (("Attack", 120), ("Defense", 100), ("Speed", 100), ("SpAtk", 120), ("SpDef", 100)):
        game.write(f"wEnemy{name}", word(value))
        game.write(f"wPlayer{name}", word(value - 20))
    game.write("wBattleMonMaxHP", word(400))


def ko_calibration(town_state, moves, **kwargs):
    """The sim's first-turn damage of each of the two attacks."""
    _, damage = trainer_ai_turn(town_state, moves, **kwargs)
    assert all(move in damage for move in moves), damage
    return [damage[move] for move in moves]


def test_trainer_ai_prefers_quicker_win_over_sure_hit(town_state):
    # Tackle (100%) and Stone Edge (90%, 2.5x the power; both neutral, no
    # STAB) both win against Growl. Stone Edge knocks out now; Tackle only
    # wins next turn (with Stone Edge): the quicker win must come first.
    moves = (TACKLE, STONE_EDGE)
    tackle, stone_edge = ko_calibration(town_state, moves, hp=400, on_choose=fixed_stats)
    assert tackle < stone_edge, (tackle, stone_edge)
    choice, _ = trainer_ai_turn(town_state, moves, hp=tackle + 1, on_choose=fixed_stats)
    assert choice == STONE_EDGE


def test_trainer_ai_prefers_sure_hit_when_both_ko_now(town_state):
    # Both knock out now (as quick): the move that can't miss wins.
    moves = (TACKLE, STONE_EDGE)
    tackle, _ = ko_calibration(town_state, moves, hp=400, on_choose=fixed_stats)
    choice, _ = trainer_ai_turn(town_state, moves, hp=tackle, on_choose=fixed_stats)
    assert choice == TACKLE


@pytest.mark.parametrize("ko_now", [True, False])
def test_trainer_ai_super_effective_ko_beats_resisted_sure_hit(town_state, ko_now):
    # A Grass mon: Surf (100%) is resisted, Fire Blast (85%) super effective
    # (no STAB for either). When only Fire Blast knocks out now, it comes
    # first; when both do, the sure hit does.
    moves = (SURF, FIRE_BLAST)
    types = dict(enemy_type=NORMAL, player_type=GRASS, on_choose=fixed_stats)
    surf, fire_blast = ko_calibration(town_state, moves, hp=400, **types)
    assert surf < fire_blast, (surf, fire_blast)
    hp = surf + 1 if ko_now else surf
    choice, _ = trainer_ai_turn(town_state, moves, hp=hp, **types)
    assert choice == (FIRE_BLAST if ko_now else SURF)


def test_sim_boost_plan_counts_its_set_up_turns(town_state):
    # The player's mon at 999 HP, the foe's at 200: no attack wins in time,
    # so the sim plays out Swords Dance plans. The fight after N boosts
    # starts on turn N + 1, so MSim_RunOn must start with MSIM_MAX_TURNS - N
    # turns left.
    def bulky(game):
        for side, hp in (("wBattleMon", b"\x03\xe7"), ("wEnemyMon", b"\x00\xc8")):
            game.write(f"{side}HP", hp)
            game.write(f"{side}MaxHP", hp)

    fights = []

    def on_fight(game):
        fights.append((game.read("wMSimTurns")[0], game.read("wMSimBoostsPlanned")[0],
                       game.read("wMSimBoostsLeft")[0]))

    trainer_ai_turn(town_state, (SWORDS_DANCE, TACKLE), player_moves=None,
                    on_choose=bulky, hooks=[("MSim_RunBoostPlans.fight", on_fight)])
    after_boosts = [(turns, planned) for turns, planned, left in fights if left == 0]
    assert after_boosts, fights
    for turns, planned in after_boosts:
        assert turns == MSIM_MAX_TURNS - planned, fights


def test_sim_status_move_hit_chance_uses_its_own_run_turns(town_state):
    # Toxic (90%) is the only move and wins against Growl. Its hit chance
    # (MSim_AllHitChance) must use the turns of its own winning run, not
    # what an earlier run left in wMSimRunTurns (stale: 0 here).
    calls = []

    def on_all_hit_chance(game):
        calls.append((game.read("wEnemyMoveStruct")[0], game.read("wMSimRunTurns")[0],
                      game.read("wMSimTurns")[0]))

    choice, _ = trainer_ai_turn(
        town_state, (TOXIC,), enemy_type=NORMAL,
        on_choose=lambda game: game.write("wMSimRunTurns", b"\x00"),
        hooks=[("MSim_AllHitChance", on_all_hit_chance)])
    assert choice == TOXIC
    toxic = [call for call in calls if call[0] == TOXIC]
    assert toxic, calls
    for _, run_turns, turns in toxic:
        assert run_turns == turns, calls


def test_ai_return_uses_happiness_power(town_state):
    # Enemy Return: at max happiness (255 -> 102 power) it out-damages Tackle
    # and wins a 1HKO race; at 0 happiness (1 power) Tackle out-damages it.
    _, dmg_max = trainer_ai_turn(
        town_state, (RETURN, TACKLE), enemy_type=NORMAL,
        on_choose=lambda game: game.write("wEnemyMonHappiness", b"\xff"))
    assert dmg_max[RETURN] > dmg_max[TACKLE], dmg_max
    choice_max, _ = trainer_ai_turn(
        town_state, (RETURN, TACKLE), enemy_type=NORMAL,
        hp=dmg_max[TACKLE] + 1,
        on_choose=lambda game: game.write("wEnemyMonHappiness", b"\xff"))
    assert choice_max == RETURN

    _, dmg_min = trainer_ai_turn(
        town_state, (RETURN, TACKLE), enemy_type=NORMAL,
        on_choose=lambda game: game.write("wEnemyMonHappiness", b"\x00"))
    assert dmg_min[RETURN] < dmg_min[TACKLE], dmg_min
    choice_min, _ = trainer_ai_turn(
        town_state, (RETURN, TACKLE), enemy_type=NORMAL,
        hp=dmg_min[TACKLE],
        on_choose=lambda game: game.write("wEnemyMonHappiness", b"\x00"))
    assert choice_min == TACKLE

    # Player Return evaluated by AI damage race scales with wBattleMonHappiness.
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMonMoves", [RETURN, 0, 0, 0])
        game.write("wBattleMonPP", b"\x14\x00\x00\x00")
        game.write("wBattleMonHappiness", b"\xff")
        call_rom_routine(game, "DamageRace_PlayerMaxDamage")
        player_max = (game.gb.register_file.B << 8) | game.gb.register_file.C

        game.write("wBattleMonHappiness", b"\x00")
        call_rom_routine(game, "DamageRace_PlayerMaxDamage")
        player_min = (game.gb.register_file.B << 8) | game.gb.register_file.C

        assert player_max > player_min * 2, (player_max, player_min)


@pytest.mark.parametrize("happiness, scores", [
    (0x00, (0x33, 0x32)),   # weak Return is discouraged; Tackle is the best
    (0xFF, (0x32, 0x33)),   # strong Return is the best; Tackle is discouraged
])
def test_ai_aggressive_discourages_return_by_happiness_damage(town_state, happiness, scores):
    # Return's base power is 1 but its real power is from happiness; AI_Aggressive
    # must rank it by damage, not skip it as a fixed-damage placeholder.
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [RETURN, TACKLE, 0, 0])
        game.write("wEnemyMonHappiness", bytes((happiness,)))
        game.write("wEnemyMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        call_rom_routine(game, "AI_Aggressive")
        assert tuple(game.read("wEnemyAIMoveScores", 2)) == scores


def test_ai_speed_down_score_tracks_relative_speed(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        score_address = game.symbol("wEnemyAIMoveScores")[1]
        game.write("wBattleMonSpeed", b"\x00\x64")
        game.write("wEnemyMonSpeed", b"\x00\x32")
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        call_rom_routine(game, "AI_Smart_SpeedDownHit", hl=score_address)
        slower_ai_score = game.read("wEnemyAIMoveScores", 1)[0]
        assert slower_ai_score < 0x32

        game.write("wEnemyMonSpeed", b"\x00\xc8")
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        call_rom_routine(game, "AI_Smart_SpeedDownHit", hl=score_address)
        faster_ai_score = game.read("wEnemyAIMoveScores", 1)[0]
        assert faster_ai_score == 0x32


def test_trainer_ai_requests_switch_after_accuracy_falls(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")  # trainer AI
        game.write("wEnemyAccLevel", b"\x07")
        game.write("wEnemyIsSwitching", b"\x00")
        call_rom_routine(game, "AI_Smart_Switch")
        assert game.read("wEnemyIsSwitching") == b"\x00"

        game.write("wEnemyAccLevel", b"\x05")  # -2 Accuracy
        call_rom_routine(game, "AI_Smart_Switch")
        assert game.read("wEnemyIsSwitching") == b"\x01"


ROOT = Path(__file__).resolve().parents[2]


def const_value(rel_path, name):
    """The value of `const name` in a const_def list of rel_path."""
    import re
    value = 0
    for line in (ROOT / rel_path).read_text(encoding="utf-8").splitlines():
        if m := re.match(r"^\s*const_def(?:\s+(\d+))?", line):
            value = int(m.group(1)) if m.group(1) else 0
        elif m := re.match(r"^\s*const_skip(?:\s+(\d+))?", line):
            value += int(m.group(1)) if m.group(1) else 1
        elif m := re.match(r"^\s*const\s+([A-Z0-9_]+)\b", line):
            if m.group(1) == name:
                return value
            value += 1
    raise KeyError(name)


def move_id(name):
    return const_value("constants/move_constants.asm", name)


def test_defog_clears_screen_bits_and_counters(town_state):
    # Defog must clear the Reflect/Light Screen/Safeguard/Mist bits too, not
    # only their counters: a set bit with a zero counter ticks 0 -> 255 turns.
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [GROWL, 0, 0, 0])
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [move_id("DEFOG"), 0, 0, 0])
        game.write("wEnemyMonPP", b"\x10\x00\x00\x00")
        game.write("wPlayerScreens", b"\xff\xff")
        game.write("wPlayerSafeguardCount", b"\x05" * 8)
        game.hook("BattleCommand_Defog")
        game.hits.discard("BattleMenu")
        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Growl
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert "BattleCommand_Defog" in game.hits
        assert game.read("wPlayerScreens", 2) == b"\x00\x00"
        assert game.read("wPlayerSafeguardCount", 8) == b"\x00" * 8


SPIKES_BIT, REFLECT_BIT = 0x01, 0x10


@pytest.mark.parametrize("player, enemy, party, score", [
    (0, REFLECT_BIT, 1, 0x38),              # its own Reflect would go
    (REFLECT_BIT, 0, 2, 0x30),              # the player's Reflect goes
    (0, SPIKES_BIT, 2, 0x30),               # hazards on its own side
    (0, 0, 2, 0x38),                        # nothing to clear
    (SPIKES_BIT, SPIKES_BIT, 1, 0x30),      # its Spikes are worthless now
    (SPIKES_BIT, SPIKES_BIT, 2, 0x38),      # its Spikes still matter
    (SPIKES_BIT, 0, 1, 0x38),               # only its own hazards would go
])
def test_ai_defog_reads_own_side(town_state, player, enemy, party, score):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        score_address = game.symbol("wEnemyAIMoveScores")[1]
        game.write("wPlayerScreens", bytes((player, enemy)))
        game.write("wPartyCount", bytes((party,)))
        game.write("wCurBattleMon", b"\x00")
        game.write("wPartyMon2HP", b"\x00\x10")
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        call_rom_routine(game, "AI_Smart_Defog", hl=score_address)
        assert game.read("wEnemyAIMoveScores")[0] == score


GHOST = 0x08


def ai_layer_score(town_state, routine, setup, *, move=None):
    """Score (from 0x32) one AI_Smart handler gives the move in slot 1,
    after setup(game) in a fresh wild battle. move: loaded into
    wEnemyMoveStruct first, as the AI_Smart dispatch loop does."""
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        score_address = game.symbol("wEnemyAIMoveScores")[1]
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        setup(game)
        if move is not None:
            game.write("wEnemyMonMoves", [move, 0, 0, 0])
            call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move))
        call_rom_routine(game, routine, hl=score_address)
        return game.read("wEnemyAIMoveScores")[0]


def set_hp(game, side, hp, max_hp):
    game.write(f"{side}HP", hp.to_bytes(2, "big"))
    game.write(f"{side}MaxHP", max_hp.to_bytes(2, "big"))


def give_ot_backup(game, alive):
    game.write("wOTPartyCount", b"\x02")
    game.write("wCurOTMon", b"\x00")
    game.write("wOTPartyMon2HP", b"\x00\x10" if alive else b"\x00\x00")


@pytest.mark.parametrize("hp, backup, substitute, score", [
    (40, True, False, 0x36),    # faints itself: discouraged
    (40, False, False, 0x46),   # its last pokemon would faint
    (100, True, True, 0x46),    # fails through a Substitute
    (60, True, False, 0x32),    # survives, not the player's first turn
])
def test_ai_ghost_curse_avoids_fainting_itself(town_state, hp, backup, substitute, score):
    def setup(game):
        game.write("wEnemyMonType", bytes((GHOST, GHOST)))
        set_hp(game, "wEnemyMon", hp, 100)
        give_ot_backup(game, backup)
        game.write("wPlayerSubStatus1", b"\x00")
        game.write("wPlayerSubStatus4", b"\x10" if substitute else b"\x00")
        game.write("wPlayerTurnsTaken", b"\x01")
        game.write("wPartyCount", b"\x02")
        game.write("wCurBattleMon", b"\x00")
        game.write("wPartyMon2HP", b"\x00\x10")
    assert ai_layer_score(town_state, "AI_Smart_Curse", setup) == score


RECOVER, REST = move_id("RECOVER"), move_id("REST")


@pytest.mark.parametrize("move, hp, toxic, score", [
    (RECOVER, 20, 0, 0x2E),       # at 1/4 HP or less: heal
    (RECOVER, 40, 0, 0x36),       # between 1/4 and 1/2, no threat: wait
    (RECOVER, 20, 4, 0x36),       # badly poisoned: Recover doesn't cure it
    (RECOVER, 20, 1, 0x2E),       # Toxic's damage still small: worth a heal
    (REST, 20, 4, 0x2E),          # Rest cures the poison
])
def test_ai_heal_thresholds(town_state, move, hp, toxic, score):
    def setup(game):
        set_hp(game, "wEnemyMon", hp, 100)
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemyEvaLevel", b"\x07")
        game.write("wEnemySubStatus5", b"\x01" if toxic else b"\x00")
        game.write("wEnemyToxicCount", bytes((toxic,)))
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
    assert ai_layer_score(town_state, "AI_Smart_Heal", setup, move=move) == score


def should_ai_boost(town_state, setup, move=SWORDS_DANCE):
    """ShouldAIBoost's carry, and the move left in wEnemyMoveStruct."""
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonItem", b"\x00")
        game.write("wLastPlayerMove", b"\x00")
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wPlayerSubStatus4", b"\x00")
        game.write("wEnemyMonMoves", [move, TACKLE, 0, 0])
        setup(game)
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move))
        call_rom_routine(game, "ShouldAIBoost", hl=game.symbol("wEnemyAIMoveScores")[1])
        carry = bool(game.gb.register_file.F & 0x10)
        return carry, game.read("wEnemyMoveStruct")[0]  # read as an index


def test_should_ai_boost_keeps_the_move_struct(town_state):
    # At +1 Attack against a special attacker it checks the mutual 2HKO,
    # which loads Tackle into wEnemyMoveStruct: the caller's move must be back.
    def setup(game):
        game.write("wEnemyAtkLevel", b"\x08")
        game.write("wBattleMonAttack", b"\x00\x0a")
        game.write("wBattleMonSpclAtk", b"\x00\x32")
        set_hp(game, "wBattleMon", 999, 999)
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
    _, move = should_ai_boost(town_state, setup)
    assert move == SWORDS_DANCE


@pytest.mark.parametrize("sleep, boost", [(1, False), (2, False), (3, True)])
def test_should_ai_boost_while_player_sleeps_long_enough(town_state, sleep, boost):
    # The player moves first and could 2HKO it: it boosts only while the
    # player sleeps for more than its next two turns.
    def setup(game):
        game.write("wEnemyAtkLevel", b"\x07")
        game.write("wEnemySAtkLevel", b"\x07")
        game.write("wBattleMonStatus", bytes((sleep,)))
        game.write("wBattleMonSpeed", b"\x00\xc8")
        game.write("wEnemyMonSpeed", b"\x00\x0a")
        set_hp(game, "wEnemyMon", 1, 100)
        game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
    carry, _ = should_ai_boost(town_state, setup)
    assert carry == boost


FIRE = 0x14


@pytest.mark.parametrize("enemy_type, move, score", [
    (GHOST, TACKLE, 12),    # no effect
    (GRASS, SURF, 11),      # not very effective
    (NORMAL, TACKLE, 10),   # neutral
    (FIRE, SURF, 9),        # super effective
])
def test_player_move_type_matchups(town_state, enemy_type, move, score):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonType", bytes((enemy_type, enemy_type)))
        game.write("wBattleMonMoves", [GROWL, move, 0, 0])
        game.write("wPlayerUsedMoves", b"\x00\x00\x00\x00")
        call_rom_routine(game, "CheckPlayerMoveTypeMatchups")
        assert game.read("wEnemyAISwitchScore")[0] == score


def test_ai_mean_look_avoided_when_player_can_ko(town_state):
    def setup(game):
        game.write("wEnemySubStatus5", b"\x00")
        game.write("wPartyCount", b"\x02")
        game.write("wCurBattleMon", b"\x00")
        game.write("wPartyMon2HP", b"\x00\x10")
        game.write("wEnemyMonItem", b"\x00")
        game.write("wLastPlayerMove", b"\x00")
        game.write("wBattleMonSpeed", b"\x00\x0a")
        game.write("wEnemyMonSpeed", b"\x00\xc8")
        set_hp(game, "wEnemyMon", 1, 100)
        game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
    assert ai_layer_score(town_state, "AI_Smart_MeanLook", setup,
                          move=move_id("MEAN_LOOK")) == 0x32 + 20


PAR_BIT = 0x40


def clear_player_guards(game):
    game.write("wPlayerSubStatus3", b"\x00")
    game.write("wPlayerSubStatus4", b"\x00")
    game.write("wPlayerScreens", b"\x00\x00")
    game.write("wBattleMonType", bytes((NORMAL, NORMAL)))


@pytest.mark.parametrize("status, score", [(PAR_BIT, 0x30), (0, 0x32)])
def test_ai_confuse_favoured_on_paralyzed_player(town_state, status, score):
    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonStatus", bytes((status,)))
        set_hp(game, "wBattleMon", 100, 100)
    assert ai_layer_score(town_state, "AI_Smart_Confuse", setup,
                          move=move_id("CONFUSE_RAY")) == score


@pytest.mark.parametrize("move", ["STUN_SPORE", "THUNDER_WAVE"])
def test_ai_paralyze_prioritised_when_slower(town_state, move):
    # Slower, against a healthy target with no status: Thunder Wave and
    # Stun Spore get the big bonus (with any number of status moves).
    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonStatus", b"\x00")
        game.write("wTrickRoomCount", b"\x00")
        game.write("wBattleMonSpeed", b"\x00\xc8")
        game.write("wEnemyMonSpeed", b"\x00\x0a")
        game.write("wEnemyMonItem", b"\x00")
    assert ai_layer_score(town_state, "AI_Smart_Paralyze", setup,
                          move=move_id(move)) == 0x32 - 20


@pytest.mark.parametrize("item, def_level, score", [
    ("NO_ITEM", 7, 0x32 - 12),      # faster, not boosted yet
    ("NO_ITEM", 9, 0x36),           # faster, at +2 already: stop
    ("CHOICE_BAND", 7, 0x36),       # Choice-locked
])
def test_ai_barrier_choice_and_cap(town_state, item, def_level, score):
    item_id = const_value("constants/item_constants.asm", item)

    def setup(game):
        game.write("wEnemyMonItem", bytes((item_id,)))
        game.write("wEnemyDefLevel", bytes((def_level,)))
        game.write("wEnemySDefLevel", bytes((def_level,)))
        game.write("wPlayerAtkLevel", b"\x07")
        game.write("wPlayerSAtkLevel", b"\x07")
        game.write("wBattleMonSpeed", b"\x00\x0a")
        game.write("wEnemyMonSpeed", b"\x00\xc8")
    assert ai_layer_score(town_state, "AI_Smart_Barrier", setup,
                          move=move_id("BARRIER")) == score


def test_ai_hyper_beam_used_when_it_knocks_out(town_state):
    # The score pointer must survive the Overdrive check.
    def setup(game):
        set_hp(game, "wBattleMon", 1, 100)
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
    assert ai_layer_score(town_state, "AI_Smart_HyperBeam", setup,
                          move=move_id("HYPER_BEAM")) == 0x32 - 10


@pytest.mark.parametrize("status, player_type", [(PAR_BIT, NORMAL), (0, FIRE)])
def test_ai_burn_hit_not_discouraged_when_burn_cant_land(town_state, status, player_type):
    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonType", bytes((player_type, player_type)))
        game.write("wBattleMonStatus", bytes((status,)))
    assert ai_layer_score(town_state, "AI_Smart_BurnTarget", setup,
                          move=move_id("FLAMETHROWER")) == 0x32


HIDDEN_POWER = move_id("HIDDEN_POWER")
WATER, ICE = 0x15, 0x19


def test_ai_move_load_gives_hidden_power_its_type(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonHiddenPowerType", bytes((ICE,)))
        game.write("wBattleMonHiddenPowerType", bytes((FIRE,)))
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(HIDDEN_POWER))
        assert game.read("wEnemyMoveStruct", 4)[3] == ICE | 0x80
        call_rom_routine(game, "AIGetPlayerMove", a=game.move_id(HIDDEN_POWER))
        assert game.read("wPlayerMoveStruct", 4)[3] == FIRE | 0x80
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(TACKLE))
        assert game.read("wEnemyMoveStruct", 4)[3] == NORMAL | 0x40


def test_sim_hidden_power_damage_uses_its_type(town_state):
    # Against a Grass mon, Fire Hidden Power hits 4x as hard as Water.
    def hp_type(t):
        return lambda game: game.write("wEnemyMonHiddenPowerType", bytes((t,)))
    _, fire = trainer_ai_turn(town_state, (HIDDEN_POWER, TACKLE), enemy_type=NORMAL,
                              player_type=GRASS, on_choose=hp_type(FIRE))
    _, water = trainer_ai_turn(town_state, (HIDDEN_POWER, TACKLE), enemy_type=NORMAL,
                               player_type=GRASS, on_choose=hp_type(WATER))
    assert fire[HIDDEN_POWER] > 3 * water[HIDDEN_POWER] > 0, (fire, water)


def test_two_hit_ko_checks_count_exact_damage(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wCriticalHit", b"\x00")
        game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
        game.write("wEnemyMonMoves", [TACKLE, 0, 0, 0])

        def carry(routine):
            call_rom_routine(game, routine)
            return bool(game.gb.register_file.F & 0x10)

        def doubled(routine, side):
            set_hp(game, side, 999, 999)
            carry(routine)
            return int.from_bytes(game.read("wCurDamage", 2), "big")

        # the player's strongest roll: exactly lethal counts
        two_hits = doubled("CanPlayer2HKO", "wEnemyMon")
        set_hp(game, "wEnemyMon", two_hits, 999)
        assert carry("CanPlayer2HKO")
        set_hp(game, "wEnemyMon", two_hits + 1, 999)
        assert not carry("CanPlayer2HKO")

        # its own lowest roll, as CanAIKO
        two_hits = doubled("CanAI2HKO", "wBattleMon")
        lowest = two_hits * (85 * 255 // 100 + 1) // 255  # (85 percent + 1) / 100 percent
        set_hp(game, "wBattleMon", lowest, 999)
        assert carry("CanAI2HKO")
        set_hp(game, "wBattleMon", lowest + 1, 999)
        assert not carry("CanAI2HKO")


@pytest.mark.parametrize("damage, expected", [
    (500, 100),         # overkill: a critical hit adds nothing
    (64, 68),           # +1 critical stage (Slash): 17/16
])
def test_ai_expected_damage_caps_after_crits(town_state, damage, expected):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemySubStatus4", b"\x00")
        set_hp(game, "wBattleMon", 100, 100)
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move_id("SLASH")))
        game.write("wCurDamage", damage.to_bytes(2, "big"))
        call_rom_routine(game, "AI_ExpectedDamage")
        assert int.from_bytes(game.read("wCurDamage", 2), "big") == expected


@pytest.mark.parametrize("player_omastar, trick_room, enemy_speed, faster", [
    (False, 0, 101, True),   # its Swift Swim doubles its Speed
    (False, 0, 99, False),   # twice its Speed is still slower
    (True, 0, 101, False),   # both: the slower one stays slower
    (False, 3, 101, False),  # Trick Room: the doubled Speed counts
    (False, 3, 99, True),
])
def test_ai_speed_check_weather_abilities(town_state, player_omastar, trick_room,
                                         enemy_speed, faster):
    omastar = const_value("constants/pokemon_constants.asm", "OMASTAR")
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleWeather", b"\x01")  # WEATHER_RAIN
        game.write("wEnemyMonSpecies", [omastar])
        if player_omastar:
            game.write("wBattleMonSpecies", [omastar])
        game.write("wEnemyMonStatus", b"\x00")
        game.write("wBattleMonStatus", b"\x00")
        game.write("wPlayerSpdLevel", b"\x07")
        game.write("wEnemySpdLevel", b"\x07")
        game.write("wTrickRoomCount", bytes((trick_room,)))
        game.write("wBattleMonSpeed", b"\x00\xc8")
        game.write("wEnemyMonSpeed", bytes((0, enemy_speed)))
        call_rom_routine(game, "DoesAIOutSpeedPlayer")
        assert bool(game.gb.register_file.F & 0x10) == faster


@pytest.mark.parametrize("routine, last, score", [
    ("AI_Smart_MirrorCoat", SURF, 0x28),
    ("AI_Smart_MirrorCoat", GROWL, 0x32),   # a status move isn't special
    ("AI_Smart_MirrorCoat", 0, 0x32),       # no last move
    ("AI_Smart_Counter", TACKLE, 0x28),
    ("AI_Smart_Counter", GROWL, 0x32),
    ("AI_Smart_Counter", 0, 0x32),
])
def test_ai_counter_mirror_coat_read_last_attack(town_state, routine, last, score):
    def setup(game):
        game.write("wLastPlayerCounterMove", [last])
        # its first Random (81) clears the 10% roll that leaves the score alone
        game.write_raw("hRandomState", b"\x12\x34\x56\x78")
    assert ai_layer_score(town_state, routine, setup) == score


@pytest.mark.parametrize("item, discouraged", [("LEFTOVERS", False), ("NO_ITEM", True)])
def test_ai_knock_off_any_held_item(town_state, item, discouraged):
    item_id = const_value("constants/item_constants.asm", item)

    def setup(game):
        game.write("wBattleMonItem", bytes((item_id,)))
    score = ai_layer_score(town_state, "AI_Smart_KnockOff", setup,
                           move=move_id("KNOCK_OFF"))
    assert score == 0x33 if discouraged else score in (0x31, 0x32)


STEEL = 0x09


@pytest.mark.parametrize("last, enemy_type, score", [
    (TACKLE, STEEL, 0x2F),   # resisted: lock it in
    (SURF, FIRE, 0x35),      # super effective: never
])
def test_ai_encore_by_last_move_matchup(town_state, last, enemy_type, score):
    def setup(game):
        game.write("wEnemyMonType", bytes((enemy_type, enemy_type)))
        game.write("wLastPlayerMove", [last])
        game.write("wLastPlayerCounterMove", [last])
        game.write("wPlayerSubStatus5", b"\x00")
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wPlayerSubStatus4", b"\x00")
        game.write("wEnemyMonItem", b"\x00")
        game.write("wBattleMonSpeed", b"\x00\x0a")
        game.write("wEnemyMonSpeed", b"\x00\xc8")
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
    assert ai_layer_score(town_state, "AI_Smart_Encore", setup,
                          move=move_id("ENCORE")) == score


def test_ai_smart_dispatches_each_move_by_its_own_effect(town_state):
    # A full-HP Gale Wings Pidgeot, slower and in KO range: its Wing Attack's
    # priority check looks for Protect (loading its other moves). The
    # dispatch must still score slot 1 as Wing Attack, not as Swords Dance.
    pidgeot = const_value("constants/pokemon_constants.asm", "PIDGEOT")
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")
        game.write("wEnemyMonSpecies", [pidgeot])
        game.write("wEnemyMonMoves", [move_id("WING_ATTACK"), SWORDS_DANCE, 0, 0])
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemyProtectCount", b"\x00")
        game.write("wEnemyTauntCount", b"\x00")
        set_hp(game, "wEnemyMon", 1, 1)
        set_hp(game, "wBattleMon", 999, 999)
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wBattleMonSpeed", b"\x00\xc8")
        game.write("wEnemyMonSpeed", b"\x00\x0a")
        game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        calls = []
        game.gb.hook_register(*game.symbol("AI_Smart_SwordsDance"),
                              lambda _: calls.append(1), None)
        game.gb.hook_register(*game.symbol("AI_Smart_PriorityHit"),
                              lambda _: calls.append(0), None)
        call_rom_routine(game, "AI_Smart")
        assert calls == [0, 1], calls


def test_encored_enemy_uses_its_locked_moves_slot(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [TACKLE, GROWL, SURF, 0])
        game.write("wLastEnemyMove", [SURF])
        game.write("wCurEnemyMoveNum", b"\x00")
        call_rom_routine(game, "SetEncoredEnemyMoveNum")
        assert game.move_index(game.gb.register_file.A) == SURF
        assert game.read("wCurEnemyMoveNum")[0] == 2


def test_ai_layers_ignore_last_turns_critical_hit(town_state):
    seen = []
    trainer_ai_turn(town_state, (TACKLE,),
                    on_choose=lambda game: game.write("wCriticalHit", b"\x01"),
                    hooks=[("AI_Basic", lambda game: seen.append(game.read("wCriticalHit")[0]))])
    assert seen and all(v == 0 for v in seen), seen


@pytest.mark.parametrize("status, score", [(0, 0x32), (PAR_BIT, 0x34)])
def test_ai_sleep_move_not_discouraged_when_it_can_land(town_state, status, score):
    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonStatus", bytes((status,)))
        game.write("wEnemyMonMoves", [move_id("HYPNOSIS"), TACKLE, 0, 0])
    assert ai_layer_score(town_state, "AI_Smart_Sleep", setup,
                          move=move_id("HYPNOSIS")) == score


@pytest.mark.parametrize("status, enemy_speed, score", [
    (PAR_BIT, 0x0a, 0x30),   # slower and paralyzed: Trick Room still helps
    (0, 0xc8, 0x38),         # faster: it would become slower
])
def test_ai_trick_room_ignores_agility_rules(town_state, status, enemy_speed, score):
    def setup(game):
        game.write("wTrickRoomCount", b"\x00")
        game.write("wEnemyMonStatus", bytes((status,)))
        game.write("wEnemySpdLevel", b"\x09")
        game.write("wBattleMonSpeed", b"\x00\x64")
        game.write("wEnemyMonSpeed", bytes((0, enemy_speed)))
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
    assert ai_layer_score(town_state, "AI_Smart_TrickRoom", setup,
                          move=move_id("TRICK_ROOM")) == score


def test_ai_taunt_not_stopped_by_safeguard(town_state):
    def score(safeguard):
        def setup(game):
            game.write("wPlayerTauntCount", b"\x00")
            game.write("wPlayerScreens", bytes((0x04 if safeguard else 0,)))
            game.write("wBattleMonMoves", [move_id("RECOVER"), 0, 0, 0])
            set_hp(game, "wBattleMon", 999, 999)
            set_hp(game, "wEnemyMon", 999, 999)
        return ai_layer_score(town_state, "AI_Smart_Taunt", setup,
                              move=move_id("TAUNT"))
    assert score(True) == score(False) < 0x32


@pytest.mark.parametrize("enemy_speed, rolls", [(0x0a, True), (0xc8, False)])
def test_ai_avalanche_only_when_slower(town_state, enemy_speed, rolls):
    reached = []

    def setup(game):
        set_hp(game, "wEnemyMon", 999, 999)
        game.write("wLastPlayerCounterMove", [TACKLE])
        game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
        game.write("wBattleMonSpeed", b"\x00\x64")
        game.write("wEnemyMonSpeed", bytes((0, enemy_speed)))
        game.gb.hook_register(*game.symbol("AI_80_20"),
                              lambda _: reached.append(1), None)
    score = ai_layer_score(town_state, "AI_Smart_Avalanche", setup,
                           move=move_id("AVALANCHE"))
    assert bool(reached) == rolls
    assert score in ((0x30, 0x32) if rolls else (0x32,))


@pytest.mark.parametrize("hp, power", [(1, 200), (100, 20)])
def test_ai_move_load_gives_flail_its_power(town_state, hp, power):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        set_hp(game, "wEnemyMon", hp, 100)
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move_id("FLAIL")))
        assert game.read("wEnemyMoveStruct", 3)[2] == power  # MOVE_POWER


def test_flail_damage_rises_as_hp_falls(town_state):
    def damage(hp):
        with Game() as game:
            game.load_state(town_state)
            start_wild_battle(game)
            set_hp(game, "wBattleMon", hp, 100)
            call_rom_routine(game, "AIGetPlayerMove", a=game.move_id(move_id("FLAIL")))
            game.gb.memory[game.symbol("hBattleTurn")[1]] = 0
            call_rom_routine(game, "BattleCommand_ConstantDamage")
            assert game.read("wPlayerMoveStruct", 3)[2] == 1  # power restored
            return int.from_bytes(game.read("wCurDamage", 2), "big")
    assert damage(1) > 4 * damage(100) > 0


def test_ai_close_combat_not_held_back_when_it_kos(town_state):
    for _ in range(4):  # the 60% penalty roll must never apply
        def setup(game):
            set_hp(game, "wEnemyMon", 999, 999)
            set_hp(game, "wBattleMon", 1, 999)
        assert ai_layer_score(town_state, "AI_Smart_CloseCombat", setup,
                              move=move_id("CLOSE_COMBAT")) == 0x32


@pytest.mark.parametrize("level_addr, screens, score", [
    ("wPlayerSpdLevel", 0, 0x2F),    # any +2 boost: strongly encourage
    ("wPlayerEvaLevel", 0, 0x2F),
    (None, 0x01, 0x30),              # Spikes on the player's side
    (None, 0, 0x32),
])
def test_ai_roar_vs_boosts_and_hazards(town_state, level_addr, screens, score):
    def setup(game):
        game.write("wPartyCount", b"\x02")
        game.write("wCurBattleMon", b"\x00")
        game.write("wPartyMon2HP", b"\x00\x10")
        game.write("wPlayerStatLevels", b"\x07" * 7)
        if level_addr:
            game.write(level_addr, b"\x09")
        game.write("wPlayerScreens", bytes((screens,)))
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
    assert ai_layer_score(town_state, "AI_Smart_ForceSwitch", setup,
                          move=move_id("ROAR")) == score


GRASS = 0x16


@pytest.mark.parametrize("types, other, score", [
    ((GRASS, ICE), TACKLE, 0x30),        # 4x: twice the bonus
    ((GRASS, GRASS), TACKLE, 0x31),      # 2x
    ((WATER, WATER), TACKLE, 0x33),      # resisted, Tackle hits neutrally
    ((WATER, WATER), move_id("WATER_GUN"), 0x32),  # the other is resisted too
])
def test_ai_types_scaling(town_state, types, other, score):
    def setup(game):
        game.write("wBattleMonType", bytes(types))
        game.write("wEnemyMonMoves", [move_id("EMBER"), other, 0, 0])
    assert ai_layer_score(town_state, "AI_Types", setup) == score


def test_ai_aggressive_skips_empty_move_slots(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", [TACKLE, 0, 0, 0])
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        loaded = []
        game.gb.hook_register(*game.symbol("AIGetEnemyMove"),
                              lambda _: loaded.append(game.gb.register_file.A), None)
        call_rom_routine(game, "AI_Aggressive")
        assert 0 not in loaded, loaded
        assert game.read("wEnemyAIMoveScores", 4)[1:] == b"\x32\x32\x32"


@pytest.mark.parametrize("heal, player_move, first", [
    ("SLACK_OFF", TACKLE, True),           # +1 priority: heals first
    ("SLACK_OFF", "QUICK_ATTACK", False),  # matched: speed decides
    ("RECOVER", TACKLE, False),            # no priority
])
def test_ai_priority_heal_moves_first(town_state, heal, player_move, first):
    if isinstance(player_move, str):
        player_move = move_id(player_move)
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMonMoves", [player_move, 0, 0, 0])
        game.write("wBattleMonHP", b"\x00\x10")  # not at full: no Gale Wings
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move_id(heal)))
        call_rom_routine(game, "AI_HealMovesFirst")
        assert bool(game.gb.register_file.F & 0x10) == first


def test_trainer_ai_switches_to_live_party_slot(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")  # trainer AI
        first = game.symbol("wOTPartyMon1Species")
        second = game.symbol("wOTPartyMon2Species")
        assert first[0] == second[0]
        struct_length = second[1] - first[1]
        # Wild battles have no initialized opponent party. Use a complete,
        # living party struct for this isolated planner probe.
        first_mon = game.read("wPartyMon1Species", struct_length)
        game.write("wOTPartyMon1Species", first_mon)
        game.write("wOTPartyMon2Species", first_mon)
        game.write("wOTPartyMon2HP", b"\x00\x10")
        species = bytearray(game.read_raw("wOTPartySpecies", 7))  # IDs, as first_mon
        species[:3] = first_mon[:1] * 2 + b"\xff"
        game.write_raw("wOTPartySpecies", bytes(species))
        game.write("wOTPartyCount", b"\x02")
        game.write("wCurOTMon", b"\x00")
        game.write("wEnemyAccLevel", b"\x05")  # -2 Accuracy requests a switch
        game.write("wEnemyIsSwitching", b"\x00")

        call_rom_routine(game, "AI_Smart_Switch")

        assert game.read("wEnemyIsSwitching") == b"\x01"
        call_rom_routine(game, "AI_PlanSwitch")
        assert game.read("wEnemySwitchMonIndex") == b"\x02"
        assert game.read_raw("wOTPartyMon2Species") == first_mon[:1]


def test_spikes_sets_hazard_on_opponents_side(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("SPIKES"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert game.read("wEnemyScreens")[0] & 1 == 0

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Spikes
        game.until(lambda: game.read("wEnemyScreens")[0] & 1 != 0,
                   limit=5000, button="a")
        assert game.read("wEnemyScreens")[0] & 1


def test_spikes_damage_on_actual_switch_in(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wPlayerScreens", b"\x01")  # one layer of Spikes
        max_hp = int.from_bytes(game.read("wPartyMon2MaxHP", 2), "big")
        starting_hp = int.from_bytes(game.read("wPartyMon2HP", 2), "big")
        second_species = game.read("wPartyMon2Species")
        game.hook("SpikesDamage")
        game.hits.discard("BattleMenu")

        switch_to_second_party_member(game)

        assert game.read("wBattleMonSpecies") == second_species
        remaining_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        assert starting_hp - remaining_hp == max(1, max_hp // 8), (
            starting_hp, remaining_hp, max_hp)


def test_toxic_spikes_poison_switching_party_member(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wPlayerScreens", b"\x40")  # one layer Toxic Spikes
        game.hook("SpikesDamage")
        game.hits.discard("BattleMenu")

        switch_to_second_party_member(game)
        assert game.read("wBattleMonStatus")[0] & 0x08  # PSN


def test_sticky_web_lowers_speed_on_switch_in(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wPlayerScreens", b"\x80")  # Sticky Web
        game.hook("SpikesDamage")
        game.hits.discard("BattleMenu")

        switch_to_second_party_member(game)
        assert game.read("wPlayerSpdLevel") == b"\x06"


def test_stealth_rock_damage_matches_switching_mon_types(town_state):
    with Game() as game:
        game.load_state(town_state)
        party_species = bytearray(game.read("wPartySpecies", 7))
        party_species[1] = SPECIES["FLAREON"]  # pure Fire
        game.write("wPartySpecies", bytes(party_species))
        game.write("wPartyMon2Species", [SPECIES["FLAREON"]])

        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wPlayerScreens", b"\x20")  # Stealth Rock
        max_hp = int.from_bytes(game.read("wPartyMon2MaxHP", 2), "big")
        starting_hp = int.from_bytes(game.read("wPartyMon2HP", 2), "big")
        game.hook("SpikesDamage")
        game.hits.discard("BattleMenu")

        switch_to_second_party_member(game)
        remaining_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        expected_damage = max(1, max_hp // 4)  # Rock is super effective vs Fire
        assert starting_hp - remaining_hp == expected_damage, (
            starting_hp, remaining_hp, max_hp)


def test_stealth_rock_sets_hazard_on_opponents_side(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("STEALTH_ROCK"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert game.read("wEnemyScreens")[0] & 0x20 == 0

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Stealth Rock
        game.until(lambda: game.read("wEnemyScreens")[0] & 0x20 != 0,
                   limit=5000, button="a")
        assert game.read("wEnemyScreens")[0] & 0x20


@pytest.mark.parametrize("move,screen", [(MOVES["TOXIC_SPIKES"], 0x40), (MOVES["STICKY_WEB"], 0x80)],
                         ids=["toxic-spikes", "sticky-web"])
def test_other_entry_hazards_set_opponents_side(town_state, move, screen):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [move, 0, 0, 0])
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert game.read("wEnemyScreens")[0] & screen == 0

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Set hazard
        game.until(lambda: game.read("wEnemyScreens")[0] & screen != 0,
                   limit=5000, button="a")
        assert game.read("wEnemyScreens")[0] & screen


def test_leftovers_recovers_one_sixteenth_after_turn(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("PROTECT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        game.write("wPartyMon1Item", b"\x92")  # LEFTOVERS
        max_hp = int.from_bytes(game.read("wPartyMon1MaxHP", 2), "big")
        starting_hp = max_hp - 8
        game.write("wPartyMon1HP", starting_hp.to_bytes(2, "big"))
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        assert int.from_bytes(game.read("wBattleMonHP", 2), "big") == starting_hp
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Protect
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        healed_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        assert healed_hp - starting_hp == max(1, max_hp // 16), (
            starting_hp, healed_hp, max_hp)


def test_life_orb_recoils_one_tenth_after_successful_hit(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        game.write("wPartyMon1Item", b"\x8d")  # LIFE_ORB
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        player_max_hp = int.from_bytes(game.read("wBattleMonMaxHP", 2), "big")
        player_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert int.from_bytes(game.read("wEnemyMonHP", 2), "big") < enemy_hp
        remaining_hp = int.from_bytes(game.read("wBattleMonHP", 2), "big")
        assert player_hp - remaining_hp == max(1, player_max_hp // 10), (
            player_hp, remaining_hp, player_max_hp)


def test_focus_sash_leaves_full_hp_target_at_one_hp(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonItem", b"\x39")  # FOCUS_SASH
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonAttack", b"\x03\xe7")
        game.write("wEnemyMonDefense", b"\x00\x01")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x01\x00")
        maximum = int.from_bytes(game.read("wEnemyMonHP", 2), "big")
        assert maximum == int.from_bytes(game.read("wEnemyMonMaxHP", 2), "big")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: game.read("wEnemyMonHP", 2) == b"\x00\x01",
                   limit=5000, button="a")
        assert game.read("wBattleMode") == b"\x01"
        assert game.read("wEnemyMonHP", 2) == b"\x00\x01"


@pytest.mark.parametrize("item", [0x23, 0x8e, 0xbc], ids=["specs", "band", "scarf"])
def test_choice_item_locks_user_to_move_used(town_state, item):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE", "GROWL"))
        game.write("wPartyMon1PP", b"\x20\x20\x00\x00")
        game.write("wPartyMon1Item", bytes((item,)))
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert list(game.read("wLastPlayerMove")) == move_list("TACKLE", length=1)
        assert game.read("wPlayerSubStatus5")[0] & 0x10  # SUBSTATUS_ENCORED


def test_switching_clears_choice_item_move_lock(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE", "GROWL"))
        game.write("wPartyMon1PP", b"\x20\x20\x00\x00")
        game.write("wPartyMon1Item", b"\xbc")  # CHOICE_SCARF
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.hits.discard("BattleMenu")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: "BattleMenu" in game.hits, limit=5000, button="a")
        assert game.read("wPlayerSubStatus5")[0] & 0x10

        second_species = game.read("wPartyMon2Species")
        game.hook("SpikesDamage")
        game.hits.discard("BattleMenu")
        switch_to_second_party_member(game)

        assert game.read("wBattleMonSpecies") == second_species
        assert game.read("wPlayerSubStatus5")[0] & 0x10 == 0


@pytest.mark.parametrize("item, move", [
    (0x8e, MOVES["TACKLE"]),  # CHOICE_BAND, TACKLE
    (0x23, MOVES["EMBER"]),  # CHOICE_SPECS, EMBER
], ids=["physical", "special"])
def test_choice_items_boost_matching_damage(town_state, item, move):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [move, 0, 0, 0])
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\xff\xff")
        # Survive both hits: a knockout caps the damage at the foe's HP, and at
        # night Route 1's Bug types take double damage from Ember.
        game.write("wEnemyMonMaxHP", (999).to_bytes(2, "big"))
        game.write("wEnemyMonHP", (999).to_bytes(2, "big"))
        game.hits.discard("BattleMenu")
        battle_state = game.save_state()
        initial_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")

        def matching_move_damage():
            game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
            game.press("a", MENU_PRESS_FRAMES, 30)  # configured attack
            game.until(lambda: "BattleMenu" in game.hits,
                       limit=5000, button="a")
            return initial_hp - int.from_bytes(game.read("wEnemyMonHP", 2), "big")

        unboosted_damage = matching_move_damage()
        game.load_state(battle_state)
        game.write("wBattleMonItem", bytes((item,)))
        game.hits.discard("BattleMenu")
        boosted_damage = matching_move_damage()
        assert boosted_damage > unboosted_damage, (unboosted_damage, boosted_damage)


def test_shiny_wild_mon_cannot_be_escaped(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonUnownForm", b"\x80")  # MON_SHINY_F
        game.hook("BattleCheckEnemyShininess")
        game.hits.discard("BattleMenu")

        game.press("right", MENU_PRESS_FRAMES, 30)  # Pack
        game.press("down", MENU_PRESS_FRAMES, 30)  # Run
        game.press("a", MENU_PRESS_FRAMES, 30)
        game.until(lambda: "BattleMenu" in game.hits,
                   limit=5000, button="a")
        assert "BattleCheckEnemyShininess" in game.hits
        assert game.read("wBattleMode") == b"\x01"


def test_highest_species_and_move_ids_load_and_execute(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartySpecies", [SPECIES["MEWTWO"]])  # MEWTWO
        game.write("wPartyMon1Species", [SPECIES["MEWTWO"]])
        game.write("wPartyMon1Moves", move_list("ZEN_HEADBUTT"))
        game.write("wPartyMon1PP", b"\x05\x00\x00\x00")
        start_wild_battle(game)
        assert game.read_species("wBattleMonSpecies") == SPECIES["MEWTWO"]
        assert list(game.read("wBattleMonMoves")) == move_list("ZEN_HEADBUTT", length=1)
        game.write("wEnemyMonMoves", move_list("GROWL"))
        game.write("wEnemyMonPP", b"\x20\x00\x00\x00")
        game.write("wBattleMonSpeed", b"\xff\xff")
        game.write("wEnemyMonSpeed", b"\x01\x00")
        enemy_hp = int.from_bytes(game.read("wEnemyMonHP", 2), "big")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Zen Headbutt
        game.until(lambda: int.from_bytes(game.read("wEnemyMonHP", 2), "big")
                   < enemy_hp, limit=5000, button="a")
        assert list(game.read("wLastPlayerMove")) == move_list("ZEN_HEADBUTT", length=1)


def test_zero_experience_option_awards_no_exp(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        game.write("wTextboxFlags", bytes((game.read("wTextboxFlags")[0] | 4,)))
        experience_before = game.read("wPartyMon1Exp", 3)
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL", "GROWL", "GROWL", "GROWL"))  # GROWL only
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.write("wEnemyMonHP", b"\x00\x01")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: game.read("wBattleMode") == b"\x00",
                   limit=6000, button="a")
        assert game.read("wPartyMon1Exp", 3) == experience_before


def test_scaled_experience_reduces_gain_from_lower_level_enemy(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        options = game.read("wOptions2")[0] | 0x80  # SCALED_EXP
        game.write("wOptions2", bytes((options,)))
        experience_before = int.from_bytes(game.read("wPartyMon1Exp", 3), "big")
        player_level = game.read("wPartyMon1Level")[0]
        start_wild_battle(game)
        # Route 1 can roll a foe at the starter's level; pin a lower one.
        game.write("wEnemyMonLevel", bytes((player_level - 3,)))
        enemy_level = game.read("wEnemyMonLevel")[0]
        enemy_base_exp = game.read("wEnemyMonBaseExp")[0]
        normal_gain = enemy_base_exp * enemy_level // 7
        game.write("wEnemyMonMoves", move_list("GROWL", "GROWL", "GROWL", "GROWL"))  # GROWL only
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.write("wEnemyMonHP", b"\x00\x01")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: game.read("wBattleMode") == b"\x00",
                   limit=6000, button="a")
        experience_after = int.from_bytes(game.read("wPartyMon1Exp", 3), "big")
        scaled_gain = experience_after - experience_before
        assert player_level > enemy_level
        assert 0 < scaled_gain < normal_gain, (scaled_gain, normal_gain)


def test_exp_share_awards_less_experience_to_nonparticipant(town_state):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", move_list("TACKLE"))
        game.write("wPartyMon1PP", b"\x20\x00\x00\x00")
        game.write("wExpShareToggle", b"\x40")
        active_before = int.from_bytes(game.read("wPartyMon1Exp", 3), "big")
        reserve_before = int.from_bytes(game.read("wPartyMon2Exp", 3), "big")
        start_wild_battle(game)
        game.write("wEnemyMonMoves", move_list("GROWL", "GROWL", "GROWL", "GROWL"))  # GROWL only
        game.write("wEnemyMonPP", b"\x20\x20\x20\x20")
        game.write("wEnemyMonHP", b"\x00\x01")

        game.press("a", MENU_PRESS_FRAMES, 30)  # Fight
        game.press("a", MENU_PRESS_FRAMES, 30)  # Tackle
        game.until(lambda: game.read("wBattleMode") == b"\x00",
                   limit=6000, button="a")
        active_gain = int.from_bytes(game.read("wPartyMon1Exp", 3), "big") - active_before
        reserve_gain = int.from_bytes(game.read("wPartyMon2Exp", 3), "big") - reserve_before
        assert 0 < reserve_gain < active_gain, (reserve_gain, active_gain)


def test_borrowed_party_has_max_happiness(town_state):
    with Game() as game:
        # 1. Draft Arena borrowed trainer party (OverridePlayerParty).
        game.load_state(town_state)
        game.write("wOtherTrainerClass", b"\x01")  # FALKNER
        game.write("wOtherTrainerID", b"\x01")
        call_rom_routine(game, "OverridePlayerParty")
        count = game.read("wPartyCount")[0]
        assert count > 0
        for i in range(1, count + 1):
            assert game.read(f"wPartyMon{i}Happiness")[0] == 0xFF

        # 2. Battle Factory freshly generated rentals.
        game.load_state(town_state)
        call_rom_routine(game, "BattleTower_GenerateRandomPlayerParty")
        assert game.read("wPartyCount")[0] == 6
        for i in range(1, 7):
            assert game.read(f"wPartyMon{i}Happiness")[0] == 0xFF

        # 3. Battle Factory loading an existing SRAM rental team with lower happiness.
        for i in range(1, 7):
            game.write(f"wPartyMon{i}Happiness", b"\x64")  # old 100 happiness
        call_rom_routine(game, "BattleFactory_SaveTeam")
        call_rom_routine(game, "BattleFactory_LoadBattleParty")
        for i in range(1, 7):
            assert game.read(f"wPartyMon{i}Happiness")[0] == 0xFF


@pytest.mark.parametrize(
    "move_id, cmd_name",
    [(MOVES["THUNDER"], "BattleCommand_ThunderAccuracy"),
     (MOVES["HURRICANE"], "BattleCommand_HurricaneAccuracy")],
    ids=["thunder", "hurricane"],
)
def test_thunder_hurricane_sun_rain_accuracy_and_menu(town_state, move_id, cmd_name):
    with Game() as game:
        game.load_state(town_state)
        game.write("wPartyMon1Moves", [move_id, 0, 0, 0])
        game.write("wPartyMon1PP", b"\x0a\x00\x00\x00")
        start_wild_battle(game)
        game.write("wEnemyMonStatus", b"\x00")

        # 1. Verify battle Fight menu accuracy display (_MoveInfoBox) for None / Rain / Sun.
        battle_state = game.save_state()
        game.hook("_MoveInfoBox.print_accuracy")
        game.hook("_MoveInfoBox.perfect_accuracy")
        acc_offset = 10 * 20 + 6  # hlcoord 6, 10
        expected_tiles = {
            0: ("_MoveInfoBox.print_accuracy", bytes((0x7F, 0xFD, 0xF6))),  # " 70"
            1: ("_MoveInfoBox.perfect_accuracy", bytes((0xE3, 0xE3, 0xE3))),  # "---"
            2: ("_MoveInfoBox.print_accuracy", bytes((0x7F, 0xFB, 0xF6))),  # " 50"
        }
        for weather, (hook, tiles) in expected_tiles.items():
            game.load_state(battle_state)
            game.write("wBattleWeather", bytes((weather,)))
            game.hits.discard(hook)
            game.press("a", MENU_PRESS_FRAMES, 30)  # Fight -> draws MoveInfoBox
            game.until(lambda: hook in game.hits,
                       limit=600, button="a")
            game.tick(10)
            assert game.read("wTilemap", acc_offset + 3)[acc_offset:] == tiles

        # 2. Verify actual battle command sets MOVE_ACC to 50% (128) in Sun
        #    and 100% (255) in Rain.
        game.write("wBattleWeather", b"\x02")  # WEATHER_SUN
        call_rom_routine(game, cmd_name)
        assert game.read("wPlayerMoveStruct", 5)[4] == 128  # 50 percent + 1

        game.write("wBattleWeather", b"\x01")  # WEATHER_RAIN
        call_rom_routine(game, cmd_name)
        assert game.read("wPlayerMoveStruct", 5)[4] == 255  # 100 percent




def safe_to_boost(game):
    """ShouldAIBoost says yes: the enemy is faster and the player only knows
    Growl (it can't KO), nothing is boosted and the AI holds no item."""
    game.write("wEnemyMonItem", b"\x00")
    game.write("wLastPlayerMove", b"\x00")
    game.write("wPlayerSubStatus3", b"\x00")
    game.write("wPlayerSubStatus4", b"\x00")
    game.write("wTrickRoomCount", b"\x00")
    game.write("wPlayerStatLevels", b"\x07" * 7)
    game.write("wEnemyStatLevels", b"\x07" * 7)
    game.write("wBattleMonSpeed", b"\x00\x0a")
    game.write("wEnemyMonSpeed", b"\x00\xc8")
    game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
    game.write("wBattleMonPP", b"\x10\x00\x00\x00")


def physical_player(game, physical):
    game.write("wBattleMonAttack", b"\x00\x32" if physical else b"\x00\x0a")
    game.write("wBattleMonSpclAtk", b"\x00\x0a" if physical else b"\x00\x32")


@pytest.mark.parametrize("screen, physical, score", [
    ("LIGHT_SCREEN", False, 0x30),   # special attacker: halve its hits
    ("LIGHT_SCREEN", True, 0x38),
    ("REFLECT", True, 0x30),         # physical attacker: halve its hits
    ("REFLECT", False, 0x38),
])
def test_ai_screens_match_the_players_attack_kind(town_state, screen, physical, score):
    def setup(game):
        safe_to_boost(game)
        physical_player(game, physical)
    routine = "AI_Smart_LightScreen" if screen == "LIGHT_SCREEN" else "AI_Smart_Reflect"
    assert ai_layer_score(town_state, routine, setup, move=move_id(screen)) == score


@pytest.mark.parametrize("physical, item, score", [
    (False, "CHOICE_BAND", 0x32),   # scored as Confuse Ray, not as Trick
    (True, "NO_ITEM", 0x38),        # the Attack boost helps a physical attacker
])
def test_ai_swagger_scored_as_confusion(town_state, physical, item, score):
    item_id = const_value("constants/item_constants.asm", item)

    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonStatus", b"\x00")
        set_hp(game, "wBattleMon", 100, 100)
        game.write("wEnemyMonItem", bytes((item_id,)))
        physical_player(game, physical)
    assert ai_layer_score(town_state, "AI_Smart_Swagger", setup,
                          move=move_id("SWAGGER")) == score


@pytest.mark.parametrize("player_atk, player_def, score", [
    (9, 7, 0x32),    # the player's Attack is boosted: keep raising Defense
    (7, 9, 0x38),    # only its Defense is: stop at +2
])
def test_ai_defense_curl_at_plus_2_follows_players_attack(town_state, player_atk,
                                                          player_def, score):
    def setup(game):
        safe_to_boost(game)
        set_hp(game, "wEnemyMon", 100, 100)
        game.write("wEnemyDefLevel", b"\x09")
        game.write("wPlayerAtkLevel", bytes((player_atk,)))
        game.write("wPlayerDefLevel", bytes((player_def,)))
    assert ai_layer_score(town_state, "AI_Smart_LesserStatChange", setup,
                          move=move_id("DEFENSE_CURL")) == score


@pytest.mark.parametrize("player_satk, player_sdef, score", [
    (9, 7, 0x32 - 8),   # the player's Sp. Atk is boosted: keep raising Sp. Def
    (7, 9, 0x33),       # only its Sp. Def is: stop at +2
])
def test_ai_amnesia_at_plus_2_follows_players_special_attack(town_state, player_satk,
                                                            player_sdef, score):
    def setup(game):
        safe_to_boost(game)
        physical_player(game, False)
        game.write("wEnemySDefLevel", b"\x09")
        game.write("wPlayerSAtkLevel", bytes((player_satk,)))
        game.write("wPlayerSDefLevel", bytes((player_sdef,)))
    assert ai_layer_score(town_state, "AI_Smart_SpDefenseUp2", setup,
                          move=move_id("AMNESIA")) == score


@pytest.mark.parametrize("last", ["SWORDS_DANCE", "RECOVER", "SUCKER_PUNCH"])
def test_should_ai_boost_never_into_a_ko(town_state, last):
    # The player's last move set it up, healed or was Sucker Punch: those
    # paths roll for a boost, but never while the player's Tackle KOs it.
    def setup_with(seed):
        def setup(game):
            safe_to_boost(game)
            game.gb.memory[game.symbol("hRandomState")[1]:game.symbol("hRandomState")[1] + 4] = list(seed)
            game.write("wBattleHasJustStarted", b"\x00")
            game.write("wLastPlayerMove", [move_id(last)])
            game.write("wBattleMonMoves", [TACKLE, 0, 0, 0])
            set_hp(game, "wEnemyMon", 1, 100)
            set_hp(game, "wBattleMon", 999, 999)
        return setup
    for seed in (b"\x12\x34\x56\x78", b"\x9a\xbc\xde\xf1", b"\x01\x02\x03\x05",
                 b"\x77\x31\x0c\xe9", b"\xfe\x10\x45\x2b", b"\x3c\x99\xa7\x64"):
        carry, _ = should_ai_boost(town_state, setup_with(seed))
        assert not carry, seed


@pytest.mark.parametrize("item, player_move, score", [
    ("CHOICE_BAND", GROWL, 0x36),   # a Choice item isn't a reason to explode
    ("NO_ITEM", TACKLE, 0x31),      # the player's hit KOs it: explode first
])
def test_ai_explosion_only_when_about_to_be_koed(town_state, item, player_move, score):
    item_id = const_value("constants/item_constants.asm", item)

    def setup(game):
        safe_to_boost(game)
        game.write("wEnemyMonItem", bytes((item_id,)))
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonMoves", [player_move, 0, 0, 0])
        give_ot_backup(game, True)
        set_hp(game, "wEnemyMon", 60, 100)
        if player_move == TACKLE:
            set_hp(game, "wEnemyMon", 30, 100)
            game.write("wEnemyMonDefense", b"\x00\x01")
        game.write("wPlayerProtectCount", b"\x00")
    assert ai_layer_score(town_state, "AI_Smart_Explosion", setup,
                          move=move_id("EXPLOSION")) == score


def test_ai_disabled_move_outside_moveset_writes_no_score(town_state):
    # A Disabled move it no longer knows (after Transform): the scan stops at
    # its four moves instead of marking whatever byte follows them.
    seen = {}

    def on_choose(game):
        game.write("wEnemyDisabledMove", [SURF])
        planted = game.read_raw("wEnemyDisabledMove")
        bank, moves = game.symbol("wEnemyMonMoves")
        game.gb.memory[bank, moves + 4] = planted[0]  # the byte after the moves
        bank, scores = game.symbol("wEnemyAIMoveScores")
        seen["before"] = game.gb.memory[bank, scores + 4]

    def at_pp(game):
        bank, scores = game.symbol("wEnemyAIMoveScores")
        seen.setdefault("after", game.gb.memory[bank, scores + 4])

    trainer_ai_turn(town_state, (TACKLE,), on_choose=on_choose,
                    hooks=[("ChooseAIMove.CheckPP", at_pp)])
    assert seen["after"] == seen["before"] != 80, seen


@pytest.mark.parametrize("routine", ["AI_Smart_Counter", "AI_Smart_MirrorCoat"])
def test_ai_counter_scoring_leaves_battle_rng_alone(town_state, routine):
    # Scoring rolls the AI's own Random: the battle's (link-synced) stream of
    # BattleRandom numbers must stay as it was.
    calls = []

    def setup(game):
        game.write("wLastPlayerCounterMove", [TACKLE])
        game.gb.hook_register(*game.symbol("BattleRandom"), lambda _: calls.append(1), None)
    ai_layer_score(town_state, routine, setup)
    assert not calls


@pytest.mark.parametrize("move, player_type, score", [
    ("POISONPOWDER", STEEL, 0x32 + 20),
    ("POISONPOWDER", 0x03, 0x32 + 20),            # Poison type
    ("POISONPOWDER", NORMAL, 0x32),
    ("WILL_O_WISP", FIRE, 0x32 + 20),
    ("WILL_O_WISP", NORMAL, 0x32),
])
def test_ai_basic_status_type_immunities(town_state, move, player_type, score):
    def setup(game):
        clear_player_guards(game)
        game.write("wBattleMonType", bytes((player_type, player_type)))
        game.write("wBattleMonStatus", b"\x00")
        game.write("wEnemyTauntCount", b"\x00")
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemySubStatus5", b"\x00")
        game.write("wEnemyMonMoves", [move_id(move), 0, 0, 0])
    assert ai_layer_score(town_state, "AI_Basic", setup) == score


@pytest.mark.parametrize("trick_room, enemy_speed, faster", [
    (0, 100, False),   # a tie isn't a sure first move
    (3, 100, False),   # nor under Trick Room
    (3, 99, True),     # Trick Room: slower moves first
    (3, 101, False),
    (0, 101, True),
])
def test_ai_speed_check_ties(town_state, trick_room, enemy_speed, faster):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleWeather", b"\x00")
        game.write("wTrickRoomCount", bytes((trick_room,)))
        game.write("wBattleMonSpeed", (100).to_bytes(2, "big"))
        game.write("wEnemyMonSpeed", enemy_speed.to_bytes(2, "big"))
        call_rom_routine(game, "DoesAIOutSpeedPlayer")
        assert bool(game.gb.register_file.F & 0x10) == faster


@pytest.mark.parametrize("trick_room, discouraged", [(0, True), (3, False)])
def test_ai_spite_speed_check_follows_trick_room(town_state, trick_room, discouraged):
    # Spite with no last move to drain: the enemy moving first wastes it, and
    # under Trick Room the faster enemy moves second.
    def setup(game):
        game.write("wLastPlayerCounterMove", [0])
        game.write("wBattleWeather", b"\x00")
        game.write("wTrickRoomCount", bytes((trick_room,)))
        game.write("wBattleMonSpeed", (10).to_bytes(2, "big"))
        game.write("wEnemyMonSpeed", (200).to_bytes(2, "big"))
    score = ai_layer_score(town_state, "AI_Smart_Spite", setup)
    assert (score >= 0x32 + 20) == discouraged, score


@pytest.mark.parametrize("routine", ["AI_Smart_Protect", "AI_Smart_KingsShield"])
@pytest.mark.parametrize("last_move, protect_count, blocked", [
    ("PROTECT", 0, False),   # its last Protect failed: the next one works
    ("TACKLE", 1, True),     # protected last turn: a second would fail
])
def test_ai_protect_follows_protect_count(town_state, routine, last_move,
                                          protect_count, blocked):
    def setup(game):
        clear_player_guards(game)
        game.write("wCurEnemyMove", [move_id(last_move)])
        game.write("wEnemyProtectCount", bytes((protect_count,)))
        # the player attacked last: with no last move King's Shield is a 50% gamble
        game.write("wLastPlayerMove", [move_id("TACKLE")])
        game.write("wEnemySubStatus4", b"\x00")
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wPlayerSubStatus5", b"\x00")
        game.write("wEnemyDefLevel", b"\x07")
        # Leftovers: protecting has something to gain
        game.write("wEnemyMonItem", bytes((const_value("constants/item_constants.asm", "LEFTOVERS"),)))
        game.write("wEnemyTurnStartMon", game.read("wCurOTMon"))
        game.write("wBattleWeather", b"\x00")
        set_hp(game, "wEnemyMon", 40, 100)
    scores = {ai_layer_score(town_state, routine, setup) for _ in range(4)}
    assert all((s > 0x32) == blocked for s in scores), scores


@pytest.mark.parametrize("item, encouraged", [("NO_ITEM", False), ("LEFTOVERS", True)])
def test_ai_protect_at_low_hp_needs_something_to_gain(town_state, item, encouraged):
    # Below half HP, protecting only stalls unless it regains HP meanwhile.
    item_id = const_value("constants/item_constants.asm", item)

    def setup(game):
        clear_player_guards(game)
        game.write("wEnemyProtectCount", b"\x00")
        game.write("wEnemySubStatus4", b"\x00")
        game.write("wPlayerSubStatus1", b"\x00")
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wPlayerSubStatus4", b"\x00")
        game.write("wPlayerSubStatus5", b"\x00")
        game.write("wEnemyMonStatus", b"\x00")
        game.write("wBattleWeather", b"\x00")
        game.write("wEnemyMonItem", bytes((item_id,)))
        game.write("wEnemyTurnStartMon", game.read("wCurOTMon"))
        set_hp(game, "wEnemyMon", 40, 100)
    scores = {ai_layer_score(town_state, "AI_Smart_Protect", setup) for _ in range(4)}
    assert all((s < 0x32) == encouraged for s in scores), scores


@pytest.mark.parametrize("player_move, score", [
    (GROWL, 0x2E),     # at 1/4 HP, no threat: heal
    (TACKLE, 0x36),    # slower, and its Tackle KOs before the heal
])
def test_ai_heal_not_into_a_ko_when_slower(town_state, player_move, score):
    def setup(game):
        # 20/999 HP: Tackle (Attack 200 vs Defense 20) KOs it but can't
        # 2HKO it from full
        set_hp(game, "wEnemyMon", 20, 999)
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemyEvaLevel", b"\x07")
        game.write("wEnemySubStatus5", b"\x00")
        game.write("wTrickRoomCount", b"\x00")
        game.write("wBattleWeather", b"\x00")
        game.write("wBattleMonSpeed", (200).to_bytes(2, "big"))
        game.write("wEnemyMonSpeed", (10).to_bytes(2, "big"))
        game.write("wBattleMonAttack", (200).to_bytes(2, "big"))
        game.write("wEnemyMonDefense", (20).to_bytes(2, "big"))
        game.write("wEnemyMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonMoves", [player_move, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
    assert ai_layer_score(town_state, "AI_Smart_Heal", setup, move=RECOVER) == score


@pytest.mark.parametrize("move, hp, ko", [
    ("SUPER_FANG", 1, True),      # half its HP, at least 1
    ("SUPER_FANG", 2, False),
    ("SEISMIC_TOSS", 5, True),    # its level (5) in damage
    ("SEISMIC_TOSS", 6, False),
])
def test_ai_player_ko_check_counts_fixed_damage(town_state, move, hp, ko):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMonLevel", b"\x05")
        game.write("wEnemyMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonMoves", [move_id(move), 0, 0, 0])
        set_hp(game, "wEnemyMon", hp, 999)
        call_rom_routine(game, "CanPlayerKO")
        assert bool(game.gb.register_file.F & 0x10) == ko


@pytest.mark.parametrize("move, weather, ko", [
    ("EXPLOSION", 0, True),       # it faints too, but the AI's mon goes down
    ("SOLARBEAM", 0, False),      # charges first
    ("SOLARBEAM", 2, True),       # WEATHER_SUN: hits this turn
])
def test_ai_player_ko_check_one_turn_moves(town_state, move, weather, ko):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleWeather", bytes((weather,)))
        game.write("wPlayerSubStatus3", b"\x00")
        game.write("wEnemyMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonMoves", [move_id(move), 0, 0, 0])
        set_hp(game, "wEnemyMon", 1, 999)
        call_rom_routine(game, "CanPlayerKO")
        assert bool(game.gb.register_file.F & 0x10) == ko


def test_ai_heals_against_smeargle_too(town_state):
    smeargle = const_value("constants/pokemon_constants.asm", "SMEARGLE")

    def setup(game):
        set_hp(game, "wEnemyMon", 20, 100)
        game.write("wEnemyMonItem", b"\x00")
        game.write("wEnemyEvaLevel", b"\x07")
        game.write("wEnemySubStatus5", b"\x00")
        game.write("wBattleMonSpecies", [smeargle])
        game.write("wBattleMonMoves", [GROWL, 0, 0, 0])
        game.write("wBattleMonPP", b"\x10\x00\x00\x00")
    assert ai_layer_score(town_state, "AI_Smart_Heal", setup, move=RECOVER) == 0x2E


@pytest.mark.parametrize("pp, disabled", [(0, False), (10, True)])
def test_ai_sim_skips_unusable_move_slots(town_state, pp, disabled):
    # Out of PP or disabled, a move can't be picked: the 1-on-1 sim mustn't
    # play it out (a winner would score 1 and be chosen) even when every
    # score is level.
    slots = []

    def on_choose(game):
        game.write("wEnemyMonPP", bytes((10, pp, 0, 0)))
        game.write("wEnemyDisableCount", b"\x25" if disabled else b"\x00")

    def level_scores(game):
        game.write("wEnemyAIMoveScores", b"\x14\x14\x50\x50")

    def on_eval(game):
        slots.append(game.gb.register_file.C)

    choice, _ = trainer_ai_turn(
        town_state, (TACKLE, STONE_EDGE), on_choose=on_choose,
        hooks=[("AI_SimMoveChoice", level_scores), ("MSim_EvalSlot", on_eval)])
    assert slots and 1 not in slots, slots
    assert choice == TACKLE


def test_ai_notes_player_protect_while_locked_in(town_state):
    # Recharging (locked in), the AI still records that the player's mon
    # protected itself last turn.
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")
        game.write("wLinkMode", b"\x00")
        game.write_raw("wAIProtectMon", game.read_raw("wBattleMonSpecies"))
        game.write("wAIProtectHist", b"\x00")
        game.write("wPlayerProtectCount", b"\x01")
        game.write("wEnemySubStatus4", bytes((1 << 5,)))  # SUBSTATUS_RECHARGE
        call_rom_routine(game, "AIChooseMove")
        assert game.read("wAIProtectHist") == b"\x01"


@pytest.mark.parametrize("player_atk, enemy_atk, enemy_spd, score", [
    (9, 7, 7, 0x32 - 3),   # the player is up +2: strongly encourage
    (9, 9, 7, 0x32 + 6),   # its own +2 counts as much: keep it
    (8, 7, 7, 0x32 + 1),   # only +1: not worth a turn
    (7, 7, 5, 0x32 - 2),   # its Speed at -2: reset it
    (7, 8, 7, 0x32 + 6),   # only its own boost would go
])
def test_ai_haze_weighs_both_sides_boosts(town_state, player_atk, enemy_atk,
                                          enemy_spd, score):
    def setup(game):
        game.write("wPlayerStatLevels", bytes((player_atk,) + (7,) * 7))
        game.write("wEnemyStatLevels", bytes((enemy_atk, 7, enemy_spd) + (7,) * 5))
    assert ai_layer_score(town_state, "AI_Smart_ResetStats", setup) == score


@pytest.mark.parametrize("move, category", [("HIDDEN_POWER", 0x80), ("HIDDEN_FORCE", 0x40)])
def test_hidden_power_type_keeps_the_move_category(town_state, move, category):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        fire = const_value("constants/type_constants.asm", "FIRE")
        game.write("wEnemyMonHiddenPowerType", bytes((fire,)))
        game.write("wEnemyMonMoves", [move_id(move), 0, 0, 0])
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move_id(move)))
        game.write("hBattleTurn", b"\x01")
        call_rom_routine(game, "HiddenPowerDamage")
        kind = game.read_raw("wEnemyMoveStruct", 4)[3]  # MOVE_TYPE
        assert kind & 0xc0 == category
        assert kind & 0x3f == fire


def test_ai_move_struct_keeps_hidden_force_physical(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        fire = const_value("constants/type_constants.asm", "FIRE")
        game.write("wEnemyMonHiddenPowerType", bytes((fire,)))
        move = move_id("HIDDEN_FORCE")
        game.write("wEnemyMonMoves", [move, 0, 0, 0])
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move))
        assert game.read_raw("wEnemyMoveStruct", 4)[3] == 0x40 | fire  # PHYSICAL


@pytest.mark.parametrize("move, hits", [("FURY_STRIKES", 2), ("TACKLE", 1)])
def test_ai_player_damage_counts_multi_hit_moves(town_state, move, hits):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wEnemyMonType", bytes((NORMAL, NORMAL)))
        index = move_id(move)

        def one_hit():
            game.write("hBattleTurn", b"\x00")
            call_rom_routine(game, "AIGetPlayerMove", a=game.move_id(index))
            for routine in ("PlayerAttackDamage", "BattleCommand_DamageCalc", "BattleCommand_Stab"):
                call_rom_routine(game, routine)
            return int.from_bytes(game.read("wCurDamage", 2), "big")

        single = one_hit()
        call_rom_routine(game, "AIGetPlayerMove", a=game.move_id(index))
        game.write("hBattleTurn", b"\x00")
        call_rom_routine(game, "AIPlayerDamageCalc")
        assert single > 0
        assert int.from_bytes(game.read("wCurDamage", 2), "big") == single * hits


def test_trainer_ai_stays_in_at_low_accuracy_when_it_can_ko(town_state):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")  # trainer AI
        game.write("wEnemyAccLevel", b"\x05")  # -2 Accuracy
        game.write("wEnemyMonMoves", [TACKLE, 0, 0, 0])
        game.write("wEnemyMonPP", b"\x10\x00\x00\x00")
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
        game.write("wBattleMonItem", b"\x00")
        game.write("wLastPlayerMove", b"\x00")
        game.write("wBattleMonHP", b"\x00\x01")  # its Tackle still KOs
        game.write("wEnemyIsSwitching", b"\x00")
        call_rom_routine(game, "AI_Smart_Switch")
        assert game.read("wEnemyIsSwitching") == b"\x00"


@pytest.mark.parametrize("stat", ["wEnemySpdLevel", "wEnemyEvaLevel"])
def test_trainer_ai_keeps_speed_or_evasion_boosts_in(town_state, stat):
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMode", b"\x02")  # trainer AI
        game.write("wEnemyAccLevel", b"\x05")  # -2 Accuracy: would switch
        game.write(stat, b"\x09")  # but +2 here is worth keeping
        game.write("wEnemyIsSwitching", b"\x00")
        call_rom_routine(game, "AI_Smart_Switch")
        assert game.read("wEnemyIsSwitching") == b"\x00"


def test_ai_paralyze_not_prioritised_over_a_ko(town_state):
    # Slower, but its Tackle KOs the player now: no big Thunder Wave bonus.
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        clear_player_guards(game)
        game.write("wEnemyAIMoveScores", b"\x32\x32\x32\x32")
        game.write("wBattleMonStatus", b"\x00")
        game.write("wTrickRoomCount", b"\x00")
        game.write("wBattleMonSpeed", b"\x00\xc8")
        game.write("wEnemyMonSpeed", b"\x00\x0a")
        game.write("wEnemyMonItem", b"\x00")
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
        set_hp(game, "wBattleMon", 1, 100)
        tw = move_id("THUNDER_WAVE")
        game.write("wEnemyMonMoves", [tw, TACKLE, 0, 0])
        game.write("wEnemyMonPP", b"\x05\x05\x00\x00")  # the KO check skips moves without PP
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(tw))
        call_rom_routine(game, "AI_Smart_Paralyze", hl=game.symbol("wEnemyAIMoveScores")[1])
        assert game.read("wEnemyAIMoveScores")[0] > 0x32 - 20


@pytest.mark.parametrize("pp, locked", [(5, True), (0, False)])
def test_choice_lock_neither_counts_down_nor_says_encore_ended(town_state, pp, locked):
    # Choice items lock with SUBSTATUS_ENCORED and a count of 255: the turn's
    # end leaves the count alone, and a lock whose move runs out of PP ends
    # without "Encore ended".
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        texts = []
        game.gb.hook_register(*game.symbol("StdBattleTextbox"), lambda _: texts.append(1), None)
        game.write("wPlayerSubStatus5", b"\x00")
        game.write("wEnemySubStatus5", bytes((1 << 4,)))  # SUBSTATUS_ENCORED
        game.write("wEnemyEncoreCount", b"\xff")
        game.write("wCurEnemyMoveNum", b"\x00")
        game.write("wEnemyMonPP", bytes((pp, 5, 5, 5)))
        call_rom_routine(game, "HandleEncore.do_enemy")
        assert bool(game.read("wEnemySubStatus5")[0] & 1 << 4) == locked
        assert game.read("wEnemyEncoreCount") == b"\xff"
        assert not texts


@pytest.mark.parametrize("enemy_type, can_encourage", [(NORMAL, False), (0x05, True)])  # ROCK
def test_ai_sandstorm_chip_only_favours_a_sand_immune_user(town_state, enemy_type, can_encourage):
    rock = const_value("constants/type_constants.asm", "ROCK")
    if enemy_type != NORMAL:
        enemy_type = rock
    scores = set()
    for seed in (b"\x12\x34\x56\x78", b"\x9a\xbc\xde\xf1", b"\x01\x02\x03\x05",
                 b"\x77\x31\x0c\xe9", b"\xfe\x10\x45\x2b", b"\x3c\x99\xa7\x64"):
        def setup(game, seed=seed):
            safe_to_boost(game)
            game.write_raw("hRandomState", seed)
            game.write("wBattleWeather", b"\x00")
            game.write("wEnemyMonType", bytes((enemy_type, enemy_type)))
            game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
            set_hp(game, "wBattleMon", 100, 100)
            set_hp(game, "wEnemyMon", 100, 100)
        scores.add(ai_layer_score(town_state, "AI_Smart_Sandstorm", setup))
    assert (min(scores) < 0x32) == can_encourage, scores


def test_ai_ko_check_counts_its_multi_hit_moves(town_state):
    # Fury Strikes (counted at two hits) KOs what one hit can't.
    with Game() as game:
        game.load_state(town_state)
        start_wild_battle(game)
        game.write("wBattleMonType", bytes((NORMAL, NORMAL)))
        # fixed stats, so one hit is well over 4 whatever wild mon the RNG gave
        for attack in ("wEnemyMonAttack", "wEnemyAttack"):
            game.write(attack, (150).to_bytes(2, "big"))
        for defense in ("wBattleMonDefense", "wPlayerDefense"):
            game.write(defense, (30).to_bytes(2, "big"))
        move = move_id("FURY_STRIKES")
        game.write("wEnemyMonMoves", [move, 0, 0, 0])
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move))
        game.write("hBattleTurn", b"\x01")
        for routine in ("EnemyAttackDamage", "BattleCommand_DamageCalc", "BattleCommand_Stab"):
            call_rom_routine(game, routine)
        one_hit = int.from_bytes(game.read("wCurDamage", 2), "big")
        assert one_hit >= 4
        set_hp(game, "wBattleMon", one_hit + 1, 999)
        call_rom_routine(game, "AIGetEnemyMove", a=game.move_id(move))
        call_rom_routine(game, "CanAIMoveKO")
        assert game.gb.register_file.F & 0x10
