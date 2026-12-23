; The enemy never uses a damaging move that can't affect the player: one the
; player's types are immune to (Foresight, Odor Sleuth and Miracle Eye lift
; those immunities, as in battle) or its ability makes it immune to. It uses
; one only when no usable move would do anything. The same goes for a status
; move aimed at a Magic Bounce player mon, for the moves Ultimate blocks
; against an Ultimate player mon (AI_UltimateBlocksMove), and for a status move
; that would fail (AI_StatusMoveFails).

AI_DismissImmuneMoves:
; Called by AIChooseMove after every scoring layer and NormalizeAIMoveScores.
; Gives immune moves the worst usable score ($fe) and unusable moves (out of
; PP or disabled) $ff, so no layer's encouragement can pick them over a move
; that works.
	ld c, 0
.loop
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret z
	call EnemyMoveSlotUnusable
	ld a, $ff
	jr c, .set
	call EnemyMoveSlotHasNoEffect
	jr c, .no_effect
	call AI_StatusMoveFails
	jr nc, .next
.no_effect
	ld a, $fe
.set
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	ld [hl], a
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ret

AI_WildRerollImmuneMove:
; Wild mons pick a usable move at random. c = the slot picked.
; Return carry to pick again: the move can't affect the player and another
; usable move can.
	call EnemyMoveSlotHasNoEffect
	ret nc
	ld e, c
	ld c, 0
.loop
	ld a, c
	cp e
	jr z, .next
	push de
	call EnemyMoveSlotUnusable
	jr c, .next_pop
	call EnemyMoveSlotHasNoEffect
	jr nc, .found
.next_pop
	pop de
.next
	inc c
	ld a, c
	cp NUM_MOVES
	jr nz, .loop
	ld c, e
	and a
	ret

.found
	pop de
	ld c, e
	scf
	ret

AI_StatDropFails::
; Carry if a hit's drop of stat a (ATTACK...) would do nothing to the player's
; mon, or raise it (Contrary). Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld c, a
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	jr c, .done
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	ld a, c
	call AI_StatusMoveFails.stat_down
	pop bc
	ld a, b
	ldh [hBattleTurn], a
.done
	jmp PopBCDEHL

AI_StatusMoveFails::
; Carry if the enemy's move (wEnemyMoveStruct) is a status move that would do
; nothing to the player's mon as things stand: the same checks as the move's
; effect commands. A Contrary mon's stat counts too (it would rise).
; Preserves bc, de, hl.
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret nz
	push hl
	push de
	push bc
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	call .Check
	pop bc
	ld a, b
	ldh [hBattleTurn], a
	jmp PopBCDEHL

.Check:
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	ld hl, .PowderMoves
	call IsInMoveList
	ld a, GRASS
	call c, .PlayerHasType
	ret c

	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_SLEEP
	jr z, .check_status
	cp EFFECT_CONFUSE
	jmp z, .confuse
	cp EFFECT_LEECH_SEED
	jmp z, .leech_seed
	cp EFFECT_TAUNT
	jmp z, .taunt
	cp EFFECT_PAIN_SPLIT
	jr z, .check_substitute
	cp EFFECT_TRICK_ROOM
	jmp z, .trick_room
	ld c, FIRE
	cp EFFECT_BURN
	jr z, .check_type
	ld c, ELECTRIC
	cp EFFECT_PARALYZE
	jr z, .check_type
	ld c, POISON
	cp EFFECT_POISON
	jr z, .check_steel
	cp EFFECT_TOXIC
	jr z, .check_steel
	ld c, a
	sub EFFECT_ATTACK_DOWN
	cp NUM_LEVEL_STATS - 1
	jmp c, .stat_down
	ld a, c
	sub EFFECT_ATTACK_DOWN_2
	cp NUM_LEVEL_STATS - 1
	jr c, .stat_down
	and a
	ret

.check_steel
	ld a, STEEL
	call .PlayerHasType
	ret c
.check_type
; c = the type that can't get this status; the move's own type counts too
	ld a, c
	call .PlayerHasType
	ret c
	farcall BattleCheckTypeMatchup
	ld a, [wTypeMatchup]
	and a
	jr z, .fails
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	ret c
.check_status
	ld a, [wBattleMonStatus]
	and a
	jr nz, .fails
	newfarcall AI_PlayerHasLeafGuard ; engine/abilities/leaf_guard.asm
	ret c
.check_serenity
	xor a
	ldh [hBattleTurn], a
	newfarcall UserHasSerenity
	ld a, 1
	ldh [hBattleTurn], a
	ret c
	ld a, [wPlayerScreens]
	and a
	bit SCREENS_SAFEGUARD, a
	jr nz, .barrier
