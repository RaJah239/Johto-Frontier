; Trainer data structure:
; - db "NAME@", TRAINERTYPE_* constants |ed together
; - 1 to 6 Pokémon:
;    * in all cases:              db level, species
;    * with TRAINERTYPE_TRAITS:   db traits, nature
;                                 traits: SHINY_MASK for shiny, type ID for
;                                 Hidden Power e.g. ICE, SHINY_MASK | ICE for
;                                 both, or 0 for non-shiny + random HP
;                                 nature: nature constant or alias (e.g.
;                                 AtkUp_SpAtkDown, SpdUp_AtkDown, ADAMANT), or
;                                 RANDOM_NATURE for random
;    * with TRAINERTYPE_NICKNAME: db "NICKNAME@"
;    * with TRAINERTYPE_DVS:      db atk|def dv, spd|spc dv
;    * with TRAINERTYPE_EVS: 	  db hp, atk, def, spd, sat, sdf 
;    * with TRAINERTYPE_ITEM:     db item
;    * with TRAINERTYPE_MOVES:    db move 1, move 2, move 3, move 4
;    (TRAINERTYPE_ITEM_MOVES is just TRAINERTYPE_ITEM | TRAINERTYPE_MOVES)
;    (DVs don't decide shininess or Hidden Power type; TRAINERTYPE_TRAITS does)
; - db -1 ; end

; EXAMPLE
;	; RED (1)
;	db "Red@", TRAINERTYPE_TRAITS | TRAINERTYPE_NICKNAME | TRAINERTYPE_DVS | TRAINERTYPE_EVS | TRAINERTYPE_ITEM_MOVES
;	db 100, PIKACHU
;		db ICE, SpdUp_AtkDown ; non-shiny + HP Ice, Timid (+Spd/-Atk)
;		db "ZAPPY@"
;		db $EA, $AA ; dvs - atk|def dv, spd|spc dv
;		ds 6, MAX_EV ; evs - hp, atk, def, spd, sat, sdf 
;		db LIGHT_BALL
;		db PROTECT, EXTREMESPEED, THUNDERBOLT, HIDDEN_POWER
;	db 100, SNORLAX
;		db 0, AtkUp_SpAtkDown ; non-shiny + random HP, Adamant (+Atk/-SpAtk)
;		db "BIGFOOT@"
;		db $EC, PERFECT_DV ; dvs - atk|def dv, spd|spc dv
;		db 12, 16, 12, 16, 16, 12 ; evs - hp, atk, def, spd, sat, sdf 
;		db LEFTOVERS
;		db CURSE, REST, EARTHQUAKE, BODY_SLAM
;	db 100, RAIKOU
;		db SHINY_MASK | FIRE, RANDOM_NATURE ; shiny + HP Fire, random nature
;		db "Sparke@"
;		db $EC, PERFECT_DV ; dvs - atk|def dv, spd|spc dv
;		db 12, 16, 12, 16, 16, 12 ; evs - hp, atk, def, spd, sat, sdf 
;		db LEFTOVERS
;		db CURSE, REST, EARTHQUAKE, BODY_SLAM
;	db 100, ENTEI
;		db 0, RANDOM_NATURE ; not shiny, random HP, random nature
;		db "Red13@"
;		db $EC, PERFECT_DV ; dvs - atk|def dv, spd|spc dv
;		db 12, 16, 12, 16, 16, 12 ; evs - hp, atk, def, spd, sat, sdf
;		db LEFTOVERS
;		db CURSE, REST, EARTHQUAKE, BODY_SLAM
;	db -1 ; end

;EXAMPLE
;YoungsterGroup:
;	; MIKEY (Route 2: AreaBonus +2)
;	db "Mikey@", TRAINERTYPE_NORMAL
;	trmon 4, PIDGEY
;	trmon 5, CYNDAQUIL
;	min_badges 4
;	trmon 5, MAREEP      ; joins at 4+ badges
;	min_badges 8
;	trmon 5, HERACROSS   ; joins at 8 badges
;	db -1 ; end
;
;	; ALBERT (with held items, still auto-scales + auto-evolves + smart moves)
;	db "Albert@", TRAINERTYPE_ITEM
;	trmon 6, ZUBAT, BERRY
;	trmon 7, MAREEP, ORAN_BERRY
;	db -1 ; end


; Note: `ExcludedScalingTrainerClasses` has the list of trainers classes that don't auto scale levels 

INCLUDE "data/trainers/parties/falkner.asm"
INCLUDE "data/trainers/parties/bugsy.asm"
INCLUDE "data/trainers/parties/whitney.asm"
INCLUDE "data/trainers/parties/morty.asm"
INCLUDE "data/trainers/parties/jasmine.asm"
INCLUDE "data/trainers/parties/chuck.asm"
INCLUDE "data/trainers/parties/pryce.asm"
INCLUDE "data/trainers/parties/clair.asm"
INCLUDE "data/trainers/parties/placeholders.asm"
INCLUDE "data/trainers/parties/skier.asm"
INCLUDE "data/trainers/parties/boarder.asm"
INCLUDE "data/trainers/parties/sailor.asm"
INCLUDE "data/trainers/parties/blackbelt.asm"
INCLUDE "data/trainers/parties/hiker.asm"
INCLUDE "data/trainers/parties/teacher.asm"
INCLUDE "data/trainers/parties/sage.asm"
INCLUDE "data/trainers/parties/medium.asm"
INCLUDE "data/trainers/parties/beauty.asm"
INCLUDE "data/trainers/parties/bird_keeper.asm"
INCLUDE "data/trainers/parties/twins.asm"
INCLUDE "data/trainers/parties/bug_catcher.asm"
INCLUDE "data/trainers/parties/lass.asm"
INCLUDE "data/trainers/parties/kris.asm"
INCLUDE "data/trainers/parties/pkmn_trainer.asm"
INCLUDE "data/trainers/parties/pkmn_f_trainer.asm"
INCLUDE "data/trainers/parties/nurse.asm"
INCLUDE "data/trainers/parties/insaf.asm"
INCLUDE "data/trainers/parties/green.asm"
