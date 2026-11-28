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
	predef_jump PlaceGraphic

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
	farcall UpdatePartyStats
	call .HandleEndOfBattle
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
	xor a
	ld [wForceEvolution], a
	predef EvolveAfterBattle
	farjp GivePokerusAndConvertBerries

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
	predef DecompressGet2bpp
	ret

CheckAmuletCoin:
; Set wAmuletCoin if ANY Pokémon in the party holds an Amulet
; Coin, whether or not it has entered battle. This runs on every
; send-out (the first one covers the whole battle), and the flag
; then persists until the battle ends.
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld hl, wPartyMons + MON_ITEM
.loop
	ld a, [hl]
	and a
	jr z, .next ; not holding an item
	push bc     ; b = remaining mons; GetItemHeldEffect uses bc
	push hl     ; farcall clobbers hl (the walk pointer)
	ld b, a     ; b = item
	farcall GetItemHeldEffect
	ld a, b     ; b = held effect
	cp HELD_AMULET_COIN
	pop hl      ; pops do not affect flags
	pop bc
	jr z, .found
.next
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	dec b
	jr nz, .loop
	ret

.found
	ld a, 1
	ld [wAmuletCoin], a
	ret

GetMovePower:
	ld a, b
	dec a
	ld hl, Moves + MOVE_POWER
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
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
	cp STRUGGLE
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

BlizzardHail:
; Return z if the current mova always hits in hail, and it is hailing
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_BLIZZARD
	ret nz
	
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	ret

FlyDigMovesMiss:
; Check for moves that can hit underground/flying opponents.
; Return z if the current move can hit the opponent.
	ld a, BATTLE_VARS_SUBSTATUS3_OPP
	call GetBattleVar
	and 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND
	ret z
	bit SUBSTATUS_FLYING, a
	jr z, .DigMoves
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cp GUST
	ret z
	cp WHIRLWIND
	ret z
	cp THUNDER
	ret z
	cp HURRICANE
	ret z
	ret

.DigMoves:
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cp EARTHQUAKE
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
	ld a, [wBattleWeather]
	ld de, ClearWeatherImage
	lb bc, PAL_BATTLE_OB_BLUE, 4
	cp WEATHER_NONE
	jr z, .done
	ld de, RainWeatherImage
	lb bc, PAL_BATTLE_OB_BLUE, 4
	dec a
	jr z, .done
	ld de, SunWeatherImage
	ld b, PAL_BATTLE_OB_YELLOW
	dec a
	jr z, .done
	ld de, SandstormWeatherImage
	ld b, PAL_BATTLE_OB_BROWN
	dec a
	jr z, .done
	ld de, HailWeatherImage
	ld b, PAL_BATTLE_OB_BLUE
	dec a
	ret nz
	
.done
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

FieldWeather:
	; is weather already set up
	ld a, [wBattleWeather]
	cp WEATHER_NONE
	jr nz, .doWeather

	; set weather and count to 255 turns
	ld a, 255
	ld [wWeatherCount], a
	ld a, [wFieldWeather]
	cp WEATHER_HAIL + 1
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
	cp WEATHER_HAIL
	ret nz

.hail
	ld de, ANIM_IN_HAIL
	farcall Call_PlayBattleAnim
	ld hl, ItStartedToHailText
	jmp StdBattleTextbox

.sand
	ld de, ANIM_IN_SANDSTORM
	farcall Call_PlayBattleAnim
	ld hl, SandstormBrewedText
	jmp StdBattleTextbox

.rain
	ld de, RAIN_DANCE
	farcall Call_PlayBattleAnim
	ld hl, DownpourText
	jmp StdBattleTextbox

.sun
	ld de, SUNNY_DAY
	farcall Call_PlayBattleAnim
	ld hl, SunsRaysIntensifiedText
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
	jmp NoYesBox

TrainerBattleInfo:
	push hl
	push de
	push bc
	xor a
	ld [wTrainerInfoPage], a
	ld [wTrainerInfoShowEVs], a
	call UpdatePageText
	call StatsInfoBox
	call WaitButtonInfoTrainer
	jmp PopBCDEHL
	
