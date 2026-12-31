SECTION "_NameRaterHelloText", ROMX
_NameRaterHelloText::
	text "Hello, hello! I'm"
	line "the Name Rater."

	para "I rate the names"
	line "of #mon."

	para "Would you like me"
	line "to rate names?"
	done


SECTION "_TeamGainedExpText", ROMX
_TeamGainedExpText::
	text "Remaining team got"
	line "Exp via Exp.Share!"
	prompt


SECTION "_NameRaterWhichMonText", ROMX
_NameRaterWhichMonText::
	text "Which #mon's"
	line "nickname should I"
	cont "rate for you?"
	prompt


SECTION "_NameRaterBetterNameText", ROMX
_NameRaterBetterNameText::
	text "Hm… @"
	text_ram wStringBuffer1
	text "…"
	line "That's a fairly"
	cont "decent name."

	para "But, how about a"
	line "slightly better"
	cont "nickname?"

	para "Want me to give it"
	line "a better name?"
	done


SECTION "_NameRaterWhatNameText", ROMX
_NameRaterWhatNameText::
	text "All right. What"
	line "name should we"
	cont "give it, then?"
	prompt


SECTION "_NameRaterFinishedText", ROMX
_NameRaterFinishedText::
	text "That's a better"
	line "name than before!"

	para "Well done!"
	prompt


SECTION "_NameRaterComeAgainText", ROMX
_NameRaterComeAgainText::
	text "OK, then. Come"
	line "again sometime."
	done


SECTION "_NameRaterEggText", ROMX
_NameRaterEggText::
	text "Whoa… That's just"
	line "an Egg."
	prompt


SECTION "_NameRaterSameNameText", ROMX
_NameRaterSameNameText::
	text "It might look the"
	line "same as before,"

	para "but this new name"
	line "is much better!"

	para "Well done!"
	prompt


SECTION "_NameRaterNamedText", ROMX
_NameRaterNamedText::
	text "All right. This"
	line "#mon is now"
	cont "named @"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "Text_Gained", ROMX
Text_Gained::
	text_ram wStringBuffer1
	text " gained@"
	text_end


SECTION "_BoostedExpPointsText", ROMX
_BoostedExpPointsText::
	text_start
	line "a boosted"
	cont "@"
	text_decimal wStringBuffer2, 2, 5
	text " Exp. Points!"
	prompt


SECTION "_ExpPointsText", ROMX
_ExpPointsText::
	text_start
	line "@"
	text_decimal wStringBuffer2, 2, 5
	text " Exp. Points!"
	prompt


SECTION "_GoMonText", ROMX
_GoMonText::
	text "Go! @"
	text_end


SECTION "_DoItMonText", ROMX
_DoItMonText::
	text "Do it! @"
	text_end


SECTION "_GoForItMonText", ROMX
_GoForItMonText::
	text "Go for it,"
	line "@"
	text_end


SECTION "_YourFoesWeakGetmMonText", ROMX
_YourFoesWeakGetmMonText::
	text "Your foe's weak!"
	line "Get'm, @"
	text_end


SECTION "_BattleMonNicknameText", ROMX
_BattleMonNicknameText::
	text_ram wBattleMonNickname
	text "!"
	done


SECTION "_BattleMonNickCommaText", ROMX
_BattleMonNickCommaText::
	text_ram wBattleMonNickname
	text ",@"
	text_end


SECTION "_ThatsEnoughComeBackText", ROMX
_ThatsEnoughComeBackText::
	text " that's"
	line "enough! Come back!@"
	text_end


SECTION "_OKComeBackText", ROMX
_OKComeBackText::
	text " OK!"
	line "Come back!@"
	text_end


SECTION "_GoodComeBackText", ROMX
_GoodComeBackText::
	text " good!"
	line "Come back!@"
	text_end


SECTION "_ComeBackText", ROMX
_ComeBackText::
	text " come"
	line "back!"
	done


SECTION "_ContainedMoveText", ROMX
_ContainedMoveText::
	text "Teach @"
	text_ram wStringBuffer2
	text_start
	line "to a #mon?"
	done


SECTION "_TMHMNotCompatibleText", ROMX
_TMHMNotCompatibleText::
	text_ram wStringBuffer2
	text " is"
	line "not compatible"
	cont "with @"
	text_ram wStringBuffer1
	text "."

	para "It can't learn"
	line "@"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_CantUseItemText", ROMX
