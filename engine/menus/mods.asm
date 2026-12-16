; Mods (constants/mod_constants.asm): perks the player owns for good and equips in a
; few slots. The start menu's Mods entry opens the slots screen (ModsMenu); A on a slot
; opens the mod list (ModsList, laid out like the Pack) to equip a mod there or remove it.
; Overworld and battle code checks an equipped mod with CheckMod.

; the slots screen
DEF MODS_SLOT_TOP      EQU 2 ; the first slot's icon row
DEF MODS_SLOT_ROWS     EQU 3 ; rows per slot
DEF MODS_ICON_X        EQU 2
DEF MODS_NAME_X        EQU 6
DEF MODS_ICON_TILE     EQU $40 ; vTiles2: 3x3 tiles per slot
DEF PAL_MODS_SLOT1     EQU 1 ; BG palettes 1-3: the slots' icons

; the mod list's "Mods" label, where the Pack shows the pocket names
DEF MODS_LABEL_TILE    EQU $73 ; 5 tiles, the Pack's "REG" icon tiles and after
DEF MODS_LABEL_WIDTH   EQU 5
DEF PAL_MODS_LABEL     EQU 2 ; the Pack's first pocket name ribbon

; the mod list's slot pips (top bar): one per unlocked slot
DEF MODS_PIPS_X        EQU 16
DEF MODS_PIP_EQUIPPED  EQU MODS_LABEL_TILE + MODS_LABEL_WIDTH ; $78
DEF MODS_PIP_EMPTY     EQU MODS_PIP_EQUIPPED + 1
DEF MODS_BAR_TILE      EQU MODS_PIP_EMPTY + 1 ; the top bar's plain black
DEF MODS_EXTRA_TILES   EQU 3 ; the pips and the bar, after the label
	assert MODS_BAR_TILE < $7f ; " "

ModsMenu::
; The slots screen: up/down choose a slot, A opens the mod list for it, B or START leaves.
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE
	xor a
	ld [wModsSlotCursor], a
.redraw
	call Mods_DrawSlotsScreen
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	ld b, a
	and START | B_BUTTON
	jr nz, .exit
	bit A_BUTTON_F, b
	jr nz, .open
	ld hl, wModsSlotCursor
	bit D_UP_F, b
	jr nz, .up
	bit D_DOWN_F, b
	jr nz, .down
	call DelayFrame
	jr .loop

.up
	ld a, [hl]
	and a
	jr z, .loop
	dec [hl]
	jr .moved

.down
	ld a, [hl]
	cp MAX_MOD_SLOTS - 1
	jr z, .loop
	inc [hl]
.moved
	call Mods_DrawSlotCursor
	call Mods_SlotDescription
	call WaitBGMap
	jr .loop

.open
	ld a, [wModsSlotCursor]
	ld [wModsTargetSlot], a
	call PlayClickSFX
	call ModsList
	jr .redraw

.exit
	call ClearBGPalettes
	pop af
	ldh [hInMenu], a
	ret

Mods_DrawSlotsScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	hlcoord 0, 0
	lb bc, 10, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 2, 1
	ld de, .TitleString
	call PlaceString
	xor a
.slot
	push af
	call Mods_DrawSlot
	pop af
	inc a
	cp MAX_MOD_SLOTS
	jr nz, .slot
	call Mods_DrawSlotCursor
	call Mods_SlotDescription
	call Mods_SlotAttrs
	call EnableLCD
	call WaitBGMap
	jmp SetDefaultBGPAndOBP

.TitleString: db "Equipped Mods@"

Mods_SlotRow:
; hl = the tilemap at column c of slot a's top row
	push bc
	ld b, a
	add a
	add b
	assert MODS_SLOT_ROWS == 3
	add MODS_SLOT_TOP
	ld hl, wTilemap
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop bc
	ld b, 0
	add hl, bc
	ret

Mods_DrawSlot:
; slot a: its icon (an equipped mod), and its name or "Empty"
	ld [wModsTargetSlot], a
	call GetSlotMod
	ld de, .EmptyString
	jr c, .name
	push af
	; the icon's tiles and colours
	ld a, [wModsTargetSlot]
	ld b, a
	add a
	add a
	add a
	add b ; * 9 tiles
	add MODS_ICON_TILE
	ld d, a
	ld a, [wModsTargetSlot]
	add PAL_MODS_SLOT1 | MOD_ICON_NO_CORNERS ; no frame around it
	ld e, a
	pop af
	push af
	push de
	newfarcall LoadModIcon
	ld c, MODS_ICON_X
	ld a, [wModsTargetSlot]
	call Mods_SlotRow
	pop de
	ld a, d ; the first tile
	ld de, SCREEN_WIDTH - 3
	ld b, 3
