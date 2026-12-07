; Boolean checks
DEF FALSE EQU 0
DEF TRUE  EQU 1

; genders
DEF MALE   EQU 0
DEF FEMALE EQU 1

; FlagAction arguments (see home/flag.asm)
	const_def
	const RESET_FLAG
	const SET_FLAG
	const CHECK_FLAG

; G/S version ID: 0 = Gold, 1 = Silver (used by checkver)
DEF GS_VERSION EQU 0

; "Real Time Clock" Off: the game keeps its own clock, which runs this many
; times faster than real time while you play (24 / 6 = a day lasts 4 hours)
DEF NO_RTC_SPEEDUP EQU 6

; save file corruption check values
DEF SAVE_CHECK_VALUE_1 EQU 99
DEF OPTIONS5_CHECK EQU $a5 ; check byte for options stored outside the storage image

; wSaveFileExists
DEF SAVE_FILE_NONE      EQU 0
DEF SAVE_FILE_VALID     EQU 1
DEF SAVE_FILE_NEW_GAME  EQU 2 ; authorized overwrite is pending its first commit
DEF SAVE_FILE_UNUSABLE  EQU 3 ; non-blank media that needs recovery or an overwrite
DEF BAG_CURSORS_LENGTH EQU 17 ; wBagCursorsEnd - wBagCursors (saved as sBagCursorData)
DEF SAVE_CHECK_VALUE_2 EQU 127

; RTC halted check value
DEF RTC_HALT_VALUE EQU $1234

; time of day boundaries
DEF MORN_HOUR EQU 5  ; 5 AM
DEF DAY_HOUR  EQU 10 ; 10 AM
DEF EVE_HOUR  EQU 17 ; 5 PM
DEF NITE_HOUR EQU 20 ; 8 PM
DEF NOON_HOUR EQU 12 ; 12 PM
DEF MAX_HOUR  EQU 24 ; 12 AM

; significant money values
DEF START_MONEY EQU 3000
DEF MOM_MONEY   EQU 2300
DEF MAX_MONEY   EQU 999999
DEF MAX_COINS   EQU 9999

; link record
DEF MAX_LINK_RECORD EQU 9999

; day-care
DEF MAX_DAY_CARE_EXP EQU $500000

; hall of fame
DEF HOF_MASTER_COUNT EQU 200

; sm83 instructions
DEF JP_INSTRUCTION EQU $c3
DEF RETI_INSTRUCTION EQU $d9
