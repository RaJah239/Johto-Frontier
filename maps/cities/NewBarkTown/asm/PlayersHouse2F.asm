PlayersHouse2F_MapEvents:
	def_warp_events
	warp_event  7,  0, PLAYERS_HOUSE_1F, 3

	def_coord_events

	def_bg_events
	bg_event  2,  1, BGEVENT_UP, PlayersHousePCScript
	bg_event  3,  1, BGEVENT_READ, PlayersHouseRadioScript
	bg_event  5,  1, BGEVENT_READ, PlayersHouseBookshelfScript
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

PlayersHouseBookshelfScript:
	jumpstd PictureBookshelfScript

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
	farsjump DebugMenuScript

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
