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

	; a Suction Cups mon in the party: every rod bites
	push hl
	farcall PartyHasSuctionCups
	pop hl
	jr c, .bite

	call Random
	cp [hl]
	jr nc, .no_bite

.bite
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
IF DEF(DYNAMIC_SPECIES)
	; D is returned as a live handle (any installed word), 0 for no bite.
	ld a, [hli]
	or [hl]
	dec hl
	jr z, .time_species_entry
	read_species_live SPECIES_OWNER_FIELD
	jr c, .no_bite
	ld d, a
	ld e, [hl]
	ret

.time_species_entry
	call .TimeEncounter
	jr c, .no_bite
	ld e, [hl]
	ret
ELSE
	read_species
	jr c, .no_bite
	ld d, a
	and a
	call z, .TimeEncounter

	ld e, [hl]
	ret
ENDC

.no_bite
	ld de, 0
	ret

.TimeEncounter:
	; The level byte is repurposed as the index for the new table.
	ld e, [hl]
	ld d, 0
	ld hl, TimeFishGroups
rept 6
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
IF DEF(DYNAMIC_SPECIES)
	read_species_live SPECIES_OWNER_FIELD
ELSE
	read_species
ENDC
	ld d, a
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
