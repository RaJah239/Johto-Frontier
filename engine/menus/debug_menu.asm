; Debug ROM only. The start menu's Debug entry (engine/menus/start_menu.asm) runs
; DebugMenuScript; B in it reopens the start menu. Freebies and Unlock Flags
; open submenus; B in one goes back to the Debug menu, and each pick in one comes
; back to it. Give #mon, Give Egg (a species row only) and Give Item
; edit the gift in a full-screen box (DebugGive_Edit): up/down choose a row,
; left/right change it by 1 (by 10 with SELECT held; past either end it wraps),
; A gives, B backs out. Give Battle Pts edits 7 score digits and adds them to wBattlePoints.
; Give Stars picks a trainer card star with left/right; A sets its event.

DebugMenuScript::
.menu
	loadmenu .MenuHeader
	verticalmenu
	iffalse .exit
	closewindow
	ifequal 1, .DebugBasics
	ifequal 2, .Freebies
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
	db "Freebies@"
	db "All Badges@"
	db "#dex Completed@"
	db "Palette Editor@"
	db "Unlock Flags@"
	db "View Unown@"
	db "View Animations@"

.DebugBasics
	; party, with no nickname prompts
	callasm DebugGiveBasicsParty
	; party moves
	callasm DebugGiveBasicsMoves
	closetext
	; tms
	callasm DebugGiveTenOfEachTM

	; all fly points
	setflag ENGINE_FLYPOINT_ROUTE_22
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
	setflag ENGINE_FLYPOINT_SAFARI_ZONE_GATE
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
	setflag ENGINE_START_MENU_WARP
	; pokedex
	setflag ENGINE_POKEDEX
	givemoney YOUR_MONEY, MAX_MONEY
	; key items
	giveitem FIELD_GUIDE
	giveitem MUSIC_PLAYER
	giveitem POCKET_PC
	giveitem TYPE_CHART
	giveitem BICYCLE
	clearflag ENGINE_BIKE_SHOP_CALL_ENABLED
	setevent EVENT_GOT_BICYCLE
	setmapscene DAY_CARE, SCENE_DAYCARE_NOOP
	setmapscene ROUTE_21, SCENE_ROUTE21_NOOP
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
	setmapscene ROUTE_23, SCENE_ROUTE_23_NOOP
	setmapscene NEW_BARK_TOWN, SCENE_NEWBARKTOWN_NOOP
	setevent EVENT_PLAYERS_HOUSE_MOM_1
	clearevent EVENT_PLAYERS_HOUSE_MOM_2

	; to change DST to test phone numbers
	setevent EVENT_FIRST_TIME_BANKING_WITH_MOM
	setevent EVENT_GOT_A_POKEMON_FROM_ELM
	special HealParty
	warp NONE, 0, 0
	end

.Freebies
	loadmenu .FreebiesMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .GiveMon
	ifequal 2, .GiveEgg
	ifequal 3, .MakeShiny
	ifequal 4, .GivePokerus
	ifequal 5, .GiveItem
	ifequal 6, .GiveScore
	ifequal 7, .GiveStars
	sjump .menu

.FreebiesMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, SCREEN_WIDTH - 1, SCREEN_HEIGHT - 1
	dw .FreebiesMenuData
	db 1 ; default option

.FreebiesMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 7 ; items
	db "Give #mon@"
	db "Give Egg@"
	db "Make Shiny@"
	db "Give #rus@"
	db "Give Item@"
	db "Give Battle Pts@"
	db "Give Stars@"

.GiveMon
	special DebugGiveMon
	iffalse .Freebies
	ifequal 2, .PartyFull
	writethistext
		text "Gave @"
		text_ram wStringBuffer3
		text "!"
		done
	waitbutton
	sjump .Freebies

.GiveEgg
	special DebugGiveEgg
	iffalse .Freebies
	ifequal 2, .PartyFull
	writethistext
		text "Gave an Egg of"
		line "@"
		text_ram wStringBuffer3
		text "!"
		done
	waitbutton
	sjump .Freebies

.PartyFull
	writethistext
		text "The party is full!"
		done
	waitbutton
	sjump .Freebies

.MakeShiny
	special DebugMakeShiny
	iffalse .Freebies
	ifequal 2, .NoPokemon
	ifequal 3, .ShinyEgg
	ifequal 4, .AlreadyShiny
	writethistext
		text "@"
		text_ram wStringBuffer3
		text " became"
		line "shiny!"
		done
	waitbutton
	sjump .Freebies

