; Most of the 1-on-1 sim's turns are in long, plain fights: both sides use
; their strongest move or their heal move, with nothing else going on but
; Leftovers, poison / burn and draining. MSim_PlainFight plays those out with
; everything that stays the same worked out once. It must give exactly what
; MSim_ChooseActions, MSim_PlayTurn and MSim_EndOfTurn give: a rule added there
; needs a check in .Special here (or its own copy of the rule).

; wPlain*Status
	const_def
	const PLAIN_NO_DAMAGE
	const PLAIN_STATUS_DAMAGE
	const PLAIN_TOXIC_DAMAGE

DEF PLAIN_E_HEALS_F EQU 0
DEF PLAIN_P_HEALS_F EQU 1

MSim_PlainFight::
; (newfarcall; MSim_RunOn, at the start of a turn) If the fight is plain from
; here on, play it to its end: carry, a = the winner, or 0 if it's out of
; turns. Otherwise no carry, and nothing has changed.
	call .Special
	and a
	ret nz ; (no carry)
	call PlainSetup
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlainFight)
	ldh [rSVBK], a
.turn
	ld c, 0 ; who heals
	call PlainEnemyHeals
	call PlainPlayerHeals
	ld b, 0
	ld hl, wPlainOrder
	add hl, bc
	ld a, [hl]
	and a
	jr z, .player_first
	call PlainEnemyActs
	jr nz, .over
	call PlainPlayerActs
	jr nz, .over
	jr .end_of_turn
.player_first
	call PlainPlayerActs
	jr nz, .over
	call PlainEnemyActs
	jr nz, .over
.end_of_turn
	ld hl, wPlainEnemyLeftovers
	ld a, [hli]
	ld e, a
	ld d, [hl]
	or d
	call nz, PlainHealEnemy
	ld hl, wPlainPlayerLeftovers
	ld a, [hli]
	ld e, a
	ld d, [hl]
	or d
	call nz, PlainHealPlayer
	ld hl, wMSimTurns
	dec [hl]
	jr nz, .turn
	xor a
.over
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	scf
	ret

.Special:
; a = nonzero if anything is in play that PlainFight doesn't know.
	; a forced first move, luck, a critical hit, the player setting up
	ld a, [wMSimT1Kind]
	and a
	ret nz
	ld hl, wMSimLuckNext
	or [hl]
	ld hl, wMSimCritNext
	or [hl]
	ld hl, wMSimPStatusThis
	or [hl]
	ret nz
	ld a, [wMSimPlayerBoostTurns]
	and $0f
	ret nz
	; other hits: priority, Gale Wings, recharge moves
	ld hl, wMSimEnemyPrioDmg
	ld a, [hli]
	or [hl]
	ld hl, wMSimPlayerPrioDmg
	or [hl]
	inc hl
	or [hl]
	ld hl, wMSimEnemyGWDmg
	assert wMSimPlayerGWDmg == wMSimEnemyGWDmg + 2
	rept 4
	or [hl]
	inc hl
	endr
	ld hl, wMSimEnemyHBDmg
	assert wMSimPlayerHBDmg == wMSimEnemyHBDmg + 2
	rept 4
	or [hl]
	inc hl
	endr
	ret nz
	ld a, [wMSimRecharge]
	and 1 << MSIM_E_RECHARGING_F | 1 << MSIM_P_RECHARGING_F
	ret nz
	; weather, traps, Substitutes, screens and Trick Room running out
	ld a, [wMSimWeatherTurns]
	ld hl, wMSimTrapTurns
	or [hl]
	ld hl, wMSimFieldTurns
	or [hl]
	; statuses given in the sim, turn-end abilities, Life Orb and the other Orbs
	ld hl, wMSimInflict
	or [hl]
	ld hl, wMSimFlags4
	or [hl]
	ld hl, wMSimFlags7
	or [hl]
	ld hl, wMSimFlags8
	or [hl]
	ret nz
	; Poison Heal, Speed Boost, Tenacity
	ld a, [wMSimFlags5]
	and ~(1 << MSIM_E_SB_SKIP_F)
	ret nz
	; Berries, Harvest, Focus Sash, Sturdy
	ld a, [wMSimFlags6]
	and ~(1 << MSIM_E_UNBURDEN_F | 1 << MSIM_P_UNBURDEN_F)
	ret nz
	ld a, [wMSimFlags3]
	and 1 << MSIM_E_ENDURES_F | 1 << MSIM_P_ENDURES_F
	ret nz
	; Knock Off, a Choice item's boost, False Swipe, recoil and trapping moves
	ld a, [wMSimKnock]
	and 1 << MSIM_K_E_PENDING | 1 << MSIM_K_P_PENDING
	ret nz
	ld a, [wMSimChoice]
	and 1 << MSIM_CH_E | 1 << MSIM_CH_P | 1 << MSIM_SWIPE_E | 1 << MSIM_SWIPE_P
	ret nz
	ld a, [wMSimRecoil]
	and 1 << MSIM_E_RECOIL_F | 1 << MSIM_P_RECOIL_F | 1 << MSIM_E_TRAPS_F | 1 << MSIM_P_TRAPS_F
	ret nz
	; Rocky Helmet, Rough Skin
	ld a, [wMSimContact + MSIM_C_E_BEST]
	and MSIM_HC_CONTACT
	ld a, [wMSimPunish]
	jr z, .player_contact
	and $0f
	ret nz
