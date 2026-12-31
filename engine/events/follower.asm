; FollowerInteractions entries: landmark, optional map number, species index
; (0 checks either type), type; then the script.
MACRO follower_interaction
	db \1, \2
	dw \3
	db \4
ENDM

DEF FOLLOWER_INTERACTION_WIDTH EQU 7
DEF FOLLOWER_INTERACTION_SCRIPT EQU 5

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
	farcall FindPartyFollower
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
	; Back home: a 50% chance of the home line, otherwise the usual
	; location and generic lines.
	call FollowerCaughtHere
	jr nc, .not_home
	call Random
	rrca
	ld hl, FollowerHomeInteraction
	jr c, .run
.not_home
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
	jr nz, .next
	push hl
	inc hl
	ld a, [hli]
	and a
	jr z, .species
	ld b, a
	ld a, [wMapNumber]
	cp b
	jr nz, .no_match
.species
	ld a, [hli]
	or [hl]
	jr z, .type
	dec hl
	ld a, [wFollowerSpecies]
	call IsSpeciesAtHL
	jr z, .match
	jr .no_match
.type
	inc hl
	ld a, [wBaseType1]
	cp [hl]
	jr z, .match
	ld a, [wBaseType2]
	cp [hl]
	jr z, .match
.no_match
	pop hl
.next
	ld de, FOLLOWER_INTERACTION_WIDTH
	add hl, de
	ld a, [hl]
	and a
	jr nz, .loop
	ld hl, DefaultInteraction
	ret
.match
	pop hl
	ld de, FOLLOWER_INTERACTION_SCRIPT
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

; Set carry if the follower is at its home landmark (see GetMonHomeLandmark)
; having been away from it since.
FollowerCaughtHere:
	farcall FindPartyFollower
	ld hl, MON_AWAY
	add hl, de
	bit MON_AWAY_F, [hl]
	jr z, .no
	call GetMonHomeLandmark
	jr z, .no
	ld b, a
	ld a, [wCurLandmark]
	cp b
	jr nz, .no
	; A link trade keeps the other player's ID.
	ld hl, MON_ID
	add hl, de
	ld a, [wPlayerID]
	cp [hl]
	jr nz, .no
	inc hl
	ld a, [wPlayerID + 1]
	cp [hl]
	jr nz, .no
	scf
	ret

.no
	and a
	ret

; In: de = party mon. Out: a = its home landmark, z if it has none.
; Where it was caught or hatched; gifts have none, except Elm's starters,
; whose home is New Bark Town. Preserves bc and de.
GetMonHomeLandmark:
	push bc
	push de
	ld a, [de]
	ld c, a
	ld hl, MON_CAUGHTLOCATION
	add hl, de
	ld a, [hl]
	and CAUGHT_LOCATION_MASK
	cp LANDMARK_GIFT
	jr nz, .done
	ld a, c
	ld hl, .Starters
	call IsInSpeciesList
	ld a, LANDMARK_NEW_BARK_TOWN
	jr c, .done
	xor a
.done
	pop de
	pop bc
	and a
	ret

.Starters:
	dw BAYLEEF, MEGANIUM
	dw QUILAVA, TYPHLOSION
	dw CROCONAW, FERALIGATR
	dw -1

; Set MON_AWAY_F on each party mon whose home is not wCurLandmark. Gates
; (-1) and special maps (0) do not count as leaving.
MarkPartyAwayFromHome:
	ld a, [wCurLandmark]
	and a
	ret z
	inc a
	ret z
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld de, wPartyMon1
.loop
	push de
	call GetMonHomeLandmark
	jr z, .next
	ld c, a
	ld a, [wCurLandmark]
	cp c
	jr z, .next
	ld hl, MON_AWAY
	add hl, de
	set MON_AWAY_F, [hl]
.next
	pop de
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	dec b
	jr nz, .loop
	ret

FollowerHomeInteraction:
	callasm FollowerGreeting
	callasm FollowerHop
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
	line "happy to be back"
	cont "home!"
	done

.Text2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking around"
	cont "fondly."

	para "It must remember"
	line "this place!"
	done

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
	ld a, 0 ; no-optimize a = 0 (flags used)
	adc 0
	ld [wPokepicShiny], a
	pop hl
	farcall GetUnownLetter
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
	farcall CheckForUsedObjPals ; use the emote palette if a slot is free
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

