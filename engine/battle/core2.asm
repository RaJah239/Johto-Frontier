InitBackPic:
	call GetTrainerBackpic
CopyBackpic:
; Also load the backpic into vTiles0 for the OAM copy. Loading it from
; its source again (GDMA) is much faster than copying it out of
; vTiles2 (VRAM to VRAM goes through Request2bpp, several frames).
	ld de, vTiles0
	call GetTrainerBackpicToDE
	call .LoadTrainerBackpicAsOAM
	ld a, $31
	ldh [hGraphicStartTile], a
	hlcoord 2, 6
	lb bc, 6, 6
	farjp PlaceGraphic

.LoadTrainerBackpicAsOAM:
	ld hl, wShadowOAMSprite00
	xor a
	ldh [hMapObjectIndex], a
	ld b, 6
	ld e, (SCREEN_WIDTH + 1) * TILE_WIDTH
.outer_loop
	ld c, 3
	ld d, 8 * TILE_WIDTH
.inner_loop
	ld [hl], d ; y
	inc hl
	ld [hl], e ; x
	inc hl
	ldh a, [hMapObjectIndex]
	ld [hli], a ; tile id
	inc a
	ldh [hMapObjectIndex], a
	ld a, PAL_BATTLE_OB_PLAYER
	ld [hli], a ; attributes
	ld a, d
	add 1 * TILE_WIDTH
	ld d, a
	dec c
	jr nz, .inner_loop
	ldh a, [hMapObjectIndex]
	add $3
	ldh [hMapObjectIndex], a
	ld a, e
	add 1 * TILE_WIDTH
	ld e, a
	dec b
	jr nz, .outer_loop
	ret

ExitBattle:
	xor a
	ld [wTrainerRematchReduced], a
	call ReturnLentItems
	farcall UpdatePartyStats
	call .HandleEndOfBattle
	farcall AmbrosiaAfterBattle
	farjp CleanUpBattleRAM

.HandleEndOfBattle:
	ld a, [wLinkMode]
	and a
	jr z, .not_linked
	farcall ShowLinkBattleParticipantsAfterEnd
	ld c, 150
	call DelayFrames
	farjp DisplayLinkBattleResult

.not_linked
	ld a, [wBattleResult]
	and $f
	ret nz
	farcall CheckPayDay
	xor a
	ld [wForceEvolution], a
	farcall EvolveAfterBattle
	farjp GivePokerusAndConvertBerries

ReturnLentItems:
; Give back the items Knock Off, Thief and Trick moved (RecordPlayerItemLent),
; or after a trainer battle every held item (InitLentItems).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPartyItemsLent)
	ldh [rSVBK], a
	ld hl, wPartyItemsLent
	ld b, [hl]
	ld [hl], 0
	inc hl
	assert wPartyItemsBefore == wPartyItemsLent + 1
	ld de, wPartyMon1Item
	ld c, PARTY_LENGTH
.loop
	srl b
	jr nc, .next
	ld a, BANK(wPartyItemsLent)
	ldh [rSVBK], a
	ld a, [hl]
	push af
	ld a, BANK(wPartyMon1Item)
	ldh [rSVBK], a
	pop af
	ld [de], a
.next
	inc hl
	push hl
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .loop
	pop af
	ldh [rSVBK], a
	ret

GetTrainerBackpic:
; Load the player character's backpic (6x6) into VRAM starting from vTiles2 tile $31.
	ld de, vTiles2 tile $31
GetTrainerBackpicToDE:
; Same, to de.

; Special exception for Dude.
	ld b, BANK(DudeBackpic)
	ld hl, DudeBackpic
	ld a, [wBattleType]
	cp BATTLETYPE_TUTORIAL
	jr z, .Decompress

; What gender are we?
	ld a, [wPlayerSpriteSetupFlags]
	bit PLAYERSPRITESETUP_FEMALE_TO_MALE_F, a
	jr nz, .Chris
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .Chris

; It's a girl.
	farjp GetKrisBackpic

.Chris:
; It's a boy.
	ld b, BANK(ChrisBackpic)
	ld hl, ChrisBackpic

.Decompress:
	ld c, 7 * 7
	farjp DecompressGet2bpp

GetMovePower:
	ld a, b
	farcall MoveData_GetPower
	ld b, a
	ret

CheckPlayerLockedIn:
	ld a, [wPlayerSubStatus4]
	and 1 << SUBSTATUS_RECHARGE
	jr nz, .quit

	ld hl, wEnemySubStatus3
	res SUBSTATUS_FLINCHED, [hl]
	ld hl, wPlayerSubStatus3
	res SUBSTATUS_FLINCHED, [hl]

	ld a, [hl]
	and 1 << SUBSTATUS_CHARGED | 1 << SUBSTATUS_RAMPAGE
	jr nz, .quit

	ld hl, wPlayerSubStatus1
	bit SUBSTATUS_ROLLOUT, [hl]
	jr nz, .quit

	and a
	ret

.quit
	scf
	ret

_LinkBattleSendReceiveAction:
	call .StageForSend
	ld [wLinkBattleSentAction], a
	farcall PlaceWaitingText
	jr .LinkBattle_SendReceiveAction

.StageForSend:
	ld a, [wBattlePlayerAction]
	and a ; BATTLEPLAYERACTION_USEMOVE?
	jr nz, .switch
	ld a, [wCurPlayerMove]
	ld b, BATTLEACTION_STRUGGLE
	cpmove STRUGGLE
	jr z, .struggle
	ld b, BATTLEACTION_SKIPTURN
	cp $ff
	jr z, .struggle
	ld a, [wCurMoveNum]
	jr .use_move

.switch
	ld a, [wCurPartyMon]
	add BATTLEACTION_SWITCH1
	jr .use_move

.struggle
	ld a, b

.use_move
	and $0f
	ret

.LinkBattle_SendReceiveAction:
	ld a, [wLinkBattleSentAction]
	ld [wPlayerLinkAction], a
	ld a, $ff
	ld [wOtherPlayerLinkAction], a
.waiting
	call LinkTransfer
	call DelayFrame
	ld a, [wOtherPlayerLinkAction]
	inc a
	jr z, .waiting

	ld b, 10
.receive
	call DelayFrame
	call LinkTransfer
	dec b
	jr nz, .receive

	ld b, 10
.acknowledge
	call DelayFrame
	call LinkDataReceived
	dec b
	jr nz, .acknowledge

	ld a, [wOtherPlayerLinkAction]
	ld [wBattleAction], a
	ret

XAccuracy:
	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVar
	bit SUBSTATUS_X_ACCURACY, a
	ret

ThunderRain:
; Return z if the current move always hits in rain, and it is raining.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_THUNDER
	ret nz

	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ret

BlizzardSnow:
; Return z if the current mova always hits in snow, and it is snowing
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BLIZZARD
	ret nz
	
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	ret

FlyDigMovesMiss:
; Check for moves that can hit underground/underwater/flying opponents.
; Return z if the current move can hit the opponent.
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret z
	bit SUBSTATUS_FLYING, a
	jr z, .DigMoves
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cpmove GUST
	ret z
	cpmove WHIRLWIND
	ret z
	cpmove THUNDER
	ret z
	cpmove HURRICANE
	ret

.DigMoves:
	ld a, BATTLE_VARS_SUBSTATUS2_OPP
	call GetBattleVar
	bit SUBSTATUS_UNDERWATER, a
	ld a, BATTLE_VARS_MOVE_ANIM
	jr nz, .DiveMoves
	call GetBattleVar
	cpmove EARTHQUAKE
	ret z
	cpmove MAGNITUDE
	ret

.DiveMoves:
	call GetBattleVar
	cpmove SURF
	ret z
	cpmove WHIRLPOOL
	ret

HurricaneRain:
; Return z if the current move always hits in rain, and it is raining.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_HURRICANE
	ret nz

	ld a, [wBattleWeather]
	cp WEATHER_RAIN
	ret

DreamEaterMiss:
; Return z if we're trying to eat the dream of
; a monster that isn't sleeping.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_DREAM_EATER
	ret nz
	ld a, BATTLE_VARS_STATUS_OPP
	call GetBattleVar
	and SLP_MASK
	ret

