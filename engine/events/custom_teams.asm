; Dueling Book team: register your party as a custom opponent team, then battle it.
;
; Teams live in SRAM outside the save and checksum regions (sCustomTeams), so
; they survive releasing, evolving or trading the originals and a soft reset.
; Each Pokemon keeps only its species, held item, moves, Unown form (letter and
; shininess) and DVs. Records hold bits 0-7 of the species and move indexes;
; bits 8-10 sit at the record's end (one word per Pokemon). A battle rebuilds
; every one at CUSTOM_TEAM_LEVEL with level-derived EVs, then reuses the Battle
; Tower battle rules: no EXP, no whiteout and no prize money.

	const_def
	const CUSTOMTEAM_BATTLE
	const CUSTOMTEAM_REGISTER
	const CUSTOMTEAM_RENAME
	const CUSTOMTEAM_DELETE

	assert MON_SPECIES == 0
	assert CUSTOM_TEAM_MON_LENGTH == 10 ; CustomTeams_WritePartyToSlot scales by 8 + 2
	assert MON_HIDDEN_POWER == MON_AWAY + 1
	assert MON_UNOWN_FORM == MON_HIDDEN_POWER + 1 ; copied together
	assert MON_DVS == MON_UNOWN_FORM + 1 ; copied together
	assert TYPES_END <= %00100000 ; bits 5-7 of Hidden Power hold nature bits 0-2
	assert (UNOWN_FORM_MASK | SHINY_MASK) == %10011111 ; bits 5-6 of Unown form hold nature bits 3-4
	assert MON_NATURE_SHIFT == 1
	assert NUM_CUSTOM_TEAMS < 100 ; CustomTeams_GetSlotDigits

CustomTeamBook::
; callasm from the book, with the text box open.
; wScriptVar is TRUE if a team was picked to battle (wBT_OTTrainer is loaded), else FALSE.
	call CustomTeams_Init
	xor a
	ld [wScriptVar], a
	ld [wCustomTeamSlot], a
.loop
	call CustomTeams_SlotMenu
	ret c
	ld [wCustomTeamSlot], a
	call CustomTeams_ActionMenu
	push af
	call CloseWindow ; the team list
	pop af
	jr c, .loop
	cp CUSTOMTEAM_BATTLE
	jr z, .battle
	cp CUSTOMTEAM_REGISTER
	jr z, .register
	cp CUSTOMTEAM_RENAME
	jr z, .rename
	call CustomTeams_Delete
	jr .loop

.register
	call CustomTeams_Register
	jr .loop

.rename
	call CustomTeams_Rename
	jr .loop

.battle
	ld hl, CustomTeams_BattleText
	call PrintText
	call YesNoBox
	jr c, .loop
	call CustomTeams_LoadOpponent
	jr c, .loop
	ld a, TRUE
	ld [wScriptVar], a
	ret

CustomTeamBattle::
; callasm: fight the team picked by CustomTeamBook. wScriptVar = wBattleResult (0 = won).
; The Tower's progress is never touched, and what a battle can cost the player's
; party (held items, happiness) is put back; HP, PP and status are healed.
	call CustomTeams_BackupParty
	ld a, [wOptions]
	push af
	ld hl, wOptions
	set BATTLE_SHIFT, [hl] ; SET MODE
	ld a, [wInBattleTowerBattle]
	push af
	or 1 | (1 << CUSTOM_TEAM_BATTLE_F) ; bit 1: no Tower trainer speech
	ld [wInBattleTowerBattle], a
	ld a, [wBattleFactoryMode]
	push af
	xor a ; Tower battle music, not the Factory's
	ld [wBattleFactoryMode], a
	ld [wLinkMode], a

	farcall HealParty
	; the records (from CustomTeams_LoadOpponent) hold the team's IDs until the
	; battle's party is read from them
	ld hl, wStateFlags
	set BT_RECORDS_F, [hl]
	farcall CopyBTTrainer_ToTemp
	farcall ReadBTTrainerPartyFromTemp
	ld hl, wStateFlags
	res BT_RECORDS_F, [hl]
	; the Tower always fields six; trim the party to the registered team
	ld a, [wCustomTeamCount]
	ld [wOTPartyCount], a
	ld c, a
	ld b, 0
	ld hl, wOTPartySpecies
	add hl, bc
	ld [hl], -1

	predef StartBattle

	farcall HealParty
	call CustomTeams_RestoreParty
	ld a, [wBattleResult]
	ld [wScriptVar], a
	pop af
	ld [wBattleFactoryMode], a
	pop af
	ld [wInBattleTowerBattle], a
	pop af
	ld [wOptions], a
	ret

