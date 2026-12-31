SECTION "_OakText6", ROMX
_OakText6::
	text "Now, what did you"
	line "say your name was?"
	prompt


SECTION "_OakText6Min", ROMX
_OakText6Min::
	text "Name?"
	prompt


SECTION "_OakText7", ROMX
_OakText7::
	text "<PLAYER>, are you"
	line "ready?"

	para "Your very own"
	line "#mon story is"
	cont "about to unfold."

	para "You'll face fun"
	line "times and tough"
	cont "challenges."

	para "A world of dreams"
	line "and adventures"

	para "with #mon"
	line "awaits! Let's go!"

	para "I'll be seeing you"
	line "later!"
	done


SECTION "_OakText7Min", ROMX
_OakText7Min::
	text "I'll be seeing you"
	line "later!"
	prompt


SECTION "_ClockSetWithControlPadText", ROMX
_ClockSetWithControlPadText::
	text "  Please set the"
	line "   clock's time."
	done


SECTION "_ClockIsThisOKText", ROMX
_ClockIsThisOKText::
	text "Is this OK?"
	done


SECTION "_LinkTimeoutText", ROMX
_LinkTimeoutText::
	text "Too much time has"
	line "elapsed. Please"
	cont "try again."
	prompt


SECTION "_LinkTradeCantBattleText", ROMX
_LinkTradeCantBattleText::
	text "If you trade that"
	line "#mon, you won't"
	cont "be able to battle."
	prompt


SECTION "_LinkAbnormalMonText", ROMX
_LinkAbnormalMonText::
	text "Your friend's"
	line "@"
	text_ram wStringBuffer1
	text " appears"
	cont "to be abnormal!"
	prompt


SECTION "_LinkAskTradeForText", ROMX
_LinkAskTradeForText::
	text "Trade @"
	text_ram wBufferTrademonNickname
	text_start
	line "for @"
	text_ram wStringBuffer1
	text "?"
	done


SECTION "_SavedTheGameText", ROMX
_SavedTheGameText::
	text "<PLAYER> saved"
	line "the game."
	done


SECTION "_AnotherSaveFileText", ROMX
_AnotherSaveFileText::
	text "Another save file"
	line "exists! Overwrite?"
	done


SECTION "_AreYouReallyReallySureText", ROMX
_AreYouReallyReallySureText::
	text "Are you really,"
	line "REALLY sure??"
	done


SECTION "_ThisCantBeUndoneText", ROMX
_ThisCantBeUndoneText::
	text "This can't be un-"
	line "done! Overwrite???"
	done


SECTION "_SaveFileCorruptedText", ROMX
_SaveFileCorruptedText::
	text "The save file is"
	line "corrupted!"
	prompt


SECTION "_WindowPoppingErrorText", ROMX
_WindowPoppingErrorText::
	text "No windows avail-"
	line "able for popping."
	done


SECTION "_ObjectEventText", ROMX
_ObjectEventText::
	text "Object event"
	done


SECTION "_ReceivedItemsText", ROMX
_ReceivedItemsText::
	text "<PLAYER> got"
	line "@"
	text_decimal wItemQuantityChange, 1, 2
	text "× @"
	text_ram wStringBuffer4
	text "."
	done


SECTION "_ReceivedItemText", ROMX
_ReceivedItemText::
	text "<PLAYER> got"
	line "@"
	text_ram wStringBuffer4
	text "."
	done


SECTION "_PutItemInPocketText", ROMX
_PutItemInPocketText::
	text "<PLAYER> put the"
	line "@"
	text_ram wStringBuffer1
	text " in"
	cont "the @"
	text_ram wStringBuffer3
	text "."
	prompt


SECTION "_PocketIsFullText", ROMX
_PocketIsFullText::
	text "The @"
	text_ram wStringBuffer3
	text_start
	line "is full…"
	done


SECTION "_SeerSeeAllText", ROMX
_SeerSeeAllText::
	text "I see all."
	line "I know all…"

	para "Certainly, I know"
	line "of your #mon!"
	done


