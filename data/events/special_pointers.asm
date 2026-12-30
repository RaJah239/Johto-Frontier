; Special routines can be used with the "special" map script command.
; They often use wScriptVar for arguments and return values.

MACRO add_special
\1Special::
	dba \1
ENDM

SpecialsPointers::
	add_special WarpToSpawnPoint

; Communications
	add_special SetBitsForLinkTradeRequest
	add_special WaitForLinkedFriend
	add_special CheckLinkTimeout_Receptionist
	add_special TryQuickSave
	add_special CheckBothSelectedSameRoom
	add_special FailedLinkToPast
	add_special CloseLink
	add_special WaitForOtherPlayerToExit
	add_special SetBitsForBattleRequest
	add_special TradeCenter
	add_special Colosseum
	add_special CableClubCheckWhichChris
	add_special CheckOtherPlayerGender

; Map events
	add_special BugContestJudging
	add_special CheckPartyFullAfterContest
	add_special ContestDropOffMons
	add_special ContestReturnMons
	add_special GiveParkBalls
	add_special GiveSafariBalls
	add_special CheckMagikarpLength
	add_special MagikarpHouseSign
	add_special HealParty ; this is both a special and a predef
	add_special PokemonCenterPC
	add_special PlayersHousePC
	add_special DayCareMan
	add_special DayCareLady
	add_special DayCareManOutside
	add_special MoveDeletion
	add_special BankOfMom
	add_special MagnetTrain
	add_special SetDayOfWeek
	add_special OverworldTownMap
	add_special ViewUnown
	add_special MapRadio
	add_special UnownPuzzle
	add_special SlotMachine
	add_special CardFlip
	add_special MemoryGame
	add_special BattleTowerFade
	add_special MembersStreakCardSign
	add_special FadeOutToBlack
	add_special FadeInFromBlack
	add_special ReloadSpritesNoPalettes ; bank 0
	add_special ClearBGPalettes ; bank 0
	add_special UpdateTimePals ; bank 0
	add_special UpdateSprites ; bank 0
	add_special UpdatePlayerSprite ; bank 0
	add_special GameCornerPrizeMonCheckDex
	add_special SetMonAsSeen
	add_special WaitSFX ; bank 0
	add_special PlayMapMusic ; bank 0
	add_special RestartMapMusic ; bank 0
	add_special HealMachineAnim
	add_special SurfStartStep
	add_special FindPartyMonThatSpecies
	add_special DayCareMon1
	add_special DayCareMon2
	add_special SelectRandomBugContestContestants
	add_special ToggleMaptileDecorations
	add_special ToggleDecorationsVisibility
	add_special GiveShuckle
	add_special ReturnShuckie
	add_special CheckPokerus
	add_special DisplayCoinCaseBalance
	add_special DisplayMoneyAndCoinBalance
	add_special PlaceMoneyTopRight
	add_special SelectApricornForKurt
	add_special NameRater
	add_special DisplayLinkRecord
	add_special GetFirstPokemonHappiness
	add_special CheckFirstMonIsEgg
	add_special PlaySlowCry
	add_special OlderHaircutBrother
	add_special YoungerHaircutBrother
	add_special PlayCurMonCry
	add_special ProfOaksPCBoot
	add_special FadeOutMusic
	add_special Diploma
	add_special BattleTowerRoomMenu
	add_special BattleTowerBattle
	add_special LoadOpponentTrainerAndPokemonWithOTSprite
	add_special GiveOddEgg
	add_special Reset ; bank 0
	add_special MoveTutor
	add_special OmanyteChamber
	add_special BattleTowerAction
	add_special DisplayUnownWords
	add_special Menu_ChallengeExplanationCancel
	add_special HoOhChamber
	add_special CelebiShrineEvent
	add_special CheckCaughtCelebi
	add_special PokeSeer
	add_special BuenasPassword
	add_special BuenaPrize
	add_special GiveDratini
	add_special BeastsCheck
	add_special MonCheck
	add_special RefreshSprites
	add_special AskRememberPassword
	add_special LoadMapPalettes
	add_special InitialSetDSTFlag
	add_special InitialClearDSTFlag
	add_special MonPaletteEditor
	add_special MonPaletteReset
	add_special _VoltorbFlip
	add_special FadeInPalettes_EnableDynNoApply
	add_special FadeOutPalettes
	add_special TradebackNPC
	add_special SaveMusic
	add_special RestoreMusic
	add_special DeleteSavedMusic
	add_special MoveRelearner
	add_special BattlePlazaTMCoinTrader
	add_special CianwoodPhotograph
	add_special EggMaster
	add_special PlayerGivesAwayAnEggForAdoption
	add_special MoveTutor2
	add_special CrystalCountInBag
	add_special NuggetCountInBag
	add_special Menu_BattleTowerSettings
	add_special LoadPokemonData
	add_special OverridePlayerParty
	add_special PartyKeeperShowTeam
	add_special ShowItemIcon
	add_special SetReceivedEggName
	add_special ShowEggIcon
	add_special ShowModIcon
	add_special BillsGrandfather
	add_special GiveMod
	add_special CheckModOwnedScript
	add_special GiveAllMods
	add_special ChangeHiddenPowerType
	add_special CheckHiddenPowerType
	add_special ChangeMonNature
	add_special WildAreaSpecialMovesMenu
	add_special TogglePlayerGender
	add_special PlaceBPTopRight
	add_special WonderTrade

if DEF(_DEBUG)
	add_special SetAllUnownCaught
	add_special FillPokedex
	add_special SetDebugAnimationBattle
	add_special DebugGiveMon
	add_special DebugGiveEgg
	add_special DebugMakeShiny
	add_special DebugGiveItem
	add_special DebugGiveScore
	add_special DebugGiveStars
	add_special DebugUnlockUnownDex
endc
