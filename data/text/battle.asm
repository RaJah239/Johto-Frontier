BattleText:: ; used only for BANK(BattleText)

BattleText_QuickClaw:
	text "<USER>'s"
	line "Quick Claw procs!"
	prompt

BattleText_TargetRegenerates:
	text "<USER>"
	line "regenerates."
	done

DefenseModeText:
    text "<USER> took"
    line "a Defense stance!"
    prompt

AttackModeText:
    text "<USER> took"
    line "an Attack stance!"
    prompt

TrickText:
	text "<USER>"
	line "swapped items with"
	cont "its target!"
	prompt

TrickUserObtainedText:
	text "<USER>"
	line "obtained one"
	cont "@"
	text_ram wStringBuffer1
	text "."
	prompt

TrickTargetObtainedText:
	text "<TARGET>"
	line "obtained one"
	cont "@"
	text_ram wStringBuffer1
	text "."
	prompt

SolarPowerBattleText:
	text "<USER> is"
	line "hurt by its"
	cont "Solar Power!"
	prompt

PriorityBattleText:
	text "This move gets"
	line "priority!"
	prompt

TypeSyncBattleText:
	text "This move deals"
	line "200<%> damage!"
	done

SturdyBattleText:
	text "Held on from being"
	line "knocked out!"
	prompt

UnshakenBattleText:
	text "<TARGET>"
	line "can't flinch!"
	done

SerenityText:
	text "<TARGET> is"
	line "Immune to status!"
	prompt

LeafGuardBattleText:
	text "<TARGET> is"
	line "shielded by sun!"
	prompt

OverdriveBattleText:
	text "<TARGET>"
	line "skips recharge!"
	done

FeralMindBattleText:
	text "<USER> can"
	line "freely act!"
	done

LevitateText:
	text "But <TARGET>"
	line "is levitating!"
	prompt

WaterAbsorbText:
	text "<TARGET> is"
	line "unaffected by"
	cont "water attacks!"
	prompt

FlameWardText:
	text "<TARGET> is"
	line "unaffected by fire"
	cont "attacks!"
	prompt

GroundedText:
	text "<TARGET> is"
	line "unaffected by"
	cont "electric attacks!"
	prompt

ImmunityText:
	text "<TARGET> is"
	line "unaffected by"
	cont "poison attacks!"
	prompt

BattleText_QuickDraw:
	text "Makes an attempt"
	line "to act first!"
	done

WildPokemonAppearedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "appeared!"
	prompt

FlameOrbText:
 	text "<USER>'s"
    line "Flame Orb ignited"
    cont "and burned itself!"
    prompt

ToxicOrbText:
 	text "<USER>'s"
    line "Toxic Orb badly"
    cont "poisoned itself!"
    prompt

HookedPokemonAttackedText:
	text "The hooked"
	line "@"
	text_ram wEnemyMonNickname
	text_start
	cont "attacked!"
	prompt

PokemonFellFromTreeText:
	text_ram wEnemyMonNickname
	text " fell"
	line "out of the tree!"
	prompt

WildCelebiAppearedText:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "appeared!"
	prompt

WantsToBattleText::
	text "<ENEMY>"
	line "wants to battle!"
	prompt

WantToBattlePluralText::
	text "<ENEMY>"
	line "want to battle!"
	prompt

BattleText_ThrewRock:
	text "<PLAYER> threw a"
	line "rock."
	done

BattleText_ThrewBait:
	text "<PLAYER> threw"
	line "some bait."
	done

BattleText_WildMonIsWatching:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "is watching"
	cont "carefully."
	prompt

BattleText_WildMonIsRestless:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "is getting"
	cont "restless!"
	prompt

BattleText_WildMonIsReadyToBolt:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "looks ready"
	cont "to bolt!"
	prompt

BattleText_WildFled:
	text "Wild @"
	text_ram wEnemyMonNickname
	text_start
	line "fled!"
	prompt

HurtByPoisonText:
	text "<USER>"
	line "is hurt by poison!"
	prompt

HurtByBurnText:
	text "<USER>'s"
	line "hurt by its burn!"
	prompt

HurtByFrostbiteText:
	text "<USER>'s"
	line "hurt by frostbite!"
	prompt

LeechSeedSapsText:
	text "LEECH SEED saps"
	line "<USER>!"
	prompt

