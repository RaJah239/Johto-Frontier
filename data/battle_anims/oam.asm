MACRO battleanimoam
; vtile offset, data length, data pointer
	db \1, \2
	dw \3
ENDM

BattleAnimOAMData:
; entries correspond to BATTLE_ANIM_OAMSET_* constants
	table_width 4, BattleAnimOAMData
	battleanimoam $00, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_00
	battleanimoam $04,  9, .OAMData_01 ; BATTLE_ANIM_OAMSET_01
	battleanimoam $08,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_02
	battleanimoam $09,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_03
	battleanimoam $0d,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_04
	battleanimoam $0f,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_05
	battleanimoam $13,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_06
	battleanimoam $04, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_07
	battleanimoam $08, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_08
	battleanimoam $08, 16, .OAMData_09 ; BATTLE_ANIM_OAMSET_09
	battleanimoam $00,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_0A
	battleanimoam $02,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_0B
	battleanimoam $06,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_0C
	battleanimoam $07,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_0D
	battleanimoam $02,  3, .OAMData_0e ; BATTLE_ANIM_OAMSET_0E
	battleanimoam $04,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_0F
	battleanimoam $05,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_10
	battleanimoam $00,  2, .OAMData_11 ; BATTLE_ANIM_OAMSET_11
	battleanimoam $02,  2, .OAMData_11 ; BATTLE_ANIM_OAMSET_12
	battleanimoam $00,  4, .OAMData_13 ; BATTLE_ANIM_OAMSET_13
	battleanimoam $00,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_14
	battleanimoam $01,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_15
	battleanimoam $02,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_16
	battleanimoam $03,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_17
	battleanimoam $00,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_18
	battleanimoam $01, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_19
	battleanimoam $05, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_1A
	battleanimoam $00,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_1B
	battleanimoam $02,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_1D
	battleanimoam $06,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_1E
	battleanimoam $07,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_1F
	battleanimoam $08,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_20
	battleanimoam $04,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_21
	battleanimoam $09, 22, .OAMData_22 ; BATTLE_ANIM_OAMSET_22
	battleanimoam $04,  2, .OAMData_11 ; BATTLE_ANIM_OAMSET_23
	battleanimoam $06,  2, .OAMData_11 ; BATTLE_ANIM_OAMSET_24
	battleanimoam $0c,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_25
	battleanimoam $0a,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_26
	battleanimoam $0b,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_27
	battleanimoam $08,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_28
	battleanimoam $06,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_29
	battleanimoam $00,  5, .OAMData_2a ; BATTLE_ANIM_OAMSET_2A
	battleanimoam $03,  6, .OAMData_2b ; BATTLE_ANIM_OAMSET_2B
	battleanimoam $00,  7, .OAMData_2c ; BATTLE_ANIM_OAMSET_2C
	battleanimoam $03,  8, .OAMData_2d ; BATTLE_ANIM_OAMSET_2D
	battleanimoam $00,  9, .OAMData_2e ; BATTLE_ANIM_OAMSET_2E
	battleanimoam $00,  4, .OAMData_2f ; BATTLE_ANIM_OAMSET_2F
	battleanimoam $02,  4, .OAMData_30 ; BATTLE_ANIM_OAMSET_30
	battleanimoam $04,  6, .OAMData_31 ; BATTLE_ANIM_OAMSET_31
	battleanimoam $00,  2, .OAMData_32 ; BATTLE_ANIM_OAMSET_32
	battleanimoam $00,  7, .OAMData_33 ; BATTLE_ANIM_OAMSET_33
	battleanimoam $00, 14, .OAMData_32 ; BATTLE_ANIM_OAMSET_34
	battleanimoam $00, 21, .OAMData_33 ; BATTLE_ANIM_OAMSET_35
	battleanimoam $00,  2, .OAMData_36 ; BATTLE_ANIM_OAMSET_36
	battleanimoam $00,  6, .OAMData_36 ; BATTLE_ANIM_OAMSET_37
	battleanimoam $00, 10, .OAMData_36 ; BATTLE_ANIM_OAMSET_38
	battleanimoam $00, 14, .OAMData_36 ; BATTLE_ANIM_OAMSET_39
	battleanimoam $00,  2, .OAMData_3a ; BATTLE_ANIM_OAMSET_3A
	battleanimoam $00,  6, .OAMData_3a ; BATTLE_ANIM_OAMSET_3B
	battleanimoam $00, 10, .OAMData_3a ; BATTLE_ANIM_OAMSET_3C
	battleanimoam $00, 14, .OAMData_3a ; BATTLE_ANIM_OAMSET_3D
	battleanimoam $00,  4, .OAMData_3e ; BATTLE_ANIM_OAMSET_3E
	battleanimoam $00, 16, .OAMData_3e ; BATTLE_ANIM_OAMSET_3F
	battleanimoam $00, 26, .OAMData_3e ; BATTLE_ANIM_OAMSET_40
	battleanimoam $00, 26, .OAMData_41 ; BATTLE_ANIM_OAMSET_41
	battleanimoam $0e,  4, .OAMData_42 ; BATTLE_ANIM_OAMSET_42
	battleanimoam $0e,  8, .OAMData_42 ; BATTLE_ANIM_OAMSET_43
	battleanimoam $0e,  4, .OAMData_44 ; BATTLE_ANIM_OAMSET_44
	battleanimoam $0e,  8, .OAMData_44 ; BATTLE_ANIM_OAMSET_45
	battleanimoam $0e,  4, .OAMData_46 ; BATTLE_ANIM_OAMSET_46
	battleanimoam $0e,  4, .OAMData_47 ; BATTLE_ANIM_OAMSET_47
	battleanimoam $02,  4, .OAMData_49 ; BATTLE_ANIM_OAMSET_49
	battleanimoam $02,  2, .OAMData_4a ; BATTLE_ANIM_OAMSET_4A
	battleanimoam $00,  5, .OAMData_0f ; BATTLE_ANIM_OAMSET_4B
	battleanimoam $00,  6, .OAMData_4c ; BATTLE_ANIM_OAMSET_4C
	battleanimoam $00,  7, .OAMData_4d ; BATTLE_ANIM_OAMSET_4D
	battleanimoam $00,  3, .OAMData_4d ; BATTLE_ANIM_OAMSET_4E
	battleanimoam $00,  8, .OAMData_4f ; BATTLE_ANIM_OAMSET_4F
	battleanimoam $00,  9, .OAMData_50 ; BATTLE_ANIM_OAMSET_50
	battleanimoam $00, 10, .OAMData_51 ; BATTLE_ANIM_OAMSET_51
	battleanimoam $00,  6, .OAMData_51 ; BATTLE_ANIM_OAMSET_52
	battleanimoam $00,  9, .OAMData_01 ; BATTLE_ANIM_OAMSET_53
	battleanimoam $04,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_54
	battleanimoam $05,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_55
	battleanimoam $00,  2, .OAMData_56 ; BATTLE_ANIM_OAMSET_56
	battleanimoam $02,  2, .OAMData_56 ; BATTLE_ANIM_OAMSET_57
	battleanimoam $04,  2, .OAMData_56 ; BATTLE_ANIM_OAMSET_58
	battleanimoam $02,  4, .OAMData_59 ; BATTLE_ANIM_OAMSET_59
	battleanimoam $02,  4, .OAMData_5a ; BATTLE_ANIM_OAMSET_5A
	battleanimoam $02,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_5B
	battleanimoam $04,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_5C
	battleanimoam $06,  4, .OAMData_5d ; BATTLE_ANIM_OAMSET_5D
	battleanimoam $08,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_5E
	battleanimoam $09,  2, .OAMData_0c ; BATTLE_ANIM_OAMSET_5F
	battleanimoam $05,  2, .OAMData_60 ; BATTLE_ANIM_OAMSET_60
	battleanimoam $00,  2, .OAMData_61 ; BATTLE_ANIM_OAMSET_61
	battleanimoam $00,  5, .OAMData_61 ; BATTLE_ANIM_OAMSET_62
	battleanimoam $00,  9, .OAMData_61 ; BATTLE_ANIM_OAMSET_63
	battleanimoam $09,  9, .OAMData_61 ; BATTLE_ANIM_OAMSET_64
	battleanimoam $00,  4, .OAMData_65 ; BATTLE_ANIM_OAMSET_65
	battleanimoam $00,  7, .OAMData_65 ; BATTLE_ANIM_OAMSET_66
	battleanimoam $00,  9, .OAMData_65 ; BATTLE_ANIM_OAMSET_67
	battleanimoam $04,  1, .OAMData_69 ; BATTLE_ANIM_OAMSET_69
	battleanimoam $05,  2, .OAMData_6a ; BATTLE_ANIM_OAMSET_6A
	battleanimoam $06,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_6B
	battleanimoam $0a,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_6C
	battleanimoam $0e,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_6D
	battleanimoam $08,  5, .OAMData_6e ; BATTLE_ANIM_OAMSET_6E
	battleanimoam $0d,  3, .OAMData_6f ; BATTLE_ANIM_OAMSET_6F
	battleanimoam $01,  8, .OAMData_70 ; BATTLE_ANIM_OAMSET_70
	battleanimoam $03,  8, .OAMData_70 ; BATTLE_ANIM_OAMSET_71
	battleanimoam $05,  8, .OAMData_70 ; BATTLE_ANIM_OAMSET_72
	battleanimoam $07,  8, .OAMData_70 ; BATTLE_ANIM_OAMSET_73
	battleanimoam $06,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_74
	battleanimoam $07,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_75
	battleanimoam $0a,  2, .OAMData_76 ; BATTLE_ANIM_OAMSET_76
	battleanimoam $00,  1, .OAMData_77 ; BATTLE_ANIM_OAMSET_77
	battleanimoam $00,  3, .OAMData_78 ; BATTLE_ANIM_OAMSET_78
	battleanimoam $00,  6, .OAMData_79 ; BATTLE_ANIM_OAMSET_79
	battleanimoam $00,  9, .OAMData_7a ; BATTLE_ANIM_OAMSET_7A
	battleanimoam $00, 12, .OAMData_7b ; BATTLE_ANIM_OAMSET_7B
	battleanimoam $00, 14, .OAMData_7c ; BATTLE_ANIM_OAMSET_7C
	battleanimoam $00, 15, .OAMData_7d ; BATTLE_ANIM_OAMSET_7D
	battleanimoam $08,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_7F
	battleanimoam $0d,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_80
	battleanimoam $0e,  4, .OAMData_30 ; BATTLE_ANIM_OAMSET_81
	battleanimoam $10,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_82
	battleanimoam $11,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_83
	battleanimoam $04,  2, .OAMData_6a ; BATTLE_ANIM_OAMSET_84
	battleanimoam $0a,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_86
	battleanimoam $00,  8, .OAMData_87 ; BATTLE_ANIM_OAMSET_87
	battleanimoam $00, 12, .OAMData_88 ; BATTLE_ANIM_OAMSET_88
	battleanimoam $00, 16, .OAMData_87 ; BATTLE_ANIM_OAMSET_89
	battleanimoam $09,  2, .OAMData_8a ; BATTLE_ANIM_OAMSET_8A
	battleanimoam $09,  4, .OAMData_8a ; BATTLE_ANIM_OAMSET_8B
	battleanimoam $09,  6, .OAMData_8a ; BATTLE_ANIM_OAMSET_8C
	battleanimoam $09,  8, .OAMData_8a ; BATTLE_ANIM_OAMSET_8D
	battleanimoam $12,  5, .OAMData_8e ; BATTLE_ANIM_OAMSET_8E
	battleanimoam $00,  4, .OAMData_8f ; BATTLE_ANIM_OAMSET_8F
	battleanimoam $04,  4, .OAMData_8f ; BATTLE_ANIM_OAMSET_90
	battleanimoam $08,  4, .OAMData_8f ; BATTLE_ANIM_OAMSET_91
	battleanimoam $0c,  4, .OAMData_8f ; BATTLE_ANIM_OAMSET_92
	battleanimoam $00,  6, .OAMData_93 ; BATTLE_ANIM_OAMSET_93
	battleanimoam $0c,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_98
	battleanimoam $00, 36, .OAMData_9b ; BATTLE_ANIM_OAMSET_9B
	battleanimoam $0d,  2, .OAMData_9c ; BATTLE_ANIM_OAMSET_9C
	battleanimoam $0d,  4, .OAMData_9c ; BATTLE_ANIM_OAMSET_9D
	battleanimoam $0d,  6, .OAMData_9c ; BATTLE_ANIM_OAMSET_9E
	battleanimoam $08,  7, .OAMData_a0 ; BATTLE_ANIM_OAMSET_A0
	battleanimoam $08,  5, .OAMData_a0 ; BATTLE_ANIM_OAMSET_A1
	battleanimoam $08,  3, .OAMData_a0 ; BATTLE_ANIM_OAMSET_A2
	battleanimoam $00, 16, .OAMData_1c ; BATTLE_ANIM_OAMSET_A3
	battleanimoam $00,  9, .OAMData_a4 ; BATTLE_ANIM_OAMSET_A8
	battleanimoam $06,  9, .OAMData_a4 ; BATTLE_ANIM_OAMSET_A9
	battleanimoam $0c,  9, .OAMData_a4 ; BATTLE_ANIM_OAMSET_AA
	battleanimoam $12,  9, .OAMData_a4 ; BATTLE_ANIM_OAMSET_AB
	battleanimoam $03,  4, .OAMData_59 ; BATTLE_ANIM_OAMSET_AC
	battleanimoam $0c,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_AD
	battleanimoam $11,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_B0
	battleanimoam $12,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_B1
	battleanimoam $16,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_B2
	battleanimoam $1a,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_B4
	battleanimoam $15,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_B6
	battleanimoam $0a, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_B7
	battleanimoam $10, 16, .OAMData_1c ; BATTLE_ANIM_OAMSET_B8
	battleanimoam $08,  2, .OAMData_11 ; BATTLE_ANIM_OAMSET_BB
	battleanimoam $20,  6, .OAMData_bc ; BATTLE_ANIM_OAMSET_BC
	battleanimoam $18,  4, .OAMData_30 ; BATTLE_ANIM_OAMSET_BF
	battleanimoam $14,  9, .OAMData_01 ; BATTLE_ANIM_OAMSET_C0
	battleanimoam $0e, 16, .OAMData_c1 ; BATTLE_ANIM_OAMSET_C1
	battleanimoam $09,  6, .OAMData_c2 ; BATTLE_ANIM_OAMSET_C2
	battleanimoam $0b,  4, .OAMData_30 ; BATTLE_ANIM_OAMSET_C5
	battleanimoam $1a,  6, .OAMData_02 ; BATTLE_ANIM_OAMSET_C6
	battleanimoam $1c, 16, .OAMData_c1 ; BATTLE_ANIM_OAMSET_C7
	battleanimoam $05,  6, .OAMData_c8 ; BATTLE_ANIM_OAMSET_C8
	battleanimoam $0b,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_C9
	battleanimoam $09,  4, .OAMData_ca ; BATTLE_ANIM_OAMSET_CA
	battleanimoam $0b,  4, .OAMData_04 ; BATTLE_ANIM_OAMSET_CB
	battleanimoam $11, 13, .OAMData_cc ; BATTLE_ANIM_OAMSET_CC
	battleanimoam $00,  9, .OAMData_cd ; BATTLE_ANIM_OAMSET_CD
	battleanimoam $06,  9, .OAMData_cd ; BATTLE_ANIM_OAMSET_CE
	battleanimoam $00, 12, .OAMData_cf ; BATTLE_ANIM_OAMSET_CF
	battleanimoam $06, 12, .OAMData_cf ; BATTLE_ANIM_OAMSET_D0
	battleanimoam $0c, 12, .OAMData_cf ; BATTLE_ANIM_OAMSET_D1
	battleanimoam $12, 12, .OAMData_cf ; BATTLE_ANIM_OAMSET_D2
	battleanimoam $00, 13, .OAMData_cc ; BATTLE_ANIM_OAMSET_D3
	battleanimoam $00,  7, .OAMData_d4 ; BATTLE_ANIM_OAMSET_D4
	battleanimoam $00,  6, .OAMData_d5 ; BATTLE_ANIM_OAMSET_D5
	battleanimoam $00, 14, .OAMData_d6 ; BATTLE_ANIM_OAMSET_D6
	battleanimoam $00, 12, .OAMData_d7 ; BATTLE_ANIM_OAMSET_D7
	battleanimoam $00, 13, .OAMData_Snow ; BATTLEANIMOAMSET_SNOW
	battleanimoam $00,  2, .OAMData_StoneEdge ; BATTLE_ANIM_OAMSET_STONE_EDGE
	battleanimoam $00, 18, .OAMData_Hurricane ; BATTLE_ANIM_OAMSET_HURRICANE
	battleanimoam $00, 18, .OAMData_BulkUp  ; BATTLE_ANIM_OAMSET_BULK_UP1
	battleanimoam $09, 18, .OAMData_BulkUp  ; BATTLE_ANIM_OAMSET_BULK_UP2
	battleanimoam $00, 24, .OAMData_BigRing  ; BATTLE_ANIM_OAMSET_BIG_RING1
	battleanimoam $06, 16, .OAMData_00 ; BATTLE_ANIM_OAMSET_BIG_RING2
	battleanimoam $00,  8, .OAMData_SmallRing  ; BATTLE_ANIM_OAMSET_SMALL_RING
	battleanimoam $0c,  9, .OAMData_cd ; BATTLE_ANIM_OAMSET_D9
	battleanimoam $12,  9, .OAMData_cd ; BATTLE_ANIM_OAMSET_DA
	battleanimoam $00, 16, .OAMData_e0 ; BATTLE_ANIM_OAMSET_DB
	battleanimoam $08, 16, .OAMData_e0 ; BATTLE_ANIM_OAMSET_DC
	battleanimoam $10, 16, .OAMData_e0 ; BATTLE_ANIM_OAMSET_DD
	battleanimoam $18, 16, .OAMData_e0 ; BATTLE_ANIM_OAMSET_DE
	battleanimoam $00, 16, .OAMData_Stats ; BATTLE_ANIM_OAMSET_STAT
	battleanimoam $00, 29, .OAMData_BigGlowClear ; BATTLE_ANIM_OAMSET_BIG_GLOW_CLEAR_2
	battleanimoam $00, 12, .OAMData_AquaJetSmall ; BATTLE_ANIM_OAMSET_AQUA_JET_1
	battleanimoam $06, 16, .OAMData_AquaJetLarge ; BATTLE_ANIM_OAMSET_AQUA_JET_2
	battleanimoam $0e, 16, .OAMData_AquaJetLarge ; BATTLE_ANIM_OAMSET_AQUA_JET_3
	battleanimoam $16, 12, .OAMData_AquaJetSmall ; BATTLE_ANIM_OAMSET_AQUA_JET_4
	battleanimoam $00,  4, .OAMData_59 ; BATTLE_ANIM_OAMSET_AGILITY_WIND_BG
	battleanimoam $09,  9, .OAMData_f3 ; BATTLE_ANIM_OAMSET_F3
	battleanimoam $20, 16, .OAMData_1c ; BATTLE_ANIM_OAMSET_U_TURN_FALL
	battleanimoam $00, 16, .OAMData_VoltSwitch1 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_1
	battleanimoam $00, 16, .OAMData_VoltSwitch2 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_2
	battleanimoam $00, 16, .OAMData_VoltSwitch3 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_3
	battleanimoam $00, 16, .OAMData_VoltSwitch4 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_4
	battleanimoam $00, 16, .OAMData_VoltSwitch5 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_5
	battleanimoam $00, 16, .OAMData_VoltSwitch6 ; BATTLE_ANIM_OAMSET_VOLT_SWITCH_6
	battleanimoam $0f,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_DISCHARGE_SPARKS_N_1
	battleanimoam $0e,  1, .OAMData_0f ; BATTLE_ANIM_OAMSET_DISCHARGE_SPARKS_N_2
	battleanimoam $00, 12, .OAMData_fb ; BATTLE_ANIM_OAMSET_FB
	battleanimoam $00,  6, .OAMData_IcicleCrash ; BATTLE_ANIM_OAMSET_ICICLE_CRASH
	battleanimoam $03,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_EA
	battleanimoam $01,  4, .OAMData_02 ; BATTLE_ANIM_OAMSET_EB
	battleanimoam $00,  9, .OAMData_Mushroom1 ; BATTLE_ANIM_OAMSET_MUSHROOM_1
	battleanimoam $06,  9, .OAMData_Mushroom1 ; BATTLE_ANIM_OAMSET_MUSHROOM_2
	battleanimoam $0c,  9, .OAMData_Mushroom1 ; BATTLE_ANIM_OAMSET_MUSHROOM_3
	battleanimoam $00,  2, .OAMData_Droplet ; BATTLE_ANIM_OAMSET_DROPLET
	battleanimoam $fc,  3, .OAMData_BugBuzz1 ; BATTLE_ANIM_OAMSET_BUG_BUZZ_1
	battleanimoam $f8,  5, .OAMData_BugBuzz2 ; BATTLE_ANIM_OAMSET_BUG_BUZZ_2
	battleanimoam $00, 20, .OAMData_MidGlow1 ; BATTLE_ANIM_OAMSET_MID_GLOW_1
	battleanimoam $05, 16, .OAMData_MidGlow2 ; BATTLE_ANIM_OAMSET_MID_GLOW_2
	battleanimoam $07,  4, .OAMData_03 ; BATTLE_ANIM_OAMSET_MEDIUM_HORN
	battleanimoam $02,  8, .OAMData_WithdrawShell ; BATTLE_ANIM_OAMSET_WITHDRAW_SHELL
	assert_table_length NUM_BATTLE_ANIM_OAMSETS

