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

	; first 114 pokemon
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
	const TEDDIURSA    ; 45
	const URSARING     ; 46
	const URSALUNA     ; 47
	const URSALUNA_B   ; 48
	const MAWILE       ; 49
	const RHYHORN      ; 4a
	const RHYDON       ; 4b
	const RHYPERIOR    ; 4c
	const DUOSION      ; 4d
	const REUNICLUS    ; 4e
	const GASTLY       ; 4f
	const HAUNTER      ; 50
	const GENGAR       ; 51
	const SMEARGLE     ; 52
	const COTTONEE     ; 53
	const WHIMSICOTT   ; 54
	const SWABLU       ; 55
	const ALTARIA      ; 56
	const YANMA        ; 57
	const YANMEGA      ; 58
	const SKORUPI      ; 59
	const DRAPION      ; 5a
	const WOOPER       ; 5b
	const QUAGSIRE     ; 5c
	const HOUNDOUR     ; 5d
	const HOUNDOOM     ; 5e
	const MAGIKARP     ; 5f
	const GYARADOS     ; 60
	const FEEBAS       ; 61
	const MILOTIC      ; 62
	const GLIGAR       ; 63
	const GLISCOR      ; 64
	const MACHOP       ; 65
	const MACHOKE      ; 66
	const MACHAMP      ; 67
	const GIBLE        ; 68
	const GABITE       ; 69
	const GARCHOMP     ; 6a
	const ONIX         ; 6b
	const STEELIX      ; 6c
	const SPEAROW      ; 6d
	const FEAROW       ; 6e
	const DODUO        ; 6f
	const DODRIO       ; 70
	const PONYTA       ; 71
	const RAPIDASH     ; 72

	; second 121 pokemon
