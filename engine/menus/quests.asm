; Option A Quest Log menu (full-width scrolling list, 0 extra WRAM/SRAM).
; Quest definitions live in ROM (data/quests.asm): the table sits with this
; code, its strings in any bank ("Quest Text" sections). Unlock/clear state is read
; from existing wEventFlags. Up to 254 quests are supported.

DEF PAL_QUEST_BAR          EQU 1 ; top bar: white text on dark slate
DEF PAL_QUEST_CLEAR        EQU 2 ; "CLEAR" badge: emerald green on white
DEF PAL_QUEST_CLEARED_NAME EQU 3 ; cleared quest title: muted gray on white

QuestsMenu::
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE

	xor a
	ld [wQuestsSortMode], a
	ld [wMenuScrollPosition], a
	inc a
	ld [wMenuCursorPosition], a

	call Quests_BuildList
	call Quests_InitScreen

	ld a, [wQuestsListCount]
	and a
	jr z, .empty_loop

	; once only: it resets wMenuCursorPosition, which paging sets
	ld hl, QuestsMenuHeader
	call CopyMenuHeader
.menu_loop
	call Quests_DrawTopBar
	call WaitBGMap2
	call ScrollingMenu
	ld a, [wMenuJoypad]
	cp B_BUTTON
	jr z, .exit
	cp START
	jr z, .exit
	cp SELECT
	jr z, .sort
	call Quests_PageList
	jr .menu_loop

.sort

	; Cycle sort mode: Active First -> ID Order -> Cleared First
	call PlayClickSFX
	ld a, [wQuestsSortMode]
	inc a
	cp NUM_QUEST_SORT_MODES
	jr c, .got_sort
	xor a
.got_sort
	ld [wQuestsSortMode], a
	xor a
	ld [wMenuScrollPosition], a
	inc a
	ld [wMenuCursorPosition], a
	call Quests_BuildList
	jr .menu_loop

.empty_loop
	call Quests_DrawEmptyState
	call WaitBGMap2
.empty_wait
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON | START
	jr nz, .exit
	call DelayFrame
	jr .empty_wait

.exit
	call ClearBGPalettes
	pop af
	ldh [hInMenu], a
	ret

QuestsMenuHeader:
	db MENU_BACKUP_TILES | MENU_DISABLE_ITEM_SELECT ; flags
	menu_coords 1, 1, SCREEN_WIDTH - 2, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db SCROLLINGMENU_ENABLE_SELECT | SCROLLINGMENU_ENABLE_START | SCROLLINGMENU_ENABLE_FUNCTION3 | SCROLLINGMENU_DISPLAY_ARROWS | SCROLLINGMENU_ENABLE_LEFT | SCROLLINGMENU_ENABLE_RIGHT
	db 5, 10 ; rows, columns (Function2 receives de at col 12; de - SCREEN_WIDTH = row above)
	db SCROLLINGMENU_ITEMS_NORMAL
	dbw 0, wQuestsListCount
	dba Quests_PlaceName
	dba Quests_PlaceClearBadge
	dba Quests_UpdateDescription

Quests_PageList::
; After ScrollingMenu hands back a = D_LEFT/D_RIGHT (anything else is ignored):
; scroll the list up/down a page. On the first/last page, move the cursor to
; the top/bottom row instead; from there, wrap to the other end.
; Sets wMenuCursorPosition for the next ScrollingMenu call. Shared with Merits.
	ld b, a
	; c = last scroll position = max(0, size + 1 (cancel row) - rows)
	ld a, [wMenuData_ScrollingMenuHeight]
	ld e, a
	ld a, [wScrollingMenuListSize]
	inc a
	sub e
	jr nc, .got_last
	xor a
.got_last
	ld c, a
	ld hl, wMenuScrollPosition
	ld a, b
	cp D_LEFT
	jr z, .left
	cp D_RIGHT
	ret nz

	ld a, [hl]
	cp c
	jr nc, .last_page
	add e
	cp c
	jr c, .store
	ld a, c
	jr .store

.last_page
	ld a, [w2DMenuNumRows]
	ld d, a
	ld a, [wMenuCursorY]
	cp d
	ld a, d
	jr c, .store_cursor
	xor a
	ld [hl], a ; wrap to the top
	inc a
	jr .store_cursor

