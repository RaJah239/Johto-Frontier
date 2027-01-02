SECTION "bank1", ROMX
INCLUDE "engine/link/place_waiting_text.asm"
INCLUDE "engine/gfx/load_push_oam.asm"
INCLUDE "engine/overworld/map_objects.asm"
INCLUDE "engine/menus/intro_menu.asm"
INCLUDE "engine/overworld/init_map.asm"
INCLUDE "engine/pokemon/learn.asm"
INCLUDE "engine/pokemon/correct_nick_errors.asm"
INCLUDE "data/items/attributes.asm"
INCLUDE "engine/overworld/npc_movement.asm"
INCLUDE "engine/events/happiness_egg.asm"
INCLUDE "engine/events/shuckle.asm"
INCLUDE "engine/events/haircut.asm"


SECTION "bank2", ROMX
INCLUDE "engine/overworld/player_object.asm"
INCLUDE "engine/math/sine.asm"
INCLUDE "engine/gfx/color.asm"


SECTION "bank3", ROMX
INCLUDE "engine/events/checktime.asm"
INCLUDE "engine/events/specials.asm"
INCLUDE "engine/math/print_num.asm"
INCLUDE "engine/pokemon/health.asm"
INCLUDE "engine/events/overworld.asm"
INCLUDE "engine/items/items.asm"
INCLUDE "engine/overworld/player_step.asm"
INCLUDE "engine/battle/anim_hp_bar.asm"
INCLUDE "engine/pokemon/move_mon.asm"
INCLUDE "engine/pokemon/breedmon_level_growth.asm"
INCLUDE "engine/events/bug_contest/caught_mon.asm"
INCLUDE "engine/items/item_effects.asm"
INCLUDE "engine/battle_anims/pokeball_wobble.asm"
INCLUDE "engine/pokemon/knows_move.asm"


SECTION "TM HM Name", ROMX
INCLUDE "engine/items/tmhm_name.asm"


SECTION "bank4", ROMX
INCLUDE "engine/items/pack.asm"
INCLUDE "engine/overworld/time.asm"
INCLUDE "engine/items/tmhm2.asm"
INCLUDE "engine/menus/naming_screen.asm"
INCLUDE "engine/events/misc_scripts.asm"
INCLUDE "engine/events/forced_movement.asm"
INCLUDE "engine/events/itemfinder.asm"
INCLUDE "engine/menus/start_menu.asm"
INCLUDE "engine/pokemon/mon_menu.asm"
INCLUDE "engine/overworld/select_menu.asm"
INCLUDE "engine/events/elevator.asm"
INCLUDE "engine/events/bug_contest/contest.asm"
INCLUDE "engine/events/repel.asm"
INCLUDE "engine/events/hidden_item.asm"
INCLUDE "engine/events/std_collision.asm"
INCLUDE "engine/events/bug_contest/judging.asm"
INCLUDE "engine/events/pokerus/apply_pokerus_tick.asm"
INCLUDE "engine/events/bug_contest/contest_2.asm"


SECTION "Heal Machine Animation", ROMX
INCLUDE "engine/events/heal_machine_anim.asm"


SECTION "Whiteout", ROMX
INCLUDE "engine/events/whiteout.asm"


SECTION "Safari Game", ROMX
INCLUDE "engine/events/safari_zone/safari.asm"
INCLUDE "engine/events/safari_zone/wild.asm"


SECTION "bank5", ROMX
INCLUDE "engine/rtc/rtc.asm"
INCLUDE "engine/overworld/overworld.asm"
INCLUDE "engine/overworld/tile_events.asm"
INCLUDE "engine/menus/save.asm"
INCLUDE "engine/overworld/spawn_points.asm"
INCLUDE "engine/overworld/map_setup.asm"
INCLUDE "engine/events/pokecenter_pc.asm"
INCLUDE "engine/items/mart.asm"
INCLUDE "engine/events/money.asm"
INCLUDE "data/items/marts.asm"
INCLUDE "engine/events/mom.asm"
INCLUDE "engine/events/daycare.asm"
INCLUDE "engine/events/view_unown_stamps.asm"
INCLUDE "engine/pokemon/breeding.asm"


SECTION "Roofs", ROMX
INCLUDE "engine/tilesets/mapgroup_roofs.asm"


