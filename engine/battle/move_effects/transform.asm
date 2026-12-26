BattleCommand_Transform:
	farcall ClearLastMove
	ld a, BATTLE_VARS_SUBSTATUS5_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_TRANSFORMED, [hl]
	jr nz, .failed
	; not into a Substitute (D11, docs/battle_audit.md; Infiltrator gets past it)
	farcall CheckSubstituteOpp
	jr nz, .failed
	farcall CheckHiddenOpponent
	jr z, .mimic
.failed
	farjp BattleEffect_ButItFailed

.mimic
	xor a
	ld [wNumHits], a
	ld a, $1
	ld [wBattleAnimParam], a
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_SUBSTITUTE, [hl]
	push af
	jr z, .mimic_substitute
	farcall CheckUserIsCharging
	jr nz, .mimic_substitute
	ldanim SUBSTITUTE
	newfarcall LoadAnim
.mimic_substitute
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	set SUBSTATUS_TRANSFORMED, [hl]
	farcall ResetActorDisable
	ld hl, wBattleMonSpecies
	ld de, wEnemyMonSpecies
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_mon_species
	ld hl, wEnemyMonSpecies
	ld de, wBattleMonSpecies
	xor a
	ld [wCurMoveNum], a
.got_mon_species
	push hl
	ld a, [hli]
	ld [de], a
	inc hl
	inc de
	inc de
	ld bc, NUM_MOVES
	call CopyBytes
	ldh a, [hBattleTurn]
	and a
	jr z, .mimic_enemy_backup
	push hl
	push de
	ld h, d
	ld l, e
	ld de, wEnemyBackupAway
	ld bc, 5 ; nature, Hidden Power type, Unown form, and DVs
	call CopyBytes
	pop de
	pop hl
.mimic_enemy_backup
; copy Hidden Power type, Unown form, and DVs (the user keeps its nature)
	assert wBattleMonHiddenPowerType == wBattleMonAway + 1
	assert wBattleMonPP == wBattleMonDVs + 2
	inc hl
	inc de
rept 4
	ld a, [hli]
	ld [de], a
	inc de
endr
; move pointer to stats
	ld bc, wBattleMonStats - wBattleMonPP
	add hl, bc
	push hl
	ld h, d
	ld l, e
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld bc, wBattleMonStructEnd - wBattleMonStats
	call CopyBytes
; init the power points
	ld bc, wBattleMonMoves - wBattleMonStructEnd
	add hl, bc
	push de
	ld d, h
	ld e, l
	pop hl
	ld bc, wBattleMonPP - wBattleMonStructEnd
	add hl, bc
	ld b, NUM_MOVES
.pp_loop
	ld a, [de]
	inc de
	and a
	jr z, .done_move
; a = the move copied from the target; give it that move's full max PP
	ld c, a
	push hl
	push de
	push bc
	ld a, c
	call GetMoveDataEntry
	ld bc, MOVE_LENGTH
	ld de, wStringBuffer1
	ld a, BANK(Moves)
	call FarCopyBytes
	pop bc
	pop de
	pop hl
	ld a, [wStringBuffer1 + MOVE_PP]
.done_move
	ld [hli], a
	dec b
	jr nz, .pp_loop
	pop hl
	ld a, [hl]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld hl, wEnemyStats
	ld de, wPlayerStats
	ld bc, 2 * 5
	call BattleSideCopy
	ld hl, wEnemyStatLevels
	ld de, wPlayerStatLevels
	ld bc, 8
	call BattleSideCopy
	farcall _CheckBattleScene
	jr c, .mimic_anims
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMinimized]
	jr z, .got_byte
	ld a, [wEnemyMinimized]
.got_byte
	and a
	jr nz, .mimic_anims
	farcall LoadMoveAnim
	jr .after_anim

.mimic_anims
	farcall BattleCommand_MoveDelay
	farcall BattleCommand_RaiseSubNoAnim
.after_anim
	xor a
	ld [wNumHits], a
	ld a, $2
	ld [wBattleAnimParam], a
	pop af
	ldanim SUBSTITUTE
	call nz, .LoadAimFarcall
	ld hl, TransformedText
	jmp StdBattleTextbox

.LoadAimFarcall
	farjp LoadAnim

BattleSideCopy:
; Copy bc bytes from hl to de if it's the player's turn.
; Copy bc bytes from de to hl if it's the enemy's turn.
	ldh a, [hBattleTurn]
	and a
	jr z, .copy

; Swap hl and de
	push hl
	ld h, d
	ld l, e
	pop de
.copy
	jmp CopyBytes
