; Status moves the 1-on-1 (engine/battle/ai/matchup.asm) plays out from here:
; MSim_EvalSlotFree's 2nd pass calls MSim_SimMoveExtra.

DEF MSIM_TAUNT_TURNS   EQU 3 ; Taunt lands before the player moves: its next 3 actions
DEF MSIM_ENCORE_TURNS  EQU 3 ; the shortest Encore (3-6 turns)
DEF MSIM_DISABLE_TURNS EQU 2 ; Disable lasts 1-7 of the player's turns: 2 or more 6 times in 7 (a safe estimate)

MSim_SimMoveExtra::
; (newfarcall, MSim_EvalSlotFree's 2nd pass) c = the effect of the enemy's
; status move (wEnemyMoveStruct). nz if it's played out here, with carry if
; it wins (the run's HP stay, for MSim_EvalKey); z if it isn't.
	ld a, c
	cp EFFECT_TAUNT
	jr z, MSim_TauntWins
	cp EFFECT_ENCORE
	jr z, MSim_EncoreWins
	cp EFFECT_DISABLE
	jr z, MSim_DisableWins
	cp EFFECT_PROTECT
	jmp z, MSim_ProtectWins
	cp EFFECT_KINGS_SHIELD
	jmp z, MSim_ProtectWins
	cp EFFECT_TRICK
	jmp z, MSim_TrickWins
MSim_NotPlayedOut:
	xor a
	ret

MSim_TauntWins:
; The player's mon can't use status moves (set-up, heal, status) for its next
; MSIM_TAUNT_TURNS actions: not when Taunted already, or Oblivious.
	ld a, [wPlayerTauntCount]
	and a
	jr nz, MSim_NotPlayedOut
	ld a, [wBattleMonSpecies]
	newfarcall IsObliviousSpecies
	jr c, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	ld a, MSIM_TAUNT_TURNS
	ld [wPlayerTauntCount], a
	ld b, MSIM_TAUNT_TURNS
	call MSim_HandicapRun
	push af
	xor a
	ld [wPlayerTauntCount], a
	jr MSim_HandicapDone

MSim_EncoreWins:
; The player's mon is locked into its last move for MSIM_ENCORE_TURNS turns:
; an attack (a weak one against this mon), or a status move that does
; nothing to the 1-on-1.
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, MSim_NotPlayedOut ; (Encored or Choice-locked already)
	ld a, [wLastPlayerMove]
	call MSim_PlayerMoveSlot
	jr nc, MSim_NotPlayedOut
	push bc
	call MSim_EncoreMoveOK
	pop bc
	jr nc, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	ld a, [wCurMoveNum]
	push af
	ld a, c
	ld [wCurMoveNum], a
	ld hl, wPlayerSubStatus5
	set SUBSTATUS_ENCORED, [hl]
	ld b, MSIM_ENCORE_TURNS
	call MSim_HandicapRun
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	pop bc
	push af
	ld a, b
	ld [wCurMoveNum], a
	jr MSim_HandicapDone

MSim_DisableWins:
; The player's last move can't be used for MSIM_DISABLE_TURNS turns.
	ld a, [wPlayerDisableCount]
	and a
	jr nz, MSim_NotPlayedOut
	ld a, [wLastPlayerCounterMove]
	cpmove STRUGGLE
	jr z, MSim_NotPlayedOut
	call MSim_PlayerMoveSlot
	jr nc, MSim_NotPlayedOut
	call MSim_HandicapLands
	jr nc, MSim_NotPlayedOut
	; its PP to 0 (the sim skips moves without PP)
	ld hl, wBattleMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	push af
	push hl
	ld [hl], 0
	ld b, MSIM_DISABLE_TURNS
	call MSim_HandicapRun
	pop hl
	pop bc
	ld [hl], b
	push af
	; fallthrough

MSim_HandicapDone:
; (af pushed: the run's result) The player's mon's hits as they are again.
; nz, with carry if it won.
	newfarcall MSim_ComputeHits
	pop af
	ld a, 1
	jr c, .won
	and a
	ret
.won
	and a
	scf
	ret

MSim_HandicapLands:
; Carry if a move that handicaps the player's mon lands before it acts: the
; enemy's mon moves first, and no Magic Bounce.
	ld a, [wMSimFlags]
	and 1 << MSIM_E_FASTER_F
	ret z
	newfarcall AI_MagicBounceBlocksMove
	ccf
	ret

MSim_HandicapRun:
; The enemy's mon spends its first turn on the move, then the fight plays out
; with the player's mon handicapped. Carry if it wins within b turns.
	push bc
	newfarcall MSim_ComputeDamages
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Effect], a
	newfarcall MSim_RunVsSetup
	pop bc
	ret nc
	ld a, MSIM_MAX_TURNS + 1
	ld hl, wMSimTurns
	sub [hl] ; the turn it won on
	dec a
	cp b ; carry if within b turns
	ret

MSim_ProtectWins:
; Protect / King's Shield (priority +4): the player's hit this turn does
; nothing, the turn's end goes by (poison, Leech Seed, weather, Speed
; Boost...), then the fight plays out. Not twice in a row (it would fail).
; King's Shield also raises its Defense and Sp. Def by 2 (below +2 Sp. Def).
	ld a, [wEnemyProtectCount]
	and a
	jmp nz, MSim_NotPlayedOut
	ld a, c
	cp EFFECT_KINGS_SHIELD
	jr nz, .run
	ld a, [wEnemySDefLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .run
	ld hl, wEnemyDefLevel
	call .raise2
	ld hl, wEnemySDefLevel
	call .raise2
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats
.run
	newfarcall MSim_ComputeDamages
	ld a, MSIM_T1_STATUS | 1 << MSIM_T1_PRIO_F
	ld [wMSimT1Kind], a
	ld a, MSIM_FIELD_PROTECT
	ld [wMSimT1Effect], a
	newfarcall MSim_RunVsSetup
	push af
	; (its stages and stats as before)
	newfarcall MSim_RestoreEnemyLevels
	jr MSim_HandicapDone

.raise2
	ld a, [hl]
	add 2
	cp MAX_STAT_LEVEL + 1
	jr c, .raised
	ld a, MAX_STAT_LEVEL
.raised
	ld [hl], a
	ret

MSim_TrickWins:
; Trick swaps the two mons' items (not through a Substitute or Sticky Hold,
; and not when neither holds one), then the fight plays out with them: a
; Toxic / Flame Orb on the player's mon, a Choice Scarf's Speed, and so on.
; A Choice item locks the player's mon into its attack: it can't heal, set up
; or use a status move any more (played out as a Taunt that lasts).
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jmp nz, MSim_NotPlayedOut
	ld a, [wBattleMonItem]
	ld hl, wEnemyMonItem
	or [hl]
	jmp z, MSim_NotPlayedOut
	ld a, [wBattleMonSpecies]
	newfarcall IsStickyHoldSpecies
	jmp c, MSim_NotPlayedOut
	call MSim_HandicapLands
	jmp nc, MSim_NotPlayedOut
	; swap
	ld a, [wBattleMonItem]
	ld b, a
	ld a, [wEnemyMonItem]
	ld [wBattleMonItem], a
	ld a, b
	ld [wEnemyMonItem], a
	ld a, [wPlayerTauntCount]
	push af
	ld a, [wBattleMonItem]
	newfarcall MSim_HoldsChoiceItem
	jr nc, .no_lock
	ld a, $ff
	ld [wPlayerTauntCount], a
.no_lock
	ld b, MSIM_MAX_TURNS
	call MSim_HandicapRun
	pop bc
	push af
	ld a, b
	ld [wPlayerTauntCount], a
	; swap back
	ld a, [wBattleMonItem]
	ld b, a
	ld a, [wEnemyMonItem]
	ld [wBattleMonItem], a
	ld a, b
	ld [wEnemyMonItem], a
	jmp MSim_HandicapDone

MSim_ApplyProtect::
; (MSim_ApplyT1Field, with farjp) Its Protect goes up before the player's mon
; acts: the player's hit this turn does nothing (no contact, Knock Off or
; recharge either). a = 0.
	xor a
	ld [wMSimPlayerHit], a
	ld [wMSimPlayerHit + 1], a
	ld [wMSimHitContact + MSIM_HC_P], a
	ld hl, wMSimKnock
	res MSIM_K_P_THIS, [hl]
	ld hl, wMSimRecharge
	res MSIM_P_RECHARGE_THIS_F, [hl]
	ret

