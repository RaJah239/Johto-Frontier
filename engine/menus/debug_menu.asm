; Debug ROM only. The start menu's Debug entry (engine/menus/start_menu.asm) runs
; DebugMenuScript; B in it reopens the start menu. #mon & Item and Unlock Flags
; open submenus; B in one goes back to the Debug menu, and each pick in one comes
; back to it. Give #mon and Give Item
; edit the gift in a full-screen box (DebugGive_Edit): up/down choose a row,
; left/right change it by 1 (by 10 with SELECT held; past either end it wraps),
; A gives, B backs out.

DebugMenuScript::
.menu
	loadmenu .MenuHeader
	verticalmenu
	iffalse .exit
	closewindow
	ifequal 1, .DebugBasics
	ifequal 2, .PokemonItem
	ifequal 3, .AllBadges
	ifequal 4, .FillPokedex
	ifequal 5, .DebugPaletteEditor
	ifequal 6, .UnlockFlags
	ifequal 7, .UnownViewer
	ifequal 8, .ViewAnimations
.exit
	; B: back to the start menu, cursor on Debug. Clear the HMENURETURN_SCRIPT the
	; Debug pick left, or closing the start menu (e.g. Save) runs this script again.
	loadmem hMenuReturn, 0
	farsjump StartMenuReopenScript

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 8 ; items
	db "Debug Basics@"
	db "#mon & Item@"
	db "All Badges@"
	db "#dex Completed@"
	db "Palette Editor@"
	db "Unlock Flags@"
	db "View Unown@"
	db "View Animations@"

.DebugBasics
	opentext
	; party
	givepoke MAGIKARP, 49
	; 1st mon moves
	loadmem wPartyMon1Moves+0, ZEN_HEADBUTT
	loadmem wPartyMon1Moves+1, SPLASH
	loadmem wPartyMon1Moves+2, LOVELY_KISS
	loadmem wPartyMon1Moves+3, EXTREMESPEED
	closetext
	; tms
	callasm DebugGiveTenOfEachTM

	; all fly points
	setflag ENGINE_FLYPOINT_ROUTE_20
	setflag ENGINE_FLYPOINT_INDIGO_PLATEAU
	setflag ENGINE_FLYPOINT_NEW_BARK
	setflag ENGINE_FLYPOINT_CHERRYGROVE
	setflag ENGINE_FLYPOINT_VIOLET
	setflag ENGINE_FLYPOINT_RUINS_OF_ALPH
	setflag ENGINE_FLYPOINT_UNION_CAVE
	setflag ENGINE_FLYPOINT_AZALEA
	setflag ENGINE_FLYPOINT_CIANWOOD
	setflag ENGINE_FLYPOINT_GOLDENROD
	setflag ENGINE_FLYPOINT_NATIONAL_PARK
	setflag ENGINE_FLYPOINT_OLIVINE
	setflag ENGINE_FLYPOINT_POWER_PLANT
	setflag ENGINE_FLYPOINT_ECRUTEAK
	setflag ENGINE_FLYPOINT_MT_MORTAR_SQUARE
	setflag ENGINE_FLYPOINT_MAHOGANY
	setflag ENGINE_FLYPOINT_LAKE_OF_RAGE
	setflag ENGINE_FLYPOINT_BLACKTHORN
	setflag ENGINE_FLYPOINT_SILVER_CAVE
	; full pokegear
	setflag ENGINE_POKEGEAR
	setflag ENGINE_PHONE_CARD
	setflag ENGINE_MAP_CARD
	setflag ENGINE_RADIO_CARD
	setflag ENGINE_PAGER_CARD
	; all PPS calls
	setflag ENGINE_PAGER_CUT
	setflag ENGINE_PAGER_FLY
	setflag ENGINE_PAGER_SURF
	setflag ENGINE_PAGER_STRENGTH
	setflag ENGINE_PAGER_FLASH
	setflag ENGINE_PAGER_WHIRLPOOL
	setflag ENGINE_PAGER_WATERFALL
	setflag ENGINE_PAGER_ROCK_SMASH
	setflag ENGINE_PAGER_HEADBUTT
	setflag ENGINE_PAGER_SWEET_SCENT
	setflag ENGINE_START_MENU_WARP
	; pokedex
	setflag ENGINE_POKEDEX
	givemoney YOUR_MONEY, MAX_MONEY
	; key items
