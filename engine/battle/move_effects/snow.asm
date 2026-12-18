BattleCommand_StartSnow:
; start snow

	ld a, [wBattleWeather]
	cp WEATHER_SNOW
	jr z, .failed

	ld a, WEATHER_SNOW
	ld [wBattleWeather], a
	call GetWeatherMoveDuration
	ld [wWeatherCount], a
	farcall AnimateCurrentMove
	farcall RefreshBattleTint
	ld hl, ItStartedToSnowText
	call StdBattleTextbox
	farjp SnowCloakCheck

.failed
	farcall AnimateFailedMove
	farjp PrintButItFailed
