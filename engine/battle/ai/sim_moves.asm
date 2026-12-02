; Status moves the 1-on-1 (engine/battle/ai/matchup.asm) plays out from here:
; MSim_EvalSlotFree's 2nd pass calls MSim_SimMoveExtra.

DEF MSIM_TAUNT_TURNS   EQU 3 ; Taunt lands before the player moves: its next 3 actions
DEF MSIM_ENCORE_TURNS  EQU 3 ; the shortest Encore (3-6 turns)
DEF MSIM_DISABLE_TURNS EQU 4 ; Disable lasts 1-7 of the player's turns: about the middle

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
	cp STRUGGLE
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
	jmp c, .zero
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jmp nz, .zero
	; its damage (lowest roll; the Defense halving is in the damage formula)
	farcall AIDamageCalc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	jr c, .zero
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld a, [wBattleMonSpecies]
	ld e, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	newfarcall MSim_DefensiveAbilities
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
	cp ENCORE
	jr z, .no
	dec a
	ld hl, Moves
	ld bc, MOVE_LENGTH
	call AddNTimes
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
	cp PURSUIT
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
	ld a, PURSUIT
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
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld a, [wBattleMonSpecies]
	ld e, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	newfarcall MSim_DefensiveAbilities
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
