GetPartyParamLocation::
; Get the location of parameter a from wCurPartyMon in hl
	push bc
	ld hl, wPartyMons
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [wCurPartyMon]
	call GetPartyLocation
	pop bc
	ret

GetPartyLocation::
; Add the length of a PartyMon struct to hl a times.
	ld bc, PARTYMON_STRUCT_LENGTH
	jmp AddNTimes

UserPartyAttr::
	push af
	ldh a, [hBattleTurn]
	and a
	jr nz, .ot
	pop af
	jr BattlePartyAttr
.ot
	pop af
	jr OTPartyAttr

OpponentPartyAttr::
	push af
	ldh a, [hBattleTurn]
	and a
	jr z, .ot
	pop af
	jr BattlePartyAttr
.ot
	pop af
	jr OTPartyAttr

BattlePartyAttr::
; Get attribute a from the party struct of the active battle mon.
	push bc
	ld c, a
	ld b, 0
	ld hl, wPartyMons
	add hl, bc
	ld a, [wCurBattleMon]
	call GetPartyLocation
	pop bc
	ret

OTPartyAttr::
; Get attribute a from the party struct of the active enemy mon.
	push bc
	ld c, a
	ld b, 0
	ld hl, wOTPartyMon1Species
	add hl, bc
	ld a, [wCurOTMon]
	call GetPartyLocation
	pop bc
	ret

ResetDamage::
	xor a
	ld [wCurDamage], a
	ld [wCurDamage + 1], a
	ret

GetDrainHealingAmount::
; a = move, bc = damage dealt. Return bc = healing, rounded down (at least
; 1 HP): Drain Kiss heals 3/4, other draining moves heal 1/2. Preserves de, hl.
	cpmove DRAIN_KISS
	jr z, GetDrainKissHealingAmount
GetHalfDrainHealingAmount::
; bc = damage dealt. Return bc = half of it (at least 1 HP), nz.
	srl b
	rr c
	jr .at_least_one

GetDrainKissHealingAmount::
; bc = damage dealt. Return bc = 3/4 of it (at least 1 HP), nz.
; floor(3 * damage / 4) = damage - ceil(damage / 4), without overflow.
	push de
	ld d, b
	ld e, c
	srl b
	rr c
	srl b
	rr c
	ld a, e
	and 3
	jr z, .subtract_quarter
	inc bc
.subtract_quarter
	ld a, e
	sub c
	ld c, a
	ld a, d
	sbc b
	ld b, a
	pop de
GetHalfDrainHealingAmount.at_least_one:
	ld a, b
	or c
	ret nz
	inc c
	ret

SetPlayerTurn::
	xor a
	ldh [hBattleTurn], a
	ret

SetEnemyTurn::
	ld a, 1
	ldh [hBattleTurn], a
	ret

UpdateOpponentInParty::
	ldh a, [hBattleTurn]
	and a
	jr z, UpdateEnemyMonInParty
	jr UpdateBattleMonInParty

UpdateUserInParty::
	ldh a, [hBattleTurn]
	and a
	jr nz, UpdateEnemyMonInParty

UpdateBattleMonInParty::
; Update level, status, current HP

	ld a, [wCurBattleMon]

UpdateBattleMon::
	ld hl, wPartyMon1Level
	call GetPartyLocation

	ld d, h
	ld e, l
	ld hl, wBattleMonLevel
	ld bc, wBattleMonMaxHP - wBattleMonLevel
	jmp CopyBytes

UpdateEnemyMonInParty::
; Update level, status, current HP

; No wildmons.
	ld a, [wBattleMode]
	dec a
	ret z

	ld a, [wCurOTMon]
	ld hl, wOTPartyMon1Level
	call GetPartyLocation

	ld d, h
	ld e, l
	ld hl, wEnemyMonLevel
	ld bc, wEnemyMonMaxHP - wEnemyMonLevel
	jmp CopyBytes

RefreshBattleHuds::
	call UpdateBattleHuds
	ld c, 3
	call DelayFrames
	jmp WaitBGMap

UpdateBattleHuds::
	farcall UpdatePlayerHUD
	farjp UpdateEnemyHUD

INCLUDE "home/battle_vars.asm"

FarCopyRadioText::
	inc hl
	ldh a, [hROMBank]
	push af
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	ld a, e
	ld l, a
	ld a, d
	ld h, a
	ld de, wRadioText
	ld bc, 2 * SCREEN_WIDTH
	call CopyBytes
	pop af
	ldh [hROMBank], a
	ld [MBC3RomBank], a
	ret

