Route1Route20Gate_MapEvents:
	def_warp_events
	warp_event  4,  0, ROUTE_20, 1
	warp_event  5,  0, ROUTE_20, 2
	warp_event  4,  7, ROUTE_1, 1
	warp_event  5,  7, ROUTE_1, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  0,  4, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, Route1Route20GateOfficerText, -1
	object_event  6,  4, SPRITE_YOUNGSTER, SPRITEMOVEDATA_WALK_UP_DOWN, 0, 1, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, Route1Route20GateYoungsterText, -1

	object_const_def
	const ROUTE1ROUTE20GATE_OFFICER
	const ROUTE1ROUTE20GATE_YOUNGSTER

Route1Route20Gate_MapScripts:
	def_scene_scripts

	def_callbacks

Route1Route20GateOfficerText:
	text "You can't climb"
	line "ledges."

	para "But you can jump"
	line "down from them to"
	cont "take a shortcut."
	done

Route1Route20GateYoungsterText:
	text "Different kinds of"
	line "#mon appear"
	cont "past here."

	para "If you want to"
	line "catch them all,"
	cont "you have to look"
	cont "everywhere."
	done
