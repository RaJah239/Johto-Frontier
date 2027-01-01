SweetScentFromMenu:
	ld hl, .SweetScent
	call QueueScript
	ld a, $1
	ld [wFieldMoveSucceeded], a
	ret

.SweetScent:
	refreshmap
	special UpdateTimePals
	ispokepicsonoroff
	iftrue .skip
	reanchormap
	pokepic ROSELIA
	cry ROSELIA
	waitsfx
	closepokepic
	refreshmap
	writetext UseSweetScentText
	waitbutton
	closetext
.skip
	callasm SweetScentSpawns ; wandering wild Pokémon come out around the player
	iffalse SweetScentNothing
	end

SweetScentNothing:
	writetext SweetScentNothingText
	waitbutton
	closetext
	end

UseSweetScentText:
	text_farend _UseSweetScentText

SweetScentNothingText:
	text_farend _SweetScentNothingText