StatChangesInfoBox:
	hlcoord 0, 0
	lb bc, 14, 8
	call Textbox
	lb bc, 14, 8
	hlcoord 10, 0
	call Textbox
	
	hlcoord 1, 0
	ld de, MainText.player
	call PlaceString
	ld de, StatChangeTexts
	lb bc, 1, 2
	ld hl, wPlayerStatLevels
	call StatChangesInfoBoxLoop
	
	hlcoord 11, 0
	ld de, MainText.enemy
	call PlaceString
	ld de, StatChangeTexts
	lb bc, 11, 2
	ld hl, wEnemyStatLevels
	; fallthrough
	
StatChangesInfoBoxLoop:
	push hl
	call CoordsBCtoHL
	ld a, c
	cp 16
	jr nc, .finish
	push bc
	call PlaceString
	pop bc
	ld a, b
	add 6				; b = 7 or 17
	ld b, a
	pop hl
	call PrintStatChangeValue
	inc hl				; advance to the next stat level
	ld a, c
	cp 4 ; after Defense, skip Speed for Sp. Atk
	jr nz, .not_speed_row
	inc hl
.not_speed_row
	ld a, c
	cp 8 ; after Sp. Def, move back to Speed
	jr nz, .next_stat
	dec hl
	dec hl
	dec hl
.next_stat
	ld a, c
	cp 10 ; after Speed, skip Sp. Atk and Sp. Def for Accuracy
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

PrintStatChangeValue: ; Input is hl (either wPlayerStatX or wEnemyStatX) and bc (coords to place text)
	push de
	push hl
	push bc
	ld de, wStringBuffer4
	ld a, TX_START
	ld [de], a
	inc de
	ld a, [hl]  	; Stat
	ld c, a
	cp 7			; 7 = no changes
	jr c, .lowered
	jr z, .same
	ld a, "▲"
	ld [de], a
	inc de
	ld a, c
	sub 7			; a = a - 7
	jr .insert

.same
	ld a, "▲"
	ld [de], a
	inc de
	xor a
	jr .insert

.lowered
	ld a, "▼"
	ld [de], a
	inc de
	ld a, 7
	sub c
.insert
	add "0"
	ld [de], a
	ld a, TX_END
	inc de
	ld [de], a		; Terminate string
	inc de
	ld [de], a		; Terminate string
	ld hl, wStringBuffer4
	pop bc
	push bc
	push hl
	call CoordsBCtoHL
	ld b, h
	ld c, l
	pop hl
	call PrintTextboxTextAt
	pop bc
	pop hl
	pop de
	ret

StatsInfoBox:
	hlcoord 0, 0
	lb bc, 11, 8
	call Textbox
	lb bc, 11, 8
	hlcoord 10, 0
	call Textbox
	lb bc, 1, SCREEN_WIDTH - 2
	hlcoord 0, 13
	call Textbox

	hlcoord 1, 0
	ld de, MainText.player
	call PlaceString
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
	
	hlcoord 11, 0
	ld de, MainText.enemy
	call PlaceString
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
	ld a, [wTrainerInfoShowEVs]
	and a
	ld de, MainText.sel_effort_values
	jr z, .place_prompt
	ld de, MainText.sel_actual_stats
.place_prompt
	hlcoord 1, 14
	jmp PlaceString

.CopyStats:
; Copy the max HP and stats at hl to wStringBuffer1, with the boosts the
; mon's ability and item give them: Huge Power doubles Attack (species d);
; Choice Band (x1.5) and Muscle Band (x1.1) Attack, Choice Specs (x1.5) and
; Wise Glasses (x1.1) Sp. Atk, and Everstone (the Eviolite effect, x1.5)
; Defense and Sp. Def if the mon can still evolve (item e). a is nonzero for
; the player; active weather boosts are applied to the matching type and stat.
; Return hl = the copy.
	push af
	ld a, [wTrainerInfoShowEVs]
	and a
	jmp nz, .CopyEVs
	pop af
	push af
	push de
	ld de, wStringBuffer1
	ld bc, 2 * (1 + NUM_BATTLE_STATS)
	call CopyBytes
	pop de

	ld a, d
	newfarcall IsHugePowerSpecies
	jr nc, .no_huge_power
	ld hl, wStringBuffer1 + 3 ; Attack, low byte
	sla [hl]
	dec hl
	rl [hl]
.no_huge_power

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
	cp WEATHER_HAIL
	jr nz, .finished
	ld a, [hli]
	cp ICE
	jr z, .hail_defense
	ld a, [hl]
	cp ICE
	jr nz, .finished
.hail_defense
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
	dec a
	ld c, a
	ld b, 0
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	and a
	ret

