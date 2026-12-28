DEF START_MENU_COL1_CURSOR_X   EQU 1
DEF START_MENU_COL2_CURSOR_X   EQU 10
DEF START_MENU_COL1_TEXT_X     EQU START_MENU_COL1_CURSOR_X + 1
DEF START_MENU_COL2_TEXT_X     EQU START_MENU_COL2_CURSOR_X + 1
DEF START_MENU_LEFT_ARROW_TILE EQU $c5 ; unused kept font slot for "◀"
	assert START_MENU_LEFT_ARROW_TILE >= START_MENU_KEPT_TILE
	assert START_MENU_LEFT_ARROW_TILE < START_MENU_VERSION_TILE

; StartMenu.Items indexes
	const_def
	const STARTMENUITEM_POKEDEX  ; 0
	const STARTMENUITEM_POKEMON  ; 1
	const STARTMENUITEM_PACK     ; 2
	const STARTMENUITEM_STATUS   ; 3
	const STARTMENUITEM_SAVE     ; 4
	const STARTMENUITEM_OPTION   ; 5
	const STARTMENUITEM_EXIT     ; 6
	const STARTMENUITEM_POKEGEAR ; 7
	const STARTMENUITEM_QUIT     ; 8
	const STARTMENUITEM_WARP     ; 9
	const STARTMENUITEM_GIVEUP   ; 10
	const STARTMENUITEM_MODS     ; 11
	const STARTMENUITEM_QUESTS   ; 12
	const STARTMENUITEM_MERITS   ; 13
if DEF(_DEBUG)
	const STARTMENUITEM_DEBUG    ; 14
endc

if DEF(_DEBUG)
StartMenu_Reopen::
; Reopen the start menu from a script (the Debug menu) without flashing the
; overworld, re-anchoring BGMap, or replaying SFX_MENU.
	xor a
	ldh [hBGMapMode], a
	call ClearWindowData
	call LoadOverworldTilemapAndAttrmapPals
	ld hl, StartMenu.MenuHeader
	call LoadMenuHeader
	call StartMenu.SetUpMenuItemsAtCursor
	call StartMenu.DrawBugContestStatusBox
	call StartMenu.DrawBugContestStatus
	jr StartMenu.Select
endc

StartMenu::
	newfarcall PrepareWeatherForFullScreen
	call ClearWindowData

	ld de, SFX_MENU
	call PlaySFX

	farcall ReanchorBGMap_NoOAMUpdate

	ld hl, .MenuHeader
	call LoadMenuHeader
	call .SetUpMenuItemsAtCursor
	call .DrawDayTimeBox

	; Load the icons and draw the time now
	call .PrepareIcons
	call .PrintDayTime

	call .DrawDrawer
	call .DrawBugContestStatusBox
	call SafeUpdateSprites
	call HDMATransferTilemapAndAttrmap_Menu
	farcall LoadFonts_NoOAMUpdate_KeepVersion
	call .DrawBugContestStatus
	call UpdateTimePals
	jr .Select

.Reopen:
	call UpdateSprites
	call UpdateTimePals
	call .SetUpMenuItemsAtCursor

.Select:
	call .GetInput
	jr c, .Exit
	call .DrawDayTimeBox
	call .PrintDayTime
	ld a, [wMenuCursorPosition]
	ld [wBattleMenuCursorPosition], a
	call PlayClickSFX
	call .PlaceHollowCursor
	call .OpenMenu

; Menu items have different return functions.
; For example, saving exits the menu.
	ld hl, .MenuReturns
	ld e, a
	ld d, 0
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.MenuReturns:
	dw .Reopen
	dw .Exit
	dw .ExitMenuCallFuncCloseText
	dw .ExitMenuRunScriptCloseText
	dw .ExitMenuRunScript
	dw .ReturnEnd
	dw .ReturnRedraw
	dw .RunScript

.Exit:
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call LoadFontsExtra
	pop af
	ldh [hOAMUpdate], a
.ReturnEnd:
	call .ExitMenuRestore
.ReturnEnd2:
	call CloseText
	jmp UpdateTimePals

.ExitMenuRunScript:
	call .ExitMenuRestore
.RunScript:
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.ExitMenuRunScriptCloseText:
	call .ExitMenuRestore
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	jr .ReturnEnd2

.ExitMenuCallFuncCloseText:
	call .ExitMenuRestore
	ld hl, wQueuedScriptAddr
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wQueuedScriptBank]
	rst FarCall
	jr .ReturnEnd2

.GetInput:
; Return carry on exit, and no-carry on selection.
	xor a
	ldh [hBGMapMode], a
	call .DrawDayTimeBox
	call .PrepareIcons
	call .PrintDayTime
	call .DrawDrawer
	call .CommitTilemap
.loop
	call DelayFrame
	call UpdateTime
	call .PrintTimeOnly
	ld a, 1
	ldh [hBGMapMode], a
	call JoyTextDelay
	call GetMenuJoypad
	ld b, a
	and B_BUTTON | START
	jr nz, .b
	bit A_BUTTON_F, b
	jr nz, .a
	bit SELECT_F, b
	jr nz, .Carry
	ld a, b
	and D_PAD
	jr z, .loop
	ld a, [wMenuCursorPosition]
	dec a
	call .MoveGridIndex
	jr c, .loop
	push af
	call .ClearCursor
	pop af
	inc a
	ld [wMenuCursorPosition], a
	call .SyncCursorVars
	call .PlaceSolidCursor
	call ApplyTilemap
	jr .loop

.a
	call PlayClickSFX
	and a
	ret
.b
	scf
	ret

.MoveGridIndex:
; a = 0-based grid index, b = D_PAD bits.
; Returns a = new 0-based grid index; carry if unchanged.
	ld c, a
	ld a, [wMenuItemsList]
	ld d, a ; N
	bit D_UP_F, b
	jr nz, .move_up
	bit D_DOWN_F, b
	jr nz, .move_down
	ld a, b
	and D_LEFT | D_RIGHT
	jr z, .move_unchanged
	; Left/Right: toggle column; stay put if lone bottom-left (new >= N)
	ld a, c
	xor 1
	cp d
	jr nc, .move_unchanged
	jr .check_moved

