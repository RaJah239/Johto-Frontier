INCLUDE "engine/16/macros.asm"

	assert HIGH(wConversionTableBitmap) == HIGH(wConversionTableBitmapEnd - 1), \
		"wConversionTableBitmap must not cross a $100 boundary"
	assert wConversionTableBitmapEnd - wConversionTableBitmap >= (MON_TABLE_ENTRIES + 31) / 32 * 4
	assert wConversionTableBitmapEnd - wConversionTableBitmap >= (MOVE_TABLE_ENTRIES + 31) / 32 * 4
	assert BANK(wConversionTableBitmap) == BANK(wPokemonIndexTable)
	assert BANK(wMoveIndexTable) == BANK(wPokemonIndexTable)

ForceGarbageCollection::
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokemonIndexTable)
	ldh [rSVBK], a
	call PokemonTableGarbageCollection
	call MoveTableGarbageCollection
	pop af
	ldh [rSVBK], a
	pop bc
	ret

; Note: ID = 8-bit ID used in memory, etc.; index = true 16-bit index into tables
; Garbage collection keeps every ID found in the RAM below. Any new RAM that holds a
; species or move ID across an allocation must be added here (or hold an index).

_GetPokemonIDFromIndex::
	___conversion_table_store wPokemonIndexTable, MON_TABLE
	; fallthrough - as required by the macro