.player_contact
	ld a, [wMSimContact + MSIM_C_P_BEST]
	and MSIM_HC_CONTACT
	jr z, .fang
	ld a, [wMSimPunish]
	and $f0
	ret nz
.fang
	; Super Fang (half the HP the target has then)
	ld a, [wMSimContact + MSIM_C_E_BEST]
	ld hl, wMSimContact + MSIM_C_P_BEST
	or [hl]
	and 1 << MSIM_HC_FANG_F
	ret nz
	; the player's Counter / Mirror Coat, Flail / Reversal (power from the HP)
	ld a, [wMSimDrainRates]
	and 1 << MSIM_P_COUNTER_F | 1 << MSIM_P_MIRROR_COAT_F | 1 << MSIM_E_BEST_FLAIL_F | 1 << MSIM_P_BEST_FLAIL_F
	ret nz
.substatus
	; Leech Seed, Nightmare, Curse
	ld a, [wPlayerSubStatus4]
	ld hl, wEnemySubStatus4
	or [hl]
	and 1 << SUBSTATUS_LEECH_SEED
	ret nz
	ld a, [wPlayerSubStatus1]
	ld hl, wEnemySubStatus1
	or [hl]
	and 1 << SUBSTATUS_NIGHTMARE | 1 << SUBSTATUS_CURSE
	ret nz
	; Aegislash's stances
	ld a, [wEnemyMonSpecies]
	call IsAegislash
	jr z, .special
	ld a, [wBattleMonSpecies]
	call IsAegislash
	jr z, .special
	xor a
	ret
.special
	ld a, 1
	ret

