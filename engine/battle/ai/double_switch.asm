; Switching against the player's likely switch-in.

DEF MSIM_SAVED_FIELD_LENGTH EQU 7 + NUM_BATTLE_STATS * 2 + 13 + 4 + 1 + 1 + 1 + 2 + 2
	assert wMSimSavedPreReset - wMSimSavedField == MSIM_SAVED_FIELD_LENGTH
DEF MSIM_SAVED_PLAYER_LENGTH EQU 35 ; wBattleMonSpecies .. wBattleMonStructEnd
	assert wBattleMonStructEnd - wBattleMonSpecies == MSIM_SAVED_PLAYER_LENGTH

MSim_DoubleSwitch:
; (AI_MatchupSwitch: the mon that's out beats the player's mon).
; The player will likely switch out (AI_PlayerLikelySwitches) and has a
; healthy mon that resists every attack of this one (AI_WallingSwitchIn). If
; this mon also loses the 1-on-1 to that mon, switch now to one that beats it
; (the two switches happen together: no hit on the way in) and also beats the
; player's mon that's out now (coming in to its hit, in case it stays).
; Return carry and a = the OT party index to switch to.
	farcall AI_PlayerLikelySwitches
	ret nc
	farcall AI_WallingSwitchIn ; c = that mon
	ret nc
	; (MSim_Begin keeps its saves on the stack: not across it)
	ld a, c
	ld [wAIPredictTypes], a
	call MSim_Begin
	; keep the player's mon and the field (MSim_SaveField will hold the
	; switch-in's)
	call MSim_SavePlayerMon
	ld a, [wAIPredictTypes]
	ld c, a
	call MSim_LoadPlayerMon
	call MSim_SaveField

	; does the mon that's out beat it too?
	call MSim_SetupActive
	call MSim_RunBest
	jr c, .stay
	xor a ; (no hit on the way in)
	ld [wMSimMode], a
	call MSim_FindBest
	ld a, [wMSimBestIndex]
	cp $ff
	jr z, .stay
	ld [wAIPredictTypes + 1], a
	call MSim_PutBackPlayer
	; it must also beat the player's mon that's out now
	ld a, [wAIPredictTypes + 1]
	ld b, a
	ld a, 1 << MSIM_MODE_ENTRY_HIT_F
	ld [wMSimMode], a
	call MSim_TryCandidate
	sbc a ; $ff: it wins
	ld [wAIPredictTypes], a
	xor a
	ld [wMSimMode], a
	call MSim_End
	ld a, [wAIPredictTypes]
	and a
	ret z
	ld a, [wAIPredictTypes + 1]
	scf
	ret

.stay
	xor a
	ld [wMSimMode], a
	call MSim_PutBackPlayer
	call MSim_End
	and a
	ret

MSim_SavePlayerMon:
; Keep the player's mon and the field (MSim_PutBackPlayer puts them back)
; before MSim_LoadPlayerMon loads another of the player's mons.
	ld hl, wBattleMonSpecies
	ld de, wMSimSavedPlayerMon
	ld c, MSIM_SAVED_PLAYER_LENGTH
	call MSim_ToSaveBank
	ld hl, wPlayerStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_ToSaveBank
	ld hl, wPlayerSubStatus5
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wPlayerEncoreCount
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wPlayerToxicCount
	ld c, 1
	call MSim_ToSaveBank
	ld hl, wMSimSavedField
	ld de, wMSimSavedFieldCopy
	ld c, MSIM_SAVED_FIELD_LENGTH
	jmp MSim_CopyInSaveBank

MSim_PutBackPlayer:
	xor a ; (no hits kept against the other mon)
	ld [wMSimHitsCached], a
	ld hl, wMSimSavedPlayerMon
	ld de, wBattleMonSpecies
	ld c, MSIM_SAVED_PLAYER_LENGTH
	call MSim_FromSaveBank
	ld de, wPlayerStats
	ld c, NUM_BATTLE_STATS * 2
	call MSim_FromSaveBank
	ld de, wPlayerSubStatus5
	ld c, 1
	call MSim_FromSaveBank
	ld de, wPlayerEncoreCount
	ld c, 1
	call MSim_FromSaveBank
	ld de, wPlayerToxicCount
	ld c, 1
	call MSim_FromSaveBank
	ld hl, wMSimSavedFieldCopy
	ld de, wMSimSavedField
	ld c, MSIM_SAVED_FIELD_LENGTH
	call MSim_CopyInSaveBank
	jmp MSim_RestoreField