DrainSub:
; Return z if using an HP drain move on a substitute.
	farcall CheckSubstituteOpp
	jr z, .not_draining_sub

	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar

	cp EFFECT_LEECH_HIT
	ret z
	cp EFFECT_DREAM_EATER
	ret z

.not_draining_sub
	ld a, 1
	and a
	ret

ProtectMiss:
; Return nz if the opponent is protected.
	ld a, BATTLE_VARS_SUBSTATUS1_OPP
	call GetBattleVar
	bit SUBSTATUS_PROTECT, a
	ret z
	ld c, 40
	call DelayFrames
; 'protecting itself!'
	ld hl, ProtectingItselfText
	call StdBattleTextbox
	ld c, 40
	call DelayFrames
	ld a, 1
	and a
	ret

ToxicPoison:
; Return z if the used move is Toxic, and the user is Poison type.
; Which means Toxic should always hit.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_TOXIC
	ret nz

	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .cur_mon_own_type_found
	ld hl, wEnemyMonType1
.cur_mon_own_type_found
	ld a, [hli]
	cp POISON
	ret z

	ld a, [hl]
	cp POISON
	ret

; used by trainer SELF to set DVS in bc
SetUpSelfDVs:
	ld a, [wOtherTrainerClass]
	cp CAL
	jr z, .self
	cp CAL_F
	ret nz
.self
	ld a, [wCurPartyMon]
	ld hl, wOTPartyMon1DVs
	call GetPartyLocation
	ld b, [hl]
	inc hl
	ld c, [hl]
.notSelf
	ret

GetWeatherImage:
	call GetWeatherImageGFX
	ret nz
	push bc
	ld b, BANK(WeatherImages) ; c = 4
	ld hl, vTiles0
	call Request2bpp
	pop bc
	ld hl, wShadowOAMSprite00
	ld de, .WeatherImageOAMData
.loop
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	jr nz, .loop
	ret

.WeatherImageOAMData
; positions are backwards since
; we load them in reverse order
	db $88, $1c ; y/x - bottom right
	db $88, $14 ; y/x - bottom left
	db $80, $1c ; y/x - top right
	db $80, $14 ; y/x - top left

GetWeatherImageGFX:
; de = the weather's image (4 tiles in BANK(WeatherImages)), b = its palette,
; c = 4. nz if there is none.
	ld a, [wBattleWeather]
	ld de, ClearWeatherImage
	lb bc, PAL_BATTLE_OB_BLUE, 4
	cp WEATHER_NONE
	ret z
	ld de, RainWeatherImage
	lb bc, PAL_BATTLE_OB_BLUE, 4
	dec a
	ret z
	ld de, SunWeatherImage
	ld b, PAL_BATTLE_OB_YELLOW
	dec a
	ret z
	ld de, SandstormWeatherImage
	ld b, PAL_BATTLE_OB_BROWN
	dec a
	ret z
	ld de, SnowWeatherImage
	ld b, PAL_BATTLE_OB_BLUE
	dec a
	ret

FieldWeather:
	; is weather already set up
	ld a, [wBattleWeather]
	cp WEATHER_NONE
	jr nz, .doWeather

	; set field weather permanently
	ld a, WEATHER_PERMANENT
	ld [wWeatherCount], a
	ld a, [wFieldWeather]
	cp WEATHER_SNOW + 1
	jr c, .got_field_weather
	xor a ; map-only weather (cherry blossoms) is no battle weather
.got_field_weather
	ld [wBattleWeather], a
.doWeather
	cp WEATHER_RAIN
	jr z, .rain
	cp WEATHER_SUN
	jr z, .sun
	cp WEATHER_SANDSTORM
	jr z, .sand
	cp WEATHER_SNOW
	ret nz

.snow
	ld de, ANIM_IN_SNOW
	ld hl, ItStartedToSnowText
	jr .play

.sand
	ld de, ANIM_IN_SANDSTORM
	ld hl, SandstormBrewedText
	jr .play

.rain
	ld de, RAIN_DANCE
	ld hl, DownpourText
	jr .play

.sun
	ld de, SUNNY_DAY
	ld hl, SunsRaysIntensifiedText
.play
	push hl
	farcall Call_PlayBattleAnim
	farcall RefreshBattleTint
	pop hl
	jmp StdBattleTextbox

GetTimeOfDayImage:
	; wipes out text before TimeOfDayImage
	; mixes with text for split second
	ld hl, BattleText_Null
	call StdBattleTextbox

	ld a, [wTimeOfDay]
	cp MORN_F
	jr z, .MornImage

	cp DAY_F
	jr z, .DayImage
	
	cp EVE_F
	jr z, .EveImage
	jr .NightImage

.MornImage:
 	ld de, MorningTimeImage
 	lb bc, PAL_BATTLE_OB_BLUE, 4
 	jr .done

.DayImage:
 	ld de, DayTimeImage
 	lb bc, PAL_BATTLE_OB_YELLOW, 4
 	jr .done	

 .EveImage:
 	ld de, EveningTimeImage
 	lb bc, PAL_BATTLE_OB_RED, 4
 	jr .done

 .NightImage:
 	ld de, NightTimeImage
 	lb bc, PAL_BATTLE_OB_GRAY, 4

.done
	push bc
	ld b, BANK(TimeOfDayImages) ; c = 4
	ld hl, vTiles0
	call Request2bpp
	pop bc
	ld hl, wShadowOAMSprite00
	ld de, .TimeOfDayImageOAMData
.loop
	ld a, [de]
	inc de
	ld [hli], a
	ld a, [de]
	inc de
	ld [hli], a
	dec c
	ld a, c
	ld [hli], a
	ld a, b
	ld [hli], a
	jr nz, .loop
	ret

.TimeOfDayImageOAMData
; positions are backwards since
; we load them in reverse order
	db $88, $1c ; y/x - bottom right
	db $88, $14 ; y/x - bottom left
	db $80, $1c ; y/x - top right
	db $80, $14 ; y/x - top left

ForfeitMatchText:
	text "Forfeit Battle?"
	done

ForfeitQuestionFunction:
	call AskForfeitBattle
	jr c, .return_to_battle

	xor a
	ld [wBattleMonHP], a
	ld [wBattleMonHP + 1], a
	ld [wPartyMon1HP], a
	ld [wPartyMon1HP + 1], a
	ld [wPartyMon2HP], a
	ld [wPartyMon2HP + 1], a
	ld [wPartyMon3HP], a
	ld [wPartyMon3HP + 1], a
	ld [wPartyMon4HP], a
	ld [wPartyMon4HP + 1], a
	ld [wPartyMon5HP], a
	ld [wPartyMon5HP + 1], a
	ld [wPartyMon6HP], a
	ld [wPartyMon6HP + 1], a
	farcall HandlePlayerMonFaint
	scf
	ret

.return_to_battle
	xor a
	ret

AskForfeitBattle:
; Return carry if the player chose not to forfeit.
	ld hl, ForfeitMatchText
	call PrintText
	farcall SetBattleYesNoBoxPal
	call NoYesBox
	push af
	farcall RestoreBattleScreenAttrs
	pop af
	ret

TrainerBattleInfo:
	push hl
	push de
	push bc
	xor a
	ldh [hBGMapMode], a
	ld [wTrainerInfoPage], a
	ld [wTrainerInfoStatsView], a
	ld [wTrainerInfoEffectView], a
	ld [wTrainerInfoEnemyView], a
	ld [wTrainerInfoAbilityIdx], a
	ld [wTrainerInfoShowPlayerMoves], a
	call UpdatePageText
	call TrainerStatsInfoBox
	call FinishTrainerInfoPage
	call WaitButtonInfoTrainer
	call RestoreTrainerBattleScreen
	jmp PopBCDEHL
	
RestoreTrainerBattleScreen:
	xor a
	ldh [hBGMapMode], a
	ldh [hCGBPalUpdate], a
	call LoadTempTilemapToTilemap
	farcall PrepareBattleInfoScreen
	jmp FinishTrainerInfoPage