.AlreadyShiny
	writethistext
		text "@"
		text_ram wStringBuffer3
		text " is"
		line "already shiny!"
		done
	waitbutton
	sjump .Freebies

.NoPokemon
	writethistext
		text "You have no"
		line "#mon!"
		done
	waitbutton
	sjump .Freebies

.ShinyEgg
	writethistext
		text "Can't make an"
		line "Egg shiny!"
		done
	waitbutton
	sjump .Freebies

.GivePokerus
	special DebugGivePokerus
	iffalse .Freebies
	ifequal 2, .NoPokemon
	ifequal 3, .PokerusEgg
	ifequal 4, .AlreadyInfected
	writethistext
		text "@"
		text_ram wStringBuffer3
		text " caught"
		line "Pokérus!"
		done
	waitbutton
	sjump .Freebies

.AlreadyInfected
	writethistext
		text "@"
		text_ram wStringBuffer3
		text " is"
		line "already infected!"
		done
	waitbutton
	sjump .Freebies

.PokerusEgg
	writethistext
		text "Can't give an"
		line "Egg Pokérus!"
		done
	waitbutton
	sjump .Freebies

.GiveItem
	special DebugGiveItem
	iffalse .Freebies
	ifequal 2, .BagFull
	writethistext
		text "Gave @"
		text_ram wStringBuffer3
		text "!"
		done
	waitbutton
	sjump .Freebies

.BagFull
	writethistext
		text "No room in the"
		line "Bag for that!"
		done
	waitbutton
	sjump .Freebies

.GiveScore
	special DebugGiveScore
	sjump .Freebies

.GiveStars
	special DebugGiveStars
	sjump .Freebies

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
	const DEBUGROW_ITEM    ; an item (or none): its number and name
	const DEBUGROW_SPECIES ; a species: its number and name (a big-endian 16-bit index)
	const DEBUGROW_MOVE    ; a move (or none): its number and name (a big-endian 16-bit index)
DEF DEBUGROW_FIRST_WORD EQU DEBUGROW_SPECIES ; this kind and the ones after it hold words

MACRO debug_row
; label, value, min, max, DEBUGROW_* kind (byte rows use the low bytes of min and max)
	dw \1, \2, \3, \4
	db \5
ENDM
DEF DEBUGROW_LENGTH EQU 9

DEF DEBUGGIVE_NUM_X EQU 15 ; each row's number; its name is on the line below

DebugGiveBasicsParty:
; Debug Basics' party: each .mons entry joins the party (if there's room) with
; its held item, caught data and MAX_EV in every stat, without asking for a
; nickname.
	ld hl, .mons
	ld c, (.mons_end - .mons) / 4
.loop
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	ret nc
	push bc
	ld a, [hli]
	push hl
	ld h, [hl]
	ld l, a
	call GetPokemonIDFromIndex
	ld [wCurPartySpecies], a
	pop hl
	inc hl
	ld a, [hli]
	ld [wCurPartyLevel], a
	ld a, [hli]
	push hl
	push af
	xor a ; PARTYMON
	ld [wMonType], a
	farcall TryAddMonToParty
	ld a, [wPartyCount]
	dec a
	ld hl, wPartyMon1Item
	ld bc, PARTYMON_STRUCT_LENGTH
	rst AddNTimes
	pop af
	ld [hl], a
	farcall SetCaughtData
	; max EVs, then its stats (and HP) from them
	ld a, [wPartyCount]
	dec a
	ld [wCurPartyMon], a
	ld a, MON_EVS
	call GetPartyParamLocation
	ld a, MAX_EV
	ld b, NUM_STATS
.evs
	ld [hli], a
	dec b
	jr nz, .evs
	farcall ComputeNPCTrademonStats
	pop hl
	pop bc
	dec c
	jr nz, .loop
	ret

.mons
	; species, level, item
	dw GYARADOS
	db 50, NO_ITEM
	dw TYRANITAR
	db 50, LEFTOVERS
	dw GENGAR
	db 50, SPELL_TAG
	dw SCIZOR
	db 50, METAL_COAT
	dw DRAGONITE
	db 50, LIFE_ORB
	dw LAPRAS
	db 50, MYSTIC_WATER
.mons_end
	assert .mons_end - .mons == PARTY_LENGTH * 4