_CantUseItemText::
	text "Can't use that"
	line "here."
	prompt


SECTION "_UseCutText", ROMX
_UseCutText::
	text "Scyther appeared"
	line "and cut!"
	prompt


SECTION "_CutNothingText", ROMX
_CutNothingText::
	text "There's nothing to"
	line "Cut here."
	prompt


SECTION "_MareepLit", ROMX
_MareepLit::
	text "Flaaffy lit the"
	line "path ahead!@"
	text_promptbutton
	text_end


SECTION "_UsedSurfText", ROMX
_UsedSurfText::
	text "Started traversing"
	line "the water."
	done


SECTION "_CantSurfText", ROMX
_CantSurfText::
	text "You can't use this"
	line "here."
	prompt


SECTION "_AlreadySurfingText", ROMX
_AlreadySurfingText::
	text "You're already"
	line "traversing water!"
	prompt


SECTION "_AskSurfText", ROMX
_AskSurfText::
	text "The water is calm."
	line  "Call Lanturn?"
	done


SECTION "_AskPikaSurfText", ROMX
_AskPikaSurfText::
	text "Want to traverse"
	line "the calm water?"
	done


SECTION "_UseWaterfallText", ROMX
_UseWaterfallText::
	text "Ascending the"
	line "waterfall!"
	done


SECTION "_HugeWaterfallText", ROMX
_HugeWaterfallText::
	text "Wow, it's a huge"
	line "waterfall."
	done


SECTION "_AskWaterfallText", ROMX
_AskWaterfallText::
	text "Wow, it's a huge"
	line "waterfall."

	para "Call Milotic?"
	done


SECTION "_UseDigText", ROMX
_UseDigText::
	text_ram wStringBuffer2
	text " used"
	line "Dig!"
	done


SECTION "_UseEscapeRopeText", ROMX
_UseEscapeRopeText::
	text "<PLAYER> used an"
	line "Escape Rope."
	done


SECTION "_CantUseDigText", ROMX
_CantUseDigText::
	text "Can't use that"
	line "here."
	done


SECTION "_TeleportReturnText", ROMX
_TeleportReturnText::
	text "Return to the last"
	line "#mon Center."
	done


SECTION "_CantUseTeleportText", ROMX
_CantUseTeleportText::
	text "Can't use that"
	line "here."

	para ""
	done


SECTION "_UseStrengthText", ROMX
_UseStrengthText::
	text "Donphan used its"
	line "strength!"
	done


SECTION "_MoveBoulderText", ROMX
_MoveBoulderText::
	text "Boulders can now"
	line "be moved!"
	prompt


SECTION "_AskStrengthText", ROMX
_AskStrengthText::
	text "This can be moved."
	line "Call Donphan?"
	done


SECTION "_BouldersMoveText", ROMX
_BouldersMoveText::
	text "Boulders may now"
	line "be moved!"
	done


SECTION "_BouldersMayMoveText", ROMX
_BouldersMayMoveText::
	text "An item is needed"
	line "to push this."
	done


SECTION "_UseWhirlpoolText", ROMX
_UseWhirlpoolText::
	text "Crossing…"
	prompt


SECTION "_MayPassWhirlpoolText", ROMX
_MayPassWhirlpoolText::
	text "It's a vicious"
	line "Whirlpool!"
	done


SECTION "_AskWhirlpoolText", ROMX
_AskWhirlpoolText::
	text "A Whirlpool is in"
	line "the way."

	para "Call Kingdra?"
	done


SECTION "_UseHeadbuttText", ROMX
_UseHeadbuttText::
	text_ram wStringBuffer2
	text " did a"
	line "Headbutt!"
	prompt


SECTION "_AskHeadbuttText", ROMX
_AskHeadbuttText::
	text "A #mon could be"
	line "in this tree."

	para "Want to Headbutt"
	line "it?"
	done


SECTION "_UseRockSmashText", ROMX
_UseRockSmashText::
	text_ram wStringBuffer2
	text " used"
	line "Brick Break!"
	prompt


SECTION "_UseTaurosHeadbuttText", ROMX
_UseTaurosHeadbuttText::
	text "Tauros did a"
	line "Headbutt!"
	prompt


SECTION "_UseGalladeBrickBreakText", ROMX
_UseGalladeBrickBreakText::
	text "Gallade appeared"
	line "and used Brick"
	cont "Break!"
	prompt


