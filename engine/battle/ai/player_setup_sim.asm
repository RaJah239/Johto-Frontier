; The player setting up in the 1-on-1.
; MSim_Run assumes the player's mon just attacks (or heals). A run the enemy
; wins only counts as a win when the player's mon couldn't turn it around by
; using its boosting move on its first 1 or 2 actions (MSIM_PLAYER_MAX_BOOSTS)
; and then attacking. The boosts aren't worked out with the damage formula
; (too slow): the hits are scaled by the stat stage multipliers instead.
; wMSimPlayerBoostTurns: high nibble = the boosts planned (0: the player just
; attacks), low nibble = the ones left in this run (MSim_SetupSides refills it).

DEF MSIM_PLAYER_MAX_BOOSTS EQU 2

MSim_RunVsSetup:
; MSim_Run, but no win if the player's mon could set up and win instead, or
; win by giving the enemy's mon a status with its first action (then a =
; MSIM_PLAYER_WINS, the enemy's HP are those of that run, and the player's mon
; counts as untouched: what it took on the way doesn't make it a near win).
	call MSim_PlayerStatusFind
	call MSim_PlayerSetupFind
	jr c, .setup
	ld a, [wMSimPStatusPlans]
	and a
	jmp z, MSim_Run
	call MSim_PlayerSetupSave
	call MSim_Run
	ret nc
	jr .status
.setup
	call MSim_PlayerSetupSave
	call MSim_Run
	ret nc
	call MSim_PlayerSetupBeats
	jr c, .beaten
.status
	call MSim_PlayerStatusBeats
	jr c, .beaten
	scf
	ret
.beaten
	ld a, [wBattleMonHP]
	ld [wMSimPlayerHP], a
	ld a, [wBattleMonHP + 1]
	ld [wMSimPlayerHP + 1], a
	ld a, MSIM_PLAYER_WINS
	and a
	ret