DebugGiveBasicsMoves:
; Debug Basics' party (slots 1-6, in .moves order) gets these moves, stored as
; move IDs (the indexes go through the move table), with three PP Ups and full PP.
	ld hl, .moves
	ld de, wPartyMon1Moves
	ld c, (.moves_end - .moves) / (NUM_MOVES * 2)
.mon
	ld b, NUM_MOVES
.loop
	push hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	call GetMoveIDFromIndex
	ld [de], a
	push bc
	farcall MoveData_GetPP
	call DebugMaxPP
	pop bc
	ld hl, wPartyMon1PP - wPartyMon1Moves
	add hl, de
	ld [hl], a
	pop hl
	inc hl
	inc hl
	inc de
	dec b
	jr nz, .loop
	; next party mon's moves
	push hl
	ld hl, PARTYMON_STRUCT_LENGTH - NUM_MOVES
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .mon
	ret

.moves
	dw ZEN_HEADBUTT, SPLASH, LOVELY_KISS, EXTREMESPEED   ; Gyarados
	dw CRUNCH, STONE_EDGE, EARTHQUAKE, DRAGON_DANCE      ; Tyranitar
	dw SHADOW_BALL, SLUDGE_BOMB, THUNDERBOLT, HYPNOSIS   ; Gengar
	dw BULLET_PUNCH, X_SCISSOR, SWORDS_DANCE, ROOST      ; Scizor
	dw OUTRAGE, EXTREMESPEED, FIRE_PUNCH, DRAGON_DANCE   ; Dragonite
	dw SURF, ICE_BEAM, THUNDERBOLT, CONFUSE_RAY          ; Lapras
.moves_end
	assert .moves_end - .moves == PARTY_LENGTH * NUM_MOVES * 2

DebugMaxPP:
; a = base PP a -> its PP byte with three PP Ups: PP_UP_MASK | (base + 3 extra),
; each extra base / 5 capped at 7, as ComputeMaxPP does. Preserves bc.
	push bc
	ld b, a
	ld c, -1
.div5
	inc c
	sub 5
	jr nc, .div5
	ld a, c
	cp 8
	jr c, .extra
	ld a, 7
.extra
	ld c, a
	add a
	add c
	add b
	or PP_UP_MASK
	pop bc
	ret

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
	ldspecies UNOWN
	jmp SetSeenAndCaughtMon

DebugGiveMon::
; wScriptVar = 0 if backed out, 1 if given (wStringBuffer3 = its name), 2 if the
; party is full. Moves left all "------" keep the ones it would learn by its level.
	ld hl, wDebugGiveSpecies
	xor a
	ld [hli], a ; species index 1, big-endian
	inc a
	ld [hli], a
	ld a, MAX_LEVEL
	ld [wDebugGiveLevel], a
	xor a
	ld [wDebugGiveItem], a
	ld hl, wDebugGiveMoves
rept NUM_MOVES * 2
	ld [hli], a
endr
	ld hl, DebugGiveMonRows
	ld b, (DebugGiveMonRows.End - DebugGiveMonRows) / DEBUGROW_LENGTH
	call DebugGive_Edit
	jmp c, DebugGive_BackedOut
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr nc, DebugGive_NoRoom
	call DebugGive_SpeciesID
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
	rst AddNTimes
	ld a, [wDebugGiveItem]
	ld [hli], a
	assert MON_MOVES == MON_ITEM + 1
	push hl
	ld hl, wDebugGiveMoves
	ld b, NUM_MOVES * 2
	xor a
.any_move
	or [hl]
	inc hl
	dec b
	jr nz, .any_move
	pop hl
	and a
	jr z, .named ; no moves picked
	push hl
	ld de, wDebugGiveMoves
	ld b, NUM_MOVES
.copy_moves
	; the rows hold big-endian move indexes; the party holds IDs
	push hl
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	inc de
	or h
	call nz, GetMoveIDFromIndex
	pop hl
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
	farcall MoveData_GetPP
	pop bc
	pop hl
.got_pp
	ld [de], a
	inc de
	dec b
	jr nz, .pp
.named
	call DebugGive_SpeciesID
	ld [wNamedObjectIndex], a
	call GetPokemonName
	; fallthrough

DebugGive_Given:
; the gift's name, in wStringBuffer1, for the script's text
	ld hl, wStringBuffer1
	ld de, wStringBuffer3
	ld bc, ITEM_NAME_LENGTH
	rst CopyBytes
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

