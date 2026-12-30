MACRO add_stdscript
\1StdScript::
	dba \1
ENDM

StdScripts::
	add_stdscript DifficultBookshelfScript
	add_stdscript PictureBookshelfScript
	add_stdscript MagazineBookshelfScript
	add_stdscript Radio1Script
	add_stdscript Radio2Script
	add_stdscript NoBerryOrFruitScript
	add_stdscript PokecenterSignScript
	add_stdscript MartSignScript
	add_stdscript SmashRockScript
	add_stdscript ChanseyPokeCenterScript
	add_stdscript PokecenterNurseScript
	add_stdscript ChanseyHealsOWScript
	add_stdscript VariableMartScript
	add_stdscript PorygonPCScript
	add_stdscript StrengthBoulderScript
	add_stdscript ElevatorButtonScript
	add_stdscript TrashCanScript
	add_stdscript IncenseBurnerScript
	add_stdscript MerchandiseShelfScript
	add_stdscript TownMapScript
	add_stdscript WindowScript
	add_stdscript TVScript
	add_stdscript DayToTextScript
	add_stdscript BugContestResultsWarpScript
	add_stdscript BugContestResultsScript
	add_stdscript GymStatue1Script
	add_stdscript GymStatue2Script
	add_stdscript ReceiveItemScript
	add_stdscript ReceiveTogepiEggScript
	add_stdscript PCScript
	add_stdscript GameCornerCoinVendorScript
	add_stdscript HappinessCheckScript
	add_stdscript MysteryGiftCarrieScript
	add_stdscript WanderingOddEggNPCScript
	add_stdscript BerryOrFruitScript
	add_stdscript SlowpokeScript
	add_stdscript RaffleManNPCScript
	add_stdscript ItemPocketIsFullScript
	add_stdscript GrandGauntletItemsScript
	add_stdscript OverworldMonScript
	add_stdscript ReceiveModScript
	add_stdscript ReceiveBPScript

OverworldMonScript:
; Show the picture of the species in wScriptVar while its cry plays,
; unless pokepics are off. Always marks the species as seen.
	special SetMonAsSeen
	writemem wCurPartySpecies
	ispokepicsonoroff
	iftrue .skipthis
	readmem wCurPartySpecies
	reanchormap
	pokepic 0
	cry 0
	waitbutton
	closepokepic
.skipthis
	end

GrandGauntletItemsScript:
	opentext
	callasm GrandGauntletItem
	verbosegiveitem ITEM_FROM_MEM
	disappear LAST_TALKED
	endtext

ItemPocketIsFullScript:
	pocketisfull
	waitendtext

RaffleManNPCScript:
	callasm RaffleManNPC
	verbosegiveitem ITEM_FROM_MEM
	end

SlowpokeScript:
	ispokepicsonoroff
	iftrue .skipthis
	reanchormap
	pokepic SLOWPOKE
	waitbutton
	closepokepic
.skipthis
	opentext
	writethistext
		text "Slowpoke: …"

		para "<……> <……> <……>@"
		text_pause
		text_start
		done
	writethistext
		text "<……> <……>Yawn?"
		done
	cry SLOWPOKE
	waitbutton
	end

VariableMartScript:
	opentext
	readvar VAR_BADGES
	ifgreater 7, .EightBadgesMart
	ifgreater 6, .SevenBadgesMart
	ifgreater 4, .FiveBadgesMart
	ifgreater 2, .ThreeBadgesMart
	ifgreater 0, .OneBadgeMart
	pokemart MARTTYPE_STANDARD, MART_NO_BADGES
	endtext

.OneBadgeMart:
	pokemart MARTTYPE_STANDARD, MART_ONE_BADGE
	endtext
.ThreeBadgesMart:
	pokemart MARTTYPE_STANDARD, MART_THREE_BADGES
	endtext
.FiveBadgesMart:
	pokemart MARTTYPE_STANDARD, MART_FIVE_BADGES
	endtext
