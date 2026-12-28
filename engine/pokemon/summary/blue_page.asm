SummaryScreen_BluePage:
; Stats: HP and its bar, then the other stats, on the right; the stat the
; nature boosts is tinted with one color and marked ▲, the one it lowers with
; another and ▼.
; Nature and mood at the bottom.
	ld a, SUMMARY_TILE_OAM_STATS_TITLE
	call SummaryScreen_UpdateTabTitle

	; HP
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

	; the other stats, a row each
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
	; nature: tint the boosted and lowered stats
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
	jmp CopyBytes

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
; de = name, bc = stat, hl = row
	push bc
	push hl
	call PlaceString
	pop hl
	ld bc, 9
	add hl, bc
	pop de
	lb bc, 2, 3
	jmp PrintNum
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
.MaxString:     db "Overjoyed@"
.HighString:    db "Happy@"
.GoodString:    db "Content@"
.MidString:     db "Average@"
.LowString:     db "Unhappy@"
.PoorString:    db "Miserable@"
