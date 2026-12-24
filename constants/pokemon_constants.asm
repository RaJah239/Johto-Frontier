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

	; second 124 pokemon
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
	const ESCAVALIER   ; 8a
	const MANKEY       ; 8b
	const PRIMEAPE     ; 8c
	const ANNIHILAPE   ; 8d
	const FERROSEED    ; 8e
	const FERROTHORN   ; 8f
	const HERACROSS    ; 90
	const BUDEW        ; 91
	const ROSELIA      ; 92
	const ROSERADE     ; 93
	const ABRA         ; 94
	const KADABRA      ; 95
	const ALAKAZAM     ; 96
	const MEOWTH       ; 97
	const PERSIAN      ; 98
	const SNUBBULL     ; 99
	const GRANBULL     ; 9a
	const DROWZEE      ; 9b
	const HYPNO        ; 9c
	const MR__MIME     ; 9d
	const VULPIX       ; 9e
	const NINETALES    ; 9f
	const VULPIX_A     ; a0
	const NINETALES_A  ; a1
	const BULBASAUR    ; a2
	const IVYSAUR      ; a3
	const VENUSAUR     ; a4
	const SUDOWOODO    ; a5
	const KOFFING      ; a6
	const WEEZING      ; a7
	const GRIMER       ; a8
	const MUK          ; a9
	const MAGBY        ; aa
	const MAGMAR       ; ab
	const MAGMORTAR    ; ac
	const SABLEYE      ; ad
	const CHARMANDER   ; ae
	const CHARMELEON   ; af
	const CHARIZARD    ; b0
	const MILTANK      ; b1
	const TAUROS       ; b2
	const TORCHIC      ; b3
	const COMBUSKEN    ; b4
	const BLAZIKEN     ; b5
	const LAPRAS       ; b6
	const SHELLDER     ; b7
	const CLOYSTER     ; b8
	const STARYU       ; b9
	const STARMIE      ; ba
	const VIKAVOLT     ; bb
	const ELEKID       ; bc
	const ELECTABUZZ   ; bd
	const ELECTIVIRE   ; be
	const DUSKULL      ; bf
	const DUSCLOPS     ; c0
	const DUSKNOIR     ; c1
	const MAGNEMITE    ; c2
	const MAGNETON     ; c3
	const MAGNEZONE    ; c4
	const EELEKTROSS   ; c5
	const SHUCKLE      ; c6
	const CORSOLA      ; c7
	const CHINCHOU     ; c8
	const LANTURN      ; c9
	const TENTACOOL    ; ca
	const TENTACRUEL   ; cb
	const HORSEA       ; cc
	const SEADRA       ; cd
	const KINGDRA      ; ce
	const DHELMISE     ; cf
	const DRAGALGE     ; d0
	const CLEFFA       ; d1
	const CLEFAIRY     ; d2
	const CLEFABLE     ; d3
	const SOLROCK      ; d4
	const LUNATONE     ; d5
	const SQUIRTLE     ; d6
	const WARTORTLE    ; d7
	const BLASTOISE    ; d8
	const MURKROW      ; d9
	const HONCHKROW    ; da
	const NATU         ; db
	const XATU         ; dc
	const MUDKIP       ; dd
	const MARSHTOMP    ; de
	const SWAMPERT     ; df
	const JUMPLUFF     ; e0
	const SNOVER       ; e1
	const ABOMASNOW    ; e2
	const TREECKO      ; e3
	const GROVYLE      ; e4
	const SCEPTILE     ; e5
	const DELIBIRD     ; e6
	const SMOOCHUM     ; e7
	const JYNX         ; e8
	const SNORUNT      ; e9
	const GLALIE       ; ea
	const FROSLASS     ; eb
	const SWINUB       ; ec
	const PILOSWINE    ; ed
	const MAMOSWINE    ; ee
	const SNEASEL      ; ef

	; third 113 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f0
	const SNEASEL_H    ; f1
	const SNEASLER     ; f2
	const CRABOMINABLE ; f3
	const DONDOZO      ; f4
	const CYCLIZAR     ; f5
	const SKARMORY     ; f6
	const TORTERRA     ; f7
	const LITWICK      ; f8
	const LAMPENT      ; f9
	const CHANDELURE   ; fa
	const MIMIKYU      ; fb
	const DIGLETT_A    ; fc
	const DUGTRIO_A    ; fd
	const GEODUDE_A    ; fe
	const GRAVELER_A   ; ff
	const GOLEM_A      ; 100
	const VOLTORB_H    ; 101
	const ELECTRODE_H  ; 102
	const GROWLITHE_H  ; 103
	const ARCANINE_H   ; 104
	const EXEGGCUTE    ; 105
	const EXEGGUTOR    ; 106
	const NIDORAN_F    ; 107
	const NIDORINA     ; 108
	const NIDOQUEEN    ; 109
	const NIDORAN_M    ; 10a
	const NIDORINO     ; 10b
	const NIDOKING     ; 10c
	const LUCARIO      ; 10d
	const ARON         ; 10e
	const LAIRON       ; 10f
	const AGGRON       ; 110
	const AEGISLASH    ; 111
	const MISDREAVUS   ; 112
	const MISMAGIUS    ; 113
	const CHANSEY      ; 114
	const BLISSEY      ; 115
	const ROWLET       ; 116
	const DARTRIX      ; 117
	const DECIDUEYE    ; 118
	const LITTEN       ; 119
	const TORRACAT     ; 11a
	const INCINEROAR   ; 11b
	const POPPLIO      ; 11c
	const BRIONNE      ; 11d
	const PRIMARINA    ; 11e
	const EXPLOUD      ; 11f
	const SNORLAX      ; 120
	const AXEW         ; 121
	const FRAXURE      ; 122
	const HAXORUS      ; 123
	const DRATINI      ; 124
	const DRAGONAIR    ; 125
	const DRAGONITE    ; 126
	const LARVITAR     ; 127
	const PUPITAR      ; 128
	const TYRANITAR    ; 129
	const BAGON        ; 12a
	const SHELGON      ; 12b
	const SALAMENCE    ; 12c
	const BELDUM       ; 12d
	const METANG       ; 12e
	const METAGROSS    ; 12f
	const DEINO        ; 130
	const ZWEILOUS     ; 131
	const HYDREIGON    ; 132
	const GOODRA       ; 133
	const DREEPY       ; 134
	const DRAKLOAK     ; 135
	const DRAGAPULT    ; 136
	const BAXCALIBUR   ; 137
	const PORYGON      ; 138
	const PORYGON2     ; 139
	const PORYGONZ     ; 13a
	const OMANYTE      ; 13b
	const OMASTAR      ; 13c
	const LILEEP       ; 13d
	const CRADILY      ; 13e
	const AERODACTYL   ; 13f
	const DURALUDON    ; 140
	const ROTOM        ; 141
	const ABSOL        ; 142
	const GHOLDENGO    ; 143
	const VOLCANION    ; 144
	const DARKRAI      ; 145
	const MELMETAL     ; 146
	const ARTICUNO     ; 147
	const ZAPDOS       ; 148
	const MOLTRES      ; 149
	const LUGIA        ; 14a
	const RAIKOU       ; 14b
	const ENTEI        ; 14c
	const SUICUNE      ; 14d
	const HO_OH        ; 14e
	const LATIAS       ; 14f
	const LATIOS       ; 150
	const KYOGRE       ; 151
	const GROUDON      ; 152
	const RAYQUAZA     ; 153
	const REGIROCK     ; 154
	const REGICE       ; 155
	const REGISTEEL    ; 156
	const REGIELEKI    ; 157
	const REGIDRAGO    ; 158
	const REGIGIGAS    ; 159
	const UNOWN        ; 15a
	const NOWN         ; 15b
	const JIRACHI      ; 15c
	const CELEBI       ; 15d
	const DITTO        ; 15e
	const MEW          ; 15f
	const MEWTWO       ; 160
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
