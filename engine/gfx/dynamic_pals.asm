ClearSavedObjPals::
	ldh a, [rSVBK]
	push af
	ld a, BANK(wUsedObjectPals)
	ldh [rSVBK], a

	xor a
	ld [wUsedObjectPals], a
	ld hl, wUsedObjectPals
	ld bc, wNeededPalIndex - wUsedObjectPals
	ld a, -1
	rst ByteFill

	pop af
	ldh [rSVBK], a
	ret

DisableDynPalUpdates::
	push hl
	ld hl, wPalFlags
	set DISABLE_DYN_PAL_F, [hl]
	pop hl
	ret

EnableDynPalUpdatesNoApply::
	push hl
	ld hl, wPalFlags
	set NO_DYN_PAL_APPLY_F, [hl]
	res DISABLE_DYN_PAL_F, [hl]
	pop hl
	jr CheckForUsedObjPals

EnableDynPalUpdates::
	push hl
	ld hl, wPalFlags
	res DISABLE_DYN_PAL_F, [hl]
	pop hl
	jr CheckForUsedObjPals

ReloadMapObjectPals::
	; OAM still references the previous slot until the next sprite update.
	; Seed it without reserving it, so NPCs can still take priority.
	ldh a, [hMapEntryMethod]
	cp MAPSETUP_CONNECTION
	jr nz, CheckForUsedObjPals
	ld a, [wFollowerVisible]
	and a
	jr z, CheckForUsedObjPals
	ld a, [wFollowerPalette]
	ld hl, wWeatherPalSlot
	cp [hl]
	jr z, CheckForUsedObjPals
	; LoadMapPals applies the completed set once, after the scan.
	ld hl, wPalFlags
	set NO_DYN_PAL_APPLY_F, [hl]
	ld c, a
	ld a, PAL_OW_FOLLOWER
	ld [wNeededPalIndex], a
	call MarkUsedPal.LoadSlot

CheckForUsedObjPals::
	push hl
	push de
	push bc
	push af

	ldh a, [rSVBK]
	push af
	ld a, BANK(wUsedObjectPals)
	ldh [rSVBK], a

	ld hl, wPalFlags
	bit DISABLE_DYN_PAL_F, [hl]
	jr nz, .done

	; reset all wUsedObjectPals bits
	xor a
	ld [wUsedObjectPals], a

	; Reserve the weather's object palette slot so the allocator
	; never hands it out.
	ld a, [wWeatherPalSlot]
	cp NUM_OVERWORLD_OBJ_PALETTES
	jr nc, .no_weather_pal
	; Set bit <slot> in wUsedObjectPals.
	ld b, a
	inc b
	ld a, 1
.weath_shift
	dec b
	jr z, .weath_mask_done
	add a
	jr .weath_shift
.weath_mask_done
	ld [wUsedObjectPals], a
	; Forget any object palette recorded in that slot, so pass 2
	; relocates its owner; the weather restores its own colors.
	ld a, [wWeatherPalSlot]
	ld c, a
	ld b, 0
	ld hl, wLoadedObjPal0
	add hl, bc
	ld [hl], -1
.no_weather_pal

	; Scan for active objects first and mark those pals still in use.
	ld hl, wPalFlags
	set SCAN_OBJECTS_FIRST_F, [hl]
	call ScanObjectStructPals

	; Scan for active objects that still need pals loaded: wild spawns
	; after the follower, so they can't take every slot and hide it, and
	; only if one needs it (a scan more could drop a frame)
	ld hl, wPalFlags
	res SCAN_OBJECTS_FIRST_F, [hl]
	call ScanObjectStructPals
	call AllocateFollowerPalette
	ld hl, wPalFlags
	bit SPAWN_PAL_PENDING_F, [hl]
	jr z, .no_spawn_pals
	set SCAN_SPAWNS_F, [hl]
	call ScanObjectStructPals
	ld hl, wPalFlags
.no_spawn_pals

	; If this flag was set, it's time to reset it
	ld a, [hl]
	and ~(1 << NO_DYN_PAL_APPLY_F | 1 << SCAN_SPAWNS_F | 1 << SPAWN_PAL_PENDING_F)
	ld [hl], a
.done
	pop af
	ldh [rSVBK], a
	jmp PopAFBCDEHL

