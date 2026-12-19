MACRO quest
	dw \1 ; unlock_event (EVENT_* or QUEST_UNLOCK_ALWAYS)
	dw \2 ; clear_event  (EVENT_*)
	dw \3 ; name string pointer (max 16 chars)
	dw \4 ; description string pointer (up to 4 lines x 18 chars, separated by <LF>)
ENDM

QuestTable::
; entries correspond to QUEST_* constants (constants/quest_constants.asm)
	table_width QUEST_ENTRY_SIZE, QuestTable
	quest EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO, EVENT_HEALED_MOOMOO, QuestHealMoomooName, QuestHealMoomooDesc
	assert_table_length NUM_QUESTS

QuestHealMoomooName:
	db "Heal Moomoo@"

QuestHealMoomooDesc:
	db "Feed Moomoo at<LF>"
	db "Route 11 Barn 7<LF>"
	db "Berries or 1 Gold<LF>"
	db "Berry to heal it.@"
