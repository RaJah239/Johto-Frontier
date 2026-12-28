SafariRestHouseArea2_MapEvents:
	def_warp_events
	warp_event  2,  7, SAFARI_ZONE_AREA_2, 5
	warp_event  3,  7, SAFARI_ZONE_AREA_2, 5

	def_coord_events

	def_bg_events
	bg_event  4,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  5,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  6,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT
	bg_event  7,  1, BGEVENT_JUMPSTD, DIFFICULT_BOOKSHELF_SCRIPT

	def_object_events
	object_event  1,  3, SPRITE_SCIENTIST, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea2ScientistText, -1
	object_event  5,  5, SPRITE_POKEFAN_M, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea2PokefanMText, -1
	object_event  6,  5, SPRITE_TWIN, SPRITEMOVEDATA_SPINRANDOM_FAST, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariRestHouseArea2TwinText, -1

	object_const_def
	const SAFARIRESTHOUSEAREA2_SCIENTIST
	const SAFARIRESTHOUSEAREA2_POKEFAN_M
	const SAFARIRESTHOUSEAREA2_TWIN

SafariRestHouseArea2_MapScripts:
	def_scene_scripts

	def_callbacks

SafariRestHouseArea2ScientistText:
	text "I came here to"
	line "study how the wild"
	cont "#mon adapt to"
	cont "their environment."

	para "Although I did pay"
	line "the fee, I haven't"
	cont "actually tried to"
	cont "catch any yet…"
	done

SafariRestHouseArea2PokefanMText:
	text "It sure got hotter"
	line "all of a sudden."

	para "Maybe that's why"
	line "the #mon are"
	cont "different in this"
	cont "area…"
	done

SafariRestHouseArea2TwinText:
	text "I wonder what the"
	line "Bait tastes like?"

	para "My daddy won't let"
	line "me taste it."
	done