SECTION "_MaySmashText", ROMX
_MaySmashText::
	text "Maybe a #mon"
	line "can break this."
	done


SECTION "_AskRockSmashText", ROMX
_AskRockSmashText::
	text "This rock looks"
	line "breakable."

	para "Want to use Brick"
	line "Break?"
	done


SECTION "_RodBiteText", ROMX
_RodBiteText::
	text "Oh!"
	line "A bite!"
	prompt


SECTION "_RodNothingText", ROMX
_RodNothingText::
	text "Not even a nibble!"
	prompt


SECTION "_RodFishAgainText", ROMX
_RodFishAgainText::
	text "Fish again?"
	done


SECTION "_CantGetOffBikeText", ROMX
_CantGetOffBikeText::
	text "You can't get off"
	line "here!"
	done


SECTION "_GotOnBikeText", ROMX
_GotOnBikeText::
	text "<PLAYER> got on the"
	line "@"
	text_ram wStringBuffer2
	text "."
	done


SECTION "_GotOffBikeText", ROMX
_GotOffBikeText::
	text "<PLAYER> got off"
	line "the @"
	text_ram wStringBuffer2
	text "."
	done


SECTION "_AskCutText", ROMX
_AskCutText::
	text "This tree can be"
	line "Cut!"

	para "Want to call"
	line "Scyther?"
	done


SECTION "_SycterUsedCutText", ROMX
_SycterUsedCutText::
	text "Scyther used Cut!"
	done


SECTION "_CanCutText", ROMX
_CanCutText::
	text "This tree can be"
	line "Cut!"
	done


SECTION "_FoundItemText", ROMX
_FoundItemText::
	text "<PLAYER> found"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done


SECTION "_FoundMultipleItemsText", ROMX
_FoundMultipleItemsText::
	text "<PLAYER> found"
	line "@"
	text_decimal wItemBallQuantity, 1, 3
	text "× @"
	text_ram wStringBuffer3
	text "!"
	done


SECTION "_WhitedOutText", ROMX
_WhitedOutText::
	text "<PLAYER> is out of"
	line "useable #mon!"

	para "<PLAYER> whited"
	line "out!"
	done


SECTION "_WhitedOutToWildMonText", ROMX
_WhitedOutToWildMonText::
	text "<PLAYER> is out of"
	line "useable #mon!"

	para "<PLAYER> panicked"
	line "and dropped"
	cont "¥@"
	text_decimal hMoneyTemp, 3, 6
	text "…"

	para "<……><……><……>"
	line "<……><……><……>"

	para "<PLAYER> whited"
	line "out!"
	done


SECTION "_WhitedOutToTrainerText", ROMX
_WhitedOutToTrainerText::
	text "<PLAYER> is out of"
	line "useable #mon!"

	para "<PLAYER> paid"
	line "¥@"
	text_decimal hMoneyTemp, 3, 6
	text " to the"
	cont "winner…"

	para "<……><……><……>"
	line "<……><……><……>"

	para "<PLAYER> whited"
	line "out!"
	done


SECTION "_ItemfinderItemNearbyText", ROMX
_ItemfinderItemNearbyText::
	text "Yes! Item Finder"
	line "indicates there's"
	cont "an item nearby."
	prompt


SECTION "_ItemfinderNopeText", ROMX
_ItemfinderNopeText::
	text "Nope! Item Finder"
	line "isn't responding."
	prompt


SECTION "_PoisonFaintText", ROMX
_PoisonFaintText::
	text_ram wStringBuffer3
	text_start
	line "survived the"
	cont "poisoning!"
	prompt


SECTION "_UseSweetScentText", ROMX
_UseSweetScentText::
	text "Roselia sends out"
	line "a viney lure!"
	done


SECTION "_SweetScentNothingText", ROMX
_SweetScentNothingText::
	text "Looks like there's"
	line "nothing here…"
	done


SECTION "_SquirtbottleNothingText", ROMX
_SquirtbottleNothingText::
	text "<PLAYER> sprinkled"
	line "water."

	para "But nothing"
	line "happened…"
	done


SECTION "_UseSacredAshText", ROMX
_UseSacredAshText::
	text "<PLAYER>'s #mon"
	line "were all healed!"
	done


SECTION "_AnEggCantHoldAnItemText", ROMX
_AnEggCantHoldAnItemText::
	text "An Egg can't hold"
	line "an item."
	prompt


SECTION "_AskThrowAwayText", ROMX
_AskThrowAwayText::
	text "Throw away how"
	line "many?"
	done


