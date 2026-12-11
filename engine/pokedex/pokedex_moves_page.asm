DEF MAX_NUM_MOVES EQU 7

String_LVL_text:
	db "Level-Up   @"
String_EGG_text:
	db "Egg        @"
String_MOVES_text:
	db " Moves     @"
String_TECH_text:
	db "Technical  @"
String_MACHINES_text:
	db " Machines  @"
String_MOVE_text:
	db "Move       @"
String_TUTOR_text:
	db " Tutor     @"
Print_Category_MOVES_text:
	ld hl, String_MOVES_text
	jmp Print_Category_text
Print_Category_MACHINES_text:
	ld hl, String_MACHINES_text
	jmp Print_Category_text

DisplayDexMonMoves::
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call Pokedex_Clearbox

	; the byte flag that tells us which type of table we're currently on
	; 0 = Info, 1 = Stats, 2 = Level Moves, 3 =  TMs, 4 = Move Tutors, 5 = Egg Moves
	
	ld a, [wPokedexEntryType]
	cp DEXENTRY_LVLUP
	jr z, .LvlUpLearnset
	cp DEXENTRY_TMS
	jr z, .TMs
	cp DEXENTRY_MTS
	jr z, .MTs
	cp DEXENTRY_EGG
	jr z, .EggMoves
	ld a, DEXENTRY_LVLUP
	call DexEntry_NextCategory

.LvlUpLearnset
; place category name
	ld de, String_LVL_text
	call Print_Category_MOVES_text

	ld a, DEXENTRY_LVLUP
	ld [wPokedexEntryType], a
	call Pokedex_Calc_LvlMovesPtr
	jr Pokedex_Print_NextLvlMoves
.TMs
; place category name
	ld de, String_TECH_text
	call Print_Category_MACHINES_text

	ld a, DEXENTRY_TMS
	ld [wPokedexEntryType], a
	jmp Pokedex_PrintTMs
.MTs
; place category name
	ld de, String_MOVE_text
	ld hl, String_TUTOR_text
	call Print_Category_text

	ld a, DEXENTRY_MTS
	ld [wPokedexEntryType], a
	jmp Pokedex_PrintMTs
.EggMoves
; place category name
	ld de, String_EGG_text
	call Print_Category_MOVES_text

	ld a, DEXENTRY_EGG
	ld [wPokedexEntryType], a
	call Pokedex_Calc_EggMovesPtr
	ret z
	jmp Pokedex_Print_Egg_moves

Pokedex_Calc_LvlMovesPtr:
	ld a, [wTempSpecies]
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynGetEvosAttacks
ELSE
	dec a
	ld b, 0
	ld c, a
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
ENDC
	ld a, BANK("Evolutions and Attacks")
	newfarcall SkipSpeciesEvolutions
.CalcPageoffset
	call Pokedex_PrintPageNum ; page num is also returned in a
	ld c, MAX_NUM_MOVES
	call SimpleMultiply 
	; triple this num (level byte plus move word) and add to first byte after Evo's 0
	ld b, 0
	ld c, a
	add hl, bc
	add hl, bc
	add hl, bc
	ret

Pokedex_Print_NextLvlMoves:
; Print No more than MAX_NUM_MOVES moves
	ld b, 0
	ld c, 0 ; our move counter, max of MAX_NUM_MOVES
.learnset_loop
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	and a
	jr z, .FoundEnd
	ld [wTextDecimalByte], a
IF DEF(DYNAMIC_MOVES)
	push hl
	inc hl
	ld a, BANK("Evolutions and Attacks")
	call GetFarWord
	newfarcall GetMoveWordName
	pop hl
	jr c, .skip_entry ; uninstalled move word: its row stays blank
	push hl
	hlcoord 2, 9
	call DexEntry_adjusthlcoord
	ld [hl], "<DEX_LV>"
	hlcoord 3, 9
	call DexEntry_adjusthlcoord
	ld de, wTextDecimalByte
	push bc
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	pop bc
	hlcoord 7, 9
	call DexEntry_adjusthlcoord
	ld de, wStringBuffer1
	push bc
	call PlaceString
	pop bc
	pop hl
	inc hl
	inc hl
	inc hl ; past level byte and move word
	jr .counted
