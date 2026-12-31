SECTION "Stack", WRAM0

wStackBottom::
	ds $100 - 1
wStackTop::
	ds 1


SECTION "Audio RAM", WRAM0

; nonzero if playing
wMusicPlaying:: db

wAudio::
; wChannel1 - wChannel8
for n, 1, NUM_CHANNELS + 1
wChannel{d:n}:: channel_struct wChannel{d:n}
endr

	ds 1

wCurTrackDuty:: db
wCurTrackVolumeEnvelope:: db
wCurTrackFrequency:: dw
wUnusedBCDNumber:: db ; BCD value, dummied out
wCurNoteDuration:: db ; used in MusicE0 and LoadNote

wCurMusicByte:: db
wCurChannel:: db
wVolume::
; corresponds to rNR50
; Channel control / ON-OFF / Volume (R/W)
;   bit 7 - Vin->SO2 ON/OFF
;   bit 6-4 - SO2 output level (volume) (# 0-7)
;   bit 3 - Vin->SO1 ON/OFF
;   bit 2-0 - SO1 output level (volume) (# 0-7)
	db
wSoundOutput::
; corresponds to rNR51
; bit 4-7: ch1-4 so2 on/off
; bit 0-3: ch1-4 so1 on/off
	db
wPitchSweep::
; corresponds to rNR10
; bit 7:   unused
; bit 4-6: sweep time
; bit 3:   sweep direction
; but 0-2: sweep shift
	db

wMusicID:: dw
wMusicBank:: db
wNoiseSampleAddress:: dw
wNoiseSampleDelay:: db
	ds 1
wMusicNoiseSampleSet:: db
wSFXNoiseSampleSet:: db

wLowHealthAlarm::
; bit 7: on/off
; bit 4: pitch
; bit 0-3: counter
	db

wMusicFade::
; fades volume over x frames
; bit 7: fade in/out
; bit 0-5: number of frames for each volume level
; $00 = none (default)
	db
wMusicFadeCount:: db
wMusicFadeID:: dw

	ds 5

wCryPitch:: dw
wCryLength:: dw

wLastVolume:: db
wUnusedMusicF9Flag:: db

wSFXPriority::
; if nonzero, turn off music when playing sfx
	db

	ds 1

wChannel1JumpCondition:: db
wChannel2JumpCondition:: db
wChannel3JumpCondition:: db
wChannel4JumpCondition:: db

wStereoPanningMask:: db

wCryTracks::
; plays only in left or right track depending on what side the monster is on
; both tracks active outside of battle
	db

wSFXDuration:: db
wCurSFX::
; id of sfx currently playing
	db

wAudioEnd::

wMapMusic:: db

wDontPlayMapMusicOnReload:: db


SECTION "WRAM", WRAM0

	ds 2 ; unused (was wLZAddress; kept so later addresses don't move)

; How many times OpenSRAM opened SRAM this session; sSRAMAccessCount keeps the
; same count, minus 1. They differ only if SRAM was swapped behind the game's
; back (an emulator that keeps the old SRAM when loading a savestate).
wSRAMAccessCount:: db
wTrainerRematchReduced:: db

wBoxAlignment:: db

wInputType::        db
wAutoInputAddress:: dw
wAutoInputBank::    db
wAutoInputLength::  db
wStartHoldFrames::  db

wDebugFlags:: db
wGameLogicPaused:: db
wSpriteUpdatesEnabled:: db

wUnusedScriptByte:: db

wMapTimeOfDay:: db

wPalFlags:: db

; Song ID saved from the Music Player; replaces the battle theme while set.
wPersistentBattleMusicOverride:: ds 2

wAutoWildRun::     db ; Wild Encounters = Run (saved with wOptions5, see SaveOptions5)
wAutoWildActive::  db ; 0 = manual, 1 = auto fight, 2 = auto run (until a button is pressed)
wPrevDexEntry:: db
wDisableTextAcceleration:: db
wPrevLandmark:: db
wCurLandmark:: db
wLandmarkSignTimer:: db
wQuestNotifyID:: db ; 0 = none, quest ID + 1 or $ff - merit ID: pending/showing overworld bar

wLinkMode::
; a LINK_* value for the link type
	db

wScriptVar:: db

wPlayerNextMovement:: db
wPlayerMovement:: db

wLinkOtherPlayerGender:: db
	ds 1

wMovementObject::
	db
wMovementDataBank:: db
wMovementDataAddress:: dw
wIndexedMovement2Pointer:: dw

	ds 2

wContinueReadingMovement:: db

UNION
wObjectPriorities:: ds NUM_OBJECT_STRUCTS

NEXTU
wMovementPointer:: dw
	ds 3
wTempObjectCopyMapObjectIndex:: db
wTempObjectCopySprite:: db
wTempObjectCopySpriteVTile:: db
wTempObjectCopyPalette:: db
wTempObjectCopyMovement:: db
wTempObjectCopyRange:: db
wTempObjectCopyX:: db
wTempObjectCopyY:: db
wTempObjectCopyRadius:: db
ENDU

	ds 1

wTileDown::  db
wTileUp::    db
wTileLeft::  db
wTileRight:: db

wTilePermissions::
; set if tile behavior prevents
; you from walking in that direction
; bit 3: down
; bit 2: up
; bit 1: left
; bit 0: right
	db


SECTION "wSpriteAnims", WRAM0

UNION
wSpriteAnimData::

wSpriteAnimDict::
; wSpriteAnimDict pairs keys with values
; keys: SPRITE_ANIM_DICT_* indexes (taken from SpriteAnimObjects)
; values: vTiles0 offsets
	ds NUM_SPRITEANIMDICT_ENTRIES * 2

wSpriteAnimationStructs::
; wSpriteAnim1 - wSpriteAnim10
for n, 1, NUM_SPRITE_ANIM_STRUCTS + 1
; field  0:   index
; fields 1-3: loaded from SpriteAnimObjects
wSpriteAnim{d:n}:: sprite_anim_struct wSpriteAnim{d:n}
endr
wSpriteAnimationStructsEnd::

NEXTU
; Battle Tower room menu scratch. Shares the sprite animation buffer.
wBattleTowerRoomMenuResult:: db
	ds $19
wc31a:: db
wc31b:: db
wc31c:: db
wc31d:: db
wc31e:: db
wc31f:: db
wc320:: ds $8c
ENDU

wSpriteAnimCount:: db
wCurSpriteOAMAddr:: db

wCurIcon:: db

wCurIconTile:: db
UNION
wSpriteAnimID::
wCurSpriteOAMFlags:: db
NEXTU
wSpriteAnimAddrBackup:: dw
ENDU
wCurAnimVTile:: db
wCurAnimXCoord:: db
wCurAnimYCoord:: db
wCurAnimXOffset:: db
wCurAnimYOffset:: db
wGlobalAnimYOffset:: db
wGlobalAnimXOffset:: db

wSpriteAnimDataEnd::

wBattlePlazaCrystalMoveTutor:: db

	ds 55

SECTION "Sprites", WRAM0

wShadowOAM::
; wShadowOAMSprite00 - wShadowOAMSprite39
for n, NUM_SPRITE_OAM_STRUCTS
wShadowOAMSprite{02d:n}:: sprite_oam_struct wShadowOAMSprite{02d:n}
endr
wShadowOAMEnd::


SECTION "Tilemap", WRAM0

; Walking streams the screen edge straight to the BG map (StreamOverworldEdge)
; and does not keep wTilemap/wAttrmap up to date: rebuild them with
; LoadOverworldTilemap(AndAttrmapPals) before reading the overworld screen.
wTilemap::
; 20x18 grid of 8x8 tiles
	ds SCREEN_WIDTH * SCREEN_HEIGHT
wTilemapEnd::


SECTION UNION "Miscellaneous", WRAM0

; battle tower temp struct
wBT_OTTemp:: battle_tower_struct wBT_OTTemp


SECTION UNION "Miscellaneous", WRAM0

; battle data
wBattle::
wEnemyMoveStruct::  move_struct wEnemyMoveStruct
wPlayerMoveStruct:: move_struct wPlayerMoveStruct

wEnemyMonNickname::  ds MON_NAME_LENGTH
wBattleMonNickname:: ds MON_NAME_LENGTH

wBattleMon:: battle_struct wBattleMon

wWildMon:: db
	ds 5

wEnemyTrainerBaseReward:: db
wOTClassName:: ds TRAINER_CLASS_NAME_LENGTH

wCurOTMon:: db

wBattleParticipantsNotFainted::
; Bit array.  Bits 0 - 5 correspond to party members 1 - 6.
; Bit set if the mon appears in battle.
; Bit cleared if the mon faints.
; Backed up if the enemy switches.
; All bits cleared if the enemy faints.
	db

wTypeModifier::
; >10: super-effective
;  10: normal
; <10: not very effective
; bit 7: stab
	db

wCriticalHit::
; 0 if not critical
; 1 for a critical hit
; 2 for a OHKO
	db

wAttackMissed::
; nonzero for a miss
	db

wPlayerSubStatus1:: db
wPlayerSubStatus2:: db
wPlayerSubStatus3:: db
wPlayerSubStatus4:: db
wPlayerSubStatus5:: db

wEnemySubStatus1:: db
wEnemySubStatus2:: db
wEnemySubStatus3:: db
wEnemySubStatus4:: db
wEnemySubStatus5:: db
wEnemyDisabledMove:: db ; must follow wEnemySubStatus5 (MSim_LoadCandidate)

wPlayerRolloutCount:: db
wPlayerConfuseCount:: db
wPlayerToxicCount:: db
wPlayerDisableCount:: db
wPlayerEncoreCount:: db
wPlayerPerishCount:: db
wPlayerProtectCount:: db

wEnemyRolloutCount:: db
wEnemyConfuseCount:: db
wEnemyToxicCount:: db
wEnemyDisableCount:: db
wEnemyEncoreCount:: db
wEnemyPerishCount:: db
wEnemyProtectCount:: db

wEnemyTauntCount:: db
wPlayerTauntCount:: db
wPlayerFaintedByEnemy:: db ; set when the foe's attack KO'd the player's mon

wPlayerDamageTaken:: dw
wEnemyDamageTaken::  dw

wBattleReward:: ds 3

wBattleAnimParam:: db

wBattleScriptBuffer:: ds 40

wBattleScriptBufferAddress:: dw

wTurnEnded:: db

wIsConfusionDamage:: db

wPlayerStats::
wPlayerAttack::  dw
wPlayerDefense:: dw
wPlayerSpeed::   dw
wPlayerSpAtk::   dw
wPlayerSpDef::   dw
	ds 1

wEnemyStats::
wEnemyAttack::  dw
wEnemyDefense:: dw
wEnemySpeed::   dw
wEnemySpAtk::   dw
wEnemySpDef::   dw
	ds 1

wPlayerStatLevels::
wPlayerAtkLevel::  db
wPlayerDefLevel::  db
wPlayerSpdLevel::  db
wPlayerSAtkLevel:: db
wPlayerSDefLevel:: db
wPlayerAccLevel::  db
wPlayerEvaLevel::  db
	ds 1

wEnemyStatLevels::
wEnemyAtkLevel::  db
wEnemyDefLevel::  db
wEnemySpdLevel::  db
wEnemySAtkLevel:: db
wEnemySDefLevel:: db
wEnemyAccLevel::  db
wEnemyEvaLevel::  db

wTeamMaxLevel:: db

wBattleTurnCount:: dw ; current battle round, capped at 9999
wBattleTurnCountOver9999:: db ; display "9999+" once the count exceeds 9999
wEnemyTurnsTaken::  db
wPlayerTurnsTaken:: db
	ds 1

wPlayerSubstituteHP:: db
wEnemySubstituteHP::  db


	ds 3
wCurPlayerMove:: db
wCurEnemyMove::  db

wLinkBattleRNCount::
; how far through the prng stream
	db

wTrainerInfoPage:: db
wTrainerInfoStatsView:: db ; 0: Actual Stats, 1: EVs, 2: Stat Changes
wTrainerInfoEffectView:: db ; 0: Field, 1: Status, 2: Other
wTrainerInfoEnemyView:: db ; 0: Ability (default), 1: Details, 2: Party
wTrainerInfoShowPlayerMoves:: db ; 0: Player Info (default), 1: Moves
wTrainerInfoSeenEnemyMons:: db ; enemy party slots sent out this battle (bit = slot)
wTypeChartInBattle:: db
wCurEnemyMoveNum:: db

wEnemyHPAtTimeOfPlayerSwitch:: dw
wPayDayMoney:: ds 3 ; Pay Day's coins, picked up after a won battle

wCurrentBattleWindow:: db
; 0 - Main menu
; 1 - Selecting move
; 2 - BackPack
; 3 - Party
; 4 - Run

wEnemyTypeDisplayActive:: db
; 0 - no
; 1 - yes

wEnemyBackupAway:: db ; used when enemy is transformed
wEnemyBackupHiddenPowerType:: db ; must follow wEnemyBackupAway
wEnemyBackupUnownForm:: db ; must follow wEnemyBackupHiddenPowerType
wEnemyBackupDVs:: dw ; must follow wEnemyBackupUnownForm

wDisabledMove:: db
wWhichMonFaintedFirst:: db

; exists so you can't counter on switch
wLastPlayerCounterMove:: db
wLastEnemyCounterMove:: db

wEnemyMinimized:: db ; nonzero after Minimize: small sprite, and Stomp-style moves deal double damage

wAlreadyFailed:: db

wBattleParticipantsIncludingFainted:: db
wBattleLowHealthAlarm:: db
wPlayerMinimized:: db ; nonzero after Minimize: small sprite, and Stomp-style moves deal double damage
wPlayerScreens::
; bit
; 0 spikes
; 1
; 2 safeguard
; 3 light screen
; 4 reflect
; DeNote - Hazards - adding the following
; 5 stealth rock
; 6 toxic spikes
; 7 sticky web
	db

wEnemyScreens::
; see wPlayerScreens
	db

wPlayerSafeguardCount:: db
wPlayerMistCount:: db
wPlayerLightScreenCount:: db
wPlayerReflectCount:: db


wEnemySafeguardCount:: db
wEnemyMistCount:: db
wEnemyLightScreenCount:: db
wEnemyReflectCount:: db

	ds 1

wBattleWeather::
; 00 normal
; 01 rain
; 02 sun
; 03 sandstorm
; 04 rain stopped
; 05 sunliight faded
; 06 sandstorm subsided
	db

wWeatherCount::
; # turns remaining
	db

wLoweredStat:: db
wEffectFailed:: db
wFailedMessage:: db
wEnemyGoesFirst:: db

wPlayerIsSwitching:: db
wEnemyIsSwitching::  db

wPlayerUsedMoves::
; add a move that has been used once by the player
; added in order of use
	ds NUM_MOVES

wEnemyAISwitchScore:: db
wEnemySwitchMonParam:: db
wEnemySwitchMonIndex:: db
wEnemySwitchCandidate:: db
wEnemySwitchBestIndex:: db
wEnemySwitchBestDamage:: dw
wEnemySwitchMaxDamage:: dw
wMSimWinTurns:: db ; MSim_EvalSlot: wMSimTurns left when the run its key comes from was won (more: a quicker win)
wMSimBestTurns:: db ; AI_SimMoveChoice: the quickest win's turns left (0 in the 2nd pass)
wEnemySwitchSavedTurn:: db
; 1-on-1 matchup switching (engine/battle/ai/matchup.asm); share = /255
wMSimJustSwitched:: db ; the AI just switched this mon in: it leaves only for a winner
wMSimBestDealt:: db    ; biggest share of the player's max HP a mon takes off
wMSimDealtIndex:: db   ; that mon's party index, or $ff
wMSimActiveDealt:: db  ; the share the mon that's out takes off
wMSimActiveLeft:: db   ; the share of its HP the player keeps against it
wMSimLastDealt:: db    ; the share the last simulated switch-in takes off
; move choice by simulation (AI_SimMoveChoice)
wMSimT1Kind:: db       ; the enemy's forced first-turn move: MSIM_T1_*
wMSimT1Dmg:: dw        ; its damage (big-endian)
wMSimT1Effect:: db     ; MSIM_INF_* status, or a forced attack's draining move (0: none)
wMSimInflict:: db      ; MSIM_INF_* statuses inflicted on the player's mon
wMSimBestKey:: db      ; best winning move's key
wMSimBestMask:: db     ; the moves with that key (bit = slot)
wTempLevel:: db
wLastPlayerMon:: db
wLastPlayerMove:: db
wLastEnemyMove:: db
wBattleLastEnemyMove:: db

wExpShare:: db
wExpShareText:: db
wHalfDamage:: db
wPlayerTurnStartMon:: db ; wCurBattleMon at the start of the turn
wEnemyTurnStartMon:: db  ; wCurOTMon at the start of the turn
wAIDrainSimEnemyHP:: dw ; AI_PreferDrainMoves: simulated HP (big-endian)
wAIDrainSimPlayerHP:: dw
wAIDrainFlags:: db ; AI_PreferDrainMoves: AI_DRAIN_*_F
wBattleMonPartySlot:: db ; the party slot wBattleMon was loaded from (Regenerator)
wRegeneratorShown:: db ; bit 0/1: the player's/enemy's Regenerator already healed on screen
wHitCueFlags:: db ; HIT_CUE_*_F: Keen Eye / lens / BrightPowder / Scope Lens cues
wHitCueBaseAcc:: db ; _BattleCommand_CheckHit: the move's accuracy before stages

wTrickRoomCount:: db

wPlayerTrappingMove:: db
wEnemyTrappingMove:: db
wPlayerWrapCount:: db
wEnemyWrapCount:: db
wPlayerCharging:: db
wEnemyCharging:: db

wBattleEnded:: db

wWildMonMoves:: ds NUM_MOVES
wWildMonPP:: ds NUM_MOVES

wSomeoneIsRampaging:: db

; Safari Game battles (see SafariBattleTurn)
wSafariMonPatience:: db ; turns left before it flees
wSafariCatchBonus:: db ; added to the final catch rate (missed Balls)
wSafariMonShiny:: db ; nonzero if it is shiny

wBattleEnd::

UNION
; battle-only ability popup (ShowAbilityPopup in engine/battle/ability_popup.asm);
; only in use while that routine is on the stack
wAbilityPopupSavedTiles:: ds ABILITY_SLIDE_TILES ; screen tiles under the popup
wAbilityPopupSavedAttrs:: ds ABILITY_SLIDE_TILES ; screen attributes under the popup
wAbilityPopupNewTiles:: ds ABILITY_SLIDE_TILES ; what the popup writes there
wAbilityPopupNewAttrs:: ds ABILITY_SLIDE_TILES
wAbilityPkmn:: ds MON_NAME_LENGTH + 1 ; nickname + "'s"
wAbilityName:: ds ABILITY_POPUP_NAME_LENGTH
wAbilityPopupSide:: db ; ABILITY_POPUP_PLAYER or ABILITY_POPUP_ENEMY

NEXTU
; AI scratch (switch-in picker, 1-on-1 matchup sim, switch prediction): only
; in use while an AI routine runs, and no ability popup shows then. Nothing
; here is kept from one AI call to the next (those bytes: "AI Matchup Kept").
wAIScratch::
; FindForcedReplacementInOTParty keeps the move structs here while the
; switch-in picker scans the parties
; ShouldAIBoost keeps the move it decides for in wAIBoostMove (AI_Smart never
; runs inside the switch-in picker or the matchup sim)
wAIBoostMove::
wSwitchInSavedEnemyMove:: ds MOVE_LENGTH
wSwitchInSavedPlayerMove:: ds MOVE_LENGTH

; 1-on-1 matchup simulation (engine/battle/ai/matchup.asm); big-endian words
wMSimEnemyHP:: dw
wMSimPlayerHP:: dw
wMSimEnemyDmg:: dw      ; the enemy's best hit (lowest roll)
wMSimEnemyPrioDmg:: dw  ; its best priority hit
wMSimPlayerDmg:: dw     ; the player's best hit (highest roll)
wMSimPlayerPrioDmg:: dw ; its best priority hit
wMSimEnemyHit:: dw      ; this turn's hits
wMSimPlayerHit:: dw
wMSimFlags:: db
	ds 1 ; (wMSimMode: "AI Matchup Kept")
wMSimTurns:: db
wMSimBestIndex:: db
wMSimBestTaken:: db
wMSimMoveType:: db
wMSimSide:: db
wMSimFlags2:: db
wMSimFlags3:: db
wMSimEnemyHeal:: dw     ; HP its heal move restores (0 = none)
wMSimPlayerHeal:: dw
wMSimEnemyToxic:: db    ; bad poison counters
wMSimPlayerToxic:: db
wMSimEnemySleep:: db    ; sleep counters
wMSimPlayerSleep:: db
wMSimWeatherTurns:: db
wMSimStartHP:: ds 4     ; wMSimEnemyHP and wMSimPlayerHP before a run

; each side's best recharge-move hit (Hyper Beam; big-endian): used only when
; it pays for the turn it then loses (MSim_*PickRecharge)
wMSimEnemyHBDmg:: dw
wMSimPlayerHBDmg:: dw
wMSimRecharge:: db ; MSIM_*_RECHARGING_F / MSIM_*_RECHARGE_THIS_F / MSIM_T1_RECHARGE_F

; MSim_RunBoost: "boost N times, then fight"
wMSimBoostPtr:: dw       ; the boost's stat stage changes (MSim_BoostEffects)
wMSimBoostsPlanned:: db  ; N for the plan being played out
wMSimBoostsLeft:: db     ; boosts still to use in it
wMSimStartRecharge:: db  ; wMSimRecharge at the start (with wMSimStartHP)
wMSimBoostFirstHeal:: db ; the plan heals on the first turn, then boosts
wMSimBoostPlayerLeft:: dw ; the player's HP left after the last plan's fight (big-endian)

; each side's best Gale Wings hit (big-endian): priority on turns at full HP
wMSimEnemyGWDmg:: dw
wMSimPlayerGWDmg:: dw

; MSim_EntryEffects: the player's stat stages changed (recompute its stats)
wMSimEntryPlayerStats:: db

; the matchup sim's per-side ability flags (MSim_SetupSides)
wMSimFlags4:: db ; MSIM_*_TE_*: end-of-turn healing / Hydration / Solar Power
wMSimFlags5:: db ; Poison Heal, Speed Boost
wMSimSpeedSteps:: db ; Speed Boost stages gained so far: enemy (low nibble), player (high)

; Rocky Helmet / Rough Skin in the matchup sim (engine/battle/ai/matchup.asm)
wMSimPunish:: db    ; punishers (0-2) a contact hit runs into when each side attacks: the enemy's in the low nibble, the player's in the high
wMSimContact:: ds 8   ; the contact hits of each kind of hit (MSIM_C_*)
wMSimHitContact:: ds 3 ; of this turn's hit (MSIM_HC_*)
wMSimKnock:: db        ; Knock Off as a side's strongest move (MSIM_K_*)
wMSimChoice:: db       ; a Choice Band / Specs boosts a side's strongest move (MSIM_CH_*)
wMSimFreeEnemy:: ds 3  ; a Choice-locked side's hit without the item and lock (MSim_ComputeFreeHits)
wMSimFreePlayer:: ds 3

wMSimFlags6:: db ; the matchup sim's held items: Berry, Harvest, Unburden, Focus Sash
wMSimFlags7:: db ; more held items: Life Orb, Toxic / Flame Orb, and their status this run (MSIM_*_ORB_*)
wMSimFlags8:: db ; how an Orb's status changes a side's hits (MSIM_*_ORB_HALF_F / _BOOST_F)

wMSimDrainRates:: db ; MSIM_*_DRAIN_KISS_F: best hits' 3/4 healing rates

wMSimRecoil:: db ; MSIM_*_RECOIL_F

wMSimTrapTurns:: db ; trap damage turns left (MSIM_TRAP_*_MASK)
wMSimFieldTurns:: db ; the enemy's first-turn field effects (MSIM_FIELD_*_MASK)

wMSimPlayerBoostPtr:: dw ; the player's boost (MSim_BoostEffects entry)

wAIPredictTypes:: ds 2 ; AI_PredictSwitchIn: a player mon's types
wAIPredictMoves:: db ; AI_PredictSwitchIn: the tied attacks (bit = move slot)

wMSimHitsCached:: db ; the OT party mons with hits in wMSimHitsCache (bit = index; cleared by MSim_SaveField)
wMSimCandIndex:: db ; MSim_TryCandidate: the mon it plays out
wMSimHitsOff:: db ; nonzero: MSim_TryCandidate neither uses nor fills wMSimHitsCache (MSim_IsOnlyAnswer)
wMSimExclude:: db ; OT party mons MSim_FindBest skips (bit = index; MSim_KeepAnswer)
wMSimPStatusPlans:: db ; MSIM_PSTATUS_*: statuses the player's mon could give the enemy's (MSim_PlayerStatusFind)
wMSimPStatusThis:: db ; the one it gives on its first action in this run (0: none; MSim_SetupSides clears it)
wMSimCritNext:: db ; the player's next hit is a critical hit (MSim_BossCritCheck; MSim_SetupSides clears it)
wMSimCritRobust:: db ; MSim_EvalSlot: the win also holds against one critical hit and the player's luck items
wMSimLuckNext:: db ; MSIM_LUCK_*: luck in this run (MSim_LuckReplays; MSim_SetupSides sets it to wMSimLuckForce)
wMSimLuckForce:: db ; MSIM_LUCK_* every run starts with (MSim_LuckyWin; MSim_Begin clears it)
wMSimLuckyMask:: db ; MSim_LuckyWin: the move that wins with a lucky critical hit (bit = slot)
wMSimSlotKeys:: ds NUM_MOVES ; AI_SimMoveChoice: each winning move's key (0: not a winner; MSim_NearEqualWinners)
wMSimSlotDealt:: ds NUM_MOVES ; AI_SimMoveChoice: each losing move's share dealt (MSim_NudgeNearBest)
wMSimWeatherBefore:: db ; MSim_LoadCandidate: the weather before the candidate came in (MSim_WeatherValue)
wMSimRunTurns:: db ; MSim_EvalSlot: wMSimTurns after the winning run (MSim_AllHitChance)
wAIScratchEnd::
ENDU


SECTION UNION "Miscellaneous", WRAM0

; link patch lists
wPlayerPatchLists:: ds SERIAL_PATCH_LIST_LENGTH
wOTPatchLists:: ds SERIAL_PATCH_LIST_LENGTH


SECTION UNION "Miscellaneous", WRAM0

; This union spans 200 bytes.
UNION
; timeset temp storage
wTimeSetBuffer::
	ds 20
wInitHourBuffer:: db
	ds 9
wInitMinuteBuffer:: db
	ds 19
wTimeSetBufferEnd::

NEXTU
; hall of fame temp struct
wHallOfFameTemp:: hall_of_fame wHallOfFameTemp

NEXTU
; odd egg
wOddEgg:: party_struct wOddEgg

NEXTU
; debug mon color picker
wDebugMiddleColors::
wDebugLightColor:: ds 2
wDebugDarkColor::  ds 2
	ds 6
wDebugRedChannel::   db
wDebugGreenChannel:: db
wDebugBlueChannel::  db

NEXTU
; debug color picker
	ds 9

if DEF(_DEBUG)
NEXTU
; debug Freebies editors (engine/menus/debug_menu.asm)
wDebugGiveTable:: dw ; the rows being edited
wDebugGiveNumRows:: db
wDebugGiveCursor:: db
wDebugGiveSpecies:: dw ; big-endian 16-bit index
wDebugGiveLevel:: db
wDebugGiveItem:: db
wDebugGiveQuantity:: db
wDebugGiveMoves:: ds NUM_MOVES * 2 ; big-endian 16-bit indexes
wDebugGiveWordMin:: dw ; the word row being changed: its min and max
wDebugGiveWordMax:: dw
wDebugGiveScoreDigits:: ds 7
wDebugGiveScoreValue:: ds 3
endc

ENDU

; This union spans 280 bytes.
UNION
; pokedex
wPokedexDataStart::
wDexListingScrollOffset:: dw ; offset of the first displayed entry from the start
wDexListingCursor:: db ; Dex cursor
wDexListingEnd:: dw ; number of entries in the list
wDexListingHeight:: db ; number of entries displayed at once in the dex listing
wCurDexMode:: db ; Pokedex Mode
wDexSearchMonType1:: db ; first type to search
wDexSearchMonType2:: db ; second type to search
wDexSearchResultCount:: dw
wDexArrowCursorPosIndex:: db
wDexArrowCursorDelayCounter:: db
wDexArrowCursorBlinkCounter:: db
wDexSearchSlowpokeFrame:: db
wUnlockedUnownMode:: db
wDexCurUnownIndex:: db
wDexUnownCount:: db
wDexConvertedMonType:: db ; mon type converted from dex search mon type
wDexListingScrollOffsetBackup:: dw
wDexListingCursorBackup:: db
wBackupDexListingCursor:: db
wBackupDexListingPage:: dw
wDexCurLocation:: db
wDexListingNumber:: dw ; big-endian, for PrintNum
if DEF(_CRYSTAL11)
wPokedexStatus:: db
wPokedexDataEnd::
else
wPokedexDataEnd::
	ds 1
endc
	ds 2

NEXTU
; pokegear
wPokegearPhoneDisplayPosition::
wPokegearPagerLoadNameBuffer:: db
wPokegearPhoneCursorPosition::
wPokegearPagerCursorPosition:: db
wPokegearPhoneScrollPosition::
wPokegearPagerScrollPosition:: db
wPokegearPhoneSelectedPerson::
wPokegearPagerSelectedMon:: db
wPokegearPhoneSubmenuCursor::
wPokegearPagerSubmenuCursor:: db
wPokegearMapCursorObjectPointer:: dw
wPokegearMapCursorLandmark:: db
wPokegearMapPlayerIconLandmark:: db
wPokegearRadioChannelBank:: db
wPokegearRadioChannelAddr:: dw
wPokegearRadioMusicPlaying:: db

NEXTU
; trade
wPlayerTrademon:: trademon wPlayerTrademon
wOTTrademon::     trademon wOTTrademon
wTradeAnimAddress:: dw
wLinkPlayer1Name:: ds NAME_LENGTH
wLinkPlayer2Name:: ds NAME_LENGTH
wLinkTradeSendmonSpecies:: db
wLinkTradeGetmonSpecies::  db
wPlayerTrademonCaughtBall:: db
wOTTrademonCaughtBall::     db

NEXTU
; naming screen
wNamingScreenDestinationPointer:: dw
wNamingScreenCurNameLength:: db
wNamingScreenMaxNameLength:: db
wNamingScreenType:: db
wNamingScreenCursorObjectPointer:: dw
wNamingScreenLastCharacter:: db
wNamingScreenStringEntryCoord:: dw

NEXTU
; slot machine
wSlots::
wReel1:: slot_reel wReel1
wReel2:: slot_reel wReel2
wReel3:: slot_reel wReel3
wReel1Stopped:: ds 3
wReel2Stopped:: ds 3
wReel3Stopped:: ds 3
wSlotBias:: db
wSlotBet:: db
wFirstTwoReelsMatching:: db
wFirstTwoReelsMatchingSevens:: db
wSlotMatched:: db
wCurReelStopped:: ds 3
wPayout:: dw
wCurReelXCoord:: db
wCurReelYCoord:: db
	ds 2
wSlotBuildingMatch:: db
wSlotsDataEnd::
wSlotsWhichSpecialAnim:: db
wSlotReelIconDelay:: db
SlotMachine_LCDCallback:: ds 16
SlotMachine_VBlankCallback:: ds 15
wSlotsEnd::

NEXTU
; card flip
wDeck:: ds 4 * 6
wDeckEnd::
wCardFlipNumCardsPlayed:: db
wCardFlipFaceUpCard:: db
wDiscardPile:: ds 4 * 6
wDiscardPileEnd::

; beta poker game
wBetaPokerSGBPals:: dw
	ds 1
wBetaPokerSGBAttr:: db
wBetaPokerSGBCol:: db
wBetaPokerSGBRow:: db

NEXTU
; unused memory game
wMemoryGameCards:: ds 9 * 5
wMemoryGameCardsEnd::
wMemoryGameLastCardPicked:: db
wMemoryGameCard1:: db
wMemoryGameCard2:: db
wMemoryGameCard1Location:: db
wMemoryGameCard2Location:: db
wMemoryGameNumberTriesRemaining:: db
wMemoryGameLastMatches:: ds 5
wMemoryGameCounter:: db
wMemoryGameNumCardsMatched:: db

NEXTU
; unown puzzle
wPuzzlePieces:: ds 6 * 6

NEXTU
; quests menu (temporary buffer while QuestsMenu is open; up to 254 quests)
wQuestsMenuDataStart::
wQuestsListCount:: db
wQuestsList:: ds QUEST_MAX_LIST + 1 ; up to 254 quest IDs, $ff terminator
wQuestsClearedCount:: db
wQuestsSortMode:: db
wQuestsMenuDataEnd::

NEXTU
; Field Guide (engine/pokedex/field_guide.asm)
wGuideCounts:: ds NUM_GUIDE_METHODS ; the species of each GUIDE_* method
wGuideMethod:: db
wGuideCursor:: db
wGuideCell:: db
wGuideRectH:: db ; Guide_PushRect
wGuideRectW:: db
wGuideRectAttrs:: db
wGuideCanvasClean:: db ; Guide_ClearCanvas (the info box's canvas is wDexGridIcons)
wGuideName:: ds MON_NAME_LENGTH
wGuideSpecies:: dw ; Guide_DrawInfo: the selected species
wGuideChance:: ds 3 ; % by time of day (land) or by rod now (fishing)
wGuideNow:: db ; % now (not fishing)
wGuideTimes:: db ; MORN | DAY | NITE: when it is met
wGuideSum:: dw
wGuideCaught:: db
UNION
wGuideBuffer:: ds GRASS_WILDDATA_LENGTH ; a wild table entry
NEXTU
wGuideText:: ds 16 ; Guide_DrawInfo: a line, after the chances
wGuideLine:: ds 16 ; Guide_Text: the string drawn
NEXTU
wGuideBlocks:: ds 256 / 8 ; Guide_HasWater: the blocks looked at
ENDU
wGuideEntries:: ds NUM_GUIDE_METHODS * GUIDE_CELLS * 2 ; 16-bit species indexes

ENDU


SECTION UNION "Overworld Map", WRAM0

; overworld map blocks
wOverworldMapBlocks:: ds 1300
wOverworldMapBlocksEnd::


SECTION UNION "Overworld Map", WRAM0

	ds 1036 

SECTION UNION "Overworld Map", WRAM0

; bill's pc data

; If you change ordering of this, remember to fix LCD hblank code too.
; Note that (as of when comment was written), hblank can't always keep up
; if doing 4 pals in one go during party shifting.
wBillsPC_CurPals::
wBillsPC_CurPartyPals:: ds 2 * 2 * 2 ; 2 bytes per color, 2 colors, 2 mons
wBillsPC_CurMonPals:: ds 2 * 2 * 4 ; 2 bytes per color, 2 colors, 4 mons

; Stores palettes used for party+box.
wBillsPC_PalList::
wBillsPC_PokepicPal:: ds 2 * 2 * 1

	ds 2 * 2 * 1 ; unused BG3 for shiny+pokerus icons

wBillsPC_MonPals1:: ds 2 * 2 * 4

	ds 2 * 2 * 2 ; unused row2 BG2-3

wBillsPC_MonPals2:: ds 2 * 2 * 4
wBillsPC_PartyPals3:: ds 2 * 2 * 2
wBillsPC_MonPals3:: ds 2 * 2 * 4
wBillsPC_PartyPals4:: ds 2 * 2 * 2
wBillsPC_MonPals4:: ds 2 * 2 * 4
wBillsPC_PartyPals5:: ds 2 * 2 * 2
wBillsPC_MonPals5:: ds 2 * 2 * 4

; Species lists
wBillsPC_PartyList:: ds 6
wBillsPC_BoxList:: ds 20

wBillsPC_HeldIcon:: db
wBillsPC_QuickIcon:: db

; Unown forms follow the displayed icons during PC move animations.
wBillsPC_PartyForms:: ds PARTY_LENGTH
wBillsPC_BoxForms:: ds MONS_PER_BOX
wBillsPC_HeldForm:: db
wBillsPC_QuickForm:: db

; Cursor data
wBillsPC_CursorItem:: db ; what item is selected.
wBillsPC_CursorPos:: db ; 0-3 * 4*row, row 0 is title. Bit 7 means in party.
wBillsPC_CursorHeldBox:: db ; 0 for party, 1-16 otherwise
wBillsPC_CursorHeldSlot:: db ; 0 for nothing held, or 1-20 (1-6 if party)
wBillsPC_CursorDestBox:: db ; 0 for party, 1-16 otherwise
wBillsPC_CursorDestSlot:: db ; 0 for release, or 1-20 (1-6 if party)
wBillsPC_CursorMode:: db ; 0 for regular mode (red), 1 for swap mode (blue), 2 for item mode (green)
wBillsPC_CursorAnimFlag:: db ; manage cursor behaviour

; Quick-move sprite data
wBillsPC_QuickFrom::
wBillsPC_QuickFromBox:: db
wBillsPC_QuickFromSlot:: db
wBillsPC_QuickFromX:: db
wBillsPC_QuickFromY:: db

wBillsPC_QuickTo::
wBillsPC_QuickToBox:: db
wBillsPC_QuickToSlot:: db
wBillsPC_QuickToX:: db
wBillsPC_QuickToY:: db
wBillsPC_QuickFrames:: db

wBillsPC_ApplyThemePals:: db ; used by _CGB_BillsPC

	ds 6 ; aligns the tiles below to 16 bytes, for GDMA (asserted in bills_pc_ui.asm)

wBillsPC_Blank2bppTiles::
; Since we need GDMA for fast blank copy, reserve blank tiles here.
	ds 4 tiles
wBillsPC_ItemVWF:: ds 10 tiles

; Smooth fade in/out (engine/pc/bills_pc_fade.asm)
wBillsPC_FadeLevel:: db
wBillsPC_FadeBackup:: ds 16 palettes + (wBillsPC_PartyList - wBillsPC_PalList)


SECTION UNION "Overworld Map", WRAM0

; summary screen (engine/pokemon/summary_lcd.asm)
; Its state up to wBillsPC_ApplyThemePals stays as it is; what follows (map
; blocks, link mail, Bill's PC's UI) is kept in SRAM meanwhile.
	ds $e0 ; asserted to end at wBillsPC_Blank2bppTiles
wSummaryScreenWindowBuffer:: ds 32 * 10 ; 16-byte aligned, for HDMA
wSummaryScreenPals:: ds 8 palettes
wSummaryScreenOAM::
for n, NUM_SPRITE_OAM_STRUCTS
wSummaryScreenOAMSprite{02d:n}:: sprite_oam_struct wSummaryScreenOAMSprite{02d:n}
endr
wSummaryScreenOAMEnd::
wSummaryScreenTypes:: ds 6
wSummaryScreenStep:: db
wSummaryScreenInterrupts:: ds 2 * 16
wSummaryScreenPage:: db
wSummaryScreenMoveCount:: db
wSummaryMoveSwap:: db
wSummaryScreenStagedTiles:: db ; SUMMARY_STAGED_* flags
wSummaryScreenLCDCode:: ds SUMMARY_LCD_CODE_SIZE
wSummaryScreenEnd::


SECTION UNION "Overworld Map", WRAM0

; Hall of Fame data
wHallOfFamePokemonList:: hall_of_fame wHallOfFamePokemonList


SECTION UNION "Overworld Map", WRAM0

; debug color picker
wDebugOriginalColors:: ds 256 * 4


SECTION UNION "Overworld Map", WRAM0

; raw link data
wLinkData:: ds 1300
wLinkDataEnd::


SECTION UNION "Overworld Map", WRAM0

; link data members
wLinkPlayerName:: ds NAME_LENGTH
wLinkPartyCount:: db
wLinkPartySpecies:: ds PARTY_LENGTH
wLinkPartyEnd:: db ; older code doesn't check PartyCount

UNION
; link player data
wLinkPlayerData::
; wLinkPlayerPartyMon1 - wLinkPlayerPartyMon6
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}:: party_struct wLinkPlayerPartyMon{d:n}
endr

wLinkPlayerPartyMonOTs::
; wLinkPlayerPartyMon1OT - wLinkPlayerPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wLinkPlayerPartyMonNicknames::
; wLinkPlayerPartyMon1Nickname - wLinkPlayerPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wLinkPlayerPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr

ENDU


SECTION UNION "Overworld Map", WRAM0

	ds 1014


SECTION UNION "Overworld Map", WRAM0

; link mail data
	ds 500
wLinkPlayerMail::
wLinkPlayerMailPreamble:: ds SERIAL_MAIL_PREAMBLE_LENGTH
wLinkPlayerMailMessages:: ds (MAIL_MSG_LENGTH + 1) * PARTY_LENGTH
wLinkPlayerMailMetadata:: ds (MAIL_STRUCT_LENGTH - (MAIL_MSG_LENGTH + 1)) * PARTY_LENGTH
wLinkPlayerMailPatchSet:: ds 100 + SERIAL_PATCH_PREAMBLE_LENGTH
wLinkPlayerMailEnd::
	ds 10
wLinkOTMail::
wLinkOTMailMessages:: ds (MAIL_MSG_LENGTH + 1) * PARTY_LENGTH
wLinkOTMailMetadata:: ds (MAIL_STRUCT_LENGTH - (MAIL_MSG_LENGTH + 1)) * PARTY_LENGTH
wLinkOTMailPatchSet:: ds 100 + SERIAL_PATCH_PREAMBLE_LENGTH
wLinkOTMailPadding:: ds SERIAL_MAIL_PREAMBLE_LENGTH
wLinkOTMailEnd::
	ds 10


SECTION UNION "Overworld Map", WRAM0

; received link mail data
	ds 500
wLinkReceivedMail:: ds MAIL_STRUCT_LENGTH * PARTY_LENGTH
wLinkReceivedMailEnd:: db


SECTION UNION "Overworld Map", WRAM0

	ds 80

UNION
	ds 38

NEXTU
wNameCardData:: ds NAME_LENGTH + 2 + 2 + 1 + 8 + 12
wNameCardDataEnd::
ENDU

	ds 238

SECTION UNION "Overworld Map", WRAM0

	ds $200

	ds 3


SECTION UNION "Overworld Map", WRAM0

	ds $200

; blank credits tile buffer
wCreditsBlankFrame2bpp:: ds 4 * 4 tiles
wCreditsBlankFrame2bppEnd::


SECTION "Video", WRAM0

UNION
; bg map
wBGMapBuffer::    ds 2 * SCREEN_WIDTH
wBGMapPalBuffer:: ds 2 * SCREEN_WIDTH
wBGMapBufferPointers:: ds 20 * 2
wBGMapBufferEnd::

NEXTU
; credits
wCreditsPos:: dw
wCreditsTimer:: db

NEXTU
; Battle Tower room menu scratch
	ds $12
wcd32:: db
wcd33:: db
wcd34:: db
	ds 7
wBattleTowerRoomMenu2JumptableIndex:: db
	ds 7
wBattleTowerRoomMenuCancelCursor:: db
	ds 4
wBTTempOTSprite:: db
wcd4a:: db
wcd4b:: db
wcd4c:: db
	ds 2
wcd4f:: db
	ds $2f
wcd7f:: db
	ds $c
wcd8c:: db
wcd8d:: db
ENDU

wDefaultSGBLayout:: db

wPlayerHPPal:: db
wEnemyHPPal:: db

wHPPals:: ds PARTY_LENGTH
wCurHPPal:: db

	ds 7

wPartyHPBarIndex:: db
	ds 47 ; reserved

wAttrmap::
; 20x18 grid of bg tile attributes for 8x8 tiles
; read horizontally from the top row
;		bit 7: priority
;		bit 6: y flip
;		bit 5: x flip
;		bit 4: pal # (non-cgb)
;		bit 3: vram bank (cgb only)
;		bit 2-0: pal # (cgb only)
	ds SCREEN_WIDTH * SCREEN_HEIGHT
wAttrmapEnd::

UNION
; addresses dealing with serial comms
	ds 1
wcf42:: db
	ds 1
wcf44:: db
wcf45:: db

NEXTU
wTileAnimBuffer:: ds 1 tiles
ENDU

; link data
UNION
wOtherPlayerLinkMode:: db
wOtherPlayerLinkAction:: db
	ds 3
wPlayerLinkAction:: db
wUnusedLinkAction:: db
	ds 3
NEXTU
wLinkReceivedSyncBuffer:: ds 5
wLinkPlayerSyncBuffer:: ds 5
ENDU
wLinkTimeoutFrames:: dw
wLinkByteTimeout:: dw

wMonType:: db

wCurSpecies:: db

wNamedObjectType:: db

wCurMove:: db

wJumptableIndex::
wBattleTowerBattleEnded::
	db

UNION
; intro data
wIntroSceneFrameCounter:: db
wIntroSceneTimer:: db

NEXTU
; title data
wTitleScreenSelectedOption:: db
wTitleScreenTimer:: dw

NEXTU
; credits data
wCreditsBorderFrame:: db
wCreditsBorderMon:: db
wCreditsLYOverride:: db

NEXTU
; pokedex
wPrevDexEntryJumptableIndex:: db
if DEF(_CRYSTAL11)
wPrevDexEntryBackup:: db
else
; BUG: Crystal 1.0 reused the same byte in WRAM for
; wPokedexStatus and wPrevDexEntryBackup.
wPokedexStatus::
wPrevDexEntryBackup:: db
endc
wUnusedPokedexByte:: db

NEXTU
; pokegear
wPokegearCard:: db
wPokegearMapRegion:: db
wUnusedPokegearByte:: db

NEXTU
; pack
wPackJumptableIndex:: db
wCurPocket:: db
wPackUsedItem:: db

NEXTU
; trainer card badges
wTrainerCardBadgeFrameCounter:: db
wTrainerCardBadgeTileID:: db
wTrainerCardBadgeAttributes:: db

NEXTU
; slot machine
wSlotsDelay:: db
	ds 1
wUnusedSlotReelIconDelay:: db

NEXTU
; card flip
wCardFlipCursorY:: db
wCardFlipCursorX:: db
wCardFlipWhichCard:: db

NEXTU
; unused memory game
wMemoryGameCardChoice:: db

NEXTU
; magnet train
wMagnetTrainOffset:: db
wMagnetTrainPosition:: db
wMagnetTrainWaitCounter:: db

NEXTU
; unown puzzle data
wHoldingUnownPuzzlePiece:: db
wUnownPuzzleCursorPosition:: db
wUnownPuzzleHeldPiece:: db

NEXTU
; battle transitions
wBattleTransitionCounter:: db
wBattleTransitionSineWaveOffset::
wBattleTransitionSpinQuadrant:: db

NEXTU
; bill's pc
wUnusedBillsPCData:: ds 3

NEXTU
; debug mon color picker
wDebugColorRGBJumptableIndex:: db
wDebugColorCurColor:: db
wDebugColorCurMon:: db

NEXTU
; debug tileset color picker
	ds 3

NEXTU
; stats screen
wStatsScreenFlags:: db

NEXTU
; battle tower
wNrOfBeatenBattleTowerTrainers:: db
	ds 1
wBattleTowerRoomMenuJumptableIndex:: db

NEXTU
; miscellaneous
wFrameCounter::
wMomBankDigitCursorPosition::
wNamingScreenLetterCase::
wHallOfFameMonCounter::
wTradeDialog::
	db
wFrameCounter2::
	db
wUnusedTradeAnimPlayEvolutionMusic:: db

ENDU

wRequested2bppSize:: db
wRequested2bppSource:: dw
wRequested2bppDest:: dw

wRequested1bppSize:: db
wRequested1bppSource:: dw
wRequested1bppDest:: dw

wMenuMetadata::
wWindowStackPointer:: dw
wMenuJoypad:: db
wMenuSelection:: db
wMenuSelectionQuantity:: db
wWhichIndexSet:: db
wScrollingMenuCursorPosition:: db
wWindowStackSize:: db
	ds 8
wMenuMetadataEnd::

; menu header
wMenuHeader::
wMenuFlags:: db
wMenuBorderTopCoord:: db
wMenuBorderLeftCoord:: db
wMenuBorderBottomCoord:: db
wMenuBorderRightCoord:: db
wMenuDataPointer:: dw
wMenuCursorPosition:: db
	ds 1
wMenuDataBank:: db
	ds 6
wMenuHeaderEnd::

wMenuData::
wMenuDataFlags:: db

UNION
; Vertical Menu/DoNthMenu/SetUpMenu
wMenuDataItems:: db
wMenuDataIndicesPointer:: dw
wMenuDataDisplayFunctionPointer:: dw
wMenuDataPointerTableAddr:: dw

NEXTU
; 2D Menu
wMenuData_2DMenuDimensions:: db
wMenuData_2DMenuSpacing:: db
wMenuData_2DMenuItemStringsBank:: db
wMenuData_2DMenuItemStringsAddr:: dw
wMenuData_2DMenuFunctionBank:: db
wMenuData_2DMenuFunctionAddr:: dw

NEXTU
; Scrolling Menu
wMenuData_ScrollingMenuHeight:: db
wMenuData_ScrollingMenuWidth:: db
wMenuData_ScrollingMenuItemFormat:: db
wMenuData_ItemsPointerBank:: db
wMenuData_ItemsPointerAddr:: dw
wMenuData_ScrollingMenuFunction1:: ds 3
wMenuData_ScrollingMenuFunction2:: ds 3
wMenuData_ScrollingMenuFunction3:: ds 3
ENDU
wMenuDataEnd::

wMoreMenuData::
w2DMenuData::
w2DMenuCursorInitY:: db
w2DMenuCursorInitX:: db
w2DMenuNumRows:: db
w2DMenuNumCols:: db
w2DMenuFlags1::
; bit 7: Disable checking of wMenuJoypadFilter
; bit 6: Enable sprite animations
; bit 5: Wrap around vertically
; bit 4: Wrap around horizontally
; bit 3: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 5 is disabled and we tried to go too far down
; bit 2: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 5 is disabled and we tried to go too far up
; bit 1: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 4 is disabled and we tried to go too far left
; bit 0: Set bit 7 in w2DMenuFlags2 and exit the loop if bit 4 is disabled and we tried to go too far right
	db
w2DMenuFlags2:: db
w2DMenuCursorOffsets:: db
wMenuJoypadFilter:: db
w2DMenuDataEnd::

wMenuCursorY:: db
wMenuCursorX:: db
wCursorOffCharacter:: db
wCursorCurrentTile:: dw
	ds 3
wMoreMenuDataEnd::

wOverworldDelay:: db
wTextDelayFrames:: db
wVBlankOccurred:: db

	ds 2 ; unused (was predef state; kept so later addresses don't move)
wBattleRandomTemp:: db
	ds 2 ; unused

wUnusedLinkCommunicationByte:: db

wGameTimerPaused::
; bit 0: game timer counting
; bit 7: reserved
	db

wPalFadeMode::
; bit 0-1: which (0: everything, 1: BG, 2: OBJ)
; bit 2: perform a smooth dark flash
; bit 3: partial fade (fade b of c frames)
; bit 4: skip the last palette
	db

wJoypadDisable::
; bits 4, 6, or 7 can be used to disable joypad input
; bit 4
; bit 6: ongoing mon faint animation
; bit 7: soft reset in progress
	db

; Options Menu description page (0 or 1).
wOptionsDescriptionPage:: db

wInBattleTowerBattle::
; 0 not in BattleTower-Battle
; 1 BattleTower-Battle
; bit 1 also set: Dueling Book battle (no Tower trainer speech)
	db

wOptionsScrollOffset:: db

wFXAnimID:: dw

wPlaceBallsX:: db
wPlaceBallsY:: db

wTileAnimationTimer:: db

; palette backups?
wBGP:: db
wOBP0:: db
wOBP1:: db

wNumHits:: db

;NEXTU
wItemFinderDistance:: db
;ENDU

wOptions::
; bit 0-2: number of frames to delay when printing text
;   fast 1; mid 3; slow 5
; bit 3: ?
; bit 4: no text delay
; bit 5: stereo off/on
; bit 6: battle style shift/set
; bit 7: battle scene off/on
	db
wSaveFileExists:: db
wTextboxFrame::
; bits 0-2: textbox frame 0-7
; IDLE_SPIN_F: "Idle Spin" On: the player spins on the spot in the
;   overworld while no button is held (see IdleSpin)
; OW_TURBO_A_F: "OW Turbo A" On: the player presses A repeatedly in the
;   overworld while no button is held (see OWTurboA)
	db
wTextboxFlags::
; bit 0: 1-frame text delay
; bit 4: no text delay
; ZERO_EXP_F: "Zero" Experience Gain, paired with wOptions2 SCALED_EXP
; MAIN_MENU_BOOT_F: "Booting Options" = Main Menu, paired with
;   wOptions2 FAST_BOOT (= In Game); neither bit set = Intro
; REMATCH_NOYES_F: "Rematch Prompt" = NoOrYes; clear = the yesorno
;   command, set = nooryes (see RematchScript)
; KNOCKOUT_FLAIR_F: replay the foe's cry when it KOs the player
; DAMAGE_INFO_F
; OW_WEATHER_OFF_F: "Weather Effects" Off: no overworld weather particles,
;   palette tints or sun shimmer (the weather itself still happens)
	db

wOptions2::
; bit 0: running shoes off/on
; bit 1: minimal dialogue off/on
; bit 2: auto bicycle off/on
; bit 3: booting options, low bit (1 = In Game; see MAIN_MENU_BOOT_F)
; bit 4: hard mode off/on
; bit 5: nurse heal normal/quick
; bit 6: exp share off/on
; bit 7: experience gain normal/scaled
	db

wOptions3::
; bit 0: field actions normal/quick
; bit 1: fast battles normal/quick
; bit 2: turbo a
; bit 3: quick save
; bit 4: turbo b
; bit 5: music off/on
; bit 6: mon colours varied by DVs on/off (NO_COLOR_VARY set = off)
; bit 7: stat up/down message skip
	db

wOptions4::
; bit 0: ability banners
; bit 1: pokepics
; bit 2: intros outros
; bit 3: exp n lv up
; bit 4: effective text
; bit 5: weather text
; bit 6: field hazards
; bit 7: nicknaming
	db

wOptionsEnd::

wOptions5::
; bit 0: skip bicycle music
; bit 1: skip recoil text
; bit 2: skip surf music
; bit 3: bike turn speed
; bit 4: real time clock on/off (NO_RTC set = the game's own clock)
; bit 5: time of day tint on/off (NO_TOD_TINT set = always daytime colors)
; bit 6: battle time of day tint on/off (NO_BATTLE_TINT set = always day colors)
; bit 7: wild battles Manual/Auto (AUTO_WILD set = the AI fights them)
	db

; Time buffer, for counting the amount of time since
; an event began.
wSecondsSince:: db
wMinutesSince:: db
wHoursSince:: db
wDaysSince:: db

wUsingHMItem:: db
wPidgeotCallFlight:: db

; Dueling Book team (engine/events/custom_teams.asm); never saved
wCustomTeamSlot:: db ; slot being viewed
wCustomTeamIndex:: db ; scratch counter
wCustomTeamCount:: db ; scratch counter, then the opponent's team size
wCustomTeamPartyBackup:: ds PARTY_LENGTH * 2 ; held item, happiness of the player's party

SECTION "WRAM 1", WRAMX

wGBCOnlyDecompressBuffer:: ; a $540-byte buffer that continues past this SECTION
	ds 1 ; preserve the WRAM 1 layout

wDefaultSpawnpoint:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mon buffer
UNION
wBufferMon:: party_struct wBufferMon
wBufferMonAltSpecies:: db ; the 2nd (usually redundant) species byte, for eggs
wBufferMonNickname:: ds MON_NAME_LENGTH
wBufferMonOT:: ds NAME_LENGTH
NEXTU
wEncodedBufferMon:: savemon_struct wEncodedBufferMon
ENDU

; Points towards box + slot if using GetStorageBoxMon. Slot set to 0 if empty.
wBufferMonBox:: db
wBufferMonSlot:: db

	ds 5

wMonOrItemNameBuffer:: ds NAME_LENGTH
	ds NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; poke seer
wSeerAction:: db
wSeerNickname:: ds MON_NAME_LENGTH
wSeerCaughtLocation:: ds 17
wSeerTimeOfDay:: ds NAME_LENGTH
wSeerOT:: ds NAME_LENGTH
wSeerOTGrammar:: db
wSeerCaughtLevelString:: ds 4
wSeerCaughtLevel:: db
wSeerCaughtData:: db
wSeerCaughtGender:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mail temp storage
wTempMail:: mailmsg wTempMail


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; bug-catching contest
wBugContestResults::
	bugcontestwinner wBugContestFirstPlace
	bugcontestwinner wBugContestSecondPlace
	bugcontestwinner wBugContestThirdPlace
wBugContestWinnersEnd::
	bugcontestwinner wBugContestTemp
	ds 4
wBugContestWinnerName:: ds NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; mart items
wMartItem1BCD:: ds 3
wMartItem2BCD:: ds 3
wMartItem3BCD:: ds 3
wMartItem4BCD:: ds 3
wMartItem5BCD:: ds 3
wMartItem6BCD:: ds 3
wMartItem7BCD:: ds 3
wMartItem8BCD:: ds 3
wMartItem9BCD:: ds 3
wMartItem10BCD:: ds 3
wMartItem11BCD:: ds 3
wMartItem12BCD:: ds 3
wMartItem13BCD:: ds 3
wMartItem14BCD:: ds 3
wMartItem15BCD:: ds 3
wMartItem16BCD:: ds 3
wMartItem17BCD:: ds 3
wMartItem18BCD:: ds 3
wMartItem19BCD:: ds 3
wMartItem20BCD:: ds 3

SECTION UNION "Miscellaneous WRAM 1", WRAMX

; town map data
wTownMapPlayerIconLandmark:: db
UNION
wTownMapCursorLandmark:: db
wTownMapCursorObjectPointer:: dw
NEXTU
wTownMapCursorCoordinates:: dw
wStartFlypoint:: db
wEndFlypoint:: db
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; phone call data
wPhoneScriptBank:: db
wPhoneCaller:: dw


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; radio data
wCurRadioLine:: db
wNextRadioLine:: db
wRadioTextDelay:: db
wNumRadioLinesPrinted:: db
wOaksPKMNTalkSegmentCounter:: db
	ds 5
wRadioText:: ds 2 * SCREEN_WIDTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; movement buffer data
wMovementBufferCount:: db
wMovementBufferObject:: db
wUnusedMovementBufferBank:: db
wUnusedMovementBufferPointer:: dw
wMovementBuffer:: ds 55


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; trainer HUD data
	ds 1
wPlaceBallsDirection:: db
wTrainerHUDTiles:: ds 4


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; battle exp gain
wExperienceGained:: ds 3


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; earthquake data buffer
wEarthquakeMovementDataBuffer:: ds 5


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; switching items in pack
wSwitchItemBuffer:: ds 2 ; may store 1 or 2 bytes


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; switching pokemon in party
; may store a name, partymon, or mail
wSwitchMonBuffer::
UNION
	ds NAME_LENGTH
NEXTU
	ds PARTYMON_STRUCT_LENGTH
NEXTU
	ds MAIL_STRUCT_LENGTH
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; giving pokemon mail
wMonMailMessageBuffer:: ds MAIL_MSG_LENGTH + 1


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; bill's pc
UNION
wBoxNameBuffer:: ds BOX_NAME_LENGTH
NEXTU
	ds 1
wBillsPCTempListIndex:: db
wBillsPCTempBoxCount:: db
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; prof. oak's pc
wTempPokedexSeenCount:: dw ; big-endian
wTempPokedexCaughtCount:: dw ; big-endian


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; player's room pc
UNION
wDecoNameBuffer:: ds ITEM_NAME_LENGTH
NEXTU
wNumOwnedDecoCategories:: db
wOwnedDecoCategories:: ds 16
ENDU


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; trade
wCurTradePartyMon:: db
wCurOTTradePartyMon:: db
wBufferTrademonNickname:: ds MON_NAME_LENGTH


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; link battle record data
wLinkBattleRecordBuffer::
wLinkBattleRecordName::   ds NAME_LENGTH
wLinkBattleRecordWins::   dw
wLinkBattleRecordLosses:: dw
wLinkBattleRecordDraws::  dw


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; miscellaneous
wTempDayOfWeek::
wPrevPartyLevel::
	ds 2
wUnownPuzzleCornerTile::
wKeepSevenBiasChance::
wTempRestorePPItem::
wApricorns::
wSuicuneFrame::
	db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; debug color picker
wDebugColorIsTrainer:: db
wDebugColorIsShiny:: db
wDebugColorCurTMHM:: db


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; Move selection scratch and the gender selection menu cursor.
wd002:: db
wd003:: db
	ds $34


SECTION UNION "Miscellaneous WRAM 1", WRAMX

; Every previous SECTION UNION takes up 60 or fewer bytes,
; except the initial "mon buffer" one.
	ds 60

UNION
; trainer data
wSeenTrainerBank:: db
wSeenTrainerDistance:: db
wSeenTrainerDirection:: db
wTempTrainer::
wTempTrainerEventFlag:: dw
wTempTrainerClass:: db
wTempTrainerID:: db
wSeenTextPointer:: dw
wWinTextPointer:: dw
wGenericTempTrainerHeaderEnd::
wLossTextPointer:: dw
wScriptAfterPointer:: dw
wRunningTrainerBattleScript:: db
wTempTrainerEnd::

NEXTU
; menu items list
wMenuItemsList:: ds 16
wMenuItemsListEnd::

NEXTU
; item ball data
wItemBallData::
wItemBallItemID:: db
wItemBallQuantity:: db
wItemBallDataEnd::

NEXTU
; hidden item data
wHiddenItemData::
wHiddenItemEvent:: dw
wHiddenItemID:: db
wHiddenItemDataEnd::

NEXTU
; elevator data
wElevatorData::
wElevatorPointerBank:: db
wElevatorPointer:: dw
wElevatorOriginFloor:: db
wElevatorDataEnd::

NEXTU
; coord event data
wCurCoordEvent::
wCurCoordEventSceneID:: db
wCurCoordEventMapY:: db
wCurCoordEventMapX:: db
wCurCoordEventScriptAddr:: dw
	ds 1

NEXTU
; BG event data
wCurBGEvent::
wCurBGEventYCoord:: db
wCurBGEventXCoord:: db
wCurBGEventType:: db
wCurBGEventScriptAddr:: dw

NEXTU
; mart data
wMartType:: db
wMartPointerBank:: db
wMartPointer:: dw
wMartJumptableIndex:: db
wBargainShopFlags:: db

NEXTU
; player movement data
wCurInput::
wFacingTileID:: db
wWalkingIntoNPC:: db
wWalkingIntoLand:: db
wWalkingIntoEdgeWarp:: db
wMovementAnimation:: db
wWalkingDirection:: db
wFacingDirection:: db
wWalkingX:: db
wWalkingY:: db
wWalkingTileCollision:: db
	ds 6
wPlayerTurningDirection:: db

NEXTU
; std script buffer
wTempScriptBuffer:: db
wJumpStdScriptBuffer:: ds 3

NEXTU
; phone script data
wCheckedTime:: db
wPhoneListIndex:: db
wNumAvailableCallers:: db
wAvailableCallers:: ds CONTACT_LIST_SIZE

NEXTU
; phone caller contact
	ds 1
wCallerContact:: ds PHONE_CONTACT_SIZE

NEXTU
; backup menu data
	ds 7
wMenuCursorPositionBackup:: db
wMenuScrollPositionBackup:: db

NEXTU
; poison step data
wPoisonStepData::
wPoisonStepFlagSum:: db
wPoisonStepPartyFlags:: ds PARTY_LENGTH
wPoisonStepDataEnd::

NEXTU
; mods menu
wModsSlotCursor:: db ; the highlighted slot
wModsTargetSlot:: db ; the slot the mod list equips into
wModsListCount:: db ; the owned mods listed (a scrolling menu list: wModsList follows)
wModsList:: ds NUM_MODS + 1 ; the owned mods, -1 after them
ENDU

wStashedTextPointer:: dw

; Overworld weather state
wOverworldWeatherState::
wPreviousFieldWeather:: db
wWeatherFlags:: db
wOverworldWeatherTimer:: db
wOverworldWeatherCooldown:: db
wWeatherPalSlot:: db ; physical OBJ palette, or WEATHER_PAL_SLOT_NONE
wPalTintWeather:: db
wPrevPalTintWeather:: db
wWeatherFadeSteps:: db
wWeatherFadeFrame:: db
wOverworldWeatherStateEnd::
assert wOverworldWeatherStateEnd - wOverworldWeatherState == OVERWORLD_WEATHER_STATE_SIZE

; The outdoor weather is retained across visits to buildings on the same map.
wLastWeatherMapGroup:: db
wLastWeatherMapNumber:: db
wGroupWeather:: db
; bit 0: chain broken (cave or non-walking arrival)
; bit 1: rolling on arrival or by the ten-minute reroll
wWeatherChain:: db
wWeatherRerollSeconds:: dw ; real play seconds, independent of RTC mode

; Music player: track the last outdoor map and its default music
; so the overworld music stays the same unless changing routes/cities.
wLastMusicMapGroup:: db
wLastMusicMapNumber:: db
wMapMusicForGroup:: db

; Sunny overworld shimmer (see SunShimmerFrame in engine/overworld/weather.asm)
wSunShimmerTimer:: db ; 0-29 frame of the pulse; bit 7: skipped last frame
wSunShimmerLevel:: db ; brightness step last applied (0-5)

; Scratch state used to defer entry-set hazards for the current switch-in.
wEntryHazardSwitchTurn:: db
wEntryHazardSkipMask:: db


SECTION "More WRAM 1", WRAMX

wTMHMMoveNameBackup:: ds MOVE_NAME_LENGTH

wStringBuffer1:: ds STRING_BUFFER_LENGTH
wStringBuffer2:: ds STRING_BUFFER_LENGTH
wStringBuffer3:: ds STRING_BUFFER_LENGTH
wStringBuffer4:: ds STRING_BUFFER_LENGTH
wStringBuffer5::

wStartMenuOrder:: ds NUM_START_MENU_SLOTS
wStartMenuCarried:: db ; the STARTMENUITEM_* being moved
	ds STRING_BUFFER_LENGTH - (NUM_START_MENU_SLOTS + 1)

wBattleMenuCursorPosition:: db

wBuffer1:: db

wCurBattleMon::
; index of the player's mon currently in battle (0-5)
	db

wCurMoveNum:: db

; wBagCursors - wBagCursorsEnd is kept in the save file (sBagCursors), so
; the bag reopens on the same pocket, item and scroll position after a
; reload. Keep these contiguous.
wBagCursors::
wLastPocket:: db

wPCItemsCursor::        db
wPartyMenuCursor::      db
wItemsPocketCursor::    db
wKeyItemsPocketCursor:: db
wBallsPocketCursor::    db
wTMHMPocketCursor::     db
wFruitPocketCursor::    db
wBattlePocketCursor::   db

wPCItemsScrollPosition::        db
	ds 1
wItemsPocketScrollPosition::    db
wKeyItemsPocketScrollPosition:: db
wBallsPocketScrollPosition::    db
wTMHMPocketScrollPosition::     db
wFruitPocketScrollPosition::    db
wBattlePocketScrollPosition::   db
wBagCursorsEnd::
assert wBagCursorsEnd - wBagCursors == BAG_CURSORS_LENGTH

wSwitchMon::
wSwitchItem::
wSwappingMove::
	db

wMenuScrollPosition:: db
wMenuScrollPositionHigh:: db ; word lists only (ScrollingMenu_IsWordList)
	ds 2

wQueuedScriptBank:: db
wQueuedScriptAddr:: dw

wNumMoves:: db

wFieldMoveSucceeded::
wItemEffectSucceeded::
wBattlePlayerAction::
; 0 - use move
; 1 - use item
; 2 - switch
wSolvedUnownPuzzle::
	db

wStateFlags::
; bit 0: overworld sprite updating on/off
; bit 1: last 12 sprite OAM structs reserved
; bit 6: in text state
; bit 7: in scripted movement
	db

wBattleResult::
; WIN, LOSE, or DRAW
; bit 6: caught celebi
; bit 7: box full
	db
wUsingItemWithSelect:: db

UNION
; mart data
wCurMartCount:: db
wCurMartItems:: ds 21

NEXTU
; elevator data
wCurElevatorCount:: db
wCurElevatorFloors:: ds 15

NEXTU
; mailbox data
wCurMessageScrollPosition:: db
wCurMessageIndex:: db
wMailboxCount:: db
wMailboxItems:: ds MAILBOX_CAPACITY
ENDU

wListPointer:: dw
wUnusedNamesPointer:: dw

wItemAttributesPointer:: dw

wCurItem:: db
wCurItemQuantity::
wMartItemID::
	db

wCurPartySpecies:: db

wCurPartyMon::
; index of mon's party location (0-5)
	db

wWhichHPBar::
; 0: Enemy
; 1: Player
; 2: Party Menu
	db

wPokemonWithdrawDepositParameter::
; 0: Take from PC
; 1: Put into PC
; 2: Take from Day-Care
; 3: Put into Day-Care
	db

wItemQuantityChange:: db
wItemQuantity:: db

wTempMon:: party_struct wTempMon

wSpriteFlags:: db

wHandlePlayerStep:: db

wCurIconMonHasItemOrMail:: db

wPartyMenuActionText:: db

wItemAttributeValue:: db

wCurPartyLevel:: db

wScrollingMenuListSize:: db

wContraryInverted:: db ; the last stat change was turned around by Contrary (engine/abilities/contrary.asm)

; used when following a map warp
wNextWarp:: db
wNextMapGroup:: db
wNextMapNumber:: db
wPrevWarp:: db
wPrevMapGroup:: db
wPrevMapNumber:: db

wPlayerBGMapOffsetX:: db ; used in FollowNotExact; unit is pixels
wPlayerBGMapOffsetY:: db ; used in FollowNotExact; unit is pixels

; Player movement
wPlayerStepVectorX:: db
wPlayerStepVectorY:: db
wPlayerStepFlags:: db
wPlayerStepDirection:: db

wBGMapAnchor:: dw

UNION
wUsedSprites:: ds SPRITE_GFX_LIST_CAPACITY * 2
wUsedSpritesEnd::

NEXTU
	ds 31
wd173:: db ; related to command queue type 3
ENDU

wOverworldMapAnchor:: dw
wPlayerMetatileY:: db
wPlayerMetatileX:: db

wMapPartial::
wMapAttributesBank:: db
wMapTileset:: db
wEnvironment:: db
wMapAttributesPointer:: dw
wSign:: db
wMapPartialEnd::

wMapAttributes::
wMapBorderBlock:: db
; width/height are in blocks (2x2 walkable tiles, 4x4 graphics tiles)
wMapHeight:: db
wMapWidth:: db
wMapBlocksBank:: db
wMapBlocksPointer:: dw
wMapScriptsBank:: db
wMapScriptsPointer:: dw
wMapEventsPointer:: dw
; bit set
wMapConnections:: db
wMapAttributesEnd::

wNorthMapConnection:: map_connection_struct wNorth
wSouthMapConnection:: map_connection_struct wSouth
wWestMapConnection::  map_connection_struct wWest
wEastMapConnection::  map_connection_struct wEast

wTileset::
wTilesetBank:: db
wTilesetAddress:: dw
wTilesetBlocksBank:: db
wTilesetBlocksAddress:: dw
wTilesetCollisionBank:: db
wTilesetCollisionAddress:: dw
wTilesetAttributesBank:: db
wTilesetAttributesAddress:: dw
wTilesetAnim:: dw ; bank 3f
wTilesetEnd::
	assert wTilesetEnd - wTileset == TILESET_LENGTH

wEvolvableFlags:: flag_array PARTY_LENGTH

wForceEvolution:: db

UNION
; general-purpose HP buffers
wHPBuffer1:: dw
wHPBuffer2:: dw
wHPBuffer3:: dw

NEXTU
; HP bar animations
wCurHPAnimMaxHP::   dw
wCurHPAnimOldHP::   dw
wCurHPAnimNewHP::   dw
wCurHPAnimPal::     db
wCurHPBarPixels::   db
wNewHPBarPixels::   db
wCurHPAnimDeltaHP:: dw
wCurHPAnimLowHP::   db
wCurHPAnimHighHP::  db

NEXTU
; move AI
wEnemyAIMoveScores:: ds NUM_MOVES

NEXTU
; switch AI
wEnemyEffectivenessVsPlayerMons:: flag_array PARTY_LENGTH
wPlayerEffectivenessVsEnemyMons:: flag_array PARTY_LENGTH

NEXTU
; battle HUD
wBattleHUDTiles:: ds PARTY_LENGTH

NEXTU
; thrown ball data
wFinalCatchRate:: db
wThrownBallWobbleCount:: db

NEXTU
; evolution data
wEvolutionOldSpecies:: db
wEvolutionNewSpecies:: db
wEvolutionPicOffset::  db
wEvolutionCanceled::   db

NEXTU
; experience
wExpToNextLevel:: ds 3

NEXTU
; PP Up
wPPUpPPBuffer:: ds NUM_MOVES

NEXTU
; lucky number show
wMonIDDigitsBuffer:: ds 5

NEXTU
; mon submenu
wMonSubmenuCount:: db
wMonSubmenuItems:: ds NUM_MONMENU_ITEMS + 1

NEXTU
; field move data
wFieldMoveData::
wFieldMoveJumptableIndex:: db
wEscapeRopeOrDigType::
wSurfingPlayerState::
wFishingRodUsed:: db
wCutWhirlpoolOverworldBlockAddr:: dw
wCutWhirlpoolReplacementBlock:: db
wCutWhirlpoolAnimationType::
wOverworldMoveSpecies::
wFishingResult:: db
	ds 1
wFieldMoveDataEnd::

NEXTU
; hidden items
wCurMapScriptBank:: db
wRemainingBGEventCount:: db
wBottomRightYCoord:: db
wBottomRightXCoord:: db

NEXTU
; heal machine anim
wHealMachineAnimType::  db
wHealMachineTempOBP1::  db
wHealMachineAnimState:: db

NEXTU
; decorations
wCurDecoration::          db
wSelectedDecorationSide:: db
wSelectedDecoration::     db
wOtherDecoration::        db
wChangedDecorations::     db
wCurDecorationCategory::  db

NEXTU
; withdraw/deposit items
wPCItemQuantityChange:: db
wPCItemQuantity:: db

NEXTU
; mail
wCurMailAuthorID:: dw
wCurMailIndex:: db

NEXTU
; kurt
wKurtApricornCount:: db
wKurtApricornItems:: ds 10

NEXTU
; restart clock
wRestartClockCurDivision::   db
wRestartClockPrevDivision::  db
wRestartClockUpArrowYCoord:: db
wRestartClockDay::  db
wRestartClockHour:: db
wRestartClockMin::  db

NEXTU
; link
	ds 9
wLinkBattleRNPreamble:: ds SERIAL_RN_PREAMBLE_LENGTH
wLinkBattleRNs:: ds SERIAL_RNS_LENGTH

NEXTU
; miscellaneous bytes
wSkipMovesBeforeLevelUp::
wRegisteredPhoneNumbers::
wListMovesLineSpacing:: db
wSwitchMonTo:: db
wSwitchMonFrom:: db
	ds 5

NEXTU
; miscellaneous words
wBuySellItemPrice::
wMagikarpLength:: dw
ENDU

wTempEnemyMonSpecies::  db
wTempBattleMonSpecies:: db

UNION
wOTLinkBattleRNData:: ds SERIAL_RN_PREAMBLE_LENGTH + SERIAL_RNS_LENGTH
NEXTU
wEnemyMon:: battle_struct wEnemyMon
wEnemyMonBaseStats:: ds NUM_EXP_STATS
wEnemyMonCatchRate:: db
wEnemyMonBaseExp::   db
wEnemyMonEnd::
ENDU

wBattleMode::
; 0: overworld
; 1: wild battle
; 2: trainer battle
	db

wTempWildMonSpecies:: db

wOtherTrainerClass::
; class (Youngster, Bug Catcher, etc.) of opposing trainer
; 0 if opponent is a wild PokÃ©mon, not a trainer
	db

; BATTLETYPE_* values
wBattleType:: db

wOtherTrainerID::
; which trainer of the class that you're fighting
; (Joey, Mikey, Albert, etc.)
	db

wForcedSwitch:: db

wTrainerClass:: db

wUnownLetter:: db

wMoveSelectionMenuType:: db

; corresponds to the data/pokemon/base_stats/*.asm contents
wCurBaseData::
wBaseDexNo:: db
wBaseStats::
wBaseHP:: db
wBaseAttack:: db
wBaseDefense:: db
wBaseSpeed:: db
wBaseSpecialAttack:: db
wBaseSpecialDefense:: db
wBaseEVs::
wBaseHPAtkDefSpdEVs:: db
wBaseSpAtkSpDefEVs:: db
wBaseType::
wBaseType1:: db
wBaseType2:: db
wBaseCatchRate:: db
wBaseExp:: db
wBaseItems::
wBaseItem1:: db
wBaseItem2:: db
wBaseGender:: db
wBaseEggSteps:: db
wBasePicSize:: db
wBaseGrowthRate:: db
wBaseEggGroups:: db
wBaseTMHM:: flag_array NUM_TM_HM_TUTOR
wCurBaseDataEnd::
	assert wCurBaseDataEnd - wCurBaseData == BASE_DATA_SIZE

wCurDamage:: dw

wTilesetDataAddress:: dw

wEntryAbilitiesPending:: db ; bit 0/1: the player's/enemy's mon's entry abilities haven't gone off yet (bits 4/5: Unburden, see UNBURDEN_ITEM_*_F)

wMornEncounterRate::  db
wDayEncounterRate::   db
wNiteEncounterRate::  db
wEveEncounterRate::   db
wWaterEncounterRate:: db
wListMoves_MoveIndicesBuffer:: ds NUM_MOVES
wPutativeTMHMMove:: db
wBattleHasJustStarted:: db

wNamedObjectIndex::
wTextDecimalByte::
wTempByteValue::
wNumSetBits::
wTypeMatchup::
wCurType::
wTempSpecies::
wTempIconSpecies::
wTempTMHM::
wTempPP::
wNextBoxOrPartyIndex::
wChosenCableClubRoom::
wBreedingCompatibility::
wApplyStatLevelMultipliersToEnemy::
wUsePPUp::
	db

wFailedToFlee:: db
wNumFleeAttempts:: db
wMonTriedToEvolve:: db

wTimeOfDay:: db


SECTION "Enemy Party", WRAMX

UNION
wPokedexShowPointerAddr:: dw
wPokedexShowPointerBank:: db
	ds 5

NEXTU
wUnusedEggHatchFlag:: db

NEXTU
; Battle Factory exchange screen (its offers are in wOTPartyCount onward)
wFactoryCursor::   db ; 0-5: your rentals; 6-11: the offers
wFactoryPending::  db ; slot marked by A, waiting for its partner; -1 if none
wFactoryMoveSlot:: db ; your rental lifted by Select; -1 if none
wFactoryNewMask::  db ; bit n: your slot n holds an offer
wFactoryGaveMask:: db ; bit n: offer slot n holds one of your rentals
wFactoryMessage::  db ; FACTORYMSG_* shown in the hint line; 0 if none
wFactoryHintPage:: db ; the hint page last drawn (0 or 1)
wFactoryMiniFrame:: db ; the offers' minis' frame shown (0 or 1)
wFactoryIconsPending:: db ; nonzero: FactoryMenu_ShowTypeIcons has new icons to show
; per slot, the block of name and item tiles drawn for its Pokemon (they move
; with it, so a swap draws no text)
wFactoryBlocks::    ds 2 * PARTY_LENGTH
wFactoryVarsEnd::

NEXTU
; enemy party
wOTPartyData::
wOTPlayerName:: ds NAME_LENGTH
wOTPlayerID:: dw
	ds 8
wOTPartyCount::   db
wOTPartySpecies:: ds PARTY_LENGTH
wOTPartyEnd::     db ; older code doesn't check PartyCount
ENDU

UNION
; ot party mons
wOTPartyMons::
; wOTPartyMon1 - wOTPartyMon6
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}:: party_struct wOTPartyMon{d:n}
endr

wOTPartyMonOTs::
; wOTPartyMon1OT - wOTPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wOTPartyMonNicknames::
; wOTPartyMon1Nickname - wOTPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wOTPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr
wOTPartyDataEnd::

NEXTU
; catch tutorial dude pack
wDudeNumItems:: db
wDudeItems:: ds 2 * 4 + 1
wDudeNumFruits::

wDudeNumBattle::
wDudeNumKeyItems:: db
wDudeKeyItems:: ds 18 + 1

wDudeNumBalls:: db
wDudeBalls:: ds 2 * 4 + 1
ENDU

wOtherTrainerType:: db
wTrainerGroupBank:: db
wScaledMonEvolved:: db
wRandomTrainerNumPokemon:: db
wRandomTrainerTotalPokemon:: db
wRandomTrainerRandomNumbers:: ds 6

wBattleAction:: db

wLinkBattleSentAction:: db
wMapStatus:: db
wMapEventStatus:: db

wScriptFlags::
; bit 3: run deferred script
	db

wEnabledPlayerEvents::
; bit 0: count steps
; bit 1: coord events
; bit 2: warps and connections
; bit 4: wild encounters
; bit 5: unknown
	db

wScriptMode:: db
wScriptRunning:: db
wScriptBank:: db
wScriptPos:: dw

wScriptStackSize:: db
wScriptStack:: ds 3 * 5

wScriptDelay:: db

wDeferredScriptBank::
wScriptTextBank::
	db
wDeferredScriptAddr::
wScriptTextAddr::
	dw
wWildBattlePanic:: db
wWildEncounterCooldown:: db
wXYComparePointer:: dw

wBattleScriptFlags:: db
wPlayerRunning:: db ; nonzero: on-foot player uses the running sprite
wPlayerSpriteSetupFlags::
; bit 7: if set, cancel wPlayerAction
; bit 6: RefreshMapSprites doesn't reload player sprite
; bit 5: if set, set facing according to bits 0-1
; bit 2: female player has been transformed into male
; bits 0-1: direction facing
	db

wMapReentryScriptQueueFlag:: db
wMapReentryScriptBank:: db
wMapReentryScriptAddress:: dw

	ds 4

wTimeCyclesSinceLastCall:: db
wReceiveCallDelay_MinsRemaining:: db
wReceiveCallDelay_StartTime:: ds 3

wBugContestMinsRemaining:: db
wBugContestSecsRemaining:: db

wMapStatusEnd::

wCrystalData::
wPlayerGender::
; bit 0:
;	0 male
;	1 female
	db
wd473:: ds 1
wd474:: ds 1
wd475:: ds 1
wd476:: ds 1
wd477:: ds 1
wd478:: ds 1
wCrystalDataEnd::

wd479:: ds 2

wGameData::
wPlayerData::
wPlayerID:: dw

wPlayerName:: ds NAME_LENGTH
wMomsName::   ds NAME_LENGTH
wRivalName::  ds NAME_LENGTH
wRedsName::   ds NAME_LENGTH
wGreensName:: ds NAME_LENGTH

wSavedAtLeastOnce:: db
wSpawnAfterChampion:: db

; init time set at newgame
wStartDay::    db
wStartHour::   db
wStartMinute:: db
wStartSecond:: db

wRTC:: ds 4

wPokedexEntryType::     db
wPokedexEntryPageNum::  db
wPokedexEvoStage2::		db
wPokedexEvoStage3::     db

wDST::
; bit 7: dst
	db

wGameTime:: ; used only for BANK(wGameTime)
wGameTimeCap::     db
wGameTimeHours::   dw
wGameTimeMinutes:: db
wGameTimeSeconds:: db
wGameTimeFrames::  db

wCurDay:: db

wPokedexShinyToggle::
; bit 0: set if displaying shiny palettes
 	db

wObjectFollow_Leader:: db
wObjectFollow_Follower:: db
wCenteredObject:: db
wFollowerMovementQueueLength:: db
wFollowMovementQueue:: ds 5

wObjectStructs::
wPlayerStruct:: object_struct wPlayer ; player is object struct 0
; wObjectStruct1 - wObjectStruct12
for n, 1, NUM_OBJECT_STRUCTS
wObject{d:n}Struct:: object_struct wObject{d:n}
endr

wStoneTableAddress:: dw

wUsedObjectPals:: db
for n, 8
wLoadedObjPal{d:n}:: db 
endr
wNeededPalIndex:: db

wMapObjects::
wPlayerObject:: map_object wPlayer ; player is map object 0
; wMap1Object - wMap20Object
for n, 1, NUM_OBJECTS
wMap{d:n}Object:: map_object wMap{d:n}
endr

wObjectMasks:: ds NUM_OBJECTS

wVariableSprites:: ds $100 - SPRITE_VARS

wEnteredMapFromContinue:: db
wTimeOfDayPal:: db
wTimeOfDayPalFlags:: db
wTimeOfDayPalset:: db
wCurTimeOfDay:: db

wSecretID:: dw
wStatusFlags::
; bit 0: pokedex
; bit 1: unown dex
; bit 2: flash
; bit 3: caught pokerus
; bit 4: rocket signal
; bit 5: wild encounters on/off
; bit 6: hall of fame
; bit 7: bug contest on
	db

wStatusFlags2::
; bit 0: rockets
; bit 1: safari game (unused)
; bit 2: bug contest timer
; bit 3: unused
; bit 4: bike shop call
; bit 5: can use sweet scent
; bit 6: reached goldenrod
; bit 7: rockets in mahogany
	db

wMoney:: ds 3
wMomsMoney:: ds 3

wMomSavingMoney::
; bit 0: saving some money
; bit 1: saving half money (unused)
; bit 2: saving all money (unused)
; bit 7: active
	db

wCoins:: dw

wBadges::
wJohtoBadges:: flag_array NUM_JOHTO_BADGES
wKantoBadges:: flag_array NUM_KANTO_BADGES

wTMsHMs:: ds NUM_TMS + NUM_HMS

wNumItems:: db
wItems:: ds MAX_ITEMS * 2 + 1

wNumKeyItems:: db
wKeyItems:: ds MAX_KEY_ITEMS + 1

wNumBalls:: db
wBalls:: ds MAX_BALLS * 2 + 1

wNumFruits:: db
wFruits:: ds MAX_FRUITS * 2 + 1

wNumBattles:: db
wBattles:: ds MAX_BATTLES * 2 + 1

assert wNumPCItems - wTMsHMs == GG_BAG_LENGTH ; the bag the Grand Gauntlet stashes

wNumPCItems:: db
wPCItems:: ds MAX_PC_ITEMS * 2 + 1

wPokegearFlags::
; bit 0: map
; bit 1: radio
; bit 2: phone
; bit 3: PPS (pager) card
; bit 4: start menu warp
; bit 5: PPS Tauros Call (Headbutt)
; bit 6: PPS Roselia Call (Sweet Scent)
; bit 7: on/off
	db
wRadioTuningKnob:: db
wLastDexMode:: db
wPagerFlags:: flag_array 8 ; PPS rows 0-7 (PAGER_*_F; was the Pokedex color option)
wRegisteredItemSlot1:: db
wRegisteredItemSlot2:: db

wPlayerState:: db

wHallOfFameCount:: db
wTradeFlags:: flag_array NUM_NPC_TRADES
wEmotePal:: db
wMooMooBerries:: db
wUndergroundSwitchPositions:: db
wScytherPosition:: db
wExpShareToggle:: db
wBattleFactoryMode::
wCopyEnemyParty:: db

wFieldWeather::
; 00 normal
; 01 rain
; 02 sun
; 03 sandstorm
; 04 snow
	db

; used to skip rematches of select trainers
; like gym trainers
wNoRematch:: db

	ds 1

wRegisteredItemSlot3:: db
wRegisteredItemSlot4:: db
; Song ID saved from the Music Player that replaces every map's music
; (0 = each map's own music). Saved with the game.
wOverworldMusicOverride:: db
	ds 5

; map scene ids
wPokecenter2FSceneID::                            db
wTradeCenterSceneID::                             db
wColosseumSceneID::                               db
wVictoryRoadGateSceneID::                         db
wWillsRoomSceneID::                               db
wKogasRoomSceneID::                               db
wBrunosRoomSceneID::                              db
wKarensRoomSceneID::                              db
wLancesRoomSceneID::                              db
wHallOfFameSceneID::                              db
wRoute21SceneID::                                 db
wNewBarkTownSceneID::                             db
wElmsLabSceneID::                                 db
wPlayersHouse1FSceneID::                          db
wRoute7NationalParkGateSceneID::                  db
wRoute8SceneID::                                  db
wRoute8NationalParkGateSceneID::                  db
wAzaleaTownSceneID::                              db
wGoldenrodGymSceneID::                            db
wGoldenrodMagnetTrainStationSceneID::             db
wEcruteakTinTowerEntranceSceneID::                db
wWiseTriosRoomSceneID::                           db
wEcruteakGymSceneID::                             db
wRoute16SceneID::                                 db
wCianwoodCitySceneID::                            db
wBattleTower1FSceneID::                           db
wBattleTowerBattleRoomSceneID::                   db
wBattleTowerElevatorSceneID::                     db
wBattleTowerHallwaySceneID::                      db
wTinTower1FSceneID::                              db
wBurnedTower1FSceneID::                           db
wBurnedTowerB1FSceneID::                          db
wRuinsOfAlphOutsideSceneID::                      db
wRuinsOfAlphResearchCenterSceneID::               db
wRuinsOfAlphHoOhChamberSceneID::                  db
wRuinsOfAlphLileepChamberSceneID::                db
wRuinsOfAlphOmanyteChamberSceneID::               db
wRuinsOfAlphAerodactylChamberSceneID::            db
wRuinsOfAlphInnerChamberSceneID::                 db
wTeamRocketBaseB1FSceneID::                       db
wDragonShrineSceneID::                            db
wMountMortarSquareSceneID::                       db
wDayCareSceneID::                                 db
wRoute30SceneID::                                 db
wBattlePlazaMagnetTrainStationSceneID::           db
wOaksLab::                                        db
wRoute23::                                        db
wBattlePlaza::                                    db
wVioletGym::                                      db
wAzaleaGym::                                      db
wOlivineGym::                                     db
wCianwoodGym::                                    db
wMahoganyGym::                                    db

wSafariZoneEntranceSceneID:: db
wSafariStepsRemaining:: dw ; big-endian, during a Safari Game

	ds 139

; best battle tower points, same order as the 12 points bytes below
wBattleTowerMaxPoints:: ds 12

; nonzero while the player is on a Grand Gauntlet run
wGrandGauntletRun:: db
; Experience Gain mode from before the run, restored when it ends
wGrandGauntletPrevExpMode:: db
; Exp. Share on/off from before the run, restored when it ends
wGrandGauntletPrevExpShare:: db

wBattlePoints:: ds 3

; battle tower points
wBattleTowerNormalPoints:: db
wBattleTowerInversePoints:: db
wBattleTowerTrickRoomPoints:: db
wBattleTowerHardModeNormalPoints:: db
wBattleTowerHardModeInversePoints:: db
wBattleTowerHardModeTypelessPoints:: db

; battle tower random mode points
wBattleTowerRandomModeNormalPoints:: db
wBattleTowerRandomModeInversePoints:: db
wBattleTowerRandomModeTrickRoomPoints:: db
wBattleTowerRandomModeHardModeNormalPoints:: db
wBattleTowerRandomModeHardModeInversePoints:: db
wBattleTowerRandomModeHardModeTrickRoomPoints:: db
ASSERT wBattleTowerRandomModeHardModeTrickRoomPoints - wBattleTowerNormalPoints == 11

wChartScrollDelay:: db

wMemberCard:: db

	ds 1 ; unused

; low bytes of a mon's stats before a level-up (SaveLevelUpOldStats)
wLevelUpOldStats:: ds NUM_STATS

wEventFlags:: flag_array NUM_EVENTS

wCurBox:: db

wStartMenuOrderSaved:: ds (NUM_START_MENU_SLOTS + 1) / 2

; Shininess and DVs rolled for the pokepic of a wild mon about to be battled
; (PrerollWildPokepic); its battle uses them. 0: none.
wPokepicWildSpecies:: dw ; 16-bit index
wPokepicWildForm:: db ; SHINY_MASK or 0; must precede wPokepicWildDVs (CheckShininess)
wPokepicWildDVs:: dw
wPokepicShiny:: db

; Selected follower, 1-based party slot; 0 means none. Uses saved padding.
wSelectedFollower:: db
; Steps until talking to the follower can roll for an item; 0 = ready.
wFollowerPickupSteps:: db
wModsOwned:: ds MOD_BYTES ; per MOD_*, a bit: the player has the mod
wModSlots:: ds MAX_MOD_SLOTS ; per slot: the MOD_* equipped there + 1, or 0 (empty)
; the Dex Tracker mod's chain: the wild species KO'd (0: none) and its KOs
wDexTrackerSpecies:: dw ; 16-bit index
wDexTrackerChain:: db ; up to DEX_TRACKER_MAX_CHAIN
wLastKOWildSpecies:: dw ; 16-bit index of the last wild species KO'd (0: none), for Dex Lock
; a flag per 16-bit species index - 1 (wPokedexSeen is in "Party": bank 1 too)
wPokedexCaught:: flag_array MAX_DEX_ORDER_LENGTH
wEndPokedexCaught::
	ds 128 - (NUM_START_MENU_SLOTS + 1) / 2 - 13 - MOD_BYTES - MAX_MOD_SLOTS - (MAX_DEX_ORDER_LENGTH + 7) / 8

wCelebiEvent::
; bit 2: forest is restless
	db

	ds 1

wBikeFlags::
; bit 0: using strength
; bit 1: always on bike
; bit 2: downhill
	db
	ds 1 ; cleared along with wBikeFlags by ResetBikeFlags

wCurMapSceneScriptPointer:: dw

wCurCaller:: dw
wCurMapWarpEventCount:: db
wCurMapWarpEventsPointer:: dw
wCurMapCoordEventCount:: db
wCurMapCoordEventsPointer:: dw
wCurMapBGEventCount:: db
wCurMapBGEventsPointer:: dw
wCurMapObjectEventCount:: db
wCurMapObjectEventsPointer:: dw
wCurMapSceneScriptCount:: db
wCurMapSceneScriptsPointer:: dw
wCurMapCallbackCount:: db
wCurMapCallbacksPointer:: dw

	ds 2

; Sprite id of each decoration
wDecoBed::           db
wDecoCarpet::        db
wDecoPlant::         db
wDecoPoster::        db
wDecoConsole::       db
wDecoLeftOrnament::  db
wDecoRightOrnament:: db
wDecoBigDoll::       db

; Items bought from Mom
wWhichMomItem:: db
wWhichMomItemSet:: db
wMomItemTriggerBalance:: ds 3

wDailyResetTimer:: dw
wDailyFlags1:: ds 2 ; Has 16 right now but only uses 9
wDailyFlags2:: db
wSwarmFlags:: db
	ds 1
wTimerEventStartDay:: db

; Reward cooldowns, slot 12 (see cooldown.asm). Replaces ds 5 (unreferenced).
wCooldowns3:: ds COOLDOWN_SIZE
	ds 5 - COOLDOWN_SIZE

wSpecialPhoneCallID:: db
wBugContestStartTime:: ds 4 ; day, hour, min, sec
; Reward cooldowns, slots 7-11 (see cooldown.asm). Replaces ds 8, wdc41, wdc42 (unreferenced).
wCooldowns2:: ds COOLDOWN_TABLE2_SLOTS * COOLDOWN_SIZE
	ds 17 - COOLDOWN_TABLE2_SLOTS * COOLDOWN_SIZE
wBuenasPassword:: db
wBlueCardBalance:: db
wYanmaMapGroup:: db
wYanmaMapNumber:: db
wPlayerMonSelection:: ds 3
; Reward cooldowns (see cooldown.asm). Replaces the unreferenced wdc5f, wdc60 and
; the 19 reserved bytes after them: 21 bytes, so the layout after it is unchanged.
wCooldowns:: ds COOLDOWN_TABLE1_SLOTS * COOLDOWN_SIZE
	ds 21 - COOLDOWN_TABLE1_SLOTS * COOLDOWN_SIZE

wStepCount:: db
	ds 1
wPoisonStepCount:: db
	ds 1
wHappinessStepCount:: db
	ds 1

wPhoneList:: ds CONTACT_LIST_SIZE + 1

wSafariBallsRemaining:: ; the Safari Game shares the Bug-Catching Contest's count
wParkBallsRemaining:: db

wRepelType:: db

wRepelEffect:: db ; If a Repel is in use, it contains the nr of steps it's still active
wBikeStep:: dw
wKurtApricornQuantity:: db

wPlayerDataEnd::

wCurMapData::

wVisitedSpawns:: flag_array NUM_SPAWNS

wDigWarpNumber:: db
wDigMapGroup::   db
wDigMapNumber::  db

; used on maps like second floor pokÃ©center, which are reused, so we know which
; map to return to
wBackupWarpNumber:: db
wBackupMapGroup::   db
wBackupMapNumber::  db

	ds 3

wLastSpawnMapGroup:: db
wLastSpawnMapNumber:: db

wWarpNumber:: db
wMapGroup:: db
wMapNumber:: db
wYCoord:: db
wXCoord:: db
wScreenSave:: ds SCREEN_META_WIDTH * SCREEN_META_HEIGHT

wCurMapDataEnd::


SECTION "Party", WRAMX

wPokemonData::

wPartyCount::   db
wPartySpecies:: ds PARTY_LENGTH
wPartyEnd::     db ; older code doesn't check wPartyCount

wPartyMons::
; wPartyMon1 - wPartyMon6
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}:: party_struct wPartyMon{d:n}
endr

wPartyMonOTs::
; wPartyMon1OT - wPartyMon6OT
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}OT:: ds NAME_LENGTH
endr

wPartyMonNicknames::
; wPartyMon1Nickname - wPartyMon6Nickname
for n, 1, PARTY_LENGTH + 1
wPartyMon{d:n}Nickname:: ds MON_NAME_LENGTH
endr
wPartyMonNicknamesEnd::

; In the saved and Battle Factory copies of the party: the high bits of each
; mon's species and move indexes (see PackPartyImage). Valid only in a copy
; and right after one is loaded.
wPartyMonIndexHigh:: ds PARTY_LENGTH
wPartyMonIndexHighEnd::
; Likewise for wBreedMon1 and wBreedMon2 in the saved copy.
wBreedMonIndexHigh:: ds 2
; Likewise for wEggMon and wContestMon, and the species' high bits
; (MON_INDEX_SPECIES_MASK) of wBugContestSecondPartySpecies and each roamer.
wEggMonIndexHigh:: db
wContestMonIndexHigh:: db
wBugContestSecondSpeciesHigh:: db
wRoamMonSpeciesHigh:: ds 3 ; wRoamMon1-3

	ds 19 - 2 - 3 - 3

; a flag per 16-bit species index - 1 (wPokedexCaught is in wPlayerData)
wPokedexSeen:: flag_array MAX_DEX_ORDER_LENGTH
wEndPokedexSeen::

wUnownDex:: ds NUM_UNOWN
wUnlockedUnowns:: db
wFirstUnownSeen:: db

wDayCareMan::
; bit 7: active
; bit 6: egg ready
; bit 5: monsters are compatible
; bit 0: monster 1 in day-care
	db

wBreedMon1Nickname:: ds MON_NAME_LENGTH
wBreedMon1OT:: ds NAME_LENGTH
wBreedMon1:: box_struct wBreedMon1

wDayCareLady::
; bit 7: active
; bit 0: monster 2 in day-care
	db

wStepsToEgg::
	db
wBreedMotherOrNonDitto::
;  z: yes
; nz: no
	db

wBreedMon2Nickname:: ds MON_NAME_LENGTH
wBreedMon2OT:: ds NAME_LENGTH
wBreedMon2:: box_struct wBreedMon2

wEggMonNickname:: ds MON_NAME_LENGTH
wEggMonOT:: ds NAME_LENGTH
wEggMon:: box_struct wEggMon

wBugContestSecondPartySpecies:: db
wContestMon:: party_struct wContestMon

wSwarmMapGroup:: db
wSwarmMapNumber:: db
wFishingSwarmFlag:: db

wRoamMon1:: roam_struct wRoamMon1
wRoamMon2:: roam_struct wRoamMon2
wRoamMon3:: roam_struct wRoamMon3

wRoamMons_CurMapNumber:: db
wRoamMons_CurMapGroup:: db
wRoamMons_LastMapNumber:: db
wRoamMons_LastMapGroup:: db

wBestMagikarpLengthFeet:: db
wBestMagikarpLengthInches:: db
wMagikarpRecordHoldersName:: ds NAME_LENGTH

wPokemonDataEnd::
wGameDataEnd::


SECTION "Pic Animations", WRAMX

wTempTilemap::
; 20x18 grid of 8x8 tiles
	ds SCREEN_WIDTH * SCREEN_HEIGHT

; PokeAnim data
wPokeAnimStruct::
wPokeAnimSceneIndex:: db
wPokeAnimPointer:: dw
wPokeAnimSpecies:: db
wPokeAnimUnownLetter:: db
wPokeAnimSpeciesOrUnown:: db
wPokeAnimGraphicStartTile:: db
wPokeAnimCoord:: dw
wPokeAnimFrontpicHeight:: db
wPokeAnimIdleFlag:: db
wPokeAnimSpeed:: db
wPokeAnimPointerBank:: db
wPokeAnimPointerAddr:: dw
wPokeAnimFramesBank:: db
wPokeAnimFramesAddr:: dw
wPokeAnimBitmaskBank:: db
wPokeAnimBitmaskAddr:: dw
wPokeAnimFrame:: db
wPokeAnimJumptableIndex:: db
wPokeAnimRepeatTimer:: db
wPokeAnimCurBitmask:: db
wPokeAnimWaitCounter:: db
wPokeAnimCommand:: db
wPokeAnimParameter:: db
	ds 1
wPokeAnimBitmaskCurCol:: db
wPokeAnimBitmaskCurRow:: db
wPokeAnimBitmaskCurBit:: db
wPokeAnimBitmaskBuffer:: ds 7
	ds 2
wPokeAnimStructEnd::
wPokeAnimLoopStop:: db


SECTION "Battle Tower RAM", WRAMX

	ds 1
w3_d001:: ds 1
w3_d002:: ds 16
w3_d012:: ds $6e
w3_d080:: ds 1
w3_d081:: ds $f
w3_d090:: ds $70

w3_d100::
wBT_OTTrainer:: battle_tower_struct wBT_OT
	ds $20
wBT_TrainerTextIndex:: db
	ds 1
w3_d202:: battle_tower_struct w3_d202
w3_d202End::
; The Pokedex listing's order (engine/pokedex/pokedex.asm): 16-bit species
; indexes, 0 past the end. Nothing in the Battle Tower or Factory uses these
; bytes (the asserts below), so the Pokedex can open in the middle of either.
wPokedexOrder:: ds 2 * MAX_DEX_ORDER_LENGTH
wPokedexOrderEnd::
	ds 5 * (w3_d202End - w3_d202) - 2 * MAX_DEX_ORDER_LENGTH
	assert NUM_POKEMON <= MAX_DEX_ORDER_LENGTH
	assert wBT_OTTrainer + BATTLE_TOWER_STRUCT_LENGTH <= wPokedexOrder
	assert wBT_OTMon1 + PARTY_LENGTH * NICKNAMED_MON_STRUCT_LENGTH <= wPokedexOrder

UNION
w3_d742:: battle_tower_struct w3_d742

NEXTU
	ds $be
w3_d800:: ds BG_MAP_WIDTH * SCREEN_HEIGHT

NEXTU
	ds $be
wBTChoiceOfLvlGroup:: db
	ds $1
w3_d802:: ds 12
w3_d80e:: db
	ds $1
w3_d810::
	ds $59
w3_d869:: ds $17
w3_d880:: ds 1
w3_d881:: ds 8
w3_d889:: ds 1
w3_d88a:: ds 4
w3_d88e:: ds 1
w3_d88f:: ds 4
w3_d893:: ds 1
w3_d894:: ds 1
w3_d895:: ds 11
w3_d8a0:: ds 1
w3_d8a1:: ds 1
w3_d8a2:: ds 1
w3_d8a3:: ds 1
ENDU

	ds $1c0

w3_dc00:: ds SCREEN_WIDTH * SCREEN_HEIGHT
UNION
w3_dd68:: ds SCREEN_WIDTH * SCREEN_HEIGHT

	ds $11c

w3_dfec:: ds $10
w3_dffc:: ds 4
NEXTU
	ds $98
w3_de00:: ds $200
ENDU


SECTION "Metatiles", WRAMX

; The current tileset's full metatile table, decompressed by the
; DecompressMetatiles mapsetup command; _LoadOverworldTilemap draws the
; screen directly from it.
wDecompressedMetatiles:: ds 256 * 16

SECTION "Sound Engine Backup", WRAMX[$d800], BANK [5]

; SaveMusic/RestoreMusic copy wMusicPlaying .. wMapMusic here (the music
; playing before a battle, resumed after it). Reserved, so the linker keeps
; other bank 5 data out of it (see the assert in home/restore_music.asm).
wSoundEngineBackup:: ds $1c0
wSoundEngineBackupEnd::

SECTION "Battle Evolution Backup", WRAMX, BANK[2], ALIGN[4]

UNION
; Evolution and move learning both reuse wTempTilemap. Keep the battle's
; screen and current music separately; wSoundEngineBackup holds map music.
wBattleEvolutionTilemap:: ds SCREEN_WIDTH * SCREEN_HEIGHT
wBattleEvolutionMusic:: ds wMapMusic - wMusicPlaying
NEXTU
; The move list as prepared before the AI thinks (engine/battle/thinking_list.asm),
; used only while the battle menu is open. The AI never uses this bank.
wMoveListIconTiles:: ds NUM_MOVES * 6 tiles ; category, type (16-byte aligned for GDMA)
wMoveListWeatherTiles:: ds 4 tiles
wMoveListIconPals:: ds NUM_MOVES palettes
wMoveListInfo:: ds NUM_MOVES * MOVE_LIST_INFO_SIZE ; the inside of each info box
wMoveListNames:: ds NUM_MOVES * MOVE_LIST_NAME_WIDTH
wMoveListIcons:: ds NUM_MOVES ; MOVE_LIST_ICONS_F, MOVE_LIST_CONTACT_F (0: "Disabled!")
wMoveListWeatherPal:: db ; the weather sprites' palette ($ff: no sprites)
wMoveListTint:: db ; not 0: the info box needs its own attributes
wMoveListCount:: db
wMoveListCursor:: db ; from 0
wMoveListSaved:: ds MOVE_LIST_SAVED_SIZE ; what preparing the list overwrites
ENDU


SECTION "Attributes", WRAMX

; The current tileset's metatile attribute table (up to 137 blocks),
; decompressed by the DecompressMetatiles mapsetup command.
; Placed at $d200 in bank 2 by layout.link, after "Pic Animations".
; Johto and Johto Modern each have 137 blocks. Reserving only 128 let
; their final nine blocks overwrite the move-icon state and tile backups.
wDecompressedAttributes:: ds 137 * 16
wDecompressedAttributesEnd::


SECTION "GBC Video", WRAMX, ALIGN[8]

; eight 4-color palettes each
wGBCPalettes:: ; used only for BANK(wGBCPalettes)
wBGPals1:: ds 8 palettes
wOBPals1:: ds 8 palettes
wBGPals2:: ds 8 palettes
wOBPals2:: ds 8 palettes

	align 8
wLYOverrides:: ds SCREEN_HEIGHT_PX
wLYOverridesEnd::

	ds 1

wMagnetTrain:: ; used only for BANK(wMagnetTrain)
wMagnetTrainDirection:: db
wMagnetTrainInitPosition:: db
wMagnetTrainHoldPosition:: db
wMagnetTrainFinalPosition:: db
wMagnetTrainPlayerSpriteInitX:: db

wPalFadeDelayFrames:: db
wPalFadeDelay:: db

	ds 104

	align 8
UNION
wLYOverridesBackup:: ds SCREEN_HEIGHT_PX
NEXTU
; Prism VS intro uses LCDGeneric directly, leaving the backup table free.
wBattleVSPortraitScroll:: db
wBattleVSNameScroll:: db
wBattleVSShakeTimer:: db
wBattleVSScrollTimer:: db
ENDU
wLYOverridesBackupEnd::


SECTION "Used Storage", WRAMX, BANK[5]

; wPokeDB1UsedEntries - wPokeDB{NUM_POKEDB_BANKS}UsedEntries, one per PokeDB bank
wPokeDBUsedEntries::
for n, 1, NUM_POKEDB_BANKS + 1
wPokeDB{d:n}UsedEntries:: flag_array MONDB_ENTRIES
endr
wPokeDBUsedEntriesEnd::


SECTION "Battle Animations", WRAMX

wBattleAnimTileDict::
; wBattleAnimTileDict pairs keys with values
; keys: BATTLE_ANIM_GFX_* indexes (taken from anim_*gfx arguments)
; values: vTiles0 offsets
	ds NUM_BATTLEANIMTILEDICT_ENTRIES * 2

wActiveAnimObjects::
; wAnimObject1 - wAnimObject10
for n, 1, NUM_BATTLE_ANIM_STRUCTS + 1
wAnimObject{d:n}:: battle_anim_struct wAnimObject{d:n}
endr

wActiveBGEffects::
; wBGEffect1 - wBGEffect5
for n, 1, NUM_BG_EFFECTS + 1
wBGEffect{d:n}:: battle_bg_effect wBGEffect{d:n}
endr

wLastAnimObjectIndex:: db

wBattleAnimFlags:: db
wBattleAnimAddress:: dw
wBattleAnimDelay:: db
wBattleAnimParent:: dw
wBattleAnimLoops:: db
wBattleAnimVar:: db
wBattleAnimByte:: db
wBattleAnimOAMPointerLo:: db

UNION
wBattleObjectTempID:: db
wBattleObjectTempXCoord:: db
wBattleObjectTempYCoord:: db
wBattleObjectTempParam:: db

NEXTU
wBattleBGEffectTempID:: db
wBattleBGEffectTempJumptableIndex:: db
wBattleBGEffectTempTurn:: db
wBattleBGEffectTempParam:: db

NEXTU
wBattleAnimTempOAMFlags:: db
wBattleAnimTempFixY:: db
wBattleAnimTempTileID:: db
wBattleAnimTempXCoord:: db
wBattleAnimTempYCoord:: db
wBattleAnimTempXOffset:: db
wBattleAnimTempYOffset:: db
wBattleAnimTempFrameOAMFlags:: db
wBattleAnimTempPalette:: db

NEXTU
wBattleAnimGFXTempTileID::
wBattleAnimGFXTempPicHeight:: db

NEXTU
wBattleSineWaveTempProgress:: db
wBattleSineWaveTempOffset:: db
wBattleSineWaveTempAmplitude:: db
wBattleSineWaveTempTimer:: db

NEXTU
wBattlePicResizeTempBaseTileID:: db
wBattlePicResizeTempPointer:: dw
ENDU

UNION
	ds 50
wBattleAnimEnd::

NEXTU
wSurfWaveBGEffect:: ds $40
wSurfWaveBGEffectEnd::
ENDU


SECTION "Weather Fade Start Palettes", WRAMX

; Palettes at the start of a map connection
wWeatherFadeStartPalettes::
wWeatherFadeStartBGPals:: ds 8 palettes
wWeatherFadeStartOBPals:: ds 8 palettes
wWeatherFadeStartPalettesEnd::
assert wWeatherFadeStartOBPals - wWeatherFadeStartBGPals == 8 palettes
assert wWeatherFadeStartPalettesEnd - wWeatherFadeStartOBPals == 8 palettes
assert wWeatherFadeStartPalettesEnd - wWeatherFadeStartPalettes == WEATHER_FADE_BUFFER_SIZE


SECTION "Scratch RAM", WRAMX

UNION
wScratchTilemap:: ds BG_MAP_WIDTH * BG_MAP_HEIGHT
wScratchAttrmap:: ds BG_MAP_WIDTH * BG_MAP_HEIGHT

NEXTU
wDecompressScratch:: ds $100 tiles

NEXTU
; battle ability popup (engine/battle/ability_popup.asm), past the HDMA
; staging area at the start of wScratchTilemap; 16-byte aligned for GDMA
	ds BG_MAP_WIDTH * BG_MAP_HEIGHT * 2
wAbilityTiles:: ds ABILITY_SLIDE_TILES tiles
wAbilityTilesBackup:: ds ABILITY_SLIDE_TILES tiles
NEXTU
; grid Pokedex icon staging (engine/pokedex/pokedex_grid.asm), past the HDMA
; staging area; 16-byte aligned for GDMA
	ds BG_MAP_WIDTH * BG_MAP_HEIGHT * 2
wDexGridIcons:: ds 15 * 4 tiles
wDexGridLCDPalsNext:: ds DEXGRID_LCD_CELLS * 2 * PAL_COLOR_SIZE ; (staged for wDexGridLCDPals)
NEXTU
; the AI's ability flags (engine/battle/ai/ability_flags.asm), kept for one
; decision only (AbilityCacheOn clears them): past the HDMA staging area and
; the ability popup's tiles, which the battle menu leaves alone
	ds $b00
wAbilityFlags:: ds AFLAG_PAGES * $100 ; [page][species ID]
NEXTU
; unidentified uses
w6_d000:: ds $1000
ENDU
	assert LOW(wAbilityFlags) == 0
	assert wAbilityFlags >= wAbilityTilesBackup + ABILITY_SLIDE_TILES tiles


SECTION "16-bit WRAM tables", WRAMX
; placed at $d000 by layout.link; each table fills exactly $100 (see constants/16_bit_translation_constants.asm)
	wram_conversion_table wPokemonIndexTable, MON_TABLE
	wram_conversion_table wMoveIndexTable, MOVE_TABLE
; garbage-collection scratch; CSE keeps it in WRAM0, which is full here
wConversionTableBitmap:: ds $10
wConversionTableBitmapEnd::
; a bit per species index below MON_TABLE_PRESENCE_LIMIT, set while it is in the table
wPokemonIndexTablePresence:: ds MON_TABLE_PRESENCE_LIMIT / 8
wPokemonIndexTablePresenceEnd::
	assert HIGH(wPokemonIndexTablePresence) == HIGH(wPokemonIndexTablePresenceEnd - 1)

ENDSECTION


SECTION "Stack RAM", WRAMX

; shrunk by $250 for the 16-bit tables above; the harness (tests/emulator)
; fails any test whose menus push the window stack below wWindowStack
wWindowStack:: ds $1000 - $250 - 1
wWindowStackBottom:: ds 1

ENDSECTION


SECTION "Mon Palette Overrides", WRAMX[$d462], BANK[5]

; Persistent per-species palette overrides
; wMonPalOverrideEntries must live in the same WRAM
; bank as wBGPals1 (bank 5) because the palette loaders select that bank
; before dereferencing the pointers returned by _GetMonPalettePointer.
wMonPalOverrideCount:: db
; Each entry: index and flags, normal palette (4 bytes), shiny palette (4 bytes)
; (see MON_PAL_OVERRIDE_SIZE). Found by scanning (FindMonPalOverride).
wMonPalOverrideEntries:: ds MAX_MON_PAL_OVERRIDES * MON_PAL_OVERRIDE_SIZE


SECTION "Mon Palette Buffer", WRAMX, BANK[5]

; The light and dark colours GetMonNormalOrShinyPalettePointer returns,
; varied by the mon's DVs. In the palette overrides' bank, for the same reason.
wMonPalBuffer:: ds 2 * PAL_COLOR_SIZE


SECTION "GG Bag Stash", WRAMX, BANK[2]

; Grand Gauntlet dungeon bag: while a run is on, the player's own bag
; waits here and the bag in wTMsHMs.. is the run's own (it starts empty).
; Saved with the game as sGGBagStash / sBackupGGBagStash.
wGGBagStash::
wGGBagStashCheck:: db ; SAVE_CHECK_VALUE_1 while the player's own bag is stashed
wGGBagStashBag:: ds GG_BAG_LENGTH ; copy of wTMsHMs .. wNumPCItems
wGGBagStashLastPocket:: db
wGGBagStashPocketCursors:: ds NUM_POCKETS ; wItemsPocketCursor ..
wGGBagStashScrollPositions:: ds NUM_POCKETS ; wItemsPocketScrollPosition ..
wGGBagStashEnd::
assert wGGBagStashEnd - wGGBagStash == GG_BAG_STASH_LENGTH


SECTION "Battle Anim Custom Pals", WRAMX, BANK[5]

; Own section: "Battle Animations" is full, and this must not alias the
; Surf wave data that shares wBattleAnimEnd's union.
; Same WRAM bank as wBattleAnimTileDict and wBGPals1.
wBattleAnimCustomPals:: ds 2 ; bit per palette slot changed by the current animation script


SECTION "Sun Shimmer Water", WRAMX, BANK[5]

; Sunny overworld shimmer: shimmered copies of the water palette's colors
; 0-2 for AnimateWaterPalette (same WRAM bank as wBGPals1).
wSunShimmerWaterActive:: db ; nonzero: AnimateWaterPalette reads wSunShimmerWaterColors
wSunShimmerWaterColors:: ds 3 * PAL_COLOR_SIZE
wWaterPalColor:: db ; water palette color AnimateWaterPalette last showed (0-2), -1 = none

SECTION "Pokedex Grid LCD", WRAMX, BANK[2]

; LCDDexGrid (home/lcd.asm): the next palette to set
wDexGridLCDLine:: db ; on this line's HBlank (or up to DEXGRID_LCD_SLACK later)
wDexGridLCDOBPI:: db ; rOBPI: its color 1, auto-increment
wDexGridLCDPtr:: dw ; its colors 1-2 in wDexGridLCDPals
; colors 1-2 of each cell's mini palette
wDexGridLCDPals:: ds DEXGRID_LCD_CELLS * 2 * PAL_COLOR_SIZE


SECTION "AI Ability Flags Switch", WRAM0

; nonzero while the AI decides: IsInSpeciesList answers the lists with an
; AFLAG_* marker from wAbilityFlags (engine/battle/ai/ability_flags.asm)
wAbilityCacheOn:: db


SECTION "Pokedex Grid WRAM0", WRAM0

wDexGridToEntry:: db ; set by the grid when it opens the dex entry screen


SECTION "Battle Anim Banks", WRAM0

; the bank of the battle animation script being run, and of the one that
; anim_call returns to (scripts can be in several banks)
wBattleAnimBank:: db
wBattleAnimParentBank:: db


SECTION "AI Matchup Kept", WRAM0

; kept between AI calls (not in wAIScratch)
wAIBatonPass:: db ; nonzero while the enemy Baton Passes: its switch-ins keep the stat stages and substatus (MSim_LoadCandidate)
wMSimMode:: db ; MSIM_MODE_*: set by the caller of the switch-in picker / sim
; AI_SimMoveChoice found a move that wins against this player species (0:
; none): AI_MatchupSwitch then keeps the mon in to use it
wMSimMoveWinsVs:: db
; the player's boosts planned (high nibble; 0 between runs) / left in this run (low)
wMSimPlayerBoostTurns:: db
; AI_MatchupSwitch counted on a slower U-turn / Volt Switch: AI_PivotInsteadOfSwitch uses it (0 between calls)
wAISlowPivot:: db
; AI_SimMoveChoice kept the active mon's hits for AI_MatchupSwitch this turn (cleared after AI_PlanSwitch)
wMSimActiveCached:: db

; (WRAM0 is full: WRAMX bank 1, mapped while the AI thinks)
SECTION "AI Sim Gamble", WRAMX, BANK[1]

; AI_SimMoveChoice: the losing moves that win when they hit (bit = slot; bit 7:
; MSim_EvalSlot's last one did; MSim_TieNearBest)
wMSimSlotGamble:: db

; (a section of its own: WRAM0 is nearly full, so it fits in a gap)
SECTION "Battle Tint", WRAM0

; BATTLE_TINT_*: the base colour of this battle's palettes; weather tints
; override it (WriteBattleColor0). Set in FindFirstAliveMonAndStartBattle,
; cleared in CleanUpBattleRAM.
wBattleTint:: db
; the BattleTintColors entry the palettes were last loaded with (RefreshBattleTint)
wBattleTintApplied:: db
; set while the move info box has the textbox palette (SetBattleMoveBoxPal)
wBattleMoveBoxPal:: db

; (a section of its own: WRAM0 is nearly full, so it fits in a gap)
SECTION "Magic Bounce", WRAM0

; the Magic Bounce mon's own move while it uses a bounced one
wMagicBounceSavedMove:: db

; (a section of its own: WRAM0 is nearly full, so it fits in a gap)
SECTION "Contact Recoil", WRAM0

; a hit landed on the target's HP and may trigger contact recoil (engine/battle/contact_recoil.asm)
wContactHitPending:: db

; (a section of its own: WRAM0 is nearly full, so it fits in a gap)

SECTION "Battle Menu Thinking", WRAM0

; BATTLE_MENU_THINK: the AI hasn't thought yet this turn; BATTLE_MENU_THINKING:
; it's thinking behind the open menu, and VBlank moves the cursor (BattleMenu)
wBattleMenuThinking:: db
; the button pressed in the menu meanwhile (0: none), for when it's done
wBattleMenuPress:: db
; the move list Fight can open meanwhile (MOVE_LIST_*_F)
wBattleMenuList:: db

; (a section of its own: WRAM0 is nearly full, so it fits in a gap)
SECTION "AI Teleport Plan", WRAM0

wAITeleportPlan:: db ; AI_TELEPORT_PLAN_*: this turn's switch decision

SECTION "AI Own Cost", WRAM0

wMSimEnemyOwnCost:: dw ; HP the enemy's mon paid itself in a run: Life Orb, recoil (MSim_SubtractCost)
wMSimPlayerOwnCost:: dw ; the same for the player's mon

SECTION "AI Switch Count", WRAM0

wAISwitchCount:: db ; voluntary switches the enemy made this battle (AI_Switch)

SECTION "AI Switch Loop", WRAM0

; the enemy's last voluntary switch (AI_Switch): no switching straight back
wAISwitchedFrom:: db ; party index of the mon it switched out ($ff: none)
wAISwitchedTo:: db ; party index of the mon it sent in
wAISwitchedVs:: db ; the player's mon (species) it switched against

SECTION "AI Player Switches", WRAM0

wAIPlayerSwitchCount:: db ; voluntary switches the player made this battle (from the battle menu), at most 255
; the player's habits (AI_UpdatePlayerHabits; DoBattle clears them)
wAIPlayerHabits::
wAILastWinsVs:: db ; last turn: the player's mon that lost the 1-on-1 (wMSimMoveWinsVs), or 0
wAILastSwitchCount:: db ; last turn's wAIPlayerSwitchCount
wAIBadSwitched:: db ; times the player switched out of a 1-on-1 its mon lost
wAIBadStayed:: db ; times it stayed in one
wAIPlayerHabitsEnd::

SECTION "AI Player Protects", WRAM0

wAIProtectMon:: db ; the player's mon (species) wAIProtectHist is for (DoBattle clears)
wAIProtectHist:: db ; bit n: it protected itself n + 1 turns ago (AI_NotePlayerProtect)

SECTION "AI Player Seen Mons", WRAM0

wAIPlayerSeenMons:: db ; the player's party slots sent out this battle (bit = slot): the AI only predicts switches to these

SECTION "AI Matchup Save", WRAMX, BANK[5]

; the active enemy mon's battle data while the matchup simulation borrows it
wMSimSavedStruct:: ds 35 ; wEnemyMonSpecies .. wEnemyMonStructEnd (MSIM_SAVED_STRUCT_LENGTH)
wMSimSavedStats:: ds NUM_BATTLE_STATS * 2
wMSimSavedLevels:: ds 7
wMSimSavedSubStatus:: ds 6 ; and wEnemyDisabledMove
wMSimSavedBoostLevels:: ds 7 ; MSim_RunBoost: wEnemyAtkLevel .. wEnemyEvaLevel before setting up


SECTION "AI Matchup Save 3", WRAMX, BANK[5]

; MSim_RunBoost: the damages before setting up (wMSimEnemyDmg ..
; wMSimPlayerPrioDmg, wMSimFlags, wMSimDrainRates, Gale Wings, recharge hits)
wMSimSavedBoostDmg:: ds 8 + 1 + 1 + 4 + 4


SECTION "AI Matchup Checkpoint", WRAMX, BANK[5]

; MSim_BoostCheckpoint: the run after a set-up plan's last boost
wMSimSavedCheckpoint::
	ds 45 ; wMSimEnemyHP .. wMSimBoostPtr
	ds 35 ; wMSimEnemyGWDmg .. wMSimFieldTurns
	ds 4 ; wMSimPStatusThis .. wMSimLuckNext
	ds 1 ; wMSimPlayerBoostTurns
	ds 4 ; wMSimEnemyOwnCost, wMSimPlayerOwnCost
wMSimSavedCheckpointEnd::


SECTION "AI Plain Fight WRAM", WRAMX, BANK[5]

; what stays the same in a plain 1-on-1 (engine/battle/ai/plain_fight.asm);
; little-endian words
wPlainFight::
wPlainEnemyMax:: dw
wPlainEnemyLeftovers:: dw ; 0: none
wPlainEnemyStatusDamage:: dw
wPlainEnemyStatus:: db ; PLAIN_*_DAMAGE
wPlainPlayerMax:: dw
wPlainPlayerLeftovers:: dw
wPlainPlayerStatusDamage:: dw
wPlainPlayerStatus:: db
wPlainEnemyDrain:: dw ; HP each hit drains (0: none)
wPlainPlayerDrain:: dw
wPlainEnemyRange:: dw ; the highest HP it heals at (0: never)
wPlainPlayerRange:: dw
wPlainOrder:: ds 4 ; nonzero: the enemy moves first (by PLAIN_*_HEALS_F)


SECTION "AI Matchup Save Player", WRAMX, BANK[5]

; MSim_DoubleSwitch: the player's mon while its likely switch-in is played out
wMSimSavedPlayerMon:: ds 35 + NUM_BATTLE_STATS * 2 + 3 ; wBattleMon, wPlayerStats, SubStatus5, Encore, Toxic counts

SECTION "AI Matchup Save Field Copy", WRAMX, BANK[5]

wMSimSavedFieldCopy:: ds 7 + NUM_BATTLE_STATS * 2 + 13 + 4 + 1 + 1 + 1 + 2 + 2 ; wMSimSavedField

SECTION "AI Matchup Save 2", WRAMX, BANK[5]

; the real field while candidates' entry abilities change it (MSim_SaveField)
wMSimSavedField:: ds 7 + NUM_BATTLE_STATS * 2 + 13 + 4 + 1 + 1 + 1 + 2 + 2
; a candidate's and the player's stat stages and stats before it tries Haze /
; Roar (MSim_TryCandidate)
wMSimSavedPreReset:: ds 2 * (7 + NUM_BATTLE_STATS * 2)
; both mons' stats while Speed Boost's stages are tried (MSim_SpeedBoostTurn)
wMSimSavedSBStats:: ds 2 * NUM_BATTLE_STATS * 2


SECTION "Textbox Item Icon", WRAMX, BANK[5]

; PAL_BG_TEXT colors 1 and 2 (wBGPals1, then wBGPals2) while ShowItemIcon
; uses them; CloseText restores them (RestoreTextboxItemIconPal)
wTextboxIconSavedPals:: ds 2 * 2 * 2
wTextboxIconPalsSaved:: db


SECTION UNION "Pokedex Grid WRAM", WRAMX[$da00], BANK[5]

; the 1-on-1 sim's hits per OT party mon, kept for one AI call (MSim_TryCandidate:
; MSim_FindBest can run twice); shares space with the grid Pokedex, which
; can't be open then
wMSimHitsCache:: ds 36 * PARTY_LENGTH ; MSIM_HITS_CACHE_SIZE each
wMSimHitsActive:: ds 36 ; the mon that's out (MSIM_HITS_ACTIVE_SLOT; its wMSimFlags at + 8)
; the last hits worked out (engine/battle/ai/hits_memo.asm)
wMSimMemo:: ds MSIM_MEMO_ENTRY * MSIM_MEMO_ENTRIES
wMSimMemoCount:: db ; entries used
wMSimMemoNext:: db ; the oldest one, once they all are
wMSimMemoEntry:: dw ; the current one, past its key
wMSimMemoTable:: dw ; scratch
wMSimMemoSide:: db


SECTION UNION "Pokedex Grid WRAM", WRAMX[$da00], BANK[5]

; grid Pokedex (engine/pokedex/pokedex_grid.asm); $d800-$d9bf is
; wSoundEngineBackup. 16-byte aligned for GDMA.
wDexGridCleanStrips:: ds 3 * 19 tiles ; the number rows without the cursor
; drawn and uploaded one after another, so they share space
UNION
wDexGridHeader:: ds 12 tiles
wDexGridTopA:: ds 2 * 12 tiles
NEXTU
wDexGridTopB:: ds 2 * 12 tiles
NEXTU
; prepared by DexGrid_Redraw, copied by DexGrid_CommitGrid
wDexGridScroll:: ds 9 tiles
wDexGridOverlay:: ds 3 * 5 tiles
wDexGridPatch:: ds 2 * 5 tiles ; the cursor box's tiles in the number rows
ENDU


SECTION "Count Set Bits WRAM", WRAMX, BANK[1]

wNumSetBitsWord:: dw ; CountSetBits' count, big-endian (for PrintNum)


; (fixed: the linker would otherwise use $d800-$d9bf, which
; wSoundEngineBackup uses without reserving it)
SECTION "Pokedex Grid State", WRAMX[$d780], BANK[5]

wDexGridIndex:: dw ; list position of the cursor
wDexGridTopRow:: db
wDexGridPrevTopRow:: db
wDexGridSpecies:: db
wDexGridReloadIcons:: db
wDexGridColor:: db
wDexGridCanvas:: dw
wDexGridCanvasW:: db
wDexGridStride:: dw
wDexGridRowLo:: db
wDexGridRowHi:: db
wDexGridRowMask:: db
wDexGridGlyph:: ds 8
wDexGridNumBuf:: ds 4
wDexGridCell:: db
wDexGridCellCol:: db
wDexGridCellSpecies:: dw ; 16-bit index
wDexGridCursorRow:: db
wDexGridStripRow:: db
wDexGridT0:: db
wDexGridTCount:: db
wDexGridOverlayRow:: db
wDexGridOverlayPal:: ds 5
wDexGridTmp:: ds 2
wDexGridMapOffset:: dw
wDexGridName:: ds MON_NAME_LENGTH
wDexGridCellMon:: ds 15 * 2 ; 16-bit indexes (0: none)
wDexGridCellFlags:: ds 15 ; DEXGRID_SEEN_F, DEXGRID_CAUGHT_F
wDexGridOldCursorRow:: db
wDexGridOldT0:: db
wDexGridOldTCount:: db
wDexGridFullTilemap:: db
wDexGridTopPending:: db
wDexGridPushOld:: db
wDexGridPushNew:: db
wDexGridPicSource:: dw


SECTION "Move Icons Borrowed Palette", WRAM0

; the BG palette the Battle Plaza move menus borrowed for the move icons,
; + $80; 0 if none
wMoveIconBorrowedPalette:: db

SECTION "Move Icons Saved Palette", WRAMX, BANK[5]

; the map's own colors of that palette (same WRAM bank as wBGPals1)
wMoveIconSavedPalette:: ds 1 palettes

wMoveStatSavedPalette:: ds 1 palettes

wStartMenuSavedTextPalette:: ds 1 palettes
wStartMenuTextPaletteSaved:: db

; the BG palette the start menu's Dex Tracker box borrowed for its icon and bar
; + 1 (0: none, the box is in the text palette), and that palette's own colors
wStartMenuTrackerPalette:: db
wStartMenuSavedTrackerPalette:: ds 1 palettes


SECTION "Move Stat Badge Tile Backups", WRAMX

; Badge state and saved graphics stay outside WRAM0, which is nearly full.
wMoveStatBadgeTileIds:: ds 10 ; 9 badge tiles + the contact icon
wMoveStatBadgeActive:: db
wMoveStatPalette:: db
wMoveStatRow:: db
wMoveStatCol:: db
wMoveStatRows:: db
wMoveStatRowsLeft:: db
wMoveStatWorkCount:: db
wMoveStatObjBadgesActive:: db
wTMHMDisplayedMove:: db ; cached TM Type/Category graphics; 0 after leaving
align 4
wMoveStatTileBackup:: ds 10 tiles
wMoveStatObjTileBackup:: ds 9 tiles


SECTION "Send-Out Ability Popups", WRAM0

; per side, a flag for each SEND_OUT_POPUP_*: set once that popup has shown
; since the side's mon came in (engine/abilities/send_out_popup.asm)
wSendOutPopupsShown:: ds 2 * SEND_OUT_POPUP_BYTES


SECTION "Lent Items", WRAMX, BANK[2]
; Knock Off, Thief and Trick: the player's items come back after the battle;
; after a trainer battle, all of them (engine/battle/move_effects/thief.asm,
; InitLentItems; switch WRAM banks to reach them)
wPartyItemsLent:: db ; bit n: party slot n's item comes back (RecordPlayerItemLent)
wPartyItemsBefore:: ds PARTY_LENGTH ; each such slot's item to give back


SECTION "Wild Spawn Reset", WRAMX, BANK[1]
wWildSpawnResetX:: db ; wXCoord at the spawns' last reset (engine/overworld/wild_spawns.asm)
wWildSpawnStepPending:: db ; the spawns' step work left (WILD_SPAWN_PENDING_*; WildSpawnFrame)


SECTION "Wild Spawn Ground", WRAMX, BANK[1]
wWildSpawnGround:: db ; SPAWN_ON_* bits: land and/or water (engine/overworld/wild_spawns.asm)


SECTION "Harvest Berries", WRAMX, BANK[1]
wHarvestBerries:: ds 2
wNeutralizingGas:: db


SECTION "Idle Spin", WRAMX, BANK[1]
wIdleSpinTimer:: db ; frames the player has faced one way during Idle Spin
wOWTurboATimer:: db ; frames since the last OW Turbo A press
; OW Turbo A in a script yes/no box: 0 = off, else $80 + idle frames
wOWTurboAYesNo:: db
; nonzero: a button other than A took this script's text and yes/no boxes
; back from OW Turbo A (cleared in the overworld by OWTurboA)
wOWTurboAManual:: db


; Transient overworld state. Outside the saved map and object arrays.
SECTION "Party Follower State", WRAM0

wPartyFollower::
wFollowerSpecies:: db
wFollowerPartyIndex:: db
wFollowerPalette:: db ; OBJ palette slot, or -1 if none is free
wHeldObjectPals:: db ; OBJ palette slots that map objects only use as a last resort
wFollowerSkipStep:: db ; set by the automatic step off a warp
wFollowerStowed:: db
wFollowerInBall:: db
wFollowerBallTimer:: db
wFollowerVisible:: db
wFollowerDirection:: db
wFollowerOffsetX:: db
wFollowerOffsetY:: db
wFollowerDistance:: db
wFollowerProgress:: db
wFollowerGrass:: db
wFollowerJump:: db
wFollowerHopHeight:: db
wFollowerEmote:: db
wFollowerCheckNPC:: db
wFollowerTrailActive:: db
wFollowerTrailLength:: db
wFollowerPendingDistance:: db
wFollowerPendingDirection:: db
wFollowerTrailRead:: db
wFollowerTrailCount:: db
wFollowerTrail:: ds 8 ; direction, with bit 2 set for a ledge jump
wFollowerJumpSpeed:: db
wPartyFollowerEnd::
