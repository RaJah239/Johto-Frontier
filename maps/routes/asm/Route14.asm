Route14_MapEvents:
	def_warp_events
	warp_event 67, 21, CLIFF_EDGE_GATE, 2
	warp_event 52, 17, CLIFF_CAVE, 1
	warp_event 53, 21, CLIFF_CAVE, 2
	warp_event 53, 29, CLIFF_CAVE, 3

	def_coord_events

	def_bg_events
	bg_event 34, 33, BGEVENT_ITEM + PEARL, EVENT_ROUTE_14_HIDDEN_PEARL
	bg_event 12, 28, BGEVENT_ITEM + STARDUST, EVENT_ROUTE_14_HIDDEN_STARDUST

	def_object_events
	object_event 39, 28, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14Revive, EVENT_ROUTE_14_REVIVE
	object_event 11, 24, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14MysticWater, EVENT_ROUTE_14_MYSTIC_WATER
	object_event 31, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14SilverPowder, EVENT_ROUTE_14_SILVER_POWDER
	object_event  7,  6, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, Route14StarPiece, EVENT_ROUTE_14_STAR_PIECE

	object_const_def
	const ROUTE14_POKE_BALL1
	const ROUTE14_POKE_BALL2
	const ROUTE14_POKE_BALL3
	const ROUTE14_POKE_BALL4

Route14_MapScripts:
	def_scene_scripts

	def_callbacks

Route14Revive:
	itemball REVIVE

Route14MysticWater:
	itemball MYSTIC_WATER

Route14SilverPowder:
	itemball SILVERPOWDER

Route14StarPiece:
	itemball STAR_PIECE
