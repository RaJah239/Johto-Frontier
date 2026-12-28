DEF MAP_NAME_SIGN_START EQU $c0

; wPrevLandmark values for the Safari Zone areas (each with its rest house),
; so moving between areas shows the area's sign though they share a landmark
DEF SAFARI_AREA_SIGN_KEY EQU $f0 ; + area 1-4
assert SAFARI_AREA_SIGN_KEY > NUM_LANDMARKS && SAFARI_AREA_SIGN_KEY + 4 < $ff

; number of tiles in each map sign frame (see Signs in gfx/font.asm)
DEF NUM_SIGN_TILES EQU 8

; wLandmarkSignTimer
DEF MAPSIGNSTAGE_1_SLIDEOLD EQU $63
DEF MAPSIGNSTAGE_2_LOADGFX  EQU $57
DEF MAPSIGNSTAGE_3_SLIDEIN  EQU $54
DEF MAPSIGNSTAGE_4_VISIBLE  EQU $48
DEF QUEST_NOTIFY_HOLD_END   EQU $23 ; 37 ticks x 8 frames ~= 5s visible hold
DEF MAPSIGNSTAGE_5_SLIDEOUT EQU $0c

InitMapNameSign::
	xor a
	ldh [hBGMapMode], a
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	ld [wCurLandmark], a
	call .CheckNationalParkGate
	jr z, .gate

	call GetMapEnvironment
	cp GATE
	jr nz, .not_gate

.gate
	ld a, -1
	ld [wCurLandmark], a

.not_gate
	farcall MarkPartyAwayFromHome
	; Changing maps/routes dismisses any active quest clear banner so the map sign takes over cleanly.
	ld a, [wLandmarkSignTimer]
	and a
	jr z, .no_active_quest_banner
	xor a
	ld [wQuestNotifyID], a
.no_active_quest_banner
	ld hl, wEnteredMapFromContinue
	bit 1, [hl]
	res 1, [hl]
	jr nz, .dont_do_map_sign

	call .CheckMovingWithinLandmark
	jr z, .dont_do_map_sign
	call GetMapSignKey
	ld [wPrevLandmark], a
	ld a, [wCurLandmark]

	call .CheckSpecialMap
	jr z, .dont_do_map_sign

; Landmark sign timer: descends $64-$00
; $62-$57: Sliding out (old sign)
; $56-$54: Loading new graphics
; $53-$48: Sliding in
; $47-$0c: Remains visible
; $0b-$00: Sliding out
	ld a, [wLandmarkSignTimer]
	and a
	jr nz, .sign_in_progress
	; No sign should be showing, but the window can still be up: a warp
	; (door, cave entrance) zeroes the timer without hiding it (events.asm),
	; and the new map's graphics then load under it. Hide it, or the old
	; sign shows over the new map, garbled, until the new sign loads.
	ld a, $90
	ldh [rWY], a
	ldh [hWY], a
	xor a
.sign_in_progress
	sub MAPSIGNSTAGE_2_LOADGFX
	jr nc, .stage_1_sliding_out
	add MAPSIGNSTAGE_2_LOADGFX
	cp MAPSIGNSTAGE_5_SLIDEOUT
	jr c, .stage_1_sliding_out
	sub MAPSIGNSTAGE_4_VISIBLE
	jr c, .stage_4_visible
	cp MAPSIGNSTAGE_5_SLIDEOUT
	jr c, .stage_3_sliding_in
	; was in stage 2, loading new graphics; just reload them again
	ld a, MAPSIGNSTAGE_2_LOADGFX
	jr .value_ok

.stage_1_sliding_out
	add MAPSIGNSTAGE_2_LOADGFX
	jr .value_ok

.stage_3_sliding_in
	cpl
	add MAPSIGNSTAGE_1_SLIDEOLD + 1 ; a = MAPSIGNSTAGE_1_SLIDEOLD - a
	jr .value_ok

.stage_4_visible
; When the old sign is visible and a new sign is triggered, immediately
; hide the old sign by jumping to the loading stage.
	ld a, MAPSIGNSTAGE_2_LOADGFX
.value_ok
	ld [wLandmarkSignTimer], a
	ret

.dont_do_map_sign
	call GetMapSignKey
	ld [wPrevLandmark], a
	ld a, $90
	ldh [rWY], a
	ldh [hWY], a
	ld a, RETI_INSTRUCTION
	ldh [hFunctionInstruction], a
	xor a
	ldh [hLCDCPointer], a
	ret

