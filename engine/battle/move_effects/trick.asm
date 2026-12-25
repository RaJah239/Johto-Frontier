BattleCommand_Trick:
; Get both held items
	ld a, [wAttackMissed]
	and a
	jr nz, .failed

	farcall CheckHiddenOpponent
	jr nz, .failed

	farcall CheckSubstituteOpp
	jr nz, .failed

	; Sticky Hold keeps the target's item
	newfarcall StickyHoldBlocks
	jr c, .failed

	ld hl, wBattleMonItem
	ld de, wEnemyMonItem

; Fails if neither Pokemon is holding an item.
	ld a, [hl]
	and a
	jr nz, .check_mail

	ld a, [de]
	and a
	jr nz, .check_mail

.failed
	farjp FailMove

.check_mail
; Fails if the player is holding mail.
;	ld a, [hl]
;	ld [wNamedObjectIndex], a
;	ld d, a
;	farcall ItemIsMail
;	jr c, .failed
	
; Fails if the enemy is holding mail.
;	ld a, [de]
;	ld [wNamedObjectIndex], a
;	ld d, a
;	farcall ItemIsMail
;	jr c, .failed

	ld a, [wLinkMode]
	and a
	jr z, .trade_items
	call RecordPlayerItemLent ; (the player's item comes back after the battle)

	ld a, [wBattleMode]
	dec a
	jr z, .failed

.trade_items
	call RecordPlayerItemLent ; (the player's item comes back after the battle)
; Put enemy's item in wNamedObjectIndex
	ld hl, wEnemyMonItem
	ld a, [hl]
	ld [wNamedObjectIndex], a

; Load player's item in hl and de
	ld a, 1
	call BattlePartyAttr
	ld d, h
	ld e, l
	ld hl, wBattleMonItem
; Store it in b for later
	ld a, [hl]
	ld b, a
	
; Overwrite player's item (hl and de)
; with enemy's item (wNamedObjectIndex)
	ld a, [wNamedObjectIndex]
	ld [hl], a
	ld [de], a
	
; Load enemy's item in hl and de
	ld a, 1
	call OTPartyAttr
	ld d, h
	ld e, l
	ld hl, wEnemyMonItem
	
; Overwrite enemy's item (hl and de)
; with player's original item (b)
	ld a, b
	ld [hl], a
	ld [de], a

; Print Trick text
	call RecalculateBothItemStats
	farcall AnimateCurrentMove
	ld hl, TrickText
	call StdBattleTextbox

	; the items moved: Choice locks end (a real Encore stays)
	ld a, [wPlayerEncoreCount]
	ld hl, wPlayerSubStatus5
	call .EndChoiceLock
	ld a, [wEnemyEncoreCount]
	ld hl, wEnemySubStatus5
	call .EndChoiceLock

	ld hl, wBattleMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_user_item
	ld hl, wEnemyMonItem
.got_user_item
	ld a, [hl]
	and a
	jr z, .get_target_item
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, TrickUserObtainedText
	call StdBattleTextbox

.get_target_item
	ld hl, wEnemyMonItem
	ldh a, [hBattleTurn]
	and a
	jr z, .got_target_item
	ld hl, wBattleMonItem
.got_target_item
	ld a, [hl]
	and a
	ret z
	ld [wNamedObjectIndex], a
	call GetItemName
	ld hl, TrickTargetObtainedText
	jmp StdBattleTextbox

.EndChoiceLock:
; a = a side's Encore count ($ff: a Choice item's lock), hl = its substatus 5
	inc a
	ret nz
	res SUBSTATUS_ENCORED, [hl]
	ret