.left
	ld a, [hl]
	and a
	jr z, .first_page
	sub e
	jr nc, .store
	xor a
.store
	ld [hl], a
	ld a, [wMenuCursorY]
	jr .store_cursor

.first_page
	ld a, [wMenuCursorY]
	cp 2
	ld a, 1
	jr nc, .store_cursor
	ld [hl], c ; wrap to the bottom
	ld a, [w2DMenuNumRows]
.store_cursor
	ld [wMenuCursorPosition], a
	ret

Quests_InitScreen:
	call ClearBGPalettes
	call ClearTilemap
	call ClearSprites
	call DisableLCD
	ld b, SCGB_DIPLOMA
	call GetSGBLayout
	call LoadStandardFont
	call LoadFontsExtra
	; Fill attrmap with PAL_BG_TEXT
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BG_TEXT
	call ByteFill
	; Draw bottom description box
	hlcoord 0, TEXTBOX_Y
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	call Quests_DrawTopBar
	call Quests_InitColors
	call EnableLCD
	call WaitBGMap2
	jmp SetDefaultBGPAndOBP

Quests_InitColors:
	ld hl, .Palettes
	ld de, wBGPals1 palette PAL_QUEST_BAR
	ld bc, 3 palettes
	call FarCopyColorWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.Palettes:
	; PAL_QUEST_BAR: dark slate bg, crisp white ink
	RGB 04, 06, 10
	RGB 31, 25, 04
	RGB 18, 20, 24
	RGB 31, 31, 31
	; PAL_QUEST_CLEAR: white bg, emerald green ink
	RGB 31, 31, 31
	RGB 22, 29, 22
	RGB 08, 22, 10
	RGB 02, 17, 06
	; PAL_QUEST_CLEARED_NAME: white bg, muted gray ink
	RGB 31, 31, 31
	RGB 24, 24, 24
	RGB 18, 18, 18
	RGB 14, 14, 14

Quests_DrawTopBar:
	; Clear row 0 with spaces and tint with PAL_QUEST_BAR
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH
	ld a, " "
	call ByteFill
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, PAL_QUEST_BAR
	call ByteFill
	; Title
	hlcoord 1, 0
	ld de, .TitleString
	call PlaceString
	; Sort tag
	ld a, [wQuestsSortMode]
	ld e, a
	ld d, 0
	ld hl, .SortLabels
	add hl, de
	add hl, de
	ld e, [hl]
	inc hl
	ld d, [hl]
	hlcoord 8, 0
	call PlaceString
	; Cleared / Unlocked counter (supports 0..254)
	hlcoord 13, 0
	ld a, [wQuestsClearedCount]
	call Quests_PlaceDecimal
	ld a, "/"
	ld [hli], a
	ld a, [wQuestsListCount]
	jr Quests_PlaceDecimal

.TitleString:
	db "QUESTS@"

.SortLabels:
	dw .SortActive
	dw .SortID
	dw .SortCleared

.SortActive:  db "[ACT]@"
.SortID:      db "[ID]@"
.SortCleared: db "[CLR]@"

Quests_PlaceDecimal:
; Print unsigned byte a (0..255) at hl with no leading zeros; advances hl.
	ld b, 0 ; nonzero flag
	ld c, 0
.hundreds
	cp 100
	jr c, .done_hundreds
	sub 100
	inc c
	jr .hundreds
.done_hundreds
	ld d, a
	ld a, c
	and a
	jr z, .tens_start
	add "0"
	ld [hli], a
	ld b, 1
.tens_start
	ld a, d
	ld c, 0
.tens
	cp 10
	jr c, .done_tens
	sub 10
	inc c
	jr .tens
.done_tens
	ld d, a
	ld a, c
	or b
	jr z, .ones
	ld a, c
	add "0"
	ld [hli], a
.ones
	ld a, d
	add "0"
	ld [hli], a
	ret

Quests_DrawEmptyState:
	hlcoord 3, 6
	ld de, .EmptyString
	call PlaceString
	hlcoord 1, TEXTBOX_Y + 1
	ld de, .EmptyHint
	jmp PlaceString

