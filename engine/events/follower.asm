; Use real map objects first, then the Pokémon on the tile facing the
; player. No map object number is needed for dialogue or movement.
TryTalkToFollower::
	ld a, [wPlayerState]
	and a
	jr nz, .no
	ld a, [wFollowerVisible]
	and a
	ret z
	ld a, [wFollowerPalette]
	inc a
	ret z
	ld a, [wFollowerDistance]
	dec a ; FOLLOWER_BEHIND
	jr nz, .no
	ld a, [wPlayerDirection]
	rrca
	rrca
	and 3
	xor 1
	ld hl, wFollowerDirection
	cp [hl]
	jr nz, .no
	newfarcall FindPartyFollower
	jr z, .no
	ld hl, wFollowerSpecies
	cp [hl]
	jr nz, .no
	ld a, c
	ld [wFollowerPartyIndex], a
	ld hl, MON_STATUS
	add hl, de
	ld b, [hl]
	ld hl, SleepInteraction
	ld a, b
	and SLP_MASK
	jr nz, .run
	ld hl, PoisonInteraction
	bit PSN, b
	jr nz, .run
	ld hl, BurnInteraction
	bit BRN, b
	jr nz, .run
	ld hl, FrozenInteraction
	bit FRZ, b
	jr nz, .run
	ld hl, ParalyzeInteraction
	bit PAR, b
	jr nz, .run
	ld a, [wFollowerSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	call .location
.run
	ld a, BANK(TryTalkToFollower)
	jmp CallScript
.no
	xor a
	ret

.location
	ld hl, FollowerInteractions
.loop
	ld a, [wCurLandmark]
	cp [hl]
	jr nz, .skip
	inc hl
	ld a, [hli]
	and a
	jr z, .species
	ld b, a
	ld a, [wMapNumber]
	cp b
	jr nz, .next
.species
	ld a, [hli]
	and a
	jr z, .type
	ld b, a
	ld a, [wFollowerSpecies]
	cp b
	jr z, .match
	dec hl
	jr .next
.type
	ld a, [hl]
	ld b, a
	ld a, [wBaseType1]
	cp b
	jr z, .match
	ld a, [wBaseType2]
	cp b
	jr z, .match
	dec hl
.next
	dec hl
	dec hl
.skip
	ld de, 6
	add hl, de
	ld a, [hl]
	and a
	jr nz, .loop
	ld hl, DefaultInteraction
	ret
.match
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

FollowerGreeting:
	ld a, [wOptions4]
	bit POKE_PICS, a
	jr nz, .nickname
	call ReanchorMap
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMon1DVs
	call GetPartyLocation
	push hl
	ld b, h
	ld c, l
	farcall CheckShininess
	ld a, 0
	adc a, 0
	ld [wPokepicShiny], a
	pop hl
	predef GetUnownLetter
	ld a, [wFollowerSpecies]
	ld [wCurPartySpecies], a
	farcall Pokepic
	ld a, [wFollowerSpecies]
	call PlayMonCry
	farcall ClosePokepic
.nickname
	ld a, [wFollowerPartyIndex]
	ld hl, wPartyMonNicknames
	jmp GetNickname

ShowFollowerEmote:
	ld a, [wPlayerPalette]
	and PALETTE_MASK
	inc a
	ld [wFollowerEmote], a
	newfarcall CheckForUsedObjPals ; use the emote palette if a slot is free
	call UpdateSprites
	ld c, 40
	call DelayFrames
	xor a
	ld [wFollowerEmote], a
	jmp UpdateSprites

FollowerHop:
	ld hl, .heights
.loop
	ld a, [hli]
	ld [wFollowerHopHeight], a
	push hl
	call UpdateSprites
	ld c, 2
	call DelayFrames
	pop hl
	ld a, [wFollowerHopHeight]
	and a
	jr nz, .loop
	ret
.heights
	db 3, 5, 6, 5, 3, 0

FollowerSpin:
	ld a, [wFollowerDirection]
	push af
	ld hl, .directions
.loop
	ld a, [hli]
	cp -1
	jr z, .done
	ld [wFollowerDirection], a
	push hl
	call UpdateSprites
	ld c, 4
	call DelayFrames
	pop hl
	jr .loop
.done
	pop af
	ld [wFollowerDirection], a
	jmp UpdateSprites
.directions
	db DOWN, LEFT, UP, RIGHT, DOWN, LEFT, UP, RIGHT, -1

; Landmark, optional map number, species (0 checks either type), type, script.
FollowerInteractions:
	table_width 6
	db LANDMARK_ROUTE_1, 0, BAYLEEF, 0
	dw BayleefRoute1Interaction
	db LANDMARK_ROUTE_2, 0, CROCONAW, 0
	dw CroconawRoute2Interaction
	db LANDMARK_ROUTE_3, 0, QUILAVA, 0
	dw QuilavaRoute3Interaction
	db LANDMARK_DARK_CAVE, 0, 0, ICE
	dw DarkCaveInteraction
	db LANDMARK_SPROUT_TOWER, 0, BELLSPROUT, 0
	dw BellsproutSproutTowerInteraction
	db LANDMARK_RUINS_OF_ALPH, 0, UNOWN, 0
	dw UnownRuinsOfAlphInteraction
	db LANDMARK_AZALEA_TOWN, 0, 0, FIRE
	dw AzaleaTownInteraction
	db LANDMARK_SLOWPOKE_WELL, 0, SLOWPOKE, 0
	dw SlowPokeWellInteraction
	db LANDMARK_SLOWPOKE_WELL, 0, SLOWBRO, 0
	dw SlowPokeWellInteraction
	db LANDMARK_SLOWPOKE_WELL, 0, 0, FIRE
	dw SlowPokeWellFireMonInteraction
	db LANDMARK_SLOWPOKE_WELL, 0, 0, WATER
	dw SlowPokeWellWaterMonInteraction
	db LANDMARK_ILEX_FOREST, 0, CELEBI, 0
	dw IlexForestCelebiInteraction
	db LANDMARK_ILEX_FOREST, 0, HERACROSS, 0
	dw HeracrossInteraction
	db LANDMARK_ROUTE_8, 0, SUDOWOODO, 0
	dw Route8Interaction
	db LANDMARK_GOLDENROD_CITY, MAP_GOLDENROD_GYM, CLEFAIRY, 0
	dw GoldenrodGymInteraction
	db LANDMARK_RADIO_TOWER, 0, 0, ELECTRIC
	dw RadioTowerElectricInteraction
	db LANDMARK_RADIO_TOWER, 0, 0, GHOST
	dw RadioTowerGhostInteraction
	db LANDMARK_NATIONAL_PARK, 0, 0, BUG
	dw NationalParkInteraction
	db LANDMARK_ECRUTEAK_CITY, MAP_DANCE_THEATER, PIKACHU, 0
	dw DanceTheaterPikachuInteraction
	db LANDMARK_BURNED_TOWER, 0, RAIKOU, 0
	dw BurnedTowerLegendaryDogInteraction
	db LANDMARK_BURNED_TOWER, 0, ENTEI, 0
	dw BurnedTowerLegendaryDogInteraction
	db LANDMARK_BURNED_TOWER, 0, SUICUNE, 0
	dw BurnedTowerLegendaryDogInteraction
	db LANDMARK_BURNED_TOWER, 0, HO_OH, 0
	dw BurnedTowerHoOhInteraction
	db LANDMARK_TIN_TOWER, 0, HO_OH, 0
	dw TinTowerInteraction
	db LANDMARK_ROUTE_11, 0, TAUROS, 0
	dw Route11TaurosInteraction
	db LANDMARK_ROUTE_11, 0, MILTANK, 0
	dw Route11MiltankInteraction
	db LANDMARK_LIGHTHOUSE, 0, AMPHAROS, 0
	dw LighthouseInteraction
	db LANDMARK_ROUTE_12, 0, POLIWHIRL, 0
	dw PoliwhirlInteraction
	db LANDMARK_WHIRL_ISLANDS, 0, POLIWHIRL, 0
	dw PoliwhirlInteraction
	db LANDMARK_WHIRL_ISLANDS, 0, LUGIA, 0
	dw WhirlIslandsLugiaInteraction
	db LANDMARK_WHIRL_ISLANDS, 0, 0, WATER
	dw WhirlIslandsWaterMonInteraction
	db LANDMARK_ROUTE_14, 0, 0, ROCK
	dw Route14Interaction
	db LANDMARK_ROUTE_15, 0, DITTO, 0
	dw Route15DittoInteraction
	db LANDMARK_ROUTE_18, 0, 0, FLYING
	dw Route18FlyingInteraction
	db LANDMARK_LAKE_OF_RAGE, 0, MAGIKARP, 0
	dw LakeOfRageMagikarpInteraction
	db LANDMARK_LAKE_OF_RAGE, 0, GYARADOS, 0
	dw LakeOfRageGyradosInteraction
	db LANDMARK_ICE_PATH, 0, 0, ICE
	dw ColdIceMonInteraction
	db LANDMARK_ICE_PATH, 0, 0, GRASS
	dw ColdGrassMonInteraction
	db LANDMARK_MAHOGANY_TOWN, MAP_MAHOGANY_GYM, 0, ICE
	dw ColdIceMonInteraction
	db LANDMARK_MAHOGANY_TOWN, MAP_MAHOGANY_GYM, 0, GRASS
	dw ColdGrassMonInteraction
	db LANDMARK_DRAGONS_DEN, 0, 0, DRAGON
	dw DragonsDenInteraction
	db LANDMARK_VICTORY_ROAD, 0, MEGANIUM, 0
	dw VictoryRoadMeganiumInteraction
	db LANDMARK_VICTORY_ROAD, 0, TYPHLOSION, 0
	dw VictoryRoadTyphlosionInteraction
	db LANDMARK_VICTORY_ROAD, 0, FERALIGATR, 0
	dw VictoryRoadFeraligatrInteraction
	db LANDMARK_ROUTE_1, 0, IVYSAUR, 0
	dw Route1Interaction
	db LANDMARK_ROUTE_2, 0, CHARMELEON, 0
	dw Route2CharmeleonInteraction
	db LANDMARK_ROUTE_2, 0, PIKACHU, 0
	dw Route2PikachuInteraction
	db LANDMARK_ROUTE_2, 0, RAICHU, 0
	dw Route2PikachuInteraction
	db LANDMARK_ROUTE_2, 0, HERACROSS, 0
	dw HeracrossInteraction
	db LANDMARK_ROUTE_3, 0, WARTORTLE, 0
	dw Route3Interaction
	db LANDMARK_POWER_PLANT, 0, PIKACHU, 0
	dw PowerPlantPikachuInteraction
	db LANDMARK_POWER_PLANT, 0, RAICHU, 0
	dw PowerPlantPikachuInteraction
	db 0 ; end

SeemsVeryHappyText:
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to be very happy"
	done

ShookTheTowerText:
	text "@"
	text_ram wStringBuffer1
	text " shook"
	line "the tower with its"
	cont "voice!"
	done

HowledLoudlyText:
	text "@"
	text_ram wStringBuffer1
	text " howled"
	line "very loudly!"
	done

DancingHappilyText:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "dancing around"
	cont "happily!"
	done

DefaultInteraction:
	callasm FollowerGreeting
	random 50
	ifequal 1, .give_item
	callasm FollowerHop
	opentext
	writetext .text
	waitclosetext
	end

.give_item
	opentext
	writetext .found_item
	yesorno
	iffalse .done
	verbosegiveitem NUGGET
.done
	waitclosetext
	end

.text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "happy to be with"
	cont "you!"
	done

.found_item
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to have found"
	cont "something."

	para "Take it?"
	done

SleepInteraction:
	loademote EMOTE_SLEEP
	callasm ShowFollowerEmote
	callasm FollowerGreeting
	opentext
	writetext .text
	waitclosetext
	end

.text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking a little"
	cont "sleepy."
	done

PoisonInteraction:
	loademote EMOTE_SAD
	callasm ShowFollowerEmote
	callasm FollowerGreeting
	opentext
	writetext .text
	waitclosetext
	end

.text:
	text "@"
	text_ram wStringBuffer1
	text " looks"
	line "rather ill."
	done

BurnInteraction:
	loademote EMOTE_SHOCK
	callasm ShowFollowerEmote
	callasm FollowerGreeting
	opentext
	writetext .text
	waitclosetext
	end

.text:
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to be in a little"
	cont "pain."
	done

FrozenInteraction:
	loademote EMOTE_SHOCK
	callasm ShowFollowerEmote
	callasm FollowerGreeting
	opentext
	writetext .text
	waitclosetext
	end

.text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "covered in ice!"
	done

ParalyzeInteraction:
	loademote EMOTE_BOLT
	callasm ShowFollowerEmote
	callasm FollowerGreeting
	opentext
	writetext .text
	waitclosetext
	end

.text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking a little"
	cont "sluggish."
	done

BayleefRoute1Interaction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .waving_leaf
	waitclosetext
	end

.interaction2
	opentext
	writetext .leaf_twitch
	waitclosetext
	end

.waving_leaf:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "waving its leaf"
	cont "around."
	done

.leaf_twitch:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "making its leaf"
	cont "twitch."
	done

CroconawRoute2Interaction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .moving_jaw
	waitclosetext
	end

.interaction2
	opentext
	writetext .open_close_mouth
	waitclosetext
	end

.moving_jaw:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "moving its jaw."
	done

.open_close_mouth:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "opening and"
	cont "closing its mouth."
	done

QuilavaRoute3Interaction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .blew_couple_fireballs
	waitclosetext
	end

.interaction2
	opentext
	writetext .blew_a_fireball
	waitclosetext
	end

.blew_couple_fireballs:
	text "@"
	text_ram wStringBuffer1
	text " blew"
	line "out a couple of"
	cont "fireballs."
	done

.blew_a_fireball:
	text "@"
	text_ram wStringBuffer1
	line "blew out a"
	cont "fireball…"
	done

DarkCaveInteraction:
	callasm FollowerGreeting
	opentext
	writetext .DarkCaveText
	waitclosetext
	end

.DarkCaveText:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "cheerful that it's"
	cont "become cold."
	done

BellsproutSproutTowerInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .danced_as_pleased
	waitclosetext
	end

.interaction2
	opentext
	writetext .danced_strange_manner
	waitclosetext
	end

.danced_as_pleased:
	text "@"
	text_ram wStringBuffer1
	text " swayed"
	line "and danced around"
	cont "as it pleased."
	done

.danced_strange_manner:
	text "@"
	text_ram wStringBuffer1
	text " swayed"
	line "around, dancing in"
	cont "a strange manner."
	done

UnownRuinsOfAlphInteraction:
	callasm FollowerGreeting
	random 5
	ifequal 1, .interaction2
	ifequal 2, .interaction3
	ifequal 3, .interaction4
	ifequal 4, .interaction5
	opentext
	writetext .StrangeSoundText
	waitclosetext
	end

.interaction2
	callasm FollowerSpin
	opentext
	writetext .StartedSpinningText
	waitclosetext
	end

.interaction3
	opentext
	writetext .GrowlingText
	waitclosetext
	end

.interaction4
	opentext
	writetext .NotMovingText
	waitclosetext
	end

.interaction5
	opentext
	writetext .SingingText
	waitclosetext
	end

.StrangeSoundText:
	text "A strange sound is"
	line "coming from"
	cont "@"
	text_ram wStringBuffer1
	text "…"
	done

.StartedSpinningText:
	text "@"
	text_ram wStringBuffer1
	text "…"
	line "started spinning"
	cont "around in circles."
	done

.GrowlingText:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "growling in a way"

	para "that sounds like"
	line "speech…"
	done

.NotMovingText:
	text "Your #mon"
	line "isn't moving."
	done

.SingingText:
	text "Your #mon"
	line "seems to be"
	cont "singing something?"
	done

AzaleaTownInteraction:
	callasm FollowerGreeting
	opentext
	writetext .AzaleaTownText
	waitclosetext
	end

.AzaleaTownText:
	text "Your #mon"
	line "is hot and"
	cont "cheerful!"
	done

SlowPokeWellInteraction:
	callasm FollowerGreeting
	opentext
	writetext SeemsVeryHappyText
	waitclosetext
	end

SlowPokeWellFireMonInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .SlowPokeFireMonText1
	waitclosetext
	end

.interaction2
	opentext
	writetext .SlowPokeFireMonText2
	waitclosetext
	end

.SlowPokeFireMonText1:
	text "Your #mon"
	line "doesn't like"

	para "splashing around"
	line "on the ground."
	done

.SlowPokeFireMonText2
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "very unhappy to be"
	cont "wet…"
	done

SlowPokeWellWaterMonInteraction:
	callasm FollowerGreeting
	opentext
	writetext .SlowPokeWellWaterMonText
	waitclosetext
	end

.SlowPokeWellWaterMonText
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "very happy and is"
	cont "jumping around!"
	done

IlexForestCelebiInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .Text1
	waitclosetext
	end

.interaction2
	opentext
	writetext .Text2
	waitclosetext
	end

.Text1
	text "@"
	text_ram wStringBuffer1
	text " danced"
	line "happily!"
	done


.Text2
	text "@"
	text_ram wStringBuffer1
	text " danced"
	line "beautifully!"
	done

HeracrossInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "clinging to the"
	cont "tree!"
	done

Route8Interaction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "staying completely"
	cont "still…"

	para "It is imitating"
	line "a tree!"
	done

GoldenrodGymInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext SeemsVeryHappyText
	waitclosetext
	end

.interaction2
	opentext
	writetext .Text2
	waitclosetext
	end

.Text2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "waggling a finger"
	cont "and dancing!"
	done

RadioTowerElectricInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to be getting an"

	para "electrifying"
	line "feeling!"
	done

RadioTowerGhostInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "feeling alert"

	para "because of"
	line "something…"
	done

NationalParkInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "a little excited."
	done

DanceTheaterPikachuInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text " danced"
	line "along with the"
	cont "Kimono Girls!"
	done

BurnedTowerLegendaryDogInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext ShookTheTowerText
	waitclosetext
	end

.interaction2
	opentext
	writetext HowledLoudlyText
	waitclosetext
	end

BurnedTowerHoOhInteraction:
	callasm FollowerGreeting
	opentext
	writetext ShookTheTowerText
	waitclosetext
	end

TinTowerInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext ShookTheTowerText
	waitclosetext
	end

.interaction2
	opentext
	writetext .LookingToSkyText
	waitclosetext
	end

.LookingToSkyText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking to the sky"
	cont "and shouting!"
	done

Route11TaurosInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	line "suddenly roared!"
	done

Route11MiltankInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .Text1
	waitclosetext
	end

.interaction2
	opentext
	writetext SeemsVeryHappyText
	waitclosetext
	end

.Text1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "so happy, it"

	para "started rolling"
	line "around."
	done

LighthouseInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text
	text "@"
	text_ram wStringBuffer1
	text ""
	line "sparkled in"

	para "concert with"
	line "Amphy!"
	done

PoliwhirlInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " swung"
	line "its belly around."
	done

WhirlIslandsLugiaInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " moved"
	line "its long body"

	para "and let out a"
	line "great big roar!"
	done

WhirlIslandsWaterMonInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "happy to be all"
	cont "wet!"
	done

Route14Interaction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking at the"

	para "mountain as if"
	line "anticipating"
	cont "climbing it."
	done

Route15DittoInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "…Oh? @"
	text_ram wStringBuffer1
	line "looks just the"
	cont "same!"
	done

Route18FlyingInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "flying through the"
	cont "sky with grace!"
	done

LakeOfRageMagikarpInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "leaping around"
	cont "more than usual!"
	done

LakeOfRageGyradosInteraction:
	callasm FollowerGreeting
	opentext
	writetext HowledLoudlyText
	waitclosetext
	end

ColdIceMonInteraction:
	callasm FollowerGreeting
	random 4
	ifequal 1, .interaction2
	ifequal 2, .interaction3
	ifequal 3, .interaction4
	opentext
	writetext .ColdWindText
	waitclosetext
	end

.interaction2
	opentext
	writetext .CheerfulColdText
	waitclosetext
	end

.interaction3
	opentext
	writetext .CheeringHappyText
	waitclosetext
	end

.interaction4
	opentext
	writetext SeemsVeryHappyText
	waitclosetext
	end

.ColdWindText
	text "Woah! A cold wind"
	line "suddenly blew!"

	para "And now it looks"
	line "happy?"
	done

.CheerfulColdText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "cheerful because"
	cont "of the cold!"
	done

.CheeringHappyText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "cheering happily"

	para "because of the"
	line "cold!"
	done

ColdGrassMonInteraction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .Text1
	waitclosetext
	end

.interaction2
	opentext
	writetext .Text2
	waitclosetext
	end

.Text1
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "unhappy about the"
	cont "cold…"
	done

.Text2
	text "@"
	text_ram wStringBuffer1
	text " made"
	line "its body slightly"
	cont "smaller,"

	para "because of the"
	line "cold…"
	done

DragonsDenInteraction:
	callasm FollowerGreeting
	random 5
	ifequal 1, .interaction2
	ifequal 2, .interaction3
	ifequal 3, .interaction4
	ifequal 4, .interaction5
	opentext
	writetext .SuddenlyBarkedText
	waitclosetext
	end

.interaction2
	opentext
	writetext .LooksExcitedText
	waitclosetext
	end

.interaction3
	opentext
	writetext .SuddenlyHowled
	waitclosetext
	end

.interaction4
	opentext
	writetext .StaringText
	waitclosetext
	end

.interaction5
	opentext
	writetext .GrowlingText
	waitclosetext
	end

.SuddenlyBarkedText
	text "@"
	text_ram wStringBuffer1
	line "suddenly barked!"
	done

.LooksExcitedText
	text "@"
	text_ram wStringBuffer1
	line "looks excited!"
	done

.SuddenlyHowled
	text "@"
	text_ram wStringBuffer1
	line "suddenly howled!"
	done

.StaringText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "staring into"
	cont "your eyes."
	done

.GrowlingText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "growling softly."
	done

VictoryRoadMeganiumInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " turned"
	line "its head and let"

	para "out a fighting"
	line "yell!"
	done

VictoryRoadTyphlosionInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	line "emitted fire"
	cont "and shouted!"
	done

VictoryRoadFeraligatrInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "swinging its arms"

	para "around and"
	line "shouting!"
	done

Route1Interaction:
	callasm FollowerGreeting
	random 2
	iftrue .interaction2
	opentext
	writetext .Text1
	waitclosetext
	end

.interaction2
	opentext
	writetext .Text2
	waitclosetext
	end

.Text1:
	text "@"
	text_ram wStringBuffer1
	line "wiggled its vine!"
	done

.Text2:
	text "@"
	text_ram wStringBuffer1
	line "snapped its vine!"
	done

Route2CharmeleonInteraction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " flared"
	line "its fiery tail!"
	done

Route2PikachuInteraction:
	callasm FollowerGreeting
	opentext
	writetext DancingHappilyText
	waitclosetext
	end

Route3Interaction:
	callasm FollowerGreeting
	opentext
	writetext .Text
	waitclosetext
	end

.Text:
	text "@"
	text_ram wStringBuffer1
	text " fell"
	line "down and got a"
	cont "little frustrated!"
	done

PowerPlantPikachuInteraction:
	callasm FollowerGreeting
	random 3
	ifequal 1, .interaction2
	ifequal 2, .interaction3
	opentext
	writetext SeemsVeryHappyText
	waitclosetext
	end

.interaction2
	opentext
	writetext .HadFunDancingText
	waitclosetext
	end

.interaction3
	opentext
	writetext .IsSoHappyDanceText
	waitclosetext
	end

.HadFunDancingText
	text "@"
	text_ram wStringBuffer1
	text " had"
	line "fun dancing a"
	cont "dance!"
	done

.IsSoHappyDanceText
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "so happy,"
	cont "it began to dance!"
	done
