MACRO merit
	dw \1  ; earn_event (EVENT_*)
	dba \2 ; name string (max 14 chars: the checkbox takes 2 columns)
	dba \3 ; description string (up to 3 lines x 18 chars, separated by <LF>)
ENDM

MeritTable::
; entries correspond to MERIT_* constants (constants/merit_constants.asm)
	table_width MERIT_ENTRY_SIZE, MeritTable
	merit EVENT_BEAT_FALKNER, MeritDefeatFalknerName, MeritDefeatFalknerDesc
	merit EVENT_BEAT_BUGSY, MeritDefeatBugsyName, MeritDefeatBugsyDesc
	merit EVENT_BEAT_WHITNEY, MeritDefeatWhitneyName, MeritDefeatWhitneyDesc
	merit EVENT_BEAT_MORTY,   MeritDefeatMortyName,   MeritDefeatMortyDesc
	merit EVENT_BEAT_CHUCK, MeritDefeatChuckName, MeritDefeatChuckDesc
	merit EVENT_BEAT_JASMINE, MeritDefeatJasmineName, MeritDefeatJasmineDesc
	merit EVENT_BEAT_PRYCE, MeritDefeatPryceName, MeritDefeatPryceDesc
	merit EVENT_BEAT_CLAIR, MeritDefeatClairName, MeritDefeatClairDesc
	merit EVENT_BEAT_ELITE_4_WILL, MeritDefeatWillName, MeritDefeatWillDesc
	merit EVENT_BEAT_ELITE_4_KOGA, MeritDefeatKogaName, MeritDefeatKogaDesc
	merit EVENT_BEAT_ELITE_4_BRUNO, MeritDefeatBrunoName, MeritDefeatBrunoDesc
	merit EVENT_BEAT_ELITE_4_KAREN, MeritDefeatKarenName, MeritDefeatKarenDesc
	merit EVENT_BEAT_CHAMPION_LANCE, MeritDefeatLanceName, MeritDefeatLanceDesc
	assert_table_length NUM_MERITS

MeritsList:
; ScrollingMenu items: every merit, in table order
	db NUM_MERITS
for x, NUM_MERITS
	db x
endr
	db -1

; The strings can sit in any bank: the table stores each one's bank.
; When this section fills up, see "Merit Text 2" at the end of this file.
	PUSHS
	SECTION "Merit Text 1", ROMX

MeritDefeatFalknerName:
	db "Defeat Falkner@"

MeritDefeatFalknerDesc:
	db "Defeat Falkner,<LF>"
	db "the Violet City<LF>"
	db "Gym Leader.@"

MeritDefeatBugsyName:
	db "Defeat Bugsy@"

MeritDefeatBugsyDesc:
	db "Defeat Bugsy, the<LF>"
	db "Azalea Town<LF>"
	db "Gym Leader.@"

MeritDefeatWhitneyName:
	db "Defeat Whitney@"

MeritDefeatWhitneyDesc:
	db "Defeat Whitney,<LF>"
	db "the Goldenrod City<LF>"
	db "Gym Leader.@"

MeritDefeatMortyName:
	db "Defeat Morty@"

MeritDefeatMortyDesc:
	db "Defeat Morty, the<LF>"
	db "Ecruteak City<LF>"
	db "Gym Leader.@"

MeritDefeatChuckName:
	db "Defeat Chuck@"

MeritDefeatChuckDesc:
	db "Defeat Chuck, the<LF>"
	db "Cianwood City<LF>"
	db "Gym Leader.@"

MeritDefeatJasmineName:
	db "Defeat Jasmine@"

MeritDefeatJasmineDesc:
	db "Defeat Jasmine,<LF>"
	db "the Olivine City<LF>"
	db "Gym Leader.@"

MeritDefeatPryceName:
	db "Defeat Pryce@"

MeritDefeatPryceDesc:
	db "Defeat Pryce, the<LF>"
	db "Mahogany Town<LF>"
	db "Gym Leader.@"

MeritDefeatClairName:
	db "Defeat Clair@"

MeritDefeatClairDesc:
	db "Defeat Clair, the<LF>"
	db "Blackthorn City<LF>"
	db "Gym Leader.@"

MeritDefeatWillName:
	db "Defeat Will@"

MeritDefeatWillDesc:
	db "Defeat Will of the<LF>"
	db "Elite Four.@"

MeritDefeatKogaName:
	db "Defeat Koga@"

MeritDefeatKogaDesc:
	db "Defeat Koga of the<LF>"
	db "Elite Four.@"

MeritDefeatBrunoName:
	db "Defeat Bruno@"

MeritDefeatBrunoDesc:
	db "Defeat Bruno of<LF>"
	db "the Elite Four.@"

MeritDefeatKarenName:
	db "Defeat Karen@"

MeritDefeatKarenDesc:
	db "Defeat Karen of<LF>"
	db "the Elite Four.@"

MeritDefeatLanceName:
	db "Defeat Lance@"

MeritDefeatLanceDesc:
	db "Defeat Lance, the<LF>"
	db "Champion of the<LF>"
	db "#mon League.@"

	POPS

; When a text section fills up:
; "Merit Text 1" must fit in one bank. When it no longer does, rgblink fails
; to place it. Uncomment this block and move the newest strings into it (or
; write new ones here). The table needs no change: each entry stores the bank
; of its strings. Start "Merit Text 3" the same way when this one fills.
;	PUSHS
;	SECTION "Merit Text 2", ROMX
;
;MeritExampleName:
;	db "Example Merit@"
;
;MeritExampleDesc:
;	db "Line one,<LF>"
;	db "line two,<LF>"
;	db "line three.@"
;
;	POPS
