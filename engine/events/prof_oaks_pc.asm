ProfOaksPC:
	ld hl, OakPCText1
	call MenuTextbox
	call YesNoBox
	call nc, ProfOaksPCBoot ; player chose "yes"
	jmp ExitMenu

ProfOaksPCBoot:
	ld hl, OakPCText2
	call PrintText
	call Rate
	call PlaySFX ; sfx loaded by previous Rate function call
	call JoyWaitAorB
	jmp WaitSFX

ProfOaksPCRating:
	call Rate
	push de
	ld e, MUSIC_NONE
	call PlayMusic
	pop de
	call PlaySFX
	call JoyWaitAorB
	jmp WaitSFX

Rate:
; calculate Seen/Owned
	ld hl, wPokedexSeen
	ld b, wEndPokedexSeen - wPokedexSeen
	call CountSetBits
	ld a, b
	ld [wTempPokedexSeenCount], a
	ld a, c
	ld [wTempPokedexSeenCount + 1], a
	ld hl, wPokedexCaught
	ld b, wEndPokedexCaught - wPokedexCaught
	call CountSetBits
	ld a, b
	ld [wTempPokedexCaughtCount], a
	ld a, c
	ld [wTempPokedexCaughtCount + 1], a

; print appropriate rating
	call .UpdateRatingBuffers
	ld hl, OakPCText3
	call PrintText
	call JoyWaitAorB
	; the rating thresholds are bytes: cap the count at 255
	ld hl, wTempPokedexCaughtCount
	ld a, [hli]
	and a
	ld a, [hl]
	jr z, .got_rating_count
	ld a, $ff
.got_rating_count
	ld hl, OakRatings
	call FindOakRating
	push de
	call PrintText
	pop de
	ret

.UpdateRatingBuffers:
	ld hl, wStringBuffer3
	ld de, wTempPokedexSeenCount
	call .UpdateRatingBuffer
	ld hl, wStringBuffer4
	ld de, wTempPokedexCaughtCount
	; fallthrough

.UpdateRatingBuffer:
	push hl
	ld a, "@"
	ld bc, ITEM_NAME_LENGTH
	rst ByteFill
	pop hl
	lb bc, PRINTNUM_LEFTALIGN | 2, 3
	jmp PrintNum

FindOakRating:
; return sound effect in de
; return text pointer in hl
	ld c, a
.loop
	ld a, [hli]
	cp c
	jr nc, .match
rept 4
	inc hl
endr
	jr .loop

.match
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

INCLUDE "data/events/pokedex_ratings.asm"

OakPCText1:
	text_farend _OakPCText1

OakPCText2:
	text_farend _OakPCText2

OakPCText3:
	text_farend _OakPCText3

OakRating01:
	text_farend _OakRating01

OakRating02:
	text_farend _OakRating02

OakRating03:
	text_farend _OakRating03

OakRating04:
	text_farend _OakRating04

OakRating05:
	text_farend _OakRating05

OakRating06:
	text_farend _OakRating06

OakRating07:
	text_farend _OakRating07

OakRating08:
	text_farend _OakRating08

OakRating09:
	text_farend _OakRating09

OakRating10:
	text_farend _OakRating10

OakRating11:
	text_farend _OakRating11

OakRating12:
	text_farend _OakRating12

OakRating13:
	text_farend _OakRating13

OakRating14:
	text_farend _OakRating14

OakRating15:
	text_farend _OakRating15

OakRating16:
	text_farend _OakRating16

OakRating17:
	text_farend _OakRating17

OakRating18:
	text_farend _OakRating18

OakRating19:
	text_farend _OakRating19
