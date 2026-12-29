SummaryScreen_BluePage:
; Stats: HP and its bar, then the other stats, on the right; the stat the
; nature boosts is tinted with one color and marked ▲, the one it lowers with
; another and ▼.
; A shows the EVs instead (SUMMARY_FLAGS_SHOW_EVS_F), no tints; B goes back.
; "A: EVs" or "B: Back" on the bottom panel's frame.
; Nature and mood at the bottom, then the Hidden Power type ("Trait", in Unown
; letters) once every Unown is caught.
	ld a, SUMMARY_TILE_OAM_STATS_TITLE
	call SummaryScreen_UpdateTabTitle

	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_SHOW_EVS_F, a
	jr z, .hp
	; the HP EV in place of the HP and its bar
	ld de, .HPString
	ld bc, wTempMonMaxHP
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	call .PrintStatRow
	jr .other_stats

.hp
	ld de, .HPString
	hlbgcoord 0, 0, wSummaryScreenWindowBuffer
	call PlaceString
	hlbgcoord 4, 0, wSummaryScreenWindowBuffer
	ld de, wTempMonHP
	lb bc, 2, 3
	call PrintNum
	ld [hl], "/"
	inc hl
	ld de, wTempMonMaxHP
	lb bc, 2, 3
	call PrintNum
	ld hl, wTempMonHP
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, wTempMonMaxHP
	ld a, [hli]
	ld d, a
	ld e, [hl]
	push bc
	farcall ComputeHPBarPixels
	pop bc
	ld a, b
	or c
	ld c, a ; nz: at least 1 pixel
	ld b, 0 ; no bar end offset
	ld d, 6
	hlbgcoord 3, 1, wSummaryScreenWindowBuffer
	call DrawBattleHPBar
	hlbgcoord 16 + 3, 1, wSummaryScreenWindowBuffer
	ld bc, 9 ; "HP:", 6 tiles and the end
	ld a, SUMMARY_PAL_HP_BAR
	call ByteFill

.other_stats
	; the other stats (or their EVs), a row each
	ld de, .AttackString
	ld bc, wTempMonAttack
	hlbgcoord 0, 2, wSummaryScreenWindowBuffer
	call .PrintStatRow
	ld de, .DefenseString
	ld bc, wTempMonDefense
	hlbgcoord 0, 3, wSummaryScreenWindowBuffer
	call .PrintStatRow
	ld de, .SpclAtkString
	ld bc, wTempMonSpclAtk
	hlbgcoord 0, 4, wSummaryScreenWindowBuffer
	call .PrintStatRow
	ld de, .SpclDefString
	ld bc, wTempMonSpclDef
	hlbgcoord 0, 5, wSummaryScreenWindowBuffer
	call .PrintStatRow
	ld de, .SpeedString
	ld bc, wTempMonSpeed
	hlbgcoord 0, 6, wSummaryScreenWindowBuffer
	call .PrintStatRow
	; nature: tint the boosted and lowered stats (not their EVs)
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_SHOW_EVS_F, a
	jr nz, .neutral
	call .GetNature
	ld b, 0
.div5
	cp 5
	jr c, .got_mod5
	sub 5
	inc b
	jr .div5
.got_mod5
	cp b
	jr z, .neutral
	ld c, SUMMARY_PAL_NATURE_DOWN
	call .TintStat
	ld a, b
	ld c, SUMMARY_PAL_NATURE_UP
	call .TintStat
.neutral

	ld de, .NatureString
	hlcoord 1, 13
	call PlaceString
	call .GetNature
	ld e, a
	farcall CopyNatureName
	ld de, wStringBuffer1
	hlcoord 9, 13
	call PlaceString

	ld de, .MoodString
	hlcoord 1, 15
	call PlaceString
	ld de, .MaxString
	ld a, [wTempMonHappiness]
	cp 255
	jr z, .got_mood_string
	ld hl, .Moods
.mood_loop
	cp [hl]
	inc hl
	jr c, .got_mood
	inc hl
	inc hl
	jr .mood_loop
.got_mood
	ld a, [hli]
	ld d, [hl]
	ld e, a
.got_mood_string
	hlcoord 9, 15
	call PlaceString

	ld de, EVENT_CAUGHT_ALL_UNOWN
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	call nz, .Trait

	ld hl, SummaryScreenBluePals
	call SummaryScreen_LoadPanelPals
	ld de, wSummaryScreenPals palette SUMMARY_PAL_NATURE_UP
	ld bc, 1 palettes
	call CopyBytes
	ld de, wSummaryScreenPals palette SUMMARY_PAL_NATURE_DOWN
	ld bc, 1 palettes
	call CopyBytes
	ld a, [wCurHPPal]
	add a
	add a
	add a
	ld e, a
	ld d, 0
	ld hl, SummaryScreenHPBarPals
	add hl, de
	ld de, wSummaryScreenPals palette SUMMARY_PAL_HP_BAR
	ld bc, 1 palettes
	call CopyBytes

	; "A: EVs" sprites, or "B: Back" on the EVs
	ld c, SUMMARY_TILE_OAM_A_EVS
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_SHOW_EVS_F, a
	jr z, .got_button
	ld c, SUMMARY_TILE_OAM_B_BACK
.got_button
	ld de, palred 6 + palgreen 18 + palblue 28
	jmp SummaryScreen_PlaceAButton

