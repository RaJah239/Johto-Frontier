; List of all Pokemon whose moves ignore the target's Levitate, Sturdy,
; Unaware, Multiscale, Flame Ward, Grounded, Waterproof, Immunity, Thick Fat,
; Pillow Fort and Chrysalis Hide (engine/abilities/mold_breaker.asm)

MoldBreakerPokemon:
    dw AFLAG_MoldBreaker ; (the AI's cache: engine/battle/ai/ability_flags.asm)
    dw HAXORUS
    dw -1 ; end
