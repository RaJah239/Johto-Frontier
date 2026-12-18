DEF NATURE_CHANGE_COST EQU 10

ChangeMonNature::
	ld hl, .IntroText
	call PrintText
	call YesNoBox
	jmp c, .cancel

	ld hl, .WhichMonText
	call PrintText

.loop_party_menu
	call .SelectMon
	jmp c, .cancel

	xor a
	ld [wMenuScrollPosition], a
	inc a
	ld [wMenuCursorPosition], a

.choose_nature
	call .SelectNature
	jr c, .loop_party_menu

	ld c, a ; chosen nature (0..NUM_NATURES-1)
	push bc
	call .GetSelectedMonNature
	pop bc
	cp c
	jr z, .same_nature

	push bc
	call .CountCrystalsInBag
	pop bc
	cp NATURE_CHANGE_COST
	jr c, .not_enough_crystals

	; Deduct 10 Crystals from the bag.
	push bc
	ld a, CRYSTAL
	ld [wCurItem], a
	ld a, NATURE_CHANGE_COST
	ld [wItemQuantityChange], a
	ld a, -1
	ld [wCurItemQuantity], a
	ld hl, wNumItems
	call TossItem
	pop bc

	; Store new nature in MON_AWAY while preserving MON_AWAY_F (bit 0).
	push bc
	ld a, MON_AWAY
	call GetPartyParamLocation
	ld a, [hl]
	and ~MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	sla c
	or c
	ld [hl], a

	; Recalculate party mon stats without altering current HP.
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurSpecies], a
	call GetBaseData
	ld a, MON_MAXHP
	call GetPartyParamLocation
	ld d, h
	ld e, l
	ld a, MON_EVS - 1
	call GetPartyParamLocation
	ld b, TRUE
	predef CalcMonStats
	pop bc

	ld e, c
	farcall CopyNatureName

	call WaitSFX
	ld de, SFX_TRANSACTION
	call PlaySFX
	farcall CrystalCountInBag

	ld hl, .ChangedNatureText
	jmp PrintText

.same_nature
	ld e, c
	farcall CopyNatureName
	ld hl, .SameNatureText
	call PrintText
	jmp .choose_nature

.not_enough_crystals
	ld hl, .NotEnoughCrystalsText
	jmp PrintText

.cancel
	ld hl, .CancelText
	jmp PrintText

.SelectMon:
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
	and a
	ret

.egg
	ld hl, .EggText
	call PrintText
	jr .SelectMon

.not_a_pokemon
	ld hl, .NotAMonText
	call PrintText
	jr .SelectMon

.GetSelectedMonNature:
	ld a, MON_AWAY
	call GetPartyParamLocation
	ld a, [hl]
	and MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	rra
	cp NUM_NATURES
	ret c
	xor a
	ret

.CountCrystalsInBag:
	ld hl, wItems
	ld c, MAX_ITEMS
.crystal_loop
	ld a, [hli]
	cp -1
	jr z, .no_crystals
	dec c
	jr z, .no_crystals
	cp CRYSTAL
	jr z, .found_crystals
	inc hl
	jr .crystal_loop
.found_crystals
	ld a, [hl]
	ret
.no_crystals
	xor a
	ret

.SelectNature:
	call LoadStandardMenuHeader
	call ClearSprites
	ld hl, .NatureMenuHeader
	call LoadMenuHeader
	call .DrawTopBoxes
	call InitScrollingMenu
.input_loop
	call ScrollingMenu
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	ld a, [wMenuJoypad]
	cp D_RIGHT
	jr z, .page_down
	cp D_LEFT
	jr z, .page_up
	cp B_BUTTON
	jr z, .menu_cancel
	cp A_BUTTON
	jr nz, .input_loop
	ld a, [wMenuSelection]
	cp -1
	jr z, .menu_cancel
	dec a ; 1..NUM_NATURES -> 0..NUM_NATURES-1
	push af
	call CloseWindow
	call CloseWindow
	call UpdateSprites
	pop af
	and a
	ret

.menu_cancel
	call CloseWindow
	call CloseWindow
	call UpdateSprites
	scf
	ret

.page_down
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wMenuScrollPosition]
	add c
	ld c, a
	ld a, [wScrollingMenuListSize]
	inc a
	ld d, a
	ld a, [wMenuData_ScrollingMenuHeight]
	ld e, a
	ld a, d
	sub e
	jr nc, .have_max
	xor a
