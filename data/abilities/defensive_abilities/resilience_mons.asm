; List of all Pokemon whose stats can't be dropped by the opponent

; (one list for both the battle and the AI: engine/battle/effect_commands.asm includes it
; as ResiliencePokemon, engine/battle/ai/ability_lists.asm as ResiliencePokemon_AI)

	dw AFLAG_Resilience ; (the AI's cache: engine/battle/ai/ability_flags.asm)
;	dw TENTACOOL
;	dw TENTACRUEL
    dw METAGROSS
    dw -1 ; end
