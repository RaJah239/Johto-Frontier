ChangeHiddenPowerType::
	ld hl, .IntroText
	call PrintText
	call YesNoBox
	jr c, .cancel

	ld hl, HiddenPowerNPC_WhichMonText
	call PrintText

.loop_party_menu
	call HiddenPowerNPC_SelectMon
	jr c, .cancel

.ask_type
	ld hl, .WhichTypeText
	call PrintText

	call .SelectTypeGrid
	jr c, .loop_party_menu

	ld c, a
	ld a, MON_HIDDEN_POWER
	call GetPartyParamLocation
	ld a, [hl]
	cp c
	jr z, .same_type

	ld [hl], c
	ld a, c
	ld [wNamedObjectIndex], a
	farcall GetTypeName

	call WaitSFX
	ld de, SFX_TRANSACTION
	call PlaySFX
	call WaitSFX

	ld hl, .ChangedTypeText
	jmp PrintText

.same_type
	ld hl, .SameTypeText
	call PrintText
	jr .ask_type

.cancel
	ld hl, HiddenPowerNPC_CancelText
	jmp PrintText

.SelectTypeGrid:
	xor a
	ldh [hBGMapMode], a
	ld hl, .TypeGridMenuHeader
	call LoadMenuHeader
	call MenuBox
	call .DrawTypeGrid
	call UpdateSprites

	ld a, 1
	ld [w2DMenuCursorInitY], a
	ld [w2DMenuCursorInitX], a
	ld [wMenuCursorY], a
	ld [wMenuCursorX], a
	ld a, 9
	ld [w2DMenuNumRows], a
	ld a, 2
	ld [w2DMenuNumCols], a
	ld a, (1 << 5) | (1 << 4) ; wrap vertically and horizontally
	ld [w2DMenuFlags1], a
	xor a
	ld [w2DMenuFlags2], a
	ld [wCursorOffCharacter], a
	ld [wCursorCurrentTile], a
	ld [wCursorCurrentTile + 1], a
	ld a, $19 ; 1-row step, 9-column step
	ld [w2DMenuCursorOffsets], a
	ld a, A_BUTTON | B_BUTTON | D_UP | D_DOWN | D_LEFT | D_RIGHT
	ld [wMenuJoypadFilter], a

	call .UpdateSelectedPreview
	farcall Place2DMenuCursor
	call ApplyTilemap

.grid_joypad_loop
	call ScrollingMenuJoypad
	bit B_BUTTON_F, a
	jr nz, .grid_cancel
	bit A_BUTTON_F, a
	jr nz, .grid_confirm
	call .UpdateSelectedPreview
	jr .grid_joypad_loop

.grid_confirm
	call PlayClickSFX
	call .GetSelectedGridEntry
	push af
	call CloseWindow
	pop af
	cp -1
	jr z, .grid_cancelled
	and a
	ret

.grid_cancel
	call PlayClickSFX
	call CloseWindow
.grid_cancelled
	scf
	ret

.DrawTypeGrid:
	ld de, .HiddenPowerTypes
	hlcoord 2, 1
	ld c, 9
.grid_row_loop
	push bc
	push hl
	call .PrintGridEntry
	pop hl
	push hl
	ld bc, 9
	add hl, bc
	call .PrintGridEntry
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop bc
	dec c
	jr nz, .grid_row_loop
	ret

.PrintGridEntry:
	ld a, [de]
	inc de
	push de
	cp -1
	jr z, .print_cancel
	ld b, a
	newfarcall PrintType
	pop de
	ret

.print_cancel
	ld de, .CancelOptionString
	call PlaceString
	pop de
	ret

.GetSelectedGridEntry:
	ld a, [wMenuCursorY]
	dec a
	add a
	ld b, a
	ld a, [wMenuCursorX]
	dec a
	add b
	ld e, a
	ld d, 0
	ld hl, .HiddenPowerTypes
	add hl, de
	ld a, [hl]
	ret

.UpdateSelectedPreview:
	hlcoord 9, 16
	ld bc, 10
	ld a, " "
	call ByteFill
	call .GetSelectedGridEntry
	hlcoord 9, 16
	cp -1
	jr z, .preview_cancel
	ld b, a
	farjp PrintType

.preview_cancel
	ld de, .CancelOptionString
	jmp PlaceString

.TypeGridMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, 10
	dw NULL
	db 1 ; default option

.CancelOptionString:
	db "Cancel@"

.HiddenPowerTypes:
	db BUG,      DARK
	db DRAGON,   ELECTRIC
	db FAIRY,    FIGHTING
	db FIRE,     FLYING
	db GHOST,    GRASS
	db GROUND,   ICE
	db POISON,   PSYCHIC_TYPE
	db ROCK,     STEEL
	db WATER,    -1

.IntroText:
	text "I can awaken a new"
	line "Hidden Power type."

	para "Change a #mon's"
	line "Hidden Power type?"
	done

.WhichTypeText:
	text "Current: @"
	text_ram wStringBuffer1
	text_start
	line "Select:"
	done

.ChangedTypeText:
	text_ram wStringBuffer2
	text "'s"
	line "Hidden Power is"
	cont "now @"
	text_ram wStringBuffer1
	text "!"
	done

.SameTypeText:
	text_ram wStringBuffer2
	text "'s"
	line "Hidden Power is"
	cont "already @"
	text_ram wStringBuffer1
	text "!"
	prompt

CheckHiddenPowerType::
	ld hl, .IntroText
	call PrintText
	call YesNoBox
	jr c, .cancel

	ld hl, HiddenPowerNPC_WhichMonText
	call PrintText

	call HiddenPowerNPC_SelectMon
	jr c, .cancel

	ld hl, .ResultText
	jmp PrintText

.cancel
	ld hl, HiddenPowerNPC_CancelText
	jmp PrintText

.IntroText:
	text "I can sense a"
	line "#mon's Hidden"
	cont "Power type."

	para "Check a #mon's"
	line "Hidden Power type?"
	done

.ResultText:
	text_ram wStringBuffer2
	text "'s"
	line "Hidden Power type"
	cont "is @"
	text_ram wStringBuffer1
	text "!"
	done

HiddenPowerNPC_SelectMon:
	farcall SelectMonFromParty
	ret c

	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg

	call IsAPokemon
	jr c, .not_a_pokemon

	call GetCurNickname
	ld de, wStringBuffer1
	call CopyName1

	ld a, MON_HIDDEN_POWER
	call GetPartyParamLocation
	ld a, [hl]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	and a
	ret

.egg
	ld hl, HiddenPowerNPC_EggText
	call PrintText
	jr HiddenPowerNPC_SelectMon

.not_a_pokemon
	ld hl, HiddenPowerNPC_NotAMonText
	call PrintText
	jr HiddenPowerNPC_SelectMon

HiddenPowerNPC_WhichMonText:
	text "Which #mon?"
	prompt

HiddenPowerNPC_EggText:
	text "An Egg doesn't"
	line "have Hidden Power!"
	prompt

HiddenPowerNPC_NotAMonText:
	text "That's not a"
	line "#mon!"
	prompt

HiddenPowerNPC_CancelText:
	text "Come back anytime."
	done