SECTION "_AskQuantityThrowAwayText", ROMX
_AskQuantityThrowAwayText::
	text "Throw away @"
	text_decimal wItemQuantityChange, 1, 2
	text_start
	line "@"
	text_ram wStringBuffer2
	text "(S)?"
	done


SECTION "_ThrewAwayText", ROMX
_ThrewAwayText::
	text "Threw away"
	line "@"
	text_ram wStringBuffer2
	text "(S)."
	prompt


SECTION "_OakThisIsntTheTimeText", ROMX
_OakThisIsntTheTimeText::
	text "Neither the time"
	line "nor place…"
	prompt


SECTION "_YouDontHaveAMonText", ROMX
_YouDontHaveAMonText::
	text "You don't have a"
	line "#mon!"
	prompt


SECTION "_RegisteredItemText", ROMX
_RegisteredItemText::
	text "Registered the"
	line "@"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_UnregisteredItemText", ROMX
_UnregisteredItemText::
	text "Unregistered the"
	line "@"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_CantRegisterText", ROMX
_CantRegisterText::
	text "You can't register"
	line "that item."
	prompt


SECTION "_AskItemMoveText", ROMX
_AskItemMoveText::
	text "Move item where?"
	line "Start: Auto-sort"
	done


SECTION "_PackEmptyText", ROMX
_PackEmptyText::
	text_start
	done


SECTION "_AreYouABoyOrAreYouAGirlText", ROMX
_AreYouABoyOrAreYouAGirlText::
	text "Are you a boy?"
	line "Or are you a girl?"
	done


SECTION "Text_BattleEffectActivate", ROMX
Text_BattleEffectActivate::
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer2
	text_end


SECTION "_BattleStatWentWayUpText", ROMX
_BattleStatWentWayUpText::
	text " soared!"
	prompt


SECTION "_BattleStatWentUpText", ROMX
_BattleStatWentUpText::
	text " went up!"
	prompt


SECTION "Text_BattleFoeEffectActivate", ROMX
Text_BattleFoeEffectActivate::
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer2
	text_end


SECTION "_BattleStatSharplyFellText", ROMX
_BattleStatSharplyFellText::
	text_pause
	text "<SCROLL>plummeted!"
	prompt


SECTION "_BattleStatFellText", ROMX
_BattleStatFellText::
	text " fell!"
	prompt


SECTION "Text_BattleUser", ROMX
Text_BattleUser::
	text "<USER>@"
	text_end


SECTION "_BattleTookSunlightText", ROMX
_BattleTookSunlightText::
	text_start
	line "took in sunlight!"
	prompt


SECTION "_BattleFlewText", ROMX
_BattleFlewText::
	text_start
	line "flew up high!"
	prompt


SECTION "_BattleDugText", ROMX
_BattleDugText::
	text_start
	line "dug a hole!"
	prompt


SECTION "_BattleDoveText", ROMX
_BattleDoveText::
	text_start
	line "hid underwater!"
	prompt


SECTION "_ActorNameText", ROMX
_ActorNameText::
	text "<USER>@"
	text_end


SECTION "_UsedMoveText", ROMX
_UsedMoveText::
	text_start
	line "used @"
	text_end


SECTION "_MoveNameText", ROMX
_MoveNameText::
	text_ram wStringBuffer2
	text "!"
	done


SECTION "Text_BreedHuh", ROMX
Text_BreedHuh::
	text "Huh?"

	para "@"
	text_end


SECTION "_BreedClearboxText", ROMX
_BreedClearboxText::
	text_start
	done


SECTION "_BreedEggHatchText", ROMX
_BreedEggHatchText::
	text_ram wStringBuffer1
	text " came"
	line "out of its Egg!@"
	sound_caught_mon
	text_promptbutton
	text_end


SECTION "_BreedAskNicknameText", ROMX
_BreedAskNicknameText::
	text "Give a nickname to"
	line "@"
	text_ram wStringBuffer1
	text "?"
	done

	text "It's @"
	text_ram wBreedMon2Nickname
	text_start
	line "that was left with"
	cont "the Day-Care Lady."
	done


SECTION "_LeftWithDayCareManText", ROMX
_LeftWithDayCareManText::
	text "It's my @"
	text_ram wBreedMon1Nickname
	text "."
	done


SECTION "_LeftWithDayCareLadyText", ROMX
_LeftWithDayCareLadyText::
	text "It's my @"
	text_ram wBreedMon2Nickname
	text "."
	done


