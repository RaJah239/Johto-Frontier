BattleCommand_Attract:
	ld a, [wAttackMissed]
	and a
	jr nz, .failed
	call CheckOppositeGender
	jr c, .failed
	farcall CheckHiddenOpponent
	jr nz, .failed
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVarAddr
	bit SUBSTATUS_IN_LOVE, [hl]
	jr nz, .failed
	; Oblivious can't be infatuated
	newfarcall ObliviousBlocks
	jr c, .failed

	set SUBSTATUS_IN_LOVE, [hl]
	farcall AnimateCurrentMove

; 'fell in love!'
	ld hl, FellInLoveText
	jmp StdBattleTextbox

.failed
	farjp FailMove

CheckOppositeGender:
; The player's mon against the enemy's: no carry if they're of opposite genders;
; else carry, with z if they're of the same gender, nz if one is genderless.
	ld a, MON_SPECIES
	call BattlePartyAttr
	ld a, [hl]
	ld [wCurPartySpecies], a

	ld a, [wCurBattleMon]
	ld [wCurPartyMon], a
	xor a
	ld [wMonType], a

	farcall GetGender
	jr c, .genderless

	ld b, 1
	jr nz, .got_gender
	dec b

.got_gender
	push bc
	ld a, [wTempEnemyMonSpecies]
	ld [wCurPartySpecies], a
	ld hl, wEnemyMonDVs
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	jr z, .not_transformed
	ld hl, wEnemyBackupDVs
.not_transformed
	ld a, [hli]
	ld [wTempMonDVs], a
	ld a, [hl]
	ld [wTempMonDVs + 1], a
	ld a, TEMPMON
	ld [wMonType], a
	farcall GetGender
	pop bc
	jr c, .genderless

	ld a, 1
	jr nz, .got_enemy_gender
	dec a

.got_enemy_gender
	xor b
	jr z, .same_gender

	and a
	ret

.genderless
	or 1 ; nz
.same_gender
	scf
	ret
