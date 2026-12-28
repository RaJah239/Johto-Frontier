ReinitBattleAnimFramesetPage1:
; a = low byte of a frameset ID $100-$1ff
	push af
	ld a, 1
	jr ReinitBattleAnimFramesetPageA

ReinitBattleAnimFrameset:
; a = frameset ID $00-$ff
	push af
	xor a
ReinitBattleAnimFramesetPageA:
	ld hl, BATTLEANIMSTRUCT_FRAMESET_HI
	add hl, bc
	ld [hl], a
	pop af
ReinitBattleAnimFramesetSamePage:
; a = low byte of the frameset ID; its high byte stays the object's current one
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld [hl], a
	ld hl, BATTLEANIMSTRUCT_DURATION
	add hl, bc
	ld [hl], 0
	ld hl, BATTLEANIMSTRUCT_FRAME
	add hl, bc
	ld [hl], -1
	ret

GetBattleAnimFrame:
.loop
	ld hl, BATTLEANIMSTRUCT_DURATION
	add hl, bc
	ld a, [hl]
	and a
	jr z, .next_frame
	dec [hl]
	call .GetPointer
	ld a, [hli]
	push af
	jr .okay

.next_frame
	ld hl, BATTLEANIMSTRUCT_FRAME
	add hl, bc
	inc [hl]
	call .GetPointer
	ld a, [hli]
	cp oamrestart_command
	jr z, .restart
	cp oamend_command
	jr z, .repeat_last

	push af
	ld a, [hl]
	push hl
	and ~(Y_FLIP << 1 | X_FLIP << 1)
	ld hl, BATTLEANIMSTRUCT_DURATION
	add hl, bc
	ld [hl], a
	pop hl
.okay
	ld a, [hl]
	and Y_FLIP << 1 | X_FLIP << 1 ; The << 1 is compensated in the "oamframe" macro
	srl a
	ld [wBattleAnimTempFrameOAMFlags], a
	pop af
	ret

.repeat_last
	xor a
	ld hl, BATTLEANIMSTRUCT_DURATION
	add hl, bc
	ld [hl], a

	ld hl, BATTLEANIMSTRUCT_FRAME
	add hl, bc
	dec [hl]
	dec [hl]
	jr .loop

.restart
	xor a
	ld hl, BATTLEANIMSTRUCT_DURATION
	add hl, bc
	ld [hl], a

	dec a
	ld hl, BATTLEANIMSTRUCT_FRAME
	add hl, bc
	ld [hl], a
	jr .loop

.GetPointer:
	ld hl, BATTLEANIMSTRUCT_FRAMESET_HI
	add hl, bc
	ld d, [hl]
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld e, [hl]
	ld hl, BattleAnimFrameData
	add hl, de
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld hl, BATTLEANIMSTRUCT_FRAME
	add hl, bc
	ld l, [hl]
	ld h, 0
	add hl, hl
	add hl, de
	ret

GetBattleAnimOAMPointer:
; hl = oamset a's entry; object bc's frameset picks the table
	push af
	ld hl, BATTLEANIMSTRUCT_FRAMESET_HI
	add hl, bc
	ld d, [hl]
	ld hl, BATTLEANIMSTRUCT_FRAMESET_ID
	add hl, bc
	ld e, [hl]
	assert FIRST_OAMSET2_FRAMESET > 0
	ld hl, -FIRST_OAMSET2_FRAMESET
	add hl, de
	ld de, BattleAnimOAMData
	jr nc, .got_table ; ID < FIRST_OAMSET2_FRAMESET
	ld de, -(FIRST_DYNAMIC_FRAMESET - FIRST_OAMSET2_FRAMESET)
	add hl, de
	ld de, BattleAnimOAMData
	jr c, .got_table ; ID >= FIRST_DYNAMIC_FRAMESET
	ld de, BattleAnimOAMData2
.got_table
	pop af
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, de
	ret

LoadBattleAnimGFX:
	push hl
	cp BATTLE_ANIM_GFX_POKE_BALL
	jr z, .ball
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, AnimObjGFX
	add hl, de
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jr .load

.ball
	call LoadBattleBall
.load
	pop de
	push bc
	call DecompressRequest2bpp
	pop bc
	ret

DEF BATTLE_BALL_TILES EQU 8

LoadBattleBall:
; The thrown ball looks like the ball item's icon in the Bag: its own graphics
; (BattleBallGFX) in its icon colors (colors 1-2 of PAL_BATTLE_OB_RED), on a
; white background object (PAL_BATTLE_OB_GREEN). Returns hl = graphics,
; b = their bank, c = their tiles.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurItem)
	ldh [rSVBK], a
	ld a, [wCurItem]
	ld b, a
	call FindBallGFX
	push hl
	; the icon colors of item b
	ld l, b
	ld h, 0
	add hl, hl
	add hl, hl
	ld de, ItemIconPalettes
	add hl, de
	ld a, BANK(wOBPals2)
	ldh [rSVBK], a
	ld de, wOBPals2 palette PAL_BATTLE_OB_RED color 1
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(ItemIconPalettes)
	call FarCopyBytes
	ld hl, WhitePalette
	ld de, wOBPals2 palette PAL_BATTLE_OB_GREEN color 1
	ld bc, PAL_COLOR_SIZE
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	pop hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, BATTLE_BALL_TILES
	pop af
	ldh [rSVBK], a
	ret

FindBallGFX:
; b = ball item. Returns hl = its graphics' address in BattleBallGFX (bank,
; then address), and b = the item (POKE_BALL if b isn't a ball).
.find
	ld hl, BattleBallGFX
.loop
	ld a, [hli]
	cp b
	ret z
	inc a ; end of the list?
	jr z, .not_a_ball
	inc hl
	inc hl
	inc hl
	jr .loop
.not_a_ball
	ld b, POKE_BALL
	jr .find

DEF TRADE_BALL_TILES EQU 6

LoadTradeBall::
; a = ball item, de = VRAM tile (newfarcall). The trade animation's ball as
; that ball: its thrown-ball graphics, whose first 6 tiles (the closed ball's
; left half, then its 2x2 wobble frame) are laid out like gfx/trade/ball.png,
; in its Bag icon colors (colors 1-2 of OBJ palette 0).
	ld b, a
	push de
	call FindBallGFX
	push hl
	ld l, b
	ld h, 0
	add hl, hl
	add hl, hl ; 2 colors per item
	ld de, ItemIconPalettes
	add hl, de
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	push hl
	ld de, wOBPals1 palette 0 color 1
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(ItemIconPalettes)
	call FarCopyBytes
	pop hl
	ld de, wOBPals2 palette 0 color 1
	ld bc, PAL_COLOR_SIZE * 2
	ld a, BANK(ItemIconPalettes)
	call FarCopyBytes
	pop af
	ldh [rSVBK], a
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	pop hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld c, TRADE_BALL_TILES
	pop de
	jmp DecompressRequest2bpp

INCLUDE "data/battle_anims/ball_gfx.asm"

INCLUDE "data/battle_anims/framesets.asm"

INCLUDE "data/battle_anims/oam.asm"

INCLUDE "data/battle_anims/object_gfx.asm"
