SilverCaveRoom1_MapEvents:
	def_warp_events
	warp_event  9, 43, SILVER_CAVE_OUTSIDE, 2
	warp_event  9,  3, SILVER_CAVE_LOWER_MOUNTAINSIDE, 1

	def_coord_events

	def_bg_events
	bg_event 16, 33, BGEVENT_ITEM + MASTER_BALL, EVENT_SILVER_CAVE_ROOM_1_MASTER_BALL
	bg_event 17, 22, BGEVENT_ITEM + SHINY_BALL, EVENT_SILVER_CAVE_ROOM_1_SHINY_BALL

	def_object_events
	object_event  4, 19, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom1MaxElixer, EVENT_SILVER_CAVE_ROOM_1_MAX_ELIXER
	object_event 15, 39, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom1Protein, EVENT_SILVER_CAVE_ROOM_1_PROTEIN
	object_event  5, 40, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom1EscapeRope, EVENT_SILVER_CAVE_ROOM_1_ESCAPE_ROPE
	object_event  7, 28, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom1UltraBall, EVENT_SILVER_CAVE_ROOM_1_ULTRA_BALL

	object_const_def
	const SILVERCAVEROOM1_POKE_BALL1
	const SILVERCAVEROOM1_POKE_BALL2
	const SILVERCAVEROOM1_POKE_BALL3
	const SILVERCAVEROOM1_POKE_BALL4

SilverCaveRoom1_MapScripts:
	def_scene_scripts

	def_callbacks

SilverCaveRoom1MaxElixer:
	itemball MAX_ELIXER
SilverCaveRoom1Protein:
	itemball PROTEIN
SilverCaveRoom1EscapeRope:
	itemball ESCAPE_ROPE
SilverCaveRoom1UltraBall:
	itemball ULTRA_BALL
