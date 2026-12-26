; The AI's ability flags: the same answers as the ability species lists, worked
; out once per species and decision (docs/battle_audit.md, "Thinking time").
;
; A decision checks the same few mons against the same lists thousands of times
; (about 30 lists per damage calculation). The lists in AbilityFlagLists start
; with a `dw AFLAG_<name>` marker (constants/battle_constants.asm; it never
; matches a species index, so a plain search skips it). While wAbilityCacheOn
; is set, IsInSpeciesList (home/array.asm) answers a marked list from the
; species' byte on the list's page of wAbilityFlags instead of searching it;
; a species not worked out yet this decision gets all its bits here first.
; AI_Think switches it on for the turn's decision (AbilityCacheOn) and off after,
; as do AIChooseMove and AI_PlanSwitch when called alone: anything else searches
; the lists as before. Neutralizing Gas
; is checked as before (IsInAbilityList), outside the cache.
;
; A list added here needs its marker, a new list needs an AFLAG_* constant;
; tests/emulator/test_16bit_ability_lists.py checks the two match.

MACRO ability_flag_list ; label, flag name
	dba \1
	dw AFLAG_\2
ENDM

AbilityFlagLists:
	ability_flag_list MoldBreakerPokemon,     MoldBreaker
	ability_flag_list UnawarePokemon,         Unaware
	ability_flag_list GaleWingsPokemon,       GaleWings
	ability_flag_list UltimatePokemon,        Ultimate
	ability_flag_list ScrappyPokemon,         Scrappy
	ability_flag_list RivalryPokemon,         Rivalry
	ability_flag_list SheerForcePokemon,      SheerForce
	ability_flag_list AnalyticPokemon,        Analytic
	ability_flag_list MultiscalePokemon,      Multiscale
	ability_flag_list TintedLensPokemon,      TintedLens
	ability_flag_list SolidRockPokemon,       SolidRock
	ability_flag_list FurCoatPokemon,         FurCoat
	ability_flag_list CritGuardPokemon,       CritGuard
	ability_flag_list SuperLuckPokemon,       SuperLuck
	ability_flag_list PranksterPokemon,       Prankster
	ability_flag_list SharpnessPokemon,       Sharpness
	ability_flag_list BallisticsPokemon,      Ballistics
	ability_flag_list IronFistPokemon,        IronFist
	ability_flag_list StrongJawPokemon,       StrongJaw
	ability_flag_list HugePowerPokemon,       HugePower
	ability_flag_list PillowFortPokemon,      PillowFort
	ability_flag_list ChrysalisHidePokemon,   ChrysalisHide
	ability_flag_list Core_ResiliencePokemon, Resilience
	ability_flag_list TypeSyncPokemon,        TypeSync
	ability_flag_list MagicGuardPokemon,      MagicGuard
	ability_flag_list RecoveryPokemon,        Recovery
	ability_flag_list PoisonHealPokemon,      PoisonHeal
	ability_flag_list SpeedBoostPokemon,      SpeedBoost
	ability_flag_list TenacityPokemon,        Tenacity
	ability_flag_list UnburdenPokemon,        Unburden
	ability_flag_list HarvestPokemon,         Harvest
	ability_flag_list SturdyPokemon_AI,       Sturdy
	ability_flag_list GroundedPokemon,        Grounded
	ability_flag_list NoGuardPokemon,         NoGuard
	ability_flag_list RoughSkinPokemon_AI,    RoughSkin
.End
	assert (AbilityFlagLists.End - AbilityFlagLists) / 5 == NUM_AFLAGS, "a flag without its list"

AbilityCacheOn::
; Start a decision: no species is worked out yet. Preserves bc, de, hl.
	push hl
	push bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wAbilityFlags)
	ldh [rSVBK], a
	ld hl, wAbilityFlags
	ld bc, AFLAG_PAGES * $100
	xor a
	call ByteFill
	pop af
	ldh [rSVBK], a
	ld a, 1
	ld [wAbilityCacheOn], a
	pop bc
	pop hl
	ret

WorkOutAbilityFlags::
; (IsInSpeciesList, newfarcall) c = species ID: its bit for every list of
; AbilityFlagLists, from the lists themselves, then marked worked out on every
; page. Preserves a, bc, de, hl.
	push af
	push bc
	push de
	push hl
	xor a
	ld [wAbilityCacheOn], a ; (the lists are searched as usual meanwhile)
	ld hl, AbilityFlagLists
	ld b, NUM_AFLAGS
.loop
	push bc
	ld a, [hli]
	ld d, a ; the list's bank
	ld a, [hli]
	ld e, a
	ld a, [hli]
	push hl
	ld h, a
	ld l, e
	ld a, c
	call .search
	pop hl
	jr nc, .next
	; set its bit: the marker's low byte (shifted back up), on its page
	ld a, [hli]
	add a
	ld e, a
	ld a, [hld]
	add HIGH(wAbilityFlags) - AFLAG_MARKER
	ld d, a
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wAbilityFlags)
	ldh [rSVBK], a
	push hl
	ld h, d
	ld l, c
	ld a, [hl]
	or e
	ld [hl], a
	pop hl
	ld a, b
	ldh [rSVBK], a
.next
	inc hl
	inc hl
	pop bc
	dec b
	jr nz, .loop

	; worked out, on every page
	ldh a, [rSVBK]
	ld b, a
	ld a, BANK(wAbilityFlags)
	ldh [rSVBK], a
	ld h, HIGH(wAbilityFlags)
	ld l, c
	ld e, AFLAG_PAGES
.done
	set 0, [hl]
	inc h
	dec e
	jr nz, .done
	ld a, b
	ldh [rSVBK], a
	ld a, 1
	ld [wAbilityCacheOn], a
	pop hl
	pop de
	pop bc
	pop af
	ret

.search
; carry if species a is in list d:hl (bank 0: a ROM0 list)
	inc d
	dec d
	jmp nz, IsInFarSpeciesList
	jmp IsInSpeciesList