.SevenBadgesMart:
	pokemart MARTTYPE_STANDARD, MART_SEVEN_BADGES
	endtext
.EightBadgesMart:
	pokemart MARTTYPE_STANDARD, MART_EIGHT_BADGES
	endtext

BerryOrFruitScript:
	opentext
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	farwritetext _FruitBearingTreeText
	promptbutton
	farwritetext _HeyItsFruitText
	verbosegiveitem ITEM_FROM_MEM
	iffalse_endtext
	disappear LAST_TALKED
	callasm StartRegrowCooldown
	endtext

NoBerryOrFruitScript:
	opentext
	farwritetext _FruitBearingTreeText
	promptbutton
	callasm RegrowItemsScript
	iffalse .GrewBack
	farwritetext _NothingHereText
	promptbutton
	farwritetext CooldownRemainingText
	waitbutton
	callasm CanRegrowFruitTree
	iffalse .Done
	writethistext
		text "Use Mulch to grow"
		line "another fruit?"
		done
	yesorno
	iffalse .Done
	checkitem MULCH
	iffalse .NoMulch
	takeitem MULCH
.GrewBack
	callasm RegrowFruitTree
	writethistext
		text "The fruit grew"
		line "back!"
		done
	waitendtext
.NoMulch
	writethistext
		text "You don't have"
		line "any Mulch."
		done
	waitendtext
.Done
	endtext

CanRegrowFruitTree:
	call FindFacingFruitTree
	ld a, FALSE ; no-optimize a = 0 (flags used)
	jr nc, .StoreResult
	ld a, TRUE
.StoreResult
	ld [wScriptVar], a
	ret

RegrowFruitTree::
	call FindFacingFruitTree
	ret nc
	call UnmaskCopyMapObjectStruct
	ldh a, [hMapObjectIndex]
	call GetMapObject
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld b, RESET_FLAG
	call EventFlagAction
	farjp _UpdateSprites

FindFacingFruitTree:
	call GetFacingTileCoord
	ld hl, wMap1Object + MAPOBJECT_SPRITE
	lb bc, NUM_OBJECTS - 1, 1
.Loop
	push hl
	ld a, [hli]
	cp SPRITE_BERRY
	jr z, .CheckCoords
	cp SPRITE_S_MUSHROOM
	jr z, .CheckCoords
	cp SPRITE_L_MUSHROOM
	jr z, .CheckCoords
	cp SPRITE_APRICORN
	jr nz, .Next
.CheckCoords
	ld a, e
	cp [hl]
	jr nz, .Next
	inc hl
	ld a, d
	cp [hl]
	jr nz, .Next
	pop hl
	ld a, c
	scf
	ret
.Next
	pop hl
	ld a, l
	add MAPOBJECT_LENGTH
	ld l, a
	jr nc, .NoCarry
	inc h
.NoCarry
	inc c
	dec b
	jr nz, .Loop
	and a
	ret

WanderingOddEggNPCScript:
	faceplayeropentext
	checkevent EVENT_MET_OTIS
	iftrue .WeMetAgain
	farwritetext OtisIntroText
	setevent EVENT_MET_OTIS
	sjump .WouldYouLikeAnEgg

.WeMetAgain:
	farwritetext OtisWeMetAgainText
.WouldYouLikeAnEgg:
	special DisplayCoinCaseBalance
	yesorno
	iffalse .Refused
	checkcoins 7777
	ifequal HAVE_LESS, .NotEnoughCoins
	readvar VAR_PARTYCOUNT
	ifequal PARTY_LENGTH, .PartyFull
	special DisplayCoinCaseBalance
	special GiveOddEgg
	farwritetext OtisGaveARareEggText
	playsound SFX_CAUGHT_MON
	waitsfx
	promptbutton
	takecoins 7777
	waitsfx
	playsound SFX_TRANSACTION
	special DisplayCoinCaseBalance
	farwritetext OtisThanksText
	waitendtext

