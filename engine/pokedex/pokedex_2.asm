	const_def
 	const DEXENTRY_LORE      ; 0 ; bit 0, $1
 	const DEXENTRY_BASESTATS ; 1 ; bit 1, $2
 	const DEXENTRY_LVLUP     ; 2 ; bit 2, $4
 	const DEXENTRY_FIELD     ; 3 ; bit 3, $8
 	const DEXENTRY_EGG		 ; 4 ; bit 4, $10, 16
 	const DEXENTRY_TMS       ; 5 ; bit 5, $20, 32
 	const DEXENTRY_HMS       ; bit 6, $40, 64
 	const DEXENTRY_MTS       ; 6 ;bit 7, $80, 128
 	const DEXENTRY_EVO		 ; 7
 	const DEXENTRY_PICS      ; 8
 	const DEXENTRY_AREA_NONE	;  9
 	const DEXENTRY_AREA_GRASS_JOHTO   ; 10 / A
 	const DEXENTRY_AREA_GRASS_SWARM   ; 12 / C
 	const DEXENTRY_AREA_SURF_JOHTO    ; 13 / D
 	const DEXENTRY_AREA_SURF_SWARM   ; 15 / F
 	const DEXENTRY_AREA_RODS    ; 16 / 0x10
 	const DEXENTRY_AREA_TREES   ; 17 / 0x11
 	const DEXENTRY_AREA_ROCKSMASH   ; 18 / 0x12
 	const DEXENTRY_AREA_CONTEST ; 19 / 0x13
 	const DEXENTRY_AREA_SAFARI
 	const DEXENTRY_AREA_ROAMING ; 20 / 0x14
 	const DEXENTRY_AREA_CASINO ; 21 / 0x15
 	const DEXENTRY_AREA_NPCTRADES ; 22 / 0x16
 	const DEXENTRY_AREA_EVENTWILDMONS ; 23 / 0x17
 	const DEXENTRY_AREA_GIFTMONS ; 24 / 0x18
 	
 EXPORT DEXENTRY_LORE
 EXPORT DEXENTRY_BASESTATS
 EXPORT DEXENTRY_LVLUP
 EXPORT DEXENTRY_FIELD
 EXPORT DEXENTRY_EGG
 EXPORT DEXENTRY_TMS
 EXPORT DEXENTRY_HMS
 EXPORT DEXENTRY_MTS
 EXPORT DEXENTRY_EVO		 ; 7
 EXPORT DEXENTRY_PICS      ; 8
 
 EXPORT DEXENTRY_AREA_GRASS_JOHTO
 EXPORT DEXENTRY_AREA_GRASS_SWARM
 
 EXPORT DEXENTRY_AREA_SURF_JOHTO
 EXPORT DEXENTRY_AREA_SURF_SWARM
 
 EXPORT DEXENTRY_AREA_RODS
 EXPORT DEXENTRY_AREA_TREES
 EXPORT DEXENTRY_AREA_ROCKSMASH
 EXPORT DEXENTRY_AREA_CONTEST
 EXPORT DEXENTRY_AREA_SAFARI
 EXPORT DEXENTRY_AREA_ROAMING
 EXPORT DEXENTRY_AREA_CASINO
 EXPORT DEXENTRY_AREA_NPCTRADES
 EXPORT DEXENTRY_AREA_EVENTWILDMONS
 EXPORT DEXENTRY_AREA_GIFTMONS
 
 EXPORT DEXENTRY_AREA_NONE
 
 DEF NUM_FIELD_MOVES EQU 14 
 DEF MOVESPAGES_CONT_MASK EQU %00000011

HandlePageNumReset:
 	ld b, a
 	ld a, [wPokedexEntryType]
 	cp b
 	ret z
 	ld a, b
 	ld [wPokedexEntryType], a
 	xor a
 	ld [wPokedexEntryPageNum], a
 	ret