SECTION "_SeerCantTellAThingText", ROMX
_SeerCantTellAThingText::
	text "Whaaaat? I can't"
	line "tell a thing!"

	para "How could I not"
	line "know of this?"
	done


SECTION "_SeerNameLocationText", ROMX
_SeerNameLocationText::
	text "Hm… I see you met"
	line "@"
	text_ram wSeerNickname
	text " here:"
	cont "@"
	text_ram wSeerCaughtLocation
	text "!"
	prompt


SECTION "_SeerTimeLevelText", ROMX
_SeerTimeLevelText::
	text "The time was"
	line "@"
	text_ram wSeerTimeOfDay
	text "!"

	para "Its level was @"
	text_ram wSeerCaughtLevelString
	text "!"

	para "Am I good or what?"
	prompt


SECTION "_SeerTradeText", ROMX
_SeerTradeText::
	text "Hm… @"
	text_ram wSeerNickname
	text_start
	line "came from @"
	text_ram wSeerOT
	text_start
	cont "in a trade?"

	para "@"
	text_ram wSeerCaughtLocation
	text_start
	line "was where @"
	text_ram wSeerOT
	text_start
	cont "met @"
	text_ram wSeerNickname
	text "!"
	prompt


SECTION "_SeerNoLocationText", ROMX
_SeerNoLocationText::
	text "What!? Incredible!"

	para "I don't understand"
	line "how, but it is"

	para "incredible!"
	line "You are special."

	para "I can't tell where"
	line "you met it, but it"
	cont "was at level @"
	text_ram wSeerCaughtLevelString
	text "."

	para "Am I good or what?"
	prompt


SECTION "_SeerEggText", ROMX
_SeerEggText::
	text "Hey!"

	para "That's an Egg!"

	para "You can't say that"
	line "you've met it yet…"
	done


SECTION "_SeerDoNothingText", ROMX
_SeerDoNothingText::
	text "Fufufu! I saw that"
	line "you'd do nothing!"
	done


SECTION "_SeerMoreCareText", ROMX
_SeerMoreCareText::
	text "Incidentally…"

	para "It would be wise"
	line "to raise your"

	para "#mon with a"
	line "little more care."
	done


SECTION "_SeerMoreConfidentText", ROMX
_SeerMoreConfidentText::
	text "Incidentally…"

	para "It seems to have"
	line "grown a little."

	para "@"
	text_ram wSeerNickname
	text " seems"
	line "to be becoming"
	cont "more confident."
	done


SECTION "_SeerMuchStrengthText", ROMX
_SeerMuchStrengthText::
	text "Incidentally…"

	para "@"
	text_ram wSeerNickname
	text " has"
	line "grown. It's gained"
	cont "much strength."
	done


SECTION "_SeerMightyText", ROMX
_SeerMightyText::
	text "Incidentally…"

	para "It certainly has"
	line "grown mighty!"

	para "This @"
	text_ram wSeerNickname
	text_start
	line "must have come"

	para "through numerous"
	line "#mon battles."

	para "It looks brimming"
	line "with confidence."
	done


SECTION "_SeerImpressedText", ROMX
_SeerImpressedText::
	text "Incidentally…"

	para "I'm impressed by"
	line "your dedication."

	para "It's been a long"
	line "time since I've"

	para "seen a #mon as"
	line "mighty as this"
	cont "@"
	text_ram wSeerNickname
	text "."

	para "I'm sure that"
	line "seeing @"
	text_ram wSeerNickname
	text_start

	para "in battle would"
	line "excite anyone."
	done


SECTION "_CongratulationsYourPokemonText", ROMX
_CongratulationsYourPokemonText::
	text "Congratulations!"
	line "Your @"
	text_ram wStringBuffer2
	text_end


SECTION "_EvolvedIntoText", ROMX
_EvolvedIntoText::
	text_start

	para "evolved into"
	line "@"
	text_ram wStringBuffer1
	text "!"
	done


SECTION "_StoppedEvolvingText", ROMX
_StoppedEvolvingText::
	text "Huh? @"
	text_ram wStringBuffer2
	text_start
	line "stopped evolving!"
	prompt


