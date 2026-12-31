SECTION "_FruitBearingTreeText", ROMX
_FruitBearingTreeText::
	text "It's a fruit-"
	line "bearing tree."
	done


SECTION "_HeyItsFruitText", ROMX
_HeyItsFruitText::
	text "Hey! It's"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done


SECTION "_NothingHereText", ROMX
_NothingHereText::
	text "There's nothing"
	line "here…"
	done


SECTION "_WhichApricornText", ROMX
_WhichApricornText::
	text "Which Apricorn"
	line "should I use?"
	done


SECTION "_HowManyShouldIMakeText", ROMX
_HowManyShouldIMakeText::
	text "How many should I"
	line "make?"
	done


SECTION "_RecoveredSomeHPText", ROMX
_RecoveredSomeHPText::
	text_ram wStringBuffer1
	text_start
	line "recovered @"
	text_decimal wCurHPAnimDeltaHP, 2, 3
	text "HP!"
	done


SECTION "_CuredOfPoisonText", ROMX
_CuredOfPoisonText::
	text_ram wStringBuffer1
	text "'s"
	line "cured of poison."
	done


SECTION "_RidOfParalysisText", ROMX
_RidOfParalysisText::
	text_ram wStringBuffer1
	text "'s"
	line "rid of paralysis."
	done


SECTION "_BurnWasHealedText", ROMX
_BurnWasHealedText::
	text_ram wStringBuffer1
	text "'s"
	line "burn was healed."
	done


SECTION "_WasDefrostedText", ROMX
_WasDefrostedText::
	text_ram wStringBuffer1
	text_start
	line "was defrosted."
	done


SECTION "_WokeUpText", ROMX
_WokeUpText::
	text_ram wStringBuffer1
	text_start
	line "woke up."
	done


SECTION "_HealthReturnedText", ROMX
_HealthReturnedText::
	text_ram wStringBuffer1
	text "'s"
	line "health returned."
	done


SECTION "_RevitalizedText", ROMX
_RevitalizedText::
	text_ram wStringBuffer1
	text_start
	line "is revitalized."
	done


SECTION "_GrewToLevelText", ROMX
_GrewToLevelText::
	text_ram wStringBuffer1
	text " grew to"
	line "level @"
	text_decimal wCurPartyLevel, 1, 3
	text "!@"
	sound_dex_fanfare_50_79 ; plays SFX_DEX_FANFARE_50_79, identical to SFX_LEVEL_UP
	text_promptbutton
	text_end


SECTION "_CameToItsSensesText", ROMX
_CameToItsSensesText::
	text_ram wStringBuffer1
	text " came"
	line "to its senses."
	done


SECTION "_OakTimeWokeUpText", ROMX
_OakTimeWokeUpText::
	text "<……><……><……><……><……><……>"
	line "<……><……><……><……><……><……>"

	para "Zzz… Hm? Wha…?"
	line "You woke me up!"

	para "Will you check the"
	line "clock for me?"
	prompt


SECTION "_OakTimeWokeUpTextMin", ROMX
_OakTimeWokeUpTextMin::
	text "Zzz…"
	prompt


SECTION "_OakTimeWhatTimeIsItText", ROMX
_OakTimeWhatTimeIsItText::
	text "What time is it?"
	done


SECTION "_OakTimeWhatHoursText", ROMX
_OakTimeWhatHoursText::
	text "What?@"
	text_end


SECTION "_OakTimeHoursQuestionMarkText", ROMX
_OakTimeHoursQuestionMarkText::
	text "?"
	done


SECTION "_OakTimeHowManyMinutesText", ROMX
_OakTimeHowManyMinutesText::
	text "How many minutes?"
	done


SECTION "_OakTimeWhoaMinutesText", ROMX
_OakTimeWhoaMinutesText::
	text "Whoa!@"
	text_end


SECTION "_OakTimeMinutesQuestionMarkText", ROMX
_OakTimeMinutesQuestionMarkText::
	text "?"
	done


SECTION "_OakTimeOversleptText", ROMX
_OakTimeOversleptText::
	text "!"
	line "I overslept!"
	done