.Refused:
	farwritetext RefusedOtisText
	waitendtext

.NotEnoughCoins:
    farwritetext OtisNotEnoughCoinsText
	waitendtext

.PartyFull:
	farwritetext OtisPartyFullText
	waitendtext

MysteryGiftCarrieScript:
	callasm MysteryGiftNPC
	verbosegiveitem ITEM_FROM_MEM
	end

ChanseyPokeCenterScript:
	faceplayer
	setmonval CHANSEY
	special SetMonAsSeen
	ispokepicsonoroff
	iftrue .skipthis
	reanchormap
	pokepic CHANSEY
	cry CHANSEY
	waitsfx
	closepokepic
	refreshmap
.skipthis
	opentext
	farwritetext ChanseyCryText
	pause 20
	closetext
	end

ChanseyHealsOWScript:
	scall ChanseyPokeCenterScript
	callasm RecallPartyFollower
	special FadeOutPalettes
	special LoadMapPalettes
	playsound SFX_FULL_HEAL
	special HealParty
	special FadeInPalettes_EnableDynNoApply
	callasm ReleasePartyFollower
	end

PokecenterNurseScript:
; EVENT_WELCOMED_TO_POKECOM_CENTER is never set

	opentext
	isquicknurseset
	iffalse .QuickNurse
	checktime MORN
	iftrue .morn
	checktime DAY
	iftrue .day
	checktime EVE
	iftrue .eve
	checktime NITE
	iftrue .nite
	sjump .ok

.morn
	checkevent EVENT_WELCOMED_TO_POKECOM_CENTER
	iftrue .morn_comcenter
	farwritetext NurseMornText
	promptbutton
	sjump .ok
.morn_comcenter
	farwritetext PokeComNurseMornText
	promptbutton
	sjump .ok

.day
	checkevent EVENT_WELCOMED_TO_POKECOM_CENTER
	iftrue .day_comcenter
	farwritetext NurseDayText
	promptbutton
	sjump .ok
.day_comcenter
	farwritetext PokeComNurseDayText
	promptbutton
	sjump .ok

.eve
	checkevent EVENT_WELCOMED_TO_POKECOM_CENTER
	iftrue .eve_comcenter
	farwritetext NurseEveText
	promptbutton
	sjump .ok
.eve_comcenter
	farwritetext PokeComNurseEveText
	promptbutton
	sjump .ok

.nite
	checkevent EVENT_WELCOMED_TO_POKECOM_CENTER
	iftrue .nite_comcenter
	farwritetext NurseNiteText
	promptbutton
	sjump .ok
.nite_comcenter
	farwritetext PokeComNurseNiteText
	promptbutton
	sjump .ok

.ok
	; only do this once
	clearevent EVENT_WELCOMED_TO_POKECOM_CENTER

	farwritetext NurseAskHealText
	yesorno
	iffalse .done
.QuickNurse
	farwritetext NurseTakePokemonText
	callasm RecallPartyFollower
	pause 20
	turnobject LAST_TALKED, LEFT
	pause 10
	special HealParty
	special SaveMusic
	playmusic MUSIC_NONE
	setval HEALMACHINE_POKECENTER
	special HealMachineAnim
	pause 10
	special RestoreMusic
	callasm ReleasePartyFollower
	turnobject LAST_TALKED, DOWN
	pause 10

	checkphonecall ; elm already called about pokerus
	iftrue .no
	checkflag ENGINE_CAUGHT_POKERUS
	iftrue .no
	special CheckPokerus
	iftrue .pokerus
.no
	isquicknurseset
	iffalse .done

	farwritetext NurseReturnPokemonText
	pause 20

.done
	farwritetext NurseGoodbyeText

	turnobject LAST_TALKED, UP
	pause 10
	turnobject LAST_TALKED, DOWN
	pause 10

	waitclosetext
	turnobject PLAYER, DOWN
	end