ELSE
	call Pokedex_LvlWordStatic
	jr c, .skip_entry ; not a static move: its row stays blank
	push hl
	hlcoord 2, 9
	call DexEntry_adjusthlcoord
	ld [hl], "<DEX_LV>"
	hlcoord 3, 9
	call DexEntry_adjusthlcoord
	ld de, wTextDecimalByte
	push bc
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
	pop bc 
	pop hl
	inc hl
	push hl
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	ld [wNamedObjectIndex], a
	call GetStaticMoveName
	hlcoord 7, 9
	call DexEntry_adjusthlcoord
	push bc
	call PlaceString
	pop bc
	pop hl
	inc hl
	inc hl ; past the move word
	jr .counted
ENDC
.skip_entry
	inc hl
	inc hl
	inc hl
.counted
	inc bc
	ld a, MAX_NUM_MOVES
	cp c
	jr nz, .learnset_loop
	; fallthrough

.MaxedPage ; Printed MAX_NUM_MOVES moves. Moves are still left. Inc the Page counter
	; check to see if really any moves left, we dont want a blank page
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	and a
	jmp nz, DexEntry_IncPageNum

.FoundEnd
	ld a, [wTempSpecies]
	ld [wCurSpecies], a
	ld a, DEXENTRY_TMS
	jmp DexEntry_NextCategory

Pokedex_PrintTMs:
	call Pokedex_PrintPageNum ; page num is also returned in a
	ld a, [wPokedexStatus] ; machine moves index
	ld b, a
	ld c, 0 ; current line
.tm_loop
	push bc
	ld a, TM01
	add b ; machine moves index
	ld [wCurItem], a ; machine moves index
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]
	ld [wPutativeTMHMMove], a
	farcall CanLearnTMHMMove
	ld a, c
	pop bc
	and a
	jr z, .notcompatible
	call GetStaticMoveName
	push bc ; our count is in c
	hlcoord 7, 9
	call DexEntry_adjusthlcoord
	call PlaceString
	pop bc
	ld a, TM01
	ld a, [wPokedexStatus]
	ld b, a
	ld a, TM01
	add b ; machine moves index
	ld [wNamedObjectIndex], a
	call GetItemName
	push bc
	hlcoord 2, 9
	call DexEntry_adjusthlcoord
	call PlaceString
	pop bc
	inc c ; since we printed a line
	ld a, MAX_NUM_MOVES
	cp c
	jr nz, .notcompatible ; not yet printed all slots
	; We've printed all MAX_NUM_MOVES slots
	; check if we need to move to next category or if there are moves left
	call Pokedex_anymoreTMs
	jr z, .done ; there are no moves left
	; there are moves left
	jmp DexEntry_IncPageNum

.notcompatible
	ld a, NUM_TMS - 1
	cp b
	jr z, .done
	inc b
	ld a, b
	ld [wPokedexStatus], a ; moves machines index
	jr .tm_loop

.done
	ld a, DEXENTRY_MTS
	call DexEntry_NextCategory
	ld a, c
	and a
	ret nz
	hlcoord 4, 9
	ld de, DexEntry_NONE_text
	jmp PlaceString

Pokedex_anymoreTMs:
	; b has the current TM index
	ld a, NUM_TMS - 1
	cp b
	jr z, .none
	inc b
.tmloop
	push bc
	ld a, TM01
	add b
	ld [wCurItem], a
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]	
	ld [wPutativeTMHMMove], a
	farcall CanLearnTMHMMove
	ld a, c
	pop bc
	and a
	jr nz, .yes
	ld a, NUM_TMS - 1
	cp b
	jr z, .none
	inc b
	jr .tmloop