SECTION "_OakTimeYikesText", ROMX
_OakTimeYikesText::
	text "!"
	line "Yikes! I over-"
	cont "slept!"
	done


SECTION "_OakTimeSoDarkText", ROMX
_OakTimeSoDarkText::
	text "!"
	line "No wonder it's so"
	cont "dark!"
	done


SECTION "_OakTimeNappedText", ROMX
_OakTimeNappedText::
	text "!"
	line "I napped for"
	cont "too long!"
	done


SECTION "_OakTimeWhatDayIsItText", ROMX
_OakTimeWhatDayIsItText::
	text "What day is it?"
	done


SECTION "_OakTimeIsItText", ROMX
_OakTimeIsItText::
	text ", is it?"
	done


SECTION "_NothingToChooseText", ROMX
_NothingToChooseText::
	text "There's nothing to"
	line "choose."
	prompt


SECTION "_WhichSidePutOnText", ROMX
_WhichSidePutOnText::
	text "Which side do you"
	line "want to put it on?"
	done


SECTION "_WhichSidePutAwayText", ROMX
_WhichSidePutAwayText::
	text "Which side do you"
	line "want to put away?"
	done


SECTION "_PutAwayTheDecoText", ROMX
_PutAwayTheDecoText::
	text "Put away the"
	line "@"
	text_ram wStringBuffer3
	text "."
	prompt


SECTION "_NothingToPutAwayText", ROMX
_NothingToPutAwayText::
	text "There's nothing to"
	line "put away."
	prompt


SECTION "_SetUpTheDecoText", ROMX
_SetUpTheDecoText::
	text "Set up the"
	line "@"
	text_ram wStringBuffer3
	text "."
	prompt


SECTION "_PutAwayAndSetUpText", ROMX
_PutAwayAndSetUpText::
	text "Put away the"
	line "@"
	text_ram wStringBuffer3
	text_start

	para "and set up the"
	line "@"
	text_ram wStringBuffer4
	text "."
	prompt


SECTION "_AlreadySetUpText", ROMX
_AlreadySetUpText::
	text "That's already set"
	line "up."
	prompt


SECTION "_LookTownMapText", ROMX
_LookTownMapText::
	text "It's the Town Map."
	done


SECTION "_LookPikachuPosterText", ROMX
_LookPikachuPosterText::
	text "It's a poster of a"
	line "cute Pikachu."
	done


SECTION "_LookClefairyPosterText", ROMX
_LookClefairyPosterText::
	text "It's a poster of a"
	line "cute Clefairy."
	done


SECTION "_LookJigglypuffPosterText", ROMX
_LookJigglypuffPosterText::
	text "It's a poster of a"
	line "cute Jigglypuff."
	done


SECTION "_LookAdorableDecoText", ROMX
_LookAdorableDecoText::
	text "It's an adorable"
	line "@"
	text_ram wStringBuffer3
	text "."
	done


SECTION "_LookGiantDecoText", ROMX
_LookGiantDecoText::
	text "A giant doll! It's"
	line "fluffy and cuddly."
	done


SECTION "_MomHiHowAreYouText", ROMX
_MomHiHowAreYouText::
	text "Hi, <PLAYER>!"
	line "How are you?"
	prompt


SECTION "_MomFoundAnItemText", ROMX
_MomFoundAnItemText::
	text "I found a useful"
	line "item shopping, so"
	prompt


SECTION "_MomBoughtWithYourMoneyText", ROMX
_MomBoughtWithYourMoneyText::
	text "I bought it with"
	line "your money. Sorry!"
	prompt


SECTION "_MomItsInPCText", ROMX
_MomItsInPCText::
	text "It's in your PC."
	line "You'll like it!"
	done


SECTION "_MomFoundADollText", ROMX
_MomFoundADollText::
	text "While shopping"
	line "today, I saw this"
	cont "adorable doll, so"
	prompt


SECTION "_MomItsInYourRoomText", ROMX
_MomItsInYourRoomText::
	text "It's in your room."
	line "You'll love it!"
	done


SECTION "_MonWasSentToText", ROMX
_MonWasSentToText::
	text_ram wPlayerTrademonSpeciesName
	text " was"
	line "sent to @"
	text_ram wOTTrademonSenderName
	text "."
	done


