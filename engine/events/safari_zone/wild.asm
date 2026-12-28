; Wild Pokemon in a Safari Game: RandomEncounter and Sweet Scent pick them
; from SafariZoneMons (data/wild/safari_mons.asm), apart from the
; Bug-Catching Contest's.

TryWildEncounter_Safari::
; From RandomEncounter in a Safari Game. Returns carry with a wild Pokemon from
; SafariZoneMons, at the Bug-Catching Contest's rate in tall grass; never while
; surfing (the lists are land Pokemon).
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .no
	ld a, [wPlayerTileCollision]
	call CheckSuperTallGrassTile
	ld b, 40 percent
	jr z, .got_rate
	ld b, 20 percent
.got_rate
	farcall ApplyMusicEffectOnEncounterRate
	farcall ApplyCleanseTagEffectOnEncounterRate
	call Random
	ldh a, [hRandomAdd]
	cp b
	jr nc, .no
	call ChooseWildEncounter_Safari
	ret nc
	farjp CheckRepelEffect

.no
	and a
	ret

ChooseWildEncounter_Safari::
; Pick a wild Pokemon (wTempWildMonSpecies, wCurPartyLevel) from this map's
; SafariZoneMons list for the time of day, and return carry; no carry if the
; map has no list.
	ld hl, SafariZoneMons
.find_map
	ld a, [hli]
	cp -1
	ret z ; no carry
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [wMapGroup]
	cp b
	jr nz, .next_map
	ld a, [wMapNumber]
	cp c
	jr z, .got_map
.next_map
	ld de, 3 * 2
	add hl, de
	jr .find_map

.got_map
	; morning, day (and evening), night
	assert MORN_F == 0 && DAY_F == 1 && NITE_F == 2 && EVE_F == 3
	ld a, [wTimeOfDay]
	cp EVE_F
	jr nz, .got_time
	ld a, DAY_F
.got_time
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

	push hl
.random
	call Random
	cp 100 << 1
	jr nc, .random
	srl a
	pop hl
	ld de, SAFARI_MON_LENGTH
.check_mon
	sub [hl]
	jr c, .got_mon
	add hl, de
	jr .check_mon

.got_mon
	inc hl
	call GetSpeciesIDFromHL
	inc hl
	inc hl
	ld [wTempWildMonSpecies], a
	ld a, [hli]
	ld d, a ; min level
	ld a, [hl] ; max level
	sub d
	jr z, .got_level ; a = 0: the min level
	ld c, a
	inc c
	call Random
	ldh a, [hRandomAdd]
	call SimpleDivide ; a = remainder
.got_level
	add d
	ld [wCurPartyLevel], a
	scf
	ret

INCLUDE "data/wild/safari_mons.asm"