PlayerInfoPageInfoBox:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox
	lb bc, 14, 18

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	farcall DisplayPlayerNameAndAbility

	ld de, .PlayerItemString
	hlcoord 1, 1
	call PlaceString

	ld de, .PlayerAbilityString
	hlcoord 1, 5
	call PlaceString

	ld de, .NoItem
	hlcoord 2, 2
	ld a, [wBattleMonItem]
	and a
	jr z, .printItemName
	ld [wNamedObjectIndex], a
	call GetItemName
	hlcoord 2, 2
	call PlaceString
	jr .doneItem

.printItemName
	call PlaceString

.doneItem
	call WaitBGMap
	jmp SetDefaultBGPAndOBP

.PlayerItemString db "Your Item:@"
.NoItem db "None@"
.PlayerAbilityString db "Ability Info:@"

FoeDetailsPageInfoBox:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox
	lb bc, 14, 18

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	ld de, .FoeItemString
	hlcoord 1, 1
	call PlaceString

	xor a
	ldh [hBGMapMode], a
	ld [wSwappingMove], a

	ld a, [wEnemyMonItem]
	and a
	jr nz, .hasItem
	ld de, .NoItem
	jr .printItemName

.hasItem
	ld [wNamedObjectIndex], a
	call GetItemName

.printItemName
	hlcoord 2, 2
	call PlaceString

	ld de, .FoeMovesString
	hlcoord 1, 5
	call PlaceString

	; ListMoves reads its move list from wListMoves_MoveIndicesBuffer,
	; so fill it with the live enemy battle moves.
	ld hl, wEnemyMonMoves
	ld de, wListMoves_MoveIndicesBuffer
	ld bc, NUM_MOVES
	call CopyBytes
	ld a, SCREEN_WIDTH
	ld [wListMovesLineSpacing], a
	hlcoord 2, 7
	predef ListMoves
	hlcoord 15, 7
	call .ListCurrentMovePP

	ld de, .FoeLastMoveString
	hlcoord 1, 12
	call PlaceString
	ld a, [wBattleLastEnemyMove]
	and a
	jr z, .noLastMove
	ld [wNamedObjectIndex], a
	call GetMoveName
	hlcoord 2, 13
	call PlaceString
	jr .doneLastMove

.noLastMove
	ld de, .NoItem
	hlcoord 2, 13
	call PlaceString

.doneLastMove
	call WaitBGMap
	jmp SetDefaultBGPAndOBP

.ListCurrentMovePP
	ld de, wEnemyMonPP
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
.NoItem db "None@"
.FoeMovesString db "Foe's Moves:@"
.FoeLastMoveString db "Last Move used:@"

FoeAbilityPageInfoBox:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox
	lb bc, 14, 18

	hlcoord 0, 0
	lb bc, 2, 18
	call Textbox

	farcall DisplayFoeNameAndAbility

	ld de, .FoeString
	hlcoord 1, 2
	call PlaceString

	ld de, .AbilitiesString
	hlcoord 1, 4
	call PlaceString

	ld de, .TurnCountString
	hlcoord 1, 13
	call PlaceString
	ld a, [wBattleTurnCountOver9999]
	and a
	jr nz, .print_max_turn_count
	ld de, wBattleTurnCount
	hlcoord 13, 13
	lb bc, 2, 4
	call PrintNum
	jr .turn_count_printed

.print_max_turn_count
	ld de, .MaxTurnCountString
	hlcoord 13, 13
	call PlaceString
.turn_count_printed
	ld de, .RemainingString
	hlcoord 1, 1
	call PlaceString

	call CountFoeMonsRemaining   ; A = 1–6

	dec a                        ; 0–5
	add a                        ; *2
	ld e, a
	ld d, 0
	ld hl, .RemainingStringTable
	add hl, de

	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a

	hlcoord 12, 1                ; SAFE here
	jmp PlaceString

.RemainingStringTable:
	dw .1RemainsString
	dw .2RemainsString
	dw .3RemainsString
	dw .4RemainsString
	dw .5RemainsString
	dw .6RemainsString

.FoeString: db "Foe:@"
.RemainingString: db "Foe Count:@"
.AbilitiesString: db "Foe's Abilities:@"
.TurnCountString: db "Turn Count: @"
.MaxTurnCountString: db "9999<+>@"
.1RemainsString: db "1@"
.2RemainsString: db "2@"
.3RemainsString: db "3@"
.4RemainsString: db "4@"
.5RemainsString: db "5@"
.6RemainsString: db "6@"

