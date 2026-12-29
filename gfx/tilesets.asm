MACRO tilecoll
; used in data/tilesets/*_collision.asm
	db COLL_\1, COLL_\2, COLL_\3, COLL_\4
ENDM


MACRO tileset_gfx
; \1, \2: tiles for VRAM banks 0 ($00-$7e) and 1; \3...: labels.
; A label points at the two tile counts. The tiles follow, uncompressed and
; 16-byte aligned for GDMA (see LoadTilesetGFX): INCBIN them after this, the
; first TILESET_BANK0_TILES of the file, then TILESET_BANK1_TILES from $80.
; Tiles past the last one the tileset's metatiles use are left out.
	assert 0 < (\1) && (\1) < $80 && (\2) <= $80
	REDEF TILESET_BANK0_TILES EQU \1
	REDEF TILESET_BANK1_TILES EQU \2
	SHIFT 2
	ds ALIGN[4, 14]
	REPT _NARG
\1::
	SHIFT
	ENDR
	db TILESET_BANK0_TILES, TILESET_BANK1_TILES
ENDM


SECTION "Tileset GFX 1", ROMX, ALIGN[4]
	tileset_gfx 96, 84, Tileset0GFX, TilesetJohtoGFX
	INCBIN "gfx/tilesets/johto.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/johto.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 116, 96, TilesetJohtoModernGFX, TilesetBattleTowerOutsideGFX
	INCBIN "gfx/tilesets/johto_modern.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/johto_modern.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 121, 11, TilesetKantoGFX
	INCBIN "gfx/tilesets/kanto.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/kanto.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 0, TilesetHouseGFX
	INCBIN "gfx/tilesets/house.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 94, 0, TilesetPlayersHouseGFX
	INCBIN "gfx/tilesets/players_house.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 0, TilesetPokecenterGFX
	INCBIN "gfx/tilesets/pokecenter.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 108, 0, TilesetGateGFX
	INCBIN "gfx/tilesets/gate.2bpp", 0, TILESET_BANK0_TILES tiles


SECTION "Tileset GFX 2", ROMX, ALIGN[4]
	tileset_gfx 96, 0, TilesetPortGFX
	INCBIN "gfx/tilesets/port.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 90, 96, TilesetLabGFX
	INCBIN "gfx/tilesets/lab.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/lab.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 0, TilesetFacilityGFX
	INCBIN "gfx/tilesets/facility.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 127, 93, TilesetMartGFX
	INCBIN "gfx/tilesets/mart.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/mart.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 71, TilesetMansionGFX
	INCBIN "gfx/tilesets/mansion.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/mansion.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 88, 68, TilesetGameCornerGFX
	INCBIN "gfx/tilesets/game_corner.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/game_corner.2bpp", $80 tiles, TILESET_BANK1_TILES tiles


SECTION "Tileset GFX 3", ROMX, ALIGN[4]
	tileset_gfx 96, 0, TilesetEliteFourRoomGFX
	INCBIN "gfx/tilesets/elite_four_room.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 0, TilesetTraditionalHouseGFX
	INCBIN "gfx/tilesets/traditional_house.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 86, 4, TilesetTrainStationGFX
	INCBIN "gfx/tilesets/train_station.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/train_station.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 95, TilesetChampionsRoomGFX
	INCBIN "gfx/tilesets/champions_room.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/champions_room.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 7, TilesetLighthouseGFX
	INCBIN "gfx/tilesets/lighthouse.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/lighthouse.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 0, TilesetPlayersRoomGFX
	INCBIN "gfx/tilesets/players_room.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 2, TilesetBattleTowerInsideGFX
	INCBIN "gfx/tilesets/battle_tower_inside.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/battle_tower_inside.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 0, TilesetTowerGFX
	INCBIN "gfx/tilesets/tower.2bpp", 0, TILESET_BANK0_TILES tiles


SECTION "Tileset GFX 4", ROMX, ALIGN[4]
	tileset_gfx 83, 0, TilesetCaveGFX
	INCBIN "gfx/tilesets/cave.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 18, TilesetParkGFX
	INCBIN "gfx/tilesets/park.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/park.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 94, 94, TilesetRuinsOfAlphGFX, TilesetHoOhWordRoomGFX, TilesetLileepWordRoomGFX, TilesetOmanyteWordRoomGFX, TilesetAerodactylWordRoomGFX
	INCBIN "gfx/tilesets/ruins_of_alph.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/ruins_of_alph.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 32, TilesetRadioTowerGFX
	INCBIN "gfx/tilesets/radio_tower.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/radio_tower.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 96, 0, TilesetUndergroundGFX
	INCBIN "gfx/tilesets/underground.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 88, TilesetIcePathGFX
	INCBIN "gfx/tilesets/ice_path.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/ice_path.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 83, 0, TilesetDarkCaveGFX
	INCBIN "gfx/tilesets/dark_cave.2bpp", 0, TILESET_BANK0_TILES tiles


SECTION "Tileset GFX 5", ROMX, ALIGN[4]
	tileset_gfx 64, 0, TilesetForestGFX
	INCBIN "gfx/tilesets/forest.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 0, TilesetMountainSideGFX
	INCBIN "gfx/tilesets/mountainside.2bpp", 0, TILESET_BANK0_TILES tiles
	tileset_gfx 96, 95, TilesetSafariRouteGFX
	INCBIN "gfx/tilesets/safari_route.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/safari_route.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 127, 96, TilesetSafariGFX, TilesetSafari2GFX
	INCBIN "gfx/tilesets/safari.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/safari.2bpp", $80 tiles, TILESET_BANK1_TILES tiles
	tileset_gfx 119, 84, TilesetSafariForestGFX
	INCBIN "gfx/tilesets/safari_forest.2bpp", 0, TILESET_BANK0_TILES tiles
	INCBIN "gfx/tilesets/safari_forest.2bpp", $80 tiles, TILESET_BANK1_TILES tiles


SECTION "Tileset Data 1", ROMX

Tileset0Coll::
TilesetJohtoColl::
INCLUDE "data/tilesets/johto_collision.asm"

TilesetIcePathColl::
INCLUDE "data/tilesets/ice_path_collision.asm"

TilesetPlayersRoomColl::
INCLUDE "data/tilesets/players_room_collision.asm"


SECTION "Tileset Data 2", ROMX

TilesetPokecenterColl::
INCLUDE "data/tilesets/pokecenter_collision.asm"

TilesetPortColl::
INCLUDE "data/tilesets/port_collision.asm"

TilesetPlayersHouseColl::
INCLUDE "data/tilesets/players_house_collision.asm"

TilesetMansionColl::
INCLUDE "data/tilesets/mansion_collision.asm"

TilesetCaveColl::
INCLUDE "data/tilesets/cave_collision.asm"

TilesetDarkCaveColl::
INCLUDE "data/tilesets/dark_cave_collision.asm"


SECTION "Tileset Data 3", ROMX

TilesetTowerColl::
INCLUDE "data/tilesets/tower_collision.asm"

TilesetLabColl::
INCLUDE "data/tilesets/lab_collision.asm"

TilesetMartColl::
INCLUDE "data/tilesets/mart_collision.asm"

TilesetGameCornerColl::
INCLUDE "data/tilesets/game_corner_collision.asm"

TilesetTrainStationColl::
INCLUDE "data/tilesets/train_station_collision.asm"


SECTION "Tileset Data 4", ROMX

TilesetEliteFourRoomColl::
INCLUDE "data/tilesets/elite_four_room_collision.asm"

TilesetParkColl::
INCLUDE "data/tilesets/park_collision.asm"

TilesetRadioTowerColl::
INCLUDE "data/tilesets/radio_tower_collision.asm"

TilesetUndergroundColl::
INCLUDE "data/tilesets/underground_collision.asm"


SECTION "Tileset Data 5", ROMX

TilesetBattleTowerInsideColl::
INCLUDE "data/tilesets/battle_tower_inside_collision.asm"

TilesetGateColl::
INCLUDE "data/tilesets/gate_collision.asm"

TilesetJohtoModernColl::
INCLUDE "data/tilesets/johto_modern_collision.asm"

TilesetTraditionalHouseColl::
INCLUDE "data/tilesets/traditional_house_collision.asm"


SECTION "Tileset Data 6", ROMX

TilesetChampionsRoomColl::
INCLUDE "data/tilesets/champions_room_collision.asm"

TilesetHouseColl::
INCLUDE "data/tilesets/house_collision.asm"

TilesetLighthouseColl::
INCLUDE "data/tilesets/lighthouse_collision.asm"

TilesetForestColl::
INCLUDE "data/tilesets/forest_collision.asm"

TilesetFacilityColl::
INCLUDE "data/tilesets/facility_collision.asm"

TilesetBattleTowerOutsideColl::
INCLUDE "data/tilesets/battle_tower_outside_collision.asm"

TilesetHoOhWordRoomColl::
TilesetLileepWordRoomColl::
TilesetOmanyteWordRoomColl::
TilesetAerodactylWordRoomColl::
INCLUDE "data/tilesets/word_room_collision.asm"


SECTION "Tileset Data 7", ROMX

TilesetRuinsOfAlphColl::
INCLUDE "data/tilesets/ruins_of_alph_collision.asm"


SECTION "Tileset Data 8", ROMX

TilesetMountainSideColl::
INCLUDE "data/tilesets/mountainside_collision.asm"


SECTION "Tileset Data 9", ROMX

TilesetKantoColl::
INCLUDE "data/tilesets/kanto_collision.asm"


SECTION "Tileset Data 12", ROMX

TilesetSafariRouteColl::
INCLUDE "data/tilesets/safari_route_collision.asm"

TilesetSafariColl::
INCLUDE "data/tilesets/safari_collision.asm"

TilesetSafari2Coll::
INCLUDE "data/tilesets/safari_2_collision.asm"

TilesetSafariForestColl::
INCLUDE "data/tilesets/safari_forest_collision.asm"


SECTION "Tileset Tables 1", ROMX

; The metatile and attribute tables, uncompressed and each prefixed with its
; length, so DecompressMetatiles copies them straight into WRAM. Decompressing
; them instead cost over two frames on every map entry, which showed as a
; stutter walking into a map whose tileset differs (a building, or one of the
; few map connections that change tileset).

Tileset0Meta::
TilesetJohtoMeta::
	dw TilesetJohtoMetaEnd - TilesetJohtoMeta - 2
INCBIN "data/tilesets/johto_metatiles.bin"
TilesetJohtoMetaEnd::

TilesetIcePathMeta::
	dw TilesetIcePathMetaEnd - TilesetIcePathMeta - 2
INCBIN "data/tilesets/ice_path_metatiles.bin"
TilesetIcePathMetaEnd::

TilesetPlayersRoomMeta::
	dw TilesetPlayersRoomMetaEnd - TilesetPlayersRoomMeta - 2
INCBIN "data/tilesets/players_room_metatiles.bin"
TilesetPlayersRoomMetaEnd::

TilesetPokecenterMeta::
	dw TilesetPokecenterMetaEnd - TilesetPokecenterMeta - 2
INCBIN "data/tilesets/pokecenter_metatiles.bin"
TilesetPokecenterMetaEnd::

TilesetPortMeta::
	dw TilesetPortMetaEnd - TilesetPortMeta - 2
INCBIN "data/tilesets/port_metatiles.bin"
TilesetPortMetaEnd::

TilesetPlayersHouseMeta::
	dw TilesetPlayersHouseMetaEnd - TilesetPlayersHouseMeta - 2
INCBIN "data/tilesets/players_house_metatiles.bin"
TilesetPlayersHouseMetaEnd::

TilesetMansionMeta::
	dw TilesetMansionMetaEnd - TilesetMansionMeta - 2
INCBIN "data/tilesets/mansion_metatiles.bin"
TilesetMansionMetaEnd::

TilesetCaveMeta::
	dw TilesetCaveMetaEnd - TilesetCaveMeta - 2
INCBIN "data/tilesets/cave_metatiles.bin"
TilesetCaveMetaEnd::

TilesetDarkCaveMeta::
	dw TilesetDarkCaveMetaEnd - TilesetDarkCaveMeta - 2
INCBIN "data/tilesets/dark_cave_metatiles.bin"
TilesetDarkCaveMetaEnd::

TilesetTowerMeta::
	dw TilesetTowerMetaEnd - TilesetTowerMeta - 2
INCBIN "data/tilesets/tower_metatiles.bin"
TilesetTowerMetaEnd::

TilesetLabMeta::
	dw TilesetLabMetaEnd - TilesetLabMeta - 2
INCBIN "data/tilesets/lab_metatiles.bin"
TilesetLabMetaEnd::

TilesetMartMeta::
	dw TilesetMartMetaEnd - TilesetMartMeta - 2
INCBIN "data/tilesets/mart_metatiles.bin"
TilesetMartMetaEnd::

TilesetGameCornerMeta::
	dw TilesetGameCornerMetaEnd - TilesetGameCornerMeta - 2
INCBIN "data/tilesets/game_corner_metatiles.bin"
TilesetGameCornerMetaEnd::

TilesetTrainStationMeta::
	dw TilesetTrainStationMetaEnd - TilesetTrainStationMeta - 2
INCBIN "data/tilesets/train_station_metatiles.bin"
TilesetTrainStationMetaEnd::

TilesetForestMeta::
	dw TilesetForestMetaEnd - TilesetForestMeta - 2
INCBIN "data/tilesets/forest_metatiles.bin"
TilesetForestMetaEnd::

TilesetEliteFourRoomMeta::
	dw TilesetEliteFourRoomMetaEnd - TilesetEliteFourRoomMeta - 2
INCBIN "data/tilesets/elite_four_room_metatiles.bin"
TilesetEliteFourRoomMetaEnd::

TilesetParkMeta::
	dw TilesetParkMetaEnd - TilesetParkMeta - 2
INCBIN "data/tilesets/park_metatiles.bin"
TilesetParkMetaEnd::

SECTION "Tileset Tables 2", ROMX

TilesetRadioTowerMeta::
	dw TilesetRadioTowerMetaEnd - TilesetRadioTowerMeta - 2
INCBIN "data/tilesets/radio_tower_metatiles.bin"
TilesetRadioTowerMetaEnd::

TilesetUndergroundMeta::
	dw TilesetUndergroundMetaEnd - TilesetUndergroundMeta - 2
INCBIN "data/tilesets/underground_metatiles.bin"
TilesetUndergroundMetaEnd::

TilesetBattleTowerInsideMeta::
	dw TilesetBattleTowerInsideMetaEnd - TilesetBattleTowerInsideMeta - 2
INCBIN "data/tilesets/battle_tower_inside_metatiles.bin"
TilesetBattleTowerInsideMetaEnd::

TilesetGateMeta::
	dw TilesetGateMetaEnd - TilesetGateMeta - 2
INCBIN "data/tilesets/gate_metatiles.bin"
TilesetGateMetaEnd::

TilesetJohtoModernMeta::
	dw TilesetJohtoModernMetaEnd - TilesetJohtoModernMeta - 2
INCBIN "data/tilesets/johto_modern_metatiles.bin"
TilesetJohtoModernMetaEnd::

TilesetTraditionalHouseMeta::
	dw TilesetTraditionalHouseMetaEnd - TilesetTraditionalHouseMeta - 2
INCBIN "data/tilesets/traditional_house_metatiles.bin"
TilesetTraditionalHouseMetaEnd::

TilesetChampionsRoomMeta::
	dw TilesetChampionsRoomMetaEnd - TilesetChampionsRoomMeta - 2
INCBIN "data/tilesets/champions_room_metatiles.bin"
TilesetChampionsRoomMetaEnd::

TilesetHouseMeta::
	dw TilesetHouseMetaEnd - TilesetHouseMeta - 2
INCBIN "data/tilesets/house_metatiles.bin"
TilesetHouseMetaEnd::

TilesetLighthouseMeta::
	dw TilesetLighthouseMetaEnd - TilesetLighthouseMeta - 2
INCBIN "data/tilesets/lighthouse_metatiles.bin"
TilesetLighthouseMetaEnd::

TilesetFacilityMeta::
	dw TilesetFacilityMetaEnd - TilesetFacilityMeta - 2
INCBIN "data/tilesets/facility_metatiles.bin"
TilesetFacilityMetaEnd::

TilesetBattleTowerOutsideMeta::
	dw TilesetBattleTowerOutsideMetaEnd - TilesetBattleTowerOutsideMeta - 2
INCBIN "data/tilesets/battle_tower_outside_metatiles.bin"
TilesetBattleTowerOutsideMetaEnd::

TilesetRuinsOfAlphMeta::
	dw TilesetRuinsOfAlphMetaEnd - TilesetRuinsOfAlphMeta - 2
INCBIN "data/tilesets/ruins_of_alph_metatiles.bin"
TilesetRuinsOfAlphMetaEnd::

TilesetHoOhWordRoomMeta::
	dw TilesetHoOhWordRoomMetaEnd - TilesetHoOhWordRoomMeta - 2
INCBIN "data/tilesets/ho_oh_word_room_metatiles.bin"
TilesetHoOhWordRoomMetaEnd::

TilesetLileepWordRoomMeta::
	dw TilesetLileepWordRoomMetaEnd - TilesetLileepWordRoomMeta - 2
INCBIN "data/tilesets/lileep_word_room_metatiles.bin"
TilesetLileepWordRoomMetaEnd::

TilesetOmanyteWordRoomMeta::
	dw TilesetOmanyteWordRoomMetaEnd - TilesetOmanyteWordRoomMeta - 2
INCBIN "data/tilesets/omanyte_word_room_metatiles.bin"
TilesetOmanyteWordRoomMetaEnd::

SECTION "Tileset Tables 3", ROMX

TilesetAerodactylWordRoomMeta::
	dw TilesetAerodactylWordRoomMetaEnd - TilesetAerodactylWordRoomMeta - 2
INCBIN "data/tilesets/aerodactyl_word_room_metatiles.bin"
TilesetAerodactylWordRoomMetaEnd::

TilesetKantoMeta::
	dw TilesetKantoMetaEnd - TilesetKantoMeta - 2
INCBIN "data/tilesets/kanto_metatiles.bin"
TilesetKantoMetaEnd::

Tileset0Attr::
TilesetJohtoAttr::
	dw TilesetJohtoAttrEnd - TilesetJohtoAttr - 2
INCBIN "data/tilesets/johto_attributes.bin"
TilesetJohtoAttrEnd::

TilesetJohtoModernAttr::
	dw TilesetJohtoModernAttrEnd - TilesetJohtoModernAttr - 2
INCBIN "data/tilesets/johto_modern_attributes.bin"
TilesetJohtoModernAttrEnd::

TilesetKantoAttr::
	dw TilesetKantoAttrEnd - TilesetKantoAttr - 2
INCBIN "data/tilesets/kanto_attributes.bin"
TilesetKantoAttrEnd::

TilesetBattleTowerOutsideAttr::
	dw TilesetBattleTowerOutsideAttrEnd - TilesetBattleTowerOutsideAttr - 2
INCBIN "data/tilesets/battle_tower_outside_attributes.bin"
TilesetBattleTowerOutsideAttrEnd::

TilesetHouseAttr::
	dw TilesetHouseAttrEnd - TilesetHouseAttr - 2
INCBIN "data/tilesets/house_attributes.bin"
TilesetHouseAttrEnd::

TilesetPlayersHouseAttr::
	dw TilesetPlayersHouseAttrEnd - TilesetPlayersHouseAttr - 2
INCBIN "data/tilesets/players_house_attributes.bin"
TilesetPlayersHouseAttrEnd::

TilesetPokecenterAttr::
	dw TilesetPokecenterAttrEnd - TilesetPokecenterAttr - 2
INCBIN "data/tilesets/pokecenter_attributes.bin"
TilesetPokecenterAttrEnd::

TilesetGateAttr::
	dw TilesetGateAttrEnd - TilesetGateAttr - 2
INCBIN "data/tilesets/gate_attributes.bin"
TilesetGateAttrEnd::

TilesetPortAttr::
	dw TilesetPortAttrEnd - TilesetPortAttr - 2
INCBIN "data/tilesets/port_attributes.bin"
TilesetPortAttrEnd::

TilesetLabAttr::
	dw TilesetLabAttrEnd - TilesetLabAttr - 2
INCBIN "data/tilesets/lab_attributes.bin"
TilesetLabAttrEnd::

TilesetFacilityAttr::
	dw TilesetFacilityAttrEnd - TilesetFacilityAttr - 2
INCBIN "data/tilesets/facility_attributes.bin"
TilesetFacilityAttrEnd::

TilesetMartAttr::
	dw TilesetMartAttrEnd - TilesetMartAttr - 2
INCBIN "data/tilesets/mart_attributes.bin"
TilesetMartAttrEnd::

SECTION "Tileset Tables 4", ROMX

TilesetMansionAttr::
	dw TilesetMansionAttrEnd - TilesetMansionAttr - 2
INCBIN "data/tilesets/mansion_attributes.bin"
TilesetMansionAttrEnd::

TilesetGameCornerAttr::
	dw TilesetGameCornerAttrEnd - TilesetGameCornerAttr - 2
INCBIN "data/tilesets/game_corner_attributes.bin"
TilesetGameCornerAttrEnd::

TilesetEliteFourRoomAttr::
	dw TilesetEliteFourRoomAttrEnd - TilesetEliteFourRoomAttr - 2
INCBIN "data/tilesets/elite_four_room_attributes.bin"
TilesetEliteFourRoomAttrEnd::

TilesetTraditionalHouseAttr::
	dw TilesetTraditionalHouseAttrEnd - TilesetTraditionalHouseAttr - 2
INCBIN "data/tilesets/traditional_house_attributes.bin"
TilesetTraditionalHouseAttrEnd::

TilesetTrainStationAttr::
	dw TilesetTrainStationAttrEnd - TilesetTrainStationAttr - 2
INCBIN "data/tilesets/train_station_attributes.bin"
TilesetTrainStationAttrEnd::

TilesetChampionsRoomAttr::
	dw TilesetChampionsRoomAttrEnd - TilesetChampionsRoomAttr - 2
INCBIN "data/tilesets/champions_room_attributes.bin"
TilesetChampionsRoomAttrEnd::

TilesetLighthouseAttr::
	dw TilesetLighthouseAttrEnd - TilesetLighthouseAttr - 2
INCBIN "data/tilesets/lighthouse_attributes.bin"
TilesetLighthouseAttrEnd::

TilesetPlayersRoomAttr::
	dw TilesetPlayersRoomAttrEnd - TilesetPlayersRoomAttr - 2
INCBIN "data/tilesets/players_room_attributes.bin"
TilesetPlayersRoomAttrEnd::

TilesetBattleTowerInsideAttr::
	dw TilesetBattleTowerInsideAttrEnd - TilesetBattleTowerInsideAttr - 2
INCBIN "data/tilesets/battle_tower_inside_attributes.bin"
TilesetBattleTowerInsideAttrEnd::

TilesetTowerAttr::
	dw TilesetTowerAttrEnd - TilesetTowerAttr - 2
INCBIN "data/tilesets/tower_attributes.bin"
TilesetTowerAttrEnd::

TilesetCaveAttr::
TilesetDarkCaveAttr::
	dw TilesetDarkCaveAttrEnd - TilesetDarkCaveAttr - 2
INCBIN "data/tilesets/cave_attributes.bin"
TilesetDarkCaveAttrEnd::

TilesetParkAttr::
	dw TilesetParkAttrEnd - TilesetParkAttr - 2
INCBIN "data/tilesets/park_attributes.bin"
TilesetParkAttrEnd::

TilesetRuinsOfAlphAttr::
	dw TilesetRuinsOfAlphAttrEnd - TilesetRuinsOfAlphAttr - 2
INCBIN "data/tilesets/ruins_of_alph_attributes.bin"
TilesetRuinsOfAlphAttrEnd::

TilesetRadioTowerAttr::
	dw TilesetRadioTowerAttrEnd - TilesetRadioTowerAttr - 2
INCBIN "data/tilesets/radio_tower_attributes.bin"
TilesetRadioTowerAttrEnd::

TilesetUndergroundAttr::
	dw TilesetUndergroundAttrEnd - TilesetUndergroundAttr - 2
INCBIN "data/tilesets/underground_attributes.bin"
TilesetUndergroundAttrEnd::

TilesetIcePathAttr::
	dw TilesetIcePathAttrEnd - TilesetIcePathAttr - 2
INCBIN "data/tilesets/ice_path_attributes.bin"
TilesetIcePathAttrEnd::

TilesetForestAttr::
	dw TilesetForestAttrEnd - TilesetForestAttr - 2
INCBIN "data/tilesets/forest_attributes.bin"
TilesetForestAttrEnd::

TilesetHoOhWordRoomAttr::
	dw TilesetHoOhWordRoomAttrEnd - TilesetHoOhWordRoomAttr - 2
INCBIN "data/tilesets/ho_oh_word_room_attributes.bin"
TilesetHoOhWordRoomAttrEnd::

SECTION "Tileset Tables 5", ROMX

TilesetLileepWordRoomAttr::
	dw TilesetLileepWordRoomAttrEnd - TilesetLileepWordRoomAttr - 2
INCBIN "data/tilesets/lileep_word_room_attributes.bin"
TilesetLileepWordRoomAttrEnd::

TilesetOmanyteWordRoomAttr::
	dw TilesetOmanyteWordRoomAttrEnd - TilesetOmanyteWordRoomAttr - 2
INCBIN "data/tilesets/omanyte_word_room_attributes.bin"
TilesetOmanyteWordRoomAttrEnd::

TilesetAerodactylWordRoomAttr::
	dw TilesetAerodactylWordRoomAttrEnd - TilesetAerodactylWordRoomAttr - 2
INCBIN "data/tilesets/aerodactyl_word_room_attributes.bin"
TilesetAerodactylWordRoomAttrEnd::

TilesetMountainSideMeta::
	dw TilesetMountainSideMetaEnd - TilesetMountainSideMeta - 2
INCBIN "data/tilesets/mountainside_metatiles.bin"
TilesetMountainSideMetaEnd::

TilesetMountainSideAttr::
	dw TilesetMountainSideAttrEnd - TilesetMountainSideAttr - 2
INCBIN "data/tilesets/mountainside_attributes.bin"
TilesetMountainSideAttrEnd::


SECTION "Tileset Tables 6", ROMX

TilesetSafariRouteMeta::
	dw TilesetSafariRouteMetaEnd - TilesetSafariRouteMeta - 2
INCBIN "data/tilesets/safari_route_metatiles.bin"
TilesetSafariRouteMetaEnd::

TilesetSafariRouteAttr::
	dw TilesetSafariRouteAttrEnd - TilesetSafariRouteAttr - 2
INCBIN "data/tilesets/safari_route_attributes.bin"
TilesetSafariRouteAttrEnd::

TilesetSafariMeta::
	dw TilesetSafariMetaEnd - TilesetSafariMeta - 2
INCBIN "data/tilesets/safari_metatiles.bin"
TilesetSafariMetaEnd::

TilesetSafariAttr::
	dw TilesetSafariAttrEnd - TilesetSafariAttr - 2
INCBIN "data/tilesets/safari_attributes.bin"
TilesetSafariAttrEnd::

TilesetSafari2Meta::
	dw TilesetSafari2MetaEnd - TilesetSafari2Meta - 2
INCBIN "data/tilesets/safari_2_metatiles.bin"
TilesetSafari2MetaEnd::

TilesetSafari2Attr::
	dw TilesetSafari2AttrEnd - TilesetSafari2Attr - 2
INCBIN "data/tilesets/safari_2_attributes.bin"
TilesetSafari2AttrEnd::

TilesetSafariForestMeta::
	dw TilesetSafariForestMetaEnd - TilesetSafariForestMeta - 2
INCBIN "data/tilesets/safari_forest_metatiles.bin"
TilesetSafariForestMetaEnd::

TilesetSafariForestAttr::
	dw TilesetSafariForestAttrEnd - TilesetSafariForestAttr - 2
INCBIN "data/tilesets/safari_forest_attributes.bin"
TilesetSafariForestAttrEnd::
