SelectMonFromParty:
	call _SelectMonFromParty
	jmp ReturnToMapWithSpeechTextbox

; As above, except that picking a Pokemon does not rebuild the map: the
; party menu stays on screen so the caller can transition straight out of
; it. Cancelling still returns to the map as usual.
SelectMonFromPartyNoMap:
	call _SelectMonFromParty
	ret nc
	jmp ReturnToMapWithSpeechTextbox

_SelectMonFromParty:
	call DisableSpriteUpdates
	xor a
	ld [wPartyMenuActionText], a
	call ClearBGPalettes
	call InitPartyMenuLayout
	call WaitBGMap
	call SetDefaultBGPAndOBP
	call DelayFrame
	jmp PartyMenuSelect

SelectTradeOrDayCareMon:
	ld a, b
	ld [wPartyMenuActionText], a
	call DisableSpriteUpdates
	call ClearBGPalettes
	call InitPartyMenuLayout
	call WaitBGMap
	ld b, SCGB_PARTY_MENU
	call GetSGBLayout
	call SetDefaultBGPAndOBP
	call DelayFrame
	call PartyMenuSelect
	jmp ReturnToMapWithSpeechTextbox

InitPartyMenuLayout:
	call LoadPartyMenuGFX
	call InitPartyMenuWithCancel
	call InitPartyMenuGFX
	call WritePartyMenuTilemap
	; fallthrough

PlacePartyMenuText:
	hlcoord 0, 14
	lb bc, 2, 18
	call Textbox
	ld a, [wPartyCount]
	and a
	jr nz, .haspokemon
	ld de, YouHaveNoPKMNString
	jr .gotstring
.haspokemon
	call PartyMenuCanChooseFollower
	jr z, PlacePartyMenuFollowerText
	ld a, [wPartyMenuActionText]
	and $f ; drop high nibble
	ld hl, PartyMenuStrings
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
.gotstring
	ld a, [wOptions]
	push af
	set NO_TEXT_SCROLL, a
	ld [wOptions], a
	hlcoord 1, 16 ; Coord
	call PlaceString
	pop af
	ld [wOptions], a
	ret

; Follower controls are available on the ordinary overworld party screen.
PartyMenuCanChooseFollower:
	ld a, [wBattleMode]
	and a
	ret nz
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, [wPartyMenuActionText]
	and a
	ret

PlacePartyMenuFollowerText:
	hlcoord 1, 15
	ld de, .StartString
	call PlaceString
	hlcoord 1, 16
	ld de, .FollowerString
	call PlaceString
	ld a, [wSelectedFollower]
	and a
	jr z, .none
	dec a
	ld b, a
	ld a, [wPartyCount]
	cp b
	jr z, .none
	jr c, .none
	ld a, b
	ld hl, wPartyMonNicknames
	call GetNickname
	; Keep long nicknames inside the textbox's right border.
	ld a, [wStringBuffer1 + 9]
	cp "@"
	jr z, .name_fits
	ld a, "…"
	ld [wStringBuffer1 + 8], a
	ld a, "@"
	ld [wStringBuffer1 + 9], a
.name_fits
	ld de, wStringBuffer1
	jr .place
.none
	ld de, .NoneString
.place
	hlcoord 10, 16
	jmp PlaceString

.StartString: db "Start: Follower@"
.FollowerString: db "Follower:@"
.NoneString: db "None@"

LoadPartyMenuGFX:
	call LoadFontsBattleExtra
	farcall LoadBattleGenderIcons
	farcall LoadPartyMenuShinyIcon
	farcall LoadPartyMenuHeldItemIconGFX
	farcall InitPartyMenuPalettes
	farjp ClearSpriteAnims2

WritePartyMenuTilemap:
	ld hl, wOptions
	ld a, [hl]
	push af
	set NO_TEXT_SCROLL, [hl]
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, " "
	call ByteFill ; blank the tilemap
	call GetPartyMenuQualityIndexes
.loop
	ld a, [hli]
	cp -1
	jr z, .end
	push hl
	ld hl, .Jumptable
	rst JumpTable
	pop hl
	jr .loop
.end
	call PlacePartyMenuFollowerIcon
	; Held-item markers are background tiles so they stay fixed while
	; the party sprites move and bob.
	farcall PlacePartyMenuHeldItemIcons
	pop af
	ld [wOptions], a
	ret