SECTION "_EvolvingText", ROMX
_EvolvingText::
	text "What? @"
	text_ram wStringBuffer2
	text_start
	line "is evolving!"
	done


SECTION "_MartHowManyText", ROMX
_MartHowManyText::
	text "How many?"
	done


SECTION "_MartFinalPriceText", ROMX
_MartFinalPriceText::
	text_decimal wItemQuantityChange, 1, 2
	text " @"
	text_ram wStringBuffer2
	text "(S)"
	line "will be ¥@"
	text_decimal hMoneyTemp, 3, 6
	text "."
	done


SECTION "_BPMartFinalPriceText", ROMX
_BPMartFinalPriceText::
	text_decimal wItemQuantityChange, 1, 2
	text " @"
	text_ram wStringBuffer2
	text "(S)"
	line "will be @"
	text_decimal hMoneyTemp, 3, 7
	text "BP."
	done


SECTION "_BPMartNoBPText", ROMX
_BPMartNoBPText::
	text "You don't have"
	line "enough BP."
	done


SECTION "_HerbShopLadyIntroText", ROMX
_HerbShopLadyIntroText::
	text "Hello, dear."

	para "I sell inexpensive"
	line "herbal medicine."

	para "They're good, but"
	line "a trifle bitter."

	para "Your #mon may"
	line "not like them."

	para "Hehehehe…"
	done


SECTION "_HerbalLadyHowManyText", ROMX
_HerbalLadyHowManyText::
	text "How many?"
	done


SECTION "_HerbalLadyFinalPriceText", ROMX
_HerbalLadyFinalPriceText::
	text_decimal wItemQuantityChange, 1, 2
	text " @"
	text_ram wStringBuffer2
	text "(S)"
	line "will be ¥@"
	text_decimal hMoneyTemp, 3, 6
	text "."
	done


SECTION "_HerbalLadyThanksText", ROMX
_HerbalLadyThanksText::
	text "Thank you, dear."
	line "Hehehehe…"
	done


SECTION "_HerbalLadyPackFullText", ROMX
_HerbalLadyPackFullText::
	text "Oh? Your Bag is"
	line "full, dear."
	done


SECTION "_HerbalLadyNoMoneyText", ROMX
_HerbalLadyNoMoneyText::
	text "Hehehe… You don't"
	line "have the money."
	done


SECTION "_HerbalLadyComeAgainText", ROMX
_HerbalLadyComeAgainText::
	text "Come again, dear."
	line "Hehehehe…"
	done


SECTION "_BargainShopIntroText", ROMX
_BargainShopIntroText::
	text "Hiya! Care to see"
	line "some bargains?"

	para "I sell rare items"
	line "that nobody else"

	para "carries--but only"
	line "one of each item."
	done


SECTION "_BargainShopFinalPriceText", ROMX
_BargainShopFinalPriceText::
	text_ram wStringBuffer2
	text " costs"
	line "¥@"
	text_decimal hMoneyTemp, 3, 6
	text ". Want it?"
	done


SECTION "_BargainShopThanksText", ROMX
_BargainShopThanksText::
	text "Thanks."
	done


SECTION "_BargainShopPackFullText", ROMX
_BargainShopPackFullText::
	text "Uh-oh, your Bag"
	line "is chock-full."
	done


SECTION "_BargainShopSoldOutText", ROMX
_BargainShopSoldOutText::
	text "You bought that"
	line "already. I'm all"
	cont "sold out of it."
	done


SECTION "_BargainShopNoFundsText", ROMX
_BargainShopNoFundsText::
	text "Uh-oh, you're"
	line "short on funds."
	done


SECTION "_BargainShopComeAgainText", ROMX
_BargainShopComeAgainText::
	text "Come by again"
	line "sometime."
	done


SECTION "_PharmacyIntroText", ROMX
_PharmacyIntroText::
	text "What's up? Need"
	line "some medicine?"
	done


SECTION "_PharmacyHowManyText", ROMX
_PharmacyHowManyText::
	text "How many?"
	done


