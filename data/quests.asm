MACRO quest
	dw \1 ; unlock_event (EVENT_* or QUEST_UNLOCK_ALWAYS)
	dw \2 ; clear_event  (EVENT_*)
	dw \3 ; name string pointer (max 16 chars)
	dw \4 ; description string pointer (up to 4 lines x 18 chars, separated by <LF>)
ENDM

QuestTable::
; entries correspond to QUEST_* constants (constants/quest_constants.asm)
	table_width QUEST_ENTRY_SIZE, QuestTable
	assert_table_length NUM_QUESTS