MSim_LoadPlayerMon:
; c = a player party index: load that mon as the player's mon, as if it had
; just switched in (stat stages and battle substatus reset; as InitBattleMon,
; without the switch-out and popup effects).
	ld a, c
	ld hl, wPartyMon1Species
	call GetPartyLocation
	ld de, wBattleMonSpecies
	ld bc, MON_ID
	call CopyBytes
	ld bc, MON_HIDDEN_POWER - MON_ID
	add hl, bc
	ld de, wBattleMonHiddenPowerType
	ld bc, MON_POKERUS - MON_HIDDEN_POWER
	call CopyBytes
	inc hl
	inc hl
	inc hl
	ld de, wBattleMonLevel
	ld bc, PARTYMON_STRUCT_LENGTH - MON_LEVEL
	call CopyBytes
	ld a, [wBattleMonSpecies]
	ld de, BaseData + BASE_TYPES
	ld bc, BASE_DATA_SIZE
	call GetSpeciesTableEntry
	ld de, wBattleMonType1
	ld bc, 2
	ld a, BANK(BaseData)
	call FarCopyBytes
	ld hl, wBattleMonAttack
	ld de, wPlayerStats
	ld bc, NUM_BATTLE_STATS * 2
	call CopyBytes
	ld hl, wPlayerStatLevels
	ld a, BASE_STAT_LEVEL
	ld c, MSIM_SAVED_LEVELS_LENGTH
.levels
	ld [hli], a
	dec c
	jr nz, .levels
	xor a
	ld hl, wPlayerSubStatus1
	ld c, 5
.substatus
	ld [hli], a
	dec c
	jr nz, .substatus
	ld [wPlayerEncoreCount], a
	ld [wPlayerToxicCount], a
	ld [wPlayerTauntCount], a
	ld [wPlayerWrapCount], a
	ld [wEnemyWrapCount], a
	; as it comes in: its entry ability, the hazards on its side, its weather
	; shard
	newfarcall MSim_PlayerEntryAbilities ; engine/abilities/entry_sim.asm
	call MSim_PlayerHazards
	call MSim_PlayerShard
	ld a, [wMSimEntryPlayerStats]
	bit 1, a
	jr z, .player_stats
	ld a, 1
	ldh [hBattleTurn], a
	callfar CalcEnemyStats ; (status included)
.player_stats
	ld a, [wMSimEntryPlayerStats]
	bit 0, a
	jr z, .status
	xor a
	ldh [hBattleTurn], a
	farjp CalcPlayerStats ; (status included)
.status
	; paralysis and burn change its stats, as in battle
	farjp ApplyStatusEffectOnPlayerStats

MSim_PlayerHazards:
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
	call MSim_IsInFarAbilityList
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
	call MSim_IsInFarAbilityList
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
	call MSim_IsInFarAbilityList
	jr c, .stealth_rock
	ld a, 3
	call MSim_PlayerMaxShare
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
	call MSim_PlayerMaxShare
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
	ld a, [wBattleMonSpecies]
	ld hl, ResiliencePokemon_AI
	ld d, BANK(ResiliencePokemon_AI)
	call MSim_IsInFarAbilityList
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

MSim_PlayerShard:
; (MSim_LoadPlayerMon) A weather shard the player's mon holds sets its weather
; for 4 turns unless it's already up, and is used up (an Unburden mon gets +1
; Speed), as MSim_EntryShard does for the enemy's candidates.
	ld a, [wBattleMonItem]
	and a
	ret z
	ld b, a
	callfar GetItemHeldEffect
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
	ret z
	ld a, c
	ld [wBattleWeather], a
	ld a, 4
	ld [wWeatherCount], a
	xor a
	ld [wBattleMonItem], a
	ld a, [wNeutralizingGas]
	and %01
	ret nz
	ld a, [wBattleMonSpecies]
	newfarcall IsUnburdenSpecies
	ret nc
	ld hl, wPlayerSpdLevel
	inc [hl]
	ld a, [wMSimEntryPlayerStats]
	or %01
	ld [wMSimEntryPlayerStats], a
	ret

