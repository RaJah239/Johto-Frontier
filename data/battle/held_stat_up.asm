HeldStatUpItems: ; at the end of a turn the holder started
	dbw HELD_ACCURACY_UP,   BattleCommand_AccuracyUp
	db -1 ; end

HeldPinchStatUpItems: ; as soon as the holder is at 1/3 max HP or less
	dbw HELD_SPEED_UP,      BattleCommand_SpeedUp
	db -1 ; end

HeldWeatherItems:
	dbw HELD_SET_RAIN,		BattleCommand_ItemRain
	dbw HELD_SET_SUN,       BattleCommand_ItemSun
	dbw HELD_SET_SAND, 		BattleCommand_ItemSandstorm
	dbw HELD_SET_SNOW, 		BattleCommand_ItemSnow
	db -1 ; end