SECTION "Clock Reset", ROMX
INCLUDE "engine/rtc/restart_clock.asm"


SECTION "bank9", ROMX
INCLUDE "data/text_buffers.asm"
INCLUDE "engine/menus/menu.asm"
INCLUDE "engine/items/update_item_description.asm"
INCLUDE "engine/events/pokepic.asm"
INCLUDE "engine/overworld/map_objects_2.asm"
INCLUDE "engine/menus/scrolling_menu.asm"
INCLUDE "engine/items/switch_items.asm"
INCLUDE "engine/menus/menu_2.asm"
INCLUDE "engine/pokemon/mon_submenu.asm"
INCLUDE "engine/items/buy_sell_toss.asm"
INCLUDE "engine/menus/trainer_card.asm"
INCLUDE "engine/events/prof_oaks_pc.asm"
INCLUDE "engine/overworld/decorations.asm"
INCLUDE "engine/pokemon/level_up_happiness.asm"
INCLUDE "engine/battle/returntobattle_useball.asm"
INCLUDE "engine/battle/consume_held_item.asm"
INCLUDE "data/moves/effects.asm"
INCLUDE "engine/events/kurt_selectquantity_interpretjoypad.asm"


SECTION "bankA", ROMX
INCLUDE "engine/link/link.asm"


SECTION "Wild Mons", ROMX
; wild encounter code and its grass/water tables (read locally)
INCLUDE "engine/overworld/wildmons.asm"


SECTION "bankB", ROMX
INCLUDE "engine/battle/trainer_huds.asm"
INCLUDE "engine/battle/final_text.asm"
INCLUDE "data/trainers/class_names.asm"
INCLUDE "engine/battle/ai/redundant.asm"
INCLUDE "engine/events/move_deleter.asm"
INCLUDE "engine/events/move_details_menu.asm"
INCLUDE "engine/events/move_relearner.asm"
INCLUDE "engine/events/egg_master.asm"
INCLUDE "engine/items/tmhm.asm"
INCLUDE "engine/pokemon/print_move_description.asm"
INCLUDE "engine/events/pokerus/pokerus.asm"
INCLUDE "engine/battle/start_battle.asm"
INCLUDE "engine/gfx/place_graphic.asm"


SECTION "Effect Commands", ROMX
INCLUDE "engine/battle/effect_commands.asm"


SECTION "Effect Commands 2", ROMX
INCLUDE "engine/battle/effect_commands_2.asm"

SECTION "Effect Commands Far", ROMX
INCLUDE "engine/battle/effect_commands_far.asm"

SECTION "AI Switch Checks", ROMX
INCLUDE "engine/battle/ai/switch.asm"


SECTION "Type Matchups", ROMX
INCLUDE "data/types/type_matchups.asm"
INCLUDE "engine/battle/type_chart_scan.asm"

SECTION "Enemy Trainers", ROMX
INCLUDE "engine/battle/ai/switching.asm"
INCLUDE "engine/battle/ai/scoring.asm"
INCLUDE "engine/battle/read_trainer_attributes.asm"


SECTION "Trainer Parties", ROMX
INCLUDE "engine/battle/read_trainer_party.asm"
INCLUDE "engine/battle/scaled_trainers.asm"

;SECTION "Enemy Trainer Parties 1", ROMX
INCLUDE "data/trainers/parties.asm"

SECTION "Scarlet Parties", ROMX
INCLUDE "data/trainers/scarlet.asm"

;SECTION "Random Party Lists", ROMX
INCLUDE "data/trainers/randomparty.asm"

SECTION "Battle Core", ROMX
INCLUDE "engine/battle/core.asm"
INCLUDE "data/battle/effect_command_pointers.asm"

SECTION "AI Switch-In", ROMX
INCLUDE "engine/battle/ai/switch_in.asm"

SECTION "AI Damage Race", ROMX
INCLUDE "engine/battle/ai/damage_race.asm"

SECTION "AI Switch Prediction", ROMX
INCLUDE "engine/battle/ai/switch_prediction.asm"

SECTION "AI Normalize Scores", ROMX
INCLUDE "engine/battle/ai/normalize_scores.asm"

SECTION "AI Speed Boost", ROMX
INCLUDE "engine/battle/ai/speed_boost.asm"