; Give NPCs and weather first choice, and never evict an NPC to draw the
; follower. It stays hidden while they take every slot. A wild spawn's slot
; is taken instead: that spawn borrows the player's palette until a slot is
; free (ScanObjectStructPals).
; Use the same slot whenever it's free: OAM refers to the old one until the
; next sprite update, so moving would flash the wrong colors.
AllocateFollowerPalette:
	xor a
	ld [wHeldObjectPals], a
	ld a, [wFollowerSpecies]
	and a
	ret z
	ld a, [wPlayerState]
	and a
	ret nz
	ld a, [wUsedObjectPals]
	inc a
	jr nz, .slot_free
	; every slot is used: free the highest one a spawn has (never slot 0)
	ld hl, wLoadedObjPal0 + NUM_OVERWORLD_OBJ_PALETTES - 1
	lb bc, 1 << (NUM_OVERWORLD_OBJ_PALETTES - 1), NUM_OVERWORLD_OBJ_PALETTES - 1
.find_spawn
	ld a, [hl]
	sub PAL_OW_SPAWN_1
	cp NUM_SPAWN_SPRITE_SLOTS
	jr c, .evict
	dec hl
	srl b
	dec c
	jr nz, .find_spawn
	ld a, -1 ; none
	ld [wFollowerPalette], a
	ret
.evict
	ld [hl], -1
	ld hl, wPalFlags
	set SPAWN_PAL_PENDING_F, [hl]
	ld a, b
	cpl
	ld hl, wUsedObjectPals
	and [hl]
	ld [hl], a
.slot_free
	; Hold every other slot, so MarkUsedPal tries the preferred one first.
	ld a, ~(1 << FOLLOWER_PAL_SLOT) & $ff
	ld [wHeldObjectPals], a
	ld a, PAL_OW_FOLLOWER
	ld [wNeededPalIndex], a
	call MarkUsedPal
	ld [wFollowerPalette], a
	; Now hold only the follower's slot, so map objects avoid it.
	ld c, a
	inc c
	ld a, 1
.shift
	dec c
	jr z, .got_bit
	add a
	jr .shift
.got_bit
	ld [wHeldObjectPals], a
	; Is the follower showing an emote? It keeps the player's palette if
	; every slot is used.
	ld a, [wFollowerEmote]
	and a
	ret z
	ld a, [wUsedObjectPals]
	inc a
	ret z
	ld a, PAL_OW_EMOTE_BLACK
	ld [wNeededPalIndex], a
	call MarkUsedPal
	inc a
	ld [wFollowerEmote], a
	ret

; Reload the follower's slot after its ball starts or ends, so it shows the
; Poke Ball or the species colours. Change nothing if another sprite has it.
RefreshFollowerPal::
	ld a, [wFollowerPalette]
	cp NUM_OVERWORLD_OBJ_PALETTES
	ret nc
	ld c, a
	ld b, 0
	ld hl, wLoadedObjPal0
	add hl, bc
	ld a, [hl]
	cp PAL_OW_FOLLOWER
	ret nz
	ld a, [wPalFlags]
	bit DISABLE_DYN_PAL_F, a
	jr z, .load
	; Load it when updates resume.
	ld [hl], -1
	ret
.load
	ld a, PAL_OW_FOLLOWER
	ld [wNeededPalIndex], a
	ld a, c
	ld hl, wOBPals1
	ld bc, 1 palettes
	rst AddNTimes
	ld d, h
	ld e, l
	jmp CopySpritePal

CheckFreeObjPal::
; nc if an effect object (an emote, a grass shake) can have OBJ palette a: it's
; loaded, or a slot is free that nothing holds. The follower's slot is held, and
; with every other one used, map objects would take it and hide the follower:
; the effect is left out instead. Preserves bc and de.
	push bc
	ld b, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wUsedObjectPals)
	ldh [rSVBK], a
	ld hl, wLoadedObjPal0
	ld c, NUM_OVERWORLD_OBJ_PALETTES
.loaded
	ld a, [hli]
	cp b
	jr z, .free
	dec c
	jr nz, .loaded
	ld a, [wUsedObjectPals]
	ld hl, wHeldObjectPals
	or [hl]
	inc a
	jr nz, .free
	inc c ; 1: none free
	jr .done
.free
	ld c, 0
.done
	pop af
	ldh [rSVBK], a
	ld a, c
	rrca ; carry if none free
	pop bc
	ret

ScanObjectStructPals:
	ld de, wObjectStructs
	ld b, NUM_OBJECT_STRUCTS