CustomTeams_Init:
; Wipe the book the first time it is used (or after the SRAM was emptied).
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	ld a, [sCustomTeamCheck]
	cp CUSTOM_TEAM_CHECK
	jr z, .done
	ld hl, sCustomTeamCheck
	ld bc, 1 + CUSTOM_TEAM_LENGTH * NUM_CUSTOM_TEAMS
	xor a
	call ByteFill
	ld a, CUSTOM_TEAM_CHECK
	ld [sCustomTeamCheck], a
.done
	jmp CloseSRAM

CustomTeams_GetSlotAddress:
; a = slot. Returns hl = its SRAM record.
	ld hl, sCustomTeams
	ld bc, CUSTOM_TEAM_LENGTH
	jmp AddNTimes

CustomTeams_GetSlotDigits:
; a = slot. Returns its number (slot + 1) in text: b = tens, c = ones.
	inc a
	ld b, "0" - 1
.tens
	inc b
	sub 10
	jr nc, .tens
	add 10
	add "0"
	ld c, a
	ret

CustomTeams_GetHighBitsAddress:
; a = Pokemon position in team wCustomTeamSlot. Returns hl = its high-bits
; word. Preserves de.
	add a
	add CUSTOM_TEAM_HIGH_BITS
	push af
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	pop af
	ld c, a
	ld b, 0
	add hl, bc
	ret

CustomTeams_ClearHighBits:
; Clear the high-bits words of team wCustomTeamSlot (SRAM open).
	xor a
	call CustomTeams_GetHighBitsAddress
	ld bc, PARTY_LENGTH * 2
	xor a
	jmp ByteFill

CustomTeams_PackHighBits:
; hl = a party Pokemon. Returns de = bits 8-10 of its species and move indexes:
; species in bits 0-2, move N (1-4) in bits 3N to 3N+2. Preserves hl.
	push hl
	ld de, 0
	ld bc, MON_MOVES + NUM_MOVES - 1
	add hl, bc
	ld c, NUM_MOVES
.moves
	ld a, [hld]
	push hl
	call GetMoveIndexFromID
	ld a, h
	pop hl
	call .add
	dec c
	jr nz, .moves
	pop hl
	push hl
	ld a, [hl] ; MON_SPECIES
	call GetPokemonIndexFromID
	ld a, h
	pop hl
	; fallthrough
.add
; de = de << 3 | (a & 7)
	and %111
	sla e
	rl d
	sla e
	rl d
	sla e
	rl d
	or e
	ld e, a
	ret

CustomTeams_ReadIndex:
; hl = a record's index low byte, de = the Pokemon's packed high bits.
; Returns bc = the index; hl is past the byte and de shifts to the next field.
	ld a, e
	and %111
	ld b, a
	ld c, [hl]
	inc hl
	srl d
	rr e
	srl d
	rr e
	srl d
	rr e
	ret

CustomTeams_ReadCount:
; a = slot. Returns a = team size, 0 if the slot is empty or corrupt.
	call CustomTeams_GetSlotAddress
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	ld a, [hl]
	call CloseSRAM
	cp PARTY_LENGTH + 1
	ret c
	xor a
	ret

CustomTeams_SlotMenu:
; Show the team list. Its window stays open after a pick; carry if cancelled
; (window closed), else a = the chosen slot.
	call LoadStandardMenuHeader
	ld hl, CustomTeams_WhichTeamText
	call PrintText
	ld hl, CustomTeams_SlotMenuHeader
	call CopyMenuHeader
	; put the cursor back on the last team viewed
	ld a, [wCustomTeamSlot]
	ld c, 0
	cp CUSTOM_TEAM_MENU_ROWS
	jr c, .cursor_ok
	sub CUSTOM_TEAM_MENU_ROWS - 1
	ld c, a
	ld a, CUSTOM_TEAM_MENU_ROWS - 1