SECTION "_MonNameSentToText", ROMX
_MonNameSentToText::
	text_start
	done


SECTION "_BidsFarewellToMonText", ROMX
_BidsFarewellToMonText::
	text_ram wOTTrademonSenderName
	text " bids"
	line "farewell to"
	done


SECTION "_MonNameBidsFarewellText", ROMX
_MonNameBidsFarewellText::
	text_ram wOTTrademonSpeciesName
	text "."
	done


SECTION "_TakeGoodCareOfMonText", ROMX
_TakeGoodCareOfMonText::
	text "Take good care of"
	line "@"
	text_ram wOTTrademonSpeciesName
	text "."
	done


SECTION "_ForYourMonSendsText", ROMX
_ForYourMonSendsText::
	text "For @"
	text_ram wPlayerTrademonSenderName
	text "'s"
	line "@"
	text_ram wPlayerTrademonSpeciesName
	text ","
	done


SECTION "_OTSendsText", ROMX
_OTSendsText::
	text_ram wOTTrademonSenderName
	text " sends"
	line "@"
	text_ram wOTTrademonSpeciesName
	text "."
	done


SECTION "_WillTradeText", ROMX
_WillTradeText::
	text_ram wOTTrademonSenderName
	text " will"
	line "trade @"
	text_ram wOTTrademonSpeciesName
	text_end


SECTION "_ForYourMonWillTradeText", ROMX
_ForYourMonWillTradeText::
	text "for @"
	text_ram wPlayerTrademonSenderName
	text "'s"
	line "@"
	text_ram wPlayerTrademonSpeciesName
	text "."
	done

; Oak's Pokémon Talk


SECTION "_OPT_IntroText1", ROMX
_OPT_IntroText1::
	text_start
	line "Mary: Prof.Oak's"
	done


SECTION "_OPT_IntroText2", ROMX
_OPT_IntroText2::
	text_start
	line "#mon Talk!"
	done


SECTION "_OPT_IntroText3", ROMX
_OPT_IntroText3::
	text_start
	line "With me, Mary!"
	done


SECTION "_OPT_OakText1", ROMX
_OPT_OakText1::
	text_start
	line "Oak: @"
	text_ram wMonOrItemNameBuffer
	text_end


SECTION "_OakText1Min", ROMX
_OakText1Min::
	text "Why hello there!"
	prompt


SECTION "_OPT_OakText2", ROMX
_OPT_OakText2::
	text_start
	line "may be seen around"
	done


SECTION "_OakText2Min", ROMX
_OakText2Min::
	text "#mon…"
	prompt


SECTION "_OPT_OakText3", ROMX
_OPT_OakText3::
	text_start
	line "@"
	text_ram wStringBuffer1
	text "."
	done


SECTION "_OPT_MaryText1", ROMX
_OPT_MaryText1::
	text_start
	line "Mary: @"
	text_ram wStringBuffer1
	text "'s"
	done


SECTION "_OPT_SweetAdorablyText", ROMX
_OPT_SweetAdorablyText::
	text_start
	line "sweet and adorably"
	done


SECTION "_OPT_WigglySlicklyText", ROMX
_OPT_WigglySlicklyText::
	text_start
	line "wiggly and slickly"
	done


SECTION "_OPT_AptlyNamedText", ROMX
_OPT_AptlyNamedText::
	text_start
	line "aptly named and"
	done


SECTION "_OPT_UndeniablyKindOfText", ROMX
_OPT_UndeniablyKindOfText::
	text_start
	line "undeniably kind of"
	done


SECTION "_OPT_UnbearablyText", ROMX
_OPT_UnbearablyText::
	text_start
	line "so, so unbearably"
	done


SECTION "_OPT_WowImpressivelyText", ROMX
_OPT_WowImpressivelyText::
	text_start
	line "wow, impressively"
	done


SECTION "_OPT_AlmostPoisonouslyText", ROMX
_OPT_AlmostPoisonouslyText::
	text_start
	line "almost poisonously"
	done


SECTION "_OPT_SensuallyText", ROMX
_OPT_SensuallyText::
	text_start
	line "ooh, so sensually"
	done


