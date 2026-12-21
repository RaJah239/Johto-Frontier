MACRO npctrade
; dialog set, requested mon, offered mon, nickname, dvs, item, OT ID, OT name, gender requested, ball
	db \1
	dw \2, \3 ; 16-bit species indexes
	db \4, \5, \6, \7
	dw \8
	db \9, \<10>, \<11>
ENDM

NPCTrades:
; entries correspond to NPCTRADE_* constants and locations at data\wild\non_wildmon_locations.asm
	table_width NPCTRADE_STRUCT_LENGTH, NPCTrades
	npctrade TRADE_DIALOGSET_COLLECTOR, DITTO,       DITTO,     "Muscle@@@@@", $37, $66, GOLD_BERRY,   37460, "Mike@@@@@@@", TRADE_GENDER_EITHER, LEVEL_BALL
	npctrade TRADE_DIALOGSET_COLLECTOR, BELLSPROUT, ONIX,       "Rocky@@@@@@", $96, $66, BITTER_BERRY, 48926, "Kyle@@@@@@@", TRADE_GENDER_EITHER, HEAVY_BALL
	npctrade TRADE_DIALOGSET_HAPPY,     FEEBAS,     MAGNETON,    "Volty@@@@@@", $98, $88, PRZCUREBERRY, 29189, "Tim@@@@@@@@", TRADE_GENDER_EITHER, FAST_BALL
	npctrade TRADE_DIALOGSET_GIRL,      FEEBAS,     DODRIO,     "Doris@@@@@@", $77, $66, MIRACLEBERRY, 00283, "Emy@@@@@@@@", TRADE_GENDER_FEMALE, LOVE_BALL
	assert_table_length NUM_NPC_TRADES
