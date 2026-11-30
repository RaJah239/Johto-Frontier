; Rocky Helmet / Rough Skin in the AI (the battle side: engine/battle/contact_recoil.asm).
; A contact move that really hurts a mon with a punisher costs the attacker 1/8 of
; its max HP per punisher, unless the attacker has Magic Guard or holds Protect Pads.

AI_ContactPunishCount:
; e = 0: the enemy's mon attacks the player's, 1: the other way round.
; Returns a = the number (0-2) of punishers the defender has (Rough Skin, Rocky
; Helmet); 0 if the attacker has Magic Guard or holds Protect Pads. Clobbers bc, de, hl.
	ld a, e
	and a
	ld a, [wEnemyMonItem]
	jr z, .atk_item
	ld a, [wBattleMonItem]
.atk_item
	ld [wNamedObjectIndex], a
	ld b, a
	push de
	callfar GetItemHeldEffect
	pop de
	ld a, b
	cp HELD_PROTECT_PADS
	jr z, .none
	ld a, e
	and a
	jr nz, .player_attacks
	ld a, [wEnemyMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr c, .none
	ld a, [wBattleMonSpecies]
	ld hl, RoughSkinPokemon_AI
	call IsInAbilityList
	sbc a
	and 1
	ld d, a
	ld a, [wBattleMonItem]
	jr .item
.player_attacks
	ld a, [wBattleMonSpecies]
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr c, .none
	ld a, [wEnemyMonSpecies]
	ld hl, RoughSkinPokemon_AI
	call IsInAbilityList
	sbc a
	and 1
	ld d, a
	ld a, [wEnemyMonItem]
.item
	ld [wNamedObjectIndex], a
	ld b, a
	push de
	callfar GetItemHeldEffect
	pop de
	ld a, b
	cp HELD_ROCKY_HELMET
	ld a, d
	ret nz
	inc a
	ret
.none
	xor a
	ret

AI_Smart_ContactRecoil:
; hl = the move's score. A damaging contact move into a Rough Skin / Rocky Helmet
; player mon is discouraged by 1 per punisher (by 1 more when the enemy's mon is at
; or below 1/4 HP, where the recoil hurts most). A foe the move can't hurt isn't
; the helmet's business: the type-effectiveness layer already discourages those.
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z
	push hl
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld c, a
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	newfarcall ContactMoveCheck ; engine/battle/contact_recoil.asm
	pop hl
	ret nc
	push hl
	ld e, 0
	call AI_ContactPunishCount
	pop hl
	and a
	ret z
	ld b, a
	push bc
	push hl
	call AICheckEnemyQuarterHP
	pop hl
	pop bc
	jr c, .loop ; (carry: above 1/4 HP)
	inc b
.loop
	inc [hl]
	dec b
	jr nz, .loop
	ret