SECTION "AI Ability Immunity", ROMX
INCLUDE "engine/battle/ai/ability_immunity.asm"

SECTION "AI Matchup", ROMX
INCLUDE "engine/battle/ai/matchup.asm"
INCLUDE "engine/battle/ai/player_setup_sim.asm"
INCLUDE "engine/battle/ai/double_switch.asm"

SECTION "AI Matchup Far", ROMX
INCLUDE "engine/battle/ai/matchup_far.asm"

SECTION "AI Sim Moves", ROMX
INCLUDE "engine/battle/ai/sim_moves.asm"

SECTION "AI Sim Hazards", ROMX
INCLUDE "engine/battle/ai/sim_hazards.asm"

SECTION "AI Immune Moves", ROMX
INCLUDE "engine/battle/ai/immune_moves.asm"

SECTION "AI Drain Moves", ROMX
INCLUDE "engine/battle/ai/drain_moves.asm"

SECTION "AI KO Checks", ROMX
INCLUDE "engine/battle/ai/ko_checks.asm"

SECTION "Move Damage Preview", ROMX
INCLUDE "engine/battle/damage_preview.asm"
INCLUDE "engine/battle/auto_wild.asm"

SECTION "Ability Popup", ROMX
INCLUDE "engine/battle/ability_popup.asm"

SECTION "AI Hits Memo", ROMX
INCLUDE "engine/battle/ai/hits_memo.asm"

SECTION "AI Plain Fight", ROMX
INCLUDE "engine/battle/ai/plain_fight.asm"

SECTION "Battle Menu", ROMX
INCLUDE "engine/battle/menu.asm"

SECTION "Battle Core 2", ROMX
INCLUDE "engine/battle/core2.asm"


SECTION "Battle Core 3", ROMX
INCLUDE "engine/battle/core3.asm"

SECTION "Battle Evolution", ROMX
INCLUDE "engine/battle/evolve_battle.asm"


SECTION "Battle Move Info", ROMX
INCLUDE "engine/battle/move_info.asm"


SECTION "Battle Move Order", ROMX
INCLUDE "engine/battle/move_order.asm"


SECTION "Battle Link Record", ROMX
INCLUDE "engine/battle/link_record.asm"


SECTION "Wild Flee", ROMX
INCLUDE "engine/battle/wild_flee.asm"

SECTION "Critical Capture", ROMX
INCLUDE "engine/items/critical_capture.asm"


SECTION "Turn End Effects", ROMX
INCLUDE "engine/battle/turn_end_effects.asm"


SECTION "bank10", ROMX
INCLUDE "data/moves/moves.asm"
INCLUDE "engine/pokemon/move_data.asm"
INCLUDE "engine/pokemon/evolve.asm"


SECTION "bank11", ROMX
INCLUDE "engine/battle/ai/move.asm"
INCLUDE "engine/pokemon/mail.asm"


SECTION "Crystal Features 1", ROMX
INCLUDE "engine/menus/init_gender.asm"
INCLUDE "engine/items/pack_kris.asm"
INCLUDE "engine/events/move_tutor.asm"
INCLUDE "engine/gfx/crystal_layouts.asm"
INCLUDE "engine/events/celebi.asm"
INCLUDE "engine/menus/main_menu.asm"
INCLUDE "engine/pokemon/search_owned.asm"
INCLUDE "engine/events/buena_menu.asm"
INCLUDE "engine/battle/wild_item_drop.asm"


SECTION "bank13", ROMX
INCLUDE "data/collision/collision_permissions.asm"
INCLUDE "engine/menus/empty_sram.asm"
INCLUDE "engine/menus/savemenu_copytilemapatonce.asm"
INCLUDE "engine/events/checksave.asm"
INCLUDE "data/maps/scenes.asm"
INCLUDE "engine/overworld/load_map_part.asm"
INCLUDE "engine/phone/phonering_copytilemapatonce.asm"

SECTION "Stream Map Edge", ROMX
INCLUDE "engine/overworld/stream_map_part.asm"