CountFoeMonsRemaining:
	xor a
	ld b, a
	ld a, [wOTPartyCount]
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

StatsInfoBoxLoop:
	push hl
	call CoordsBCtoHL
	ld a, c
	cp 12
	jr nc, .finish
	push bc
	call PlaceString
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

	ld a, [wTrainerInfoShowEVs]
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
	call PlaceString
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
.weather
	hlcoord 6, 0
	ld de, FieldTexts.weather
	call PlaceString
	ld a, [wBattleWeather]
	cp WEATHER_HAIL
	ld de, FieldTexts.hail
	jr z, .done
	cp WEATHER_SUN
	ld de, FieldTexts.sun
	jr z, .done
	cp WEATHER_RAIN
	ld de, FieldTexts.rain
	jr z, .done
	cp WEATHER_SANDSTORM
	ld de, FieldTexts.sand
	jr z, .done
	ld de, FieldTexts.none
.done
	hlcoord 1, 1
	call PlaceString
	ld a, [wBattleWeather]
	cp WEATHER_NONE
	jr z, .skip_weather_turns
	ld de, wStringBuffer5
	ld a, [wWeatherCount]
	cp 10
	ld de, FieldTexts.infinite
	jr nc, .not_1_turn
	ld de, wWeatherCount
	ld hl, FieldTexts.infinite
	lb bc, 1, 1
	call FieldInfoBoxPlaceElement
	ld a, [wWeatherCount]
	cp 1
	ld de, FieldTexts.turnsleft
	jr nz, .not_1_turn
	ld de, FieldTexts.turnleft
.not_1_turn
	hlcoord 2, 2
	call PlaceString
.skip_weather_turns
	hlcoord 1, 4
	ld de, MainText.player
	call PlaceString	
	hlcoord 11, 4
	ld de, MainText.enemy
	call PlaceString
	lb bc, 1, 5
	ret

FieldInfoBox1:
	call FieldStatusPagesLayout

; spikes
	lb bc, 1, 5
	ld de, FieldTexts.spikes
	call FieldInfoBox1Spikes

; toxic spikes
	lb bc, 1, 6
	ld de, FieldTexts.toxicspikes
	call FieldInfoBox1ToxicSpikes

; sticky web
	lb bc, 1, 7
	ld de, FieldTexts.stickyweb
	call FieldInfoBox1StickyWeb

; stealth rock
	lb bc, 1, 8
	ld de, FieldTexts.stealthrock
	call FieldInfoBox1StealthRock

; toxic
.player_toxic
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr z, .enemy_toxic
	lb bc, 1, 9
	ld de, wPlayerToxicCount
	call FieldInfoBox1Toxic
.enemy_toxic
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_TOXIC, a
	jr z, .handle_reflect
	lb bc, 11, 9
	ld de, wEnemyToxicCount
	call FieldInfoBox1Toxic

.handle_reflect
; reflect
	lb bc, 1, 11
	call FieldInfoBox1Reflect
; light screen
	lb bc, 1, 13
	jmp FieldInfoBox1LScreen

FieldInfoBox2:
	call FieldStatusPagesLayout

; trick room
	lb bc, 1, 5
	call FieldInfoBox2TrickRoom

; safeguard
	lb bc, 1, 7
	call FieldInfoBox2Safeguard

; confused
	ld de, FieldTexts.confused
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jr z, .enemy_confuse
	lb bc, 1, 9
	call FieldInfoBoxStatus