SECTION "_BreedNoInterestText", ROMX
_BreedNoInterestText::
	text "Both #mon are"
	line "incompatible."
	prompt


SECTION "_BreedShowsInterestText", ROMX
_BreedShowsInterestText::
	text "Both #mon are"
	line "compatible."
	prompt


SECTION "_EmptyMailboxText", ROMX
_EmptyMailboxText::
	text "There's no Mail"
	line "here."
	prompt


SECTION "_MailClearedPutAwayText", ROMX
_MailClearedPutAwayText::
	text "The cleared Mail"
	line "was put away."
	prompt


SECTION "_MailPackFullText", ROMX
_MailPackFullText::
	text "The Bag is full."
	prompt


SECTION "_MailMessageLostText", ROMX
_MailMessageLostText::
	text "The Mail's message"
	line "will be lost. OK?"
	done


SECTION "_MailAlreadyHoldingItemText", ROMX
_MailAlreadyHoldingItemText::
	text "It's already hold-"
	line "ing an item."
	prompt


SECTION "_MailEggText", ROMX
_MailEggText::
	text "An Egg can't hold"
	line "any Mail."
	prompt


SECTION "_MailMovedFromBoxText", ROMX
_MailMovedFromBoxText::
	text "The Mail was moved"
	line "from the Mailbox."
	prompt


SECTION "_WasSentToBillsPCText", ROMX
_WasSentToBillsPCText::
	text_ram wStringBuffer1
	text " was"
	line "sent to Bill's PC."
	prompt


SECTION "_PCGottaHavePokemonText", ROMX
_PCGottaHavePokemonText::
	text "You gotta have"
	line "#mon to call!"
	prompt


SECTION "_ContestCaughtMonText", ROMX
_ContestCaughtMonText::
	text "Caught @"
	text_ram wStringBuffer1
	text "!"
	prompt


SECTION "_ContestAskSwitchText", ROMX
_ContestAskSwitchText::
	text "Switch #mon?"
	done


SECTION "_ContestAlreadyCaughtText", ROMX
_ContestAlreadyCaughtText::
	text "You already caught"
	line "a @"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_ContestJudging_FirstPlaceText", ROMX
_ContestJudging_FirstPlaceText::
	text "This Bug-Catching"
	line "Contest winner is@"
	text_pause
	text "…"

	para "@"
	text_ram wBugContestWinnerName
	text ","
	line "who caught a"
	cont "@"
	text_ram wStringBuffer1
	text "!@"
	text_end


SECTION "_ContestJudging_FirstPlaceScoreText", ROMX
_ContestJudging_FirstPlaceScoreText::
	text_start

	para "The winning score"
	line "was @"
	text_decimal wBugContestFirstPlaceScore, 2, 3
	text " points!"
	prompt


SECTION "_ContestJudging_SecondPlaceText", ROMX
_ContestJudging_SecondPlaceText::
	text "Placing second was"
	line "@"
	text_ram wBugContestWinnerName
	text ","

	para "who caught a"
	line "@"
	text_ram wStringBuffer1
	text "!@"
	text_end


SECTION "_ContestJudging_SecondPlaceScoreText", ROMX
_ContestJudging_SecondPlaceScoreText::
	text_start

	para "The score was"
	line "@"
	text_decimal wBugContestSecondPlaceScore, 2, 3
	text " points!"
	prompt


SECTION "_ContestJudging_ThirdPlaceText", ROMX
_ContestJudging_ThirdPlaceText::
	text "Placing third was"
	line "@"
	text_ram wBugContestWinnerName
	text ","

	para "who caught a"
	line "@"
	text_ram wStringBuffer1
	text "!@"
	text_end


SECTION "_ContestJudging_ThirdPlaceScoreText", ROMX
_ContestJudging_ThirdPlaceScoreText::
	text_start

	para "The score was"
	line "@"
	text_decimal wBugContestThirdPlaceScore, 2, 3
	text " points!"
	prompt


SECTION "_MagikarpGuruMeasureText", ROMX
_MagikarpGuruMeasureText::
	text "Let me measure"
	line "that Magikarp."

	para "…Hm, it measures"
	line "@"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_KarpGuruRecordText", ROMX
_KarpGuruRecordText::
	text "Current Record"

	para "@"
	text_ram wStringBuffer1
	text " caught by"
	line "@"
	text_ram wMagikarpRecordHoldersName
	text_promptbutton
	text_end