.cursor_ok
	inc a
	ld [wMenuCursorPosition], a
	ld a, c
	ld [wMenuScrollPosition], a
	call InitScrollingMenu
	call UpdateSprites
.menu
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .cancel
	cp D_LEFT
	jr z, .page_up
	cp D_RIGHT
	jr z, .page_down
	ld a, [wScrollingMenuCursorPosition]
	and a ; clear carry
	ret

.cancel
	call CloseWindow
	scf
	ret

.page_up
; Left: up a window of teams, stopping at the first
	call .GetPosition
	sub CUSTOM_TEAM_MENU_ROWS
	jr nc, .got_up_position
	xor a
.got_up_position
	ld b, a
	ld a, [hl]
	sub CUSTOM_TEAM_MENU_ROWS
	jr nc, .set_position
	xor a
	jr .set_position

.page_down
; Right: down a window of teams, stopping at the last. Cancel stays put.
	call .GetPosition
	cp NUM_CUSTOM_TEAMS ; Cancel
	jr z, .got_down_position
	add CUSTOM_TEAM_MENU_ROWS
	cp NUM_CUSTOM_TEAMS
	jr c, .got_down_position
	ld a, NUM_CUSTOM_TEAMS - 1
.got_down_position
	ld b, a
	ld a, [hl]
	add CUSTOM_TEAM_MENU_ROWS
	cp NUM_CUSTOM_TEAMS + 1 - CUSTOM_TEAM_MENU_ROWS
	jr c, .set_position
	ld a, NUM_CUSTOM_TEAMS + 1 - CUSTOM_TEAM_MENU_ROWS
.set_position
; b = the row to select, a = the row at the top of the window
	ld [hl], a
	ld c, a
	ld a, b
	sub c
	inc a
	ld [wMenuCursorPosition], a
	jr .menu

.GetPosition:
; Returns a = the selected row (NUM_CUSTOM_TEAMS is Cancel), hl = wMenuScrollPosition
	ld hl, wMenuScrollPosition
	ld a, [wMenuCursorY]
	dec a
	add [hl]
	ret

CustomTeams_SlotMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, 10 ; border is drawn 1 outside: fills the screen above the text box
	dw .MenuData
	db 1 ; default option

.MenuData:
	; LEFT/RIGHT with FUNCTION3 also loops the list (see ScrollingMenu_CanWrap)
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3 ; flags
	db CUSTOM_TEAM_MENU_ROWS, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dba CustomTeams_SlotList
	dba CustomTeams_PlaceMenuEntry
	dba NULL
	dba DoNothing

CustomTeams_SlotList:
	db NUM_CUSTOM_TEAMS
for n, NUM_CUSTOM_TEAMS
	db n
endr
	db -1

CustomTeams_PlaceMenuEntry:
; " 1 Name" or "10 - Empty -" for the slot in wMenuSelection, drawn at de.
	push de
	ld a, [wMenuSelection]
	push af
	call CustomTeams_GetSlotAddress
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	pop af
	call CustomTeams_GetSlotDigits
	ld de, wStringBuffer2
	ld a, b
	cp "0"
	jr nz, .got_tens
	ld a, " "
.got_tens
	ld [de], a
	inc de
	ld a, c
	ld [de], a
	inc de
	ld a, " "
	ld [de], a
	inc de
	ld a, [hli]
	and a
	jr z, .empty
	cp PARTY_LENGTH + 1
	jr nc, .empty
	ld bc, NAME_LENGTH
	call CopyBytes
	jr .done
.empty
	ld hl, .EmptyName
	ld bc, .EmptyNameEnd - .EmptyName
	call CopyBytes
.done
	call CloseSRAM
	pop hl
	ld de, wStringBuffer2
	jmp PlaceString

.EmptyName: db "- Empty -@"
.EmptyNameEnd:

CustomTeams_ActionMenu:
; Picks what to do with the team in wCustomTeamSlot, over its open list.
; Carry if cancelled, else a = CUSTOMTEAM_*.
	ld a, [wCustomTeamSlot]
	call CustomTeams_ReadCount
	and a
	jr z, .empty
	ld hl, CustomTeams_FullActionMenuHeader
	call LoadMenuHeader
	call VerticalMenu
	jr c, .cancel
	ld a, [wMenuCursorY]
	cp 5 ; Cancel
	jr z, .cancel
	dec a
	and a ; clear carry
	jr .done