SECTION "_PharmacyFinalPriceText", ROMX
_PharmacyFinalPriceText::
	text_decimal wItemQuantityChange, 1, 2
	text " @"
	text_ram wStringBuffer2
	text "(S)"
	line "will cost ¥@"
	text_decimal hMoneyTemp, 3, 6
	text "."
	done


SECTION "_PharmacyThanksText", ROMX
_PharmacyThanksText::
	text "Thanks much!"
	done


SECTION "_PharmacyPackFullText", ROMX
_PharmacyPackFullText::
	text "You don't have any"
	line "more space."
	done


SECTION "_PharmacyNoMoneyText", ROMX
_PharmacyNoMoneyText::
	text "Huh? That's not"
	line "enough money."
	done


SECTION "_PharmacyComeAgainText", ROMX
_PharmacyComeAgainText::
	text "All right."
	line "See you around."
	done


SECTION "_MartSellHowManyText", ROMX
_MartSellHowManyText::
	text "How many?"
	done


SECTION "_MartSellPriceText", ROMX
_MartSellPriceText::
	text "I can pay you"
	line "¥@"
	text_decimal hMoneyTemp, 3, 6
	text "."

	para "Is that OK?"
	done


SECTION "_MartWelcomeText", ROMX
_MartWelcomeText::
	text "Welcome! How may I"
	line "help you?"
	done


SECTION "_MartThanksText", ROMX
_MartThanksText::
	text "Here you are."
	line "Thank you!"
	done


SECTION "_MartPremierBallText", ROMX
_MartPremierBallText::
	text "You also get a"
	line "Premier Ball as"
	cont "an added bonus."
	done


SECTION "_MartNoMoneyText", ROMX
_MartNoMoneyText::
	text "You don't have"
	line "enough money."
	done


SECTION "_MartPackFullText", ROMX
_MartPackFullText::
	text "You can't carry"
	line "any more items."
	done


SECTION "_MartCantBuyText", ROMX
_MartCantBuyText::
	text "TM/HM or Key Items"
	line "can't be sold."
	prompt


SECTION "_MartComeAgainText", ROMX
_MartComeAgainText::
	text "Please come again!"
	done


SECTION "_MartAskMoreText", ROMX
_MartAskMoreText::
	text "Can I do anything"
	line "else for you?"
	done


SECTION "_MartBoughtText", ROMX
_MartBoughtText::
	text "Got ¥@"
	text_decimal hMoneyTemp, 3, 6
	text " for"
	line "@"
	text_ram wStringBuffer2
	text "(S)."
	done


SECTION "_SlotsBetHowManyCoinsText", ROMX
_SlotsBetHowManyCoinsText::
	text "Bet how many"
	line "coins?"
	done


SECTION "_SlotsStartText", ROMX
_SlotsStartText::
	text "Start!"
	done


SECTION "_SlotsNotEnoughCoinsText", ROMX
_SlotsNotEnoughCoinsText::
	text "Not enough"
	line "coins."
	prompt


SECTION "_SlotsRanOutOfCoinsText", ROMX
_SlotsRanOutOfCoinsText::
	text "Darn… Ran out of"
	line "coins…"
	done


SECTION "_SlotsPlayAgainText", ROMX
_SlotsPlayAgainText::
	text "Play again?"
	done


SECTION "_SlotsLinedUpText", ROMX
_SlotsLinedUpText::
	text "lined up!"
	line "Won @"
	text_ram wStringBuffer2
	text " coins!"
	done


SECTION "_SlotsDarnText", ROMX
_SlotsDarnText::
	text "Darn!"
	done


SECTION "_PhoneWrongNumberText", ROMX
_PhoneWrongNumberText::
	text "Huh? Sorry, wrong"
	line "number!"
	done


SECTION "_PhoneClickText", ROMX
_PhoneClickText::
	text "Click!"
	done


SECTION "_PhoneEllipseText", ROMX
_PhoneEllipseText::
	text "<……>"
	done


SECTION "_PhoneOutOfAreaText", ROMX
_PhoneOutOfAreaText::
	text "That number is out"
	line "of the area."
	done