SECTION "bank13_2", ROMX
INCLUDE "engine/link/link_2.asm"
INCLUDE "engine/rtc/reset_password.asm"
INCLUDE "engine/menus/delete_save.asm"
INCLUDE "data/tilesets.asm"
INCLUDE "engine/smallflag.asm"
INCLUDE "engine/gfx/trademon_frontpic.asm"
INCLUDE "engine/events/pokerus/check_pokerus.asm"
INCLUDE "engine/pokemon/caught_data.asm"
INCLUDE "engine/pokemon/search_party.asm"
INCLUDE "engine/pokemon/stats_screen.asm"
INCLUDE "engine/events/catch_tutorial.asm"
INCLUDE "engine/movie/evolution_animation.asm"
INCLUDE "engine/movie/init_hof_credits.asm"
INCLUDE "engine/battle/sliding_intro.asm"
INCLUDE "engine/battle/check_battle_scene.asm"
INCLUDE "engine/movie/gbc_only.asm"
INCLUDE "engine/events/poke_seer.asm"


SECTION "bank14", ROMX
INCLUDE "engine/pokemon/party_menu.asm"
INCLUDE "engine/pokemon/tempmon.asm"
INCLUDE "engine/pokemon/types.asm"
INCLUDE "engine/pokemon/mon_stats.asm"
INCLUDE "engine/pokemon/experience.asm"
INCLUDE "engine/pokemon/switchpartymons.asm"
INCLUDE "engine/gfx/load_pics.asm"


; Base data and names have banks of their own (layout.link), so adding species
; needs no layout change: readers use BANK(BaseData) and BANK(PokemonNames).
SECTION "Base Data", ROMX
INCLUDE "data/pokemon/base_stats.asm"


SECTION "Pokemon Names", ROMX
INCLUDE "data/pokemon/names.asm"


SECTION "bank15", ROMX
INCLUDE "engine/events/poisonstep.asm"
INCLUDE "engine/events/squirtbottle.asm"
INCLUDE "engine/events/sacred_ash.asm"


SECTION "bank20", ROMX
INCLUDE "engine/overworld/player_movement.asm"
INCLUDE "engine/events/engine_flags.asm"
INCLUDE "engine/overworld/variables.asm"
INCLUDE "data/text/battle.asm"
INCLUDE "engine/events/mon_palette_editor.asm"


SECTION "bank21", ROMX
INCLUDE "gfx/battle_anims.asm"
INCLUDE "engine/events/halloffame.asm"


SECTION "Battle Ball GFX", ROMX
INCLUDE "gfx/battle_balls.asm"


SECTION "Crystal Features 2", ROMX
INCLUDE "engine/events/kurt.asm"
INCLUDE "engine/gfx/player_gfx.asm"
INCLUDE "engine/events/unown_walls.asm"
INCLUDE "engine/events/buena.asm"
INCLUDE "engine/events/dratini.asm"


SECTION "bank23", ROMX
INCLUDE "engine/tilesets/timeofday_pals.asm"
INCLUDE "engine/battle/battle_transition.asm"
INCLUDE "engine/events/field_moves.asm"
INCLUDE "engine/events/magnet_train.asm"
INCLUDE "engine/battle/battlestart_copytilemapatonce.asm"
INCLUDE "engine/sprite_anims/core.asm"
INCLUDE "engine/gfx/mon_icons.asm"


SECTION "bank24", ROMX
INCLUDE "engine/phone/phone.asm"
INCLUDE "engine/rtc/timeset.asm"
INCLUDE "engine/pokegear/pokegear.asm"
INCLUDE "engine/events/fish.asm"


SECTION "Slot Machine", ROMX
INCLUDE "engine/games/slot_machine.asm"


SECTION "Phone Scripts 1", ROMX
INCLUDE "engine/phone/scripts/generic_caller.asm"
INCLUDE "engine/phone/scripts/bike_shop.asm"

SECTION "bank2E", ROMX
INCLUDE "engine/events/map_name_sign.asm"
INCLUDE "engine/events/checkforhiddenitems.asm"
INCLUDE "engine/events/treemons.asm"
INCLUDE "engine/events/fishing_gfx.asm"
INCLUDE "engine/pokegear/radio.asm"
INCLUDE "engine/pokemon/mail_2.asm"


