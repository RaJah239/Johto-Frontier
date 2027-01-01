; Mods (constants/mod_constants.asm): perks the player owns for good and equips in a
; few slots. The start menu's Mods entry opens the slots screen (ModsMenu); A on a slot
; opens the mod list (ModsList, laid out like the Pack) to equip a mod there or remove it.
; Overworld and battle code checks an equipped mod with CheckMod.

; the slots screen
DEF MODS_SLOT_TOP      EQU 1 ; the first slot's icon row
DEF MODS_SLOT_ROWS     EQU 3 ; rows per slot
DEF MODS_ICON_X        EQU 2
DEF MODS_NAME_X        EQU 6
DEF MODS_ICON_TILE     EQU $40 ; vTiles2: 3x3 tiles per slot
DEF PAL_MODS_SLOT1     EQU 1 ; BG palettes 1-4: the slots' icons
	assert MODS_ICON_TILE + MAX_MOD_SLOTS * 9 <= $79 ; before textbox frame
	assert PAL_MODS_SLOT1 + MAX_MOD_SLOTS <= PAL_BG_TEXT

; the mod list's "Mods" label, where the Pack shows the pocket names
DEF MODS_LABEL_TILE    EQU $73 ; 5 tiles, the Pack's registered arrow tiles and after
DEF MODS_LABEL_WIDTH   EQU 5
DEF PAL_MODS_LABEL     EQU 2 ; the Pack's first pocket name ribbon

; the mod list's slot pips (top bar): one per unlocked slot
DEF MODS_PIPS_X        EQU 15
	assert MODS_PIPS_X > MODS_LABEL_WIDTH && MODS_PIPS_X + MAX_MOD_SLOTS < SCREEN_WIDTH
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
	lb bc, 12, SCREEN_WIDTH - 2
	call Textbox
	hlcoord 2, 0
	ld de, .TitleString
	rst PlaceString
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

.TitleString: db " Equipped Mods @"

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
	rst AddNTimes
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
	farcall LoadModIcon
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
	jmp _PlaceString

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
	hlcoord 0, 13
	lb bc, 3, SCREEN_WIDTH - 2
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
	jmp _PlaceString

.EmptyText:
	db   "A: equip a mod"
	next "in this slot.@"

Mods_SlotAttrs:
; each equipped slot's icon in its own BG palette (Mods_DrawSlot loaded the colours)
	xor a
.attr
	push af
	call GetSlotMod
	jr c, .next
	pop af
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
.next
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
	call DexTracker_EndIfUnequipped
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
	rst ByteFill
	hlcoord 5, 1
	lb bc, 11, 15
	call ClearBox
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, MODS_BAR_TILE
	rst ByteFill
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
	rst ByteFill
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
	jmp _PlaceString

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
	rst PlaceString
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
	rst PlaceString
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

CheckFrenzyMusk::
; nz if MOD_FRENZY_MUSK is equipped. Preserves bc, de, hl.
	ld a, MOD_FRENZY_MUSK
	jr CheckMod

CheckNomadSigil::
; nz if MOD_NOMAD_SIGIL is equipped. Preserves bc, de, hl.
	ld a, MOD_NOMAD_SIGIL
	; fallthrough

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

AmbrosiaAfterBattle::
; After a battle on a route or in a town (CheckOutdoorMap), won, lost or fled, the
; Ambrosia mod fully heals the party. Not after link battles.
	ld a, [wLinkMode]
	and a
	ret nz
	ld a, MOD_AMBROSIA
	call CheckMod
	ret z
	call GetMapEnvironment
	call CheckOutdoorMap
	ret nz
	farjp HealParty

; ---------------------------------------------------------------- the Dex Tracker

	assert wDexTrackerChain == wDexTrackerSpecies + 2

StartMenu_ModsMenu::
; ModsMenu from the start menu. Return c = 6 (StartMenu's .ReturnRedraw, which
; redraws the overworld) if the Dex Tracker was equipped or unequipped, so its
; box shows or goes; else 0.
	ld a, MOD_DEX_TRACKER
	call CheckMod
	push af
	call ModsMenu
	ld a, MOD_DEX_TRACKER
	call CheckMod
	ld c, 0
	jr z, .now
	inc c
