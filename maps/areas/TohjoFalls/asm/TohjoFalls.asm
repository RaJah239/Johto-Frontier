TohjoFalls_MapEvents:
	def_warp_events
	warp_event 13, 15, ROUTE_19, 2
	warp_event 25, 15, ROUTE_19, 3

	def_coord_events

	def_bg_events
	bg_event 10, 14, BGEVENT_IFNOTSET, TohjoFallsAmbrosiaScript

	def_object_events
	object_event  2,  6, SPRITE_POKE_BALL, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_ITEMBALL, 0, TohjoFallsMoonStone, EVENT_TOHJO_FALLS_MOON_STONE

	object_const_def
	const TOHJOFALLS_POKE_BALL

TohjoFalls_MapScripts:
	def_scene_scripts

	def_callbacks

TohjoFallsMoonStone:
	itemball MOON_STONE

TohjoFallsAmbrosiaScript:
	conditional_event EVENT_TOHJO_FALLS_AMBROSIA, .Script

.Script:
	opentext
	setval MOD_AMBROSIA
	special GiveMod
	setevent EVENT_TOHJO_FALLS_AMBROSIA
	writethistext
		text "<PLAYER> found"
		line "the Ambrosia mod!"
		done
	special ShowModIcon
	playsound SFX_KEY_ITEM
	waitsfx
	promptbutton
	jumpthisopenedtext
		text "Equip it from Mods"
		line "in the menu to"
		cont "fully heal after"
		cont "outdoor battles!"
		done
