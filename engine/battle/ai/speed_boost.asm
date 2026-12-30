AI_UseSpeedBoostBeforeKO:
; Called from NormalizeAIMoveScores after the scoring layers.
; If the enemy can KO the player's mon this turn but is slower, survives the
; player's hit this turn, and has a usable move that raises its Speed enough
; to outspeed the player's mon, make that move the clear pick. It boosts now
; and KOs next turn, and stays faster than whatever the player sends in next.
; Speed boosters: Agility, Shell Smash, Fury Drive (+2), Dragon Dance, Quiver
; Dance, Mystic Dance, Flame Charge (+1).
; Weather moves count too: Rain Dance / Sunny Day / Sandstorm / Snow when the
; enemy has Swift Swim / Chlorophyll / Sand Rush / Slush Rush and doubling its
; Speed makes it faster (see AI_WeatherMoveHelps).
; Exception: if a priority move (e.g. ExtremeSpeed) KOs right now even at its
; lowest roll, that move is picked instead.

	; locked into one move (choice item or Encore): nothing to choose
	ld a, [wEnemySubStatus5]
	bit SUBSTATUS_ENCORED, a
	ret nz

	; must be able to KO the player's mon now...
	farcall CanAIKO
	ret nc
	; ...while being slower...
	farcall DoesAIOutSpeedPlayer
	ret c
	; a priority move that KOs right now beats boosting (and beats being hit
	; first): use it
	call AI_HasPriorityKO
	jr nc, .no_priority_ko
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	ld [hl], $e0
	ret

.no_priority_ko
	; ...and survive the player's hit while boosting
	farcall CanPlayerKO
	ret c

	ld c, 0 ; move slot
.loop
	ld a, c
	cp NUM_MOVES
	ret z
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	ret z ; no more moves

	; skip disabled moves and moves with no PP
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .next
	ld hl, wEnemyMonPP
	ld a, l
	add c
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and PP_MASK
	jr z, .next

	; how many Speed stages does it add?
	ld a, b
	farcall MoveData_GetEffect
	; no status move while Taunted or holding an Assault Vest
	cp EFFECT_SPEED_UP_HIT
	jr z, .usable
	ld d, a
	farcall MSim_StatusMovesBlocked
	jr c, .next
	ld a, d
.usable
	; a weather move that turns on the enemy's weather speed ability?
	call AI_WeatherMoveHelps
	jr c, .pick
	ld b, 2
	cp EFFECT_SPEED_UP_2
	jr z, .speed_move
	cp EFFECT_FURY_DRIVE
	jr z, .speed_move
	ld b, 1
	cp EFFECT_SPEED_UP
	jr z, .speed_move
	cp EFFECT_SPEED_UP_HIT
	jr z, .speed_move
	cp EFFECT_DRAGON_DANCE
	jr z, .speed_move
	cp EFFECT_MYSTIC_DANCE
	jr z, .speed_move
	cp EFFECT_QUIVER_DANCE
	jr nz, .next

.speed_move
	push bc
	call AI_FasterAfterSpeedBoost
	pop bc
	jr nc, .next

.pick
	; boost first: the lowest score there is (NormalizeAIMoveScores reads
	; $e0 as -32)
	ld hl, wEnemyAIMoveScores
	ld b, 0
	add hl, bc
	ld [hl], $e0
	ret

.next
	inc c
	jr .loop

AI_HasPriorityKO:
; Return carry and the move slot in c if the enemy has a usable damaging move
; with above-normal priority (GetMovePriority, e.g. ExtremeSpeed) that KOs
; the player's mon even at its lowest damage roll (CanAIMoveKO).
	ld c, 0 ; move slot
.loop
	ld a, c
	cp NUM_MOVES
	jr z, .no
	ld hl, wEnemyMonMoves
	ld b, 0
	add hl, bc
	ld a, [hl]
	and a
	jr z, .no

	; skip disabled moves and moves with no PP
	ld b, a
	ld a, [wEnemyDisabledMove]
	cp b
	jr z, .next
	ld hl, wEnemyMonPP
	ld a, l
	add c
	ld l, a
	adc h
	sub l
	ld h, a
	ld a, [hl]
	and PP_MASK
	jr z, .next

	; priority above normal?
	push bc
	farcall GetEnemyMovePriority_Far
	ld a, b
	pop bc
	cp BASE_PRIORITY + 1
	jr c, .next

	; does it KO at its lowest roll?
	push bc
	ld a, b
	ld de, wEnemyMoveStruct
	call AILoadMoveStruct
	ld a, [wEnemyMoveStruct + MOVE_POWER]
	and a
	jr z, .pop_next
	farcall CanAIMoveKO
	jr c, .pop_yes