FollowerInteractions:
	table_width FOLLOWER_INTERACTION_WIDTH
	follower_interaction LANDMARK_ROUTE_1, 0, BAYLEEF, 0
	dw BayleefRoute1Interaction
	follower_interaction LANDMARK_ROUTE_1, 0, MEGANIUM, 0
	dw BayleefRoute1Interaction
	follower_interaction LANDMARK_ROUTE_2, 0, CROCONAW, 0
	dw CroconawRoute2Interaction
	follower_interaction LANDMARK_ROUTE_2, 0, FERALIGATR, 0
	dw CroconawRoute2Interaction
	follower_interaction LANDMARK_ROUTE_3, 0, QUILAVA, 0
	dw QuilavaRoute3Interaction
	follower_interaction LANDMARK_ROUTE_3, 0, TYPHLOSION, 0
	dw QuilavaRoute3Interaction
	follower_interaction LANDMARK_DARK_CAVE, 0, 0, ICE
	dw DarkCaveInteraction
	follower_interaction LANDMARK_SPROUT_TOWER, 0, BELLSPROUT, 0
	dw BellsproutSproutTowerInteraction
	follower_interaction LANDMARK_RUINS_OF_ALPH, 0, UNOWN, 0
	dw UnownRuinsOfAlphInteraction
	follower_interaction LANDMARK_AZALEA_TOWN, 0, 0, FIRE
	dw AzaleaTownInteraction
	follower_interaction LANDMARK_SLOWPOKE_WELL, 0, SLOWPOKE, 0
	dw SlowPokeWellInteraction
	follower_interaction LANDMARK_SLOWPOKE_WELL, 0, SLOWBRO, 0
	dw SlowPokeWellInteraction
	follower_interaction LANDMARK_SLOWPOKE_WELL, 0, SLOWKING, 0
	dw SlowPokeWellSlowkingInteraction
	follower_interaction LANDMARK_SLOWPOKE_WELL, 0, 0, FIRE
	dw SlowPokeWellFireMonInteraction
	follower_interaction LANDMARK_SLOWPOKE_WELL, 0, 0, WATER
	dw SlowPokeWellWaterMonInteraction
	follower_interaction LANDMARK_ILEX_FOREST, 0, CELEBI, 0
	dw IlexForestCelebiInteraction
	follower_interaction LANDMARK_ILEX_FOREST, 0, HERACROSS, 0
	dw HeracrossInteraction
	follower_interaction LANDMARK_ROUTE_8, 0, SUDOWOODO, 0
	dw Route8Interaction
	follower_interaction LANDMARK_GOLDENROD_CITY, MAP_GOLDENROD_GYM, CLEFAIRY, 0
	dw GoldenrodGymInteraction
	follower_interaction LANDMARK_RADIO_TOWER, 0, 0, ELECTRIC
	dw RadioTowerElectricInteraction
	follower_interaction LANDMARK_RADIO_TOWER, 0, 0, GHOST
	dw RadioTowerGhostInteraction
	follower_interaction LANDMARK_NATIONAL_PARK, 0, 0, BUG
	dw NationalParkInteraction
	follower_interaction LANDMARK_ECRUTEAK_CITY, MAP_DANCE_THEATER, PIKACHU, 0
	dw DanceTheaterPikachuInteraction
	follower_interaction LANDMARK_BURNED_TOWER, 0, RAIKOU, 0
	dw BurnedTowerLegendaryDogInteraction
	follower_interaction LANDMARK_BURNED_TOWER, 0, ENTEI, 0
	dw BurnedTowerLegendaryDogInteraction
	follower_interaction LANDMARK_BURNED_TOWER, 0, SUICUNE, 0
	dw BurnedTowerLegendaryDogInteraction
	follower_interaction LANDMARK_BURNED_TOWER, 0, HO_OH, 0
	dw BurnedTowerHoOhInteraction
	follower_interaction LANDMARK_TIN_TOWER, 0, HO_OH, 0
	dw TinTowerInteraction
	follower_interaction LANDMARK_ROUTE_11, 0, TAUROS, 0
	dw Route11TaurosInteraction
	follower_interaction LANDMARK_ROUTE_11, 0, MILTANK, 0
	dw Route11MiltankInteraction
	follower_interaction LANDMARK_LIGHTHOUSE, 0, AMPHAROS, 0
	dw LighthouseInteraction
	follower_interaction LANDMARK_ROUTE_12, 0, POLIWHIRL, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_ROUTE_12, 0, POLIWRATH, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_ROUTE_12, 0, POLITOED, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_WHIRL_ISLANDS, 0, POLIWHIRL, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_WHIRL_ISLANDS, 0, POLIWRATH, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_WHIRL_ISLANDS, 0, POLITOED, 0
	dw PoliwhirlInteraction
	follower_interaction LANDMARK_WHIRL_ISLANDS, 0, LUGIA, 0
	dw WhirlIslandsLugiaInteraction
	follower_interaction LANDMARK_WHIRL_ISLANDS, 0, 0, WATER
	dw WhirlIslandsWaterMonInteraction
	follower_interaction LANDMARK_ROUTE_16, 0, 0, ROCK
	dw Route16Interaction
	follower_interaction LANDMARK_ROUTE_17, 0, DITTO, 0
	dw Route17DittoInteraction
	follower_interaction LANDMARK_ROUTE_20, 0, 0, FLYING
	dw Route20FlyingInteraction
	follower_interaction LANDMARK_LAKE_OF_RAGE, 0, MAGIKARP, 0
	dw LakeOfRageMagikarpInteraction
	follower_interaction LANDMARK_LAKE_OF_RAGE, 0, GYARADOS, 0
	dw LakeOfRageGyradosInteraction
	follower_interaction LANDMARK_ICE_PATH, 0, 0, ICE
	dw ColdIceMonInteraction
	follower_interaction LANDMARK_ICE_PATH, 0, 0, GRASS
	dw ColdGrassMonInteraction
	follower_interaction LANDMARK_MAHOGANY_TOWN, MAP_MAHOGANY_GYM, 0, ICE
	dw ColdIceMonInteraction
	follower_interaction LANDMARK_MAHOGANY_TOWN, MAP_MAHOGANY_GYM, 0, GRASS
	dw ColdGrassMonInteraction
	follower_interaction LANDMARK_DRAGONS_DEN, 0, 0, DRAGON
	dw DragonsDenInteraction
	follower_interaction LANDMARK_VICTORY_ROAD, 0, MEGANIUM, 0
	dw VictoryRoadMeganiumInteraction
	follower_interaction LANDMARK_VICTORY_ROAD, 0, TYPHLOSION, 0
	dw VictoryRoadTyphlosionInteraction
	follower_interaction LANDMARK_VICTORY_ROAD, 0, FERALIGATR, 0
	dw VictoryRoadFeraligatrInteraction
	follower_interaction LANDMARK_ROUTE_1, 0, IVYSAUR, 0
	dw Route1Interaction
	follower_interaction LANDMARK_ROUTE_1, 0, VENUSAUR, 0
	dw Route1Interaction
	follower_interaction LANDMARK_ROUTE_2, 0, CHARMELEON, 0
	dw Route2CharmeleonInteraction
	follower_interaction LANDMARK_ROUTE_2, 0, CHARIZARD, 0
	dw Route2CharmeleonInteraction
	follower_interaction LANDMARK_ROUTE_2, 0, PIKACHU, 0
	dw Route2PikachuInteraction
	follower_interaction LANDMARK_ROUTE_2, 0, RAICHU, 0
	dw Route2PikachuInteraction
	follower_interaction LANDMARK_ROUTE_2, 0, HERACROSS, 0
	dw HeracrossInteraction
	follower_interaction LANDMARK_ROUTE_3, 0, WARTORTLE, 0
	dw Route3Interaction
	follower_interaction LANDMARK_ROUTE_3, 0, BLASTOISE, 0
	dw Route3BlastoiseInteraction
	follower_interaction LANDMARK_POWER_PLANT, 0, PIKACHU, 0
	dw PowerPlantPikachuInteraction
	follower_interaction LANDMARK_POWER_PLANT, 0, RAICHU, 0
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

