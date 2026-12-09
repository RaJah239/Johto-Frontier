; The add_tm, add_hm, and add_mt macros in constants/item_constants.asm simultaneously
; define constants for the item IDs and for the corresponding move values.

TMHMMoves:
; entries correspond to *_TMNUM constants (see constants/item_constants.asm)
	table_width 2, TMHMMoves

; TMs
for n, 1, NUM_TMS + 1
	dw TM{02d:n}_MOVE
IF !DEF(DYNAMIC_MOVES)
	assert TM{02d:n}_MOVE >= 1 && TM{02d:n}_MOVE <= NUM_ATTACKS, "TM move must be a static identity"
ELSE
	assert TM{02d:n}_MOVE >= 1 && TM{02d:n}_MOVE <= MOVE_WORD_MAX, "move must be a word"
ENDC
endr
	assert_table_length NUM_TMS

; HMs
for n, 1, NUM_HMS + 1
	dw HM{02d:n}_MOVE
IF !DEF(DYNAMIC_MOVES)
	assert HM{02d:n}_MOVE >= 1 && HM{02d:n}_MOVE <= NUM_ATTACKS, "HM move must be a static identity"
ELSE
	assert HM{02d:n}_MOVE >= 1 && HM{02d:n}_MOVE <= MOVE_WORD_MAX, "move must be a word"
ENDC
endr
	assert_table_length NUM_TMS + NUM_HMS

; Move tutors
DEF n = 1
for n, 1, NUM_TUTORS + 1
	dw MT{02d:n}_MOVE
IF !DEF(DYNAMIC_MOVES)
	assert MT{02d:n}_MOVE >= 1 && MT{02d:n}_MOVE <= NUM_ATTACKS, "tutor move must be a static identity"
ELSE
	assert MT{02d:n}_MOVE >= 1 && MT{02d:n}_MOVE <= MOVE_WORD_MAX, "move must be a word"
ENDC
endr
	assert_table_length NUM_TM_HM_TUTOR

	dw -1 ; end
