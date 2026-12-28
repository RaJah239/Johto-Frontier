SafariRestHouseArea1_MapEvents:
	def_warp_events
	warp_event  2,  7, SAFARI_ZONE_AREA_1, 9
	warp_event  3,  7, SAFARI_ZONE_AREA_1, 9

	def_coord_events

	def_bg_events
	bg_event  4,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  5,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  6,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  7,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT

	def_object_events
	object_event  5,  2, SPRITE_LASS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea1LassText, -1
	object_event  2,  4, SPRITE_SUPER_NERD, SPRITEMOVEDATA_WANDER, 2, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea1SuperNerdText, -1

	object_const_def
	const SAFARIRESTHOUSEAREA1_LASS
	const SAFARIRESTHOUSEAREA1_SUPER_NERD

SafariRestHouseArea1_MapScripts:
	def_scene_scripts

	def_callbacks

SafariRestHouseArea1LassText:
	text "There are so many"
	line "#mon here that"
	cont "can't be found"
	cont "anywhere else in"
	cont "Johto."

	para "I want them all!"
	done

SafariRestHouseArea1SuperNerdText:
	text "I'm running out of"
	line "Safari Balls."

	para "I had better be"
	line "careful from now"
	cont "on or my Safari"
	cont "Game is over!"
	done