TrainerStatsInfoBox:
	ld a, [wTrainerInfoStatsView]
	and a
	jmp z, StatsInfoBox
	cp 1
	jmp nz, StatsInfoBox
	; fallthrough

StatChangesInfoBox:
	call TrainerStatsPagesLayout
	ld de, StatChangeTexts
	lb bc, 1, 1
	ld hl, wPlayerStatLevels
	call StatChangesInfoBoxLoop
	ld de, StatChangeTexts
	lb bc, 11, 1
	ld hl, wEnemyStatLevels
	; fallthrough

StatChangesInfoBoxLoop:
	push hl
	call CoordsBCtoHL
	ld a, c
	cp 15
	jr nc, .finish
	push bc
	rst PlaceString
	pop bc
	ld a, b
	add 6				; b = 7 or 17
	ld b, a
	pop hl
	call PrintStatChangeValue
	inc hl				; advance to the next stat level
	ld a, c
	cp 3 ; after Defense, skip Speed for Sp. Atk
	jr nz, .not_speed_row
	inc hl
.not_speed_row
	ld a, c
	cp 7 ; after Sp. Def, move back to Speed
	jr nz, .next_stat
	dec hl
	dec hl
	dec hl
.next_stat
	ld a, c
	cp 9 ; after Speed, skip Sp. Atk and Sp. Def for Accuracy
	jr nz, .next_stat_done
	inc hl
	inc hl
.next_stat_done
	inc de				; de gets increased to the end of the string in PlaceString, so increase it 1 more for the next string
	ld a, b
	sub 6
	ld b, a
	inc c
	inc c
	jr StatChangesInfoBoxLoop
.finish
	pop hl
	ret

PrintStatChangeValue: ; hl -> stat stage, bc -> tile coordinates
	push de
	push hl
	ld a, [hl]
	ld e, a
	call CoordsBCtoHL
	ld a, e
	cp BASE_STAT_LEVEL
	jr c, .lowered
	jr z, .same
	ld [hl], "▲"
	inc hl
	ld a, e
	sub BASE_STAT_LEVEL
	jr .digit
.same
	ld [hl], " "
	inc hl
	xor a
	jr .digit
.lowered
	ld [hl], "▼"
	inc hl
	ld a, BASE_STAT_LEVEL
	sub e
.digit
	add "0"
	ld [hl], a
	pop hl
	pop de
	ret

TrainerStatsPagesLayout:
; All three stat views share the same panels, headings and footer position.
	hlcoord 0, 0
	lb bc, 14, 8
	call Textbox
	hlcoord 10, 0
	lb bc, 14, 8
	call Textbox
	hlcoord 1, 0
	ld de, MainText.player
	rst PlaceString
	hlcoord 11, 0
	ld de, MainText.enemy
	jmp _PlaceString

StatsInfoBox:
	call TrainerStatsPagesLayout
	ld hl, wBattleMonMaxHP
	ld a, [wBattleMonSpecies]
	ld d, a
	ld a, [wBattleMonItem]
	ld e, a
	ld a, 1 ; player stats
	call .CopyStats
	ld de, StatTexts
	lb bc, 1, 1
	call StatsInfoBoxLoop
	ld a, [wBattleMonAway]
	ld b, 1
	call .DrawNatureSummary

	hlcoord 11, 0
	ld de, MainText.enemy
	rst PlaceString
	ld hl, wEnemyMonMaxHP
	ld a, [wEnemyMonSpecies]
	ld d, a
	ld a, [wEnemyMonItem]
	ld e, a
	xor a ; enemy stats
	call .CopyStats
	ld de, StatTexts
	lb bc, 11, 1
	call StatsInfoBoxLoop
	ld a, [wEnemyMonAway]
	ld b, 11
	; fallthrough

.DrawNatureSummary:
; Draw bottom nature summary (rows 13-14) in the panel starting at column b.
; Input: a = MON_AWAY byte, b = panel left column (1 or 11).
	and MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	rra
	cp NUM_NATURES
	ret nc
	ld d, 0 ; boosted stat (0..4)
.nature_div5
	cp 5
	jr c, .nature_got_mod5
	sub 5
	inc d
	jr .nature_div5
.nature_got_mod5
	; d = boosted stat (0..4), a = lowered stat (0..4)
	cp d
	jr z, .nature_neutral
	push af ; save lowered stat
	ld a, d ; boosted stat
	ld c, 13
	ld d, "▲"
	call .DrawNatureLine
	pop af ; lowered stat
	ld c, 14
	ld d, "▼"
	jr .DrawNatureLine

.nature_neutral
	ld c, 13
	call CoordsBCtoHL
	ld de, .NeutralText
	jmp _PlaceString

.DrawNatureLine:
; Draw arrow d + stat name for stat index a at (b, c). Preserves b.
	push bc
	push af
	push de
	call CoordsBCtoHL
	pop de
	ld [hl], d
	inc hl
	pop af
	call .GetNatureStatName
	rst PlaceString
	pop bc
	ret

.GetNatureStatName:
	push hl
	add a
	ld e, a
	ld d, 0
	ld hl, .NatureStatNames
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	pop hl
	ret

.NatureStatNames:
	dw .AtkText
	dw .DefText
	dw .SpeText
	dw .SAtkText
	dw .SDefText

.AtkText:     db "Atk@"
.DefText:     db "Def@"
.SpeText:     db "Spe@"
.SAtkText:    db "SAtk@"
.SDefText:    db "SDef@"
.NeutralText: db "Neutral@"

.CopyStats:
; Copy the max HP and stats at hl to wStringBuffer1, with the boosts the
; mon's ability and item give them: Huge Power doubles Attack and a weather
; speed ability (Swift Swim...) Speed (species d);
; Choice Band (x1.5) and Muscle Band (x1.1) Attack, Choice Specs (x1.5) and
; Wise Glasses (x1.1) Sp. Atk, and Everstone (the Eviolite effect, x1.5)
; Defense and Sp. Def if the mon can still evolve (item e). a is nonzero for
; the player; active weather boosts are applied to the matching type and stat.
; Return hl = the copy.
	push af
	ld a, [wTrainerInfoStatsView]
	and a
	jmp nz, .CopyEVs
	pop af
	push af
	push de
	ld de, wStringBuffer1
	ld bc, 2 * (1 + NUM_BATTLE_STATS)
	rst CopyBytes
	pop de

	ld a, d
	farcall IsHugePowerSpecies
	jr nc, .no_huge_power
	ld hl, wStringBuffer1 + 3 ; Attack, low byte
	sla [hl]
	dec hl
	rl [hl]
.no_huge_power

	ld a, d
	farcall HasWeatherSpeed
	jr nc, .no_weather_speed
	ld hl, wStringBuffer1 + 7 ; Speed, low byte
	sla [hl]
	dec hl
	rl [hl]
.no_weather_speed

	ld a, e
	ld hl, wStringBuffer1 + 2 ; Attack
	ld c, 15
	cp CHOICE_BAND
	jr z, .one_stat
	ld c, 11
	cp MUSCLE_BAND
	jr z, .one_stat
	ld hl, wStringBuffer1 + 8 ; Sp. Atk
	ld c, 15
	cp CHOICE_SPECS
	jr z, .one_stat
	ld c, 11
	cp WISE_GLASSES
	jr z, .one_stat
	cp EVERSTONE
	jr nz, .done
	call .CanEvolve
	jr z, .done
	ld c, 15
	ld hl, wStringBuffer1 + 4 ; Defense
	call .ScaleStat
	ld hl, wStringBuffer1 + 10 ; Sp. Def
.one_stat
	call .ScaleStat
.done
	pop af
	and a
	ld hl, wEnemyMonType1
	jr z, .got_types
	ld hl, wBattleMonType1
.got_types
	ld a, [wBattleWeather]
	cp WEATHER_SANDSTORM
	jr z, .sandstorm
	cp WEATHER_SNOW
	jr nz, .finished
	ld a, [hli]
	cp ICE
	jr z, .snow_defense
	ld a, [hl]
	cp ICE
	jr nz, .finished
.snow_defense
	ld hl, wStringBuffer1 + 4 ; Defense
	jr .scale_weather_stat