SECTION "_CaughtAskNicknameText", ROMX
_CaughtAskNicknameText::
	text "Give a nickname to"
	line "the @"
	text_ram wStringBuffer1
	text " you"
	cont "received?"
	done


SECTION "_PokecenterPCCantUseText", ROMX
_PokecenterPCCantUseText::
	text "Bzzzzt! You must"
	line "have a #mon to"
	cont "use this!"
	prompt


SECTION "_PlayersPCAskWhatDoText", ROMX
_PlayersPCAskWhatDoText::
	text "What do you want"
	line "to do?"
	done


SECTION "_PlayersPCHowManyWithdrawText", ROMX
_PlayersPCHowManyWithdrawText::
	text "How many do you"
	line "want to withdraw?"
	done


SECTION "_PlayersPCWithdrewItemsText", ROMX
_PlayersPCWithdrewItemsText::
	text "Withdrew @"
	text_decimal wItemQuantityChange, 1, 2
	text_start
	line "@"
	text_ram wStringBuffer2
	text "(S)."
	prompt


SECTION "_PlayersPCNoRoomWithdrawText", ROMX
_PlayersPCNoRoomWithdrawText::
	text "There's no room"
	line "for more items."
	prompt


SECTION "_PlayersPCNoItemsText", ROMX
_PlayersPCNoItemsText::
	text "No items here!"
	prompt


SECTION "_CantDepositText", ROMX
_CantDepositText::
	text "TM/HM or Key Items"
	line "can't be deposited."
	prompt


SECTION "_PlayersPCHowManyDepositText", ROMX
_PlayersPCHowManyDepositText::
	text "How many do you"
	line "want to deposit?"
	done


SECTION "_PlayersPCDepositItemsText", ROMX
_PlayersPCDepositItemsText::
	text "Deposited @"
	text_decimal wItemQuantityChange, 1, 2
	text_start
	line "@"
	text_ram wStringBuffer2
	text "(S)."
	prompt


SECTION "_PlayersPCNoRoomDepositText", ROMX
_PlayersPCNoRoomDepositText::
	text "There's no room to"
	line "store items."
	prompt


SECTION "_PocketPCNoSignalText", ROMX
_PocketPCNoSignalText::
	text "Bzzzzt!"

	para "There is no"
	line "signal!"

	para "The PC cannot be"
	line "accessed!"
	done


SECTION "_HealedPartyShuttingDownText", ROMX
_HealedPartyShuttingDownText::
	text "<PLAYER>'s Party"
	line "was fully healed!"
	roll "…shutting down…"
	done


SECTION "_PokecenterPCWhoseText", ROMX
_PokecenterPCWhoseText::
	text "Access whose PC?"
	done


SECTION "_OakPCText1", ROMX
_OakPCText1::
	text "Rate #dex?"
	done


SECTION "_OakPCText2", ROMX
_OakPCText2::
	text "Current #dex"
	line "completion level:"
	prompt


SECTION "_OakPCText3", ROMX
_OakPCText3::
	text_ram wStringBuffer3
	text " #mon seen"
	line "@"
	text_ram wStringBuffer4
	text " #mon owned"

	para "Prof.Oak's"
	line "Rating:"
	done


SECTION "_OakRating01", ROMX
_OakRating01::
	text "Look for #mon"
	line "in grassy areas!"
	done


SECTION "_OakRating02", ROMX
_OakRating02::
	text "Good. I see you"
	line "understand how to"
	cont "use # Balls."
	done


SECTION "_OakRating03", ROMX
_OakRating03::
	text "You're getting"
	line "good at this."

	para "But you have a"
	line "long way to go."
	done


SECTION "_OakRating04", ROMX
_OakRating04::
	text "You need to fill"
	line "up the #dex."

	para "Catch different"
	line "kinds of #mon!"
	done


SECTION "_OakRating05", ROMX
_OakRating05::
	text "You're trying--I"
	line "can see that."

	para "Your #dex is"
	line "coming together."
	done


SECTION "_OakRating06", ROMX
_OakRating06::
	text "To evolve, some"
	line "#mon grow,"

	para "others use the"
	line "effects of Stones."
	done


SECTION "_OakRating07", ROMX
_OakRating07::
	text "Have you gotten a"
	line "fishing Rod? You"

	para "can catch #mon"
	line "by fishing."
	done