BattleTextbox::
; Open a textbox and print text at hl.
	push hl
	call SpeechTextbox
	call UpdateSprites
	call ApplyTilemap
	pop hl
	jmp PrintTextboxText

StdBattleTextbox::
; Open a textbox and print battle text at 20:hl.

	ldh a, [hROMBank]
	push af

	ld a, BANK(BattleText)
	rst Bankswitch

	call BattleTextbox

	pop af
	rst Bankswitch
	ret

GetBattleAnimPointer::
	ld a, BANK(BattleAnimations)
	rst Bankswitch

	ld a, [hli]
	ld [wBattleAnimBank], a
	ld a, [hli]
	ld [wBattleAnimAddress], a
	ld a, [hl]
	ld [wBattleAnimAddress + 1], a

	; ClearBattleAnims is the only function that calls this...
	ld a, BANK(ClearBattleAnims)
	rst Bankswitch

	ret

GetBattleAnimByte::
	push hl
	push de

	ld hl, wBattleAnimAddress
	ld e, [hl]
	inc hl
	ld d, [hl]

	ld a, [wBattleAnimBank] ; (the script's bank)
	rst Bankswitch

	ld a, [de]
	ld [wBattleAnimByte], a
	inc de

	ld a, BANK(BattleAnimCommands)
	rst Bankswitch

	ld [hl], d
	dec hl
	ld [hl], e

	pop de
	pop hl

	ld a, [wBattleAnimByte]
	ret

PushLYOverrides::
	ldh a, [hLCDCPointer]
	and a
	ret z

	ld a, LOW(wLYOverridesBackup)
	ld [wRequested2bppSource], a
	ld a, HIGH(wLYOverridesBackup)
	ld [wRequested2bppSource + 1], a

	ld a, LOW(wLYOverrides)
	ld [wRequested2bppDest], a
	ld a, HIGH(wLYOverrides)
	ld [wRequested2bppDest + 1], a

	ld a, (wLYOverridesEnd - wLYOverrides) / LEN_2BPP_TILE
	ld [wRequested2bppSize], a
	ret

TryDropWildItem::
; Thin home-bank stub — the full logic lives in _TryDropWildItemCore (Crystal
; Features 1 section) so the home bank doesn't overflow.
; Called from HandleEnemyMonFaint (Battle Core, bank $0F) on wild-battle path.
	farjp _TryDropWildItemCore

AILoadMoveStruct::
; For the AI: copy the struct of move a (an 8-bit ID) to de, as AICopyMoveStruct;
; its MOVE_ANIM is the ID a (the data holds its index's low byte).
	push af
	call GetMoveDataEntry
	ld bc, MOVE_LENGTH
	call AICopyMoveStruct
	pop af
	push hl
	ld hl, MOVE_ANIM - MOVE_LENGTH
	add hl, de
	ld [hl], a
	pop hl
	ret

AICopyMoveStruct::
; For the AI: copy move struct hl (in Moves; bc = MOVE_LENGTH) to de, which is
; wEnemyMoveStruct or wPlayerMoveStruct, as FarCopyBytes. Hidden Power and
; Hidden Force get their user's Hidden Power type (keeping their category),
; as HiddenPowerDamage gives it in battle, and Flail its power from its
; user's HP, as ConstantDamage gives it, so the AI sees their real type and
; damage.
	ld a, BANK(Moves)
	call FarCopyBytes
	push hl
	ld a, e
	sub MOVE_LENGTH - MOVE_EFFECT
	ld l, a
	ld a, d
	sbc 0
	ld h, a
	assert MOVE_POWER == MOVE_EFFECT + 1
	assert MOVE_TYPE == MOVE_EFFECT + 2
	ld a, [hli]
	cp EFFECT_FLAIL
	jr z, .flail
	cp EFFECT_HIDDEN_POWER
	jr nz, .done
	inc hl
	assert LOW(wPlayerMoveStruct + MOVE_LENGTH) != LOW(wEnemyMoveStruct + MOVE_LENGTH)
	ld a, e
	cp LOW(wPlayerMoveStruct + MOVE_LENGTH)
	ld a, [wBattleMonHiddenPowerType]
	jr z, .got_type
	ld a, [wEnemyMonHiddenPowerType]
.got_type
	; a = the type with [hl]'s category bits
	xor [hl]
	and TYPE_MASK
	xor [hl]
	ld [hl], a
.done
	pop hl
	ret

.flail
	push de
	push hl
	ld a, e
	cp LOW(wPlayerMoveStruct + MOVE_LENGTH)
	ld hl, wBattleMonHP
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	newfarcall GetFlailPower
	pop hl
	pop de
	ld [hl], a
	pop hl
	ret
