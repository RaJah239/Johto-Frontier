DEF BATTLETOWER_PARTY_LENGTH EQU 3
DEF BATTLETOWER_STREAK_LENGTH EQU 3

DEF BATTLETOWER_NUM_UNIQUE_TRAINERS EQU 70

DEF BATTLETOWER_TRAINERDATALENGTH EQU 18 * 2 ; $24
DEF BATTLE_TOWER_STRUCT_LENGTH EQU NAME_LENGTH + 6 * NICKNAMED_MON_STRUCT_LENGTH + BATTLETOWER_TRAINERDATALENGTH ; $191

; Compact Battle Tower pool records (see data/battle_tower/parties.asm)
DEF BATTLETOWER_MON_STRUCT_LENGTH EQU 2 + 1 + NUM_MOVES * 2 + 1 + 1 ; 16-bit species, item, 16-bit moves, nature, hidden power type
DEF BATTLETOWER_CHALLENGE_POOL_ENTRY_LENGTH EQU 1 + 2 + 2 ; bank, address, 16-bit count
DEF BATTLETOWER_ENEMY_PARTY_LENGTH EQU 6
DEF BATTLETOWER_LEVEL EQU 50 ; both Battle Tower teams always fight at this level

; Battle Factory replaces Random Battle, retaining six rentals for three rounds.
DEF BATTLE_FACTORY_MAX_EXCHANGES EQU 2
; wPartyCount to wPartyMonIndexHighEnd: the party, its names and index high bits
DEF BATTLE_FACTORY_PARTY_DATA_LENGTH EQU 2 + PARTY_LENGTH + PARTY_LENGTH * (PARTYMON_STRUCT_LENGTH + NAME_LENGTH + MON_NAME_LENGTH + 1)
DEF BATTLE_FACTORY_CHECK EQU $bf

; Dueling Book: registered opponent teams (see engine/events/custom_teams.asm)
DEF NUM_CUSTOM_TEAMS EQU 90
DEF CUSTOM_TEAM_MENU_ROWS EQU 5
DEF CUSTOM_TEAM_BATTLE_F EQU 1 ; wInBattleTowerBattle bit: registered-team battle
DEF CUSTOM_TEAM_LEVEL EQU 50 ; registered teams always fight at this level
DEF CUSTOM_TEAM_TRAINER_CLASS EQU POKEMANIAC
DEF CUSTOM_TEAM_CHECK EQU $c6

; one registered Pokemon: species, held item, moves, Hidden Power type, Unown
; form (letter and shininess), DVs
DEF CUSTOM_TEAM_MON_LENGTH EQU 1 + 1 + NUM_MOVES + 1 + 1 + 2
; one team: size (0 = empty slot), name, PARTY_LENGTH Pokemon (unused ones zeroed),
; then a word per Pokemon with index bits 8-10 of its species and moves
DEF CUSTOM_TEAM_NAME EQU 1
DEF CUSTOM_TEAM_MONS EQU CUSTOM_TEAM_NAME + NAME_LENGTH
DEF CUSTOM_TEAM_HIGH_BITS EQU CUSTOM_TEAM_MONS + PARTY_LENGTH * CUSTOM_TEAM_MON_LENGTH
DEF CUSTOM_TEAM_LENGTH EQU CUSTOM_TEAM_HIGH_BITS + PARTY_LENGTH * 2

; wFactoryMessage values
	const_def 1
	const FACTORYMSG_NO_SWAPS_LEFT
	const FACTORYMSG_ALREADY_ON_TEAM

; The exchange screen's offers: each mini's two frames as background tiles
; (8 per offer, in vTiles2; bit 2 picks the frame) in BG palettes 1-6
DEF FACTORY_BG_MINI_TILE EQU $00
	assert FACTORY_BG_MINI_TILE % 8 == 0