.empty
	ld hl, CustomTeams_EmptyActionMenuHeader
	call LoadMenuHeader
	call VerticalMenu
	jr c, .cancel
	ld a, [wMenuCursorY]
	cp 2 ; Cancel
	jr z, .cancel
	ld a, CUSTOMTEAM_REGISTER
	and a ; clear carry
	jr .done
.cancel
	scf
.done
	push af
	call CloseWindow
	pop af
	ret

CustomTeams_FullActionMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 9, 0, 19, 11
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 5 ; items
	assert CUSTOMTEAM_BATTLE == 0 && CUSTOMTEAM_REGISTER == 1 && CUSTOMTEAM_RENAME == 2 && CUSTOMTEAM_DELETE == 3
	db "Battle@"
	db "Register@"
	db "Rename@"
	db "Delete@"
	db "Cancel@"

CustomTeams_EmptyActionMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 9, 0, 19, 5
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 2 ; items
	db "Register@"
	db "Cancel@"

CustomTeams_CountPartyMons:
; Returns a = number of party members that are not Eggs.
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld c, 0
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	cp EGG
	jr z, .next
	inc c
.next
	dec b
	jr nz, .loop
	ld a, c
	ret

CustomTeams_Register:
; Store the party in wCustomTeamSlot, asking before replacing a team.
	call CustomTeams_CountPartyMons
	and a
	ld hl, CustomTeams_NoMonsText
	jr z, .message
	ld a, [wCustomTeamSlot]
	call CustomTeams_ReadCount
	and a
	jr z, .write
	ld hl, CustomTeams_OverwriteText
	call PrintText
	call YesNoBox
	ret c
.write
	call CustomTeams_WritePartyToSlot
	ld hl, CustomTeams_RegisteredText
	call PrintText
	ld a, [wCustomTeamIndex] ; nonzero: a new team, still on its default name
	and a
	ret z
	ld hl, CustomTeams_NameNowText
	call PrintText
	call YesNoBox
	ret c
	jmp CustomTeams_Rename
.message
	jmp PrintText

CustomTeams_WritePartyToSlot:
; Copy the party's non-Egg members into wCustomTeamSlot. A team that was empty
; gets the name "Team N"; wCustomTeamIndex is nonzero afterwards if so.
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	push hl
	ld a, [hl]
	and a
	push af ; z: the slot was empty
	ld bc, CUSTOM_TEAM_MONS
	add hl, bc
	push hl
	call CustomTeams_ClearHighBits
	pop de
	xor a
	ld [wCustomTeamIndex], a
	ld [wCustomTeamCount], a
.loop
	ld a, [wCustomTeamIndex]
	ld c, a
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld a, [hl]
	cp EGG
	jr z, .next
	ld a, [wCustomTeamIndex]
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	push hl
	ld a, [hl] ; MON_SPECIES
	push hl
	call GetPokemonIndexFromID
	ld a, l ; index bits 0-7
	pop hl
	ld [de], a
	inc de
	ld bc, MON_ITEM
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de
	pop hl
	push hl
	ld bc, MON_MOVES
	add hl, bc
	ld c, NUM_MOVES
.copy_moves
	ld a, [hli]
	push hl
	call GetMoveIndexFromID
	ld a, l ; index bits 0-7
	pop hl
	ld [de], a
	inc de
	dec c
	jr nz, .copy_moves
	pop hl
	ld bc, MON_AWAY
	add hl, bc
	ld a, [hli] ; MON_AWAY (bits 1-5 = nature)
	and MON_NATURE_MASK
	ld b, a
	; Pack nature bits 0-2 (MON_AWAY bits 1-3) into bits 5-7 of Hidden Power type.
	and %00001110
	swap a
	ld c, a
	ld a, [hli] ; MON_HIDDEN_POWER
	and %00011111
	or c
	ld [de], a
	inc de
	; Pack nature bits 3-4 (MON_AWAY bits 4-5) into bits 5-6 of Unown form.
	ld a, b
	and %00110000
	add a
	ld c, a
	ld a, [hli] ; MON_UNOWN_FORM
	and UNOWN_FORM_MASK | SHINY_MASK
	or c
	ld [de], a
	inc de
	ld bc, 2 ; DVs
	call CopyBytes
	; index bits 8-10
	push de
	ld a, [wCustomTeamIndex]
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	call CustomTeams_PackHighBits
	ld a, [wCustomTeamCount]
	call CustomTeams_GetHighBitsAddress
	ld [hl], e
	inc hl
	ld [hl], d
	pop de
	ld hl, wCustomTeamCount
	inc [hl]