SECTION "Phone Scripts 2", ROMX
INCLUDE "engine/events/std_scripts.asm"
INCLUDE "engine/events/init_events.asm"
INCLUDE "engine/phone/scripts/unused.asm"
INCLUDE "engine/phone/scripts/mom.asm"
INCLUDE "engine/phone/scripts/bill.asm"
INCLUDE "engine/phone/scripts/elm.asm"
INCLUDE "engine/phone/scripts/generic_callee.asm"
INCLUDE "engine/events/trainer_scripts.asm"
INCLUDE "engine/events/bug_contest/display_stats.asm"
INCLUDE "engine/battle_anims/bg_effects.asm"


SECTION "bank32", ROMX
INCLUDE "data/moves/animation_pointers.asm"
INCLUDE "data/moves/animations.asm"


SECTION "Move Animations", ROMX
INCLUDE "engine/battle_anims/anim_commands.asm"
INCLUDE "engine/battle_anims/core.asm"
INCLUDE "engine/battle_anims/helpers.asm"


SECTION "Move Animation Functions", ROMX
INCLUDE "engine/battle_anims/functions.asm"


SECTION "Custom Battle Palettes", ROMX
INCLUDE "engine/battle_anims/custom_palettes.asm"


SECTION "Pic Animations 1", ROMX
INCLUDE "engine/gfx/pic_animation.asm"
INCLUDE "gfx/pokemon/anim_pointers.asm"
INCLUDE "gfx/pokemon/anims.asm"
INCLUDE "gfx/pokemon/idle_pointers.asm"
INCLUDE "gfx/pokemon/idles.asm"
INCLUDE "gfx/pokemon/unown_anim_pointers.asm"
INCLUDE "gfx/pokemon/unown_anims.asm"
INCLUDE "gfx/pokemon/unown_idle_pointers.asm"
INCLUDE "gfx/pokemon/unown_idles.asm"

SECTION "Pic Animations 2", ROMX
INCLUDE "gfx/pokemon/frame_pointers.asm"
INCLUDE "gfx/pokemon/kanto_frames.asm"


SECTION "Pic Animations 3", ROMX
INCLUDE "gfx/pokemon/johto_frames.asm"


SECTION "Pic Animations 5", ROMX
INCLUDE "gfx/pokemon/frames_3.asm"


SECTION "Unown Animations", ROMX
INCLUDE "gfx/pokemon/unown_frame_pointers.asm"
INCLUDE "gfx/pokemon/unown_frames.asm"
INCLUDE "gfx/pokemon/unown_bitmask_pointers.asm"
INCLUDE "gfx/pokemon/unown_bitmasks.asm"


SECTION "Pic Animations 4", ROMX
INCLUDE "gfx/pokemon/bitmask_pointers.asm"
INCLUDE "gfx/pokemon/bitmasks.asm"


SECTION "bank38", ROMX
INCLUDE "engine/games/card_flip.asm"
INCLUDE "engine/games/unown_puzzle.asm"
INCLUDE "engine/games/memory_game.asm"


SECTION "bank39", ROMX
INCLUDE "engine/movie/splash.asm"
INCLUDE "engine/movie/intro.asm"


SECTION "Options Menu", ROMX
INCLUDE "engine/menus/options_menu.asm"


SECTION "bank3E", ROMX
INCLUDE "engine/gfx/load_font.asm"
INCLUDE "engine/events/name_rater.asm"
INCLUDE "engine/events/play_slow_cry.asm"
INCLUDE "engine/pokedex/new_pokedex_entry.asm"
INCLUDE "engine/pokedex/unown_dex.asm"
INCLUDE "engine/battle/hidden_power.asm"
INCLUDE "engine/battle/misc.asm"


SECTION "Footprints", ROMX
INCLUDE "gfx/footprints.asm"


SECTION "bank3F", ROMX
INCLUDE "engine/tilesets/tileset_anims.asm"
INCLUDE "engine/events/npc_trade.asm"
INCLUDE "engine/events/mom_phone.asm"
INCLUDE "engine/events/tradeback_npc.asm"
INCLUDE "engine/events/crystals_tm_trader.asm"


SECTION "Wonder Trade", ROMX
INCLUDE "engine/events/wonder_trade.asm"

SECTION "bank41", ROMX
; first: GDMA (LoadEmote) needs the emotes aligned to 16 bytes, else Get2bpp
; waits a frame, and an emote shown as the player walks on drops one
INCLUDE "gfx/emotes.asm"
INCLUDE "engine/gfx/dma_transfer.asm"
INCLUDE "engine/overworld/warp_connection.asm"
INCLUDE "engine/battle/used_move_text.asm"
INCLUDE "engine/gfx/load_overworld_font.asm"


