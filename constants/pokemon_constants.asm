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

	; second 125 pokemon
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
	const MANKEY       ; 8c
	const PRIMEAPE     ; 8d
	const ANNIHILAPE   ; 8e
	const FERROSEED    ; 8f
	const FERROTHORN   ; 90
	const HERACROSS    ; 91
	const BUDEW        ; 92
	const ROSELIA      ; 93
	const ROSERADE     ; 94
	const ABRA         ; 95
	const KADABRA      ; 96
	const ALAKAZAM     ; 97
	const MEOWTH       ; 98
	const PERSIAN      ; 99
	const SNUBBULL     ; 9a
	const GRANBULL     ; 9b
	const DROWZEE      ; 9c
	const HYPNO        ; 9d
	const MR__MIME     ; 9e
	const VULPIX       ; 9f
	const NINETALES    ; a0
	const VULPIX_A     ; a1
	const NINETALES_A  ; a2
	const BULBASAUR    ; a3
	const IVYSAUR      ; a4
	const VENUSAUR     ; a5
	const SUDOWOODO    ; a6
	const KOFFING      ; a7
	const WEEZING      ; a8
	const GRIMER       ; a9
	const MUK          ; aa
	const MAGBY        ; ab
	const MAGMAR       ; ac
	const MAGMORTAR    ; ad
	const SABLEYE      ; ae
	const CHARMANDER   ; af
	const CHARMELEON   ; b0
	const CHARIZARD    ; b1
	const MILTANK      ; b2
	const TAUROS       ; b3
	const TORCHIC      ; b4
	const COMBUSKEN    ; b5
	const BLAZIKEN     ; b6
	const LAPRAS       ; b7
	const SHELLDER     ; b8
	const CLOYSTER     ; b9
	const STARYU       ; ba
	const STARMIE      ; bb
	const VIKAVOLT     ; bc
	const ELEKID       ; bd
	const ELECTABUZZ   ; be
	const ELECTIVIRE   ; bf
	const DUSKULL      ; c0
	const DUSCLOPS     ; c1
	const DUSKNOIR     ; c2
	const MAGNEMITE    ; c3
	const MAGNETON     ; c4
	const MAGNEZONE    ; c5
	const EELEKTROSS   ; c6
	const SHUCKLE      ; c7
	const CORSOLA      ; c8
	const CHINCHOU     ; c9
	const LANTURN      ; ca
	const TENTACOOL    ; cb
	const TENTACRUEL   ; cc
	const HORSEA       ; cd
	const SEADRA       ; ce
	const KINGDRA      ; cf
	const DHELMISE     ; d0
	const DRAGALGE     ; d1
	const CLEFFA       ; d2
	const CLEFAIRY     ; d3
	const CLEFABLE     ; d4
	const SOLROCK      ; d5
	const LUNATONE     ; d6
	const SQUIRTLE     ; d7
	const WARTORTLE    ; d8
	const BLASTOISE    ; d9
	const MURKROW      ; da
	const HONCHKROW    ; db
	const NATU         ; dc
	const XATU         ; dd
	const MUDKIP       ; de
	const MARSHTOMP    ; df
	const SWAMPERT     ; e0
	const JUMPLUFF     ; e1
	const SNOVER       ; e2
	const ABOMASNOW    ; e3
	const TREECKO      ; e4
	const GROVYLE      ; e5
	const SCEPTILE     ; e6
	const DELIBIRD     ; e7
	const SMOOCHUM     ; e8
	const JYNX         ; e9
	const SNORUNT      ; ea
	const GLALIE       ; eb
	const FROSLASS     ; ec
	const SWINUB       ; ed
	const PILOSWINE    ; ee
	const MAMOSWINE    ; ef
	const SNEASEL      ; f0

	; third 113 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f1
	const SNEASEL_H    ; f2
	const SNEASLER     ; f3
	const CRABOMINABLE ; f4
	const DONDOZO      ; f5
	const CYCLIZAR     ; f6
	const SKARMORY     ; f7
	const TORTERRA     ; f8
	const LITWICK      ; f9
	const LAMPENT      ; fa
	const CHANDELURE   ; fb
	const MIMIKYU      ; fc
	const DIGLETT_A    ; fd
	const DUGTRIO_A    ; fe
	const GEODUDE_A    ; ff
	const GRAVELER_A   ; 100
	const GOLEM_A      ; 101
	const VOLTORB_H    ; 102
	const ELECTRODE_H  ; 103
	const GROWLITHE_H  ; 104
	const ARCANINE_H   ; 105
	const EXEGGCUTE    ; 106
	const EXEGGUTOR    ; 107
	const NIDORAN_F    ; 108
	const NIDORINA     ; 109
	const NIDOQUEEN    ; 10a
	const NIDORAN_M    ; 10b
	const NIDORINO     ; 10c
	const NIDOKING     ; 10d
	const LUCARIO      ; 10e
	const ARON         ; 10f
	const LAIRON       ; 110
	const AGGRON       ; 111
	const AEGISLASH    ; 112
	const MISDREAVUS   ; 113
	const MISMAGIUS    ; 114
	const CHANSEY      ; 115
	const BLISSEY      ; 116
	const ROWLET       ; 117
	const DARTRIX      ; 118
	const DECIDUEYE    ; 119
	const LITTEN       ; 11a
	const TORRACAT     ; 11b
	const INCINEROAR   ; 11c
	const POPPLIO      ; 11d
	const BRIONNE      ; 11e
	const PRIMARINA    ; 11f
	const EXPLOUD      ; 120
	const SNORLAX      ; 121
	const AXEW         ; 122
	const FRAXURE      ; 123
	const HAXORUS      ; 124
	const DRATINI      ; 125
	const DRAGONAIR    ; 126
	const DRAGONITE    ; 127
	const LARVITAR     ; 128
	const PUPITAR      ; 129
	const TYRANITAR    ; 12a
	const BAGON        ; 12b
	const SHELGON      ; 12c
	const SALAMENCE    ; 12d
	const BELDUM       ; 12e
	const METANG       ; 12f
	const METAGROSS    ; 130
	const DEINO        ; 131
	const ZWEILOUS     ; 132
	const HYDREIGON    ; 133
	const GOODRA       ; 134
	const DREEPY       ; 135
	const DRAKLOAK     ; 136
	const DRAGAPULT    ; 137
	const BAXCALIBUR   ; 138
	const PORYGON      ; 139
	const PORYGON2     ; 13a
	const PORYGONZ     ; 13b
	const OMANYTE      ; 13c
	const OMASTAR      ; 13d
	const LILEEP       ; 13e
	const CRADILY      ; 13f
	const AERODACTYL   ; 140
	const DURALUDON    ; 141
	const ROTOM        ; 142
	const ABSOL        ; 143
	const GHOLDENGO    ; 144
	const VOLCANION    ; 145
	const DARKRAI      ; 146
	const MELMETAL     ; 147
	const ARTICUNO     ; 148
	const ZAPDOS       ; 149
	const MOLTRES      ; 14a
	const LUGIA        ; 14b
	const RAIKOU       ; 14c
	const ENTEI        ; 14d
	const SUICUNE      ; 14e
	const HO_OH        ; 14f
	const LATIAS       ; 150
	const LATIOS       ; 151
	const KYOGRE       ; 152
	const GROUDON      ; 153
	const RAYQUAZA     ; 154
	const REGIROCK     ; 155
	const REGICE       ; 156
	const REGISTEEL    ; 157
	const REGIELEKI    ; 158
	const REGIDRAGO    ; 159
	const REGIGIGAS    ; 15a
	const UNOWN        ; 15b
	const NOWN         ; 15c
	const JIRACHI      ; 15d
	const CELEBI       ; 15e
	const DITTO        ; 15f
	const MEW          ; 160
	const MEWTWO       ; 161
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