DisplayDexEntry:
	ld a, [wPokedexEntryType]
 	and a
 	jr nz, .next
 	ld a, DEXENTRY_LORE
 	call HandlePageNumReset
 	hlcoord 8, 1
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	ld [hl], "<DEX_⁂>"
 	jr .next
 .not_shiny
 	ld [hl], " "	
 .next
 	ld a, DEXENTRY_LORE
 	call HandlePageNumReset
 ; erase bottom half of page
 	hlcoord 1, 8
 	lb bc, 8, SCREEN_WIDTH - 1
 	call ClearBox
 ; take away page num and A press since we're assuming we haven't seen the mon
 ; will re-print if we have, later
 	hlcoord 17, 5
 	ld bc, 3 ; box 2 tiles high, 9 wide
 	ld a, $4e ; category box horizontal line
 	rst ByteFill
 ; skinny horizontal line halfway down page
 	hlcoord 1, 8
 	ld bc, SCREEN_WIDTH - 1
 	ld a, $55
 	rst ByteFill

	ld a, [wTempSpecies]
	ld b, a
	call GetDexEntryPointer
	ld a, b
	push af

	push bc
 	hlcoord 9, 6
 	ld a, " "
 	ld bc, 11
 	rst ByteFill
 	pop bc
 
 	pop af
	hlcoord 9, 6
	call PlaceFarString ; dex species nickname
	hlcoord 9, 7
	ld de, String_pokemon
	rst PlaceString
	hlcoord 18, 7
	ld a, " "
	ld [hli], a
	ld [hl], a
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a

	; Purple-summary-style paged 2-row ability list (up to 4) + 3-line description
	call DexEntry_GetMonAbilities ; a = count (0..4), wStringBuffer2 = ab0..ab3
	ld b, a
	ld hl, wPokedexEntryPageNum
	ld a, [hl]
	cp b
	jr c, .idx_ok
	xor a
	ld [hl], a
.idx_ok
	ld c, a ; c = sel (0..3)
	push bc ; save b = count, c = sel

	; row 11: horizontal divider (cols 1..18)
	hlcoord 1, 11
	ld bc, SCREEN_WIDTH - 2
	ld a, $55
	rst ByteFill

	; rows 12-14: selected ability's 1-3 line description
	pop bc
	push bc
	ld a, b
	and a
	jr z, .got_sel_id
	ld hl, wStringBuffer2
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
.got_sel_id
	ld hl, AbilityDescPointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 1, 12
	call PlaceFarString

	; counter " X/N" at (15, 11) and "[A] Next" at (11, 15) when 2-4 abilities
	pop bc
	push bc
	ld a, b
	cp 2
	jr c, .draw_names
	hlcoord 15, 11
	ld a, " "
	ld [hli], a
	ld a, c
	add "1"
	ld [hli], a
	ld a, "/"
	ld [hli], a
	ld a, b
	add "0"
	ld [hl], a
	hlcoord 11, 15
	ld de, .ANextString
	rst PlaceString

.draw_names
	pop bc ; b = count, c = sel
	ld a, b
	and a
	jr nz, .has_abilities
	xor a
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 1, 9
	jmp PlaceFarString

.has_abilities
	; row 9: base = sel & ~1 (0 for sel 0..1, 2 for sel 2..3)
	push bc
	bit 0, c
	jr nz, .row0_unselected
	ld a, "▶"
	ldcoord_a 1, 9
.row0_unselected
	ld a, c
	and ~1
	ld hl, wStringBuffer2
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 2, 9
	call PlaceFarString

	; row 10: base + 1 (if base + 1 < count)
	pop bc ; b = count, c = sel
	ld a, c
	and ~1
	inc a ; base + 1
	cp b
	ret nc
	push af
	bit 0, c
	jr z, .row1_unselected
	ld a, "▶"
	ldcoord_a 1, 10
.row1_unselected
	pop af
	ld hl, wStringBuffer2
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(SpeciesAbilities)
	hlcoord 2, 10
	jmp PlaceFarString

.GetAbilityTextPtr:
; In: a = ABILITY_*, hl = AbilityNamePointers or AbilityDescPointers.
; Out: de = string address in BANK(SpeciesAbilities).
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, BANK(SpeciesAbilities)
	call GetFarWord
	ld d, h
	ld e, l
	ret

.ANextString:
	db "[A] Next@"

DexEntry_GetMonAbilities:
; Copy [wTempSpecies]'s up to 4 abilities into wStringBuffer2 (packed, 0-padded).
; Return a = ability count (0..4).
	ld a, [wTempSpecies]
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	jr c, .in_range
	jr nz, .none
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	jr c, .in_range
.none
	ld hl, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	xor a
	rst ByteFill
	ret
