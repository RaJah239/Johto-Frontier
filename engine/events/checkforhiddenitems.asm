CheckForHiddenItems:
	ld a, -1
	ld [wItemFinderDistance], a
; Checks to see if there are hidden items on the screen that have not yet been found.  If it finds one, returns carry.
	call GetMapScriptsBank
	ld [wCurMapScriptBank], a
; Get the coordinate of the bottom right corner of the screen, and load it in wBottomRightYCoord/wBottomRightXCoord.
	ld a, [wXCoord]
	add SCREEN_WIDTH / 4
	ld [wBottomRightXCoord], a
	ld a, [wYCoord]
	add SCREEN_HEIGHT / 4
	ld [wBottomRightYCoord], a
; Get the pointer for the first bg_event in the map...
	ld hl, wCurMapBGEventsPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
; ... before even checking to see if there are any BG events on this map.
	ld a, [wCurMapBGEventCount]
	and a
	jr z, .nobgeventitems
; For i = 1:wCurMapBGEventCount...
.loop
; Store the counter in wRemainingBGEventCount, and store the bg_event pointer in the stack.
	ld [wRemainingBGEventCount], a
	push hl
; Get the Y coordinate of the BG event.
	call .GetFarByte
	ld e, a
; Is the Y coordinate of the BG event on the screen?  If not, go to the next BG event.
	ld a, [wBottomRightYCoord]
	sub e
	jr c, .next
	cp SCREEN_HEIGHT / 2
	jr nc, .next
; Is the X coordinate of the BG event on the screen?  If not, go to the next BG event.
	call .GetFarByte
	ld d, a
	ld a, [wBottomRightXCoord]
	sub d
	jr c, .next
	cp SCREEN_WIDTH / 2
	jr nc, .next
; Is this BG event a hidden item (BGEVENT_ITEM + item)?  If not, go to the next BG event.
	call .GetFarByte
	cp BGEVENT_ITEM
	jr c, .next
; Has this item already been found?  If not, set off the Itemfinder.
; The event's word is the flag that is set once it's picked up.
	push de ; We save the items coords.
	ld a, [wCurMapScriptBank]
	call GetFarWord
	ld d, h
	ld e, l
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	pop de
	and a
	jr z, .itemnearby

.next
; Restore the bg_event pointer and increment it by the length of a bg_event.
	pop hl
	ld bc, BG_EVENT_SIZE
	add hl, bc
; Restore the BG event counter and decrement it.  If it hits zero, there are no hidden items in range.
	ld a, [wRemainingBGEventCount]
	dec a
	jr nz, .loop

; If the distance isn't -1, it means we have found an item.
	ld a, [wItemFinderDistance]
	cp -1
	jr nz, .itemnearby_no_pop

.nobgeventitems
	xor a
	ret

.itemnearby
	; Which way is it? (kept in b until the distance is saved)
	call .GetDirection
	ld b, a
	; Measure the distance to the item.
	ld a, [wXCoord]
	sub d
	bit 7, a
	jr z, .x_is_positive

	cpl
	inc a
.x_is_positive
	ld d, a

	ld a, [wYCoord]
	sub e
	bit 7, a
	jr z, .y_is_positive

	cpl
	inc a
.y_is_positive
	add d ; We add both X and Y distances...
	ld d, a ; ...then save the result into D.
	; wItemFinderDistance holds the distance in its low nibble and the
	; direction of that item in its high nibble.
	ld a, [wItemFinderDistance] ; Default value is -1 which means 255.
	and $0f
	cp d ; D is always positive, and has a max value of 9.
	jr c, .min_distance_saved

	ld a, b
	swap a
	or d
	ld [wItemFinderDistance], a
	ld a, d
.min_distance_saved
	; If the distance is > 1, then we look for a closer item.
	cp 2
	jr nc, .next

	pop hl
.itemnearby_no_pop
	scf
	ret

.GetFarByte:
	ld a, [wCurMapScriptBank]
	call GetFarByte
	inc hl
	ret

.GetDirection:
; de = the item's x, y. Return a = where it is from the player:
; 0 down, 1 up, 2 left, 3 right, 4 on the player's tile. Uses b, c, h.
	ld a, [wXCoord]
	sub d
	ld b, a
	ld a, [wYCoord]
	sub e
	ld c, a
	or b
	ld a, 4
	ret z
	ld a, b
	bit 7, a
	jr z, .x_is_positive_dir
	cpl
	inc a
.x_is_positive_dir
	ld h, a ; |x distance|
	ld a, c
	bit 7, a
	jr z, .y_is_positive_dir
	cpl
	inc a
.y_is_positive_dir
	cp h
	jr nc, .vertical ; as far or farther vertically
	bit 7, b
	ld a, 3 ; right
	ret nz
	ld a, 2 ; left
	ret

.vertical
	bit 7, c
	ld a, 0 ; down
	ret nz
	ld a, 1 ; up
	ret

RockItemEncounter:
	ld hl, .RockItems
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
	jr z, .done
	ld a, [hli]
.done
	ld [wScriptVar], a
	ret
	
.RockItems:
	db 1, MAX_REVIVE
	db 4, NUGGET
	db 6, STAR_PIECE
	db 10, HELIX_FOSSIL
	db 10, OLD_AMBER
	db 10, ROOT_FOSSIL
	db 12, BIG_PEARL
	db 18, ETHER
	db 24, HARD_STONE
	db 24, SOFT_SAND
	db 48, PEARL
	db 64, BRICK_PIECE
	db -1

HeadbuttItemEncounter:
	ld a, [wBattleResult]
	and ~BATTLERESULT_BITMASK
	cp WIN
	jr nz, .no_item
	ld a, [wEnemyMonHP]
	ld hl, wEnemyMonHP + 1
	or [hl]
	jr nz, .no_item

	ld hl, .HeadbuttItems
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
	jr z, .done
	ld a, [hli]
.done
	ld [wScriptVar], a
	ret

.no_item
	xor a
	ld [wScriptVar], a
	ret
	
.HeadbuttItems:
	db 5, GOLD_LEAF
	db 13, SILVER_LEAF
	db -1

FishingtItemEncounter:
	ld hl, .FishingItems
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
	jr z, .done
	ld a, [hli]
.done
	ld [wScriptVar], a
	ret
	
.FishingItems:
	db 5, MYSTIC_WATER
	db 5, DRAGON_FANG
	db 5, DRAGON_SCALE
	db 25, STARDUST
	db 10, STAR_PIECE
	db 25, PEARL
	db 10, BIG_PEARL
	db -1
