; Moved out of home (ROM0 is full): the map scripts bank is read with GetFarWord.

CheckTrainerBattle::
; Check if any trainer on the map sees the player and wants to battle.
; Returns carry (via LoadTrainer_continue) if one does.

	farcall CheckNomadSigil
	jr nz, .no_battle

; Skip the player object.
	ld a, 1
	ld de, wMap1Object

.loop

; Start a battle if the object:
	push af

; Has a sprite
	ld hl, MAPOBJECT_SPRITE
	add hl, de
	ld a, [hl]
	and a
	jr z, .next

; Is a trainer
	ld hl, MAPOBJECT_TYPE
	add hl, de
	ld a, [hl]
	and MAPOBJECT_TYPE_MASK
	cp OBJECTTYPE_TRAINER
	jr z, .is_trainer
	cp OBJECTTYPE_GENERICTRAINER
	jr nz, .next
.is_trainer

; Is visible on the map
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, de
	ld a, [hl]
	cp -1
	jr z, .next

; Is facing the player...
	call GetObjectStruct
	call FacingPlayerDistance_bc
	jr nc, .next

; ...within their sight range
	ld hl, MAPOBJECT_SIGHT_RANGE
	add hl, de
	ld a, [hl]
	cp b
	jr c, .next

; ...with no wild spawn in the way
	call SpawnBlocksSight
	jr c, .next

; And hasn't already been beaten
	push bc
	push de
	ld hl, MAPOBJECT_SCRIPT_POINTER
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMapScriptsBank
	call GetFarWord ; the trainer's event flag
	ld d, h
	ld e, l
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop de
	pop bc
	and a
	jr z, .startbattle

.next
	ld hl, MAPOBJECT_LENGTH
	add hl, de
	ld d, h
	ld e, l

	pop af
	inc a
	cp NUM_OBJECTS
	jr nz, .loop
.no_battle
	xor a
	ret

.startbattle
if DEF(_DEBUG)
	ldh a, [hJoypadDown]
	and A_BUTTON
	jr nz, .next ; ignore trainers
endc
	pop af
	ldh [hLastTalked], a
	ld a, b
	ld [wSeenTrainerDistance], a
	ld a, c
	ld [wSeenTrainerDirection], a
	jmp LoadTrainer_continue

SpawnBlocksSight:
; carry if a wild spawn stands (or steps) between trainer map object de and the
; player, b tiles away in direction c: the trainer can't see through it, and
; would walk over it. Preserves bc and de.
	push bc
	push de
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, de
	ld a, [hl]
	push bc
	call GetObjectStruct
	ld hl, OBJECT_MAP_X
	add hl, bc
	ld d, [hl]
	inc hl
	ld e, [hl] ; OBJECT_MAP_Y
	pop bc
	ldh a, [hMapObjectIndex]
	push af
	ldh a, [hObjectStructIndex]
	push af
	ld a, -1 ; no object struct is skipped
	ldh [hMapObjectIndex], a
.loop
	dec b
	jr z, .clear ; (the player's tile)
	ld a, c
	cp OW_UP
	jr z, .up
	cp OW_LEFT
	jr z, .left
	cp OW_RIGHT
	jr z, .right
	inc e ; OW_DOWN
	jr .check
.up
	dec e
	jr .check
.left
	dec d
	jr .check
.right
	inc d
.check
	push bc
	push de
	farcall IsNPCAtCoord
	jr nc, .none
	ld hl, OBJECT_MOVEMENT_TYPE
	add hl, bc
	ld a, [hl]
	sub SPRITEMOVEDATA_WILDSPAWN
	cp SPRITEMOVEDATA_WILDSPAWN_SWIM - SPRITEMOVEDATA_WILDSPAWN + 1
	jr c, .blocked
.none
	pop de
	pop bc
	jr .loop

.blocked
	pop de
	pop bc
	scf
	jr .done
.clear
	and a
.done
	pop bc
	ld a, b
	ldh [hObjectStructIndex], a
	pop bc
	ld a, b
	ldh [hMapObjectIndex], a
	pop de
	pop bc
	ret

FacingPlayerDistance_bc:
	push de
	call FacingPlayerDistance
	ld b, d
	ld c, e
	pop de
	ret

FacingPlayerDistance:
; Return carry if the sprite at bc is facing the player,
; its distance in d, and its direction in e.

	ld hl, OBJECT_MAP_X ; x
	add hl, bc
	ld d, [hl]

	ld hl, OBJECT_MAP_Y ; y
	add hl, bc
	ld e, [hl]

	ld a, [wPlayerMapX]
	cp d
	jr z, .CheckY

	ld a, [wPlayerMapY]
	cp e
	jr z, .CheckX

	and a
	ret

.CheckY:
	ld a, [wPlayerMapY]
	sub e
	jr z, .NotFacing
	jr nc, .Above

; Below
	cpl
	inc a
	ld d, a
	ld e, OW_UP
	jr .CheckFacing

.Above:
	ld d, a
	ld e, OW_DOWN
	jr .CheckFacing

.CheckX:
	ld a, [wPlayerMapX]
	sub d
	jr z, .NotFacing
	jr nc, .Left

; Right
	cpl
	inc a
	ld d, a
	ld e, OW_LEFT
	jr .CheckFacing

.Left:
	ld d, a
	ld e, OW_RIGHT

.CheckFacing:
	call GetSpriteDirection
	cp e
	jr nz, .NotFacing
	scf
	ret

.NotFacing:
	and a
	ret
