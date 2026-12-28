SafariZoneArea1_MapEvents:
	def_warp_events
	warp_event 18, 25, SAFARI_ZONE_ENTRANCE, 1
	warp_event 19, 25, SAFARI_ZONE_ENTRANCE, 1
	warp_event  4, 15, SAFARI_ZONE_AREA_2, 1
	warp_event  4, 14, SAFARI_ZONE_AREA_2, 2
	warp_event 14,  4, SAFARI_ZONE_AREA_3, 3
	warp_event 15,  4, SAFARI_ZONE_AREA_3, 4
	warp_event 33, 10, SAFARI_ZONE_AREA_4, 1
	warp_event 33, 11, SAFARI_ZONE_AREA_4, 2
	warp_event 27, 21, SAFARI_REST_HOUSE_AREA_1, 1

	def_coord_events

	def_bg_events
	bg_event 18, 22, BGEVENT_JUMPTEXT, SafariZoneArea1TrainerTipsText
	bg_event 21,  7, BGEVENT_ITEM + SILVER_LEAF, EVENT_SAFARI_ZONE_AREA_1_HIDDEN_SILVER_LEAF
	bg_event 28, 22, BGEVENT_JUMPTEXT, SafariZoneRestHouseSignText
	bg_event  6, 12, BGEVENT_JUMPTEXT, SafariZoneArea1SignText

	def_object_events
	object_event 27,  7, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea1MiracleSeed, EVENT_SAFARI_ZONE_AREA_1_MIRACLE_SEED
	object_event 17, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea1Lemonade, EVENT_SAFARI_ZONE_AREA_1_LEMONADE

	object_const_def
	const SAFARIZONEAREA1_POKE_BALL1
	const SAFARIZONEAREA1_POKE_BALL2

SafariZoneArea1_MapScripts:
	def_scene_scripts

	def_callbacks

SafariZoneArea1MiracleSeed:
	itemball MIRACLE_SEED

SafariZoneArea1Lemonade:
	itemball LEMONADE

SafariZoneRestHouseSignText:
	text "Rest House"
	done

SafariZoneArea1SignText:
	text "Area 1 - Plains"
	line "West: Area 2"
	done

SafariZoneArea1TrainerTipsText:
	text "Trainer Tips"

	para "Press the Start"
	line "button to check"
	cont "remaining time!"
	done
