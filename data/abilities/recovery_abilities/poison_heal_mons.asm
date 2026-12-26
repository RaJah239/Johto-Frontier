; List of all Pokemon that heal instead of losing HP when poisoned
; (PoisonHeal in engine/abilities/turn_end_abilities.asm)

PoisonHealPokemon:
    dw AFLAG_PoisonHeal ; (the AI's cache: engine/battle/ai/ability_flags.asm)
    dw -1 ; end