.Jumptable:
; entries correspond to PARTYMENUQUALITY_* constants
	dw PlacePartyNicknames
	dw PlacePartyHPBar
	dw PlacePartyMenuHPDigits
	dw PlacePartyMonLevel
	dw PlacePartyMonStatus
	dw PlacePartyMonTMHMCompatibility
	dw PlacePartyMonEvoStoneCompatibility
	dw PlacePartyMonGender

PlacePartyMenuFollowerIcon:
	; Place the marker immediately left of the nickname at column 3.
	; Clear only occupied rows so the Cancel label keeps its "a".
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	hlcoord 2, 1
	ld de, 2 * SCREEN_WIDTH
.clear
	ld [hl], " "
	push hl
	push de
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], 0
	pop de
	pop hl
	add hl, de
	dec c
	jr nz, .clear

	ld a, [wSelectedFollower]
	and a
	ret z
	cp PARTY_LENGTH + 1
	ret nc
	ld b, a
	ld a, [wPartyCount]
	cp b
	ret c
	ld a, b
	dec a
	hlcoord 2, 1
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], PARTY_MENU_FOLLOWER_TILE
	ld de, wAttrmap - wTilemap
	add hl, de
	; Use the text palette's blue, above the animated mon sprite.
	ld [hl], PAL_BG_TEXT | PRIORITY
	ret

ApplyPartyMenuTilemap::
; Keep tiles and attributes in the same visible frame when covering/restoring
; status icons. A separate attribute copy exposes the other VRAM bank's tiles.
	ldh a, [hCGB]
	and a
	jmp z, WaitBGMap
	ld b, 3 ; copy both maps, retaining the pending palette update
	farjp _SafeCopyTilemapAtOnce

PlacePartyNicknames:
	hlcoord 3, 1
	ld a, [wPartyCount]
	and a
	jr z, .end
	ld c, a
	ld b, 0
.loop
	push bc
	push hl
	push hl
	ld hl, wPartyMonNicknames
	ld a, b
	call GetNickname
	pop hl
	call PlaceString
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
.end
	dec hl
	dec hl
	ld de, .CancelString
	jmp PlaceString

.CancelString: db "Cancel@"

PlacePartyHPBar:
	xor a
	ld [wPartyHPBarIndex], a
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 11, 2
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .skip
	push hl
	call PlacePartymonHPBar
	pop hl
	ld d, $6
	ld b, $0
	call DrawBattleHPBar
	ld hl, wHPPals
	ld a, [wPartyHPBarIndex]
	ld c, a
	ld b, 0
	add hl, bc
	call SetHPPal
	ld b, SCGB_PARTY_MENU_HP_BARS
	call GetSGBLayout
.skip
	ld hl, wPartyHPBarIndex
	inc [hl]
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
; PlacePartyMenuHeldItemIcons pushes both maps at the end of
; WritePartyMenuTilemap, so only the palettes are needed here
; (GetSGBLayout would push it a second time).
	ldh a, [hCGB]
	and a
	ret z
	farjp LoadPartyMenuPalsOnly

PlacePartymonHPBar:
	ld a, b
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1HP
	call AddNTimes
	ld a, [hli]
	or [hl]
	jr nz, .not_fainted
	xor a
	ld e, a
	ld c, a
	ret

.not_fainted
	dec hl
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	predef_jump ComputeHPBarPixels

PlacePartyMenuHPDigits:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 13, 1
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	push hl
	ld a, b
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1HP
	call AddNTimes
	ld e, l
	ld d, h
	pop hl
	push de
	lb bc, 2, 3
	call PrintNum
	pop de
	ld a, "/"
	ld [hli], a
	inc de
	inc de
	lb bc, 2, 3
	call PrintNum
.next
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

PlacePartyMonLevel:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 8, 2
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	push hl
	ld a, b
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Level
	call AddNTimes
	ld e, l
	ld d, h
	pop hl
	ld a, [de]
	cp 100 ; This is distinct from MAX_LEVEL.
	jr nc, .ThreeDigits
	ld a, "<LV>"
	ld [hli], a
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
.ThreeDigits:
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
.next
	pop hl
	ld de, SCREEN_WIDTH * 2
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