MSim_ExplosionShare::
; (newfarcall, MSim_EvalSlotFree's 1st pass) Explosion (wEnemyMoveStruct): its
; mon faints, so it never wins. a = what it's worth as a losing move: 255 (a
; KO as it goes down, like Destiny Bond) when it knocks the player's mon out
; before that mon knocks it out, else the share of the player's max HP it
; takes off (0 if it goes down first). Not with its last mon, nor through a
; Substitute.
	farcall FindAliveEnemyMons
	jr c, .zero
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .zero
	; its damage (lowest roll; the Defense halving is in the damage formula)
	farcall AIDamageCalc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	jr c, .zero
	newfarcall MSim_LowestRoll
	; the player's hit first (it's faster, or uses priority)?
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Effect], a
	newfarcall MSim_ChooseActions
	xor a
	ld [wMSimT1Kind], a
	ld a, [wMSimFlags]
	bit MSIM_P_PRIO_THIS_F, a
	jr nz, .player_first
	bit MSIM_E_FASTER_F, a
	jr nz, .explode
.player_first
	ld a, [wMSimPlayerHit]
	ld b, a
	ld a, [wMSimPlayerHit + 1]
	ld c, a
	newfarcall MSim_EnemyEndures
	ld hl, wMSimEnemyHP
	call .bc_ge
	jr c, .zero ; it goes down first
.explode
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	or b
	jr z, .zero
	newfarcall MSim_PlayerEndures
	ld hl, wMSimPlayerHP
	call .bc_ge
	ld a, 255
	ret c ; a KO
	ld a, [wBattleMonMaxHP]
	ld d, a
	ld a, [wBattleMonMaxHP + 1]
	ld e, a
	newfarcall MSim_ShareOf
	ret
.bc_ge
; carry if bc >= the big-endian word at hl
	ld a, c
	inc hl
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	ccf
	ret
.zero
	xor a
	ret

MSim_PlayerMoveSlot:
; a = a move: carry and c = its slot in the player's mon's moves, if it's
; there with PP left.
	and a
	ret z
	ld b, a
	ld hl, wBattleMonMoves
	ld c, 0
.loop
	ld a, [hli]
	cp b
	jr z, .found
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .loop
	and a
	ret
.found
	ld hl, wBattleMonPP
	ld b, 0
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret z
	scf
	ret