SECTION "_OPT_MischievouslyText", ROMX
_OPT_MischievouslyText::
	text_start
	line "so mischievously"
	done


SECTION "_OPT_TopicallyText", ROMX
_OPT_TopicallyText::
	text_start
	line "so very topically"
	done


SECTION "_OPT_AddictivelyText", ROMX
_OPT_AddictivelyText::
	text_start
	line "sure addictively"
	done


SECTION "_OPT_LooksInWaterText", ROMX
_OPT_LooksInWaterText::
	text_start
	line "looks in water is"
	done


SECTION "_OPT_EvolutionMustBeText", ROMX
_OPT_EvolutionMustBeText::
	text_start
	line "evolution must be"
	done


SECTION "_OPT_ProvocativelyText", ROMX
_OPT_ProvocativelyText::
	text_start
	line "provocatively"
	done


SECTION "_OPT_FlippedOutText", ROMX
_OPT_FlippedOutText::
	text_start
	line "so flipped out and"
	done


SECTION "_OPT_HeartMeltinglyText", ROMX
_OPT_HeartMeltinglyText::
	text_start
	line "heart-meltingly"
	done


SECTION "_OPT_CuteText", ROMX
_OPT_CuteText::
	text_start
	line "cute."
	done


SECTION "_OPT_WeirdText", ROMX
_OPT_WeirdText::
	text_start
	line "weird."
	done


SECTION "_OPT_PleasantText", ROMX
_OPT_PleasantText::
	text_start
	line "pleasant."
	done


SECTION "_OPT_BoldSortOfText", ROMX
_OPT_BoldSortOfText::
	text_start
	line "bold, sort of."
	done


SECTION "_OPT_FrighteningText", ROMX
_OPT_FrighteningText::
	text_start
	line "frightening."
	done


SECTION "_OPT_SuaveDebonairText", ROMX
_OPT_SuaveDebonairText::
	text_start
	line "suave & debonair!"
	done


SECTION "_OPT_PowerfulText", ROMX
_OPT_PowerfulText::
	text_start
	line "powerful."
	done


SECTION "_OPT_ExcitingText", ROMX
_OPT_ExcitingText::
	text_start
	line "exciting."
	done


SECTION "_OPT_GroovyText", ROMX
_OPT_GroovyText::
	text_start
	line "groovy!"
	done


SECTION "_OPT_InspiringText", ROMX
_OPT_InspiringText::
	text_start
	line "inspiring."
	done


SECTION "_OPT_FriendlyText", ROMX
_OPT_FriendlyText::
	text_start
	line "friendly."
	done


SECTION "_OPT_HotHotHotText", ROMX
_OPT_HotHotHotText::
	text_start
	line "hot, hot, hot!"
	done


SECTION "_OPT_StimulatingText", ROMX
_OPT_StimulatingText::
	text_start
	line "stimulating."
	done


SECTION "_OPT_GuardedText", ROMX
_OPT_GuardedText::
	text_start
	line "guarded."
	done


SECTION "_OPT_LovelyText", ROMX
_OPT_LovelyText::
	text_start
	line "lovely."
	done


SECTION "_OPT_SpeedyText", ROMX
_OPT_SpeedyText::
	text_start
	line "speedy."
	done


SECTION "_OPT_PokemonChannelText", ROMX
_OPT_PokemonChannelText::
	text "#mon"
	done


SECTION "_PokedexShowText", ROMX
_PokedexShowText::
	text_start
	line "@"
	text_ram wStringBuffer1
	text_end

; Pokémon Music Channel / Pokémusic


SECTION "_BenIntroText1", ROMX
_BenIntroText1::
	text_start
	line "Ben: #mon Music"
	done


SECTION "_BenIntroText2", ROMX
_BenIntroText2::
	text_start
	line "Channel!"
	done


SECTION "_BenIntroText3", ROMX
_BenIntroText3::
	text_start
	line "It's me, DJ Ben!"
	done


SECTION "_BenFernText1", ROMX
_BenFernText1::
	text_start
	line "Today's @"
	text_today
	text ","
	done