PlainSetup:
; What stays the same for the whole fight. (The mons are in WRAMX bank 1: each
; value goes through the registers.)
	ld de, wPlainEnemyMax
	ld hl, wEnemyMonMaxHP
	call .max_hp
	ld a, [wMSimFlags2]
	bit MSIM_E_LEFTOVERS_F, a
	call .leftovers
	ld a, [wEnemyMonStatus]
	ld b, a
	ld a, [wEnemySubStatus5]
	ld c, a
	ld a, [wMSimFlags2]
	bit MSIM_E_MAGIC_GUARD_F, a
	call .status
	ld de, wPlainPlayerMax
	ld hl, wBattleMonMaxHP
	call .max_hp
	ld a, [wMSimFlags2]
	bit MSIM_P_LEFTOVERS_F, a
	call .leftovers
	ld a, [wBattleMonStatus]
	ld b, a
	ld a, [wPlayerSubStatus5]
	ld c, a
	ld a, [wMSimFlags2]
	bit MSIM_P_MAGIC_GUARD_F, a
	call .status

	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlainFight)
	ldh [rSVBK], a
	; draining
	ld hl, wMSimEnemyDmg
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, [wMSimDrainRates]
	bit MSIM_E_DRAIN_KISS_F, a
	ld a, [wMSimFlags]
	res MSIM_P_BEST_DRAIN_F, a
	call .drain
	ld a, c
	ld [wPlainEnemyDrain], a
	ld a, b
	ld [wPlainEnemyDrain + 1], a
	ld hl, wMSimPlayerDmg
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld a, [wMSimDrainRates]
	bit MSIM_P_DRAIN_KISS_F, a
	ld a, [wMSimFlags]
	res MSIM_E_BEST_DRAIN_F, a
	call .drain
	ld a, c
	ld [wPlainPlayerDrain], a
	ld a, b
	ld [wPlainPlayerDrain + 1], a

	; the HP each side heals at (MSim_*ShouldHeal)
	ld hl, wMSimEnemyHeal
	ld de, wMSimPlayerDmg
	ld a, [wMSimFlags2]
	and 1 << MSIM_E_HEAL_PRIO_F
	jr nz, .enemy_range
	ld a, [wMSimFlags]
	and 1 << MSIM_E_FASTER_F
.enemy_range
	call .range
	ld a, c
	ld [wPlainEnemyRange], a
	ld a, b
	ld [wPlainEnemyRange + 1], a
	ld hl, wMSimPlayerHeal
	ld de, wMSimEnemyDmg
	ld a, [wMSimFlags2]
	and 1 << MSIM_P_HEAL_PRIO_F
	jr nz, .player_range
	ld a, [wMSimFlags]
	cpl
	and 1 << MSIM_E_FASTER_F
.player_range
	call .range
	ld a, c
	ld [wPlainPlayerRange], a
	ld a, b
	ld [wPlainPlayerRange + 1], a

	; whether the enemy moves first, by who heals
	ld hl, wPlainOrder
	ld c, 0
.order
	; b = its priority, d = the player's
	bit PLAIN_E_HEALS_F, c
	ld a, [wMSimFlags]
	jr z, .enemy_attacks
	ld a, [wMSimFlags2]
	assert MSIM_E_HEAL_PRIO_F == MSIM_E_BEST_PRIO_F + 6
	assert MSIM_P_HEAL_PRIO_F == MSIM_P_BEST_PRIO_F + 6
	rlca
	rlca
.enemy_attacks
	and 1 << MSIM_E_BEST_PRIO_F
	ld b, a
	bit PLAIN_P_HEALS_F, c
	ld a, [wMSimFlags]
	jr z, .player_attacks
	ld a, [wMSimFlags2]
	rlca
	rlca
.player_attacks
	assert MSIM_P_BEST_PRIO_F == MSIM_E_BEST_PRIO_F + 1
	rrca
	and 1 << MSIM_E_BEST_PRIO_F
	cp b
	ld a, b ; (different: the enemy's first if it's the one with priority)
	jr nz, .got_order
	ld a, [wMSimFlags]
	and 1 << MSIM_E_FASTER_F
.got_order
	ld [hli], a
	inc c
	bit 2, c
	jr z, .order
	pop af
	ldh [rSVBK], a
	ret

.max_hp
; Store the word at hl (big-endian) at de. bc = 1/16 of it (at least 1).
	ld a, [hli]
	ld b, a
	ld c, [hl]
	call .store
	ld a, 4
.shift
	srl b
	rr c
	dec a
	jr nz, .shift
	ld a, b
	or c
	ret nz
	inc c
	ret

.leftovers
; nz: store bc at de, else 0. Then bc again.
	push bc
	jr nz, .got_leftovers
	ld bc, 0