.OAMData_Stats:
; a row of 8 chevrons (Polished Crystal)
for x, -3, 5
	dbsprite x, -1, 0, 0, $00, $0
endr
for x, -3, 5
	dbsprite x,  0, 0, 0, $01, $0
endr

.OAMData_cd:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $02, $0
	dbsprite  -2,  -1, 4, 4, $03, $0
	dbsprite  -1,  -1, 4, 4, $04, $0
	dbsprite   0,  -1, 4, 4, $05, $0
	dbsprite  -2,   0, 4, 4, $02, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,   0, 4, 4, $00, X_FLIP | Y_FLIP

.OAMData_11:
	dbsprite  -1,  -1, 4, 0, $00, $0
	dbsprite  -1,   0, 4, 0, $01, $0

.OAMData_56:
	dbsprite  -1,  -1, 0, 4, $00, $0
	dbsprite   0,  -1, 0, 4, $01, $0

.OAMData_IcicleCrash:
.OAMData_03:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, $0
	dbsprite  -1,   0, 0, 0, $02, $0
	dbsprite   0,   0, 0, 0, $03, $0
; BATTLE_ANIM_OAMSET_ICICLE_CRASH reads 6 sprites: .OAMData_03's 4 and these 2
	dbsprite  -1,   1, 0, 0, $04, $0
	dbsprite   0,   1, 0, 0, $05, $0

.OAMData_02:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $00, X_FLIP
	dbsprite  -1,   0, 0, 0, $00, Y_FLIP
	dbsprite   0,   0, 0, 0, $00, X_FLIP | Y_FLIP

; BATTLE_ANIM_OAMSET_C6 reads 6 sprites from .OAMData_02: its 4 and these 2
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0

.OAMData_01:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $00, X_FLIP
	dbsprite  -2,  -1, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $03, $0
	dbsprite   0,  -1, 4, 4, $02, X_FLIP | Y_FLIP
	dbsprite  -2,   0, 4, 4, $00, Y_FLIP
	dbsprite  -1,   0, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,   0, 4, 4, $00, X_FLIP | Y_FLIP

.OAMData_cf:
	dbsprite  -2,  -2, 4, 0, $00, $0
	dbsprite  -1,  -2, 4, 0, $01, $0
	dbsprite   0,  -2, 4, 0, $02, $0
	dbsprite  -2,  -1, 4, 0, $03, $0
	dbsprite  -1,  -1, 4, 0, $04, $0
	dbsprite   0,  -1, 4, 0, $05, $0
	dbsprite  -2,   0, 4, 0, $05, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 4, 0, $04, X_FLIP | Y_FLIP
	dbsprite   0,   0, 4, 0, $03, X_FLIP | Y_FLIP
	dbsprite  -2,   1, 4, 0, $02, X_FLIP | Y_FLIP
	dbsprite  -1,   1, 4, 0, $01, X_FLIP | Y_FLIP
	dbsprite   0,   1, 4, 0, $00, X_FLIP | Y_FLIP

.OAMData_1c:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $02, $0
	dbsprite   1,  -2, 0, 0, $03, $0
	dbsprite  -2,  -1, 0, 0, $04, $0
	dbsprite  -1,  -1, 0, 0, $05, $0
	dbsprite   0,  -1, 0, 0, $06, $0
	dbsprite   1,  -1, 0, 0, $07, $0
	dbsprite  -2,   0, 0, 0, $08, $0
	dbsprite  -1,   0, 0, 0, $09, $0
	dbsprite   0,   0, 0, 0, $0a, $0
	dbsprite   1,   0, 0, 0, $0b, $0
	dbsprite  -2,   1, 0, 0, $0c, $0
	dbsprite  -1,   1, 0, 0, $0d, $0
	dbsprite   0,   1, 0, 0, $0e, $0
	dbsprite   1,   1, 0, 0, $0f, $0

.OAMData_00:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite  -2,  -1, 0, 0, $02, $0
	dbsprite  -1,  -1, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $01, X_FLIP
	dbsprite   1,  -2, 0, 0, $00, X_FLIP
	dbsprite   0,  -1, 0, 0, $03, X_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP
	dbsprite  -2,   0, 0, 0, $02, Y_FLIP
	dbsprite  -1,   0, 0, 0, $03, Y_FLIP
	dbsprite  -2,   1, 0, 0, $00, Y_FLIP
	dbsprite  -1,   1, 0, 0, $01, Y_FLIP
	dbsprite   0,   0, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_09:
	dbsprite  -3,  -3, 4, 4, $00, $0
	dbsprite  -2,  -3, 4, 4, $01, $0
	dbsprite  -3,  -2, 4, 4, $02, $0
	dbsprite  -2,  -2, 4, 4, $03, $0
	dbsprite   0,  -3, 4, 4, $01, X_FLIP
	dbsprite   1,  -3, 4, 4, $00, X_FLIP
	dbsprite   0,  -2, 4, 4, $03, X_FLIP
	dbsprite   1,  -2, 4, 4, $02, X_FLIP
	dbsprite  -3,   0, 4, 4, $02, Y_FLIP
	dbsprite  -2,   0, 4, 4, $03, Y_FLIP
	dbsprite  -3,   1, 4, 4, $00, Y_FLIP
	dbsprite  -2,   1, 4, 4, $01, Y_FLIP
	dbsprite   0,   0, 4, 4, $03, X_FLIP | Y_FLIP
	dbsprite   1,   0, 4, 4, $02, X_FLIP | Y_FLIP
	dbsprite   0,   1, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 4, 4, $00, X_FLIP | Y_FLIP

.OAMData_0c:
	dbsprite  -1,  -1, 0, 4, $00, $0
	dbsprite   0,  -1, 0, 4, $00, X_FLIP

