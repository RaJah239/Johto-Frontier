; Same run format as pokecrystal16: stride/origin word, count/bank/pointer,
; terminated by zero. Each run stays in one bank and has at most 255 records.
MACRO species_table
	dw (\1) | $8000 ; one-based global indexes
ENDM
MACRO species_run
	assert \1 > 0 && \1 <= 255
	assert (\2) >= $4000
	if _NARG == 4
		assert (\2) + (\1 - 1) * (\3) + \4 + (\3) <= $8000
	else
		assert (\2) + (\1) * (\3) <= $8000
	endc
	db \1
	db BANK(\2)
	if _NARG == 4
	 dw \2 + \4
	else
	 dw \2
	endc
ENDM
