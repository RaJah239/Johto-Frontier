; Reward cooldowns (design: CLOCK_ANALYSIS.md).
;
; The time source is the raw RTC (hRTC*), never the game clock (wStart* offset),
; so changing the weekday, hour or minute cannot reset, shorten or extend a cooldown.
;
; A cooldown is a 3-byte record at wCooldowns + COOLDOWN_SIZE * slot:
;	bytes 0-1, byte 2 bits 0-1: the minute (0 to REWARD_CYCLE - 1) it ends
;	byte 2 bit 7: COOLDOWN_ACTIVE
; All zero means no cooldown, so a new game needs no initialisation. An expiry is
; rounded up to a whole minute, so a reward is never available early.
; "On cooldown" means 0 < (expiry - now) mod REWARD_CYCLE <= COOLDOWN_MAX_REMAINING.
; Anything else (expired, invalid, or the RTC set back) is available, and a stale
; record is cleared, so a cooldown can never lock a reward for more than a day.

GetRewardMinute:
; out: b:hl = the current minute of the REWARD_CYCLE minute cycle, rounded down
	call GetClock
	ld hl, 0
	ld b, h
	ldh a, [hRTCDayLo]
	ld de, 24 * 60
	call RewardMinute_MultiplyAdd
	ldh a, [hRTCHours]
	ld de, 60
	call RewardMinute_MultiplyAdd
	ldh a, [hRTCMinutes]
	ld e, a
	ld d, 0
	add hl, de
	ret nc
	inc b
	; fallthrough

ReduceRewardMinute:
; b:hl %= REWARD_CYCLE
	ld a, l
	sub LOW(REWARD_CYCLE)
	ld e, a
	ld a, h
	sbc HIGH(REWARD_CYCLE)
	ld d, a
	ld a, b
	sbc REWARD_CYCLE >> 16
	ret c
	ld b, a
	ld h, d
	ld l, e
	jr ReduceRewardMinute

RewardMinute_MultiplyAdd:
; b:hl += a * de
	and a
	ret z
.loop
	add hl, de
	jr nc, .next
	inc b
.next
	dec a
	jr nz, .loop
	ret

GetCooldownPointer:
; a = slot -> hl = its record. Preserves bc and de.
	push bc
	ld hl, wCooldowns
	cp COOLDOWN_TABLE1_SLOTS
	jr c, .got_table
	sub COOLDOWN_TABLE1_SLOTS
	ld hl, wCooldowns2
	cp COOLDOWN_TABLE2_SLOTS
	jr c, .got_table
	sub COOLDOWN_TABLE2_SLOTS
	ld hl, wCooldowns3
.got_table
	ld c, a
	add a
	add c
	ld c, a
	ld b, 0
	add hl, bc
	pop bc
	ret

StartCooldown::
; a = slot. Call when the reward is actually handed over.
	push af
	call GetRewardMinute
	ldh a, [hRTCSeconds]
	and a
	ld de, COOLDOWN_MINUTES
	jr z, .add
	inc de ; round the start up to the next whole minute
.add
	add hl, de
	jr nc, .reduce
	inc b
.reduce
	call ReduceRewardMinute
	ld e, l
	ld d, h
	pop af
	call GetCooldownPointer
	ld a, e
	ld [hli], a
	ld a, d
	ld [hli], a
	ld a, b
	or COOLDOWN_ACTIVE
	ld [hl], a
	ret

CheckCooldown::
; a = slot
; out: carry set if still on cooldown, with hl = minutes left (1 to
; COOLDOWN_MAX_REMAINING). Carry clear if the reward is available.
	push af
	call GetRewardMinute
	ld e, l
	ld d, h
	pop af
	push af
	call GetCooldownPointer
	ld a, [hli]
	sub e
	ld e, a
	ld a, [hli]
	sbc d
	ld d, a
	ld a, [hl]
	ld c, a
	and COOLDOWN_EXPIRY_HIGH_MASK
	sbc b
	ld b, a
	ld h, d
	ld l, e
	jr nc, .positive
	ld de, REWARD_CYCLE & $ffff
	add hl, de
	ld a, b
	adc REWARD_CYCLE >> 16
	ld b, a
.positive
	bit COOLDOWN_ACTIVE_F, c
	jr z, .available
	ld a, c
	and COOLDOWN_RESERVED_MASK
	jr nz, .clear
	ld a, b
	and a
	jr nz, .clear
	ld a, h
	cp HIGH(COOLDOWN_MAX_REMAINING + 1)
	jr c, .in_range
	jr nz, .clear
	ld a, l
	cp LOW(COOLDOWN_MAX_REMAINING + 1)
	jr nc, .clear
.in_range
	ld a, h
	or l
	jr z, .clear
	pop de
	scf
	ret

.clear
	pop af
	call GetCooldownPointer
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	and a
	ret

.available
	pop de
	and a
	ret

StoreRawDay::
; [hl] = the raw RTC day. Day care experience and the Pokerus tick count days on
; the raw RTC, so moving the game clock cannot make days pass (or un-pass).
	call GetClock
	ldh a, [hRTCDayLo]
	ld [hl], a
	ret

RawDaysSince::
; a = whole raw RTC days since the day stored at [hl] (0-139); stores today.
; hRTC* is fresh: UpdateTime runs every overworld frame, before CheckTimeEvents.
	ldh a, [hRTCDayLo]
	ld c, a
	sub [hl]
	jr nc, .stored
	add 140
