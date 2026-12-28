; The Safari Game (the Safari Zone Entrance in maps/areas/SafariZone): a fee
; buys SAFARI_ZONE_BALLS Safari Balls and SAFARI_ZONE_STEPS steps in the four
; areas and their rest houses. Wild battles there are Safari battles
; (StartBattle, SafariBattleTurn). It ends when the steps or the balls run out,
; or on Quit from the start menu (StartMenu_Quit).

GiveSafariBalls:
	ld a, SAFARI_ZONE_BALLS
	ld [wSafariBallsRemaining], a
	ld a, HIGH(SAFARI_ZONE_STEPS)
	ld [wSafariStepsRemaining], a
	ld a, LOW(SAFARI_ZONE_STEPS)
	ld [wSafariStepsRemaining + 1], a
	ret

DoSafariStep::
; From CountStep. Returns carry if a script was started: the steps ran out, or
; the balls did (a fallback: Script_reloadmapafterbattle ends the game right
; after the battle that used the last ball). Away from the Safari Zone
; (Fly, Teleport, Escape Rope), the game just ends.
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	jr z, .no_script
	call CheckSafariGameMap
	jr nc, .left_safari_zone
	ld a, [wSafariBallsRemaining]
	and a
	jr z, .out_of_balls
	ld hl, wSafariStepsRemaining
	ld a, [hli]
	ld d, a
	ld e, [hl]
	dec de
	ld a, e
	ld [hld], a
	ld [hl], d
	or d
	jr z, .time_up
.no_script
	and a
	ret

.left_safari_zone
	res STATUSFLAGS2_SAFARI_GAME_F, [hl]
	and a
	ret

.out_of_balls
	ld a, BANK(SafariZoneOutOfBallsScript)
	ld hl, SafariZoneOutOfBallsScript
	jr .script

.time_up
	ld a, BANK(SafariZoneTimeUpScript)
	ld hl, SafariZoneTimeUpScript
.script
	call CallScript
	scf
	ret

CheckSafariGameMap:
; carry if the player is in a Safari Zone area or rest house
	assert GROUP_SAFARI_ZONE_AREA_1 == GROUP_SAFARI_REST_HOUSE_AREA_4
	assert MAP_SAFARI_ZONE_AREA_4 == MAP_SAFARI_ZONE_AREA_1 + 3
	assert MAP_SAFARI_REST_HOUSE_AREA_1 == MAP_SAFARI_ZONE_AREA_4 + 1
	assert MAP_SAFARI_REST_HOUSE_AREA_4 == MAP_SAFARI_REST_HOUSE_AREA_1 + 3
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE_AREA_1
	jr nz, .no
	ld a, [wMapNumber]
	cp MAP_SAFARI_ZONE_AREA_1
	jr c, .no
	cp MAP_SAFARI_REST_HOUSE_AREA_4 + 1
	ret
.no
	and a
	ret

SafariZoneBattleScript::
	randomwildmon
	startbattle
	reloadmapafterbattle ; ends the game here if that was the last ball
	end

SafariZoneTimeUpScript:
	playsound SFX_ELEVATOR_END
	opentext
	writetext SafariZoneTimeUpText
	waitbutton
	closetext
	farsjump SafariZoneEntrance_GameOverScript

SafariZoneOutOfBallsScript::
	playsound SFX_ELEVATOR_END
	opentext
	writetext SafariZoneOutOfBallsText
	waitbutton
	closetext
	farsjump SafariZoneEntrance_GameOverScript

SafariZoneTimeUpText:
	text "PA: Ding-dong!"

	para "Time's up!"

	para "PA: Your Safari"
	line "Game is over!"
	done

SafariZoneOutOfBallsText:
	text "PA: Ding-dong!"

	para "You are out of"
	line "Safari Balls!"

	para "PA: Your Safari"
	line "Game is over!"
	done
