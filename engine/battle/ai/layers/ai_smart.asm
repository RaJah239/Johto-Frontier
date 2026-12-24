AI_Smart:
; Context-specific scoring.

	ld hl, wEnemyAIMoveScores
	ld de, wEnemyMonMoves
	ld b, NUM_MOVES + 1
.checkmove
	dec b
	ret z

	ld a, [de]
	inc de
	and a
	ret z

	push de
	push bc
	push hl
	call AIGetEnemyMove

	pop hl
	push hl
	call AI_Smart_GaleWings
	pop hl
	push hl
	call AI_Smart_MagicBounceSecondary
	pop hl
	push hl
	call AI_Smart_ContactRecoil

; those may load other moves (AIHasMoveEffect...): reload this one
	pop hl
	pop bc
	pop de
	push de
	push bc
	push hl
	dec de
	ld a, [de]
	call AIGetEnemyMove

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld hl, AI_Smart_EffectHandlers
	ld de, 3
	call IsInArray

	inc hl
	jr nc, .nextmove

	ld a, [hli]
	ld e, a
	ld d, [hl]

	pop hl
	push hl

; Dispatch with hl pointing to this move's score. The handler's ret lands
; at .nextmove, which restores the loop registers and advances one slot.
	ld bc, .nextmove
	push bc

	push de
	ret

.nextmove
	pop hl
	pop bc
	pop de
	inc hl
	jr .checkmove

AI_Smart_EffectHandlers:
	dbw EFFECT_SLEEP,            AI_Smart_Sleep
	dbw EFFECT_EXPLOSION,        AI_Smart_Explosion
	dbw EFFECT_DREAM_EATER,      AI_Smart_DreamEater
	dbw EFFECT_EVASION_UP,       AI_Smart_EvasionUp
	dbw EFFECT_ALWAYS_HIT,       AI_Smart_AlwaysHit
	dbw EFFECT_ACCURACY_DOWN,    AI_Smart_AccuracyDown
	dbw EFFECT_ATTACK_DOWN,      AI_Smart_AttackDown
	dbw EFFECT_TICKLE,           AI_Smart_AttackDown
	dbw EFFECT_ATTACK_DOWN_2,    AI_Smart_AttackDown
	dbw EFFECT_DEFENSE_DOWN,     AI_Smart_DefenseDown
	dbw EFFECT_DEFENSE_DOWN_2,   AI_Smart_DefenseDown
	dbw EFFECT_SPEED_DOWN_2,     AI_Smart_SpeedDown
	dbw EFFECT_RESET_STATS,      AI_Smart_ResetStats
	dbw EFFECT_FORCE_SWITCH,     AI_Smart_ForceSwitch
	dbw EFFECT_HEAL,             AI_Smart_Heal
	dbw EFFECT_SLACK_OFF,        AI_Smart_Heal
	dbw EFFECT_TOXIC,            AI_Smart_Toxic
	dbw EFFECT_LIGHT_SCREEN,     AI_Smart_LightScreen
	dbw EFFECT_SUPER_FANG,       AI_Smart_SuperFang
	dbw EFFECT_TRAP_TARGET,      AI_Smart_TrapTarget
	dbw EFFECT_CONFUSE,          AI_Smart_Confuse
	dbw EFFECT_SP_DEF_UP_2,      AI_Smart_SpDefenseUp2
	dbw EFFECT_REFLECT,          AI_Smart_Reflect
	dbw EFFECT_PARALYZE,         AI_Smart_Paralyze
	dbw EFFECT_SPEED_DOWN_HIT,   AI_Smart_SpeedDownHit
	dbw EFFECT_SUBSTITUTE,       AI_Smart_Substitute
	dbw EFFECT_HYPER_BEAM,       AI_Smart_HyperBeam
	dbw EFFECT_LEECH_SEED,       AI_Smart_LeechSeed
	dbw EFFECT_DISABLE,          AI_Smart_Disable
	dbw EFFECT_COUNTER,          AI_Smart_Counter
	dbw EFFECT_ENCORE,           AI_Smart_Encore
	dbw EFFECT_PAIN_SPLIT,       AI_Smart_PainSplit
	dbw EFFECT_SLEEP_TALK,       AI_Smart_SleepTalk
	dbw EFFECT_SNORE,            AI_Smart_Snore
	dbw EFFECT_FAKE_OUT,         AI_Smart_FakeOut
	dbw EFFECT_DESTINY_BOND,     AI_Smart_DestinyBond
	dbw EFFECT_FLAIL,            AI_Smart_Flail
	dbw EFFECT_SPITE,            AI_Smart_Spite
	dbw EFFECT_HEAL_BELL,        AI_Smart_HealBell
	dbw EFFECT_PRIORITY_HIT,     AI_Smart_PriorityHit
	dbw EFFECT_THIEF,            AI_Smart_Thief
	dbw EFFECT_MEAN_LOOK,        AI_Smart_MeanLook
	dbw EFFECT_CURSE,            AI_Smart_Curse
	dbw EFFECT_PROTECT,          AI_Smart_Protect
	dbw EFFECT_FORESIGHT,        AI_Smart_Foresight
	dbw EFFECT_PERISH_SONG,      AI_Smart_PerishSong
	dbw EFFECT_AQUA_RING,        AI_Smart_AquaRing
	dbw EFFECT_SNATCH,           AI_Smart_Snatch
	dbw EFFECT_SANDSTORM,        AI_Smart_Sandstorm
	dbw EFFECT_ROLLOUT,          AI_Smart_Rollout
	dbw EFFECT_SWAGGER,          AI_Smart_Swagger
	dbw EFFECT_ATTRACT,          AI_Smart_Attract
	dbw EFFECT_BATON_PASS,       AI_Smart_BatonPass
	dbw EFFECT_PURSUIT,          AI_Smart_Pursuit
	dbw EFFECT_RAPID_SPIN,       AI_Smart_RapidSpin
	dbw EFFECT_WEATHER_HEAL,     AI_Smart_Heal
	dbw EFFECT_HIDDEN_POWER,     AI_Smart_HiddenPower
	dbw EFFECT_RAIN_DANCE,       AI_Smart_RainDance
	dbw EFFECT_SUNNY_DAY,        AI_Smart_SunnyDay
	dbw EFFECT_MIRROR_COAT,      AI_Smart_MirrorCoat
	dbw EFFECT_EARTHQUAKE,       AI_Smart_Earthquake
	dbw EFFECT_MAGNITUDE,        AI_Smart_Earthquake
	dbw EFFECT_GUST,             AI_Smart_Gust
	dbw EFFECT_SOLARBEAM,        AI_Smart_Solarbeam
	dbw EFFECT_THUNDER,          AI_Smart_Thunder
	dbw EFFECT_FLY,              AI_Smart_Fly
	dbw EFFECT_SNOW,             AI_Smart_Snow
	dbw EFFECT_FACADE,           AI_Smart_Facade
	dbw EFFECT_HEX,              AI_Smart_Hex
	dbw EFFECT_HURRICANE,        AI_Smart_Hurricane
	dbw EFFECT_BODY_PRESS,       AI_Smart_BodyPress
	dbw EFFECT_AVALANCHE,        AI_Smart_Avalanche
	dbw EFFECT_BRICK_BREAK,      AI_Smart_BrickBreak
	dbw EFFECT_PARALYZE_HIT,     AI_Smart_ParalyzeTarget
	dbw EFFECT_ACROBATICS,       AI_Smart_Acrobatics
	dbw EFFECT_TRICK,            AI_Smart_Trick
	dbw EFFECT_VENOSHOCK,        AI_Smart_Venoshock
	dbw EFFECT_DRAGON_DANCE,     AI_Smart_DragonDance
	dbw EFFECT_MYSTIC_DANCE,     AI_Smart_MysticDance
	dbw EFFECT_CALM_MIND,        AI_Smart_CalmMind
	dbw EFFECT_QUIVER_DANCE,     AI_Smart_QuiverDance
	dbw EFFECT_ATTACK_UP_2,      AI_Smart_SwordsDance
	dbw EFFECT_BELLY_DRUM,       AI_Smart_BellyDrum
	dbw EFFECT_SP_ATK_UP_2,      AI_Smart_NastyPlot
	dbw EFFECT_BULK_UP,          AI_Smart_BulkUp
	dbw EFFECT_BARRIER,          AI_Smart_Barrier
	dbw EFFECT_SPEED_UP_2,       AI_Smart_Agility
	dbw EFFECT_SPIKES,           AI_Smart_Spikes
	dbw EFFECT_STEALTH_ROCK,     AI_Smart_StealthRock
    dbw EFFECT_TOXIC_SPIKES,     AI_Smart_ToxicSpikes
    dbw EFFECT_STICKY_WEB,       AI_Smart_StickyWeb
    dbw EFFECT_FLINCH_HIT,       AI_Smart_Flinch
    dbw EFFECT_DOUBLE_FLINCH_HIT, AI_Smart_Flinch
    dbw EFFECT_DEFENSE_UP,       AI_Smart_LesserStatChange
    dbw EFFECT_FOCUS_ENERGY,     AI_Smart_LesserStatChange
    dbw EFFECT_SAFEGUARD,        AI_Smart_LesserStatChange
    dbw EFFECT_MIST,             AI_Smart_LesserStatChange
    dbw EFFECT_DEFENSE_CURL,     AI_Smart_LesserStatChange
    dbw EFFECT_DEFOG,            AI_Smart_Defog
    dbw EFFECT_TRICK_ROOM,       AI_Smart_TrickRoom
    dbw EFFECT_BURN,             AI_Smart_Burn
    dbw EFFECT_BURN_HIT,         AI_Smart_BurnTarget
    dbw EFFECT_TAUNT,            AI_Smart_Taunt
	dbw EFFECT_SUCKER_PUNCH,     AI_Smart_SuckerPunch
	dbw EFFECT_FURY_DRIVE,       AI_Smart_FuryDrive
	dbw EFFECT_RECOIL_HIT,       AI_Smart_RecoilHit
	dbw EFFECT_RECOIL_DEF_DN_HIT,AI_Smart_RecoilHit
	dbw EFFECT_FLARE_BLITZ,      AI_Smart_RecoilHit
	dbw EFFECT_RECOIL_PARA_HIT,  AI_Smart_RecoilHit
	dbw EFFECT_CLOSE_COMBAT,     AI_Smart_CloseCombat
	dbw EFFECT_SUPERPOWER,       AI_Smart_CloseCombat
	dbw EFFECT_SELF_SPATK_DN_2_HIT, AI_Smart_CloseCombat
	dbw EFFECT_KNOCK_OFF,        AI_Smart_KnockOff
	dbw EFFECT_GROWTH,           AI_Smart_Growth
	dbw EFFECT_WORK_UP,          AI_Smart_Growth
	dbw EFFECT_HIT_AND_SWITCH,   AI_Smart_HitAndSwitch
	dbw EFFECT_LEVEL_DAMAGE,     AI_Smart_StaticDamage
	dbw EFFECT_KINGS_SHIELD,     AI_Smart_KingsShield
	db -1 ; end

AI_Smart_KingsShield:
; discourage if a consecutive protection would fail
	ld a, [wEnemyProtectCount]
	and a
	jr nz, .discourage

; In defense mode, still protect an existing Substitute or gain recovery.
    ld a, [wEnemyDefLevel]
    cp BASE_STAT_LEVEL + 2
    jr c, .checkSetup
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .checkSetup
	call AI_ProtectGetsRecovery
	jr nc, .discourage

.checkSetup
; set up Substitute first when it is safe and protection is not healing us
	call AI_ShouldSetSubBeforeProtect
	jr c, .discourage
; protect our Substitute from the player's last damaging move
    ld a, [wEnemySubStatus4]
    bit SUBSTATUS_SUBSTITUTE, a
    jr z, .checkKO
    ld a, [wLastPlayerMove]
    and a
    jr z, .checkKO
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr nz, .massiveEncourage

.checkKO
; if we are here we are in attack stance
; can we ko the player, if not continue
    call CanAIKO
    jr nc, .checkSubstitute

; if we outspeed then just attack
    call DoesAIOutSpeedPlayer
    jr c, .discourage

.checkSubstitute
; if the player has Substitute in their moves then 50% chance to not use kings shield
    ld b, EFFECT_SUBSTITUTE
	call PlayerHasMoveEffect
	jr c, .50PercentDiscourage

.checkAttacking
; if the players last move was non-damaging, 50% chance to not use kings shield
    ld a, [wLastPlayerMove]
    and a
    jr z, .50PercentDiscourage
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
    and a
	jr nz, .massiveEncourage

.50PercentDiscourage
    call Random
    cp 50 percent
    jr c, .discourage

.massiveEncourage
; this must overcome encouragement from a potential ko
    jmp DoIt

.discourage
    inc [hl]
    inc [hl]
    inc [hl]
    ret

AI_ShouldSetSubBeforeProtect:
; Carry if a usable Substitute should take priority over protection.
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .no
	ld a, [wEnemyTauntCount]
	and a
	jr nz, .no
	call AICheckEnemyQuarterHP
	jr nc, .no
	call DoesEnemyHaveChoiceItem
	jr c, .no
	ldmove SUBSTITUTE
	call AI_HasUsableMove
	jr nc, .no
	call AI_ProtectGetsRecovery
	jr c, .no
	call DoesAIOutSpeedPlayer
	jr c, .yes
	call CanPlayerKO
	jr c, .no
.yes
	scf
	ret

.no
	and a
	ret

AI_HasUsableMove:
; a = move; carry if the enemy knows it and has PP. Preserve bc, de, hl.
	push hl
	push de
	push bc
	ld b, a
	ld hl, wEnemyMonMoves
	ld de, wEnemyMonPP
	ld c, NUM_MOVES
.loop
	ld a, [hli]
	cp b
	jr nz, .next
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .next
	ld a, [de]
	and PP_MASK
	jr nz, .yes
.next
	inc de
	dec c
	jr nz, .loop
	and a
	jr .done
.yes
	scf
.done
	pop bc
	pop de
	pop hl
	ret

AI_ProtectGetsRecovery:
; Carry if protecting will gain HP at the end of this turn.
	call AICheckEnemyMaxHP
	jr c, .no
	push hl
	push de
	push bc
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr nz, .yes
	ld a, [wEnemyMonStatus]
	bit PSN, a
	jr z, .turn_end
	ld hl, PoisonHealPokemon
	ld d, BANK(PoisonHealPokemon)
	call AI_IsEnemyInFarList
	jr c, .yes