.EmptyString:
	db "No quests yet.@"
.EmptyHint:
	db "Explore Johto and<LF>"
	db "talk to people to<LF>"
	db "unlock quests!@"

Quests_PlaceName:
; ScrollingMenu Function1: de = tilemap position (col 2, row 2 + 2*i)
	push de
	ld a, [wMenuSelection]
	call Quests_GetEntry
	; Skip unlock_event (2) and clear_event (2) -> name (dba)
	ld bc, 4
	add hl, bc
	call Quests_ReadFarPointer
	pop hl
	push hl
	call FarPlaceString
	; Tint cleared quest names muted gray; active quest names normal black
	ld a, [wMenuSelection]
	call Quests_IsCleared
	ld a, PAL_BG_TEXT
	jr z, .got_pal
	ld a, PAL_QUEST_CLEARED_NAME
.got_pal
	pop hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, 16
	jmp ByteFill

Quests_PlaceClearBadge:
; ScrollingMenu Function2: de = tilemap position + 10 cols (col 12, row 2 + 2*i)
; Draws "CLEAR" on the row directly above the quest name (de - SCREEN_WIDTH).
	ld hl, -SCREEN_WIDTH
	add hl, de
	push hl
	ld a, [wMenuSelection]
	call Quests_IsCleared
	pop hl
	jr z, .not_cleared
	push hl
	ld de, .ClearString
	call PlaceString
	pop hl
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, 5
	ld a, PAL_QUEST_CLEAR
	jmp ByteFill

.not_cleared
	ld bc, wAttrmap - wTilemap
	add hl, bc
	ld bc, 5
	ld a, PAL_BG_TEXT
	jmp ByteFill

.ClearString:
	db "CLEAR@"

Quests_UpdateDescription:
; ScrollingMenu Function3: updates bottom description box and flushes attrmap.
	hlcoord 0, TEXTBOX_Y
	lb bc, 4, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wMenuSelection]
	cp -1
	jr z, .cancel
	call Quests_GetEntry
	; Skip unlock_event (2), clear_event (2), name (3) -> desc (dba)
	ld bc, 7
	add hl, bc
	call Quests_ReadFarPointer
	hlcoord 1, TEXTBOX_Y + 1
	call FarPlaceString
	jmp WaitBGMap2

.cancel
	hlcoord 1, TEXTBOX_Y + 1
	ld de, .CancelDesc
	call PlaceString
	jmp WaitBGMap2

.CancelDesc:
	db "Close Quest Log.<LF>"
	db "<LF>"
	db "Above 'Cancel' use<LF>"
	db "<se><le><ct> to Sort list.@"

Quests_BuildList::
; Populate wQuestsList with unlocked quest IDs (terminated by $ff),
; wQuestsListCount with the total unlocked count, and wQuestsClearedCount
; with the cleared count, sorted according to wQuestsSortMode.
	xor a
	ld [wQuestsListCount], a
	ld [wQuestsClearedCount], a
	ld hl, wQuestsList

	ld a, [wQuestsSortMode]
	cp QUEST_SORT_ID_ORDER
	jr z, .id_order
	cp QUEST_SORT_CLEARED_FIRST
	jr z, .cleared_first

	; Default: QUEST_SORT_ACTIVE_FIRST (active pass, then cleared pass)
	ld b, 0 ; 0 = active only
	call .Pass
	ld b, 1 ; 1 = cleared only
	call .Pass
	jr .terminate

.cleared_first
	ld b, 1 ; 1 = cleared only
	call .Pass
	ld b, 0 ; 0 = active only
	call .Pass
	jr .terminate

.id_order
	ld b, 2 ; 2 = all unlocked in table order
	call .Pass

.terminate
	ld [hl], -1
	ret

.Pass:
; b: 0 = append active only, 1 = append cleared only, 2 = append all unlocked
; hl: write pointer into wQuestsList (preserved/advanced)
	xor a ; quest ID = 0
