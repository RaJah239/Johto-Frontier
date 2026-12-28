Route16EcruteakGate_MapEvents:
	def_warp_events
	warp_event  0,  4, ECRUTEAK_CITY, 2
	warp_event  0,  5, ECRUTEAK_CITY, 3
	warp_event  9,  4, ROUTE_16, 1
	warp_event  9,  5, ROUTE_16, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event  5,  2, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, Route16EcruteakGateOfficerText, -1

	object_const_def
	const ROUTE16ECRUTEAKGATE_OFFICER

Route16EcruteakGate_MapScripts:
	def_scene_scripts

	def_callbacks

Route16EcruteakGateOfficerText:
	text "Mt.Mortar is like"
	line "a maze inside."

	para "Be careful. Don't"
	line "get lost in there."
	done