PlacePartyMonStatus:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 4, 2
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	ld a, b
	push af
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Status
	call AddNTimes
	ld e, l
	ld d, h
	pop af
	ld c, a
	farcall PlacePartyMonStatusIcon
.next
	pop hl
	ld de, SCREEN_WIDTH * 2
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

PlacePartyMonTMHMCompatibility:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 12, 2
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	push hl
	ld hl, wPartySpecies
	ld e, b
	ld d, 0
	add hl, de
	ld a, [hl]
	ld [wCurPartySpecies], a
	ld a, b
	ld [wCurPartyMon], a
IF DEF(DYNAMIC_MOVES)
	farcall CanLearnTMHMLive ; wPutativeTMHMMove is a live handle here
ELSE
	predef CanLearnTMHMMove
ENDC
	pop hl
	call .PlaceAbleNotAble
	call PlaceString
.next
	pop hl
	ld de, SCREEN_WIDTH * 2
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

.PlaceAbleNotAble:
; c = 1 if the mon can learn the TM/HM move.
; If the mon already knows the move, display "Learned@" instead.
	push bc
	push hl
	ld a, c
	and a
	jr z, .not_able_compat

; Can learn - check if already known.
	ld a, [wCurPartyMon]
	ld [wCurPartyMon], a
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld a, [wPutativeTMHMMove]
	ld b, a
	ld c, NUM_MOVES
.known_loop
	ld a, [hli]
	cp b
	jr z, .learned
	dec c
	jr nz, .known_loop
; not learned
	pop hl
	pop bc
	ld de, .string_able
	ret

.learned
	pop hl
	pop bc
	ld de, .string_learned
	ret

.not_able_compat
	pop hl
	pop bc
	ld de, .string_not_able
	ret

.string_able
	db "Able@"
.string_learned
	db "Learned@"
.string_not_able
	db "Not Able@"

PlacePartyMonEvoStoneCompatibility:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 12, 2
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	push hl
	ld a, b
	ld bc, PARTYMON_STRUCT_LENGTH
	ld hl, wPartyMon1Species
	call AddNTimes
IF DEF(DYNAMIC_SPECIES)
	ld a, [hl]
	newfarcall DynGetEvosAttacks
	call .DetermineCompatibilityAt
ELSE
	ld a, [hl]
	dec a
	ld e, a
	ld d, 0
	ld hl, EvosAttacksPointers
	add hl, de
	add hl, de
	call .DetermineCompatibility
ENDC
	pop hl
	call PlaceString
.next
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

.DetermineCompatibility:
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
.DetermineCompatibilityAt:
.loop2
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	and a
	jr z, .nope
	cp EVOLVE_ITEM
	jr nz, .skip_other
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	ld b, a
	ld a, [wCurItem]
	cp b
	jr z, .able
	jr .ordinary
.skip_other
	cp EVOLVE_STAT
	jr nz, .ordinary
	inc hl
.ordinary
	inc hl
	inc hl
	inc hl
	jr .loop2
.able
	ld de, .string_able
	ret

.nope
	ld de, .string_not_able
	ret

.string_able
	db "Able@"
.string_not_able
	db "Not Able@"

PlacePartyMonGender:
	ld a, [wPartyCount]
	and a
	ret z
	ld c, a
	ld b, 0
	hlcoord 6, 2 ; the shiny icon goes between it and the level
.loop
	push bc
	push hl
	call PartyMenuCheckEgg
	jr z, .next
	ld [wCurPartySpecies], a
	push hl
	ld a, b
	ld [wCurPartyMon], a
	xor a
	ld [wMonType], a
	call GetGender
	ld a, " " ; genderless
	jr c, .got_gender
	ld a, BATTLE_GENDER_TILE ; male (blue)
	jr nz, .got_gender
	inc a ; female (red)
.got_gender
	pop hl
	; the icon takes the text palette's blue (color 2) or red (color 1),
	; see _CGB_PartyMenuPals
	push af
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	cp " "
	ld a, PAL_BG_TEXT
	jr nz, .got_attr
	xor a
.got_attr
	ld [hl], a
	pop hl
	pop af
	ld [hli], a
	push hl
	ld a, [wCurPartyMon]
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld b, h
	ld c, l
	farcall CheckShininess
	pop hl
	jr nc, .next
	ld [hl], "<⁂>"
	; gold: palette 6's color 2 (LoadPartyMenuShinyIcon, _CGB_PartyMenuPals)
	push hl
	ld de, wAttrmap - wTilemap
	add hl, de
	ld [hl], 6
	pop hl