HasANightmareText:
	text "<USER>"
	line "has a Nightmare!"
	prompt

HurtByCurseText:
	text "<USER>'s"
	line "hurt by the Curse!"
	prompt

SandstormHitsText:
	text "The Sandstorm hits"
	line "<USER>!"
	prompt

ItStartedToSnowText:
	text "It started to"
	line "Snow!"
	prompt

IceBodyText:
	text "<TARGET>"
	line "heals HP via its"
	cont "Ice Body!"
	prompt

PhotosynthesisText:
	text "<TARGET>"
	line "heals HP via its"
	cont "Photosynthesis!"
	prompt

SandBodyText:
	text "<TARGET>"
	line "heals HP via its"
	cont "Sand Body!"
	prompt

AftermathBattleText:
	text "<USER>"
	line "was hurt by the"
	cont "Aftermath!"
	prompt

RoughSkinBattleText:
	text "<USER>"
	line "was hurt by the"
	cont "Rough Skin!"
	prompt

RockyHelmetRecoilText:
	text "<USER>"
	line "was hurt by the"
	cont "Rocky Helmet!"
	prompt

HarvestBattleText:
	text "Harvested"
	line "@"
	text_ram wStringBuffer1
	text "!"
	prompt

NeutralizingGasBattleText:
	text "Neutralizing gas"
	line "filled the area!"
	prompt

PoisonHealBattleText:
	text "<USER>"
	line "heals HP via its"
	cont "Poison Heal!"
	prompt

RainDishText:
	text "<TARGET>"
	line "heals HP via its"
	cont "Rain Dish!"
	prompt

PerishCountText:
	text "<USER>'s"
	line "Perish count is @"
	text_decimal wTextDecimalByte, 1, 1
	text "!"
	prompt

BattleText_Null:
	text " "
	done

SurroundedByWaterText:
	text "<USER>"
	line "surrounds itself"
	cont "with water!"
	prompt

BattleText_TargetRecoveredWithItem:
	text "<TARGET>"
	line "@"
	text_ram wStringBuffer1
	text " regen!"
	done

BattleText_UserRecoveredPPUsing:
	text "<USER>"
	line "recovered PP using"
	cont "@"
	text_ram wStringBuffer1
	text "."
	prompt

BattleText_SafeguardFaded:
	text "<USER>'s"
	line "Safeguard faded!"
	prompt

BattleText_MistFaded:
	text "<USER>'s"
	line "Mist faded!"
	prompt

BattleText_MonsLightScreenFell:
	text "The Light Screen"
	line "faded away."
	prompt

BattleText_MonsReflectFaded:
	text "The Reflect wall"
	line "faded away."
	prompt

BattleText_RainContinuesToFall:
	text "Rain continues to"
	line "fall."
	prompt

BattleText_TheSunlightContinuesToShine:
	text "The sun continues"
	line "to shine brightly!"
	prompt

BattleText_TheSandstormRages:
	text "The Sandstorm"
	line "rages."
	prompt

BattleText_SnowContinuesToFall:
	text "Snow continues to"
	line "fall."
	prompt

BattleText_TheRainStopped:
	text "The rain stopped."
	prompt

BattleText_TheSunlightFaded:
	text "The sunlight"
	line "faded."
	prompt

BattleText_TheSandstormSubsided:
	text "The Sandstorm"
	line "subsided."
	prompt

BattleText_TheSnowStopped:
	text "The Snow stopped."
	prompt

BattleText_EnemyMonFainted:
	text "Foe @"
	text_ram wEnemyMonNickname
	text_start
	line "fainted!"
	prompt

CoinsScatteredText:
	text "Coins scattered"
	line "everywhere!"
	prompt

BattleText_PlayerPickedUpPayDayMoney:
	text "<PLAYER> picked up"
	line "¥@"
	text_decimal wPayDayMoney, 3, 6
	text "!"
	prompt

GotMoneyForWinningText:
	text "<PLAYER> got ¥@"
	text_decimal wBattleReward, 3, 6
	text_start
	line "for winning!"
	prompt

BattleText_EnemyWasDefeated:
	text "<ENEMY>"
	line "was defeated!"
	prompt

BattleText_PluralEnemyWereDefeated:
	text "<ENEMY>"
	line "were defeated!"
	prompt