.now
	pop af
	ld a, 0 ; no-optimize a = 0 (flags used)
	jr z, .before
	inc a
.before
	cp c
	ld c, 0
	ret z
	ld c, 6
	ret

DexTracker_EndIfUnequipped:
; Unequipping the Dex Tracker ends its chain.
	ld a, MOD_DEX_TRACKER
	call CheckMod
	ret nz
	; fallthrough

DexTracker_EndChain::
; Catching a wild Pokemon ends the chain too.
	xor a
	ld [wDexTrackerSpecies], a
	ld [wDexTrackerSpecies + 1], a
	ld [wDexTrackerChain], a
	ret

DexTracker_GetSpecies:
; a = the chained species' ID, z if there is no chain. Preserves bc, de.
	ld hl, wDexTrackerSpecies
	ld a, [hli]
	ld h, [hl]
	ld l, a
	or h
	ret z
	call GetPokemonIDFromIndex
	and a
	ret

DexTrackerKO::
; A wild Pokemon was KO'd. Always record the species for Dex Lock, and with the
; Dex Tracker, a KO of the chained species adds to the chain (up to
; DEX_TRACKER_MAX_CHAIN), and any other species starts a new chain.
	ld a, [wTempEnemyMonSpecies]
	ld hl, wLastKOWildSpecies
	farcall StoreSpeciesIndex
	ld a, MOD_DEX_TRACKER
	call CheckMod
	ret z
	ld hl, wDexTrackerSpecies
	ld a, [wTempEnemyMonSpecies]
	farcall CompareSpeciesIndex
	ld a, [wTempEnemyMonSpecies]
	jr z, .same
	farcall StoreSpeciesIndex
	ld hl, wDexTrackerChain
	ld [hl], 1
	ret

.same
	ld hl, wDexTrackerChain
	ld a, [hl]
	cp DEX_TRACKER_MAX_CHAIN
	ret nc
	inc [hl]
	ret

; The start menu's Dex Tracker box, top-right (x=10..19, y=0..3, or y=4..7 in
; the Bug-Catching Contest): the chained species' mini, its KOs ("Max" for a
; full chain), and a bar that fills up to the full chain. The mini and the bar
; borrow font slots that the menu's font reload keeps (START_MENU_KEPT_TILE),
; and a BG palette no visible cell uses.
DEF DEX_TRACKER_BOX_X         EQU 10
DEF DEX_TRACKER_BOX_Y         EQU 0
DEF DEX_TRACKER_CONTEST_BOX_Y EQU 4
DEF DEX_TRACKER_ICON_TILE EQU "<star>" ; 4 tiles, to "′"
DEF DEX_TRACKER_BAR_TILE  EQU "<half>" ; DEX_TRACKER_BAR_WIDTH tiles
DEF DEX_TRACKER_BAR_WIDTH EQU 5 ; 4 px per 5 KOs
	assert DEX_TRACKER_BAR_WIDTH * TILE_WIDTH * 5 == DEX_TRACKER_MAX_CHAIN * 4
	assert DEX_TRACKER_ICON_TILE >= START_MENU_KEPT_TILE
	assert DEX_TRACKER_ICON_TILE + 4 <= START_MENU_KEPT_TILE + START_MENU_KEPT_TILES
	assert DEX_TRACKER_ICON_TILE >= START_MENU_VERSION_TILE + START_MENU_VERSION_WIDTH
	assert DEX_TRACKER_BAR_TILE >= START_MENU_KEPT_TILE
	assert DEX_TRACKER_BAR_TILE + DEX_TRACKER_BAR_WIDTH <= START_MENU_VERSION_TILE
	assert BANK(wStartMenuTrackerPalette) == BANK(wBGPals1)
	assert BANK(wStartMenuSavedTrackerPalette) == BANK(wBGPals1)
	assert PAL_BG_TEXT == 7 ; the last BG palette