SECTION "Title", ROMX
INCLUDE "engine/movie/title.asm"


SECTION "Battle Tower", ROMX
INCLUDE "engine/events/battle_tower/trainer_text.asm" ; can be in another bank
INCLUDE "engine/events/battle_tower/battle_tower.asm" ; can be in another bank
INCLUDE "engine/events/battle_tower/room_menu.asm" ; can be in another bank

SECTION "Battle Factory", ROMX
INCLUDE "engine/events/battle_tower/factory.asm"

SECTION "Battle Factory Menu", ROMX
INCLUDE "engine/events/battle_tower/factory_menu.asm"

SECTION "Custom Team Book", ROMX
INCLUDE "engine/events/custom_teams.asm"

SECTION "Battle VS Intro", ROMX
INCLUDE "engine/battle/vs_intro.asm"

SECTION "bank5B", ROMX
INCLUDE "engine/link/link_trade.asm"


SECTION "Crystal Phone Text 2", ROMX
INCLUDE "data/phone/text/bike_shop.asm"


SECTION "UpdateBattleHUDs", ROMX
INCLUDE "engine/battle/update_battle_huds.asm"

SECTION "Phone Text 2", ROMX
INCLUDE "data/text/std_text.asm"


SECTION "Special Phone Text", ROMX
INCLUDE "data/phone/text/mom.asm"
INCLUDE "data/phone/text/bill.asm"
INCLUDE "data/phone/text/elm.asm"
INCLUDE "data/phone/text/unused.asm"


SECTION "Miscellaneous Text", ROMX
INCLUDE "data/items/names.asm"
INCLUDE "engine/items/print_item_description.asm"
INCLUDE "data/moves/names.asm"
INCLUDE "engine/pokemon/move_names.asm"
INCLUDE "engine/overworld/landmarks.asm"


SECTION "bank77", ROMX
INCLUDE "engine/rtc/print_hours_mins.asm"
INCLUDE "engine/events/diploma.asm"
INCLUDE "engine/pokedex/pokedex_3.asm"
INCLUDE "engine/events/catch_tutorial_input.asm"
INCLUDE "engine/pokegear/townmap_convertlinebreakcharacters.asm"


SECTION "Battle Tower Text", ROMX
INCLUDE "data/battle_tower/trainer_text.asm"


SECTION "Party Follower", ROMX
INCLUDE "engine/overworld/party_follower.asm"
INCLUDE "data/pokemon/followers.asm"

SECTION "Follower Interactions", ROMX
INCLUDE "engine/events/follower.asm"

SECTION "Overworld Weather", ROMX

INCLUDE "engine/overworld/weather.asm"


SECTION "Battle Tower Trainer Data", ROMX
INCLUDE "data/battle_tower/unknown.asm"
INCLUDE "engine/pokemon/party_menu_held_item_icons.asm"


SECTION "Multiple Item Registering", ROMX
INCLUDE "engine/overworld/multi_select_menu.asm"


SECTION "Crystal Events", ROMX
INCLUDE "engine/events/battle_tower/load_trainer.asm"
INCLUDE "engine/events/odd_egg.asm"


SECTION "Nayru Pokedex", ROMX
INCLUDE "engine/pokedex/pokedex.asm"


SECTION "Pokedex Grid", ROMX, ALIGN[8]
INCLUDE "engine/pokedex/pokedex_grid.asm"


SECTION "Field Guide", ROMX
INCLUDE "engine/pokedex/field_guide.asm"


SECTION "Custom GFX", ROMX
INCLUDE "gfx/rangi_gfx.asm"


SECTION "Map GroupNums Names", ROMX
INCLUDE "data/maps/map_names.asm"

SECTION "Voltorb Flip", ROMX
INCLUDE "engine/games/voltorb_flip.asm"


SECTION "DEX GFX 2", ROMX
IF USE_COMPRESSED_POKEDEX_GFX == TRUE
PokedexLZ:
INCBIN "gfx/pokedex/pokedex.2bpp.lz"
PokedexSlowpokeLZ:
INCBIN "gfx/pokedex/slowpoke.2bpp.lz"
ELSE
; IF USE_COMPRESSED_POKEDEX_GFX == FALSE
PokedexGFX:
INCBIN "gfx/pokedex/pokedex.2bpp"
 
