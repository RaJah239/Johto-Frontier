BattlePlazaGrandGauntletBattleRoom50_MapEvents:
	def_warp_events

	def_coord_events

	def_bg_events

	def_object_events
	object_event  2,  0, SPRITE_CRYSTAL, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GGR50Crystal, -1
	object_event  1,  3, SPRITE_UNKNOWN, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GG50Trainer1, -1
	object_event  4,  1, SPRITE_UNKNOWN, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GG50Trainer2, -1
	object_event  4,  3, SPRITE_UNKNOWN, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GG50Trainer3, -1
	object_event  1,  5, SPRITE_CHEST, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GGR50Item1, EVENT_GG_ROOM_ITEM_1
	object_event  0,  2, SPRITE_CHEST, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GGR50Item2, EVENT_GG_ROOM_ITEM_2
	object_event  4,  5, SPRITE_CHEST, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, GGR50Item3, EVENT_GG_ROOM_ITEM_3

	object_const_def
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_CRYSTAL
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_TRAINER1
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_TRAINER2
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_TRAINER3
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_CHEST1
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_CHEST2
	const BATTLEPLAZAGRANDGAUNTLETBATTLEROOM50_CHEST3

BattlePlazaGrandGauntletBattleRoom50_MapScripts:
	def_scene_scripts

	def_callbacks

GG50Trainer1:
	gg_trainer2 EVENT_GG_ROOM_TRAINER_1, SCARLET1
GG50Trainer2:
	gg_trainer2 EVENT_GG_ROOM_TRAINER_2, SCARLET1
GG50Trainer3:
	gg_trainer2 EVENT_GG_ROOM_TRAINER_3, SCARLET1

GGR50Item1:
GGR50Item2:
GGR50Item3:
	jumpstd GrandGauntletItemsScript

GGR50Crystal:
; prizes	
	; 3 stacks of 99× Rare Candy
	clearevent EVENT_GG_PRIZE_RARE_CANDY_1
	clearevent EVENT_GG_PRIZE_RARE_CANDY_2
	clearevent EVENT_GG_PRIZE_RARE_CANDY_3
	; 6× Hyper EV Up
	clearevent EVENT_GG_PRIZE_HYPER_EV_UP
	; maximise money
	givemoney YOUR_MONEY, MAX_MONEY
	callasm FinishGrandGauntlet
	playsound SFX_WARP_TO
	special FadeOutPalettes
	waitsfx
	warp BATTLE_PLAZA_GRAND_GAUNTLET, 3, 13
	end

FinishGrandGauntlet:
	xor a
	ld [wGrandGauntletRun], a
	farcall RestoreGrandGauntletExpSettings
	; throw away the dungeon bag and give the player's own bag back
	farjp GGDungeonBag_Exit