.pokerus
	; already cleared earlier in the script
	checkevent EVENT_WELCOMED_TO_POKECOM_CENTER
	iftrue .pokerus_comcenter
	farwritetext NursePokerusText
	waitbutton
	closetext
	sjump .pokerus_done

.pokerus_comcenter
	farwritetext PokeComNursePokerusText
	waitbutton
	closetext

.pokerus_done
	setflag ENGINE_CAUGHT_POKERUS
	specialphonecall SPECIALCALL_POKERUS
	end

DifficultBookshelfScript:
	farjumptext DifficultBookshelfText

PictureBookshelfScript:
	farjumptext PictureBookshelfText

MagazineBookshelfScript:
	farjumptext MagazineBookshelfText

IncenseBurnerScript:
	farjumptext IncenseBurnerText

MerchandiseShelfScript:
	farjumptext MerchandiseShelfText

TownMapScript:
	opentext
	farwritetext LookTownMapText
	waitbutton
	special OverworldTownMap
	closetext
	end

WindowScript:
	farjumptext WindowText

TVScript:
	opentext
	farwritetext TVText
	waitbutton
	closetext
	end

Radio1Script:
	opentext
	setval MAPRADIO_POKEMON_CHANNEL
	special MapRadio
	closetext
	end

Radio2Script:
	opentext
	setval MAPRADIO_POKEMON_MUSIC
	special MapRadio
	closetext
	end

TrashCanScript:
	farjumptext TrashCanText

PorygonPCScript:
	faceplayer
	setmonval PORYGON
	special SetMonAsSeen
	ispokepicsonoroff
	iftrue .skipthis
	reanchormap
	pokepic PORYGON
	cry PORYGON
	waitsfx
	closepokepic
	refreshmap
.skipthis
	; fallthrough

PCScript:
	opentext
	special PokemonCenterPC
	closetext
	end

ElevatorButtonScript:
	playsound SFX_READ_TEXT_2
	pause 15
	playsound SFX_ELEVATOR_END
	end

StrengthBoulderScript:
	farsjump AskStrengthScript

SmashRockScript:
	farsjump AskRockSmashScript

PokecenterSignScript:
	farjumptext PokecenterSignText

MartSignScript:
	farjumptext MartSignText

DayToTextScript:
	readvar VAR_WEEKDAY
	ifequal MONDAY, .Monday
	ifequal TUESDAY, .Tuesday
	ifequal WEDNESDAY, .Wednesday
	ifequal THURSDAY, .Thursday
	ifequal FRIDAY, .Friday
	ifequal SATURDAY, .Saturday
	getstring STRING_BUFFER_3, .SundayText
	end
.Monday:
	getstring STRING_BUFFER_3, .MondayText
	end
.Tuesday:
	getstring STRING_BUFFER_3, .TuesdayText
	end
.Wednesday:
	getstring STRING_BUFFER_3, .WednesdayText
	end
.Thursday:
	getstring STRING_BUFFER_3, .ThursdayText
	end
.Friday:
	getstring STRING_BUFFER_3, .FridayText
	end
.Saturday:
	getstring STRING_BUFFER_3, .SaturdayText
	end
.SundayText:
	db "Sunday@"
.MondayText:
	db "Monday@"
.TuesdayText:
	db "Tuesday@"
.WednesdayText:
	db "Wednesday@"
.ThursdayText:
	db "Thursday@"
.FridayText:
	db "Friday@"
.SaturdayText:
	db "Saturday@"

BugContestResultsWarpScript:
	special ClearBGPalettes
	scall BugContestResults_CopyContestantsToResults
	setevent EVENT_ROUTE_8_NATIONAL_PARK_GATE_OFFICER_CONTEST_DAY
	clearevent EVENT_ROUTE_8_NATIONAL_PARK_GATE_OFFICER_NOT_CONTEST_DAY
	setevent EVENT_WARPED_FROM_ROUTE_7_NATIONAL_PARK_GATE
	warp ROUTE_8_NATIONAL_PARK_GATE, 0, 4
	applymovement PLAYER, Movement_ContestResults_WalkAfterWarp

