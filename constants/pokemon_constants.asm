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

	; second 128 pokemon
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
	const TOXAPEX      ; cf
	const HORSEA       ; d0
	const SEADRA       ; d1
	const KINGDRA      ; d2
	const DHELMISE     ; d3
	const DRAGALGE     ; d4
	const CLEFFA       ; d5
	const CLEFAIRY     ; d6
	const CLEFABLE     ; d7
	const SOLROCK      ; d8
	const LUNATONE     ; d9
	const SQUIRTLE     ; da
	const WARTORTLE    ; db
	const BLASTOISE    ; dc
	const MURKROW      ; dd
	const HONCHKROW    ; de
	const NATU         ; df
	const XATU         ; e0
	const MUDKIP       ; e1
	const MARSHTOMP    ; e2
	const SWAMPERT     ; e3
	const JUMPLUFF     ; e4
	const SNOVER       ; e5
	const ABOMASNOW    ; e6
	const TREECKO      ; e7
	const GROVYLE      ; e8
	const SCEPTILE     ; e9
	const DELIBIRD     ; ea
	const SMOOCHUM     ; eb
	const JYNX         ; ec
	const SNORUNT      ; ed
	const GLALIE       ; ee
	const FROSLASS     ; ef
	const SWINUB       ; f0
	const PILOSWINE    ; f1
	const MAMOSWINE    ; f2
	const SNEASEL      ; f3

	; third 115 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f4
	const SNEASEL_H    ; f5
	const SNEASLER     ; f6
	const CRABOMINABLE ; f7
	const DONDOZO      ; f8
	const CYCLIZAR     ; f9
	const SKARMORY     ; fa
	const TORTERRA     ; fb
	const LITWICK      ; fc
	const LAMPENT      ; fd
	const CHANDELURE   ; fe
	const MIMIKYU      ; ff
	const DIGLETT_A    ; 100
	const DUGTRIO_A    ; 101
	const GEODUDE_A    ; 102
	const GRAVELER_A   ; 103
	const GOLEM_A      ; 104
	const VOLTORB_H    ; 105
	const ELECTRODE_H  ; 106
	const GROWLITHE_H  ; 107
	const ARCANINE_H   ; 108
	const EXEGGCUTE    ; 109
	const EXEGGUTOR    ; 10a
	const NIDORAN_F    ; 10b
	const NIDORINA     ; 10c
	const NIDOQUEEN    ; 10d
	const NIDORAN_M    ; 10e
	const NIDORINO     ; 10f
	const NIDOKING     ; 110
	const RIOLU        ; 111
	const LUCARIO      ; 112
	const ARON         ; 113
	const LAIRON       ; 114
	const AGGRON       ; 115
	const AEGISLASH    ; 116
	const MISDREAVUS   ; 117
	const MISMAGIUS    ; 118
	const CHANSEY      ; 119
	const BLISSEY      ; 11a
	const ROWLET       ; 11b
	const DARTRIX      ; 11c
	const DECIDUEYE    ; 11d
	const LITTEN       ; 11e
	const TORRACAT     ; 11f
	const INCINEROAR   ; 120
	const POPPLIO      ; 121
	const BRIONNE      ; 122
	const PRIMARINA    ; 123
	const EXPLOUD      ; 124
	const MUNCHLAX     ; 125
	const SNORLAX      ; 126
	const AXEW         ; 127
	const FRAXURE      ; 128
	const HAXORUS      ; 129
	const DRATINI      ; 12a
	const DRAGONAIR    ; 12b
	const DRAGONITE    ; 12c
	const LARVITAR     ; 12d
	const PUPITAR      ; 12e
	const TYRANITAR    ; 12f
	const BAGON        ; 130
	const SHELGON      ; 131
	const SALAMENCE    ; 132
	const BELDUM       ; 133
	const METANG       ; 134
	const METAGROSS    ; 135
	const DEINO        ; 136
	const ZWEILOUS     ; 137
	const HYDREIGON    ; 138
	const GOODRA       ; 139
	const DREEPY       ; 13a
	const DRAKLOAK     ; 13b
	const DRAGAPULT    ; 13c
	const BAXCALIBUR   ; 13d
	const PORYGON      ; 13e
	const PORYGON2     ; 13f
	const PORYGONZ     ; 140
	const OMANYTE      ; 141
	const OMASTAR      ; 142
	const LILEEP       ; 143
	const CRADILY      ; 144
	const AERODACTYL   ; 145
	const DURALUDON    ; 146
	const ROTOM        ; 147
	const ABSOL        ; 148
	const GHOLDENGO    ; 149
	const VOLCANION    ; 14a
	const DARKRAI      ; 14b
	const MELMETAL     ; 14c
	const ARTICUNO     ; 14d
	const ZAPDOS       ; 14e
	const MOLTRES      ; 14f
	const LUGIA        ; 150
	const RAIKOU       ; 151
	const ENTEI        ; 152
	const SUICUNE      ; 153
	const HO_OH        ; 154
	const LATIAS       ; 155
	const LATIOS       ; 156
	const KYOGRE       ; 157
	const GROUDON      ; 158
	const RAYQUAZA     ; 159
	const REGIROCK     ; 15a
	const REGICE       ; 15b
	const REGISTEEL    ; 15c
	const REGIELEKI    ; 15d
	const REGIDRAGO    ; 15e
	const REGIGIGAS    ; 15f
	const UNOWN        ; 160
	const NOWN         ; 161
	const JIRACHI      ; 162
	const CELEBI       ; 163
	const DITTO        ; 164
	const MEW          ; 165
	const MEWTWO       ; 166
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
