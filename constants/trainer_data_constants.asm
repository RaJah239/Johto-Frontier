; TrainerClassAttributes struct members (see data/trainers/attributes.asm)
rsreset
DEF TRNATTR_BASEMONEY       rb ; 0
DEF TRNATTR_AI_MOVE_WEIGHTS rw ; 1
DEF NUM_TRAINER_ATTRIBUTES EQU _RS

; TRNATTR_AI_MOVE_WEIGHTS bit flags
; AIScoringPointers indexes (see engine/battle/ai/move.asm)
	const_def
	shift_const AI_BASIC
	shift_const AI_TYPES
	shift_const AI_SMART
	shift_const AI_AGGRESSIVE
	shift_const AI_FINAL_ATTACK
	shift_const AI_SMART_SWITCH
	shift_const AI_BOSS_SWITCH ; boss: full switching (no stay chance / switch cap)
DEF NO_AI EQU 0

; TrainerTypes bits (see engine/battle/read_trainer_party.asm)
	const_def
	const TRAINERTYPE_MOVES_F ; 0
	const TRAINERTYPE_ITEM_F  ; 1
	const TRAINERTYPE_NICKNAME_F ; 2
	const TRAINERTYPE_DVS_F ; 3
	const TRAINERTYPE_EVS_F ; 4
	const TRAINERTYPE_RANDOM_F ; 5
	const TRAINERTYPE_RANDOM_ORDER_F ; 6
	const TRAINERTYPE_TRAITS_F ; 7 (db traits, nature per Pokemon: traits bit 7 = SHINY_MASK, bits 0-5 = Hidden Power type or 0; nature = 0..NUM_NATURES-1 or RANDOM_NATURE)
assert const_value <= 8

; Trainer party types (see data/trainers/parties.asm)
DEF TRAINERTYPE_NORMAL     EQU 0
DEF TRAINERTYPE_MOVES      EQU 1 << TRAINERTYPE_MOVES_F
DEF TRAINERTYPE_ITEM       EQU 1 << TRAINERTYPE_ITEM_F
DEF TRAINERTYPE_ITEM_MOVES EQU TRAINERTYPE_MOVES | TRAINERTYPE_ITEM
DEF TRAINERTYPE_NICKNAME   EQU 1 << TRAINERTYPE_NICKNAME_F
DEF TRAINERTYPE_DVS        EQU 1 << TRAINERTYPE_DVS_F
DEF TRAINERTYPE_EVS   	   EQU 1 << TRAINERTYPE_EVS_F
DEF TRAINERTYPE_RANDOM     EQU 1 << TRAINERTYPE_RANDOM_F
DEF TRAINERTYPE_RANDOM_ORDER EQU 1 << TRAINERTYPE_RANDOM_ORDER_F
DEF TRAINERTYPE_TRAITS     EQU 1 << TRAINERTYPE_TRAITS_F
DEF TRAINERTYPE_SHINY      EQU TRAINERTYPE_TRAITS ; alias for TRAINERTYPE_TRAITS

DEF PERFECT_DV EQU $00 ; treated as $FF in enemy party data
DEF PERFECT_EV EQU $FC ; 252
