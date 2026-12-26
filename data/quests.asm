MACRO quest
	dw \1  ; unlock_event (EVENT_* or QUEST_UNLOCK_ALWAYS)
	dw \2  ; clear_event  (EVENT_*)
	dba \3 ; name string (max 16 chars)
	dba \4 ; description string (up to 4 lines x 18 chars, separated by <LF>)
ENDM

QuestTable::
; entries correspond to QUEST_* constants (constants/quest_constants.asm)
	table_width QUEST_ENTRY_SIZE, QuestTable
	quest EVENT_TALKED_TO_FARMER_ABOUT_MOOMOO, EVENT_HEALED_MOOMOO, QuestHealMoomooName, QuestHealMoomooDesc
	assert_table_length NUM_QUESTS

; The strings can sit in any bank: the table stores each one's bank.
; When this section no longer fits in a bank, start "Quest Text 2".
	PUSHS
	SECTION "Quest Text 1", ROMX

QuestHealMoomooName:
	db "Heal Moomoo@"

QuestHealMoomooDesc:
	db "Feed Moomoo at<LF>"
	db "Route 11 Barn 7<LF>"
	db "Berries or 1 Gold<LF>"
	db "Berry to heal it.@"

	POPS