.sandstorm
	ld a, [hli]
	cp ROCK
	jr z, .sand_sp_defense
	ld a, [hl]
	cp ROCK
	jr nz, .finished
.sand_sp_defense
	ld hl, wStringBuffer1 + 10 ; Sp. Def
.scale_weather_stat
	ld c, 15
	call .ScaleStat
.finished
	ld hl, wStringBuffer1
	ret

.CopyEVs
	pop af
	push af
	ld hl, wStringBuffer1
	ld b, NUM_STATS
.clear
	xor a
	ld [hli], a
	ld [hli], a
	dec b
	jr nz, .clear
	pop af
	and a
	jr z, .enemy_evs
	ld a, [wCurBattleMon]
	ld hl, wPartyMon1HPEV
	call GetPartyLocation
	jr .copy_evs

.enemy_evs
	ld a, [wBattleMode]
	cp TRAINER_BATTLE
	jr nz, .return_evs
	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1HPEV
	call GetPartyLocation
.copy_evs
	ld de, wStringBuffer1 + 1
	ld b, NUM_STATS
.copy_loop
	ld a, [hli]
	ld [de], a
	inc de
	inc de
	dec b
	jr nz, .copy_loop
.return_evs
	ld hl, wStringBuffer1
	ret

.ScaleStat:
; Multiply the big-endian stat at hl by c / 10.
	push hl
	xor a
	ldh [hMultiplicand], a
	ld a, [hli]
	ldh [hMultiplicand + 1], a
	ld a, [hl]
	ldh [hMultiplicand + 2], a
	ld a, c
	ldh [hMultiplier], a
	call Multiply
	ld a, 10
	ldh [hDivisor], a
	ld b, 4
	call Divide
	pop hl
	ldh a, [hQuotient + 2]
	ld [hli], a
	ldh a, [hQuotient + 3]
	ld [hld], a
	ret

.CanEvolve:
; nz if species d has an evolution (like UnevolvedEviolite).
	ld a, d
	farcall GetEvosAttacksPointer
	ldh a, [hEvosAttacksBank]
	call GetFarByte
	and a
	ret

PlayerInfoBox:
	call .DrawView
	ld de, .title
	hlcoord 3, 0
	jmp _PlaceString

.title db " Player Info @"

.DrawView:
	ld a, [wTrainerInfoShowPlayerMoves]
	dec a
	jr z, BattlerDetailsInfoBox
	dec a
	jmp z, PartyInfoBox
	; fallthrough

