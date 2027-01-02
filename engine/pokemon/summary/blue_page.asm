SummaryScreen_BluePage:
; Stats: HP and its bar, then the other stats, on the right; the stat the
; nature boosts is tinted with one color and marked ▲, the one it lowers with
; another and ▼.
; A shows the EVs instead (SUMMARY_FLAGS_SHOW_EVS_F), no tints; B goes back.
; "A: EVs" or "B: Back" on the bottom panel's frame.
; Nature and mood at the bottom.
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
	rst PlaceString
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
	rst ByteFill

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
	call .GetNatureStats
	jr z, .neutral
	ld c, SUMMARY_PAL_NATURE_DOWN
	call .TintStat
	ld a, b
	ld c, SUMMARY_PAL_NATURE_UP
	call .TintStat
.neutral

	; two side-by-side rounded cards on rows 13..17:
	; left (Nature, cols 0..9) and right (Mood, cols 9..19)
	hlcoord 0, 13
	call .DrawSplitCardHRow
	hlcoord 0, 13, wAttrmap
	ld a, SUMMARY_PAL_SIDE_WINDOW | VRAM_BANK_1
	call .FillSplitCardHAttrs
	hlcoord 0, 17
	call .DrawSplitCardHRow
	hlcoord 0, 17, wAttrmap
	ld a, SUMMARY_PAL_SIDE_WINDOW | VRAM_BANK_1 | Y_FLIP
	call .FillSplitCardHAttrs

	hlcoord 0, 14, wAttrmap
	lb bc, 3, SCREEN_WIDTH
	ld a, SUMMARY_PAL_SIDE_WINDOW
	call FillBoxWithByte

	hlcoord 0, 14
	ld de, SCREEN_WIDTH
	ld b, 3
.card_v_tiles
	ld [hl], SUMMARY_TILE_CARD_V
	push hl
	ld a, 9
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], SUMMARY_TILE_CARD_SPLIT_V
	ld a, 10
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], SUMMARY_TILE_CARD_V
	pop hl
	add hl, de
	dec b
	jr nz, .card_v_tiles

	hlcoord 0, 14, wAttrmap
	ld b, 3
.card_v_attrs
	ld [hl], SUMMARY_PAL_SIDE_WINDOW | VRAM_BANK_1
	push hl
	ld a, 9
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], SUMMARY_PAL_SIDE_WINDOW | VRAM_BANK_1
	ld a, 10
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	ld [hl], SUMMARY_PAL_SIDE_WINDOW | VRAM_BANK_1 | X_FLIP
	pop hl
	add hl, de
	dec b
	jr nz, .card_v_attrs

	; left card: Nature, name, and stat effect (or Neutral)
	ld de, .NatureString
	hlcoord 1, 14
	rst PlaceString
	call .GetNature
	ld e, a
	farcall CopyNatureName
	ld de, wStringBuffer1
	hlcoord 1, 15
	rst PlaceString

	call .GetNatureStats
	jr nz, .nature_effect
	ld de, .NeutralString
	hlcoord 1, 16
	rst PlaceString
	jr .mood
.nature_effect
	push af ; save lowered stat
	ld a, b
	hlcoord 1, 16
	ld [hl], "▲"
	inc hl
	call .PlaceStatAbbr
	hlcoord 1, 16, wAttrmap
	ld a, SUMMARY_PAL_NATURE_UP
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	pop af ; lowered stat
	hlcoord 5, 16
	ld [hl], "▼"
	inc hl
	call .PlaceStatAbbr
	hlcoord 5, 16, wAttrmap
	ld a, SUMMARY_PAL_NATURE_DOWN
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
.mood
	; right card: Mood and happiness level
	ld de, .MoodString
	hlcoord 10, 14
	rst PlaceString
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
	hlcoord 10, 15
	rst PlaceString

	ld hl, SummaryScreenBluePals
	call SummaryScreen_LoadPanelPals
	ld de, wSummaryScreenPals palette SUMMARY_PAL_NATURE_UP
	ld bc, 1 palettes
	rst CopyBytes
	ld de, wSummaryScreenPals palette SUMMARY_PAL_NATURE_DOWN
	ld bc, 1 palettes
	rst CopyBytes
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
	rst CopyBytes

	; "A: EVs" sprites, or "B: Back" on the EVs
	ld c, SUMMARY_TILE_OAM_A_EVS
	ld a, [wStatsScreenFlags]
	bit SUMMARY_FLAGS_SHOW_EVS_F, a
	jr z, .got_button
	ld c, SUMMARY_TILE_OAM_B_BACK
.got_button
	ld de, palred 6 + palgreen 18 + palblue 28
	jmp SummaryScreen_PlaceAButton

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

.GetNatureStats:
; Return b = boosted stat (0..4), a = lowered stat (0..4), z if neutral.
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
	ret

.DrawSplitCardHRow:
	ld a, SUMMARY_TILE_CARD_CORNER
	ld [hli], a
	ld a, SUMMARY_TILE_CARD_H
	ld bc, 8
	rst ByteFill
	ld a, SUMMARY_TILE_CARD_SPLIT_T
	ld [hli], a
	ld a, SUMMARY_TILE_CARD_H
	ld bc, 9
	rst ByteFill
	ld [hl], SUMMARY_TILE_CARD_CORNER
	ret

.FillSplitCardHAttrs:
	ld bc, SCREEN_WIDTH - 1
	rst ByteFill
	or X_FLIP
	ld [hl], a
	ret

.PlaceStatAbbr:
; Place 3-char stat abbreviation for stat a (0..4: Atk, Def, Spe, SpA, SpD) at hl.
	add a
	add a ; * 4 ("Atk@", etc.)
	ld e, a
	ld d, 0
	push hl
	ld hl, .NatureStatAbbrs
	add hl, de
	ld d, h
	ld e, l
	pop hl
	jmp _PlaceString

.NatureStatAbbrs:
	db "Atk@"
	db "Def@"
	db "Spe@"
	db "SpA@"
	db "SpD@"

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
	rst PlaceString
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
	jmp _PlaceString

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
.NeutralString: db "Neutral@"
.MoodString:    db "Mood@"
.MaxString:     db "Overjoyed@"
.HighString:    db "Happy@"
.GoodString:    db "Content@"
.MidString:     db "Average@"
.LowString:     db "Unhappy@"
.PoorString:    db "Miserable@"
.MaxEVString:   db "<star><star><star>@"
