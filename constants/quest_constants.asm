; Quest IDs (indexes into QuestTable in data/quests.asm).
; Supports up to 254 quests ($ff is the ScrollingMenu list terminator).
	const_def
	const QUEST_HEAL_MOOMOO
DEF NUM_QUESTS EQU const_value
	assert NUM_QUESTS <= 254, "ScrollingMenu supports at most 254 quests"

DEF QUEST_MAX_LIST EQU 254

; Special sentinel for unlock_event when a quest is unlocked from the start.
DEF QUEST_UNLOCK_ALWAYS EQU $ffff

; Sort modes cycled with SELECT in QuestsMenu.
	const_def
	const QUEST_SORT_ACTIVE_FIRST  ; 0: active quests first, cleared second
	const QUEST_SORT_ID_ORDER      ; 1: table order
	const QUEST_SORT_CLEARED_FIRST ; 2: cleared quests first, active second
DEF NUM_QUEST_SORT_MODES EQU const_value

DEF QUEST_ENTRY_SIZE EQU 10 ; unlock_event (2), clear_event (2), name (dba), desc (dba)
