SafariZoneGatePokecenter1F_MapEvents:
	def_warp_events
	warp_event  3,  7, SAFARI_ZONE_GATE, 2
	warp_event  4,  7, SAFARI_ZONE_GATE, 2
	warp_event  0,  7, POKECENTER_2F, 1

	def_coord_events

	def_bg_events

	def_object_events
	heal_event  3,  1, PAL_NPC_PURPLE
	chansey_event  4,  1
	object_event  6,  5, SPRITE_POKEFAN_M, SPRITEMOVEDATA_WALK_UP_DOWN, 1, 1, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGatePokecenter1FHikerText, -1

	object_const_def
	const SAFARIZONEGATEPOKECENTER1F_NURSE
	const SAFARIZONEGATEPOKECENTER1F_CHANSEY
	const SAFARIZONEGATEPOKECENTER1F_HIKER

SafariZoneGatePokecenter1F_MapScripts:
	def_scene_scripts

	def_callbacks

SafariZoneGatePokecenter1FHikerText:
	text "After a long walk"
	line "in the mountains"
	cont "to find a #mon"
	cont "Center, when you"
	cont "are just about to"
	cont "fall flat…"

	para "Then it feels like"
	line "you are in para-"
	cont "dise."
	done
