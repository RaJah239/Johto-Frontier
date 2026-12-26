MSim_PlayerHazards::
; (MSim_LoadPlayerMon) The hazards on the player's side hit its mon as it comes
; in, as SpikesDamage does: Spikes 1/8 (not Flying or SpikesImmunePokemon),
; Stealth Rock by type (not Magic Guard), Toxic Spikes poison (grounded; a
; Poison type absorbs them; not Steel, a status, Safeguard, Leaf Guard in the
; sun, Serenity, Immunity), Sticky Web -1 Speed (grounded; not
; Resilience, +1 with Contrary). Spin Guard clears
; them first; Ultimate, Hazard Guard and Heavy Boots ignore them. Its HP stay
; at 1 or more.
	ld a, [wPlayerScreens]
	and MSIM_HAZARDS
	ret z
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	ret c
	ld hl, SpinGuardPokemon
	ld d, BANK(SpinGuardPokemon)
	call .IsInFarAbilityList
	jr nc, .no_spin_guard
	ld hl, wPlayerScreens
	ld a, [hl]
	and ~MSIM_HAZARDS
	ld [hl], a
	ret
.no_spin_guard
	ld a, [wBattleMonSpecies]
	ld hl, HazardGuardMons
	ld d, BANK(HazardGuardMons)
	call .IsInFarAbilityList
	ret c
	ld a, [wBattleMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_HEAVY_BOOTS
	ret z
	xor a
	ldh [hBattleTurn], a

	; Spikes
	ld a, [wPlayerScreens]
	bit SCREENS_SPIKES, a
	jr z, .stealth_rock
	call .Flying
	jr z, .stealth_rock
	ld a, [wBattleMonSpecies]
	ld hl, SpikesImmunePokemon
	ld d, BANK(SpikesImmunePokemon)
	call .IsInFarAbilityList
	jr c, .stealth_rock
	ld a, 3
	call .MaxShare
	call .Hurt
.stealth_rock
	ld a, [wPlayerScreens]
	bit SCREENS_STEALTH_ROCK, a
	jr z, .toxic_spikes
	ld a, [wBattleMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr c, .toxic_spikes
	xor a
	ldh [hBattleTurn], a
	callfar CheckStealthRockTypeMatchup ; (the player's types)
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	ld a, 2 ; super effective: 1/4
	jr nc, .rock_share
	ld a, [wTypeMatchup]
	cp EFFECTIVE - 1
	ld a, 3 ; neutral: 1/8
	jr nc, .rock_share
	ld a, 4 ; resisted: 1/16
.rock_share
	call .MaxShare
	call .Hurt
.toxic_spikes
	ld a, [wPlayerScreens]
	bit SCREENS_TOXIC_SPIKES, a
	jr z, .sticky_web
	call .Grounded
	jr nc, .sticky_web
	ld a, [wBattleMonType1]
	cp POISON
	jr z, .absorb
	ld b, a
	ld a, [wBattleMonType2]
	cp POISON
	jr z, .absorb
	cp STEEL
	jr z, .sticky_web
	ld a, b
	cp STEEL
	jr z, .sticky_web
	ld a, [wBattleMonStatus]
	and a
	jr nz, .sticky_web
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	jr nz, .sticky_web
	xor a
	ldh [hBattleTurn], a
	newfarcall UserHasLeafGuardInSun
	jr c, .sticky_web
	newfarcall UserHasSerenity
	jr c, .sticky_web
	newfarcall UserHasImmunity
	jr c, .sticky_web
	ld hl, wBattleMonStatus
	set PSN, [hl]
	jr .sticky_web
.absorb
	ld hl, wPlayerScreens
	res SCREENS_TOXIC_SPIKES, [hl]
.sticky_web
	ld a, [wPlayerScreens]
	bit SCREENS_STICKY_WEB, a
	ret z
	call .Grounded
	ret nc
	; Contrary raises it; Resilience stops it
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	ld hl, wPlayerSpdLevel
	jr nc, .web_lowers
	inc [hl]
	jr .web_done
.web_lowers
	; Mist stops it (D12)
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	ret nz
	ld a, [wBattleMonSpecies]
	ld hl, ResiliencePokemon_AI
	ld d, BANK(ResiliencePokemon_AI)
	call .IsInFarAbilityList
	ret c
	ld hl, wPlayerSpdLevel
	dec [hl]
.web_done
	ld a, [wMSimEntryPlayerStats]
	or %01
	ld [wMSimEntryPlayerStats], a
	ret

.Flying:
; z if the player's mon is a Flying type
	ld a, [wBattleMonType1]
	cp FLYING
	ret z
	ld a, [wBattleMonType2]
	cp FLYING
	ret

.Grounded:
; Carry if it touches the ground: not Flying-type, no Levitate.
	call .Flying
	jr z, .air
	ld a, [wBattleMonSpecies]
	ld hl, LevitatePokemon
	call IsInAbilityList
	ccf
	ret
.air
	and a
	ret

.Hurt:
; bc = damage: off its HP, leaving at least 1.
	ld hl, wBattleMonHP + 1
	ld a, [hl]
	sub c
	ld [hld], a
	ld a, [hl]
	sbc b
	ld [hli], a
	jr c, .one
	or [hl]
	ret nz
.one
	ld a, 1
	ld [hld], a
	xor a
	ld [hl], a
	ret

.IsInFarAbilityList:
; (MSim_IsInFarAbilityList) Carry if species a is in the dw species list of an
; ability at d:hl, unless Neutralizing Gas suppresses that mon's ability.
	call IsSpeciesSuppressed
	ccf
	ret nc
	jmp IsInFarSpeciesList

.MaxShare:
; (MSim_PlayerMaxShare) bc = the player's mon's max HP >> a (at least 1).
	ld hl, wBattleMonMaxHP
	ld b, [hl]
	inc hl
	ld c, [hl]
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
