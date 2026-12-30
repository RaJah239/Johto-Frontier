; Wonder Trade (from Polished Crystal, lean): trade a party mon for a random
; non-legendary species that can have its level (data/events/wonder_trade_levels.asm),
; from a random OT, in a random ball, shiny at 1/256 (1/128 with the Shiny Charm).

DEF NUM_WONDER_TRADE_OTS EQU 64 ; a power of 2: half boys, then half girls
DEF NUM_WONDER_TRADE_BALLS EQU 10

; the smallest power of 2 above NUM_POKEMON, for the random index
DEF NUM_POKEMON_POW2 = 1
rept 16
	if NUM_POKEMON_POW2 <= NUM_POKEMON
		REDEF NUM_POKEMON_POW2 = NUM_POKEMON_POW2 * 2
	endc
endr
assert NUM_POKEMON_POW2 <= $200

WonderTrade::
; Script special: hScriptVar = TRUE if a trade happened.
	xor a
	ld [wScriptVar], a
	ld hl, WonderTradeAskText
	call PrintText
	call YesNoBox
	ret c

	ld b, PARTYMENUACTION_GIVE_MON
	farcall SelectTradeOrDayCareMon
	ret c

	ld a, [wCurPartySpecies]
	cp EGG
	ld hl, WonderTradeEggText
	jmp z, PrintText

	ld hl, wPartyMon1Item
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld d, [hl]
	farcall ItemIsMail
	ld hl, WonderTradeMailText
	jmp c, PrintText

	ld hl, wPartyMonNicknames
	ld a, [wCurPartyMon]
	call GetNickname
	ld hl, WonderTradeConfirmText
	call PrintText
	call YesNoBox
	ret c

	ld hl, WonderTradeSearchText
	call PrintText

	call DoWonderTrade
	ld a, [wPlayerTrademonSpecies]
	push af
	call DisableSpriteUpdates
	; wTradeDialog aliases wFrameCounter, which TradeAnimation uses
	ld a, [wTradeDialog]
	push af
	predef TradeAnimation
	pop af
	ld [wTradeDialog], a
	call ReturnToMapWithSpeechTextbox

	; the trade buffers don't outlast the animation: name both mons again
	pop af
	ld de, wMonOrItemNameBuffer
	call WonderTrade_GetMonName
	ld a, [wPartyCount]
	ld c, a
	ld b, 0
	ld hl, wPartySpecies - 1
	add hl, bc
	ld a, [hl]
	ld de, wStringBuffer2
	call WonderTrade_GetMonName
	ld hl, WonderTradeTradedText
	call PrintText
	call RestartMapMusic

	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMonOTs
	call SkipNames
	ld de, wStringBuffer1
	ld bc, NAME_LENGTH
	call CopyBytes
	ld hl, WonderTradeSentByText
	call PrintText
	ld a, TRUE
	ld [wScriptVar], a
	ret

DoWonderTrade:
; Replace party mon [wCurPartyMon] with a random one, and fill the trade
; animation's buffers.
	ld a, [wCurPartySpecies]
	ld [wPlayerTrademonSpecies], a
	ld de, wPlayerTrademonSpeciesName
	call WonderTrade_GetMonName

	ld hl, wPartyMonOTs
	ld a, [wCurPartyMon]
	call SkipNames
	ld de, wPlayerTrademonOTName
	ld bc, NAME_LENGTH
	call CopyBytes

	ld hl, wPlayerName
	ld de, wPlayerTrademonSenderName
	ld bc, NAME_LENGTH
	call CopyBytes

	ld hl, wPartyMon1ID
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hli]
	ld [wPlayerTrademonID], a
	ld a, [hl]
	ld [wPlayerTrademonID + 1], a

	ld hl, wPartyMon1UnownForm
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hli] ; then the DVs
	ld [wPlayerTrademonUnownForm], a
	ld a, [hli]
	ld [wPlayerTrademonDVs], a
	ld a, [hl]
	ld [wPlayerTrademonDVs + 1], a

	ld hl, wPartyMon1Species
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld b, h
	ld c, l
	farcall GetCaughtGender
	ld a, c
	ld [wPlayerTrademonCaughtData], a

	ld hl, wPartyMon1CaughtBall
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hl]
	ld [wPlayerTrademonCaughtBall], a

	ld hl, wPartyMon1Level
	ld a, [wCurPartyMon]
	call GetPartyLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	call WonderTrade_PickSpecies
	ld [wOTTrademonSpecies], a
	ld [wCurPartySpecies], a
	ld de, wOTTrademonSpeciesName
	call WonderTrade_GetMonName
	ld a, [wOTTrademonSpecies]
	ld de, wOTTrademonNickname
	call WonderTrade_GetMonName

	xor a
	ld [wMonType], a ; PARTYMON
	ld [wPokemonWithdrawDepositParameter], a ; REMOVE_PARTY
	farcall RemoveMonFromParty
	predef TryAddMonToParty