DEF JOHTO_POKEMON EQU const_value
	const PONYTA_G     ; 73
	const RAPIDASH_G   ; 74
	const SLOWPOKE     ; 75
	const SLOWBRO      ; 76
	const SLOWKING     ; 77
	const SLOWPOKE_G   ; 78
	const SLOWBRO_G    ; 79
	const SLOWKING_G   ; 7a
	const SHROOMISH    ; 7b
	const BRELOOM      ; 7c
	const TANGELA      ; 7d
	const TANGROWTH    ; 7e
	const FOONGUS      ; 7f
	const AMOONGUSS    ; 80
	const VENIPEDE     ; 81
	const WHIRLIPEDE   ; 82
	const SCOLIPEDE    ; 83
	const LARVESTA     ; 84
	const VOLCARONA    ; 85
	const SCYTHER      ; 86
	const SCIZOR       ; 87
	const KLEAVOR      ; 88
	const MANKEY       ; 89
	const PRIMEAPE     ; 8a
	const ANNIHILAPE   ; 8b
	const FERROSEED    ; 8c
	const FERROTHORN   ; 8d
	const HERACROSS    ; 8e
	const BUDEW        ; 8f
	const ROSELIA      ; 90
	const ROSERADE     ; 91
	const ABRA         ; 92
	const KADABRA      ; 93
	const ALAKAZAM     ; 94
	const MEOWTH       ; 95
	const PERSIAN      ; 96
	const SNUBBULL     ; 97
	const GRANBULL     ; 98
	const DROWZEE      ; 99
	const HYPNO        ; 9a
	const MR__MIME     ; 9b
	const VULPIX       ; 9c
	const NINETALES    ; 9d
	const VULPIX_A     ; 9e
	const NINETALES_A  ; 9f
	const BULBASAUR    ; a0
	const IVYSAUR      ; a1
	const VENUSAUR     ; a2
	const SUDOWOODO    ; a3
	const KOFFING      ; a4
	const WEEZING      ; a5
	const GRIMER       ; a6
	const MUK          ; a7
	const MAGBY        ; a8
	const MAGMAR       ; a9
	const MAGMORTAR    ; aa
	const SABLEYE      ; ab
	const CHARMANDER   ; ac
	const CHARMELEON   ; ad
	const CHARIZARD    ; ae
	const MILTANK      ; af
	const TAUROS       ; b0
	const TORCHIC      ; b1
	const COMBUSKEN    ; b2
	const BLAZIKEN     ; b3
	const LAPRAS       ; b4
	const SHELLDER     ; b5
	const CLOYSTER     ; b6
	const STARYU       ; b7
	const STARMIE      ; b8
	const VIKAVOLT     ; b9
	const ELEKID       ; ba
	const ELECTABUZZ   ; bb
	const ELECTIVIRE   ; bc
	const DUSKULL      ; bd
	const DUSCLOPS     ; be
	const DUSKNOIR     ; bf
	const MAGNEMITE    ; c0
	const MAGNETON     ; c1
	const MAGNEZONE    ; c2
	const EELEKTROSS   ; c3
	const SHUCKLE      ; c4
	const CORSOLA      ; c5
	const CHINCHOU     ; c6
	const LANTURN      ; c7
	const TENTACOOL    ; c8
	const TENTACRUEL   ; c9
	const HORSEA       ; ca
	const SEADRA       ; cb
	const KINGDRA      ; cc
	const DHELMISE     ; cd
	const DRAGALGE     ; ce
	const CLEFFA       ; cf
	const CLEFAIRY     ; d0
	const CLEFABLE     ; d1
	const SOLROCK      ; d2
	const LUNATONE     ; d3
	const SQUIRTLE     ; d4
	const WARTORTLE    ; d5
	const BLASTOISE    ; d6
	const MURKROW      ; d7
	const HONCHKROW    ; d8
	const MUDKIP       ; d9
	const MARSHTOMP    ; da
	const SWAMPERT     ; db
	const JUMPLUFF     ; dc
	const SNOVER       ; dd
	const ABOMASNOW    ; de
	const TREECKO      ; df
	const GROVYLE      ; e0
	const SCEPTILE     ; e1
	const DELIBIRD     ; e2
	const SMOOCHUM     ; e3
	const JYNX         ; e4
	const SNORUNT      ; e5
	const GLALIE       ; e6
	const FROSLASS     ; e7
	const SWINUB       ; e8
	const PILOSWINE    ; e9
	const MAMOSWINE    ; ea
	const SNEASEL      ; eb

	; third 111 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; ec
	const SNEASEL_H    ; ed
	const SNEASLER     ; ee
	const CRABOMINABLE ; ef
	const DONDOZO      ; f0
	const CYCLIZAR     ; f1
	const SKARMORY     ; f2
	const TORTERRA     ; f3
	const CHANDELURE   ; f4
	const MIMIKYU      ; f5
	const DIGLETT_A    ; f6
	const DUGTRIO_A    ; f7
	const GEODUDE_A    ; f8
	const GRAVELER_A   ; f9
	const GOLEM_A      ; fa
	const VOLTORB_H    ; fb
	const ELECTRODE_H  ; fc
	const GROWLITHE_H  ; fd
	const ARCANINE_H   ; fe
	const EXEGGCUTE    ; ff
	const EXEGGUTOR    ; 100
	const NIDORAN_F    ; 101
	const NIDORINA     ; 102
	const NIDOQUEEN    ; 103
	const NIDORAN_M    ; 104
	const NIDORINO     ; 105
	const NIDOKING     ; 106
	const LUCARIO      ; 107
	const ARON         ; 108
	const LAIRON       ; 109
	const AGGRON       ; 10a
	const AEGISLASH    ; 10b
	const MISDREAVUS   ; 10c
	const MISMAGIUS    ; 10d
	const CHANSEY      ; 10e
	const BLISSEY      ; 10f
	const ROWLET       ; 110
	const DARTRIX      ; 111
	const DECIDUEYE    ; 112
	const LITTEN       ; 113
	const TORRACAT     ; 114
	const INCINEROAR   ; 115
	const POPPLIO      ; 116
	const BRIONNE      ; 117
	const PRIMARINA    ; 118
	const EXPLOUD      ; 119
	const SNORLAX      ; 11a
	const AXEW         ; 11b
	const FRAXURE      ; 11c
	const HAXORUS      ; 11d
	const DRATINI      ; 11e
	const DRAGONAIR    ; 11f
	const DRAGONITE    ; 120
	const LARVITAR     ; 121
	const PUPITAR      ; 122
	const TYRANITAR    ; 123
	const BAGON        ; 124
	const SHELGON      ; 125
	const SALAMENCE    ; 126
	const BELDUM       ; 127
	const METANG       ; 128
	const METAGROSS    ; 129
	const DEINO        ; 12a
	const ZWEILOUS     ; 12b
	const HYDREIGON    ; 12c
	const GOODRA       ; 12d
	const DREEPY       ; 12e
	const DRAKLOAK     ; 12f
	const DRAGAPULT    ; 130
	const BAXCALIBUR   ; 131
	const PORYGON      ; 132
	const PORYGON2     ; 133
	const PORYGONZ     ; 134
	const OMANYTE      ; 135
	const OMASTAR      ; 136
	const LILEEP       ; 137
	const CRADILY      ; 138
	const AERODACTYL   ; 139
	const DURALUDON    ; 13a
	const ROTOM        ; 13b
	const ABSOL        ; 13c
	const GHOLDENGO    ; 13d
	const VOLCANION    ; 13e
	const DARKRAI      ; 13f
	const MELMETAL     ; 140
	const ARTICUNO     ; 141
	const ZAPDOS       ; 142
	const MOLTRES      ; 143
	const LUGIA        ; 144
	const RAIKOU       ; 145
	const ENTEI        ; 146
	const SUICUNE      ; 147
	const HO_OH        ; 148
	const LATIAS       ; 149
	const LATIOS       ; 14a
	const KYOGRE       ; 14b
	const GROUDON      ; 14c
	const RAYQUAZA     ; 14d
	const REGIROCK     ; 14e
	const REGICE       ; 14f
	const REGISTEEL    ; 150
	const REGIELEKI    ; 151
	const REGIDRAGO    ; 152
	const REGIGIGAS    ; 153
	const UNOWN        ; 154
	const NOWN         ; 155
	const JIRACHI      ; 156
	const CELEBI       ; 157
	const DITTO        ; 158
	const MEW          ; 159
	const MEWTWO       ; 15a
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
