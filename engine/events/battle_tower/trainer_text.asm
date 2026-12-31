BattleTowerText::
; Print text c for trainer [wBT_OTTrainerClass]
; 1: Intro text
; 2: Player lost
; 3: Player won
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBT_OTTrainerClass)
	ldh [rSVBK], a
if DEF(_CRYSTAL11)
	ld hl, wBT_OTTrainerClass
else
; BUG: Instead of loading the trainer class,
; Crystal 1.0 loads the 6th character in the trainer's
; name, then uses it to get the trainer's gender.
; As a consequence, the enemy trainer's dialog will
; always be sampled from the female array.
	ld hl, wBT_OTName + NAME_LENGTH_JAPANESE - 1
endc
	ld a, [hl]
	dec a
	ld e, a
	ld d, 0
	ld hl, BTTrainerClassGenders
	add hl, de
	call Random
	ld a, [hl]
	and a
	jr nz, .female
	; generate a random number between 0 and 24
	ldh a, [hRandomAdd]
	and $1f
	cp 25
	jr c, .okay0
	sub 25

.okay0
	ld hl, BTMaleTrainerTexts
	jr .proceed

.female
	; generate a random number between 0 and 14
	ldh a, [hRandomAdd]
	and $f
	cp 15
	jr c, .okay1
	sub 15

.okay1
	ld hl, BTFemaleTrainerTexts

.proceed
	ld b, 0
	dec c
	jr nz, .restore
	ld [wBT_TrainerTextIndex], a
	jr .okay2

.restore
	ld a, [wBT_TrainerTextIndex]

.okay2
	push af
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	ld h, a
	ld l, c
	pop af
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld c, a
	ld a, [hl]
	ld l, c
	ld h, a
	bccoord 1, 14
	pop af
	ldh [rSVBK], a
	jmp PrintTextboxTextAt

INCLUDE "data/trainers/genders.asm"

BTMaleTrainerTexts:
	dw .Greetings
	dw .PlayerLost
	dw .PlayerWon

.Greetings:
	dw BTGreetingM1Text
	dw BTGreetingM2Text
	dw BTGreetingM3Text
	dw BTGreetingM4Text
	dw BTGreetingM5Text
	dw BTGreetingM6Text
	dw BTGreetingM7Text
	dw BTGreetingM8Text
	dw BTGreetingM9Text
	dw BTGreetingM10Text
	dw BTGreetingM11Text
	dw BTGreetingM12Text
	dw BTGreetingM13Text
	dw BTGreetingM14Text
	dw BTGreetingM15Text
	dw BTGreetingM16Text
	dw BTGreetingM17Text
	dw BTGreetingM18Text
	dw BTGreetingM19Text
	dw BTGreetingM20Text
	dw BTGreetingM21Text
	dw BTGreetingM22Text
	dw BTGreetingM23Text
	dw BTGreetingM24Text
	dw BTGreetingM25Text

.PlayerLost:
	dw BTLossM1Text
	dw BTLossM2Text
	dw BTLossM3Text
	dw BTLossM4Text
	dw BTLossM5Text
	dw BTLossM6Text
	dw BTLossM7Text
	dw BTLossM8Text
	dw BTLossM9Text
	dw BTLossM10Text
	dw BTLossM11Text
	dw BTLossM12Text
	dw BTLossM13Text
	dw BTLossM14Text
	dw BTLossM15Text
	dw BTLossM16Text
	dw BTLossM17Text
	dw BTLossM18Text
	dw BTLossM19Text
	dw BTLossM20Text
	dw BTLossM21Text
	dw BTLossM22Text
	dw BTLossM23Text
	dw BTLossM24Text
	dw BTLossM25Text

.PlayerWon:
	dw BTWinM1Text
	dw BTWinM2Text
	dw BTWinM3Text
	dw BTWinM4Text
	dw BTWinM5Text
	dw BTWinM6Text
	dw BTWinM7Text
	dw BTWinM8Text
	dw BTWinM9Text
	dw BTWinM10Text
	dw BTWinM11Text
	dw BTWinM12Text
	dw BTWinM13Text
	dw BTWinM14Text
	dw BTWinM15Text
	dw BTWinM16Text
	dw BTWinM17Text
	dw BTWinM18Text
	dw BTWinM19Text
	dw BTWinM20Text
	dw BTWinM21Text
	dw BTWinM22Text
	dw BTWinM23Text
	dw BTWinM24Text
	dw BTWinM25Text

BTFemaleTrainerTexts:
	dw .Greetings
	dw .PlayerLost
	dw .PlayerWon

