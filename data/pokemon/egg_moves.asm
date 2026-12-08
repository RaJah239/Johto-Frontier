SECTION "Egg Moves", ROMX

; All instances of Charm, Steel Wing, Sweet Scent, and Lovely Kiss were
; removed from egg move lists in Crystal.
; Sweet Scent and Steel Wing were redundant since they're TMs, and
; Charm and Lovely Kiss were unobtainable.

; Staryu's egg moves were removed in Crystal, because Staryu is genderless
; and can only breed with Ditto.

INCLUDE "data/pokemon/egg_move_pointers.asm"

NoEggMoves::
	dw -1 ; end

QuilavaEggMoves:
TyphlosionEggMoves:
	dw EXTREMESPEED
	dw FIRE_SPIN
IF DEF(SPECIES_FIXTURES)
	; Extended words (fixtures only) between static moves.
	dw 255
	dw 256
	dw 4095
ENDC
	dw FLARE_BLITZ
	dw PLAY_ROUGH
	dw PURSUIT
	dw THRASH
	dw -1 ; end