.got_leftovers
	call .store
	pop bc
	jr .store

.status
; b = status, c = its SubStatus5, nz = Magic Guard: store its PLAIN_*_DAMAGE at de.
	ld a, PLAIN_NO_DAMAGE
	jr nz, .got_status
	ld a, b
	and 1 << PSN | 1 << BRN | 1 << FRZ
	jr z, .got_status
	ld a, PLAIN_STATUS_DAMAGE
	bit SUBSTATUS_TOXIC, c
	jr z, .got_status
	ld a, PLAIN_TOXIC_DAMAGE
.got_status
	ld c, a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlainFight)
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	pop af
	ldh [rSVBK], a
	ret

.store
; Store bc at de (little-endian, in the save bank). Preserves bc, hl.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPlainFight)
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	inc de
	pop af
	ldh [rSVBK], a
	ret

.drain
; bc = a hit, nz = by Drain Kiss, a = wMSimFlags without the other side's drain
; flag: bc = what it heals, 0 if it doesn't drain.
	push af
	and 1 << MSIM_E_BEST_DRAIN_F | 1 << MSIM_P_BEST_DRAIN_F
	jr z, .no_drain
	ld a, b ; (a hit that does nothing drains nothing: MSim_*Acts)
	or c
	jr z, .no_drain
	pop af
	jmp nz, GetDrainKissHealingAmount
	jmp GetHalfDrainHealingAmount
.no_drain
	pop af
	ld bc, 0
	ret

.range
; hl = what this side's heal move heals (0: none), de = the other side's hit,
; a = nonzero if it heals before that hit. bc = the highest HP it heals at:
; one hit's damage, or two if it moves second; 0 if it never does (the hit does
; as much as it heals).
	push af
	ld a, [hli]
	ld h, [hl]
	ld l, a ; l = high, h = low
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	sub h
	ld a, b
	sbc l
	jr nc, .never
	pop af
	and a
	ret nz
	sla c
	rl b
	ret nc
	ld bc, $ffff
	ret
.never
	pop af
	ld bc, 0
	ret

MACRO plain_heals
; \1 = this side (Enemy / Player), \2 = the other, \3 = E / P, \4 = the jr
; condition on MSIM_E_FASTER_F that means this side moves first
Plain\1Heals:
; Set PLAIN_\3_HEALS_F in c if this side heals this turn (MSim_\1ShouldHeal).
	; out of KO range?
	ld hl, wMSim\1HP + 1
	ld a, [wPlain\1Range]
	sub [hl]
	dec hl
	ld a, [wPlain\1Range + 1]
	sbc [hl]
	ret c
	ld a, [wMSim\1Sleep]
	cp 2
	ret nc
	; it can KO: it attacks, unless it moves second and would be KO'd first
	ld hl, wMSim\2HP + 1
	ld a, [wMSim\1Dmg + 1]
	sub [hl]
	dec hl
	ld a, [wMSim\1Dmg]
	sbc [hl]
	jr c, .heals
	ld a, [wMSimFlags]
	bit MSIM_E_FASTER_F, a
	ret \4
	ld hl, wMSim\1HP + 1
	ld a, [wMSim\2Dmg + 1]
	sub [hl]
	dec hl
	ld a, [wMSim\2Dmg]
	sbc [hl]
	ret c
.heals
	set PLAIN_\3_HEALS_F, c
	ret
ENDM

	plain_heals Enemy, Player, E, nz
	plain_heals Player, Enemy, P, z

MACRO plain_acts
; \1 = this side (Enemy / Player), \2 = the other, \3 = E / P, \4 = this side's
; win code, \5 = the other's
Plain\1Acts:
; This side's action and its poison / burn (MSim_\1Acts). a = 0 (z), or the
; winner. Preserves c.
	ld hl, wMSim\1Sleep
	ld a, [hl]
	and a
	jr z, .awake
	dec [hl]
	jr nz, .residual