.move_down
	ld a, c
	add 2
	cp d
	jr c, .check_moved
	ld a, c
	and 1
	jr .check_moved

.move_up
	ld a, c
	sub 2
	jr nc, .check_moved
	; wrap to bottom-most filled cell in same column
	ld a, d
	dec a
	ld e, a
	xor c
	and 1
	ld a, e
	jr z, .check_moved
	dec a
.check_moved
	cp c
	jr z, .move_unchanged
	and a
	ret

.move_unchanged
	ld a, c
	scf
	ret

.Carry:
; Select picked up the entry under the cursor: 4-way D-pad moves it with grid
; wrap-around, A or Select saves, B cancels and restores.
	ld a, [wMenuSelection]
	cp -1
	jmp z, .GetInput
	ld [wStartMenuCarried], a
	call PlayClickSFX
.carry_redraw
	call .DrawCarrying
.carry_loop
	call DelayFrame
	call JoyTextDelay
	call GetMenuJoypad
	ld b, a
	and A_BUTTON | SELECT
	jr nz, .drop
	bit B_BUTTON_F, b
	jr nz, .cancel
	ld a, b
	and D_PAD
	jr z, .carry_loop
	call .MoveCarried
	jr c, .carry_loop
	jr .carry_redraw

.drop
	call StartMenu_SaveOrder
	call PlayClickSFX
	jmp .GetInput

.cancel
	call StartMenu_LoadOrder
	call .BuildMenuItems
	ld hl, wMenuItemsList + 1
	ld a, [wStartMenuCarried]
	ld b, a
	ld c, 1
.find_restored
	ld a, [hli]
	cp b
	jr z, .got_restored
	inc c
	jr .find_restored
.got_restored
	ld a, c
	ld [wMenuCursorPosition], a
	call .SyncCursorVars
	jmp .GetInput

.FindNthUnlockedSlot:
; a = 0-based unlocked index (0..N-1).
; Returns hl = pointer into wStartMenuOrder for that unlocked slot.
	ld c, a
	ld hl, wStartMenuOrder
.find_nth_loop
	ld a, [hl]
	push hl
	push bc
	call .GetSlotEntry
	pop bc
	pop hl
	cp -1
	jr z, .find_nth_next
	ld a, c
	and a
	ret z
	dec c
.find_nth_next
	inc hl
	jr .find_nth_loop

.MoveCarried:
; Swap the carried entry's slot with the unlocked slot in direction b (D_PAD).
; Carry if unchanged.
	ld a, [wMenuCursorPosition]
	dec a
	push af
	call .MoveGridIndex
	jr c, .carry_unchanged
	ld e, a
	pop af
	push de
	call .FindNthUnlockedSlot
	pop de
	push hl
	push de
	ld a, e
	call .FindNthUnlockedSlot
	pop de
	pop bc
	ld a, [bc]
	ld d, [hl]
	ld [hl], a
	ld a, d
	ld [bc], a
	ld a, e
	inc a
	ld [wMenuCursorPosition], a
	call .BuildMenuItems
	call .SyncCursorVars
	and a
	ret

.carry_unchanged
	pop af
	scf
	ret

.DrawCarrying:
; The drawer with a hollow cursor on the carried entry, and the 4-way move
; hint in the Day/Time box.
	xor a
	ldh [hBGMapMode], a
	call .DrawDayTimeBox
	call .DrawDrawerHollow
	hlcoord 1, 1
	call .OffsetContestY
	ld de, .CarryingDesc
	call PlaceString
	hlcoord 1, 2
	call .OffsetContestY
	ld de, .CarryingOK
	call PlaceString
	jmp .CommitTilemap

.CarryingDesc: db "▲▼", START_MENU_LEFT_ARROW_TILE, "▶Move@"
.CarryingOK:   db "A: OK@"

.ReturnRedraw:
; The palettes stay borrowed: the reload overwrites them anyway, and
; FinishExitMenu then puts back the version label and the Dex Tracker's box
; before the fade-in (StartMenu_ReloadBorrowed).
	farcall ClearSavedObjPals
	farcall DisableDynPalUpdates
	call ClearBGPalettes
	call Call_ExitMenu
	call ReloadTilesetAndPalettes
	call .DrawDayTimeBox
	call .DrawDrawer
	call .DrawBugContestStatus
	call UpdateSprites
	call FinishExitMenu
	jmp .Reopen

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw NULL
	db 1 ; default selection

.Items:
; entries correspond to STARTMENUITEM_* constants
	dw StartMenu_Pokedex,  .PokedexString
	dw StartMenu_Pokemon,  .PartyString
	dw StartMenu_Pack,     .PackString
	dw StartMenu_Status,   .StatusString
	dw StartMenu_Save,     .SaveString
	dw StartMenu_Option,   .OptionString
	dw StartMenu_Exit,     .ExitString
	dw StartMenu_Pokegear, .PokegearString
	dw StartMenu_Quit,     .QuitString
	dw StartMenu_Warp,     .WarpString
	dw StartMenu_GiveUp,   .GiveUpString
	dw StartMenu_Mods,     .ModsString
	dw StartMenu_Quests,   .QuestsString
	dw StartMenu_Merits,   .MeritsString
if DEF(_DEBUG)
	dw StartMenu_Debug,    .DebugString
endc

.PokedexString:  db "#dex@"
.PartyString:    db "#mon@"
.PackString:     db "Bag@"
.StatusString:   db "<PLAYER>@"
.SaveString:     db "Save@"
.OptionString:   db "Options@"
.ExitString:     db "Exit@"
.PokegearString: db "<POKE>Gear@"
.QuitString:     db "Quit@"
.WarpString:     db "Warp@"
.GiveUpString:   db "Give Up@"
.ModsString:     db "Mods@"
.QuestsString:   db "Quests@"
.MeritsString:   db "Merits@"
if DEF(_DEBUG)
.DebugString:    db "Debug@"
endc

