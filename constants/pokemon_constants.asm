; pokemon ids
; indexes for:
; - PokemonNames (see data/pokemon/names.asm)
; - BaseData (see data/pokemon/base_stats.asm)
; - EvosAttacksPointers (see data/pokemon/evos_attacks_pointers.asm)
; - EggMovePointers (see data/pokemon/egg_move_pointers.asm)
; - PokemonCries (see data/pokemon/cries.asm)
; - IconPointers (see data/pokemon/icon_pointers.asm)
; - Icons (see gfx/icons.asm)
; - PokemonPicPointers (see data/pokemon/pic_pointers.asm)
; - Pics (gfx/pics.asm)
; - PokemonPalettes (see data/pokemon/palettes.asm)
; - PokedexDataPointerTable (see data/pokemon/dex_entry_pointers.asm)
; - AlphabeticalPokedexOrder (see data/pokemon/dex_order_alpha.asm)
; - NewPokedexOrder (see data/pokemon/dex_order_new.asm)
; - Footprints (see gfx/footprints.asm)
; - AnimationPointers (see gfx/pokemon/anim_pointers.asm)
; - Animations (see gfx/pokemon/anims.asm)
; - AnimationIdlePointers (see gfx/pokemon/idle_pointers.asm)
; - Idles (see gfx/pokemon/idles.asm)
; - BitmasksPointers (see gfx/pokemon/bitmask_pointers.asm)
; - Bitmasks (see gfx/pokemon/bitmasks.asm)
; - FramesPointers (see gfx/pokemon/frame_pointers.asm)
; - Kanto Frames (see gfx/pokemon/kanto_frames.asm)
; - Johto Frames (see gfx/pokemon/johto_frames.asm)
; - Frames 3 (see gfx/pokemon/frames_3.asm)
; - MonMenuIconPals (see data/pokemon/menu_icon_pals.asm)

	; first 115 pokemon
	const_def 1
	const CYNDAQUIL    ; 1
	const QUILAVA      ; 2
	const TYPHLOSION   ; 3
	const TYPHLOSION_H ; 4
	const TOTODILE     ; 5
	const CROCONAW     ; 6
	const FERALIGATR   ; 7
	const CHIKORITA    ; 8
	const BAYLEEF      ; 9
	const MEGANIUM     ; a
	const TOGEPI       ; b
	const TOGETIC      ; c
	const TOGEKISS     ; d
	const PICHU        ; e
	const PIKACHU      ; f
	const RAICHU       ; 10
	const EEVEE        ; 11
	const ESPEON       ; 12
	const FLAREON      ; 13
	const GLACEON      ; 14
	const JOLTEON      ; 15
	const LEAFEON      ; 16
	const SYLVEON      ; 17
	const UMBREON      ; 18
	const VAPOREON     ; 19
	const RALTS        ; 1a
	const KIRLIA       ; 1b
	const GARDEVOIR    ; 1c
	const GALLADE      ; 1d
	const WURMPLE      ; 1e
	const SILCOON      ; 1f
	const BEAUTIFLY    ; 20
	const CASCOON      ; 21
	const DUSTOX       ; 22
	const BUNEARY      ; 23
	const LOPUNNY      ; 24
	const JOLTIK       ; 25
	const GALVANTULA   ; 26
	const PIDGEY       ; 27
	const PIDGEOTTO    ; 28
	const PIDGEOT      ; 29
	const SPINARAK     ; 2a
	const ARIADOS      ; 2b
	const HOOTHOOT     ; 2c
	const NOCTOWL      ; 2d
	const ZUBAT        ; 2e
	const GOLBAT       ; 2f
	const CROBAT       ; 30
	const PHANPY       ; 31
	const DONPHAN      ; 32
	const BALTOY       ; 33
	const CLAYDOL      ; 34
	const BRONZOR      ; 35
	const BRONZONG     ; 36
	const BELLSPROUT   ; 37
	const WEEPINBELL   ; 38
	const VICTREEBEL   ; 39
	const MAREEP       ; 3a
	const FLAAFFY      ; 3b
	const AMPHAROS     ; 3c
	const MARILL       ; 3d
	const AZUMARILL    ; 3e
	const POLIWAG      ; 3f
	const POLIWHIRL    ; 40
	const POLIWRATH    ; 41
	const POLITOED     ; 42
	const DRILBUR      ; 43
	const EXCADRILL    ; 44
	const ORTHWORM     ; 45
	const TEDDIURSA    ; 46
	const URSARING     ; 47
	const URSALUNA     ; 48
	const URSALUNA_B   ; 49
	const MAWILE       ; 4a
	const RHYHORN      ; 4b
	const RHYDON       ; 4c
	const RHYPERIOR    ; 4d
	const DUOSION      ; 4e
	const REUNICLUS    ; 4f
	const GASTLY       ; 50
	const HAUNTER      ; 51
	const GENGAR       ; 52
	const SMEARGLE     ; 53
	const COTTONEE     ; 54
	const WHIMSICOTT   ; 55
	const SWABLU       ; 56
	const ALTARIA      ; 57
	const YANMA        ; 58
	const YANMEGA      ; 59
	const SKORUPI      ; 5a
	const DRAPION      ; 5b
	const WOOPER       ; 5c
	const QUAGSIRE     ; 5d
	const HOUNDOUR     ; 5e
	const HOUNDOOM     ; 5f
	const MAGIKARP     ; 60
	const GYARADOS     ; 61
	const FEEBAS       ; 62
	const MILOTIC      ; 63
	const GLIGAR       ; 64
	const GLISCOR      ; 65
	const MACHOP       ; 66
	const MACHOKE      ; 67
	const MACHAMP      ; 68
	const GIBLE        ; 69
	const GABITE       ; 6a
	const GARCHOMP     ; 6b
	const ONIX         ; 6c
	const STEELIX      ; 6d
	const SPEAROW      ; 6e
	const FEAROW       ; 6f
	const DODUO        ; 70
	const DODRIO       ; 71
	const PONYTA       ; 72
	const RAPIDASH     ; 73

	; second 126 pokemon
