; item_attributes struct members (see data/items/attributes.asm)
rsreset
DEF ITEMATTR_PRICE       rw
rsset ITEMATTR_PRICE
DEF ITEMATTR_PRICE_LO    rb
DEF ITEMATTR_PRICE_HI    rb
DEF ITEMATTR_EFFECT      rb
DEF ITEMATTR_PARAM       rb
DEF ITEMATTR_PERMISSIONS rb
DEF ITEMATTR_POCKET      rb
DEF ITEMATTR_HELP        rb
DEF ITEMATTR_STRUCT_LENGTH EQU _RS

; item types
	const_def 1
	const ITEM     ; 1
	const KEY_ITEM ; 2
	const BALL     ; 3
	const TM_HM    ; 4
	const FRUITS   ; 5
	const BATTLE   ; 6
DEF NUM_ITEM_TYPES EQU const_value - 1

; item menu types
; UseItem.dw indexes (see engine/items/pack.asm)
; UseRegisteredItem.SwitchTo indexes (see engine/overworld/select_menu.asm)
	const_def
	const ITEMMENU_NOUSE   ; 0
	const_skip 3
	const ITEMMENU_CURRENT ; 4
	const ITEMMENU_PARTY   ; 5
	const ITEMMENU_CLOSE   ; 6

; item actions
DEF CANT_SELECT_F EQU 6
DEF CANT_TOSS_F   EQU 7

DEF NO_LIMITS   EQU 0
DEF CANT_SELECT EQU 1 << CANT_SELECT_F
DEF CANT_TOSS   EQU 1 << CANT_TOSS_F

; pack pockets
	const_def
	const ITEM_POCKET     ; 0
	const BALL_POCKET     ; 1
	const KEY_ITEM_POCKET ; 2
	const TM_HM_POCKET    ; 3
	const FRUIT_POCKET    ; 4
	const BATTLE_POCKET   ; 5
DEF NUM_POCKETS EQU const_value

DEF MAX_ITEMS     EQU 20
DEF MAX_BALLS     EQU 12
DEF MAX_KEY_ITEMS EQU 25
DEF MAX_PC_ITEMS  EQU 22
DEF MAX_FRUITS    EQU 17
DEF MAX_BATTLES   EQU 32

; Grand Gauntlet dungeon bag: the player's own bag (wTMsHMs up to
; wNumPCItems) is stashed during a run (see engine/events/gg_dungeon_bag.asm)
DEF GG_BAG_LENGTH EQU NUM_TMS + NUM_HMS + (MAX_ITEMS * 2 + 2) + (MAX_KEY_ITEMS + 2) + (MAX_BALLS * 2 + 2) + (MAX_FRUITS * 2 + 2) + (MAX_BATTLES * 2 + 2)
; check byte + bag + last pocket + each pocket's cursor and scroll position
DEF GG_BAG_STASH_LENGTH EQU 1 + GG_BAG_LENGTH + 1 + NUM_POCKETS * 2

DEF MAX_ITEM_STACK EQU 99

; mail
DEF MAIL_LINE_LENGTH      EQU $10
DEF MAIL_MSG_LENGTH       EQU $20
DEF MAILBOX_CAPACITY      EQU 10
DEF MAIL_STRUCT_LENGTH    EQU $2f ; mailmsg struct
DEF MAIL_SRAM_STRUCT_LENGTH EQU MAIL_STRUCT_LENGTH + 1 ; plus the species high byte

; held item effects
	const_def
	const HELD_NONE
	const HELD_BERRY
	const HELD_LIFE_ORB
	const HELD_BERRY_4TH
	const HELD_LEFTOVERS
	const HELD_BERRY_3RD
	const HELD_FLAME_ORB
	const HELD_RESTORE_PP
	const HELD_TOXIC_ORB
	const HELD_CLEANSE_TAG

	const_next 10
	const HELD_HEAL_POISON
	const HELD_HEAL_FREEZE
	const HELD_HEAL_BURN
	const HELD_HEAL_SLEEP
	const HELD_HEAL_PARALYZE
	const HELD_HEAL_STATUS
	const HELD_HEAL_CONFUSION

	const_next 20
	const_skip
	const HELD_SPEED_UP
	const HELD_SET_RAIN
	const HELD_SET_SUN
	const HELD_SET_SAND
	const HELD_SET_SNOW

	const_next 30
	const HELD_MUSCLE_BAND
	const HELD_ACCURACY_UP
	const HELD_EVASION_UP
	const HELD_GRIP_CLAW
	const HELD_EXPERT_BELT
	const HELD_CHOICE_SCARF
	const_skip
	const_skip
	const HELD_WISE_GLASSES

	const_next 40
	const HELD_CHOICE_BAND
	const HELD_CHOICE_SPECS
	const HELD_EVIOLITE

	const_next 50
	const HELD_NORMAL_BOOST
	const HELD_FIGHTING_BOOST
	const HELD_FLYING_BOOST
	const HELD_POISON_BOOST
	const HELD_GROUND_BOOST
	const HELD_ROCK_BOOST
	const HELD_BUG_BOOST
	const HELD_GHOST_BOOST
	const HELD_FIRE_BOOST
	const HELD_WATER_BOOST
	const HELD_GRASS_BOOST
	const HELD_ELECTRIC_BOOST
	const HELD_PSYCHIC_BOOST
	const HELD_ICE_BOOST
	const HELD_DRAGON_BOOST
	const HELD_DARK_BOOST
	const HELD_STEEL_BOOST
	const HELD_FAIRY_BOOST

	const_next 70
	const HELD_CATCH_CHANCE
	const HELD_HEAVY_BOOTS
	const HELD_ESCAPE
	const HELD_CRITICAL_UP
	const HELD_QUICK_CLAW
	const HELD_FLINCH
	const HELD_AMULET_COIN
	const HELD_BRIGHTPOWDER
	const HELD_ASSAULT_VEST
	const HELD_FOCUS_BAND
	const HELD_FOCUS_SASH
	const HELD_ROCKY_HELMET
	const HELD_PROTECT_PADS