DexTracker_OffsetContestY:
; Shift hl down by 4 rows (y=0..3 -> y=4..7) during the Bug-Catching Contest
; or the Safari Game. Preserves af, bc, de.
	push af
	ld a, [wStatusFlags2]
	and (1 << STATUSFLAGS2_BUG_CONTEST_TIMER_F) | (1 << STATUSFLAGS2_SAFARI_GAME_F)
	jr z, .done
	push bc
	ld bc, (DEX_TRACKER_CONTEST_BOX_Y - DEX_TRACKER_BOX_Y) * SCREEN_WIDTH
	add hl, bc
	pop bc
.done
	pop af
	ret

DexTracker_PrepareBox::
; Load the box's mini, its bar, and the colors of both (DexTracker_DrawBox
; draws it). A palette borrowed before is given back only once the new one is
; picked, and kept when it is the same, so the mini never shows in a frame of
; the map's colors.
	ld a, MOD_DEX_TRACKER
	call CheckMod
	jr z, .give_back
	call DexTracker_LoadBar
	call DexTracker_GetSpecies
	jr z, .give_back ; no chain yet: no mini, the bar in the text palette
	ld hl, vTiles1 tile (DEX_TRACKER_ICON_TILE - $80)
	farcall LoadDexTrackerMini
	; the box's cells to the text palette, for the search to skip them
	hlcoord DEX_TRACKER_BOX_X, DEX_TRACKER_BOX_Y
	call DexTracker_OffsetContestY
	lb bc, 2, 8
	call TextboxPalette
	call DexTracker_FindFreePalette
	jr c, .give_back ; none: the text palette
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [wStartMenuTrackerPalette]
	dec a
	cp c
	jr z, .same ; its colors saved already
	push bc
	call DexTracker_RestorePalette
	pop bc
	ld a, c
	inc a
	ld [wStartMenuTrackerPalette], a
	dec a
	push bc
	call DexTracker_PaletteAddress
	ld h, d
	ld l, e
	ld de, wStartMenuSavedTrackerPalette
	ld bc, 1 palettes
	rst CopyBytes
	pop bc
.same
	pop af
	ldh [rSVBK], a
	call DexTracker_GetSpecies
	farcall LoadDexTrackerPalette
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.give_back
	jr DexTracker_RestorePalette

DexTracker_ReloadBox::
; A submenu closed under the start menu and the map's palettes were just
; reloaded: borrow again (nothing to give back) and redraw the box before the
; fade-in shows it.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStartMenuTrackerPalette)
	ldh [rSVBK], a
	xor a
	ld [wStartMenuTrackerPalette], a
	pop af
	ldh [rSVBK], a
	call DexTracker_PrepareBox
	jmp DexTracker_DrawBox

DexTracker_RestorePalette::
; Give the BG palette the box borrowed its colors back.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld hl, wStartMenuTrackerPalette
	ld a, [hl]
	and a
	jr z, .done
	ld [hl], 0
	dec a
	call DexTracker_PaletteAddress
	push de
	ld hl, wStartMenuSavedTrackerPalette
	ld bc, 1 palettes
	rst CopyBytes
	pop hl
	ld de, wBGPals2 - wBGPals1
	add hl, de
	ld d, h
	ld e, l
	ld hl, wStartMenuSavedTrackerPalette
	ld bc, 1 palettes
	rst CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.done
	pop af
	ldh [rSVBK], a
	ret

DexTracker_PaletteAddress:
; de = BG palette a in wBGPals1
	add a
	add a
	add a
	add LOW(wBGPals1)
	ld e, a
	adc HIGH(wBGPals1)
	sub e
	ld d, a
	ret

DexTracker_FindFreePalette:
; c = a BG palette no visible cell uses, carry if none. Not the text palette,
; nor the water's: water animations update it even under a menu.
	ld c, 0
.candidate
	ld a, c
	cp PAL_BG_TEXT
	jr nc, .none
	cp PAL_BG_WATER
	jr z, .used
	ld hl, wAttrmap
	ld de, SCREEN_WIDTH * SCREEN_HEIGHT
