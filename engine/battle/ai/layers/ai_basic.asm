SubstituteImmuneEffects:
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_PARALYZE
	db EFFECT_CONFUSE
	db EFFECT_LEECH_SEED
	db EFFECT_SPEED_DOWN
	db EFFECT_SP_ATK_DOWN
	db EFFECT_SP_DEF_DOWN
	db EFFECT_EVASION_DOWN
	db EFFECT_ACCURACY_DOWN
	db EFFECT_DEFENSE_DOWN
	db EFFECT_ATTACK_DOWN
	db EFFECT_ATTACK_DOWN_2
	db EFFECT_DEFENSE_DOWN_2
	db EFFECT_SPEED_DOWN_2
	db EFFECT_SP_ATK_DOWN_2
	db EFFECT_SP_DEF_DOWN_2
	db EFFECT_ACCURACY_DOWN_2
	db EFFECT_EVASION_DOWN_2
	db EFFECT_TRANSFORM
	db EFFECT_TOXIC
	db EFFECT_BURN
	db EFFECT_SWAGGER
	db -1 ; end

AI_Basic:
; Don't do anything redundant:
;  -Using status-only moves if the player can't be statused
;  -Using moves that fail if they've already been used

	ld hl, wEnemyAIMoveScores - 1
	ld de, wEnemyMonMoves
	ld b, NUM_MOVES + 1
.checkmove
	dec b ; b is the number moves on 1st pass
	ret z ; if b is 0 return we are done

	inc hl ; increment score to next move score
	ld a, [de] ; load the move struct
	and a
	ret z ; return if no move

	inc de ; increment to next move
	call AIGetEnemyMove

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld c, a ; load move effect into c

; Dismiss moves with special effects if they are
; useless or not a good choice right now.
; For example, healing moves, weather moves, Dream Eater...

; if move locked dismiss all moves except the last one used
; this shouldn't be needed but for some reason AI enemies can switch moves when locked
	push hl
	ld hl, wEnemySubStatus5
	bit SUBSTATUS_ENCORED, [hl]
	pop hl
	jr z, .check_redundant
	ld a, [wLastEnemyMove]
	and a
	jr z, .check_redundant
	push bc
	ld b, a
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cp b
	pop bc
	jr nz, .check_redundant
	xor a
	ld [hl], a ; set priority for last used move to max - which is 0
	jr .checkmove

.check_redundant
	push hl
	push de
	push bc
	farcall AI_Redundant
	pop bc
	pop de
	pop hl
	jmp nz, .discourage ; discourage if AI_Redundant - loop back to check move

; ============================
; === Ability: Magic Bounce ===
; ============================
; never aim a status move at a Magic Bounce player mon: it bounces back
	newfarcall AI_MagicBounceBlocksMove ; engine/abilities/magic_bounce.asm
	jmp c, .discourage

; ========================
; === Ability: Overcoat ===
; ========================
; Powder moves don't affect an Overcoat player mon.
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	newfarcall IsOvercoatBlockedMove
	jr nc, .not_overcoat
	ld a, [wBattleMonSpecies]
	newfarcall IsOvercoatSpecies
	jmp c, .discourage
.not_overcoat

; Taunt
; Check enemy is taunted or holding assault vest
; and discourage 0 power moves
	ld a, [wEnemyTauntCount]
	and a
	jr nz, .discourageNonDamagingMoves
	ld a, [wEnemyMonItem]
	cp ASSAULT_VEST
	jr nz, .check_contrary

.discourageNonDamagingMoves
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jmp z, .discourage

.check_contrary
; ========================
; === Ability: Contrary ===
; ========================
; Never raise its own stats with a status move while it has Contrary: they
; would go down instead.
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	call AI_IsSelfBoostEffect
	jr nc, .not_self_boost
	ld a, [wEnemyMonSpecies]
	newfarcall IsContrarySpecies
	jmp c, .discourage
.not_self_boost
; Never use a stat-lowering status move (or Sticky Web) on a Contrary
; player mon, since it would raise the stat instead.
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_STICKY_WEB
	jr z, .stat_lowering
	cp EFFECT_ATTACK_DOWN
	jr c, .check_status_immunity
	cp EFFECT_EVASION_DOWN + 1
	jr c, .stat_lowering
	cp EFFECT_ATTACK_DOWN_2
	jr c, .check_status_immunity
	cp EFFECT_EVASION_DOWN_2 + 1
	jr nc, .check_status_immunity
.stat_lowering
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	jmp c, .discourage

.check_status_immunity
; Dismiss status-only moves if the player can't be statused.
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	push hl
	push de
	push bc
	ld hl, StatusOnlyEffects ; is the move status only
	call IsInByteArray
	pop bc
	pop de
	pop hl
	jmp nc, .check_sub ; if not skip following

; Poison and Steel types can't be poisoned, nor Fire types burned
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_POISON
	jr z, .poison
	cp EFFECT_TOXIC
	jr nz, .not_poison
.poison
	ld a, [wBattleMonType1]
	cp POISON
	jmp z, .discourage
	cp STEEL
	jmp z, .discourage
	ld a, [wBattleMonType2]
	cp POISON
	jmp z, .discourage
	cp STEEL
	jmp z, .discourage
	jr .not_paralyze
