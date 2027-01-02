; ==============================================
; === AI: entry abilities in the matchup sim ===
; ==============================================
; The AI's 1-on-1 simulation (engine/battle/ai/matchup.asm) loads a benched
; mon into wEnemyMon to play out "what if it came in now". MSim_EntryEffects
; then does to the field what that mon's entry ability would do as it comes
; in, so the AI values its switch-ins (and the mon it sends in after a KO)
; with them: Intimidate against a physical sweeper, Fog of War against a
; boosted one, Drizzle against a Fire type, Neutralizing Gas against an
; ability that walls it, and so on. MSim_LoadCandidate first puts back the
; real field (MSim_RestoreField), and MSim_End does too.
;
; Simulated (in the order the abilities go off):
; - Neutralizing Gas: worked out for the pair (it can also switch off the
;   candidate's own ability, or the player's);
; - weather (Drizzle, Drought, Sand Stream, Snow Warning) for good;
; - a weather shard (Rain / Sun / Sand / Frost Shard) it holds: it sets its
;   weather for 4 turns unless that weather is already up, as the real entry
;   items do after every entry ability (even one Neutralizing Gas switches
;   off); it's used up (an Unburden mon gets +2 Speed). So the AI values a
;   switch-in for the weather it brings;
; - Natural Cure: no status;
; - Seedfall: Leech Seed on the player's mon;
; - stat stages: Defense Mode, Fortify, Battle Stance, Battle Drive,
;   Download, Fade In (its own); Intimidate, Menace, Stifling Aura, Infernal
;   Howl (the player's: not through a Substitute, Resilience, and not the
;   Attack drop on Scrappy / Oblivious; Contrary turns them around); Fog of War (resets
;   the player's raised stats);
; - Clean Sweep (weather and screens gone), Light / Reflect Barrier, Sanctuary
;   (Safeguard: the player's status moves and Toxic Spikes don't land),
;   Siegebreaker (the player's screens gone), Chrono Shift (Trick Room);
; - True Sight (Foresight), Disarm (the player's item knocked off: +1 Speed
;   for an Unburden mon).
; - Provocateur (Taunt: the player's heal moves don't count), Allure
;   (infatuated: the player's hits count half), Imposter (a copy of the
;   player's mon: species, moves, types, stats and stat stages; not of a
;   mon that has Transformed or is in Fly / Dig, nor through a Substitute,
;   unless it has Infiltrator).
; - Snow Cloak: +1 evasion if snow is up once its ability and shard have
;   gone off (it has only just come in, so its boost is still to come).
; Chaotic Boost's stat is random: MSim_TryCandidate counts it as a small
; bonus instead (IsChaoticBoostActive_Far).
; Hazard layers (Rock Snare...) and Spin Guard don't change a 1-on-1: their
; worth later in the battle is MSim_TeamValue (engine/battle/ai/matchup.asm).

DEF MSIM_ATK EQU 0 ; (wPlayerStatLevels / wEnemyStatLevels offsets)
DEF MSIM_DEF EQU 1
DEF MSIM_SPD EQU 2
DEF MSIM_SAT EQU 3
DEF MSIM_SDF EQU 4
DEF MSIM_ACC EQU 5
DEF MSIM_EVA EQU 6

MSim_EntryEffects::
; (before MSim_LoadCandidate works out the candidate's stats)
; The candidate's entry ability, then its held weather shard (in the game
; the entry items run after every entry ability).
	call MSim_EntryAbilities
	call MSim_EntryShard
	; fallthrough

MSim_EntrySnowCloak:
; +1 evasion if it has Snow Cloak (not suppressed) and snow is up.
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	ret nz
	ld a, [wEnemyMonSpecies]
	ld hl, SnowCloakPokemon
	call IsInAbilityList
	ret nc
	lb bc, MSIM_EVA, 1
	jmp MSim_EntryAbilities.raise_own

MSim_EntryShard:
; If the candidate holds a weather shard and its weather isn't up yet: set it
; (4 turns, as StartWeatherItem), use the shard up and give an Unburden mon
; +2 Speed. Neutralizing Gas doesn't affect items, only Unburden.
	ld a, [wEnemyMonItem]
	and a
	ret z
	ld b, a
	farcall GetItemHeldEffect
	ld a, b
	ld c, WEATHER_RAIN
	cp HELD_SET_RAIN
	jr z, .got_weather
	ld c, WEATHER_SUN
	cp HELD_SET_SUN
	jr z, .got_weather
	ld c, WEATHER_SANDSTORM
	cp HELD_SET_SAND
	jr z, .got_weather
	ld c, WEATHER_SNOW
	cp HELD_SET_SNOW
	ret nz
.got_weather
	ld a, [wBattleWeather]
	cp c
	ret z ; already up: it keeps the shard
	ld a, c
	ld [wBattleWeather], a
	ld a, 4
	ld [wWeatherCount], a
	xor a
	ld [wEnemyMonItem], a
	; Unburden (switched off by the player's Neutralizing Gas)
	ld a, [wNeutralizingGas]
	and %10
	ret nz
	ld a, [wEnemyMonSpecies]
	farcall IsUnburdenSpecies
	ret nc
	ld hl, wEnemyStatLevels
	lb bc, MSIM_SPD, 2
	jmp MSim_RaiseLevel

MSim_EntryAbilities:
	; Neutralizing Gas (and Ultimate) for this pair (as UpdateNeutralizingGas)
	farcall NeutralizingGasBits ; engine/abilities/ultimate.asm
	ld [wNeutralizingGas], a
	and %10
	ret nz ; the candidate's ability is suppressed: nothing happens

	xor a
	ld [wMSimEntryPlayerStats], a

	call GetEnemyAbilityCache
	inc hl
	inc hl
	inc hl ; cat_hi
	bit ABCAT_ENTRY_F, [hl]
	ret z

	; weather
	ld hl, DrizzlePokemon
	ld b, WEATHER_RAIN
	call .weather
	ld hl, DroughtPokemon
	ld b, WEATHER_SUN
	call .weather
	ld hl, SandStreamPokemon
	ld b, WEATHER_SANDSTORM
	call .weather
	ld hl, SnowWarningPokemon
	ld b, WEATHER_SNOW
	call .weather

	; Natural Cure
	ld hl, NaturalCurePokemon
	call .has
	jr nc, .no_cure
	xor a
	ld [wEnemyMonStatus], a
.no_cure

	; Seedfall
	ld hl, SeedfallPokemon
	call .has
	jr nc, .no_seed
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .no_seed
	ld a, [wBattleMonType1]
	cp GRASS
	jr z, .no_seed
	ld a, [wBattleMonType2]
	cp GRASS
	jr z, .no_seed
	ld hl, wPlayerSubStatus4
	set SUBSTATUS_LEECH_SEED, [hl]
.no_seed

	; its own stats
	ld hl, DefenseModePokemon
	call .has
	jr nc, .no_defense_mode
	lb bc, MSIM_DEF, 2
	call .raise_own
	lb bc, MSIM_SDF, 2
	call .raise_own
.no_defense_mode
	ld hl, FortifyPokemon
	call .has
	jr nc, .no_fortify
	lb bc, MSIM_DEF, 1
	call .raise_own
	lb bc, MSIM_SDF, 1
	call .raise_own
.no_fortify
	ld hl, BattleStancePokemon
	call .has
	lb bc, MSIM_DEF, 1
	call c, .raise_own
	ld hl, BattleDrivePokemon
	call .has
	lb bc, MSIM_ATK, 1
	call c, .raise_own
	ld hl, FadeInPokemon
	call .has
	lb bc, MSIM_EVA, 1
	call c, .raise_own
	ld hl, DownloadPokemon
	call .has
	jr nc, .no_download
	; Attack if the foe's Defense is lower than its Sp. Def, else Sp. Atk
	ld hl, wBattleMonDefense + 1
	ld a, [wBattleMonSpclDef + 1]
	ld c, a
	ld a, [hld]
	sub c
	ld a, [wBattleMonSpclDef]
	ld c, a
	ld a, [hl]
	sbc c
	lb bc, MSIM_ATK, 1
	jr c, .download
	ld b, MSIM_SAT
.download
	call .raise_own
.no_download

	; the player's stats
	ld hl, IntimidatePokemon
	call .has
	jr nc, .no_intimidate
	ld a, [wBattleMonSpecies]
	push af
	call IsSpeciesSuppressed
	jr c, .intimidate_works
	farcall IsScrappySpecies
	jr c, .intimidate_blocked
.intimidate_works
	pop af
	farcall IsObliviousSpecies
	lb bc, MSIM_ATK, 1
	call nc, .lower_player
	jr .no_intimidate
.intimidate_blocked
	pop af
.no_intimidate
	; Menace: Attack (not on Scrappy / Oblivious) and Speed
	ld hl, MenacePokemon
	call .has
	jr nc, .no_menace
	ld a, [wBattleMonSpecies]
	push af
	call IsSpeciesSuppressed
	jr c, .menace_attack
	farcall IsScrappySpecies
	jr c, .menace_speed
.menace_attack
	pop af
	push af
	farcall IsObliviousSpecies
	lb bc, MSIM_ATK, 1
	call nc, .lower_player
.menace_speed
	pop af
	lb bc, MSIM_SPD, 1
	call .lower_player
.no_menace
	ld hl, StiflingAuraPokemon
	call .has
	lb bc, MSIM_SPD, 1
	call c, .lower_player
	ld hl, InfernalHowlPokemon
	call .has
	lb bc, MSIM_SAT, 1
	call c, .lower_player

	; the field
	ld hl, CleanSweepPokemon
	call .has
	jr nc, .no_clean_sweep
	; (as Defog: the weather ends this turn)
	ld a, 1
	ld [wWeatherCount], a
	xor a
	ld [wPlayerScreens], a
	ld [wEnemyScreens], a
.no_clean_sweep
	ld hl, LightBarrierPokemon
	call .has
	jr nc, .no_light_barrier
	ld hl, wEnemyScreens
	bit SCREENS_LIGHT_SCREEN, [hl]
	jr nz, .no_light_barrier
	set SCREENS_LIGHT_SCREEN, [hl]
	ld a, 5
	ld [wEnemyLightScreenCount], a
.no_light_barrier
	ld hl, ChronoShiftPokemon
	call .has
	jr nc, .no_chrono_shift
	ld a, [wTrickRoomCount]
	and a
	jr nz, .no_chrono_shift
	ld a, 5
	ld [wTrickRoomCount], a
.no_chrono_shift
	ld hl, ReflectBarrierPokemon
	call .has
	jr nc, .no_reflect_barrier
	ld hl, wEnemyScreens
	bit SCREENS_REFLECT, [hl]
	jr nz, .no_reflect_barrier
	set SCREENS_REFLECT, [hl]
	ld a, 5
	ld [wEnemyReflectCount], a
.no_reflect_barrier
	; Sanctuary: Safeguard (no status moves or Toxic Spikes on it)
	ld hl, SanctuaryPokemon
	call .has
	jr nc, .no_sanctuary
	ld hl, wEnemyScreens
	bit SCREENS_SAFEGUARD, [hl]
	jr nz, .no_sanctuary
	set SCREENS_SAFEGUARD, [hl]
	ld a, 5
	ld [wEnemySafeguardCount], a
.no_sanctuary
	ld hl, TrueSightPokemon
	call .has
	jr nc, .no_true_sight
	ld hl, wPlayerSubStatus1
	set SUBSTATUS_IDENTIFIED, [hl]
.no_true_sight
	ld hl, FogOfWarPokemon
	call .has
	jr nc, .no_fog
	ld hl, wPlayerStatLevels
	ld b, wPlayerEvaLevel - wPlayerAtkLevel + 1
.fog_check
	ld a, [hli]
	cp BASE_STAT_LEVEL + 1
	jr nc, .fog
	dec b
	jr nz, .fog_check
	jr .no_fog
.fog
	; Haze: the player's stats back to normal (the candidate's are, as it
	; only just came in)
	ld hl, wPlayerStatLevels
	ld a, BASE_STAT_LEVEL
	ld bc, wPlayerEvaLevel - wPlayerAtkLevel + 1
	rst ByteFill
	ld a, 1
	ld [wMSimEntryPlayerStats], a
.no_fog
	ld hl, SiegebreakerPokemon
	call .has
	jr nc, .no_siegebreaker
	ld hl, wPlayerScreens
	res SCREENS_REFLECT, [hl]
	res SCREENS_LIGHT_SCREEN, [hl]
.no_siegebreaker
	ld hl, DisarmPokemon
	call .has
	jr nc, .no_disarm
	ld a, [wBattleMonItem]
	and a
	jr z, .no_disarm
	xor a
	ld [wBattleMonItem], a
	; Unburden: losing it makes the player's mon faster
	ld a, [wBattleMonSpecies]
	farcall IsUnburdenSpecies
	jr nc, .no_disarm
	ld hl, wPlayerStatLevels
	lb bc, MSIM_SPD, 2
	call MSim_RaiseLevel
	ld a, 1
	ld [wMSimEntryPlayerStats], a
.no_disarm

	; Provocateur: Taunt (the player's mon can't use its heal moves)
	ld hl, ProvocateurPokemon
	call .has
	jr nc, .no_provocateur
	ld a, [wPlayerTauntCount]
	and a
	jr nz, .no_provocateur
	ld a, 3
	ld [wPlayerTauntCount], a
.no_provocateur
	; Allure: infatuates a mon of the opposite gender (not Oblivious)
	ld hl, AllurePokemon
	call .has
	call c, .allure
	; Imposter: it becomes a copy of the player's mon (last: from here on
	; its species is the player's)
	ld hl, ImposterPokemon
	call .has
	call c, .imposter

	; the player's stats with their new stages
	ld a, [wMSimEntryPlayerStats]
	and a
	ret z
	xor a
	ldh [hBattleTurn], a
	farjp CalcPlayerStats

.allure
	ld a, [wBattleMonSpecies]
	farcall IsObliviousSpecies
	ret c
	; CheckOppositeGender compares the player's mon with wTempEnemyMonSpecies
	; and wEnemyMonDVs: the candidate's for a moment
	ld a, [wTempEnemyMonSpecies]
	push af
	ld a, [wEnemyMonSpecies]
	ld [wTempEnemyMonSpecies], a
	xor a
	ldh [hBattleTurn], a
	farcall CheckOppositeGender
	pop bc
	ld a, b
	ld [wTempEnemyMonSpecies], a
	ret c
	ld hl, wPlayerSubStatus1
	set SUBSTATUS_IN_LOVE, [hl]
	ret

.imposter
	; (Transform: not into a mon that has Transformed already or is out of
	; reach in Fly / Dig, nor a Substitute, D11, unless it has Infiltrator)
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TRANSFORMED, a
	ret nz
	ld a, [wPlayerSubStatus3]
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret nz
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr z, .copy
	ld a, 1
	ldh [hBattleTurn], a
	farcall InfiltratorBypass ; engine/abilities/infiltrator.asm
	ret nc
.copy
	; species, moves (with PP), DVs, types, stats and stat stages
	ld a, [wBattleMonSpecies]
	ld [wEnemyMonSpecies], a
	ld hl, wBattleMonMoves
	ld de, wEnemyMonMoves
	ld bc, NUM_MOVES
	rst CopyBytes
	ld hl, wEnemyMonPP
	ld a, 5
	ld bc, NUM_MOVES
	rst ByteFill
	ld a, [wBattleMonDVs]
	ld [wEnemyMonDVs], a
	ld a, [wBattleMonDVs + 1]
	ld [wEnemyMonDVs + 1], a
	ld a, [wBattleMonType1]
	ld [wEnemyMonType1], a
	ld a, [wBattleMonType2]
	ld [wEnemyMonType2], a
	ld hl, wPlayerStats
	ld de, wEnemyStats
	ld bc, NUM_BATTLE_STATS * 2
	rst CopyBytes
	ld hl, wPlayerStatLevels
	ld de, wEnemyStatLevels
	ld bc, wPlayerEvaLevel - wPlayerAtkLevel + 1
	rst CopyBytes
	ld hl, wEnemySubStatus5
	set SUBSTATUS_TRANSFORMED, [hl]
	ret


.has
; Carry if the candidate is in ability list hl.
	ld a, [wEnemyMonSpecies]
	jmp IsInAbilityList

.weather
; Weather b if the candidate is in list hl (for good, as SetEntryWeather).
	push bc
	call .has
	pop bc
	ret nc
	ld a, [wBattleWeather]
	cp b
	ret z ; already up: its turns stay as they are
	ld a, b
	ld [wBattleWeather], a
	ld a, WEATHER_PERMANENT
	ld [wWeatherCount], a
	ret

.raise_own
; Raise the candidate's stat b by c stages (lowered if it has Contrary).
	ld a, [wEnemyMonSpecies]
	farcall IsContrarySpecies
	ld hl, wEnemyStatLevels
	jr nc, MSim_RaiseLevel
	jr MSim_LowerLevel

.lower_player
; Lower the player's stat b by c stages (raised if it has Contrary), unless
; it's behind a Substitute or has Resilience, or Mist (D12).
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wBattleMonSpecies]
	push bc
	ld hl, ResiliencePokemon
	ld d, BANK(ResiliencePokemon)
	call MSim_FarAbilityList
	pop bc
	ret c
	ld a, 1
	ld [wMSimEntryPlayerStats], a
	ld a, [wBattleMonSpecies]
	farcall IsContrarySpecies
	ld hl, wPlayerStatLevels
	jr c, MSim_RaiseLevel
	ld a, [wPlayerScreens]
	bit SCREENS_MIST, a
	ret nz
	; fallthrough

MSim_LowerLevel:
; Stat level b at hl -= c (not below 1).
	ld a, l
	add b
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	sub c
	jr c, .min
	jr nz, .ok
.min
	ld a, 1
.ok
	ld [hl], a
	ret

MSim_RaiseLevel:
; Stat level b at hl += c (not above MAX_STAT_LEVEL).
	ld a, l
	add b
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	add c
	cp MAX_STAT_LEVEL + 1
	jr c, .ok
	ld a, MAX_STAT_LEVEL
.ok
	ld [hl], a
	ret

MSim_PlayerEntryAbilities::
; (MSim_LoadPlayerMon: one of the player's mons played out as coming in) What
; its entry ability does that changes a 1-on-1, as MSim_EntryAbilities does
; for the enemy's candidates, with the sides swapped: weather, Natural Cure,
; Seedfall, its own stat boosts (Defense Mode, Fortify, Battle Stance, Battle
; Drive, Fade In, Download), Intimidate / Menace / Stifling Aura / Infernal Howl and
; Fog of War on the enemy's mon that's out, Clean Sweep, Light / Reflect
; Barrier, Sanctuary, Siegebreaker, Chrono Shift, Provocateur.
; wMSimEntryPlayerStats: bit 0 = the player's stages changed, bit 1 = the
; enemy's (the caller works the stats out again).
	xor a
	ld [wMSimEntryPlayerStats], a
	; Neutralizing Gas (and Ultimate) for this pair (as UpdateNeutralizingGas)
	farcall NeutralizingGasBits ; engine/abilities/ultimate.asm
	ld [wNeutralizingGas], a
	and %01
	ret nz ; (the enemy's Neutralizing Gas or Ultimate)

	ld hl, DrizzlePokemon
	ld b, WEATHER_RAIN
	call .weather
	ld hl, DroughtPokemon
	ld b, WEATHER_SUN
	call .weather
	ld hl, SandStreamPokemon
	ld b, WEATHER_SANDSTORM
	call .weather
	ld hl, SnowWarningPokemon
	ld b, WEATHER_SNOW
	call .weather

	ld hl, NaturalCurePokemon
	call .has
	jr nc, .no_cure
	xor a
	ld [wBattleMonStatus], a
.no_cure
	ld hl, SeedfallPokemon
	call .has
	jr nc, .no_seed
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	jr nz, .no_seed
	ld a, [wEnemyMonType1]
	cp GRASS
	jr z, .no_seed
	ld a, [wEnemyMonType2]
	cp GRASS
	jr z, .no_seed
	ld hl, wEnemySubStatus4
	set SUBSTATUS_LEECH_SEED, [hl]
.no_seed

	; its own stats
	ld hl, DefenseModePokemon
	call .has
	jr nc, .no_defense_mode
	lb bc, MSIM_DEF, 2
	call .raise_own
	lb bc, MSIM_SDF, 2
	call .raise_own
.no_defense_mode
	ld hl, FortifyPokemon
	call .has
	jr nc, .no_fortify
	lb bc, MSIM_DEF, 1
	call .raise_own
	lb bc, MSIM_SDF, 1
	call .raise_own
.no_fortify
	ld hl, BattleStancePokemon
	call .has
	lb bc, MSIM_DEF, 1
	call c, .raise_own
	ld hl, BattleDrivePokemon
	call .has
	lb bc, MSIM_ATK, 1
	call c, .raise_own
	ld hl, FadeInPokemon
	call .has
	lb bc, MSIM_EVA, 1
	call c, .raise_own
	ld hl, DownloadPokemon
	call .has
	jr nc, .no_download
	ld hl, wEnemyMonDefense + 1
	ld a, [wEnemyMonSpclDef + 1]
	ld c, a
	ld a, [hld]
	sub c
	ld a, [wEnemyMonSpclDef]
	ld c, a
	ld a, [hl]
	sbc c
	lb bc, MSIM_ATK, 1
	jr c, .download
	ld b, MSIM_SAT
.download
	call .raise_own
.no_download

	; the enemy's stats
	ld hl, IntimidatePokemon
	call .has
	jr nc, .no_intimidate
	ld a, [wEnemyMonSpecies]
	push af
	call IsSpeciesSuppressed
	jr c, .intimidate_works
	farcall IsScrappySpecies
	jr c, .intimidate_blocked
.intimidate_works
	pop af
	farcall IsObliviousSpecies
	lb bc, MSIM_ATK, 1
	call nc, .lower_enemy
	jr .no_intimidate
.intimidate_blocked
	pop af
.no_intimidate
	; Menace: Attack (not on Scrappy / Oblivious) and Speed
	ld hl, MenacePokemon
	call .has
	jr nc, .no_menace
	ld a, [wEnemyMonSpecies]
	push af
	call IsSpeciesSuppressed
	jr c, .menace_attack
	farcall IsScrappySpecies
	jr c, .menace_speed
.menace_attack
	pop af
	push af
	farcall IsObliviousSpecies
	lb bc, MSIM_ATK, 1
	call nc, .lower_enemy
.menace_speed
	pop af
	lb bc, MSIM_SPD, 1
	call .lower_enemy
.no_menace
	ld hl, StiflingAuraPokemon
	call .has
	lb bc, MSIM_SPD, 1
	call c, .lower_enemy
	ld hl, InfernalHowlPokemon
	call .has
	lb bc, MSIM_SAT, 1
	call c, .lower_enemy
	ld hl, FogOfWarPokemon
	call .has
	jr nc, .no_fog
	ld hl, wEnemyStatLevels
	ld c, wEnemyEvaLevel - wEnemyAtkLevel + 1
.fog
	ld a, [hli]
	cp BASE_STAT_LEVEL + 1
	jr nc, .haze
	dec c
	jr nz, .fog
	jr .no_fog
.haze
	; (lowered stages go too)
	ld hl, wEnemyStatLevels
	ld a, BASE_STAT_LEVEL
	ld bc, wEnemyEvaLevel - wEnemyAtkLevel + 1
	rst ByteFill
	ld a, [wMSimEntryPlayerStats]
	or %10
	ld [wMSimEntryPlayerStats], a
.no_fog

	; the field
	ld hl, CleanSweepPokemon
	call .has
	jr nc, .no_clean_sweep
	; (as Defog: the weather ends this turn)
	ld a, 1
	ld [wWeatherCount], a
	xor a
	ld [wPlayerScreens], a
	ld [wEnemyScreens], a
.no_clean_sweep
	ld hl, LightBarrierPokemon
	call .has
	jr nc, .no_light_barrier
	ld hl, wPlayerScreens
	bit SCREENS_LIGHT_SCREEN, [hl]
	jr nz, .no_light_barrier
	set SCREENS_LIGHT_SCREEN, [hl]
	ld a, 5
	ld [wPlayerLightScreenCount], a
.no_light_barrier
	ld hl, ReflectBarrierPokemon
	call .has
	jr nc, .no_reflect_barrier
	ld hl, wPlayerScreens
	bit SCREENS_REFLECT, [hl]
	jr nz, .no_reflect_barrier
	set SCREENS_REFLECT, [hl]
	ld a, 5
	ld [wPlayerReflectCount], a
.no_reflect_barrier
	ld hl, SanctuaryPokemon
	call .has
	jr nc, .no_sanctuary
	ld hl, wPlayerScreens
	bit SCREENS_SAFEGUARD, [hl]
	jr nz, .no_sanctuary
	set SCREENS_SAFEGUARD, [hl]
	ld a, 5
	ld [wPlayerSafeguardCount], a
.no_sanctuary
	ld hl, SiegebreakerPokemon
	call .has
	jr nc, .no_siegebreaker
	ld hl, wEnemyScreens
	res SCREENS_REFLECT, [hl]
	res SCREENS_LIGHT_SCREEN, [hl]
.no_siegebreaker
	ld hl, ChronoShiftPokemon
	call .has
	jr nc, .no_chrono_shift
	ld a, [wTrickRoomCount]
	and a
	jr nz, .no_chrono_shift
	ld a, 5
	ld [wTrickRoomCount], a
.no_chrono_shift
	ld hl, ProvocateurPokemon
	call .has
	ret nc
	ld a, [wEnemyTauntCount]
	and a
	ret nz
	ld a, 3
	ld [wEnemyTauntCount], a
	ret

.has
; Carry if the player's mon is in ability list hl.
	ld a, [wBattleMonSpecies]
	jmp IsInAbilityList

.weather
	push bc
	call .has
	pop bc
	ret nc
	ld a, [wBattleWeather]
	cp b
	ret z ; already up: its turns stay as they are
	ld a, b
	ld [wBattleWeather], a
	ld a, WEATHER_PERMANENT
	ld [wWeatherCount], a
	ret

.raise_own
	ld a, [wMSimEntryPlayerStats]
	or %01
	ld [wMSimEntryPlayerStats], a
	ld a, [wBattleMonSpecies]
	farcall IsContrarySpecies
	ld hl, wPlayerStatLevels
	jmp nc, MSim_RaiseLevel
	jmp MSim_LowerLevel

.lower_enemy
; Lower the enemy's stat b by c stages (raised with Contrary), unless it's
; behind a Substitute or has Resilience, or Mist (D12).
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_SUBSTITUTE, a
	ret nz
	ld a, [wEnemyMonSpecies]
	push bc
	ld hl, ResiliencePokemon
	ld d, BANK(ResiliencePokemon)
	call MSim_FarAbilityList
	pop bc
	ret c
	ld a, [wMSimEntryPlayerStats]
	or %10
	ld [wMSimEntryPlayerStats], a
	ld a, [wEnemyMonSpecies]
	farcall IsContrarySpecies
	ld hl, wEnemyStatLevels
	jmp c, MSim_RaiseLevel
	ld a, [wEnemyScreens]
	bit SCREENS_MIST, a
	ret nz
	jmp MSim_LowerLevel

MSim_FarAbilityList:
; Carry if species a is in the $ff-terminated ability list d:hl (and its
; ability isn't suppressed by Neutralizing Gas). Preserves d.
	call IsSpeciesSuppressed
	ccf
	ret nc
	jmp IsInFarSpeciesList

IsChaoticBoostActive_Far::
; Carry if species a has Chaotic Boost and Neutralizing Gas doesn't suppress
; it (for the AI: a random +1 as it comes in). Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld hl, ChaoticBoostPokemon
	call IsInAbilityList
	jmp PopBCDEHL