.OpenMenu:
	ld a, [wMenuSelection]
	call .GetMenuItemEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.GetMenuItemEntry:
	ld e, a
	ld d, 0
	ld hl, .Items
rept 4 ; two pointers per menu item
	add hl, de
endr
	ret

.SetUpMenuItemsAtCursor:
; Restore the 1-based flat cursor position from wBattleMenuCursorPosition,
; clamped to the number of unlocked entries.
	call .SetUpMenuItems
	ld a, [wBattleMenuCursorPosition]
	and a
	jr nz, .nonzero
	inc a
.nonzero
	ld b, a
	ld a, [wMenuItemsList]
	cp b
	jr nc, .position_ok
	ld b, a
.position_ok
	ld a, b
	ld [wMenuCursorPosition], a
	; fallthrough

.SyncCursorVars:
; Sync wMenuCursorX (1..2), wMenuCursorY (1..rows), and wMenuSelection
; from 1-based wMenuCursorPosition.
	ld a, [wMenuCursorPosition]
	ld e, a
	ld d, 0
	ld hl, wMenuItemsList
	add hl, de
	ld a, [hl]
	ld [wMenuSelection], a
	ld a, e
	dec a
	ld b, a
	and 1
	inc a
	ld [wMenuCursorX], a
	ld a, b
	srl a
	inc a
	ld [wMenuCursorY], a
	ret

.SetUpMenuItems:
	call StartMenu_LoadOrder
.BuildMenuItems:
; All unlocked slots of wStartMenuOrder in row-major order.
	call .FillMenuList
	ld hl, wStartMenuOrder
.build_loop
	ld a, [hl]
	push hl
	push de
	push bc
	call .GetSlotEntry
	pop bc
	pop de
	cp -1
	jr z, .build_skip
	ld [de], a
	inc de
	inc c
.build_skip
	pop hl
	inc hl
	ld a, l
	sub LOW(wStartMenuOrder + NUM_START_MENU_SLOTS)
	jr nz, .build_loop
	ld a, c
	ld [wMenuItemsList], a
	ret

.GetSlotEntry:
; a = the STARTMENUITEM_* that slot a shows, or -1 while it's locked
	ld e, a
	ld d, 0
	ld hl, .SlotEntries
	add hl, de
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jp hl

.SlotEntries:
; entries correspond to SMSLOT_* constants
if DEF(_DEBUG)
	dw .SlotDebug
endc
	dw .SlotPokemon
	dw .SlotPack
	dw .SlotPokegear
	dw .SlotPokedex
	dw .SlotStatus
	dw .SlotQuests
	dw .SlotMods
	dw .SlotMerits
	dw .SlotSave
	dw .SlotOption
	dw .SlotExit
	assert @ - .SlotEntries == NUM_START_MENU_SLOTS * 2

.SlotPokedex:
	ld a, [wStatusFlags]
	bit STATUSFLAGS_POKEDEX_F, a
	jr z, .locked
	ld a, STARTMENUITEM_POKEDEX
	ret

.SlotPokemon:
	ld a, [wPartyCount]
	and a
	jr z, .locked
	ld a, STARTMENUITEM_POKEMON
	ret

.SlotPack:
	ld a, [wLinkMode]
	and a
	jr nz, .locked
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr nz, .locked
	ld a, STARTMENUITEM_PACK
	ret

.SlotPokegear:
	ld a, [wPokegearFlags]
	bit POKEGEAR_OBTAINED_F, a
	jr z, .locked
	ld a, STARTMENUITEM_POKEGEAR
	ret

.SlotStatus:
	ld a, STARTMENUITEM_STATUS
	ret

.SlotSave:
	ld a, [wLinkMode]
	and a
	jr nz, .locked
	ld a, [wStatusFlags2]
	and (1 << STATUSFLAGS2_BUG_CONTEST_TIMER_F) | (1 << STATUSFLAGS2_SAFARI_GAME_F)
	ld a, STARTMENUITEM_QUIT
	ret nz
	ld a, STARTMENUITEM_SAVE
	ret

.SlotOption:
	ld a, STARTMENUITEM_OPTION
	ret

.SlotMods:
	newfarcall AnyModOwned
	jr z, .locked
	ld a, STARTMENUITEM_MODS
	ret

.SlotQuests:
	ld a, STARTMENUITEM_QUESTS
	ret

.SlotMerits:
	ld a, STARTMENUITEM_MERITS
	ret

if DEF(_DEBUG)
.SlotDebug:
	ld a, STARTMENUITEM_DEBUG
	ret
endc

.SlotExit:
	; The Grand Gauntlet battle rooms have no warps of their own, so in
	; there Exit/Warp is swapped for Give Up: abandon the run and warp
	; back to the lobby stairs.
	; All 50 battle rooms share the same group, consecutive map numbers.
	ld a, [wMapGroup]
	cp GROUP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1
	jr nz, .not_gauntlet_battle_room
	ld a, [wMapNumber]
	cp MAP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1
	jr c, .not_gauntlet_battle_room
	cp MAP_BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_50 + 1
	jr nc, .not_gauntlet_battle_room
	ld a, STARTMENUITEM_GIVEUP
	ret

.not_gauntlet_battle_room
	; Bug Catching contest must always have the Exit Option
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr nz, .exit
	ld a, [wLinkMode]
	and a
	jr nz, .exit
	; check if end game fast travel has been obtained
	ld a, [wPokegearFlags]
	bit ENGINE_START_MENU_WARP_F, a
	jr z, .exit
	ld a, STARTMENUITEM_WARP
	ret

.exit
	ld a, STARTMENUITEM_EXIT
	ret

.locked
	ld a, -1
	ret

