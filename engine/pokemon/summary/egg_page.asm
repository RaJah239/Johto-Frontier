SummaryScreen_EggPage:
; An egg's only page: no page squares or arrows, ??? for its number and OT,
; and how close it is to hatching (wTempMonHappiness: egg cycles left) at
; the bottom. Its pic wiggles when it is close.
	ld a, SUMMARY_TILE_OAM_EGG_TITLE
	call SummaryScreen_UpdateTabTitle
	ld a, " "
	ldcoord_a 19 - NUM_SUMMARY_PAGES * 2, 0
	ldcoord_a 19, 0
	xor a ; hidden
for n, NUM_SUMMARY_PAGES
	ld [wSummaryScreenOAMSprite{02d:n}YCoord], a
endr

	ld de, .NoString
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	call PlaceString
	ld de, .EggString
	hlbgcoord 0, 1, wSummaryScreenWindowBuffer
	call PlaceString
	ld de, .OTString
	hlbgcoord 0, 4, wSummaryScreenWindowBuffer
	call PlaceString
	ld de, .IDString
	hlbgcoord 2, 5, wSummaryScreenWindowBuffer
	call PlaceString

	ld a, [wTempMonHappiness]
	ld de, .SoonString
	cp $6
	jr c, .picked
	ld de, .CloseString
	cp $b
	jr c, .picked
	ld de, .MoreTimeString
	cp $29
	jr c, .picked
	ld de, .ALotMoreTimeString
.picked
	hlcoord 1, 13
	call PlaceString

	ld hl, SummaryScreenEggPals
	call SummaryScreen_LoadPanelPals
	ld de, wSummaryScreenPals palette SUMMARY_PAL_SHINY_POKERUS
	ld bc, 1 palettes
	call CopyBytes

	ld hl, wStatsScreenFlags
	bit SUMMARY_FLAGS_PLACE_FRONTPIC_F, [hl]
	ret z
	call SetDefaultBGPAndOBP
	hlcoord 0, 1
	call PrepMonFrontpic
	call .AnimateEgg
	ld a, [wTempMonHappiness]
	cp 6
	ret nc
	ld de, SFX_2_BOOPS
	jmp PlaySFX

.AnimateEgg:
; wiggle when close to hatching (as StatsScreen_AnimateEgg)
	ld a, [wTempMonHappiness]
	ld e, $7
	cp 6
	jr c, .animate
	ld e, $8
	cp 11
	ret nc
.animate
	push de
	ld a, TRUE
	ld [wBoxAlignment], a
	farcall StatsScreen_LoadTextboxSpaceGFX
	ld de, vTiles2 tile $00
	predef GetAnimatedFrontpic
	pop de
	hlcoord 0, 1
	ld d, $0
	predef LoadMonAnimation
	ld hl, wStatsScreenFlags
	set SUMMARY_FLAGS_DO_ANIM_F, [hl]
	ret

.NoString:  db "№.???@"
.EggString: db "Egg@"
.OTString:  db "OT/?????@"
.IDString:  db "<ID>№.?????@"

.SoonString:
	db   "It's making sounds"
	next "inside. It's going"
	next "to hatch soon!@"

.CloseString:
	db   "It moves around"
	next "sometimes. It's"
	next "close to hatching.@"

.MoreTimeString:
	db   "Wonder what's"
	next "inside? It needs"
	next "more time, though.@"

.ALotMoreTimeString:
	db   "This Egg needs a"
	next "lot more time to"
	next "hatch.@"