;	giveitem MUSIC_PLAYER
	giveitem POCKET_PC
	giveitem TYPE_CHART
	giveitem SCORE_CARD
	giveitem BICYCLE
	clearflag ENGINE_BIKE_SHOP_CALL_ENABLED
	setevent EVENT_GOT_BICYCLE
	setmapscene DAY_CARE, SCENE_DAYCARE_NOOP
	setmapscene ROUTE_19, SCENE_ROUTE19_NOOP
	giveitem COIN_CASE
	givecoins MAX_COINS
	; all rods
	giveitem OLD_ROD
	giveitem GOOD_ROD
	giveitem SUPER_ROD
	; overworld calls
	giveitem SQUIRTBOTTLE
	; useful items
	giveitem RARE_CANDY, MAX_ITEM_STACK
	giveitem MAX_REPEL, MAX_ITEM_STACK
	giveitem ESCAPE_ROPE, MAX_ITEM_STACK
	giveitem SACRED_ASH, MAX_ITEM_STACK
	giveitem MULCH, MAX_ITEM_STACK
	; vitamins
	giveitem HYPER_EV_UP, MAX_ITEM_STACK
	giveitem EXP_CANDY_XS, MAX_ITEM_STACK
	giveitem EXP_CANDY_S, MAX_ITEM_STACK
	giveitem EXP_CANDY_M, MAX_ITEM_STACK
	giveitem EXP_CANDY_L, MAX_ITEM_STACK
	giveitem EXP_CANDY_XL, MAX_ITEM_STACK
	; loot
	giveitem CRYSTAL, MAX_ITEM_STACK
	giveitem NUGGET, MAX_ITEM_STACK
;	giveitem SILVER_LEAF, MAX_ITEM_STACK
;	giveitem GOLD_LEAF, MAX_ITEM_STACK
	; fossils