BugContestResultsScript:
	clearflag ENGINE_BUG_CONTEST_TIMER
	clearevent EVENT_WARPED_FROM_ROUTE_7_NATIONAL_PARK_GATE
	clearevent EVENT_CONTEST_OFFICER_HAS_SUN_STONE
	clearevent EVENT_CONTEST_OFFICER_HAS_MOON_STONE
	clearevent EVENT_CONTEST_OFFICER_HAS_GOLD_BERRY
	clearevent EVENT_CONTEST_OFFICER_HAS_BERRY
	opentext
	farwritetext ContestResults_ReadyToJudgeText
	waitbutton
	special BugContestJudging
	getnum STRING_BUFFER_3
	ifequal 1, BugContestResults_FirstPlace
	ifequal 2, BugContestResults_SecondPlace
	ifequal 3, BugContestResults_ThirdPlace
	farwritetext ContestResults_ConsolationPrizeText
	promptbutton
	waitsfx
	verbosegiveitem BERRY
	iffalse BugContestResults_NoRoomForBerry

BugContestResults_DidNotWin:
	farwritetext ContestResults_DidNotWinText
	promptbutton
	sjump BugContestResults_FinishUp

BugContestResults_ReturnAfterWinnersPrize:
	farwritetext ContestResults_JoinUsNextTimeText
	promptbutton

BugContestResults_FinishUp:
	checkevent EVENT_LEFT_MONS_WITH_CONTEST_OFFICER
	iffalse BugContestResults_DidNotLeaveMons
	farwritetext ContestResults_ReturnPartyText
	waitbutton
	special ContestReturnMons
BugContestResults_DidNotLeaveMons:
	special CheckPartyFullAfterContest
	ifequal BUGCONTEST_CAUGHT_MON, BugContestResults_CleanUp
	ifequal BUGCONTEST_NO_CATCH, BugContestResults_CleanUp
	; BUGCONTEST_BOXED_MON
	farwritetext ContestResults_PartyFullText
	waitbutton
BugContestResults_CleanUp:
	closetext
	setscene SCENE_ROUTE8NATIONALPARKGATE_NOOP
	setmapscene ROUTE_7_NATIONAL_PARK_GATE, SCENE_ROUTE7NATIONALPARKGATE_NOOP
	setevent EVENT_BUG_CATCHING_CONTESTANT_1A
	setevent EVENT_BUG_CATCHING_CONTESTANT_2A
	setevent EVENT_BUG_CATCHING_CONTESTANT_3A
	setevent EVENT_BUG_CATCHING_CONTESTANT_4A
	setevent EVENT_BUG_CATCHING_CONTESTANT_5A
	setevent EVENT_BUG_CATCHING_CONTESTANT_6A
	setevent EVENT_BUG_CATCHING_CONTESTANT_7A
	setevent EVENT_BUG_CATCHING_CONTESTANT_8A
	setevent EVENT_BUG_CATCHING_CONTESTANT_9A
	setevent EVENT_BUG_CATCHING_CONTESTANT_10A
	setevent EVENT_BUG_CATCHING_CONTESTANT_1B
	setevent EVENT_BUG_CATCHING_CONTESTANT_2B
	setevent EVENT_BUG_CATCHING_CONTESTANT_3B
	setevent EVENT_BUG_CATCHING_CONTESTANT_4B
	setevent EVENT_BUG_CATCHING_CONTESTANT_5B
	setevent EVENT_BUG_CATCHING_CONTESTANT_6B
	setevent EVENT_BUG_CATCHING_CONTESTANT_7B
	setevent EVENT_BUG_CATCHING_CONTESTANT_8B
	setevent EVENT_BUG_CATCHING_CONTESTANT_9B
	setevent EVENT_BUG_CATCHING_CONTESTANT_10B
	startcooldown COOLDOWN_BUG_CONTEST
	special PlayMapMusic
	end