MSim_EncoreMoveOK:
; c = slot: carry if the player's mon can be locked into that move in the
; sim: an attack (not Counter, Mirror Coat, U-turn / Volt Switch or
; Explosion), or a status move that changes nothing in the 1-on-1 (hazards,
; Safeguard...; a status move only when the enemy's mon has a status
; already).
	ld hl, wBattleMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	cpmove ENCORE
	jr z, .no
	call GetMoveDataEntry
	push hl
	ld bc, MOVE_EFFECT
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	ld e, a
	pop hl
	ld bc, MOVE_POWER
	add hl, bc
	ld a, BANK(Moves)
	call GetFarByte
	and a
	ld a, e
	jr z, .status
	ld hl, .BadAttacks
	call IsInByteArray
	ccf
	ret
.status
	ld hl, .HarmlessStatus
	push af
	call IsInByteArray
	pop de ; d = effect
	ret c
	ld a, [wEnemyMonStatus]
	and a
	jr z, .no
	ld a, d
	ld hl, .Statuses
	jmp IsInByteArray
.no
	and a
	ret

.BadAttacks:
	db EFFECT_COUNTER
	db EFFECT_MIRROR_COAT
	db EFFECT_HIT_AND_SWITCH
	db EFFECT_EXPLOSION
	db -1

.HarmlessStatus:
	db EFFECT_SPIKES
	db EFFECT_TOXIC_SPIKES
	db EFFECT_STEALTH_ROCK
	db EFFECT_STICKY_WEB
	db EFFECT_SAFEGUARD
	db EFFECT_MIST
	db EFFECT_FOCUS_ENERGY
	db EFFECT_SPLASH
	db EFFECT_FORESIGHT
	db EFFECT_MEAN_LOOK
	db EFFECT_HEAL_BELL
	db EFFECT_TAUNT
	db EFFECT_SPITE
	db EFFECT_DEFOG
	db -1

.Statuses:
; (they fail on a mon that has a status)
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_TOXIC
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db -1

AI_PursuitSwitch::
; (AIChooseMove, after AI_HazardRemoval) The player will likely switch out
; (AI_PlayerLikelySwitches) and has a healthy mon to switch to: Pursuit hits
; the leaving mon first at double power. If that knocks it out (lowest roll;
; no Sturdy or Focus Sash at full HP), Pursuit gets score 1 and the winners
; +1.
	farcall AI_PlayerLikelySwitches
	ret nc
	newfarcall AI_PlayerHealthyOthers
	and a
	ret z
	; its Pursuit slot (usable: a score below 80)
	ld hl, wEnemyMonMoves
	ld de, wEnemyAIMoveScores
	ld b, NUM_MOVES
.find
	ld a, [hli]
	cpmove PURSUIT
	jr z, .found
	inc de
	dec b
	jr nz, .find
	ret
.found
	ld a, [de]
	cp 80
	ret nc
	push de
	ldmove PURSUIT
	ld de, wEnemyMoveStruct
	newfarcall MSim_LoadMove
	ld hl, wEnemyMoveStruct + MOVE_POWER
	sla [hl]
	jr nc, .doubled
	ld [hl], 255
.doubled
	farcall AIDamageCalc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	jr c, .no
	newfarcall MSim_LowestRoll
	; a KO?
	ld a, [wCurDamage + 1]
	ld hl, wBattleMonHP + 1
	sub [hl]
	dec hl
	ld a, [wCurDamage]
	sbc [hl]
	jr c, .no
	farcall DoesPlayerHaveIntactFocusSashOrSturdy
	jr c, .no
	; winners +1, Pursuit 1
	ld hl, wEnemyAIMoveScores
	ld b, NUM_MOVES
.bump
	ld a, [hl]
	dec a
	jr nz, .next
	inc [hl]
.next
	inc hl
	dec b
	jr nz, .bump
	pop hl
	ld [hl], 1
	ret
.no
	pop de
	ret

DEF AI_LASTING_PER_MON EQU 255 / 8 ; a hazard's worth per player's mon still to come in

