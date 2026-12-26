; Merit IDs (indexes into MeritTable in data/merits.asm).
; Every merit is listed from the start of the game.
	const_def
	const MERIT_DEFEAT_FALKNER
	const MERIT_DEFEAT_BUGSY
	const MERIT_DEFEAT_WHITNEY
	const MERIT_DEFEAT_MORTY
	const MERIT_DEFEAT_CHUCK
	const MERIT_DEFEAT_JASMINE
	const MERIT_DEFEAT_PRYCE
	const MERIT_DEFEAT_CLAIR
	const MERIT_DEFEAT_WILL
	const MERIT_DEFEAT_KOGA
	const MERIT_DEFEAT_BRUNO
	const MERIT_DEFEAT_KAREN
	const MERIT_DEFEAT_LANCE
DEF NUM_MERITS EQU const_value
	assert NUM_MERITS <= 254, "ScrollingMenu supports at most 254 merits"

DEF MERIT_ENTRY_SIZE EQU 8 ; earn_event (2), name (dba), desc (dba)

; The overworld toast shares wQuestNotifyID with quests: quest ID + 1 counts
; up from 1, merit ID is stored as $ff - ID counting down.
	assert NUM_QUESTS + NUM_MERITS <= $ff, \
		"quest and merit notify IDs overlap in wQuestNotifyID"