MSim_CopyInSaveBank:
; Copy c bytes from hl to de, both in the save bank.
	ldh a, [rSVBK]
	ld b, a
	di
	ld a, BANK(wMSimSavedStruct)
	ldh [rSVBK], a
.loop
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .loop
	ld a, b
	ldh [rSVBK], a
	ei
	ret

DEF MSIM_ANSWER_RUNS EQU 6
DEF MSIM_CLEAN_WIN EQU 255 / 8 ; (MSim_IsOnlyAnswer) a revenge kill

MSim_IsOnlyAnswer:
; (between MSim_Begin and MSim_End) b = OT party index. Carry if that
; mon is the only one of the enemy's that wins the 1-on-1 against one of the
; player's other healthy mons the AI has seen (wAIPlayerSeenMons), each coming
; in for free: it's kept for that mon. Against a weakened mon (half HP or
; less) only clean wins count (MSIM_CLEAN_WIN): it keeps its revenge killer. Afterwards the player's mon, the field,
; wMSimMode and the hits in wMSimHitsCache are as before (the hits against the
; other mons aren't cached: wMSimHitsOff). At most MSIM_ANSWER_RUNS fights
; are played out (about 3 frames each): past that it isn't kept. Uses
; wAIPredictTypes (the mon, the player's mon) and wAIPredictMoves (bit 7: the
; result; bit 6: the player's mon is weakened; the rest: fights left).
	ld a, b
	ld [wAIPredictTypes], a
	ld a, [wMSimMode]
	push af
	ld a, [wMSimHitsCached]
	push af
	call MSim_SavePlayerMon
	ld a, MSIM_ANSWER_RUNS + 1
	ld [wAIPredictMoves], a
	xor a
	ld [wAIPredictTypes + 1], a
.player_loop
	ld a, [wAIPredictTypes + 1]
	ld c, a
	ld a, [wPartyCount]
	cp c
	jr z, .done
	call .OtherSeenMon
	jr z, .next_player
	ld a, [wAIPredictTypes + 1]
	ld c, a
	call MSim_LoadPlayerMon
	call MSim_SaveField
	ld a, 1
	ld [wMSimHitsOff], a
	xor a
	ld [wMSimMode], a
	; a weakened mon (half HP or less): only a clean win counts (a revenge
	; kill that costs at most 1/8 of the HP), so the mon that does that is
	; kept for it
	call .Weakened
	; does it beat that mon?
	call .Budget
	jr z, .done
	ld a, [wAIPredictTypes]
	ld b, a
	call MSim_TryCandidate
	jr nc, .next_player
	call .Clean
	jr nc, .next_player
	; does another one (the mon that's out included)?
	ld b, 0
.other_loop
	ld a, [wOTPartyCount]
	cp b
	jr z, .only
	ld a, [wAIPredictTypes]
	cp b
	jr z, .next_other
	push bc
	call .Budget
	pop bc
	jr z, .done
	push bc
	call MSim_TryCandidate
	pop bc
	jr nc, .next_other
	call .Clean
	jr c, .next_player
.next_other
	inc b
	jr .other_loop

.only
	ld hl, wAIPredictMoves
	set 7, [hl]
	jr .done

.next_player
	ld hl, wAIPredictTypes + 1
	inc [hl]
	jr .player_loop

.done
	call MSim_PutBackPlayer
	xor a
	ld [wMSimHitsOff], a
	pop af
	ld [wMSimHitsCached], a
	pop af
	ld [wMSimMode], a
	ld a, [wAIPredictMoves]
	rla ; (bit 7: carry)
	ret

.Budget:
; z if no more fights may be played out; else one fewer is left.
	ld hl, wAIPredictMoves
	dec [hl]
	ld a, [hl]
	and $3f
	ret

.Weakened:
; wAIPredictMoves bit 6 = the player's mon (just loaded) has half its HP or
; less.
	ld hl, wAIPredictMoves
	res 6, [hl]
	ld a, [wBattleMonHP]
	ld b, a
	ld a, [wBattleMonHP + 1]
	ld c, a
	sla c
	rl b ; HP * 2
	ld a, [wBattleMonMaxHP + 1]
	sub c
	ld a, [wBattleMonMaxHP]
	sbc b
	ret c ; HP * 2 > max HP
	set 6, [hl]
	ret

.Clean:
; (a win: a = the share of its HP it lost) Carry if it counts: any win, or a
; clean one against a weakened mon (MSIM_CLEAN_WIN). Preserves bc.
	cp MSIM_CLEAN_WIN + 1
	ret c
	ld a, [wAIPredictMoves]
	bit 6, a
	scf
	ret z
	ccf
	ret

.OtherSeenMon:
; c = player party index: nz if it isn't the mon that's out, the AI has seen
; it, and it isn't fainted (or an Egg).
	ld a, [wCurBattleMon]
	cp c
	jr z, .no
	ld a, [wAIPlayerSeenMons]
	ld b, c
	inc b
.seen_bit
	rrca
	dec b
	jr nz, .seen_bit
	jr nc, .no
	ld hl, wPartySpecies
	ld b, 0
	add hl, bc
	ld a, [hl]
	cp EGG
	jr z, .no
	ld hl, wPartyMon1HP
	ld a, c
	call GetPartyLocation
	ld a, [hli]
	or [hl]
	ret
.no
	xor a
	ret

MSim_KeepAnswer:
; (AI_MatchupPick, after MSim_FindBest) when no mon wins, the one that
; does the most damage isn't sent in if it's the only answer to another of the
; player's mons (MSim_IsOnlyAnswer): the next one by damage instead, if any.
	ld a, [wMSimBestIndex]
	cp $ff
	ret nz
	ld a, [wMSimDealtIndex]
	cp $ff
	ret z
	ld a, [wMSimDealtIndex]
	ld b, a
	call MSim_IsOnlyAnswer
	ret nc
	ld a, [wMSimDealtIndex]
	push af
	call MSim_CandidateBit
	ld [wMSimExclude], a
	call MSim_FindBest
	xor a
	ld [wMSimExclude], a
	pop bc
	ld a, [wMSimDealtIndex]
	cp $ff
	ret nz
	ld a, b ; (nobody else does anything: it goes in after all)
	ld [wMSimDealtIndex], a
	ret

MSim_AnswerKept:
; (AI_MatchupSwitch, a switch only to do more damage) a = OT party index.
; carry if that mon is the only answer to another of the player's
; mons (MSim_IsOnlyAnswer): it isn't brought in to take hits. a = the index.
	ld [wAIPredictTypes], a
	call MSim_Begin
	ld a, [wAIPredictTypes]
	ld b, a
	call MSim_IsOnlyAnswer
	call MSim_End
	ld a, [wAIPredictMoves]
	rla ; (bit 7: carry)
	ld a, [wAIPredictTypes]
	ret
.no
	ld a, [wAIPredictTypes]
	and a
	ret

MSim_SwitchInDamages::
; (AI_PredictSwitchIn; use with newfarcall) c = the player's likely switch-in
; (party index), wAIPredictMoves = the enemy's tied attacks (bit = slot).
; e = the tied attacks that do less damage to that mon (as it comes in, its
; stat stages reset) than the best of them. Preserves hBattleTurn.
	ld a, c
	ld [wAIPredictTypes], a
	call MSim_Begin
	call MSim_SavePlayerMon
	ld a, [wAIPredictTypes]
	ld c, a
	call MSim_LoadPlayerMon
	call MSim_SaveField
	; each tied attack's damage (lowest roll) in wMSimContact (a word a slot)
	ld c, 0
.damage_loop
	ld a, [wAIPredictMoves]
	ld b, c
	inc b
.bit
	rrca
	dec b
	jr nz, .bit
	sbc a
	ld d, a ; $ff: a tied attack
	ld hl, wMSimContact
	ld b, 0
	add hl, bc
	add hl, bc
	xor a
	ld [hli], a
	ld [hl], a
	or d
	jr z, .next_damage
	push bc
	ld hl, wEnemyMonMoves
	add hl, bc
	ld b, [hl]
	ld a, MSIM_T1_CAPTURE
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Dmg], a
	ld [wMSimT1Dmg + 1], a
	call MSim_EnemyMoveDamage
	xor a
	ld [wMSimT1Kind], a
	pop bc
	ld hl, wMSimContact
	ld b, 0
	add hl, bc
	add hl, bc
	ld a, [wMSimT1Dmg]
	ld [hli], a
	ld a, [wMSimT1Dmg + 1]
	ld [hl], a
.next_damage
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .damage_loop
	; de = the best
	ld hl, wMSimContact
	ld de, 0
	ld a, NUM_MOVES
.best_loop
	push af
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	sub e
	ld a, b
	sbc d
	jr c, .best_next
	ld d, b
	ld e, c
.best_next
	pop af
	dec a
	jr nz, .best_loop
	; the tied attacks below it
	ld hl, wMSimContact
	ld bc, $0100 ; b = the slot's bit, c = the mask
.below_loop
	ld a, [hli]
	cp d
	jr c, .is_below
	jr nz, .not_below
	ld a, [hl]
	cp e
	jr nc, .not_below
.is_below
	ld a, c
	or b
	ld c, a
.not_below
	inc hl
	sla b
	ld a, b
	cp 1 << NUM_MOVES
	jr nz, .below_loop
	ld a, [wAIPredictMoves]
	and c
	ld [wAIPredictTypes + 1], a
	call MSim_PutBackPlayer
	call MSim_End
	ld a, [wAIPredictTypes + 1]
	ld e, a
	ret

MSim_FreeTurnWins::
; (AI_FreeLastingMove; use with newfarcall) Carry if the enemy's mon that's out
; still wins the 1-on-1 when it spends its first action on a move that does
; nothing in it (entry hazards, a screen for later, a status move that misses).
	call MSim_Begin
	ld a, [wMSimActiveCached]
	and a
	jr z, .compute
	call MSim_SetActiveHP
	ld a, MSIM_HITS_ACTIVE_SLOT
	call MSim_HitsLoad
	call MSim_SetupSides
	jr .run
.compute
	call MSim_SetupActive
.run
	; (as MSim_EvalSlot sets up a first-turn status move that does nothing)
	ld a, MSIM_T1_STATUS
	ld [wMSimT1Kind], a
	xor a
	ld [wMSimT1Effect], a
	ld [wMSimT1Dmg], a
	ld [wMSimT1Dmg + 1], a
	ld [wMSimHitContact + MSIM_HC_T1], a
	ld hl, wMSimRecoil
	res MSIM_T1_RECOIL_F, [hl]
	call MSim_RunVsSetup
	sbc a
	ld [wAIPredictTypes + 1], a
	xor a
	ld [wMSimT1Kind], a
	call MSim_End
	ld a, [wAIPredictTypes + 1]
	rla
	ret

MSim_PickVsSwitchIn:
; (AI_MatchupPick, after MSim_FindBest) When the player is likely to
; switch out (AI_PlayerLikelySwitches): the winner it picked should also beat
; the player's seen mon that walls it (AI_WallingSwitchIn), coming in for free
; (the player can switch on its next turn). If it doesn't, the next best
; winner that does is picked instead (if any).
	ld a, [wMSimBestIndex]
	cp $ff
	ret z
	farcall AI_PlayerLikelySwitches
	ret nc
	ld a, [wMSimBestIndex]
	ld b, a
	call .BeatsSwitchIn
	ret c
	ld a, [wMSimBestIndex]
	push af
	call MSim_CandidateBit
	ld [wMSimExclude], a
	call MSim_FindBest
	xor a
	ld [wMSimExclude], a
	ld a, [wMSimBestIndex]
	cp $ff
	jr z, .back
	ld b, a
	call .BeatsSwitchIn
	jr nc, .back
	pop af
	ret
.back
	pop af
	ld [wMSimBestIndex], a
	ret

.BeatsSwitchIn:
; b = OT party index: carry if it beats the player's mon that walls its
; attacks (or there's none).
	ld a, b
	ld [wAIPredictTypes], a
	call MSim_LoadCandidate
	farcall AI_WallingSwitchIn ; c = that mon
	jr c, .walled
	scf
	ret
.walled
	ld a, [wMSimMode]
	push af
	ld a, [wMSimHitsCached]
	push af
	push bc
	call MSim_SavePlayerMon
	pop bc
	call MSim_LoadPlayerMon
	call MSim_SaveField
	ld a, 1
	ld [wMSimHitsOff], a
	xor a
	ld [wMSimMode], a
	ld a, [wAIPredictTypes]
	ld b, a
	call MSim_TryCandidate
	sbc a
	ld [wAIPredictTypes + 1], a
	call MSim_PutBackPlayer
	xor a
	ld [wMSimHitsOff], a
	pop af
	ld [wMSimHitsCached], a
	pop af
	ld [wMSimMode], a
	ld a, [wAIPredictTypes + 1]
	rla
	ret