.stored
	ld [hl], c
	ret

SweepCooldowns::
; Clear every expired or invalid record. Run when loading and saving, so a stale
; record cannot come back to life when the RTC cycle wraps.
	ld a, NUM_COOLDOWN_SLOTS
.loop
	dec a
	push af
	call CheckCooldown
	pop af
	and a
	jr nz, .loop
	ret

IsSwarmActive::
; out: carry set while the swarm's 24 hour cooldown is running. Preserves bc and de.
	push bc
	push de
	ld a, COOLDOWN_SWARM
	call CheckCooldown
	pop de
	pop bc
	ret

CheckCooldownScript::
; wScriptVar = slot in; out: wScriptVar = TRUE if on cooldown (the time left is
; stored for CooldownRemainingText), FALSE if the reward is available.
	ld a, [wScriptVar]
	call CheckCooldown
	jr nc, .available
	ld de, COOLDOWN_MINUTES
	ld a, h
	cp d
	jr c, .split
	jr nz, .clamp
	ld a, l
	cp e
	jr c, .split
	jr z, .split
.clamp
	ld h, d
	ld l, e
.split
	ld c, 0
	ld de, -60
.hours
	ld a, h
	and a
	jr nz, .subtract
	ld a, l
	cp 60
	jr c, .store
.subtract
	add hl, de
	inc c
	jr .hours

.store
	ld a, c
	ld [wStringBuffer2], a
	ld a, l
	ld [wStringBuffer2 + 1], a
	ld a, TRUE
	ld [wScriptVar], a
	ret

.available
	xor a
	ld [wScriptVar], a
	ret

StartCooldownScript::
; wScriptVar = slot
	ld a, [wScriptVar]
	jmp StartCooldown

ClearCooldownScript::
; wScriptVar = slot
	ld a, [wScriptVar]
	call GetCooldownPointer
	xor a
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ret

; Fruit trees and Ilex Forest mushrooms share COOLDOWN_FRUIT_TREES: the first pick
; starts it, and once it ends every one of them grows back.
DEF FIRST_REGROW_EVENT EQU EVENT_ILEX_FOREST_TINY_MUSHROOM1
DEF LAST_REGROW_EVENT  EQU EVENT_ROUTE_20_APRICORN_2
DEF NUM_REGROW_EVENTS  EQU LAST_REGROW_EVENT - FIRST_REGROW_EVENT + 1
	assert NUM_REGROW_EVENTS <= 256

StartRegrowCooldown::
; Start the cooldown unless it is running, so later picks never delay the regrowth.
	ld a, COOLDOWN_FRUIT_TREES
	call CheckCooldown
	ret c
	ld a, COOLDOWN_FRUIT_TREES
	jmp StartCooldown

RegrowItemsIfReady::
; Unless the cooldown is running, clear every tree and mushroom flag.
; out: carry set while the cooldown is running
	ld a, COOLDOWN_FRUIT_TREES
	call CheckCooldown
	ret c
	ld de, FIRST_REGROW_EVENT
	ld c, LOW(NUM_REGROW_EVENTS)
.loop
	push bc
	push de
	ld b, RESET_FLAG
	call EventFlagAction
	pop de
	pop bc
	inc de
	dec c
	jr nz, .loop
	and a
	ret

RegrowItemsScript::
; out: wScriptVar = TRUE while the cooldown is running (the time left is stored for
; CooldownRemainingText), FALSE once everything has grown back.
	call RegrowItemsIfReady
	ld a, COOLDOWN_FRUIT_TREES
	ld [wScriptVar], a
	jr c, CheckCooldownScript
	xor a
	ld [wScriptVar], a
	ret

RegrowMapObjects::
; Continue keeps the saved objects, so show the trees and mushrooms on this map
; that grew back while the game was off. Warps and connections reload them anyway.
	call RegrowItemsIfReady
	ret c
	ld a, 1 ; skip the player
.loop
	push af
	call GetMapObject
	ld hl, MAPOBJECT_OBJECT_STRUCT_ID
	add hl, bc
	ld a, [hl]
	cp -1
	jr nz, .next ; already shown
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	ld a, [hli]
	sub LOW(FIRST_REGROW_EVENT)
	ld e, a
	ld a, [hl]
	sbc HIGH(FIRST_REGROW_EVENT)
	jr nz, .next
	ld a, e
	cp NUM_REGROW_EVENTS
	jr nc, .next
	ld hl, MAPOBJECT_Y_COORD
	add hl, bc
	ld a, [wPlayerMapY]
	cp [hl]
	jr nz, .show
	inc hl ; MAPOBJECT_X_COORD
	ld a, [wPlayerMapX]
	cp [hl]
	jr z, .next ; never on top of the player
.show
	pop af
	push af
	call UnmaskCopyMapObjectStruct
.next
	pop af
	inc a
	cp NUM_OBJECTS
	jr nz, .loop
	ret
	assert MAPOBJECT_X_COORD == MAPOBJECT_Y_COORD + 1

CooldownRemainingText::
	text "Cooldown timer:"
	line "@"
	text_decimal wStringBuffer2, 1, 2
	text " hrs @"
	text_decimal wStringBuffer2 + 1, 1, 2
	text " mins."
	done