.CheckMovingWithinLandmark:
	call GetMapSignKey
	ld c, a
	ld a, [wPrevLandmark]
	cp c
	ret z
	cp LANDMARK_SPECIAL
	ret

.CheckSpecialMap:
; These landmarks do not get pop-up signs.
	cp -1
	ret z
	cp LANDMARK_SPECIAL ; redundant check
	ret z
	ld a, 1
	and a
	ret

.CheckNationalParkGate:
	ld a, [wMapGroup]
	cp GROUP_ROUTE_7_NATIONAL_PARK_GATE
	ret nz
	ld a, [wMapNumber]
	cp MAP_ROUTE_7_NATIONAL_PARK_GATE
	ret z
	cp MAP_ROUTE_8_NATIONAL_PARK_GATE
	ret

PlaceMapNameSign::
	; Sign is slightly delayed to move it away from the map connection setup
	ld hl, wLandmarkSignTimer
	ld a, [hl]
	and a
	jr nz, .timer_active
	ld a, [wQuestNotifyID]
	and a
	jr z, .stage_5_sliding_out
	; Kick off Style 3 quest clear notification bar
	ld [hl], MAPSIGNSTAGE_2_LOADGFX
	ld de, SFX_REGISTER_PHONE_NUMBER
	jmp PlaySFX

.timer_active
	; Hold Mockup 1 quest clear banner on screen for ~5 seconds (37 ticks x 8 frames)
	ld a, [wQuestNotifyID]
	and a
	jr z, .dec_timer
	ld a, [hl]
	cp MAPSIGNSTAGE_4_VISIBLE
	jr nc, .dec_timer
	cp MAPSIGNSTAGE_5_SLIDEOUT
	jr c, .dec_timer
	ldh a, [hVBlankCounter]
	and $07
	jr nz, .graphics_ok
	ld a, [hl]
	cp QUEST_NOTIFY_HOLD_END + 1
	jr nz, .dec_timer
	ld [hl], MAPSIGNSTAGE_5_SLIDEOUT - 1
	jr .graphics_ok

.dec_timer
	ld a, [hl]
	dec [hl]
	sub MAPSIGNSTAGE_2_LOADGFX
	jr nc, .stage_5_sliding_out
	add MAPSIGNSTAGE_2_LOADGFX
	cp MAPSIGNSTAGE_2_LOADGFX - 1
	ret nc
	sub MAPSIGNSTAGE_3_SLIDEIN
	jr c, .graphics_ok
	jr nz, .load_gfx
	push hl
	ld a, [wQuestNotifyID]
	and a
	jr nz, .draw_quest_bar
	call InitMapNameFrame
	call PlaceMapNameCenterAlign
	jr .transfer_rows

.load_gfx
	ld a, [wQuestNotifyID]
	and a
	jmp nz, LoadQuestNotifyGFX
	jr LoadMapNameSignGFX

.draw_quest_bar
	call DrawQuestNotifyBar
.transfer_rows
	farcall HDMATransfer_OnlyTopFourRows
	pop hl

.graphics_ok
	ld a, [hl]
	cp MAPSIGNSTAGE_4_VISIBLE
	jr nc, .stage_3_sliding_in
	cp MAPSIGNSTAGE_5_SLIDEOUT
	jr c, .stage_5_sliding_out
	ld a, SCREEN_HEIGHT_PX - 3 * TILE_WIDTH
	jr .got_value

.stage_3_sliding_in
	sub MAPSIGNSTAGE_4_VISIBLE
	add a
	add SCREEN_HEIGHT_PX - 3 * TILE_WIDTH
	jr .got_value

.stage_5_sliding_out
	add a
	cpl
	add SCREEN_HEIGHT_PX + 2 * TILE_WIDTH + 1 ; a = SCREEN_HEIGHT_PX + TILE_WIDTH - a
.got_value
	ldh [rWY], a
	ldh [hWY], a
	cp SCREEN_HEIGHT_PX
	jr c, .maybe_clip_sprites
	xor a
	ldh [hLCDCPointer], a
	ld a, [wLandmarkSignTimer]
	and a
	ret nz
	ld a, [wQuestNotifyID]
	and a
	ret z
	xor a
	ld [wQuestNotifyID], a
	jmp RestoreQuestNotifyTextPal

.maybe_clip_sprites
	; Keep sprites behind the Quest Clear textbox while it is visible
	ld b, a ; b = current rWY
	ld a, [wQuestNotifyID]
	and a
	ret z
	ld a, b
	add 9 ; OAM_Y = screen_y + 16; bottom of 8px tile enters rWY when OAM_Y >= rWY + 9
	ld b, a
	ld hl, wShadowOAM
	ld c, OAM_COUNT
	ld de, OBJ_SIZE
