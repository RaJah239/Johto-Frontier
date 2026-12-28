SafariZoneArea4_MapEvents:
	def_warp_events
	warp_event  8, 38, SAFARI_ZONE_AREA_1, 7
	warp_event  8, 39, SAFARI_ZONE_AREA_1, 8
	warp_event  6, 24, SAFARI_ZONE_AREA_3, 5
	warp_event  6, 25, SAFARI_ZONE_AREA_3, 6
	warp_event 19, 13, SAFARI_REST_HOUSE_AREA_4, 1

	def_coord_events

	def_bg_events
	bg_event 22,  5, BGEVENT_ITEM + REVIVE, EVENT_SAFARI_ZONE_AREA_4_HIDDEN_REVIVE
	bg_event 13, 26, BGEVENT_ITEM + X_ACCURACY, EVENT_SAFARI_ZONE_AREA_4_HIDDEN_X_ACCURACY
	bg_event 20, 14, BGEVENT_JUMPTEXT, SafariZoneRestHouseSignText
	bg_event 10, 38, BGEVENT_JUMPTEXT, SafariZoneArea4SignText
	bg_event  8, 24, BGEVENT_JUMPTEXT, SafariZoneArea4Sign2Text

	def_object_events
	object_event 27, 43, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea4FullHeal, EVENT_SAFARI_ZONE_AREA_4_FULL_HEAL
	object_event 18, 20, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea4HardStone, EVENT_SAFARI_ZONE_AREA_4_HARD_STONE
	object_event  8, 33, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea4ThunderStone, EVENT_SAFARI_ZONE_AREA_4_THUNDERSTONE

	object_const_def
	const SAFARIZONEAREA4_POKE_BALL1
	const SAFARIZONEAREA4_POKE_BALL2
	const SAFARIZONEAREA4_POKE_BALL3

SafariZoneArea4_MapScripts:
	def_scene_scripts

	def_callbacks

SafariZoneArea4FullHeal:
	itemball FULL_HEAL

SafariZoneArea4HardStone:
	itemball HARD_STONE

SafariZoneArea4ThunderStone:
	itemball THUNDERSTONE

SafariZoneArea4SignText:
	text "Area 4 - Peaks"
	line "West: Area 1"
	done

SafariZoneArea4Sign2Text:
	text "Area 4 - Peaks"
	line "West: Area 3"
	done