.scan
	ld a, [hli]
	and PALETTE_MASK
	cp c
	jr z, .used
	dec de
	ld a, d
	or e
	jr nz, .scan
	ret ; nc

.used
	inc c
	jr .candidate

.none
	scf
	ret

DexTracker_LoadBar:
; The bar's tiles: an outline, filled 4 px per 5 KOs in color 1
	ld a, [wDexTrackerChain]
	add a
	add a
	ld b, -1
.divide
	inc b
	sub 5
	jr nc, .divide
	; b = the pixels to fill
	ldh a, [rSVBK]
	push af
	ld a, BANK(wScratchTilemap)
	ldh [rSVBK], a
	ld hl, wScratchTilemap
	ld c, 0 ; the tile
.tile
	; d = this tile's filled pixels, from the left
	ld a, b
	cp TILE_WIDTH
	jr c, .got_pixels
	ld a, TILE_WIDTH
.got_pixels
	ld e, a
	ld a, b
	sub e
	ld b, a
	ld d, 0
	inc e
	jr .next_pixel
.pixel
	scf
	rr d
.next_pixel
	dec e
	jr nz, .pixel
	; e = the outline's ends
	ld a, c
	and a
	jr nz, .not_first
	ld e, %10000000
.not_first
	cp DEX_TRACKER_BAR_WIDTH - 1
	jr nz, .not_last
	ld e, %00000001
.not_last
	; rows: blank, outline, 4 inside (the fill in color 1, the ends in black),
	; outline, blank
	xor a
	ld [hli], a
	ld [hli], a
	dec a
	ld [hli], a
	ld [hli], a
	ld a, d
	or e
	ld d, a
	push bc
	ld b, 4
.inside
	ld a, d
	ld [hli], a
	ld a, e
	ld [hli], a
	dec b
	jr nz, .inside
	pop bc
	ld a, $ff
	ld [hli], a
	ld [hli], a
	xor a
	ld [hli], a
	ld [hli], a
	inc c
	ld a, c
	cp DEX_TRACKER_BAR_WIDTH
	jr nz, .tile
	ld de, wScratchTilemap
	ld hl, vTiles1 tile (DEX_TRACKER_BAR_TILE - $80)
	lb bc, BANK(@), DEX_TRACKER_BAR_WIDTH
	call SafeHDMATransfer
	pop af
	ldh [rSVBK], a
	ret

DexTracker_DrawBox::
; The box (DexTracker_PrepareBox loaded its tiles and colors)
	ld a, MOD_DEX_TRACKER
	call CheckMod
	ret z
	hlcoord DEX_TRACKER_BOX_X, DEX_TRACKER_BOX_Y
	call DexTracker_OffsetContestY
	lb bc, 4, 10
	call ClearBox
	hlcoord DEX_TRACKER_BOX_X, DEX_TRACKER_BOX_Y
	call DexTracker_OffsetContestY
	lb bc, 2, 8
	call Textbox
	hlcoord DEX_TRACKER_BOX_X + 4, DEX_TRACKER_BOX_Y + 2
	call DexTracker_OffsetContestY
	ld a, DEX_TRACKER_BAR_TILE
	ld c, DEX_TRACKER_BAR_WIDTH
.bar
	ld [hli], a
	inc a
	dec c
	jr nz, .bar
	hlcoord DEX_TRACKER_BOX_X + 4, DEX_TRACKER_BOX_Y + 1
	call DexTracker_OffsetContestY
	ld a, [wDexTrackerChain]
	cp DEX_TRACKER_MAX_CHAIN
	jr c, .count
	ld de, .MaxString
	rst PlaceString
	jr .mini

.count
	ld [hl], "×"
	inc hl
	ld de, wDexTrackerChain
	lb bc, PRINTNUM_LEFTALIGN | 1, 2
	call PrintNum