.turn_end
; Held items and turn-end abilities wait until the turn after entry.
	ld a, [wCurOTMon]
	ld b, a
	ld a, [wEnemyTurnStartMon]
	cp b
	jr nz, .not_healing
	ld a, [wEnemyMonItem]
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_LEFTOVERS
	jr z, .yes
	ld hl, RecoveryPokemon
	ld d, BANK(RecoveryPokemon)
	call AI_IsEnemyInFarList
	jr c, .yes
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .rain
	cp WEATHER_SNOW
	jr z, .snow
	cp WEATHER_SANDSTORM
	jr z, .sand
	cp WEATHER_SUN
	jr nz, .not_healing
	ld hl, PhotosynthesisPokemon
	ld d, BANK(PhotosynthesisPokemon)
	jr .weather_ability
.rain
	ld hl, RainDishPokemon
	ld d, BANK(RainDishPokemon)
	jr .weather_ability
.snow
	ld hl, IceBodyPokemon
	ld d, BANK(IceBodyPokemon)
	jr .weather_ability
.sand
	ld hl, SandBodyPokemon
	ld d, BANK(SandBodyPokemon)
.weather_ability
	call AI_IsEnemyInFarList
	jr c, .yes
.not_healing
	and a
	jr .done

.yes
	scf
.done
	pop bc
	pop de
	pop hl
	ret
.no
	and a
	ret

AI_Smart_StaticDamage:
; don't use Seismic Toss on Ghost-types
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove SEISMIC_TOSS
	ret nz

	; unless it has Scrappy
	ld a, [wEnemyMonSpecies]
	newfarcall IsScrappyActiveSpecies
	ret c

	ld a, [wBattleMonType1]
	cp GHOST
	jr z, .discourage

	ld a, [wBattleMonType2]
	cp GHOST
	ret nz

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_HitAndSwitch:
; slightly prefer pivoting when the player can 2hko us,
; but we cannot 2hko them
	push hl
	farcall FindAliveEnemyMons
	pop hl
	ret c
	push hl
	farcall CheckAnyOtherAlivePartyMons
	pop hl
	ret z

	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove VOLT_SWITCH
	jr nz, .check_damage_race

; do not volt switch into ground-types
	ld a, [wBattleMonType1]
	cp GROUND
	jmp z, AIDiscourageMove
	ld a, [wBattleMonType2]
	cp GROUND
	jmp z, AIDiscourageMove

; do not volt switch into electric-immune ability target
	ld a, [wBattleMonSpecies]
	push hl
	push de
	push bc
	ld hl, GroundedPokemon_AI
	call IsInAbilityList
	pop bc
	pop de
	pop hl
	jmp c, AIDiscourageMove
	; fallthrough

.check_damage_race
	call CanPlayer2HKO
	ret nc
	call CanAI2HKO
	ret c
	dec [hl]
	ret

AI_Smart_Growth:
; (and Work Up) discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

; either attacking stat maxed: it has boosted enough, attack
	call IsAttackMaxed
	jmp c, StandardDiscourage
	call IsSpecialAttackMaxed
	jmp c, StandardDiscourage

.continue
; if player is asleep and is physical we should boost
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jmp nz, StandardEncourage

.not_asleep
; don't use if we are at risk of being KO'd, just attack them
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; encourage to +2 - strong encourage if player is physical
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StrongEncourage

.at_plus_2
; already 2HKOs: just attack (more boosts only give the player time)
	call CanAI2HKO
	jmp c, StandardDiscourage
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

; player not boosting much, stop at +2
	jmp StandardDiscourage

AI_Smart_KnockOff:
; don't knock off the item of an Unburden mon: it gets faster
	call AI_PlayerUnburdenItem
	jr c, AI_UnburdenDiscourage
; knock a Harvest mon's Berry off before it eats it: Harvest only regrows a
; Berry it ate
	ld a, [wBattleMonItem]
	and a
	jr z, .no_harvest
	xor a ; the player
	newfarcall HarvestHasBerry
	jr nc, .no_harvest
	dec [hl]
	dec [hl]
	ret
.no_harvest
; 80% chance to encourage this move if it can take the player's item (it
; hits harder then too): not Mail, nor from a Sticky Hold mon.
; Otherwise, discourage it.
	ld a, [wBattleMonItem]
	and a
	jr z, .discourage
	ld d, a
	ld [wNamedObjectIndex], a
	push hl
	farcall ItemIsMail
	pop hl
	jr c, .discourage
	ld a, [wBattleMonSpecies]
	push hl
	newfarcall IsStickyHoldSpecies ; engine/abilities/sticky_hold.asm
	pop hl
	jr c, .discourage

	call AI_80_20
	ret c
	dec [hl]
	ret

.discourage
	inc [hl]
	ret

AI_PlayerUnburdenItem:
; Carry if the player's mon has Unburden and holds an item (so losing it
; would raise its Speed). Preserves hl.
	ld a, [wBattleMonItem]
	and a
	ret z
	ld a, [wBattleMonSpecies]
	farjp IsUnburdenSpecies ; engine/abilities/unburden.asm

AI_UnburdenDiscourage:
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_CloseCombat:
; (and Superpower, Overheat...) 60% chance to discourage this move if enemy's
; HP is at least 50% (the stat drops cost it more), unless it KOs: then the
; drops don't matter.
	call AICheckEnemyHalfHP
	ret nc
	call CanAIMoveKO
	ret c
	call Random
	cp 39 percent + 1
	ret c
	inc [hl]
	ret

AI_Smart_RecoilHit:
; At half HP or less, discourage recoil unless Rock Head prevents it.
	call AICheckEnemyHalfHP
	ret c
	push hl
	ld a, [wEnemyMonSpecies]
	ld hl, RockHeadPokemon_AI
	call IsInAbilityList
	pop hl
	ret c
	inc [hl]
	ret

AI_Smart_FuryDrive:
; just use once before attacking
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardDiscourage

; discourage if enemy is paralyzed
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	jmp nz, StandardDiscourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage

; if players last move was sucker punch - 50% chance to boost
	ld a, [wLastPlayerMove]
	and a
	jr z, .notUsingSuckerPunch
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	cp EFFECT_SUCKER_PUNCH
	jr nz, .notUsingSuckerPunch
	call AI_50_50
	jr c, .skipKOCheck

.notUsingSuckerPunch
; don't use if we will be koed
; skip if player is asleep
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr nz, .skipKOCheck
; discourage if player can 2HKO and either has priority move or is >= +2 speed
	call CanPlayer2HKO
	jr nc, .checkSash
	call PlayerHasPriorityMove
	jmp c, StandardDiscourage
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardDiscourage

.checkSash
; is the weather sandstorm, if so don't skip ko check due to focus sash or sturdy (no mon with shell smash is immune to sandstorm)
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr z, .checkKO

; skip if we have sash/sturdy
	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .skipKOCheck

.checkKO
; consider OHKO, assuming we will outspeed after use
	call CanPlayerKO
	jmp c, StandardDiscourage

.skipKOCheck
; is the player behind a sub, then don't use, unless we have baton pass
	ld b, EFFECT_BATON_PASS
	call AIHasMoveEffect
	jr c, .skipSubCheck
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a	;check for substitute bit
	jmp nz, StandardDiscourage

.skipSubCheck
.encourage
; this needs to be enough to overcome encouragement from having a move that can KO
rept 12
    dec [hl]
endr
	ret

AI_Smart_SuckerPunch:
; if the players last move had no power - 50% chance to discourage.
	ld a, [wLastPlayerMove]
	and a
	jr z, .noPower
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jmp nz, AI_Smart_PriorityHit
.noPower
	call AI_50_50
	jmp c, AI_Smart_PriorityHit

rept 12
	inc [hl]
endr
	ret

AI_Smart_Taunt:
; if player is already taunted - discourage
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .discourage

; Oblivious can't be taunted
	ld a, [wBattleMonSpecies]
	newfarcall IsObliviousSpecies
	jmp c, AIDiscourageMove