PlayerInfoPageInfoBox:
	farcall LoadBattleInfoAbilityPal

	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	ld de, .PlayerString
	hlcoord 1, 1
	rst PlaceString
	ld a, [wBattleMonSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 9, 1
	rst PlaceString

	ld de, .PartyCountString
	hlcoord 1, 2
	rst PlaceString
	call CountPlayerMonsRemaining ; A = 0-6
	add "0"
	ldcoord_a 7, 2

	call PrintBattleInfoTurnCount

	ld a, [wBattleMonSpecies]
	jmp DrawBattleInfoAbilitiesPanel

.PlayerString db "Player:@"
.PartyCountString db "Party:@"

FoeInfoBox:
	call .DrawView
	ld de, .title
	hlcoord 4, 0
	jmp _PlaceString

.title db " Enemy Info @"

.DrawView:
	ld a, [wTrainerInfoEnemyView]
	and a
	jmp z, FoeAbilityPageInfoBox
	dec a
	jmp nz, PartyInfoBox
	; fallthrough

BattlerDetailsInfoBox:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox
	lb bc, 14, 18

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	ld de, .FoeItemString
	ld a, [wTrainerInfoPage]
	cp 2
	jr nz, .item_heading
	ld de, .PlayerItemString
.item_heading
	hlcoord 1, 1
	rst PlaceString

	xor a
	ldh [hBGMapMode], a
	ld [wSwappingMove], a

	ld a, [wTrainerInfoPage]
	cp 2
	ld a, [wEnemyMonItem]
	jr nz, .item
	ld a, [wBattleMonItem]
.item
	and a
	jr nz, .hasItem
	ld de, .NoItem
	jr .printItemName

.hasItem
	ld [wNamedObjectIndex], a
	call GetItemName

.printItemName
	hlcoord 2, 2
	rst PlaceString

	ld de, .FoeMovesString
	ld a, [wTrainerInfoPage]
	cp 2
	jr nz, .moves_heading
	ld de, .PlayerMovesString
.moves_heading
	hlcoord 1, 5
	rst PlaceString
	hlcoord 15, 5
	ld de, .PPString
	rst PlaceString

	; Both sides use their live battle moves, including transformed moves.
	ld hl, wEnemyMonMoves
	ld a, [wTrainerInfoPage]
	cp 2
	jr nz, .moves
	ld hl, wBattleMonMoves
.moves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	rst CopyBytes
	ld a, SCREEN_WIDTH
	ld [wListMovesLineSpacing], a
	hlcoord 2, 7
	farcall ListMoves
	hlcoord 15, 7
	call .ListCurrentMovePP

	ld de, .LastMoveString
	hlcoord 1, 12
	rst PlaceString
	ld a, [wTrainerInfoPage]
	cp 2
	ld a, [wBattleLastEnemyMove]
	jr nz, .last_move
	ld a, [wLastPlayerMove]
.last_move
	and a
	jr z, .noLastMove
	ld [wNamedObjectIndex], a
	call GetMoveName
	hlcoord 2, 13
	rst PlaceString
	jr .doneLastMove

.noLastMove
	ld de, .NoItem
	hlcoord 2, 13
	rst PlaceString

.doneLastMove
	ret

.ListCurrentMovePP
	ld de, wEnemyMonPP
	ld a, [wTrainerInfoPage]
	cp 2
	jr nz, .pp
	ld de, wBattleMonPP
.pp
	ld a, [wNumMoves]
	inc a
	ld b, a

.loop
	ld a, [de]
	and PP_MASK
	ld [wStringBuffer1], a

	push bc
	push de
	push hl
	ld de, wStringBuffer1
	lb bc, 1, 2
	call PrintNum
	pop hl
	pop de
	pop bc

	inc de
	push bc
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec b
	jr nz, .loop
	ret

.FoeItemString db "Foe's Item:@"
.PlayerItemString db "Your Item:@"
.NoItem db "None@"
.FoeMovesString db "Foe's Moves:@"
.PlayerMovesString db "Your Moves:@"
.PPString db "PP@"
.LastMoveString db "Last Move used:@"

PartyInfoBox:
	farcall LoadPartyStatusIconPals
	farcall LoadPartyInfoHPPals
	hlcoord 0, 0
	lb bc, 14, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 3, 1
	ld de, .columns
	rst PlaceString
	call .CheckPlayerSide
	ld a, [wOTPartyCount]
	ld hl, wOTPartyMon1
	jr nz, .got_party
	ld a, [wPartyCount]
	ld hl, wPartyMon1
.got_party
	and a
	ret z
	lb bc, 0, 3 ; party index, name/status row
.row
	call .CheckPlayerSide
	jr z, .show_slot ; the player party has no seen mask
	push bc
	ld a, [wTrainerInfoSeenEnemyMons]
	inc b
.seen_bit
	rrca
	dec b
	jr nz, .seen_bit
	pop bc
	jmp nc, .next_slot
.show_slot
	push hl
	push bc
	call .GetName
	pop bc
	push bc
	ld b, 2
	call CoordsBCtoHL
	rst PlaceString
	pop bc
	pop hl
	push hl
	push bc
	ld de, MON_STATUS
	add hl, de
	ld e, l
	ld d, h
	call .CheckPlayerSide
	ld a, [wCurOTMon]
	jr nz, .got_current
	ld a, [wCurBattleMon]
.got_current
	cp b
	jr nz, .status
; The active mon's party HP/status can lag behind its live battle data.
	ld b, 1
	call CoordsBCtoHL
	ld [hl], "▶"
	ld de, wEnemyMonStatus
	call .CheckPlayerSide
	jr nz, .status
	ld de, wBattleMonStatus
.status
	assert MON_LEVEL + 1 == MON_STATUS
	assert wBattleMonLevel + 1 == wBattleMonStatus
	assert wEnemyMonLevel + 1 == wEnemyMonStatus
	pop bc
	push bc
	push de
	dec de
	ld a, [de]
	push af
	ld b, 2 + MON_NAME_LENGTH ; 1 space after the 10-char name limit
	call CoordsBCtoHL
	pop af
	call _PrintCondensedLevel
	pop de
	pop bc
	push bc
	push de
	ld a, b
	push af
	ld b, 2
	inc c ; row under the name
	call CoordsBCtoHL
	pop af
	ld c, a
	farcall PlacePartyStatusIconAt
	pop de
	pop bc
	push bc
	inc c
	push bc
	inc de
	inc de ; status + 2 -> current HP, for either struct
	ld a, [de]
	ld b, a
	inc de
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld e, a
	ld d, h ; bc = HP, de = max HP
	farcall ComputeHPBarPixels
	pop bc
	push bc
	push de
	ld b, 4
	call CoordsBCtoHL
	pop de
	push hl
	push de
	ld c, e ; zero only when fainted
	ld b, 0
	ld d, 6
	call DrawBattleHPBar
	pop de
	pop hl
	call GetHPPal
	inc d ; BG palettes 1-3
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld a, d
	lb bc, 1, 9
	call FillBoxWithByte
	pop bc
	pop bc
	pop hl
	inc c
	inc c
.next_slot
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	inc b
	call .CheckPlayerSide
	ld a, [wOTPartyCount]
	jr nz, .check_end
	ld a, [wPartyCount]
.check_end
	cp b
	jmp nz, .row
	ret

.CheckPlayerSide:
	ld a, [wTrainerInfoPage]
	cp 2
	ret ; z = player

.GetName:
; hl = party struct, b = slot -> de = name
	call .CheckPlayerSide
	jr z, .player_name
	ld a, [wBattleMode]
	dec a ; WILD_BATTLE?
	jr z, .species_name
	ld a, [wOtherTrainerType]
	bit TRAINERTYPE_NICKNAME_F, a
	jr z, .species_name
	ld hl, wOTPartyMonNicknames
	jr .nickname
.player_name
	ld hl, wPartyMonNicknames
.nickname
	ld a, b
	ld bc, MON_NAME_LENGTH
	rst AddNTimes
	ld e, l
	ld d, h
	ret
.species_name
	ld a, [hl]
	ld [wNamedObjectIndex], a
	jmp GetPokemonName

.columns db "Pokemon Status@"

FoeAbilityPageInfoBox:
	farcall LoadBattleInfoAbilityPal

	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	ld de, .FoeString
	hlcoord 1, 1
	rst PlaceString

	ld a, [wEnemyMonSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	hlcoord 6, 1
	rst PlaceString

	ld de, .RemainingString
	hlcoord 1, 2
	rst PlaceString

	call CountFoeMonsRemaining ; a = 0-6 (0 if none is left, or the party is empty)
	add "0"
	ldcoord_a 6, 2

	call PrintBattleInfoTurnCount

	ld a, [wEnemyMonSpecies]
	jr DrawBattleInfoAbilitiesPanel

.FoeString: db "Foe:@"
.RemainingString: db "Foes:@"

PrintBattleInfoTurnCount:
	ld de, .TurnCountString
	hlcoord 9, 2
	rst PlaceString
	ld a, [wBattleTurnCountOver9999]
	and a
	jr nz, .print_max_turn_count
	ld de, wBattleTurnCount
	hlcoord 14, 2
	lb bc, 2, 4
	jmp PrintNum

.print_max_turn_count
	ld de, .MaxTurnCountString
	hlcoord 14, 2
	jmp _PlaceString

.TurnCountString: db "Turn:@"
.MaxTurnCountString: db "9999<+>@"

DrawBattleInfoAbilitiesPanel:
; In: a = species ID. Draws 0..4 abilities starting at row 4, divider + counter,
; 3-line description, and cycle hint when count >= 2.
	call GetBattleInfoSpeciesAbilities ; a = count (0..4), wStringBuffer2 = abilities
	ld b, a ; b = count
	ld hl, wTrainerInfoAbilityIdx
	ld a, [hl]
	cp b
	jr c, .idx_ok
	xor a
	ld [hl], a
.idx_ok
	ld c, a ; c = sel
	ld a, b
	and a
	jr nz, .has_abilities

	; 0 abilities: "None", divider at row 5, desc at row 6
	xor a
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr
	ld a, BANK(AbilityNamePointers)
	hlcoord 1, 4
	call PlaceFarString

	hlcoord 1, 5
	ld bc, SCREEN_WIDTH - 2
	ld a, "─"
	rst ByteFill

	xor a
	ld hl, AbilityDescPointers
	call .GetAbilityTextPtr
	ld a, BANK(AbilityDescPointers)
	hlcoord 1, 6
	jmp PlaceFarString

.has_abilities
	; Draw all 1..count ability names starting at row 4
	push bc ; save b = count, c = sel
	hlcoord 1, 4
	ld e, 0 ; e = current index
.ability_loop
	push hl ; row start (col 1)
	push de
	push bc
	ld a, e
	cp c
	jr nz, .not_selected
	ld [hl], "▶"
	push hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, SCREEN_WIDTH - 2
	ld a, 6 ; inverted purple highlight bar
	rst ByteFill
	pop hl
.not_selected
	inc hl ; col 2
	push hl
	ld hl, wStringBuffer2
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityNamePointers
	call .GetAbilityTextPtr ; de = string ptr
	pop hl
	ld a, BANK(AbilityNamePointers)
	call PlaceFarString
	pop bc
	pop de
	pop hl
	ld a, SCREEN_WIDTH
	add l
	ld l, a
	jr nc, .no_carry_row
	inc h
.no_carry_row
	inc e
	ld a, e
	cp b
	jr c, .ability_loop

	; hl now points to (1, 4 + count): divider row
	push hl
	ld bc, SCREEN_WIDTH - 2
	ld a, "─"
	rst ByteFill
	pop hl

	pop bc ; b = count, c = sel
	push hl ; divider row (col 1)
	push bc
	ld a, b
	cp 2
	jr c, .no_counter
	; " X/N" at col 15 of divider row (hl + 14)
	ld de, 14
	add hl, de
	ld a, " "
	ld [hli], a
	ld a, c
	add "1"
	ld [hli], a
	ld a, "/"
	ld [hli], a
	ld a, b
	add "0"
	ld [hl], a
	; Hint at row 13
	ld de, .CycleHintString
	hlcoord 2, 13
	rst PlaceString
.no_counter
	pop bc ; b = count, c = sel
	pop hl ; divider row (col 1)
	ld de, SCREEN_WIDTH
	add hl, de ; description row (1, 4 + count + 1)
	push hl
	ld hl, wStringBuffer2
	ld e, c
	ld d, 0
	add hl, de
	ld a, [hl]
	ld hl, AbilityDescPointers
	call .GetAbilityTextPtr ; de = desc ptr
	pop hl
	ld a, BANK(AbilityDescPointers)
	jmp PlaceFarString

.GetAbilityTextPtr:
; In: a = ABILITY_*, hl = AbilityNamePointers or AbilityDescPointers.
; Out: de = string address in BANK(SpeciesAbilities).
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, BANK(SpeciesAbilities)
	call GetFarWord
	ld d, h
	ld e, l
	ret

.CycleHintString: db "▲▼:Cycle Ability@"

GetBattleInfoSpeciesAbilities:
; Copy species a's up to MAX_SPECIES_ABILITIES into wStringBuffer2 (packed, 0-padded).
; Return a = ability count (0..4).
	call GetPokemonIndexFromID
	ld a, h
	cp HIGH(NUM_POKEMON + 1)
	jr c, .in_range
	jr nz, .none
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	jr c, .in_range
.none
	ld hl, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	xor a
	rst ByteFill
	ret
.in_range
	add hl, hl
	add hl, hl
	add hl, hl ; index * 8
	ld bc, SpeciesAbilities + SPECIES_ABILITY_1
	add hl, bc
	ld de, wStringBuffer2
	ld bc, MAX_SPECIES_ABILITIES
	ld a, BANK(SpeciesAbilities)
	call FarCopyBytes
	ld hl, wStringBuffer2
	lb bc, MAX_SPECIES_ABILITIES, 0
.count
	ld a, [hli]
	and a
	jr z, .done_count
	inc c
	dec b
	jr nz, .count
.done_count
	ld a, c
	ret

CountFoeMonsRemaining:
	xor a
	ld b, a
	ld a, [wOTPartyCount]
	and a
	ret z ; no party: none (not 256 passes)
	ld c, a
	ld hl, wOTPartyMon1HP

.loop
	ld a, [hli]        ; HP low
	or [hl]            ; OR with HP high
	jr z, .fainted

	inc b

.fainted
	inc hl
	ld de, PARTYMON_STRUCT_LENGTH - 2
	add hl, de

	dec c
	jr nz, .loop

	ld a, b            ; A = remaining mons
	ret

CountPlayerMonsRemaining:
	xor a
	ld b, a
	ld a, [wPartyCount]
	and a
	ret z ; no party: none (not 256 passes)
	ld c, a
	ld hl, wPartyMon1HP

.loop
	ld a, [hli]        ; HP low
	or [hl]            ; OR with HP high
	jr z, .fainted

	inc b

.fainted
	inc hl
	ld de, PARTYMON_STRUCT_LENGTH - 2
	add hl, de

	dec c
	jr nz, .loop

	ld a, b            ; A = remaining mons
	ret

StatsInfoBoxLoop:
	push hl
	call CoordsBCtoHL
	ld a, c
	cp 12
	jr nc, .finish
	push bc
	rst PlaceString
	pop bc
	ld a, b
	add 4				; b = 6 or 16
	ld b, a
	pop hl
	push de
	ld d, h
	ld e, l
	push hl
	call CoordsBCtoHL
	push bc

	ld a, [wTrainerInfoStatsView]
	and a
	jr z, .print_stat_value
	ld a, [de]
	and a
	jr nz, .print_stat_value
	inc de
	ld a, [de]
	dec de
	cp MAX_EV
	jr nz, .print_stat_value
	ld de, EVMaxThreeStars
	inc hl ; shift the stars one tile right without changing the string
	rst PlaceString
	pop bc
	pop hl
	pop de
	jr .printed_stat_value

.print_stat_value
	lb bc, 2, 4
	call PrintNum
	pop bc
	pop hl
	pop de
.printed_stat_value
	inc hl
	inc hl
	ld a, c
	cp 5 ; after Defense, skip Speed for Sp. Atk
	jr nz, .not_speed_row
	inc hl
	inc hl
.not_speed_row
	ld a, c
	cp 9 ; after Sp. Def, wrap around to Speed
	jr nz, .next_stat
	dec hl
	dec hl
	dec hl
	dec hl
	dec hl
	dec hl
.next_stat
	inc de				; de gets increased to the end of the string in PlaceString, so increase it 1 more for the next string
	ld a, b
	sub 4
	ld b, a
	inc c
	inc c
	jr StatsInfoBoxLoop

.finish
	pop hl
	ret

EVMaxThreeStars: db "<star><star><star>@"

FieldStatusInfoBox:
	call FieldStatusPagesLayout
	ld a, [wTrainerInfoEffectView]
	ld hl, FieldInfoEffects
	and a
	jr z, .draw
	ld hl, StatusInfoEffects
	dec a
	jr z, .draw
	ld hl, OtherInfoEffects
.draw
	lb bc, 1, 5
	call BattleInfoEffectColumn
	lb bc, 11, 5
	call BattleInfoEffectColumn
	hlcoord 1, 5
	call .empty_column
	hlcoord 11, 5
.empty_column
; Every effect starts at the left edge of its column on a fixed row.
	push hl
	ld de, SCREEN_WIDTH
	ld b, 10
.scan
	ld a, [hl]
	cp " "
	jr nz, .pop_return
	add hl, de
	dec b
	jr nz, .scan
	pop hl
	ld de, FieldTexts.empty
	jmp _PlaceString
.pop_return
	pop hl
	ret

BattleInfoEffectColumn:
; hl -> effect table, bc -> column/row. Return hl -> next side's table.
	ld a, [hli]
	and a
	ret z
	push bc
	ld b, a ; active bit mask, or $ff for a nonzero timer
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [de]
	and b
	pop bc
	jr z, .inactive
	call .draw
	jr .next
.inactive
	ld de, 5 ; skip label, counter pointer and format
	add hl, de
.next
	inc c
	jr BattleInfoEffectColumn

.draw
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	push hl
	push bc
	call CoordsBCtoHL
	rst PlaceString
	pop bc
	pop hl
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli] ; 0: label only; 2/3: digits; $82: packed Disable timer
	and a
	ret z
	cp 2
	jr nz, .digits
	ld a, [de]
	inc a ; $ff: no countdown (a Choice item's lock is Encore's for good)
	ret z
	ld a, 2
.digits
	push hl
	push bc
	bit 7, a
	jr z, .counter
	ld a, [de]
	and $f ; the high nybble is the disabled move slot
	ld [wStringBuffer5], a
	ld de, wStringBuffer5
	ld a, 2
.counter
	push af
	cp 3
	ld a, 6
	jr nz, .offset
	dec a
.offset
	add b
	ld b, a
	call CoordsBCtoHL
	pop af
	ld c, a
	ld b, 1
	call PrintNum
	pop bc
	pop hl
	ret

FieldStatusPagesLayout:
	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox
	lb bc, 10, 8
	hlcoord 0, 4
	call Textbox
	lb bc, 10, 8
	hlcoord 10, 4
	call Textbox
	hlcoord 6, 0
	ld de, FieldTexts.weather
	rst PlaceString
	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	ld de, FieldTexts.snow
	jr z, .weather_name
	cp WEATHER_SUN
	ld de, FieldTexts.sun
	jr z, .weather_name
	cp WEATHER_RAIN
	ld de, FieldTexts.rain
	jr z, .weather_name
	cp WEATHER_SANDSTORM
	ld de, FieldTexts.sand
	jr z, .weather_name
	ld de, FieldTexts.none
.weather_name
	hlcoord 1, 1
	rst PlaceString
	ld a, [wBattleWeather]
	and a
	jr z, .trick_room
	ld a, [wWeatherCount]
	cp 10 ; Permanent weather has no countdown.
	jr nc, .trick_room
	ld de, wWeatherCount
	hlcoord 1, 2
	call .turns
.trick_room
	ld a, [wTrickRoomCount]
	and a
	jr z, .headings
	ld de, FieldTexts.trickroom
	hlcoord 11, 1
	rst PlaceString
	ld de, wTrickRoomCount
	ld a, [de]
	inc a ; TRICK_ROOM_PERMANENT: no countdown
	jr z, .headings
	hlcoord 11, 2
	call .turns
.headings
	hlcoord 1, 4
	ld de, MainText.player
	rst PlaceString
	hlcoord 11, 4
	ld de, MainText.enemy
	jmp _PlaceString

.turns
	ld a, [de]
	add "0"
	ld [hli], a
	ld a, [de]
	cp 1
	ld de, FieldTexts.turns
	jr nz, .place_turns
	ld de, FieldTexts.turn
.place_turns
	jmp _PlaceString

; Fixed rows are ordered by battle impact, then persistence: knockout threats,
; lasting damage/control, and shorter effects. Hazards persist until removed.
; Counter formats reserve the rightmost two or three tiles; $82 masks Disable.
MACRO battle_info_effect
	db \1
	dw \2, FieldTexts.\3, \4
	db \5
ENDM

FieldInfoEffects:
; Player
	battle_info_effect 1 << SCREENS_STEALTH_ROCK, wPlayerScreens, stealthrock, 0, 0
	battle_info_effect 1 << SCREENS_SPIKES, wPlayerScreens, spikes, 0, 0
	battle_info_effect 1 << SCREENS_TOXIC_SPIKES, wPlayerScreens, toxicspikes, 0, 0
	battle_info_effect 1 << SCREENS_STICKY_WEB, wPlayerScreens, stickyweb, 0, 0
	battle_info_effect 1 << SCREENS_REFLECT, wPlayerScreens, reflect, wPlayerReflectCount, 2
	battle_info_effect 1 << SCREENS_LIGHT_SCREEN, wPlayerScreens, lightscreen, wPlayerLightScreenCount, 2
	battle_info_effect 1 << SCREENS_SAFEGUARD, wPlayerScreens, safeguard, wPlayerSafeguardCount, 2
	battle_info_effect 1 << SCREENS_MIST, wPlayerScreens, mist, wPlayerMistCount, 2
	db 0
; Enemy
	battle_info_effect 1 << SCREENS_STEALTH_ROCK, wEnemyScreens, stealthrock, 0, 0
	battle_info_effect 1 << SCREENS_SPIKES, wEnemyScreens, spikes, 0, 0
	battle_info_effect 1 << SCREENS_TOXIC_SPIKES, wEnemyScreens, toxicspikes, 0, 0
	battle_info_effect 1 << SCREENS_STICKY_WEB, wEnemyScreens, stickyweb, 0, 0
	battle_info_effect 1 << SCREENS_REFLECT, wEnemyScreens, reflect, wEnemyReflectCount, 2
	battle_info_effect 1 << SCREENS_LIGHT_SCREEN, wEnemyScreens, lightscreen, wEnemyLightScreenCount, 2
	battle_info_effect 1 << SCREENS_SAFEGUARD, wEnemyScreens, safeguard, wEnemySafeguardCount, 2
	battle_info_effect 1 << SCREENS_MIST, wEnemyScreens, mist, wEnemyMistCount, 2
	db 0

StatusInfoEffects:
; Player
	battle_info_effect 1 << SUBSTATUS_PERISH, wPlayerSubStatus1, perish, wPlayerPerishCount, 2
	battle_info_effect 1 << SUBSTATUS_CURSE, wPlayerSubStatus1, curse, 0, 0
	battle_info_effect 1 << SUBSTATUS_TOXIC, wPlayerSubStatus5, toxic, wPlayerToxicCount, 3
	battle_info_effect 1 << SUBSTATUS_LEECH_SEED, wPlayerSubStatus4, leech_seed, 0, 0
	battle_info_effect 1 << SUBSTATUS_IN_LOVE, wPlayerSubStatus1, in_love, 0, 0
	battle_info_effect 1 << SUBSTATUS_ENCORED, wPlayerSubStatus5, encored, wPlayerEncoreCount, 2
	battle_info_effect $ff, wPlayerTauntCount, taunt, wPlayerTauntCount, 2
	battle_info_effect $ff, wDisabledMove, disabled, wPlayerDisableCount, $82
	battle_info_effect 1 << SUBSTATUS_CONFUSED, wPlayerSubStatus3, confused, wPlayerConfuseCount, 2
	db 0
; Enemy
	battle_info_effect 1 << SUBSTATUS_PERISH, wEnemySubStatus1, perish, wEnemyPerishCount, 2
	battle_info_effect 1 << SUBSTATUS_CURSE, wEnemySubStatus1, curse, 0, 0
	battle_info_effect 1 << SUBSTATUS_TOXIC, wEnemySubStatus5, toxic, wEnemyToxicCount, 3
	battle_info_effect 1 << SUBSTATUS_LEECH_SEED, wEnemySubStatus4, leech_seed, 0, 0
	battle_info_effect 1 << SUBSTATUS_IN_LOVE, wEnemySubStatus1, in_love, 0, 0
	battle_info_effect 1 << SUBSTATUS_ENCORED, wEnemySubStatus5, encored, wEnemyEncoreCount, 2
	battle_info_effect $ff, wEnemyTauntCount, taunt, wEnemyTauntCount, 2
	battle_info_effect $ff, wEnemyDisabledMove, disabled, wEnemyDisableCount, $82
	battle_info_effect 1 << SUBSTATUS_CONFUSED, wEnemySubStatus3, confused, wEnemyConfuseCount, 2
	db 0

OtherInfoEffects:
; Player
; Trapping is recorded on the opponent, not on the affected mon.
	battle_info_effect 1 << SUBSTATUS_DESTINY_BOND, wPlayerSubStatus5, destiny_bond, 0, 0
	battle_info_effect 1 << SUBSTATUS_CANT_RUN, wEnemySubStatus5, trapped, 0, 0
	battle_info_effect 1 << SUBSTATUS_AQUA_RING, wPlayerSubStatus5, aqua_ring, 0, 0
	battle_info_effect $ff, wPlayerWrapCount, bound, wPlayerWrapCount, 2
	battle_info_effect 1 << SUBSTATUS_SUBSTITUTE, wPlayerSubStatus4, sub_hp, wPlayerSubstituteHP, 3
	battle_info_effect 1 << SUBSTATUS_FOCUS_ENERGY, wPlayerSubStatus4, focus, 0, 0
	battle_info_effect 1 << SUBSTATUS_IDENTIFIED, wPlayerSubStatus1, identified, 0, 0
	battle_info_effect 1 << SUBSTATUS_CURLED, wPlayerSubStatus2, curled, 0, 0
	db 0
; Enemy
; Trapping is recorded on the opponent, not on the affected mon.
	battle_info_effect 1 << SUBSTATUS_DESTINY_BOND, wEnemySubStatus5, destiny_bond, 0, 0
	battle_info_effect 1 << SUBSTATUS_CANT_RUN, wPlayerSubStatus5, trapped, 0, 0
	battle_info_effect 1 << SUBSTATUS_AQUA_RING, wEnemySubStatus5, aqua_ring, 0, 0
	battle_info_effect $ff, wEnemyWrapCount, bound, wEnemyWrapCount, 2
	battle_info_effect 1 << SUBSTATUS_SUBSTITUTE, wEnemySubStatus4, sub_hp, wEnemySubstituteHP, 3
	battle_info_effect 1 << SUBSTATUS_FOCUS_ENERGY, wEnemySubStatus4, focus, 0, 0
	battle_info_effect 1 << SUBSTATUS_IDENTIFIED, wEnemySubStatus1, identified, 0, 0
	battle_info_effect 1 << SUBSTATUS_CURLED, wEnemySubStatus2, curled, 0, 0
	db 0

PURGE battle_info_effect

MainText:
.page1:             db "◀ Page 1/4 ▶@"
.page1_content:     db "Stats    <se><le><ct>:1/3@"
.page1_evs_content: db "EVs      <se><le><ct>:3/3@"
.page1_changes:     db "Changes  <se><le><ct>:2/3@"
.page2:             db "◀ Page 2/4 ▶@"
.page2_content:     db "Field    <se><le><ct>:1/3@"
.page2_status:      db "Status   <se><le><ct>:2/3@"
.page2_other:       db "Other    <se><le><ct>:3/3@"
.page3:             db "◀ Page 3/4 ▶@"
.page3_content:     db "Ability  <se><le><ct>:1/3@"
.page3_moves:       db "Info     <se><le><ct>:2/3@"
.page3_party:       db "Party    <se><le><ct>:3/3@"
.page4:             db "◀ Page 4/4 ▶@"
.page4_content:     db "Ability  <se><le><ct>:1/3@"
.page4_details:     db "Info     <se><le><ct>:2/3@"
.page4_party:       db "Party    <se><le><ct>:3/3@"

.player: db " Player @"
.enemy:  db " Enemy @"

StatTexts:
.health:      db "HP:  @"
.attack:      db "Atk: @"
.defense:     db "Def: @"
.sattack:     db "SAtk:@"
.sdefense:    db "SDef:@"
.speed:       db "Spe: @"

StatChangeTexts:
.attack:      db "Atk: @"
.defense:     db "Def: @"
.sattack:     db "SAtk:@"
.sdefense:    db "SDef:@"
.speed:       db "Spe: @"
.accuracy:    db "Acc: @"
.evasiveness: db "Eva:@"

FieldTexts:
.weather: db " Weather@"
.none:    db "Normal@"
.empty:   db "None@"
.sun:     db "Sunny@"
.rain:    db "Raining@"
.sand:    db "Sandstorm@"
.snow:    db "Snow@"
	
.spikes:      db "Spikes@"
.toxicspikes: db "T.Spikes@"
.stickyweb:   db "S.Web@"
.stealthrock: db "S.Rock@"
.toxic:       db "Toxic@"
.reflect:     db "Refl.@"
.lightscreen: db "L.Scr@"
.trickroom:   db "T.Room@"
.safeguard:   db "S.Grd@"
.mist:        db "Mist@"
.confused:    db "Conf.@"
.encored:     db "Encor@"
.disabled:    db "Disab@"
.taunt:       db "Taunt@"
.leech_seed:  db "Seeded@"
.perish:      db "Perish@"
.curse:       db "Cursed@"
.in_love:     db "In Love@"
.destiny_bond: db "D.Bond@"
.trapped:     db "Trapped@"
.aqua_ring:   db "A.Ring@"
.bound:       db "Bound@"
.sub_hp:      db "SubHP@"
.focus:       db "Focus@"
.identified:  db "Ident.@"
.curled:      db "Curled@"
.turns:       db " turns@"
.turn:        db " turn@"

JoyWaitAorBorDPADInfoTrainer:
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and SELECT
	jr z, .not_select
	xor a
	ldh [hBGMapMode], a
	ld a, [wTrainerInfoPage]
	and a
	jr z, .select_stats
	cp 1
	jr z, .select_effects
	cp 2
	jr z, .select_player
	cp 3
	jr nz, .not_select
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld hl, wTrainerInfoEnemyView
	ld a, [hl]
	inc a
	cp 3
	jr c, .store_enemy_view
	xor a
.store_enemy_view
	ld [hl], a
	call UpdatePageText
	call FoeInfoBox
	jr .apply
.select_player
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld hl, wTrainerInfoShowPlayerMoves
	ld a, [hl]
	inc a
	cp 3
	jr c, .store_player_view
	xor a
.store_player_view
	ld [hl], a
	call UpdatePageText
	call PlayerInfoBox
	jr .apply
.select_effects
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld hl, wTrainerInfoEffectView
	ld a, [hl]
	inc a
	cp 3
	jr c, .store_view
	xor a
.store_view
	ld [hl], a
	call UpdatePageText
	call FieldStatusInfoBox
	jr .apply
.select_stats
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld hl, wTrainerInfoStatsView
	ld a, [hl]
	inc a
	cp 3
	jr c, .store_stats_view
	xor a
.store_stats_view
	ld [hl], a
	call UpdatePageText
	call TrainerStatsInfoBox
.apply
	call FinishTrainerInfoPage
.not_select
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	ret nz
	ldh a, [hJoyPressed]
	and D_RIGHT
	call nz, InfoBoxRightPress
	ldh a, [hJoyPressed]
	and D_LEFT
	call nz, InfoBoxLeftPress
	ldh a, [hJoyPressed]
	and D_UP | D_DOWN
	call nz, InfoBoxUpDownPress
	call UpdateTimeAndPals
	jmp .loop

InfoBoxUpDownPress:
; Cycle abilities on Page 3 (Player Info) or Page 4 (Enemy Info), View 1 (Ability).
	ld c, a ; save D_UP / D_DOWN bitmask
	ld a, [wTrainerInfoPage]
	cp 2
	jr z, .player
	cp 3
	ret nz
	ld a, [wTrainerInfoEnemyView]
	and a
	ret nz
	ld a, [wEnemyMonSpecies]
	jr .got_species
.player
	ld a, [wTrainerInfoShowPlayerMoves]
	and a
	ret nz
	ld a, [wBattleMonSpecies]
.got_species
	push bc
	call GetBattleInfoSpeciesAbilities ; a = count
	pop bc
	cp 2
	ret c
	ld b, a ; b = count (2..4)
	ld hl, wTrainerInfoAbilityIdx
	ld a, [hl]
	bit D_UP_F, c
	jr nz, .up
	inc a
	cp b
	jr c, .store
	xor a
	jr .store
.up
	and a
	jr nz, .dec
	ld a, b
.dec
	dec a
.store
	ld [hl], a
	xor a
	ldh [hBGMapMode], a
	ld de, SFX_MENU
	call PlaySFX
	ld a, [wTrainerInfoPage]
	cp 2
	jr z, .redraw_player
	call FoeInfoBox
	jr FinishTrainerInfoPage
.redraw_player
	call PlayerInfoBox
	jr FinishTrainerInfoPage

WaitButtonInfoTrainer:
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call WaitBGMap
	call JoyWaitAorBorDPADInfoTrainer
	pop af
	ldh [hOAMUpdate], a
	ret
	
InfoBoxLeftPress:
	call DecreasePage
	jr DrawTrainerInfoPage

InfoBoxRightPress:
	call IncreasePage
DrawTrainerInfoPage:
	xor a
	ldh [hBGMapMode], a
	ld [wTrainerInfoAbilityIdx], a
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	call UpdatePageText
	call .draw
	; fallthrough

FinishTrainerInfoPage:
	call SetDefaultBGPAndOBP
	farjp ApplyPartyMenuTilemap

DrawTrainerInfoPage.draw:
	ld a, [wTrainerInfoPage]
	and a
	jmp z, TrainerStatsInfoBox
	dec a
	jmp z, FieldStatusInfoBox
	dec a
	jmp z, PlayerInfoBox
	jmp FoeInfoBox

; ========================
; Page counter functions
; ========================
IncreasePage:
	ld a, [wTrainerInfoPage]
	inc a
	cp 4                     ; Pages 0..3 (inclusive)
	jr c, .store
	xor a                    ; Wrap to page 0
.store
	ld [wTrainerInfoPage], a
	ret

DecreasePage:
	ld a, [wTrainerInfoPage]
	or a
	jr nz, .dec
	ld a, 4                  ; Wrap to last page
.dec
	dec a
	ld [wTrainerInfoPage], a
	ret

; ========================
; Update text for each page
; ========================
UpdatePageText:
; View prompts are wider than regular page titles. Clear the whole title row.
	hlcoord 1, 16
	ld bc, SCREEN_WIDTH - 2
	ld a, " "
	rst ByteFill
	hlcoord 4, 17
	ld a, [wTrainerInfoPage]
	and a
	jr z, .stats
	dec a
	jr z, .effects
	dec a
	jr nz, .enemy
.player
	ld de, MainText.page3
	rst PlaceString
	ld de, MainText.page3_content
	ld a, [wTrainerInfoShowPlayerMoves]
	and a
	jr z, .view_prompt
	ld de, MainText.page3_moves
	dec a
	jr z, .view_prompt
	ld de, MainText.page3_party
	jr .view_prompt
.enemy
	ld de, MainText.page4
	rst PlaceString
	ld de, MainText.page4_content
	ld a, [wTrainerInfoEnemyView]
	and a
	jr z, .view_prompt
	ld de, MainText.page4_details
	dec a
	jr z, .view_prompt
	ld de, MainText.page4_party
	jr .view_prompt
.stats
	ld de, MainText.page1
	rst PlaceString
	ld de, MainText.page1_content
	ld a, [wTrainerInfoStatsView]
	and a
	jr z, .view_prompt
	ld de, MainText.page1_changes
	dec a
	jr z, .view_prompt
	ld de, MainText.page1_evs_content
	jr .view_prompt
.effects
	ld de, MainText.page2
	rst PlaceString
	ld de, MainText.page2_content
	ld a, [wTrainerInfoEffectView]
	and a
	jr z, .view_prompt
	ld de, MainText.page2_status
	dec a
	jr z, .view_prompt
	ld de, MainText.page2_other
.view_prompt
	hlcoord 2, 16
	jmp _PlaceString

CoordsBCtoHL:
	ld hl, wTilemap
	ld a, c
	push bc
	ld c, SCREEN_WIDTH
	call HLMultiply
	pop bc
	ld a, b
	add l
	ld l, a
	ret nc
	inc h
	ret

HLMultiply:
; Returns hl + a * c
	and a
	ret z
	
	push bc
	ld b, a
	xor a
.loop
	add c
	jr nc, .nocarry
	inc h
.nocarry
	dec b
	jr nz, .loop
	ld c, a
	add hl, bc
	pop bc
	ret
