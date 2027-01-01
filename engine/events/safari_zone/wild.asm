; Wild Pokemon in a Safari Game: the wandering ones (engine/overworld/
; wild_spawns.asm), Sweet Scent and the rods pick them from SafariZoneMons
; (data/wild/safari_mons.asm). A game has no random step encounters.

SafariSpawnGround::
; a = the ground (SPAWN_ON_* bits) of this area's wandering Pokemon in a Safari
; Game: land for its time-of-day lists, water for its surf list; 0 outside
; the areas.
	call FindSafariArea
	ld a, 0 ; no-optimize a = 0 (flags used)
	ret nc
	ld b, a
	assert SAFARI_LIST_MORN == 0
	ld a, [hli]
	or [hl]
	jr z, .no_land
	set SPAWN_ON_LAND_F, b
.no_land
	ld de, SAFARI_LIST_SURF * 2 - 1
	add hl, de
	ld a, [hli]
	or [hl]
	jr z, .no_water
	set SPAWN_ON_WATER_F, b
.no_water
	ld a, b
	ret

ChooseWildSpawnMon_Safari::
; ChooseWildSpawnMon in a Safari Game, for a spawn with movement a: from this
; area's surf list for one on water (SPRITEMOVEDATA_WILDSPAWN_SWIM), else its
; list for the time of day. z if one.
	cp SPRITEMOVEDATA_WILDSPAWN_SWIM
	ld e, SAFARI_LIST_SURF
	jr z, .got_list
	call GetSafariTimeList
.got_list
	call ChooseSafariMon
	sbc a ; carry: -1
	inc a ; ... z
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
	call nz, GetSafariTimeList
	; fallthrough

ChooseSafariMon::
; Pick a wild Pokemon (wTempWildMonSpecies, wCurPartyLevel) from list e
; (SAFARI_LIST_*) of this map's SafariZoneMons entry, and return carry; no
; carry if the map has no such list.
	call FindSafariArea
	ret nc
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

GetSafariTimeList:
; e = the list (SAFARI_LIST_*) for the time of day: morning, day (and
; evening), night
	assert MORN_F == SAFARI_LIST_MORN && DAY_F == SAFARI_LIST_DAY && NITE_F == SAFARI_LIST_NITE && EVE_F == 3
	ld a, [wTimeOfDay]
	cp EVE_F
	jr nz, .got_time
	ld a, DAY_F
.got_time
	ld e, a
	ret

FindSafariArea:
; hl = the list pointers of this map's SafariZoneMons entry, and carry; no
; carry if the map has none. Preserves de.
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
	scf
	ret z
.next_map
	ld bc, NUM_SAFARI_LISTS * 2
	add hl, bc
	jr .find_map

INCLUDE "data/wild/safari_mons.asm"

DEF DEX_SAFARI_ROW_LAND EQU 0
DEF DEX_SAFARI_ROW_SURF EQU 1
DEF DEX_SAFARI_ROW_RODS EQU 2
DEF NUM_DEX_SAFARI_ROWS_PER_AREA EQU 3

DexSafariRow::
; For the Pokedex's area page (farcall): row a of SafariZoneMons, three per
; area (DEX_SAFARI_ROW_*: its land, surf and rod lists). Carry past the last
; row; else c = the row's kind, hl = the area's map_id (l group, h number),
; b, e, d = the chances (%) of [wCurSpecies] in the row's lists (morning, day,
; night; 0, surf, 0; or Old, Good, Super Rod) and a = b | e | d (z if none).
	push af
	ld a, [wCurSpecies]
	call GetPokemonIndexFromID
	ld d, h
	ld e, l ; de = the species' index
	pop af
	ld c, a
	ld hl, SafariZoneMons
.find
	ld a, [hl]
	cp -1
	jr z, .past_end
	ld a, c
	sub NUM_DEX_SAFARI_ROWS_PER_AREA
	jr c, .found
	ld c, a
	ld a, l
	add 2 + NUM_SAFARI_LISTS * 2
	ld l, a
	jr nc, .find
	inc h
	jr .find

.past_end
	scf
	ret

.found
	; c = the row's kind
	push hl ; map_id
	push bc
	inc hl
	inc hl ; the area's list pointers
	ld a, c
	assert DEX_SAFARI_ROW_LAND == 0 && DEX_SAFARI_ROW_SURF == 1
	dec a
	jr z, .surf
	inc a
	jr z, .three_lists ; land: SAFARI_LIST_MORN, _DAY and _NITE
	assert SAFARI_LIST_GOOD_ROD == SAFARI_LIST_OLD_ROD + 1 && SAFARI_LIST_SUPER_ROD == SAFARI_LIST_OLD_ROD + 2
	ld bc, SAFARI_LIST_OLD_ROD * 2
	add hl, bc
.three_lists
	assert SAFARI_LIST_MORN == 0 && SAFARI_LIST_DAY == 1 && SAFARI_LIST_NITE == 2
	call .Chance
	push af
	call .Chance
	push af
	call .Chance
	ld c, a ; third
	pop af
	ld b, a ; second
	pop af ; first
	ld d, c
	ld e, b
	ld b, a
	jr .done

.surf
	ld bc, SAFARI_LIST_SURF * 2
	add hl, bc
	call .Chance
	ld e, a
	xor a
	ld b, a
	ld d, a
.done
	pop hl
	ld c, l ; the row's kind
	pop hl
	ld a, [hli]
	ld h, [hl]
	ld l, a ; map_id
	ld a, b
	or e
	or d ; (no carry)
	ret

.Chance:
; a = the chance (%) of species index de in the list that hl points to (none:
; 0); hl moves to the next list pointer. Keeps de.
	ld a, [hli]
	ld c, a
	ld a, [hli]
	push hl
	ld h, a
	ld l, c
	or l
	jr z, .no_list ; (a = 0)
	lb bc, 0, 0 ; b = its chance, c = the chances so far
.mon
	push hl
	inc hl
	ld a, [hli]
	cp e
	jr nz, .species_done
	ld a, [hl]
	cp d
.species_done
	pop hl
	ld a, [hl] ; this mon's chance
	jr nz, .next_mon
	add b
	ld b, a
	ld a, [hl]
.next_mon
	add c
	ld c, a
	ld a, l
	add SAFARI_MON_LENGTH
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, c
	cp 100
	jr c, .mon
	ld a, b
.no_list
	pop hl
	ret