.icon_row
	ld c, 3
.icon_col
	ld [hli], a
	inc a
	dec c
	jr nz, .icon_col
	add hl, de
	dec b
	jr nz, .icon_row
	pop af
	ld hl, ModNames
	call GetNthString
	ld d, h
	ld e, l
.name
	push de
	ld c, MODS_NAME_X
	ld a, [wModsTargetSlot]
	call Mods_SlotRow
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop de
	jmp PlaceString

.EmptyString: db "Empty@"

Mods_DrawSlotCursor:
	xor a
.slot
	push af
	ld c, 1
	call Mods_SlotRow
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop af
	ld b, a
	ld a, [wModsSlotCursor]
	cp b
	ld [hl], " "
	jr nz, .next
	ld [hl], "▶"
.next
	ld a, b
	inc a
	cp MAX_MOD_SLOTS
	jr nz, .slot
	ret

Mods_SlotDescription:
; the description box: the slot's mod, or how to fill it
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wModsSlotCursor]
	call GetSlotMod
	ld de, .EmptyText
	jr c, .print
	ld hl, ModDescriptions
	call GetNthString
	ld d, h
	ld e, l
.print
	hlcoord 1, 14
	jmp PlaceString

.EmptyText:
	db   "A: equip a mod"
	next "in this slot.@"

Mods_SlotAttrs:
; each slot's icon in its own BG palette (Mods_DrawSlot loaded the colours)
	xor a
.attr
	push af
	ld c, MODS_ICON_X
	call Mods_SlotRow
	ld de, wAttrmap - wTilemap
	add hl, de
	pop af
	push af
	add PAL_MODS_SLOT1
	lb bc, 3, 3
	call FillBoxWithByte
	pop af
	inc a
	cp MAX_MOD_SLOTS
	jr nz, .attr
	farjp ApplyAttrmap

; ---------------------------------------------------------------- the mod list

ModsList:
; The owned mods, laid out like the Pack: A on one opens Equip (into wModsTargetSlot)
; or Remove, and Cancel; B leaves.
	ld a, [wCurPocket]
	push af
	ld a, KEY_ITEM_POCKET ; the bag picture
	ld [wCurPocket], a
	call Mods_BuildList
	call ModsList_InitGFX
	ld a, 1
	ld [wMenuCursorPosition], a
	xor a
	ld [wMenuScrollPosition], a
.menu
	ld hl, ModsListMenuHeader
	call CopyMenuHeader
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .done
	ld a, [wMenuCursorY]
	ld [wMenuCursorPosition], a
	ld a, [wMenuSelection]
	cp -1
	jr z, .done
	ld c, a
	call GetSlotModTarget
	cp c
	ld hl, .RemoveMenuHeader
	jr z, .submenu
	ld hl, .EquipMenuHeader
.submenu
	push bc
	call LoadMenuHeader
	call VerticalMenu
	call ExitMenu
	pop bc
	jr c, .menu
	ld a, [wMenuCursorY]
	dec a
	jr nz, .menu ; Cancel
	call GetSlotModTarget
	cp c
	jr z, .remove
	ld a, c
	call EquipMod
	ld de, SFX_FULL_HEAL
	call PlaySFX
	jr .done

.remove
	ld a, [wModsTargetSlot]
	ld c, 0
	call SetSlotMod
	ld de, SFX_READ_TEXT_2
	call PlaySFX
.done
	call WaitSFX
	pop af
	ld [wCurPocket], a
	ret

.EquipMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 11, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .EquipMenuData
	db 1 ; default option

.EquipMenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Equip@"
	db "Cancel@"

.RemoveMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 11, 7, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .RemoveMenuData
	db 1 ; default option

.RemoveMenuData:
	db STATICMENU_CURSOR | STATICMENU_NO_TOP_SPACING ; flags
	db 2 ; items
	db "Remove@"
	db "Cancel@"

ModsListMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 7, 1, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_WRAP | STATICMENU_CURSOR ; flags
	db 5, 8 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dbw 0, wModsListCount
	dba ModsList_PlaceName
	dba ModsList_PlaceSlot
	dba ModsList_UpdateDescription

