MysteryGiftNPC:
	ld hl, NPC_MysteryGiftItems
	call Random
.loop
	sub [hl]
	jr c, .ok
	inc hl
	inc hl
	jr .loop

.ok
	ld a, [hli]
	inc a
	jr z, .failsafe
	ld a, [hli]
	jr .done

	; failsafe item if one from the list wasn't chosen
.failsafe
	ld a, FULL_RESTORE
.done
	ld [wScriptVar], a
	ret

MysteryGiftAnimation::
	call FadeToMenu
	call ClearTilemap
	call WaitBGMap
	call InitMysteryGiftLayout

	hlcoord 4, 9
	ld de, .LinkingWithString
	call PlaceString
	call WaitBGMap
	ld c, 20
	call DelayFrames

	hlcoord 10, 11
	ld b, 3
.dot_loop
	ld [hl], "."
	inc hl
	push hl
	push bc
	call WaitBGMap
	ld c, 20
	call DelayFrames
	pop bc
	pop hl
	dec b
	jr nz, .dot_loop

	ld de, SFX_MOVE_DELETED
	call PlaySFX
	call WaitSFX

	hlcoord 3, 7
	lb bc, 8, 14
	call ClearBox
	hlcoord 3, 10
	ld de, .LinkCompleteString
	call PlaceString
	call WaitBGMap
	ld c, 45
	call DelayFrames

	farcall FadeOutPalettes
	jmp ExitAllMenus

.LinkingWithString:
	db   "Linking with"
	next "Carrie@"

.LinkCompleteString:
	db "Link complete!@"

InitMysteryGiftLayout:
	call ClearBGPalettes
	call DisableLCD
	ld hl, MysteryGiftGFX
	ld de, vTiles2 tile $00
	ld bc, $43 tiles
	call CopyBytes
	hlcoord 0, 0
	ld a, $42
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	call ByteFill
	hlcoord 3, 7
	lb bc, 9, 15
	call ClearBox
	hlcoord 0, 0
	xor a
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 0, 1
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 7, 1
	ld a, $12
	call .Load5GFX
	hlcoord 2, 2
	ld a, $17
	call .Load16GFX
	hlcoord 2, 3
	ld a, $27
	call .Load16GFX
	hlcoord 9, 4
	ld a, $37
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 1, 2
	ld [hl], $4
	hlcoord 1, 3
	ld a, $5
	call .Load14Column
	ld a, $9
	hlcoord 18, 5
	call .Load11Column
	hlcoord 2, 5
	ld a, $b
	call .Load16Row
	hlcoord 2, 16
	ld a, $7
	call .Load16Row
	hlcoord 2, 5
	ld a, $d
	call .Load5GFX
	hlcoord 7, 5
	ld [hl], $c
	hlcoord 18, 5
	ld [hl], $a
	hlcoord 18, 16
	ld [hl], $8
	hlcoord 1, 16
	ld [hl], $6
	hlcoord 2, 6
	ld a, $3a
	call .Load16Row
	hlcoord 2, 15
	ld a, $40
	call .Load16Row
	hlcoord 2, 6
	ld a, $3c
	call .Load9Column
	hlcoord 17, 6
	ld a, $3e
	call .Load9Column
	hlcoord 2, 6
	ld [hl], $39
	hlcoord 17, 6
	ld [hl], $3b
	hlcoord 2, 15
	ld [hl], $3f
	hlcoord 17, 15
	ld [hl], $41
	call EnableLCD
	call WaitBGMap
	ld b, SCGB_MYSTERY_GIFT
	call GetSGBLayout
	jmp SetDefaultBGPAndOBP

.Load5GFX:
	ld b, 5
	jr .gfx_loop

.Load16GFX:
	ld b, 16
.gfx_loop
	ld [hli], a
	inc a
	dec b
	jr nz, .gfx_loop
	ret

.Load9Column:
	ld b, 9
	jr .col_loop

.Load11Column:
	ld b, 11
	jr .col_loop

.Load14Column:
	ld b, 14
.col_loop
	ld [hl], a
	ld de, SCREEN_WIDTH
	add hl, de
	dec b
	jr nz, .col_loop
	ret

.Load16Row:
	ld b, 16
.row_loop
	ld [hli], a
	dec b
	jr nz, .row_loop
	ret

MysteryGiftGFX:
INCBIN "gfx/mystery_gift/mystery_gift.2bpp"

INCLUDE "data/items/npc_mystery_gift_items.asm"