;	giveitem HELIX_FOSSIL
;	giveitem OLD_AMBER
;	giveitem ROOT_FOSSIL
	; all balls
	giveitem MASTER_BALL, MAX_ITEM_STACK
	giveitem SHINY_BALL, MAX_ITEM_STACK
	giveitem POKE_BALL, MAX_ITEM_STACK
	giveitem GREAT_BALL, MAX_ITEM_STACK
	giveitem ULTRA_BALL, MAX_ITEM_STACK
	giveitem HEAVY_BALL, MAX_ITEM_STACK
	giveitem LURE_BALL, MAX_ITEM_STACK
	giveitem FAST_BALL, MAX_ITEM_STACK
	giveitem FRIEND_BALL, MAX_ITEM_STACK
	giveitem MOON_BALL, MAX_ITEM_STACK
	giveitem LOVE_BALL, MAX_ITEM_STACK
	; fruits
	giveitem SILVER_BERRY, MAX_ITEM_STACK
	giveitem GOLD_BERRY, MAX_ITEM_STACK
	; battle items
	giveitem EVERSTONE, MAX_ITEM_STACK
	giveitem TRICK_STICK, MAX_ITEM_STACK
	giveitem GRIP_CLAW, MAX_ITEM_STACK
	giveitem CATCH_CHARM, MAX_ITEM_STACK
	giveitem ASSAULT_VEST, MAX_ITEM_STACK
	giveitem LIFE_ORB, MAX_ITEM_STACK
	giveitem CHOICE_BAND, MAX_ITEM_STACK
	giveitem CHOICE_SPECS, MAX_ITEM_STACK
	giveitem MUSCLE_BAND, MAX_ITEM_STACK
	giveitem WISE_GLASSES, MAX_ITEM_STACK
	giveitem HEAVY_BOOTS, MAX_ITEM_STACK
	giveitem FLAME_ORB, MAX_ITEM_STACK
	giveitem TOXIC_ORB, MAX_ITEM_STACK
	giveitem WIDE_LENS, MAX_ITEM_STACK
	giveitem ZOOM_LENS, MAX_ITEM_STACK
	giveitem HASTE_HERB, MAX_ITEM_STACK
	giveitem X_ACCURACY, MAX_ITEM_STACK
	giveitem RAIN_SHARD, MAX_ITEM_STACK
	giveitem SUN_SHARD, MAX_ITEM_STACK
	giveitem SAND_SHARD, MAX_ITEM_STACK
	giveitem FROST_SHARD, MAX_ITEM_STACK
	; intro events
	addcellnum PHONE_MOM
	setmapscene PLAYERS_HOUSE_1F, $1
	setmapscene BATTLE_PLAZA, SCENE_BATTLE_PLAZA_NOOP
	setmapscene ROUTE_21, SCENE_ROUTE_21_NOOP
	setmapscene NEW_BARK_TOWN, SCENE_NEWBARKTOWN_NOOP
	setevent EVENT_PLAYERS_HOUSE_MOM_1
	clearevent EVENT_PLAYERS_HOUSE_MOM_2

	; to change DST to test phone numbers
	setevent EVENT_FIRST_TIME_BANKING_WITH_MOM
	setevent EVENT_GOT_A_POKEMON_FROM_ELM
	special HealParty
	warp NONE, 0, 0
	end

.PokemonItem
	loadmenu .PokemonItemMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .GiveMon
	ifequal 2, .GiveItem
	sjump .menu

.PokemonItemMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .PokemonItemMenuData
	db 1 ; default option

.PokemonItemMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 2 ; items
	db "Give #mon@"
	db "Give Item@"

.GiveMon
	special DebugGiveMon
	iffalse .PokemonItem
	ifequal 2, .PartyFull
	writethistext
		text "Gave @"
		text_ram wStringBuffer3
		text "!"
		done
	waitbutton
	sjump .PokemonItem

.PartyFull
	writethistext
		text "The party is full!"
		done
	waitbutton
	sjump .PokemonItem

.GiveItem
	special DebugGiveItem
	iffalse .PokemonItem
	ifequal 2, .BagFull
	writethistext
		text "Gave @"
		text_ram wStringBuffer3
		text "!"
		done
	waitbutton
	sjump .PokemonItem

.BagFull
	writethistext
		text "No room in the"
		line "Bag for that!"
		done
	waitbutton
	sjump .PokemonItem

.AllBadges
	writethistext
		text "All badges"
		line "acquired!"
		done
	waitbutton
	playsound SFX_1ST_PLACE
	waitsfx
	; all badges
	setflag ENGINE_ZEPHYRBADGE
	setflag ENGINE_HIVEBADGE
	setflag ENGINE_PLAINBADGE
	setflag ENGINE_FOGBADGE
	setflag ENGINE_STORMBADGE
	setflag ENGINE_MINERALBADGE
	setflag ENGINE_GLACIERBADGE
	setflag ENGINE_RISINGBADGE
	sjump .menu

.FillPokedex
	special FillPokedex
	writethistext
		text "#dex Completed!"
		line "#mon Master!"
		done
	waitbutton
	playsound SFX_1ST_PLACE
	waitsfx
	sjump .menu

.UnlockFlags
	loadmenu .UnlockFlagsMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .UnlockPokedex
	ifequal 2, .UnownDex
	ifequal 3, .UnlockPokegear
	ifequal 4, .UnlockMap
	ifequal 5, .UnlockRadio
	ifequal 6, .UnlockMods
	ifequal 7, .UnlockWarpMenu
	sjump .menu

.UnlockFlagsMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .UnlockFlagsMenuData
	db 1 ; default option

.UnlockFlagsMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 7 ; items
	db "#dex@"
	db "Unown Dex@"
	db "#Gear@"
	db "Map@"
	db "Radio@"
	db "Mods@"
	db "Warp Menu@"

.UnlockPokedex
	setflag ENGINE_POKEDEX
	writethistext
		text "#dex unlocked!"
		done
	sjump .Unlocked

.UnownDex
	setflag ENGINE_UNOWN_DEX
	special DebugUnlockUnownDex
	writethistext
		text "Unown Dex unlocked"
		line "and every Unown"
		cont "caught!"
		done
	sjump .Unlocked

.UnlockPokegear
	setflag ENGINE_POKEGEAR
	setflag ENGINE_PHONE_CARD
	setflag ENGINE_PAGER_CARD
	writethistext
		text "#Gear unlocked"
		line "with its Phone"
		cont "and Pager!"
		done
	sjump .Unlocked

.UnlockMap
	setflag ENGINE_MAP_CARD
	writethistext
		text "#Gear Map"
		line "unlocked!"
		done
	sjump .Unlocked

.UnlockRadio
	setflag ENGINE_RADIO_CARD
	writethistext
		text "#Gear Radio"
		line "unlocked!"
		done
	sjump .Unlocked

.UnlockMods
	; every mod, and with them the start menu's Mods entry
	special GiveAllMods
	writethistext
		text "Every mod is now"
		line "yours! Check Mods"
		cont "in the menu."
		done
	sjump .Unlocked

.UnlockWarpMenu
	setflag ENGINE_START_MENU_WARP
	writethistext
		text "Warp Menu"
		line "unlocked!"
		done
.Unlocked
	playsound SFX_ITEM
	waitsfx
	waitbutton
	sjump .UnlockFlags

.UnownViewer
	special SetAllUnownCaught
	special ViewUnown
	endtext

.ViewAnimations
	writethistext
		text "Use any move to"
		line "see every move's"
		cont "animation, A-Z."

		para "B stops them."
		done
	yesorno
	iffalse_endtext
	closetext
	special SetDebugAnimationBattle
	loadwildmon HOOTHOOT, 5
	startbattle
	reloadmap
	end

.DebugPaletteEditor
	writethistext
		text "I mix #mon"
		line "paints as a hobby."

		para "I can edit 32"
		line "unique #mon"
		cont "and then you'd have"
		cont "default some to"
		cont "do more."

		para "Shall I change a"
		line "colour or return"
		cont "one to default?"
		done
	loadmenu .PaletteMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .change
	ifequal 2, .restore
	jumpthisopenedtext
		text "No? That's a"
		line "shame. Come back"
		cont "anytime."
		done

.change
	special MonPaletteEditor
	ifequal 0, .NextTime
	ifequal 1, .NiceWork
	ifequal 3, .Egg
	jumpthisopenedtext
		text "Sorry, only 32 can"
		line "be adjusted."

		para "Set back another"
		line "to default so you"
		cont "can edit more."
		done

.restore
	special MonPaletteReset
	ifequal 1, .restored
	ifequal 2, .alreadyDefault
	ifequal 3, .Egg
	waitendtext

.restored
	jumpthisopenedtext
		text "Done! That's back"
		line "to its original"
		cont "colours."
		done

.alreadyDefault
	jumpthisopenedtext
		text "Hmm? That one"
		line "already has its"
		cont "original colours."
		done

.NiceWork
	jumpthisopenedtext
		text "Nice work!"
		done

.NextTime
	jumpthisopenedtext
		text "Next time, then!"
		done

.Egg
	jumpthisopenedtext
		text "Sorry, you can't"
		line "edit an Egg!"
		done

.PaletteMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 6, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw .PaletteMenuData
	db 1 ; default option

.PaletteMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 2 ; items
	db "Change colours@"
	db "Return to default@"

; the editor's rows
	const_def
	const DEBUGROW_NUMBER  ; a plain number
	const DEBUGROW_SPECIES ; a species: its number and name
	const DEBUGROW_ITEM    ; an item (or none): its number and name
	const DEBUGROW_MOVE    ; a move (or none): its number and name

MACRO debug_row
; label, value, min, max, DEBUGROW_* kind
	dw \1, \2
	db \3, \4, \5
ENDM
DEF DEBUGROW_LENGTH EQU 7

DEF DEBUGGIVE_NUM_X EQU 15 ; each row's number; its name is on the line below

DebugGiveTenOfEachTM:
; wTMsHMs is a count per TM/HM, TMs first.
	ld hl, wTMsHMs
	ld b, NUM_TMS
	ld a, 10
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

DebugUnlockUnownDex::
; Every Unown form caught, and Unown seen and caught (the script sets
; ENGINE_UNOWN_DEX): the Pokédex's Unown Mode.
	farcall SetAllUnownCaught
	ld a, [wFirstUnownSeen]
	and a
	jr nz, .first_seen
	ld a, UNOWN_A
	ld [wFirstUnownSeen], a
.first_seen
	ld a, UNOWN - 1
	jmp SetSeenAndCaughtMon

DebugGiveMon::
; wScriptVar = 0 if backed out, 1 if given (wStringBuffer3 = its name), 2 if the
; party is full. Moves left all "------" keep the ones it would learn by its level.
	ld a, 1
	ld [wDebugGiveSpecies], a
	ld a, MAX_LEVEL
	ld [wDebugGiveLevel], a
	xor a
	ld [wDebugGiveItem], a
	ld hl, wDebugGiveMoves
rept NUM_MOVES
	ld [hli], a
endr
	ld hl, DebugGiveMonRows
	ld b, (DebugGiveMonRows.End - DebugGiveMonRows) / DEBUGROW_LENGTH
	call DebugGive_Edit
	jmp c, DebugGive_BackedOut
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jmp nc, DebugGive_NoRoom
	ld a, [wDebugGiveSpecies]
	ld [wCurPartySpecies], a
	ld a, [wDebugGiveLevel]
	ld [wCurPartyLevel], a
	xor a ; PARTYMON
	ld [wMonType], a
	farcall TryAddMonToParty
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	call AddNTimes
	ld a, [wDebugGiveItem]
	ld [hli], a
	assert MON_MOVES == MON_ITEM + 1
	ld a, [wDebugGiveMoves]
	ld b, a
	ld a, [wDebugGiveMoves + 1]
	or b
	ld b, a
	ld a, [wDebugGiveMoves + 2]
	or b
	ld b, a
	ld a, [wDebugGiveMoves + 3]
	or b
	jr z, .named ; no moves picked
	push hl
	ld de, wDebugGiveMoves
	ld b, NUM_MOVES
.copy_moves
	ld a, [de]
	inc de
	ld [hli], a
	dec b
	jr nz, .copy_moves
	pop hl
	; each move's full PP
	push hl
	ld bc, MON_PP - MON_MOVES
	add hl, bc
	ld d, h
	ld e, l
	pop hl
	ld b, NUM_MOVES
.pp
	ld a, [hli]
	and a
	jr z, .got_pp
	push hl
	push bc
	dec a
	ld hl, Moves + MOVE_PP
	ld bc, MOVE_LENGTH
	call AddNTimes
	ld a, BANK(Moves)
	call GetFarByte
	pop bc
	pop hl
.got_pp
	ld [de], a
	inc de
	dec b
	jr nz, .pp
.named
	ld a, [wDebugGiveSpecies]
	ld [wNamedObjectIndex], a
	call GetPokemonName
	; fallthrough

