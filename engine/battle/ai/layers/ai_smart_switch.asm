AI_Smart_Switch:
; Sets wEnemyIsSwitching to ask for a switch at the start of the
; turn (Battle_EnemyFirst / Battle_PlayerFirst then call AI_TrySwitch).
; Enemies can switch intelligently under certain conditions
; switch if unboosted enemy is FRZ and player sets up
; 50% chance to switch if unboosted enemy is SLP and player sets up
; don't switch if enemy is weakened, just let it die
; switch if enemy is choice locked into a status, resisted or immune move (or one
; the player's likely switch-in resists)
; switch if enemy accuracy at -2 or lower
; switch if enemy attack at -2 or lower and has unboosted special attack
; switch if enemy is cursed
; toxic only influences switching once the counter has ramped past 3 turns
; 50% chance to switch if enemy afflicted with leech seed

; switch if choice locked into a status, resisted or immune move
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	jr z, .not_encored
	ld a, 1
	ldh [hBattleTurn], a
	ld a, [wCurEnemyMove]
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jmp z, .switch
	; the move doesn't affect the player's mon because of its ability
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	jmp c, .switch
	push hl
	callfar BattleCheckTypeMatchup
	pop hl
	ld a, [wTypeMatchup]
	cp EFFECTIVE
	jmp c, .switch
	and a
	jmp z, .switch

; switch if locked into a move with 0 pp
	ld hl, wEnemyMonPP
	ld a, [wCurEnemyMoveNum]
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jmp z, .switch

; switch if the player will likely switch to a mon that walls the move
	newfarcall AI_LockedMoveWalled
	jmp c, .switch
.not_encored

; don't switch if enemy is weakened, just let it die
	call AICheckEnemyQuarterHP
	ret nc

; switch if enemy accuracy at -2 or lower, unless it still KOs or is set up
    ld a, [wEnemyAccLevel]
	cp BASE_STAT_LEVEL - 1
	jr c, .checkSetupAndSwitchIfWeCantKO

; switch if the enemy's role-appropriate offense is at -2 or lower
; don't do this if either offense is currently boosted or the mon is mixed
    ld a, [wEnemyAtkLevel]
    cp BASE_STAT_LEVEL + 1
    jr nc, .magicGuard
    ld a, [wEnemySAtkLevel]
    cp BASE_STAT_LEVEL + 1
    jr nc, .magicGuard
	call IsEnemyPhysicalOrSpecial
	jr z, .magicGuard
	jr c, .checkLoweredAttack
    ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL - 1
	jr c, .switchForLoweredOffense
	jr .magicGuard

.checkLoweredAttack
    ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL - 1
	jr nc, .magicGuard

.switchForLoweredOffense
	call AI_80_20
	ret c
	jr .checkSetupAndSwitchIfWeCantKO

.magicGuard
; Pokemon who are immune to residual damage (magic guard) should not be considered
    ld a, [wEnemyMonSpecies]
    call DoesPokemonHaveMagicGuard
	ret c

; switch if enemy is cursed
    ld a, [wEnemySubStatus1]
	bit SUBSTATUS_CURSE, a
	jr nz, .checkSetupAndSwitchIfWeCantKO

; if enemy afflicted with toxic
; 50% chance to switch when above 50% hp if not set up
; switch when below 50% hp
    ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TOXIC, a
    jr z, .checkLeechSeed
	ld a, [wEnemyToxicCount]
	cp 4
	jr c, .checkLeechSeed
	call AICheckEnemyHalfHP
	jr nc, .checkSetupAndSwitchIfWeCantKO
	call AI_50_50
	jr nc, .checkSetupAndSwitchIfWeCantKO

.checkLeechSeed
; 30% chance to switch per turn if enemy afflicted with leech seed
    ld a, [wEnemySubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	ret z
	call Random
	cp 70 percent + 1
	ret c
	; fallthrough

.checkSetupAndSwitchIfWeCantKO
    ld a, [wLastPlayerMove]
    cpmove SUBSTITUTE
    jr z, .skipKOCheck
    cpmove PROTECT
    jr z, .skipKOCheck

    call DoesPlayerHaveIntactFocusSashOrSturdy
    jr c, .skipKOCheck

    call CanAIKO
    ret c
.skipKOCheck
    call IsAISetup
    ret c
    ; fallthrough
.switch
; can't switch if trapped: Mean Look / Spider Web, a trapping move or a
; trapping ability
	call IsEnemyTrapped
	ret c
	call IsEnemyStayInMon ; Smeargle etc. never switch out by choice
	ret c

    ld a, $1
    ld [wEnemyIsSwitching], a
	ret