TiedAgainstText:
	text "Tied against"
	line "<ENEMY>!"
	prompt

SentSomeToMomText:
	text "<PLAYER> got ¥@"
	text_decimal wBattleReward, 3, 6
	text_start
	line "for winning!"
	cont "Sent some to Mom!"
	prompt

SentHalfToMomText:
	text "Sent half to Mom!"
	prompt

SentAllToMomText:
	text "Sent all to Mom!"
	prompt

BattleText_MonFainted:
	text_ram wBattleMonNickname
	text_start
	line "fainted!"
	prompt

BattleText_UseNextMon:
	text "Use next #mon?"
	done

LostAgainstText:
	text "Lost against"
	line "<ENEMY>!"
	prompt

BattleText_EnemySentOut:
	text "@" 
	text_ram wEnemyMonNickname
	text " was"
	line "sent out!"
	done

BattleText_TheresNoWillToBattle:
	text "There's no will to"
	line "battle!"
	prompt

BattleText_AnEGGCantBattle:
	text "An Egg can't"
	line "battle!"
	prompt

BattleText_CantEscape2:
	text "Can't escape!"
	prompt

BattleText_GotAwaySafely:
	text "Got away safely!"
	prompt

BattleText_CantEscape:
	text "Can't escape!"
	prompt

BattleText_ShinyCantEscape:
	text "It has a unique"
	line "color!"
	prompt

BattleText_UserHurtBySpikes:
	text "<USER>'s"
	line "hurt by Spikes!"
	prompt

RecoveredUsingText:
	text "<TARGET>"
	line "recovered using a"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

BattleText_UsersStringBuffer1Activated:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer1
	text_start
	cont "activated!"
	prompt

BattleText_MonIsAlreadyOut:
	text_ram wBattleMonNickname
	text_start
	line "is already out."
	prompt

BattleText_YouForfeited:
	text "You forfeited"
	line "the battle."
	prompt

BattleText_EnemyForfeited:
	text_ram wOTPlayerName
	text_start
	line "forfeited!"
	prompt

BattleText_MonCantBeRecalled:
	text_ram wBattleMonNickname
	text_start
	line "is trapped!"
	prompt

BattleText_TheresNoPPLeftForThisMove:
	text "There's no PP left"
	line "for this move!"
	prompt

BattleText_TheMoveIsDisabled:
	text "The move is"
	line "Disabled!"
	prompt

BattleText_TauntedNoStatusMoves:
	text "It's Taunted: no"
	line "status moves!"
	prompt

BattleText_AssaultVestNoStatusMoves:
	text "Its Assault Vest"
	line "bars status moves!"
	prompt

BattleText_MonHasNoMovesLeft:
	text_ram wBattleMonNickname
	text_start
	line "has no moves left!"
	done

BattleText_TargetsEncoreEnded:
	text "<TARGET>'s"
	line "Encore ended!"
	prompt

BattleText_StringBuffer1GrewToLevel:
	text_ram wStringBuffer1
	text " grew to"
	line "level @"
	text_decimal wCurPartyLevel, 1, 3
	text "!@"
	sound_dex_fanfare_50_79
	text_end

FastAsleepText:
	text "<USER>"
	line "is fast asleep!"
	prompt

WokeUpText:
	text "<USER>"
	line "woke up!"
	prompt

FlinchedText:
	text "<USER>"
	line "flinched!"
	prompt

MustRechargeText:
	text "<USER>"
	line "must recharge!"
	prompt

SubstitueBlocksSwaggerText:
	text "Swagger is blocked"
	line "by substitutes!"
	prompt

DisabledNoMoreText:
	text "<USER>'s"
	line "disabled no more!"
	prompt

IsConfusedText:
	text "<USER>"
	line "is confused!"
	prompt

HurtItselfText:
	text "It hurt itself in"
	line "its confusion!"
	prompt

ConfusedNoMoreText:
	text "<USER>'s"
	line "confused no more!"
	prompt

BecameConfusedText:
	text "<TARGET>"
	line "became confused!"
	prompt

BattleText_ItemHealedConfusion:
	text "A @"
	text_ram wStringBuffer1
	text " rid"
	line "<TARGET>"
	cont "of its confusion."
	prompt

AlreadyConfusedText:
	text "<TARGET>'s"
	line "already confused!"
	prompt