DebugGive_Given:
; the gift's name, in wStringBuffer1, for the script's text
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
	ld bc, ITEM_NAME_LENGTH
	call CopyBytes
	ld a, 1
	ld [wScriptVar], a
	ret

DebugGive_NoRoom:
	ld a, 2
	ld [wScriptVar], a
	ret

DebugGive_BackedOut:
	xor a
	ld [wScriptVar], a
	ret

DebugGiveItem::
; wScriptVar = 0 if backed out, 1 if given (wStringBuffer3 = its name), 2 if
; there's no room in the Bag.
	ld a, 1
	ld [wDebugGiveItem], a
	ld [wDebugGiveQuantity], a
	ld hl, DebugGiveItemRows
	ld b, (DebugGiveItemRows.End - DebugGiveItemRows) / DEBUGROW_LENGTH
	call DebugGive_Edit
	jr c, DebugGive_BackedOut
	ld a, [wDebugGiveItem]
	ld [wCurItem], a
	ld a, [wDebugGiveQuantity]
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	jr nc, DebugGive_NoRoom
	ld a, [wDebugGiveItem]
	ld [wNamedObjectIndex], a
	call GetItemName
	jr DebugGive_Given

DebugGiveMonRows:
	debug_row .Species, wDebugGiveSpecies,   1,       NUM_POKEMON, DEBUGROW_SPECIES
	debug_row .Level,   wDebugGiveLevel,     1,       MAX_LEVEL,   DEBUGROW_NUMBER
	debug_row .Item,    wDebugGiveItem,      NO_ITEM, NUM_ITEMS,   DEBUGROW_ITEM
	debug_row .Move1,   wDebugGiveMoves + 0, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move2,   wDebugGiveMoves + 1, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move3,   wDebugGiveMoves + 2, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move4,   wDebugGiveMoves + 3, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
.End

.Species: db "#mon@"
.Level:   db "Level@"
.Item:    db "Held item@"
.Move1:   db "Move 1@"
.Move2:   db "Move 2@"
.Move3:   db "Move 3@"
.Move4:   db "Move 4@"

DebugGiveItemRows:
	; items, then TMs and HMs
	debug_row .Item,     wDebugGiveItem,     1, TM01 + NUM_TMS + NUM_HMS - 1, DEBUGROW_ITEM
	debug_row .Quantity, wDebugGiveQuantity, 1, MAX_ITEM_STACK,               DEBUGROW_NUMBER
.End

.Item:     db "Item@"
.Quantity: db "Quantity@"

DebugGive_Edit:
; Edit the b rows at hl. Return carry if backed out with B.
	ld a, l
	ld [wDebugGiveTable], a
	ld a, h
	ld [wDebugGiveTable + 1], a
	ld a, b
	ld [wDebugGiveNumRows], a
	xor a
	ld [wDebugGiveCursor], a
	ldh a, [hInMenu]
	push af
	ld a, TRUE ; held directions repeat
	ldh [hInMenu], a
	ld hl, .MenuHeader
	call LoadMenuHeader
	xor a
	ldh [hBGMapMode], a
	call MenuBox
	call UpdateSprites
.redraw
	call DebugGive_Draw
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .give
	bit B_BUTTON_F, a
	jr nz, .back
	ldh a, [hJoyLast]
	ld b, a
	ld hl, wDebugGiveCursor
	bit D_UP_F, b
	jr nz, .up
	bit D_DOWN_F, b
	jr nz, .down
	ld d, TRUE
	bit D_LEFT_F, b
	jr nz, .change
	ld d, FALSE
	bit D_RIGHT_F, b
	jr nz, .change
	call DelayFrame
	jr .loop

.up
	ld a, [hl]
	and a
	jr nz, .up_ok
	ld a, [wDebugGiveNumRows]
.up_ok
	dec a
	ld [hl], a
	jr .redraw

.down
	ld a, [wDebugGiveNumRows]
	ld c, a
	ld a, [hl]
	inc a
	cp c
	jr c, .down_ok
	xor a
