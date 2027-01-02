MACRO turn_end_entry
; \1 = WEATHER_* it needs (or ANY_WEATHER), \2 = activation, \3 = SILENT (optional)
	IF _NARG > 2
	db TURN_END_SILENT, \1
	ELSE
	db 0, \1
	ENDC
	dw \2
ENDM

DEF TURN_END_SILENT EQU %10

DEF ANY_WEATHER EQU -1

TurnEndAbilityTable:
	turn_end_entry ANY_WEATHER,       Recovery_Activate
	turn_end_entry ANY_WEATHER,       SpeedBoost_Activate
	turn_end_entry WEATHER_RAIN,      Hydration_Activate, SILENT
	turn_end_entry WEATHER_SNOW,      IceBody_Activate, SILENT
	turn_end_entry WEATHER_RAIN,      RainDish_Activate, SILENT
	turn_end_entry WEATHER_SANDSTORM, SandBody_Activate, SILENT
	turn_end_entry ANY_WEATHER,       Tenacity_Activate
	turn_end_entry WEATHER_SUN,       Photosynthesis_Activate, SILENT
	turn_end_entry ANY_WEATHER,       Harvest_Activate
	assert (@ - TurnEndAbilityTable) / 4 == NUM_TURN_END_ABILITIES

TurnEndAbilities:
; Run turn-end abilities for both sides in canonical ability-ID order,
; ties broken by link battle order (first side before second side).
; SentOutThisTurn is checked at most once per side, only if that side has
; a turn-end ability.
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	ld a, 0 ; no-optimize a = 0 (flags used): player first
	jr nz, .got_first
	inc a ; enemy first
.got_first
	push af ; save first side (0 or 1)
	xor 1
	call .PrepareSide ; hl = second side's ab1, a = count (0 or 4)
	ld c, a
	ld d, h
	ld e, l
	pop af
	push af ; keep first side on stack
	push de
	push bc
	call .PrepareSide ; hl = first side's ab1, a = count (0 or 4)
	pop bc
	pop de
	ld b, a

.merge_loop
	; advance hl to next first-side turn-end ability (or b == 0)
.skip_first
	ld a, b
	and a
	jr z, .first_end
	ld a, [hl]
	call .in_range
	jr c, .got_first_ab
	inc hl
	dec b
	jr .skip_first
.first_end
	ld a, $ff
.got_first_ab
	push af ; first_ab

	; advance de to next second-side turn-end ability (or c == 0)
.skip_second
	ld a, c
	and a
	jr z, .second_end
	ld a, [de]
	call .in_range
	jr c, .got_second_ab
	inc de
	dec c
	jr .skip_second
.second_end
	ld a, $ff
.got_second_ab
	push hl
	ld hl, sp + 3 ; first_ab
	cp [hl] ; second_ab - first_ab: carry iff second_ab < first_ab
	pop hl
	jr c, .run_second
	; first_ab <= second_ab: if first_ab == $ff, both done!
	pop af ; first_ab
	inc a
	jr z, .done
	dec a
	inc hl
	dec b
	push hl
	ld hl, sp + 3 ; first side (saved af on stack)
	ld h, [hl]
	ld a, h
	ldh [hBattleTurn], a
	pop hl
	; reload first_ab from [hl - 1]
	dec hl
	ld a, [hli]
	jr .do_run

.run_second
	pop af ; discard first_ab
	ld a, [de]
	inc de
	dec c
	push af ; save second_ab
	push hl
	ld hl, sp + 5 ; first side
	ld a, [hl]
	xor 1
	ldh [hBattleTurn], a
	pop hl
	pop af ; restore second_ab

.do_run
	push hl
	push de
	push bc
	call .RunEntry
	pop bc
	pop de
	pop hl
	jr .merge_loop

.done
	pop af ; first side
	ret