.awake
	bit PLAIN_\3_HEALS_F, c
	jr z, .attack
	ld a, [wMSimFlags2]
	bit MSIM_\3_REST_F, a
	jr z, .heal
	ld a, REST_SLEEP_TURNS
	ld [wMSim\1Sleep], a
	ld hl, wMSimFlags3
	set MSIM_\3_CURED_F, [hl]
.heal
	ld a, [wMSim\1Heal]
	ld d, a
	ld a, [wMSim\1Heal + 1]
	ld e, a
	call PlainHeal\1
	jr .residual

.attack
	push bc
	ld hl, wMSim\2HP
	ld a, [hli]
	ld b, a
	ld c, [hl] ; bc = its HP before the hit
	ld a, [wMSim\1Dmg]
	ld d, a
	ld a, [wMSim\1Dmg + 1]
	ld e, a
	call PlainSubtract
	jr c, .ko
	pop bc
	ld hl, wPlain\1Drain
	ld a, [hli]
	ld e, a
	ld d, [hl]
	or d
	call nz, PlainHeal\1
	jr .residual
.ko
	; a draining KO heals by the HP the target had left (MSim_\1Acts)
	ld hl, wPlain\1Drain
	ld a, [hli]
	or [hl]
	jr z, .ko_done
	ld a, [wMSimDrainRates]
	bit MSIM_\3_DRAIN_KISS_F, a
	call nz, GetDrainKissHealingAmount ; (returns nz)
	call z, GetHalfDrainHealingAmount
	ld d, b
	ld e, c
	call PlainHeal\1
.ko_done
	pop bc
	ld a, \4
	jr .over

.residual
	ld a, [wPlain\1Status]
	and a ; PLAIN_NO_DAMAGE
	ret z
	ld b, a
	ld a, [wMSimFlags3]
	and 1 << MSIM_\3_CURED_F
	jr nz, .cured
	ld hl, wPlain\1StatusDamage
	ld a, [hli]
	ld d, [hl]
	ld e, a
	dec b ; PLAIN_STATUS_DAMAGE
	jr z, .take_damage
	; bad poison: more each time
	ld hl, wMSim\1Toxic
	inc [hl]
	ld a, [hl]
	ld h, d
	ld l, e
	jr .multiply
.multiply_loop
	add hl, de
.multiply
	dec a
	jr nz, .multiply_loop
	ld d, h
	ld e, l
.take_damage
	ld hl, wMSim\1HP + 1
	call PlainSubtract
	ld a, \5
	jr c, .over
.cured
	xor a
	ret
.over
	and a ; (nz)
	ret
ENDM

	plain_acts Enemy, Player, E, MSIM_ENEMY_WINS, MSIM_PLAYER_WINS
	plain_acts Player, Enemy, P, MSIM_PLAYER_WINS, MSIM_ENEMY_WINS

PlainSubtract:
; The HP whose low byte is at hl -= de; carry (and 0) if that leaves nothing.
; Preserves bc.
	ld a, [hl]
	sub e
	ld [hld], a
	ld a, [hl]
	sbc d
	ld [hli], a
	jr c, .zero
	or [hl]
	ret nz ; (no carry)
.zero
	xor a
	ld [hld], a
	ld [hl], a
	scf
	ret

MACRO plain_heal_hp
PlainHeal\1:
; This side's HP += de, up to the max. Preserves bc.
	ld hl, wMSim\1HP + 1
	ld a, [hl]
	add e
	ld e, a
	dec hl
	ld a, [hl]
	adc d
	ld d, a
	jr c, .full
	ld a, [wPlain\1Max]
	sub e
	ld a, [wPlain\1Max + 1]
	sbc d
	jr c, .full
	ld a, d
	ld [hli], a
	ld [hl], e
	ret
.full
	ld a, [wPlain\1Max + 1]
	ld [hli], a
	ld a, [wPlain\1Max]
	ld [hl], a
	ret
ENDM

	plain_heal_hp Enemy
	plain_heal_hp Player
