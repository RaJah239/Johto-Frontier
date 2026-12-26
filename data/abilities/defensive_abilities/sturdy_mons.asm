; List of all Pokemon when at full HP,
; survives one hit with at least 1 HP.

; (one list for both the battle and the AI: engine/battle/effect_commands.asm includes it
; as SturdyPokemon, engine/battle/ai/ability_lists.asm as SturdyPokemon_AI)

	dw AFLAG_Sturdy ; (the AI's cache: engine/battle/ai/ability_flags.asm)
;	dw MAGNETON
;	dw MAGNEZONE
;	dw ONIX
;	dw STEELIX
;	dw SUDOWOODO
;	dw SHUCKLE
;	dw SKARMORY
;	dw DONPHAN
    dw -1 ; end