SECTION "_BenFernText2A", ROMX
_BenFernText2A::
	text_start
	line "so let us jam to"
	done


SECTION "_BenFernText2B", ROMX
_BenFernText2B::
	text_start
	line "so chill out to"
	done


SECTION "_BenFernText3A", ROMX
_BenFernText3A::
	text_start
	line "#mon March!"
	done


SECTION "_BenFernText3B", ROMX
_BenFernText3B::
	text_start
	line "#mon Lullaby!"
	done


SECTION "_BuenaRadioText1", ROMX
_BuenaRadioText1::
	text_start
	line "Buena: Buena here!"
	done


SECTION "_BuenaRadioText2", ROMX
_BuenaRadioText2::
	text_start
	line "Today's password!"
	done


SECTION "_BuenaRadioText3", ROMX
_BuenaRadioText3::
	text_start
	line "Let me think… It's"
	done


SECTION "_BuenaRadioText4", ROMX
_BuenaRadioText4::
	text_start
	line "@"
	text_ram wStringBuffer1
	text "!"
	done


SECTION "_BuenaRadioText5", ROMX
_BuenaRadioText5::
	text_start
	line "Don't forget it!"
	done


SECTION "_BuenaRadioText6", ROMX
_BuenaRadioText6::
	text_start
	line "I'm in Goldenrod's"
	done


SECTION "_BuenaRadioText7", ROMX
_BuenaRadioText7::
	text_start
	line "Radio Tower!"
	done


SECTION "_BuenaRadioMidnightText1", ROMX
_BuenaRadioMidnightText1::
	text_start
	line "Buena: Oh my…"
	done


SECTION "_BuenaRadioMidnightText2", ROMX
_BuenaRadioMidnightText2::
	text_start
	line "It's midnight! I"
	done


SECTION "_BuenaRadioMidnightText3", ROMX
_BuenaRadioMidnightText3::
	text_start
	line "have to shut down!"
	done


SECTION "_BuenaRadioMidnightText4", ROMX
_BuenaRadioMidnightText4::
	text_start
	line "Thanks for tuning"
	done


SECTION "_BuenaRadioMidnightText5", ROMX
_BuenaRadioMidnightText5::
	text_start
	line "in to the end! But"
	done


SECTION "_BuenaRadioMidnightText6", ROMX
_BuenaRadioMidnightText6::
	text_start
	line "don't stay up too"
	done


SECTION "_BuenaRadioMidnightText7", ROMX
_BuenaRadioMidnightText7::
	text_start
	line "late! Presented to"
	done


SECTION "_BuenaRadioMidnightText8", ROMX
_BuenaRadioMidnightText8::
	text_start
	line "you by DJ Buena!"
	done


SECTION "_BuenaRadioMidnightText9", ROMX
_BuenaRadioMidnightText9::
	text_start
	line "I'm outta here!"
	done


SECTION "_BuenaRadioMidnightText10", ROMX
_BuenaRadioMidnightText10::
	text_start
	line "…"
	done


SECTION "_BuenaOffTheAirText", ROMX
_BuenaOffTheAirText::
	text_start
	line ""
	done


SECTION "_EnemyWithdrewText", ROMX
_EnemyWithdrewText::
	text "@" 
	text_ram wEnemyMonNickname
	text " was"
	line "withdrawn!"
	done


SECTION "_AskFloorElevatorText", ROMX
_AskFloorElevatorText::
	text "Which floor?"
	done


SECTION "_BugCatchingContestTimeUpText", ROMX
_BugCatchingContestTimeUpText::
	text "Announcer: Beeep!"

	para "Time's up!"
	done


SECTION "_BugCatchingContestIsOverText", ROMX
_BugCatchingContestIsOverText::
	text "Announcer: The"
	line "Contest is over!"
	done


SECTION "_RepelWoreOffText", ROMX
_RepelWoreOffText::
	text "Repel's effect"
	line "wore off."
	done


SECTION "_UseAnotherRepelText", ROMX
_UseAnotherRepelText::
	text "@"
	text_ram wStringBuffer3
	text "'s"
	line "wore off."

	para "Use another?"
	done