.loop
	cp NUM_QUESTS
	ret nc
	push af
	push bc
	push hl
	call Quests_IsUnlocked
	jr z, .next ; locked
	pop hl
	pop bc
	pop af
	push af
	push bc
	push hl
	push bc
	call Quests_IsCleared
	pop bc
	; z = active, nz = cleared (pop bc preserves flags)
	jr z, .is_active
	; Cleared quest
	ld a, b
	and a ; want active only?
	jr z, .next
	; Count cleared once (when b == 1 or b == 2)
	ld a, [wQuestsClearedCount]
	inc a
	ld [wQuestsClearedCount], a
	jr .append

.is_active
	ld a, b
	cp 1 ; want cleared only?
	jr z, .next

.append
	pop hl
	pop bc
	pop af
	ld [hli], a
	push af
	ld a, [wQuestsListCount]
	inc a
	ld [wQuestsListCount], a
	pop af
	inc a
	jr .loop

.next
	pop hl
	pop bc
	pop af
	inc a
	jr .loop

Quests_GetEntry:
; Input: a = quest ID (0..NUM_QUESTS-1)
; Output: hl = pointer to QuestTable entry (10 bytes per entry); preserves de
	ld l, a
	ld h, 0
	ld b, h
	ld c, l
	add hl, hl ; * 2
	add hl, hl ; * 4
	add hl, bc ; * 5
	add hl, hl ; * 10
	assert QUEST_ENTRY_SIZE == 10
	ld bc, QuestTable
	add hl, bc
	ret

Quests_IsUnlocked::
; Input: a = quest ID
; Output: nz if unlocked, z if locked
	call Quests_GetEntry
	ld e, [hl]
	inc hl
	ld d, [hl]
	; Check QUEST_UNLOCK_ALWAYS ($ffff)
	ld a, d
	and e
	inc a
	jr z, .unlocked
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret

.unlocked
	or 1 ; nz
	ret

Quests_IsCleared::
; Input: a = quest ID
; Output: nz if cleared, z if not cleared
	call Quests_GetEntry
	inc hl
	inc hl
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ret

OnQuestEventFlagSet::
; Called from EventFlagAction when event flag de transitions 0 -> 1.
; If de matches a quest's unlock_event or an unlocked quest's clear_event,
; queue the overworld toast (wQuestNotifyID = quest ID + 1).
; Otherwise checks merits.
	xor a ; quest ID = 0
.loop
	cp NUM_QUESTS
	jmp nc, OnMeritEventFlagSet
	push af
	push de
	call Quests_GetEntry
	; Read unlock_event (offset +0)
	ld c, [hl]
	inc hl
	ld b, [hl]
	inc hl
	; Check if de == unlock_event
	ld a, c
	cp e
	jr nz, .check_clear
	ld a, b
	cp d
	jr z, .notify
.check_clear
	; Read clear_event (offset +2)
	ld a, [hli]
	cp e
	jr nz, .next
	ld a, [hl]
	cp d
	jr nz, .next
	; Matched clear_event! Check unlock_event (still in bc)
	; Unlocked if QUEST_UNLOCK_ALWAYS ($ffff) or flag set
	ld a, b
	and c
	inc a
	jr z, .notify
	push de
	ld d, b
	ld e, c
	ld b, CHECK_FLAG
	call EventFlagAction
	pop de
	ld a, c
	and a
	jr z, .next
.notify
	pop de
	pop af
	inc a ; wQuestNotifyID stores quest ID + 1 (0 = none)
	ld [wQuestNotifyID], a
	ret

.next
	pop de
	pop af
	inc a
	jr .loop

Quests_CopyNameToBuffer::
; Input: e = quest ID (0..NUM_QUESTS-1)
; Copies the quest's name string into wStringBuffer1.
	ld a, e
	call Quests_GetEntry
	ld bc, 4 ; skip unlock_event, clear_event -> name (dba)
	add hl, bc
	; fallthrough

Quests_CopyFarStringToBuffer:
; hl = a string's dba in a table: copy the string into wStringBuffer1.
; Shared with Merits.
	call Quests_ReadFarPointer
	ld h, d
	ld l, e
	ld de, wStringBuffer1
.copy
	ld a, b
	call GetFarByte
	inc hl
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy
	ret

Quests_ReadFarPointer:
; hl = a dba in a table. Output: b = bank, de = address. Shared with Merits.
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ret
