; Dormant conservative root inventory. No gameplay callers yet.
; Union aliases can retain extra slots. Gate their ownership before activation.
; Every count/stride is bounded, including all six Tower originals.
PokemonIndexRoots::
	index_roots wPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
	index_roots wOTPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
	index_roots wBT_OTMon1Species, 6, NICKNAMED_MON_STRUCT_LENGTH
	index_roots wPartySpecies, 6, 1
	index_roots wOTPartySpecies, 6, 1
	index_roots wDexGridCellMon, 15, 1
	index_roots wBreedMon1Species, 1, 1
	index_roots wBreedMon2Species, 1, 1
	index_roots wEggMonSpecies, 1, 1
	index_roots wRoamMon1Species, 1, 1
	index_roots wRoamMon2Species, 1, 1
	index_roots wRoamMon3Species, 1, 1
	index_roots wBufferMonSpecies, 1, 1
	index_roots wTempMonSpecies, 1, 1
	index_roots wContestMonSpecies, 1, 1
	index_roots wBattleMonSpecies, 1, 1
	index_roots wEnemyMonSpecies, 1, 1
	index_roots wCurSpecies, 1, 1
	index_roots wCurPartySpecies, 1, 1
	index_roots wTempWildMonSpecies, 1, 1
	index_roots wEvolutionOldSpecies, 1, 1
	index_roots wEvolutionNewSpecies, 1, 1
	index_roots wFollowerSpecies, 1, 1
	index_roots wMSimMoveWinsVs, 1, 1
	index_roots wAILastWinsVs, 1, 1
	index_roots wDexGridSpecies, 1, 1
	index_roots wDexGridCellSpecies, 1, 1
	index_roots wMSimSavedStruct, 1, 1
	index_roots wMSimSavedPlayerMon, 1, 1
	index_roots wOddEggSpecies, 1, 1
	index_roots wBugContestFirstPlaceMon, 1, 1
	index_roots wBugContestSecondPlaceMon, 1, 1
	index_roots wBugContestThirdPlaceMon, 1, 1
	index_roots wBugContestTempMon, 1, 1
	index_roots wBugContestSecondPartySpecies, 1, 1
	index_roots wTempEnemyMonSpecies, 1, 1
	index_roots wTempBattleMonSpecies, 1, 1
	index_roots wBaseDexNo, 1, 1
	index_roots wNamedObjectIndex, 1, 1
	index_roots wTempSpecies, 1, 1
	index_roots wPokeAnimSpecies, 1, 1
	index_roots wPokeAnimSpeciesOrUnown, 1, 1
	index_roots wPokepicWildSpecies, 1, 1
	index_roots wLinkTradeSendmonSpecies, 1, 1
	index_roots wLinkTradeGetmonSpecies, 1, 1
	index_roots wOverworldMoveSpecies, 1, 1
	index_roots wBT_OTTempMon1Species, 6, NICKNAMED_MON_STRUCT_LENGTH
	; Raw diagnostic scan also covers the scoped runtime inventory. It
	; deliberately sees mutually exclusive owners and may exhaust slots.
	index_roots wBillsPC_PartyList, 28, 1
	index_roots wBufferMonAltSpecies, 1, 1
	index_roots wTempMailSpecies, 1, 1
	index_roots wAISwitchedVs, 1, 1
	index_roots wAIProtectMon, 1, 1
	index_roots wWildMon, 1, 1
	index_roots wCurIcon, 1, 1
	index_roots wScriptVar, 1, 1
	index_roots wDebugColorCurMon, 1, 1
	index_roots wPrevDexEntry, 1, 1
	index_roots wPrevDexEntryBackup, 1, 1
	index_roots wLinkPartySpecies, 6, 1
	index_roots wLinkPlayerPartyMon1Species, 6, PARTYMON_STRUCT_LENGTH
	index_roots wPlayerTrademonSpecies, 1, 1
	index_roots wOTTrademonSpecies, 1, 1
	index_roots wHallOfFamePokemonListMon1Species, 6, HOF_MON_LENGTH
	index_roots wHallOfFameTempMon1Species, 6, HOF_MON_LENGTH
	db $ff
MoveIndexRoots::
	index_roots wPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 0
	index_roots wPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 1
	index_roots wPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 2
	index_roots wPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 3
	index_roots wOTPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 0
	index_roots wOTPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 1
	index_roots wOTPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 2
	index_roots wOTPartyMon1Moves, 6, PARTYMON_STRUCT_LENGTH, 3
	index_roots wBT_OTMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 0
	index_roots wBT_OTMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 1
	index_roots wBT_OTMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 2
	index_roots wBT_OTMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 3
	index_roots wBreedMon1Moves, 4, 1
	index_roots wBreedMon2Moves, 4, 1
	index_roots wEggMonMoves, 4, 1
	index_roots wBufferMonMoves, 4, 1
	index_roots wTempMonMoves, 4, 1
	index_roots wContestMonMoves, 4, 1
	index_roots wBattleMonMoves, 4, 1
	index_roots wEnemyMonMoves, 4, 1
	index_roots wWildMonMoves, 4, 1
	index_roots wPlayerUsedMoves, 4, 1
	index_roots wListMoves_MoveIndicesBuffer, 4, 1
	index_roots wCurMove, 1, 1
	index_roots wCurPlayerMove, 1, 1
	index_roots wCurEnemyMove, 1, 1
	index_roots wDisabledMove, 1, 1
	index_roots wEnemyDisabledMove, 1, 1
	index_roots wLastPlayerMove, 1, 1
	index_roots wLastEnemyMove, 1, 1
	index_roots wLastPlayerCounterMove, 1, 1
	index_roots wLastEnemyCounterMove, 1, 1
	index_roots wPlayerTrappingMove, 1, 1
	index_roots wEnemyTrappingMove, 1, 1
	index_roots wBattleLastEnemyMove, 1, 1
	index_roots wMagicBounceSavedMove, 1, 1
	index_roots wPutativeTMHMMove, 1, 1
	index_roots wTMHMDisplayedMove, 1, 1
	index_roots wPlayerMoveStruct, 1, 1
	index_roots wEnemyMoveStruct, 1, 1
	index_roots wSwitchInSavedEnemyMove, 1, 1
	index_roots wSwitchInSavedPlayerMove, 1, 1
	index_roots wMSimSavedStruct, 4, 1, wBattleMonMoves - wBattleMonSpecies
	index_roots wMSimSavedPlayerMon, 4, 1, wBattleMonMoves - wBattleMonSpecies
	index_roots wOddEggMoves, 4, 1
	index_roots wNamedObjectIndex, 1, 1
	index_roots wBT_OTTempMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 0
	index_roots wBT_OTTempMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 1
	index_roots wBT_OTTempMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 2
	index_roots wBT_OTTempMon1Moves, 6, NICKNAMED_MON_STRUCT_LENGTH, 3
	db $ff