SECTION "_PlayerFoundItemText", ROMX
_PlayerFoundItemText::
	text "<PLAYER> found"
	line "@"
	text_ram wStringBuffer3
	text "!"
	done


SECTION "_SavingRecordText", ROMX
_SavingRecordText::
	text "Saving Record…"
	line "Don't Turn Off!"
	done


SECTION "_NoCoinsText", ROMX
_NoCoinsText::
	text "You have no coins."
	prompt


SECTION "_NoCoinCaseText", ROMX
_NoCoinCaseText::
	text "You don't have a"
	line "Coin Case."
	prompt


SECTION "_NPCTradeCableText", ROMX
_NPCTradeCableText::
	text "OK, connect the"
	line "Game Link Cable."
	prompt


SECTION "Text_NPCTraded", ROMX
Text_NPCTraded::
	text "<PLAYER> traded"
	line "@"
	text_ram wMonOrItemNameBuffer
	text " for"
	cont "@"
	text_ram wStringBuffer2
	text ".@"
	text_end


SECTION "_NPCTradeFanfareText", ROMX
_NPCTradeFanfareText::
	sound_dex_fanfare_80_109
	text_pause
	text_end


SECTION "_NPCTradeIntroText1", ROMX
_NPCTradeIntroText1::
	text "I collect #mon."
	line "Do you have"
	cont "@"
	text_ram wStringBuffer1
	text "?"

	para "Want to trade it"
	line "for my @"
	text_ram wStringBuffer2
	text "?"
	done


SECTION "_NPCTradeCancelText1", ROMX
_NPCTradeCancelText1::
	text "You don't want to"
	line "trade? Aww…"
	done


SECTION "_NPCTradeWrongText1", ROMX
_NPCTradeWrongText1::
	text "Huh? That's not"
	line "@"
	text_ram wStringBuffer1
	text ". "
	cont "What a letdown…"
	done


SECTION "_NPCTradeCompleteText1", ROMX
_NPCTradeCompleteText1::
	text "Yay! I got myself"
	line "@"
	text_ram wStringBuffer1
	text "!"
	cont "Thanks!"
	done


SECTION "_NPCTradeAfterText1", ROMX
_NPCTradeAfterText1::
	text "Hi, how's my old"
	line "@"
	text_ram wStringBuffer2
	text " doing?"
	done


SECTION "_NPCTradeIntroText2", ROMX
_NPCTradeIntroText2::
	text "Hi, I'm looking"
	line "for this #mon."

	para "If you have"
	line "@"
	text_ram wStringBuffer1
	text ", would"

	para "you trade it for"
	line "my @"
	text_ram wStringBuffer2
	text "?"
	done


SECTION "_NPCTradeCancelText2", ROMX
_NPCTradeCancelText2::
	text "You don't have"
	line "one either?"

	para "Gee, that's really"
	line "disappointing…"
	done


SECTION "_NPCTradeWrongText2", ROMX
_NPCTradeWrongText2::
	text "You don't have"
	line "@"
	text_ram wStringBuffer1
	text "? That's"
	cont "too bad, then."
	done


SECTION "_NPCTradeCompleteText2", ROMX
_NPCTradeCompleteText2::
	text "Great! Thank you!"

	para "I finally got"
	line "@"
	text_ram wStringBuffer1
	text "."
	done


SECTION "_NPCTradeAfterText2", ROMX
_NPCTradeAfterText2::
	text "Hi! The @"
	text_ram wMonOrItemNameBuffer
	text_start
	line "you traded me is"
	cont "doing great!"
	done


SECTION "_NPCTradeIntroText3", ROMX
_NPCTradeIntroText3::
	text_ram wMonOrItemNameBuffer
	text "'s cute,"
	line "but I don't have"

	para "it. Do you have"
	line "@"
	text_ram wStringBuffer1
	text "?"

	para "Want to trade it"
	line "for my @"
	text_ram wStringBuffer2
	text "?"
	done


SECTION "_NPCTradeCancelText3", ROMX
_NPCTradeCancelText3::
	text "You don't want to"
	line "trade? Oh, darn…"
	done


