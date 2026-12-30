SelectMenu::
	farcall SelectRegisteredItem
	jr nc, .UseRegisteredItem
	ld a, [wScriptVar]
	and a
	jr z, .NotRegistered
	dec a ; SELECT_WHEEL_CANCEL?
	ret z
	; SELECT_WHEEL_POKEGEAR: Select was pressed on the wheel
	call FadeToMenu
	; CloseText left the overworld font, whose sign tiles replace the frame
	call LoadStandardFont
	call LoadFontsExtra
	xor a
	ld [wPackUsedItem], a
	farcall PokeGear
	ld a, [wPackUsedItem]
	and a
	jr nz, .UsedPokegearCall
	call CloseSubmenu
	jmp CloseText

.UsedPokegearCall:
	; a PPS Call queued a script
	call ExitAllMenus
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.NotRegistered:
	call OpenText
	ld b, BANK(MayRegisterItemText)
	ld hl, MayRegisterItemText
	call MapTextbox
	call WaitButton
	jmp CloseText

.UseRegisteredItem:
	; fallthrough

UseRegisteredItem:
	farcall CheckItemMenu
	ld a, [wItemAttributeValue]
	ld hl, .SwitchTo
	call JumpTable
	xor a
	ld [wUsingHMItem], a
	ret

.SwitchTo:
; entries correspond to ITEMMENU_* constants
	dw .CantUse
	dw .NoFunction
	dw .NoFunction
	dw .NoFunction
	dw .Current
	dw .Party
	dw .Overworld

.NoFunction:
	call OpenText
	call CantUseItem
	call CloseText
	and a
	ret

.Current:
	call OpenText
	call DoItemEffect
	call CloseText
	and a
	ret

.Party:
	call ReanchorMap
	call FadeToMenu
	call DoItemEffect
	call CloseSubmenu
	call CloseText
	and a
	ret

.Overworld:
	call ReanchorMap
	ld a, 1
	ld [wUsingItemWithSelect], a
	call DoItemEffect
	xor a
	ld [wUsingItemWithSelect], a
	ld a, [wItemEffectSucceeded]
	cp 1
	jr nz, ._cantuse
	scf
	ld a, HMENURETURN_SCRIPT
	ldh [hMenuReturn], a
	ret

.CantUse:
	call ReanchorMap

._cantuse
	ld a, [wUsingHMItem]
	and a
	call z, CantUseItem
.skip_neither_time_nor_place
	call CloseText
	and a
	ret

MayRegisterItemText:
	text_far _MayRegisterItemText
	text_end
