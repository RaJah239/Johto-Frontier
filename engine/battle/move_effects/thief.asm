BattleCommand_Thief:
	ldh a, [hBattleTurn]
	and a
	jr nz, .enemy

; The player needs to be able to steal an item.

	call .playeritem
	ld a, [hl]
	and a
	ret nz

; The enemy needs to have an item to steal.

	call .enemyitem
	ld a, [hl]
	and a
	ret z

; Can't steal mail.

	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c

	ld a, [wEffectFailed]
	and a
	ret nz

	; Ultimate or Sticky Hold keeps it
	newfarcall UltimateKeepsItem
	ret c

	ld a, [wLinkMode]
	and a
	jr z, .stealenemyitem

	ld a, [wBattleMode]
	dec a
	ret z

.stealenemyitem
	ld a, [wBattleMode]
	dec a
	call nz, RecordPlayerItemLent ; (from a trainer: given back; from a wild mon: kept)
	call .enemyitem
	xor a
	ld [hl], a
	ld [de], a

	call .playeritem
	ld a, [wNamedObjectIndex]
	ld [hl], a
	ld [de], a
	jr .stole

.enemy

; The enemy can't already have an item.

	call .enemyitem
	ld a, [hl]
	and a
	ret nz

; The player must have an item to steal.

	call .playeritem
	ld a, [hl]
	and a
	ret z

; Can't steal mail!

	ld [wNamedObjectIndex], a
	ld d, a
	farcall ItemIsMail
	ret c

	ld a, [wEffectFailed]
	and a
	ret nz

	; Ultimate or Sticky Hold keeps it
	newfarcall UltimateKeepsItem
	ret c

; If the enemy steals your item, it comes back after the battle.

	call RecordPlayerItemLent
	call .playeritem
	xor a
	ld [hl], a
	ld [de], a

	call .enemyitem
	ld a, [wNamedObjectIndex]
	ld [hl], a
	ld [de], a

.stole
	ld a, [wNamedObjectIndex]
	cp CHOICE_BAND
	jr z, .handle_choice_item
	cp CHOICE_SPECS
	jr z, .handle_choice_item
	cp CHOICE_SCARF
	jr nz, .not_choice_item

.handle_choice_item
; The target's Choice lock ends (Encore count $ff; a real Encore stays, as for
; Trick)
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemySubStatus5
	ld a, [wEnemyEncoreCount]
	jr z, .got_lock
	ld hl, wPlayerSubStatus5
	ld a, [wPlayerEncoreCount]
.got_lock
	inc a
	jr nz, .not_choice_item
	res SUBSTATUS_ENCORED, [hl]
.not_choice_item
	call RecalculateBothItemStats
	call GetItemName
	ld hl, StoleText
	jmp StdBattleTextbox

.playeritem
	ld a, MON_ITEM
	call BattlePartyAttr
	ld d, h
	ld e, l
	ld hl, wBattleMonItem
	ret

.enemyitem
	ld a, MON_ITEM
	call OTPartyAttr
	ld d, h
	ld e, l
	ld hl, wEnemyMonItem
	ret

RecalculateBothItemStats:
; Item transfers change both holders' stats. Preserve the move's turn.
	farcall CalcPokemonStats
	; fallthrough

RecalculateOpponentItemStats:
; Rebuild from base stats and stages, then apply status and current items.
	ldh a, [hBattleTurn]
	push af
	xor 1
	ldh [hBattleTurn], a
	farcall CalcPokemonStats
	pop af
	ldh [hBattleTurn], a
	ret

RecordPlayerItemLent:
; Knock Off, Thief or Trick is about to change the player's battle mon's item:
; the first time this battle, remember the item it holds now, for
; ReturnLentItems. (A trainer battle, not linked, lent every slot at the start:
; InitLentItems.) Preserves bc, de, hl.
	push hl
	push bc
	push de
	ld a, [wCurBattleMon]
	ld c, a
	ld a, [wBattleMonItem]
	ld d, a
	ldh a, [rSVBK]
	ld e, a
	ld a, BANK(wPartyItemsLent)
	ldh [rSVBK], a
	ld b, 0
	ld hl, wPartyItemsBefore
	add hl, bc
	inc c
	ld a, 1 << 7
.mask
	rlca
	dec c
	jr nz, .mask
	ld b, a
	ld a, [wPartyItemsLent]
	and b
	jr nz, .done
	ld a, [wPartyItemsLent]
	or b
	ld [wPartyItemsLent], a
	ld [hl], d
.done
	ld a, e
	ldh [rSVBK], a
	pop de
	pop bc
	pop hl
	ret