AI_LastingValue::
; (AIChooseMove, after AI_HazardRemoval) No move wins, and its best losing
; attack doesn't KO as it goes down: a move that lasts past this fight may be
; worth more than that attack's damage (wMSimBestDealt, a share of the
; player's max HP). Each is worth, in the same units:
; - Spikes, Stealth Rock, Toxic Spikes (not up yet): 1/8 per healthy player's
;   mon still to come in; Sticky Web 1/16 (not against Magic Bounce)
; - Reflect / Light Screen (not up, the kind the player hits with): 1/8 per
;   other mon of its own left (at most 2: the screen's 5 turns)
; - Rain Dance / Sunny Day / Sandstorm / Snow (not up yet): 1/8 per other mon
;   of its own left that the weather helps (Swift Swim, Rain Dish...)
; - Toxic, Thunder Wave, sleep (when it lands: MSim_T1Inflict): 1/8 per other
;   mon of its own left to fight the player's (at most 2); Will-O-Wisp the
;   same against a physical attacker (half against a special one), Poison
;   half; times its hit chance
; - Trick Room (not up): 1/8 per other mon of its own left that is slower
;   than the player's mon (at most 2)
; - Icy Wind and other Speed-lowering attacks (the player's mon isn't at -6
;   and isn't likely to switch out; no Trick Room): 1/8 per other mon of its
;   own left that the drop lets outspeed it (at most 2), plus its damage
; The move worth the most, if that's more, gets ahead of the others by
; AI_SACK_BONUS.
	ld a, [wMSimMoveWinsVs]
	and a
	ret nz
	ld a, [wEnemyTauntCount]
	and a
	ret nz
	ld a, [wMSimBestDealt]
	inc a
	ret z
	; e = the best worth so far, d = its slot + 1
	ld de, 0
	ld c, 0
.loop
	push de
	call .Worth
	pop de
	jr nc, .next
	cp e
	jr c, .next
	jr z, .next
	ld e, a
	ld d, c
	inc d
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ld a, d
	and a
	ret z
	ld a, [wMSimBestDealt]
	cp e
	ret nc
	; e = its slot's bit
	ld e, 1
.bit
	dec d
	jr z, .got_bit
	sla e
	jr .bit
.got_bit
	ld b, AI_SACK_BONUS
	farjp AI_DemoteOtherMoves ; engine/battle/ai/last_turn.asm

.Worth:
; c = slot: carry and a = its move's worth (above), if it has one. Preserves
; c.
	ld b, 0
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	ret z
	ld hl, wEnemyMonMoves
	add hl, bc
	ld a, [hl]
	and a
	ret z
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	ret z
	ld a, b
	newfarcall MoveData_GetEffect
	ld hl, .Hazards
.hazard_loop
	ld b, a
	ld a, [hli]
	cp -1
	jr z, .not_hazard
	cp b
	ld a, b
	jr z, .hazard
	inc hl
	jr .hazard_loop
.hazard
	ld b, [hl] ; its SCREENS_* bit
	ld a, [wPlayerScreens]
	and b
	ret nz
	push bc
	newfarcall AI_PlayerHasMagicBounce
	pop bc
	jr c, .none
	push bc
	newfarcall AI_PlayerHazardVictims ; (not Ultimate mons)
	pop bc
	ld d, AI_LASTING_PER_MON
	bit SCREENS_STICKY_WEB, b
	jr z, .times
	ld d, AI_LASTING_PER_MON / 2
	jr .times

.not_hazard
	call .Status
	ret c
	ld a, b
	cp EFFECT_REFLECT
	jr z, .reflect
	cp EFFECT_LIGHT_SCREEN
	jr z, .light_screen
	ld hl, .Weathers
.weather_loop
	ld a, [hli]
	cp -1
	jr z, .none
	cp b
	jr z, .weather
	inc hl
	inc hl
	inc hl
	jr .weather_loop

.reflect
	ld b, 1 << SCREENS_REFLECT
	ld e, 0 ; physical
	jr .screen
.light_screen
	ld b, 1 << SCREENS_LIGHT_SCREEN
	ld e, 1
.screen
	ld a, [wEnemyScreens]
	and b
	jr nz, .none
	newfarcall MSim_PlayerHitsSpecial
	cp e
	jr nz, .none
	newfarcall AI_EnemyAliveOthers
	cp 3
	jr c, .got_mons
	ld a, 2
.got_mons
	ld d, AI_LASTING_PER_MON
	jr .times

.weather
	; hl = its weather, then the helped list
	ld a, [hli]
	ld b, a
	ld a, [wBattleWeather]
	cp b
	jr z, .none
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call .Helped
	ld d, AI_LASTING_PER_MON
	; fallthrough

.times
; a = mons, d = the worth of each: carry, a = a * d (at most 254)
	ld e, a
	and a
	jr z, .none
	xor a
.add
	add d
	jr c, .max
	dec e
	jr nz, .add
	cp 255
	jr c, .done
.max
	ld a, 254
.done
	and a
	scf
	ret
.none
	and a
	ret

.trick_room
	ld a, [wTrickRoomCount]
	and a
	jr nz, .none
	push bc
	newfarcall GetBattleSpeeds
	ld bc, 0
	call .Mates
	pop bc
	jr .got_mons

.speed_down
	ld a, [wTrickRoomCount]
	and a
	jr nz, .none
	ld a, SPEED
	newfarcall AI_StatDropFails ; engine/battle/ai/immune_moves.asm
	jr c, .none
	farcall AI_PlayerLikelySwitches
	jr c, .none
	push bc
	; mons faster than 2/3 of its Speed (-1), not faster than it now
	newfarcall GetBattleSpeeds
	push de
	sla e
	rl d
	ld a, d
	ldh [hDividend + 0], a
	ld a, e
	ldh [hDividend + 1], a
	ld a, 3
	ldh [hDivisor], a
	ld b, 2
	call Divide
	pop de
	inc de
	ldh a, [hQuotient + 2]
	ld b, a
	ldh a, [hQuotient + 3]
	ld c, a
	call .Mates
	pop bc
	ld d, AI_LASTING_PER_MON
	call .times
	ret nc
	push af
	call .Dealt
	ld e, a
	pop af
	add e
	jr nc, .speed_worth
	ld a, 254
.speed_worth
	scf
	ret

.Status:
; b = effect, c = slot: carry and a = a status move's worth (above), or Trick
; Room's or a Speed-lowering attack's. Preserves bc.
	ld a, b
	cp EFFECT_TRICK_ROOM
	jr z, .trick_room
	cp EFFECT_SPEED_DOWN_HIT
	jr z, .speed_down
	cp EFFECT_TOXIC
	jr z, .status
	cp EFFECT_BURN
	jr z, .status
	cp EFFECT_PARALYZE
	jr z, .status
	cp EFFECT_SLEEP
	jr z, .status
	cp EFFECT_POISON
	jr z, .status
	and a
	ret
.status
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	newfarcall MSim_LoadMove
	pop bc
	push bc
	ld c, b
	newfarcall MSim_T1Inflict
	pop bc
	jr z, .status_none
	ld d, AI_LASTING_PER_MON
	ld e, a
	and 1 << MSIM_INF_PSN_F
	jr nz, .status_half
	bit MSIM_INF_BRN_F, e
	jr z, .status_mons
	push bc
	push de
	newfarcall MSim_PlayerHitsSpecial
	pop de
	pop bc
	and a
	jr nz, .status_half
	; (a burn doesn't weaken Resilience's hits)
	ld a, [wBattleMonSpecies]
	newfarcall DoesPokemonHaveResilience
	jr nc, .status_mons
.status_half
	srl d
.status_mons
	push bc
	push de
	newfarcall AI_EnemyAliveOthers
	pop de
	pop bc
	cp 3
	jr c, .status_got
	ld a, 2
.status_got
	call .times
	ret nc
	; times its hit chance (a * chance / 256)
	push bc
	ld e, a
	newfarcall AI_EnemyMoveAccuracy
	inc a
	jr z, .status_sure
	ld d, a
	ld hl, 0
	ld b, 8
.status_mul
	add hl, hl
	sla d
	jr nc, .status_no_add
	ld a, l
	add e
	ld l, a
	jr nc, .status_no_add
	inc h
.status_no_add
	dec b
	jr nz, .status_mul
	ld e, h
.status_sure
	ld a, e
	pop bc
	and a
	ret z
	scf
	ret
.status_none
	and a
	ret

.Mates:
; bc = above, de = below: a = how many of the enemy's other mons with HP left
; have a Speed stat above bc and below de (at most 2). Preserves bc, de.
	xor a
	ldh [hMathBuffer], a
	ld a, [wOTPartyCount]
.mates_loop
	and a
	jr z, .mates_done
	dec a
	ldh [hMathBuffer + 1], a
	ld hl, wCurOTMon
	cp [hl]
	jr z, .mates_next
	ld hl, wOTPartyMon1HP
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [hli]
	or [hl]
	ld bc, MON_SPD - MON_HP - 1
	add hl, bc
	pop bc
	jr z, .mates_next
	inc hl
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	jr nc, .mates_next
	inc hl
	ld a, [hld]
	sub e
	ld a, [hl]
	sbc d
	jr nc, .mates_next
	ld hl, hMathBuffer
	inc [hl]
.mates_next
	ldh a, [hMathBuffer + 1]
	jr .mates_loop
.mates_done
	ldh a, [hMathBuffer]
	cp 3
	ret c
	ld a, 2
	ret

.Dealt:
; c = slot (a damaging move): a = its damage (lowest roll) as a share of the
; player's max HP. Preserves c.
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	newfarcall MSim_LoadMove
	farcall AIDamageCalc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	jr c, .dealt_none
	newfarcall MSim_LowestRoll
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	ld hl, wBattleMonMaxHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, c
	sub e
	ld a, b
	sbc d
	jr c, .dealt_share
	ld a, 255
	pop bc
	ret
.dealt_share
	newfarcall MSim_ShareOf
	pop bc
	ret
.dealt_none
	xor a
	pop bc
	ret

.Helped:
; hl = a list of far ability lists (bank, address; ends with -1): a = how
; many of the enemy's other mons with HP left are in one of them (at most 2).
	push bc
	ld b, 0
	ld c, 0
.mon_loop
	ld a, [wOTPartyCount]
	cp c
	jr z, .mons_done
	ld a, [wCurOTMon]
	cp c
	jr z, .mon_next
	push hl
	push bc
	ld a, c
	ld hl, wOTPartyMon1HP
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [hli]
	or [hl]
	pop bc
	pop hl
	jr z, .mon_next
	push hl
	push bc
	ld b, 0
	ld hl, wOTPartySpecies
	add hl, bc
	ld e, [hl]
	pop bc
	pop hl
	push hl
.list_loop
	ld a, [hli]
	cp -1
	jr z, .not_helped
	ld d, a
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	ld a, e
	push de
	call IsInFarSpeciesList
	pop de
	pop hl
	inc hl
	jr nc, .list_loop
	inc b
.not_helped
	pop hl
.mon_next
	inc c
	jr .mon_loop
.mons_done
	ld a, b
	cp 3
	jr c, .helped_done
	ld a, 2
.helped_done
	pop bc
	ret

.Hazards:
	db EFFECT_SPIKES,       1 << SCREENS_SPIKES
	db EFFECT_STEALTH_ROCK, 1 << SCREENS_STEALTH_ROCK
	db EFFECT_TOXIC_SPIKES, 1 << SCREENS_TOXIC_SPIKES
	db EFFECT_STICKY_WEB,   1 << SCREENS_STICKY_WEB
	db -1

.Weathers:
	db EFFECT_RAIN_DANCE
	db WEATHER_RAIN
	dw .RainLists
	db EFFECT_SUNNY_DAY
	db WEATHER_SUN
	dw .SunLists
	db EFFECT_SANDSTORM
	db WEATHER_SANDSTORM
	dw .SandLists
	db EFFECT_SNOW
	db WEATHER_SNOW
	dw .SnowLists
	db -1

.RainLists:
	dba SwiftSwimPokemon_AI
	dba RainDishPokemon_AI
	dba HydrationPokemon_AI
	db -1
.SunLists:
	dba ChlorophyllPokemon_AI
	dba SolarPowerPokemon_AI
	dba PhotosynthesisPokemon_AI
	db -1
.SandLists:
	dba SandRushPokemon_AI
	dba SandBodyPokemon_AI
	db -1
.SnowLists:
	dba SlushRushPokemon_AI
	dba IceBodyPokemon_AI
	db -1

MSim_StatDropValue::
; (newfarcall, MSim_TeamValue) The candidate's entry ability lowered the
; player's mon's stat as it came in (Intimidate: Attack, Infernal Howl: Sp.
; Atk, the one it attacks with; Stifling Aura and Menace: Speed): +1/16, since the drop
; stays for the next mons it faces, and the candidate can switch out and come
; back to do it again. a = the worth (0 if none).
	ld a, [wMSimEntryPlayerStats]
	and 1
	ret z
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	jr c, .none
	newfarcall MSim_PlayerHitsSpecial
	ld c, a ; 1: special
	ld hl, .Lists
.loop
	ld a, [hli]
	cp -1
	jr z, .none
	ld b, a ; 0: physical, 1: special, 2: either
	ld a, [hli]
	ld d, a
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	ld a, [wEnemyMonSpecies]
	push bc
	call IsInFarSpeciesList
	pop bc
	pop hl
	inc hl
	jr nc, .loop
	ld a, b
	cp 2
	jr z, .worth
	cp c
	jr nz, .none
.worth
	ld a, 255 / 16
	ret
.none
	xor a
	ret

.Lists:
	db 0
	dba IntimidatePokemon
	db 1
	dba InfernalHowlPokemon
	db 2
	dba StiflingAuraPokemon
	db 2
	dba MenacePokemon
	db -1

AI_LockedMoveWalled::
; (newfarcall, AI_Smart_Switch) Its mon is locked into its move (a Choice
; item, Encore): carry if the player will likely switch out
; (AI_PlayerLikelySwitches) to a healthy mon it has seen that resists that
; move or is immune to it (by type). It would then be stuck: switch now.
	newfarcall AI_PlayerLikelySwitches
	ret nc
	ld a, [wCurEnemyMoveNum]
	ld c, a
	ld a, 1
	inc c
.bit
	dec c
	jr z, .got_bit
	add a
	jr .bit
.got_bit
	ld [wAIPredictMoves], a
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall AI_FindSwitchIn
	pop af
	ldh [hBattleTurn], a
	ld a, e
	cp $ff
	ret z ; (no carry: nobody)
	ld a, d
	cp EFFECTIVE
	ret ; carry: resisted or immune

MSim_TwoTurnDamage::
; (newfarcall) wCurDamage is the damage of the move of the mon whose turn it
; is (hBattleTurn): half for Fly and Dig, which take a turn to go up, unless
; it's up already. wCriticalHit = 0 (after MSim_SureCrit).
	xor a
	ld [wCriticalHit], a
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld hl, wPlayerSubStatus3
	jr z, .got_side
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld hl, wEnemySubStatus3
.got_side
	cp EFFECT_FLY
	ret nz
	bit SUBSTATUS_CHARGED, [hl]
	ret nz
	ld hl, wCurDamage
	srl [hl]
	inc hl
	rr [hl]
	ret

MSim_SkipsCharge::
; (newfarcall) a = the effect of the move in the struct hl points into. z if
; it's Solar Beam and has to charge first: not in the sun, nor charged.
; Preserves a, bc, de, hl.
	cp EFFECT_SOLARBEAM
	jr nz, .usable
	push af
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .usable_pop
	assert LOW(wPlayerMoveStruct) != LOW(wEnemyMoveStruct)
	ld a, l
	cp LOW(wPlayerMoveStruct + MOVE_POWER)
	ld a, [wPlayerSubStatus3]
	jr z, .got_side
	ld a, [wEnemySubStatus3]
.got_side
	bit SUBSTATUS_CHARGED, a
	jr nz, .usable_pop
	pop af
	cp a ; z
	ret
.usable_pop
	pop af
.usable
	push bc
	ld b, a
	or 1 ; nz
	ld a, b
	pop bc
	ret

MSim_StoreBestCategory::
; (newfarcall, MSim_KeepBest: a new strongest move for side wMSimSide)
; wMSimDrainRates = whether it's special, and Flail / Reversal.
	ld a, [wMSimSide]
	cp MSIM_E_BEST_DRAIN_F
	ld hl, wMSimDrainRates
	jr z, .enemy
	res MSIM_P_BEST_FLAIL_F, [hl]
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_FLAIL
	jr nz, .player_category
	set MSIM_P_BEST_FLAIL_F, [hl]
.player_category
	res MSIM_P_SPECIAL_F, [hl]
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
	cp SPECIAL
	ret c
	set MSIM_P_SPECIAL_F, [hl]
	ret
.enemy
	res MSIM_E_BEST_FLAIL_F, [hl]
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_FLAIL
	jr nz, .enemy_category
	set MSIM_E_BEST_FLAIL_F, [hl]
.enemy_category
	res MSIM_E_SPECIAL_F, [hl]
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	cp SPECIAL
	ret c
	set MSIM_E_SPECIAL_F, [hl]
	ret

MSim_StatusMovesBlocked::
; (newfarcall) Carry if the enemy's mon can't use status moves: Taunted, or
; holding an Assault Vest.
	ld a, [wEnemyMonItem]
	cp ASSAULT_VEST
	scf
	ret z
	ld a, [wEnemyTauntCount]
	add $ff ; carry if it isn't 0
	ret

MSim_SideIsGhost::
; (newfarcall) Carry if side wMSimSide's mon is a Ghost type. Preserves bc, de.
	ld hl, wEnemyMonType1
	ld a, [wMSimSide]
	and a
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [hli]
	cp GHOST
	jr z, .yes
	ld a, [hl]
	cp GHOST
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_SideMoveDisabled::
; (newfarcall) z if move c of side wMSimSide's mon is Disabled. Preserves bc,
; de, hl.
	ld a, [wMSimSide]
	and a
	ld a, [wEnemyDisabledMove]
	jr z, .got_move
	ld a, [wDisabledMove]
.got_move
	cp c
	ret

MSim_SureCrit:
; (hBattleTurn = the attacker, its move struct loaded) wCriticalHit = 1 if
; the move always lands a critical hit (AI_CritStage 3: Slash Crits / Leaf
; Blade Crits, or +3 stages), else 0. Use with newfarcall.
	newfarcall AI_CritStage
	cp 3
	ld a, 1
	jr z, .set
	xor a
.set
	ld [wCriticalHit], a
	ret

MSim_LuckReplays:
; (MSim_BossCritCheck, after its replay) b = the first-turn kind. If the win
; still holds against a critical hit, wMSimCritRobust = 0 when it loses a
; replay where the player's held item works: Quick Claw (the player moves
; first on the first turn), King's Rock (the player, faster, moves first and
; the enemy flinches), Focus Band (the player's mon lives the knock-out hit
; at 1 HP). The HP are kept. Preserves bc.
	ld a, [wMSimCritRobust]
	and a
	ret z
	push bc
	ld a, [wBattleMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	ld c, 1 << MSIM_LUCK_FIRST_F
	cp HELD_QUICK_CLAW
	jr z, .replay
	ld c, 1 << MSIM_LUCK_FOCUS_F
	cp HELD_FOCUS_BAND
	jr z, .replay
	cp HELD_FLINCH
	jr nz, .done
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr nz, .done ; (it moves first: no flinch)
	ld c, 1 << MSIM_LUCK_FLINCH_F
.replay
	push bc
	ld hl, wMSimEnemyHP
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	ld a, [hli]
	ld d, a
	ld e, [hl]
	push de
	newfarcall MSim_ResetActive
	newfarcall MSim_KeepChoiceLock
	ld hl, sp + 4
	ld a, [hl] ; c: the luck bits
	ld [wMSimLuckNext], a
	ld hl, sp + 7
	ld a, [hl] ; b: the first-turn kind
	ld [wMSimT1Kind], a
	newfarcall MSim_Run
	jr c, .holds
	xor a
	ld [wMSimCritRobust], a
.holds
	xor a
	ld [wMSimT1Kind], a
	ld [wMSimLuckNext], a
	pop de
	ld hl, wMSimPlayerHP + 1
	ld a, e
	ld [hld], a
	ld a, d
	ld [hld], a
	pop de
	ld a, e
	ld [hld], a
	ld [hl], d
	pop bc
.done
	pop bc
	ret

MSim_LuckyWin:
; (AI_SimMoveChoice, nothing wins, before MSim_End) Desperation: wMSimLuckyMask
; = the attack that would win if its first hit landed a critical hit, with
; the best chance of one (AI_CritStage), or 0. Only a 1/8 chance or better,
; unless it's the last mon (nothing to chip in for), and not when the best
; losing move already takes the player's mon down with it (255).
	xor a
	ld [wMSimLuckyMask], a
	ld a, [wMSimBestMask]
	and a
	ret nz
	ld a, [wMSimBestDealt]
	inc a
	ret z
	newfarcall AI_EnemyAliveOthers
	and a
	ld e, 1 ; (stages below this don't count: +1, a 1/8 chance)
	jr nz, .got_floor
	ld e, 0
.got_floor
	ld a, 1 << MSIM_LUCK_ECRIT_F
	ld [wMSimLuckForce], a
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .done
	ld hl, wEnemyAIMoveScores
	add hl, bc
	ld a, [hl]
	cp $fe
	jr nc, .next
	push bc
	push de
	newfarcall MSim_EvalSlot
	pop de
	pop bc
	jr nc, .next
	; its critical stage (AI_CritStage: 3 is played out already, $ff can't)
	push bc
	push de
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	newfarcall MSim_LoadMove
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall AI_CritStage
	pop de
	pop bc
	cp 3
	jr nc, .next
	cp e
	jr c, .next
	inc a
	ld e, a
	ld a, c
	newfarcall MSim_CandidateBit
	ld [wMSimLuckyMask], a
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
.done
	xor a
	ld [wMSimLuckForce], a
	ret

MSim_T1MissesInAir:
; (MSim_EvalSlotFree, an attack) Carry if the player's mon is in the air (Fly)
; or underground (Dig) or underwater (Dive) and this attack comes first this turn (faster, or
; priority), so it misses and isn't played out: Gust / Whirlwind / Thunder /
; Hurricane still reach a flyer, Earthquake / Magnitude a digger and Surf /
; Whirlpool a diver, and No Guard hits
; anyway. (A slower attack hits once the player's mon comes back.)
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret z
	ld b, a
	newfarcall NoGuardCheck
	jr c, .no
	ld a, [wMSimT1Kind]
	bit MSIM_T1_PRIO_F, a
	jr nz, .first
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	jr z, .no
.first
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	bit SUBSTATUS_FLYING, b
	jr z, .underground
	cpmove GUST
	jr z, .no
	cpmove WHIRLWIND
	jr z, .no
	cpmove THUNDER
	jr z, .no
	cpmove HURRICANE
	jr z, .no
	scf
	ret
.underground
	ld b, a
	ld a, [wPlayerSubStatus2]
	bit SUBSTATUS_UNDERWATER, a
	ld a, b
	jr nz, .underwater
	cpmove EARTHQUAKE
	jr z, .no
	cpmove MAGNITUDE
	jr z, .no
	scf
	ret
.underwater
	cpmove SURF
	jr z, .no
	cpmove WHIRLPOOL
	jr z, .no
	scf
	ret
.no
	and a
	ret

DEF MSIM_NEAR_EQUAL_KEY EQU 2 ; winners this close to the best key are picked at random

MSim_NearEqualWinners:
; (AI_SimMoveChoice, after its passes) So the player can't script the AI: every
; winner as quick as the best one (wMSimSlotKeys holds only those) whose key
; is within MSIM_NEAR_EQUAL_KEY of the best (the same accuracy and crit / luck
; class, about 3% more HP left at most) shares the best score, and
; AIChooseMove picks one at random.
	ld a, [wMSimBestMask]
	and a
	ret z
	ld a, [wMSimBestKey]
	sub MSIM_NEAR_EQUAL_KEY
	jr nc, .got_floor
	xor a
.got_floor
	ld b, a
	ld a, [wMSimBestKey]
	and $c0 ; (keep the accuracy and robustness bits)
	cp b
	jr c, .floor_ok
	ld b, a
.floor_ok
	ld hl, wMSimSlotKeys
	ld c, 1
	ld d, 0
	ld e, NUM_MOVES
.loop
	ld a, [hli]
	and a
	jr z, .next
	cp b
	jr c, .next
	ld a, d
	or c
	ld d, a
.next
	sla c
	dec e
	jr nz, .loop
	ld a, d
	and a
	ret z
	ld [wMSimBestMask], a
	ret

DEF MSIM_NEAR_DEALT EQU 255 / 32 ; losing attacks this close to the best one share its nudge

MSim_NudgeNearBest:
; (AI_SimMoveChoice, nothing wins) Nudge the attack that took the most off the
; player's mon in its losing run, and every one within MSIM_NEAR_DEALT of it
; (the others +2): AI_AddedEffectTiebreak then picks the one whose added effect works
; (a flinch, a status, a stat drop), else AIChooseMove picks at random.
	ld a, [wMSimBestDealt]
	sub MSIM_NEAR_DEALT
	jr nc, .got_floor
	xor a
.got_floor
	ld b, a
	; e = their slots
	ld hl, wMSimSlotDealt + NUM_MOVES - 1
	ld c, NUM_MOVES
	ld e, 0
.loop
	ld a, [hld]
	and a
	jr z, .got_slot ; (carry clear)
	cp b
	ccf
.got_slot
	rl e
	dec c
	jr nz, .loop
	call MSim_TieNearBest
	ld b, 2
	farjp AI_DemoteOtherMoves ; engine/battle/ai/last_turn.asm

MSim_TieNearBest:
; (MSim_NudgeNearBest) Among the attacks in e (bit 0: slot 0), each one point
; behind the lowest of their scores ties with it 1 time in 4, so attacks that
; do near the same damage aren't fully scripted. Only those that take at least
; 7/8 of the most off (wMSimBestDealt): against a mon low on HP, MSIM_NEAR_DEALT
; of its max HP can span a knock-out and a hit that does nothing. Not when one
; of them only wins if it hits (wMSimSlotGamble): its share is a chance, not
; damage. Preserves e.
	ld a, [wMSimSlotGamble]
	and e
	ret nz
	push de
	; b = 7/8 of the most taken off
	ld a, [wMSimBestDealt]
	ld b, a
	srl a
	srl a
	srl a
	cpl
	inc a
	add b
	ld b, a
	; e = those of them that take off at least that
	ld hl, wMSimSlotDealt + NUM_MOVES - 1
	ld c, NUM_MOVES
	ld d, 0
.band
	ld a, [hld]
	cp b
	ccf
	rl d
	dec c
	jr nz, .band
	ld a, d
	and e
	ld e, a
	call .tie
	pop de
	ret

.tie
	; d = the lowest of their scores
	ld b, e
	ld d, $ff
	ld hl, wEnemyAIMoveScores
	ld c, NUM_MOVES
.find_min
	srl b
	jr nc, .next_min
	ld a, [hl]
	cp d
	jr nc, .next_min
	ld d, a
.next_min
	inc hl
	dec c
	jr nz, .find_min

	; each one at the lowest + 1 drops to the lowest, 1 time in 4
	inc d
	ld b, e
	ld hl, wEnemyAIMoveScores
	ld c, NUM_MOVES
.nudge
	srl b
	jr nc, .next
	ld a, [hl]
	cp d
	jr nz, .next
	call Random ; (preserves bc, de, hl)
	and %11
	jr nz, .next
	dec [hl]
.next
	inc hl
	dec c
	jr nz, .nudge
	ret

MSim_EnemyCanPayHalf::
; Carry if the HP word at de is more than half the enemy mon's max HP.
; Preserves de, hl.
	ld bc, wEnemyMonMaxHP
	; fallthrough

MSim_CanPayHalf::
; Carry if the HP word at de is more than half the max HP word at bc.
; Preserves de, hl.
	push hl
	ld h, b
	ld l, c
	ld a, [hli]
	ld c, [hl]
	srl a
	rr c
	ld b, a ; bc = max HP / 2
	ld h, d
	ld l, e
	inc hl
	ld a, c
	sub [hl]
	dec hl
	ld a, b
	sbc [hl]
	pop hl
	ret
