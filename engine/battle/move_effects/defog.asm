BattleCommand_Defog:
; clear weather
    ld a, 1
	ld [wWeatherCount], a

; clear every screen, Mist, Safeguard and hazard on both sides, with their counters
	assert wEnemyScreens == wPlayerScreens + 1
	assert wPlayerSafeguardCount == wEnemyScreens + 1
	assert wEnemyReflectCount == wPlayerSafeguardCount + 7
	ld hl, wPlayerScreens
	ld b, wEnemyReflectCount - wPlayerScreens + 1
	xor a
.clear
	ld [hli], a
	dec b
	jr nz, .clear

; finish move
    farcall AnimateCurrentMove
	ld hl, ClearFieldText
	jmp StdBattleTextbox
