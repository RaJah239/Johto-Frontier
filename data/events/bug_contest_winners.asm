BugContestantPointers:
	table_width 2
	dw BugContestant_BugCatcherDon ; this reverts back to the player
	dw BugContestant_BugCatcherDon
	dw BugContestant_BugCatcherEd
	dw BugContestant_CooltrainerMNick
	dw BugContestant_PokefanMWilliam
	dw BugContestant_BugCatcherBenny
	dw BugContestant_CamperBarry
	dw BugContestant_PicnickerCindy
	dw BugContestant_BugCatcherJosh
	dw BugContestant_YoungsterSamuel
	dw BugContestant_SchoolboyKipp
	assert_table_length NUM_BUG_CONTESTANTS + 1

; contestant format:
;   db class, id
;   dw 1st-place mon (16-bit species index), score
;   dw 2nd-place mon, score
;   dw 3rd-place mon, score

BugContestant_BugCatcherDon:
	db BUG_CATCHER, DON
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_BugCatcherEd:
	db BUG_CATCHER, JOSH1
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_CooltrainerMNick:
	db COOLTRAINERM, NICK
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_PokefanMWilliam:
	db POKEFANM, WILLIAM
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_BugCatcherBenny:
	db BUG_CATCHER, BENNY1
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_CamperBarry:
	db CAMPER, ROLAND
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_PicnickerCindy:
	db PICNICKER, KIM
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_BugCatcherJosh:
	db BUG_CATCHER, ARNIE
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_YoungsterSamuel:
	db YOUNGSTER, SAMUEL
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226

BugContestant_SchoolboyKipp:
	db SCHOOLBOY, CHAD
	dw  RAIKOU,     300
	dw  ENTEI,      285
	dw  SUICUNE,    226