.PrepareSide:
; In: a = side (0 player, 1 enemy).
; Out: hl = side's ab1 pointer, a = MAX_SPECIES_ABILITIES if eligible, else 0.
	ldh [hBattleTurn], a
	call GetAttackerAbilityCache
	inc hl ; cat_hi
	bit ABCAT_TURN_END_F, [hl]
	inc hl ; ab1
	ld a, 0 ; no-optimize a = 0 (flags used)
	ret z
	push hl
	farcall SentOutThisTurn
	pop hl
	ld a, 0 ; no-optimize a = 0 (flags used)
	ret nz
	ld a, MAX_SPECIES_ABILITIES
	ret

.in_range:
	cp ABILITY_TURN_END_FIRST
	jr c, .no_range
	cp ABILITY_TURN_END_FIRST + NUM_TURN_END_ABILITIES
	jr nc, .no_range
	scf
	ret
.no_range
	and a
	ret

.RunEntry:
; In: a = ABILITY_* in turn-end range, hBattleTurn = side.
	sub ABILITY_TURN_END_FIRST
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl ; * 4
	ld bc, TurnEndAbilityTable
	add hl, bc
	ld a, [hli] ; flags
	ld b, a
	ld a, [hli] ; weather
	cp ANY_WEATHER
	jr z, .weather_ok
	ld c, a
	ld a, [wBattleWeather]
	cp c
	ret nz
.weather_ok
	bit 1, b ; TURN_END_SILENT
	jr z, .run_hl
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ret c
.run_hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

; handle boosted attack in engine/abilities/boosting_abilities.asm
HandleSolarPowerHPLoss:
; (activates the turn its mon is sent out too)
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	ret nz
	ldh a, [hSerialConnectionStatus]
	cp USING_EXTERNAL_CLOCK
	ld a, 0 ; no-optimize a = 0 (flags used)
	jr nz, .got_first
	inc a
.got_first
	push af
	call .Side
	pop af
	xor 1
.Side:
	ldh [hBattleTurn], a
	call GetAttackerAbilityCache
	ld e, ABILITY_SOLAR_POWER
	call CacheHasAbility
	ret nc
	jmp SolarPowerHPLoss_Activate

Recovery_Activate:
	call TurnEndAbility_AtMaxHP
	ret z
	ShowActivationOrEntryOrKOAbilityPopup RecoveryText
	ld hl, BattleText_TargetRegenerates
	call StdBattleTextbox
	; fallthrough

TurnEndAbility_HealSixteenth:
	farcall GetSixteenthMaxHP
	farcall SwitchTurnCore
	farjp RestoreHP

Photosynthesis_Activate:
	ld hl, PhotosynthesisText
	jr TurnEndAbility_HealWithText

IceBody_Activate:
	ld hl, IceBodyText
	jr TurnEndAbility_HealWithText

RainDish_Activate:
	ld hl, RainDishText
	jr TurnEndAbility_HealWithText

SandBody_Activate:
	ld hl, SandBodyText
	; fallthrough

TurnEndAbility_HealWithText:
; Unless the current side's mon is at max HP: heal 1/16 of it, then text hl.
	push hl
	call TurnEndAbility_AtMaxHP
	jr z, .done
	call TurnEndAbility_HealSixteenth
	pop hl
	jmp StdBattleTextbox

.done
	pop hl
	ret

TurnEndAbility_AtMaxHP:
; z if the current side's (hBattleTurn) mon is at max HP
	ld hl, wBattleMonHP
	ldh a, [hBattleTurn]
	and a
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	cp b
	ret nz
	ld a, [hl]
	cp c
	ret

TurnEndAbility_CureStatus:
; Cure the current side's mon's status and work its stats out again; z if it
; had none.
	ld a, BATTLE_VARS_STATUS
	call GetBattleVarAddr
	and a
	ret z
	ld [hl], 0
	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVarAddr
	res SUBSTATUS_TOXIC, [hl]
	farcall CalcPokemonStats
	or 1
	ret

Hydration_Activate:
	call TurnEndAbility_CureStatus
	ret z
	ld hl, HydrationHealingText
	jmp StdBattleTextbox