.OAMData_6a:
	dbsprite  -1,   0, 0, 0, $00, $0
	dbsprite   0,   0, 0, 0, $00, X_FLIP

.OAMData_04:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $00, X_FLIP
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,   0, 0, 0, $01, X_FLIP

.OAMData_0e:
	dbsprite  -1,  -1, 4, 0, $00, $0
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,   0, 0, 0, $01, X_FLIP

.OAMData_5d:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, $0
	dbsprite  -1,   0, 0, 0, $00, Y_FLIP
	dbsprite   0,   0, 0, 0, $01, Y_FLIP

.OAMData_13:
	dbsprite  -1,  -1, 0, 2, $02, $0
	dbsprite  -1,   0, 0, 2, $03, $0
	dbsprite   0,  -2, 0, 6, $02, $0
	dbsprite   0,  -1, 0, 6, $03, $0

.OAMData_22:
	dbsprite -11,   1, 0, 0, $01, $0
	dbsprite -10,   0, 0, 0, $02, $0
	dbsprite  -9,   0, 0, 0, $03, $0
	dbsprite  -8,   0, 0, 0, $00, $0
	dbsprite  -7,   0, 0, 0, $03, $0
	dbsprite  -6,   0, 0, 0, $00, $0
	dbsprite  -5,   0, 0, 0, $03, $0
	dbsprite  -4,   0, 0, 0, $00, $0
	dbsprite  -3,   0, 0, 0, $03, $0
	dbsprite  -2,   0, 0, 0, $00, $0
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,  -1, 0, 0, $02, $0
	dbsprite   1,  -1, 0, 0, $03, $0
	dbsprite   2,  -1, 0, 0, $00, $0
	dbsprite   3,  -1, 0, 0, $03, $0
	dbsprite   4,  -1, 0, 0, $00, $0
	dbsprite   5,  -1, 0, 0, $03, $0
	dbsprite   6,  -1, 0, 0, $00, $0
	dbsprite   7,  -1, 0, 0, $03, $0
	dbsprite   8,  -1, 0, 0, $00, $0
	dbsprite   9,  -1, 0, 0, $01, $0
	dbsprite  10,  -2, 0, 0, $02, $0

.OAMData_2a:
	dbsprite  -1,  -3, 0, 4, $00, $0
	dbsprite   0,  -3, 0, 4, $00, X_FLIP
	dbsprite  -1,  -2, 0, 4, $01, $0
	dbsprite   0,  -2, 0, 4, $01, X_FLIP
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_2b:
	dbsprite  -1,  -4, 0, 4, $00, $0
	dbsprite   0,  -4, 0, 4, $00, X_FLIP
	dbsprite  -1,  -3, 0, 4, $01, $0
	dbsprite   0,  -3, 0, 4, $01, X_FLIP
	dbsprite  -1,  -2, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_2c:
	dbsprite  -1,  -5, 0, 4, $00, $0
	dbsprite   0,  -5, 0, 4, $00, X_FLIP
	dbsprite  -1,  -4, 0, 4, $01, $0
	dbsprite   0,  -4, 0, 4, $01, X_FLIP
	dbsprite  -1,  -3, 4, 4, $02, $0
	dbsprite  -1,  -2, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_2d:
	dbsprite  -1,  -6, 0, 4, $00, $0
	dbsprite   0,  -6, 0, 4, $00, X_FLIP
	dbsprite  -1,  -5, 0, 4, $01, $0
	dbsprite   0,  -5, 0, 4, $01, X_FLIP
	dbsprite  -1,  -4, 4, 4, $02, $0
	dbsprite  -1,  -3, 4, 4, $02, $0
	dbsprite  -1,  -2, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_2e:
	dbsprite  -1,  -7, 0, 4, $00, $0
	dbsprite   0,  -7, 0, 4, $00, X_FLIP
	dbsprite  -1,  -6, 0, 4, $01, $0
	dbsprite   0,  -6, 0, 4, $01, X_FLIP
	dbsprite  -1,  -5, 4, 4, $02, $0
	dbsprite  -1,  -4, 4, 4, $02, $0
	dbsprite  -1,  -3, 4, 4, $02, $0
	dbsprite  -1,  -2, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_2f:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $00, X_FLIP
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,   0, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_30:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, $0
	dbsprite  -1,   0, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   0,   0, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_31:
	dbsprite  -1,  -2, 0, 4, $00, $0
	dbsprite   0,  -2, 0, 4, $01, $0
	dbsprite  -1,  -1, 0, 4, $02, $0
	dbsprite   0,  -1, 0, 4, $03, $0
	dbsprite  -1,   0, 0, 4, $04, $0
	dbsprite   0,   0, 0, 4, $05, $0

.OAMData_76:
	dbsprite  -1,  -1, 0, 5, $00, $0
	dbsprite   0,  -1, 0, 1, $00, $0

.OAMData_32:
	dbsprite  -2,  -1, 4, 0, $00, $0
	dbsprite   0,  -1, 4, 0, $00, $0
	dbsprite  -2,  -3, 4, 0, $00, $0
	dbsprite   0,  -3, 4, 0, $00, $0
	dbsprite  -3,  -2, 4, 0, $00, $0
	dbsprite  -2,  -2, 4, 0, $01, $0
	dbsprite  -1,  -2, 4, 0, $00, $0
	dbsprite   0,  -2, 4, 0, $01, $0
	dbsprite   1,  -2, 4, 0, $00, $0
	dbsprite  -4,  -1, 4, 0, $00, $0
	dbsprite  -3,  -1, 4, 0, $01, $0
	dbsprite  -1,  -1, 4, 0, $01, $0
	dbsprite   1,  -1, 4, 0, $01, $0
	dbsprite   2,  -1, 4, 0, $00, $0

.OAMData_33:
	dbsprite  -2,  -2, 4, 0, $00, $0
	dbsprite   0,  -2, 4, 0, $00, $0
	dbsprite  -3,  -1, 4, 0, $00, $0
	dbsprite  -2,  -1, 4, 0, $01, $0
	dbsprite  -1,  -1, 4, 0, $00, $0
	dbsprite   0,  -1, 4, 0, $01, $0
	dbsprite   1,  -1, 4, 0, $00, $0
	dbsprite  -2,  -4, 4, 0, $00, $0
	dbsprite   0,  -4, 4, 0, $00, $0
	dbsprite  -3,  -3, 4, 0, $00, $0
	dbsprite  -2,  -3, 4, 0, $01, $0
	dbsprite  -1,  -3, 4, 0, $00, $0
	dbsprite   0,  -3, 4, 0, $01, $0
	dbsprite   1,  -3, 4, 0, $00, $0
	dbsprite  -4,  -2, 4, 0, $00, $0
	dbsprite  -3,  -2, 4, 0, $01, $0
	dbsprite  -1,  -2, 4, 0, $01, $0
	dbsprite   1,  -2, 4, 0, $01, $0
	dbsprite   2,  -2, 4, 0, $00, $0
	dbsprite  -4,  -1, 4, 0, $01, $0
	dbsprite   2,  -1, 4, 0, $01, $0

.OAMData_36:
	dbsprite  -1,  -7, 0, 4, $00, $0
	dbsprite   0,  -7, 0, 4, $01, $0
	dbsprite  -1,  -6, 0, 4, $02, $0
	dbsprite   0,  -6, 0, 4, $03, $0
	dbsprite  -1,  -5, 0, 4, $04, $0
	dbsprite   0,  -5, 0, 4, $05, $0
	dbsprite  -1,  -4, 0, 4, $06, $0
	dbsprite   0,  -4, 0, 4, $07, $0
	dbsprite  -1,  -3, 0, 4, $08, $0
	dbsprite   0,  -3, 0, 4, $09, $0
	dbsprite  -1,  -2, 0, 4, $0a, $0
	dbsprite   0,  -2, 0, 4, $0b, $0
	dbsprite  -1,  -1, 0, 4, $0c, $0
	dbsprite   0,  -1, 0, 4, $0d, $0

.OAMData_3a:
	dbsprite  -1,  -7, 0, 4, $0c, $0
	dbsprite   0,  -7, 0, 4, $0d, $0
	dbsprite  -1,  -6, 0, 4, $08, $0
	dbsprite   0,  -6, 0, 4, $09, $0
	dbsprite  -1,  -5, 0, 4, $04, $0
	dbsprite   0,  -5, 0, 4, $05, $0
	dbsprite  -1,  -4, 0, 4, $00, $0
	dbsprite   0,  -4, 0, 4, $01, $0
	dbsprite  -1,  -3, 0, 4, $02, $0
	dbsprite   0,  -3, 0, 4, $03, $0
	dbsprite   0,  -2, 0, 4, $02, $0
	dbsprite   1,  -2, 0, 4, $03, $0
	dbsprite   0,  -1, 0, 4, $0a, $0
	dbsprite   1,  -1, 0, 4, $0b, $0

.OAMData_3e:
	dbsprite  -2,   1, 0, 4, $00, Y_FLIP
	dbsprite  -1,   1, 0, 4, $02, Y_FLIP
	dbsprite   0,   1, 0, 4, $02, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 4, $00, X_FLIP | Y_FLIP
	dbsprite  -3,  -1, 0, 4, $09, X_FLIP
	dbsprite  -2,  -1, 0, 4, $08, X_FLIP
	dbsprite  -1,  -1, 0, 4, $06, $0
	dbsprite   0,  -1, 0, 4, $07, $0
	dbsprite   1,  -1, 0, 4, $08, $0
	dbsprite   2,  -1, 0, 4, $09, $0
	dbsprite  -3,   0, 0, 4, $01, X_FLIP
	dbsprite  -2,   0, 0, 4, $00, X_FLIP
	dbsprite  -1,   0, 0, 4, $0c, $0
	dbsprite   0,   0, 0, 4, $0d, $0
	dbsprite   1,   0, 0, 4, $00, $0
	dbsprite   2,   0, 0, 4, $01, $0
	dbsprite  -2,  -3, 0, 4, $00, $0
	dbsprite  -1,  -3, 0, 4, $02, $0
	dbsprite   0,  -3, 0, 4, $02, X_FLIP
	dbsprite   1,  -3, 0, 4, $00, X_FLIP
	dbsprite  -3,  -2, 0, 4, $03, X_FLIP
	dbsprite  -2,  -2, 0, 4, $02, X_FLIP
	dbsprite  -1,  -2, 0, 4, $04, $0
	dbsprite   0,  -2, 0, 4, $05, $0
	dbsprite   1,  -2, 0, 4, $02, $0
	dbsprite   2,  -2, 0, 4, $03, $0

.OAMData_41:
	dbsprite  -2,  -3, 0, 4, $00, $0
	dbsprite  -1,  -3, 0, 4, $02, $0
	dbsprite   0,  -3, 0, 4, $02, X_FLIP
	dbsprite   1,  -3, 0, 4, $00, X_FLIP
	dbsprite  -3,  -2, 4, 4, $00, $0
	dbsprite  -2,  -2, 4, 4, $01, $0
	dbsprite  -1,  -2, 0, 4, $05, X_FLIP
	dbsprite   0,  -2, 0, 4, $04, X_FLIP
	dbsprite   0,  -2, 4, 4, $01, X_FLIP
	dbsprite   1,  -2, 4, 4, $00, X_FLIP
	dbsprite  -3,  -1, 4, 4, $02, $0
	dbsprite  -2,  -1, 4, 4, $03, $0
	dbsprite  -1,  -1, 0, 4, $07, X_FLIP
	dbsprite   0,  -1, 0, 4, $06, X_FLIP
	dbsprite   0,  -1, 4, 4, $03, X_FLIP
	dbsprite   1,  -1, 4, 4, $02, X_FLIP
	dbsprite  -3,   0, 4, 4, $04, $0
	dbsprite  -2,   0, 4, 4, $05, $0
	dbsprite  -1,   0, 0, 4, $0d, X_FLIP
	dbsprite   0,   0, 0, 4, $0c, X_FLIP
	dbsprite   0,   0, 4, 4, $05, X_FLIP
	dbsprite   1,   0, 4, 4, $04, X_FLIP
	dbsprite  -2,   1, 0, 4, $00, Y_FLIP
	dbsprite  -1,   1, 0, 4, $02, Y_FLIP
	dbsprite   0,   1, 0, 4, $02, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 4, $00, X_FLIP | Y_FLIP

.OAMData_42:
	dbsprite  -1,  -3, 4, 0, $02, $0
	dbsprite  -1,   2, 4, 0, $02, X_FLIP | Y_FLIP
	dbsprite  -3,  -1, 0, 4, $01, $0
	dbsprite   2,  -1, 0, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -4, 4, 0, $02, $0
	dbsprite  -1,   3, 4, 0, $02, X_FLIP | Y_FLIP
	dbsprite  -4,  -1, 0, 4, $01, $0
	dbsprite   3,  -1, 0, 4, $01, X_FLIP | Y_FLIP

.OAMData_44:
	dbsprite  -3,  -3, 5, 5, $00, X_FLIP
	dbsprite   1,  -3, 3, 5, $00, $0
	dbsprite  -3,   1, 5, 3, $00, X_FLIP | Y_FLIP
	dbsprite   1,   1, 3, 3, $00, Y_FLIP
	dbsprite  -4,  -4, 5, 5, $00, X_FLIP
	dbsprite   2,  -4, 3, 5, $00, $0
	dbsprite  -4,   2, 5, 3, $00, X_FLIP | Y_FLIP
	dbsprite   2,   2, 3, 3, $00, Y_FLIP