; (Safeguard doesn't stop Taunt)

; if player can KO - discourage
	call ShouldAIBoost
	jr nc, .discourage

; if player is already set up - discourage
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .discourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .discourage

; if we can KO - discourage
	call CanAIKO
	jr c, .discourage

; if player has a setup move, status move, or healing move - encourage
	push hl
	ld hl, .TauntEffects
	call PlayerHasMoveEffectInList
	pop hl
	jr c, .encourage

; if players last move had 0 power - 50% chance to encourage
	ld a, [wLastPlayerMove]
	and a
	jr z, .maybe_encourage
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr nz, .discourage
.maybe_encourage
	call AI_50_50
	jr c, .encourage

; otherwise discourage
.discourage
	inc [hl]
	inc [hl]
	ret

.encourage
rept 12
	dec [hl]
endr
	ret

.TauntEffects:
; what Taunt is worth stopping
	db EFFECT_TAUNT
	db EFFECT_BULK_UP
	db EFFECT_CALM_MIND
	db EFFECT_CURSE
	db EFFECT_ATTACK_UP_2
	db EFFECT_BELLY_DRUM
	db EFFECT_SP_ATK_UP_2
	db EFFECT_SP_DEF_UP_2
	db EFFECT_SPEED_UP_2
	db EFFECT_DRAGON_DANCE
	db EFFECT_FURY_DRIVE
	db EFFECT_QUIVER_DANCE
	db EFFECT_MYSTIC_DANCE
	db EFFECT_BARRIER
	db EFFECT_GROWTH
	db EFFECT_WORK_UP
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db EFFECT_TOXIC
	db EFFECT_POISON
	db EFFECT_SLEEP
	db EFFECT_CONFUSE
	db EFFECT_SWAGGER
	db EFFECT_HEAL
	db EFFECT_SLACK_OFF
	db EFFECT_WEATHER_HEAL
	db EFFECT_LEECH_SEED
	db EFFECT_SUBSTITUTE
	db EFFECT_REFLECT
	db EFFECT_LIGHT_SCREEN
	db EFFECT_STEALTH_ROCK
	db EFFECT_SPIKES
	db EFFECT_TOXIC_SPIKES
	db EFFECT_STICKY_WEB
	db -1 ; end

AI_PlayerHasGuts:
; Carry if a burn or poison would power up the player's mon. Preserves hl.
	push hl
	ld a, [wBattleMonSpecies]
	call IsSpeciesSuppressed
	ccf
	jr nc, .done
	ld hl, GutsPokemon
	ld d, BANK(GutsPokemon)
	call IsInFarSpeciesList
.done
	pop hl
	ret

AI_Smart_Burn:
; discourage if it would fail
	newfarcall AI_StatusMoveFails ; engine/battle/ai/immune_moves.asm
	jr c, .discourage
	call AI_PlayerHasGuts
	jr c, .discourage

; strongly encourage if enemy is physical (a burn doesn't weaken Resilience's hits)
	call IsPlayerPhysicalOrSpecial
	ret nc
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	ret c

	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	ret

DEF AI_DEFOG_SCREENS EQU (1 << SCREENS_SAFEGUARD) | (1 << SCREENS_LIGHT_SCREEN) | (1 << SCREENS_REFLECT)
DEF AI_DEFOG_HAZARDS EQU (1 << SCREENS_SPIKES) | (1 << SCREENS_STEALTH_ROCK) | (1 << SCREENS_TOXIC_SPIKES) | (1 << SCREENS_STICKY_WEB)

AI_Smart_Defog:
; Defog clears both sides. Don't clear its own screens or Safeguard.
	ld a, [wEnemyScreens]
	and AI_DEFOG_SCREENS
	jmp nz, StandardDiscourage

; use if the player has a screen or Safeguard up
	ld a, [wPlayerScreens]
	and AI_DEFOG_SCREENS
	jmp nz, StandardEncourage

; otherwise only to clear hazards on its own side
	ld a, [wEnemyScreens]
	and AI_DEFOG_HAZARDS
	jmp z, StandardDiscourage

; that also clears its hazards on the player's side: only worth it then
; when the player has no other pokemon to switch in
	ld a, [wPlayerScreens]
	and AI_DEFOG_HAZARDS
	jmp z, StandardEncourage
	push hl
	call AICheckLastPlayerMon
	pop hl
	jmp z, StandardEncourage
	jmp StandardDiscourage

AI_Smart_LesserStatChange:
	call AICheckEnemyMaxHP
	jr nc, .discourage
	call ShouldAIBoost
	jr nc, .discourage

; check which stat this effect boosts
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_DEFENSE_UP
	jr z, .check_defense
	cp EFFECT_DEFENSE_CURL
	jr z, .check_defense
	cp EFFECT_FOCUS_ENERGY
	jr z, .check_focus_energy
	cp EFFECT_SAFEGUARD
	jr z, .check_safeguard
	cp EFFECT_MIST
	jr z, .check_mist
	ret

.check_defense
; at +2 Defense, only go higher if the player is boosting its Attack
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 2
	ret c
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	ret nc
	jmp StandardDiscourage

.check_focus_energy
; focus energy - don't use if already have focus energy
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_FOCUS_ENERGY, a
	jmp nz, StandardDiscourage
	ret

.check_safeguard
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	jmp nz, StandardDiscourage
	ret

.check_mist
	ld a, [wEnemyScreens]
	bit SCREENS_MIST, a
	jmp nz, StandardDiscourage
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_StealthRock:
; don't use if already up
	ld a, [wPlayerScreens]
	bit SCREENS_STEALTH_ROCK, a
	jmp nz, StandardDiscourage
	jr AI_Smart_Hazards

AI_Smart_ToxicSpikes:
; don't use if already up
	ld a, [wPlayerScreens]
	bit SCREENS_TOXIC_SPIKES, a
	jmp nz, StandardDiscourage
	jr AI_Smart_Hazards

AI_Smart_StickyWeb:
; don't use if already up
	ld a, [wPlayerScreens]
	bit SCREENS_STICKY_WEB, a
	jmp nz, StandardDiscourage
	jr AI_Smart_Hazards

AI_Smart_Spikes:
; don't use if already up
	ld a, [wPlayerScreens]
	bit SCREENS_SPIKES, a
	jmp nz, StandardDiscourage
	; fallthrough

AI_Smart_Hazards:
; don't use if player has only one pokemon left
	push hl
	call AICheckLastPlayerMon
	pop hl
	jmp z, StandardDiscourage

; nor if it would be knocked out first
	call DoesAIOutSpeedPlayer
	jr c, .in_time
	call CanPlayerKO
	jmp c, StandardDiscourage

.in_time
; no hurry if the player's mon has Rapid Spin or Defog (it costs it a turn)
	ld b, EFFECT_RAPID_SPIN
	call PlayerHasMoveEffect
	ret c
	ld b, EFFECT_DEFOG
	call PlayerHasMoveEffect
	ret c

; use otherwise
	jmp DoIt

AI_Smart_TrickRoom:
; not while it's up (that would end it), nor when it's faster already (it
; would become slower: paralysis only helps), nor when the player could KO
; it first (Trick Room moves last)
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage
	call DoesAIOutSpeedPlayer
	jmp c, StandardDiscourage
	call CanPlayerKO
	jmp c, StandardDiscourage
	jmp StandardEncourage

AI_SpeedBoostKOs:
; Carry if more Speed would let the enemy KO first: it can KO, it's slower
; (not because of Trick Room), and the player's mon has no priority move.
	ld a, [wTrickRoomCount]
	and a
	ret nz
	call CanAIKO
	ret nc
	call DoesAIOutSpeedPlayer
	ccf
	ret nc
	call PlayerHasPriorityMove
	ccf
	ret

AI_Smart_Agility:
; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage

; discourage if we are faster
	call DoesAIOutSpeedPlayer
	jmp c, StandardDiscourage

; discourage if enemy is paralyzed
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	jmp nz, StandardDiscourage

; discourage if we will be KOd
	call CanPlayerKO
	jmp c, StandardDiscourage

; if we can KO but are slower, and player has no priority move, encourage speed boost
	call AI_SpeedBoostKOs
	jmp c, StrongEncourage

; discourage if speed already at +2
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .encourage

; at +2 or higher - only go higher if player is also boosting speed
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

	jmp StandardDiscourage

.encourage
	jmp StrongEncourage

AI_Smart_Barrier:
; Defense and Sp. Def: discourage if neither can go higher
	call IsDefenseMaxed
	jr nc, .continue
	call IsSpecialDefenseMaxed
	jr c, .discourage

.continue
; don't boost if choice locked
	call DoesEnemyHaveChoiceItem
	jr c, .discourage

; if player outspeeds us and can ohko then don't use
	call DoesAIOutSpeedPlayer
	jr c, .check_level
	call CanPlayerKO
	jr c, .discourage

.check_level
; discourage at +2 unless the player is boosting its attacks too
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .encourage
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .discourage

; encourage enough to overcome encouragement to score a ko
.encourage
rept 12
    dec [hl]
endr
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_SpeedDown:
; discourage if enemy is immune to stat drops
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	jr c, .discourage

; never use if player has mist
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	jr nz, .discourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jr nz, .discourage

	call ShouldAIBoost
	jr nc, .discourage

	call DoesAIOutSpeedPlayer
	jr c, .discourage

	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_DefenseDown:
; discourage if enemy is immune to stat drops
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	jr c, .discourage

; never use if player has mist
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	jr nz, .discourage

	call ShouldAIBoost
	jr nc, .discourage

	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_AttackDown:
; discourage if enemy is immune to stat drops
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	jr c, .discourage

; never use if player has mist
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	jr nz, .discourage

	call ShouldAIBoost
	jr nc, .discourage

; discourage once the player is at -2 or lower
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL - 1
	jr c, .discourage

	call IsPlayerPhysicalOrSpecial
	jr nc, .discourage

	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_NastyPlot:
; discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

	call IsSpecialAttackMaxed
	jmp c, StandardDiscourage

; Deoxys should not use Nasty Plot against dark types
;	ld a, [wEnemyMonSpecies]
;	cp DEOXYS
;	jr nz, .notDeoxys
;	ld a, [wBattleMonType1]
;	cp DARK
;	jmp z, StandardDiscourage
;	ld a, [wBattleMonType2]
;	cp DARK
;	jmp z, StandardDiscourage

;.notDeoxys
; if we are boosted >=+2 and can 2hko, just attack
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .not_boosted
	call CanAI2HKO
	jmp c, StandardDiscourage

.not_boosted
; don't use if we are at risk of being KO'd, just attack them
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; encourage to +2
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StandardEncourage

; at +2 or higher
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

; player not boosting much, stop at +2
	jmp StandardDiscourage

AI_Smart_SwordsDance:
; discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

	call IsAttackMaxed
	jmp c, StandardDiscourage

; don't use if we are at risk of being KO'd, just attack them
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; encourage to +2
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StandardEncourage

; at +2 or higher
; already 2HKOs: just attack (more boosts only give the player time)
	call CanAI2HKO
	jmp c, StandardDiscourage
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

	jmp StandardDiscourage

AI_Smart_BellyDrum:
; Dismiss it at half HP or less (it fails). Else Swords Dance's reasoning, but
; not while the player could 2HKO it: paying half its HP would make that a KO.
	call AICheckEnemyHalfHP
	jmp nc, AIDiscourageMove
	call CanPlayer2HKO
	jmp c, StandardDiscourage
	jr AI_Smart_SwordsDance

AI_Smart_QuiverDance:
; discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

; maxed Sp. Atk: nothing left to gain, attack
	call IsSpecialAttackMaxed
	jmp c, StandardDiscourage

.should_boost
; if we can KO but are slower, and player has no priority move, encourage speed boost
	call AI_SpeedBoostKOs
	jmp c, StrongEncourage

	call ShouldAIBoost
	jmp nc, StandardDiscourage

; discourage if enemy is paralyzed
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	jmp nz, StandardDiscourage

; discourage if player speed is +2 or higher
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardDiscourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage

; encourage to +2
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StandardEncourage

; at +2 or higher
; already 2HKOs: just attack (more boosts only give the player time)
	call CanAI2HKO
	jmp c, StandardDiscourage
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

	jmp StandardDiscourage

AI_Smart_CalmMind:
; discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

; maxed Sp. Atk: nothing left to gain, attack (Sp. Def alone won't win it)
	call IsSpecialAttackMaxed
	jmp c, StandardDiscourage

.continue
; if player is asleep and is special, we should boost
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .not_asleep
	call IsPlayerPhysicalOrSpecial
	jmp nc, StandardEncourage

.not_asleep
; don't use if we are at risk of being KOd, just attack them
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; encourage to +2
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StandardEncourage

; at +2 or higher
; already 2HKOs: just attack (more boosts only give the player time)
	call CanAI2HKO
	jmp c, StandardDiscourage
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

; player not boosting much, stop at +2
	jmp StandardDiscourage

AI_Smart_MysticDance:
	call IsSpecialAttackMaxed
	jmp c, StandardDiscourage
	jr AI_Smart_SetupDance

AI_Smart_DragonDance:
	call IsAttackMaxed
	jmp c, StandardDiscourage
	; fallthrough

AI_Smart_SetupDance:
; discourage if player can KO at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

; if we can KO but are slower, and player has no priority move
	call AI_SpeedBoostKOs
	jmp c, StrongEncourage

; should boost
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; discourage if AI is paralyzed
	ld a, [wEnemyMonStatus]
	and 1 << PAR
	jmp nz, StandardDiscourage

; discourage if player speed is +2 or higher
	ld a, [wPlayerSpdLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardDiscourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage

; discourage if player's level is >10 higher than AI
	ld a, [wBattleMonLevel]
	ld b, a
	ld a, [wEnemyMonLevel]
	add 10
	cp b
	jmp c, StandardDiscourage

; prioritize Dragon Dance & Mystic Dance with other boosting moves
	ld b, EFFECT_GROWTH
	call AIHasMoveEffect
	jr c, .use_first

	ld b, EFFECT_BULK_UP
	call AIHasMoveEffect
	jr c, .use_first

	ld b, EFFECT_ATTACK_UP_2
	call AIHasMoveEffect
	jr nc, .normal_encourage


.use_first
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 1
	jmp c, StrongEncourage
	jmp StandardDiscourage

.normal_encourage
; encourage to +2 (the stat it hits with: the other one stays at 0)
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .boosted
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp c, StandardEncourage
.boosted
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	jmp StandardDiscourage

AI_Smart_Venoshock:
; Greatly encourage this move if the player is poisoned.
	ld a, [wBattleMonStatus]
	bit PSN, a
	ret z
	dec [hl]
	dec [hl]
	ret

AI_Smart_Thief:
; don't take the item of an Unburden mon: it gets faster
	call AI_PlayerUnburdenItem
	jmp c, AI_UnburdenDiscourage
AI_Smart_Acrobatics:
; Greatly encourage this move if the user does not have an item.
	ld a, [wEnemyMonItem]
	and a
	ret nz
	dec [hl]
	dec [hl]
	ret

AI_Smart_BurnTarget:
; Burn-hit moves (Flamethrower...) only burn as a side effect: they're never
; discouraged when the burn can't apply. A Kindle pokemon's Flamethrower
; always burns: strongly encourage it against a physical attacker.
	push hl
	call AI_EnemyHasKindle
	pop hl
	ret nc
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove FLAMETHROWER
	ret nz
	call IsPlayerPhysicalOrSpecial
	ret nc

; against Magic Bounce the status can't land on the player (it may bounce
; back: AI_Smart_MagicBounceSecondary scores that)
	newfarcall AI_PlayerHasMagicBounce ; engine/abilities/magic_bounce.asm
	ret c

; the player already has a status, a Substitute or Safeguard
	ld a, [wBattleMonStatus]
	and a
	ret nz
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	ret nz

; Fire types can't be burned
	ld a, [wBattleMonType1]
	cp FIRE
	ret z
	ld a, [wBattleMonType2]
	cp FIRE
	ret z

; nor Serenity pokemon, nor Leaf Guard pokemon in the sun
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop hl
	ret c
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	ret c

	dec [hl]
	dec [hl]
	dec [hl]
	ret

AI_Smart_ParalyzeTarget:
; against Magic Bounce the status can't land on the player (it may bounce
; back: AI_Smart_MagicBounceSecondary scores that)
	newfarcall AI_PlayerHasMagicBounce ; engine/abilities/magic_bounce.asm
	ret c

; if enemy is already statused - discourage
	ld a, [wBattleMonStatus]
	and a
	jr nz, .discourage

; never use if player has substitute
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .discourage

; never use if player has safeguard
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	jr nz, .discourage

; don't use against serenity pokemon as they are immune to status
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .discourage
; or Leaf Guard pokemon in the sun
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	jr c, .discourage
	ld a, [wBattleMonType1]
	cp ELECTRIC
	jr z, .discourage
	ld a, [wBattleMonType2]
	cp ELECTRIC
	jr z, .discourage

	; check specie
	push hl
	call AI_EnemyHasSureShock
	pop hl
	ret nc

	; check move
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove THUNDERBOLT
	ret nz

	; if slower
;	call AICompareSpeed
;	ret c

	; then use Thunderbolt first
	; since it always paralyzes
;	call AI_90_10
;	ret c
	jmp DoIt

.discourage
	; damaging moves (Thunderbolt, Thunderpunch...) only paralyze as a side
	; effect, so don't discourage them when the paralysis can't apply
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret nz
	inc [hl]
	ret

AI_Smart_BrickBreak:
; brick break
; 90% chance to greatly encourage this move if the player has LIGHT_SCREEN or REFLECT up.
	ld a, [wPlayerScreens]
	and (1 << SCREENS_LIGHT_SCREEN) | (1 << SCREENS_REFLECT)
	ret z
	call AI_90_10
	ret c
	dec [hl]
	dec [hl]
	ret

AI_Smart_BodyPress:
; Encourage this move if enemy's defense level is at least +1.
	ld a, [wEnemyDefLevel]
	cp BASE_STAT_LEVEL + 1
	ret c
	dec [hl]
	ret

AI_Smart_Avalanche:
; Avalanche doubles when it's hit first: 80% chance to encourage it when it's
; slower, the player's last move was an attack and it survives the hit.
; Discourage it when it's at 25% HP or less (it may not get to move).
	call AICheckEnemyQuarterHP
	jr nc, .discourage

	push hl
	call DoesAIOutSpeedPlayer
	pop hl
	ret c

	ld a, [wLastPlayerCounterMove]
	and a
	ret z
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	ret z

	push hl
	call CanPlayerKO
	pop hl
	ret c

	call AI_80_20
	ret c
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	ret

AI_Smart_Facade:
; Greatly encourage this move if the enemy has a status condition.

	ld a, [wEnemyMonStatus]
	and a
	ret z

	dec [hl]
	dec [hl]
	dec [hl]
	ret

AI_Smart_Hex:
; Greatly encourage this move if the player has a status condition.

	ld a, [wBattleMonStatus]
	and a
	ret z
	dec [hl]
	dec [hl]
	dec [hl]
	ret

AI_Smart_Sleep:
; don't use if there already is a status
; never use if player has substitute
; never use if player has safeguard
; don't use against serenity pokemon as they are immune to status
; greatly encourage sleep inducing moves if the enemy has either dream eater
; pokemon with bad dreams ability should prioritise sleep more
; (50% chance to greatly encourage them)

; don't use if there already is a status
	ld a, [wBattleMonStatus]
	and a
	jr nz, .discourage

; never use if player has substitute
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .discourage

; never use if player has safeguard
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	jr nz, .discourage

; don't use against serenity pokemon as they are immune to status
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .discourage
; or Leaf Guard pokemon in the sun
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	jr c, .discourage

; check if the move is Lovely Kiss
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove LOVELY_KISS
	jr z, .useMove

.notLovelyKiss
; greatly encourage sleep inducing moves
; if the enemy has either dream eater
	ld b, EFFECT_DREAM_EATER
	call AIHasMoveEffect
	jr c, .encourage50

; pokemon with bad dreams ability should prioritise sleep more
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, BadDreamsPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage50
; otherwise sleep that can land is left to the other layers (the matchup
; sim plays it out)
	ret

.discourage
    inc [hl]
    inc [hl]
    ret

.encourage50
	call AI_50_50
	ret c
.useMove
rept 12
    dec [hl]
endr
    ret

AI_Smart_Explosion:
; explosion
; never use against ghost types (unless it has Scrappy)
	ld a, [wEnemyMonSpecies]
	newfarcall IsScrappyActiveSpecies
	jr c, .not_ghost
	ld a, [wBattleMonType1]
	cp GHOST
	jr z, .discourage
	ld a, [wBattleMonType2]
	cp GHOST
	jr z, .discourage

.not_ghost
; unless this is the enemy's last Pokemon...
	push hl
	farcall FindAliveEnemyMons
	pop hl
	jr nc, .notlastmon

; ...greatly discourage this move unless this is the player's last pokemon too.
	push hl
	call AICheckLastPlayerMon
	pop hl
	jr nz, .discourage

.notlastmon
; don't use if player is behind a sub
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a	;check for substitute bit
	jr nz, .discourage

; don't use if player has protect (unless it protected itself last turn:
; Protect always fails twice in a row)
	ld a, [wPlayerProtectCount]
	and a
	jr nz, .protect_fails
	ld b, EFFECT_PROTECT
	call PlayerHasMoveEffect
	jr c, .discourage