DebugGive_SpeciesID:
; a = the ID of species index [wDebugGiveSpecies] (big-endian)
	ld hl, wDebugGiveSpecies
	ld a, [hli]
	ld l, [hl]
	ld h, a
	jmp GetPokemonIDFromIndex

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

DebugGiveEgg::
; wScriptVar = 0 if backed out, 1 if given (wStringBuffer3 = its species' name),
; 2 if the party is full. Any species: GiveEgg gives its Egg at EGG_LEVEL.
	ld hl, wDebugGiveSpecies
	xor a
	ld [hli], a ; species index 1, big-endian
	inc a
	ld [hl], a
	ld hl, DebugGiveMonRows ; only its first row, the species
	ld b, 1
	call DebugGive_Edit
	jr c, DebugGive_BackedOut
	ld a, [wPartyCount]
	cp PARTY_LENGTH
	jr nc, DebugGive_NoRoom
	call DebugGive_SpeciesID
	ld [wCurPartySpecies], a
	ld a, EGG_LEVEL
	ld [wCurPartyLevel], a
	xor a ; PARTYMON
	ld [wMonType], a
	farcall GiveEgg
	call DebugGive_SpeciesID
	ld [wNamedObjectIndex], a
	call GetPokemonName
	jmp DebugGive_Given

DebugMakeShiny::
; wScriptVar = 0 if backed out, 1 if made shiny (wStringBuffer3 = its nickname),
; 2 if the party is empty, 3 if the selected slot is an Egg, 4 if already shiny
; (wStringBuffer3 = its nickname).
	call DebugPickPartyMon
	ret c
	ld a, MON_UNOWN_FORM
	call GetPartyParamLocation
	bit MON_SHINY_F, [hl]
	jr nz, DebugPickPartyMon_Already
	set MON_SHINY_F, [hl]
	jmp DebugGive_Given

DebugGivePokerus::
; As DebugMakeShiny: infect the picked mon with Pokerus for 3 days (cured mons
; too), or wScriptVar = 4 if it's already infected.
	call DebugPickPartyMon
	ret c
	ld a, MON_CAUGHTBALL
	call GetPartyParamLocation
	ld a, [hl]
	and POKERUS_DAYS_MASK
	jr nz, DebugPickPartyMon_Already
	ld a, [hl]
	and CAUGHT_BALL_MASK
	or POKERUS_MASK ; 3 days left
	ld [hl], a
	jmp DebugGive_Given

DebugPickPartyMon_Already:
	call DebugGive_Given
	ld a, 4
	ld [wScriptVar], a
	ret

DebugPickPartyMon:
; Pick a party mon that isn't an Egg: wCurPartyMon, and its nickname in
; wStringBuffer1. Return carry with wScriptVar = 0 if backed out, 2 if the
; party is empty, 3 if it's an Egg.
	ld a, [wPartyCount]
	and a
	jr z, .empty
	farcall SelectMonFromPartyNoMap
	jr c, .backed_out
	call ReturnToMapWithSpeechTextbox
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .egg
	call GetCurNickname
	and a
	ret

.empty
	call DebugGive_NoRoom
	scf
	ret

.backed_out
	call DebugGive_BackedOut
	scf
	ret

.egg
	ld a, 3
	ld [wScriptVar], a
	scf
	ret

DebugGiveMonRows:
	debug_row .Species, wDebugGiveSpecies,   1,       NUM_POKEMON, DEBUGROW_SPECIES
	debug_row .Level,   wDebugGiveLevel,     1,       MAX_LEVEL,   DEBUGROW_NUMBER
	debug_row .Item,    wDebugGiveItem,      NO_ITEM, NUM_ITEMS,   DEBUGROW_ITEM
	debug_row .Move1,   wDebugGiveMoves + 0, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move2,   wDebugGiveMoves + 2, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move3,   wDebugGiveMoves + 4, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
	debug_row .Move4,   wDebugGiveMoves + 6, NO_MOVE, NUM_ATTACKS, DEBUGROW_MOVE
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
	jmp nz, .give
	bit B_BUTTON_F, a
	jmp nz, .back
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
	push hl
	ld bc, DEBUGROW_LENGTH - 1
	add hl, bc
	ld a, [hl] ; kind
	pop hl
	inc hl
	inc hl
	cp DEBUGROW_FIRST_WORD
	jr nc, .change_word
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = the value
	ld a, [hli]
	inc hl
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

.change_word
; a big-endian 16-bit value from min to max, by step e, wrapping like the others
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a ; bc = the value's address
	push bc
	ld bc, wDebugGiveWordMin
rept 4 ; min and max
	ld a, [hli]
	ld [bc], a
	inc bc
endr
	pop bc
	push bc
	ld a, [bc]
	ld h, a
	inc bc
	ld a, [bc]
	ld l, a ; hl = the value
	ld b, 0
	ld c, e
	bit 0, d
	jr nz, .word_lower
	ld a, [wDebugGiveWordMax]
	cp l
	jr nz, .word_raise
	ld a, [wDebugGiveWordMax + 1]
	cp h
	jr z, .word_min
.word_raise
	add hl, bc
	jr c, .word_max
	ld a, [wDebugGiveWordMax]
	sub l
	ld a, [wDebugGiveWordMax + 1]
	sbc h
	jr nc, .word_store
.word_max
	ld hl, wDebugGiveWordMax
	jr .word_load

.word_lower
	ld a, [wDebugGiveWordMin]
	cp l
	jr nz, .word_sub
	ld a, [wDebugGiveWordMin + 1]
	cp h
	jr z, .word_max
.word_sub
	ld a, l
	sub c
	ld l, a
	ld a, h
	sbc b
	ld h, a
	jr c, .word_min
	ld a, [wDebugGiveWordMin]
	ld c, a
	ld a, l
	sub c
	ld a, [wDebugGiveWordMin + 1]
	ld c, a
	ld a, h
	sbc c
	jr nc, .word_store
.word_min
	ld hl, wDebugGiveWordMin
.word_load
	ld a, [hli]
	ld h, [hl]
	ld l, a
.word_store
	pop bc ; the value's address
	ld a, h
	ld [bc], a
	inc bc
	ld a, l
	ld [bc], a
	jmp .redraw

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
	jmp _AddNTimes

DebugGive_Draw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 1, 1
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call ClearBox
	hlcoord 1, SCREEN_HEIGHT - 3
	ld de, .Help1
	rst PlaceString
	hlcoord 1, SCREEN_HEIGHT - 2
	ld de, .Help2
	rst PlaceString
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
	rst AddNTimes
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
	rst AddNTimes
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
	rst PlaceString
	pop de
	ld a, [de]
	ld c, a
	inc de
	ld a, [de]
	ld b, a ; bc = the value
	inc de
	inc de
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
	cp DEBUGROW_FIRST_WORD
	jr c, .got_digits
	ld b, PRINTNUM_LEADINGZEROS | 2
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
	cp DEBUGROW_FIRST_WORD
	jr nc, .word
	ld a, [de] ; an item
	ld [wNamedObjectIndex], a
	and a
	ld de, .None
	call nz, GetItemName
	jr .place

.word
	ld b, a
	ld a, [de]
	ld h, a
	inc de
	ld a, [de]
	ld l, a
	ld a, b
	cp DEBUGROW_SPECIES
	jr z, .species
	ld a, h
	or l
	ld de, .None
	jr z, .place
	call GetMoveIDFromIndex
	ld [wNamedObjectIndex], a
	call GetMoveName
	jr .place

.species
	call GetPokemonIDFromIndex
	ld [wNamedObjectIndex], a
	call GetPokemonName
.place
	pop hl
	jmp _PlaceString

.None: db "------@"

DebugGiveScore::
; Edit 7 score digits; A adds them to wBattlePoints (clamped at 9,999,999) and
; stays on the screen. B exits.
	ld hl, wDebugGiveScoreDigits
	xor a
	ld b, 7
.zero
	ld [hli], a
	dec b
	jr nz, .zero
	ld a, 6 ; start on the ones digit
	ld [wDebugGiveCursor], a
	ldh a, [hInMenu]
	push af
	ld a, TRUE ; held directions repeat
	ldh [hInMenu], a
	ld hl, DebugGive_Edit.MenuHeader
	call LoadMenuHeader
	xor a
	ldh [hBGMapMode], a
	call MenuBox
	call UpdateSprites
.redraw
	call DebugGiveScore_Draw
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
	bit D_LEFT_F, b
	jr nz, .left
	bit D_RIGHT_F, b
	jr nz, .right
	bit D_UP_F, b
	jr nz, .up
	bit D_DOWN_F, b
	jr nz, .down
	call DelayFrame
	jr .loop

.left
	ld a, [hl]
	and a
	jr nz, .left_ok
	ld a, 7
.left_ok
	dec a
	ld [hl], a
	jr .redraw

.right
	ld a, [hl]
	inc a
	cp 7
	jr c, .right_ok
	xor a
.right_ok
	ld [hl], a
	jr .redraw

.up
	ld c, [hl]
	ld b, 0
	ld hl, wDebugGiveScoreDigits
	add hl, bc
	ld a, [hl]
	inc a
	cp 10
	jr c, .store_digit
	xor a
	jr .store_digit

.down
	ld c, [hl]
	ld b, 0
	ld hl, wDebugGiveScoreDigits
	add hl, bc
	ld a, [hl]
	and a
	jr nz, .down_ok
	ld a, 10
.down_ok
	dec a
.store_digit
	ld [hl], a
	jr .redraw

.back
	call CloseWindow
	pop bc
	ld a, b
	ldh [hInMenu], a
	ret

.give
	call PlayClickSFX
	call DebugScore_DigitsTo24Bit
	; wBattlePoints += wDebugGiveScoreValue, clamped at 9,999,999 ($98967F)
	ld hl, wBattlePoints
	ld de, wDebugGiveScoreValue
	ld a, [de]
	add [hl]
	ld [hli], a
	inc de
	ld a, [de]
	adc [hl]
	ld [hli], a
	inc de
	ld a, [de]
	adc [hl]
	ld [hl], a
	jr c, .clamp
	cp $98
	jr c, .redraw_after_give
	jr nz, .clamp
	dec hl
	ld a, [hl]
	cp $96
	jr c, .redraw_after_give
	jr nz, .clamp
	dec hl
	ld a, [hl]
	cp $7f
	jr c, .redraw_after_give
.clamp
	ld hl, wBattlePoints
	ld a, $7f
	ld [hli], a
	ld a, $96
	ld [hli], a
	ld [hl], $98
.redraw_after_give
	jmp .redraw

DebugGiveScore_Draw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 1, 1
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call ClearBox
	hlcoord 2, 1
	ld de, .Title
	rst PlaceString
	hlcoord 2, 3
	ld de, .Current
	rst PlaceString
	ld a, [wBattlePoints + 2]
	ldh [hMoneyTemp + 0], a
	ld a, [wBattlePoints + 1]
	ldh [hMoneyTemp + 1], a
	ld a, [wBattlePoints + 0]
	ldh [hMoneyTemp + 2], a
	ld de, hMoneyTemp
	hlcoord 4, 4
	lb bc, PRINTNUM_LEFTALIGN | 3, 7
	call PrintNum
	hlcoord 2, 6
	ld de, .AddPoints
	rst PlaceString
	hlcoord 4, 8
	ld de, wDebugGiveScoreDigits
	ld c, 0
.draw_digits
	ld a, c
	cp 1
	jr z, .draw_comma
	cp 4
	jr nz, .no_draw_comma
.draw_comma
	ld a, ","
	ld [hli], a
.no_draw_comma
	ld a, [de]
	inc de
	add "0"
	ld [hli], a
	inc c
	ld a, c
	cp 7
	jr c, .draw_digits
	ld a, [wDebugGiveCursor]
	cp 1
	jr c, .got_col
	inc a
	cp 5
	jr c, .got_col
	inc a
.got_col
	ld c, a
	ld b, 0
	hlcoord 4, 7
	add hl, bc
	ld [hl], "▲"
	ld de, SCREEN_WIDTH * 2
	add hl, de
	ld [hl], "▼"
	hlcoord 1, SCREEN_HEIGHT - 3
	ld de, .Help1
	rst PlaceString
	hlcoord 1, SCREEN_HEIGHT - 2
	ld de, DebugGive_Draw.Help2
	rst PlaceString
	jmp ApplyTilemap

.Title:     db "Give Battle Pts@"
.Current:   db "Current:@"
.AddPoints: db "Add Points:@"
.Help1:     db "←→:Digit  ▲▼:0-9@"

DebugScore_DigitsTo24Bit:
; Converts wDebugGiveScoreDigits (7 bytes, 0-9) into 24-bit little-endian wDebugGiveScoreValue.
	xor a
	ld hl, wDebugGiveScoreValue
	ld [hli], a
	ld [hli], a
	ld [hl], a
	ld hl, wDebugGiveScoreDigits
	ld de, DebugScore_Places
	ld b, 7
.digit_loop
	ld c, [hl]
	inc hl
	push hl
.add_loop
	ld a, c
	and a
	jr z, .next_place
	push de
	ld hl, wDebugGiveScoreValue
	ld a, [de]
	add [hl]
	ld [hli], a
	inc de
	ld a, [de]
	adc [hl]
	ld [hli], a
	inc de
	ld a, [de]
	adc [hl]
	ld [hl], a
	pop de
	dec c
	jr .add_loop
.next_place
	pop hl
	inc de
	inc de
	inc de
	dec b
	jr nz, .digit_loop
	ret

DebugScore_Places:
	db $40, $42, $0f ; 1000000
	db $a0, $86, $01 ; 100000
	db $10, $27, $00 ; 10000
	db $e8, $03, $00 ; 1000
	db $64, $00, $00 ; 100
	db $0a, $00, $00 ; 10
	db $01, $00, $00 ; 1

DebugGiveStars::
; Left/right pick a trainer card star (wrapping); A sets its event and stays on
; the screen. B exits.
	xor a
	ld [wDebugGiveCursor], a
	ldh a, [hInMenu]
	push af
	ld a, TRUE ; held directions repeat
	ldh [hInMenu], a
	ld hl, DebugGive_Edit.MenuHeader
	call LoadMenuHeader
	xor a
	ldh [hBGMapMode], a
	call MenuBox
	call UpdateSprites
.redraw
	call DebugGiveStars_Draw
.loop
	call JoyTextDelay
	ldh a, [hJoyPressed]
	bit A_BUTTON_F, a
	jr nz, .give
	bit B_BUTTON_F, a
	jr nz, .back
	ldh a, [hJoyLast]
	ld hl, wDebugGiveCursor
	bit D_LEFT_F, a
	jr nz, .left
	bit D_RIGHT_F, a
	jr nz, .right
	call DelayFrame
	jr .loop

.left
	ld a, [hl]
	and a
	jr nz, .left_ok
	ld a, NUM_TRAINER_CARD_STARS
.left_ok
	dec a
	ld [hl], a
	jr .redraw

.right
	ld a, [hl]
	inc a
	cp NUM_TRAINER_CARD_STARS
	jr c, .right_ok
	xor a
.right_ok
	ld [hl], a
	jr .redraw

.give
	call PlayClickSFX
	call DebugGiveStars_Event
	ld b, SET_FLAG
	call EventFlagAction
	jr .redraw

.back
	call CloseWindow
	pop bc
	ld a, b
	ldh [hInMenu], a
	ret

DebugGiveStars_Event:
; de = the event of star [wDebugGiveCursor]; the stars' events are in order
	ld a, [wDebugGiveCursor]
	add LOW(EVENT_TRAINER_CARD_RED_STAR)
	ld e, a
	adc HIGH(EVENT_TRAINER_CARD_RED_STAR)
	sub e
	ld d, a
	ret

DebugGiveStars_Draw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 1, 1
	lb bc, SCREEN_HEIGHT - 2, SCREEN_WIDTH - 2
	call ClearBox
	hlcoord 2, 1
	ld de, .Title
	rst PlaceString
	hlcoord 2, 4
	ld [hl], "←"
	hlcoord 17, 4
	ld [hl], "→"
	ld a, [wDebugGiveCursor]
	ld hl, .Names
	call GetNthString
	ld d, h
	ld e, l
	hlcoord 4, 4
	rst PlaceString
	call DebugGiveStars_Event
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	ld de, .NotGiven
	jr z, .got_state
	ld de, .Given
.got_state
	hlcoord 4, 6
	rst PlaceString
	hlcoord 1, SCREEN_HEIGHT - 3
	ld de, .Help1
	rst PlaceString
	hlcoord 1, SCREEN_HEIGHT - 2
	ld de, DebugGive_Draw.Help2
	rst PlaceString
	jmp ApplyTilemap

.Title:    db "Give Stars@"
.Given:    db "Given@"
.NotGiven: db "Not given@"
.Help1:    db "←→:Star@"

.Names:
; in EVENT_TRAINER_CARD_*_STAR order
	db "Red Star@"
	db "Blue Star@"
	db "Yellow Star@"
	db "Silver Star@"
	db "Gold Star@"
