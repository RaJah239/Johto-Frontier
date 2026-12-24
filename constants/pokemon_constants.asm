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

	; second 127 pokemon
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
	const SHELMET      ; 8c
	const ACCELGOR     ; 8d
	const MANKEY       ; 8e
	const PRIMEAPE     ; 8f
	const ANNIHILAPE   ; 90
	const FERROSEED    ; 91
	const FERROTHORN   ; 92
	const HERACROSS    ; 93
	const BUDEW        ; 94
	const ROSELIA      ; 95
	const ROSERADE     ; 96
	const ABRA         ; 97
	const KADABRA      ; 98
	const ALAKAZAM     ; 99
	const MEOWTH       ; 9a
	const PERSIAN      ; 9b
	const SNUBBULL     ; 9c
	const GRANBULL     ; 9d
	const DROWZEE      ; 9e
	const HYPNO        ; 9f
	const MR__MIME     ; a0
	const VULPIX       ; a1
	const NINETALES    ; a2
	const VULPIX_A     ; a3
	const NINETALES_A  ; a4
	const BULBASAUR    ; a5
	const IVYSAUR      ; a6
	const VENUSAUR     ; a7
	const SUDOWOODO    ; a8
	const KOFFING      ; a9
	const WEEZING      ; aa
	const GRIMER       ; ab
	const MUK          ; ac
	const MAGBY        ; ad
	const MAGMAR       ; ae
	const MAGMORTAR    ; af
	const SABLEYE      ; b0
	const CHARMANDER   ; b1
	const CHARMELEON   ; b2
	const CHARIZARD    ; b3
	const MILTANK      ; b4
	const TAUROS       ; b5
	const TORCHIC      ; b6
	const COMBUSKEN    ; b7
	const BLAZIKEN     ; b8
	const LAPRAS       ; b9
	const SHELLDER     ; ba
	const CLOYSTER     ; bb
	const STARYU       ; bc
	const STARMIE      ; bd
	const VIKAVOLT     ; be
	const ELEKID       ; bf
	const ELECTABUZZ   ; c0
	const ELECTIVIRE   ; c1
	const DUSKULL      ; c2
	const DUSCLOPS     ; c3
	const DUSKNOIR     ; c4
	const MAGNEMITE    ; c5
	const MAGNETON     ; c6
	const MAGNEZONE    ; c7
	const EELEKTROSS   ; c8
	const SHUCKLE      ; c9
	const CORSOLA      ; ca
	const CHINCHOU     ; cb
	const LANTURN      ; cc
	const TENTACOOL    ; cd
	const TENTACRUEL   ; ce
	const HORSEA       ; cf
	const SEADRA       ; d0
	const KINGDRA      ; d1
	const DHELMISE     ; d2
	const DRAGALGE     ; d3
	const CLEFFA       ; d4
	const CLEFAIRY     ; d5
	const CLEFABLE     ; d6
	const SOLROCK      ; d7
	const LUNATONE     ; d8
	const SQUIRTLE     ; d9
	const WARTORTLE    ; da
	const BLASTOISE    ; db
	const MURKROW      ; dc
	const HONCHKROW    ; dd
	const NATU         ; de
	const XATU         ; df
	const MUDKIP       ; e0
	const MARSHTOMP    ; e1
	const SWAMPERT     ; e2
	const JUMPLUFF     ; e3
	const SNOVER       ; e4
	const ABOMASNOW    ; e5
	const TREECKO      ; e6
	const GROVYLE      ; e7
	const SCEPTILE     ; e8
	const DELIBIRD     ; e9
	const SMOOCHUM     ; ea
	const JYNX         ; eb
	const SNORUNT      ; ec
	const GLALIE       ; ed
	const FROSLASS     ; ee
	const SWINUB       ; ef
	const PILOSWINE    ; f0
	const MAMOSWINE    ; f1
	const SNEASEL      ; f2

	; third 115 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f3
	const SNEASEL_H    ; f4
	const SNEASLER     ; f5
	const CRABOMINABLE ; f6
	const DONDOZO      ; f7
	const CYCLIZAR     ; f8
	const SKARMORY     ; f9
	const TORTERRA     ; fa
	const LITWICK      ; fb
	const LAMPENT      ; fc
	const CHANDELURE   ; fd
	const MIMIKYU      ; fe
	const DIGLETT_A    ; ff
	const DUGTRIO_A    ; 100
	const GEODUDE_A    ; 101
	const GRAVELER_A   ; 102
	const GOLEM_A      ; 103
	const VOLTORB_H    ; 104
	const ELECTRODE_H  ; 105
	const GROWLITHE_H  ; 106
	const ARCANINE_H   ; 107
	const EXEGGCUTE    ; 108
	const EXEGGUTOR    ; 109
	const NIDORAN_F    ; 10a
	const NIDORINA     ; 10b
	const NIDOQUEEN    ; 10c
	const NIDORAN_M    ; 10d
	const NIDORINO     ; 10e
	const NIDOKING     ; 10f
	const RIOLU        ; 110
	const LUCARIO      ; 111
	const ARON         ; 112
	const LAIRON       ; 113
	const AGGRON       ; 114
	const AEGISLASH    ; 115
	const MISDREAVUS   ; 116
	const MISMAGIUS    ; 117
	const CHANSEY      ; 118
	const BLISSEY      ; 119
	const ROWLET       ; 11a
	const DARTRIX      ; 11b
	const DECIDUEYE    ; 11c
	const LITTEN       ; 11d
	const TORRACAT     ; 11e
	const INCINEROAR   ; 11f
	const POPPLIO      ; 120
	const BRIONNE      ; 121
	const PRIMARINA    ; 122
	const EXPLOUD      ; 123
	const MUNCHLAX     ; 124
	const SNORLAX      ; 125
	const AXEW         ; 126
	const FRAXURE      ; 127
	const HAXORUS      ; 128
	const DRATINI      ; 129
	const DRAGONAIR    ; 12a
	const DRAGONITE    ; 12b
	const LARVITAR     ; 12c
	const PUPITAR      ; 12d
	const TYRANITAR    ; 12e
	const BAGON        ; 12f
	const SHELGON      ; 130
	const SALAMENCE    ; 131
	const BELDUM       ; 132
	const METANG       ; 133
	const METAGROSS    ; 134
	const DEINO        ; 135
	const ZWEILOUS     ; 136
	const HYDREIGON    ; 137
	const GOODRA       ; 138
	const DREEPY       ; 139
	const DRAKLOAK     ; 13a
	const DRAGAPULT    ; 13b
	const BAXCALIBUR   ; 13c
	const PORYGON      ; 13d
	const PORYGON2     ; 13e
	const PORYGONZ     ; 13f
	const OMANYTE      ; 140
	const OMASTAR      ; 141
	const LILEEP       ; 142
	const CRADILY      ; 143
	const AERODACTYL   ; 144
	const DURALUDON    ; 145
	const ROTOM        ; 146
	const ABSOL        ; 147
	const GHOLDENGO    ; 148
	const VOLCANION    ; 149
	const DARKRAI      ; 14a
	const MELMETAL     ; 14b
	const ARTICUNO     ; 14c
	const ZAPDOS       ; 14d
	const MOLTRES      ; 14e
	const LUGIA        ; 14f
	const RAIKOU       ; 150
	const ENTEI        ; 151
	const SUICUNE      ; 152
	const HO_OH        ; 153
	const LATIAS       ; 154
	const LATIOS       ; 155
	const KYOGRE       ; 156
	const GROUDON      ; 157
	const RAYQUAZA     ; 158
	const REGIROCK     ; 159
	const REGICE       ; 15a
	const REGISTEEL    ; 15b
	const REGIELEKI    ; 15c
	const REGIDRAGO    ; 15d
	const REGIGIGAS    ; 15e
	const UNOWN        ; 15f
	const NOWN         ; 160
	const JIRACHI      ; 161
	const CELEBI       ; 162
	const DITTO        ; 163
	const MEW          ; 164
	const MEWTWO       ; 165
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