.next
	ld hl, wCustomTeamIndex
	inc [hl]
	ld a, [wPartyCount]
	cp [hl]
	jmp nz, .loop

	; clear the unused entries
	ld a, [wCustomTeamCount]
	ld c, a
	ld a, PARTY_LENGTH
	sub c
	jr z, .filled
	ld c, a
	add a
	add a
	add a
	add c
	add c ; * CUSTOM_TEAM_MON_LENGTH
	ld c, a
	ld b, 0
	ld h, d
	ld l, e
	xor a
	call ByteFill
.filled
	pop af
	pop hl
	push af
	ld a, [wCustomTeamCount]
	ld [hli], a
	pop af
	jr nz, .keep_name
	push hl
	ld a, "@"
	ld bc, NAME_LENGTH
	call ByteFill
	pop de
	ld hl, .TeamString
	ld bc, .TeamStringEnd - .TeamString
	call CopyBytes
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotDigits
	ld a, b
	cp "0"
	jr z, .no_tens
	ld [de], a
	inc de
.no_tens
	ld a, c
	ld [de], a
	ld a, TRUE
	ld [wCustomTeamIndex], a
	jmp CloseSRAM
.keep_name
	xor a
	ld [wCustomTeamIndex], a
	jmp CloseSRAM

.TeamString: db "Team "
.TeamStringEnd:

CustomTeams_Rename:
; Ask for a new name for wCustomTeamSlot; an empty name keeps the old one.
	ld hl, CustomTeams_WhatNameText
	call PrintText
	ld hl, wStringBuffer2
	ld bc, NAME_LENGTH
	ld a, "@"
	call ByteFill
	ld b, NAME_TEAM
	ld de, wStringBuffer2
	farcall _NamingScreen
	call CustomTeams_IsNameEmpty
	ret c
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	inc hl ; CUSTOM_TEAM_NAME
	ld d, h
	ld e, l
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	ld hl, wStringBuffer2
	ld bc, NAME_LENGTH
	call CopyBytes
	jmp CloseSRAM

CustomTeams_IsNameEmpty:
; Carry if the name in wStringBuffer2 has no visible characters.
	ld hl, wStringBuffer2
	ld c, NAME_LENGTH - 1
.loop
	ld a, [hli]
	cp "@"
	jr z, .empty
	cp " "
	jr nz, .nonspace
	dec c
	jr nz, .loop
.empty
	scf
	ret
.nonspace
	and a
	ret

CustomTeams_Delete:
	ld hl, CustomTeams_DeleteText
	call PrintText
	call YesNoBox
	ret c
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	ld bc, CUSTOM_TEAM_LENGTH
	xor a
	call ByteFill
	call CloseSRAM
	ld hl, CustomTeams_DeletedText
	jmp PrintText

CustomTeams_LoadOpponent:
; Build wBT_OTTrainer from wCustomTeamSlot, each Pokemon at CUSTOM_TEAM_LEVEL.
; Carry if the team is unusable. wCustomTeamCount = the team size on success.
	; The records alone hold their IDs until CustomTeamBattle reads the battle's
	; party from them: garbage collection must keep them meanwhile.
	ld hl, wStateFlags
	set BT_RECORDS_F, [hl]
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBT_OTTrainer)
	ldh [rSVBK], a
	ld hl, wBT_OTTrainer
	ld bc, BATTLE_TOWER_STRUCT_LENGTH
	xor a
	call ByteFill
	ld a, CUSTOM_TEAM_TRAINER_CLASS
	ld [wBT_OTTrainerClass], a
	xor a
	ld [wCustomTeamIndex], a ; Pokemon built
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	ld a, BANK(sCustomTeamCheck)
	call OpenSRAM
	ld a, [hli]
	and a
	jr z, .done
	cp PARTY_LENGTH + 1
	jr nc, .done
	ld [wCustomTeamCount], a
	ld de, wBT_OTName
	ld bc, NAME_LENGTH - 1
	call CopyBytes
	inc hl ; skip the name's last byte
	ld de, wBT_OTMon1