.Greetings:
	dw BTGreetingF1Text
	dw BTGreetingF2Text
	dw BTGreetingF3Text
	dw BTGreetingF4Text
	dw BTGreetingF5Text
	dw BTGreetingF6Text
	dw BTGreetingF7Text
	dw BTGreetingF8Text
	dw BTGreetingF9Text
	dw BTGreetingF10Text
	dw BTGreetingF11Text
	dw BTGreetingF12Text
	dw BTGreetingF13Text
	dw BTGreetingF14Text
	dw BTGreetingF15Text

.PlayerLost:
	dw BTLossF1Text
	dw BTLossF2Text
	dw BTLossF3Text
	dw BTLossF4Text
	dw BTLossF5Text
	dw BTLossF6Text
	dw BTLossF7Text
	dw BTLossF8Text
	dw BTLossF9Text
	dw BTLossF10Text
	dw BTLossF11Text
	dw BTLossF12Text
	dw BTLossF13Text
	dw BTLossF14Text
	dw BTLossF15Text

.PlayerWon:
	dw BTWinF1Text
	dw BTWinF2Text
	dw BTWinF3Text
	dw BTWinF4Text
	dw BTWinF5Text
	dw BTWinF6Text
	dw BTWinF7Text
	dw BTWinF8Text
	dw BTWinF9Text
	dw BTWinF10Text
	dw BTWinF11Text
	dw BTWinF12Text
	dw BTWinF13Text
	dw BTWinF14Text
	dw BTWinF15Text

BTGreetingM1Text:
	text_farend _BTGreetingM1Text

BTLossM1Text:
	text_farend _BTLossM1Text

BTWinM1Text:
	text_farend _BTWinM1Text

BTGreetingM2Text:
	text_farend _BTGreetingM2Text

BTLossM2Text:
	text_farend _BTLossM2Text

BTWinM2Text:
	text_farend _BTWinM2Text

BTGreetingM3Text:
	text_farend _BTGreetingM3Text

BTLossM3Text:
	text_farend _BTLossM3Text

BTWinM3Text:
	text_farend _BTWinM3Text

BTGreetingM4Text:
	text_farend _BTGreetingM4Text

BTLossM4Text:
	text_farend _BTLossM4Text

BTWinM4Text:
	text_farend _BTWinM4Text

BTGreetingM5Text:
	text_farend _BTGreetingM5Text

BTLossM5Text:
	text_farend _BTLossM5Text

BTWinM5Text:
	text_farend _BTWinM5Text

BTGreetingM6Text:
	text_farend _BTGreetingM6Text

BTLossM6Text:
	text_farend _BTLossM6Text

BTWinM6Text:
	text_farend _BTWinM6Text

BTGreetingM7Text:
	text_farend _BTGreetingM7Text

BTLossM7Text:
	text_farend _BTLossM7Text

BTWinM7Text:
	text_farend _BTWinM7Text

BTGreetingM8Text:
	text_farend _BTGreetingM8Text

BTLossM8Text:
	text_farend _BTLossM8Text

BTWinM8Text:
	text_farend _BTWinM8Text

BTGreetingM9Text:
	text_farend _BTGreetingM9Text

BTLossM9Text:
	text_farend _BTLossM9Text

BTWinM9Text:
	text_farend _BTWinM9Text

BTGreetingM10Text:
	text_farend _BTGreetingM10Text

BTLossM10Text:
	text_farend _BTLossM10Text

BTWinM10Text:
	text_farend _BTWinM10Text

BTGreetingM11Text:
	text_farend _BTGreetingM11Text

BTLossM11Text:
	text_farend _BTLossM11Text

BTWinM11Text:
	text_farend _BTWinM11Text

BTGreetingM12Text:
	text_farend _BTGreetingM12Text

BTLossM12Text:
	text_farend _BTLossM12Text

BTWinM12Text:
	text_farend _BTWinM12Text

BTGreetingM13Text:
	text_farend _BTGreetingM13Text

BTLossM13Text:
	text_farend _BTLossM13Text

BTWinM13Text:
	text_farend _BTWinM13Text

BTGreetingM14Text:
	text_farend _BTGreetingM14Text

BTLossM14Text:
	text_farend _BTLossM14Text

BTWinM14Text:
	text_farend _BTWinM14Text

BTGreetingM15Text:
	text_farend _BTGreetingM15Text

BTLossM15Text:
	text_farend _BTLossM15Text

BTWinM15Text:
	text_farend _BTWinM15Text

BTGreetingM16Text:
	text_farend _BTGreetingM16Text

BTLossM16Text:
	text_farend _BTLossM16Text

BTWinM16Text:
	text_farend _BTWinM16Text

BTGreetingM17Text:
	text_farend _BTGreetingM17Text