.check_substitute
	ld a, [wPlayerSubStatus4]
	and a
	bit SUBSTATUS_SUBSTITUTE, a
	ret z
.barrier
; up, unless the enemy's Infiltrator gets past every one
	newfarcall InfiltratorBypass ; engine/abilities/infiltrator.asm
	ccf
	ret

.confuse
	ld a, [wPlayerSubStatus3]
	bit SUBSTATUS_CONFUSED, a
	jr z, .check_serenity
.fails
	scf
	ret

.leech_seed
	ld a, GRASS
	call .PlayerHasType
	ret c
	ld a, [wPlayerSubStatus4]
	bit SUBSTATUS_LEECH_SEED, a
	jr z, .check_substitute
	jr .fails

.taunt
	ld a, [wPlayerTauntCount]
	and a
	ret z
	jr .fails

.trick_room
	ld a, [wTrickRoomCount]
	inc a ; TRICK_ROOM_PERMANENT
	jr z, .fails
	and a
	ret

.stat_down
; a = the stat
	ld c, a
	ld b, 0
	ld hl, wPlayerStatLevels
	add hl, bc
	ld a, [hl]
	dec a
	jr z, .fails
	ld a, [wBattleMonSpecies]
	newfarcall IsContrarySpecies ; engine/abilities/contrary.asm
	ret c
	ld e, a
	call IsSpeciesSuppressed
	jr c, .no_resilience
	ld a, e
	ld hl, ResiliencePokemon
	ld d, BANK(ResiliencePokemon)
	call IsInFarSpeciesList
	ret c
.no_resilience
	ld a, [wPlayerScreens]
	and a
	bit SCREENS_MIST, a
	jr nz, .barrier
	jr .check_substitute

.PlayerHasType:
; Carry if the player's mon has type a. Preserves bc.
	ld hl, wBattleMonType1
	cp [hl]
	jr z, .fails
	inc hl
	cp [hl]
	jr z, .fails
	and a
	ret

.PowderMoves:
INCLUDE "data/moves/powder_moves.asm"

	assert EFFECT_EVASION_DOWN - EFFECT_ATTACK_DOWN == EVASION
	assert EFFECT_EVASION_DOWN_2 - EFFECT_ATTACK_DOWN_2 == EVASION

EnemyMoveSlotUnusable:
; c = move slot (0-3). Return carry if it's empty, out of PP or disabled.
; Preserves bc.
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .unusable
	ld hl, wEnemyMonPP
	add hl, bc
	ld a, [hl]
	and PP_MASK
	jr z, .unusable
	ld a, [wEnemyDisableCount]
	swap a
	and $f
	dec a ; disabled slot, or $ff
	cp c
	jr z, .unusable
	and a
	ret

.unusable
	scf
	ret

EnemyMoveSlotHasNoEffect:
; c = move slot (0-3). Return carry if the enemy's move there is damaging and
; can't affect the player. Loads the move into wEnemyMoveStruct.
; Preserves bc.
	push bc
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	ld de, wEnemyMoveStruct
	call AILoadMoveStruct
	pop bc

; the moves Ultimate blocks fail on an Ultimate player mon (Haze and Perish
; Song would only hit the enemy's own mon); status moves aimed at a Magic
; Bounce player mon bounce back
	newfarcall AI_UltimateBlocksMove ; engine/abilities/ultimate.asm
	ret c

; Attract and Taunt don't affect an Oblivious player mon
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_ATTRACT
	jr z, .check_oblivious
	cp EFFECT_TAUNT
	jr nz, .not_oblivious
.check_oblivious
	ld a, [wBattleMonSpecies]
	newfarcall IsObliviousSpecies
	ret c

.not_oblivious
; powder moves don't affect an Overcoat player mon
	ld a, [wEnemyMoveStruct + MOVE_ANIM]
	newfarcall IsOvercoatBlockedMove
	jr nc, .not_overcoat
	ld a, [wBattleMonSpecies]
	newfarcall IsOvercoatSpecies
	ret c

.not_overcoat
; status moves aren't stopped by type (like AI_Types)
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	ret z

; type immunity; BattleCheckTypeMatchup skips the immunities listed after
; its Foresight marker (Ghost vs Normal/Fighting) when the player is identified
	push bc
	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	farcall BattleCheckTypeMatchup
	pop af
	ldh [hBattleTurn], a
	pop bc
	ld a, [wTypeMatchup]
	and a
	jr z, .no_effect

; ability immunity (Levitate, Waterproof, Flame Ward, Grounded, Immunity)
	push bc
	ld a, [wEnemyMoveStruct + MOVE_TYPE]
	and TYPE_MASK
	ld b, a
	farcall AI_IsPlayerImmuneByAbility
	pop bc
	ret

.no_effect
	scf
	ret
