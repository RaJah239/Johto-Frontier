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

	; second 123 pokemon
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
	const MANKEY       ; 8a
	const PRIMEAPE     ; 8b
	const ANNIHILAPE   ; 8c
	const FERROSEED    ; 8d
	const FERROTHORN   ; 8e
	const HERACROSS    ; 8f
	const BUDEW        ; 90
	const ROSELIA      ; 91
	const ROSERADE     ; 92
	const ABRA         ; 93
	const KADABRA      ; 94
	const ALAKAZAM     ; 95
	const MEOWTH       ; 96
	const PERSIAN      ; 97
	const SNUBBULL     ; 98
	const GRANBULL     ; 99
	const DROWZEE      ; 9a
	const HYPNO        ; 9b
	const MR__MIME     ; 9c
	const VULPIX       ; 9d
	const NINETALES    ; 9e
	const VULPIX_A     ; 9f
	const NINETALES_A  ; a0
	const BULBASAUR    ; a1
	const IVYSAUR      ; a2
	const VENUSAUR     ; a3
	const SUDOWOODO    ; a4
	const KOFFING      ; a5
	const WEEZING      ; a6
	const GRIMER       ; a7
	const MUK          ; a8
	const MAGBY        ; a9
	const MAGMAR       ; aa
	const MAGMORTAR    ; ab
	const SABLEYE      ; ac
	const CHARMANDER   ; ad
	const CHARMELEON   ; ae
	const CHARIZARD    ; af
	const MILTANK      ; b0
	const TAUROS       ; b1
	const TORCHIC      ; b2
	const COMBUSKEN    ; b3
	const BLAZIKEN     ; b4
	const LAPRAS       ; b5
	const SHELLDER     ; b6
	const CLOYSTER     ; b7
	const STARYU       ; b8
	const STARMIE      ; b9
	const VIKAVOLT     ; ba
	const ELEKID       ; bb
	const ELECTABUZZ   ; bc
	const ELECTIVIRE   ; bd
	const DUSKULL      ; be
	const DUSCLOPS     ; bf
	const DUSKNOIR     ; c0
	const MAGNEMITE    ; c1
	const MAGNETON     ; c2
	const MAGNEZONE    ; c3
	const EELEKTROSS   ; c4
	const SHUCKLE      ; c5
	const CORSOLA      ; c6
	const CHINCHOU     ; c7
	const LANTURN      ; c8
	const TENTACOOL    ; c9
	const TENTACRUEL   ; ca
	const HORSEA       ; cb
	const SEADRA       ; cc
	const KINGDRA      ; cd
	const DHELMISE     ; ce
	const DRAGALGE     ; cf
	const CLEFFA       ; d0
	const CLEFAIRY     ; d1
	const CLEFABLE     ; d2
	const SOLROCK      ; d3
	const LUNATONE     ; d4
	const SQUIRTLE     ; d5
	const WARTORTLE    ; d6
	const BLASTOISE    ; d7
	const MURKROW      ; d8
	const HONCHKROW    ; d9
	const NATU         ; da
	const XATU         ; db
	const MUDKIP       ; dc
	const MARSHTOMP    ; dd
	const SWAMPERT     ; de
	const JUMPLUFF     ; df
	const SNOVER       ; e0
	const ABOMASNOW    ; e1
	const TREECKO      ; e2
	const GROVYLE      ; e3
	const SCEPTILE     ; e4
	const DELIBIRD     ; e5
	const SMOOCHUM     ; e6
	const JYNX         ; e7
	const SNORUNT      ; e8
	const GLALIE       ; e9
	const FROSLASS     ; ea
	const SWINUB       ; eb
	const PILOSWINE    ; ec
	const MAMOSWINE    ; ed
	const SNEASEL      ; ee

	; third 113 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; ef
	const SNEASEL_H    ; f0
	const SNEASLER     ; f1
	const CRABOMINABLE ; f2
	const DONDOZO      ; f3
	const CYCLIZAR     ; f4
	const SKARMORY     ; f5
	const TORTERRA     ; f6
	const LITWICK      ; f7
	const LAMPENT      ; f8
	const CHANDELURE   ; f9
	const MIMIKYU      ; fa
	const DIGLETT_A    ; fb
	const DUGTRIO_A    ; fc
	const GEODUDE_A    ; fd
	const GRAVELER_A   ; fe
	const GOLEM_A      ; ff
	const VOLTORB_H    ; 100
	const ELECTRODE_H  ; 101
	const GROWLITHE_H  ; 102
	const ARCANINE_H   ; 103
	const EXEGGCUTE    ; 104
	const EXEGGUTOR    ; 105
	const NIDORAN_F    ; 106
	const NIDORINA     ; 107
	const NIDOQUEEN    ; 108
	const NIDORAN_M    ; 109
	const NIDORINO     ; 10a
	const NIDOKING     ; 10b
	const LUCARIO      ; 10c
	const ARON         ; 10d
	const LAIRON       ; 10e
	const AGGRON       ; 10f
	const AEGISLASH    ; 110
	const MISDREAVUS   ; 111
	const MISMAGIUS    ; 112
	const CHANSEY      ; 113
	const BLISSEY      ; 114
	const ROWLET       ; 115
	const DARTRIX      ; 116
	const DECIDUEYE    ; 117
	const LITTEN       ; 118
	const TORRACAT     ; 119
	const INCINEROAR   ; 11a
	const POPPLIO      ; 11b
	const BRIONNE      ; 11c
	const PRIMARINA    ; 11d
	const EXPLOUD      ; 11e
	const SNORLAX      ; 11f
	const AXEW         ; 120
	const FRAXURE      ; 121
	const HAXORUS      ; 122
	const DRATINI      ; 123
	const DRAGONAIR    ; 124
	const DRAGONITE    ; 125
	const LARVITAR     ; 126
	const PUPITAR      ; 127
	const TYRANITAR    ; 128
	const BAGON        ; 129
	const SHELGON      ; 12a
	const SALAMENCE    ; 12b
	const BELDUM       ; 12c
	const METANG       ; 12d
	const METAGROSS    ; 12e
	const DEINO        ; 12f
	const ZWEILOUS     ; 130
	const HYDREIGON    ; 131
	const GOODRA       ; 132
	const DREEPY       ; 133
	const DRAKLOAK     ; 134
	const DRAGAPULT    ; 135
	const BAXCALIBUR   ; 136
	const PORYGON      ; 137
	const PORYGON2     ; 138
	const PORYGONZ     ; 139
	const OMANYTE      ; 13a
	const OMASTAR      ; 13b
	const LILEEP       ; 13c
	const CRADILY      ; 13d
	const AERODACTYL   ; 13e
	const DURALUDON    ; 13f
	const ROTOM        ; 140
	const ABSOL        ; 141
	const GHOLDENGO    ; 142
	const VOLCANION    ; 143
	const DARKRAI      ; 144
	const MELMETAL     ; 145
	const ARTICUNO     ; 146
	const ZAPDOS       ; 147
	const MOLTRES      ; 148
	const LUGIA        ; 149
	const RAIKOU       ; 14a
	const ENTEI        ; 14b
	const SUICUNE      ; 14c
	const HO_OH        ; 14d
	const LATIAS       ; 14e
	const LATIOS       ; 14f
	const KYOGRE       ; 150
	const GROUDON      ; 151
	const RAYQUAZA     ; 152
	const REGIROCK     ; 153
	const REGICE       ; 154
	const REGISTEEL    ; 155
	const REGIELEKI    ; 156
	const REGIDRAGO    ; 157
	const REGIGIGAS    ; 158
	const UNOWN        ; 159
	const NOWN         ; 15a
	const JIRACHI      ; 15b
	const CELEBI       ; 15c
	const DITTO        ; 15d
	const MEW          ; 15e
	const MEWTWO       ; 15f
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