.FillMenuList:
	xor a
	ld hl, wMenuItemsList
	ld [hli], a
	ld a, -1
	ld bc, wMenuItemsListEnd - (wMenuItemsList + 1)
	call ByteFill
	ld de, wMenuItemsList + 1
	ld c, 0
	ret

.OffsetContestY:
; Shift hl down by 4 rows (y=0..3 -> y=4..7) during the Bug-Catching Contest
; or the Safari Game. Preserves af, bc, de.
	push af
	ld a, [wStatusFlags2]
	and (1 << STATUSFLAGS2_BUG_CONTEST_TIMER_F) | (1 << STATUSFLAGS2_SAFARI_GAME_F)
	jr z, .no_contest_offset
	push bc
	ld bc, 4 * SCREEN_WIDTH
	add hl, bc
	pop bc
.no_contest_offset
	pop af
	ret

.DrawDayTimeBox:
	; Day/Time box: top-left (x=0..9, y=0..3), or y=4..7 in Bug Contest
	hlcoord 0, 0
	call .OffsetContestY
	lb bc, 4, 10
	call ClearBox

	hlcoord 0, 0
	call .OffsetContestY
	lb bc, 2, 8
	call Textbox

	; Dex Tracker box: top-right (x=10..19, y=0..3), or y=4..7 in Bug Contest
	farjp DexTracker_DrawBox

.PrintDayTime:
	call .PrintTimeOnly
	jr .PlaceIcons

.PrintTimeOnly:
	ldh a, [hHours]
	ld b, a
	ldh a, [hMinutes]
	ld c, a
	hlcoord 1, 2
	call .OffsetContestY
	ld d, h
	ld e, l
	farcall PrintHoursMins
	hlcoord 7, 2
	call .OffsetContestY
	ld a, [hli]
	ld b, [hl]
	hlcoord 6, 2
	call .OffsetContestY
	ld [hli], a
	ld [hl], b
	hlcoord 8, 2
	call .OffsetContestY
	ld [hl], " "
	ret

; Day and weather icons: 24x8 badges (3 tiles), the day on the left
; weather on the right of the box's first line (the box is 8 tiles wide inside)
; They use the free tiles $79-$7e, like the move icons, and two BG
; palettes that no cell on screen uses (the same borrowing the Battle Plaza
; menus do; the palettes come back with UpdateTimePals when the menu closes).
DEF START_MENU_ICON_TILE EQU $79
DEF START_MENU_ICON_WIDTH EQU 3

.PlaceIcons:
	hlcoord 1, 1
	call .OffsetContestY
	ld a, START_MENU_ICON_TILE
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	hlcoord 6, 1
	call .OffsetContestY
	ld a, START_MENU_ICON_TILE + START_MENU_ICON_WIDTH
	ld [hli], a
	inc a
	ld [hli], a
	inc a
	ld [hl], a
	ret

.CommitTilemap:
	call SafeUpdateSprites
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call ApplyTilemap
	pop af
	ldh [hOAMUpdate], a
	ret

.CalcDrawerCoords:
; Set wMenuBorder* for the bottom-anchored full-width 2-column drawer.
; Returns b = rows, a = top_y.
	ld a, [wMenuItemsList]
	inc a
	srl a
	ld b, a ; rows = (count + 1) / 2
	ld a, SCREEN_HEIGHT - 2
	sub b ; top_y = 16 - rows
	ld [wMenuBorderTopCoord], a
	ld c, a
	ld a, SCREEN_HEIGHT - 1
	ld [wMenuBorderBottomCoord], a
	xor a
	ld [wMenuBorderLeftCoord], a
	ld a, SCREEN_WIDTH - 1
	ld [wMenuBorderRightCoord], a
	ld a, c
	ret

.DrawDrawer:
	call .DrawDrawerBody
	jmp .PlaceSolidCursor

.DrawDrawerHollow:
	call .DrawDrawerBody
	jmp .PlaceHollowCursor

.DrawDrawerBody:
; Draw the bottom-anchored 2-column drawer box, version label, and all entries.
	call .CalcDrawerCoords ; b = rows, a = top_y
	push bc
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop bc
	ld c, SCREEN_WIDTH - 2
	call Textbox
	call .PlaceVersion
	; Print all unlocked items row-major (left col x=2, right col x=11, 1 tile/row)
	ld a, [wMenuItemsList]
	and a
	jr z, .done_items
	ld c, 0 ; 0-based item index
.item_loop
	push bc
	ld e, c
	ld d, 0
	ld hl, wMenuItemsList + 1
	add hl, de
	ld a, [hl]
	ld [wMenuSelection], a
	call .GetMenuItemEntry
	inc hl
	inc hl
	ld a, [hli]
	ld d, [hl]
	ld e, a ; de = string ptr
	pop bc
	push bc
	push de
	ld a, c
	push af
	call .ItemRowCoord
	pop af
	and 1
	ld c, START_MENU_COL1_TEXT_X
	jr z, .got_text_x
	ld c, START_MENU_COL2_TEXT_X
.got_text_x
	ld b, 0
	add hl, bc
	pop de
	call PlaceString
	pop bc
	inc c
	ld a, [wMenuItemsList]
	cp c
	jr nz, .item_loop
.done_items
	jmp .SyncCursorVars

.ItemRowCoord:
; a = 0-based item index. Returns hl = tilemap start of that item's screen row.
	srl a
	ld b, a
	ld a, [wMenuBorderTopCoord]
	inc a
	add b
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	jmp AddNTimes

.CursorCoord:
; Returns hl = tilemap address of the current cursor cell.
	ld a, [wMenuCursorPosition]
	dec a
	push af
	call .ItemRowCoord
	pop af
	and 1
	ld c, START_MENU_COL1_CURSOR_X
	jr z, .got_cursor_x
	ld c, START_MENU_COL2_CURSOR_X
.got_cursor_x
	ld b, 0
	add hl, bc
	ret

.PlaceSolidCursor:
	call .CursorCoord
	ld [hl], "▶"
	ret