.OAMData_46:
	dbsprite  -1,  -3, 4, 4, $02, $0
	dbsprite  -1,   1, 4, 4, $02, X_FLIP | Y_FLIP
	dbsprite  -3,  -1, 4, 4, $01, $0
	dbsprite   1,  -1, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_47:
	dbsprite  -2,  -2, 0, 0, $00, X_FLIP
	dbsprite   1,  -2, 0, 0, $00, $0
	dbsprite  -2,   1, 0, 0, $00, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $00, Y_FLIP

.OAMData_49:
	dbsprite  -2,  -1, 0, 4, $00, X_FLIP
	dbsprite  -1,  -1, 0, 2, $00, X_FLIP
	dbsprite   0,  -1, 0, 2, $00, $0
	dbsprite   1,  -1, 0, 4, $00, $0

.OAMData_4a:
	dbsprite  -1,  -1, 0, 4, $00, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 0, 4, $00, Y_FLIP

.OAMData_0f:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,  -1, 4, 4, $01, $0
	dbsprite  -1,  -1, 4, 4, $01, X_FLIP
	dbsprite  -2,   0, 4, 4, $01, Y_FLIP
	dbsprite  -1,   0, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_4c:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,   0, 6, 2, $00, $0
	dbsprite  -3,   0, 6, 2, $01, $0
	dbsprite  -2,   0, 6, 2, $01, X_FLIP
	dbsprite  -3,   1, 6, 2, $01, Y_FLIP
	dbsprite  -2,   1, 6, 2, $01, X_FLIP | Y_FLIP

.OAMData_4d:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,   0, 6, 2, $00, $0
	dbsprite  -2,   1, 0, 0, $00, $0
	dbsprite  -3,   1, 0, 0, $01, $0
	dbsprite  -2,   1, 0, 0, $01, X_FLIP
	dbsprite  -3,   2, 0, 0, $01, Y_FLIP
	dbsprite  -2,   2, 0, 0, $01, X_FLIP | Y_FLIP

.OAMData_4f:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,   0, 6, 2, $00, $0
	dbsprite  -2,   1, 0, 0, $00, $0
	dbsprite  -3,   1, 2, 6, $00, $0
	dbsprite  -4,   1, 2, 6, $01, $0
	dbsprite  -3,   1, 2, 6, $01, X_FLIP
	dbsprite  -4,   2, 2, 6, $01, Y_FLIP
	dbsprite  -3,   2, 2, 6, $01, X_FLIP | Y_FLIP

.OAMData_50:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,   0, 6, 2, $00, $0
	dbsprite  -2,   1, 0, 0, $00, $0
	dbsprite  -3,   1, 2, 6, $00, $0
	dbsprite  -4,   2, 4, 4, $00, $0
	dbsprite  -5,   2, 4, 4, $01, $0
	dbsprite  -4,   2, 4, 4, $01, X_FLIP
	dbsprite  -5,   3, 4, 4, $01, Y_FLIP
	dbsprite  -4,   3, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_51:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -2,   0, 6, 2, $00, $0
	dbsprite  -2,   1, 0, 0, $00, $0
	dbsprite  -3,   1, 2, 6, $00, $0
	dbsprite  -4,   2, 4, 4, $00, $0
	dbsprite  -5,   3, 6, 2, $00, $0
	dbsprite  -6,   3, 6, 2, $01, $0
	dbsprite  -5,   3, 6, 2, $01, X_FLIP
	dbsprite  -6,   4, 6, 2, $01, Y_FLIP
	dbsprite  -5,   4, 6, 2, $01, X_FLIP | Y_FLIP

.OAMData_59:
	dbsprite  -2,  -1, 0, 4, $00, $0
	dbsprite  -1,  -1, 0, 4, $01, $0
	dbsprite   0,  -1, 0, 4, $01, X_FLIP
	dbsprite   1,  -1, 0, 4, $00, X_FLIP

.OAMData_5a:
	dbsprite  -2,  -1, 0, 4, $02, $0
	dbsprite  -1,  -1, 0, 4, $01, $0
	dbsprite   0,  -1, 0, 4, $01, X_FLIP
	dbsprite   1,  -1, 0, 4, $02, X_FLIP

.OAMData_60:
	dbsprite  -1,  -1, 4, 0, $00, $0

.OAMData_69:
	dbsprite  -1,   0, 4, 0, $00, $0

.OAMData_61:
	dbsprite  -4,  -1, 4, 4, $00, $0
	dbsprite  -3,  -1, 4, 4, $01, $0
	dbsprite  -2,  -1, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $03, $0
	dbsprite   0,  -1, 4, 4, $04, $0
	dbsprite   1,  -1, 4, 4, $05, $0
	dbsprite   2,  -1, 4, 4, $06, $0
	dbsprite   1,  -2, 4, 4, $07, $0
	dbsprite   2,  -2, 4, 4, $08, $0

.OAMData_65:
	dbsprite  -4,  -2, 4, 4, $08, X_FLIP
	dbsprite  -3,  -2, 4, 4, $07, X_FLIP
	dbsprite  -4,  -1, 4, 4, $06, X_FLIP
	dbsprite  -3,  -1, 4, 4, $05, X_FLIP
	dbsprite  -2,  -1, 4, 4, $04, X_FLIP
	dbsprite  -1,  -1, 4, 4, $03, X_FLIP
	dbsprite   0,  -1, 4, 4, $02, X_FLIP
	dbsprite   1,  -1, 4, 4, $01, X_FLIP
	dbsprite   2,  -1, 4, 4, $00, X_FLIP

.OAMData_d4:
	dbsprite  -4,   0, 4, 0, $00, OBP_NUM
	dbsprite  -3,   0, 4, 0, $01, OBP_NUM
	dbsprite  -2,   0, 4, 0, $02, OBP_NUM
	dbsprite  -1,   0, 4, 0, $03, OBP_NUM
	dbsprite   0,   0, 4, 0, $04, OBP_NUM
	dbsprite   1,   0, 4, 0, $05, OBP_NUM
	dbsprite   2,   0, 4, 0, $06, OBP_NUM

.OAMData_d6:
	dbsprite  -4,  -1, 4, 0, $00, OBP_NUM
	dbsprite  -4,   0, 4, 0, $01, OBP_NUM
	dbsprite  -3,  -1, 4, 0, $02, OBP_NUM
	dbsprite  -3,   0, 4, 0, $03, OBP_NUM
	dbsprite  -2,  -1, 4, 0, $04, OBP_NUM
	dbsprite  -2,   0, 4, 0, $05, OBP_NUM
	dbsprite  -1,  -1, 4, 0, $06, OBP_NUM
	dbsprite  -1,   0, 4, 0, $07, OBP_NUM
	dbsprite   0,  -1, 4, 0, $08, OBP_NUM
	dbsprite   0,   0, 4, 0, $09, OBP_NUM
	dbsprite   1,  -1, 4, 0, $0a, OBP_NUM
	dbsprite   1,   0, 4, 0, $0b, OBP_NUM
	dbsprite   2,  -1, 4, 0, $0c, OBP_NUM
	dbsprite   2,   0, 4, 0, $0d, OBP_NUM

.OAMData_d5:
	dbsprite  -3,   0, 0, 0, $00, $1 | OBP_NUM
	dbsprite  -2,   0, 0, 0, $01, $1 | OBP_NUM
	dbsprite  -1,   0, 0, 0, $02, $1 | OBP_NUM
	dbsprite   0,   0, 0, 0, $03, $1 | OBP_NUM
	dbsprite   1,   0, 0, 0, $04, $1 | OBP_NUM
	dbsprite   2,   0, 0, 0, $05, $1 | OBP_NUM

.OAMData_d7:
	dbsprite  -3,   0, 0, 0, $00, $1 | OBP_NUM
	dbsprite  -3,   1, 0, 0, $01, $1 | OBP_NUM
	dbsprite  -2,   0, 0, 0, $02, $1 | OBP_NUM
	dbsprite  -2,   1, 0, 0, $03, $1 | OBP_NUM
	dbsprite  -1,   0, 0, 0, $04, $1 | OBP_NUM
	dbsprite  -1,   1, 0, 0, $05, $1 | OBP_NUM
	dbsprite   0,   0, 0, 0, $06, $1 | OBP_NUM
	dbsprite   0,   1, 0, 0, $07, $1 | OBP_NUM
	dbsprite   1,   0, 0, 0, $08, $1 | OBP_NUM
	dbsprite   1,   1, 0, 0, $09, $1 | OBP_NUM
	dbsprite   2,   0, 0, 0, $0a, $1 | OBP_NUM
	dbsprite   2,   1, 0, 0, $0b, $1 | OBP_NUM

.OAMData_6e:
	dbsprite   0,  -2, 4, 4, $00, $0
	dbsprite  -2,  -1, 4, 4, $01, $0
	dbsprite  -1,  -1, 4, 4, $02, $0
	dbsprite   0,  -1, 4, 4, $03, $0
	dbsprite  -2,   0, 4, 4, $04, $0

.OAMData_6f:
	dbsprite  -2,  -1, 4, 4, $00, $0
	dbsprite  -1,  -1, 4, 4, $01, $0
	dbsprite   0,  -1, 4, 4, $02, $0

.OAMData_77:
	dbsprite   1,  -4, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_78:
	dbsprite   1,  -4, 4, 4, $00, $0
	dbsprite   0,  -4, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -3, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_79:
	dbsprite   1,  -4, 4, 4, $01, $0
	dbsprite   0,  -4, 4, 4, $00, $0
	dbsprite  -1,  -4, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -3, 4, 4, $00, $0
	dbsprite   0,  -3, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -2, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_7a:
	dbsprite  -2,  -4, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -4, 4, 4, $00, $0
	dbsprite   0,  -4, 4, 4, $01, $0
	dbsprite  -1,  -3, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,  -3, 4, 4, $00, $0
	dbsprite   1,  -3, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -2, 4, 4, $00, $0
	dbsprite   1,  -1, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_7b:
	dbsprite  -3,  -4, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -2,  -4, 4, 4, $00, $0
	dbsprite  -1,  -4, 4, 4, $01, $0
	dbsprite  -2,  -3, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -3, 4, 4, $00, $0
	dbsprite   0,  -3, 4, 4, $01, $0
	dbsprite  -1,  -2, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,  -2, 4, 4, $00, $0
	dbsprite   1,  -2, 4, 4, $01, $0
	dbsprite   0,  -1, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 4, 4, $00, $0
	dbsprite   1,   0, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_7c:
	dbsprite  -3,  -4, 4, 4, $00, $0
	dbsprite  -2,  -4, 4, 4, $01, $0
	dbsprite  -3,  -3, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -2,  -3, 4, 4, $00, $0
	dbsprite  -1,  -3, 4, 4, $01, $0
	dbsprite  -2,  -2, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -2, 4, 4, $00, $0
	dbsprite   0,  -2, 4, 4, $01, $0
	dbsprite  -1,  -1, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 4, 4, $00, $0
	dbsprite   1,  -1, 4, 4, $01, $0
	dbsprite   0,   0, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,   0, 4, 4, $00, $0
	dbsprite   1,   1, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_7d:
	dbsprite  -3,  -4, 4, 4, $01, $0
	dbsprite  -3,  -3, 4, 4, $00, $0
	dbsprite  -2,  -3, 4, 4, $01, $0
	dbsprite  -3,  -2, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite  -2,  -1, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite   0,  -1, 4, 4, $01, $0
	dbsprite  -1,   0, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,   0, 4, 4, $00, $0
	dbsprite   1,   0, 4, 4, $01, $0
	dbsprite   0,   1, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 4, 4, $00, $0
	dbsprite   1,   2, 4, 4, $01, X_FLIP | Y_FLIP

.OAMData_70:
	dbsprite  -1,  -2, 0, 0, $00, $0
	dbsprite  -1,  -1, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $00, X_FLIP
	dbsprite   0,  -1, 0, 0, $01, X_FLIP
	dbsprite  -1,   0, 0, 0, $01, Y_FLIP
	dbsprite  -1,   1, 0, 0, $00, Y_FLIP
	dbsprite   0,   0, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_87:
	dbsprite  -1,  -2, 0, 4, $00, $0
	dbsprite   0,  -2, 0, 4, $01, $0
	dbsprite  -1,  -1, 0, 4, $02, $0
	dbsprite   0,  -1, 0, 4, $03, $0
	dbsprite  -1,  -1, 0, 4, $00, $0
	dbsprite   0,  -1, 0, 4, $01, $0
	dbsprite  -1,   0, 0, 4, $02, $0
	dbsprite   0,   0, 0, 4, $03, $0
	dbsprite  -1,  -3, 0, 4, $00, $0
	dbsprite   0,  -3, 0, 4, $01, $0
	dbsprite  -1,  -2, 0, 4, $02, $0
	dbsprite   0,  -2, 0, 4, $03, $0
	dbsprite  -1,   0, 0, 4, $00, $0
	dbsprite   0,   0, 0, 4, $01, $0
	dbsprite  -1,   1, 0, 4, $02, $0
	dbsprite   0,   1, 0, 4, $03, $0

.OAMData_88:
	dbsprite  -1,  -2, 0, 0, $00, $0
	dbsprite   0,  -2, 0, 0, $01, $0
	dbsprite  -1,  -1, 0, 0, $02, $0
	dbsprite   0,  -1, 0, 0, $03, $0
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, $0
	dbsprite  -1,   0, 0, 0, $02, $0
	dbsprite   0,   0, 0, 0, $03, $0
	dbsprite  -1,   0, 0, 0, $00, $0
	dbsprite   0,   0, 0, 0, $01, $0
	dbsprite  -1,   1, 0, 0, $02, $0
	dbsprite   0,   1, 0, 0, $03, $0