.in_range
	add hl, hl
	add hl, hl
	add hl, hl ; index * 8
	ld bc, SpeciesAbilities + SPECIES_ABILITY_1
	add hl, bc
	ld de, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	ld a, BANK(SpeciesAbilities)
	call FarCopyBytes
	ld hl, wStringBuffer2
	lb bc, MAX_SPECIES_ABILITIES, 0
.count
	ld a, [hli]
	and a
	jr z, .done_count
	inc c
	dec b
	jr nz, .count
.done_count
	ld a, c
	ret

String_pokemon:
	db " #mon @"

GetDexEntryPointer::
; b = species ID: return its dex entry pointer b:de, found by the species'
; 16-bit index; preserves c, hl
	push hl
	ld a, b
	push bc
	ld de, PokedexDataPointerTable
	ld bc, 3
	call GetSpeciesTableEntry
	pop bc
	; b = bank
 	ld a, [hli]
 	ld b, a
 	; de = address
 	ld a, [hli]
 	ld e, a
 	ld d, [hl]
	pop hl
	ret

DisplayDexMonType_CustomGFX:
 	call GetBaseData
 	ld a, [wBaseType1]

IF SWAP_DARK_GHOST_TYPES == TRUE
 	call Pokedex_swap_GhostDark_Indexes
 ENDC
	farcall GetMonTypeIndex ; returns adjusted Type Index in a and c
IF USE_GEN3_STYLE_TYPE_GFX == TRUE
 ; load the tiles
	ld hl, TypeLightIconGFX
 	ld bc, 4 * LEN_2BPP_TILE
 	rst AddNTimes
 	ld d, h
 	ld e, l

	ld a, $1
 	ldh [rVBK], a
 	ld hl, vTiles2 tile $77
 	lb bc, BANK(TypeLightIconGFX), 4
 	call Request2bpp

	hlcoord 9, 3 ; (where the grid shows it)
 	ld [hl], $77
 	inc hl
 	ld [hl], $78
 	inc hl
 	ld [hl], $79
 	inc hl
 	ld [hl], $7a
 
 	ld a, $0
 	ldh [rVBK], a
ELSE 
 ; IF USE_GEN3_STYLE_TYPE_GFX == FALSE
 	hlcoord 10, 4
 	call DEX_NO_CUSTOM_GFX_PrintType_Short
 ENDC

 ; 2nd Type
	ld a, [wBaseType1]
 	ld b, a
 	ld a, [wBaseType2]
	cp b
 	jr z, .check_floatmon

IF SWAP_DARK_GHOST_TYPES == TRUE
 	call Pokedex_swap_GhostDark_Indexes
 ENDC

	farcall GetMonTypeIndex ; returns adjusted Type Index in a and c

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
 ; load type 2 tiles
	ld hl, TypeDarkIconGFX
 	ld bc, 4 * LEN_2BPP_TILE
 	rst AddNTimes
 	ld d, h
 	ld e, l
	ld a, $1
 	ldh [rVBK], a
 
 	ld hl, vTiles2 tile $7b
 	lb bc, BANK(TypeDarkIconGFX), 4
 	call Request2bpp
 	hlcoord 13, 3
 	ld [hl], $7b
 	inc hl
	ld [hl], $7c
 	inc hl
	ld [hl], $7d
 	inc hl
	ld [hl], $7e
 	ld a, $0
 	ldh [rVBK], a
.check_floatmon
	ld a, [wCurSpecies]
	ld hl, LevitatePokemon
	call IsInSpeciesList
	ret nc
	hlcoord 17, 3
	ld [hl], "<float>"
	ret

ELSE
 ; IF USE_GEN3_STYLE_TYPE_GFX == FALSE
 	hlcoord 14, 4
 	ld [hl], "/"
 	inc hl
 	call DEX_NO_CUSTOM_GFX_PrintType_Short
 ENDC
 	ret
 
IF SWAP_DARK_GHOST_TYPES == TRUE
 Pokedex_swap_GhostDark_Indexes:
 	cp GHOST
 	jr nz, .check_dark
 	ld a, DARK
 	jr .done