SECTION "_NPCTradeWrongText3", ROMX
_NPCTradeWrongText3::
	text "That's not"
	line "@"
	text_ram wStringBuffer1
	text "."

	para "Please trade with"
	line "me if you get one."
	done


SECTION "_NPCTradeCompleteText3", ROMX
_NPCTradeCompleteText3::
	text "Wow! Thank you!"
	line "I always wanted"
	cont "@"
	text_ram wMonOrItemNameBuffer
	text "!"
	done


SECTION "_NPCTradeAfterText3", ROMX
_NPCTradeAfterText3::
	text "How is that"
	line "@"
	text_ram wStringBuffer2
	text " I"
	cont "traded you doing?"

	para "Your @"
	text_ram wMonOrItemNameBuffer
	text "'s"
	line "so cute!"
	done


SECTION "_NPCTradeCompleteText4", ROMX
_NPCTradeCompleteText4::
	text "Uh? What happened?"
	done


SECTION "_NPCTradeAfterText4", ROMX
_NPCTradeAfterText4::
	text "Trading is so odd…"

	para "I still have a lot"
	line "to learn about it."
	done


SECTION "_MomLeavingText1", ROMX
_MomLeavingText1::
	text "Wow, that's a cute"
	line "#mon."

	para "Where did you get"
	line "it?"

	para "…"

	para "So, you're leaving"
	line "on an adventure…"

	para "OK!"
	line "I'll help too."

	para "But what can I do"
	line "for you?"

	para "I know! I'll save"
	line "money for you."

	para "On a long journey,"
	line "money's important."

	para "Do you want me to"
	line "save your money?"
	done


SECTION "_MomLeavingText2", ROMX
_MomLeavingText2::
	text "OK, I'll take care"
	line "of your money."

	para "<……><……><……>"
	prompt


SECTION "_MomLeavingText3", ROMX
_MomLeavingText3::
	text "Be careful."

	para "#mon are your"
	line "friends. You need"
	cont "to work as a team."

	para "Now, go on!"
	done


SECTION "_MomIsThisAboutYourMoneyText", ROMX
_MomIsThisAboutYourMoneyText::
	text "Hi! Welcome home!"
	line "You're trying very"
	cont "hard, I see."

	para "I've kept your"
	line "room tidy."

	para "Or is this about"
	line "your money?"
	done


SECTION "_MomBankWhatDoYouWantToDoText", ROMX
_MomBankWhatDoYouWantToDoText::
	text "What do you want"
	line "to do?"
	done


SECTION "_MomStoreMoneyText", ROMX
_MomStoreMoneyText::
	text "How much do you"
	line "want to save?"
	done


SECTION "_MomTakeMoneyText", ROMX
_MomTakeMoneyText::
	text "How much do you"
	line "want to take?"
	done


SECTION "_MomSaveMoneyText", ROMX
_MomSaveMoneyText::
	text "Do you want to"
	line "save some money?"
	done


SECTION "_MomHaventSavedThatMuchText", ROMX
_MomHaventSavedThatMuchText::
	text "You haven't saved"
	line "that much."
	prompt


SECTION "_MomNotEnoughRoomInWalletText", ROMX
_MomNotEnoughRoomInWalletText::
	text "You can't take"
	line "that much."
	prompt


SECTION "_MomInsufficientFundsInWalletText", ROMX
_MomInsufficientFundsInWalletText::
	text "You don't have"
	line "that much."
	prompt


SECTION "_MomNotEnoughRoomInBankText", ROMX
_MomNotEnoughRoomInBankText::
	text "You can't save"
	line "that much."
	prompt


SECTION "_MomStartSavingMoneyText", ROMX
_MomStartSavingMoneyText::
	text "OK, I'll save your"
	line "money. Trust me!"

	para "<PLAYER>, stick"
	line "with it!"
	done


SECTION "_MomStoredMoneyText", ROMX
_MomStoredMoneyText::
	text "Your money's safe"
	line "here! Get going!"
	done


SECTION "_MomTakenMoneyText", ROMX
_MomTakenMoneyText::
	text "<PLAYER>, don't"
	line "give up!"
	done


SECTION "_MomJustDoWhatYouCanText", ROMX
_MomJustDoWhatYouCanText::
	text "Just do what"
	line "you can."
	done