SECTION "_PhoneJustTalkToThemText", ROMX
_PhoneJustTalkToThemText::
	text "Just go talk to"
	line "that person!"
	done


SECTION "_ClearAllSaveDataText", ROMX
_ClearAllSaveDataText::
	text "Clear all save"
	line "data?"
	done


SECTION "_LearnedMoveText", ROMX
_LearnedMoveText::
	text_ram wMonOrItemNameBuffer
	text " learned"
	line "@"
	text_ram wStringBuffer2
	text "!@"
	sound_dex_fanfare_50_79
	text_promptbutton
	text_end


SECTION "_StopLearningMoveText", ROMX
_StopLearningMoveText::
	text "Stop learning"
	line "@"
	text_ram wStringBuffer2
	text "?"
	done


SECTION "_TryingToLearnText", ROMX
_TryingToLearnText::
	text_ram wMonOrItemNameBuffer
	text " is"
	line "trying to learn"
	cont "@"
	text_ram wStringBuffer2
	text "!"
	para "Choose a move to"
	line "replace."
	prompt


SECTION "Text_MoveForgetCount", ROMX
Text_MoveForgetCount::
	text "1, 2 and…@"
	text_pause
	text_end


SECTION "_MoveForgotText", ROMX
_MoveForgotText::
	text " Poof!@"
	text_pause
	text_start

	para "@"
	text_ram wMonOrItemNameBuffer
	text " forgot"
	line "@"
	text_ram wStringBuffer1
	text "."

	para "And…"
	prompt


SECTION "_CardFlipPlayWithThreeCoinsText", ROMX
_CardFlipPlayWithThreeCoinsText::
	text "Play with three"
	line "coins?"
	done


SECTION "_CardFlipNotEnoughCoinsText", ROMX
_CardFlipNotEnoughCoinsText::
	text "Not enough coins…"
	prompt


SECTION "_CardFlipChooseACardText", ROMX
_CardFlipChooseACardText::
	text "Choose a card."
	done


SECTION "_CardFlipPlaceYourBetText", ROMX
_CardFlipPlaceYourBetText::
	text "Place your bet."
	done


SECTION "_CardFlipPlayAgainText", ROMX
_CardFlipPlayAgainText::
	text "Want to play"
	line "again?"
	done


SECTION "_CardFlipShuffledText", ROMX
_CardFlipShuffledText::
	text "The cards have"
	line "been shuffled."
	prompt


SECTION "_CardFlipYeahText", ROMX
_CardFlipYeahText::
	text "Yeah!"
	done


SECTION "_CardFlipDarnText", ROMX
_CardFlipDarnText::
	text "Darn…"
	done


SECTION "_GearTodayText", ROMX
_GearTodayText::
	text_today
	text_end


SECTION "_GearEllipseText", ROMX
_GearEllipseText::
	text "<……>"
	done


SECTION "_GearOutOfServiceText", ROMX
_GearOutOfServiceText::
	text "You're out of the"
	line "service area."
	prompt


SECTION "_PokegearAskWhoCallText", ROMX
_PokegearAskWhoCallText::
	text "Whom do you want"
	line "to call?"
	done


SECTION "_PokegearPressButtonText", ROMX
_PokegearPressButtonText::
	text "A: Sets Time"
	line "B: Exits #Gear"
	done


SECTION "_PokegearAskDeleteText", ROMX
_PokegearAskDeleteText::
	text "Delete this stored"
	line "phone number?"
	done


SECTION "_BuenaAskWhichPrizeText", ROMX
_BuenaAskWhichPrizeText::
	text "Which prize would"
	line "you like?"
	done


SECTION "_BuenaIsThatRightText", ROMX
_BuenaIsThatRightText::
	text_ram wStringBuffer1
	text "?"
	line "Is that right?"
	done


SECTION "_BuenaHereYouGoText", ROMX
_BuenaHereYouGoText::
	text "Here you go!"

	para ""
	done


SECTION "_BuenaNotEnoughPointsText", ROMX
_BuenaNotEnoughPointsText::
	text "You don't have"
	line "enough points."

	para ""
	done