.mon_loop
	push hl
	push de
	; de = this Pokemon's index bits 8-10 (position = team size - mons left)
	ld a, [wCustomTeamSlot]
	call CustomTeams_GetSlotAddress
	ld a, [wCustomTeamCount]
	ld b, a
	ld a, [hl]
	sub b
	call CustomTeams_GetHighBitsAddress
	ld a, [hli]
	ld e, a
	ld d, [hl]
	pop bc ; wBT_OTMon write cursor
	pop hl
	push hl
	push bc
	; the species index must be 1 to NUM_POKEMON
	push hl
	push de
	call CustomTeams_ReadIndex
	pop de
	pop hl
	ld a, b
	or c
	jr z, .bad_mon
	ld a, c
	sub LOW(NUM_POKEMON + 1)
	ld a, b
	sbc HIGH(NUM_POKEMON + 1)
	jr nc, .bad_mon
	call CustomTeams_ExpandMon
	pop de
	ld hl, wBT_OTTempMon1
	ld bc, NICKNAMED_MON_STRUCT_LENGTH
	call CopyBytes
	pop hl
	ld a, [wCustomTeamIndex]
	inc a
	ld [wCustomTeamIndex], a
	jr .skip_mon
.bad_mon
	pop de
	pop hl
.skip_mon
	ld bc, CUSTOM_TEAM_MON_LENGTH
	add hl, bc
	ld a, [wCustomTeamCount]
	dec a
	ld [wCustomTeamCount], a
	jr nz, .mon_loop
.done
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ld a, [wCustomTeamIndex]
	ld [wCustomTeamCount], a
	and a
	ret nz
	scf
	ret

CustomTeams_ExpandMon:
; hl = a registered Pokemon (SRAM open), de = its index bits 8-10. Builds it at
; CUSTOM_TEAM_LEVEL, with its name, in wBT_OTTempMon1. Stats come from the
; species, DVs and EVs.
	call CustomTeams_ReadIndex
	push hl
	ld h, b
	ld l, c
	call GetPokemonIDFromIndex
	ld [wBT_OTTempMon1Species], a
	pop hl
	ld a, [hli]
	ld [wBT_OTTempMon1Item], a
for n, NUM_MOVES
	call CustomTeams_ReadIndex
	push hl
	ld h, b
	ld l, c
	call GetMoveIDFromIndex
	ld [wBT_OTTempMon1Moves + n], a
	pop hl
endr
	ld a, [hli]
	push af ; packed Hidden Power type + nature bits 0-2
	ld a, [hli]
	push af ; packed Unown form/shiny + nature bits 3-4
	ld a, [hli]
	ld b, a
	ld a, [hl]
	ld c, a ; DVs
	push bc
	ld hl, wBT_OTTempMon1 + 1 + 1 + NUM_MOVES
	xor a
	ld bc, PARTYMON_STRUCT_LENGTH - (1 + 1 + NUM_MOVES)
	call ByteFill
	pop bc
	ld a, b
	ld [wBT_OTTempMon1DVs], a
	ld a, c
	ld [wBT_OTTempMon1DVs + 1], a
	pop af ; packed Unown form/shiny + nature bits 3-4
	ld b, a
	and UNOWN_FORM_MASK | SHINY_MASK
	ld [wBT_OTTempMon1UnownForm], a
	ld a, b
	and %01100000
	rra ; nature bits 3-4 -> MON_AWAY bits 4-5
	ld b, a
	pop af ; packed Hidden Power type + nature bits 0-2
	ld c, a
	and %00011111
	ld [wBT_OTTempMon1HiddenPowerType], a
	ld a, c
	and %11100000
	swap a ; nature bits 0-2 -> MON_AWAY bits 1-3
	or b
	ld [wBT_OTTempMon1Away], a

	ld a, CUSTOM_TEAM_LEVEL
	ld [wBT_OTTempMon1Level], a

	ldh a, [rSVBK]
	push af
	ld a, BANK(wCurPartyLevel)
	ldh [rSVBK], a

	ld a, [wBT_OTTempMon1]
	ld [wCurSpecies], a
	ld [wCurPartySpecies], a
	call GetBaseData

	ld a, [wBT_OTTempMon1Level]
	ld [wCurPartyLevel], a
	ld d, a
	callfar CalcExpAtLevel
	ldh a, [hMultiplicand]
	ld [wBT_OTTempMon1Exp], a
	ldh a, [hMultiplicand + 1]
	ld [wBT_OTTempMon1Exp + 1], a
	ldh a, [hMultiplicand + 2]
	ld [wBT_OTTempMon1Exp + 2], a

	ld a, [wBT_OTTempMon1Level]
	call CustomTeams_LevelToEV
	ld hl, wBT_OTTempMon1EVs
	ld c, NUM_STATS
