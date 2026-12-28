SafariZoneEntrance_MapEvents:
	def_warp_events
	warp_event  3,  0, SAFARI_ZONE_AREA_1, 1
	warp_event  2,  9, SAFARI_ZONE_GATE, 1
	warp_event  3,  9, SAFARI_ZONE_GATE, 1

	def_coord_events

	def_bg_events

	def_object_events
	object_event  0,  6, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_COMMAND, jumptextfaceplayer, SafariZoneEntranceOfficerText, -1
	object_event  3,  2, SPRITE_OFFICER, SPRITEMOVEDATA_STANDING_DOWN, 0, 0, -1, -1, PAL_NPC_GREEN, OBJECTTYPE_SCRIPT, 0, SafariZoneEntranceMainOfficerScript, -1
	object_event  8,  6, SPRITE_GENTLEMAN, SPRITEMOVEDATA_STANDING_LEFT, 0, 0, -1, -1, PAL_NPC_BROWN, OBJECTTYPE_SCRIPT, 0, SafariZoneEntranceBaobaScript, -1

	object_const_def
	const SAFARIZONEENTRANCE_OFFICER
	const SAFARIZONEENTRANCE_MAIN_OFFICER
	const SAFARIZONEENTRANCE_BAOBA

SafariZoneEntrance_MapScripts:
	def_scene_scripts
	scene_script SafariZoneEntranceNoopScene,       SCENE_SAFARIZONEENTRANCE_NOOP
	scene_script SafariZoneEntranceLeaveEarlyScene, SCENE_SAFARIZONEENTRANCE_LEAVE_EARLY

	def_callbacks
	callback MAPCALLBACK_NEWMAP, SafariZoneEntranceCheckIfGameRunningCallback
	callback MAPCALLBACK_OBJECTS, SafariZoneEntranceMoveOfficerCallback

SafariZoneEntranceLeaveEarlyScene:
	sdefer SafariZoneEntranceLeavingEarlyScript
SafariZoneEntranceNoopScene:
	end

SafariZoneEntranceCheckIfGameRunningCallback:
	checkflag ENGINE_SAFARI_ZONE
	iftrue .GameIsRunning
	setscene SCENE_SAFARIZONEENTRANCE_NOOP
	endcallback

.GameIsRunning:
	setscene SCENE_SAFARIZONEENTRANCE_LEAVE_EARLY
	endcallback

SafariZoneEntranceMoveOfficerCallback:
; During a Safari Game the officer stands aside, off the way in.
	checkflag ENGINE_SAFARI_ZONE
	iffalse .Done
	moveobject SAFARIZONEENTRANCE_MAIN_OFFICER, 2, 1
.Done:
	endcallback

SafariZoneEntranceMainOfficerScript:
	faceplayer
	opentext
	writetext SafariZoneEntranceWelcomeText
	yesorno
	iffalse .Declined
	readvar VAR_BOXSPACE
	ifequal 0, .BoxFull
	checkmoney YOUR_MONEY, SAFARI_ZONE_FEE
	ifequal HAVE_LESS, .NotEnoughMoney
	playsound SFX_TRANSACTION
	takemoney YOUR_MONEY, SAFARI_ZONE_FEE
	writetext SafariZoneEntranceThatllBeText
	promptbutton
	writetext SafariZoneEntranceReceivedBallsText
	playsound SFX_GOT_SAFARI_BALLS
	waitsfx
	writetext SafariZoneEntranceGoodLuckText
	waitbutton
	closetext
	setflag ENGINE_SAFARI_ZONE
	special GiveSafariBalls
	applymovement SAFARIZONEENTRANCE_MAIN_OFFICER, SafariZoneEntranceOfficerStepsAsideMovement
	applymovement PLAYER, SafariZoneEntrancePlayerEntersMovement
.EnterSafariZone:
	playsound SFX_ENTER_DOOR
	special FadeOutPalettes
	waitsfx
	warpfacing UP, SAFARI_ZONE_AREA_1, 18, 25
	end

.Declined:
	writetext SafariZoneEntranceComeAgainText
	waitbutton
	closetext
	end

.BoxFull:
	writetext SafariZoneEntranceBoxFullText
	waitbutton
	closetext
	end

.NotEnoughMoney:
	writetext SafariZoneEntranceNotEnoughMoneyText
	waitbutton
	closetext
	end

SafariZoneEntranceLeavingEarlyScript:
	applymovement PLAYER, SafariZoneEntrancePlayerStepsDownMovement
	turnobject SAFARIZONEENTRANCE_MAIN_OFFICER, RIGHT
	opentext
	writetext SafariZoneEntranceLeavingEarlyText
	yesorno
	iffalse .GoBack
	writetext SafariZoneEntranceReturnBallsText
	waitbutton
	closetext
	clearflag ENGINE_SAFARI_ZONE
	applymovement PLAYER, SafariZoneEntrancePlayerLeavesMovement
	sjump SafariZoneEntranceOfficerReturnsScript

.GoBack:
	writetext SafariZoneEntranceGoodLuckShortText
	waitbutton
	closetext
	applymovement PLAYER, SafariZoneEntrancePlayerStepsUpMovement
	sjump SafariZoneEntranceMainOfficerScript.EnterSafariZone

