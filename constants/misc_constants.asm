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

; game version shown on the start menu
DEF GAME_VERSION EQUS "0.0.1"

; "Real Time Clock" Off: the game keeps its own clock, which runs this many
; times faster than real time while you play (24 / 6 = a day lasts 4 hours)
DEF NO_RTC_SPEEDUP EQU 6

; save file corruption check values
DEF SAVE_CHECK_VALUE_1 EQU 99
DEF OPTIONS5_CHECK EQU $a5 ; wOptions5 is saved with (value xor this) as its check byte
DEF OPTIONS5_SAVE_LENGTH EQU 3 ; wOptions5, its check byte, and wAutoWildRun (AUTOWILD_RUN_SAVED if set)
DEF AUTOWILD_RUN_SAVED EQU $5a
DEF BAG_CURSORS_LENGTH EQU 17 ; wBagCursorsEnd - wBagCursors (saved as sBagCursorData)
; SAVE_CHECK_VALUE_2 doubles as the save version: change it when the save layout changes, so
; older saves read as missing instead of loading garbage (128: 16-bit stored mon indexes)
DEF SAVE_CHECK_VALUE_2 EQU 128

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
DEF MAX_BP      EQU 9999999

; link record
DEF MAX_LINK_RECORD EQU 9999

; day-care
DEF MAX_DAY_CARE_EXP EQU $500000

; hall of fame
DEF HOF_MASTER_COUNT EQU 200

; sm83 instructions
DEF JP_INSTRUCTION EQU $c3
DEF RETI_INSTRUCTION EQU $d9

; Reward cooldowns (engine/overworld/cooldown.asm, CLOCK_ANALYSIS.md)
DEF COOLDOWN_MINUTES EQU 24 * 60
DEF COOLDOWN_MAX_REMAINING EQU COOLDOWN_MINUTES + 1 ; the start is rounded up to a minute
DEF REWARD_CYCLE EQU 140 * 24 * 60 ; the RTC day count wraps every 140 days (FixDays)
DEF COOLDOWN_SIZE EQU 3
DEF COOLDOWN_ACTIVE_F EQU 7
DEF COOLDOWN_ACTIVE EQU 1 << COOLDOWN_ACTIVE_F
DEF COOLDOWN_EXPIRY_HIGH_MASK EQU %00000011
DEF COOLDOWN_RESERVED_MASK EQU %01111100
DEF COOLDOWN_TABLE1_SLOTS EQU 7  ; wCooldowns
DEF COOLDOWN_TABLE2_SLOTS EQU 5  ; wCooldowns2
DEF COOLDOWN_TABLE3_SLOTS EQU 1  ; wCooldowns3
DEF NUM_COOLDOWN_SLOTS EQU COOLDOWN_TABLE1_SLOTS + COOLDOWN_TABLE2_SLOTS + COOLDOWN_TABLE3_SLOTS

	const_def
	const COOLDOWN_MYSTERY_GIFT
	const COOLDOWN_CLEFAIRY_MOON_STONE
	const COOLDOWN_UNION_CAVE_LAPRAS
	const COOLDOWN_BUG_CONTEST
	const COOLDOWN_BARGAIN_MERCHANT
	const COOLDOWN_HAIRCUT
	const COOLDOWN_BUENAS_PASSWORD
	const COOLDOWN_KURT_BALLS
	const COOLDOWN_SHUCKIE
	const COOLDOWN_OTIS
	const COOLDOWN_PHOTOGRAPH
	const COOLDOWN_SWARM
	const COOLDOWN_FRUIT_TREES ; every fruit tree and Ilex Forest mushroom
	assert const_value <= NUM_COOLDOWN_SLOTS, "too many cooldown slots"

; Crash error codes (Crash, engine/movie/crash.asm)
	const_def
	const ERR_RST_0          ; executed $0000 or rst $00 ($c7)
	const ERR_RST_38         ; executed rst $38 ($ff), e.g. empty ROM or RAM
	const ERR_STACK_OVERFLOW ; VBlank found sp below wStackBottom
	const ERR_STACK_UNDERFLOW ; VBlank found sp above wStackTop
	const ERR_SRAM_MISMATCH  ; SRAM is not the one this session wrote (OpenSRAM)
DEF NUM_ERR_CODES EQU const_value
