Route15_MapEvents:
	def_warp_events

	def_coord_events

	def_bg_events
	bg_event 27,  9, BGEVENT_JUMPTEXT, Route15SignText

	def_object_events
	object_event  4, 11, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route15Nugget, EVENT_ROUTE_15_NUGGET

	object_const_def
	const ROUTE15_POKE_BALL

Route15_MapScripts:
	def_scene_scripts

	def_callbacks

Route15Nugget:
	itemball NUGGET

Route15SignText:
	text "Route 15"
	line "Safari Zone ahead"
	done
