SafariRestHouseArea3_MapEvents:
	def_warp_events
	warp_event  2,  7, SAFARI_ZONE_AREA_3, 7
	warp_event  3,  7, SAFARI_ZONE_AREA_3, 7

	def_coord_events

	def_bg_events
	bg_event  4,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  5,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  6,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  7,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT

	def_object_events
	object_event  7,  2, SPRITE_FISHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea3FisherText, -1
	object_event  3,  5, SPRITE_COOLTRAINER_F, SPRITEMOVEDATA_SPINCOUNTERCLOCKWISE, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea3CooltrainerFText, -1

	object_const_def
	const SAFARIRESTHOUSEAREA3_FISHER
	const SAFARIRESTHOUSEAREA3_COOLTRAINER_F

SafariRestHouseArea3_MapScripts:
	def_scene_scripts

	def_callbacks

SafariRestHouseArea3FisherText:
	text "I really need a"
	line "break from all"
	cont "that walking."

	para "You need to do a"
	line "lot of it if you"
	cont "want to find the"
	cont "rarer #mon."
	done

SafariRestHouseArea3CooltrainerFText:
	text "Using Bait makes"
	line "the wild #mon"
	cont "less likely to"
	cont "flee…"

	para "But it also makes"
	line "it harder to"
	cont "catch."

	para "Likewise, throwing"
	line "a Rock makes them"
	cont "easier to catch"
	cont "but more likely to"
	cont "flee…"

	para "It's a difficult"
	line "choice."
	done
