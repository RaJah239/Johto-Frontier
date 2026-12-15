MembersStreakCard:
	push hl
	push de
	push bc
	xor a
	ld [wMemberCard], a
	call UpdateMemberCardPageText
	call BattleTowerStreakCard
	call WaitBGMap2
	farcall FadeInPalettes
	call WaitButtonMemberCardInfoBox
	jmp PopBCDEHL

; ========================
; Update text for each page
; ========================
UpdateMemberCardPageText:
	hlcoord 3, 17
	ld a, [wMemberCard]

	cp 1
	jr z, .page_2
; Default: page 1
	ld de, MemberCardMainText.page1
	call PlaceString
	ld de, MemberCardMainText.page1_content
	jr .done

.page_2
	ld de, MemberCardMainText.page2
	call PlaceString
	ld de, MemberCardMainText.page2_content
	; fallthrough

.done
	hlcoord 1, 16
	jmp PlaceString

MemberCardMainText:
.page1:
	db "◀ Page  1/2  ▶@"
.page1_content:
	db "   Battle Tower    @"

.page2:
	db "◀ Page  2/2  ▶@"
.page2_content:
	db "   Battle Factory@"

WaitButtonMemberCardInfoBox:
	ldh a, [hOAMUpdate]
	push af
	ld a, 1
	ldh [hOAMUpdate], a
	call WaitBGMap
	call JoyWaitAorBorDPADMemberCardInfo
	pop af
	ldh [hOAMUpdate], a
	ret

JoyWaitAorBorDPADMemberCardInfo:
.loop
    call DelayFrame
    call GetJoypad

    ; A / B = exit
    ldh a, [hJoyPressed]
    and A_BUTTON | B_BUTTON
    ret nz

    ; single presses on left and right to switch pages
	ldh a, [hJoyPressed]
	and D_RIGHT
	call nz, MemberCardRightPress
	ldh a, [hJoyPressed]
	and D_LEFT
	call nz, MemberCardLeftPress

    call UpdateTimeAndPals
    jr .loop

; ========================
; Left button navigation
; ========================
MemberCardLeftPress:
	; play switching pockets SFX	
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX

	ld a, [wMemberCard]
	and a
	jr z, .jump_to_page_2
	cp 1
	jr z, .jump_to_page_1
	cp 2
	ret nz

.jump_to_page_2:
	call DecreaseMemberCardPage
	call UpdateMemberCardPageText
	jmp BattleTowerRandomModeStreakCard

.jump_to_page_1:
	call DecreaseMemberCardPage
	call UpdateMemberCardPageText
	jr BattleTowerStreakCard

; ========================
; Right button navigation
; ========================
MemberCardRightPress:
	; play switching pockets SFX	
	ld de, SFX_SWITCH_POCKETS
	call PlaySFX

	ld a, [wMemberCard]
	and a
	jr z, .jump_to_page_2
.jump_to_page_1:
	call IncreaseMemberCardPage
	call UpdateMemberCardPageText
	jr BattleTowerStreakCard

.jump_to_page_2:
	call IncreaseMemberCardPage
	call UpdateMemberCardPageText
	jmp BattleTowerRandomModeStreakCard
	
; ========================
; Page counter functions
; ========================
IncreaseMemberCardPage:
	ld a, [wMemberCard]
	inc a
	cp 2                     ; Number of Pages
	jr c, .store
	xor a                    ; Wrap to page 1
.store
	ld [wMemberCard], a
	ret

DecreaseMemberCardPage:
	ld a, [wMemberCard]
	or a
	jr nz, .dec
	ld a, 2                 ; Wrap to last page
.dec
	dec a
	ld [wMemberCard], a
	ret

BattleTowerStreakCard:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox

	ld de, .FacilityString
	hlcoord 1, 1
	call PlaceString

	ld de, .RegularModeString
	hlcoord 1, 3
	call PlaceString

	ld de, wBattleTowerNormalPoints
	hlcoord 11, 4
	call PrintStreakTable

	ld de, .HardModeString
	hlcoord 1, 9
	call PlaceString

	ld de, wBattleTowerHardModeNormalPoints
	hlcoord 11, 10
	jmp PrintStreakTable

.FacilityString:
	db " <physical> Battle Tower <physical>@"
.RegularModeString:
	db " - Regular Mode -@"
.HardModeString:
	db "  - Hard Mode -@"

BattleTowerRandomModeStreakCard:
	hlcoord 0, 0
	lb bc, 14, 18
	call Textbox

	ld de, .FacilityString1
	hlcoord 1, 1
	call PlaceString

	ld de, .FacilityString2
	hlcoord 4, 2
	call PlaceString

	ld de, .RegularModeString
	hlcoord 1, 3
	call PlaceString

	ld de, wBattleTowerRandomModeNormalPoints
	hlcoord 11, 4
	call PrintStreakTable

	ld de, .HardModeString
	hlcoord 1, 9
	call PlaceString

	ld de, wBattleTowerRandomModeHardModeNormalPoints
	hlcoord 11, 10
	jr PrintStreakTable

.FacilityString1:
	db " <physical> Battle Tower <physical>@"
.FacilityString2:
	db " <physical> Factory <physical>@"
.RegularModeString:
	db " - Regular Mode -@"
.HardModeString:
	db "  - Hard Mode -@"

PrintStreakTable:
; hl = coord of the "Cur Max" header, de = first of 3 consecutive
; points bytes (Normal, Inverse, Trick Room). Best values sit at
; wBattleTowerMaxPoints - wBattleTowerNormalPoints from each.
	push de
	push hl
	ld de, .ColumnsString
	call PlaceString
	pop hl
	push hl
	ld bc, SCREEN_WIDTH - 9
	add hl, bc
	push hl
	ld de, .NormalString
	call PlaceString
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	push hl
	ld de, .InverseString
	call PlaceString
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	ld de, .TrickRoomString
	call PlaceString
	pop hl
	pop de
	ld bc, SCREEN_WIDTH
	add hl, bc
	push de
	push hl
	call .column
	pop hl
	pop de
	ld bc, 4
	add hl, bc
	push hl
	ld hl, wBattleTowerMaxPoints - wBattleTowerNormalPoints
	add hl, de
	ld d, h
	ld e, l
	pop hl
	; fallthrough

.column
; hl = coord of first row, de = first of 3 consecutive bytes
	ld a, 3
.loop
	push af
	push hl
	push de
	lb bc, 1, 3
	call PrintNum
	pop de
	inc de
	pop hl
	ld bc, SCREEN_WIDTH
	add hl, bc
	pop af
	dec a
	jr nz, .loop
	ret

.ColumnsString:
	db "Cur Max@"
.NormalString:
	db "Normal@"
.InverseString:
	db "Inverse@"
.TrickRoomString:
	db "Trick Rm@"
