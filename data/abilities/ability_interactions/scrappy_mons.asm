; List of all Pokemon whose Normal and Fighting moves hit Ghost types and
; that aren't affected by Intimidate (engine/abilities/scrappy.asm)

ScrappyPokemon:
    dw AFLAG_Scrappy ; (the AI's cache: engine/battle/ai/ability_flags.asm)
    dw -1 ; end