.PlaceHollowCursor:
	call .CursorCoord
	ld [hl], "▷"
	ret

.ClearCursor:
	call .CursorCoord
	ld [hl], " "
	ret

.PlaceVersion:
; The sort hint, left on the bottom border (y=17), and the version label,
; right-aligned on it: one string from x=1, with the border between them.
; In Hard Mode, its label goes centred on the top border.
	hlcoord 1, SCREEN_HEIGHT - 1
	ld de, .BottomBorder
	call PlaceString
	ld a, [wOptions2]
	bit HARD_MODE, a
	ret z
	ld a, [wMenuBorderTopCoord]
	hlcoord (SCREEN_WIDTH - 2 * START_MENU_HARD_MODE_HALF) / 2, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	ld a, START_MENU_HARD_MODE_TILE
	call .PlaceHalf
	ld a, START_MENU_HARD_MODE_TILE2
.PlaceHalf:
	ld c, START_MENU_HARD_MODE_HALF
.half_loop
	ld [hli], a
	inc a
	dec c
	jr nz, .half_loop
	ret

.BottomBorder:
	db START_MENU_SELECT_TILE, START_MENU_SELECT_TILE + 1, START_MENU_SELECT_TILE + 2, ":Sort"
	rept SCREEN_WIDTH - 2 - START_MENU_VERSION_WIDTH - 9
		db "─"
	endr
	for n, START_MENU_VERSION_WIDTH
		db START_MENU_VERSION_TILE + n
	endr
	db "@"

.PrepareIcons:
; Load the badges for today's day and weather. They are drawn in the text
; palette, whose two spare colors are set to the day's and the weather's color,
; so no map palette is touched. The text palette is given back on exit.
; DexTracker_PrepareBox gives its own palette back when it needs to.
	call .RestoreTextPalette
	call .LoadIcons
	farcall DexTracker_PrepareBox
	farcall DexTracker_DrawBox
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.LoadIcons:
; The version label, the badges, and their colors in the text palette
; (saved first), with the badges placed on the box.
	call .SaveTextPalette
	farcall _LoadStartMenuGlyphs
	call .WeatherBadgeIndex
	push af
	ld de, WeatherBadgeGFX
	ld hl, vTiles2 tile (START_MENU_ICON_TILE + START_MENU_ICON_WIDTH)
	call .LoadBadgeTiles
	call GetWeekday
	push af
	ld de, DayBadgeGFX
	ld hl, vTiles2 tile START_MENU_ICON_TILE
	call .LoadBadgeTiles
	pop af
	ld hl, DayColors
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	call .SetColor
	pop af
	ld hl, WeatherColors
	ld de, wBGPals1 palette PAL_BG_TEXT color 2
	call .SetColor
	jmp .PlaceIcons

.SetColor:
; Write color a of the table at hl to de in wBGPals1 and wBGPals2.
	ld c, a
	ld b, 0
	add hl, bc
	add hl, bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [hli]
	ld c, a
	ld b, [hl]
	ld a, c
	ld [de], a
	inc de
	ld a, b
	ld [de], a
	dec de
	ld hl, wBGPals2 - wBGPals1
	add hl, de
	ld a, c
	ld [hli], a
	ld [hl], b
	pop af
	ldh [rSVBK], a
	ret

.ExitMenuRestore:
	call .RestoreIconPalettes
	jmp ExitMenu

.SaveTextPalette:
; Remember the text palette's own colors (the icons change two of them).
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, TRUE
	ld [wStartMenuTextPaletteSaved], a
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wStartMenuSavedTextPalette
	ld bc, 1 palettes
	call CopyBytes
	pop af
	ldh [rSVBK], a
	ret

.RestoreIconPalettes:
; Give the text palette, and the palette the Dex Tracker's box borrowed, their
; colors back.
	farcall DexTracker_RestorePalette
.RestoreTextPalette:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals1)
	ldh [rSVBK], a
	ld a, [wStartMenuTextPaletteSaved]
	and a
	jr z, .nothing_saved
	xor a
	ld [wStartMenuTextPaletteSaved], a
	ld hl, wStartMenuSavedTextPalette
	ld de, wBGPals1 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	ld hl, wStartMenuSavedTextPalette
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call CopyBytes
	ld a, TRUE
	ldh [hCGBPalUpdate], a
.nothing_saved
	pop af
	ldh [rSVBK], a
	ret

.WeatherBadgeIndex:
; a = 0 rain, 1 sun, 2 sandstorm, 3 snow, 4 clear
	ld a, [wFieldWeather]
	ld c, 0
	cp WEATHER_RAIN
	jr z, .got_weather
	inc c
	cp WEATHER_SUN
	jr z, .got_weather
	inc c
	cp WEATHER_SANDSTORM
	jr z, .got_weather
	inc c
	cp WEATHER_SNOW
	jr z, .got_weather
	inc c
.got_weather
	ld a, c
	ret

.LoadBadgeTiles:
; Copy 3 tiles of badge a from the table at de to VRAM at hl.
	push hl
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl
	add hl, bc
rept 4
	add hl, hl
endr
	add hl, de
	ld d, h
	ld e, l
	pop hl
	lb bc, BANK(DayBadgeGFX), START_MENU_ICON_WIDTH
	jmp Get2bppViaHDMA