.OAMData_8a:
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite   0,  -1, 4, 0, $00, $0
	dbsprite   1,  -2, 4, 4, $00, $0
	dbsprite   2,  -2, 4, 0, $00, $0
	dbsprite   3,  -3, 4, 4, $00, $0
	dbsprite   4,  -3, 4, 0, $00, $0
	dbsprite   5,  -4, 4, 0, $00, $0
	dbsprite   6,  -5, 4, 4, $00, $0

.OAMData_8e:
	dbsprite  -1,  -3, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite  -1,  -1, 4, 4, $02, $0
	dbsprite  -1,   0, 4, 4, $01, Y_FLIP
	dbsprite  -1,   1, 4, 4, $00, Y_FLIP

.OAMData_8f:
	dbsprite  -2,  -1, 0, 4, $00, $0
	dbsprite  -1,  -1, 0, 4, $01, $0
	dbsprite   0,  -1, 0, 4, $02, $0
	dbsprite   1,  -1, 0, 4, $03, $0

.OAMData_93:
	dbsprite  -2,  -1, 4, 0, $00, $0
	dbsprite  -1,  -1, 4, 0, $01, $0
	dbsprite   0,  -1, 4, 0, $02, $0
	dbsprite  -2,   0, 4, 0, $03, $0
	dbsprite  -1,   0, 4, 0, $04, $0
	dbsprite   0,   0, 4, 0, $05, $0

.OAMData_9b:
	dbsprite   1,  -4, 0, 4, $00, $0
	dbsprite   2,  -4, 0, 4, $01, $0
	dbsprite  -1,  -3, 0, 4, $02, $0
	dbsprite   0,  -3, 0, 4, $03, $0
	dbsprite   1,  -3, 0, 4, $04, $0
	dbsprite   2,  -3, 0, 4, $05, $0
	dbsprite   3,  -3, 0, 4, $06, $0
	dbsprite  -2,  -2, 0, 4, $07, $0
	dbsprite  -1,  -2, 0, 4, $08, $0
	dbsprite   0,  -2, 0, 4, $09, $0
	dbsprite   1,  -2, 0, 4, $0a, $0
	dbsprite   2,  -2, 0, 4, $0b, $0
	dbsprite   3,  -2, 0, 4, $0c, $0
	dbsprite   4,  -2, 0, 4, $0d, $0
	dbsprite  -3,  -1, 0, 4, $0e, $0
	dbsprite  -2,  -1, 0, 4, $0f, $0
	dbsprite  -1,  -1, 0, 4, $10, $0
	dbsprite   0,  -1, 0, 4, $11, $0
	dbsprite   1,  -1, 0, 4, $12, $0
	dbsprite   2,  -1, 0, 4, $13, $0
	dbsprite  -5,   0, 0, 4, $14, $0
	dbsprite  -4,   0, 0, 4, $15, $0
	dbsprite  -3,   0, 0, 4, $16, $0
	dbsprite  -2,   0, 0, 4, $17, $0
	dbsprite  -1,   0, 0, 4, $18, $0
	dbsprite   0,   0, 0, 4, $19, $0
	dbsprite   1,   0, 0, 4, $1a, $0
	dbsprite   2,   0, 0, 4, $1b, $0
	dbsprite   3,   0, 0, 4, $1c, $0
	dbsprite  -5,   1, 0, 4, $1d, $0
	dbsprite  -4,   1, 0, 4, $1e, $0
	dbsprite  -2,   1, 0, 4, $1f, $0
	dbsprite  -1,   1, 0, 4, $20, $0
	dbsprite   0,   1, 0, 4, $21, $0
	dbsprite   1,   1, 0, 4, $22, $0
	dbsprite   0,   2, 0, 4, $23, $0

.OAMData_9c:
	dbsprite  -1,   0, 0, 4, $02, $0
	dbsprite   0,   0, 0, 4, $03, $0
	dbsprite  -1,  -1, 0, 4, $01, $0
	dbsprite   0,  -1, 0, 4, $01, X_FLIP
	dbsprite  -1,  -2, 0, 4, $00, $0
	dbsprite   0,  -2, 0, 4, $00, X_FLIP

.OAMData_a0:
	dbsprite  -1,  -2, 4, 4, $00, $0
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite  -1,   0, 4, 4, $00, $0
	dbsprite  -1,  -3, 4, 4, $00, $0
	dbsprite  -1,   1, 4, 4, $00, $0
	dbsprite  -1,  -4, 4, 4, $00, $0
	dbsprite  -1,   2, 4, 4, $00, $0

.OAMData_a4:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $02, $0
	dbsprite  -2,  -1, 4, 4, $03, $0
	dbsprite  -1,  -1, 4, 4, $04, $0
	dbsprite   0,  -1, 4, 4, $05, $0
	dbsprite  -2,   0, 4, 4, $00, Y_FLIP
	dbsprite  -1,   0, 4, 4, $01, Y_FLIP
	dbsprite   0,   0, 4, 4, $02, Y_FLIP

.OAMData_e0:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $02, $0
	dbsprite   1,  -2, 0, 0, $03, $0
	dbsprite  -2,  -1, 0, 0, $04, $0
	dbsprite  -1,  -1, 0, 0, $05, $0
	dbsprite   0,  -1, 0, 0, $06, $0
	dbsprite   1,  -1, 0, 0, $07, $0
	dbsprite  -2,   0, 0, 0, $07, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 0, 0, $06, X_FLIP | Y_FLIP
	dbsprite   0,   0, 0, 0, $05, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 0, $04, X_FLIP | Y_FLIP
	dbsprite  -2,   1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite  -1,   1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_bc:
	dbsprite  -3,  -1, 0, 4, $00, $0
	dbsprite  -2,  -1, 0, 4, $01, $0
	dbsprite  -1,  -1, 0, 4, $02, $0
	dbsprite   0,  -1, 0, 4, $02, X_FLIP
	dbsprite   1,  -1, 0, 4, $01, X_FLIP
	dbsprite   2,  -1, 0, 4, $00, X_FLIP

.OAMData_c1:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $02, $0
	dbsprite   1,  -2, 0, 0, $00, X_FLIP
	dbsprite  -2,  -1, 0, 0, $03, $0
	dbsprite  -1,  -1, 0, 0, $04, $0
	dbsprite   0,  -1, 0, 0, $04, X_FLIP
	dbsprite   1,  -1, 0, 0, $05, $0
	dbsprite  -2,   0, 0, 0, $05, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 0, 0, $04, Y_FLIP
	dbsprite   0,   0, 0, 0, $04, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite  -2,   1, 0, 0, $00, Y_FLIP
	dbsprite  -1,   1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_c2:
	dbsprite  -2,  -1, 0, 0, $00, $0
	dbsprite  -1,  -1, 0, 0, $01, $0
	dbsprite   0,  -1, 0, 0, $00, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 0, 0, $00, $0
	dbsprite   0,   0, 0, 0, $01, $0
	dbsprite   1,   0, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_c8:
	dbsprite   1,  -1, 4, 0, $00, $0
	dbsprite   2,  -1, 4, 0, $01, $0
	dbsprite  -1,   0, 4, 0, $02, $0
	dbsprite   0,   0, 4, 0, $03, $0
	dbsprite   1,   0, 4, 0, $04, $0
	dbsprite   2,   0, 4, 0, $05, $0

.OAMData_ca:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,   0, 0, 0, $01, X_FLIP

.OAMData_cc:
	dbsprite -13,  -2, 4, 0, $00, $0
	dbsprite -11,  -4, 4, 0, $00, $0
	dbsprite  -9,  -1, 4, 0, $00, $0
	dbsprite  -7,  -5, 4, 0, $00, $0
	dbsprite  -5,  -3, 4, 0, $00, $0
	dbsprite  -3,  -5, 4, 0, $00, $0
	dbsprite  -1,  -3, 4, 0, $00, $0
	dbsprite   0,  -3, 4, 0, $00, $0
	dbsprite   2,  -5, 4, 0, $00, $0
	dbsprite   4,   0, 4, 0, $00, $0
	dbsprite   6,  -2, 4, 0, $00, $0
	dbsprite   8,  -4, 4, 0, $00, $0
	dbsprite  10,  -2, 4, 0, $00, $0

.OAMData_Snow:
	dbsprite -13,  -2, 4, 0, $04, $0
	dbsprite -11,  -4, 4, 0, $04, $0
	dbsprite  -9,  -1, 4, 0, $04, $0
	dbsprite  -7,  -5, 4, 0, $04, $0
	dbsprite  -5,  -3, 4, 0, $04, $0
	dbsprite  -3,  -5, 4, 0, $04, $0
	dbsprite  -1,  -3, 4, 0, $04, $0
	dbsprite   0,  -3, 4, 0, $04, $0
	dbsprite   2,  -5, 4, 0, $04, $0
	dbsprite   4,   0, 4, 0, $04, $0
	dbsprite   6,  -2, 4, 0, $04, $0
	dbsprite   8,  -4, 4, 0, $04, $0
	dbsprite  10,  -2, 4, 0, $04, $0

.OAMData_StoneEdge:
	dbsprite  -1,  -1, 4, 0, $05, $0
	dbsprite  -1,   0, 4, 0, $06, $0

.OAMData_Hurricane:
	dbsprite  -2,  -4, 4, 0, $00, $0
	dbsprite  -1,  -4, 4, 0, $01, $0
	dbsprite   0,  -4, 4, 0, $02, $0
	dbsprite  -2,  -3, 4, 0, $03, $0
	dbsprite  -1,  -3, 4, 0, $04, $0
	dbsprite   0,  -3, 4, 0, $05, $0
	dbsprite  -2,  -2, 4, 0, $06, $0
	dbsprite  -1,  -2, 4, 0, $07, $0
	dbsprite   0,  -2, 4, 0, $08, $0
	dbsprite  -2,  -1, 4, 0, $09, $0
	dbsprite  -1,  -1, 4, 0, $0a, $0
	dbsprite   0,  -1, 4, 0, $0b, $0
	dbsprite  -2,   0, 4, 0, $0c, $0
	dbsprite  -1,   0, 4, 0, $0d, $0
	dbsprite   0,   0, 4, 0, $0e, $0
	dbsprite  -2,   1, 4, 0, $0f, $0
	dbsprite  -1,   1, 4, 0, $10, $0
	dbsprite   0,   1, 4, 0, $11, $0

.OAMData_BulkUp:
	dbsprite   0,  -2, 4, 4, $00, $0
	dbsprite   1,  -2, 4, 4, $01, $0
	dbsprite   2,  -2, 4, 4, $02, $0
	dbsprite   0,  -1, 4, 4, $03, $0
	dbsprite   1,  -1, 4, 4, $04, $0
	dbsprite   2,  -1, 4, 4, $05, $0
	dbsprite   0,   0, 4, 4, $06, $0
	dbsprite   1,   0, 4, 4, $07, $0
	dbsprite   2,   0, 4, 4, $08, $0
	dbsprite  -3,  -2, 4, 4, $00, X_FLIP
	dbsprite  -4,  -2, 4, 4, $01, X_FLIP
	dbsprite  -5,  -2, 4, 4, $02, X_FLIP
	dbsprite  -3,  -1, 4, 4, $03, X_FLIP
	dbsprite  -4,  -1, 4, 4, $04, X_FLIP
	dbsprite  -5,  -1, 4, 4, $05, X_FLIP
	dbsprite  -3,   0, 4, 4, $06, X_FLIP
	dbsprite  -4,   0, 4, 4, $07, X_FLIP
	dbsprite  -5,   0, 4, 4, $08, X_FLIP

.OAMData_BigRing:
	dbsprite  -3,  -4, 0, 7, $00, $0
	dbsprite  -2,  -4, 0, 7, $01, $0
	dbsprite  -1,  -4, 0, 7, $02, $0
	dbsprite  -3,  -3, 0, 7, $03, $0
	dbsprite  -2,  -3, 0, 7, $04, $0
	dbsprite  -3,  -2, 0, 7, $05, $0
	dbsprite   2,  -4, 0, 7, $00, X_FLIP
	dbsprite   1,  -4, 0, 7, $01, X_FLIP
	dbsprite   0,  -4, 0, 7, $02, X_FLIP
	dbsprite   2,  -3, 0, 7, $03, X_FLIP
	dbsprite   1,  -3, 0, 7, $04, X_FLIP
	dbsprite   2,  -2, 0, 7, $05, X_FLIP
	dbsprite  -3,   1, 0, 7, $00, Y_FLIP
	dbsprite  -2,   1, 0, 7, $01, Y_FLIP
	dbsprite  -1,   1, 0, 7, $02, Y_FLIP
	dbsprite  -3,   0, 0, 7, $03, Y_FLIP
	dbsprite  -2,   0, 0, 7, $04, Y_FLIP
	dbsprite  -3,  -1, 0, 7, $05, Y_FLIP
	dbsprite   2,   1, 0, 7, $00, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 7, $01, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 7, $02, X_FLIP | Y_FLIP
	dbsprite   2,   0, 0, 7, $03, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 7, $04, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 7, $05, X_FLIP | Y_FLIP

.OAMData_SmallRing:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $00, X_FLIP
	dbsprite  -2,  -1, 4, 4, $02, $0
	dbsprite   0,  -1, 4, 4, $02, X_FLIP | Y_FLIP
	dbsprite  -2,   0, 4, 4, $00, Y_FLIP
	dbsprite  -1,   0, 4, 4, $01, X_FLIP | Y_FLIP
	dbsprite   0,   0, 4, 4, $00, X_FLIP | Y_FLIP