BattleText_UsersHurtByStringBuffer1:
	text "<USER>'s"
	line "hurt by"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

BrokeReflectText:
	text "<TARGET>'s"
	line "Reflect was"
	cont "shattered!"
	prompt

BrokeLightScreenText:
	text "<TARGET>'s"
	line "Light Screen was"
	cont "shattered!"
	prompt

BattleText_UserWasReleasedFromStringBuffer1:
	text "<USER>"
	line "was released from"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

SandTombTrapText:
	text "<TARGET>"
	line "was trapped!"
	prompt

WhirlpoolTrapText:
	text "<TARGET>"
	line "was trapped!"
	prompt

FireSpinTrapText:
	text "<TARGET>"
	line "was trapped!"
	prompt

WrappedByText:
	text "<TARGET>"
	line "was WRAPPED by"
	cont "<USER>!"
	prompt

ClampedByText:
	text "<TARGET>"
	line "was CLAMPED by"
	cont "<USER>!"
	prompt

HungOnText:
	text "<TARGET>"
	line "hung on with"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

InLoveWithText:
	text "<USER>"
	line "is in love with"
	cont "<TARGET>!"
	prompt

InfatuationText:
	text "<USER>'s"
	line "infatuation kept"
	cont "it from attacking!"
	prompt

DisabledMoveText:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer1
	text " is"
	cont "Disabled!"
	prompt

NoPPLeftText:
	text "But no PP is left"
	line "for the move!"
	prompt

HasNoPPLeftText:
	text "<USER>"
	line "has no PP left for"
	cont "@"
	text_ram wStringBuffer2
	text "!"
	prompt

WentToSleepText:
	text "<USER>"
	line "went to sleep!"
	done

RestedText:
	text "<USER>"
	line "fell asleep and"
	cont "became healthy!"
	done

RegainedHealthText:
	text "<USER>"
	line "regained health!"
	prompt

AttackMissedText:
	text "<USER>'s"
	line "attack missed!"
	prompt

AttackMissed2Text:
	text "<USER>'s"
	line "attack missed!"
	prompt

CrashedText:
	text "<USER>"
	line "kept going and"
	cont "crashed!"
	prompt

UnaffectedText:
	text "<TARGET>'s"
	line "unaffected!"
	prompt

ClearFieldText:
	text "The field was"
	line "swept clear!"
	prompt

DoesntAffectText:
	text "It doesn't affect"
	line "<TARGET>!"
	prompt

CriticalHitText:
	text "A critical hit!"
	prompt

ExtremelyEffectiveText:
	text "It's extremely"
	line "effective!"
	prompt

SuperEffectiveText:
	text "It's super"
	line "effective!"
	prompt

NotVeryEffectiveText:
	text "It's not very"
	line "effective…"
	prompt

MostlyIneffectiveText:
	text "It's mostly"
	line "ineffective…"
	prompt

TookDownWithItText:
	text "<TARGET>"
	line "took down with it,"
	cont "<USER>!"
	prompt

GotAnEncoreText:
	text "<TARGET>"
	line "got an Encore!"
	prompt

SharedPainText:
	text "The battlers"
	line "shared pain!"
	prompt

SketchedText:
	text "<USER>"
	line "SKETCHED"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

DestinyBondEffectText:
	text "<USER>'s"
	line "trying to take its"
	cont "opponent with it!"
	prompt

SpiteEffectText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer1
	text " was"
	cont "reduced by @"
	text_decimal wTextDecimalByte, 1, 1
	text "!"
	prompt

BellChimedText:
	text "A bell chimed!"
	line ""
	prompt

FellAsleepText:
	text "<TARGET>"
	line "fell asleep!"
	prompt

AlreadyAsleepText:
	text "<TARGET>'s"
	line "already asleep!"
	prompt

AlreadyBurnedText:
	text "<TARGET>'s"
	line "already burned!"
	prompt

AlreadyFrozenText:
	text "<TARGET>'s"
	line "already has a"
	cont "frostbite!"
	prompt

WasPoisonedText:
	text "<TARGET>"
	line "was poisoned!"
	prompt

BadlyPoisonedText:
	text "<TARGET>'s"
	line "badly poisoned!"
	prompt

AlreadyPoisonedText:
	text "<TARGET>'s"
	line "already poisoned!"
	prompt

