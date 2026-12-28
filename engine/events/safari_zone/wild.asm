; Wild Pokemon in a Safari Game: RandomEncounter, Sweet Scent and the rods
; pick them from SafariZoneMons (data/wild/safari_mons.asm), apart from the
; Bug-Catching Contest's.

TryWildEncounter_Safari::
; From RandomEncounter in a Safari Game. Returns carry with a wild Pokemon from
; SafariZoneMons: at SAFARI_SURF_RATE while surfing, else at the Bug-Catching
; Contest's rate in tall grass.
if DEF(_DEBUG)
	ldh a, [hJoypadDown]
	and A_BUTTON
	jr nz, .no ; holding A ignores encounters, as TryWildEncounter does
endc
	; the Nomad Sigil mod prevents them, as in TryWildEncounter
	farcall CheckNomadSigil
	jr nz, .no
	call IsSafariSurfing
	ld b, SAFARI_SURF_RATE
	jr z, .got_rate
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

IsSafariSurfing:
; z if the player is surfing
	ld a, [wPlayerState]
	cp PLAYER_SURF
	ret z
	cp PLAYER_SURF_PIKA
	ret

ChooseWildEncounter_Safari::
; Pick a wild Pokemon (wTempWildMonSpecies, wCurPartyLevel) from this map's
; surf list while surfing, else its list for the time of day, and return
; carry; no carry if the map has no such list.
	ld e, SAFARI_LIST_SURF
	call IsSafariSurfing
	jr z, ChooseSafariMon
	; morning, day (and evening), night
	assert MORN_F == SAFARI_LIST_MORN && DAY_F == SAFARI_LIST_DAY && NITE_F == SAFARI_LIST_NITE && EVE_F == 3
	ld a, [wTimeOfDay]
	cp EVE_F
	jr nz, .got_time
	ld a, DAY_F
.got_time
	ld e, a
	; fallthrough

ChooseSafariMon::
; Pick a wild Pokemon (wTempWildMonSpecies, wCurPartyLevel) from list e
; (SAFARI_LIST_*) of this map's SafariZoneMons entry, and return carry; no
; carry if the map has no such list.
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
	ld bc, NUM_SAFARI_LISTS * 2
	add hl, bc
	jr .find_map

.got_map
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z ; no list (and no carry)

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