SECTION "_BuenaNoRoomText", ROMX
_BuenaNoRoomText::
	text "You have no room"
	line "for it."

	para ""
	done


SECTION "_BuenaComeAgainText", ROMX
_BuenaComeAgainText::
	text "Oh. Please come"
	line "back again!"
	done


SECTION "_BallBrokeFreeText", ROMX
_BallBrokeFreeText::
	text "Oh no! The #mon"
	line "broke free!"
	prompt


SECTION "_BallAppearedCaughtText", ROMX
_BallAppearedCaughtText::
	text "Aww! It appeared"
	line "to be caught!"
	prompt


SECTION "_BallAlmostHadItText", ROMX
_BallAlmostHadItText::
	text "Aargh!"
	line "Almost had it!"
	prompt


SECTION "_BallSoCloseText", ROMX
_BallSoCloseText::
	text "Shoot! It was so"
	line "close too!"
	prompt


SECTION "_BallTooStrongText", ROMX
_BallTooStrongText::
	text "Above party level!"
	line "Can't capture it!"
	prompt


SECTION "_BallWontWorkText", ROMX
_BallWontWorkText::
	text "It's too powerful!"
	line "The Ball failed!"
	prompt


SECTION "Text_BallCaught", ROMX
Text_BallCaught::
	text "Gotcha! @"
	text_ram wEnemyMonNickname
	text_start
	line "was caught!@"
	sound_caught_mon
	text_end


SECTION "_WaitButtonText", ROMX
_WaitButtonText::
	text_promptbutton
	text_end


SECTION "_BallSentToPCText", ROMX
_BallSentToPCText::
	text_ram wMonOrItemNameBuffer
	text " was"
	line "sent to @"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_NewDexDataText", ROMX
_NewDexDataText::
	text_ram wEnemyMonNickname
	text "'s data"
	line "was newly added to"
	cont "the #dex.@"
	sound_slot_machine_start
	text_promptbutton
	text_end


SECTION "_AskGiveNicknameText", ROMX
_AskGiveNicknameText::
	text "Give a nickname to"
	line "@"
	text_ram wStringBuffer1
	text "?"
	done


SECTION "_ItemStatRoseText", ROMX
_ItemStatRoseText::
	text_ram wStringBuffer1
	text "'s"
	line "@"
	text_ram wStringBuffer2
	text " rose."
	prompt


SECTION "_ItemCantUseOnMonText", ROMX
_ItemCantUseOnMonText::
	text "That can't be used"
	line "on this #mon."
	prompt


SECTION "_RepelUsedEarlierIsStillInEffectText", ROMX
_RepelUsedEarlierIsStillInEffectText::
	text "The Repel used"
	line "earlier is still"
	cont "in effect."
	prompt


SECTION "_BlueCardBalanceText", ROMX
_BlueCardBalanceText::
	text "You now have"
	line "@"
	text_decimal wBlueCardBalance, 1, 2
	text " points."
	done


SECTION "_CoinCaseCountText", ROMX
_CoinCaseCountText::
	text "Coins:"
	line "@"
	text_decimal wCoins, 2, 4
	text_end


SECTION "_RaiseThePPOfWhichMoveText", ROMX
_RaiseThePPOfWhichMoveText::
	text "Raise the PP of"
	line "which move?"
	done


SECTION "_RestoreThePPOfWhichMoveText", ROMX
_RestoreThePPOfWhichMoveText::
	text "Restore the PP of"
	line "which move?"
	done


SECTION "_PPIsMaxedOutText", ROMX
_PPIsMaxedOutText::
	text_ram wStringBuffer2
	text "'s PP"
	line "is maxed out."
	prompt


SECTION "_PPsIncreasedText", ROMX
_PPsIncreasedText::
	text_ram wStringBuffer2
	text "'s PP"
	line "increased."
	prompt


SECTION "_PPsMaximizedText", ROMX
_PPsMaximizedText::
	text_ram wStringBuffer2
	text "'s PP"
	line "maximized."
	prompt


SECTION "_PPRestoredText", ROMX
_PPRestoredText::
	text "PP was restored."
	prompt


