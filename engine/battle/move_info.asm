ShowBattleMoveInfo:
; Draw Eff% and move description under the move info box, wait for A/B,
; then clear the overlay. Called via farcall from MoveSelectionScreen
; in Battle Core (wCurSpecies/wCurPlayerMove already hold the move).
	call ClearSprites
	; ClearSprites took the type and category icons too
	ld a, [wCurPlayerMove]
IF DEF(DYNAMIC_MOVES)
	newfarcall MoveLiveWord
	ld h, b
	ld l, c
	newfarcall BattleMoveIcons_Draw
ELSE
	ld b, a
	farcall BattleMoveIcons_Draw
ENDC
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 12
	lb bc, 4, 18
	call Textbox

	farcall BattleMoveStatEffBadge_Show

	ld a, [wCurSpecies]
	move_field_1 MOVE_CHANCE
	cp 1
	jr c, .no_eff
	call ConvertPercentages
	ld [wBuffer1], a
	ld de, wBuffer1
	lb bc, 1, 3
	hlcoord 6, 13
	call PrintNum
	ld [hl], "<%>"
	jr .do_desc

.no_eff
	ld de, .blank
	hlcoord 6, 13
	call PlaceString

.do_desc
	hlcoord 1, 15
	predef PrintMoveDescription
	ld a, $1
	ldh [hBGMapMode], a
	call WaitBGMap

.wait_ab
	call DelayFrame
	call GetJoypad
	ldh a, [hJoyPressed]
	and A_BUTTON | B_BUTTON
	jr z, .wait_ab
	farcall BattleMoveStatEffBadge_Close
	jmp SafeLoadTempTilemapToTilemap

.blank db "---@"