.down_ok
	ld [hl], a
	jr .redraw

.change
; d = TRUE to lower the value; past either end it wraps
	ld e, 1
	ldh a, [hJoyDown]
	bit SELECT_F, a
	jr z, .got_step
	ld e, 10
.got_step
	ld a, [wDebugGiveCursor]
	call DebugGive_GetRow
	inc hl
	inc hl
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = the value
	ld a, [hli]
	ld h, [hl] ; h = max
	ld l, a    ; l = min
	ld a, [bc]
	bit 0, d
	jr nz, .lower
	cp h
	jr z, .to_min
	add e
	jr c, .to_max
	cp h
	jr c, .store
	jr z, .store
.to_max
	ld a, h
	jr .store

.to_min
	ld a, l
	jr .store

.lower
	cp l
	jr z, .to_max
	sub e
	jr c, .to_min
	cp l
	jr c, .to_min
.store
	ld [bc], a
	jmp .redraw

.give
	call PlayClickSFX
	and a
	jr .done

.back
	scf
.done
	call CloseWindow ; keeps f
	pop bc
	ld a, b
	ldh [hInMenu], a
	ret

.MenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw 0 ; no menu data
	db 1 ; default option

DebugGive_GetRow:
; hl = the entry of row a
	ld hl, wDebugGiveTable
	ld c, [hl]
	inc hl
	ld h, [hl]
	ld l, c
	ld bc, DEBUGROW_LENGTH
	jmp AddNTimes

DebugGive_Draw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 1, 1
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call ClearBox
	hlcoord 1, SCREEN_HEIGHT - 3
	ld de, .Help1
	call PlaceString
	hlcoord 1, SCREEN_HEIGHT - 2
	ld de, .Help2
	call PlaceString
	xor a
.rows
	push af
	call .DrawRow
	pop af
	inc a
	ld hl, wDebugGiveNumRows
	cp [hl]
	jr c, .rows
	ld a, [wDebugGiveCursor]
	add a
	inc a
	hlcoord 1, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"
	jmp ApplyTilemap

.Help1: db "←→:1  SELECT:×10@"
.Help2: db "A:Give  B:Back@"

.DrawRow:
; row a at (2, 1 + 2 * a): its label and number, and its name below
	push af
	call DebugGive_GetRow
	pop af
	push hl
	add a
	inc a
	hlcoord 2, 0
	ld bc, SCREEN_WIDTH
	call AddNTimes
	pop de ; the row
	push hl
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a
	inc de
	push de
	ld d, b
	ld e, c
	call PlaceString
	pop de
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a ; bc = the value
	inc de
	inc de
	inc de
	ld a, [de] ; kind
	pop hl
	ld de, DEBUGGIVE_NUM_X - 2
	add hl, de
	push af
	push bc
	push hl
	ld d, b
	ld e, c
	and a
	lb bc, 1, 3
	jr z, .got_digits
	assert DEBUGROW_NUMBER == 0
	ld b, PRINTNUM_LEADINGZEROS | 1
.got_digits
	call PrintNum
	pop hl
	pop de ; the value
	pop af ; kind
	and a
	ret z ; DEBUGROW_NUMBER
	ld bc, SCREEN_WIDTH - (DEBUGGIVE_NUM_X - 3)
	add hl, bc ; (3, the next line)
	push hl
	ld b, a
	ld a, [de]
	ld [wNamedObjectIndex], a
	ld c, a
	ld a, b
	cp DEBUGROW_SPECIES
	jr z, .species
	ld a, c
	and a
	ld de, .None
	jr z, .place
	ld a, b
	cp DEBUGROW_ITEM
	jr z, .item
	call GetMoveName
	jr .place

.item
	call GetItemName
	jr .place

.species
	call GetPokemonName
.place
	pop hl
	jmp PlaceString

.None: db "------@"