DEF FOLLOWER_PICKUP_STEPS EQU 128

; Talking gives a 4% roll once every FOLLOWER_PICKUP_STEPS steps.
; A miss still uses up the roll. Sets wScriptVar to TRUE on a find.
FollowerPickupRoll:
	ld hl, wFollowerPickupSteps
	ld a, [hl]
	and a
	jr nz, .none
	ld [hl], FOLLOWER_PICKUP_STEPS
	ld a, 25
	call RandomRange
	and a
	ld a, TRUE
	jr z, .done
.none
	xor a
.done
	ld [wScriptVar], a
	ret

; Pick an item from the Pickup table by the follower's level.
; Each 5-level band starts one item further along FollowerPickupItems.
GetFollowerPickupItem:
	farcall FindPartyFollower
	ld hl, MON_LEVEL
	add hl, de
	ld a, [hl]
	dec a
	ld c, -1
.band
	inc c
	sub 5
	jr nc, .band
	ld a, c
	cp 10
	jr c, .got_band
	ld c, 9
.got_band
	ld a, 100
	call RandomRange
	ld hl, .thresholds
.slot
	cp [hl]
	jr c, .found
	inc hl
	inc c
	jr .slot
.found
	ld b, 0
	ld hl, FollowerPickupItems
	add hl, bc
	ld a, [hl]
	ld [wScriptVar], a
	ret