.OAMData_BigGlowClear:
	dbsprite  -2,  -4, 0, 7, $00, 0
	dbsprite  -1,  -4, 0, 7, $01, 0
	dbsprite  -3,  -3, 0, 7, $02, 0
	dbsprite  -2,  -3, 0, 7, $03, 0
	dbsprite  -1,  -3, 0, 7, $04, 0
	dbsprite  -3,  -2, 0, 7, $05, 0
	dbsprite  -2,  -2, 0, 7, $06, 0
	dbsprite   1,  -4, 0, 7, $00, X_FLIP
	dbsprite   0,  -4, 0, 7, $01, X_FLIP
	dbsprite   2,  -3, 0, 7, $02, X_FLIP
	dbsprite   1,  -3, 0, 7, $03, X_FLIP
	dbsprite   0,  -3, 0, 7, $04, X_FLIP
	dbsprite   2,  -2, 0, 7, $05, X_FLIP
	dbsprite   1,  -2, 0, 7, $06, X_FLIP
	dbsprite  -2,   1, 0, 7, $00, Y_FLIP
	dbsprite  -1,   1, 0, 7, $01, Y_FLIP
	dbsprite  -3,   0, 0, 7, $02, Y_FLIP
	dbsprite  -2,   0, 0, 7, $03, Y_FLIP
	dbsprite  -1,   0, 0, 7, $04, Y_FLIP
	dbsprite  -3,  -1, 0, 7, $05, Y_FLIP
	dbsprite  -2,  -1, 0, 7, $06, Y_FLIP
	dbsprite   1,   1, 0, 7, $00, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 7, $01, X_FLIP | Y_FLIP
	dbsprite   2,   0, 0, 7, $02, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 7, $03, X_FLIP | Y_FLIP
	dbsprite   0,   0, 0, 7, $04, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 7, $05, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 7, $06, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 0, 7, $07, X_FLIP | Y_FLIP

.OAMData_AquaJetSmall:
	dbsprite  -2,  -1, 0, 0, $00, $0
	dbsprite  -1,  -1, 0, 0, $01, $0
	dbsprite   0,  -1, 0, 0, $01, X_FLIP
	dbsprite   1,  -1, 0, 0, $00, X_FLIP
	dbsprite  -2,   0, 0, 0, $02, $0
	dbsprite  -1,   0, 0, 0, $03, $0
	dbsprite   0,   0, 0, 0, $03, X_FLIP
	dbsprite   1,   0, 0, 0, $02, X_FLIP
	dbsprite  -2,   1, 0, 0, $04, $0
	dbsprite  -1,   1, 0, 0, $05, $0
	dbsprite   0,   1, 0, 0, $05, X_FLIP
	dbsprite   1,   1, 0, 0, $04, X_FLIP

.OAMData_AquaJetLarge:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $01, X_FLIP
	dbsprite   1,  -2, 0, 0, $00, X_FLIP
	dbsprite  -2,  -1, 0, 0, $02, $0
	dbsprite  -1,  -1, 0, 0, $03, $0
	dbsprite   0,  -1, 0, 0, $03, X_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP
	dbsprite  -2,   0, 0, 0, $04, $0
	dbsprite  -1,   0, 0, 0, $05, $0
	dbsprite   0,   0, 0, 0, $05, X_FLIP
	dbsprite   1,   0, 0, 0, $04, X_FLIP
	dbsprite  -2,   1, 0, 0, $06, $0
	dbsprite  -1,   1, 0, 0, $07, $0
	dbsprite   0,   1, 0, 0, $07, X_FLIP
	dbsprite   1,   1, 0, 0, $06, X_FLIP

.OAMData_f3:
	dbsprite  -2, -2, 4, 4, $00, $0
	dbsprite  -1, -2, 4, 4, $03, $0
	dbsprite   0, -2, 4, 4, $06, $0
	dbsprite  -2, -1, 4, 4, $01, $0
	dbsprite  -1, -1, 4, 4, $04, $0
	dbsprite   0, -1, 4, 4, $07, $0
	dbsprite  -2,  0, 4, 4, $02, $0
	dbsprite  -1,  0, 4, 4, $05, $0
	dbsprite   0,  0, 4, 4, $08, $0
.OAMData_VoltSwitch1:
	dbsprite  -4,  -2, 0, 0, $00, $0
	dbsprite  -3,  -2, 0, 0, $01, $0
	dbsprite  -2,  -2, 0, 0, $02, $0
	dbsprite  -1,  -2, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $04, $0
	dbsprite   1,  -2, 0, 0, $05, $0
	dbsprite   2,  -2, 0, 0, $06, $0
	dbsprite   3,  -2, 0, 0, $00, X_FLIP
	dbsprite  -4,  -1, 0, 0, $00, Y_FLIP
	dbsprite  -3,  -1, 0, 0, $01, Y_FLIP
	dbsprite  -2,  -1, 0, 0, $02, Y_FLIP
	dbsprite  -1,  -1, 0, 0, $03, Y_FLIP
	dbsprite   0,  -1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   3,  -1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_VoltSwitch2:
	dbsprite  -4,  -2, 0, 0, $00, $0
	dbsprite  -3,  -2, 0, 0, $01, $0
	dbsprite  -2,  -2, 0, 0, $02, $0
	dbsprite  -1,  -2, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $03, X_FLIP
	dbsprite   1,  -2, 0, 0, $02, X_FLIP
	dbsprite   2,  -2, 0, 0, $07, $0
	dbsprite   3,  -2, 0, 0, $08, $0
	dbsprite  -4,  -1, 0, 0, $00, Y_FLIP
	dbsprite  -3,  -1, 0, 0, $01, Y_FLIP
	dbsprite  -2,  -1, 0, 0, $02, Y_FLIP
	dbsprite  -1,  -1, 0, 0, $03, Y_FLIP
	dbsprite   0,  -1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 0, $09, $0
	dbsprite   2,  -1, 0, 0, $0a, $0
	dbsprite   3,  -1, 0, 0, $0b, $0

.OAMData_VoltSwitch3:
	dbsprite  -4,  -2, 0, 0, $00, $0
	dbsprite  -3,  -2, 0, 0, $01, $0
	dbsprite  -2,  -2, 0, 0, $02, $0
	dbsprite  -1,  -2, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $03, X_FLIP
	dbsprite   1,  -2, 0, 0, $02, X_FLIP
	dbsprite   2,  -2, 0, 0, $01, X_FLIP
	dbsprite   3,  -2, 0, 0, $00, X_FLIP
	dbsprite  -4,  -1, 0, 0, $00, Y_FLIP
	dbsprite  -3,  -1, 0, 0, $01, Y_FLIP
	dbsprite  -2,  -1, 0, 0, $02, Y_FLIP
	dbsprite  -1,  -1, 0, 0, $03, Y_FLIP
	dbsprite   0,  -1, 0, 0, $0c, $0
	dbsprite   1,  -1, 0, 0, $0d, $0
	dbsprite   2,  -1, 0, 0, $0e, $0
	dbsprite   3,  -1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_VoltSwitch4:
	dbsprite  -4,  -2, 0, 0, $00, $0
	dbsprite  -3,  -2, 0, 0, $01, $0
	dbsprite  -2,  -2, 0, 0, $02, $0
	dbsprite  -1,  -2, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $03, X_FLIP
	dbsprite   1,  -2, 0, 0, $02, X_FLIP
	dbsprite   2,  -2, 0, 0, $01, X_FLIP
	dbsprite   3,  -2, 0, 0, $00, X_FLIP
	dbsprite  -4,  -1, 0, 0, $00, Y_FLIP
	dbsprite  -3,  -1, 0, 0, $0f, $0
	dbsprite  -2,  -1, 0, 0, $10, $0
	dbsprite  -1,  -1, 0, 0, $11, $0
	dbsprite   0,  -1, 0, 0, $12, $0
	dbsprite   1,  -1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   3,  -1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_VoltSwitch5:
	dbsprite  -4,  -2, 0, 0, $13, $0
	dbsprite  -3,  -2, 0, 0, $14, $0
	dbsprite  -2,  -2, 0, 0, $02, $0
	dbsprite  -1,  -2, 0, 0, $03, $0
	dbsprite   0,  -2, 0, 0, $03, X_FLIP
	dbsprite   1,  -2, 0, 0, $02, X_FLIP
	dbsprite   2,  -2, 0, 0, $01, X_FLIP
	dbsprite   3,  -2, 0, 0, $00, X_FLIP
	dbsprite  -4,  -1, 0, 0, $15, $0
	dbsprite  -3,  -1, 0, 0, $16, $0
	dbsprite  -2,  -1, 0, 0, $17, $0
	dbsprite  -1,  -1, 0, 0, $03, Y_FLIP
	dbsprite   0,  -1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   3,  -1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_VoltSwitch6:
	dbsprite  -4,  -2, 0, 0, $00, $0
	dbsprite  -3,  -2, 0, 0, $18, $0
	dbsprite  -2,  -2, 0, 0, $19, $0
	dbsprite  -1,  -2, 0, 0, $1a, $0
	dbsprite   0,  -2, 0, 0, $1b, $0
	dbsprite   1,  -2, 0, 0, $02, X_FLIP
	dbsprite   2,  -2, 0, 0, $01, X_FLIP
	dbsprite   3,  -2, 0, 0, $00, X_FLIP
	dbsprite  -4,  -1, 0, 0, $00, Y_FLIP
	dbsprite  -3,  -1, 0, 0, $01, Y_FLIP
	dbsprite  -2,  -1, 0, 0, $02, Y_FLIP
	dbsprite  -1,  -1, 0, 0, $03, Y_FLIP
	dbsprite   0,  -1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   3,  -1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_fb:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite  -2,  -1, 0, 0, $02, $0
	dbsprite   0,  -2, 0, 0, $01, X_FLIP
	dbsprite   1,  -2, 0, 0, $00, X_FLIP
	dbsprite   1,  -1, 0, 0, $02, X_FLIP
	dbsprite  -2,   0, 0, 0, $02, Y_FLIP
	dbsprite  -2,   1, 0, 0, $00, Y_FLIP
	dbsprite  -1,   1, 0, 0, $01, Y_FLIP
	dbsprite   1,   0, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   0,   1, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_Droplet:
; Polished Crystal's water droplet (gfx/battle_anims/misc2.png)
	dbsprite  -1,  -1, 4, 4, $00, $0
	dbsprite   0,   0, 2, 2, $00, $0

.OAMData_BugBuzz1:
; Polished Crystal's Bug Buzz (gfx/battle_anims/bugbuzz.png)
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $01, $0
	dbsprite  -1,   0, 0, 0, $03, $0

.OAMData_BugBuzz2:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $02, $0
	dbsprite  -2,  -1, 4, 4, $03, $0
	dbsprite  -2,   0, 4, 4, $06, $0

.OAMData_MidGlow1:
; Polished Crystal's shrinking glow (gfx/battle_anims/midglowclear.png)
	dbsprite  -2,  -3, 0, 7, $00, $0
	dbsprite  -1,  -3, 0, 7, $01, $0
	dbsprite  -3,  -2, 0, 7, $02, $0
	dbsprite  -2,  -2, 0, 7, $03, $0
	dbsprite  -1,  -2, 0, 7, $04, $0
	dbsprite   1,  -3, 0, 7, $00, X_FLIP
	dbsprite   0,  -3, 0, 7, $01, X_FLIP
	dbsprite   2,  -2, 0, 7, $02, X_FLIP
	dbsprite   1,  -2, 0, 7, $03, X_FLIP
	dbsprite   0,  -2, 0, 7, $04, X_FLIP
	dbsprite  -2,   0, 0, 7, $00, Y_FLIP
	dbsprite  -1,   0, 0, 7, $01, Y_FLIP
	dbsprite  -3,  -1, 0, 7, $02, Y_FLIP
	dbsprite  -2,  -1, 0, 7, $03, Y_FLIP
	dbsprite  -1,  -1, 0, 7, $04, Y_FLIP
	dbsprite   1,   0, 0, 7, $00, X_FLIP | Y_FLIP
	dbsprite   0,   0, 0, 7, $01, X_FLIP | Y_FLIP
	dbsprite   2,  -1, 0, 7, $02, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 7, $03, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 0, 7, $04, X_FLIP | Y_FLIP

.OAMData_MidGlow2:
	dbsprite  -2,  -3, 0, 7, $00, $0
	dbsprite  -1,  -3, 0, 7, $01, $0
	dbsprite  -2,  -2, 0, 7, $02, $0
	dbsprite  -1,  -2, 0, 7, $03, $0
	dbsprite   1,  -3, 0, 7, $00, X_FLIP
	dbsprite   0,  -3, 0, 7, $01, X_FLIP
	dbsprite   1,  -2, 0, 7, $02, X_FLIP
	dbsprite   0,  -2, 0, 7, $03, X_FLIP
	dbsprite  -2,   0, 0, 7, $00, Y_FLIP
	dbsprite  -1,   0, 0, 7, $01, Y_FLIP
	dbsprite  -2,  -1, 0, 7, $02, Y_FLIP
	dbsprite  -1,  -1, 0, 7, $03, Y_FLIP
	dbsprite   1,   0, 0, 7, $00, X_FLIP | Y_FLIP
	dbsprite   0,   0, 0, 7, $01, X_FLIP | Y_FLIP
	dbsprite   1,  -1, 0, 7, $02, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 0, 7, $03, X_FLIP | Y_FLIP

.OAMData_Mushroom1:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $00, X_FLIP
	dbsprite  -2,  -1, 4, 4, $02, $0
	dbsprite  -1,  -1, 4, 4, $03, $0
	dbsprite   0,  -1, 4, 4, $02, X_FLIP
	dbsprite  -2,   0, 4, 4, $04, $0
	dbsprite  -1,   0, 4, 4, $05, $0
	dbsprite   0,   0, 4, 4, $04, X_FLIP