DEF JOHTO_POKEMON EQU const_value
	const PONYTA_G     ; 74
	const RAPIDASH_G   ; 75
	const SLOWPOKE     ; 76
	const SLOWBRO      ; 77
	const SLOWKING     ; 78
	const SLOWPOKE_G   ; 79
	const SLOWBRO_G    ; 7a
	const SLOWKING_G   ; 7b
	const SHROOMISH    ; 7c
	const BRELOOM      ; 7d
	const TANGELA      ; 7e
	const TANGROWTH    ; 7f
	const FOONGUS      ; 80
	const AMOONGUSS    ; 81
	const VENIPEDE     ; 82
	const WHIRLIPEDE   ; 83
	const SCOLIPEDE    ; 84
	const LARVESTA     ; 85
	const VOLCARONA    ; 86
	const SCYTHER      ; 87
	const SCIZOR       ; 88
	const KLEAVOR      ; 89
	const KARRABLAST   ; 8a
	const ESCAVALIER   ; 8b
	const ACCELGOR     ; 8c
	const MANKEY       ; 8d
	const PRIMEAPE     ; 8e
	const ANNIHILAPE   ; 8f
	const FERROSEED    ; 90
	const FERROTHORN   ; 91
	const HERACROSS    ; 92
	const BUDEW        ; 93
	const ROSELIA      ; 94
	const ROSERADE     ; 95
	const ABRA         ; 96
	const KADABRA      ; 97
	const ALAKAZAM     ; 98
	const MEOWTH       ; 99
	const PERSIAN      ; 9a
	const SNUBBULL     ; 9b
	const GRANBULL     ; 9c
	const DROWZEE      ; 9d
	const HYPNO        ; 9e
	const MR__MIME     ; 9f
	const VULPIX       ; a0
	const NINETALES    ; a1
	const VULPIX_A     ; a2
	const NINETALES_A  ; a3
	const BULBASAUR    ; a4
	const IVYSAUR      ; a5
	const VENUSAUR     ; a6
	const SUDOWOODO    ; a7
	const KOFFING      ; a8
	const WEEZING      ; a9
	const GRIMER       ; aa
	const MUK          ; ab
	const MAGBY        ; ac
	const MAGMAR       ; ad
	const MAGMORTAR    ; ae
	const SABLEYE      ; af
	const CHARMANDER   ; b0
	const CHARMELEON   ; b1
	const CHARIZARD    ; b2
	const MILTANK      ; b3
	const TAUROS       ; b4
	const TORCHIC      ; b5
	const COMBUSKEN    ; b6
	const BLAZIKEN     ; b7
	const LAPRAS       ; b8
	const SHELLDER     ; b9
	const CLOYSTER     ; ba
	const STARYU       ; bb
	const STARMIE      ; bc
	const VIKAVOLT     ; bd
	const ELEKID       ; be
	const ELECTABUZZ   ; bf
	const ELECTIVIRE   ; c0
	const DUSKULL      ; c1
	const DUSCLOPS     ; c2
	const DUSKNOIR     ; c3
	const MAGNEMITE    ; c4
	const MAGNETON     ; c5
	const MAGNEZONE    ; c6
	const EELEKTROSS   ; c7
	const SHUCKLE      ; c8
	const CORSOLA      ; c9
	const CHINCHOU     ; ca
	const LANTURN      ; cb
	const TENTACOOL    ; cc
	const TENTACRUEL   ; cd
	const HORSEA       ; ce
	const SEADRA       ; cf
	const KINGDRA      ; d0
	const DHELMISE     ; d1
	const DRAGALGE     ; d2
	const CLEFFA       ; d3
	const CLEFAIRY     ; d4
	const CLEFABLE     ; d5
	const SOLROCK      ; d6
	const LUNATONE     ; d7
	const SQUIRTLE     ; d8
	const WARTORTLE    ; d9
	const BLASTOISE    ; da
	const MURKROW      ; db
	const HONCHKROW    ; dc
	const NATU         ; dd
	const XATU         ; de
	const MUDKIP       ; df
	const MARSHTOMP    ; e0
	const SWAMPERT     ; e1
	const JUMPLUFF     ; e2
	const SNOVER       ; e3
	const ABOMASNOW    ; e4
	const TREECKO      ; e5
	const GROVYLE      ; e6
	const SCEPTILE     ; e7
	const DELIBIRD     ; e8
	const SMOOCHUM     ; e9
	const JYNX         ; ea
	const SNORUNT      ; eb
	const GLALIE       ; ec
	const FROSLASS     ; ed
	const SWINUB       ; ee
	const PILOSWINE    ; ef
	const MAMOSWINE    ; f0
	const SNEASEL      ; f1

	; third 113 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f2
	const SNEASEL_H    ; f3
	const SNEASLER     ; f4
	const CRABOMINABLE ; f5
	const DONDOZO      ; f6
	const CYCLIZAR     ; f7
	const SKARMORY     ; f8
	const TORTERRA     ; f9
	const LITWICK      ; fa
	const LAMPENT      ; fb
	const CHANDELURE   ; fc
	const MIMIKYU      ; fd
	const DIGLETT_A    ; fe
	const DUGTRIO_A    ; ff
	const GEODUDE_A    ; 100
	const GRAVELER_A   ; 101
	const GOLEM_A      ; 102
	const VOLTORB_H    ; 103
	const ELECTRODE_H  ; 104
	const GROWLITHE_H  ; 105
	const ARCANINE_H   ; 106
	const EXEGGCUTE    ; 107
	const EXEGGUTOR    ; 108
	const NIDORAN_F    ; 109
	const NIDORINA     ; 10a
	const NIDOQUEEN    ; 10b
	const NIDORAN_M    ; 10c
	const NIDORINO     ; 10d
	const NIDOKING     ; 10e
	const LUCARIO      ; 10f
	const ARON         ; 110
	const LAIRON       ; 111
	const AGGRON       ; 112
	const AEGISLASH    ; 113
	const MISDREAVUS   ; 114
	const MISMAGIUS    ; 115
	const CHANSEY      ; 116
	const BLISSEY      ; 117
	const ROWLET       ; 118
	const DARTRIX      ; 119
	const DECIDUEYE    ; 11a
	const LITTEN       ; 11b
	const TORRACAT     ; 11c
	const INCINEROAR   ; 11d
	const POPPLIO      ; 11e
	const BRIONNE      ; 11f
	const PRIMARINA    ; 120
	const EXPLOUD      ; 121
	const SNORLAX      ; 122
	const AXEW         ; 123
	const FRAXURE      ; 124
	const HAXORUS      ; 125
	const DRATINI      ; 126
	const DRAGONAIR    ; 127
	const DRAGONITE    ; 128
	const LARVITAR     ; 129
	const PUPITAR      ; 12a
	const TYRANITAR    ; 12b
	const BAGON        ; 12c
	const SHELGON      ; 12d
	const SALAMENCE    ; 12e
	const BELDUM       ; 12f
	const METANG       ; 130
	const METAGROSS    ; 131
	const DEINO        ; 132
	const ZWEILOUS     ; 133
	const HYDREIGON    ; 134
	const GOODRA       ; 135
	const DREEPY       ; 136
	const DRAKLOAK     ; 137
	const DRAGAPULT    ; 138
	const BAXCALIBUR   ; 139
	const PORYGON      ; 13a
	const PORYGON2     ; 13b
	const PORYGONZ     ; 13c
	const OMANYTE      ; 13d
	const OMASTAR      ; 13e
	const LILEEP       ; 13f
	const CRADILY      ; 140
	const AERODACTYL   ; 141
	const DURALUDON    ; 142
	const ROTOM        ; 143
	const ABSOL        ; 144
	const GHOLDENGO    ; 145
	const VOLCANION    ; 146
	const DARKRAI      ; 147
	const MELMETAL     ; 148
	const ARTICUNO     ; 149
	const ZAPDOS       ; 14a
	const MOLTRES      ; 14b
	const LUGIA        ; 14c
	const RAIKOU       ; 14d
	const ENTEI        ; 14e
	const SUICUNE      ; 14f
	const HO_OH        ; 150
	const LATIAS       ; 151
	const LATIOS       ; 152
	const KYOGRE       ; 153
	const GROUDON      ; 154
	const RAYQUAZA     ; 155
	const REGIROCK     ; 156
	const REGICE       ; 157
	const REGISTEEL    ; 158
	const REGIELEKI    ; 159
	const REGIDRAGO    ; 15a
	const REGIGIGAS    ; 15b
	const UNOWN        ; 15c
	const NOWN         ; 15d
	const JIRACHI      ; 15e
	const CELEBI       ; 15f
	const DITTO        ; 160
	const MEW          ; 161
	const MEWTWO       ; 162
