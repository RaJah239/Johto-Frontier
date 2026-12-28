SafariZoneArea3_MapEvents:
	def_warp_events
	warp_event  8, 29, SAFARI_ZONE_AREA_2, 3
	warp_event  9, 29, SAFARI_ZONE_AREA_2, 4
	warp_event 26, 29, SAFARI_ZONE_AREA_1, 5
	warp_event 27, 29, SAFARI_ZONE_AREA_1, 6
	warp_event 35, 18, SAFARI_ZONE_AREA_4, 3
	warp_event 35, 19, SAFARI_ZONE_AREA_4, 4
	warp_event 17, 27, SAFARI_REST_HOUSE_AREA_3, 1

	def_coord_events

	def_bg_events
	bg_event 28,  4, BGEVENT_ITEM + BIG_MUSHROOM, EVENT_SAFARI_ZONE_AREA_3_HIDDEN_BIG_MUSHROOM_1
	bg_event 13, 16, BGEVENT_ITEM + BIG_MUSHROOM, EVENT_SAFARI_ZONE_AREA_3_HIDDEN_BIG_MUSHROOM_2
	bg_event 10, 28, BGEVENT_JUMPTEXT, SafariZoneArea3NoticeText
	bg_event 18, 28, BGEVENT_JUMPTEXT, SafariZoneRestHouseSignText
	bg_event 32, 16, BGEVENT_JUMPTEXT, SafariZoneArea3SignText
	bg_event 28, 26, BGEVENT_JUMPTEXT, SafariZoneArea3Sign2Text

	def_object_events
	object_event  8,  8, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea3Protein, EVENT_SAFARI_ZONE_AREA_3_PROTEIN
	object_event 25, 18, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, SafariZoneArea3Nugget, EVENT_SAFARI_ZONE_AREA_3_NUGGET

	object_const_def
	const SAFARIZONEAREA3_POKE_BALL1
	const SAFARIZONEAREA3_POKE_BALL2

SafariZoneArea3_MapScripts:
	def_scene_scripts

	def_callbacks

SafariZoneArea3Protein:
	itemball PROTEIN

SafariZoneArea3Nugget:
	itemball NUGGET

SafariZoneArea3SignText:
	text "Area 3 - Marshland"
	line "East: Area 4"
	done

SafariZoneArea3Sign2Text:
	text "Area 3 - Marshland"
	line "South: Area 1"
	done

SafariZoneArea3NoticeText:
	text "Notice"

	para "We are not in any"
	line "way responsible"
	cont "for any lost or"
	cont "dropped items."
	done