.clip_loop
	ld a, [hl]
	and a
	jr z, .clip_next
	cp b
	jr c, .clip_next
	ld [hl], 0
.clip_next
	add hl, de
	dec c
	jr nz, .clip_loop
	ret

WaitForQuestNotify::
; callasm from a script: show a pending quest/merit banner now and wait until
; it has slid away. A script that goes on to its next text box or warp without
; handing control back to the overworld (Lance's room, into the Hall of Fame)
; would otherwise close or skip the banner.
	xor a
	ldh [hBGMapMode], a
.loop
	ld a, [wQuestNotifyID]
	and a
	ret z
	call PlaceMapNameSign
	call DelayFrame
	jr .loop

LoadMapNameSignGFX:
; Load the current map's sign tiles and palette.
; Retire the old sign first: its frame tiles live at
; MAP_NAME_SIGN_START+1..+8 and would otherwise be overwritten
; while it is still on screen.
	ld a, $90
	ldh [rWY], a
	ldh [hWY], a
	ld hl, Signs
	ld bc, NUM_SIGN_TILES tiles
	ld a, [wSign]
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles0 tile (MAP_NAME_SIGN_START + 1)
	lb bc, BANK(Signs), NUM_SIGN_TILES
	call Get2bpp
	; copy the sign palette over the text palette
	ld hl, SignPals
	ld bc, 1 palettes
	ld a, [wSign]
	call AddNTimes
	ld de, wBGPals1 palette PAL_BG_TEXT
	call FarCopyColorWRAM
	; A weather fade lerps the BG palettes over several frames; don't
	; snap them here, or the transition flashes.
	ldh a, [hCGB]
	and a
	jmp z, SetDefaultBGPAndOBP
.check_fade
	ld a, [wWeatherFlags]
	bit WEATHER_FADE_ACTIVE_F, a
	jmp z, SetDefaultBGPAndOBP
.fade_active
	; The fade owns the BG palettes: it blends the displayed ones
	; (wBGPals2) from the old map's (wWeatherFadeStartPalettes) towards
	; wBGPals1, so the new sign colour would only fade in over the next
	; second. Put it in all three so it shows at once and the fade leaves
	; it alone (colours that already match aren't blended).
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call FarCopyColorWRAM
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wWeatherFadeStartBGPals palette PAL_BG_TEXT
	ld bc, 1 palettes
	ld a, BANK(wWeatherFadeStartBGPals)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

	assert BANK(wWeatherFadeStartBGPals) == BANK(wBGPals1), \
		"LoadMapNameSignGFX copies between wBGPals1 and wWeatherFadeStartBGPals"

LoadQuestNotifyGFX:
; Load the active textbox frame tiles (wTextboxFrame) into the sign tile slot
; ($c1..$c6 in vTiles0, safe from overworld sprites) and apply the dark-slate palette.
	ld a, $90
	ldh [rWY], a
	ldh [hWY], a
	ld a, [wTextboxFrame]
	maskbits NUM_FRAMES
	ld bc, TEXTBOX_FRAME_TILES * LEN_1BPP_TILE
	ld hl, Frames
	call AddNTimes
	ld d, h
	ld e, l
	ld hl, vTiles0 tile (MAP_NAME_SIGN_START + 1)
	lb bc, BANK(Frames), TEXTBOX_FRAME_TILES
	call Get1bpp
	call QuestNotify_IsMerit
	ld hl, .MeritPalette
	jr nc, ApplyQuestNotifyPal
	call QuestNotify_IsCleared
	ld hl, .ClearPalette
	jr nz, ApplyQuestNotifyPal
	ld hl, .NewPalette
	jr ApplyQuestNotifyPal

.MeritPalette:
	RGB 02, 11, 05
	RGB 02, 11, 05
	RGB 31, 25, 04
	RGB 31, 31, 31

.ClearPalette:
	RGB 04, 06, 10
	RGB 04, 06, 10
	RGB 31, 25, 04
	RGB 31, 31, 31

.NewPalette:
	RGB 03, 08, 18
	RGB 03, 08, 18
	RGB 31, 25, 04
	RGB 31, 31, 31

QuestNotify_IsMerit:
; nc if wQuestNotifyID holds a merit ($ff - ID), with a = the ID
	ld a, [wQuestNotifyID]
	cp NUM_QUESTS + 1
	ret c
	cpl
	ret

QuestNotify_IsCleared:
	ld a, [wQuestNotifyID]
	dec a
	farjp Quests_IsCleared

RestoreQuestNotifyTextPal:
; Restore standard white-background text palette after the bar slides out.
	ld hl, QuestNotifyWhiteTextPal
ApplyQuestNotifyPal:
	ld bc, 1 palettes
	ld de, wBGPals1 palette PAL_BG_TEXT
	call FarCopyColorWRAM
	ldh a, [hCGB]
	and a
	jmp z, SetDefaultBGPAndOBP
	ld a, [wWeatherFlags]
	bit WEATHER_FADE_ACTIVE_F, a
	jmp z, SetDefaultBGPAndOBP
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wBGPals2 palette PAL_BG_TEXT
	ld bc, 1 palettes
	call FarCopyColorWRAM
	ld hl, wBGPals1 palette PAL_BG_TEXT
	ld de, wWeatherFadeStartBGPals palette PAL_BG_TEXT
	ld bc, 1 palettes
	ld a, BANK(wWeatherFadeStartBGPals)
	call FarCopyWRAM
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

QuestNotifyWhiteTextPal:
	RGB 31, 31, 31
	RGB 21, 21, 21
	RGB 11, 11, 11
	RGB 00, 00, 00

DrawQuestNotifyBar:
; Draw Mockup 1 (3-row titled textbox frame using MAP_NAME_SIGN_START + 1..6):
;   Row 0: "┌── QUEST CLEAR! ──┐"
;   Row 1: "│   Red Gyarados   │"
;   Row 2: "└──────────────────┘"
	hlcoord 0, 0, wAttrmap
	lb bc, 3, SCREEN_WIDTH
	call InitMapSignAttrmap
	; Row 0: top border (┌, 18 x ─, ┐)
	hlcoord 0, 0
	ld a, MAP_NAME_SIGN_START + 1
	ld [hli], a
	ld a, MAP_NAME_SIGN_START + 2
	ld c, SCREEN_WIDTH - 2
.top_loop
	ld [hli], a
	dec c
	jr nz, .top_loop
	ld a, MAP_NAME_SIGN_START + 3
	ld [hli], a
	; Row 1: middle (│, 18 x solid fill, │)
	ld a, MAP_NAME_SIGN_START + 4
	ld [hli], a
	ld a, MAP_NAME_SIGN_START + 13
	ld c, SCREEN_WIDTH - 2
.mid_loop
	ld [hli], a
	dec c
	jr nz, .mid_loop
	ld a, MAP_NAME_SIGN_START + 4
	ld [hli], a
	; Row 2: bottom border (└, 18 x ─, ┘)
	ld a, MAP_NAME_SIGN_START + 5
	ld [hli], a
	ld a, MAP_NAME_SIGN_START + 2
	ld c, SCREEN_WIDTH - 2
.bot_loop
	ld [hli], a
	dec c
	jr nz, .bot_loop
	ld a, MAP_NAME_SIGN_START + 6
	ld [hl], a

	call QuestNotify_IsMerit
	jr nc, .merit
	call QuestNotify_IsCleared
	jr z, .new_quest_header
	hlcoord 3, 0
	ld de, .ClearHeaderString
	jr .place_header
.new_quest_header
	hlcoord 4, 0
	ld de, .NewHeaderString
.place_header
	call PlaceString
	ld a, [wQuestNotifyID]
	dec a
	ld e, a
	farcall Quests_CopyNameToBuffer
	jr .center_name

.merit
	push af
	hlcoord 3, 0
	ld de, .MeritHeaderString
	call PlaceString
	pop af
	ld e, a
	farcall Merits_CopyNameToBuffer
.center_name
	call PlaceMapNameCenterAlign.GetNameLength
	ld a, SCREEN_WIDTH - 2
	sub c
	srl a
	inc a ; +1 for left border
	ld b, 0
	ld c, a
	hlcoord 0, 1
	add hl, bc
	ld de, wStringBuffer1
	jmp PlaceString

.ClearHeaderString:
	db " QUEST CLEAR! @"

.NewHeaderString:
	db " NEW QUEST @"

.MeritHeaderString:
	db " MERIT EARNED! @"

SignPals:
	table_width 1 palettes, SignPals
INCLUDE "gfx/signs/signs.pal"
	assert_table_length NUM_SIGNS

InitMapNameFrame:
	hlcoord 0, 0, wAttrmap
	lb bc, 3, SCREEN_WIDTH
	call InitMapSignAttrmap
	; the sign's right column reuses the left column's tiles,
	; flipped via attributes
	ld de, SCREEN_WIDTH
	ld b, 3
	hlcoord 19, 0, wAttrmap
.flip_column
	ld a, [hl]
	or X_FLIP
	ld [hl], a
	add hl, de
	dec b
	jr nz, .flip_column
	jr PlaceMapNameFrame

PlaceMapNameCenterAlign:
	ld a, [wCurLandmark]
	ld e, a
	farcall GetLandmarkName
	call GetSafariAreaIndex
	jr z, .got_name
; a Safari Zone area: its own name in place of "Safari Zone"
	dec a
	add a
	ld e, a
	ld d, 0
	ld hl, SafariAreaSignNames
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wStringBuffer1
	call CopyName2
.got_name
	call .GetNameLength
	ld a, SCREEN_WIDTH
	sub c
	srl a
	ld b, 0
	ld c, a
	hlcoord 0, 1
	add hl, bc
	ld de, wStringBuffer1
	jmp PlaceString

.GetNameLength:
	ld c, 0
	push hl
	ld hl, wStringBuffer1
.loop
	ld a, [hli]
	cp "@"
	jr z, .stop
	cp "<WBR>"
	jr z, .loop
	inc c
	jr .loop
.stop
	pop hl
	ret

InitMapSignAttrmap:
	ld a, PAL_BG_TEXT | PRIORITY
.loop
	push bc
.inner_loop
	ld [hli], a
	dec c
	jr nz, .inner_loop
	pop bc
	dec b
	jr nz, .loop
	ret

PlaceMapNameFrame:
	hlcoord 0, 0
	; top left
	ld a, MAP_NAME_SIGN_START + 1
	ld [hli], a
	; top row
	ld a, MAP_NAME_SIGN_START + 2
	call .FillTopBottom
	; top right
	ld a, MAP_NAME_SIGN_START + 1
	ld [hli], a
	; left
	ld a, MAP_NAME_SIGN_START + 4
	ld [hli], a
	; middle
	call .FillMiddle
	; right
	ld a, MAP_NAME_SIGN_START + 5
	ld [hli], a

	; bottom left
	ld a, MAP_NAME_SIGN_START + 6
	ld [hli], a
	; bottom
	ld a, MAP_NAME_SIGN_START + 7
	call .FillTopBottom
	; bottom right
	ld a, MAP_NAME_SIGN_START + 6
	ld [hl], a
	ret

.FillMiddle:
	ld c, SCREEN_WIDTH - 2
	ld a, MAP_NAME_SIGN_START + 13
.loop
	ld [hli], a
	dec c
	jr nz, .loop
	ret

.FillTopBottom:
	ld c, (SCREEN_WIDTH - 2) / 4 + 1
	jr .enterloop

.continueloop
	ld [hli], a
	ld [hli], a

.enterloop
	inc a
	ld [hli], a
	ld [hli], a
	dec a
	dec c
	jr nz, .continueloop
	ret

GetMapSignKey:
; a = the landmark, or SAFARI_AREA_SIGN_KEY + n in Safari Zone area n
	call GetSafariAreaIndex
	jr z, .landmark
	add SAFARI_AREA_SIGN_KEY
	ret

.landmark
	ld a, [wCurLandmark]
	ret

GetSafariAreaIndex:
; a = 1-4 in Safari Zone area 1-4 or its rest house, else 0 (z)
	assert GROUP_SAFARI_REST_HOUSE_AREA_1 == GROUP_SAFARI_ZONE_AREA_1
	assert MAP_SAFARI_ZONE_AREA_4 == MAP_SAFARI_ZONE_AREA_1 + 3
	assert MAP_SAFARI_REST_HOUSE_AREA_4 == MAP_SAFARI_REST_HOUSE_AREA_1 + 3
	ld a, [wMapGroup]
	cp GROUP_SAFARI_ZONE_AREA_1
	jr nz, .no
	ld a, [wMapNumber]
	sub MAP_SAFARI_ZONE_AREA_1
	cp 4
	jr c, .area
	add MAP_SAFARI_ZONE_AREA_1 - MAP_SAFARI_REST_HOUSE_AREA_1
	cp 4
	jr nc, .no
.area
	inc a
	ret

.no
	xor a
	ret

SafariAreaSignNames:
	dw .Area1, .Area2, .Area3, .Area4
.Area1: db "Area 1 - Plains@"
.Area2: db "Area 2 - Desert@"
.Area3: db "Area 3 - Marshland@"
.Area4: db "Area 4 - Peaks@"