DEF NUM_POKEMON EQU const_value - 1
DEF MAX_DEX_ORDER_LENGTH EQU $200 ; wPokedexOrder's capacity in species
; the first reserved 8-bit ID (index $fffe, read above the species tables)
DEF EGG EQU $fe

; Unown forms
; indexes for:
; - UnownWords (see data/pokemon/unown_words.asm)
; - UnownPicPointers (see data/pokemon/unown_pic_pointers.asm)
; - UnownAnimationPointers (see gfx/pokemon/unown_anim_pointers.asm)
; - UnownAnimationIdlePointers (see gfx/pokemon/unown_idle_pointers.asm)
; - UnownBitmasksPointers (see gfx/pokemon/unown_bitmask_pointers.asm)
; - UnownFramesPointers (see gfx/pokemon/unown_frame_pointers.asm)
	const_def 1
	const UNOWN_A ;  1
	const UNOWN_B ;  2
	const UNOWN_C ;  3
	const UNOWN_D ;  4
	const UNOWN_E ;  5
	const UNOWN_F ;  6
	const UNOWN_G ;  7
	const UNOWN_H ;  8
	const UNOWN_I ;  9
	const UNOWN_J ; 10
	const UNOWN_K ; 11
	const UNOWN_L ; 12
	const UNOWN_M ; 13
	const UNOWN_N ; 14
	const UNOWN_O ; 15
	const UNOWN_P ; 16
	const UNOWN_Q ; 17
	const UNOWN_R ; 18
	const UNOWN_S ; 19
	const UNOWN_T ; 20
	const UNOWN_U ; 21
	const UNOWN_V ; 22
	const UNOWN_W ; 23
	const UNOWN_X ; 24
	const UNOWN_Y ; 25
	const UNOWN_Z ; 26
DEF NUM_UNOWN EQU const_value - 1 ; 26

; Persistent per-species palette overrides (see the palette editor NPC).
; Each override entry is: the species' 16-bit index (its low byte, then the flags
; byte, whose bits 2-7 hold the high byte), normal colors (4 bytes), shiny colors
; (4 bytes). Index 0 marks an entry for removal.
DEF MAX_MON_PAL_OVERRIDES EQU 32
DEF MON_PAL_OVERRIDE_SIZE EQU 10
; Bits in the flags byte.
DEF MON_PAL_FLAG_NORMAL EQU 0
DEF MON_PAL_FLAG_SHINY EQU 1
DEF MON_PAL_INDEX_HIGH_SHIFT EQU 2
DEF MON_PAL_INDEX_HIGH_MASK EQU $ff << MON_PAL_INDEX_HIGH_SHIFT & $ff
	assert HIGH(NUM_POKEMON) < 1 << (8 - MON_PAL_INDEX_HIGH_SHIFT)
