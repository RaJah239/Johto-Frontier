; AI_FINAL_ATTACK discourages these moves when the player can KO the AI Pokemon
; This does not include most stat increasing moves as they
; are handled in AI_Smart

StallMoves:
	dw LEER
	dw GROWL
	dw DISABLE
	dw COUNTER
	dw LEECH_SEED
	dw GROWTH
	dw HONE_CLAWS
	dw AGILITY
	dw SCREECH
	dw HARDEN
	dw DEFENSE_CURL
	dw LIGHT_SCREEN
	dw HAZE
	dw REFLECT
	dw FOCUS_ENERGY
	dw AMNESIA
	dw TRANSFORM
	dw SPLASH
	dw SUBSTITUTE
	dw -1 ; end