.protect_fails

; don't use if player is faster and has - substitute, fly, dig
	call DoesAIOutSpeedPlayer
	jr c, .faster
	ld b, EFFECT_SUBSTITUTE
	call PlayerHasMoveEffect
	jr c, .discourage
	ld b, EFFECT_FLY
	call PlayerHasMoveEffect
	jr c, .discourage

.faster
; if enemy's HP is below 25% just boom
	call AICheckEnemyQuarterHP
	jr nc, .encourage

; use if we are about to be KOd
	call CanPlayerKO
	jr c, .encourage

.continue
; greatly discourage this move if enemy's HP is above 50%.
	call AICheckEnemyHalfHP
	jr c, .discourage

; if we are here we are below 1/2 hp and player is non boosted
; if we have no other move that can ko the player just boom

.encourage
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_EvasionUp:
; not into a knockout
	call CanPlayerKO
	jr c, .discourage

; encourage to +4 and discourage after
	ld a, [wEnemyEvaLevel]
	cp BASE_STAT_LEVEL + 4
	jr nc, .discourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret
.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

; Player is seeded.
; 50% chance to encourage this move.
; This would partly counter any previous discouragement.
AI_Smart_AlwaysHit:
; 80% chance to greatly encourage this move if either...

; ...enemy's accuracy level has been lowered three or more stages
	ld a, [wEnemyAccLevel]
	cp BASE_STAT_LEVEL - 2
	jr c, .encourage

; ...or player's evasion level has been raised two or more stages.
	ld a, [wPlayerEvaLevel]
	cp BASE_STAT_LEVEL + 2
	ret c

.encourage
	call AI_80_20
	ret c

	dec [hl]
	dec [hl]
	ret

AI_Smart_AccuracyDown:
; discourage if enemy is immune to stat drops
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	jr c, .discourage

; never use if player has mist
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	jr nz, .discourage

; discourage after player is at -3
	ld a, [wPlayerAccLevel]
	cp BASE_STAT_LEVEL - 2
	jr c, .discourage

; If player's HP is full...
	call AICheckPlayerMaxHP
	jr nc, .hp_mismatch_1

; ...and enemy's HP is above 50%...
	call AICheckEnemyHalfHP
	jr nc, .hp_mismatch_1

; ...greatly encourage this move if player is badly poisoned.
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .greatly_encourage

; ...70% chance to greatly encourage this move if player is not badly poisoned.
	call Random
	cp 70 percent
	jr nc, .not_encouraged

.greatly_encourage
	dec [hl]
	dec [hl]
	ret

.hp_mismatch_1

; Greatly discourage this move if player's HP is below 25%.
	call AICheckPlayerQuarterHP
	jr nc, .hp_mismatch_2

; If player's HP is above 25% but not full, 4% chance to greatly encourage this move.
	call Random
	cp 4 percent
	jr c, .greatly_encourage

; If player's HP is between 25% and 50%,...
	call AICheckPlayerHalfHP
	jr nc, .hp_mismatch_3

; If player's HP is above 50% but not full, 20% chance to greatly encourage this move.
	call AI_80_20
	jr c, .greatly_encourage
	jr .not_encouraged

; ...50% chance to greatly discourage this move.
.hp_mismatch_3
	call AI_50_50
	jr c, .not_encouraged

.hp_mismatch_2
	inc [hl]
	inc [hl]

; We only end up here if the move has not been already encouraged.
.not_encouraged
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .maybe_greatly_encourage

	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr nz, .encourage

; Discourage this move if enemy's evasion level is higher than player's accuracy level.
	ld a, [wEnemyEvaLevel]
	ld b, a
	ld a, [wPlayerAccLevel]
	cp b
	jr c, .discourage

; Greatly encourage this move if the player is in the middle of Rollout.

	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_ROLLOUT, a
	jr nz, .greatly_encourage

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

; Player is badly poisoned.
; 70% chance to greatly encourage this move.
; This would counter any previous discouragement.
.maybe_greatly_encourage
	call Random
	cp 31 percent + 1
	ret c

	dec [hl]
	dec [hl]
	ret

; Player is seeded.
; 50% chance to encourage this move.
; This would partly counter any previous discouragement.
.encourage
	call AI_50_50
	ret c

	dec [hl]
	ret

AI_Smart_ResetStats:
; Haze resets both sides' stat stages. Strongly encourage it when the player
; is up 2 or more boosts on it; discourage it when it would throw away boosts
; of its own worth as much; encourage it when its stats are at -2 or lower.
	push hl
	lb de, 0, 0 ; d = the player's boosts, e = the enemy's
	ld b, d ; b = how many of its stats are at -2 or lower
	ld hl, wPlayerAtkLevel
	ld c, NUM_LEVEL_STATS - 1 ; (not ABILITY)
.player_loop
	ld a, [hli]
	sub BASE_STAT_LEVEL
	jr c, .player_next
	add d
	ld d, a
.player_next
	dec c
	jr nz, .player_loop
	ld hl, wEnemyAtkLevel
	ld c, NUM_LEVEL_STATS - 1
.enemy_loop
	ld a, [hli]
	sub BASE_STAT_LEVEL
	jr nc, .enemy_boost
	cp -1
	jr z, .enemy_next ; only -1
	inc b
	jr .enemy_next
.enemy_boost
	add e
	ld e, a
.enemy_next
	dec c
	jr nz, .enemy_loop
	pop hl
	ld a, e
	cp d
	jr nc, .not_for_player
	ld a, d
	sub e
	cp 2
	jmp nc, StrongEncourage
.not_for_player
	ld a, e
	and a
	jmp nz, StandardDiscourage
	ld a, b
	and a
	jmp nz, StandardEncourage
	inc [hl]
	ret

AI_Smart_ForceSwitch:
; Whirlwind, Roar.

; never use on a Suction Cups mon
	ld a, [wBattleMonSpecies]
	newfarcall IsSuctionCupsSpecies
	jmp c, AIDiscourageMove

; don't use if player has only one pokemon left
	push hl
	call AICheckLastPlayerMon
	pop hl
	jr z, .discourage

; strongly encourage this move if any of the player's stats is at +2 or more:
; the switch throws the boosts away
	push hl
	ld hl, wPlayerAtkLevel
	ld c, NUM_LEVEL_STATS - 1 ; (not ABILITY)
.boost_loop
	ld a, [hli]
	cp BASE_STAT_LEVEL + 2
	jr nc, .boosted
	dec c
	jr nz, .boost_loop
	pop hl

; discourage if non-boosted player can 2HKO from current HP
	call CanPlayer2HKO
	jr c, .discourage

; encourage it when hazards on the player's side hit the switch-in
	ld a, [wPlayerScreens]
	and 1 << SCREENS_SPIKES | 1 << SCREENS_TOXIC_SPIKES | 1 << SCREENS_STEALTH_ROCK | 1 << SCREENS_STICKY_WEB
	ret z
	jmp StandardEncourage

.boosted
	pop hl
	jmp StrongEncourage

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

; ============================================================================
; AI_Smart_Heal
; Decides whether the AI should use a healing move.
; Output: modifies score at hl (negative = encourage, positive = discourage)
; ============================================================================
AI_Smart_Heal:
	; Don't use if choice-locked (Choice Band/Specs/Scarf)
	call DoesEnemyHaveChoiceItem
	jmp c, .discourage

	; If evasion boosted (+2 or more), be more willing to heal
	ld a, [wEnemyEvaLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .heal_below_half_max_HP

	; Rest needs special handling
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove REST
	jr nz, .not_rest_heal

	; Don't Rest if player can 3HKO from max HP
	; With Sleep Talk: only discourage if player can 1HKO (safer with Sleep Talk)
	ld b, EFFECT_SLEEP_TALK
	call AIHasMoveEffect
	jr c, .check_rest_1hko
	call CanPlayer3HKOMaxHP
	jmp c, .discourage
	jr .rest_checked

.check_rest_1hko
	call CanPlayerKO
	jr c, .discourage

.rest_checked
	; Rest cures status, and the 3HKO check above replaces the 2HKO one
	call AICheckEnemyMaxHP
	jr c, .discourage
	jr .check_gale_wings

.not_rest_heal
	; Don't heal at full HP
	call AICheckEnemyMaxHP
	jr c, .discourage

	; Don't heal once the toxic damage outpaces it (other heals don't cure
	; status): from 5/16 a turn on, as the switch layer counts it
	call IsAIToxified
	jr nc, .not_toxic
	ld a, [wEnemyToxicCount]
	cp 4
	jr nc, .discourage
.not_toxic

	; Don't heal if player can 2HKO from max HP (no point)
	call CanPlayer2HKOMaxHP
	jr c, .discourage

.check_gale_wings
	; Gale Wings: back to full HP, its Flying attacks have priority again
	call AI_Smart_GaleWingsHeal
	jr c, .encourage

	; --- Legendary-specific logic first (different thresholds) ---
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, AI_Smart_HealLegendaries
	call IsInSpeciesList
	pop hl
	jr c, .legendary_heal_check

	; Non-legendary: only consider healing if below 1/2 HP
	call AICheckEnemyHalfHP
	jr c, .discourage

	; --- Speed-based evaluation ---
	; a priority heal (Slack Off) goes first unless the player has a
	; priority attack too
	call AI_HealMovesFirst
	jr c, .ai_moves_first
	call DoesAIOutSpeedPlayer
	jr nc, .player_moves_first

.ai_moves_first
	; AI moves first: if player can KO, encourage heal
	call CanPlayerKO
	jr c, .encourage
	jr .check_quarter_max_hp

.player_moves_first
	; Player moves first: if its hit knocks us out, the heal never comes
	call CanPlayerKO
	jr c, .discourage
	; if player can 2HKO, encourage heal
	call CanPlayer2HKO
	jr c, .encourage

.check_quarter_max_hp
	; Always heal at 1/4 HP or below
	call AICheckEnemyQuarterHP
	jr nc, .encourage

	; Non-legendary above 1/4 HP but below 1/2: discourage
	jr .discourage

.heal_below_half_max_HP
	call AICheckEnemyHalfHP
	jr c, .discourage
	jr .encourage

.legendary_heal_check
	; Lugia/Ho-Oh/Mewtwo: heal below half HP
	call AICheckEnemyHalfHP
	jr c, .discourage
.encourage
	; Legendary: big encourage
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, AI_Smart_HealLegendaries
	call IsInSpeciesList
	pop hl
	jr nc, .normal_encourage

.big_encourage
rept 8
	dec [hl]
endr
.normal_encourage
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_HealMovesFirst:
; Carry if the heal in wEnemyMoveStruct has priority (Slack Off) and the
; player has no priority attack to match it: it heals before it's hit.
; Preserves hl.
	push hl
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld b, a
	farcall GetEnemyMovePriority_Far
	ld a, b
	cp BASE_PRIORITY + 1
	jr c, .no
	call PlayerHasPriorityMove
	ccf
	pop hl
	ret

.no
	pop hl
	and a
	ret

AI_Smart_Toxic:
; discourage if it would fail
	newfarcall AI_StatusMoveFails ; engine/battle/ai/immune_moves.asm
	jr c, .discourage

; never use if it would help the player
	call AI_PlayerHasGuts
	jr c, .discourage
	push hl
	ld a, [wBattleMonSpecies]
	ld hl, PoisonHealPokemon
	ld d, BANK(PoisonHealPokemon)
	call IsInFarSpeciesList
	pop hl
	jr c, .discourage

; never use against Pokemon with magic guard
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveMagicGuard
	jr c, .discourage

; don't use if player below 50% HP
	call AICheckPlayerHalfHP
	jr nc, .discourage

; encourage slightly if we get here
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_LeechSeed:
; leech seed
; never use against grass types
	ld a, [wBattleMonType1]
	cp GRASS
	jr z, .discourage
	ld a, [wBattleMonType2]
	cp GRASS
	jr z, .discourage

; don't use on foes twice our level
	ld a, [wBattleMonLevel]
	srl a
	ld b, a
	ld a, [wEnemyMonLevel]
	sub b
	jr c, .discourage

; never use against Pokemon with magic guard
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveMagicGuard
	jr c, .discourage

; don't use on already seeded player
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr nz, .discourage

; don't use if we will be ko'd
	call ShouldAIBoost
	jr nc, .discourage

; don't use if we can just 2hko the player
	call CanAI2HKO
	jr c, .discourage

; otherwise use
rept 5
	dec [hl]
endr
	ret

.discourage
	inc [hl]
	inc [hl]
	ret

AI_ScreenIsSafe:
; Carry if the enemy can afford the turn a screen takes: it isn't Choice
; locked, and the player can't KO it first (Focus Sash or Sturdy: not
; through them).
	call DoesEnemyHaveChoiceItem
	ccf
	ret nc
	call DoesEnemyHaveIntactFocusSashOrSturdy
	ret c
	call CanPlayerKO
	ccf
	ret

AI_Smart_LightScreen:
	call AI_ScreenIsSafe
	jmp nc, StandardDiscourage

; Light Screen halves special damage: only against a special attacker
	call IsPlayerPhysicalOrSpecial
	jmp nc, StandardEncourage
	jmp StandardDiscourage

AI_Smart_Reflect:
	call AI_ScreenIsSafe
	jmp nc, StandardDiscourage

; Reflect halves physical damage: only against a physical attacker
	call IsPlayerPhysicalOrSpecial
	jmp c, StandardEncourage
	jmp StandardDiscourage

AI_Smart_TrapTarget:
; wrap, fire spin, sand tomb, whirlpool

; 50% chance to discourage this move if the player is already trapped.
	ld a, [wPlayerWrapCount]
	and a
	jr nz, .discourage

