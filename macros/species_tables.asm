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

; Disposable fixtures only: a run of unused words (holes), then single records.
MACRO species_gap
	assert \1 > 0 && \1 <= 255
	db \1, 0
	dw 0
ENDM
MACRO species_run_rec ; label, record (1-based), stride, origin
	assert (\1) + ((\2) - 1) * (\3) + (\4) + (\3) <= $8000
	db 1
	db BANK(\1)
	dw \1 + ((\2) - 1) * (\3) + (\4)
ENDM
; Installs words 331 and 512 after the 254..260 run: holes 261..330 and
; 332..511 stay unavailable.
MACRO species_fixture_high ; label331, record, label512, record, stride, origin
	species_gap 70
	species_run_rec \1, \2, \5, \6
	species_gap 180
	species_run_rec \3, \4, \5, \6
ENDM
