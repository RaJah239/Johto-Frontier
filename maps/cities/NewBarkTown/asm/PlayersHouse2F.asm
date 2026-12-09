PlayersHouse2F_MapEvents:
	def_warp_events
	warp_event  7,  0, PLAYERS_HOUSE_1F, 3

	def_coord_events

	def_bg_events
	bg_event  2,  1, BGEVENT_UP, PlayersHousePCScript
	bg_event  3,  1, BGEVENT_READ, PlayersHouseRadioScript
	bg_event  5,  1, BGEVENT_JUMPSTD, PICTURE_BOOKSHELF_SCRIPT
	bg_event  6,  0, BGEVENT_IFSET, PlayersHousePosterScript

	def_object_events
	object_event  4,  2, SPRITE_CONSOLE, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseGameConsoleScript, EVENT_PLAYERS_HOUSE_2F_CONSOLE
	object_event  4,  4, SPRITE_DOLL_1, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseDoll1Script, EVENT_PLAYERS_HOUSE_2F_DOLL_1
	object_event  5,  4, SPRITE_DOLL_2, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseDoll2Script, EVENT_PLAYERS_HOUSE_2F_DOLL_2
	object_event  0,  1, SPRITE_BIG_DOLL, SPRITEMOVEDATA_BIGDOLL, 0, 0, -1, -1, 0, OBJECTTYPE_SCRIPT, 0, PlayersHouseBigDollScript, EVENT_PLAYERS_HOUSE_2F_BIG_DOLL
if DEF(_DEBUG)
	object_event  4,  2, SPRITE_SCARLET, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, TestTrainerScript, -1
	object_event  3,  5, SPRITE_MONSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RegularMonScript, -1
	object_event  2,  5, SPRITE_MONSTER, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_BLUE, OBJECTTYPE_SCRIPT, 0, ShinyMonScript, -1
	object_event  7,  5, SPRITE_PAPER, SPRITEMOVEDATA_STILL, 0, 0, -1, -1, PAL_NPC_TEAL, OBJECTTYPE_SCRIPT, 0, DebugOptions, -1
	object_event  2,  3, SPRITE_MAXIMA, SPRITEMOVEDATA_STANDING_UP, 0, 0, -1, -1, PAL_NPC_RED, OBJECTTYPE_SCRIPT, 0, RandomPartyTrainerScript, -1
endc

	object_const_def
	const PLAYERSHOUSE2F_CONSOLE
	const PLAYERSHOUSE2F_DOLL_1
	const PLAYERSHOUSE2F_DOLL_2
	const PLAYERSHOUSE2F_BIG_DOLL
if DEF(_DEBUG)
	const PLAYERSHOUSE2F_TEST_TRAINER_SCARLET
	const PLAYERSHOUSE2F_TEST_MON_REGULAR
	const PLAYERSHOUSE2F_TEST_MON_SHINY
	const PLAYERSHOUSE2F_DEBUGCOLOURINGBOOK
	const PLAYERSHOUSE2F_RANDOM_PARTY_TRAINER
endc

PlayersHouse2F_MapScripts:
	def_scene_scripts

	def_callbacks
	callback MAPCALLBACK_NEWMAP, PlayersHouse2FInitializeRoomCallback
	callback MAPCALLBACK_TILES, PlayersHouse2FSetUpTileDecorationsCallback

PlayersHouseRadioScript:
if DEF(_DEBUG)
	opentext
	; party
	givepoke MAGIKARP, 49
	; 1st mon moves (live move handles, never raw static IDs)
	callasm DebugSetFirstMonMoves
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
	giveitem MOVE_DEX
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
	giveitem SHINY_CHARM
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
else
	checkevent EVENT_LISTENED_TO_INITIAL_RADIO
	iftrue .NormalRadio
	playmusic MUSIC_POKEMON_TALK
	opentext
	writethistext
		text "Prof.Oak's #mon"
		line "Talk! Please tune"
		cont "in next time!"
		done
	pause 30
	writethistext
		text "#mon Channel!"
		done
	pause 30
	writethistext
		text "This is DJ Mary,"
		line "your co-host!"
		done
	pause 30
	musicfadeout MUSIC_NEW_BARK_TOWN, 16
	writethistext
		text "#mon!"
		line "#mon Channel…"
		done
	pause 30
	setevent EVENT_LISTENED_TO_INITIAL_RADIO
	endtext

.NormalRadio:
	jumpstd Radio1Script
endc

if DEF(_DEBUG)
DebugSetFirstMonMoves:
; A live move byte is a handle in the move-handle builds, so each static move is
; acquired and stored before the next acquisition (the party slot is a root).
; The PP of the new moves is set to their maximum.
	ld hl, wPartyMon1Moves
	ld de, .Moves
	ld b, NUM_MOVES
