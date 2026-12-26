; Parts of the 1-on-1 sim that run seldom, out of the AI Matchup bank for room (no
; MSim_Begin here: it keeps what it saves on the stack): a Choice-locked side's
; hits once Knock Off frees it (MSim_ComputeHits), and what Knock Off and a Choice
; item do to a side's strongest move (MSim_StoreKindContact).

MSim_ComputeFreeHits::
; (MSim_ComputeHits, newfarcall)
; For a side locked into one move by a Choice item: its strongest hit and that
; hit's contact hits as if it were free to use any move and held no item (what
; it has once Knock Off takes the item). Fills wMSimFreeEnemy / wMSimFreePlayer
; (0 if it isn't locked that way).
	ld hl, wMSimFreeEnemy
	xor a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	jr z, .player
	ld a, [wEnemyMonItem]
	call MSim_HoldsChoiceItem
	jr nc, .player
	ld a, [wEnemyMonItem]
	push af
	ld a, [wEnemySubStatus5]
	push af
	xor a
	ld [wEnemyMonItem], a
	ld hl, wEnemySubStatus5
	res SUBSTATUS_ENCORED, [hl]
	farcall MSim_ComputeEnemyHits
	ld a, [wMSimEnemyDmg]
	ld [wMSimFreeEnemy], a
	ld a, [wMSimEnemyDmg + 1]
	ld [wMSimFreeEnemy + 1], a
	ld a, [wMSimContact + MSIM_C_E_BEST]
	ld [wMSimFreeEnemy + 2], a
	pop af
	ld [wEnemySubStatus5], a
	pop af
	ld [wEnemyMonItem], a
.player
	ld a, [wPlayerSubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret z
	ld a, [wBattleMonItem]
	call MSim_HoldsChoiceItem
	ret nc
	ld a, [wBattleMonItem]
	push af
	ld a, [wPlayerSubStatus5]
	push af
	xor a
	ld [wBattleMonItem], a
	ld hl, wPlayerSubStatus5
	res SUBSTATUS_ENCORED, [hl]
	farcall MSim_ComputePlayerHits
	ld a, [wMSimPlayerDmg]
	ld [wMSimFreePlayer], a
	ld a, [wMSimPlayerDmg + 1]
	ld [wMSimFreePlayer + 1], a
	ld a, [wMSimContact + MSIM_C_P_BEST]
	ld [wMSimFreePlayer + 2], a
	pop af
	ld [wPlayerSubStatus5], a
	pop af
	ld [wBattleMonItem], a
	ret

MSim_HoldsChoiceItem::
; Carry if item a is a Choice Band, Specs or Scarf. Clobbers bc, de, hl.
	and a
	ret z
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	cp HELD_CHOICE_BAND
	jr z, .yes
	cp HELD_CHOICE_SPECS
	jr z, .yes
	cp HELD_CHOICE_SCARF
	jr z, .yes
	and a
	ret
.yes
	scf
	ret

MSim_StoreKnockInfo::
; e = 0: the enemy's move struct, 1: the player's. Set that side's
; MSIM_K_*_PENDING if its (strongest) move is Knock Off and the target's item
; can be taken (not Mail, no Sticky Hold), and MSIM_K_*_HELM if that item is a
; Rocky Helmet. Clobbers a, bc, de, hl.
	ld b, e
	ld hl, wMSimKnock
	ld a, b
	and a
	jr nz, .player
	res MSIM_K_E_PENDING, [hl]
	res MSIM_K_E_HELM, [hl]
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	ld c, a
	ld a, [wBattleMonItem]
	ld d, a
	ld a, [wBattleMonSpecies]
	jr .check
.player
	res MSIM_K_P_PENDING, [hl]
	res MSIM_K_P_HELM, [hl]
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld c, a
	ld a, [wEnemyMonItem]
	ld d, a
	ld a, [wEnemyMonSpecies]
.check
	ld e, a ; (the target's species)
	ld a, c
	cp EFFECT_KNOCK_OFF
	ret nz
	ld a, d
	and a
	ret z
	ld [wNamedObjectIndex], a
	push bc
	push de
	farcall ItemIsMail ; (d = the item)
	pop de
	pop bc
	ret c
	ld a, e
	push bc
	push de
	newfarcall IsStickyHoldSpecies ; engine/abilities/sticky_hold.asm
	pop de
	pop bc
	ret c
	push bc
	ld a, d
	ld [wNamedObjectIndex], a
	ld b, a
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	cp HELD_ROCKY_HELMET
	ld d, 0
	jr nz, .no_helm
	inc d
.no_helm
	ld hl, wMSimKnock
	ld a, b
	and a
	jr nz, .set_player
	set MSIM_K_E_PENDING, [hl]
	bit 0, d
	ret z
	set MSIM_K_E_HELM, [hl]
	ret
.set_player
	set MSIM_K_P_PENDING, [hl]
	bit 0, d
	ret z
	set MSIM_K_P_HELM, [hl]
	ret

MSim_StoreChoiceInfo::
; e = 0: the enemy's move struct, 1: the player's. Set that side's MSIM_CH_*
; if it holds a Choice Band and its (strongest) move is physical, or Choice
; Specs and special. Clobbers a, bc, de, hl.
	ld a, e
	and a
	jr nz, .player
	ld a, [wEnemyMonItem]
	ld d, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	jr .check
.player
	ld a, [wBattleMonItem]
	ld d, a
	ld a, [wPlayerMoveStruct + MOVE_TYPE]
.check
	and STATUS ; (the category bits)
	ld c, a
	ld a, d
	ld [wNamedObjectIndex], a
	ld b, a
	push de
	push bc
	callfar GetItemHeldEffect
	ld a, b
	pop bc
	pop de
	cp HELD_CHOICE_BAND
	ld b, PHYSICAL
	jr z, .boosts
	cp HELD_CHOICE_SPECS
	ret nz
	ld b, SPECIAL
.boosts
	ld a, b
	cp c
	ret nz
	ld hl, wMSimChoice
	ld a, e
	and a
	jr nz, .set_player
	set MSIM_CH_E, [hl]
	ret
.set_player
	set MSIM_CH_P, [hl]
	ret