SECTION "_ItemLooksBitterText", ROMX
_ItemLooksBitterText::
	text "It looks bitter…"
	prompt


SECTION "_ItemCantUseOnEggText", ROMX
_ItemCantUseOnEggText::
	text "That can't be used"
	line "on an Egg."
	prompt


SECTION "_ItemWontHaveEffectText", ROMX
_ItemWontHaveEffectText::
	text "It won't have any"
	line "effect."
	prompt


SECTION "_CurBoxFullText", ROMX
_CurBoxFullText::
	text "@"
	text_ram wStringBuffer1
	text " is full."
	prompt


SECTION "_StorageFullText", ROMX
_StorageFullText::
	text "The Storage System"
	line "is full. That"
	cont "can't be used now."
	prompt


SECTION "_ItemUsedText", ROMX
_ItemUsedText::
	text "<PLAYER> used the@"
	text_low
	text_ram wStringBuffer2
	text "."
	done


SECTION "_KnowsMoveText", ROMX
_KnowsMoveText::
	text_ram wStringBuffer1
	text " knows"
	line "@"
	text_ram wStringBuffer2
	text "."
	prompt


SECTION "_MoveKnowsOneText", ROMX
_MoveKnowsOneText::
	text "That #mon knows"
	line "only one move."
	prompt


SECTION "_AskDeleteMoveText", ROMX
_AskDeleteMoveText::
	text "Oh, make it forget"
	line "@"
	text_ram wStringBuffer1
	text "?"
	done


SECTION "_DeleterForgotMoveText", ROMX
_DeleterForgotMoveText::
	text "Done! Your #mon"
	line "forgot the move."
	prompt


SECTION "_DeleterEggText", ROMX
_DeleterEggText::
	text "An Egg doesn't"
	line "know any moves!"
	prompt


SECTION "_DeleterNoComeAgainText", ROMX
_DeleterNoComeAgainText::
	text "Come visit us any-"
	line "time."
	done


SECTION "_DeleterAskWhichMoveText", ROMX
_DeleterAskWhichMoveText::
	text "Which move should"
	line "it forget, then?"
	prompt


SECTION "_DeleterIntroText", ROMX
_DeleterIntroText::
	text "Um… Oh, yes, I'm"
	line "the Move Deleter."

	para "I can make #mon"
	line "forget moves."

	para "Shall I make a"
	line "#mon forget?"
	done


SECTION "_DeleterAskWhichMonText", ROMX
_DeleterAskWhichMonText::
	text "Which #mon?"
	prompt


SECTION "_DSTIsThatOKText", ROMX
_DSTIsThatOKText::
	text " DST,"
	line "is that OK?"
	done


SECTION "_TimeAskOkayText", ROMX
_TimeAskOkayText::
	text ","
	line "is that OK?"
	done


SECTION "_TimesetAskDSTText", ROMX
_TimesetAskDSTText::
	text "Do you want to"
	line "switch to Daylight"
	cont "Saving Time?"
	done


SECTION "_TimesetDSTText", ROMX
_TimesetDSTText::
	text "I set the clock"
	line "forward by one"
	cont "hour."
	prompt


SECTION "_TimesetAskNotDSTText", ROMX
_TimesetAskNotDSTText::
	text "Is Daylight Saving"
	line "Time over?"
	done


SECTION "_TimesetNotDSTText", ROMX
_TimesetNotDSTText::
	text "I put the clock"
	line "back one hour."
	prompt


SECTION "_TimesetAskAdjustDSTText", ROMX
_TimesetAskAdjustDSTText::
	text "Do you want to"
	line "adjust your clock"

	para "for Daylight"
	line "Saving Time?"
	done


SECTION "_MomLostGearBookletText", ROMX
_MomLostGearBookletText::
	text "I lost the in-"
	line "struction booklet"
	cont "for the #Gear."

	para "Come back again in"
	line "a while."
	prompt


SECTION "_HyperEVUpText", ROMX
_HyperEVUpText::
    text "All Effort Values"
    line "were maximized!"
    prompt
