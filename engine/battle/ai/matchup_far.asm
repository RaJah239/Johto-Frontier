; Parts of the 1-on-1 sim that run seldom, out of the AI Matchup bank for room (no
; MSim_Begin here: it keeps what it saves on the stack): a Choice-locked side's
; hits once Knock Off frees it (MSim_ComputeHits), and what Knock Off and a Choice
; item do to a side's strongest move (MSim_StoreKindContact).

MSim_ComputeFreeHits::
; (MSim_ComputeHits, newfarcall)
; For a side locked into one move by a Choice item: its strongest hit and that
; hit's contact hits as if it were free to use any move and held no item (what
; it has once Knock Off takes the item). Fills wMSimFreeEnemy / wMSimFreePlayer
; (0 if it isn't locked that way).
	ld hl, wMSimFreeEnemy
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .player
	ld a, [wEnemyMonItem]
	call MSim_HoldsChoiceItem
	jr nc, .player
	ld a, [wEnemyMonItem]
	push af
	ld a, [wEnemySubStatus5]
	push af
	xor a
	ld [wEnemyMonItem], a
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	farcall MSim_ComputeEnemyHits
	ld a, [wMSimEnemyDmg]
	ld [wMSimFreeEnemy], a
	ld a, [wMSimEnemyDmg + 1]
	ld [wMSimFreeEnemy + 1], a
	ld a, [wMSimContact + MSIM_C_E_BEST]
	ld [wMSimFreeEnemy + 2], a
	pop af
	ld [wEnemySubStatus5], a
	pop af
	ld [wEnemyMonItem], a
.player
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret z
	ld a, [wBattleMonItem]
	call MSim_HoldsChoiceItem
	ret nc
	ld a, [wBattleMonItem]
	push af
	ld a, [wPlayerSubStatus5]
	push af
	xor a
	ld [wBattleMonItem], a
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	farcall MSim_ComputePlayerHits
	ld a, [wMSimPlayerDmg]
	ld [wMSimFreePlayer], a
	ld a, [wMSimPlayerDmg + 1]
	ld [wMSimFreePlayer + 1], a
	ld a, [wMSimContact + MSIM_C_P_BEST]
	ld [wMSimFreePlayer + 2], a
	pop af
	ld [wPlayerSubStatus5], a
	pop af
	ld [wBattleMonItem], a
	ret

MSim_HoldsChoiceItem::
; Carry if item a is a Choice Band, Specs or Scarf. Clobbers bc, de, hl.
	and a
	ret z
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_CHOICE_BAND
	jr z, .yes
	cp HELD_CHOICE_SPECS
	jr z, .yes
	cp HELD_CHOICE_SCARF
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_StoreKnockInfo::
; e = 0: the enemy's move struct, 1: the player's. Set that side's
; MSIM_K_*_PENDING if its (strongest) move is Knock Off and the target's item
; can be taken (not Mail, no Sticky Hold), and MSIM_K_*_HELM if that item is a
; Rocky Helmet. Clobbers a, bc, de, hl.
	ld b, e
	ld hl, wMSimKnock
	ld a, b
	and a
	jr nz, .player
	res MSIM_K_E_PENDING, [hl]
	res MSIM_K_E_HELM, [hl]
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld c, a
	ld a, [wBattleMonItem]
	ld d, a
	ld a, [wBattleMonSpecies]
	jr .check
.player
	res MSIM_K_P_PENDING, [hl]
	res MSIM_K_P_HELM, [hl]
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld c, a
	ld a, [wEnemyMonItem]
	ld d, a
	ld a, [wEnemyMonSpecies]
.check
	ld e, a ; (the target's species)
	ld a, c
	cp EFFECT_KNOCK_OFF
	ret nz
	ld a, d
	and a
	ret z
	ld [wNamedObjectIndex], a
	push bc
	push de
	farcall ItemIsMail ; (d = the item)
	pop de
	pop bc
	ret c
	ld a, e
	push bc
	push de
	newfarcall IsStickyHoldSpecies ; engine/abilities/sticky_hold.asm
	pop de
	pop bc
	ret c
	push bc
	ld a, d
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	cp HELD_ROCKY_HELMET
	ld d, 0
	jr nz, .no_helm
	inc d
.no_helm
	ld hl, wMSimKnock
	ld a, b
	and a
	jr nz, .set_player
	set MSIM_K_E_PENDING, [hl]
	bit 0, d
	ret z
	set MSIM_K_E_HELM, [hl]
	ret
.set_player
	set MSIM_K_P_PENDING, [hl]
	bit 0, d
	ret z
	set MSIM_K_P_HELM, [hl]
	ret

MSim_StoreChoiceInfo::
; e = 0: the enemy's move struct, 1: the player's. Set that side's MSIM_CH_*
; if it holds a Choice Band and its (strongest) move is physical, or Choice
; Specs and special. Clobbers a, bc, de, hl.
	ld a, e
	and a
	jr nz, .player
	ld a, [wEnemyMonItem]
	ld d, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	jr .check
.player
	ld a, [wBattleMonItem]
	ld d, a
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
.check
	and STATUS ; (the category bits)
	ld c, a
	ld a, d
	ld [wNamedObjectIndex], a
	ld b, a
	push de
	push bc
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	pop de
	cp HELD_CHOICE_BAND
	ld b, PHYSICAL
	jr z, .boosts
	cp HELD_CHOICE_SPECS
	ret nz
	ld b, SPECIAL
.boosts
	ld a, b
	cp c
	ret nz
	ld hl, wMSimChoice
	ld a, e
	and a
	jr nz, .set_player
	set MSIM_CH_E, [hl]
	ret
.set_player
	set MSIM_CH_P, [hl]
	ret

MSim_PlayerStatusFind::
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
	call .IsInFarAbilityList
	jr nc, .no_bounce
	ld a, [wBattleMonSpecies]
	ld hl, MoldBreakerPokemon
	ld d, BANK(MoldBreakerPokemon)
	call .IsInFarAbilityList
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
	newfarcall MSim_LoadMove ; (engine/battle/ai/matchup.asm)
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

.IsInFarAbilityList:
; (as MSim_IsInFarAbilityList, engine/battle/ai/matchup.asm)
	call IsSpeciesSuppressed
	ccf
	ret nc
	jmp IsInFarSpeciesList

MSim_PlayerCounterTurn::
; (end of MSim_ChooseActions) The player's mon uses Counter / Mirror Coat this
; turn instead of its hit when it has the one for the kind of the enemy's hit:
; its strongest move or its forced first-turn attack (from an awake mon not
; recharging or healing), its mon isn't immune (Ghost / Dark) and the
; player's mon lives it, and twice that beats its own hit. Its hit is then
; filled in when the enemy's lands (MSim_PlayerCounterTakes): it goes last.
	ld a, [wMSimFlags3]
	and 1 << MSIM_P_HEALS_F | 1 << MSIM_E_HEALS_F
	ret nz
	; c = 1 if the enemy's hit is special
	ld a, [wMSimT1Kind]
	and $7f
	jr z, .not_forced
	cp MSIM_T1_DAMAGE
	ret nz ; (a forced status move or heal)
	ld a, [wMSimChoice]
	ld c, 0
	bit MSIM_T1_SPECIAL_F, a
	jr z, .kind
	inc c
	jr .kind
.not_forced
	ld a, [wMSimChoice]
	bit MSIM_CH_E_BEST, a
	ret z
	ld a, [wMSimFlags]
	bit MSIM_E_PRIO_THIS_F, a
	jr z, .not_prio
	bit MSIM_E_BEST_PRIO_F, a
	ret z ; (a priority hit that isn't its strongest)
.not_prio
	ld a, [wMSimDrainRates]
	and 1 << MSIM_E_SPECIAL_F
	ld c, a
	assert MSIM_E_SPECIAL_F == 0
.kind
	ld a, [wMSimHitContact + MSIM_HC_E]
	and MSIM_HC_MULTI | 1 << MSIM_HC_FANG_F
	ret nz ; (a multi-hit move, Super Fang: not played out)
	ld a, [wMSimEnemySleep]
	and a
	ret nz
	ld a, [wMSimRecharge]
	bit MSIM_E_RECHARGING_F, a
	ret nz
	; the move for the enemy's kind of hit, and its type matchup
	ld a, [wMSimDrainRates]
	ld b, GHOST
	dec c
	jr nz, .physical
	bit MSIM_P_MIRROR_COAT_F, a
	ret z
	ld b, DARK
	jr .kind_ok
.physical
	bit MSIM_P_COUNTER_F, a
	ret z
.kind_ok
	ld a, [wEnemyMonType1]
	cp b
	ret z
	ld a, [wEnemyMonType2]
	cp b
	ret z
	; the player's mon lives the hit, and twice it beats its own hit
	ld hl, wMSimEnemyHit
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, d
	or e
	ret z
	ld hl, wMSimPlayerHP + 1
	ld a, e
	sub [hl]
	dec hl
	ld a, d
	sbc [hl]
	ret nc ; it would go down
	ld h, d
	ld l, e
	add hl, hl
	jr c, .counter ; (more than any hit)
	ld a, [wMSimPlayerHit + 1]
	sub l
	ld a, [wMSimPlayerHit]
	sbc h
	ret nc ; its own hit does as much
.counter
	ld hl, wMSimRecharge
	set MSIM_P_COUNTERS_THIS_F, [hl]
	res MSIM_P_RECHARGE_THIS_F, [hl]
	ld hl, wMSimFlags
	res MSIM_P_PRIO_THIS_F, [hl]
	ld hl, wMSimChoice
	res MSIM_CH_P_BEST, [hl]
	ld hl, wMSimKnock
	res MSIM_K_P_THIS, [hl]
	xor a
	ld [wMSimHitContact + MSIM_HC_P], a
	ld [wMSimPlayerHit], a
	ld [wMSimPlayerHit + 1], a
	ret

MSim_FlailHit::
; (MSim_*Acts, about to hit) Side a's strongest move is Flail / Reversal, whose
; power comes from its user's HP when used (GetFlailPower): when that's its hit
; this turn and its power band has changed, the hit is the damage worked out
; again with the simulated HP (exact: no damage roll), if it is still the hit
; worked out with the mon's HP; else (boosted since) the hit *= the power at
; the simulated HP / the power then.
	ld hl, wMSimChoice
	and a
	jr nz, .player_best
	bit MSIM_CH_E_BEST, [hl]
	ret z
	jr .best
.player_best
	bit MSIM_CH_P_BEST, [hl]
	ret z
.best
	push af ; the side
	call .Powers
	ld a, d
	cp e
	jr nz, .changed
	pop af
	ret
.changed
	pop af
	push hl ; the hit
	push de ; the powers
	push af
	call .Damage ; with the mon's HP
	pop af
	pop de
	pop hl
	push af
	; still the hit it was worked out as?
	ld a, [hli]
	cp b
	jr nz, .scale_dec
	ld a, [hld]
	cp c
	jr nz, .scale
	pop af
	push hl
	call .DamageNow
	pop hl
	ld [hl], b
	inc hl
	ld [hl], c
	ret
.scale_dec
	dec hl
.scale
	pop af
	jmp MSim_ScaleWord

.Powers:
; a = the side. d = the power at the simulated HP, e = the power then, hl =
; the side's hit.
	ld hl, wEnemyMonHP
	ld bc, wMSimEnemyHP
	ld de, wMSimEnemyHit
	and a
	jr z, .got_side
	ld hl, wBattleMonHP
	ld bc, wMSimPlayerHP
	ld de, wMSimPlayerHit
.got_side
	push de
	push bc
	push hl
	newfarcall GetFlailPower ; (hl = HP, then max HP)
	pop hl
	pop bc
	push af ; the power then
	call .SimHPIn
	push de
	push hl
	newfarcall GetFlailPower
	pop hl
	pop de
	ld [hl], d
	inc hl
	ld [hl], e
	ld d, a ; now
	pop af
	ld e, a ; then
	pop hl ; the hit
	ret

.SimHPIn:
; Put the simulated HP at bc in the mon's HP at hl (hl kept); de = its HP.
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld a, [bc]
	dec hl
	ld [hli], a
	inc bc
	ld a, [bc]
	ld [hld], a
	ret

.DamageNow:
; a = the side. bc = its Flail / Reversal damage with the simulated HP.
	ld hl, wEnemyMonHP
	ld bc, wMSimEnemyHP
	and a
	jr z, .got_now
	ld hl, wBattleMonHP
	ld bc, wMSimPlayerHP
.got_now
	push af
	call .SimHPIn
	pop af
	push hl
	push de
	call .Damage
	pop de
	pop hl
	ld [hl], d
	inc hl
	ld [hl], e
	ret

.Damage:
; a = the side. bc = its Flail / Reversal damage, as MSim_*MoveDamage works it
; out (a sure crit; no roll for these). (MSim_Begin saved the move structs and
; the damage calc's values: MSim_End puts them back.)
	and a
	jr nz, .player_damage
	ld hl, wEnemyMonMoves
	ld de, wEnemyMoveStruct
	call .LoadFlail
	ld a, 1
	ldh [hBattleTurn], a
	newfarcall MSim_SureCrit
	farcall AIDamageCalc
	jr .got_damage
.player_damage
	ld hl, wBattleMonMoves
	ld de, wPlayerMoveStruct
	call .LoadFlail
	xor a
	ldh [hBattleTurn], a
	newfarcall MSim_SureCrit
	farcall AIPlayerDamageCalc
.got_damage
	ld a, [wCurDamage]
	ld b, a
	ld a, [wCurDamage + 1]
	ld c, a
	ret

.LoadFlail:
; hl = a mon's moves, de = its move struct: load its Flail / Reversal there.
	ld b, NUM_MOVES
.load_loop
	ld a, [hli]
	push hl
	push de
	push bc
	newfarcall MSim_LoadMove
	pop bc
	pop de
	pop hl
	inc de ; MOVE_EFFECT
	ld a, [de]
	dec de
	cp EFFECT_FLAIL
	ret z
	dec b
	jr nz, .load_loop
	ret

MSim_CandidateTakenShare::
; (MSim_TryCandidate: the candidate won) a = the share of its max HP (0-254)
; it lost to the player's mon: its HP lost, less the costs it paid itself
; (wMSimEnemyOwnCost: Life Orb, recoil), less what its knock-out ability,
; Chaotic Boost and Magic Bounce are worth.
	ld a, [wEnemyMonMaxHP]
	ld d, a
	ld a, [wEnemyMonMaxHP + 1]
	ld e, a
	ld a, [wMSimEnemyHP + 1]
	ld c, a
	ld a, e
	sub c
	ld c, a
	ld a, [wMSimEnemyHP]
	ld b, a
	ld a, d
	sbc b
	ld b, a
	ld a, [wMSimEnemyOwnCost + 1]
	ld l, a
	ld a, c
	sub l
	ld c, a
	ld a, [wMSimEnemyOwnCost]
	ld l, a
	ld a, b
	sbc l
	ld b, a
	jr nc, .lost
	ld bc, 0
.lost
	newfarcall MSim_ShareOf
	cp 255
	jr nz, .got_share
	dec a
.got_share
	; its knock-out ability goes off when it wins: worth 1/8 of its HP
	ld b, a
	ld a, [wEnemyMonSpecies]
	ld c, 1
	newfarcall KOAbilityGain_Far
	ld a, b
	jr nc, .no_ko_bonus
	sub 255 / 8
	jr nc, .no_ko_bonus
	xor a
.no_ko_bonus
	; Chaotic Boost: a random +1 as it comes in, worth a little
	ld b, a
	ld a, [wEnemyMonSpecies]
	newfarcall IsChaoticBoostActive_Far ; engine/abilities/entry_sim.asm
	ld a, b
	jr nc, .no_chaotic_bonus
	sub 255 / 16
	jr nc, .no_chaotic_bonus
	xor a
.no_chaotic_bonus
	; Magic Bounce against a status move user: worth 1/8 of its HP
	ld b, a
	ld a, [wEnemyMonSpecies]
	newfarcall AI_MagicBounceWelcome ; engine/abilities/magic_bounce.asm
	ld a, b
	ret nc
	sub 255 / 8
	ret nc
	xor a
	ret