BugContestResults_FirstPlace:
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_1
	getitemname STRING_BUFFER_4, SUN_STONE
	farwritetext ContestResults_PlayerWonAPrizeText
	waitbutton
	verbosegiveitem SUN_STONE
	iffalse BugContestResults_NoRoomForSunStone
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_SecondPlace:
	getitemname STRING_BUFFER_4, MOON_STONE
	farwritetext ContestResults_PlayerWonAPrizeText
	waitbutton
	verbosegiveitem MOON_STONE
	iffalse BugContestResults_NoRoomForMoonstone
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_ThirdPlace:
	getitemname STRING_BUFFER_4, GOLD_BERRY
	farwritetext ContestResults_PlayerWonAPrizeText
	waitbutton
	verbosegiveitem GOLD_BERRY
	iffalse BugContestResults_NoRoomForGoldBerry
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_NoRoomForSunStone:
	farwritetext BugContestPrizeNoRoomText
	promptbutton
	setevent EVENT_CONTEST_OFFICER_HAS_SUN_STONE
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_NoRoomForMoonstone:
	farwritetext BugContestPrizeNoRoomText
	promptbutton
	setevent EVENT_CONTEST_OFFICER_HAS_MOON_STONE
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_NoRoomForGoldBerry:
	farwritetext BugContestPrizeNoRoomText
	promptbutton
	setevent EVENT_CONTEST_OFFICER_HAS_GOLD_BERRY
	sjump BugContestResults_ReturnAfterWinnersPrize

BugContestResults_NoRoomForBerry:
	farwritetext BugContestPrizeNoRoomText
	promptbutton
	setevent EVENT_CONTEST_OFFICER_HAS_BERRY
	sjump BugContestResults_DidNotWin

BugContestResults_CopyContestantsToResults:
	checkevent EVENT_BUG_CATCHING_CONTESTANT_1A
	iftrue .skip1
	clearevent EVENT_BUG_CATCHING_CONTESTANT_1B
.skip1
	checkevent EVENT_BUG_CATCHING_CONTESTANT_2A
	iftrue .skip2
	clearevent EVENT_BUG_CATCHING_CONTESTANT_2B
.skip2
	checkevent EVENT_BUG_CATCHING_CONTESTANT_3A
	iftrue .skip3
	clearevent EVENT_BUG_CATCHING_CONTESTANT_3B
.skip3
	checkevent EVENT_BUG_CATCHING_CONTESTANT_4A
	iftrue .skip4
	clearevent EVENT_BUG_CATCHING_CONTESTANT_4B
.skip4
	checkevent EVENT_BUG_CATCHING_CONTESTANT_5A
	iftrue .skip5
	clearevent EVENT_BUG_CATCHING_CONTESTANT_5B
.skip5
	checkevent EVENT_BUG_CATCHING_CONTESTANT_6A
	iftrue .skip6
	clearevent EVENT_BUG_CATCHING_CONTESTANT_6B
.skip6
	checkevent EVENT_BUG_CATCHING_CONTESTANT_7A
	iftrue .skip7
	clearevent EVENT_BUG_CATCHING_CONTESTANT_7B
.skip7
	checkevent EVENT_BUG_CATCHING_CONTESTANT_8A
	iftrue .skip8
	clearevent EVENT_BUG_CATCHING_CONTESTANT_8B
.skip8
	checkevent EVENT_BUG_CATCHING_CONTESTANT_9A
	iftrue .skip9
	clearevent EVENT_BUG_CATCHING_CONTESTANT_9B
.skip9
	checkevent EVENT_BUG_CATCHING_CONTESTANT_10A
	iftrue .skip10
	clearevent EVENT_BUG_CATCHING_CONTESTANT_10B
