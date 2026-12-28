SafariRestHouseArea4_MapEvents:
	def_warp_events
	warp_event  2,  7, SAFARI_ZONE_AREA_4, 5
	warp_event  3,  7, SAFARI_ZONE_AREA_4, 5

	def_coord_events

	def_bg_events
	bg_event  4,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  5,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  6,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  7,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT

	def_object_events
	object_event  7,  2, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea4PokefanMText, -1
	object_event  3,  5, SPRITE_COOLTRAINER_M, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea4CooltrainerMText, -1

	object_const_def
	const SAFARIRESTHOUSEAREA4_POKEFAN_M
	const SAFARIRESTHOUSEAREA4_COOLTRAINER_M

SafariRestHouseArea4_MapScripts:
	def_scene_scripts

	def_callbacks

SafariRestHouseArea4PokefanMText:
	text "Thank goodness for"
	line "this Rest House…"

	para "The peaks here are"
	line "quite a hiking"
	cont "challenge."
	done

SafariRestHouseArea4CooltrainerMText:
	text "I just caught a"
	line "Chansey!"

	para "It was difficult"
	line "finding one, but"
	cont "it was worth it."
	done