MSim_BoostVsPlayerSetup:
; (the enemy's set-up plan with stat changes hl won: MSim_RunBoost) Carry if
; it still wins when the player's mon sets up too, on its first 1 ..
; MSIM_PLAYER_MAX_BOOSTS actions. Leaves the enemy's stats raised, as
; MSim_RunBoost does.
	push hl
	call MSim_PlayerSetupFind
	pop hl
	jr c, .check
	scf
	ret
.check
	ld a, 1 << 4
.plan
	ld [wMSimPlayerBoostTurns], a
	; the enemy's stat stages from before its plan
	push hl
	ld hl, wMSimSavedBoostLevels
	ld de, wEnemyStatLevels
	ld c, MSIM_SAVED_LEVELS_LENGTH
	call MSim_FromSaveBank
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
	pop hl
	push hl
	call MSim_RunBoost
	pop hl
	jr nc, MSim_PlayerSetupWon
	call MSim_NextPlayerPlan
	jr nz, .plan
	; fallthrough

MSim_PlayerSetupLost:
	xor a
	ld [wMSimPlayerBoostTurns], a
	scf ; the enemy still wins
	ret

MSim_PlayerSetupWon:
	xor a
	ld [wMSimPlayerBoostTurns], a
	ret

MSim_NextPlayerPlan:
; a = wMSimPlayerBoostTurns for one more boost; z if there are no more.
	ld a, [wMSimPlayerBoostTurns]
	and $f0
	cp MSIM_PLAYER_MAX_BOOSTS << 4
	jr nc, .none
	add 1 << 4
	ret ; (nz)
.none
	xor a
	ret

MSim_PlayerSetupBeats:
; (after MSim_PlayerSetupSave and a run the enemy won) Carry if the player's
; mon wins (or the enemy no longer wins) when it boosts on its first N
; actions, for N = 1 .. MSIM_PLAYER_MAX_BOOSTS (MSim_PlayerSetupTurn).
	ld a, 1 << 4
.plan
	ld [wMSimPlayerBoostTurns], a
	call MSim_PlayerSetupRestore
	call MSim_Run
	jr nc, .beaten
	call MSim_NextPlayerPlan
	jr nz, .plan
	xor a
	ld [wMSimPlayerBoostTurns], a
	ret ; (no carry)
.beaten
	call MSim_PlayerSetupWon
	scf
	ret

MSim_PlayerSetupTurn:
; (MSim_PlayerActs, about to attack) Carry if the player's mon boosts instead:
; it has boosts left in this run and its hit wouldn't KO now.
	ld a, [wMSimPlayerBoostTurns]
	and $0f
	ret z
	ld hl, wMSimPlayerHit
	ld de, wMSimEnemyHP
	call MSim_WordGE
	ccf
	ret nc ; it KOs: it attacks
	call MSim_PlayerBoost
	scf
	ret

MSim_PlayerSetupFind:
; Carry and wMSimPlayerBoostPtr = the stat changes of the player's mon's
; first usable boosting move (MSim_FirstBoost), if it can set up: not
; Taunted, Encored (or Choice-locked), in a rampage, Rollout or a charging
; move, asleep past this turn, or Contrary; and the enemy's mon doesn't have
; Unaware (it ignores the boosts).
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .no
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .no
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_CHARGED
	jr nz, .no
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .no
	ld a, [wBattleMonStatus]
	and SLP_MASK
	cp 2
	jr nc, .no
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	jr c, .no
	ld a, [wEnemyMonSpecies]
	ld hl, UnawarePokemon
	ld d, BANK(UnawarePokemon)
	call MSim_IsInFarAbilityList
	jr c, .no

	ld hl, wBattleMonMoves
	ld de, wBattleMonPP
	ld a, MSIM_SIDE_PLAYER
	call MSim_FirstBoost
	ret nc
	; Belly Drum: only with more than half its HP to pay
	call MSim_IsBellyDrum
	jr nz, .got_boost
	ld de, wBattleMonHP
	ld bc, wBattleMonMaxHP
	newfarcall MSim_CanPayHalf
	ret nc
.got_boost
	ld a, l
	ld [wMSimPlayerBoostPtr], a
	ld a, h
	ld [wMSimPlayerBoostPtr + 1], a
	scf
	ret
.no
	and a
	ret

MSim_PlayerSetupSave:
; Save the start of the run (HP, recharge state, damages, per-side flags and
; the enemy's forced first move) for MSim_PlayerSetupBeats. Uses the save
; space of the enemy's set-up plans (MSim_RunBoostPlans), which never run at
; the same time.
	call MSim_SaveStart
	ld a, [wMSimT1Kind]
	ld [wMSimBoostFirstHeal], a
	ld hl, wMSimEnemyDmg
	ld de, wMSimSavedBoostDmg
	ld c, 8
	call MSim_ToSaveBank
	ld hl, wMSimFlags
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimDrainRates
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimEnemyGWDmg
	ld c, 4
	call MSim_ToSaveBank
	ld hl, wMSimEnemyHBDmg
	ld c, 4
	jmp MSim_ToSaveBank

MSim_PlayerSetupRestore:
	ld hl, wMSimSavedBoostDmg
	ld de, wMSimEnemyDmg
	ld c, 8
	call MSim_FromSaveBank
	ld de, wMSimFlags
	ld c, 1
	call MSim_FromSaveBank
	ld de, wMSimDrainRates
	ld c, 1
	call MSim_FromSaveBank
	ld de, wMSimEnemyGWDmg
	ld c, 4
	call MSim_FromSaveBank
	ld de, wMSimEnemyHBDmg
	ld c, 4
	call MSim_FromSaveBank
	call MSim_SetupSides
	ld hl, wMSimStartHP
	ld de, wMSimEnemyHP
	ld bc, 4
	call CopyBytes
	ld a, [wMSimStartRecharge]
	ld [wMSimRecharge], a
	ld a, [wMSimBoostFirstHeal]
	ld [wMSimT1Kind], a
	ret

MSim_PlayerBoost:
; The player's mon uses its boosting move (wMSimPlayerBoostPtr), paying Belly
; Drum's HP. Its stages
; are worked out from the real ones (up to +6); its hits, the enemy's hits on
; it and the turn order change by the stat stage multipliers.
	ld hl, wMSimPlayerBoostTurns
	ld a, [hl]
	and $0f
	ld b, a ; left
	ld a, [hl]
	swap a
	and $0f
	sub b
	ld c, a ; boosts used before this one
	dec [hl]
	ld hl, wMSimPlayerBoostPtr
	ld a, [hli]
	ld h, [hl]
	ld l, a

	; Belly Drum costs half its max HP (the first time: then it's maxed)
	call MSim_IsBellyDrum
	jr nz, .paid
	ld a, c
	and a
	jr nz, .paid
	push hl
	push bc
	ld de, wMSimPlayerHP
	ld bc, wBattleMonMaxHP
	newfarcall MSim_CanPayHalf
	jr nc, .paid_pop ; (it would fail: count the boost anyway)
	ld a, 1
	call MSim_PlayerMaxShare
	call MSim_SubtractPlayerHP
.paid_pop
	pop bc
	pop hl
.paid

	; its hits: Attack for a physical attacker, else Sp. Atk
	push hl
	push bc
	call MSim_PlayerHitsSpecial
	ld a, [hl] ; Attack
	ld de, wPlayerAtkLevel
	jr z, .got_offense
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; Sp. Atk
	ld de, wPlayerSAtkLevel
.got_offense
	ld b, a
	ld a, [de]
	call .Ratio
	ld hl, wMSimPlayerDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerGWDmg
	call MSim_ScaleWord
	ld hl, wMSimPlayerHBDmg
	call MSim_ScaleWord
	pop bc
	pop hl

	; the enemy's hits on it: Defense against a physical attacker, else Sp. Def
	push hl
	push bc
	inc hl
	call MSim_EnemyHitsSpecial
	ld a, [hl] ; Defense
	ld de, wPlayerDefLevel
	jr z, .got_defense
	inc hl
	inc hl
	inc hl
	ld a, [hl] ; Sp. Def
	ld de, wPlayerSDefLevel
.got_defense
	ld b, a
	ld a, [de]
	call .Ratio
	; (inverse: the higher its defense, the less it takes)
	ld a, d
	ld d, e
	ld e, a
	ld hl, wMSimEnemyDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyPrioDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyGWDmg
	call MSim_ScaleWord
	ld hl, wMSimEnemyHBDmg
	call MSim_ScaleWord
	pop bc
	pop hl

	; Speed (Trick Room turns it around: not played out)
	ld a, [wTrickRoomCount]
	and a
	ret nz
	inc hl
	inc hl
	ld a, [hl]
	and a
	ret z
	; its Speed from its real stage to the new one
	ld b, a
	inc c
	ld a, [wPlayerSpdLevel]
	ld e, a
	call .Level
	ld b, a ; new stage
	ld a, e ; real stage
	call .Multipliers
	; (wCurDamage: free scratch while a run is played out)
	push de
	newfarcall GetBattleSpeeds
	ld a, d
	ld [wCurDamage], a
	ld a, e
	ld [wCurDamage + 1], a
	pop de
	push hl ; the enemy's Speed
	ld hl, wCurDamage
	call MSim_ScaleWord
	pop bc
	; as fast as the enemy's mon or faster: it moves first now
	ld a, [wCurDamage + 1]
	sub c
	ld a, [wCurDamage]
	sbc b
	ret c
	ld hl, wMSimFlags
	res MSIM_E_FASTER_F, [hl]
	ret

.Ratio:
; a = the real stage, b = the change per boost, c = boosts used before:
; d / e = the multiplier of the new stage over the one before.
	ld e, a
	ld a, b
	and a
	jr z, .unchanged
	call .Level
	push af ; the stage before this boost
	inc c
	call .Level
	dec c
	ld b, a ; the stage after it
	pop af
	; fallthrough

.Multipliers:
; a = old stage, b = new stage: d / e = multiplier(new) / multiplier(old).
	cp b
	jr z, .unchanged
	push bc
	call .Multiplier ; d / e = multiplier(old)
	pop bc
	push de
	ld a, b
	call .Multiplier ; d / e = multiplier(new)
	pop bc ; b / c = multiplier(old)
	; (d * c) / (e * b)
	ld a, d
	call .Times ; a = a * c
	ld d, a
	ld a, e
	ld c, b
	call .Times
	ld e, a
	ret

.unchanged
	ld de, $0101
	ret

.Level:
; e = the real stage, b = the change per boost, c = boosts: a = the stage
; after them (at most MAX_STAT_LEVEL). Preserves bc, de.
	push bc
	ld a, e
	inc c
.level_loop
	dec c
	jr z, .level_done
	add b
	cp MAX_STAT_LEVEL + 1
	jr c, .level_loop
	ld a, MAX_STAT_LEVEL
.level_done
	pop bc
	ret

.Multiplier:
; a = stage: d / e = its multiplier (+n: (2 + n) / 2; -n: 2 / (2 + n)).
	cp BASE_STAT_LEVEL
	jr c, .lowered
	sub BASE_STAT_LEVEL - 2
	ld d, a
	ld e, 2
	ret
.lowered
	ld d, a
	ld a, BASE_STAT_LEVEL + 2
	sub d
	ld e, a
	ld d, 2
	ret

.Times:
; a = a * c (small numbers). Preserves bc, de.
	push bc
	ld b, a
	xor a
.times_loop
	add b
	dec c
	jr nz, .times_loop
	pop bc
	ret

; The player's status moves in the 1-on-1 (MSim_RunVsSetup): a run the enemy
; wins only counts when the player's mon couldn't turn it around by using a
; status move on its first action (it's assumed to hit): paralysis (the enemy
; is slowed to 1/4 Speed), a burn (its physical hits halved, 1/16 a turn), bad
; poison, or sleep (two turns lost).
DEF MSIM_PSTATUS_PAR_F EQU 0
DEF MSIM_PSTATUS_BRN_F EQU 1
DEF MSIM_PSTATUS_TOX_F EQU 2
DEF MSIM_PSTATUS_SLP_F EQU 3
DEF MSIM_PLAYER_SLEEP_TURNS EQU 3 ; the sleep counter: two lost turns (it sleeps 1-3)

MSim_PlayerStatusFind:
; wMSimPStatusPlans = the statuses (MSIM_PSTATUS_*) the player's mon can give
; the enemy's mon with a status move it has PP for: not Taunted or locked into
; a move; the enemy's mon has no status, Substitute, Safeguard, Ultimate,
; Magic Bounce (without Mold Breaker), Serenity or Leaf Guard in the sun; the
; move's type affects it; not Electric types for paralysis, Fire for a burn,
; Poison / Steel or Immunity for bad poison. Its Substitute and Safeguard
; don't stop Infiltrator; powder moves need no Grass type or Overcoat.
	xor a
	ld [wMSimPStatusPlans], a
	ld a, [wEnemyMonSpecies]
	call IsUltimateSpecies
	ret c
	ld a, [wPlayerTauntCount]
	and a
	ret nz
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret nz
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_RAMPAGE | 1 << SUBSTATUS_CHARGED
	ret nz
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	ret nz
	ld a, [wEnemyMonStatus]
	and a
	ret nz
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .barrier
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	jr z, .no_barrier
.barrier
	ldh a, [hBattleTurn]
	ld b, a
	xor a ; (the player's mon)
	ldh [hBattleTurn], a
	newfarcall InfiltratorBypass
	ld a, b
	ldh [hBattleTurn], a
	ret nc
.no_barrier
	ld a, [wEnemyMonSpecies]
	ld hl, MagicBouncePokemon
	ld d, BANK(MagicBouncePokemon)
	call MSim_IsInFarAbilityList
	jr nc, .no_bounce
	ld a, [wBattleMonSpecies]
	ld hl, MoldBreakerPokemon
	ld d, BANK(MoldBreakerPokemon)
	call MSim_IsInFarAbilityList
	ret nc
.no_bounce
	ldh a, [hBattleTurn]
	push af
	ld a, 1 ; (the enemy's mon)
	ldh [hBattleTurn], a
	newfarcall UserHasSerenity
	jr c, .done
	newfarcall UserHasLeafGuardInSun
	jr c, .done
	ld c, 0
.loop
	ld hl, wBattleMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .done
	ld b, a
	ld hl, wBattleMonPP
	push bc
	ld b, 0
	add hl, bc
	pop bc
	ld a, [hl]
	and PP_MASK
	jr z, .next
	ld a, [wDisabledMove]
	cp b
	jr z, .next
	push bc
	ld a, b
	ld de, wPlayerMoveStruct
	call MSim_LoadMove
	pop bc
	call .Kind
	jr z, .next
	ld d, a
	call .Powder
	jr c, .next
	ld a, d
	; sleep moves work whatever their type
	cp 1 << MSIM_PSTATUS_SLP_F
	jr z, .works
	; the move's type has to affect it, its ability too
	push bc
	push af
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsEnemyImmuneByAbility
	jr c, .immune
	xor a
	ldh [hBattleTurn], a
	callfar BattleCheckTypeMatchup
	ld a, 1
	ldh [hBattleTurn], a
	pop bc ; b = the kind's bit
	ld a, [wTypeMatchup]
	and a
	ld a, b
	pop bc
	jr z, .next
.works
	ld hl, wMSimPStatusPlans
	or [hl]
	ld [hl], a
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
.done
	pop af
	ldh [hBattleTurn], a
	ret

.immune
	pop af
	pop bc
	jr .next

.Powder:
; Carry if (wPlayerMoveStruct) is a powder move that a Grass type (not Spore)
; or Overcoat stops. Preserves bc, de.
	ld a, [wPlayerMoveStruct + MOVE_ANIM]
	newfarcall IsOvercoatBlockedMove
	ret nc
	cpmove SPORE
	jr z, .not_grass
	ld a, GRASS
	call .HasType
	scf
	ret z
.not_grass
	ld a, [wEnemyMonSpecies]
	newfarcall IsOvercoatSpecies
	ret

.Kind:
; (wPlayerMoveStruct) a = its MSIM_PSTATUS_* bit, or z. Preserves bc.
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_PARALYZE
	jr z, .par
	cp EFFECT_BURN
	jr z, .brn
	cp EFFECT_TOXIC
	jr z, .tox
	cp EFFECT_SLEEP
	jr z, .slp
.none
	xor a
	ret
.par
	ld a, ELECTRIC
	call .HasType
	jr z, .none
	ld a, 1 << MSIM_PSTATUS_PAR_F
	and a
	ret
.brn
	ld a, FIRE
	call .HasType
	jr z, .none
	ld a, 1 << MSIM_PSTATUS_BRN_F
	and a
	ret
.tox
	ld a, POISON
	call .HasType
	jr z, .none
	ld a, STEEL
	call .HasType
	jr z, .none
	newfarcall UserHasImmunity ; (hBattleTurn = 1)
	jr c, .none
	ld a, 1 << MSIM_PSTATUS_TOX_F
	and a
	ret
.slp
	ld a, 1 << MSIM_PSTATUS_SLP_F
	and a
	ret

.HasType:
; z if the enemy's mon has type a
	ld hl, wEnemyMonType1
	cp [hl]
	ret z
	inc hl
	cp [hl]
	ret

MSim_PlayerStatusBeats:
; (after MSim_PlayerSetupSave and a run the enemy won) Carry if the player's
; mon wins (or the enemy no longer wins) when it uses one of its status moves
; (wMSimPStatusPlans) on its first action.
	ld b, 1
.plan
	ld a, [wMSimPStatusPlans]
	and b
	jr z, .next
	push bc
	call MSim_PlayerSetupRestore
	pop bc
	ld a, b
	ld [wMSimPStatusThis], a
	push bc
	call MSim_Run
	pop bc
	jr nc, .beaten
.next
	sla b
	ld a, b
	cp 1 << (MSIM_PSTATUS_SLP_F + 1)
	jr nz, .plan
	xor a
	ld [wMSimPStatusThis], a
	ret ; (no carry)
.beaten
	xor a
	ld [wMSimPStatusThis], a
	scf
	ret

MSim_PlayerStatusTurn:
; (MSim_PlayerActs, about to attack) Carry if the player's mon uses its
; status move (wMSimPStatusThis) instead: once, and not when its hit would KO
; now. Its effect on the enemy's mon lasts for the rest of the run.
	ld a, [wMSimPStatusThis]
	and a
	ret z
	ld hl, wMSimPlayerHit
	ld de, wMSimEnemyHP
	call MSim_WordGE
	ccf
	ret nc ; it KOs: it attacks
	ld a, [wMSimPStatusThis]
	ld b, a
	xor a
	ld [wMSimPStatusThis], a
	bit MSIM_PSTATUS_SLP_F, b
	jr z, .not_sleep
	ld a, MSIM_PLAYER_SLEEP_TURNS
	ld [wMSimEnemySleep], a
	scf
	ret
.not_sleep
	bit MSIM_PSTATUS_PAR_F, b
	jr z, .orb_like
	call .Paralyze
	ld b, 1 << MSIM_E_TOXIC_ORB_F ; (Guts only: no burn)
	jr .hits
.orb_like
	; a burn / bad poison works as an Orb's does (MSim_TurnEndOrbs)
	ld a, 1 << MSIM_E_FLAME_ORB_F | 1 << MSIM_E_ORB_ON_F
	bit MSIM_PSTATUS_BRN_F, b
	ld b, 1 << MSIM_E_FLAME_ORB_F
	jr nz, .got_orb
	xor a
	ld [wMSimEnemyToxic], a
	ld a, 1 << MSIM_E_TOXIC_ORB_F | 1 << MSIM_E_ORB_ON_F
	ld b, 1 << MSIM_E_TOXIC_ORB_F
.got_orb
	ld hl, wMSimFlags7
	or [hl]
	ld [hl], a
.hits
	ld c, 0 ; (the enemy)
	call MSim_TurnEndOrbs.hits
	scf
	ret

.Paralyze:
; Its Speed drops to 1/4: it's slower unless that's still above the player's
; mon's (not under Trick Room, where being slower is better) or it has
; Resilience.
	ld a, [wEnemyMonSpecies]
	ld hl, ResiliencePokemon
	ld d, BANK(ResiliencePokemon)
	call MSim_IsInFarAbilityList
	ret c
	ld a, [wTrickRoomCount]
	and a
	ret nz
	ld a, [wMSimFieldTurns]
	and MSIM_FIELD_TR_MASK
	ret nz
	newfarcall GetBattleSpeeds
	srl h
	rr l
	srl h
	rr l
	; 1/4 > the player's Speed: still faster
	ld a, e
	sub l
	ld a, d
	sbc h
	ret c
	ld hl, wMSimFlags
	res MSIM_E_FASTER_F, [hl]
	ret