.check_dark
 	cp DARK
 	jr nz, .done
 	ld a, GHOST
.done
 	ret	
ENDC
 
IF USE_GEN3_STYLE_TYPE_GFX == FALSE
DEX_NO_CUSTOM_GFX_PrintType_Short:
; Print type a at hl.
 	push hl
 	ld hl, .Types
 	ld bc, 5 ; since each entry is 4 bytes
 	rst AddNTimes
 	ld d, h
 	ld e, l
 	pop hl
 	jmp _PlaceString
 
.Types
 	db "NORM@"
 	db "FIGT@"
 	db "FLY @"
 	db "PSN @"
 	db "GRND@"
 	db "ROCK@"
 	db "BUG @"
 	db "GHST@"
 	db "STEL@"
 	db "FIRE@"
 	db "WATR@"
 	db "GRAS@"
 	db "ELEC@"
 	db "PSY @"
 	db "ICE @"
 	db "DRGN@"
 	db "DARK@"
	db "FAIR@"
ENDC
 
INCLUDE "data/pokemon/dex_entry_pointers.asm"
INCLUDE "engine/pokedex/pokedex_evolution_page.asm"
INCLUDE "engine/pokedex/pokedex_stats_page.asm"
INCLUDE "engine/pokedex/pokedex_pics_page.asm"
INCLUDE "engine/pokedex/pokedex_moves_page.asm"
INCLUDE "engine/pokedex/pokedex_area_page.asm"
 
Pokedex_Clearbox:
 	lb bc, 7, SCREEN_WIDTH - 1
 	hlcoord 1, 9
 	jmp ClearBox
 
 DexEntry_adjusthlcoord:
 	; given: current printed lines in c
 	push af
 	push de
 	ld a, 20
 	; the num of moves already printed should still be in bc
 	call SimpleMultiply ; uses c as the other number
 	; result in a
 	ld d, 0
 	ld e, a
 	add hl, de ; allows us to print on the proper row lol
 	pop de
 	pop af
 	ret
 
 DexEntry_IncPageNum:
 	ld a, [wPokedexEntryPageNum]
 	inc a
 	ld [wPokedexEntryPageNum], a
 	ret
 
 Pokedex_PrintPageNum:
 	push hl
 ; print A > indicator
 	hlcoord 19, 5
 	ld [hl], $60
	dec hl
 	ld [hl], $6c
 ; ; vertical line, right side	
 ; 	hlcoord 19, 6
 ; 	ld [hl], $6e	
 ; print page num
 	ld a, [wPokedexEntryPageNum]
 	; a = page num, starting with 0 as page 1
 	hlcoord 18, 7
 	ld [hl], $61 ; p. vram1
 	inc hl
	cp 10 ; if we are past nine pages
 	jr c, .checkdone
 	ld a, 9
 .checkdone
 	add $62 ; this is how we get the page num tile
 	ld [hl], a ; #
 	pop hl
 	ld a, [wPokedexEntryPageNum]
 	ret
 
 DexEntry_NextCategory:
 	ld [wPokedexEntryType], a
 	xor a
 	ld [wPokedexEntryPageNum], a
 	ld [wPokedexStatus], a
 	ret
 
 Print_Category_text:
 	; given: hl is bottom str ptr, de is top string ptr
	; they all go at 9,6 and 9,7, all strings are 12 chars
 	push bc
 	push hl ; bottom str ptr
	hlcoord 9, 6
 	ld a, " "
 	ld bc, 11
 	rst ByteFill
 	hlcoord 9, 7
 	ld a, " "
 	ld bc, 9
 	rst ByteFill

 	hlcoord 9, 6
 	; de is already loaded
 	rst PlaceString
 	hlcoord 9, 7
 	pop de ; bottom string ptr
 	rst PlaceString
	pop bc
 	ret

;UncaughtMon_Info_Erase_PageNum:
 ; overwrite the A button with plain line
 ; erase page num
 ;	hlcoord 18, 5
 ;	ld bc, 2
 ;	ld a, $4e ; category box border
 ;	call ByteFill
 ;	hlcoord 18, 7
 ;	ld bc, 2
 ;	ld a, " " ; category box border
 ;	call ByteFill	
 ;	ret
