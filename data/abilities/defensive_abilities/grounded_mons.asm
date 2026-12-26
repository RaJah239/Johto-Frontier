; List of all Pokemon that are unaffected
; by electric attacks

; (one list for both the battle and the AI: engine/abilities/defensive_abilities.asm includes it
; as GroundedPokemon, engine/battle/ai/ability_lists.asm as GroundedPokemon_AI)

	dw AFLAG_Grounded ; (the AI's cache: engine/battle/ai/ability_flags.asm)
;	dw CHINCHOU
;	dw LANTURN
;	dw RAIKOU
	dw JOLTEON
	dw -1 ; end