.mini
	ld hl, wDexTrackerSpecies
	ld a, [hli]
	or [hl]
	ret z
	hlcoord DEX_TRACKER_BOX_X + 1, DEX_TRACKER_BOX_Y + 1
	call DexTracker_OffsetContestY
	ld a, DEX_TRACKER_ICON_TILE
	ld [hli], a
	inc a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	; the mini's and the bar's colors
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStartMenuTrackerPalette)
	ldh [rSVBK], a
	ld a, [wStartMenuTrackerPalette]
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z ; the text palette
	dec a
	hlcoord DEX_TRACKER_BOX_X + 1, DEX_TRACKER_BOX_Y + 1, wAttrmap
	call DexTracker_OffsetContestY
	ld [hli], a
	ld [hl], a
	ld bc, SCREEN_WIDTH - 1
	add hl, bc
	ld [hli], a
	ld [hl], a
	hlcoord DEX_TRACKER_BOX_X + 4, DEX_TRACKER_BOX_Y + 2, wAttrmap
	call DexTracker_OffsetContestY
	ld bc, DEX_TRACKER_BAR_WIDTH
	jmp _ByteFill

.MaxString: db "Max@"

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
	ld a, FALSE ; no-optimize a = 0 (flags used)
	jr z, .done
	inc a
.done
	ld [wScriptVar], a
	ret

GiveAllMods::
; special (the Debug menu's Unlock Flags > Mods): the player gets every mod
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
	li "Dex Tracker"
	li "Ambrosia"
	li "Nomad Sigil"
	li "Smoke Ball"
	li "Power Belt"
	li "Angler Pro"
	li "Pickup Loot"
	li "Dex Lock"
	li "Tree Shaker"
	li "Rock Breaker"
	li "Amulet Coin"
	li "Frenzy Musk"
	assert_list_length NUM_MODS

ModDescriptions:
; MOD_* order; two lines of up to 18 characters
	db   "Heal party 1/16 HP"
	next "every 64 steps.@"
	db   "Doubles the odds"
	next "of shiny #mon.@"
	db   "KO one species in"
	next "a row: more shiny.@"
	db   "Outdoors: Party"
	next "heals post-battle.@"
	db   "No wild/trainers;"
	next "keep ¥ on loss.@"
	db   "Flee any non-shiny"
	next "wild encounter.@"
	db   "Doubles Effort"
	next "Values in battle.@"
	db   "Every fishing rod"
	next "always gets bites.@"
	db   "10<%> chance to find"
	next "loot on wild KO.@"
	db   "Auto-KO last wild"
	next "KO; run the rest.@"
	db   "Headbutted trees"
	next "all hold #mon.@"
	db   "Smashed rocks"
	next "all hold #mon.@"
	db   "Doubles the money"
	next "won in battle.@"
	db   "Wild #mon chase"
	next "you, spawn faster.@"

ModConflicts:
; MOD_* order: the mod unequipped when this one is equipped (-1: none)
	db -1           ; MOD_HEALER_CHARM
	db -1           ; MOD_SHINY_CHARM
	db -1           ; MOD_DEX_TRACKER
	db -1           ; MOD_AMBROSIA
	db MOD_FRENZY_MUSK ; MOD_NOMAD_SIGIL
	db -1           ; MOD_SMOKE_BALL
	db -1           ; MOD_POWER_BELT
	db -1           ; MOD_ANGLER_PRO
	db -1           ; MOD_PICKUP_LOOT
	db -1           ; MOD_DEX_LOCK
	db -1           ; MOD_TREE_SHAKER
	db -1           ; MOD_ROCK_BREAKER
	db -1           ; MOD_AMULET_COIN
	db MOD_NOMAD_SIGIL ; MOD_FRENZY_MUSK
	assert @ - ModConflicts == NUM_MODS

ModsLabelGFX:
INCBIN "gfx/pack/mods_label.2bpp"
ModsPipsGFX: ; the pips and the bar, right after the label: loaded with it
INCBIN "gfx/pack/mods_pips.2bpp"
	assert ModsPipsGFX == ModsLabelGFX + MODS_LABEL_WIDTH tiles