PokemonTableGarbageCollection:
	; must preserve de and rSVBK
	push de
	ldh a, [rSVBK]
	push af
	___conversion_bitmap_initialize wPokemonIndexTable, MON_TABLE, .set_bit
	ld a, 1
	ldh [rSVBK], a
	call InvalidateAbilityCaches
	___conversion_bitmap_check_structs wPartyMons, PARTYMON_STRUCT_LENGTH, PARTY_LENGTH, .set_bit
	___conversion_bitmap_check_structs wBreedMon1Species, wBreedMon2 - wBreedMon1Species, 2, .set_bit
	ld a, [wEggMonSpecies]
	call .set_bit
	; may or may not be valid, but marking them in use is free
	___conversion_bitmap_check_structs wOTPartyMons, PARTYMON_STRUCT_LENGTH, PARTY_LENGTH, .set_bit
	___conversion_bitmap_check_structs wRoamMon1, wRoamMon2 - wRoamMon1, 3, .set_bit
	___conversion_bitmap_check_structs wBugContestFirstPlaceMon, wBugContestSecondPlaceMon - wBugContestFirstPlaceMon, 3, .set_bit
	___conversion_bitmap_check_values .set_bit, wBufferMonSpecies, wTempMonSpecies, wContestMonSpecies, \
	                                            wBattleMonSpecies, wEnemyMonSpecies, wOddEggSpecies, wBaseDexNo, \
	                                            wBugContestSecondPartySpecies
	; the battle's working species (the parties' are in their structs above), so
	; no mon in battle loses its ID
	___conversion_bitmap_check_values .set_bit, wTempEnemyMonSpecies, wTempBattleMonSpecies, wTempWildMonSpecies, \
	                                            wCurPartySpecies, wCurSpecies, wTempSpecies, wAIProtectMon
	; outside battle: the follower, an evolution, a pic animation and the Pokedex
	; grid's cursor mon (wMSimSavedPlayerMon copies a party mon: nothing to add)
	___conversion_bitmap_check_values .set_bit, wFollowerSpecies, wEvolutionOldSpecies, wEvolutionNewSpecies
	; the traded mons (held through the trade animation) and a field move's mon
	; (held through its script)
	___conversion_bitmap_check_values .set_bit, wPlayerTrademonSpecies, wOTTrademonSpecies, \
	                                            wLinkTradeSendmonSpecies, wLinkTradeGetmonSpecies, \
	                                            wOverworldMoveSpecies
	ld a, BANK(wPokeAnimSpecies)
	ldh [rSVBK], a
	ld a, [wPokeAnimSpecies]
	call .set_bit
	ld a, BANK(wDexGridSpecies)
	ldh [rSVBK], a
	ld a, [wDexGridSpecies]
	call .set_bit
	ld a, 1
	ldh [rSVBK], a
	; Bill's PC's icon species (in the overworld map's union: only while it is open)
	ld a, [wStateFlags]
	bit BILLS_PC_OPEN_F, a
	jr z, .no_bills_pc
	assert wBillsPC_BoxList == wBillsPC_PartyList + PARTY_LENGTH
	assert wBillsPC_HeldIcon == wBillsPC_BoxList + MONS_PER_BOX
	assert wBillsPC_QuickIcon == wBillsPC_HeldIcon + 1
	ld hl, wBillsPC_PartyList
	ld c, PARTY_LENGTH + MONS_PER_BOX + 2
.bills_pc_loop
	ld a, [hli]
	push hl
	push bc
	call .set_bit
	pop bc
	pop hl
	dec c
	jr nz, .bills_pc_loop
.no_bills_pc
	; Battle Tower and Factory records, while they alone hold their IDs (from
	; their generation until the battle's party is read from them)
	ld a, [wStateFlags]
	bit BT_RECORDS_F, a
	jr z, .no_bt_records
	; wBT_OTTempMon1 is the scratch each record is built in. wBT_OTTemp's other
	; records only copy wBT_OTTrainer's, and share the battle's union: not scanned.
	ld a, [wBT_OTTempMon1Species]
	call .set_bit
	ld a, BANK(wBT_OTMon1Species)
	ldh [rSVBK], a
	___conversion_bitmap_check_structs wBT_OTMon1Species, NICKNAMED_MON_STRUCT_LENGTH, BATTLETOWER_ENEMY_PARTY_LENGTH, .set_bit
.no_bt_records
	pop af
	ldh [rSVBK], a
	___conversion_bitmap_free_unused wPokemonIndexTable, MON_TABLE
	___conversion_presence_rebuild wPokemonIndexTable, MON_TABLE, _GetPokemonIDFromIndex.presence_bit
	pop de
	ret

.set_bit
	___conversion_bitmap_set MON_TABLE

_LockPokemonID::
	___conversion_table_lock_ID wPokemonIndexTable, MON_TABLE, 1

_LockPokemonIDAnyID::
; identity mode: IDs are not bounded by the table size
	___conversion_table_lock_ID wPokemonIndexTable, MON_TABLE, 0

_GetMoveIDFromIndex::
	___conversion_table_store wMoveIndexTable, MOVE_TABLE
	; fallthrough
MoveTableGarbageCollection:
	; must preserve de and rSVBK
	push de
	ldh a, [rSVBK]
	push af
	___conversion_bitmap_initialize wMoveIndexTable, MOVE_TABLE, .set_bit
	ld a, 1
	ldh [rSVBK], a
	FOR ___move, NUM_MOVES
		___conversion_bitmap_check_structs wPartyMon1Moves + ___move, PARTYMON_STRUCT_LENGTH, PARTY_LENGTH, .set_bit
		___conversion_bitmap_check_structs wBreedMon1Moves + ___move, wBreedMon2 - wBreedMon1, 2, .set_bit
		ld a, [wEggMonMoves + ___move]
		call .set_bit
		ld a, [wOddEggMoves + ___move] ; converted one by one from the Odd Egg's indexes
		call .set_bit
		; may or may not be valid
		___conversion_bitmap_check_structs wOTPartyMon1Moves + ___move, PARTYMON_STRUCT_LENGTH, PARTY_LENGTH, .set_bit
		___conversion_bitmap_check_values .set_bit, wBufferMonMoves + ___move, wTempMonMoves + ___move, wContestMonMoves + ___move, \
		                                            wBattleMonMoves + ___move, wEnemyMonMoves + ___move, wWildMonMoves + ___move, \
		                                            wPlayerUsedMoves + ___move
	endr
	ld a, [wNamedObjectIndex] ; or any of its aliases...
	call .set_bit
	; only valid sometimes
	___conversion_bitmap_check_values .set_bit, wCurPlayerMove, wCurEnemyMove, wDisabledMove, wEnemyDisabledMove, \
	                                            wLastPlayerMove, wLastEnemyMove, wLastPlayerCounterMove, wLastEnemyCounterMove, \
	                                            wPlayerTrappingMove, wEnemyTrappingMove, wPlayerMoveStructAnimation, wEnemyMoveStructAnimation, \
	                                            wPutativeTMHMMove
	; the battle's other move fields, so no move in battle loses its ID (the
	; saved structs start with the move; wAIBoostMove shares their first byte)
	___conversion_bitmap_check_values .set_bit, wBattleLastEnemyMove, wSwitchInSavedEnemyMove, wSwitchInSavedPlayerMove, \
	                                            wMagicBounceSavedMove, wCurMove
	; Battle Tower and Factory records (see PokemonTableGarbageCollection)
	ld a, [wStateFlags]
	bit BT_RECORDS_F, a
	jmp z, .no_bt_records
	FOR ___move, NUM_MOVES
		ld a, [wBT_OTTempMon1Moves + ___move]
		call .set_bit
	endr
	ld a, BANK(wBT_OTMon1Moves)
	ldh [rSVBK], a
	FOR ___move, NUM_MOVES
		___conversion_bitmap_check_structs wBT_OTMon1Moves + ___move, NICKNAMED_MON_STRUCT_LENGTH, BATTLETOWER_ENEMY_PARTY_LENGTH, .set_bit
	endr
.no_bt_records
	; the TM pocket's cached move: the hovered move is compared with it
	ld a, BANK(wTMHMDisplayedMove)
	ldh [rSVBK], a
	ld a, [wTMHMDisplayedMove]
	call .set_bit
	pop af
	ldh [rSVBK], a
	___conversion_bitmap_free_unused wMoveIndexTable, MOVE_TABLE
	pop de
	ret

.set_bit
	___conversion_bitmap_set MOVE_TABLE

_LockMoveID::
	___conversion_table_lock_ID wMoveIndexTable, MOVE_TABLE, 1
