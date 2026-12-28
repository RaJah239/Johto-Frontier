MACRO newgroup
;\1: group id
	const_skip
	DEF MAPGROUP_\1 EQU const_value
	DEF CURRENT_NUM_MAPGROUP_MAPS EQUS "NUM_\1_MAPS"
	DEF __map_value__ = 1
ENDM

MACRO map_const
;\1: map id
;\2: width: in blocks
;\3: height: in blocks
	DEF GROUP_\1 EQU const_value
	DEF MAP_\1 EQU __map_value__
	DEF __map_value__ += 1
	DEF \1_WIDTH EQU \2
	DEF \1_HEIGHT EQU \3
ENDM

MACRO endgroup
	DEF {CURRENT_NUM_MAPGROUP_MAPS} EQU __map_value__ - 1
	PURGE CURRENT_NUM_MAPGROUP_MAPS
ENDM

; map group ids
; `newgroup` indexes are for:
; - MapGroupPointers (see data/maps/maps.asm)
; - MapGroupRoofs (see data/maps/roofs.asm)
; - RoofPals (see gfx/tilesets/roofs.pal)
; `map_const` indexes are for the sub-tables of MapGroupPointers (see data/maps/maps.asm)
; Each map also has associated data:
; - attributes (see data/maps/attributes.asm)
; - blocks (see data/maps/blocks.asm)
; - scripts and events (see data/maps/scripts.asm)
	const_def

	newgroup OLIVINE
	map_const OLIVINE_POKECENTER_1F,                        5,  4 ;  1
	map_const OLIVINE_GYM,                                  5,  8 ;  2
	map_const OLIVINE_TIMS_HOUSE,                           4,  4 ;  3
	map_const OLIVINE_PUNISHMENT_SPEECH_HOUSE,              4,  4 ;  4
	map_const OLIVINE_GOOD_ROD_HOUSE,                       4,  4 ;  5
	map_const OLIVINE_CAFE,                                 4,  4 ;  6
	map_const OLIVINE_MART,                                 6,  4 ;  7
	map_const ROUTE_10_ECRUTEAK_GATE,                       5,  4 ;  8
	map_const ROUTE_11_BARN,                                4,  4 ;  9
	map_const ROUTE_11_FARMHOUSE,                           4,  4 ; 10
	map_const ROUTE_10,                                    20,  9 ; 11
	map_const ROUTE_11,                                    10, 25 ; 12
	map_const OLIVINE_CITY,                                20, 18 ; 13
	endgroup

	newgroup MAHOGANY
	map_const MAHOGANY_RED_GYARADOS_SPEECH_HOUSE,           4,  4 ;  1
	map_const MAHOGANY_GYM,                                 5,  9 ;  2
	map_const MAHOGANY_POKECENTER_1F,                       5,  4 ;  3
	map_const ROUTE_16_ECRUTEAK_GATE,                       5,  4 ;  4
	map_const ROUTE_16,                                    30,  9 ;  5
	map_const ROUTE_18,                                    30,  9 ;  6
	map_const MAHOGANY_TOWN,                               10,  9 ;  7
	map_const MAHOGANY_TRADE_BACK_KID_HOUSE,                4,  4 ;  8
	endgroup

	newgroup DUNGEONS
	map_const SPROUT_TOWER_1F,                             10,  8 ;  1
	map_const SPROUT_TOWER_2F,                             10,  8 ;  2
	map_const SPROUT_TOWER_3F,                             10,  8 ;  3
	map_const TIN_TOWER_1F,                                10,  9 ;  4
	map_const TIN_TOWER_2F,                                10,  9 ;  5
	map_const TIN_TOWER_3F,                                10,  9 ;  6
	map_const TIN_TOWER_4F,                                10,  9 ;  7
	map_const TIN_TOWER_5F,                                10,  9 ;  8
	map_const TIN_TOWER_6F,                                10,  9 ;  9
	map_const TIN_TOWER_7F,                                10,  9 ; 10
	map_const TIN_TOWER_8F,                                10,  9 ; 11
	map_const TIN_TOWER_9F,                                10,  9 ; 12
	map_const BURNED_TOWER_1F,                             10,  9 ; 13
	map_const BURNED_TOWER_B1F,                            10,  9 ; 14
	map_const NATIONAL_PARK,                               20, 27 ; 15
	map_const NATIONAL_PARK_BUG_CONTEST,                   20, 27 ; 16
	map_const RADIO_TOWER_1F,                               9,  4 ; 17
	map_const RADIO_TOWER_2F,                               9,  4 ; 18
	map_const RADIO_TOWER_3F,                               9,  4 ; 19
	map_const RADIO_TOWER_4F,                               9,  4 ; 20
	map_const RADIO_TOWER_5F,                               9,  4 ; 21
	map_const RUINS_OF_ALPH_OUTSIDE,                       10, 18 ; 22
	map_const RUINS_OF_ALPH_HO_OH_CHAMBER,                  4,  5 ; 23
	map_const RUINS_OF_ALPH_LILEEP_CHAMBER,                 4,  5 ; 24
	map_const RUINS_OF_ALPH_OMANYTE_CHAMBER,                4,  5 ; 25
	map_const RUINS_OF_ALPH_AERODACTYL_CHAMBER,             4,  5 ; 26
	map_const RUINS_OF_ALPH_INNER_CHAMBER,                 10, 14 ; 27
	map_const RUINS_OF_ALPH_RESEARCH_CENTER,                4,  4 ; 28
	map_const RUINS_OF_ALPH_HO_OH_ITEM_ROOM,                4,  5 ; 29
	map_const RUINS_OF_ALPH_LILEEP_ITEM_ROOM,               4,  5 ; 30
	map_const RUINS_OF_ALPH_OMANYTE_ITEM_ROOM,              4,  5 ; 31
	map_const RUINS_OF_ALPH_AERODACTYL_ITEM_ROOM,           4,  5 ; 32
	map_const RUINS_OF_ALPH_HO_OH_WORD_ROOM,               10, 12 ; 33
	map_const RUINS_OF_ALPH_LILEEP_WORD_ROOM,              10,  7 ; 34
	map_const RUINS_OF_ALPH_OMANYTE_WORD_ROOM,             10,  8 ; 35
	map_const RUINS_OF_ALPH_AERODACTYL_WORD_ROOM,          10,  7 ; 36
	map_const UNION_CAVE_1F,                               10, 18 ; 37
	map_const UNION_CAVE_B1F,                              10, 18 ; 38
	map_const UNION_CAVE_B2F,                              10, 18 ; 39
	map_const SLOWPOKE_WELL_B1F,                           10,  9 ; 40
	map_const SLOWPOKE_WELL_B2F,                           10,  9 ; 41
	map_const OLIVINE_LIGHTHOUSE_1F,                       10,  9 ; 42
	map_const OLIVINE_LIGHTHOUSE_2F,                       10,  9 ; 43
	map_const OLIVINE_LIGHTHOUSE_3F,                       10,  9 ; 44
	map_const OLIVINE_LIGHTHOUSE_4F,                       10,  9 ; 45
	map_const OLIVINE_LIGHTHOUSE_5F,                       10,  9 ; 46
	map_const OLIVINE_LIGHTHOUSE_6F,                       10,  9 ; 47
	map_const MAHOGANY_MART_1F,                             4,  4 ; 48
	map_const TEAM_ROCKET_BASE_B1F,                        15,  9 ; 49
	map_const TEAM_ROCKET_BASE_B2F,                        15,  9 ; 50
	map_const TEAM_ROCKET_BASE_B3F,                        15,  9 ; 51
	map_const ILEX_FOREST,                                 15, 27 ; 52
	map_const GOLDENROD_UNDERGROUND,                       15, 18 ; 53
	map_const GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES, 15, 18 ; 54
	map_const GOLDENROD_DEPT_STORE_B1F,                    10,  9 ; 55
	map_const GOLDENROD_UNDERGROUND_WAREHOUSE,             10,  9 ; 56
	map_const MOUNT_MORTAR_1F_OUTSIDE,                     20, 18 ; 57
	map_const MOUNT_MORTAR_1F_INSIDE,                      20, 27 ; 58
	map_const MOUNT_MORTAR_2F_INSIDE,                      24, 18 ; 59
	map_const MOUNT_MORTAR_B1F,                            20, 18 ; 60
	map_const ICE_PATH_1F,                                 20, 18 ; 61
	map_const ICE_PATH_B1F,                                10, 18 ; 62
	map_const ICE_PATH_B2F_MAHOGANY_SIDE,                  10,  9 ; 63
	map_const ICE_PATH_B2F_BLACKTHORN_SIDE,                 5,  9 ; 64
	map_const ICE_PATH_B3F,                                10,  9 ; 65
	map_const WHIRL_ISLAND_NW,                              5,  9 ; 66
	map_const WHIRL_ISLAND_NE,                             10,  9 ; 67
	map_const WHIRL_ISLAND_SW,                             10,  9 ; 68
	map_const WHIRL_ISLAND_CAVE,                            5,  9 ; 69
	map_const WHIRL_ISLAND_SE,                              5,  9 ; 70
	map_const WHIRL_ISLAND_B1F,                            20, 18 ; 71
	map_const WHIRL_ISLAND_B2F,                            10, 18 ; 72
	map_const WHIRL_ISLAND_LUGIA_CHAMBER,                  10,  9 ; 73
	map_const SILVER_CAVE_ROOM_1,                          10, 23 ; 74
	map_const SILVER_CAVE_ROOM_2,                          15, 20 ; 75
	map_const SILVER_CAVE_ROOM_3,                          10, 18 ; 76
	map_const SILVER_CAVE_ITEM_ROOMS,                      10, 17 ; 77
	map_const DARK_CAVE_VIOLET_ENTRANCE,                   20, 18 ; 78
	map_const DARK_CAVE_BLACKTHORN_ENTRANCE,               15, 18 ; 79
	map_const DRAGONS_DEN_1F,                               5,  9 ; 80
	map_const DRAGONS_DEN_B1F,                             20, 18 ; 81
	map_const DRAGON_SHRINE,                                5,  5 ; 82
	map_const TOHJO_FALLS,                                 15,  9 ; 83
	map_const VICTORY_ROAD,                                10, 36 ; 84
	map_const SILVER_CAVE_LOWER_MOUNTAINSIDE,              15, 20 ; 85
	map_const SILVER_CAVE_UPPER_MOUNTAINSIDE,              17, 18 ; 86
	endgroup

	newgroup ECRUTEAK
	map_const ECRUTEAK_TIN_TOWER_ENTRANCE,                 10,  9 ;  1
	map_const WISE_TRIOS_ROOM,                              4,  4 ;  2
	map_const ECRUTEAK_POKECENTER_1F,                       5,  4 ;  3
	map_const ECRUTEAK_LUGIA_SPEECH_HOUSE,                  4,  4 ;  4
	map_const DANCE_THEATER,                                6,  7 ;  5
	map_const ECRUTEAK_MART,                                6,  4 ;  6
	map_const ECRUTEAK_GYM,                                 5,  9 ;  7
	map_const ECRUTEAK_ITEMFINDER_HOUSE,                    4,  4 ;  8
	map_const ECRUTEAK_CITY,                               20, 18 ;  9
	map_const ECRUTEAK_BLACKSMITH_HOUSE,                    4,  4 ; 10
	endgroup

	newgroup BLACKTHORN
	map_const BLACKTHORN_GYM_1F,                            5,  9 ;  1
	map_const BLACKTHORN_GYM_2F,                            5,  9 ;  2
	map_const BLACKTHORN_DRAGON_SPEECH_HOUSE,               4,  4 ;  3
	map_const BLACKTHORN_EMYS_HOUSE,                        4,  4 ;  4
	map_const BLACKTHORN_MART,                              6,  4 ;  5
	map_const BLACKTHORN_POKECENTER_1F,                     5,  4 ;  6
	map_const TUTOR_HOUSE,                                  4,  4 ;  7
	map_const ROUTE_19,                                    10, 45 ;  8
	map_const ROUTE_20,                                    10, 18 ;  9
	map_const BLACKTHORN_CITY,                             20, 18 ; 10
	endgroup

	newgroup AZALEA
	map_const AZALEA_POKECENTER_1F,                         5,  4 ;  1
	map_const CHARCOAL_KILN,                                4,  4 ;  2
	map_const AZALEA_MART,                                  6,  4 ;  3
	map_const KURTS_HOUSE,                                  8,  4 ;  4
	map_const AZALEA_GYM,                                   5,  8 ;  5
	map_const ROUTE_5,                                     10,  9 ;  6
	map_const AZALEA_TOWN,                                 20,  9 ;  7
	endgroup

	newgroup LAKE_OF_RAGE
	map_const LAKE_OF_RAGE_HIDDEN_POWER_HOUSE,              4,  4 ;  1
	map_const LAKE_OF_RAGE_MAGIKARP_HOUSE,                  4,  4 ;  2
	map_const ROUTE_17_MAHOGANY_GATE,                       5,  4 ;  3
	map_const ROUTE_17_GATE,                                5,  4 ;  4
	map_const ROUTE_17,                                    10, 27 ;  5
	map_const LAKE_OF_RAGE,                                20, 18 ;  6
	endgroup

	newgroup VIOLET
	map_const ROUTE_4,                                     10, 45 ;  1
	map_const ROUTE_7,                                     10, 18 ;  2
	map_const ROUTE_8,                                     30,  9 ;  3
	map_const ROUTE_9,                                     10,  9 ;  4
	map_const VIOLET_CITY,                                 20, 18 ;  5
	map_const VIOLET_MART,                                  6,  4 ;  6
	map_const VIOLET_GYM,                                   5,  8 ;  7
	map_const EARLS_POKEMON_ACADEMY,                        4,  8 ;  8
	map_const VIOLET_NICKNAME_SPEECH_HOUSE,                 4,  4 ;  9
	map_const VIOLET_POKECENTER_1F,                         5,  4 ; 10
	map_const VIOLET_KYLES_HOUSE,                           4,  4 ; 11
	map_const ROUTE_4_RUINS_OF_ALPH_GATE,                   5,  4 ; 12
	map_const ROUTE_4_POKECENTER_1F,                        5,  4 ; 13
	map_const ROUTE_7_GOLDENROD_GATE,                       5,  4 ; 14
	map_const ROUTE_7_NATIONAL_PARK_GATE,                   4,  4 ; 15
	map_const ROUTE_8_RUINS_OF_ALPH_GATE,                   5,  4 ; 16
	map_const ROUTE_8_NATIONAL_PARK_GATE,                   5,  4 ; 17
	endgroup

	newgroup GOLDENROD
	map_const ROUTE_6,                                     10, 27 ;  1
	map_const GOLDENROD_CITY,                              21, 18 ;  2
	map_const GOLDENROD_GYM,                               10,  9 ;  3
	map_const GOLDENROD_BIKE_SHOP,                          4,  4 ;  4
	map_const GOLDENROD_HAPPINESS_RATER,                    4,  4 ;  5
	map_const BILLS_FAMILYS_HOUSE,                          4,  4 ;  6
	map_const GOLDENROD_MAGNET_TRAIN_STATION,              10,  9 ;  7
	map_const GOLDENROD_FLOWER_SHOP,                        4,  4 ;  8
	map_const GOLDENROD_PP_SPEECH_HOUSE,                    4,  4 ;  9
	map_const GOLDENROD_POKE_BROS_HOUSE,                    4,  4 ; 10
	map_const GOLDENROD_DEPT_STORE_1F,                      8,  4 ; 11
	map_const GOLDENROD_DEPT_STORE_2F,                      8,  4 ; 12
	map_const GOLDENROD_DEPT_STORE_3F,                      8,  4 ; 13
	map_const GOLDENROD_DEPT_STORE_4F,                      8,  4 ; 14
	map_const GOLDENROD_DEPT_STORE_5F,                      8,  4 ; 15
	map_const GOLDENROD_DEPT_STORE_6F,                      8,  4 ; 16
	map_const GOLDENROD_DEPT_STORE_ELEVATOR,                2,  2 ; 17
	map_const GOLDENROD_DEPT_STORE_ROOF,                    8,  4 ; 18
	map_const GOLDENROD_GAME_CORNER,                       10,  7 ; 19
	map_const GOLDENROD_POKECENTER_1F,                      5,  4 ; 20
	map_const ILEX_FOREST_AZALEA_GATE,                      5,  4 ; 22
	map_const ROUTE_6_ILEX_FOREST_GATE,                     5,  4 ; 23
	map_const DAY_CARE,                                     5,  4 ; 24
	map_const HATCH_ROOM,                                   3, 68 ; 25
	map_const GOLDENROD_MANSION_1F,                         4,  5 ; 26
	map_const GOLDENROD_MANSION_2F,                         4,  5 ; 27
	map_const GOLDENROD_MANSION_3F,                         4,  5 ; 28
	map_const GOLDENROD_MANSION_ROOF,                       4,  5 ; 29
	map_const GOLDENROD_MANSION_ROOF_HOUSE,                 4,  4 ; 30
	endgroup

	newgroup FAST_SHIP
	map_const OLIVINE_PORT,                                10, 18 ;  1
	map_const OLIVINE_PORT_PASSAGE,                        10,  9 ;  2
	map_const MT_MORTAR_SQUARE,                            16,  9 ;  3
	map_const MT_MORTAR_GIFT_SHOP,                          4,  4 ;  4
	map_const TIN_TOWER_ROOF,                              10,  9 ;  5
	endgroup

	newgroup INDIGO
	map_const ROUTE_23,                                    10,  9 ;  1
	map_const INDIGO_PLATEAU_POKECENTER_1F,                 9,  7 ;  2
	map_const WILLS_ROOM,                                   5,  9 ;  3
	map_const KOGAS_ROOM,                                   5,  9 ;  4
	map_const BRUNOS_ROOM,                                  5,  9 ;  5
	map_const KARENS_ROOM,                                  5,  9 ;  6
	map_const LANCES_ROOM,                                  5, 12 ;  7
	map_const HALL_OF_FAME,                                 5,  7 ;  8
	map_const NURSE_JOYS_TRAINING_ACADEMY,                  6,  5 ;  9
	map_const VICTORY_ROAD_GATE,                            6,  9 ; 10
	endgroup

	newgroup SILVER
	map_const SILVER_CAVE_OUTSIDE,                         20, 18 ;  1
	map_const SILVER_CAVE_POKECENTER_1F,                    5,  4 ;  2
	map_const ROUTE_11_SILVER_CAVE_GATE,                    5,  4 ;  3
	endgroup

	newgroup CABLE_CLUB
	map_const POKECENTER_2F,                                6,  4 ;  1
	map_const TRADE_CENTER,                                 5,  4 ;  2
	map_const COLOSSEUM,                                    5,  4 ;  3
	endgroup

	newgroup CIANWOOD
	map_const ROUTE_12,                                    10, 18 ;  1
	map_const ROUTE_13,                                    25, 27 ;  2
	map_const CIANWOOD_CITY,                               15, 29 ;  3
	map_const MANIAS_HOUSE,                                 4,  4 ;  4
	map_const CIANWOOD_GYM,                                 5,  9 ;  5
	map_const CIANWOOD_POKECENTER_1F,                       5,  4 ;  6
	map_const CIANWOOD_PHARMACY,                            4,  4 ;  7
	map_const CIANWOOD_PHOTO_STUDIO,                        4,  4 ;  8
	map_const CIANWOOD_LUGIA_SPEECH_HOUSE,                  4,  4 ;  9
	map_const POKE_SEERS_HOUSE,                             4,  4 ; 10
	map_const ROUTE_12_POWER_PLANT_GATE,                    5,  4 ; 11
	map_const POWER_PLANT_OUTSIDE,                         10, 11 ; 12
	map_const CIANWOOD_PORT,                               10, 18 ; 13
	map_const CIANWOOD_PORT_PASSAGE,                       10,  9 ; 14
	map_const POWER_PLANT,                                 10,  9 ; 15
	endgroup

	newgroup NEW_BARK
	map_const ROUTE_22,                                    10, 54 ;  1
	map_const ROUTE_21,                                    40,  9 ;  2
	map_const ROUTE_1,                                     30,  9 ;  3
	map_const NEW_BARK_TOWN,                               10,  9 ;  4
	map_const ELMS_LAB,                                     5,  6 ;  5
	map_const PLAYERS_HOUSE_1F,                             5,  4 ;  6
	map_const PLAYERS_HOUSE_2F,                             4,  3 ;  7
	map_const PLAYERS_NEIGHBORS_HOUSE,                      4,  4 ;  8
	map_const ELMS_HOUSE,                                   4,  4 ;  9
	map_const ROUTE_22_HEAL_HOUSE,                          4,  4 ; 10
	map_const DAY_OF_WEEK_SIBLINGS_HOUSE,                   4,  4 ; 11
	map_const ROUTE_21_SANDSTORM_HOUSE,                     4,  4 ; 12
	map_const ROUTE_1_ROUTE_20_GATE,                        5,  4 ; 13
	endgroup

	newgroup CHERRYGROVE
	map_const ROUTE_2,                                     10, 27 ;  1
	map_const ROUTE_3,                                     20,  9 ;  2
	map_const CHERRYGROVE_CITY,                            20,  9 ;  3
	map_const CHERRYGROVE_MART,                             6,  4 ;  4
	map_const CHERRYGROVE_POKECENTER_1F,                    5,  4 ;  5
	map_const CHERRYGROVE_GYM_SPEECH_HOUSE,                 4,  4 ;  6
	map_const GUIDE_GENTS_HOUSE,                            4,  4 ;  7
	map_const CHERRYGROVE_EVOLUTION_SPEECH_HOUSE,           4,  4 ;  8
	map_const ROUTE_2_BERRY_HOUSE,                          4,  4 ;  9
	map_const MR_POKEMONS_HOUSE,                            4,  4 ; 10
	map_const ROUTE_3_VIOLET_GATE,                          5,  4 ; 11
	endgroup

	newgroup BATTLE_PLAZA
	map_const BATTLE_PLAZA,                                16, 12 ; 01
	map_const BATTLE_PLAZA_MAGNET_TRAIN_STATION,           10,  9 ; 02
	map_const OAKS_LAB,                                     5,  6 ; 03
	map_const BATTLE_TOWER_1F,                              8,  5 ; 04
	map_const BATTLE_PLAZA_MART,                            8,  5 ; 05	
	map_const BATTLE_TOWER_ELEVATOR,                        2,  2 ; 06
	map_const BATTLE_TOWER_HALLWAY,                        11,  2 ; 07
	map_const BATTLE_TOWER_BATTLE_ROOM,                     4,  4 ; 08
	map_const BATTLE_PLAZA_RAJA_HOUSE,                      4,  4 ; 09
	map_const BATTLE_PLAZA_BATTLE_LOBBY,                    4,  7 ; 10
	map_const BATTLE_PLAZA_DRAFT_ARENA,                     4,  7 ; 11
	map_const BATTLE_PLAZA_ECHO_CHAMBER,                    4,  7 ; 12
	map_const BATTLE_PLAZA_GRAND_GAUNTLET,                  4,  7 ; 13
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_1,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_2,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_3,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_4,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_5,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_6,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_7,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_8,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_9,    3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_10,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_11,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_12,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_13,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_14,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_15,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_16,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_17,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_18,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_19,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_20,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_21,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_22,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_23,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_24,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_25,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_26,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_27,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_28,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_29,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_30,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_31,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_32,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_33,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_34,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_35,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_36,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_37,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_38,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_39,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_40,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_41,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_42,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_43,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_44,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_45,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_46,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_47,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_48,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_49,   3,  3 ; 14
	map_const BATTLE_PLAZA_GRAND_GAUNTLET_BATTLE_ROOM_50,   3,  3 ; 14
	endgroup

	newgroup SAFARI_ZONE
	map_const ROUTE_14,                                    39, 19 ;  1
	map_const ROUTE_15,                                    18, 10 ;  2
	map_const CLIFF_EDGE_GATE,                             10, 11 ;  3
	map_const CLIFF_CAVE,                                   7, 20 ;  4
	map_const SAFARI_ZONE_GATE,                            12, 10 ;  5
	map_const SAFARI_ZONE_GATE_POKECENTER_1F,               5,  4 ;  6
	map_const SAFARI_ZONE_ENTRANCE,                         5,  5 ;  7
	map_const SAFARI_ZONE_AREA_1,                          20, 16 ;  8
	map_const SAFARI_ZONE_AREA_2,                          22, 19 ;  9
	map_const SAFARI_ZONE_AREA_3,                          21, 17 ; 10
	map_const SAFARI_ZONE_AREA_4,                          20, 24 ; 11
	map_const SAFARI_REST_HOUSE_AREA_1,                     4,  4 ; 12
	map_const SAFARI_REST_HOUSE_AREA_2,                     4,  4 ; 13
	map_const SAFARI_REST_HOUSE_AREA_3,                     4,  4 ; 14
	map_const SAFARI_REST_HOUSE_AREA_4,                     4,  4 ; 15
	endgroup

DEF NUM_MAP_GROUPS EQU const_value ; 18
