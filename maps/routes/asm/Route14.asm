Route14_MapEvents:
	def_warp_events
	warp_event 67, 21, CLIFF_EDGE_GATE, 2
	warp_event 52, 17, CLIFF_CAVE, 1
	warp_event 53, 21, CLIFF_CAVE, 2
	warp_event 53, 29, CLIFF_CAVE, 3

	def_coord_events

	def_bg_events
	bg_event 34, 33, BGEVENT_ITEM + PEARL, EVENT_ROUTE_14_HIDDEN_PEARL
	bg_event 12, 28, BGEVENT_ITEM + STARDUST, EVENT_ROUTE_14_HIDDEN_STARDUST

	def_object_events
	object_event 59, 26, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_GENERICTRAINER, 4, TrainerHikerDevin, -1
	object_event 40, 22, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_GENERICTRAINER, 3, TrainerCamperGrant, -1
	object_event 53, 19, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_GENERICTRAINER, 1, TrainerCooltrainermThom, -1
	object_event 53, 18, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_GENERICTRAINER, 1, TrainerCooltrainerfKae, -1
	object_event 27,  7, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_GENERICTRAINER, 1, TrainerCamperDuff, -1
	object_event 28,  7, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_GENERICTRAINER, 1, TrainerPicnickerEda, -1
	object_event 39, 28, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14Revive, EVENT_ROUTE_14_REVIVE
	object_event 11, 24, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14MysticWater, EVENT_ROUTE_14_MYSTIC_WATER
	object_event 31, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14SilverPowder, EVENT_ROUTE_14_SILVER_POWDER
	object_event  7,  6, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14StarPiece, EVENT_ROUTE_14_STAR_PIECE

	object_const_def
	const ROUTE14_HIKER
	const ROUTE14_CAMPER1
	const ROUTE14_COOLTRAINER_M
	const ROUTE14_COOLTRAINER_F
	const ROUTE14_CAMPER2
	const ROUTE14_PICNICKER
	const ROUTE14_POKE_BALL1
	const ROUTE14_POKE_BALL2
	const ROUTE14_POKE_BALL3
	const ROUTE14_POKE_BALL4

Route14_MapScripts:
	def_scene_scripts

	def_callbacks

Route14Revive:
	itemball REVIVE

Route14MysticWater:
	itemball MYSTIC_WATER

Route14SilverPowder:
	itemball SILVERPOWDER

Route14StarPiece:
	itemball STAR_PIECE

TrainerHikerDevin:
	generictrainer HIKER, DEVIN, EVENT_BEAT_HIKER_DEVIN, .SeenText, .BeatenText

.AfterText
	text "After a battle,"
	line "you should always"

	para "leave with a"
	line "parting laugh!"
	done

.SeenText
	text "Longing for others"
	line "is… what it is…"

	para "But battles are"
	line "battles, so let's"
	cont "go!"
	done

.BeatenText
	text "Wah ha ha!"
	done

TrainerCamperGrant:
	generictrainer CAMPER, GRANT, EVENT_BEAT_CAMPER_GRANT, .SeenText, .BeatenText

.AfterText
	text "See ya!"
	done

.SeenText
	text "I'm not good with"
	line "crowds, so I'm"
	cont "camping out here"
	cont "with my #mon!"
	done

.BeatenText
	text "I should head"
	line "deeper into the"
	cont "mountain…"
	done

TrainerCooltrainermThom:
	generictrainer COOLTRAINERM, THOM, EVENT_BEAT_COOLTRAINERM_THOM, .SeenText, .BeatenText

.AfterText
	text "Your power is"
	line "impossible to"
	cont "predict!"
	done

.SeenText
	text "One plus one is"
	line "two. But Kae and"

	para "I together are"
	line "much stronger!"
	done

.BeatenText
	text "That wasn't what"
	line "I expected…"
	done

TrainerCooltrainerfKae:
	generictrainer COOLTRAINERF, KAE, EVENT_BEAT_COOLTRAINERF_KAE, .SeenText, .BeatenText

.AfterText
	text "I figured you"
	line "were an ordinary"

	para "lone trainer."
	line "Boy, was I wrong!"
	done

.SeenText
	text "Thom and I aren't"
	line "just some boring"
	cont "pair!"
	done

.BeatenText
	text "You're unusual,"
	line "too!"
	done

TrainerCamperDuff:
	generictrainer CAMPER, DUFF, EVENT_BEAT_CAMPER_DUFF, .SeenText, .BeatenText

.AfterText
	text "I was no match"
	line "for you…"
	done

.SeenText
	text "Watching over my"
	line "girlfriend makes"
	cont "my heart soar!"
	done

.BeatenText
	text "Thank you for the"
	line "awe-inspiring"
	cont "battle!"
	done

TrainerPicnickerEda:
	generictrainer PICNICKER, EDA, EVENT_BEAT_PICNICKER_EDA, .SeenText, .BeatenText

.AfterText
	text "You're really"
	line "something…"
	done

.SeenText
	text "My feelings for my"
	line "boyfriend are as"

	para "wide and deep as"
	line "the ocean."
	done

.BeatenText
	text "You should find a"
	line "wonderful partner,"
	cont "too."
	done
