; base data struct members (see data/pokemon/base_stats/*.asm)
rsreset
DEF BASE_DEX_NO      rb
DEF BASE_STATS       rb NUM_STATS
rsset BASE_STATS
DEF BASE_HP          rb
DEF BASE_ATK         rb
DEF BASE_DEF         rb
DEF BASE_SPD         rb
DEF BASE_SAT         rb
DEF BASE_SDF         rb
DEF BASE_EVS         rw
rsset BASE_EVS
DEF BASE_HP_ATK_DEF_SPD_EVS  rb
DEF BASE_SAT_SDF_EVS         rb
DEF BASE_TYPES       rw
rsset BASE_TYPES
DEF BASE_TYPE_1      rb
DEF BASE_TYPE_2      rb
DEF BASE_CATCH_RATE  rb
DEF BASE_EXP         rb
DEF BASE_ITEMS       rw
rsset BASE_ITEMS
DEF BASE_ITEM_1      rb
DEF BASE_ITEM_2      rb
DEF BASE_GENDER      rb
DEF BASE_EGG_STEPS   rb
DEF BASE_PIC_SIZE    rb
DEF BASE_GROWTH_RATE rb
DEF BASE_EGG_GROUPS  rb
DEF BASE_TMHM        rb (NUM_TM_HM_TUTOR + 7) / 8
DEF BASE_DATA_SIZE EQU _RS

; gender ratio constants
DEF GENDER_F0      EQU   0 percent
DEF GENDER_F12_5   EQU  12 percent + 1
DEF GENDER_F25     EQU  25 percent
DEF GENDER_F50     EQU  50 percent
DEF GENDER_F75     EQU  75 percent
DEF GENDER_F100    EQU 100 percent - 1
DEF GENDER_UNKNOWN EQU -1

; wBaseGrowthRate values
; GrowthRates indexes (see data/growth_rates.asm)
	const_def
	const GROWTH_MEDIUM_FAST
	const GROWTH_SLIGHTLY_FAST
	const GROWTH_SLIGHTLY_SLOW
	const GROWTH_MEDIUM_SLOW
	const GROWTH_FAST
	const GROWTH_SLOW
DEF NUM_GROWTH_RATES EQU const_value

; wBaseEggGroups values
	const_def 1
	const EGG_MONSTER       ; 1
	const EGG_WATER_1       ; 2 (Amphibian)
	const EGG_BUG           ; 3
	const EGG_FLYING        ; 4
	const EGG_GROUND        ; 5 (Field)
	const EGG_FAIRY         ; 6
	const EGG_PLANT         ; 7 (Grass)
	const EGG_HUMANSHAPE    ; 8 (Human-Like)
	const EGG_WATER_3       ; 9 (Invertebrate)
	const EGG_MINERAL       ; a
	const EGG_INDETERMINATE ; b (Amorphous)
	const EGG_WATER_2       ; c (Fish)
	const EGG_DITTO         ; d
	const EGG_DRAGON        ; e
	const EGG_NONE          ; f (Undiscovered)

; pokedex entries (see data/pokemon/dex_entries.asm)
DEF NUM_DEX_ENTRY_BANKS EQU 4

; party_struct members (see macros/ram.asm)
rsreset
DEF MON_SPECIES            rb
DEF MON_ITEM               rb
DEF MON_MOVES              rb NUM_MOVES
DEF MON_ID                 rw
DEF MON_EXP                rb 3
DEF MON_EVS                rb NUM_STATS
rsset MON_EVS
DEF MON_HP_EV              rb
DEF MON_ATK_EV             rb
DEF MON_DEF_EV             rb
DEF MON_SPD_EV             rb
DEF MON_SAT_EV             rb
DEF MON_SDF_EV             rb
DEF MON_CAUGHTBALL         rb
DEF MON_AWAY               rb ; bit 0: away, bits 1-5: nature, bits 6-7: caught time
DEF MON_CAUGHTTIME   EQU MON_AWAY
DEF MON_HIDDEN_POWER       rb ; Hidden Power type ID (FIGHTING..FAIRY, never NORMAL)
DEF MON_UNOWN_FORM         rb ; Unown letter - 1 (0-25), independent of the DVs
DEF MON_DVS                rw
DEF MON_PP                 rb NUM_MOVES
DEF MON_HAPPINESS          rb
DEF MON_CAUGHTDATA         rw
rsset MON_CAUGHTDATA
DEF MON_CAUGHTLEVEL        rb
DEF MON_CAUGHTGENDER       rb
rsset MON_CAUGHTDATA + 1
DEF MON_CAUGHTLOCATION     rb
DEF MON_LEVEL              rb
DEF BOXMON_STRUCT_LENGTH EQU _RS

; Bit 0 of MON_AWAY (saved with the mon in boxes too): set once the mon has
; been in the party away from its home landmark. Bits 1-5 store the mon's
; nature (0..NUM_NATURES-1, shifted left by MON_NATURE_SHIFT). Bits 6-7 store
; the caught time of day (CAUGHT_TIME_MASK). Existing saves have 0 here, which
; is HARDY (neutral).
DEF MON_AWAY_F       EQU 0
DEF MON_NATURE_SHIFT EQU 1
DEF MON_NATURE_MASK  EQU %00111110
DEF NUM_NATURES      EQU 25
DEF RANDOM_NATURE    EQU $ff

; Natures: index = (boosted_stat - STAT_ATK) * 5 + (lowered_stat - STAT_ATK)
; in [Atk, Def, Spd, SpAtk, SpDef] order. Diagonal entries (0, 6, 12, 18, 24)
; are neutral.
	const_def
	const HARDY   ; 00 (neutral)
	const LONELY  ; 01 (+Atk, -Def)
	const BRAVE   ; 02 (+Atk, -Spd)
	const ADAMANT ; 03 (+Atk, -SpAtk)
	const NAUGHTY ; 04 (+Atk, -SpDef)
	const BOLD    ; 05 (+Def, -Atk)
	const DOCILE  ; 06 (neutral)
	const RELAXED ; 07 (+Def, -Spd)
	const IMPISH  ; 08 (+Def, -SpAtk)
	const LAX     ; 09 (+Def, -SpDef)
	const TIMID   ; 10 (+Spd, -Atk)
	const HASTY   ; 11 (+Spd, -Def)
	const SERIOUS ; 12 (neutral)
	const JOLLY   ; 13 (+Spd, -SpAtk)
	const NAIVE   ; 14 (+Spd, -SpDef)
	const MODEST  ; 15 (+SpAtk, -Atk)
	const MILD    ; 16 (+SpAtk, -Def)
	const QUIET   ; 17 (+SpAtk, -Spd)
	const BASHFUL ; 18 (neutral)
	const RASH    ; 19 (+SpAtk, -SpDef)
	const CALM    ; 20 (+SpDef, -Atk)
	const GENTLE  ; 21 (+SpDef, -Def)
	const SASSY   ; 22 (+SpDef, -Spd)
	const CAREFUL ; 23 (+SpDef, -SpAtk)
	const QUIRKY  ; 24 (neutral)
assert const_value == NUM_NATURES

; Readable stat-modifier aliases for Battle Tower and trainer party data
DEF NEUTRAL          EQU HARDY
DEF AtkUp_DefDown    EQU LONELY
DEF AtkUp_SpdDown    EQU BRAVE
DEF AtkUp_SpAtkDown  EQU ADAMANT
DEF AtkUp_SpDefDown  EQU NAUGHTY
DEF DefUp_AtkDown    EQU BOLD
DEF DefUp_SpdDown    EQU RELAXED
DEF DefUp_SpAtkDown  EQU IMPISH
DEF DefUp_SpDefDown  EQU LAX
DEF SpdUp_AtkDown    EQU TIMID
DEF SpdUp_DefDown    EQU HASTY
DEF SpdUp_SpAtkDown  EQU JOLLY
DEF SpdUp_SpDefDown  EQU NAIVE
DEF SpAtkUp_AtkDown  EQU MODEST
DEF SpAtkUp_DefDown  EQU MILD
DEF SpAtkUp_SpdDown  EQU QUIET
DEF SpAtkUp_SpDefDown EQU RASH
DEF SpDefUp_AtkDown  EQU CALM
DEF SpDefUp_DefDown  EQU GENTLE
DEF SpDefUp_SpdDown  EQU SASSY
DEF SpDefUp_SpAtkDown EQU CAREFUL
DEF MON_STATUS             rb
                           rb_skip
DEF MON_HP                 rw
DEF MON_MAXHP              rw
DEF MON_STATS              rw NUM_BATTLE_STATS
rsset MON_STATS
DEF MON_ATK                rw
DEF MON_DEF                rw
DEF MON_SPD                rw
DEF MON_SAT                rw
DEF MON_SDF                rw
DEF PARTYMON_STRUCT_LENGTH EQU _RS

; savemon_struct members (see macros/wram.asm)
rsreset
DEF SAVEMON_SPECIES            rb
DEF SAVEMON_ITEM               rb
DEF SAVEMON_MOVES              rb NUM_MOVES
DEF SAVEMON_ID                 rw
DEF SAVEMON_EXP                rb 3
DEF SAVEMON_STAT_EXP           rw NUM_EXP_STATS
rsset SAVEMON_STAT_EXP
DEF SAVEMON_HP_EXP             rw
DEF SAVEMON_ATK_EXP            rw
DEF SAVEMON_DEF_EXP            rw
DEF SAVEMON_SPD_EXP            rw
DEF SAVEMON_SPC_EXP            rw
DEF SAVEMON_DVS                rw
DEF SAVEMON_CAUGHTBALL   EQU MON_CAUGHTBALL   ; inside SAVEMON_STAT_EXP
DEF SAVEMON_AWAY         EQU MON_AWAY         ; inside SAVEMON_STAT_EXP (bit 0 = away, bits 1-5 = nature, bits 6-7 = caught time)
DEF SAVEMON_CAUGHTTIME   EQU MON_CAUGHTTIME   ; alias for SAVEMON_AWAY
DEF SAVEMON_HIDDEN_POWER EQU MON_HIDDEN_POWER ; inside SAVEMON_STAT_EXP, just before MON_UNOWN_FORM
DEF SAVEMON_UNOWN_FORM   EQU MON_UNOWN_FORM   ; inside SAVEMON_STAT_EXP, just before the DVs
; savemon_struct is identical to party_struct before this point
DEF SAVEMON_PP_UPS             rb
; savemon_struct is shifted from party_struct beyond this point
DEF SAVEMON_HAPPINESS          rb
DEF SAVEMON_CAUGHTDATA         rw
rsset SAVEMON_CAUGHTDATA
DEF SAVEMON_CAUGHTLEVEL        rb
DEF SAVEMON_CAUGHTGENDER       rb
rsset SAVEMON_CAUGHTDATA + 1
DEF SAVEMON_CAUGHTLOCATION     rb
DEF SAVEMON_LEVEL              rb
; savemon_struct is different from party_struct beyond this point
DEF SAVEMON_ALTSPECIES         rb
DEF SAVEMON_NICKNAME           rb MON_NAME_LENGTH - 1
DEF SAVEMON_OT                 rb PLAYER_NAME_LENGTH - 1
DEF SAVEMON_STRUCT_LENGTH EQU _RS

; Stored mons (the saved party and Day-Care, newbox entries, Battle Factory
; rentals) keep the low byte of each 16-bit species and move index in place of
; the 8-bit ID, and these high bits in one byte (see PackMonIndexes):
; bits 0-2 are species index bits 8-10 (%111 is a reserved $ffxx index), bit
; 3 + n is move n+1's index bit 8. A newbox entry keeps it in
; SAVEMON_ALTSPECIES, with bit 7 set for an Egg.
DEF MON_INDEX_SPECIES_MASK EQU %00000111
DEF MON_INDEX_MOVE1_F      EQU 3
DEF SAVEMON_EGG_F          EQU 7
DEF MAX_STORED_SPECIES_INDEX EQU $6ff
DEF MAX_STORED_MOVE_INDEX    EQU $1ff

DEF NICKNAMED_MON_STRUCT_LENGTH EQU PARTYMON_STRUCT_LENGTH + MON_NAME_LENGTH
DEF REDMON_STRUCT_LENGTH EQU 44

; MON_UNOWN_FORM byte (it always sits just before the DVs, in every struct
; that has one): bits 0-4 are the Unown letter - 1, bit 7 is shininess.
; Shininess is independent of the DVs. Copy the whole byte; mask the letter
; with UNOWN_FORM_MASK and test shininess with CheckShininess.
DEF UNOWN_FORM_MASK EQU %00011111
DEF MON_SHINY_F     EQU 7
DEF SHINY_MASK      EQU 1 << MON_SHINY_F
assert UNOWN_FORM_MASK & SHINY_MASK == 0
DEF NUM_HIDDEN_POWER_TYPES EQU 17 ; all types except NORMAL (and BIRD/UNUSED/ICE2)

; Shiny odds (RollShininess): a 16-bit roll below SHINY_NUMERATOR out of
; 65536, so 16 is 1/4096. Every equipped shiny boost (the Shiny Charm mod)
; doubles the numerator. A wild mon the Dex Tracker chains (RollWildShininess)
; adds DEX_TRACKER_STEP / 16 per KO first: 256 (1/256) at a full chain.
DEF SHINY_NUMERATOR EQU 16
DEF WONDER_TRADE_SHINY_NUMERATOR EQU $100 ; 1/256 (RollWonderTradeShininess)
DEF NUM_SHINY_BOOSTS EQU 1 ; MOD_SHINY_CHARM
DEF DEX_TRACKER_STEP EQU 77 ; 16ths of the numerator per KO
DEF DEX_TRACKER_MAX_NUMERATOR EQU (SHINY_NUMERATOR * 16 + DEX_TRACKER_MAX_CHAIN * DEX_TRACKER_STEP) / 16
assert DEX_TRACKER_MAX_NUMERATOR == $100, "a full Dex Tracker chain isn't 1/256"
assert (SHINY_NUMERATOR * 16 + DEX_TRACKER_MAX_CHAIN * DEX_TRACKER_STEP) < $10000
assert DEX_TRACKER_MAX_NUMERATOR << NUM_SHINY_BOOSTS < $10000, "shiny boosts overflow"
; Eggs (RollEggShininess): a roll below EGG_SHINY_NUMERATOR out of 256, so 2
; is 1/128. One shiny parent quadruples it (1/32), two make it 8x (1/16), and
; every shiny boost doubles it.
DEF EGG_SHINY_NUMERATOR EQU 2
DEF NUM_EGG_SHINY_BOOSTS EQU 3 + NUM_SHINY_BOOSTS ; 8x for two shiny parents
assert EGG_SHINY_NUMERATOR << NUM_EGG_SHINY_BOOSTS < $100, "egg shiny boosts overflow"

; caught data

; MON_CAUGHTBALL holds a caught ball number in bits 4-0, not an item id (see
; engine/pokemon/caught_ball.asm), and Pokerus in bits 7-5: bit 7 is set once
; the mon has caught it, bits 6-5 are the days left (1-3 while infected, 0 once
; cured). Mask the ball with CAUGHT_BALL_MASK.
DEF POKERUS_F         EQU 7
DEF POKERUS_DAYS_MASK EQU %01100000
DEF POKERUS_MASK      EQU (1 << POKERUS_F) | POKERUS_DAYS_MASK
; Order matches gfx/stats/caught_balls.png (CAUGHT_POKE_BALL = 1 -> tile group 0).
DEF CAUGHT_BALL_MASK EQU %00011111
assert CAUGHT_BALL_MASK & POKERUS_MASK == 0
	const_def
	const CAUGHT_BALL_NONE      ; 00
	const CAUGHT_POKE_BALL      ; 01
	const CAUGHT_GREAT_BALL     ; 02
	const CAUGHT_ULTRA_BALL     ; 03
	const CAUGHT_MASTER_BALL    ; 04
	const CAUGHT_LEVEL_BALL     ; 05
	const CAUGHT_LURE_BALL      ; 06
	const CAUGHT_MOON_BALL      ; 07
	const CAUGHT_FRIEND_BALL    ; 08
	const CAUGHT_FAST_BALL      ; 09
	const CAUGHT_HEAVY_BALL     ; 0a
	const CAUGHT_LOVE_BALL      ; 0b
	const CAUGHT_PARK_BALL      ; 0c
	const CAUGHT_SHINY_BALL     ; 0d
	const CAUGHT_PREMIER_BALL   ; 0e
	const CAUGHT_GAUNTLET_BALL  ; 0f
	const CAUGHT_SAFARI_BALL    ; 10
DEF NUM_CAUGHT_BALLS EQU const_value
assert NUM_CAUGHT_BALLS <= CAUGHT_BALL_MASK + 1

DEF CAUGHT_BALL_DEFAULT EQU CAUGHT_POKE_BALL

DEF CAUGHT_TIME_MASK  EQU %11000000 ; stored in bits 6-7 of MON_AWAY / MON_CAUGHTTIME
assert (1 << MON_AWAY_F) & CAUGHT_TIME_MASK == 0
assert MON_NATURE_MASK & CAUGHT_TIME_MASK == 0
DEF CAUGHT_LEVEL_MASK EQU %11111111

DEF CAUGHT_GENDER_MASK   EQU %10000000
DEF CAUGHT_LOCATION_MASK EQU %01111111

DEF CAUGHT_BY_UNKNOWN EQU 0
DEF CAUGHT_BY_GIRL    EQU 1
DEF CAUGHT_BY_BOY     EQU 2

DEF CAUGHT_EGG_LEVEL EQU 1

DEF MON_CRY_LENGTH EQU 6

; maximum number of party pokemon
DEF PARTY_LENGTH EQU 6

; boxes
DEF MONS_PER_BOX EQU 20

DEF MONDB_ENTRIES    EQU 174 ; per PokeDB bank (one 8 KB SRAM bank each)
DEF NUM_POKEDB_BANKS EQU 3   ; SRAM banks 2, 3 and 5 (see layout.link)
DEF MIN_MONDB_SLACK  EQU 10
DEF NUM_BOXES        EQU (MONDB_ENTRIES * NUM_POKEDB_BANKS - MIN_MONDB_SLACK) / MONS_PER_BOX ; 25
; Each box slot stores its PokeDB bank minus 1 in 2 bits (newbox Banks/BanksHi).
assert 2 <= NUM_POKEDB_BANKS && NUM_POKEDB_BANKS <= 4
assert NUM_BOXES < 100 ; default box names have at most 2 digits

; hall of fame
; hof_mon: species (16-bit index, high byte first), id, unown form, dvs, level, nicknames
DEF HOF_MON_LENGTH EQU 2 + 2 + 1 + 2 + 1 + (MON_NAME_LENGTH - 1) ; $12
; hall_of_fame: win count, party, terminator
DEF HOF_LENGTH EQU 1 + HOF_MON_LENGTH * PARTY_LENGTH + 1 ; $6e
; Slots 0 (latest) and 1 (first), see AddHallOfFameEntry.
DEF NUM_HOF_TEAMS EQU 2

; evolution types (used in data/pokemon/evos_attacks.asm)
	const_def 1
	const EVOLVE_LEVEL
	const EVOLVE_ITEM
	const EVOLVE_TRADE
	const EVOLVE_HAPPINESS
	const EVOLVE_STAT

; EVOLVE_HAPPINESS triggers
	const_def 1
	const TR_ANYTIME
	const TR_MORNDAY
	const TR_EVENITE

; EVOLVE_STAT triggers
	const_def 1
	const ATK_GT_DEF
	const ATK_LT_DEF
	const ATK_EQ_DEF

; wild data

DEF NUM_GRASSMON EQU 7 ; data/wild/*_grass.asm table size
DEF NUM_WATERMON EQU 3 ; data/wild/*_water.asm table size

DEF WILDMON_SIZE EQU 3 ; wildmon: level, 16-bit species index
DEF GRASS_WILDDATA_LENGTH EQU 2 + 3 + NUM_GRASSMON * WILDMON_SIZE * 3
DEF WATER_WILDDATA_LENGTH EQU 2 + 1 + NUM_WATERMON * WILDMON_SIZE
DEF FISHGROUP_DATA_LENGTH EQU 1 + 2 * 3

; a Safari Zone area's lists in SafariZoneMons (data/wild/safari_mons.asm)
	const_def
	const SAFARI_LIST_MORN
	const SAFARI_LIST_DAY
	const SAFARI_LIST_NITE
	const SAFARI_LIST_SURF
	const SAFARI_LIST_OLD_ROD
	const SAFARI_LIST_GOOD_ROD
	const SAFARI_LIST_SUPER_ROD
DEF NUM_SAFARI_LISTS EQU const_value

DEF NUM_ROAMMON_MAPS EQU 16 ; RoamMaps table size (see data/wild/roammon_maps.asm)
DEF NUM_ROAMMONS EQU 2 ; G/S is three, and wram still has 3 roamers
 ; but  Crystal only has 2. please change this if you want to use the 3rd

; treemon sets
; TreeMons indexes (see data/wild/treemons.asm)
	const_def
	const TREEMON_SET_GROVE    ; early towns and routes
	const TREEMON_SET_FOREST   ; Ilex Forest, Azalea
	const TREEMON_SET_MEADOW   ; mid-game routes
	const TREEMON_SET_CITY     ; mid-game cities
	const TREEMON_SET_LAKE     ; Lake of Rage area
	const TREEMON_SET_CANYON   ; rocky routes
	const TREEMON_SET_HIGHLAND ; late routes
	const TREEMON_SET_SUMMIT   ; Blackthorn, Silver Cave
DEF NUM_TREEMON_SETS EQU const_value

; % chance that a headbutted tree holds a Pokemon
DEF TREEMON_ENCOUNTER_CHANCE EQU 70

; rock smash sets
; RockSmashMons indexes (see data/wild/treemons.asm)
	const_def
	const ROCKSMASH_SET_CAVE     ; Dark Cave
	const ROCKSMASH_SET_RUINS    ; Burned Tower
	const ROCKSMASH_SET_COAST    ; Cianwood
	const ROCKSMASH_SET_MOUNTAIN ; Mt. Mortar
	const ROCKSMASH_SET_CLIFF    ; Route 12
	const ROCKSMASH_SET_GLACIER  ; Ice Path
DEF NUM_ROCKSMASH_SETS EQU const_value

; % chance that a smashed rock holds a Pokemon
DEF ROCKSMASH_ENCOUNTER_CHANCE EQU 70

; ChangeHappiness arguments (see data/events/happiness_changes.asm)
	const_def 1
	const HAPPINESS_GAINLEVEL         ; 01
	const HAPPINESS_USEDITEM          ; 02
	const HAPPINESS_USEDXITEM         ; 03
	const HAPPINESS_GYMBATTLE         ; 04
	const HAPPINESS_LEARNMOVE         ; 05
	const HAPPINESS_FAINTED           ; 06
	const HAPPINESS_POISONFAINT       ; 07
	const HAPPINESS_BEATENBYSTRONGFOE ; 08
	const HAPPINESS_OLDERCUT1         ; 09
	const HAPPINESS_OLDERCUT2         ; 0a
	const HAPPINESS_OLDERCUT3         ; 0b
	const HAPPINESS_YOUNGCUT1         ; 0c
	const HAPPINESS_YOUNGCUT2         ; 0d
	const HAPPINESS_YOUNGCUT3         ; 0e
	const HAPPINESS_BITTERPOWDER      ; 0f
	const HAPPINESS_ENERGYROOT        ; 10
	const HAPPINESS_REVIVALHERB       ; 11
	const HAPPINESS_GROOMING          ; 12
	const HAPPINESS_GAINLEVELATHOME   ; 13
	const HAPPINESS_PHOTOGRAPH        ; 14
DEF NUM_HAPPINESS_CHANGES EQU const_value - 1

; significant happiness values
DEF BASE_HAPPINESS        EQU 70
DEF FRIEND_BALL_HAPPINESS EQU 150
DEF HAPPINESS_TO_EVOLVE   EQU 180
DEF HAPPINESS_THRESHOLD_1 EQU 100
DEF HAPPINESS_THRESHOLD_2 EQU 200

; PP
DEF PP_UP_MASK EQU %11000000
DEF PP_UP_ONE  EQU %01000000
DEF PP_MASK    EQU %00111111

DEF BUG_CONTEST_SHINY_BONUS EQU 50

; significant EV values
DEF MAX_EV EQU 252

DEF PARTY_LV EQU 220
DEF TRMON_MIN_BADGES EQU $fe
