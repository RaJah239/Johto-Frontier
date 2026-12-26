; List of all Pokemon that hurt the foe that hits them with a contact move
; damage received is 1/8 of max health

; (one list for both the battle and the AI: engine/battle/contact_recoil.asm includes it
; as RoughSkinPokemon, engine/battle/ai/ability_lists.asm as RoughSkinPokemon_AI)
	dw AFLAG_RoughSkin ; (the AI's cache: engine/battle/ai/ability_flags.asm)
;   dw GARCHOMP
    dw -1 ; end