Tenacity_Activate:
	call BattleRandom
	cp 33 percent + 1
	ret nc ; 1/3 chance
	ld a, BATTLE_VARS_STATUS
	call GetBattleVar
	and a
	ret z
	ShowActivationOrEntryOrKOAbilityPopup TenacityText
	call TurnEndAbility_CureStatus
	ld hl, TenacityHealingText
	jmp StdBattleTextbox

SpeedBoost_Activate:
	ShowActivationOrEntryOrKOAbilityPopup SpeedBoostText
	ld b, SPEED
	farcall BattleCommand_StatUp
	farjp BattleCommand_StatUpMessage

; ========================
; === Ability: Harvest ===
; ========================
RecordHarvestBerry::
; Item a, a Berry or not, was just used up by the other side's mon (not
; hBattleTurn's: see ConsumeHeldItem). Remember it if it's a Berry.
; Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld hl, HarvestBerries
	call IsInByteArray
	jr nc, .done
	ld b, a
	ld hl, wHarvestBerries
	ldh a, [hBattleTurn]
	and a
	jr nz, .got_side ; the enemy's turn: the player's mon used it
	inc hl
.got_side
	ld [hl], b
.done
	jmp PopBCDEHL

HarvestBerries:
	db BERRY
	db GOLD_BERRY
	db SILVER_BERRY
	db MYSTERYBERRY
	db MIRACLEBERRY
	db PSNCUREBERRY
	db PRZCUREBERRY
	db BURNT_BERRY
	db ICE_BERRY
	db BITTER_BERRY
	db MINT_BERRY
	db -1 ; end

Harvest_Activate:
; If the mon used a Berry and holds nothing now, regrow it: 50%, or always
; in the sun.
	ld hl, wHarvestBerries
	ld de, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_side
	inc hl
	ld de, wEnemyMonItem
.got_side
	ld a, [hl]
	and a
	ret z ; no Berry used
	ld a, [de]
	and a
	ret nz ; holding something
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .regrow
	call BattleRandom ; (link battles stay in sync)
	cp 50 percent
	ret nc