.thresholds
	; 30%, 10% x6, 4% x2, 1% x2
	db 30, 40, 50, 60, 70, 80, 90, 94, 98, 99, 100

; Band n (levels 5n+1 to 5n+5) uses entries n to n + 10, so each
; item enters at 1% and climbs a slot per band.
FollowerPickupItems:
	db POTION       ; 30% at 1-5
	db ANTIDOTE     ; 30% at 6-10
	db SUPER_POTION ; 30% at 11-15
	db GREAT_BALL   ; 30% at 16-20
	db REPEL        ; 30% at 21-25
	db ESCAPE_ROPE  ; 30% at 26-30
	db FULL_HEAL    ; 30% at 31-35
	db HYPER_POTION ; 30% at 36-40
	db ULTRA_BALL   ; 30% at 41-45
	db REVIVE       ; 30% at 46-50
	db NUGGET
	db KINGS_ROCK
	db RARE_CANDY
	db MAX_ETHER
	db FULL_RESTORE
	db MAX_REVIVE
	db MAX_ELIXER
	db PP_UP
	db PP_MAX
	db HYPER_EV_UP  ; last item, max 20 in this list
	assert @ - FollowerPickupItems == 10 + 10

DefaultInteraction:
	callasm FollowerGreeting
	callasm FollowerPickupRoll
	iftrue .give_item
	callasm FollowerPickGenericText
	iffalse .no_hop
	callasm FollowerHop
.no_hop
	opentext
	repeattext -1, -1
	waitclosetext
	end

.give_item
	opentext
	writetext .found_item
	yesorno
	iffalse .done
	callasm GetFollowerPickupItem
	verbosegiveitem ITEM_FROM_MEM
.done
	waitclosetext
	end

.found_item
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to have found"
	cont "something."

	para "Take it?"
	done

DEF FOLLOWER_TIER_LINES EQU 6
DEF FOLLOWER_WEATHER_GENERIC_LINES EQU 3
DEF FOLLOWER_WEATHER_TYPES EQU 3 ; liked types, then as many disliked types
DEF FOLLOWER_WEATHER_ENTRY_SIZE EQU FOLLOWER_WEATHER_TYPES * 2 + (2 + FOLLOWER_WEATHER_GENERIC_LINES) * 2