.pop_next
	pop bc
.next
	inc c
	jr .loop

.pop_yes
	pop bc
	scf
	ret

.no
	and a
	ret

AI_FasterAfterSpeedBoost:
; b = Speed stages the move adds. Return carry if, with those stages, the
; enemy would outspeed the player's mon (DoesAIOutSpeedPlayer). Uses the
; engine's own stat calculation and restores everything afterwards. (Not with
; Contrary: they lower it.)
	push bc
	ld a, [wEnemyMonSpecies]
	farcall IsContrarySpecies
	pop bc
	ccf
	ret nc
	ld a, [wEnemySpdLevel]
	cp MAX_STAT_LEVEL
	ret nc ; already maxed (carry is clear)
	push af
	add b
	cp MAX_STAT_LEVEL + 1
	jr c, .got_level
	ld a, MAX_STAT_LEVEL
.got_level
	ld [wEnemySpdLevel], a

	; save the enemy's current battle stats
	ld hl, wEnemyMonAttack
	ld b, NUM_BATTLE_STATS
.save
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld e, a
	push de
	dec b
	jr nz, .save

	ldh a, [hBattleTurn]
	push af
	ld a, 1
	ldh [hBattleTurn], a
	farcall CalcEnemyStats
	farcall DoesAIOutSpeedPlayer
	ld a, 0 ; no-optimize a = 0 (flags used)
	rla
	ld c, a ; 1 if faster
	pop af
	ldh [hBattleTurn], a

	; restore them
	ld hl, wEnemyMonAttack + NUM_BATTLE_STATS * 2 - 1
	ld b, NUM_BATTLE_STATS
.restore
	pop de
	ld a, e
	ld [hld], a
	ld a, d
	ld [hld], a
	dec b
	jr nz, .restore

	pop af
	ld [wEnemySpdLevel], a
	ld a, c
	rra
	ret

AI_WeatherMoveHelps:
; a = move effect. Return carry if it's a weather move whose weather turns on
; the enemy's weather speed ability (Rain Dance + Swift Swim, Sunny Day +
; Chlorophyll, Sandstorm + Sand Rush, Snow + Slush Rush), that makes it faster
; than the player's mon (DoesAIOutSpeedPlayer) from next turn, and it can still KO
; the player's mon in that weather.
; Preserves a and bc.
	push bc
	push af
	call .check
	jr c, .yes
	pop af
	pop bc
	and a
	ret

.yes
	pop af
	pop bc
	scf
	ret

.check
	ld b, WEATHER_RAIN
	cp EFFECT_RAIN_DANCE
	jr z, .got_weather
	ld b, WEATHER_SUN
	cp EFFECT_SUNNY_DAY
	jr z, .got_weather
	ld b, WEATHER_SANDSTORM
	cp EFFECT_SANDSTORM
	jr z, .got_weather
	ld b, WEATHER_SNOW
	cp EFFECT_SNOW
	jr z, .got_weather
.no
	and a
	ret

.got_weather
	ld a, [wBattleWeather]
	cp b
	jr z, .no ; already up
	ld c, a
	ld a, b
	ld [wBattleWeather], a
	push bc
	ld a, [wEnemyMonSpecies]
	farcall HasWeatherSpeed
	jr nc, .checked
	farcall DoesAIOutSpeedPlayer
	jr nc, .checked
	; still a KO once the weather changes? (rain / sun change damage)
	farcall CanAIKO
.checked
	pop bc ; flags untouched
	ld a, c
	ld [wBattleWeather], a
	ret

AI_SpeedBoostProtects:
; Carry if the enemy's mon has Speed Boost, is slower than the player's now,
; and one boost (at the end of this turn) makes it faster. Preserves hl.
	ld a, [wEnemyMonSpecies]
	farcall IsSpeedBoostSpecies ; engine/abilities/turn_end_abilities.asm
	ret nc
	push hl
	farcall DoesAIOutSpeedPlayer
	jr c, .no
	ld b, 1
	call AI_FasterAfterSpeedBoost
	pop hl
	ret
.no
	pop hl
	and a
	ret
