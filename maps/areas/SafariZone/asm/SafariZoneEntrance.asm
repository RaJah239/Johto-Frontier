SafariZoneEntrance_MapEvents:
	def_warp_events
	warp_event  3,  0, SAFARI_ZONE_AREA_1, 1
	warp_event  2,  9, SAFARI_ZONE_GATE, 1
	warp_event  3,  9, SAFARI_ZONE_GATE, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  0,  6, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneEntranceOfficerText, -1
	object_event  3,  2, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneEntranceMainOfficerText, -1
	object_event  8,  6, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneEntranceBaobaText, -1

	object_const_def
	const SAFARIZONEENTRANCE_OFFICER
	const SAFARIZONEENTRANCE_MAIN_OFFICER
	const SAFARIZONEENTRANCE_BAOBA

SafariZoneEntrance_MapScripts:
	def_scene_scripts

	def_callbacks

SafariZoneEntranceOfficerText:
	text "The Safari Zone"
	line "has 4 areas for"
	cont "you to explore."

	para "Each area has"
	line "different kinds"
	cont "of #mon."
	done

SafariZoneEntranceMainOfficerText:
	text "Welcome to the"
	line "Safari Zone!"
	done

SafariZoneEntranceBaobaText:
	text "Baoba: Hello!"
	line "So glad you made"
	cont "it here."

	para "I used to run a"
	line "Safari Zone in"
	cont "Fuchsia City, but"
	cont "I decided to ex-"
	cont "pand the business"
	cont "to Johto."

	para "I hope you enjoy"
	line "your time here!"
	done