.have_max
	cp c
	jr nc, .use_new
	ld c, a
.use_new
	ld a, c
	ld [wMenuScrollPosition], a
	jr .input_loop

.page_up
	ld a, [wMenuData_ScrollingMenuHeight]
	ld c, a
	ld a, [wMenuScrollPosition]
	sub c
	jr nc, .back_ok
	xor a
.back_ok
	ld [wMenuScrollPosition], a
	jr .input_loop

.DrawTopBoxes:
	hlcoord 0, 0
	lb bc, 1, 7
	call Textbox
	hlcoord 1, 1
	ld de, .CostText
	call PlaceString

	hlcoord 10, 0
	lb bc, 1, 8
	call Textbox
	hlcoord 11, 0
	ld de, .NowText
	call PlaceString
	call .GetSelectedMonNature
	ld e, a
	farcall CopyNatureName
	hlcoord 11, 1
	ld de, wStringBuffer1
	jmp PlaceString

.NatureMenuHeader:
	db MENU_BACKUP_TILES
	menu_coords 1, 4, SCREEN_WIDTH - 2, 16
	dw .NatureMenuData
	db 1

.NatureMenuData:
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3
	db 6 ; rows
	db 0 ; columns
	db SCROLLINGMENU_ITEMS_NORMAL
	dba .NatureList
	dba .DisplayNatureRow
	dba NULL
	dba .NoOpFunction

.NoOpFunction:
	ret

.NatureList:
	db NUM_NATURES
	db LONELY + 1
	db ADAMANT + 1
	db NAUGHTY + 1
	db BRAVE + 1
	db HARDY + 1
	db BOLD + 1
	db IMPISH + 1
	db LAX + 1
	db RELAXED + 1
	db DOCILE + 1
	db MODEST + 1
	db MILD + 1
	db RASH + 1
	db QUIET + 1
	db BASHFUL + 1
	db CALM + 1
	db GENTLE + 1
	db CAREFUL + 1
	db SASSY + 1
	db QUIRKY + 1
	db TIMID + 1
	db HASTY + 1
	db JOLLY + 1
	db NAIVE + 1
	db SERIOUS + 1
	db -1 ; end

.DisplayNatureRow:
	push de
	ld a, [wMenuSelection]
	dec a ; 0..NUM_NATURES-1
	push af
	ld e, a
	farcall CopyNatureName
	pop af
	pop hl
	push hl
	push af
	ld de, wStringBuffer1
	call PlaceString
	pop af
	pop hl
	ld bc, 8
	add hl, bc
	ld b, 0
.div5
	cp 5
	jr c, .got_mod5
	sub 5
	inc b
	jr .div5
.got_mod5
	; b = boosted stat (0..4), a = lowered stat (0..4)
	cp b
	jr z, .neutral
	push af ; save lowered stat
	ld [hl], "▲"
	inc hl
	push hl
	ld a, b
	call .GetStatShortName
	call PlaceString
	pop hl
	ld bc, 4
	add hl, bc
	ld [hl], "▼"
	inc hl
	pop af ; restore lowered stat
	call .GetStatShortName
	jmp PlaceString

.neutral
	ld de, .NeutralText
	jmp PlaceString

.GetStatShortName:
; Input: a = stat index (0..4). Returns de = pointer to 3-char stat string.
	push hl
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, .StatShortNames
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ret

.StatShortNames:
	db "Atk@"
	db "Def@"
	db "Spe@"
	db "SpA@"
	db "SpD@"

.CostText:
	db "Cost×10@"

.NowText:
	db "Now@"

.NeutralText:
	db "Neutral@"

.IntroText:
	text "I can change a"
	line "#mon's Nature"
	cont "for 10 Crystals."

	para "Change a #mon's"
	line "Nature?"
	done

.WhichMonText:
	text "Which #mon?"
	prompt

.ChangedNatureText:
	text_ram wStringBuffer2
	text "'s"
	line "Nature became"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	done

.SameNatureText:
	text_ram wStringBuffer2
	text "'s"
	line "Nature is already"
	cont "@"
	text_ram wStringBuffer1
	text "!"
	prompt

.NotEnoughCrystalsText:
	text "You don't have"
	line "enough Crystals…"
	done

.EggText:
	text "An Egg's Nature"
	line "cannot be changed!"
	prompt

.NotAMonText:
	text "That's not a"
	line "#mon!"
	prompt

.CancelText:
	text "Drop by anytime!"
	done