.skip10
	end

GymStatue1Script:
	getcurlandmarkname STRING_BUFFER_3
	opentext
	farwritetext GymStatue_CityGymText
	waitbutton
	closetext
	end

GymStatue2Script:
	getcurlandmarkname STRING_BUFFER_3
	opentext
	farwritetext GymStatue_CityGymText
	promptbutton
	farwritetext GymStatue_WinningTrainersText
	waitbutton
	closetext
	end

ReceiveItemScript:
	waitsfx
	farwritetext ReceivedItemText
	playsound SFX_ITEM
	waitsfx
	end

ReceiveTogepiEggScript:
	special SetReceivedEggName
	waitsfx
	farwritetext ReceivedItemText
	special ShowEggIcon
	playsound SFX_GET_EGG
	waitsfx
	end

ReceiveModScript:
; Show the icon of mod [wScriptVar] (MOD_*) and play the collection SFX.
	special ShowModIcon
	waitsfx
	playsound SFX_KEY_ITEM
	waitsfx
	promptbutton
	end

ReceiveBPScript:
; Give [wScriptVar] BP (1-255), display the top-right BP box, print
; "<PLAYER> received <N> BP!", and play SFX_ITEM. Expects an open textbox.
	callasm .GiveBPFromScriptVar
	special PlaceBPTopRight
	writethistext
		text "<PLAYER> received"
		line "@"
		text_decimal wScriptVar, 1, 3
		text " BP!"
		done
	playsound SFX_ITEM
	waitsfx
	waitbutton
	end

.GiveBPFromScriptVar:
	xor a
	ldh [hMoneyTemp + 0], a
	ldh [hMoneyTemp + 1], a
	ld a, [wScriptVar]
	ldh [hMoneyTemp + 2], a
	ld bc, hMoneyTemp
	farjp GiveBP

GameCornerCoinVendorScript:
	faceplayer
	opentext
	farwritetext CoinVendor_WelcomeText
	promptbutton
	checkitem COIN_CASE
	iftrue CoinVendor_IntroScript
	farwritetext CoinVendor_NoCoinCaseText
	waitbutton
	closetext
	end

CoinVendor_IntroScript:
	farwritetext CoinVendor_IntroText

.loop
	special DisplayMoneyAndCoinBalance
	loadmenu .MenuHeader
	verticalmenu
	closewindow
	ifequal 1, .Buy50
	sjump .Cancel

.Buy50:
	checkcoins MAX_COINS - 10
	ifequal HAVE_MORE, .CoinCaseFull
	checkmoney YOUR_MONEY, 10000
	ifequal HAVE_LESS, .NotEnoughMoney
	givecoins 10
	takemoney YOUR_MONEY, 10000
	waitsfx
	playsound SFX_TRANSACTION
	farwritetext CoinVendor_Buy50CoinsText
	waitbutton
	sjump .loop

.NotEnoughMoney:
	farwritetext CoinVendor_NotEnoughMoneyText
	waitbutton
	closetext
	end

.CoinCaseFull:
	farwritetext CoinVendor_CoinCaseFullText
	waitbutton
	closetext
	end

.Cancel:
	farwritetext CoinVendor_CancelText
	waitbutton
	closetext
	end

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 4, 15, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 2 ; items
	db " 10 : ¥10000@"
	db "Cancel@"

HappinessCheckScript:
	faceplayer
	opentext
	special GetFirstPokemonHappiness
	ifless 50, .Unhappy
	ifless 150, .KindaHappy
	farwritetext HappinessText3
	waitendtext

.KindaHappy:
	farwritetext HappinessText2
	waitendtext

.Unhappy:
	farwritetext HappinessText1
	waitendtext

Movement_ContestResults_WalkAfterWarp:
	step RIGHT
	step DOWN
	turn_head UP
	step_end