.DrawBugContestStatusBox:
; (or the Safari Game's)
	ld a, [wStatusFlags2]
	and (1 << STATUSFLAGS2_BUG_CONTEST_TIMER_F) | (1 << STATUSFLAGS2_SAFARI_GAME_F)
	ret z
	farjp StartMenu_DrawBugContestStatusBox

.DrawBugContestStatus:
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	jr nz, .safari
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, [hl]
	ret z
.contest
	farjp StartMenu_PrintBugContestStatus

.safari
	farjp StartMenu_PrintSafariZoneStatus

StartMenu_ReloadBorrowed::
; FinishExitMenu, before the fade-in: a submenu's font and palette reloads
; took back the start menu's borrowed font slots and the Dex Tracker's palette.
; Put them back now, not a fade later when the menu asks for input.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStartMenuTextPaletteSaved)
	ldh [rSVBK], a
	ld a, [wStartMenuTextPaletteSaved] ; the start menu's icons are up
	ld b, a
	pop af
	ldh [rSVBK], a
	ld a, b
	and a
	ret z
	; the submenu's tilemap backup kept the hollow cursor on the chosen entry:
	; make it solid in both columns, or it fades in hollow and blinks before redraw
	hlcoord START_MENU_COL1_CURSOR_X, 0
	call .SolidifyColumn
	hlcoord START_MENU_COL2_CURSOR_X, 0
	call .SolidifyColumn
	; the map's palettes were just reloaded: the text palette is the map's own
	; again, so save it afresh and put the day and weather colors back on it,
	; and draw the badges and the time, all before the fade-in shows the box
	call StartMenu.LoadIcons
	farcall DexTracker_ReloadBox
	call .WhitenBorrowedPalettes
	jmp StartMenu.PrintDayTime

.SolidifyColumn:
	ld de, SCREEN_WIDTH
	ld b, SCREEN_HEIGHT
.cursor
	ld a, [hl]
	cp "▷"
	jr nz, .next_row
	ld [hl], "▶"
.next_row
	add hl, de
	dec b
	jr nz, .cursor
	ret

.WhitenBorrowedPalettes:
; LoadIcons and DexTracker_ReloadBox set their colors in wBGPals2 as well as
; wBGPals1, which would show the badges and the mini on the white screen before
; the rest: make them white in wBGPals2 again (ClearBGPalettes left all of it
; white), so the fade-in brings them in with everything else.
	ldh a, [rSVBK]
	push af
	ld a, BANK(wBGPals2)
	ldh [rSVBK], a
	assert BANK(wStartMenuTrackerPalette) == BANK(wBGPals2)
	ld hl, wBGPals2 palette PAL_BG_TEXT
	call .white
	ld a, [wStartMenuTrackerPalette] ; 1 + the palette, or 0
	and a
	jr z, .whitened
	dec a
	add a
	add a
	add a
	add LOW(wBGPals2)
	ld l, a
	adc HIGH(wBGPals2)
	sub l
	ld h, a
	call .white
.whitened
	pop af
	ldh [rSVBK], a
	ret

.white
	ld bc, 1 palettes
	ld a, $ff
	jmp ByteFill

StartMenu_FadeToMenu:
; Submenus print with the font slots the menu borrowed (e.g. "<%>" behind the
; version label), and not all of them reload the font: put the glyphs back
; while the screen is faded out.
	call FadeToMenu
	farjp _LoadStandardFontKeptSlots

StartMenu_Mods:
	call StartMenu_FadeToMenu
	farcall StartMenu_ModsMenu
	; c = 6 (.ReturnRedraw) if the Dex Tracker's box came or went
	ld a, c
	and a
	jr z, .close
	; the mods menu's WRAM overlaps wMenuItemsList, which the redraw sizes the
	; menu box by
	push bc
	call StartMenu.SetUpMenuItemsAtCursor
	pop bc
	ld a, c
	ret

.close
	call CloseSubmenu
	xor a
	ret

StartMenu_Quests:
	call StartMenu_FadeToMenu
	farcall QuestsMenu
	call CloseSubmenu
	xor a
	ret

StartMenu_Merits:
	call StartMenu_FadeToMenu
	farcall MeritsMenu
	call CloseSubmenu
	xor a
	ret

if DEF(_DEBUG)
StartMenu_Debug:
	ld a, BANK(DebugMenuScript)
	ld hl, DebugMenuScript
	call FarQueueScript
	ld a, 4 ; .ExitMenuRunScript
	ret
endc

StartMenu_Warp:
	call Fast_Travel_Warp
	; fallthrough

StartMenu_Exit:
; Exit the menu.
	ld a, 1
	ret

StartMenu_Quit:
; Retire from the bug catching contest or the Safari Game.
	ld a, [wStatusFlags2]
	bit STATUSFLAGS2_SAFARI_GAME_F, a
	jr nz, .safari

	ld hl, .StartMenuContestEndText
	call StartMenuYesNo
	jr c, .DontEndContest
	ld a, BANK(BugCatchingContestReturnToGateScript)
	ld hl, BugCatchingContestReturnToGateScript
.queue
	call FarQueueScript
	ld a, 4
	ret

.safari
	ld hl, .StartMenuSafariEndText
	call StartMenuYesNo
	jr c, .DontEndContest
	ld a, BANK(SafariZoneEntrance_GameOverScript)
	ld hl, SafariZoneEntrance_GameOverScript
	jr .queue

.DontEndContest:
	ld a, 0
	ret

.StartMenuContestEndText:
	text_far _StartMenuContestEndText
	text_end

.StartMenuSafariEndText:
	text "Would you like to"
	line "end the Safari"
	cont "Game?"
	done

StartMenu_GiveUp:
; abandon a grand gauntlet run from the battle room replaces the party
; with a single level-50 Ditto and warps back to the lobby stairs
	ld hl, .GiveUpConfirmText1
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld hl, .GiveUpConfirmText2
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld hl, .GiveUpConfirmText3
	call StartMenuNoYes
	jr c, .DontGiveUp
	ld a, BANK(GrandGauntletGiveUpScript)
	ld hl, GrandGauntletGiveUpScript
	call FarQueueScript
	ld a, 4 ; .ExitMenuRunScript
	ret

.DontGiveUp:
	ld a, 0 ; .Reopen
	ret

.GiveUpConfirmText1:
	text_far _GrandGauntletGiveUpConfirmText1
	text_end

.GiveUpConfirmText2:
	text_far _AreYouReallyReallySureText
	text_end

.GiveUpConfirmText3:
	text_far _GrandGauntletGiveUpConfirmText3
	text_end

