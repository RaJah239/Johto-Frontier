MACRO anim_obj_gfx
; # tiles, gfx pointer
	db \1
	dba \2
ENDM

AnimObjGFX:
; entries correspond to BATTLE_ANIM_GFX_* constants
	table_width 4, AnimObjGFX
	anim_obj_gfx  0, AnimObj00GFX
	anim_obj_gfx 21, AnimObjHitGFX
	anim_obj_gfx  3, AnimObjCutGFX
	anim_obj_gfx  6, AnimObjFireGFX
	anim_obj_gfx 18, AnimObjWaterGFX
	anim_obj_gfx 17, AnimObjLightningGFX
	anim_obj_gfx 18, AnimObjPlantGFX
	anim_obj_gfx 12, AnimObjSmokeGFX
	anim_obj_gfx  9, AnimObjExplosionGFX
	anim_obj_gfx  7, AnimObjRocksGFX
	anim_obj_gfx  6, AnimObjIceGFX
	anim_obj_gfx  8, AnimObjPokeBallGFX
	anim_obj_gfx  8, AnimObjPokeBallBGGFX
	anim_obj_gfx  9, AnimObjPoisonGFX
	anim_obj_gfx 13, AnimObjBubbleGFX
	anim_obj_gfx 16, AnimObjNoiseGFX
	anim_obj_gfx  2, AnimObjPowderGFX
	anim_obj_gfx 11, AnimObjBeamGFX
	anim_obj_gfx  9, AnimObjSpeedGFX
	anim_obj_gfx  9, AnimObjChargeGFX
	anim_obj_gfx 19, AnimObjWindGFX
	anim_obj_gfx 10, AnimObjWhipGFX
	anim_obj_gfx 12, AnimObjEggGFX
	anim_obj_gfx 18, AnimObjRopeGFX
	anim_obj_gfx 13, AnimObjPsychicGFX
	anim_obj_gfx 10, AnimObjReflectGFX
	anim_obj_gfx 25, AnimObjStatusGFX
	anim_obj_gfx 12, AnimObjSandGFX
	anim_obj_gfx 14, AnimObjWebGFX
	anim_obj_gfx 16, AnimObjHazeGFX
	anim_obj_gfx 11, AnimObjHornGFX
	anim_obj_gfx 28, AnimObjMiscGFX
	anim_obj_gfx 36, AnimObjSkyAttackGFX
	anim_obj_gfx 16, AnimObjGlobeGFX
	anim_obj_gfx 24, AnimObjShapesGFX
	anim_obj_gfx 18, AnimObjObjectsGFX
	anim_obj_gfx 34, AnimObjShineGFX
	anim_obj_gfx 35, AnimObjAngelsGFX
	anim_obj_gfx 24, AnimObjAeroblastGFX
	anim_obj_gfx  1, NULL
	anim_obj_gfx  1, NULL
	anim_obj_gfx  5, AnimObjHeartsGFX
 	anim_obj_gfx  5, AnimObjStarsGFX
 	anim_obj_gfx  9, AnimObjGlowGFX
 	anim_obj_gfx  6, AnimObjIcicleCrashGFX
 	anim_obj_gfx 12, AnimObjWaterBallGFX
	anim_obj_gfx  2, AnimObjUnownGFX
	anim_obj_gfx  4, AnimObjTaunt1GFX
	anim_obj_gfx  4, AnimObjTaunt2GFX
	anim_obj_gfx  8, AnimObjChopGFX
	anim_obj_gfx 18, AnimObjHurricaneGFX
	anim_obj_gfx 18, AnimObjBulkUpGFX
	anim_obj_gfx  5, AnimObjRingsGFX
	anim_obj_gfx 10, AnimObjBigRingsGFX
	anim_obj_gfx 24, AnimObjSwirlGFX
	anim_obj_gfx 32, AnimObjVortexGFX
	anim_obj_gfx  9, AnimObjSmokePuffGFX
	anim_obj_gfx  2, AnimObjStatsGFX
	anim_obj_gfx  8, AnimObjFocusBlastGFX
	anim_obj_gfx 12, AnimObjBigGlowClearGFX
	anim_obj_gfx 22, AnimObjObjects2GFX
	anim_obj_gfx  9, AnimObjHit2GFX
	anim_obj_gfx 28, AnimObjAquaJetGFX
	anim_obj_gfx 16, AnimObjAuraSphereGFX
	anim_obj_gfx  2, AnimObjWindBGGFX
	anim_obj_gfx 18, AnimObjPoison2GFX
	anim_obj_gfx 48, AnimObjUTurnGFX
	anim_obj_gfx 28, AnimObjVoltSwitchGFX
	anim_obj_gfx 25, AnimObjHit3GFX
	anim_obj_gfx  8, AnimObjGlowShadowGFX
	anim_obj_gfx  5, AnimObjTrickRoomGFX
	anim_obj_gfx  3, AnimObjObjectsSurprisedGFX
	anim_obj_gfx 18, AnimObjMushroomGFX
	anim_obj_gfx  9, AnimObjBubbleSourGFX
	anim_obj_gfx  1, AnimObjMisc2GFX
	anim_obj_gfx  9, AnimObjBugBuzzGFX
	anim_obj_gfx  9, AnimObjMidGlowClearGFX
	anim_obj_gfx 12, AnimObjBerryGFX
	anim_obj_gfx 16, AnimObjPsystrikeGFX
	anim_obj_gfx 16, AnimObjHornLeechGFX
	anim_obj_gfx  3, AnimObjLightningExtraGFX
	anim_obj_gfx  1, AnimObjCutExtraGFX
	anim_obj_gfx  6, AnimObjMiscExtraGFX
	anim_obj_gfx  9, AnimObjPoisonExtraGFX
	anim_obj_gfx  2, AnimObjHornExtraGFX
	anim_obj_gfx  8, AnimObjFlowerGFX
	anim_obj_gfx 56, AnimObjLeafStormGFX
	anim_obj_gfx 18, AnimObjWoodGFX
	assert_table_length NUM_BATTLE_ANIM_GFX + 1