.enemy_confuse
	ld a, [wEnemySubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jr z, .player_encore
	lb bc, 11, 9
	call FieldInfoBoxStatus

; encored
.player_encore
	ld de, FieldTexts.encored
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .enemy_encore
	lb bc, 1, 10
	call FieldInfoBoxStatus
.enemy_encore
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .player_disable
	lb bc, 11, 10
	call FieldInfoBoxStatus

; disabled
.player_disable
	ld de, FieldTexts.disabled
	ld a, [wDisabledMove]
	and a
	jr z, .enemy_disable
	lb bc, 1, 11
	call FieldInfoBoxStatus
.enemy_disable
	ld a, [wEnemyDisabledMove]
	and a
	jr z, .player_taunt
	lb bc, 11, 11
	call FieldInfoBoxStatus

; taunt
.player_taunt
    ld de, FieldTexts.taunt
    ld a, [wPlayerTauntCount]
    and a
    jr z, .enemy_taunt
    lb bc, 1, 12
    call FieldInfoBoxStatus
.enemy_taunt
    ld a, [wEnemyTauntCount]
    and a
	jr z, .leech_seed
    lb bc, 11, 12
    call FieldInfoBoxStatus

; leech seed
.leech_seed
	ld de, FieldTexts.leech_seed
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr z, .enemy_leech_seed
	lb bc, 1, 13
	call FieldInfoBoxStatus
.enemy_leech_seed
	ld a, [wEnemySubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr z, .player_mist
	lb bc, 11, 13
	call FieldInfoBoxStatus

.player_mist
    ld de, FieldTexts.mist
    ld a, [wPlayerMistCount]
    and a
    jr z, .enemy_mist
    lb bc, 1, 14
    call FieldInfoBoxStatus
.enemy_mist
    ld a, [wEnemyMistCount]
    and a
	ret z
    lb bc, 11, 14
    jmp FieldInfoBoxStatus

FieldInfoBox1Reflect: ; input: bc -> coords
	ld hl, wPlayerScreens
	ld de, wPlayerReflectCount
	bit 4, [hl]
	jr z, .enemy
	ld hl, FieldTexts.reflect
	push bc
	call FieldInfoBoxPlaceElement
	pop bc
.enemy
	ld hl, wEnemyScreens
	ld de, wEnemyReflectCount
	bit 4, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	ld hl, FieldTexts.reflect
	jmp FieldInfoBoxPlaceElement
	
FieldInfoBox1LScreen: ; input: bc -> coords
	ld hl, wPlayerScreens
	ld de, wPlayerLightScreenCount
	bit 3, [hl]
	jr z, .enemy
	ld hl, FieldTexts.lightscreen
	push bc
	call FieldInfoBoxPlaceElement
	pop bc
.enemy
	ld hl, wEnemyScreens
	ld de, wEnemyLightScreenCount
	bit 3, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	ld hl, FieldTexts.lightscreen
	jmp FieldInfoBoxPlaceElement

FieldInfoBox1Spikes: ; input: bc -> coords
	ld hl, wPlayerScreens
	bit 0, [hl]
	jr z, .enemy
	push de
	call CoordsBCtoHL
	push bc
	call PlaceString
	pop bc
	pop de
.enemy
	ld hl, wEnemyScreens
	bit 0, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	call CoordsBCtoHL
	jmp PlaceString

FieldInfoBox1ToxicSpikes: ; input: bc -> coords
	ld hl, wPlayerScreens
	bit 6, [hl]
	jr z, .enemy
	push de
	call CoordsBCtoHL
	push bc
	call PlaceString
	pop bc
	pop de
.enemy
	ld hl, wEnemyScreens
	bit 6, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	call CoordsBCtoHL
	jmp PlaceString

FieldInfoBox1StickyWeb: ; input: bc -> coords
	ld hl, wPlayerScreens
	bit 7, [hl]
	jr z, .enemy
	push de
	call CoordsBCtoHL
	push bc
	call PlaceString
	pop bc
	pop de
.enemy
	ld hl, wEnemyScreens
	bit 7, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	call CoordsBCtoHL
	jmp PlaceString

FieldInfoBox1StealthRock: ; input: bc -> coords
	ld hl, wPlayerScreens
	bit 5, [hl]
	jr z, .enemy
	push de
	call CoordsBCtoHL
	push bc
	call PlaceString
	pop bc
	pop de
.enemy
	ld hl, wEnemyScreens
	bit 5, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	call CoordsBCtoHL
	jmp PlaceString

FieldInfoBox2TrickRoom: ; input: bc -> coords
	ld de, wTrickRoomCount
	ld a, [de]
    and a
	ret z
	ld hl, FieldTexts.trickroom
	push bc
	call FieldInfoBoxPlaceElement
	pop bc
.enemy
	ld a, b
	add 10
	ld b, a
	ld de, wTrickRoomCount
	ld hl, FieldTexts.trickroom
	jr FieldInfoBoxPlaceElement

FieldInfoBox2Safeguard:
	ld hl, wPlayerScreens
	ld de, wPlayerSafeguardCount
	bit 2, [hl]
	jr z, .enemy
	ld hl, FieldTexts.safeguard
	push bc
	call FieldInfoBoxPlaceElement
	pop bc
.enemy
	ld hl, wEnemyScreens
	ld de, wEnemySafeguardCount
	bit 2, [hl]
	ret z
	ld a, b
	add 10
	ld b, a
	ld hl, FieldTexts.safeguard
	jr FieldInfoBoxPlaceElement

FieldInfoBoxStatus: ; input: bc -> coords, de -> text
	push de
	call CoordsBCtoHL
	call PlaceString
	pop de
	ret
	
FieldInfoBox1Toxic: ; input: bc -> coords , de -> count
	ld hl, FieldTexts.toxic
	push hl
	push bc
	call FieldInfoBoxPlaceElement
	pop bc
	pop hl
	ret
	
FieldInfoBoxPlaceElement: ; input: bc -> coords, hl -> Field text, de -> Count
	push de
	ld d, h
	ld e, l
	call CoordsBCtoHL
	push bc
	call PlaceString
	pop bc
	inc c
	call CoordsBCtoHL
	pop de
	push de
	ld a, [de]
	ld de, wStringBuffer5
	add "0"
	ld [de], a
	ld a, TX_END
	inc de
	ld [de], a
	dec de
	push bc
	call PlaceString
	pop bc
	pop de
	ld a, [de]
	cp 1
	ld de, FieldTexts.turns
	jr nz, .not_1_turn
	ld de, FieldTexts.turn
.not_1_turn
	inc b
	call CoordsBCtoHL
	jmp PlaceString

MainText:
.page1:             db "◀ Page 1/7 ▶@"
.page1_content:     db " Actual Stats @"
.page1_evs_content: db " Effort Values@"
.sel_effort_values: db "Sel: Effort Values@"
.sel_actual_stats:  db "Sel: Actual Stats@"
.page2:             db "◀ Page 2/7 ▶@"
.page2_content:     db " Stat Changes @"
.page3:             db "◀ Page 3/7 ▶@"
.page3_content:     db "Field/Status 1@"
.page4:             db "◀ Page 4/7 ▶@"
.page4_content:     db "Field/Status 2@"
.page5:             db "◀ Page 5/7 ▶@"
.page5_content:     db " Player Info  @"
.page6:             db "◀ Page 6/7 ▶@"
.page6_content:     db " Enemy Details@"
.page7:             db "◀ Page 7/7 ▶@"
.page7_content:     db "   Ability    @"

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
.sun:     db "Sunny@"
.rain:    db "Raining@"
.sand:    db "Sandstorm@"
.hail:    db "Hail@"
	
.spikes:      db "Spikes@"
.toxicspikes: db "T.Spikes@"
.stickyweb:   db "S.Web@"
.stealthrock: db "S.Rock@"
.toxic:       db "Toxic@"
.reflect:     db "Reflect@"
.lightscreen: db "L.Screen@"
.trickroom:   db "T.Room@"
.safeguard:   db "S.Guard@"
.mist:        db "Mist@"
.confused:    db "Confused@"
.encored:     db "Encored@"
.disabled:    db "Disabled@"
.taunt:       db "Taunt@"
.leech_seed:  db "Seeded@"
.turnsleft:   db " turns left@"
.turnleft:    db " turn left@"
.infinite:    db "@"
.turns:       db " turns@"
.turn:        db " turn@"

JoyWaitAorBorDPADInfoTrainer:
.loop
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and SELECT
	jr z, .not_select
	ld a, [wTrainerInfoPage]
	and a
	jr nz, .not_select
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX
	ld hl, wTrainerInfoShowEVs
	ld a, [hl]
	xor 1
	ld [hl], a
	call UpdatePageText
	call StatsInfoBox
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
	call UpdateTimeAndPals
	jr .loop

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
	
; ========================
; Left button navigation
; ========================
InfoBoxLeftPress:
	; play switching pockets SFX	
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX

	ld a, [wTrainerInfoPage]
	and a
	jr z, .jump_to_page_6
	cp 1
	jr z, .jump_to_page_1
	cp 2
	jr z, .jump_to_page_2
	cp 3
	jr z, .jump_to_page_3
	cp 4
	jr z, .jump_to_page_4
	cp 5
	jr z, .jump_to_page_5
	cp 6
	jr z, .jump_to_page_7
	ret
.jump_to_page_4
	call DecreasePage
	call UpdatePageText
	jmp FieldInfoBox2

.jump_to_page_1
	call DecreasePage
	call UpdatePageText
	jmp StatsInfoBox

.jump_to_page_2
	call DecreasePage
	call UpdatePageText
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	push hl
	call StatChangesInfoBox
	pop hl
	res NO_TEXT_SCROLL, [hl]
	ret

.jump_to_page_3
	call DecreasePage
	call UpdatePageText
	jmp FieldInfoBox1

.jump_to_page_5
	call DecreasePage
	call UpdatePageText
	jmp PlayerInfoPageInfoBox

.jump_to_page_7
	call DecreasePage
	call UpdatePageText
	jmp FoeDetailsPageInfoBox

.jump_to_page_6
	call DecreasePage
	call UpdatePageText
	jmp FoeAbilityPageInfoBox

; ========================
; Right button navigation
; ========================
InfoBoxRightPress:
	; play switching pockets SFX	
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX

	ld a, [wTrainerInfoPage]
	and a
	jr z, .jump_to_page_2
	cp 1
	jr z, .jump_to_page_3
	cp 2
	jr z, .jump_to_page_4
	cp 3
	jr z, .jump_to_page_5
	cp 4
	jr z, .jump_to_page_6
	cp 5
	jr z, .jump_to_page_7
.jump_to_page_1
	call IncreasePage
	call UpdatePageText
	jmp StatsInfoBox

.jump_to_page_2
	call IncreasePage
	call UpdatePageText
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	push hl
	call StatChangesInfoBox
	pop hl
	res NO_TEXT_SCROLL, [hl]
	ret

.jump_to_page_3
	call IncreasePage
	call UpdatePageText
	jmp FieldInfoBox1

.jump_to_page_4
	call IncreasePage
	call UpdatePageText
	jmp FieldInfoBox2

.jump_to_page_5
	call IncreasePage
	call UpdatePageText
	jmp PlayerInfoPageInfoBox

.jump_to_page_6
	call IncreasePage
	call UpdatePageText
	jmp FoeDetailsPageInfoBox

.jump_to_page_7
	call IncreasePage
	call UpdatePageText
	jmp FoeAbilityPageInfoBox

; ========================
; Page counter functions
; ========================
IncreasePage:
	ld a, [wTrainerInfoPage]
	inc a
	cp 7                     ; Pages 0..6 (inclusive)
	jr c, .store
	xor a                    ; Wrap to page 0
.store
	ld [wTrainerInfoPage], a
	ret

DecreasePage:
	ld a, [wTrainerInfoPage]
	or a
	jr nz, .dec
	ld a, 7                  ; Wrap to last page
.dec
	dec a
	ld [wTrainerInfoPage], a
	ret

; ========================
; Update text for each page
; ========================
UpdatePageText:
	hlcoord 4, 17
	ld a, [wTrainerInfoPage]

	cp 1
	jr z, .page_2
	cp 2
	jr z, .page_3
	cp 3
	jr z, .page_4
	cp 4
	jr z, .page_5
	cp 5
	jr z, .page_6
	cp 6
	jr z, .page_7

; Default: page 0
	ld de, MainText.page1
	call PlaceString
	ld de, MainText.page1_content
	ld a, [wTrainerInfoShowEVs]
	and a
	jr z, .done
	ld de, MainText.page1_evs_content
	jr .done

.page_2
	ld de, MainText.page2
	call PlaceString
	ld de, MainText.page2_content
	jr .done

.page_3
	ld de, MainText.page3
	call PlaceString
	ld de, MainText.page3_content
	jr .done

.page_4
	ld de, MainText.page4
	call PlaceString
	ld de, MainText.page4_content
	jr .done

.page_5
	ld de, MainText.page5
	call PlaceString
	ld de, MainText.page5_content
	jr .done

.page_6
	ld de, MainText.page6
	call PlaceString
	ld de, MainText.page6_content
	jr .done

.page_7
	ld de, MainText.page7
	call PlaceString
	ld de, MainText.page7_content
.done
	ld a, [wTrainerInfoPage]
	and a
	jr nz, .regular_content_coord
	ld a, [wTrainerInfoShowEVs]
	and a
	jr z, .regular_content_coord
	hlcoord 3, 16
	jmp PlaceString
.regular_content_coord
	hlcoord 4, 16
	jmp PlaceString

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
