; Wild area special moves.
; When a wild Pokemon matching an entry's area (landmark) and species is
; encountered, the special move is placed as the last move in its moveset.
;
; Format:
;   db LANDMARK_*
;   dw SPECIES, MOVE (16-bit indexes)
;   ...
;   db -1 ; end
;
; Limitations:
; - Matches by Pokegear landmark (LANDMARK_*), not individual sub-maps or
;   floors that share the same landmark (e.g. all Ruins of Alph maps share
;   LANDMARK_RUINS_OF_ALPH).
; - Applies only to wild battles (wBattleMode == WILD_BATTLE); does not apply
;   to trainer Pokemon, eggs, or gift Pokemon.
; - At most one special move per (landmark, species) pair; lookup stops at
;   the first matching entry.
; - If the wild Pokemon already knows the special move from its level-up
;   learnset, it is not added a second time (no duplicate moves).
; - If the wild Pokemon already has 4 moves, the oldest move (slot 1) is
;   dropped and the remaining moves shift left so the special move takes
;   slot 4.
; - Terminated by -1 ($ff), so landmark $ff is reserved as the sentinel.
; - Linear scan within a single ROMX section ("Wild Area Special Moves"), so
;   all entries must fit in one ROM bank alongside ApplyWildAreaSpecialMove.

WildAreaSpecialMoves::
	db LANDMARK_RUINS_OF_ALPH
	dw EEVEE, GROWTH
	db -1 ; end