.regrow
	push hl
	push de
	ShowActivationOrEntryOrKOAbilityPopup HarvestText, KEEP
	pop de
	pop hl
	ret c ; suppressed by Neutralizing Gas
	ld a, [hl]
	ld [de], a
	ld [hl], 0
	ld [wNamedObjectIndex], a
	ld b, a
	; and in the party (not a wild mon's)
	ldh a, [hBattleTurn]
	and a
	ld hl, wPartyMon1Item
	ld a, [wCurBattleMon]
	jr z, .got_party
	ld a, [wBattleMode]
	dec a
	jr z, .regrown ; wild
	ld hl, wOTPartyMon1Item
	ld a, [wCurOTMon]
.got_party
	push bc
	call GetPartyLocation
	pop bc
	ld [hl], b
.regrown
	call GetItemName
	call RefreshBattleHuds
	ld hl, HarvestBattleText
	jmp StdBattleTextbox

SolarPowerHPLoss_Activate:
	ShowOncePerSendOutPopup SEND_OUT_POPUP_SOLAR_POWER_HP_LOSS, SolarPowerHPLossText
	; subtract 1/8 max hp end of each turn
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	ld hl, SolarPowerBattleText
	jmp StdBattleTextbox

; =============================
; === Ability: Poison Heal ===
; =============================
PoisonHeal::
; Called by ResidualDamage for a poisoned mon (hBattleTurn). If it has Poison
; Heal, it heals instead of losing HP: 1/8 of its max HP, or with Toxic the
; amount it would have lost (Toxic's counter still goes up). Return carry
; then, so no poison damage is done.
	call GetCurrentMon
	ld hl, PoisonHealPokemon
	call IsInAbilityListNG
	ret nc

	ld a, BATTLE_VARS_SUBSTATUS5
	call GetBattleVar
	bit SUBSTATUS_TOXIC, a
	jr nz, .toxic
	farcall GetEighthMaxHP
	jr .got_amount

.toxic
	ld hl, wPlayerToxicCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_count
	ld hl, wEnemyToxicCount
.got_count
	inc [hl]
	push hl
	farcall GetSixteenthMaxHP
	pop hl
	ld a, [hl]
	ld hl, 0
.add
	add hl, bc
	dec a
	jr nz, .add
	ld b, h
	ld c, l
.got_amount
	push bc
	call TurnEndAbility_AtMaxHP
	pop bc
	jr z, .done ; nothing to heal, but no damage either
	push bc
	farcall EmptyBattleTextbox ; clear the last move's text first
	ShowActivationOrEntryOrKOAbilityPopup PoisonHealText
	farcall SwitchTurnCore
	pop bc
	farcall RestoreHP ; heals the other side's (hBattleTurn's original) mon
	farcall SwitchTurnCore
	ld hl, PoisonHealBattleText
	call StdBattleTextbox
.done
	scf
	ret

IsPoisonHealSpecies::
; Carry if species a has Poison Heal (for the AI). Preserves bc, de, hl.
	push de
	ld e, ABILITY_POISON_HEAL
	call SpeciesHasActiveAbility
	pop de
	ret

IsHarvestSpecies::
; Carry if species a has Harvest (not suppressed by Neutralizing Gas; for
; the AI). Preserves bc, de, hl.
	push de
	ld e, ABILITY_HARVEST
	call SpeciesHasActiveAbility
	pop de
	ret

HarvestHasBerry::
; For the AI: carry if side a's mon (0: player, 1: enemy) has Harvest (not
; suppressed) and a Berry for it: one it holds, or one it used up.
; Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld c, a
	and a
	ld a, [wBattleMonSpecies]
	jr z, .got_species
	ld a, [wEnemyMonSpecies]
.got_species
	ld e, ABILITY_HARVEST
	call SpeciesHasActiveAbility
	jr nc, .done
	ld hl, wHarvestBerries
	ld a, c
	and a
	ld a, [wBattleMonItem]
	jr z, .got_item
	inc hl
	ld a, [wEnemyMonItem]
.got_item
	and a
	jr z, .used
	ld hl, HarvestBerries
	call IsInByteArray
	jr .done
.used
	ld a, [hl]
	and a
	jr z, .done ; (no carry)
	scf
.done
	jmp PopBCDEHL

IsSpeedBoostSpecies::
; Carry if species a has Speed Boost (and Neutralizing Gas doesn't suppress
; it; for the AI). Preserves bc, de, hl.
	push de
	ld e, ABILITY_SPEED_BOOST
	call SpeciesHasActiveAbility
	pop de
	ret

PoisonHealText: db "Poison Heal@"

RecoveryText: db "Recovery@"
SpeedBoostText: db "Speed Boost@"
HarvestText:    db "Harvest@"
TenacityText: db "Tenacity@"
SolarPowerHPLossText: db "SolarPower@"

SolarPowerHPLossPokemon:
INCLUDE "data/abilities/weather_abilities/solar_power_mons.asm" ; (the battle's list)

INCLUDE "data/abilities/recovery_abilities/recovery_mons.asm"
HydrationPokemon:
INCLUDE "data/abilities/weather_abilities/hydration_mons.asm"
IceBodyPokemon:
INCLUDE "data/abilities/weather_abilities/ice_body_mons.asm"
RainDishPokemon:
INCLUDE "data/abilities/weather_abilities/rain_dish_mons.asm"
SandBodyPokemon:
INCLUDE "data/abilities/weather_abilities/sand_body_mons.asm"
INCLUDE "data/abilities/recovery_abilities/tenacity_mons.asm"
PhotosynthesisPokemon:
INCLUDE "data/abilities/weather_abilities/photosynthesis_mons.asm"
INCLUDE "data/abilities/recovery_abilities/poison_heal_mons.asm"