; random OT ID
	call Random
	ld [wOTTrademonID], a
	call Random
	ld [wOTTrademonID + 1], a
	ld hl, wPartyMon1ID
	call WonderTrade_GetLastMonAttr
	ld a, [wOTTrademonID]
	ld [hli], a
	ld a, [wOTTrademonID + 1]
	ld [hl], a

; random OT name: the first half of the names are boys, the second girls
	call Random
	and NUM_WONDER_TRADE_OTS - 1
	push af
	ld hl, WonderTradeOTNames
	ld bc, PLAYER_NAME_LENGTH
	call AddNTimes
	push hl
	ld de, wOTTrademonOTName
	call CopyBytes
	pop hl
	push hl
	ld de, wOTTrademonSenderName
	ld bc, PLAYER_NAME_LENGTH
	call CopyBytes
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMonOTs
	call SkipNames
	ld d, h
	ld e, l
	pop hl
	ld bc, PLAYER_NAME_LENGTH
	call CopyBytes
	pop af
	cp NUM_WONDER_TRADE_OTS / 2
	lb bc, CAUGHT_BY_UNKNOWN, CAUGHT_BY_BOY
	jr c, .got_gender
	lb bc, CAUGHT_BY_GIRL, CAUGHT_BY_GIRL
.got_gender
	ld a, c
	ld [wOTTrademonCaughtData], a
	farcall SetGiftPartyMonCaughtData

; random ball: 2/3 a Poke Ball
	ld a, 3
	call RandomRange
	and a
	ld a, CAUGHT_POKE_BALL
	jr nz, .got_ball
	ld a, NUM_WONDER_TRADE_BALLS
	call RandomRange
	ld c, a
	ld b, 0
	ld hl, WonderTradeBalls
	add hl, bc
	ld a, [hl]
.got_ball
	ld [wOTTrademonCaughtBall], a
	push af
	ld hl, wPartyMon1CaughtBall
	call WonderTrade_GetLastMonAttr
	pop af
	ld [hl], a

; shininess, which TryAddMonToParty rolled at the usual odds
	newfarcall RollWonderTradeShininess
	push af
	ld hl, wPartyMon1UnownForm
	call WonderTrade_GetLastMonAttr
	pop bc
	ld a, [hl]
	and UNOWN_FORM_MASK
	or b
	ld [hli], a ; then the DVs
	ld [wOTTrademonUnownForm], a
	ld a, [hli]
	ld [wOTTrademonDVs], a
	ld a, [hl]
	ld [wOTTrademonDVs + 1], a
	ret

WonderTrade_PickSpecies:
; Return a = the ID of a random species, not [wPlayerTrademonSpecies], whose
; WonderTradeLevels range holds [wCurPartyLevel].
	ld a, [wPlayerTrademonSpecies]
	call GetPokemonIndexFromID
	ld b, h
	ld c, l
.pick
	call Random
	and HIGH(NUM_POKEMON_POW2 - 1)
	ld h, a
	call Random
	ld l, a
	or h
	jr z, .pick
	ld a, l
	cp LOW(NUM_POKEMON + 1)
	ld a, h
	sbc HIGH(NUM_POKEMON + 1)
	jr nc, .pick
	ld a, l
	cp c
	jr nz, .other_species
	ld a, h
	cp b
	jr z, .pick
.other_species
	push hl
	add hl, hl
	ld de, WonderTradeLevels - 2
	add hl, de
	ld a, [wCurPartyLevel]
	cp [hl] ; below the min?
	jr c, .next
	inc hl
	ld e, a
	ld a, [hl]
	cp e ; max below the level? (0, 0 always is)