SuckedHealthText:
	text "Drew energy from"
	line "<TARGET>!"
	prompt

DreamEatenText:
	text "<TARGET>'s"
	line "dream was eaten!"
	prompt

WasBurnedText:
	text "<TARGET>"
	line "was burned!"
	prompt

DefrostedOpponentText:
	text "<TARGET>"
	line "was defrosted!"
	prompt

GotAFrostbiteText:
	text "<TARGET>"
	line "got a frostbite!"
	prompt

WontRiseAnymoreText:
	text "<USER>'s"
	line "@"
	text_ram wStringBuffer2
	text " won't"
	cont "rise anymore!"
	prompt

WontDropAnymoreText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer2
	text " won't"
	cont "drop anymore!"
	prompt

FledFromBattleText::
	text "<USER>"
	line "fled from battle!"
	prompt

FledInFearText:
	text "<TARGET>"
	line "fled in fear!"
	prompt

BlownAwayText:
	text "<TARGET>"
	line "was blown away!"
	prompt

PlayerHitTimesText:
	text "Hit @"
	text_decimal wPlayerDamageTaken, 1, 1
	text " times!"
	prompt

EnemyHitTimesText:
	text "Hit @"
	text_decimal wEnemyDamageTaken, 1, 1
	text " times!"
	prompt

MistText:
	text "<USER>'s"
	line "shrouded in Mist!"
	prompt

StatsCantDropText:
	text "<TARGET>'s"
	line "stats can't be"
	cont "reduced!"
	prompt

GettingPumpedText:
	text_pause
	text "<USER>'s"
	line "getting pumped!"
	prompt

BellyDrumText:
	text "<USER>"
	line "cut its HP and"
	cont "maximized Attack!"
	prompt

BellyDrumContraryText:
	text "<USER>"
	line "cut its HP and"
	cont "minimized Attack!"
	prompt

MagnitudeText:
	text "Magnitude @"
	text_decimal wTextDecimalByte, 1, 2
	text "!"
	prompt

RecoilText:
	text "<USER>'s"
	line "hit with recoil!"
	prompt

MadeSubstituteText:
	text "<USER>"
	line "made a Substitute!"
	prompt

HasSubstituteText:
	text "<USER>"
	line "has a Substitute!"
	prompt

TooWeakSubText:
	text "Too weak to make"
	line "a Substitute!"
	prompt

SubTookDamageText:
	text "The Substitute"
	line "took damage for"
	cont "<TARGET>!"
	prompt

SubFadedText:
	text "<TARGET>'s"
	line "Substitute faded!"
	prompt

WasSeededText:
	text "<TARGET>"
	line "was seeded!"
	prompt

EvadedText:
	text "<TARGET>"
	line "evaded the attack!"
	prompt

WasDisabledText:
	text "<TARGET>'s"
	line "@"
	text_ram wStringBuffer1
	text " was"
	cont "Disabled!"
	prompt

EliminatedStatsText:
	text "All stat changes"
	line "were eliminated!"
	prompt

TransformedText:
	text "<USER>"
	line "Transformed into"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

LightScreenEffectText:
	text "<USER>'s"
	line "Spcl.Def rose!"
	prompt

ReflectEffectText:
	text "<USER>'s"
	line "Defense rose!"
	prompt

VigorousSplashText:
	text "<USER>"
	line "moves vigorously"

	para "but <TARGET>"
	line "is unimpressed!"
	prompt

NothingHappenedText:
	text "But nothing"
	line "happened."
	prompt

ButItFailedText:
	text "But it failed!"
	prompt

ItFailedText:
	text "It failed!"
	prompt

DidntAffect1Text:
	text "It didn't affect"
	line "<TARGET>!"
	prompt

HPIsFullText:
	text "<USER>'s"
	line "HP is full!"
	prompt

DraggedOutText:
	text "<USER>"
	line "was dragged out!"
	prompt

ParalyzedText:
	text "<TARGET>'s"
	line "paralyzed! Maybe"
	cont "it can't attack!"
	prompt

FullyParalyzedText:
	text "<USER>'s"
	line "fully paralyzed!"
	prompt

AlreadyParalyzedText:
	text "<TARGET>'s"
	line "already paralyzed!"
	prompt

StoleText:
	text_ram wStringBuffer1
	text " was"
	line "stolen!"
	prompt