PokedexSlowpokeGFX:
INCBIN "gfx/pokedex/slowpoke.2bpp"
ENDC

Pokedex_ExtraTiles:
INCBIN "gfx/pokedex/rangi_dex_tiles.2bpp"
Pokedex_PageNumTiles:
INCBIN "gfx/pokedex/dex_pagenums.2bpp"
Pokedex_MathTiles:
INCBIN "gfx/pokedex/math_symbols_inverted.1bpp"
Pokedex_Imperial_Tiles:
INCBIN "gfx/pokedex/inversed_feet_inches.1bpp"
Pokedex_RightArrow_Tile:
INCBIN "gfx/pokedex/inversed_rightarrow.1bpp"


SECTION "Mystery Gift Section", ROMX
INCLUDE "engine/events/mystery_gift_npc.asm"


SECTION "Raffle Man Section", ROMX
INCLUDE "engine/events/raffle_man_npc.asm"


SECTION "Nayru Pokedex2", ROMX
INCLUDE "engine/pokedex/pokedex_2.asm"


SECTION "Bank3E Overflow", ROMX
INCLUDE "engine/events/magikarp.asm"


SECTION "Newbox", ROMX
INCLUDE "engine/pc/bills_pc.asm"
INCLUDE "engine/pc/bills_pc_ui.asm"


SECTION "Newbox Fade", ROMX
INCLUDE "engine/pc/bills_pc_fade.asm"


SECTION "Prism tilemap copy functions", ROMX
INCLUDE "engine/gfx/copy_tilemap_at_once.asm"


SECTION "Type Chart", ROMX
INCLUDE "engine/items/type_chart.asm"


SECTION "VWF", ROMX
INCLUDE "engine/gfx/vwf.asm"


SECTION "Battle Weather Images", ROMX
INCLUDE "gfx/weather_images.asm"


SECTION "Dynamic Pals System", ROMX
INCLUDE "engine/gfx/sprite_palettes.asm"
INCLUDE "engine/gfx/dynamic_pals.asm"


SECTION "Color Variation", ROMX
INCLUDE "engine/gfx/vary_colors.asm"


SECTION "Fade System", ROMX
INCLUDE "engine/gfx/fade.asm"
INCLUDE "engine/events/poisonstep_pals.asm"


SECTION "Time Of Day Images", ROMX
INCLUDE "gfx/timeofday_images.asm"


SECTION "Species Abilities", ROMX
INCLUDE "data/abilities/species_abilities.asm"
INCLUDE "data/abilities/ability_descriptions.asm"


SECTION "Entry Abilities", ROMX
INCLUDE "engine/abilities/entry_abilities.asm"
INCLUDE "engine/abilities/entry_sim.asm"


SECTION "Trapping Abilities", ROMX
INCLUDE "engine/abilities/trapping_abilities.asm"


SECTION "Once Per Send-Out Abilities", ROMX
INCLUDE "engine/abilities/send_out_popup.asm"
INCLUDE "engine/abilities/no_guard.asm"
INCLUDE "engine/abilities/prankster.asm"
INCLUDE "engine/abilities/gale_wings.asm"
INCLUDE "engine/abilities/leaf_guard.asm"
INCLUDE "engine/abilities/unburden.asm"
INCLUDE "engine/abilities/magic_bounce.asm"
INCLUDE "engine/abilities/mold_breaker.asm"
INCLUDE "engine/abilities/scrappy.asm"
INCLUDE "engine/abilities/sheer_force.asm"
INCLUDE "engine/abilities/suction_cups.asm"
INCLUDE "engine/abilities/pressure.asm"
INCLUDE "engine/abilities/contrary.asm"
INCLUDE "engine/abilities/aftermath.asm"
INCLUDE "engine/battle/contact_recoil.asm"
INCLUDE "engine/abilities/overcoat.asm"
INCLUDE "engine/abilities/infiltrator.asm"
INCLUDE "engine/abilities/sticky_hold.asm"
INCLUDE "engine/abilities/oblivious.asm"
INCLUDE "engine/abilities/neutralizing_gas.asm"

