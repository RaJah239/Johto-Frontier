Fish:
; Using a fishing rod.
; Fish for monsters with rod e in encounter group d.
; Return monster d at level e.

	push af
	push bc
	push hl

	ld b, e
	call GetFishGroupIndex

	ld hl, FishGroups
rept FISHGROUP_DATA_LENGTH
	add hl, de
endr
	call .Fish

	pop hl
	pop bc
	pop af
	ret

.Fish:
; Fish for monsters with rod b from encounter data in FishGroup at hl.
; Return monster d at level e.

	; Angler Pro mod: every rod bites
	ld a, MOD_ANGLER_PRO
	newfarcall CheckMod
	jr nz, .bite

	call Random
	cp [hl]
	jr nc, .no_bite

.bite
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_SAFARI_GAME_F, a
	jr nz, .safari_game

	; Get encounter data by rod:
	; 0: Old
	; 1: Good
	; 2: Super
	inc hl
	ld e, b
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; Compare the encounter chance to select a Pokemon.
	call Random
.loop
	cp [hl]
	jr z, .ok
	jr c, .ok
	inc hl
	inc hl
	inc hl
	inc hl
	jr .loop
.ok
	inc hl

	; Species 0 reads from a time-based encounter table.
	call GetSpeciesIDFromHL
	inc hl
	inc hl
	ld d, a
	and a
	call z, .TimeEncounter

	ld e, [hl]
	ret

.no_bite
	ld de, 0
	ret

.safari_game
; the rod's list in SafariZoneMons (data/wild/safari_mons.asm)
	assert SAFARI_LIST_GOOD_ROD == SAFARI_LIST_OLD_ROD + 1 && SAFARI_LIST_SUPER_ROD == SAFARI_LIST_OLD_ROD + 2
	ld a, b
	add SAFARI_LIST_OLD_ROD
	ld e, a
	farcall ChooseSafariMon
	jr nc, .no_bite
	ld a, [wTempWildMonSpecies]
	ld d, a
	ld a, [wCurPartyLevel]
	ld e, a
	ret

.TimeEncounter:
	; The level byte is repurposed as the index for the new table.
	ld e, [hl]
	ld d, 0
	ld hl, TimeFishGroups
rept 6 ; day species, level, nite species, level
	add hl, de
endr

	ld a, [wTimeOfDay]
	maskbits NUM_DAYTIMES
	cp NITE_F
	jr c, .time_species
	inc hl
	inc hl
	inc hl

.time_species
	call GetSpeciesIDFromHL
	ld d, a
	inc hl
	inc hl
	ret

GetFishGroupIndex:
; Return the index of fishgroup d in de.

	ld a, d
	cp FISHGROUP_QWILFISH
	jr z, .qwilfish
	cp FISHGROUP_REMORAID
	jr z, .remoraid
.done
	dec d
	ld e, d
	ld d, 0
	ret

.qwilfish
	ld a, [wFishingSwarmFlag]
	cp FISHSWARM_QWILFISH
	jr nz, .done
	ld d, FISHGROUP_QWILFISH_SWARM
	jr .done

.remoraid
	ld a, [wFishingSwarmFlag]
	cp FISHSWARM_REMORAID
	jr nz, .done
	ld d, FISHGROUP_REMORAID_SWARM
	jr .done

INCLUDE "data/wild/fish.asm"
