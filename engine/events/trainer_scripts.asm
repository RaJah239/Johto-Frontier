TalkToTrainerScript::
	faceplayer
	trainerflagaction CHECK_FLAG
	iftrue RematchScript
	loadtemptrainer
	encountermusic
	sjump StartBattleWithMapTrainerScript

SeenByTrainerScript::
	loadtemptrainer
	encountermusic
	showemote EMOTE_SHOCK, LAST_TALKED, 30
	callasm TrainerWalkToPlayer
	applymovementlasttalked wMovementBuffer
	writeobjectxy LAST_TALKED
	faceobject PLAYER, LAST_TALKED
	; fallthrough

StartBattleWithMapTrainerScript:
	isdialogueminimal
	iftrue .skipthis

	opentext
.skipthis
	; fallthrough

RematchStartBattleWithMapTrainerScript:
	isdialogueminimal
	iftrue .skipthis

	trainertext TRAINERTEXT_SEEN
	waitbutton
	closetext
.skipthis
	loadtemptrainer
	startbattle
	reloadmapafterbattle
	trainerflagaction SET_FLAG
	loadmem wRunningTrainerBattleScript, -1
	; fallthrough

AlreadyBeatenTrainerScript:
	scripttalkafter

RematchScript:
	isdialogueminimal
	iftrue .skipthis

	scall AlreadyBeatenTrainerScript
	sjump .load_trainer

.skipthis
	opentext
.load_trainer
	readmem wNoRematch
	iftrue .NoRematch
	writetext AskForARematchText
; The "Rematch Prompt" option only decides which of the two commands
; asks the question; both return carry when the player says no.
	callasm RematchPromptOrder
	iftrue .NoYesOrder
	yesorno
	sjump .GotChoice
.NoYesOrder:
	nooryes
.GotChoice:
	iffalse .refused
	callasm SetRematchReduced
    loadtemptrainer
	encountermusic
	sjump RematchStartBattleWithMapTrainerScript

.refused:
	closetext
	end

.NoRematch:
	loadmem wNoRematch, 0
	closetext
	end

AskForARematchText:
	text "Up for a rematch?"
	done

RematchPromptOrder:
; Sets wScriptVar to TRUE when "Rematch Prompt" is "NoOrYes" and FALSE
; when it is the "YesOrNo" default, so the iftrue picks the command.
	ld a, [wTextboxFlags]
	bit REMATCH_NOYES_F, a
	ld a, FALSE ; no-optimize a = 0 (flags used)
	jr z, .store
	inc a
.store
	ld [wScriptVar], a
	ret

SetRematchReduced:
; Rematches give 1/4 EXP and money, until all 8 Johto badges are obtained.
	ld a, [wJohtoBadges]
	inc a ; all 8 badges = $ff
	ld a, FALSE ; no-optimize a = 0 (flags used)
	jr z, .store
	inc a ; TRUE
.store
	ld [wTrainerRematchReduced], a
	ret
