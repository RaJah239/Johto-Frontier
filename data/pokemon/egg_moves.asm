SECTION "Egg Moves", ROMX

; All instances of Charm, Steel Wing, Sweet Scent, and Lovely Kiss were
; removed from egg move lists in Crystal.
; Sweet Scent and Steel Wing were redundant since they're TMs, and
; Charm and Lovely Kiss were unobtainable.

; Staryu's egg moves were removed in Crystal, because Staryu is genderless
; and can only breed with Ditto.

; Each list is 16-bit move indexes (dw), ending with -1.

INCLUDE "data/pokemon/egg_move_pointers.asm"

GetEggMovesPointer::
; in: a = species ID; out: hl = its egg move list in this bank, found by
; the species' 16-bit index; preserves bc, de
; From other banks, call with newfarcall.
	push de
	push bc
	ld de, EggMovePointers
	ld bc, 2
	call GetSpeciesTableEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc
	pop de
	ret

NoEggMoves:
	dw -1 ; end

QuilavaEggMoves:
TyphlosionEggMoves:
	dw EXTREMESPEED
	dw FIRE_SPIN
	dw FLARE_BLITZ
	dw PLAY_ROUGH
	dw PURSUIT
	dw THRASH
	dw -1 ; end

BulbasaurEggMoves:
	dw LIGHT_SCREEN
	dw SAFEGUARD
	dw -1 ; end

CharmanderEggMoves:
	dw ANCIENTPOWER
	dw ROCK_SLIDE
	dw BITE
	dw OUTRAGE
	dw DRAGON_PULSE
	dw -1 ; end

SquirtleEggMoves:
	dw MIRROR_COAT
	dw HAZE
	dw MIST
	dw CONFUSION
	dw FORESIGHT
	dw DRAGON_PULSE
	dw AQUA_JET
	dw -1 ; end

PidgeyEggMoves:
	dw PURSUIT
	dw FORESIGHT
	dw AIR_SLASH
	dw -1 ; end

ZubatEggMoves:
	dw QUICK_ATTACK
	dw PURSUIT
	dw GUST
	dw NASTY_PLOT
	dw HEX
	dw ZEN_HEADBUTT
	dw -1 ; end

PoliwagEggMoves:
	dw MIST
	dw SPLASH
	dw BUBBLEBEAM
	dw HAZE
	dw -1 ; end

AbraEggMoves:
	dw LIGHT_SCREEN
	dw ENCORE
	dw BARRIER
	dw NASTY_PLOT
	dw -1 ; end

MachopEggMoves:
	dw LIGHT_SCREEN
	dw BULK_UP
	dw ENCORE
	dw -1 ; end

GastlyEggMoves:
	dw HAZE
	dw WILL_O_WISP
	dw -1 ; end

HorseaEggMoves:
	dw AURORA_BEAM
	dw DISABLE
	dw SPLASH
	dw DRAGON_RAGE
	dw SIGNAL_BEAM
	dw -1 ; end

ChikoritaEggMoves:
	dw VINE_WHIP
	dw LEECH_SEED
	dw COUNTER
	dw ANCIENTPOWER
	dw SWORDS_DANCE
	dw -1 ; end

CyndaquilEggMoves:
	dw FURY_STRIKES
	dw QUICK_ATTACK
	dw THRASH
	dw FORESIGHT
	dw -1 ; end

TotodileEggMoves:
	dw CRUNCH
	dw THRASH
	dw HYDRO_PUMP
	dw ANCIENTPOWER
	dw ROCK_SLIDE
	dw AQUA_JET
	dw -1 ; end

MareepEggMoves:
	dw THUNDERBOLT
	dw BODY_SLAM
	dw SAFEGUARD
	dw SCREECH
	dw REFLECT
	dw DRAGON_PULSE
	dw -1 ; end

MurkrowEggMoves:
	dw DRILL_PECK
	dw QUICK_ATTACK
	dw WING_ATTACK
	dw HURRICANE
	dw -1 ; end

SwinubEggMoves:
	dw BITE
	dw BODY_SLAM
	dw ROCK_SLIDE
	dw ANCIENTPOWER
	dw -1 ; end

LarvitarEggMoves:
	dw PURSUIT
	dw STOMP
	dw OUTRAGE
	dw FOCUS_ENERGY
	dw ANCIENTPOWER
	dw IRON_BASH
	dw -1 ; end

DratiniEggMoves:
	dw LIGHT_SCREEN
	dw MIST
	dw HAZE
	dw SUPERSONIC
	dw DRAGON_PULSE
	dw AQUA_JET
	dw -1 ; end