; 50% chance to greatly encourage this move if player is either
; badly poisoned, in love, identified, stuck in Rollout, or has a Nightmare.
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .encourage

	ld a, [wPlayerSubStatus1]
	and 1 << SUBSTATUS_IN_LOVE | 1 << SUBSTATUS_ROLLOUT | 1 << SUBSTATUS_IDENTIFIED | 1 << SUBSTATUS_NIGHTMARE
	jr nz, .encourage

; Else, 50% chance to greatly encourage this move if it's the player's Pokemon first turn.
	ld a, [wPlayerTurnsTaken]
	and a
	jr z, .encourage

; 50% chance to discourage this move otherwise.
.discourage
	call AI_50_50
	ret c
	inc [hl]
	ret

.encourage
	call AICheckEnemyQuarterHP
	ret nc
	call AI_50_50
	ret c
	dec [hl]
	dec [hl]
	ret

AI_Smart_Confuse:
; never use against Pokemon immune to status
	ld a, [wBattleMonSpecies]
	push hl
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .discourage

; never use if player has substitute
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .discourage

; never use if player has safeguard
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	jr nz, .discourage

; discourage if already confused
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jr nz, .discourage

; encourage if the player is paralyzed
	ld a, [wBattleMonStatus]
	and 1 << PAR
	jr nz, .encourage

; 90% chance to discourage this move if player's HP is between 25% and 50%.
	call AICheckPlayerHalfHP
	ret c
	call AI_90_10
	jr c, .skipdiscourage
	inc [hl]

.skipdiscourage
; Discourage again if player's HP is below 25%.
	call AICheckPlayerQuarterHP
	ret c
	inc [hl]
	ret

.encourage
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	ret

AI_Smart_SpDefenseUp2:
; amnesia

	call ShouldAIBoost
	jr nc, .discourage

; Discourage this move if enemy's special defense level is higher than +2.
	ld a, [wEnemySDefLevel]
	cp BASE_STAT_LEVEL + 3
	jr nc, .discourage

; at +2 - only go higher if the player is boosting its special attack
	cp BASE_STAT_LEVEL + 2
	jr c, .continue
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .discourage

.continue
; greatly encourage this move if the player's Pokémon is Special-oriented
	call IsPlayerPhysicalOrSpecial
	jr nc, .encourage
	ret

.discourage
	inc [hl]
	ret

.encourage
rept 8
	dec [hl]
endr
	ret

AI_Smart_Fly:
; Fly, Dig

; discourage if player knows protect
	ld b, EFFECT_PROTECT
	call PlayerHasMoveEffect
	jr c, .discourage

; Greatly encourage this move if the player is
; flying or underground, and slower than the enemy.

	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret z

	call DoesAIOutSpeedPlayer
	jr nc, .discourage

	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_SuperFang:
; Discourage this move if player's HP is below 25%.

	call AICheckPlayerQuarterHP
	ret c
	inc [hl]
	ret

AI_Smart_Paralyze:
; thunder wave, stun spore

; discourage if it would fail
	newfarcall AI_StatusMoveFails ; engine/battle/ai/immune_moves.asm
	jr c, .discourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jr nz, .discourage

; encourage if enemy is slower than player.
; 50% chance to discourage otherwise
	call DoesAIOutSpeedPlayer
	jr c, .AIFaster
	; Resilience keeps its Speed
	ld a, [wBattleMonSpecies]
	call DoesPokemonHaveResilience
	jr c, .AIFaster

; Prioritize Thunder Wave and Stun Spore whenever the enemy is slower
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove THUNDER_WAVE
	jr z, .prioritize_tw_ss
	cpmove STUN_SPORE
	jr nz, .not_tw_ss_slower
