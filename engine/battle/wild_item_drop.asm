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
; or PC if the bag is full
; called via farcall from TryDropWildItem (home bank)
	ld a, [wEnemyMonItem]
	and a                         ; NO_ITEM = 0
	ret z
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
	ld hl, BattleText_WildItemDropFull ; bag and PC both full — notify
	jmp StdBattleTextbox

.got_bag:
	ld hl, BattleText_WildItemDropBag
	jmp StdBattleTextbox

.got_pc:
	ld hl, BattleText_WildItemDropPC
	jmp StdBattleTextbox
