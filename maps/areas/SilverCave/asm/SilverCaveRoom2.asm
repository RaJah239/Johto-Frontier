SilverCaveRoom2_MapEvents:
	def_warp_events
	warp_event 17, 37, SILVER_CAVE_LOWER_MOUNTAINSIDE, 2
	warp_event 15,  1, SILVER_CAVE_UPPER_MOUNTAINSIDE, 1
	warp_event 13, 27, SILVER_CAVE_ITEM_ROOMS, 1
	warp_event 11, 11, SILVER_CAVE_ITEM_ROOMS, 2
	warp_event 23,  9, SILVER_CAVE_ITEM_ROOMS, 3

	def_coord_events

	def_bg_events
	bg_event 14, 37, BGEVENT_ITEM + MAX_POTION, EVENT_SILVER_CAVE_ROOM_2_HIDDEN_MAX_POTION

	def_object_events
	chanseyheal_event 24, 36
	porygonpc_event 25, 37, PAL_NPC_RED
	object_event 24, 16, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom2Calcium, EVENT_SILVER_CAVE_ROOM_2_CALCIUM
	object_event 22, 30, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom2UltraBall, EVENT_SILVER_CAVE_ROOM_2_ULTRA_BALL
	object_event  4, 26, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SilverCaveRoom2Crystal, EVENT_SILVER_CAVE_ROOM_2_CRYSTAL

	object_const_def
	const SILVERCAVEROOM2_CHANSEY
	const SILVERCAVEROOM2_PORYGON_PC
	const SILVERCAVEROOM2_POKE_BALL1
	const SILVERCAVEROOM2_POKE_BALL2
	const SILVERCAVEROOM2_POKE_BALL3

SilverCaveRoom2_MapScripts:
	def_scene_scripts

	def_callbacks

SilverCaveRoom2Calcium:
	itemball CALCIUM
SilverCaveRoom2UltraBall:
	itemball ULTRA_BALL
SilverCaveRoom2Crystal:
	itemball CRYSTAL