.OAMData_WithdrawShell:
	dbsprite  -2,  -1, 0, 0, $00, $0
	dbsprite  -1,  -1, 0, 0, $01, $0
	dbsprite   0,  -1, 0, 0, $02, $0
	dbsprite   1,  -1, 0, 0, $03, $0
	dbsprite  -2,   0, 0, 0, $04, $0
	dbsprite  -1,   0, 0, 0, $05, $0
	dbsprite   0,   0, 0, 0, $06, $0
	dbsprite   1,   0, 0, 0, $07, $0

.OAMData_CCE6LightningExtra:
	dbsprite   0,  -7, 0, 0, $02, $0
	dbsprite   0,   6, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite  -7,   0, 0, 0, $01, $0
	dbsprite   6,   0, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   0,  -8, 0, 0, $02, $0
	dbsprite   0,   7, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite  -8,   0, 0, 0, $01, $0
	dbsprite   7,   0, 0, 0, $01, X_FLIP | Y_FLIP

.OAMData_CCE8LightningExtra:
	dbsprite  -6,  -6, 5, 5, $00, X_FLIP
	dbsprite   4,  -6, 6, 5, $00, $0
	dbsprite  -6,   4, 5, 6, $00, X_FLIP | Y_FLIP
	dbsprite   4,   4, 6, 6, $00, Y_FLIP
	dbsprite  -7,  -7, 5, 5, $00, X_FLIP
	dbsprite   5,  -7, 6, 5, $00, $0
	dbsprite  -7,   5, 5, 6, $00, X_FLIP | Y_FLIP
	dbsprite   5,   5, 6, 6, $00, Y_FLIP

.OAMData_CC48CutExtra:
	dbsprite  -1,  -3, 4, 0, $00, $0
	dbsprite  -1,  -2, 2, 0, $00, $0
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite  -1,   0, 0, 0, $00, $0
	dbsprite  -1,   1, 2, 0, $00, $0
	dbsprite  -1,   2, 4, 0, $00, $0

.OAMData_CC99MiscExtra:
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $05, $0
	dbsprite  -1,   0, 0, 0, $01, $0
	dbsprite   0,   0, 0, 0, $05, $0

.OAMData_CC9aMiscExtra:
	dbsprite  -1,  -1, 0, 0, $02, $0
	dbsprite   0,  -1, 0, 0, $03, $0
	dbsprite  -1,   0, 0, 0, $04, $0
	dbsprite   0,   0, 0, 0, $05, $0

.OAMData_CCCePoisonExtra:
	dbsprite  -2,  -2, 4, 4, $00, $0
	dbsprite  -1,  -2, 4, 4, $01, $0
	dbsprite   0,  -2, 4, 4, $02, $0
	dbsprite  -2,  -1, 4, 4, $03, $0
	dbsprite  -1,  -1, 4, 4, $04, $0
	dbsprite   0,  -1, 4, 4, $05, $0
	dbsprite  -2,   0, 4, 4, $06, $0
	dbsprite  -1,   0, 4, 4, $07, $0
	dbsprite   0,   0, 4, 4, $08, $0

.OAMData_CC20HornExtra:
	dbsprite  -1,  -1, 4, 4, $01, $0

.OAMData_CC1dPoisonExtra:
	dbsprite  -1,  -1, 0, 0, $09, $0
	dbsprite   0,  -1, 0, 0, $09, X_FLIP
	dbsprite  -1,   0, 0, 0, $09, Y_FLIP
	dbsprite   0,   0, 0, 0, $09, X_FLIP | Y_FLIP

.OAMData_CCDcPoisonExtra:
	dbsprite  -1,  -1, 4, 4, $0a, $0

.OAMData_CC0eFireExtra:
	dbsprite  -1,  -1, 0, 0, $02, $0
	dbsprite   0,  -1, 0, 0, $02, X_FLIP
	dbsprite  -1,   0, 0, 0, $03, $0
	dbsprite   0,   0, 0, 0, $03, X_FLIP

.OAMData_CC10FireExtra:
	dbsprite  -1,  -1, 4, 4, $05, $0

.OAMData_CC0fFireExtra:
	dbsprite  -1,  -1, 4, 4, $04, $0

.OAMData_CCB0MiscExtra:
	dbsprite  -1,  -1, 0, 0, $06, $0
	dbsprite   0,  -1, 0, 0, $06, X_FLIP
	dbsprite  -1,   0, 0, 0, $06, Y_FLIP
	dbsprite   0,   0, 0, 0, $06, X_FLIP | Y_FLIP

.OAMData_CCEfChargeExtra:
	dbsprite  -1,  -1, 0, 0, $01, $0
	dbsprite   0,  -1, 0, 0, $01, X_FLIP
	dbsprite  -1,   0, 0, 0, $01, Y_FLIP
	dbsprite   0,   0, 0, 0, $01, X_FLIP | Y_FLIP

.OAMData_CCF0:
	dbsprite  -1,  -3, 4, 0, $00, $0
	dbsprite  -1,  -2, 4, 0, $01, $0
	dbsprite  -1,  -1, 4, 0, $02, $0
	dbsprite  -1,   0, 4, 0, $02, Y_FLIP
	dbsprite  -1,   1, 4, 0, $01, Y_FLIP
	dbsprite  -1,   2, 4, 0, $00, Y_FLIP

.OAMData_CCF1:
	dbsprite  -3,   0, 5, 0, $00, $0
	dbsprite  -2,   0, 5, 0, $01, $0
	dbsprite  -1,   0, 5, 0, $02, $0
	dbsprite  -3,   1, 5, 0, $03, $0
	dbsprite  -2,   1, 5, 0, $04, $0
	dbsprite  -3,   2, 5, 0, $05, $0
	dbsprite   1,  -1, 2, 0, $00, X_FLIP | Y_FLIP
	dbsprite   0,  -1, 2, 0, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1, 2, 0, $02, X_FLIP | Y_FLIP
	dbsprite   1,  -2, 2, 0, $03, X_FLIP | Y_FLIP
	dbsprite   0,  -2, 2, 0, $04, X_FLIP | Y_FLIP
	dbsprite   1,  -3, 2, 0, $05, X_FLIP | Y_FLIP

.OAMData_CC82LightningExtra:
	dbsprite  -1,  -1, 4, 4, $02, $0

.OAMData_Mirror2x2:
; one tile mirrored into each quarter of a 16x16 square
	dbsprite  -1,  -1, 0, 0, $00, $0
	dbsprite   0,  -1, 0, 0, $00, X_FLIP
	dbsprite  -1,   0, 0, 0, $00, Y_FLIP
	dbsprite   0,   0, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_Mirror6x6:
; a 3x3-tile quarter mirrored into each quarter of a 48x48 square
	dbsprite  -3,  -3, 0, 0, $00, $0
	dbsprite  -2,  -3, 0, 0, $01, $0
	dbsprite  -1,  -3, 0, 0, $02, $0
	dbsprite   0,  -3, 0, 0, $02, X_FLIP
	dbsprite   1,  -3, 0, 0, $01, X_FLIP
	dbsprite   2,  -3, 0, 0, $00, X_FLIP
	dbsprite  -3,  -2, 0, 0, $03, $0
	dbsprite  -2,  -2, 0, 0, $04, $0
	dbsprite  -1,  -2, 0, 0, $05, $0
	dbsprite   0,  -2, 0, 0, $05, X_FLIP
	dbsprite   1,  -2, 0, 0, $04, X_FLIP
	dbsprite   2,  -2, 0, 0, $03, X_FLIP
	dbsprite  -3,  -1, 0, 0, $06, $0
	dbsprite  -2,  -1, 0, 0, $07, $0
	dbsprite  -1,  -1, 0, 0, $08, $0
	dbsprite   0,  -1, 0, 0, $08, X_FLIP
	dbsprite   1,  -1, 0, 0, $07, X_FLIP
	dbsprite   2,  -1, 0, 0, $06, X_FLIP
	dbsprite  -3,   0, 0, 0, $06, Y_FLIP
	dbsprite  -2,   0, 0, 0, $07, Y_FLIP
	dbsprite  -1,   0, 0, 0, $08, Y_FLIP
	dbsprite   0,   0, 0, 0, $08, X_FLIP | Y_FLIP
	dbsprite   1,   0, 0, 0, $07, X_FLIP | Y_FLIP
	dbsprite   2,   0, 0, 0, $06, X_FLIP | Y_FLIP
	dbsprite  -3,   1, 0, 0, $03, Y_FLIP
	dbsprite  -2,   1, 0, 0, $04, Y_FLIP
	dbsprite  -1,   1, 0, 0, $05, Y_FLIP
	dbsprite   0,   1, 0, 0, $05, X_FLIP | Y_FLIP
	dbsprite   1,   1, 0, 0, $04, X_FLIP | Y_FLIP
	dbsprite   2,   1, 0, 0, $03, X_FLIP | Y_FLIP
	dbsprite  -3,   2, 0, 0, $00, Y_FLIP
	dbsprite  -2,   2, 0, 0, $01, Y_FLIP
	dbsprite  -1,   2, 0, 0, $02, Y_FLIP
	dbsprite   0,   2, 0, 0, $02, X_FLIP | Y_FLIP
	dbsprite   1,   2, 0, 0, $01, X_FLIP | Y_FLIP
	dbsprite   2,   2, 0, 0, $00, X_FLIP | Y_FLIP

.OAMData_GyroBall1:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite   0,  -2, 0, 0, $02, $0
	dbsprite   1,  -2, 0, 0, $03, $0
	dbsprite  -2,  -1, 0, 0, $04, $0
	dbsprite  -1,  -1, 0, 0, $05, $0
	dbsprite   0,  -1, 0, 0, $06, $0
	dbsprite   1,  -1, 0, 0, $07, $0
	dbsprite  -1,   0, 0, 0, $08, $0
	dbsprite   0,   0, 0, 0, $09, $0
	dbsprite   1,   0, 0, 0, $0a, $0
	dbsprite  -1,   1, 0, 0, $0b, $0
	dbsprite   0,   1, 0, 0, $0c, $0
	dbsprite   1,   1, 0, 0, $0d, $0

.OAMData_GyroBall2:
	dbsprite   0,  -2, 0, 0, $00, $0
	dbsprite  -2,  -1, 0, 0, $01, $0
	dbsprite  -1,  -1, 0, 0, $02, $0
	dbsprite   0,  -1, 0, 0, $03, $0
	dbsprite   1,  -1, 0, 0, $04, $0
	dbsprite  -2,   0, 0, 0, $05, $0
	dbsprite  -1,   0, 0, 0, $06, $0
	dbsprite   0,   0, 0, 0, $07, $0
	dbsprite   1,   0, 0, 0, $08, $0
	dbsprite  -2,   1, 0, 0, $09, $0
	dbsprite  -1,   1, 0, 0, $0a, $0
	dbsprite   0,   1, 0, 0, $0b, $0
	dbsprite   1,   1, 0, 0, $0c, $0

.OAMData_GyroBall3:
	dbsprite  -1,  -2, 0, 0, $00, $0
	dbsprite   0,  -2, 0, 0, $01, $0
	dbsprite   1,  -2, 0, 0, $02, $0
	dbsprite  -1,  -1, 0, 0, $03, $0
	dbsprite   0,  -1, 0, 0, $04, $0
	dbsprite   1,  -1, 0, 0, $05, $0
	dbsprite  -2,   0, 0, 0, $06, $0
	dbsprite  -1,   0, 0, 0, $07, $0
	dbsprite   0,   0, 0, 0, $08, $0
	dbsprite   1,   0, 0, 0, $09, $0
	dbsprite  -2,   1, 0, 0, $0a, $0
	dbsprite  -1,   1, 0, 0, $0b, $0
	dbsprite   0,   1, 0, 0, $0c, $0
	dbsprite   1,   1, 0, 0, $0d, $0

.OAMData_GyroBall4:
	dbsprite  -2,  -2, 0, 0, $00, $0
	dbsprite  -1,  -2, 0, 0, $01, $0
	dbsprite  -2,  -1, 0, 0, $02, $0
	dbsprite  -1,  -1, 0, 0, $03, $0
	dbsprite   0,  -1, 0, 0, $04, $0
	dbsprite   1,  -1, 0, 0, $05, $0
	dbsprite  -2,   0, 0, 0, $06, $0
	dbsprite  -1,   0, 0, 0, $07, $0
	dbsprite   0,   0, 0, 0, $08, $0
	dbsprite   1,   0, 0, 0, $09, $0
	dbsprite  -2,   1, 0, 0, $0a, $0
	dbsprite  -1,   1, 0, 0, $0b, $0
	dbsprite   0,   1, 0, 0, $0c, $0
	dbsprite   1,   1, 0, 0, $0d, $0

.OAMData_BigWhip1:
	dbsprite   1,  -1, 0, 0, $00, $0
	dbsprite   0,   0, 0, 0, $01, $0
	dbsprite   1,   0, 0, 0, $02, $0
	dbsprite  -1,   1, 0, 0, $03, $0
	dbsprite   0,   1, 0, 0, $04, $0
	dbsprite   1,   1, 0, 0, $05, $0

.OAMData_BigWhip2:
	dbsprite   0,  -2, 0, 0, $00, $0
	dbsprite   1,  -2, 0, 0, $01, $0
	dbsprite   1,  -1, 0, 0, $02, $0
	dbsprite   1,   0, 0, 0, $03, $0
	dbsprite   0,   1, 0, 0, $04, $0
	dbsprite   1,   1, 0, 0, $05, $0

.OAMData_BigWhip3:
	dbsprite  -2,   0, 0, 0, $00, $0
	dbsprite   1,   0, 0, 0, $01, $0
	dbsprite  -2,   1, 0, 0, $02, $0
	dbsprite  -1,   1, 0, 0, $03, $0
	dbsprite   0,   1, 0, 0, $04, $0
	dbsprite   1,   1, 0, 0, $05, $0