StartMenu_Save:
; Save the game.

	call BufferScreen
	farcall SaveMenu
	jr nc, .saved
	ld a, 0
	ret

.saved
	ld a, 1
	ret

StartMenu_Option:
; Game options.

	call StartMenu_FadeToMenu
	farcall Option
	ld a, 6
	ret

StartMenu_Status:
; Player status.

	call StartMenu_FadeToMenu
	farcall TrainerCard
	call CloseSubmenu
	ld a, 0
	ret

StartMenu_Pokedex:
	ld a, [wPartyCount]
	and a
	jr z, .empty

	call StartMenu_FadeToMenu
	farcall Pokedex
	call CloseSubmenu

.empty
	ld a, 0
	ret

StartMenu_Pokegear:
	call StartMenu_FadeToMenu
	xor a
	ld [wPackUsedItem], a
	farcall PokeGear
	ld a, [wPackUsedItem]
	and a
	jr nz, .used_call
	call CloseSubmenu
	ld a, 0
	ret

.used_call
	; a PPS Call queued a script
	jr StartMenu_ExitToMapForScript

StartMenu_Pack:
	call StartMenu_FadeToMenu
	call Pack
	ld a, [wPackUsedItem]
	and a
	jr nz, StartMenu_ExitToMapForScript
	call CloseSubmenu
	ld a, 0
	ret

StartMenu_ExitToMapForScript:
; A submenu queued a script (an item used, a PPS Call): close it and the start
; menu under it together, so the map fades straight in. ExitAllMenus would fade
; the start menu in first, its day/time box redrawn, only for the script to
; drop it a moment later.
	call Call_ExitMenu ; the submenu's backup: the start menu's screen
	; the reload below gives the map its own palettes back: there is nothing
	; borrowed to return, and FinishExitMenu must not redraw the start menu's box
	ldh a, [rSVBK]
	push af
	ld a, BANK(wStartMenuTextPaletteSaved)
	ldh [rSVBK], a
	xor a
	ld [wStartMenuTextPaletteSaved], a
	assert BANK(wStartMenuTrackerPalette) == BANK(wStartMenuTextPaletteSaved)
	ld [wStartMenuTrackerPalette], a
	pop af
	ldh [rSVBK], a
	call CloseSubmenu ; the start menu's backup: the map
	ld a, 7 ; StartMenu.RunScript
	ret

StartMenu_Pokemon:
	ld a, [wPartyCount]
	and a
	jr z, .return

	call StartMenu_FadeToMenu

.choosemenu
	xor a
	ld [wPartyMenuActionText], a ; Choose a POKéMON.
	call ClearBGPalettes

.menu
	farcall LoadPartyMenuGFX
	farcall InitPartyMenuWithCancel
	farcall InitPartyMenuGFX

.menunoreload
	farcall WritePartyMenuTilemap
	farcall PlacePartyMenuText
	call WaitBGMap
	call SetDefaultBGPAndOBP
	call DelayFrame
	farcall PartyMenuSelect
	jr c, .return ; if cancelled or pressed B

	call PokemonActionSubmenu
	cp 3
	jr z, .menu
	and a
	jr z, .choosemenu
	cp 1
	jr z, .menunoreload
	cp 2
	jr z, .quit

.return
	call CloseSubmenu
	ld a, 0
	ret

.quit
	ld a, b
	push af
	call ExitAllMenus
	pop af
	ret

; map_constants.asm
Fast_Travel_Warp_Locations:
	table_width 2
	map_id BATTLE_PLAZA
	map_id NEW_BARK_TOWN
	map_id CHERRYGROVE_CITY
	map_id VIOLET_CITY
	map_id RUINS_OF_ALPH_OUTSIDE
	map_id ROUTE_4
	map_id AZALEA_TOWN
	map_id GOLDENROD_CITY
	map_id NATIONAL_PARK
	map_id ECRUTEAK_CITY
	map_id SILVER_CAVE_OUTSIDE
	map_id OLIVINE_CITY
	map_id POWER_PLANT_OUTSIDE
	map_id CIANWOOD_CITY
	map_id SAFARI_ZONE_GATE
	map_id MT_MORTAR_SQUARE
	map_id MAHOGANY_TOWN
	map_id LAKE_OF_RAGE
	map_id BLACKTHORN_CITY
	map_id ROUTE_22
	map_id ROUTE_23
DEF NUM_FAST_TRAVEL_WARP_MAPS EQU (@ - {CURRENT_TABLE_START}) / CURRENT_TABLE_WIDTH

; map_names.asm
Fast_Travel_Warp_Strings:
	table_width 3
	dba Battle_Plaza_Name1
	dba New_Bark_Map_Name4
	dba Cherrygrove_Map_Name3
	dba Violet_Map_Name5
	dba Dungeons_Map_Name22
	dba Violet_Map_Name1
	dba Azalea_Map_Name7
	dba Goldenrod_Map_Name2
	dba Dungeons_Map_Name15
	dba Ecruteak_Map_Name9
	dba Silver_Map_Name1
	dba Olivine_Map_Name13
	dba Cianwood_Map_Name12
	dba Cianwood_Map_Name3
	dba Safari_Zone_Name5
	dba Fast_Ship_Map_Name3
	dba Mahogany_Map_Name7
	dba Lake_of_Rage_Map_Name6
	dba Blackthorn_Map_Name10
	dba New_Bark_Map_Name1
	dba Indigo_Map_Name2
	assert_table_length NUM_FAST_TRAVEL_WARP_MAPS

Fast_Travel_Warp:
	xor a
	ld [wMenuScrollPosition], a
	ld a, $1
	ld [wMenuSelection], a
	call SetUpTextbox