DEF FACTORY_MINI_FRAME_F EQU 2
; ...and each slot's whole name in the variable-width font, in its own tiles
; (FACTORY_NAME_TILES per slot, your six then the offers) in VRAM bank 1 vTiles5
DEF FACTORY_NAME_TILE  EQU $00
DEF FACTORY_NAME_TILES EQU 7
; ...and the hint line's START button, like the font's "<se><le><ct>", after them
DEF FACTORY_START_TILE  EQU FACTORY_NAME_TILE + 2 * PARTY_LENGTH * FACTORY_NAME_TILES
DEF FACTORY_START_TILES EQU 3
; ...and the tags' letters in one color each (FactoryMenu_TagGlyphs)
DEF FACTORY_TAG_TILE  EQU FACTORY_START_TILE + FACTORY_START_TILES
DEF FACTORY_TAG_TILES EQU 12
; ...the divider left of the offers' cursor: plain, and with "▶"
DEF FACTORY_DIVIDER_TILE  EQU FACTORY_TAG_TILE + FACTORY_TAG_TILES
DEF FACTORY_DIVIDER_TILES EQU 2
	assert FACTORY_DIVIDER_TILE + FACTORY_DIVIDER_TILES <= $80
; The info box's type icons in VRAM bank 1 ($80 on, vTiles4), in fixed cells:
; FactoryMenu_ShowTypeIcons changes their graphics and colors in one frame
DEF FACTORY_TYPE_ICON_TILE   EQU $80
DEF FACTORY_TYPE_ICON_TILES  EQU 8 ; two 4-tile icons
; ...then each slot's held item in the variable-width font, like the names
DEF FACTORY_ITEM_TILE  EQU FACTORY_TYPE_ICON_TILE + FACTORY_TYPE_ICON_TILES
DEF FACTORY_ITEM_TILES EQU 8
	assert FACTORY_ITEM_TILE + 2 * PARTY_LENGTH * FACTORY_ITEM_TILES <= $100

; Challenge pools (see BattleTowerChallengePools)
	const_def
	const BATTLETOWER_POOL_ELITE
	const BATTLETOWER_POOL_CHAMP
DEF NUM_BATTLETOWER_POOLS EQU _RS

; Challenges (wBTChoiceOfLvlGroup values; see the room menu)
	const_def 1
	const BATTLETOWER_CHALLENGE_ELITE
	const BATTLETOWER_CHALLENGE_CHAMP
DEF NUM_BATTLETOWER_CHALLENGES EQU _RS - 1

; BattleTowerAction setval arguments (see engine/events/battle_tower/battle_tower.asm)
	const_def
	const BATTLETOWERACTION_CHECK_EXPLANATION_READ
	const BATTLETOWERACTION_SET_EXPLANATION_READ
	const BATTLETOWERACTION_GET_CHALLENGE_STATE
	const BATTLETOWERACTION_SAVE_AND_QUIT
	const BATTLETOWERACTION_CHALLENGECANCELED
	const BATTLETOWERACTION_SAVELEVELGROUP
	const BATTLETOWERACTION_LOADLEVELGROUP
	const BATTLETOWERACTION_CHECKSAVEFILEISYOURS
	const BATTLETOWERACTION_0A
	const BATTLETOWERACTION_GSBALL
	const_skip ; reserved action
	const BATTLETOWERACTION_0F ; check w3_d090
	const BATTLETOWERACTION_14 ; if save file is yours: bit 0, [sBattleTowerSaveFileFlags]
	const BATTLETOWERACTION_15 ; set 0, [sBattleTowerSaveFileFlags]
	const BATTLETOWERACTION_RESETDATA ; clear data
	const BATTLETOWERACTION_GIVEREWARD ; give reward
	const BATTLETOWERACTION_1C ; set won challenge
	const BATTLETOWERACTION_1D ; set received reward
	const BATTLETOWERACTION_CHOOSEREWARD ; save options
	const BATTLETOWERACTION_SAVEOPTIONS

; BattleTowerAction return values
; - from BATTLETOWERACTION_GSBALL
DEF GS_BALL_AVAILABLE EQU $b

; BattleTowerText arguments (see engine/events/battle_tower/trainer_text.asm)
	const_def 1
	const BATTLETOWERTEXT_INTRO
	const BATTLETOWERTEXT_WIN_TEXT
	const BATTLETOWERTEXT_LOSS_TEXT

; sBattleTowerChallengeState values
	const_def
	const BATTLETOWER_NO_CHALLENGE
	const BATTLETOWER_SAVED_AND_LEFT
	const BATTLETOWER_CHALLENGE_IN_PROGRESS
	const BATTLETOWER_WON_CHALLENGE
	const BATTLETOWER_RECEIVED_REWARD