KnockOffText:
	text_ram wStringBuffer1
	text " was"
	line "knocked off!"
	prompt

CantEscapeNowText:
	text "<TARGET>"
	line "can't escape now!"
	prompt

WasDefrostedText:
	text "<USER>"
	line "was defrosted!"
	prompt

TauntedNoMoreText:
	text "<USER>'s"
	line "Taunt wore off!"
	prompt

GotTauntedText:
	text "<TARGET>"
	line "received a Taunt!"
	prompt

TrickRoomText:
	text "The dimensions"
	line "were twisted!"
	prompt

TrickRoomEndedText:
	text "The dimensions"
	line "stabilized!"
	prompt

PutACurseText:
	text "<USER>"
	line "cut its own HP to"

	para "put a Curse on"
	line "<TARGET>!"
	prompt

ProtectedItselfText:
	text "<USER>"
	line "Protected itself!"
	prompt

ProtectingItselfText:
	text "<TARGET>'s"
	line "Protecting itself!"
	done

SpikesText:
	text "Spikes scattered"
	line "all around"
	cont "<TARGET>!"
	prompt

StealthRockText:
	text "Pointed stones"
	line "float all around"
	cont "<TARGET>!"
	prompt

BattleText_UserHurtByStealthRock:
	text "Stones dug in!"
	prompt

ToxicSpikesText:
	text "Toxic Spikes scat-"
	line "tered all around!"
	cont "<TARGET>!"
	prompt

StickyWebText:
	text "A Sticky Web has"
	line "been laid beneath"
	cont "<TARGET>!"
	prompt

AbsorbedToxicSpikesText:
	text "<USER>"
	line "absorbed the"
	cont "Toxic Spikes!"
	prompt

IdentifiedText:
	text "<USER>"
	line "identified"
	cont "<TARGET>!"
	prompt

StartPerishText:
	text "Both #mon will"
	line "faint in 3 turns!"
	prompt

SandstormBrewedText:
	text "A Sandstorm"
	line "brewed!"
	prompt

FellInLoveText:
	text "<TARGET>"
	line "fell in love!"
	prompt

CoveredByVeilText:
	text "<USER>'s"
	line "covered by a veil!"
	prompt

SafeguardProtectText:
	text "<TARGET>"
	line "is protected by"
	cont "Safeguard!"
	prompt

ReleasedByText:
	text "<USER>"
	line "was released by"
	cont "<TARGET>!"
	prompt

ShedLeechSeedText:
	text "<USER>"
	line "shed Leech Seed!"
	prompt

BlewSpikesText:
	text "<USER>"
	line "blew away field"
	cont "hazards!"
	prompt

DownpourText:
	text "A downpour"
	line "started!"
	prompt

TenacityHealingText:
	text "<USER>"
	line "healed its status!"
	done

HydrationHealingText:
	text "<USER>'s"
	line "Hydration"
	cont "activated!"

	para "<USER>"
	line "healed its status!"
	prompt

SunsRaysIntensifiedText:
	text "The sun's rays"
	line "intensified!"
	prompt

BattleText_UserLostSomeOfItsHP:
	text "<USER>"
	line "lost a bit of HP!"
	prompt

BattleText_WildItemDropBag:
	text "Foe dropped"
	line "@"
	text_ram wStringBuffer1
	text_start
	db "!"
	prompt

BattleText_WildItemDropPC:
	text "Foe dropped"
	line "@"
	text_ram wStringBuffer1
	text_start
	db "!"

	para "Sent to your PC!"
	prompt

BattleText_WildItemDropFull:
	text "Foe dropped"
	line "@"
	text_ram wStringBuffer1
	text_start
	db " but…"

	para "Both your Bag and"
	line "PC are full!"

	para "The item was lost."
	prompt

BattleText_PickupLootBag:
	text "Picked up"
	line "@"
	text_ram wStringBuffer1
	text_start
	db "!"
	prompt

BattleText_PickupLootPC:
	text "Picked up"
	line "@"
	text_ram wStringBuffer1
	text_start
	db "!"

	para "Sent to your PC!"
	prompt

BattleText_PickupLootFull:
	text "Picked up"
	line "@"
	text_ram wStringBuffer1
	text_start
	db " but…"

	para "Both your Bag and"
	line "PC are full!"

	para "The item was lost."
	prompt
