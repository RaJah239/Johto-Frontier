; List of all Pokemon that are immune to residual damage

; Note:
; This list must also be apart of SpikesImmunePokemon in
; data/residual_damage/spike_immune_mons.asm

MagicGuardPokemon::
	dw AFLAG_MagicGuard ; (the AI's cache: engine/battle/ai/ability_flags.asm)
;	dw CLEFAIRY
;	dw CLEFABLE
    dw -1 ; end