; Point wScriptText* at a generic line. Active weather gets a 50% chance
; of a weather line, otherwise the line comes from the friendship pool.
; Sets wScriptVar to TRUE when the follower should hop.
FollowerPickGenericText:
	ld a, [wFollowerSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, [wFieldWeather]
	cp WEATHER_CHERRY_BLOSSOMS
	jr nz, .not_blossoms
	ld a, WEATHER_SNOW + 1
.not_blossoms
	and a
	jr z, .friendship
	cp WEATHER_SNOW + 2
	jr nc, .friendship
	ld c, a
	call Random ; preserves bc
	rrca
	jr c, .friendship
	ld a, c
	dec a
	ld hl, FollowerWeatherLines
	ld bc, FOLLOWER_WEATHER_ENTRY_SIZE
	rst AddNTimes
	; A follower with both a liked and a disliked type gets a generic line.
	ld d, h
	ld e, l
	call .MatchTypeList
	jr nz, .not_liked ; de now points at the disliked types
	ld a, l
	add FOLLOWER_WEATHER_TYPES
	ld e, a
	ld a, h
	adc 0
	ld d, a
	call .MatchTypeList
	jr nz, .liked
	jr .generic

.not_liked
	call .MatchTypeList
	jr z, .disliked
.generic
	push hl
	ld a, FOLLOWER_WEATHER_GENERIC_LINES
	call RandomRange
	pop hl
	add 2 ; skip the liked and disliked pointers
	ld b, FALSE
	jr .weather_line

.liked
	xor a
	ld b, TRUE
	jr .weather_line

.disliked
	ld a, 1
	ld b, FALSE
.weather_line
	add a
	add FOLLOWER_WEATHER_TYPES * 2 ; skip the type bytes
	ld e, a
	ld d, 0
	add hl, de
	jr .got_pointer

.friendship
	farcall FindPartyFollower
	ld hl, MON_HAPPINESS
	add hl, de
	ld a, [hl]
	ld hl, FollowerFriendshipLines
	ld de, FOLLOWER_TIER_LINES * 2
	ld b, FALSE
	cp 50
	jr c, .got_tier
	ld b, TRUE
	add hl, de
	cp 150
	jr c, .got_tier
	add hl, de
	cp 220
	jr c, .got_tier
	add hl, de
.got_tier
	push hl
	ld a, FOLLOWER_TIER_LINES
	call RandomRange ; preserves bc
	pop hl
	add a
	ld e, a
	ld d, 0
	add hl, de
.got_pointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, BANK(@)
	ld [wScriptTextBank], a
	ld a, l
	ld [wScriptTextAddr], a
	ld a, h
	ld [wScriptTextAddr + 1], a
	ld a, b
	ld [wScriptVar], a
	ret

; z if any of the FOLLOWER_WEATHER_TYPES types at de is one of the
; follower's. On nz, de points past the list.
.MatchTypeList:
	ld b, FOLLOWER_WEATHER_TYPES
.match_loop
	ld a, [de]
	inc de
	call .IsFollowerType
	ret z
	dec b
	jr nz, .match_loop
	inc b ; nz
	ret

; z if a is one of the follower's types. -1 never matches.
.IsFollowerType:
	ld c, a
	ld a, [wBaseType1]
	cp c
	ret z
	ld a, [wBaseType2]
	cp c
	ret

; Below 50, 50-149, 150-219, 220 and up. The lowest tier does not hop.
FollowerFriendshipLines:
	dw .Low1, .Low2, .Low3, .Low4, .Low5, .Low6
	dw .Mid1, .Mid2, .Mid3, .Mid4, .Mid5, .Mid6
	dw .High1, .High2, .High3, .High4, .High5, .High6
	dw .Max1, .Max2, .Max3, .Max4, .Max5, .Max6
	assert @ - FollowerFriendshipLines == 4 * FOLLOWER_TIER_LINES * 2

.Low1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "glancing away from"
	cont "you."
	done

.Low2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "keeping its"
	cont "distance…"
	done

.Low3
	text "@"
	text_ram wStringBuffer1
	text " doesn't"
	line "seem to want to"
	cont "be petted."
	done

.Low4
	text "@"
	text_ram wStringBuffer1
	text " turned"
	line "away with a huff."
	done

.Low5
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "watching you"
	cont "warily."
	done

.Low6
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "pretending not to"
	cont "notice you."
	done

.Mid1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "happy to be with"
	cont "you!"
	done

.Mid2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "looking around"
	cont "curiously."
	done

.Mid3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "sniffing at your"
	cont "feet."
	done

.Mid4
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to be in a good"
	cont "mood."
	done

.Mid5
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "waiting to see"
	cont "what you'll do."
	done

.Mid6
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "enjoying the walk."
	done

.High1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "smiling at you!"
	done

.High2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "nuzzling your"
	cont "hand."
	done

.High3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "very happy to be"
	cont "with you!"
	done

.High4
	text "@"
	text_ram wStringBuffer1
	text " wants"
	line "to keep going!"
	done

.High5
	text "@"
	text_ram wStringBuffer1
	text " cried"
	line "out cheerfully!"
	done

.High6
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "walking in step"
	cont "with you."
	done

.Max1
	text "@"
	text_ram wStringBuffer1
	text " loves"
	line "you very much!"
	done

.Max2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "gazing at you"
	cont "adoringly."
	done

.Max3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "snuggling up to"
	cont "you happily!"
	done

.Max4
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "to trust you"
	cont "completely."
	done

.Max5
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "jumping for joy"
	cont "around you!"
	done

.Max6
	text "@"
	text_ram wStringBuffer1
	text " wants"
	line "to be with you"
	cont "forever!"
	done

; Rain, sun, sandstorm, snow (WEATHER_SNOW), cherry blossoms.
; FOLLOWER_WEATHER_TYPES liked types, then as many disliked types (-1 for
; none), then the liked line, the disliked line and
; FOLLOWER_WEATHER_GENERIC_LINES generic lines.
FollowerWeatherLines:
	db WATER, GRASS, -1,    FIRE, GROUND, -1
	dw .RainLiked, .RainDisliked, .Rain1, .Rain2, .Rain3
	assert @ - FollowerWeatherLines == FOLLOWER_WEATHER_ENTRY_SIZE
	db FIRE, GRASS, -1,     ICE, WATER, -1
	dw .SunLiked, .SunDisliked, .Sun1, .Sun2, .Sun3
	db ROCK, GROUND, STEEL, -1, -1, -1
	dw .SandLiked, .Sand1, .Sand1, .Sand2, .Sand3
	db ICE, -1, -1,         FIRE, GRASS, -1
	dw .SnowLiked, .SnowDisliked, .Snow1, .Snow2, .Snow3
	db GRASS, -1, -1,       -1, -1, -1
	dw .BlossomLiked, .Blossom1, .Blossom1, .Blossom2, .Blossom3
	assert @ - FollowerWeatherLines == (WEATHER_SNOW + 1) * FOLLOWER_WEATHER_ENTRY_SIZE

.RainLiked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "splashing happily"
	cont "in the puddles!"
	done

.RainDisliked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "miserable in the"
	cont "rain…"
	done

.Rain1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "shaking off the"
	cont "rain."
	done

.Rain2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "trying to stay"
	cont "out of the rain."
	done

.Rain3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "watching the rain"
	cont "fall."
	done

.SunLiked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "soaking up the"
	cont "sun happily!"
	done

.SunDisliked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "struggling in the"
	cont "heat…"
	done

.Sun1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "squinting at the"
	cont "bright sun."
	done

.Sun2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "basking in the"
	cont "sunshine."
	done

.Sun3
	text "@"
	text_ram wStringBuffer1
	text " seems"
	line "a little warm."
	done

.SandLiked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "unbothered by the"
	cont "sandstorm."
	done

.Sand1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "squinting against"
	cont "the sand."
	done

.Sand2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "shielding its"
	cont "eyes from sand."
	done

.Sand3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "covered in sand!"
	done

.SnowLiked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "playing happily"
	cont "in the snow!"
	done

.SnowDisliked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "huddling close to"
	cont "you for warmth."
	done

.Snow1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "shivering a"
	cont "little."
	done

.Snow2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "watching the snow"
	cont "fall."
	done

.Snow3
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "trying to catch"
	cont "snowflakes!"
	done

.BlossomLiked
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "dancing among the"
	cont "petals!"
	done

.Blossom1
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "watching the"
	cont "petals fall."
	done

.Blossom2
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "chasing the"
	cont "falling petals!"
	done

.Blossom3
	text "@"
	text_ram wStringBuffer1
	text " has a"
	line "petal on its"
	cont "head."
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

SlowPokeWellSlowkingInteraction:
	jumptext .Text

.Text
	text "@"
	text_ram wStringBuffer1
	text " is"
	line "watching over the"
	cont "Slowpoke wisely."
	done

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

Route16Interaction:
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

Route17DittoInteraction:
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

Route20FlyingInteraction:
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

Route3BlastoiseInteraction:
	jumptext .Text

.Text:
	text "@"
	text_ram wStringBuffer1
	text " started"
	line "flexing its"
	cont "cannons."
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
