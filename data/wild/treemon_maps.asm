MACRO treemon_map
	map_id \1
	db \2 ; treemon set
ENDM

TreeMonMaps::
	treemon_map NEW_BARK_TOWN,             TREEMON_SET_GROVE
	treemon_map CHERRYGROVE_CITY,          TREEMON_SET_GROVE
	treemon_map VIOLET_CITY,               TREEMON_SET_GROVE
	treemon_map ROUTE_1,                   TREEMON_SET_GROVE
	treemon_map ROUTE_2,                   TREEMON_SET_GROVE
	treemon_map ROUTE_3,                   TREEMON_SET_GROVE
	treemon_map ROUTE_4,                   TREEMON_SET_GROVE
	treemon_map ROUTE_8,                   TREEMON_SET_GROVE
	treemon_map AZALEA_TOWN,               TREEMON_SET_FOREST
	treemon_map ILEX_FOREST,               TREEMON_SET_FOREST
	treemon_map ROUTE_5,                   TREEMON_SET_MEADOW
	treemon_map ROUTE_6,                   TREEMON_SET_MEADOW
	treemon_map ROUTE_7,                   TREEMON_SET_MEADOW
	treemon_map ROUTE_9,                   TREEMON_SET_MEADOW
	treemon_map ROUTE_10,                  TREEMON_SET_MEADOW
	treemon_map ROUTE_11,                  TREEMON_SET_MEADOW
	treemon_map GOLDENROD_CITY,            TREEMON_SET_CITY
	treemon_map ECRUTEAK_CITY,             TREEMON_SET_CITY
	treemon_map OLIVINE_CITY,              TREEMON_SET_CITY
	treemon_map CIANWOOD_CITY,             TREEMON_SET_CITY
	treemon_map LAKE_OF_RAGE,              TREEMON_SET_LAKE
	treemon_map MAHOGANY_TOWN,             TREEMON_SET_LAKE
	treemon_map ROUTE_14,                  TREEMON_SET_LAKE
	treemon_map ROUTE_15,                  TREEMON_SET_LAKE
	treemon_map ROUTE_12,                  TREEMON_SET_CANYON
	treemon_map ROUTE_13,                  TREEMON_SET_CANYON
	treemon_map ROUTE_16,                  TREEMON_SET_CANYON
	treemon_map ROUTE_17,                  TREEMON_SET_HIGHLAND
	treemon_map ROUTE_18,                  TREEMON_SET_HIGHLAND
	treemon_map ROUTE_19,                  TREEMON_SET_HIGHLAND
	treemon_map ROUTE_20,                  TREEMON_SET_HIGHLAND
	treemon_map BLACKTHORN_CITY,           TREEMON_SET_SUMMIT
	treemon_map SILVER_CAVE_OUTSIDE,       TREEMON_SET_SUMMIT
	db -1

RockMonMaps::
	treemon_map DARK_CAVE_VIOLET_ENTRANCE, ROCKSMASH_SET_CAVE
	treemon_map BURNED_TOWER_1F,           ROCKSMASH_SET_RUINS
	treemon_map CIANWOOD_CITY,             ROCKSMASH_SET_COAST
	treemon_map MT_MORTAR_SQUARE,          ROCKSMASH_SET_MOUNTAIN
	treemon_map ROUTE_12,                  ROCKSMASH_SET_CLIFF
	treemon_map ICE_PATH_B3F,              ROCKSMASH_SET_GLACIER
	db -1
