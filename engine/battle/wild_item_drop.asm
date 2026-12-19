_RollWildHeldItem::
; Rolls the item a wild Pokemon carries at the start of battle.
; Result written directly to wEnemyMonItem (farcall doesn't preserve a).
; Odds: 89% NO_ITEM / 10% Item1 (common) / 1% Item2 (rare).
	call BattleRandom
	cp 1 percent + 1
	ld a, [wBaseItem2]
	jr c, .done         ; 1%: Item2
	call BattleRandom
	cp 10 percent + 1
	ld a, [wBaseItem1]
	jr c, .done
	xor a               ; NO_ITEM
.done:
	ld [wEnemyMonItem], a
	ret

_TryDropWildItemCore::
; wild #mon held an item gets added to the player's bag
; or PC if the bag is full, followed by the Pickup Loot mod roll.
; called via farcall from TryDropWildItem (home bank)
	ld a, [wEnemyMonItem]
	and a                         ; NO_ITEM = 0
	jr z, _TryPickupLoot
	ld de, WildItemDropTexts
	call _GiveWildBattleItem
	; fallthrough

_TryPickupLoot::
; Pickup Loot mod: 10% chance to pick up a bonus item after knocking out a wild #mon.
	ld a, MOD_PICKUP_LOOT
	newfarcall CheckMod
	ret z
	ld a, 10
	call RandomRange
	and a
	ret nz
	ld a, PICKUP_LOOT_COUNT
	call RandomRange
	ld e, a
	ld d, 0
	ld hl, PickupLootItems
	add hl, de
	ld a, [hl]
	ld de, PickupLootTexts
	; fallthrough

_GiveWildBattleItem:
; Give item a to the player's bag (or PC if full) and show the matching
; textbox from 3-entry table de (bag, pc, full).
	push de
	ld [wCurItem], a
	ld [wNamedObjectIndex], a
	call GetItemName              ; puts item name into wStringBuffer1
	ld a, 1
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem              ; try bag first
	jr c, .got_bag
	ld hl, wNumPCItems
	call ReceiveItem              ; bag full — try PC
	jr c, .got_pc
	pop hl
	inc hl
	inc hl
	inc hl
	inc hl
	jr .show_text

.got_pc:
	pop hl
	inc hl
	inc hl
	jr .show_text

.got_bag:
	pop hl
.show_text:
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp StdBattleTextbox

WildItemDropTexts:
	dw BattleText_WildItemDropBag
	dw BattleText_WildItemDropPC
	dw BattleText_WildItemDropFull

PickupLootTexts:
	dw BattleText_PickupLootBag
	dw BattleText_PickupLootPC
	dw BattleText_PickupLootFull

; Uniform pool of items for the Pickup Loot mod.
; Supports 1 to 255 entries (limited by 8-bit RandomRange).
PickupLootItems::
	db POTION
	db SUPER_POTION
	db HYPER_POTION
	db GREAT_BALL
	db ULTRA_BALL
	db REPEL
	db SUPER_REPEL
	db FULL_HEAL
	db REVIVE
	db NUGGET
	db RARE_CANDY
	db PP_UP
DEF PICKUP_LOOT_COUNT EQU @ - PickupLootItems
	assert PICKUP_LOOT_COUNT >= 1 && PICKUP_LOOT_COUNT <= 255