SECTION "Ultimate", ROMX
INCLUDE "engine/abilities/ultimate.asm"

SECTION "Regenerator", ROMX
INCLUDE "engine/abilities/regenerator.asm"

SECTION "Turn End Abilities", ROMX
INCLUDE "engine/abilities/turn_end_abilities.asm"


SECTION "Boosting Abilities", ROMX
INCLUDE "engine/abilities/boosting_abilities.asm"


SECTION "Defensive Abilities", ROMX
INCLUDE "engine/abilities/defensive_abilities.asm"


SECTION "Effective Defensive Abilities", ROMX
INCLUDE "engine/abilities/effective_defensive_abilities.asm"


SECTION "Knock Out Abilities", ROMX
INCLUDE "engine/abilities/knock_out_abilities.asm"

SECTION "Winning Streaks", ROMX
INCLUDE "data/events/streaks.asm"


SECTION "Music Player", ROMX
INCLUDE "engine/items/music_player.asm"


SECTION "Grand Gauntlet Items", ROMX
INCLUDE "engine/events/grand_gauntlet_items.asm"

SECTION "GG Dungeon Bag", ROMX
INCLUDE "engine/events/gg_dungeon_bag.asm"


SECTION "Item Icon Engine", ROMX
INCLUDE "engine/items/item_icons.asm"
INCLUDE "gfx/item_icons.asm"
INCLUDE "gfx/mod_icons.asm"


SECTION "Mods", ROMX
INCLUDE "engine/menus/mods.asm"


SECTION "Quests", ROMX
INCLUDE "data/quests.asm"
INCLUDE "engine/menus/quests.asm"
INCLUDE "data/merits.asm"
INCLUDE "engine/menus/merits.asm"


SECTION "Move Icons", ROMX
INCLUDE "engine/gfx/move_icons.asm"


SECTION "Thinking Move List", ROMX ; (after move_icons.asm: it uses its constants)
INCLUDE "engine/battle/thinking_list.asm"


SECTION "Status Icons", ROMX
INCLUDE "engine/gfx/status_icons.asm"


SECTION "Reward Cooldowns", ROMX
INCLUDE "engine/overworld/cooldown.asm"


SECTION "Huffman Text", ROMX
INCLUDE "engine/text/huffman.asm"


SECTION "Hidden Power Changer", ROMX
INCLUDE "engine/events/hidden_power_changer.asm"

SECTION "Nature Changer", ROMX
INCLUDE "engine/events/nature_changer.asm"


SECTION "Wild Area Special Moves", ROMX
INCLUDE "engine/battle/wild_area_special_moves.asm"
INCLUDE "engine/events/wild_area_special_moves_menu.asm"
INCLUDE "data/wild/area_special_moves.asm"


SECTION "Caught Ball", ROMX
INCLUDE "engine/pokemon/caught_ball.asm"


SECTION "Summary Screen", ROMX
INCLUDE "engine/pokemon/summary_lcd.asm"
INCLUDE "engine/pokemon/summary_screen.asm"


if DEF(_DEBUG)
SECTION "Debug Menu", ROMX
INCLUDE "engine/menus/debug_menu.asm"
endc


SECTION "16-bit ID stuff", ROMX

INCLUDE "engine/16/table_functions.asm"


SECTION "Stored Mon Indexes", ROMX

INCLUDE "engine/pokemon/stored_indexes.asm"
INCLUDE "engine/link/link_indexes.asm" ; calls PackMonIndexes and UnpackMonIndexes


SECTION "MBC30 Check", ROMX

INCLUDE "engine/movie/mbc30_check.asm"


SECTION "MBC30 Marker", ROMX

; Bank $ff (see CheckMBC30)
MBC30Marker:
	dw MBC30_MARKER


SECTION "Trainer Sight", ROMX

INCLUDE "engine/overworld/trainer_sight.asm"


SECTION "Wild Spawns", ROMX

INCLUDE "engine/overworld/wild_spawns.asm"
INCLUDE "data/pokemon/overworld_behaviors.asm"


SECTION "Cave Spawn Masks", ROMX

INCLUDE "engine/overworld/cave_spawn_masks.asm"


SECTION "Crash Screen", ROMX

INCLUDE "engine/movie/crash.asm"