.next
	pop hl
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	pop bc
	inc b
	dec c
	jr nz, .loop
	ret

PartyMenuCheckEgg:
	ld a, LOW(wPartySpecies)
	add b
	ld e, a
	ld a, HIGH(wPartySpecies)
	adc 0
	ld d, a
	ld a, [de]
	cp EGG
	ret

GetPartyMenuQualityIndexes:
	ld a, [wPartyMenuActionText]
	and $f0
	jr nz, .skip
	ld a, [wPartyMenuActionText]
	and $f
	ld e, a
	ld d, 0
	ld hl, PartyMenuQualityPointers
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ret

.skip
	ld hl, PartyMenuQualityPointers.Default
	ret

INCLUDE "data/party_menu_qualities.asm"

InitPartyMenuGFX:
	ld hl, wPartyCount
	ld a, [hli]
	and a
	ret z
	ld c, a
	xor a
	ldh [hObjectStructIndex], a
.loop
	push bc
	push hl
	ld hl, LoadMenuMonIcon
	ld a, BANK(LoadMenuMonIcon)
	ld e, MONICON_PARTYMENU
	rst FarCall
	ldh a, [hObjectStructIndex]
	inc a
	ldh [hObjectStructIndex], a
	pop hl
	pop bc
	dec c
	jr nz, .loop
	farjp PlaySpriteAnimations

InitPartyMenuWithCancel:
; with cancel
	xor a
	ld [wSwitchMon], a
	ld de, PartyMenu2DMenuData
	call Load2DMenuData
	ld a, [wPartyCount]
	inc a
	ld [w2DMenuNumRows], a ; list length
	dec a
	ld b, a
	ld a, [wPartyMenuCursor]
	and a
	jr z, .skip
	inc b
	cp b
	jr c, .done
.skip
	ld a, 1
.done
	ld [wMenuCursorY], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuJoypadFilter], a
	ret

InitPartyMenuNoCancel:
; no cancel
	ld de, PartyMenu2DMenuData
	call Load2DMenuData
	ld a, [wPartyCount]
	ld [w2DMenuNumRows], a ; list length
	ld b, a
	ld a, [wPartyMenuCursor]
	and a
	jr z, .skip
	inc b
	cp b
	jr c, .done
.skip
	ld a, 1
.done
	ld [wMenuCursorY], a
	ld a, A_BUTTON | B_BUTTON
	ld [wMenuJoypadFilter], a
	ret

PartyMenu2DMenuData:
	db 1, 0 ; cursor start y, x
	db 0, 1 ; rows, columns
	db $60, $00 ; flags
	dn 2, 0 ; cursor offset
	db 0 ; accepted buttons

; sets carry if exitted menu.
PartyMenuSelect:
	; No select button in battle.
	ld a, [wBattleMode]
	and a
	jr nz, .skip_select_input

	; The Select button must only be allowed in the Start Party menu, 
	; or in the Move party menu.
	ld a, [wPartyMenuActionText]
	and $ff - $4
	jr nz, .skip_select_input

	; Only values (0) PARTYMENUACTION_CHOOSE_POKEMON
	; and 4 (PARTYMENUACTION_MOVE)
	; are allowed through the filter.
	ld a, [wMenuJoypadFilter]
	or SELECT
	ld [wMenuJoypadFilter], a

.skip_select_input
	call PartyMenuCanChooseFollower
	jr nz, .joypad
	ld hl, wMenuJoypadFilter
	set START_F, [hl]
.joypad
	call StaticMenuJoypad
	call PartyMenuCanChooseFollower
	jr nz, .selection
	ldh a, [hJoyLast]
	bit START_F, a
	jr z, .selection
	call TogglePartyMenuFollower
	call PlacePartyMenuFollowerIcon
	call PlacePartyMenuText
	call ApplyPartyMenuTilemap
	jr .skip_select_input