.yes
	ld a, b
	ld [wPokedexStatus], a ; so we can start off at the next learnable machine
	ld a, 1
	and a
	ret

.none
	xor a
	ld [wPokedexStatus], a
	ret

Pokedex_PrintMTs:
	call Pokedex_PrintPageNum ; page num is also returned in a
	ld a, [wPokedexStatus] ; moves machines index
	ld b, a ; result of simple multiply in a
	ld c, 0 ; current line
.mt_loop
	push bc
	ld a, MT01
	add b
	ld [wCurItem], a
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]
	ld [wPutativeTMHMMove], a
	farcall CanLearnTMHMMove
	ld a, c
	pop bc
	and a
	jr z, .notcompatible
	call GetStaticMoveName
	push bc ; our count is in c
	hlcoord 3, 9
	call DexEntry_adjusthlcoord
	call PlaceString
	pop bc
	inc c ; since we printed a line
	ld a, MAX_NUM_MOVES
	cp c
	jr nz, .notcompatible
	; We've printed all MAX_NUM_MOVES slots
	; check if we need to move to next category or if there are moves left
	call Pokedex_anymoreMTs
	jr z, .done ; there are no moves left
	; there are moves left
	jmp DexEntry_IncPageNum

.notcompatible
	ld a, NUM_TUTORS - 1
	cp b
	jr z, .done
	inc b
	ld a, b
	ld [wPokedexStatus], a ; moves machines index
	jr .mt_loop

.done
	ld a, DEXENTRY_EGG
	call DexEntry_NextCategory
	ld a, c
	and a
	ret nz
	hlcoord 4, 9
	ld de, DexEntry_NONE_text
	jmp PlaceString

Pokedex_anymoreMTs:
	ld a, NUM_TUTORS - 1
	cp b
	jr z, .none
	; b has the current MT index
	inc b
.mtloop
	push bc
	ld a, MT01
	add b
	ld [wCurItem], a
	farcall GetTMHMItemMove
	ld a, [wTempTMHM]	
	ld [wPutativeTMHMMove], a
	farcall CanLearnTMHMMove
	ld a, c
	pop bc
	and a
	jr nz, .yes
	ld a, NUM_TUTORS - 1
	cp b
	jr z, .none
	inc b
	jr .mtloop

.yes
	ld a, 1
	and a
	ret

.none
	xor a
	ret

Pokedex_Calc_EggMovesPtr:
	ld a, DEXENTRY_EGG
	ld [wPokedexEntryType], a
	call Pokedex_PrintPageNum ; page num is also returned in a
	ld a, [wPokedexEntryPageNum]
	ld c, MAX_NUM_MOVES ; we can print MAX_NUM_MOVES Egg moves per page
	call SimpleMultiply ; double this num and add to first byte after Evo's 0
	ld b, 0
	ld c, a
	push bc
; Step 4: Get First byte of learnset
	; push af ; preserve current species or else move sets will be messed up for stage2+ mons
	callfar GetPreEvolution ; changes wCurPartyMon
	callfar GetPreEvolution ; changes wCurPartyMon
	ld a, [wCurPartySpecies]