.not_poison
	cp EFFECT_BURN
	jr nz, .not_burn
	ld a, [wBattleMonType1]
	cp FIRE
	jmp z, .discourage
	ld a, [wBattleMonType2]
	cp FIRE
	jmp z, .discourage
	jr .not_paralyze
.not_burn
	cp EFFECT_PARALYZE
	jr nz, .not_paralyze
	ld a, [wBattleMonType1]
	cp ELECTRIC
	jmp z, .discourage
	ld a, [wBattleMonType2]
	cp ELECTRIC
	jmp z, .discourage

.not_paralyze
	ld a, [wBattleMonStatus]
	and a
	jmp nz, .discourage ; discourage if the player is already statused - loop back to check move

; don't use if enemy is immune to status
; =========================
; === Ability: Serenity ===
; =========================
	ld a, [wBattleMonSpecies]
	push hl
	push de
	push bc
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	jmp c, .discourage ; discourage if serenity pokemon - loop back to check move

; ===========================
; === Ability: Leaf Guard ===
; ===========================
; no status in the sun (unless we have Mold Breaker)
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	jmp c, .discourage

; don't use if enemy is hydration mon and it is raining
; since they heal status at the end of each turn
; ==========================
; === Ability: Hydration ===
; ==========================
; check if already raining
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr nz, .check_sub ; if not skip following

; it is raining
; don't use if enemy is hydration mon
	ld a, [wBattleMonSpecies]
	push hl
	push de
	push bc
	ld hl, HydrationPokemon_AI
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	jmp c, .discourage ; discourage if hydration pokemon - loop back to check move

.check_sub
; Dismiss status moves if the player has a Substitute.
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a ; check for substitute bit
	jr z, .check_levitate ; if the substitute bit is not set, then skip out of this block
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	push hl
	push de
	push bc
	ld hl, SubstituteImmuneEffects
	call IsInByteArray
	pop bc
	pop de
	pop hl
	jmp c, .discourage ; discourage if sub is up and blocks move - loop back to check move

.check_levitate
; Dismiss moves the player's ability makes it immune to
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	push hl
	push de
	push bc
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	pop bc
	pop de
	pop hl
	jmp c, .discourage

.check_power
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jmp z, .checkmove

; if we are faster and player is flying or underground
; then don't encourage attacks
	call DoesAIOutSpeedPlayer
	jr nc, .calc_damage
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jmp nz, .checkmove

.calc_damage
	ld a, 1
	ldh [hBattleTurn], a
	push hl
	push de
	push bc
	callfar EnemyAttackDamage
	callfar BattleCommand_DamageCalc
	callfar BattleCommand_Stab
	call AI_ApplyDoubleHit
; damage - HP: no borrow means damage >= HP, a KO
	ld a, [wBattleMonHP + 1]
	ld c, a
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	pop bc
	pop de
	pop hl
	jmp c, .checkmove

; don't encourage explosion as much
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_EXPLOSION
	jr z, .explode_or_heal

; At or below quarter HP, give a knockout the smaller bonus if we can heal.
	call AICheckEnemyQuarterHP
	jr c, .check_accuracy
	push bc ; b counts the move slots left in the outer loop
	ld b, EFFECT_HEAL
	call AIHasMoveEffect
	jr c, .checked_healing
	ld b, EFFECT_SLACK_OFF
	call AIHasMoveEffect
.checked_healing
	pop bc
	jr c, .explode_or_heal
; AIHasMoveEffect loaded other moves into wEnemyMoveStruct. Resume scoring
; the candidate, whose slot is immediately before the outer loop's cursor.
	dec de
	ld a, [de]
	inc de
	call AIGetEnemyMove

.check_accuracy
; encourage more accurate moves if they can kill
; (AI_EnemyMoveAccuracy: a sleeping foe, No Guard, always-hit abilities...)
	newfarcall AI_EnemyMoveAccuracy
	cp 100 percent
	jr c, .not_accurate

.accurate_move
; if the player is asleep, prefer strong moves
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .no_strong_sleep_bonus
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	cp 80
	jr c, .no_strong_sleep_bonus
	dec [hl]
	dec [hl]

.no_strong_sleep_bonus
; encouragements to KO enemy
; standard attack = 9
; inaccurate attack = 5
; explode attack = 3
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
.not_accurate
	dec [hl]
	dec [hl]
.explode_or_heal
	dec [hl]
	dec [hl]
	dec [hl]
	jmp .checkmove

.discourage
	call AIDiscourageMove
	jmp .checkmove

AI_IsSelfBoostEffect:
; Carry if move effect a only raises the user's stats. Preserves bc, de, hl.
	cp EFFECT_ATTACK_UP
	jr c, .no
	cp EFFECT_EVASION_UP + 1
	ret c
	cp EFFECT_ATTACK_UP_2
	jr c, .no
	cp EFFECT_EVASION_UP_2 + 1
	ret c
	cp EFFECT_BULK_UP
	jr z, .yes
	cp EFFECT_CALM_MIND
	jr z, .yes
	cp EFFECT_DRAGON_DANCE
	jr z, .yes
	cp EFFECT_QUIVER_DANCE
	jr z, .yes
	cp EFFECT_BARRIER
	jr z, .yes
	cp EFFECT_FURY_DRIVE
	jr z, .yes
	cp EFFECT_GROWTH
	jr z, .yes
	cp EFFECT_MYSTIC_DANCE
	jr z, .yes
.no
	and a
	ret
.yes
	scf
	ret