.loop
	ld hl, wOptions
	set NO_TEXT_SCROLL, [hl]
	push hl
	ld hl, .WhereToText
	call PrintText
	pop hl
	res NO_TEXT_SCROLL, [hl]
	call UpdateSprites
	call Fast_Travel_LocationMenu
	ret z
	
	ld hl, Fast_Travel_Warp_Locations
	ld bc, 2
	dec a
	call AddNTimes
	push hl
	pop hl

	; Default warp number 
	; change if your maps use 0-based or a different default
	ld a, 1
	ld [wNextWarp], a
	ld a, [hli]
	ld [wNextMapGroup], a
	ld a, [hli]
	ld [wNextMapNumber], a
	ld a, MAPSETUP_DOOR
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus

	; play warping sound effect
    call WaitSFX
    ld de, SFX_WARP_TO
    jmp PlaySFX

.WhereToText
	text "Where would you"
	line "like to be warped?"
	done

Fast_Travel_LocationMenu:
	ld hl, .MenuHeader
	call CopyMenuHeader
	ld a, [wMenuSelection]
	ld [wMenuCursorPosition], a
	xor a
	ld [wWhichIndexSet], a
	ldh [hBGMapMode], a
	call InitScrollingMenu
	call UpdateSprites
.input_loop
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .cancel
	cp A_BUTTON
	jr nz, .input_loop ; D_LEFT/D_RIGHT handed back by the menu: keep browsing
	ld a, [wMenuSelection]
	cp -1
	ret nz

.cancel
	xor a
	ret

.done
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 1, 1, 18, 10
	dw .MenuData
	db 1 ; default option

	db 0

.MenuData:
	; ENABLE_LEFT | ENABLE_RIGHT are the pair ScrollingMenu_CanWrap
	; requires for the list to loop (plus ENABLE_FUNCTION3, whose bit
	; doubles as STATICMENU_WRAP). They also hand D_LEFT/D_RIGHT back to
	; the caller, which the input loop above ignores.
	db SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT | SCROLLINGMENU_ENABLE_FUNCTION3 ; flags
	; if "columns" is > 0, a second menu function is expected,
	; and the game will crash if it does not exist!
	db 5, 0 ; rows, columns
	db SCROLLINGMENU_ITEMS_NORMAL ; item format
	dba .Maps
	dba .PrintMapNames
	dba NULL
	dba .NoOp ; function 3 runs on every redraw; keep it harmless

.Maps:
	db NUM_FAST_TRAVEL_WARP_MAPS
for x, NUM_FAST_TRAVEL_WARP_MAPS
	db x + 1
endr
	db -1

.PrintMapNames:
	push de
	ld a, [wMenuSelection]
	call Fast_Travel_GetName
	pop hl
	call FarPlaceString
.NoOp:
	ret

Fast_Travel_GetName:
	ld hl, Fast_Travel_Warp_Strings
	ld bc, 3
	dec a
	call AddNTimes
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld e, a
	ld d, [hl]
	ret

DayBadgeGFX:
INCBIN "gfx/start_menu/day_badges.2bpp"

WeatherBadgeGFX:
INCBIN "gfx/start_menu/weather_badges.2bpp"

DayColors:
	RGB 28, 06, 06 ; Sunday
	RGB 29, 15, 03 ; Monday
	RGB 23, 19, 00 ; Tuesday
	RGB 06, 21, 09 ; Wednesday
	RGB 08, 14, 28 ; Thursday
	RGB 18, 09, 26 ; Friday
	RGB 28, 10, 20 ; Saturday

WeatherColors:
; the dominant colour of each battle weather icon (gfx/battle/weather)
	RGB 03, 05, 21 ; rain      (battle dark blue)
	RGB 31, 16, 01 ; sun       (battle orange)
	RGB 20, 15, 03 ; sandstorm (battle brown)
	RGB 01, 04, 31 ; snow      (battle blue)
	RGB 08, 12, 31 ; clear     (battle sky blue)

StartMenu_LoadOrder:
; wStartMenuOrder = the saved slot order, or the default one if it isn't valid
	ldh a, [rSVBK]
	push af
	ld hl, wStartMenuOrderSaved
	ld de, wStartMenuOrder
	ld c, 0
.loop
	ld a, BANK(wStartMenuOrderSaved)
	ldh [rSVBK], a
	ld a, [hli]
	ld b, a
	ld a, BANK(wStartMenuOrder)
	ldh [rSVBK], a
	ld a, b
	call .Unpack
	jr z, .unpacked
	ld a, b
	swap a
	call .Unpack
	jr nz, .loop
.unpacked
	pop af
	ldh [rSVBK], a
; each slot must be there once
	ld b, 0
.check
	ld hl, wStartMenuOrder
	ld c, NUM_START_MENU_SLOTS
.search
	ld a, [hli]
	cp b
	jr z, .next
	dec c
	jr nz, .search
	ld hl, wStartMenuOrder
	xor a
.default
	ld [hli], a
	inc a
	cp NUM_START_MENU_SLOTS
	jr nz, .default
	ret

.next
	inc b
	ld a, b
	cp NUM_START_MENU_SLOTS
	jr nz, .check
	ret

.Unpack:
; [de++] = (a & $f) xor c, c++; z after the last slot
	and $f
	xor c
	ld [de], a
	inc de
	inc c
	ld a, c
	cp NUM_START_MENU_SLOTS
	ret

StartMenu_SaveOrder:
; wStartMenuOrderSaved = wStartMenuOrder, two slots per byte
	ldh a, [rSVBK]
	push af
	ld hl, wStartMenuOrder
	ld de, wStartMenuOrderSaved
	ld c, 0
.loop
	ld a, BANK(wStartMenuOrder)
	ldh [rSVBK], a
	ld a, [hli]
	xor c
	and $f
	ld b, a
	inc c
	ld a, [hli]
	xor c
	swap a
	and $f0
	or b
	ld b, a
	inc c
	ld a, BANK(wStartMenuOrderSaved)
	ldh [rSVBK], a
	ld a, b
	ld [de], a
	inc de
	ld a, c
	cp NUM_START_MENU_SLOTS
	jr c, .loop
	pop af
	ldh [rSVBK], a
	ret