.next
	pop hl
	jr c, .pick
	jmp GetPokemonIDFromIndex

WonderTrade_GetLastMonAttr:
; hl = the party struct field hl of the last party mon
	ld a, [wPartyCount]
	dec a
	jmp GetPartyLocation

WonderTrade_GetMonName:
; Copy species a's name to de.
	push de
	ld [wNamedObjectIndex], a
	call GetBasePokemonName
	ld hl, wStringBuffer1
	pop de
	ld bc, MON_NAME_LENGTH
	jmp CopyBytes

WonderTradeBalls:
	db CAUGHT_GREAT_BALL
	db CAUGHT_ULTRA_BALL
	db CAUGHT_LEVEL_BALL
	db CAUGHT_LURE_BALL
	db CAUGHT_MOON_BALL
	db CAUGHT_FRIEND_BALL
	db CAUGHT_FAST_BALL
	db CAUGHT_HEAVY_BALL
	db CAUGHT_LOVE_BALL
	db CAUGHT_PREMIER_BALL
	assert @ - WonderTradeBalls == NUM_WONDER_TRADE_BALLS

WonderTradeOTNames:
	table_width PLAYER_NAME_LENGTH
; boys
	db "Aiden@@@"
	db "Bram@@@@"
	db "Cody@@@@"
	db "Dorian@@"
	db "Elio@@@@"
	db "Finn@@@@"
	db "Gage@@@@"
	db "Hollis@@"
	db "Ivo@@@@@"
	db "Jasper@@"
	db "Kai@@@@@"
	db "Leon@@@@"
	db "Milo@@@@"
	db "Nash@@@@"
	db "Otto@@@@"
	db "Pax@@@@@"
	db "Quinn@@@"
	db "Rory@@@@"
	db "Silas@@@"
	db "Toby@@@@"
	db "Umar@@@@"
	db "Vance@@@"
	db "Wade@@@@"
	db "Xander@@"
	db "Yuri@@@@"
	db "Zane@@@@"
	db "Arlo@@@@"
	db "Basil@@@"
	db "Cyrus@@@"
	db "Dex@@@@@"
	db "Ezra@@@@"
	db "Hugo@@@@"
; girls
	db "Ada@@@@@"
	db "Bree@@@@"
	db "Cleo@@@@"
	db "Daisy@@@"
	db "Elsie@@@"
	db "Fern@@@@"
	db "Gwen@@@@"
	db "Hazel@@@"
	db "Iris@@@@"
	db "Juno@@@@"
	db "Kira@@@@"
	db "Luna@@@@"
	db "Mae@@@@@"
	db "Nell@@@@"
	db "Opal@@@@"
	db "Piper@@@"
	db "Rhea@@@@"
	db "Sage@@@@"
	db "Tess@@@@"
	db "Uma@@@@@"
	db "Vera@@@@"
	db "Wren@@@@"
	db "Yara@@@@"
	db "Zoe@@@@@"
	db "Amber@@@"
	db "Bella@@@"
	db "Coral@@@"
	db "Dina@@@@"
	db "Esme@@@@"
	db "Faye@@@@"
	db "Ivy@@@@@"
	db "Lark@@@@"
	assert_table_length NUM_WONDER_TRADE_OTS

INCLUDE "data/events/wonder_trade_levels.asm"

WonderTradeAskText:
	text "Would you like to"
	line "Wonder Trade?"
	done

WonderTradeEggText:
	text "Sorry, an EGG"
	line "can't be Wonder"
	cont "Traded."
	prompt

WonderTradeMailText:
	text "Please remove the"
	line "MAIL first."
	prompt

WonderTradeConfirmText:
	text "Wonder Trade"
	line "@"
	text_ram wStringBuffer1
	text "?"
	done

WonderTradeSearchText:
	text "Searching for a"
	line "trade partner…"
	prompt

WonderTradeTradedText:
	text_far Text_NPCTraded
	text_asm
	ld e, MUSIC_NONE
	call PlayMusic
	call DelayFrame
	ld hl, .fanfare
	ret

.fanfare
	text_far _NPCTradeFanfareText
	text_end

WonderTradeSentByText:
	text "It was sent by"
	line "@"
	text_ram wStringBuffer1
	text "!"
	prompt