SECTION "_OakRating08", ROMX
_OakRating08::
	text "Excellent! You"
	line "seem to like col-"
	cont "lecting things!"
	done


SECTION "_OakRating09", ROMX
_OakRating09::
	text "Some #mon only"
	line "appear during"

	para "certain times of"
	line "the day."
	done


SECTION "_OakRating10", ROMX
_OakRating10::
	text "Your #dex is"
	line "filling up. Keep"
	cont "up the good work!"
	done


SECTION "_OakRating11", ROMX
_OakRating11::
	text "I'm impressed."
	line "You're evolving"

	para "#mon, not just"
	line "catching them."
	done


SECTION "_OakRating12", ROMX
_OakRating12::
	text "Have you met Kurt?"
	line "His custom Balls"
	cont "should help."
	done


SECTION "_OakRating13", ROMX
_OakRating13::
	text "Wow. You've found"
	line "more #mon than"

	para "the last #dex"
	line "research project."
	done


SECTION "_OakRating14", ROMX
_OakRating14::
	text "Are you trading"
	line "your #mon?"

	para "It's tough to do"
	line "this alone!"
	done


SECTION "_OakRating15", ROMX
_OakRating15::
	text "Wow! You've hit"
	line "200! Your #dex"
	cont "is looking great!"
	done


SECTION "_OakRating16", ROMX
_OakRating16::
	text "You've found so"
	line "many #mon!"

	para "You've really"
	line "helped my studies!"
	done


SECTION "_OakRating17", ROMX
_OakRating17::
	text "Magnificent! You"
	line "could become a"

	para "#mon professor"
	line "right now!"
	done


SECTION "_OakRating18", ROMX
_OakRating18::
	text "Your #dex is"
	line "amazing! You're"

	para "ready to turn"
	line "professional!"
	done


SECTION "_OakRating19", ROMX
_OakRating19::
	text "Whoa! A perfect"
	line "#dex! I've"

	para "dreamt about this!"
	line "Congratulations!"
	done


SECTION "_MemoryGamePayoutText", ROMX
_MemoryGamePayoutText::
	text " ! @"
	text_decimal wStringBuffer2, 1, 2
	text " Coin(s)!"
	done


SECTION "_MemoryGameDarnText", ROMX
_MemoryGameDarnText::
	text "Darn…"
	done


SECTION "_MemoryGameGameOverText", ROMX
_MemoryGameGameOverText::
	text "Game over!"
	done


SECTION "_MemoryGameExtraTryText", ROMX
_MemoryGameExtraTryText::
	text " ! An extra"
	line "try!"
	done


SECTION "_StartMenuContestEndText", ROMX
_StartMenuContestEndText::
	text "Would you like to"
	line "end the Contest?"
	done


SECTION "_GrandGauntletGiveUpConfirmText1", ROMX
_GrandGauntletGiveUpConfirmText1::
	text "Give up on this"
	line "run?"

	para "Your progress, the"
	line "team and the Dun-"
	cont "geon Bag will be"
	cont "lost."

	para "Are you sure?"
	done


SECTION "_GrandGauntletGiveUpConfirmText3", ROMX
_GrandGauntletGiveUpConfirmText3::
	text "This can't be un-"
	line "done! Give up???"
	done


SECTION "_ItemsTossOutHowManyText", ROMX
_ItemsTossOutHowManyText::
	text "Toss out how many"
	line "@"
	text_ram wStringBuffer2
	text "(S)?"
	done


SECTION "_ItemsThrowAwayText", ROMX
_ItemsThrowAwayText::
	text "Throw away @"
	text_decimal wItemQuantityChange, 1, 2
	text_start
	line "@"
	text_ram wStringBuffer2
	text "(S)?"
	done


SECTION "_ItemsDiscardedText", ROMX
_ItemsDiscardedText::
	text "Discarded"
	line "@"
	text_ram wStringBuffer1
	text "(S)."
	prompt


SECTION "_ItemsTooImportantText", ROMX
_ItemsTooImportantText::
	text "That's too impor-"
	line "tant to toss out!"
	prompt


SECTION "_ItemsOakWarningText", ROMX
_ItemsOakWarningText::
	text "Neither the time"
	line "nor place…"
	done


SECTION "_PokemonSwapItemText", ROMX
_PokemonSwapItemText::
	text "Took @"
	text_ram wMonOrItemNameBuffer
	text "'s"
	line "@"
	text_ram wStringBuffer1
	text " and"

	para "made it hold"
	line "@"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_PokemonHoldItemText", ROMX