BTLossM17Text:
	text_farend _BTLossM17Text

BTWinM17Text:
	text_farend _BTWinM17Text

BTGreetingM18Text:
	text_farend _BTGreetingM18Text

BTLossM18Text:
	text_farend _BTLossM18Text

BTWinM18Text:
	text_farend _BTWinM18Text

BTGreetingM19Text:
	text_farend _BTGreetingM19Text

BTLossM19Text:
	text_farend _BTLossM19Text

BTWinM19Text:
	text_farend _BTWinM19Text

BTGreetingM20Text:
	text_farend _BTGreetingM20Text

BTLossM20Text:
	text_farend _BTLossM20Text

BTWinM20Text:
	text_farend _BTWinM20Text

BTGreetingM21Text:
	text_farend _BTGreetingM21Text

BTLossM21Text:
	text_farend _BTLossM21Text

BTWinM21Text:
	text_farend _BTWinM21Text

BTGreetingM22Text:
	text_farend _BTGreetingM22Text

BTLossM22Text:
	text_farend _BTLossM22Text

BTWinM22Text:
	text_farend _BTWinM22Text

BTGreetingM23Text:
	text_farend _BTGreetingM23Text

BTLossM23Text:
	text_farend _BTLossM23Text

BTWinM23Text:
	text_farend _BTWinM23Text

BTGreetingM24Text:
	text_farend _BTGreetingM24Text

BTLossM24Text:
	text_farend _BTLossM24Text

BTWinM24Text:
	text_farend _BTWinM24Text

BTGreetingM25Text:
	text_farend _BTGreetingM25Text

BTLossM25Text:
	text_farend _BTLossM25Text

BTWinM25Text:
	text_farend _BTWinM25Text

BTGreetingF1Text:
	text_farend _BTGreetingF1Text

BTLossF1Text:
	text_farend _BTLossF1Text

BTWinF1Text:
	text_farend _BTWinF1Text

BTGreetingF2Text:
	text_farend _BTGreetingF2Text

BTLossF2Text:
	text_farend _BTLossF2Text

BTWinF2Text:
	text_farend _BTWinF2Text

BTGreetingF3Text:
	text_farend _BTGreetingF3Text

BTLossF3Text:
	text_farend _BTLossF3Text

BTWinF3Text:
	text_farend _BTWinF3Text

BTGreetingF4Text:
	text_farend _BTGreetingF4Text

BTLossF4Text:
	text_farend _BTLossF4Text

BTWinF4Text:
	text_farend _BTWinF4Text

BTGreetingF5Text:
	text_farend _BTGreetingF5Text

BTLossF5Text:
	text_farend _BTLossF5Text

BTWinF5Text:
	text_farend _BTWinF5Text

BTGreetingF6Text:
	text_farend _BTGreetingF6Text

BTLossF6Text:
	text_farend _BTLossF6Text

BTWinF6Text:
	text_farend _BTWinF6Text

BTGreetingF7Text:
	text_farend _BTGreetingF7Text

BTLossF7Text:
	text_farend _BTLossF7Text

BTWinF7Text:
	text_farend _BTWinF7Text

BTGreetingF8Text:
	text_farend _BTGreetingF8Text

BTLossF8Text:
	text_farend _BTLossF8Text

BTWinF8Text:
	text_farend _BTWinF8Text

BTGreetingF9Text:
	text_farend _BTGreetingF9Text

BTLossF9Text:
	text_farend _BTLossF9Text

BTWinF9Text:
	text_farend _BTWinF9Text

BTGreetingF10Text:
	text_farend _BTGreetingF10Text

BTLossF10Text:
	text_farend _BTLossF10Text

BTWinF10Text:
	text_farend _BTWinF10Text

BTGreetingF11Text:
	text_farend _BTGreetingF11Text

BTLossF11Text:
	text_farend _BTLossF11Text

BTWinF11Text:
	text_farend _BTWinF11Text

BTGreetingF12Text:
	text_farend _BTGreetingF12Text

BTLossF12Text:
	text_farend _BTLossF12Text

BTWinF12Text:
	text_farend _BTWinF12Text

BTGreetingF13Text:
	text_farend _BTGreetingF13Text

BTLossF13Text:
	text_farend _BTLossF13Text

BTWinF13Text:
	text_farend _BTWinF13Text

BTGreetingF14Text:
	text_farend _BTGreetingF14Text

BTLossF14Text:
	text_farend _BTLossF14Text

BTWinF14Text:
	text_farend _BTWinF14Text

BTGreetingF15Text:
	text_farend _BTGreetingF15Text

BTLossF15Text:
	text_farend _BTLossF15Text

BTWinF15Text:
	text_farend _BTWinF15Text