.prioritize_tw_ss
	; (not when an attack knocks it out now: that's worth more)
	call CanAIKO
	jr c, .not_tw_ss_slower
	rept 20
	dec [hl]
	endr
	ret

.not_tw_ss_slower
; 50% to discourage if player knows sub
	ld b, EFFECT_SUBSTITUTE
	call PlayerHasMoveEffect
	jr c, .discourage50
	jr .checkEvasion

; if we are faster and either the player or us can 2HKO, discourage - otherwise discourage 50%
.AIFaster
	call CanPlayer2HKOMaxHP
	jr c, .discourage
	call CanAI2HKO
	jr c, .discourage
	jr .discourage50

.checkEvasion
; if player is evasive and we know an always hit move then discourage so we just attack
	ld a, [wPlayerEvaLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .encourage

	ld b, EFFECT_ALWAYS_HIT
	call AIHasMoveEffect
	jr c, .discourage

.encourage
; needs to overcome encouragement to attack
; no good reason not to paralyze
rept 12
	dec [hl]
endr
	ret

.discourage50
	call AI_50_50
	ret c
.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_SpeedDownHit:
; icy wind, bulldoze, pounce, rock tomb

; the guaranteed Speed drop would raise a Contrary mon's Speed instead
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies
	jmp c, StandardDiscourage

; never use while in trick room
	ld a, [wTrickRoomCount]
	and a
	jmp nz, StandardDiscourage

	call DoesAIOutSpeedPlayer
	ret c

	ld a, SPEED
	newfarcall AI_StatDropFails ; engine/battle/ai/immune_moves.asm
	jmp c, StandardDiscourage

	jmp StandardEncourage

AI_Smart_Substitute:
; don't sub if choice locked
	call DoesEnemyHaveChoiceItem
	jr c, .discourage

; Set up the Substitute before protecting when the combo is usable.
	ldmove PROTECT
	call AI_HasUsableMove
	jr c, .try_combo
	ldmove KINGS_SHIELD
	call AI_HasUsableMove
	jr nc, .usual_checks
.try_combo
	call AI_ShouldSetSubBeforeProtect
	jr c, .encourage

.usual_checks
; discourage if player will move first
	call DoesAIOutSpeedPlayer
	jr nc, .discourage

; if player has status moves then don't consider player damage
	push hl
	ld hl, .StatusEffects
	call PlayerHasMoveEffectInList
	pop hl
	jr c, .hasStatus

; if player can 3HKO from max hp the discourage sub
	call CanPlayer3HKOMaxHP
	jr c, .discourage
	jr .pastStatus

.hasStatus
; extra encourage at full hp
	call AICheckEnemyMaxHP
	jr nc, .pastStatus
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]

.pastStatus
; encourage at full hp
	call AICheckEnemyMaxHP
	jr c, .encourage

; if above 1/4 hp encourage if player is asleep or user has boosted evasion
	call AICheckEnemyQuarterHP
	jr nc, .discourage
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr nz, .encourage
	ld a, [wEnemyEvaLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage

; otherwise 50% to encourage if above half hp, discourage otherwise
	call AICheckEnemyHalfHP
	jr nc, .discourage
	call AI_50_50
	jr c, .discourage

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

.StatusEffects:
	db EFFECT_PARALYZE
	db EFFECT_SLEEP
	db EFFECT_TOXIC
	db EFFECT_POISON
	db EFFECT_CONFUSE
	db EFFECT_SWAGGER
	db EFFECT_BURN
	db EFFECT_LEECH_SEED
	db EFFECT_ACCURACY_DOWN
	db -1 ; end
AI_Smart_HyperBeam:
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, OverdrivePokemon_AI
	call IsInAbilityList
	pop hl
	ret c

; use it when it knocks the player out itself: no recharge turn then
	call CanAIMoveKO
	jmp c, DoIt

	call AICheckEnemyHalfHP
	jr c, .discourage

; 50% chance to encourage this move if enemy's HP is below 25%.
	call AICheckEnemyQuarterHP
	ret c
	call AI_50_50
	ret c
	dec [hl]
	ret

.discourage
; If enemy's HP is above 50%, discourage this move at random
	call Random
	cp 16 percent
	ret c
	inc [hl]
	call AI_50_50
	ret c
	inc [hl]
	ret

AI_Smart_Counter:
	call Random
	cp 10 percent + 1
	ret c

; encourage it when the player's last move was a physical attack
	ld a, [wLastPlayerCounterMove]
	and a
	ret z
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and ~TYPE_MASK
	cp PHYSICAL
	ret nz

rept 10
	dec [hl]
endr
	ret

AI_Smart_Encore:
; don't use if we are slower
	call DoesAIOutSpeedPlayer
	jr nc, .discourage

; don't use if we can be koed
	call ShouldAIBoost
	jr nc, .discourage

; don't use if player already encored
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr nz, .discourage

; don't use if no last move recorded
	ld a, [wLastPlayerMove]
	and a
	jmp z, AIDiscourageMove

; never encore a super effective move; a neutral one only when it's in
; EncoreMoves; a resisted or useless one always
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr z, .weakmove

	push hl
	ldh a, [hBattleTurn]
	push af
	xor a ; the player's move
	ldh [hBattleTurn], a
	ld a, [wPlayerMoveStruct + MOVE_ANIM] ; the move
	ld hl, wEnemyMonType1
	; (not predef: that would pass the predef id as the type)
	newfarcall CheckMoveTypeMatchup ; (Crystal Bolt's Ground matchup too)
	pop af
	ldh [hBattleTurn], a

	pop hl
	ld a, [wTypeMatchup]
	cp EFFECTIVE + 1
	jr nc, .discourage
	cp EFFECTIVE
	jr c, .encourage

.weakmove
; encore if it is an encore move, discourage otherwise
	push hl
	ld a, [wLastPlayerCounterMove]
	ld hl, EncoreMoves
	call IsInMoveList
	pop hl
	jr nc, .discourage

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

INCLUDE "data/battle/ai/encore_moves.asm"

AI_Smart_PainSplit:
; Discourage this move if [enemy's current HP * 2 > player's current HP].

	push hl
	ld hl, wEnemyMonHP
	ld b, [hl]
	inc hl
	ld c, [hl]
	sla c
	rl b
	ld hl, wBattleMonHP + 1
	ld a, [hld]
	cp c
	ld a, [hl]
	sbc b
	pop hl
	ret nc
	inc [hl]
	ret

AI_Smart_SleepTalk:
; Greatly encourage this move if enemy is fast asleep.
; Greatly discourage this move otherwise.

	ld a, [wEnemyMonStatus]
	and SLP_MASK
	cp 2
	jr c, .discourage ; awake, or waking up now

rept 12
	dec [hl]
endr
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_Snore:
; Encourage this move while the enemy is fast asleep: it's its only way to
; hit back (AI_Redundant drops it otherwise).
	ld a, [wEnemyMonStatus]
	and SLP_MASK
	cp 2
	ret c
	dec [hl]
	dec [hl]
	dec [hl]
	ret

AI_Smart_FakeOut:
; Encourage this move on the enemy's first turn out: a free hit and a flinch
; (AI_Redundant drops it afterwards).
	ld a, [wEnemyTurnsTaken]
	and a
	ret nz
	dec [hl]
	dec [hl]
	dec [hl]
	ret

AI_Smart_Spite:
	ld a, [wLastPlayerCounterMove]
	and a
	jr nz, .usedmove

	call DoesAIOutSpeedPlayer
	jmp c, AIDiscourageMove

	call AI_50_50
	ret c
	inc [hl]
	ret

.usedmove
	push hl
	ld b, a
	ld c, NUM_MOVES
	ld hl, wBattleMonMoves
	ld de, wBattleMonPP

.moveloop
	ld a, [hli]
	cp b
	jr z, .foundmove

	inc de
	dec c
	jr nz, .moveloop

	pop hl
	ret

.foundmove
	pop hl
	ld a, [de]
	and PP_MASK
	cp 6
	jr c, .encourage
	cp 15
	jr nc, .discourage

	call Random
	cp 39 percent + 1
	ret nc

.discourage
	inc [hl]
	ret

.encourage
	call Random
	cp 39 percent + 1
	ret c
	dec [hl]
	dec [hl]
	ret

; if the player can ko and is using damaging moves then encourage
; 50% chance to encourage if player can ko but isn't using damaging moves
AI_Smart_DestinyBond:
	call CanPlayerKO
	jr nc, .discourage

	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .discourage

	call DoesAIOutSpeedPlayer
	jr nc, .discourage

	ld a, [wLastPlayerMove]
	and a
	jr z, .maybeEncourage
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr nz, .encourage
.maybeEncourage
	call AI_50_50
	jr c, .encourage

.discourage
	inc [hl]
	inc [hl]
	ret

.encourage
	dec [hl]
	dec [hl]
	ret

AI_Smart_Flail:
; Discourage this move if enemy's HP is above 25%.

	call AICheckEnemyQuarterHP
	ret nc
	inc [hl]
	ret

AI_Smart_HealBell:
; dismiss this move if none of the enemy's pokemon are statused
; encourage this move if any of the enemy's pokemon are statused
	push hl
	ld a, [wOTPartyCount]
	ld b, a
	ld c, 0
	ld hl, wOTPartyMon1HP
	ld de, PARTYMON_STRUCT_LENGTH
.loop
	push hl
	ld a, [hli]
	or [hl]
	jr z, .next

	; status
	dec hl
	dec hl
	dec hl
	ld a, [hl]
	or c
	ld c, a
.next
	pop hl
	add hl, de
	dec b
	jr nz, .loop

	pop hl
	ld a, c
	and a
	jr nz, .encourage

	ld a, [wEnemyMonStatus]
	and a
	jmp z, AIDismissMove

.encourage
	dec [hl]
	ret

AI_Smart_Flinch:
; Preempt: Iron Head (Blastoise) and Zen Headbutt (Drowzee, Hypno) get
; priority, so score them like any other priority hit.
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove IRON_HEAD
	jr nz, .not_iron_head
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, PreemptIronHeadPokemon_AI
	call IsInAbilityList
	pop hl
	jmp c, AI_Smart_PriorityHit
	jr .not_preempt_move

.not_iron_head
	cpmove ZEN_HEADBUTT
	jr nz, .not_preempt_move
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, PreemptZenHeadbuttPokemon_AI
	call IsInAbilityList
	pop hl
	jmp c, AI_Smart_PriorityHit

.not_preempt_move
; nothing to gain without a flinch chance (Dual Chop)
	ld a, [wEnemyMoveStruct + MOVE_CHANCE]
	and a
	ret z

; do nothing if slower than player
	call DoesAIOutSpeedPlayer
	ret nc

; encourage if enemy is paralyzed
	ld a, [wBattleMonStatus]
	and 1 << PAR
	jr nz, .encourage

; encourage if enemy has serene grace ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, BlessingPokemon_AI
	call IsInAbilityList
	pop hl
	ret nc
.encourage
    dec [hl]
    ret

AI_Smart_GaleWings:
; hl = the move's score. A Flying attack that Gale Wings gives priority right
; now (full HP) is also scored like Quick Attack: snipe a KO, or hit first
; when slower and about to be KOd. (Moves with the priority effect, like
; Aerial Ace, are scored that way by their own handler.)
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_PRIORITY_HIT
	ret z
	; (Gust can hit a flying target: leave that to the other layers)
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret nz
	push hl
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld e, 1 ; enemy
	ld b, 0
	newfarcall GaleWingsPriority_Far ; engine/abilities/gale_wings.asm
	pop hl
	ld a, b
	and a
	ret z
	jmp AI_Smart_PriorityHit

AI_Smart_GaleWingsHeal:
; Carry if healing gives a Gale Wings mon's Flying attacks priority back when
; that matters: Recover or Roost from above 1/2 HP fills it up, it's slower
; than the player, neither side can KO this turn (if it can, it attacks) and
; it can 2HKO the player (a close race, where moving first wins it).
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove REST
	jr z, .no
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_HEAL
	jr nz, .no
	newfarcall GaleWingsEnemyHasFlyingAttack_Far ; engine/abilities/gale_wings.asm
	jr nc, .no
	call AICheckEnemyHalfHP
	jr nc, .no
	push hl
	call DoesAIOutSpeedPlayer
	pop hl
	jr c, .no
	push hl
	call CanPlayerKO
	pop hl
	jr c, .no
	push hl
	call CanAIKO
	pop hl
	jr c, .no
	push hl
	call CanAI2HKO
	pop hl
	jr nc, .no
	scf
	ret
.no
	and a
	ret

AI_LeafGuardWantsSun:
; Carry if the enemy's mon has Leaf Guard and no status yet, and the player
; has a status move: in the sun it would fail.
	ld a, [wEnemyMonStatus]
	and a
	ret nz
	ld a, [wEnemyMonSpecies]
	newfarcall LeafGuardSpecies_Far ; engine/abilities/leaf_guard.asm
	ret nc
	push hl
	ld hl, PlayerHasMoveEffect
	call AI_HasStatusMove
	pop hl
	ret

AI_LeafGuardBlocksOurStatus:
; Carry if the sun gives the player's mon Leaf Guard's status immunity, it
; has no status yet, and the enemy has a status move that would work
; without the sun.
	ld a, [wBattleMonStatus]
	and a
	ret nz
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	ret nc
	push hl
	ld hl, AIHasMoveEffect
	call AI_HasStatusMove
	pop hl
	ret

AI_HasStatusMove:
; Carry if hl (PlayerHasMoveEffect or AIHasMoveEffect) finds a move that
; gives a status. Preserves de.
	push de
	ld de, .Effects
.loop
	ld a, [de]
	inc de
	cp -1
	jr z, .no
	ld b, a
	push hl
	push de
	call _hl_
	pop de
	pop hl
	jr nc, .loop
	jr .done
.no
	and a
.done
	pop de
	ret

.Effects:
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_TOXIC
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db -1

AI_Smart_MagicBounceSecondary:
; hl = the move's score. Against a Magic Bounce player mon (when the
; enemy's mon doesn't have Mold Breaker), a damaging move's side-effect
; status bounces back at the enemy's mon whenever it would have landed
; (engine/abilities/magic_bounce.asm). Discourage the move by 1 if the
; enemy's mon would get the status, by 3 if that's sure to happen (Kindle
; Flamethrower, Sure Shock Thunderbolt). Its damage is still scored as usual.
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	push hl
	ld hl, AI_SecondaryStatusEffects
	ld de, 2
	call IsInArray
	jr nc, .pop_done
	inc hl
	ld e, [hl] ; the statuses it can give
	pop hl
	newfarcall AI_PlayerHasMagicBounce ; engine/abilities/magic_bounce.asm
	ret nc
	; would one land on the player (and so bounce onto the enemy's mon)?
	ld d, 1
.loop
	ld a, e
	and d
	jr z, .next
	ld a, d
	ld b, 0 ; player
	call AI_SideCanGetStatus
	jr nc, .next
	ld a, d
	ld b, 1 ; enemy
	call AI_SideCanGetStatus
	jr c, .bounces
.next
	sla d
	jr nz, .loop
	ret

.bounces
	inc [hl]
	call AI_SecondaryStatusIsSure
	ret nc
	inc [hl]
	inc [hl]
	ret

.pop_done
	pop hl
	ret

AI_SecondaryStatusEffects:
; damaging moves' side-effect statuses
	db EFFECT_POISON_HIT,       1 << PSN
	db EFFECT_POISON_MULTI_HIT, 1 << PSN
	db EFFECT_TOXIC_HIT,        1 << PSN
	db EFFECT_BURN_HIT,         1 << BRN
	db EFFECT_SACRED_FIRE,      1 << BRN
	db EFFECT_SOLARBEAM,        1 << BRN
	db EFFECT_FLARE_BLITZ,      1 << BRN
	db EFFECT_FIRE_FANG,        1 << BRN
	db EFFECT_FREEZE_HIT,       1 << FRZ
	db EFFECT_BLIZZARD,         1 << FRZ
	db EFFECT_ICE_FANG,         1 << FRZ
	db EFFECT_PARALYZE_HIT,     1 << PAR
	db EFFECT_THUNDER,          1 << PAR
	db EFFECT_RECOIL_PARA_HIT,  1 << PAR
	db EFFECT_THUNDER_FANG,     1 << PAR
	db EFFECT_TRI_ATTACK,       1 << BRN | 1 << FRZ | 1 << PAR
	db -1

AI_SideCanGetStatus:
; a = a status (1 << PSN / BRN / FRZ / PAR), b = side (0 = player, 1 =
; enemy). Carry if that side's mon could be given it by a side effect right
; now: no status yet, no Substitute or Safeguard, not immune by type (Poison /
; Steel: poison, Electric: paralysis, Fire: burn, Ice or the sun: frostbite),
; no Serenity, no Leaf Guard in the sun. Preserves bc, de and hl.
	push hl
	push de
	push bc
	ld c, a
	ld a, b
	and a
	jr nz, .enemy
	ld a, [wBattleMonStatus]
	and a
	jmp nz, .no
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jmp nz, .no
	ld a, [wPlayerScreens]
	bit SCREENS_SAFEGUARD, a
	jmp nz, .no
	ld hl, wBattleMonType1
	ld a, [wBattleMonSpecies]
	jr .check
.enemy
	ld a, [wEnemyMonStatus]
	and a
	jr nz, .no
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .no
	ld a, [wEnemyScreens]
	bit SCREENS_SAFEGUARD, a
	jr nz, .no
	ld hl, wEnemyMonType1
	ld a, [wEnemyMonSpecies]
.check
	call IsUltimateSpecies
	jr c, .no
	ld b, a ; species
	ld d, [hl]
	inc hl
	ld e, [hl] ; types
	ld a, c
	cp 1 << PSN
	jr nz, .not_poison
	ld a, POISON
	call .has_type
	jr z, .no
	ld a, STEEL
	call .has_type
	jr z, .no
	jr .abilities
.not_poison
	cp 1 << BRN
	jr nz, .not_burn
	ld a, FIRE
	call .has_type
	jr z, .no
	jr .abilities

.not_burn
	cp 1 << PAR
	jr nz, .not_paralyze
	ld a, ELECTRIC
	call .has_type
	jr z, .no
	jr .abilities
.not_paralyze
	cp 1 << FRZ
	jr nz, .abilities
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .no
	ld a, ICE
	call .has_type
	jr z, .no
.abilities
	push bc
	ld a, b
	ld hl, SerenityPokemon_AI
	call IsInAbilityList
	pop bc
	jr c, .no
	ld a, b
	newfarcall LeafGuardActive_Far ; engine/abilities/leaf_guard.asm
	jr c, .no
	scf
	jr .done
.no
	and a
.done
	pop bc
	pop de
	pop hl
	ret

.has_type
	cp d
	ret z
	cp e
	ret

AI_SecondaryStatusIsSure:
; Carry if the enemy's move is sure to give its status: Flamethrower from a
; Kindle mon, Thunderbolt from a Sure Shock mon. Preserves hl.
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	cpmove FLAMETHROWER
	jr nz, .not_flamethrower
	push hl
	call AI_EnemyHasKindle
	pop hl
	ret
.not_flamethrower
	cpmove THUNDERBOLT
	jr nz, .no
	push hl
	call AI_EnemyHasSureShock
	pop hl
	ret
.no
	and a
	ret

AI_Smart_DreamEater:
; The AI_Basic layer will make sure that
; Dream Eater is only used against sleeping targets.
AI_Smart_PriorityHit:

; commented out if needed later,
; say if foresight + mach puch/ extremespeed smart pokemon don't use it right

; never use extremespeed and mach punch against a ghost type
;	ld a, [wEnemyMoveStruct + MOVE_ANIM]
;	cp EXTREMESPEED
;	jr z, .ghostImmune
;	cp MACH_PUNCH
;	jr nz, .notGhostImmune
;.ghostImmune
;	ld a, [wBattleMonType1]
;	cp GHOST
;	jmp z, AIDiscourageMove
;	ld a, [wBattleMonType2]
;	cp GHOST
;	jmp z, AIDiscourageMove
;
;.notGhostImmune

; dismiss this move if the player is flying or underground
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	jmp nz, AIDiscourageMove

; greatly encourage this move if it will ko the player
	call CanAIMoveKO
	jr nc, .noKO
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.noKO
; does player have priority move and are we low on hp
; if so skip speed check so we might use priority even if we are faster
	call PlayerHasPriorityMove
	jr nc, .speedCheck

	call AICheckEnemyQuarterHP
	jr nc, .skipSpeedCheck

.speedCheck
; if faster than the player then do nothing
	call DoesAIOutSpeedPlayer
	ret c

.skipSpeedCheck
; player can KO and we have no intact sash: use the priority hit unless
; we can protect ourselves instead (Protect or King's Shield, not used last
; turn, not Taunted): that stops the KO, where a priority hit only chips
; (and King's Shield puts Aegislash back in Defense Mode)
	call CanPlayerKO
	ret nc

	call DoesEnemyHaveIntactFocusSashOrSturdy
	ret c

	ld a, [wEnemyProtectCount]
	and a
	jr nz, .encourage
	ld a, [wEnemyTauntCount]
	and a
	jr nz, .encourage
	ld b, EFFECT_PROTECT
	call AIHasMoveEffect
	ret c
	ld b, EFFECT_KINGS_SHIELD
	call AIHasMoveEffect
	ret c

.encourage
rept 12
	dec [hl]
endr
	ret

AI_Smart_Disable:
; 90% chance to discourage this move if player is faster than enemy
; (no chance to encourage.)
	call DoesAIOutSpeedPlayer
	jr nc, .discourage

; encourage this move if the player's last used move is in the list of useful moves
	push hl
	ld a, [wLastPlayerCounterMove]
	ld hl, UsefulMoves
	call IsInMoveList
	pop hl
	jr nc, .notencourage
	dec [hl]
	ret

; if the player's last used move was not in the useful list,
; do nothing if it was a damaging move.
.notencourage
	ld a, [wLastPlayerCounterMove]
	call AIGetMoveAttributes
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret nz

; else, 90% chance to discourage this move
.discourage
	call AI_90_10
	ret c
	inc [hl]
	ret

AI_Smart_MeanLook:
; discourage if player is already trapped (Mean Look sets its user's flag)
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_CANT_RUN, a
	jr nz, .discourage

; discourage if this is the players last mon
	push hl
	call AICheckLastPlayerMon
	pop hl
	jmp z, AIDiscourageMove

; discourage if we will be koed
	call ShouldAIBoost
	jmp nc, AIDiscourageMove

; discourage if below half health
	call AICheckEnemyHalfHP
	jr nc, .discourage

; 80% chance to greatly encourage this move if the enemy is badly poisoned
; should check wplayersubstatus5 instead
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .encourage

; 80% chance to greatly encourage this move if the player is either
; in love, identified, stuck in Rollout, or has a Nightmare.
	ld a, [wPlayerSubStatus1]
	and 1 << SUBSTATUS_IN_LOVE | 1 << SUBSTATUS_ROLLOUT | 1 << SUBSTATUS_IDENTIFIED | 1 << SUBSTATUS_NIGHTMARE
	jr nz, .encourage

; Otherwise, discourage this move unless the player only has not very effective moves against the enemy.
	push hl
	callfar CheckPlayerMoveTypeMatchups
	ld a, [wEnemyAISwitchScore]
	cp BASE_AI_SWITCH_SCORE + 1 ; not very effective
	pop hl
	ret nc

.discourage
	inc [hl]
	ret

.encourage
	call AI_80_20
	ret c
	dec [hl]
	dec [hl]
	dec [hl]
	ret

AICheckLastPlayerMon:
	ld a, [wPartyCount]
	ld b, a
	ld c, 0
	ld hl, wPartyMon1HP
	ld de, PARTYMON_STRUCT_LENGTH

.loop
	ld a, [wCurBattleMon]
	cp c
	jr z, .skip

	ld a, [hli]
	or [hl]
	ret nz
	dec hl

.skip
	add hl, de
	inc c
	dec b
	jr nz, .loop
	ret

AI_Smart_BulkUp:
; discourage if player can ko at current HP
	call CanPlayerKO
	jmp c, StandardDiscourage

; maxed Attack: nothing left to gain, attack
	call IsAttackMaxed
	jmp c, StandardDiscourage

.continue
; if player is asleep and is physical we should boost
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .not_asleep
	call IsPlayerPhysicalOrSpecial
	jmp c, StandardEncourage

.not_asleep
; don't use if we are at risk of being KO'd, just attack them
	call ShouldAIBoost
	jmp nc, StandardDiscourage

; encourage to +2 - strong encourage if player is physical
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .at_plus_2
	call IsPlayerPhysicalOrSpecial
	jmp c, StrongEncourage

.special
	jmp StandardEncourage

.at_plus_2
; already 2HKOs: just attack (more boosts only give the player time)
	call CanAI2HKO
	jmp c, StandardDiscourage
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jmp c, StandardDiscourage

; only go higher if the player is also boosting
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jmp nc, StandardEncourage

	jmp StandardDiscourage

AI_Smart_Curse:
	ld a, [wEnemyMonType1]
	cp GHOST
	jr z, .ghost_curse
	ld a, [wEnemyMonType2]
	cp GHOST
	jr z, .ghost_curse

	call IsAttackMaxed
	jr nc, .continue
	call IsDefenseMaxed
	jr c, .discourage

.continue
; if player is asleep and is physical we should boost
	ld a, [wBattleMonStatus]
	and SLP_MASK
	jr z, .noStatus
	call IsPlayerPhysicalOrSpecial
	jr c, .encourage

.noStatus
; don't use curse if player can 2HKO as we will likely take 2 hits due to the speed drop
	call CanPlayer2HKO
	jr c, .discourage

; encourage to +2 - strong encourage if player is physical
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
    jr nc, .atPlus2
	call IsPlayerPhysicalOrSpecial
	jr c, .strongEncourage
.special
	jr .encourage

.atPlus2
; discourage after boost if afflicted with toxic
	call IsAIToxified
	jr c, .discourage

; only go higher if the player is also boosting
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage

	inc [hl]
	inc [hl]
	ret

.strongEncourage
    dec [hl]
.encourage
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	inc [hl]
	ret

.ghost_curse
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_CURSE, a
	jmp nz, AIDiscourageMove
; it fails through a Substitute
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jmp nz, AIDiscourageMove

; it costs half its max HP: at half HP or less its pokemon faints
	call AICheckEnemyHalfHP
	jr c, .ghost_survives
	push hl
	farcall FindAliveEnemyMons
	pop hl
	jmp c, AIDiscourageMove ; its last pokemon would lose the battle
	jr .discourage

.ghost_survives
; the player's last pokemon can't switch the curse away
	push hl
	call AICheckLastPlayerMon
	pop hl
	jr z, .maybe_greatly_encourage

	call AICheckEnemyMaxHP
	ret nc

	ld a, [wPlayerTurnsTaken]
	and a
	ret nz

.maybe_greatly_encourage
	call AI_50_50
	ret c

	dec [hl]
	dec [hl]
	ret

AI_Smart_Protect:
; consecutive Protect or King's Shield would fail
	ld a, [wEnemyProtectCount]
	and a
	jr nz, .greatly_discourage

; set up Substitute first when it is safe and protection is not healing us
	call AI_ShouldSetSubBeforeProtect
	jr c, .greatly_discourage

; protect our Substitute from the player's last damaging move
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr z, .check_charged
	ld a, [wLastPlayerMove]
	and a
	jr z, .check_charged
	call AIGetPlayerMove
	ld a, [wPlayerMoveStruct + MOVE_POWER]
	and a
	jr nz, .use

.check_charged
; encourage this move if the player has charged a two-turn move
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CHARGED, a
	jr nz, .encourage

; encourage this move if the player is affected by toxic, leech seed, or curse
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr nz, .encourage
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr nz, .encourage
	ld a, [wPlayerSubStatus1]
	bit SUBSTATUS_CURSE, a
	jr nz, .encourage

; Speed Boost: protect for a free Speed boost that makes it outspeed
	newfarcall AI_SpeedBoostProtects ; engine/battle/ai/speed_boost.asm
	jr c, .use

; otherwise it only stalls: worth it for HP it regains at the turn's end
	call AI_ProtectGetsRecovery
	jr nc, .discourage

; use for sure if below half HP
	call AICheckEnemyHalfHP
	jr nc, .use

; 80% chance to encourage this move otherwise.
.encourage
	call AI_80_20
	ret c
.use
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.greatly_discourage
	inc [hl]
	inc [hl]
	inc [hl]
.discourage
	call Random
	cp 8 percent
	ret c

	inc [hl]
	inc [hl]
	ret

AI_Smart_Foresight:
; 60% chance to encourage this move if the enemy's accuracy is sharply lowered.
	ld a, [wEnemyAccLevel]
	cp BASE_STAT_LEVEL - 2
	jr c, .encourage

; 60% chance to encourage this move if the player's evasion is sharply raised.
	ld a, [wPlayerEvaLevel]
	cp BASE_STAT_LEVEL + 3
	jr nc, .encourage

; 60% chance to encourage this move if the player is a Ghost type.
	ld a, [wBattleMonType1]
	cp GHOST
	jr z, .encourage
	ld a, [wBattleMonType2]
	cp GHOST
	jr z, .encourage

; 90% chance to discourage this move otherwise.
	call AI_90_10
	ret c

	inc [hl]
	ret

.encourage
	call Random
	cp 39 percent + 1
	ret c

	dec [hl]
	dec [hl]
	ret

AI_Smart_Snatch:
; It only works if we move first, on a move it steals: not unless we outspeed
; the player's mon and it has such a move, nor when it can KO us.
	call CanPlayerKO
	jmp c, StandardDiscourage
	call DoesAIOutSpeedPlayer
	jmp nc, StandardDiscourage
	newfarcall AI_PlayerHasSnatchableMove ; engine/abilities/magic_bounce.asm
	jmp nc, StandardDiscourage
	ret

AI_Smart_AquaRing:
; (AI_Redundant drops it once it's up) Pointless if the player KOs it first;
; it roots its user, so not while one of the player's moves is super effective.
	call CanPlayerKO
	jmp c, StandardDiscourage
	push hl
	callfar CheckPlayerMoveTypeMatchups
	pop hl
	ld a, [wEnemyAISwitchScore]
	cp BASE_AI_SWITCH_SCORE
	jmp c, StandardDiscourage
	ret

AI_Smart_PerishSong:
	push hl
	callfar FindAliveEnemyMons
	pop hl
	jr c, .discourage ; if this is the last enemy mon don't use

	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_AQUA_RING, a ; our Aqua Ring: we can't leave either
	jr nz, .discourage
	bit SUBSTATUS_CANT_RUN, a ; (our Mean Look: the player can't leave)
	jr nz, .encourage ; if player is trapped then encourage
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_AQUA_RING, a ; (rooted by its Aqua Ring)
	jr nz, .encourage

; encourage if player has only one pokemon left
	push hl
	call AICheckLastPlayerMon
	pop hl
	jr z, .encourage

; encourage this move if the player's attack levels are boosted.
	ld a, [wPlayerAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage
	ld a, [wPlayerSAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

.encourage
	dec [hl]
	ret

AI_Smart_Sandstorm:
; don't use if already sandy
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jmp z, .discourage

; Overcoat (or Ultimate) takes no Sandstorm damage: only use it if we benefit
	ld a, [wBattleMonSpecies]
	newfarcall IsSandImmuneSpecies
	jr nc, .no_overcoat
	call .EnemyBenefits
	jmp nc, AIDiscourageMove

.no_overcoat
; don't use if choice locked
	call DoesEnemyHaveChoiceItem
	jmp c, .discourage

; not when the weather would help the player's mon (Sand Body, Sand Rush)
	call AI_PlayerLikesSand
	jr c, .discourage

; even if we benefit from weather, don't use if we will be koed
	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .skipKOCheck
	call CanPlayerKO
	jr c, .discourage

; discourage if we will be koed
	call ShouldAIBoost
	jr nc, .discourage

.skipKOCheck
; encourage if the sun gives the player's mon Leaf Guard and we have status
; moves: ending the sun makes them work again
	call AI_LeafGuardBlocksOurStatus
	jr c, .encourage

; encourage if enemy has sand rush ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, SandRushPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has sand body ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, SandBodyPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage using the move when the weather rock is held
	ld a, [wEnemyMonItem]
	cp WEATHER_ROCK
	jr z, .encourage

; Greatly discourage this move if the player is immune to Sandstorm damage.
	ld a, [wBattleMonType1]
	push hl
	ld hl, .SandstormImmuneTypes
	call IsInByteArray
	pop hl
	jr c, .greatly_discourage

	ld a, [wBattleMonType2]
	push hl
	ld hl, .SandstormImmuneTypes
	call IsInByteArray
	pop hl
	jr c, .greatly_discourage

; Discourage this move if player's HP is below 50%.
	call AICheckPlayerHalfHP
	jr nc, .discourage

; the chip damage only favors us if we don't take it too
	ld a, [wEnemyMonType1]
	push hl
	ld hl, .SandstormImmuneTypes
	call IsInByteArray
	pop hl
	jr c, .we_are_immune
	ld a, [wEnemyMonType2]
	push hl
	ld hl, .SandstormImmuneTypes
	call IsInByteArray
	pop hl
	jr c, .we_are_immune
	ld a, [wEnemyMonSpecies]
	newfarcall IsSandImmuneSpecies
	ret nc

.we_are_immune
; 50% chance to encourage this move otherwise.
	call AI_50_50
	ret c

	dec [hl]
	ret

.greatly_discourage
	inc [hl]
.discourage
	inc [hl]
	ret

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.EnemyBenefits:
; Carry if the enemy's mon gains from Sandstorm (Sand Rush, Sand Body,
; Weather Rock). Preserves hl.
	push hl
	ld a, [wEnemyMonSpecies]
	ld hl, SandRushPokemon_AI
	call IsInAbilityList
	jr c, .benefits_done
	ld a, [wEnemyMonSpecies]
	ld hl, SandBodyPokemon_AI
	call IsInAbilityList
	jr c, .benefits_done
	ld a, [wEnemyMonItem]
	cp WEATHER_ROCK
	scf
	jr z, .benefits_done
	and a
.benefits_done
	pop hl
	ret

.SandstormImmuneTypes:
	db ROCK
	db GROUND
	db STEEL
	db -1 ; end

AI_Smart_Snow:
; Snow does no damage in this game: it raises Ice types' Defense and helps
; Slush Rush, Ice Body, Snow Cloak and Blizzard. Only use it when it helps us.
; don't use if already snowing
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	jr z, .discourage

; don't use if choice locked
	call DoesEnemyHaveChoiceItem
	jr c, .discourage

; not when the weather would help the player's mon (Ice type, Ice Body,
; Slush Rush, Snow Cloak)
	call AI_PlayerLikesSnow
	jr c, .discourage
	ld a, [wBattleMonType1]
	cp ICE
	jr z, .discourage
	ld a, [wBattleMonType2]
	cp ICE
	jr z, .discourage

; even if we benefit from weather, don't use if we will be koed
	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .skipKOCheck
	call CanPlayerKO
	jr c, .discourage

; discourage if we will be koed
	call ShouldAIBoost
	jr nc, .discourage

.skipKOCheck
; encourage if the sun gives the player's mon Leaf Guard and we have status
; moves: ending the sun makes them work again
	call AI_LeafGuardBlocksOurStatus
	jr c, .encourage

; encourage if we gain from it: Slush Rush, Ice Body, Snow Cloak, Blizzard,
; or an Ice type's Defense
	call .EnemyBenefits
	jr c, .encourage
	ld a, [wEnemyMonType1]
	cp ICE
	jr z, .encourage
	ld a, [wEnemyMonType2]
	cp ICE
	jr z, .encourage

; nothing to gain: it would waste the turn
.discourage
	inc [hl]
	ret

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.EnemyBenefits:
; Carry if the enemy's mon gains from Snow (Slush Rush, Ice Body, Snow Cloak,
; Blizzard never missing). Preserves hl.
	push hl
	ld a, [wEnemyMonSpecies]
	ld hl, SlushRushPokemon_AI
	call IsInAbilityList
	jr c, .benefits_done
	ld a, [wEnemyMonSpecies]
	ld hl, IceBodyPokemon_AI
	call IsInAbilityList
	jr c, .benefits_done
	call AI_EnemySnowCloakReady
	jr c, .benefits_done
	ld hl, .GoodSnowMoves
	call AIHasMoveInArray
.benefits_done
	pop hl
	ret

.GoodSnowMoves:
	dw BLIZZARD
	dw -1 ; end

AI_Smart_Rollout:
; Rollout

; 80% chance to discourage this move if the enemy is in love, confused, or paralyzed.
	ld a, [wEnemySubStatus1]
	bit SUBSTATUS_IN_LOVE, a
	jr nz, .maybe_discourage

	ld a, [wEnemySubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jr nz, .maybe_discourage

	ld a, [wEnemyMonStatus]
	bit PAR, a
	jr nz, .maybe_discourage

; 80% chance to discourage this move if the enemy's HP is below 25%,
; or if accuracy or evasion modifiers favour the player.
	call AICheckEnemyQuarterHP
	jr nc, .maybe_discourage

	ld a, [wEnemyAccLevel]
	cp BASE_STAT_LEVEL
	jr c, .maybe_discourage
	ld a, [wPlayerEvaLevel]
	cp BASE_STAT_LEVEL + 1
	jr nc, .maybe_discourage

; If the mon has Defense Curl, and hasn't used it yet,
; don't encourage Rollout
	ld b, EFFECT_DEFENSE_CURL
	call AIHasMoveEffect
	jr nc, .no_defense_curl
	ld a, [wEnemySubStatus2]
	bit SUBSTATUS_CURLED, a
	ret z

.no_defense_curl
; 80% chance to greatly encourage this move otherwise.
	call Random
	cp 79 percent - 1
	ret nc
	dec [hl]
	dec [hl]
	ret

.maybe_discourage
	call AI_80_20
	ret c
	inc [hl]
	ret

AI_Smart_Swagger:
	call AI_Smart_Confuse
; it also raises the player's Attack two stages: not against a physical attacker
	call IsPlayerPhysicalOrSpecial
	ret nc
	jmp StandardDiscourage

AI_Smart_Trick:
; never use if player has substitute
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jmp nz, StandardDiscourage

; Trick fails against Sticky Hold
	ld a, [wBattleMonSpecies]
	newfarcall IsStickyHoldSpecies
	jmp c, AIDiscourageMove

; never give a Toxic Orb to a Poison Heal mon: it would heal from it
	ld a, [wEnemyMonItem]
	cp TOXIC_ORB
	jr nz, .not_toxic_orb_to_poison_heal
	ld a, [wBattleMonSpecies]
	newfarcall IsPoisonHealSpecies
	jmp c, AIDiscourageMove

.not_toxic_orb_to_poison_heal
; Unburden on the AI's own mon: Trick against an empty-handed player leaves
; it with no item, a free Speed boost (and the player gets the AI's item)
	ld a, [wBattleMonItem]
	and a
	jr nz, .not_unburden
	ld a, [wEnemyMonItem]
	and a
	jr z, .not_unburden
	ld a, [wEnemyMonSpecies]
	newfarcall IsUnburdenSpecies
	jmp c, DoIt
.not_unburden
; encourage using the move when the enemy has any of these items held, but
; not for another one of them
	ld a, [wBattleMonItem]
	call .IsBurden
	jmp c, StandardDiscourage
	ld a, [wEnemyMonItem]
	call .IsBurden
	jmp nc, StandardDiscourage
; an Orb does nothing to a mon with a status
	cp FLAME_ORB
	jr z, .orb
	cp TOXIC_ORB
	jmp nz, DoIt
.orb
	ld a, [wBattleMonStatus]
	and a
	jmp nz, StandardDiscourage
	jmp DoIt

.IsBurden:
; Carry if item a is a Choice item or a status Orb. Preserves a.
	cp CHOICE_BAND
	jr z, .burden
	cp CHOICE_SPECS
	jr z, .burden
	cp CHOICE_SCARF
	jr z, .burden
	cp FLAME_ORB
	jr z, .burden
	cp TOXIC_ORB
	jr z, .burden
	and a
	ret
.burden
	scf
	ret

AI_Smart_Attract:
; 90% chance to encourage this move during the first turn of player's Pokemon.
; otherwise discourage

; Oblivious can't be infatuated
	ld a, [wBattleMonSpecies]
	newfarcall IsObliviousSpecies
	jmp c, AIDiscourageMove

	ld a, [wPlayerTurnsTaken]
	and a
	jmp nz, StandardDiscourage

.first_turn
	call AI_90_10
	ret c
	dec [hl]
	ret

AI_Smart_Earthquake:
; (and Magnitude) Greatly encourage this move if the player is underground and the enemy is faster.
	ld a, [wLastPlayerCounterMove]
	cpmove DIG
	ret nz

	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_UNDERGROUND, a
	jr z, .could_dig

	call DoesAIOutSpeedPlayer
	ret nc
	dec [hl]
	dec [hl]
	ret

.could_dig
	; Try to predict if the player will use Dig this turn.

	; 50% chance to encourage this move if the enemy is slower than the player.
	call DoesAIOutSpeedPlayer
	ret c

	call AI_50_50
	ret c

	dec [hl]
	ret

AI_Smart_BatonPass:
; discourage if we don't have any other mons to pass to
	push hl
	farcall FindAliveEnemyMons
	pop hl
	jr c, .discourage

; encourage if we have good stat boosts to pass
	ld a, [wEnemyAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage
	ld a, [wEnemySAtkLevel]
	cp BASE_STAT_LEVEL + 2
	jr nc, .encourage
	ld a, [wEnemySpdLevel]
	cp BASE_STAT_LEVEL + 2
	jr c, .discourage

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	ret

AI_Smart_Pursuit:
; 80% chance to discourage this move if the player has only one pokemon remaining
	push hl
	call AICheckLastPlayerMon
	pop hl
	jr z, .discourage

; 80% chance to greatly encourage this move if player's hp is below 25%
; 50% chance to discourage this move otherwise

	call AICheckPlayerQuarterHP
	jr nc, .encourage

; a player who keeps switching out (AI_SWITCHY_PLAYER), or is stuck with a
; move that does little, will likely switch: Pursuit hits a switching target
; twice as hard
	call AI_PlayerLikelySwitches
	jmp c, StandardEncourage

	call AI_50_50
	ret c
	inc [hl]
	ret

.discourage
	call AI_80_20
	ret c
	inc [hl]
	ret

.encourage
	call AI_80_20
	ret c
	dec [hl]
	dec [hl]
	ret

AI_Smart_RapidSpin:
; 80% chance to greatly encourage this move if the enemy is
; trapped (Bind effect), seeded, or surrounded by field hazards
	call DoesAIOutSpeedPlayer
	jr nc, .slower
	call CanAI2HKO
	ret c

.slower
	call CanAIKO
	ret c

	ld a, [wEnemyWrapCount]
	and a
	jr nz, .encourage

	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr nz, .encourage

	ld a, [wEnemyScreens]
	bit SCREENS_SPIKES, a
	jr nz, .encourage
	bit SCREENS_STEALTH_ROCK, a
	jr nz, .encourage
	bit SCREENS_TOXIC_SPIKES, a
	jr nz, .encourage
	bit SCREENS_STICKY_WEB, a
	ret z
.encourage
	dec [hl]
	dec [hl]
	ret

AI_Smart_HiddenPower:
	push hl
	ld a, 1
	ldh [hBattleTurn], a

; Calculate Hidden Power's type based on enemy's DVs
	callfar HiddenPowerDamage
	callfar BattleCheckTypeMatchup
	pop hl

; Discourage Hidden Power if not very effective, encourage it if super-effective. 
; Otherwise do nothing.
	ld a, [wTypeMatchup]
	cp EFFECTIVE
	ret z
	jr c, .bad

	dec [hl]
	ret

.bad
	inc [hl]
	ret

AI_PlayerLikesRain:
; Carry if the player's mon has an ability that rain helps. Preserves hl.
	push hl
	ld hl, RainDishPokemon_AI
	call AI_PlayerInAbilityList
	jr c, AI_PlayerLikes_Done
	ld hl, HydrationPokemon_AI
	call AI_PlayerInAbilityList
	jr c, AI_PlayerLikes_Done
	ld hl, SwiftSwimPokemon_AI
	jr AI_PlayerLikes_Last

AI_PlayerLikesSun:
	push hl
	ld hl, PhotosynthesisPokemon_AI
	call AI_PlayerInAbilityList
	jr c, AI_PlayerLikes_Done
	xor a ; the player
	newfarcall HarvestHasBerry ; (the sun regrows its Berry every turn)
	jr c, AI_PlayerLikes_Done
	ld hl, ChlorophyllPokemon_AI
	jr AI_PlayerLikes_Last

AI_PlayerLikesSand:
	push hl
	ld hl, SandBodyPokemon_AI
	call AI_PlayerInAbilityList
	jr c, AI_PlayerLikes_Done
	ld hl, SandRushPokemon_AI
	jr AI_PlayerLikes_Last

AI_PlayerLikesSnow:
; (Snow Cloak: snow would raise the player's evasion)
	ld a, 0 ; player
	call AI_SnowCloakReady
	ret c
	push hl
	ld hl, IceBodyPokemon_AI
	call AI_PlayerInAbilityList
	jr c, AI_PlayerLikes_Done
	ld hl, SlushRushPokemon_AI
AI_PlayerLikes_Last:
	call AI_PlayerInAbilityList
AI_PlayerLikes_Done:
	pop hl
	ret

AI_EnemySnowCloakReady:
	ld a, 1 ; enemy
	; fallthrough

AI_SnowCloakReady:
; Carry if side a's mon has Snow Cloak (not suppressed) that hasn't raised
; its evasion since it came in: snow would set it off. Preserves hl.
	push hl
	push bc
	ld c, a
	ldh a, [hBattleTurn]
	ld b, a
	ld a, c
	ldh [hBattleTurn], a
	newfarcall SnowCloakReady
	ld a, b
	ldh [hBattleTurn], a ; (keeps the flags)
	pop bc
	pop hl
	ret

AI_PlayerInAbilityList:
; Carry if the player's mon is in ability list hl (not suppressed).
	push de
	push bc
	ld a, [wBattleMonSpecies]
	call IsInAbilityList
	pop bc
	pop de
	ret

AI_Smart_RainDance:
; don't use if already raining
	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .discourage

; don't use if choice locked
	call DoesEnemyHaveChoiceItem
	jr c, .discourage

; not when the weather would help the player's mon (Rain Dish, Hydration, Swift Swim)
	call AI_PlayerLikesRain
	jr c, .discourage

; even if we benefit from weather, don't use if we will be koed
	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .skipKOCheck
	call CanPlayerKO
	jr c, .discourage

; discourage if we will be koed
	call ShouldAIBoost
	jr nc, .discourage

.skipKOCheck
; encourage if the sun gives the player's mon Leaf Guard and we have status
; moves: ending the sun makes them work again
	call AI_LeafGuardBlocksOurStatus
	jr c, .encourage

; encourage if enemy has swift swim ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, SwiftSwimPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has rain dish ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, RainDishPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has hydration ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, HydrationPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage using the move when the weather rock is held
	ld a, [wEnemyMonItem]
	cp WEATHER_ROCK
	jr z, .encourage

; Greatly discourage this move if it would favour the player type-wise.
; Particularly, if the player is a Water-type.
	ld a, [wBattleMonType1]
	cp WATER
	jmp z, AIBadWeatherType
	cp FIRE
	jmp z, AIGoodWeatherType

	ld a, [wBattleMonType2]
	cp WATER
	jmp z, AIBadWeatherType
	cp FIRE
	jmp z, AIGoodWeatherType

	push hl
	ld hl, RainDanceMoves
	jmp AI_Smart_WeatherMove

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

INCLUDE "data/battle/ai/rain_dance_moves.asm"

AI_Smart_SunnyDay:
; don't use if already sunny
	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .discourage

; don't use if choice locked
	call DoesEnemyHaveChoiceItem
	jr c, .discourage

; not when the weather would help the player's mon (Photosynthesis, Chlorophyll)
	call AI_PlayerLikesSun
	jr c, .discourage

; even if we benefit from weather, don't use if we will be koed
	call DoesEnemyHaveIntactFocusSashOrSturdy
	jr c, .skipKOCheck
	call CanPlayerKO
	jr c, .discourage

; discourage if we will be koed
	call ShouldAIBoost
	jr nc, .discourage

.skipKOCheck
; encourage if enemy has chlorophyll ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, ChlorophyllPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has solar power ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, SolarPowerPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has the photosynthesis ability pokemon
	ld a, [wEnemyMonSpecies]
	push hl
	ld hl, PhotosynthesisPokemon_AI
	call IsInAbilityList
	pop hl
	jr c, .encourage

; encourage if enemy has Harvest and a Berry: the sun regrows it every turn
	ld a, 1 ; the enemy
	newfarcall HarvestHasBerry ; engine/abilities/turn_end_abilities.asm
	jr c, .encourage

; encourage if enemy has leaf guard and the player has status moves: in the
; sun they fail
	call AI_LeafGuardWantsSun
	jr c, .encourage

; encourage using the move when the weather rock is held
	ld a, [wEnemyMonItem]
	cp WEATHER_ROCK
	jr z, .encourage

; Greatly discourage this move if it would favour the player type-wise.
; Particularly, if the player is a Fire-type.
	ld a, [wBattleMonType1]
	cp FIRE
	jr z, AIBadWeatherType
	cp WATER
	jr z, AIGoodWeatherType

	ld a, [wBattleMonType2]
	cp FIRE
	jr z, AIBadWeatherType
	cp WATER
	jr z, AIGoodWeatherType

	push hl
	ld hl, SunnyDayMoves
	jr AI_Smart_WeatherMove

.encourage
	dec [hl]
	dec [hl]
	dec [hl]
	ret

.discourage
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AI_Smart_WeatherMove:
; Rain Dance, Sunny Day

; Greatly discourage this move if the enemy doesn't have
; one of the useful Rain Dance or Sunny Day moves.
	call AIHasMoveInArray
	pop hl
	jr nc, AIBadWeatherType

; Greatly discourage this move if player's HP is below 50%.
	call AICheckPlayerHalfHP
	jr nc, AIBadWeatherType

; 50% chance to encourage this move otherwise.
	call AI_50_50
	ret c

	dec [hl]
	dec [hl]
	ret

AIBadWeatherType:
	inc [hl]
	inc [hl]
	inc [hl]
	ret

AIGoodWeatherType:
; Rain Dance, Sunny Day

; Greatly encourage this move if it would disfavour the player type-wise and player's HP is above 50%...
	call AICheckPlayerHalfHP
	ret nc

; ...as long as one of the following conditions meet:
; It's the first turn of the player's Pokemon.
	ld a, [wPlayerTurnsTaken]
	and a
	jr z, .good

; Or it's the first turn of the enemy's Pokemon.
	ld a, [wEnemyTurnsTaken]
	and a
	ret nz

.good
	dec [hl]
	dec [hl]
	ret

INCLUDE "data/battle/ai/sunny_day_moves.asm"

AI_Smart_MirrorCoat:
	call Random
	cp 10 percent + 1
	ret c

; encourage it when the player's last move was a special attack
	ld a, [wLastPlayerCounterMove]
	and a
	ret z
	call AIGetEnemyMove
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and ~TYPE_MASK
	cp SPECIAL
	ret nz

rept 10
	dec [hl]
endr
	ret

AI_Smart_Gust:
; Greatly encourage this move if the player is flying and the enemy is faster.
	ld a, [wLastPlayerCounterMove]
	cpmove FLY
	ret nz

	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_FLYING, a
	jr z, .couldFly

	call DoesAIOutSpeedPlayer
	ret nc

	dec [hl]
	dec [hl]
	ret

; Try to predict if the player will use Fly this turn.
.couldFly

; 50% chance to encourage this move if the enemy is slower than the player.
	call DoesAIOutSpeedPlayer
	ret c
	call AI_50_50
	ret c
	dec [hl]
	ret

AI_Smart_Solarbeam:
; 80% chance to encourage this move when it's sunny.
; 90% chance to discourage this move when it's raining.
; When no weather: discourage if player can KO on charge turn

	ld a, [wBattleWeather]
	cp WEATHER_SUN
	jr z, .encourage

	cp WEATHER_RAIN
	jr z, .discourage_rain

; No weather - Solarbeam requires charge turn
; Discourage if player can KO before attack lands
	call CanPlayerKO
	jmp c, StandardDiscourage

	; Also discourage if we're slower and player can 2HKO (they get 2 hits before we attack)
	call DoesAIOutSpeedPlayer
	jr c, .check_2hko
	call CanPlayer2HKO
	jmp c, StandardDiscourage

.check_2hko
	; We're faster, but still vulnerable on charge turn
	call CanPlayer2HKO
	jmp c, StandardDiscourage

	ret

.discourage_rain
	call AI_90_10
	ret c

	inc [hl]
	inc [hl]
	ret

.encourage
	call AI_80_20
	ret c

	dec [hl]
	dec [hl]
	ret

AI_Smart_Thunder:
AI_Smart_Hurricane:
; 80% chance to encourage this move when it's raining
; 90% chance to discourage this move when it's sunny

	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	jr z, .encourage

	cp WEATHER_SUN
	ret nz

	call AI_90_10
	ret c

	inc [hl]
	inc [hl]
	ret

.encourage
	call AI_80_20
	ret c

	dec [hl]
	dec [hl]
	ret

AI_Smart_HealLegendaries:
; healing thresholds of their own in AI_Smart_Heal
	dw LUGIA
	dw HO_OH
	dw MEWTWO
	dw -1 ; end
