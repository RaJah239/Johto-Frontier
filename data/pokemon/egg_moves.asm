SECTION "Egg Moves", ROMX

EggMoves_EarlierSame::
; HL = egg move list start (in this bank), BC = target move word, E = earlier count (>= 1).
; Carry if an earlier entry before $ffff has move word BC.
.loop
	ld a, [hli] ; move lo
	ld d, a
	ld a, [hli] ; move hi
	cp b
	jr z, .check_lo
	and d
	inc a
	jr z, .none ; $ffff terminator
.next
	dec e
	jr nz, .loop
.none
	and a
	ret
.check_lo
	ld a, d
	cp c
	jr nz, .check_end
	and b
	inc a
	jr z, .none
	scf
	ret
.check_end
	ld a, b
	and d
	inc a
	jr z, .none
	jr .next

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