.loop
	ld a, [de]
	inc de
	static_move_to_live
	ld [hli], a
	dec b
	jr nz, .loop
	ld hl, wPartyMon1PP
	ld de, wPartyMon1Moves
	ld b, NUM_MOVES
.pp
	ld a, [de]
	inc de
	push bc
	push de
	push hl
	and a
	jr z, .no_move
	dec a
	move_field MOVE_PP
	jr .got_pp
.no_move
	xor a
.got_pp
	pop hl
	ld [hli], a
	pop de
	pop bc
	dec b
	jr nz, .pp
	ret

.Moves:
	db ZEN_HEADBUTT, SPLASH, LOVELY_KISS, EXTREMESPEED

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
endc

PlayersHouse2FInitializeRoomCallback:
	special ToggleDecorationsVisibility
	setevent EVENT_TEMPORARY_UNTIL_MAP_RELOAD_8
	endcallback

PlayersHouse2FSetUpTileDecorationsCallback:
	special ToggleMaptileDecorations
	endcallback

PlayersHouseDoll1Script::
	describedecoration DECODESC_LEFT_DOLL

PlayersHouseDoll2Script:
	describedecoration DECODESC_RIGHT_DOLL

PlayersHouseBigDollScript:
	describedecoration DECODESC_BIG_DOLL

PlayersHouseGameConsoleScript:
	describedecoration DECODESC_CONSOLE

PlayersHousePosterScript:
	conditional_event EVENT_PLAYERS_ROOM_POSTER, .Script

.Script:
	describedecoration DECODESC_POSTER

PlayersHousePCScript:
	opentext
	special PlayersHousePC
	iftrue .Warp
	endtext
.Warp:
	warp NONE, 0, 0
	end

if DEF(_DEBUG)
DebugOptions:
	opentext
	writethistext
		text "Welcome to the"
		line "Debug Options."
		done
	loadmenu .MoveMenuHeader
	verticalmenu
	closewindow
	ifequal 1, .AllBadges
	ifequal 2, .FillPokedex
	ifequal 3, .DebugPaletteEditor
	ifequal 4, .UnownViewer
	ifequal 5, .ViewAnimations
	sjump .finish

.MoveMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 0, 19, TEXTBOX_Y - 1
	dw .MenuData
	db 1 ; default option

.MenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 5 ; items
	db "All Badges@"
	db "#dex Completed@"
	db "Palette Editor@"
	db "View Unown@"
	db "View Animations@"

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
	sjump .finish

.FillPokedex
	special FillPokedex
	writethistext
		text "#dex Completed!"
		line "#mon Master!"
		done
	waitbutton
	playsound SFX_1ST_PLACE
	waitsfx
	sjump .finish

.UnownViewer
	special SetAllUnownCaught
	special ViewUnown
.finish
	endtext

.ViewAnimations
	writethistext
		text "Use any move to"
		line "see every move's"
		cont "animation, A-Z."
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
	loadmenu PlayerHouseRoom2PaletteNPCMenuHeader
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

PlayerHouseRoom2PaletteNPCMenuHeader:
	db MENU_BACKUP_TILES ; flags
	menu_coords 0, 6, SCREEN_WIDTH - 1, TEXTBOX_Y - 1
	dw PlayerHouseRoom2PaletteNPCMenuData
	db 1 ; default option

PlayerHouseRoom2PaletteNPCMenuData:
	db STATICMENU_CURSOR | STATICMENU_WRAP ; flags
	db 2 ; items
	db "Change colours@"
	db "Return to default@"

RandomPartyTrainerScript:
	faceplayer
	special BackupPartyHeldItems
	special HealParty
	winlosstext TestText, 0
	loadtrainer MAXIMA, MAXIMA1
	startbattle
	reloadmap
	special RestorePartyHeldItems
	special HealParty
	end

TestTrainerScript:
	faceplayer
	special BackupPartyHeldItems
	special HealParty
	winlosstext TestText, 0
	loadtrainer SCARLET, SCARLET1
	startbattle
	reloadmap
	special RestorePartyHeldItems
	special HealParty
	end

TestText:
	text "<……>"
	line "<……>"
	done

RegularMonScript:
	faceplayer
	special HealParty
	loadwildmon MAGIKARP, 10
	startbattle
	reloadmap
	special HealParty
	end

ShinyMonScript:
	faceplayer
	special HealParty
	loadwildmon MAGIKARP, 10
	loadvar VAR_BATTLETYPE, BATTLETYPE_FORCESHINY
	startbattle
	reloadmap
	special HealParty
	end
endc