.ev_loop
	ld [hli], a
	dec c
	jr nz, .ev_loop

	ld hl, wBT_OTTempMon1Moves
	ld de, wBT_OTTempMon1PP
	predef FillPP
	ld a, 100
	ld [wBT_OTTempMon1Happiness], a

	ld de, wBT_OTTempMon1MaxHP
	ld hl, wBT_OTTempMon1EVs - 1
	ld b, TRUE
	predef CalcMonStats

	ld hl, wBT_OTTempMon1MaxHP
	ld de, wBT_OTTempMon1HP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	ld a, [wNamedObjectIndex]
	push af
	ld a, [wBT_OTTempMon1]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld h, d
	ld l, e
	ld de, wBT_OTTempMon1Name
	ld bc, MON_NAME_LENGTH
	call CopyBytes
	pop af
	ld [wNamedObjectIndex], a

	pop af
	ldh [rSVBK], a
	ret

CustomTeams_LevelToEV:
; a = level. Returns a = the EV of every stat: 5 * level + 2, at most 252.
	ld b, a
	add a
	jr c, .max
	add a
	jr c, .max
	add b
	jr c, .max
	add 2
	jr c, .max
	cp 252 + 1
	ret c
.max
	ld a, 252
	ret

CustomTeams_BackupParty:
	ld c, FALSE
	jr CustomTeams_CopyPartyBackup

CustomTeams_RestoreParty:
	ld c, TRUE
	; fallthrough

CustomTeams_CopyPartyBackup:
; Move each party member's held item and happiness to the backup buffer
; (c = FALSE) or back from it (c = TRUE).
	ld a, [wPartyCount]
	and a
	ret z
	ld b, a
	ld hl, wPartyMon1Item
	ld de, wCustomTeamPartyBackup
.loop
	call .Move
	ld a, l
	add MON_HAPPINESS - MON_ITEM
	ld l, a
	jr nc, .no_carry_1
	inc h
.no_carry_1
	call .Move
	ld a, l
	add PARTYMON_STRUCT_LENGTH - (MON_HAPPINESS - MON_ITEM)
	ld l, a
	jr nc, .no_carry_2
	inc h
.no_carry_2
	dec b
	jr nz, .loop
	ret

.Move:
	ld a, c
	and a
	jr nz, .restore
	ld a, [hl]
	ld [de], a
	inc de
	ret
.restore
	ld a, [de]
	ld [hl], a
	inc de
	ret

CustomTeams_WhichTeamText:
	text "Which team?"
	done

CustomTeams_BattleText:
	text "Battle this team?"
	done

CustomTeams_NoMonsText:
	text "You need a #mon"
	line "that isn't an Egg"
	cont "to register."
	prompt

CustomTeams_OverwriteText:
	text "Overwrite this"
	line "team with your"
	cont "party?"
	done

CustomTeams_RegisteredText:
	text "Registered your"
	line "party as a team!"
	prompt

CustomTeams_NameNowText:
	text "Give this team a"
	line "name now?"
	done

CustomTeams_WhatNameText:
	text "What should this"
	line "team be called?"
	prompt

CustomTeams_DeleteText:
	text "Delete this team?"
	done

CustomTeams_DeletedText:
	text "The team was"
	line "deleted."
	prompt