.Trait:
; under the mood: the Hidden Power type, in Unown letters
	ld de, .TraitString
	hlcoord 1, 17
	call PlaceString
	ld a, [wTempMonHiddenPowerType]
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	; each letter's tile to sScratch, in the order of SUMMARY_TILE_UNOWN's
	ld a, BANK(sScratch)
	call OpenSRAM
	decoord 9, 17
	ld hl, wStringBuffer1
	ld c, 0
.letter
	ld a, [hli]
	cp "@"
	jr z, .load_letters
	push hl
	push de
	push bc
	and %11011111 ; uppercase
	sub "A"
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, UnownFont
	add hl, de
	push hl
	ld l, c
	ld h, 0
	add hl, hl
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, sScratch
	add hl, de
	ld d, h
	ld e, l
	pop hl
	ld bc, 1 tiles
	ld a, BANK(UnownFont)
	call FarCopyBytes
	pop bc
	pop de
	ld a, c
	call .UnownTile
	ld [de], a
	inc de
	pop hl
	inc c
	ld a, c
	cp SUMMARY_UNOWN_TILES
	jr c, .letter

.load_letters
	; c letters: the first SUMMARY_UNOWN_TILES_1 to SUMMARY_TILE_UNOWN, the
	; rest to SUMMARY_TILE_UNOWN_2 (in VRAM bank 0)
	xor a
	ldh [rVBK], a
	ld a, c
	sub SUMMARY_UNOWN_TILES_1
	push af
	jr c, .got_count
	ld c, SUMMARY_UNOWN_TILES_1
.got_count
	ld de, sScratch
	ld hl, vTiles2 tile SUMMARY_TILE_UNOWN
	ld b, BANK(@) ; from SRAM: any
	call Request2bpp
	pop af
	jr c, .done_letters
	jr z, .done_letters
	ld c, a
	ld de, sScratch + SUMMARY_UNOWN_TILES_1 tiles
	ld hl, vTiles2 tile SUMMARY_TILE_UNOWN_2
	ld b, BANK(@)
	call Request2bpp
.done_letters
	jmp CloseSRAM

.UnownTile:
; a = letter's index: its tile
	cp SUMMARY_UNOWN_TILES_1
	jr nc, .second_run
	add SUMMARY_TILE_UNOWN
	ret
.second_run
	add SUMMARY_TILE_UNOWN_2 - SUMMARY_UNOWN_TILES_1
	ret

.GetNature:
; a = wTempMon's nature, 0 if invalid
	ld a, [wTempMonAway]
	and MON_NATURE_MASK
	assert MON_NATURE_SHIFT == 1
	rra
	cp NUM_NATURES
	ret c
	xor a
	ret

.TintStat:
; a = nature stat (atk, def, spe, satk, sdef), c = palette; preserves b
; ▲ (boosted) or ▼ (lowered) left of its value, tinted with it
	push bc
	ld e, a
	ld d, 0
	ld hl, .NatureStatRows
	add hl, de
	ld a, [hl]
	ld hl, wSummaryScreenWindowBuffer + 8
	ld de, BG_MAP_WIDTH
.row
	add hl, de
	dec a
	jr nz, .row
	ld a, c
	cp SUMMARY_PAL_NATURE_UP
	ld a, "▲"
	jr z, .got_arrow
	ld a, "▼"
.got_arrow
	ld [hl], a
	ld de, 16 ; its attributes
	add hl, de
	ld a, c
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop bc
	ret

.NatureStatRows:
	db 2, 3, 6, 4, 5

.PrintStatRow:
; de = name, bc = stat (wTempMonMaxHP for HP), hl = row; its EV on the EVs
	push bc
	push hl
	call PlaceString
	pop hl
	ld bc, 9
	add hl, bc
	pop de
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_SHOW_EVS_F, a
	jr nz, .PrintEV
	lb bc, 2, 3
	jmp PrintNum

.PrintEV:
; the EV of the stat at de, at hl, or three stars at MAX_EV
	; the stats (words) are in the order of their EVs (bytes)
	assert wTempMonSpclDef - wTempMonMaxHP == 2 * (wTempMonSpclDefEV - wTempMonHPEV)
	assert wTempMonSpeed - wTempMonMaxHP == 2 * (wTempMonSpdEV - wTempMonHPEV)
	ld a, e
	sub LOW(wTempMonMaxHP)
	srl a
	add LOW(wTempMonHPEV)
	ld e, a
	adc HIGH(wTempMonHPEV)
	sub e
	ld d, a
	ld a, [de]
	cp MAX_EV
	jr z, .max_ev
	lb bc, 1, 3
	jmp PrintNum

.max_ev
	ld de, .MaxEVString
	jmp PlaceString

.Moods:
; happiness below, mood (255 is .MaxString)
	dbw 30,  .PoorString
	dbw 70,  .LowString
	dbw 150, .MidString
	dbw 220, .GoodString
	dbw 255, .HighString

.HPString:      db "HP@"
.AttackString:  db "Attack@"
.DefenseString: db "Defense@"
.SpclAtkString: db "Spcl.Atk@"
.SpclDefString: db "Spcl.Def@"
.SpeedString:   db "Speed@"
.NatureString:  db "Nature@"
.MoodString:    db "Mood@"
.TraitString:   db "Trait@"
.MaxString:     db "Overjoyed@"
.HighString:    db "Happy@"
.GoodString:    db "Content@"
.MidString:     db "Average@"
.LowString:     db "Unhappy@"
.PoorString:    db "Miserable@"
.MaxEVString:   db "<star><star><star>@"
