BattleCommand_ClearHazards:
; clear all hazards
	ldh a, [hBattleTurn]
	and a
	ld a, [wPlayerScreens]
	jr z, .got_screens
	ld a, [wEnemyScreens]
.got_screens
	and 1 << SCREENS_SPIKES | 1 << SCREENS_STEALTH_ROCK | 1 << SCREENS_TOXIC_SPIKES | 1 << SCREENS_STICKY_WEB
	push af ; nz: hazards on the user's side
    ld hl, wPlayerScreens
    res SCREENS_SPIKES, [hl]
	res SCREENS_STEALTH_ROCK, [hl]
	res SCREENS_TOXIC_SPIKES, [hl]
	res SCREENS_STICKY_WEB, [hl]
    ld hl, wEnemyScreens
    res SCREENS_SPIKES, [hl]
	res SCREENS_STEALTH_ROCK, [hl]
	res SCREENS_TOXIC_SPIKES, [hl]
	res SCREENS_STICKY_WEB, [hl]

	ld a, BATTLE_VARS_SUBSTATUS4
	call GetBattleVarAddr
	bit SUBSTATUS_LEECH_SEED, [hl]
	jr z, .not_leeched
	res SUBSTATUS_LEECH_SEED, [hl]
	ld hl, ShedLeechSeedText
	call StdBattleTextbox

.not_leeched
	pop af
	ld hl, BlewSpikesText
	call nz, StdBattleTextbox

	ld de, wPlayerWrapCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_wrap
	ld de, wEnemyWrapCount
.got_wrap
	ld a, [de]
	and a
	ret z
	xor a
	ld [de], a
	ld hl, ReleasedByText
	jmp StdBattleTextbox