.selection
	call PlaceHollowCursor
	ld a, [wPartyCount]
	inc a
	ld b, a
	ld a, [wMenuCursorY] ; menu selection?
	cp b
	jr c, .check_b_button

	; At this point, we know the cursor is over the Cancel button (or beyond).

	; Can't exit by pressing Select on the Cancel button.
	ldh a, [hJoyLast]
	cp a
	bit SELECT_F, a
	ld a, [wMenuCursorY]
	jr z, .exitmenu ; Select wasn't pressed.

	call HideCursor
	jr .skip_select_input ; Ignore select on cancel.

.check_b_button
	ld [wPartyMenuCursor], a
	ldh a, [hJoyLast]
	ld b, a
	bit B_BUTTON_F, b
	jr nz, .exitmenu ; B button

	ld a, [wMenuCursorY]
	dec a
	ld [wCurPartyMon], a
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	ld [wCurPartySpecies], a

	ldh a, [hJoyLast]
	cp SELECT
	jr nz, .play_sfx

	; If the player presses select, either we start the switch process,
	; or we validate it.
	ld a, [wPartyMenuActionText]
	cp PARTYMENUACTION_MOVE
	jr z, .play_sfx

	push hl
	farcall SwitchPartyMons
	call WritePartyMenuTilemap
	call PlacePartyMenuText
	call SetDefaultBGPAndOBP
	pop hl
	jmp PartyMenuSelect

.play_sfx
	ld a, [hl]
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	and a
	ret

.exitmenu
	ld de, SFX_READ_TEXT_2
	call PlaySFX
	scf
	ret

TogglePartyMenuFollower:
	ld a, [wMenuCursorY]
	ld b, a
	ld a, [wPartyCount]
	cp b
	ret c
	ld a, [wSelectedFollower]
	cp b
	jr z, .remove
	ld a, b
	dec a
	ld hl, wPartySpecies
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	cp EGG
	ret z
	ld a, b
	jr .save
.remove
	xor a
.save
	ld [wSelectedFollower], a
	farcall HidePartyFollower
	ld de, SFX_READ_TEXT_2
	jmp PlaySFX

PartyMenuStrings:
	dw ChooseAMonString
	dw UseOnWhichPKMNString
	dw WhichPKMNString
	dw TeachWhichPKMNString
	dw MoveToWhereString
	dw UseOnWhichPKMNString
	dw ChooseAMonString
	dw ChooseAMonString
	dw ToWhichPKMNString

ChooseAMonString:     db "Choose a #mon.@"
UseOnWhichPKMNString: db "Use on which <PK><MN>?@"
WhichPKMNString:      db "Which <PK><MN>?@"
TeachWhichPKMNString: db "Teach which <PK><MN>?@"
MoveToWhereString:    db "Move to where?@"
ToWhichPKMNString:    db "To which <PK><MN>?@"
YouHaveNoPKMNString:  db "You have no <PK><MN>!@"

PrintPartyMenuActionText:
	ld a, [wCurPartyMon]
	ld hl, wPartyMonNicknames
	call GetNickname
	ld a, [wPartyMenuActionText]
	and $f
	ld hl, .MenuActionTexts
;.PrintText:
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wOptions]
	push af
	set NO_TEXT_SCROLL, a
	ld [wOptions], a
	call PrintText
	pop af
	ld [wOptions], a
	ret

.MenuActionTexts:
; entries correspond to PARTYMENUTEXT_* constants
	dw .CuredOfPoisonText
	dw .BurnWasHealedText
	dw .WasDefrostedText
	dw .WokeUpText
	dw .RidOfParalysisText
	dw .RecoveredSomeHPText
	dw .HealthReturnedText
	dw .RevitalizedText
	dw .GrewToLevelText
	dw .CameToItsSensesText

.RecoveredSomeHPText:
	text_far _RecoveredSomeHPText
	text_end

.CuredOfPoisonText:
	text_far _CuredOfPoisonText
	text_end

.RidOfParalysisText:
	text_far _RidOfParalysisText
	text_end

.BurnWasHealedText:
	text_far _BurnWasHealedText
	text_end

.WasDefrostedText:
	text_far _WasDefrostedText
	text_end

.WokeUpText:
	text_far _WokeUpText
	text_end

.HealthReturnedText:
	text_far _HealthReturnedText
	text_end

.RevitalizedText:
	text_far _RevitalizedText
	text_end

.GrewToLevelText:
	text_far _GrewToLevelText
	text_end

.CameToItsSensesText:
	text_far _CameToItsSensesText
	text_end
