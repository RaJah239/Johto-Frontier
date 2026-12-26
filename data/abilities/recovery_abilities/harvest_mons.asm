; List of all Pokemon that may regrow the Berry they used at the end of each
; turn (engine/abilities/turn_end_abilities.asm)

HarvestPokemon:
    dw AFLAG_Harvest ; (the AI's cache: engine/battle/ai/ability_flags.asm)
    dw -1 ; end