IF DEF(DYNAMIC_SPECIES)
	newfarcall DynGetEggMoves
	ld a, [wCurSpecies]
	ld [wCurPartySpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
ELSE
	dec a ; Bulbasaur is No 1 but entry ZERO
	ld b, 0
	ld c, a
	ld hl, EggMovePointers
	add hl, bc ; trying to add the species number in only 'a' will overflow a
	add hl, bc ; add twice to double the index, words/PTRs are TWO bytes ea
	ld a, [wCurSpecies]
	ld [wCurPartySpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a

	ld a, BANK(EggMovePointers)
	call GetFarWord
ENDC
.check_if_any
	pop bc
	add hl, bc
	add hl, bc ; words
	call Pokedex_EggWordIsEnd ; Z if no egg moves
	ret nz
	; if we reach here, the mon has no egg moves at all
	; will not call Pokedex_Print_Egg_moves
	; increment to next category
	ld a, DEXENTRY_LVLUP
	call DexEntry_NextCategory
	; print NONE
	hlcoord 3, 9
	ld de, DexEntry_NONE_text
	call PlaceString
	jmp PlaceString

Pokedex_Print_Egg_moves:
; Print No more than MAX_NUM_MOVES moves
	ld b, 0
	ld c, 0 ; our move counter, max of MAX_NUM_MOVES - 1 for MAX_NUM_MOVES moves
	; our adjusted pointer based on page num is in hl
.Egg_loop
	call Pokedex_EggWordIsEnd
	jr z, .FoundEnd
IF DEF(DYNAMIC_MOVES)
	push hl
	ld a, BANK("Egg Moves")
	call GetFarWord
	newfarcall GetMoveWordName
	pop hl
	inc hl
	inc hl ; next word
	jr c, .counted ; uninstalled move word: its row stays blank
	push hl
	hlcoord 3, 9
	call DexEntry_adjusthlcoord
	push bc
	call PlaceString ; de = wStringBuffer1 from GetMoveWordName
	pop bc
	pop hl
ELSE
	call Pokedex_EggWordStatic ; a = low byte; carry if not a static move
	inc hl
	inc hl ; next word
	jr c, .counted ; its row stays blank
	push hl
	ld [wNamedObjectIndex], a ; all the "Name" Funcs use this 
	call GetStaticMoveName ; returns the string pointer in de
	hlcoord 3, 9
	call DexEntry_adjusthlcoord
	push bc
	call PlaceString ; places Move Name
	pop bc
	pop hl
ENDC
.counted
	ld a, MAX_NUM_MOVES - 1 ; means we just printed last move on page
	cp c
	jr z, .MaxedPage
	inc c
	jr .Egg_loop

.MaxedPage ; Printed MAX_NUM_MOVES moves. Moves are still left. Inc the Page counter
; CheckNextWord, we don't want blank screen if we just printed last move
	call Pokedex_EggWordIsEnd
	jr z, .FoundEnd
	call DexEntry_IncPageNum
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
	ret

.FoundEnd
	ld a, DEXENTRY_LVLUP
	call DexEntry_NextCategory
	ld a, [wCurPartySpecies]
	ld [wCurSpecies], a
	ld [wTempSpecies], a
	ld [wTempMonSpecies], a
	ret
 
; Z if the egg move word at hl is the $ffff terminator. Preserves hl and de.
Pokedex_EggWordIsEnd:
	push de
	ld a, BANK("Egg Moves")
	call GetFarByte
	ld e, a
	inc hl
	ld a, BANK("Egg Moves")
	call GetFarByte
	dec hl
	and e
	inc a
	pop de
	ret

IF !DEF(DYNAMIC_MOVES)
; The egg move word at hl: a = low byte, carry unless it is a static identity
; (high byte 0, low byte 1..NUM_ATTACKS). Preserves hl and de.
Pokedex_EggWordStatic:
	push de
	ld a, BANK("Egg Moves")
	call GetFarByte
	ld e, a
	inc hl
	ld a, BANK("Egg Moves")
	call GetFarByte
	dec hl
	jr Pokedex_WordStaticTail

; The learnset entry at hl (level byte, then the word). Carry unless the move
; word is a static identity. Preserves hl and de.
Pokedex_LvlWordStatic:
	push de
	inc hl
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	ld e, a
	inc hl
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	dec hl
	dec hl
	; fall into the shared tail (a = high byte, e = low byte)

Pokedex_WordStaticTail:
	; a = high byte, e = low byte
	and a
	jr nz, .refuse
	ld a, e
	and a
	jr z, .refuse
	cp NUM_ATTACKS + 1
	jr nc, .refuse
	and a ; clears carry; a = the move
	pop de
	ret
.refuse
	ld a, e
	scf
	pop de
	ret
ENDC

DexEntry_NONE_text:
	db "None@"