SECTION "_DayCareManIntroText", ROMX
_DayCareManIntroText::
	text "I'm the Day-Care"
	line "Man. Want me to"
	cont "raise a #mon?"
	done


SECTION "_DayCareLadyIntroText", ROMX
_DayCareLadyIntroText::
	text "I'm the Day-Care"
	line "Lady. Want me to"
	cont "raise a #mon?"
	done


SECTION "_WhatShouldIRaiseText", ROMX
_WhatShouldIRaiseText::
	text "What should I"
	line "raise for you?"
	prompt


SECTION "_OnlyOneMonText", ROMX
_OnlyOneMonText::
	text "Oh? But you have"
	line "just one #mon."
	prompt


SECTION "_CantAcceptEggText", ROMX
_CantAcceptEggText::
	text "Sorry, but I can't"
	line "accept an Egg."
	prompt


SECTION "_RemoveMailText", ROMX
_RemoveMailText::
	text "Remove Mail before"
	line "you come see me."
	prompt


SECTION "_LastHealthyMonText", ROMX
_LastHealthyMonText::
	text "That's your last"
	line "healthy #mon…"
	prompt


SECTION "_IllRaiseYourMonText", ROMX
_IllRaiseYourMonText::
	text "OK. I'll raise"
	line "your @"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_ComeBackLaterText", ROMX
_ComeBackLaterText::
	text "Come back for it"
	line "later."
	done


SECTION "_AreWeGeniusesText", ROMX
_AreWeGeniusesText::
	text "Want to see"
	line "your @"
	text_ram wStringBuffer1
	text "?"
	done


SECTION "_YourMonHasGrownText", ROMX
_YourMonHasGrownText::
	text "Your @"
	text_ram wStringBuffer1
	text_start
	line "has grown a lot."

	para "By level, it's"
	line "grown by @"
	text_decimal wStringBuffer2 + 1, 1, 3
	text " and"
	cont "is now level @"
	text_decimal wStringBuffer2 + 5, 1, 3
	text "."

	para "It'll cost ¥@"
	text_decimal wStringBuffer2 + 2, 3, 4
	text "."
	line "How about it?"
	done


SECTION "_PerfectHeresYourMonText", ROMX
_PerfectHeresYourMonText::
	text "Perfect! Here's"
	line "your #mon."
	prompt


SECTION "_GotBackMonText", ROMX
_GotBackMonText::
	text "<PLAYER> got back"
	line "@"
	text_ram wStringBuffer1
	text "."
	prompt


SECTION "_BackAlreadyText", ROMX
_BackAlreadyText::
	text "Huh? Back already?"
	line "Your @"
	text_ram wStringBuffer1
	text_start
	para "needs a little"
	line "more time with us."

	para "If you want your"
	line "#mon back, it"
	cont "will cost ¥100."
	done


SECTION "_HaveNoRoomText", ROMX
_HaveNoRoomText::
	text "You've no room…"
	prompt


SECTION "_NoRoomForEggText", ROMX
_NoRoomForEggText::
	text "You've no room…"
	done


SECTION "_NotEnoughMoneyText", ROMX
_NotEnoughMoneyText::
	text "Not enough money…"
	prompt


SECTION "_OhFineThenText", ROMX
_OhFineThenText::
	text "Ok."
	prompt


SECTION "_ComeAgainText", ROMX
_ComeAgainText::
	text "Come again."
	done


SECTION "_NotYetText", ROMX
_NotYetText::
	text "Not yet…"
	done


SECTION "_FoundAnEggText", ROMX
_FoundAnEggText::
	text "Your #mon had"
	line "an Egg! Want it?"
	done


SECTION "_ReceivedEggText", ROMX
_ReceivedEggText::
	text "<PLAYER> got"
	line "the @"
	text_ram wStringBuffer4
	text "!"
	done


SECTION "_TakeGoodCareOfEggText", ROMX
_TakeGoodCareOfEggText::
	text "Take care of it."
	done


SECTION "_IllKeepItThanksText", ROMX
_IllKeepItThanksText::
	text "Well then, I'll"
	line "keep it."
	done