ModsList_InitGFX:
; the Pack's screen, with the Mods label in the top bar
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld hl, PackMenuGFX
	ld de, vTiles2
	ld bc, $60 tiles
	ld a, BANK(PackMenuGFX)
	call FarCopyBytes
	ld de, ModsLabelGFX
	ld hl, vTiles2 tile MODS_LABEL_TILE
	lb bc, BANK(ModsLabelGFX), MODS_LABEL_WIDTH + MODS_EXTRA_TILES
	call Get2bpp
	farcall LoadItemIconPanelGFX
	hlcoord 0, 1
	ld bc, 11 * SCREEN_WIDTH
	ld a, $24
	call ByteFill
	hlcoord 5, 1
	lb bc, 11, 15
	call ClearBox
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, MODS_BAR_TILE
	call ByteFill
	hlcoord 0, 0
	ld a, MODS_LABEL_TILE
	ld c, MODS_LABEL_WIDTH
.label
	ld [hli], a
	inc a
	dec c
	jr nz, .label
	call ModsList_DrawPips
	farcall PlacePackGFX
	hlcoord 0, SCREEN_HEIGHT - 4 - 2
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call EnableLCD
	farcall DrawPackGFX
	farcall Pack_InitColors
	; the top bar in the label's colours
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, PAL_MODS_LABEL
	call ByteFill
	farjp ApplyAttrmap

ModsList_DrawPips:
; one pip per slot: the equipped pip if a mod is in it, a dot if not
	ld c, 0
	hlcoord MODS_PIPS_X, 0
.pip
	push hl
	ld a, c
	call GetSlotMod
	pop hl
	ld a, MODS_PIP_EQUIPPED
	jr nc, .got_pip
	ld a, MODS_PIP_EMPTY
.got_pip
	ld [hli], a
	inc c
	ld a, c
	cp MAX_MOD_SLOTS
	jr nz, .pip
	ret

ModsList_PlaceName:
	push de
	ld a, [wMenuSelection]
	ld hl, ModNames
	call GetNthString
	ld d, h
	ld e, l
	pop hl
	jmp PlaceString

ModsList_PlaceSlot:
; "Slot N" under an equipped mod's name (de = the name's position + the menu's 8 columns)
	ld a, [wMenuSelection]
	call GetModSlot
	ret c
	ld hl, SCREEN_WIDTH - 3
	add hl, de
	push af
	push hl
	ld de, .SlotString
	call PlaceString
	pop hl
	ld bc, .SlotStringEnd - .SlotString - 1
	add hl, bc
	pop af
	add "1"
	ld [hl], a
	ret

.SlotString: db "Slot @"
.SlotStringEnd:

ModsList_UpdateDescription:
	hlcoord 0, 12
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .icon
	ld hl, ModDescriptions
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 1, 14
	call PlaceString
	ld a, [wMenuSelection]
.icon
	farjp ShowModsListIcon

Mods_BuildList:
; wModsListCount and wModsList: the owned mods in MOD_* order, -1 after them
	ld hl, wModsList
	ld c, 0
.loop
	ld a, c
	push hl
	call CheckModOwned
	pop hl
	jr z, .next
	ld [hl], c
	inc hl
.next
	inc c
	ld a, c
	cp NUM_MODS
	jr nz, .loop
	ld [hl], -1
	ld a, l
	sub LOW(wModsList)
	ld [wModsListCount], a
	ret

; ---------------------------------------------------------------- slots

GetSlotModTarget:
; a = the mod in slot [wModsTargetSlot], or -1. Preserves bc.
	ld a, [wModsTargetSlot]
	; fallthrough
GetSlotMod:
; a = the mod in slot a; carry (and a = -1) if the slot is empty. Preserves bc, de.
	ld hl, wModSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	sub 1
	ret

SetSlotMod:
; slot a holds wModSlots value c (MOD_* + 1, or 0)
	ld hl, wModSlots
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], c
	ret

GetModSlot:
; a = the slot mod a is equipped in; carry if it isn't. Preserves de.
	inc a
	ld b, a
	ld c, 0
	ld hl, wModSlots
.loop
	ld a, [hli]
	cp b
	ld a, c
	ret z ; nc
	inc c
	ld a, c
	cp MAX_MOD_SLOTS
	jr nz, .loop
	scf
	ret

EquipMod:
; Equip mod a in slot [wModsTargetSlot]: taken out of any other slot, and the mod it
; conflicts with (ModConflicts) unequipped
	push af
	call .Unequip
	pop af
	push af
	ld hl, ModConflicts
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hl]
	cp -1
	call nz, .Unequip
	pop af
	inc a
	ld c, a
	ld a, [wModsTargetSlot]
	jr SetSlotMod