.OAMData_HoneClaws1:
	dbsprite   0,   0,  1,  1, $00, $0
	dbsprite  -1,   0,  1,  1, $01, $0
	dbsprite   0,   0,  1,  1, $01, X_FLIP
	dbsprite  -1,   0,  1,  1, $01, Y_FLIP
	dbsprite  -1,   0,  1,  1, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1,  4,  4, $00, $0
	dbsprite  -2,  -1,  4,  4, $01, $0
	dbsprite  -1,  -1,  4,  4, $01, X_FLIP
	dbsprite  -2,   0,  4,  4, $01, Y_FLIP
	dbsprite  -1,   0,  4,  4, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1, -1, -1, $00, $0
	dbsprite  -2,  -1, -1, -1, $01, $0
	dbsprite  -1,  -1, -1, -1, $01, X_FLIP
	dbsprite  -2,   0, -1, -1, $01, Y_FLIP
	dbsprite  -1,   0, -1, -1, $01, X_FLIP | Y_FLIP

.OAMData_HoneClaws2:
	dbsprite   0,   0,  1,  1, $00, $0
	dbsprite  -1,   0,  3,  7, $00, $0
	dbsprite  -2,   0,  3,  7, $01, $0
	dbsprite  -1,   0,  3,  7, $01, X_FLIP
	dbsprite  -2,   1,  3,  7, $01, Y_FLIP
	dbsprite  -1,   1,  3,  7, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1,  4,  4, $00, $0
	dbsprite  -2,   0,  6,  2, $00, $0
	dbsprite  -3,   0,  6,  2, $01, $0
	dbsprite  -2,   0,  6,  2, $01, X_FLIP
	dbsprite  -3,   1,  6,  2, $01, Y_FLIP
	dbsprite  -2,   1,  6,  2, $01, X_FLIP | Y_FLIP
	dbsprite  -1,  -1, -1, -1, $00, $0
	dbsprite  -2,   0,  1, -3, $00, $0
	dbsprite  -3,   0,  1, -3, $01, $0
	dbsprite  -2,   0,  1, -3, $01, X_FLIP
	dbsprite  -3,   1,  1, -3, $01, Y_FLIP
	dbsprite  -2,   1,  1, -3, $01, X_FLIP | Y_FLIP

.OAMData_HoneClaws3:
	dbsprite   0,   0,  1,  1, $00, $0
	dbsprite  -1,   0,  3,  7, $00, $0
	dbsprite  -2,   1,  5,  5, $00, $0
	dbsprite  -1,  -1,  4,  4, $00, $0
	dbsprite  -2,   0,  6,  2, $00, $0
	dbsprite  -2,   1,  0,  0, $00, $0
	dbsprite  -1,  -1, -1, -1, $00, $0
	dbsprite  -2,   0,  1, -3, $00, $0
	dbsprite  -2,   1, -5, -5, $00, $0
	dbsprite  -3,   1,  5,  5, $01, $0
	dbsprite  -2,   1,  5,  5, $01, X_FLIP
	dbsprite  -3,   2,  5,  5, $01, Y_FLIP
	dbsprite  -2,   2,  5,  5, $01, X_FLIP | Y_FLIP
	dbsprite  -3,   1,  0,  0, $01, $0
	dbsprite  -2,   1,  0,  0, $01, X_FLIP
	dbsprite  -3,   2,  0,  0, $01, Y_FLIP
	dbsprite  -2,   2,  0,  0, $01, X_FLIP | Y_FLIP
	dbsprite  -3,   1, -5, -5, $01, $0
	dbsprite  -2,   1, -5, -5, $01, X_FLIP
	dbsprite  -3,   2, -5, -5, $01, Y_FLIP
	dbsprite  -2,   2, -5, -5, $01, X_FLIP | Y_FLIP

.OAMData_BigGlow:
	dbsprite  -2,  -4,  0,  7, $01, $0
	dbsprite  -1,  -4,  0,  7, $02, $0
	dbsprite  -3,  -3,  0,  7, $03, $0
	dbsprite  -2,  -3,  0,  7, $04, $0
	dbsprite  -1,  -3,  0,  7, $05, $0
	dbsprite  -3,  -2,  0,  7, $06, $0
	dbsprite  -2,  -2,  0,  7, $07, $0
	dbsprite   1,  -4,  0,  7, $01, X_FLIP
	dbsprite   0,  -4,  0,  7, $02, X_FLIP
	dbsprite   2,  -3,  0,  7, $03, X_FLIP
	dbsprite   1,  -3,  0,  7, $04, X_FLIP
	dbsprite   0,  -3,  0,  7, $05, X_FLIP
	dbsprite   2,  -2,  0,  7, $06, X_FLIP
	dbsprite   1,  -2,  0,  7, $07, X_FLIP
	dbsprite  -2,   1,  0,  7, $01, Y_FLIP
	dbsprite  -1,   1,  0,  7, $02, Y_FLIP
	dbsprite  -3,   0,  0,  7, $03, Y_FLIP
	dbsprite  -2,   0,  0,  7, $04, Y_FLIP
	dbsprite  -1,   0,  0,  7, $05, Y_FLIP
	dbsprite  -3,  -1,  0,  7, $06, Y_FLIP
	dbsprite  -2,  -1,  0,  7, $07, Y_FLIP
	dbsprite   1,   1,  0,  7, $01, X_FLIP | Y_FLIP
	dbsprite   0,   1,  0,  7, $02, X_FLIP | Y_FLIP
	dbsprite   2,   0,  0,  7, $03, X_FLIP | Y_FLIP
	dbsprite   1,   0,  0,  7, $04, X_FLIP | Y_FLIP
	dbsprite   0,   0,  0,  7, $05, X_FLIP | Y_FLIP
	dbsprite   2,  -1,  0,  7, $06, X_FLIP | Y_FLIP
	dbsprite   1,  -1,  0,  7, $07, X_FLIP | Y_FLIP
	dbsprite   0,  -1,  0,  7, $08, X_FLIP | Y_FLIP

BattleAnimOAMData2:
; entries correspond to BATTLE_ANIM_OAMSET2_* constants (data: BattleAnimOAMData's)
	table_width 4, BattleAnimOAMData2
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CCE6LightningExtra ; BATTLE_ANIM_OAMSET2_CC_E5_LIGHTNING_EXTRA
	battleanimoam $00,  8, BattleAnimOAMData.OAMData_CCE6LightningExtra ; BATTLE_ANIM_OAMSET2_CC_E6_LIGHTNING_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CCE8LightningExtra ; BATTLE_ANIM_OAMSET2_CC_E7_LIGHTNING_EXTRA
	battleanimoam $00,  8, BattleAnimOAMData.OAMData_CCE8LightningExtra ; BATTLE_ANIM_OAMSET2_CC_E8_LIGHTNING_EXTRA
	battleanimoam $00,  6, BattleAnimOAMData.OAMData_CC48CutExtra ; BATTLE_ANIM_OAMSET2_CC_48_CUT_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CC99MiscExtra ; BATTLE_ANIM_OAMSET2_CC_99_MISC_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CC9aMiscExtra ; BATTLE_ANIM_OAMSET2_CC_9A_MISC_EXTRA
	battleanimoam $00,  9, BattleAnimOAMData.OAMData_CCCePoisonExtra ; BATTLE_ANIM_OAMSET2_CC_CE_POISON_EXTRA
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_0f ; BATTLE_ANIM_OAMSET2_14
	battleanimoam $06,  1, BattleAnimOAMData.OAMData_0f ; BATTLE_ANIM_OAMSET2_1E
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_CC20HornExtra ; BATTLE_ANIM_OAMSET2_CC_20_HORN_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_03 ; BATTLE_ANIM_OAMSET2_1B
	battleanimoam $04,  4, BattleAnimOAMData.OAMData_03 ; BATTLE_ANIM_OAMSET2_21
	battleanimoam $08, 16, BattleAnimOAMData.OAMData_1c ; BATTLE_ANIM_OAMSET2_CC_E9
	battleanimoam $18, 16, BattleAnimOAMData.OAMData_1c ; BATTLE_ANIM_OAMSET2_CC_EA
	battleanimoam $28, 16, BattleAnimOAMData.OAMData_1c ; BATTLE_ANIM_OAMSET2_CC_EB
	battleanimoam $09,  9, BattleAnimOAMData.OAMData_CCCePoisonExtra ; BATTLE_ANIM_OAMSET2_CC_CE
	battleanimoam $00,  6, BattleAnimOAMData.OAMData_93 ; BATTLE_ANIM_OAMSET2_93
	battleanimoam $06,  6, BattleAnimOAMData.OAMData_93 ; BATTLE_ANIM_OAMSET2_CC_FC
	battleanimoam $0c,  6, BattleAnimOAMData.OAMData_93 ; BATTLE_ANIM_OAMSET2_CC_FD
	battleanimoam $00,  9, BattleAnimOAMData.OAMData_f3 ; BATTLE_ANIM_OAMSET2_CC_DA_ICE_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CC1dPoisonExtra ; BATTLE_ANIM_OAMSET2_CC_1D_POISON_EXTRA
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_CCDcPoisonExtra ; BATTLE_ANIM_OAMSET2_CC_DC_POISON_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_04 ; BATTLE_ANIM_OAMSET2_0A
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CC0eFireExtra ; BATTLE_ANIM_OAMSET2_CC_0E_FIRE_EXTRA
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_CC10FireExtra ; BATTLE_ANIM_OAMSET2_CC_10_FIRE_EXTRA
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_CC0fFireExtra ; BATTLE_ANIM_OAMSET2_CC_0F_FIRE_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CCB0MiscExtra ; BATTLE_ANIM_OAMSET2_CC_B0_MISC_EXTRA
	battleanimoam $12,  9, BattleAnimOAMData.OAMData_CCCePoisonExtra ; BATTLE_ANIM_OAMSET2_CC_FB
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_02 ; BATTLE_ANIM_OAMSET2_18
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_CCEfChargeExtra ; BATTLE_ANIM_OAMSET2_CC_EF_CHARGE_EXTRA
	battleanimoam $00,  6, BattleAnimOAMData.OAMData_CCF0 ; BATTLE_ANIM_OAMSET2_CC_F0
	battleanimoam $03, 12, BattleAnimOAMData.OAMData_CCF1 ; BATTLE_ANIM_OAMSET2_CC_F1
	battleanimoam $09,  6, BattleAnimOAMData.OAMData_bc ; BATTLE_ANIM_OAMSET2_CC_F2
	battleanimoam $00,  1, BattleAnimOAMData.OAMData_CC82LightningExtra ; BATTLE_ANIM_OAMSET2_CC_82_LIGHTNING_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_30 ; BATTLE_ANIM_OAMSET2_CC_96_STATUS_EXTRA
	battleanimoam $00,  4, BattleAnimOAMData.OAMData_03 ; BATTLE_ANIM_OAMSET2_SUPERPOWER_FLAME_1
	battleanimoam $04,  4, BattleAnimOAMData.OAMData_03 ; BATTLE_ANIM_OAMSET2_SUPERPOWER_FLAME_2
	battleanimoam $08,  1, BattleAnimOAMData.OAMData_0f ; BATTLE_ANIM_OAMSET2_SUPERPOWER_EMBER
	battleanimoam $09,  4, BattleAnimOAMData.OAMData_Mirror2x2 ; BATTLE_ANIM_OAMSET2_SUPERPOWER_STAR_SMALL
	battleanimoam $0a, 36, BattleAnimOAMData.OAMData_Mirror6x6 ; BATTLE_ANIM_OAMSET2_SUPERPOWER_STAR_BIG
	battleanimoam $00, 14, BattleAnimOAMData.OAMData_GyroBall1 ; BATTLE_ANIM_OAMSET2_GYRO_BALL_1
	battleanimoam $0e, 13, BattleAnimOAMData.OAMData_GyroBall2 ; BATTLE_ANIM_OAMSET2_GYRO_BALL_2
	battleanimoam $1b, 14, BattleAnimOAMData.OAMData_GyroBall3 ; BATTLE_ANIM_OAMSET2_GYRO_BALL_3
	battleanimoam $29, 14, BattleAnimOAMData.OAMData_GyroBall4 ; BATTLE_ANIM_OAMSET2_GYRO_BALL_4
	battleanimoam $0c,  6, BattleAnimOAMData.OAMData_BigWhip1 ; BATTLE_ANIM_OAMSET2_BIG_WHIP_1
	battleanimoam $00,  6, BattleAnimOAMData.OAMData_BigWhip2 ; BATTLE_ANIM_OAMSET2_BIG_WHIP_2
	battleanimoam $06,  6, BattleAnimOAMData.OAMData_BigWhip3 ; BATTLE_ANIM_OAMSET2_BIG_WHIP_3
	battleanimoam $00, 15, BattleAnimOAMData.OAMData_HoneClaws1 ; BATTLE_ANIM_OAMSET2_HONE_CLAWS_1
	battleanimoam $00, 18, BattleAnimOAMData.OAMData_HoneClaws2 ; BATTLE_ANIM_OAMSET2_HONE_CLAWS_2
	battleanimoam $00, 21, BattleAnimOAMData.OAMData_HoneClaws3 ; BATTLE_ANIM_OAMSET2_HONE_CLAWS_3
	battleanimoam $00,  9, BattleAnimOAMData.OAMData_HoneClaws3 ; BATTLE_ANIM_OAMSET2_HONE_CLAWS_4
	battleanimoam $09, 16, BattleAnimOAMData.OAMData_00 ; BATTLE_ANIM_OAMSET2_BIG_GLOW_1
	battleanimoam $00, 29, BattleAnimOAMData.OAMData_BigGlow ; BATTLE_ANIM_OAMSET2_BIG_GLOW_2
	assert_table_length NUM_BATTLE_ANIM_OAMSETS2
