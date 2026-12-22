; 16-bit index conversion tables (ported from pokecrystal16 / CrystalShireEngine).
; Species and moves are stored as 16-bit indexes in ROM data and saves; RAM structs
; hold 8-bit IDs that the tables below map back to their indexes.

; ID16_IDENTITY makes every ID equal the low byte of its index (no table lookups), as
; while the engine was being converted. It is off: IDs come from the tables.
DEF ID16_IDENTITY EQU 0

; constants for 16-bit conversion tables:
; _ENTRIES: number of entries in the table; 8-bit indexes $01, $02, ..., _ENTRIES will point to table entries
; _LOCKED_ENTRIES: number of entries in a reserved ID array; valid IDs stored in this table will be protected from
;                  eviction when the table is garbage collected to make room for new entries (useful to preserve
;                  IDs being used in the current screen, map script, etc.)
; _CACHE_SIZE: number of entries in a fast-retrieval cache table that attempts to make retrieving recently-used
;              indexes faster; must be a power of two (or zero to disable the cache)
; _SAVED_RECENT_INDEXES: circular buffer of recently-allocated IDs, protecting them from eviction and thus simplifying
;                        code that allocates several IDs at once
; _MINIMUM_RESERVED_INDEX: minimum value that will be treated as a special value and not handled through the table;
;                          8-bit IDs that are greater or equal to this value convert to $FF00 + index, and the reverse
;                          conversion is also valid without using the table. This guarantees that high values (such
;                          as $FF), often handled as negative indexes, retain their special meanings without requiring
;                          an allocation
; Each table takes 2 + 2 * _ENTRIES + _LOCKED_ENTRIES + _SAVED_RECENT_INDEXES + _CACHE_SIZE bytes, padded to
; a multiple of $100; these sizes fill exactly $100 each.

DEF MON_TABLE_ENTRIES                EQU 100
DEF MON_TABLE_LOCKED_ENTRIES         EQU  30
DEF MON_TABLE_CACHE_SIZE             EQU  16
DEF MON_TABLE_SAVED_RECENT_INDEXES   EQU   8
DEF MON_TABLE_MINIMUM_RESERVED_INDEX EQU $FE ; keeps EGG ($fe) reserved
; indexes below this have a bit in wPokemonIndexTablePresence (set while the index is in
; the table), so a lookup of a missing index allocates without scanning the table
DEF MON_TABLE_PRESENCE_LIMIT         EQU 512

; Highest 8-bit species ID that can name a species (EGG and 0 excluded). Check IDs
; against this, never against NUM_POKEMON, which bounds indexes.
if ID16_IDENTITY
DEF MAX_SPECIES_ID EQU NUM_POKEMON
else
DEF MAX_SPECIES_ID EQU MON_TABLE_ENTRIES
endc

DEF MOVE_TABLE_ENTRIES                EQU 102
DEF MOVE_TABLE_LOCKED_ENTRIES         EQU  18
DEF MOVE_TABLE_CACHE_SIZE             EQU  16
DEF MOVE_TABLE_SAVED_RECENT_INDEXES   EQU  16
DEF MOVE_TABLE_MINIMUM_RESERVED_INDEX EQU $FF