SafariZoneEntrance_GameOverScript::
; The steps or the balls ran out, or Quit: back to the entrance (whose
; callbacks still see the game running and move the officer aside).
	special FadeOutPalettes
	playsound SFX_ENTER_DOOR
	waitsfx
	warpfacing DOWN, SAFARI_ZONE_ENTRANCE, 3, 0
	clearflag ENGINE_SAFARI_ZONE
	applymovement PLAYER, SafariZoneEntrancePlayerWalksOutMovement
SafariZoneEntranceOfficerReturnsScript:
	applymovement SAFARIZONEENTRANCE_MAIN_OFFICER, SafariZoneEntranceOfficerReturnsMovement
	setscene SCENE_SAFARIZONEENTRANCE_NOOP
	opentext
	writetext SafariZoneEntranceNextVisitText
	waitbutton
	closetext
	end

SafariZoneEntranceOfficerStepsAsideMovement:
	step UP
	step LEFT
	turn_head RIGHT
	step_end

SafariZoneEntranceOfficerReturnsMovement:
	step RIGHT
	step DOWN
	step_end

SafariZoneEntrancePlayerEntersMovement:
	step UP
	step UP
SafariZoneEntrancePlayerStepsUpMovement:
	step UP
	step_end

SafariZoneEntrancePlayerStepsDownMovement:
	step DOWN
	turn_head LEFT
	step_end

SafariZoneEntrancePlayerWalksOutMovement:
	step DOWN
SafariZoneEntrancePlayerLeavesMovement:
	step DOWN
	step DOWN
	turn_head UP
	step_end

SafariZoneEntranceOfficerText:
	text "The Safari Zone"
	line "has 4 areas for"
	cont "you to explore."

	para "Each area has"
	line "different kinds"
	cont "of #mon."

	para "Use the Safari"
	line "Balls we provide"
	cont "to catch whatever"
	cont "#mon you want!"

	para "When you run out"
	line "of steps or Safari"
	cont "Balls, it's game"
	cont "over for you!"

	para "Before you enter,"
	line "make sure you have"
	cont "room in your PC"
	cont "for new #mon!"
	done

SafariZoneEntranceWelcomeText:
	text "Welcome to the"
	line "Safari Zone!"

	para "For just ¥500,"
	line "you can catch all"
	cont "the #mon you"
	cont "want in the park!"

	para "Would you like to"
	line "play?"
	done

SafariZoneEntranceComeAgainText:
	text "OK! Please come"
	line "again!"
	done

SafariZoneEntranceThatllBeText:
	text "That'll be ¥500"
	line "please!"

	para "We only allow the"
	line "use of our Safari"
	cont "Balls here."
	done

SafariZoneEntranceReceivedBallsText:
	text "<PLAYER> received"
	line "30 Safari Balls."
	done

SafariZoneEntranceGoodLuckText:
	text "You have 500 steps."

	para "We'll call you on"
	line "the PA when you"
	cont "run out of steps"
	cont "or Safari Balls!"

	para "Good luck!"
	done

SafariZoneEntranceNotEnoughMoneyText:
	text "Oh dear, you don't"
	line "have enough money."
	done

SafariZoneEntranceBoxFullText:
	text "Uh-oh…"
	line "Both your party"

	para "and your PC Box"
	line "are full."

	para "You have no room"
	line "for any #mon"
	cont "you catch."

	para "Please make room"
	line "in your party or"

	para "your PC Box, then"
	line "come see me."
	done

SafariZoneEntranceLeavingEarlyText:
	text "Oh, are you"
	line "leaving early?"
	done

SafariZoneEntranceReturnBallsText:
	text "Please return any"
	line "Safari Balls you"
	cont "have left."
	done

SafariZoneEntranceGoodLuckShortText:
	text "Good luck!"
	done

SafariZoneEntranceNextVisitText:
	text "Did you get a"
	line "good catch?"

	para "We look forward to"
	line "your next visit!"
	done

SafariZoneEntranceBaobaScript:
	faceplayer
	opentext
	checkevent EVENT_GOT_LUCKY_EGG_FROM_BAOBA
	iftrue_jumpopenedtext SafariZoneEntranceBaobaText
	writetext SafariZoneEntranceBaobaText
	promptbutton
	writetext SafariZoneEntranceBaobaGiftText
	promptbutton
	verbosegiveitem LUCKY_EGG
	iffalse_endtext
	setevent EVENT_GOT_LUCKY_EGG_FROM_BAOBA
	jumpthisopenedtext

	text "It helps a #mon"
	line "grow faster."
	done

SafariZoneEntranceBaobaGiftText:
	text "Here, a little"
	line "something for my"
	cont "first visitors!"
	done

SafariZoneEntranceBaobaText:
	text "Baoba: Hello!"
	line "So glad you made"
	cont "it here."

	para "I used to run a"
	line "Safari Zone in"
	cont "Fuchsia City, but"
	cont "I decided to ex-"
	cont "pand the business"
	cont "to Johto."

	para "I hope you enjoy"
	line "your time here!"
	done