.Unequip:
	call GetModSlot
	ret c
	ld c, 0
	jr SetSlotMod

CheckMod::
; nz if mod a (MOD_*) is equipped. Preserves bc, de, hl.
	push hl
	push bc
	inc a
	ld c, a
	ld hl, wModSlots
	ld b, MAX_MOD_SLOTS
.loop
	ld a, [hli]
	cp c
	jr z, .found
	dec b
	jr nz, .loop
	xor a
	pop bc
	pop hl
	ret

.found
	or 1
	pop bc
	pop hl
	ret

; ---------------------------------------------------------------- effects

HealerCharmStep::
; Every HEALER_CHARM_STEPS steps with the Healer Charm mod: each party Pokemon that
; isn't fainted or an Egg heals 1/16 of its max HP (at least 1).
	ld a, [wStepCount]
	and HEALER_CHARM_STEPS - 1
	ret nz
	ld a, MOD_HEALER_CHARM
	call CheckMod
	ret z
	ld a, [wPartyCount]
	and a
	ret z
	ld hl, wPartyMon1HP
	ld de, wPartySpecies
.mon
	push af
	ld a, [de]
	inc de
	cp EGG
	jr z, .next
	push de
	push hl
	ld a, [hli]
	ld b, a
	ld c, [hl] ; bc = HP
	or c
	jr z, .done ; fainted
	inc hl
	ld a, [hli]
	ld d, a
	ld e, [hl] ; de = max HP
	push de
	ld h, d
	ld l, e
rept 4
	srl h
	rr l
endr
	ld a, h
	or l
	jr nz, .got_heal
	inc l
.got_heal
	add hl, bc
	pop de
	; at most max HP
	ld a, e
	sub l
	ld a, d
	sbc h
	jr nc, .not_over
	ld h, d
	ld l, e
.not_over
	ld b, h
	ld c, l
	pop hl
	push hl
	ld [hl], b
	inc hl
	ld [hl], c
.done
	pop hl
	pop de
.next
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop af
	dec a
	jr nz, .mon
	ret

; ---------------------------------------------------------------- owning

CheckModOwned::
; nz if the player has mod a. Preserves bc, de.
	push bc
	call Mods_OwnedBit
	ld a, [hl]
	and b
	pop bc
	ret

Mods_OwnedBit:
; hl = mod a's byte in wModsOwned, b = its bit. Preserves de.
	ld hl, wModsOwned
	ld c, a
	srl a
	srl a
	srl a
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, c
	and 7
	ld b, 1
	ret z
.shift
	sla b
	dec a
	jr nz, .shift
	ret

Mods_SetOwned:
; the player gets mod a
	call Mods_OwnedBit
	ld a, [hl]
	or b
	ld [hl], a
	ret

AnyModOwned::
; nz if the player has any mod
	ld hl, wModsOwned
	ld b, MOD_BYTES
	xor a
.loop
	or [hl]
	inc hl
	dec b
	jr nz, .loop
	and a
	ret

GiveMod::
; special: the player gets mod [wScriptVar]
	ld a, [wScriptVar]
	jr Mods_SetOwned

CheckModOwnedScript::
; special: wScriptVar = TRUE if the player has mod [wScriptVar]
	ld a, [wScriptVar]
	call CheckModOwned
	ld a, FALSE
	jr z, .done
	inc a
.done
	ld [wScriptVar], a
	ret

GiveAllMods::
; special (the debug bookshelf): the player gets every mod
	ld c, 0
.loop
	push bc
	ld a, c
	call Mods_SetOwned
	pop bc
	inc c
	ld a, c
	cp NUM_MODS
	jr nz, .loop
	ret

ModNames:
; MOD_* order
	list_start
	li "Healer Charm"
	li "Shiny Charm"
	assert_list_length NUM_MODS

ModDescriptions:
; MOD_* order; two lines of up to 18 characters
	db   "Heal party 1/16 HP"
	next "every 64 steps.@"
	db   "Doubles the odds"
	next "of shiny #mon.@"

ModConflicts:
; MOD_* order: the mod unequipped when this one is equipped (-1: none)
	db -1           ; MOD_HEALER_CHARM
	db -1           ; MOD_SHINY_CHARM
	assert @ - ModConflicts == NUM_MODS

ModsLabelGFX:
INCBIN "gfx/pack/mods_label.2bpp"
ModsPipsGFX: ; the pips and the bar, right after the label: loaded with it
INCBIN "gfx/pack/mods_pips.2bpp"
	assert ModsPipsGFX == ModsLabelGFX + MODS_LABEL_WIDTH tiles