.loop
	; Check if the object has a sprite
	ld hl, OBJECT_SPRITE
	add hl, de
	ld a, [hl]
	and a
	jr z, .skip

	; Look up the object's requested color palette
	ld hl, OBJECT_PAL_INDEX
	add hl, de
	ld a, [hl]
	ld [wNeededPalIndex], a

	; Loading, wild spawns (SCAN_SPAWNS_F) and other objects have a pass each
	ld hl, wPalFlags
	bit SCAN_OBJECTS_FIRST_F, [hl]
	jr nz, .any
	cp PAL_OW_SPAWN_1
	sbc a ; -1 if not a spawn
	xor [hl]
	and 1 << SCAN_SPAWNS_F
	jr z, .skip
	ld a, [wNeededPalIndex]
	; A spawn doesn't take the follower's held slot either (see below).
	bit SCAN_SPAWNS_F, [hl]
	jr nz, .check_free

.any
	; An effect (an emote, a jump shadow) never takes the follower's held
	; slot: with no other free, it borrows the player's palette, as the
	; follower's own emote does.
	ld hl, OBJECT_FLAGS1
	add hl, de
	bit EMOTE_OBJECT_F, [hl]
	jr z, .mark
.check_free
	call CheckFreeObjPal
	ld a, [wNeededPalIndex]
	jr nc, .mark
	xor a ; the player's slot
	jr .got_slot

.mark
	; Mark the palette in use and/or load the palette
	call MarkUsedPal
	; Then load the return into OBJECT_PALETTE, which corresponds
	; to OBJ 0 - OBJ 7
	jr nc, .not_loaded
.got_slot
	and PALETTE_MASK
	ld c, a
	ld hl, OBJECT_PALETTE
	add hl, de
	ld a, [hl]
	and ~PALETTE_MASK
	or c
	ld [hl], a

.skip
	dec b
	ret z

	ld hl, OBJECT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	jr .loop

.not_loaded
	; (the first pass) a wild spawn's palette, if not loaded, is loaded after
	; the follower's
	ld a, [wNeededPalIndex]
	cp PAL_OW_SPAWN_1
	jr c, .skip
	ld hl, wPalFlags
	set SPAWN_PAL_PENDING_F, [hl]
	jr .skip

MarkUsedPal:
	push hl
	push de
	push bc

	; Check if pal is already loaded
	lb bc, 8, 0
	ld hl, wLoadedObjPal0
.loaded_loop
	cp [hl]
	jr z, .mark_in_use
	inc hl
	inc c
	dec b
	jr nz, .loaded_loop

	; If this is the first pass, we do not want to 
	; load any pals yet, just mark the still active pals
	ld hl, wPalFlags
	bit SCAN_OBJECTS_FIRST_F, [hl]
	scf
	ccf
	jr nz, .done

	ld b, a
	push bc

	; Pal is not already loaded, find a empty pal slot
	; Only take a held slot when there are no others
	ld a, [wUsedObjectPals]
	ld hl, wHeldObjectPals
	or [hl]
	inc a
	jr nz, .some_available
	ld a, [wUsedObjectPals]
	inc a
	jr nz, .some_available
	ld b, 7
	jr .unset_bit_found
.some_available
	dec a
	ld b, -1
.bit_check_loop
	inc b
	rrca
	jr c, .bit_check_loop
.unset_bit_found
	ld a, b
	pop bc

	; Save and remember what pal is loaded where
	ld c, a
	ld a, b
	push bc
	call .LoadSlot
	pop bc

	; Set the corresponding bit in wUsedObjectPals
	; A set bit corresponds to a used pal slot
.mark_in_use
	push bc
	ld hl, wUsedObjectPals
	inc c
	ld a, 1
.used_loop
	dec c
	jr z, .found_used
	add a ; (not rla: .LoadSlot may leave carry set, which marked a second slot)
	jr .used_loop
.found_used
	or [hl]
	ld [hl], a
	pop bc
	ld a, c

	scf
.done
	jmp PopBCDEHL

.LoadSlot
	; a = palette index, c = physical OBJ slot
	ld b, 0
	ld hl, wLoadedObjPal0
	add hl, bc
	ld [hl], a
	ld a, c
	ld bc, 1 palettes
	ld hl, wOBPals1
	rst AddNTimes
	ld d, h
	ld e, l
	jmp CopySpritePal
