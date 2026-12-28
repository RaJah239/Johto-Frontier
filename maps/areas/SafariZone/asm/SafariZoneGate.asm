SafariZoneGate_MapEvents:
	def_warp_events
	warp_event 11,  3, SAFARI_ZONE_ENTRANCE, 3
	warp_event  5,  9, SAFARI_ZONE_GATE_POKECENTER_1F, 1

	def_coord_events

	def_bg_events
	bg_event 12,  4, BGEVENT_JUMPTEXT, SafariZoneGateSignText
	bg_event  6,  9, BGEVENT_JUMPSTD, POKECENTER_SIGN_SCRIPT

	def_object_events
	object_event  4,  4, SPRITE_GENTLEMAN, SPRITEMOVEDATA_SPINRANDOM_SLOW, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGateGentlemanText, -1
	object_event  3,  4, SPRITE_CLEFAIRY, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, SafariZoneGateClefairyScript, -1
	object_event 17,  7, SPRITE_POKEFAN_F, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGatePokefanFText, -1
	object_event 18,  7, SPRITE_RHYDON, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, SafariZoneGateRhydonScript, -1
	object_event 17, 11, SPRITE_YOUNGSTER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGateYoungsterText, -1
	object_event 17, 15, SPRITE_GRAMPS, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, SafariZoneGateGrampsMartScript, -1
	object_event 18, 18, SPRITE_BEAUTY, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGateBeautyText, -1
	object_event 19, 18, SPRITE_SLOWPOKE, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, SafariZoneGateSlowpokeScript, -1
	object_event  9, 17, SPRITE_SUPER_NERD, SPRITEMOVEDATA_WALK_LEFT_RIGHT, 1, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGateSuperNerdText, -1
	object_event  6, 15, SPRITE_TEACHER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_PINK, OBJECTTYPE_SCRIPT, 0, SafariZoneGateTeacherMartScript, -1
	object_event  5, 15, SPRITE_NATU, SPRITEMOVEDATA_POKEMON, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, SafariZoneGateNatuScript, -1
	object_event  9, 10, SPRITE_TWIN, SPRITEMOVEDATA_WANDER, 1, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneGateTwinText, -1

	object_const_def
	const SAFARIZONEGATE_GENTLEMAN
	const SAFARIZONEGATE_CLEFAIRY
	const SAFARIZONEGATE_POKEFAN_F
	const SAFARIZONEGATE_RHYDON
	const SAFARIZONEGATE_YOUNGSTER
	const SAFARIZONEGATE_GRAMPS
	const SAFARIZONEGATE_BEAUTY
	const SAFARIZONEGATE_SLOWPOKE
	const SAFARIZONEGATE_SUPER_NERD
	const SAFARIZONEGATE_TEACHER
	const SAFARIZONEGATE_NATU
	const SAFARIZONEGATE_TWIN

SafariZoneGate_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, SafariZoneGateFlypointCallback

SafariZoneGateFlypointCallback:
	setflag ENGINE_FLYPOINT_SAFARI_ZONE_GATE
	endcallback

SafariZoneGateClefairyScript:
	opentext
	writetext SafariZoneGateClefairyText
	cry CLEFAIRY
	waitbutton
	closetext
	end

SafariZoneGateRhydonScript:
	opentext
	writetext SafariZoneGateRhydonText
	cry RHYDON
	waitbutton
	closetext
	end

SafariZoneGateSlowpokeScript:
	opentext
	writetext SafariZoneGateSlowpokeText1
	pause 30
	writetext SafariZoneGateSlowpokeText2
	cry SLOWPOKE
	waitbutton
	closetext
	end

SafariZoneGateNatuScript:
	opentext
	writetext SafariZoneGateNatuText
	cry NATU
	waitbutton
	closetext
	end

SafariZoneGateGrampsMartScript:
	faceplayer
	opentext
	writetext SafariZoneGateGrampsMartText
	waitbutton
	pokemart MARTTYPE_STANDARD, MART_SAFARI_GATE_DRINKS
	closetext
	end

SafariZoneGateTeacherMartScript:
	faceplayer
	opentext
	writetext SafariZoneGateTeacherMartText
	waitbutton
	pokemart MARTTYPE_STANDARD, MART_SAFARI_GATE
	closetext
	end

SafariZoneGateGentlemanText:
	text "The Safari Zone"
	line "is great!"

	para "I just kept going"
	line "after #mon!"

	para "That made my"
	line "Clefairy upset"
	cont "though."
	done

SafariZoneGateClefairyText:
	text "Clefairy: Pippi!"
	done

SafariZoneGateTwinText:
	text "I've always want-"
	line "ed to catch my"
	cont "first #mon at"
	cont "the Safari Zone."
	done

SafariZoneGatePokefanFText:
	text "……………………"

	para "I'm not a talker."
	done

SafariZoneGateRhydonText:
	text "Rhydon: ……………"
	line "……………………………………………"
	done

SafariZoneGateYoungsterText:
	text "Safari, safari,"
	line "it's so much fun."

	para "Safari, safari,"
	line "so interesting,"
	cont "huh!"

	para "So many #mon"
	line "are waiting for"
	cont "us!"

	para "…That's a song"
	line "I made up."

	para "I sing it when I"
	line "am in the Safari"
	cont "Zone."
	done

SafariZoneGateBeautyText:
	text "There are many"
	line "cute #mon to"
	cont "choose from, but"
	cont "nothing beats the"
	cont "cuteness of Slow-"
	cont "poke."

	para "People often say"
	line "that I look like"
	cont "one!"
	done

SafariZoneGateSlowpokeText1:
	text "Slowpoke: …"
	done

SafariZoneGateSlowpokeText2:
	text "<……>Yawn?"
	done

SafariZoneGateSuperNerdText:
	text "Safari Zone…"

	para "It makes me feel"
	line "like I am in a"
	cont "foreign country."

	para "It brings up a"
	line "strange feeling."
	done

SafariZoneGateGrampsMartText:
	text "I've decided to"
	line "carry #mon"
	cont "drinks."

	para "This will be new"
	line "to me, but I will"
	cont "do my best…"
	done

SafariZoneGateTeacherMartText:
	text "Oh, you want to"
	line "buy something?"

	para "Can you wait while"
	line "I get it ready?"

	para "Just a minute…"

	para "……………"
	done

SafariZoneGateNatuText:
	text "Natu: Tu!"
	done

SafariZoneGateSignText:
	text "Safari Zone"
	done
