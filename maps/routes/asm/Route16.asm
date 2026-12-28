Route16_MapEvents:
	def_warp_events
	warp_event  0,  8, ROUTE_16_ECRUTEAK_GATE, 3
	warp_event  0,  9, ROUTE_16_ECRUTEAK_GATE, 4
	warp_event 10,  5, MOUNT_MORTAR_1F_OUTSIDE, 1
	warp_event 28,  9, MOUNT_MORTAR_1F_OUTSIDE, 2
	warp_event 46,  7, MOUNT_MORTAR_1F_OUTSIDE, 3

	def_coord_events
	coord_event 24, 14, SCENE_ROUTE16_SUICUNE, Route16SuicuneScript

	def_bg_events
	bg_event  4, 10, BGEVENT_JUMPTEXT, Route16Sign1Text
	bg_event  7,  5, BGEVENT_JUMPTEXT, MtMortarSign1Text
	bg_event 45,  9, BGEVENT_JUMPTEXT, MtMortarSign2Text
	bg_event 54,  8, BGEVENT_JUMPTEXT, Route16Sign2Text
	bg_event 16, 11, BGEVENT_ITEM + MAX_POTION, EVENT_ROUTE_16_HIDDEN_MAX_POTION
	bg_event 27, 16, BGEVENT_JUMPSTD, NO_BERRY_OR_FRUIT_SCRIPT
	bg_event 28, 16, BGEVENT_JUMPSTD, NO_BERRY_OR_FRUIT_SCRIPT
	bg_event 29, 16, BGEVENT_JUMPSTD, NO_BERRY_OR_FRUIT_SCRIPT

	def_object_events
	object_event 40, 10, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_GENERICTRAINER, 1, TrainerFisherTully, -1
	object_event 51,  9, SPRITE_POKEFAN_M, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_GENERICTRAINER, 3, TrainerHikerBenjamin, -1
	object_event 47,  8, SPRITE_SUPER_NERD, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_GENERICTRAINER, 3, TrainerPokemaniacShane, -1
	object_event  6,  4, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route16UltraBall, EVENT_ROUTE_16_ULTRA_BALL
	object_event 33,  8, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route16SuperPotion, EVENT_ROUTE_16_SUPER_POTION
	object_event 26, 16, SPRITE_SUICUNE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ObjectEvent, EVENT_SAW_SUICUNE_ON_ROUTE_16
	object_event 27, 16, SPRITE_APRICORN, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, Route16ApricornTree1, EVENT_ROUTE_16_APRICORN_1
	object_event 28, 16, SPRITE_APRICORN, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, Route16ApricornTree2, EVENT_ROUTE_16_APRICORN_2
	object_event 29, 16, SPRITE_APRICORN, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_YELLOW, OBJECTTYPE_SCRIPT, 0, Route16ApricornTree3, EVENT_ROUTE_16_APRICORN_3

	object_const_def
	const ROUTE16_FISHER
	const ROUTE16_POKEFAN_M
	const ROUTE16_SUPER_NERD
	const ROUTE16_POKE_BALL1
	const ROUTE16_POKE_BALL2
	const ROUTE16_SUICUNE
	const ROUTE16_APRICORN_TREE1
	const ROUTE16_APRICORN_TREE2
	const ROUTE16_APRICORN_TREE3

Route16_MapScripts:
	def_scene_scripts
	scene_script Route16Noop1Scene, SCENE_ROUTE16_NOOP
	scene_script Route16Noop2Scene, SCENE_ROUTE16_SUICUNE

	def_callbacks

Route16Noop1Scene:
Route16Noop2Scene:
	end

Route16SuicuneScript:
	showemote EMOTE_SHOCK, PLAYER, 15
	pause 15
	playsound SFX_WARP_FROM
	applymovement ROUTE16_SUICUNE, Route16SuicuneMovement
	disappear ROUTE16_SUICUNE
	pause 10
	setscene SCENE_ROUTE16_NOOP
	clearevent EVENT_SAW_SUICUNE_ON_ROUTE_8
	setmapscene ROUTE_8, SCENE_ROUTE8_SUICUNE
	end

Route16SuicuneMovement:
	set_sliding
	fast_jump_step UP
	fast_jump_step UP
	fast_jump_step UP
	fast_jump_step RIGHT
	fast_jump_step RIGHT
	fast_jump_step RIGHT
	remove_sliding
	step_end

TrainerFisherTully:
	generictrainer FISHER, TULLY, EVENT_BEAT_FISHER_TULLY, .SeenText, .BeatenText

.AfterText
	text "I want to become"
	line "the trainer Champ"
	cont "using the #mon"
	cont "I caught."

	para "That's the best"
	line "part of fishing!"
	done

.SeenText
	text "Let me demonstrate"
	line "the power of the"
	cont "#mon I caught!"
	done

.BeatenText
	text "What? That's not"
	line "right."
	done

TrainerPokemaniacShane:
	generictrainer POKEMANIAC, SHANE, EVENT_BEAT_POKEMANIAC_SHANE, .SeenText, .BeatenText

.AfterText
	text "You're working on"
	line "a #dex?"

	para "Wow, you must know"
	line "some pretty rare"
	cont "#mon!"

	para "May I please see"
	line "it. Please?"
	done

.SeenText
	text "Hey!"

	para "This is my secret"
	line "place! Get lost,"
	cont "you outsider!"
	done

.BeatenText
	text "I should have used"
	line "my Moon Stone…"
	done

TrainerHikerBenjamin:
	generictrainer HIKER, BENJAMIN, EVENT_BEAT_HIKER_BENJAMIN, .SeenText, .BeatenText

.AfterText
	text "Losing feels in-"
	line "significant if you"
	cont "look up at the big"
	cont "sky!"
	done

.SeenText
	text "Ah, it's good to"
	line "be outside!"
	cont "I feel so free!"
	done

.BeatenText
	text "Gahahah!"
	done

Route16Sign1Text:
	text "Route 16"

	para "Ecruteak City -"
	line "Mahogany Town"
	done

MtMortarSign1Text:
	text "Mt.Mortar"

	para "Waterfall Cave"
	line "Inside"
	done

MtMortarSign2Text:
	text "Mt.Mortar"

	para "Waterfall Cave"
	line "Inside"
	done

Route16Sign2Text:
	text "Route 16"

	para "Ecruteak City -"
	line "Mahogany Town"
	done

Route16UltraBall:
	itemball ULTRA_BALL
Route16SuperPotion:
	itemball SUPER_POTION

Route16ApricornTree1:
	setval PNK_APRICORN
	jumpstd BerryOrFruitScript
Route16ApricornTree2:
	setval GRN_APRICORN
	jumpstd BerryOrFruitScript
Route16ApricornTree3:
	setval YLW_APRICORN
	jumpstd BerryOrFruitScript