_PokemonHoldItemText::
	text "Made @"
	text_ram wMonOrItemNameBuffer
	text_start
	line "hold @"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_PokemonRemoveMailText", ROMX
_PokemonRemoveMailText::
	text "Please remove the"
	line "Mail first."
	prompt


SECTION "_PokemonNotHoldingText", ROMX
_PokemonNotHoldingText::
	text_ram wMonOrItemNameBuffer
	text " isn't"
	line "holding anything."
	prompt


SECTION "_ItemStorageFullText", ROMX
_ItemStorageFullText::
	text "Item storage space"
	line "full."
	prompt


SECTION "_PokemonTookItemText", ROMX
_PokemonTookItemText::
	text "Took @"
	text_ram wStringBuffer1
	text_start
	line "from @"
	text_ram wMonOrItemNameBuffer
	text "."
	prompt


SECTION "_PokemonAskSwapItemText", ROMX
_PokemonAskSwapItemText::
	text_ram wMonOrItemNameBuffer
	text " is"
	line "already holding"

	para "@"
	text_ram wStringBuffer1
	text "."
	line "Switch items?"
	done


SECTION "_ItemCantHeldText", ROMX
_ItemCantHeldText::
	text "This item can't be"
	line "held."
	prompt


SECTION "_CantPlaceMailInStorageText", ROMX
_CantPlaceMailInStorageText::
	text "Can't place Mail in"
	line "storage."
	prompt


SECTION "_MailLoseMessageText", ROMX
_MailLoseMessageText::
	text "The Mail will lose"
	line "its message. OK?"
	done


SECTION "_MailDetachedText", ROMX
_MailDetachedText::
	text "Mail detached from"
	line "@"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_MailNoSpaceText", ROMX
_MailNoSpaceText::
	text "There's no space"
	line "for removing Mail."
	prompt


SECTION "_MailAskSendToPCText", ROMX
_MailAskSendToPCText::
	text "Send the removed"
	line "Mail to your PC?"
	done


SECTION "_MailboxFullText", ROMX
_MailboxFullText::
	text "Your PC's Mailbox"
	line "is full."
	prompt


SECTION "_MailSentToPCText", ROMX
_MailSentToPCText::
	text "The Mail was sent"
	line "to your PC."
	prompt


SECTION "_PokemonNotEnoughHPText", ROMX
_PokemonNotEnoughHPText::
	text "Not enough HP!"
	prompt


SECTION "_MayRegisterItemText", ROMX
_MayRegisterItemText::
	text "Up to four items"
	line "in your Bag may be"

	para "registered for use"
	line "on Select Button."
	done


SECTION "_OakText1", ROMX
_OakText1::
	text "Hello! Sorry to"
	line "keep you waiting!"

	para "Welcome to the"
	line "world of #mon!"

	para "My name is Oak."

	para "People call me the"
	line "#mon Prof."
	prompt


SECTION "_OakText2", ROMX
_OakText2::
	text "This world is in-"
	line "habited by crea-"
	cont "tures that we call"
	cont "#mon.@"
	text_end


SECTION "_OakText3", ROMX
_OakText3::
	text_promptbutton
	text_end


SECTION "_OakText4", ROMX
_OakText4::
	text "People and #mon"
	line "live together by"

	para "supporting each"
	line "other."

	para "Some people play"
	line "with #mon, some"
	cont "battle with them."
	prompt


SECTION "_OakText4Min", ROMX
_OakText4Min::
	text "We work and live"
	line "together…"
	prompt


SECTION "_OakText5", ROMX
_OakText5::
	text "But we don't know"
	line "everything about"
	cont "#mon yet."

	para "There are still"
	line "many mysteries to"
	cont "solve."

	para "That's why I study"
	line "#mon every day."
	prompt


SECTION "_OakText5Min", ROMX
_OakText5Min::
	text "Alright…"
	prompt


SECTION "_AboutText", ROMX
_AboutText::
	text "This is a Johto"
	line "only region game."

	para "You many do what-"
	line "ever you want,"

	para "whenever you want,"
	line "or nothing at all."

	para "A Generation Two"
	line "#mon experience"

	para "with QOL features,"
	line "collecting all"
	
	para "#mon infinitely"
	line "in one save file,"
	
	para "increased replay"
	line "value; especially"
	cont "in the post game."
	prompt
