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
; - MonMenuIconPals (see data/pokemon/menu_icon_pals.asm)

	; first 171 pokemon
	const_def 1
	const CYNDAQUIL    ; 1
	const QUILAVA      ; 2
	const TYPHLOSION   ; 3
	const TOTODILE     ; 4
	const CROCONAW     ; 5
	const FERALIGATR   ; 6
	const CHIKORITA    ; 7
	const BAYLEEF      ; 8
	const MEGANIUM     ; 9
	const TOGEPI       ; a
	const TOGETIC      ; b
	const TOGEKISS     ; c
	const PICHU        ; d
	const PIKACHU      ; e
	const RAICHU       ; f
	const EEVEE        ; 10
	const ESPEON       ; 11
	const FLAREON      ; 12
	const GLACEON      ; 13
	const JOLTEON      ; 14
	const LEAFEON      ; 15
	const SYLVEON      ; 16
	const UMBREON      ; 17
	const VAPOREON     ; 18
	const RALTS        ; 19
	const KIRLIA       ; 1a
	const GARDEVOIR    ; 1b
	const GALLADE      ; 1c
	const WURMPLE      ; 1d
	const SILCOON      ; 1e
	const BEAUTIFLY    ; 1f
	const CASCOON      ; 20
	const DUSTOX       ; 21
	const BUNEARY      ; 22
	const LOPUNNY      ; 23
	const JOLTIK       ; 24
	const GALVANTULA   ; 25
	const PIDGEY       ; 26
	const PIDGEOTTO    ; 27
	const PIDGEOT      ; 28
	const SPINARAK     ; 29
	const ARIADOS      ; 2a
	const HOOTHOOT     ; 2b
	const NOCTOWL      ; 2c
	const ZUBAT        ; 2d
	const GOLBAT       ; 2e
	const CROBAT       ; 2f
	const PHANPY       ; 30
	const DONPHAN      ; 31
	const BALTOY       ; 32
	const CLAYDOL      ; 33
	const BRONZOR      ; 34
	const BRONZONG     ; 35
	const BELLSPROUT   ; 36
	const WEEPINBELL   ; 37
	const VICTREEBEL   ; 38
	const MAREEP       ; 39
	const FLAAFFY      ; 3a
	const AMPHAROS     ; 3b
	const MARILL       ; 3c
	const AZUMARILL    ; 3d
	const POLIWAG      ; 3e
	const POLIWHIRL    ; 3f
	const POLIWRATH    ; 40
	const POLITOED     ; 41
	const DRILBUR      ; 42
	const EXCADRILL    ; 43
	const TEDDIURSA    ; 44
	const URSARING     ; 45
	const URSALUNA     ; 46
	const URSALUNA_B   ; 47
	const MAWILE       ; 48
	const RHYHORN      ; 49
	const RHYDON       ; 4a
	const RHYPERIOR    ; 4b
	const DUOSION      ; 4c
	const REUNICLUS    ; 4d
	const GASTLY       ; 4e
	const HAUNTER      ; 4f
	const GENGAR       ; 50
	const SMEARGLE     ; 51
	const COTTONEE     ; 52
	const WHIMSICOTT   ; 53
	const SWABLU       ; 54
	const ALTARIA      ; 55
	const YANMA        ; 56
	const YANMEGA      ; 57
	const SKORUPI      ; 58
	const DRAPION      ; 59
	const WOOPER       ; 5a
	const QUAGSIRE     ; 5b
	const HOUNDOUR     ; 5c
	const HOUNDOOM     ; 5d
	const MAGIKARP     ; 5e
	const GYARADOS     ; 5f
	const FEEBAS       ; 60
	const MILOTIC      ; 61
	const GLIGAR       ; 62
	const GLISCOR      ; 63
	const MACHOP       ; 64
	const MACHOKE      ; 65
	const MACHAMP      ; 66
	const GIBLE        ; 67
	const GABITE       ; 68
	const GARCHOMP     ; 69
	const ONIX         ; 6a
	const STEELIX      ; 6b
	const SPEAROW      ; 6c
	const FEAROW       ; 6d
	const DODUO        ; 6e
	const DODRIO       ; 6f
	const PONYTA       ; 70
	const RAPIDASH     ; 71
	const SLOWPOKE     ; 72
	const SLOWBRO      ; 73
	const SLOWKING     ; 74
	const SHROOMISH    ; 75
	const BRELOOM      ; 76
	const TANGROWTH    ; 77
	const FOONGUS      ; 78
	const AMOONGUSS    ; 79
	const VENIPEDE     ; 7a
	const WHIRLIPEDE   ; 7b
	const SCOLIPEDE    ; 7c
	const LARVESTA     ; 7d
	const VOLCARONA    ; 7e
	const SCYTHER      ; 7f
	const SCIZOR       ; 80
	const KLEAVOR      ; 81
	const MANKEY       ; 82
	const PRIMEAPE     ; 83
	const ANNIHILAPE   ; 84
	const FERROSEED    ; 85
	const FERROTHORN   ; 86
	const HERACROSS    ; 87
	const ROSELIA      ; 88
	const ROSERADE     ; 89
	const ABRA         ; 8a
	const KADABRA      ; 8b
	const ALAKAZAM     ; 8c
	const MEOWTH       ; 8d
	const PERSIAN      ; 8e
	const SNUBBULL     ; 8f
	const GRANBULL     ; 90
	const DROWZEE      ; 91
	const HYPNO        ; 92
	const MR__MIME     ; 93
	const VULPIX       ; 94
	const NINETALES    ; 95
	const VULPIX_A     ; 96
	const NINETALES_A  ; 97
	const BULBASAUR    ; 98
	const IVYSAUR      ; 99
	const VENUSAUR     ; 9a
	const SUDOWOODO    ; 9b
	const KOFFING      ; 9c
	const WEEZING      ; 9d
	const GRIMER       ; 9e
	const MUK          ; 9f
	const MAGBY        ; a0
	const MAGMAR       ; a1
	const MAGMORTAR    ; a2
	const SABLEYE      ; a3
	const CHARMANDER   ; a4
	const CHARMELEON   ; a5
	const CHARIZARD    ; a6
	const MILTANK      ; a7
	const TAUROS       ; a8
	const TORCHIC      ; a9
	const COMBUSKEN    ; aa
	const BLAZIKEN     ; ab

	; second 151 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; ac
	const SHELLDER     ; ad
	const CLOYSTER     ; ae
	const STARYU       ; af
	const STARMIE      ; b0
	const VIKAVOLT     ; b1
	const ELEKID       ; b2
	const ELECTABUZZ   ; b3
	const ELECTIVIRE   ; b4
	const DUSKULL      ; b5
	const DUSCLOPS     ; b6
	const DUSKNOIR     ; b7
	const MAGNEMITE    ; b8
	const MAGNETON     ; b9
	const MAGNEZONE    ; ba
	const EELEKTROSS   ; bb
	const SHUCKLE      ; bc
	const CORSOLA      ; bd
	const CHINCHOU     ; be
	const LANTURN      ; bf
	const TENTACOOL    ; c0
	const TENTACRUEL   ; c1
	const HORSEA       ; c2
	const SEADRA       ; c3
	const KINGDRA      ; c4
	const DHELMISE     ; c5
	const DRAGALGE     ; c6
	const CLEFFA       ; c7
	const CLEFAIRY     ; c8
	const CLEFABLE     ; c9
	const SOLROCK      ; ca
	const LUNATONE     ; cb
	const SQUIRTLE     ; cc
	const WARTORTLE    ; cd
	const BLASTOISE    ; ce
	const MURKROW      ; cf
	const HONCHKROW    ; d0
	const MUDKIP       ; d1
	const MARSHTOMP    ; d2
	const SWAMPERT     ; d3
	const JUMPLUFF     ; d4
	const SNOVER       ; d5
	const ABOMASNOW    ; d6
	const TREECKO      ; d7
	const GROVYLE      ; d8
	const SCEPTILE     ; d9
	const DELIBIRD     ; da
	const SMOOCHUM     ; db
	const JYNX         ; dc
	const SNORUNT      ; dd
	const GLALIE       ; de
	const FROSLASS     ; df
	const SWINUB       ; e0
	const PILOSWINE    ; e1
	const MAMOSWINE    ; e2
	const SNEASEL      ; e3
	const WEAVILE      ; e4
	const SNEASLER     ; e5
	const CRABOMINABLE ; e6
	const DONDOZO      ; e7
	const CYCLIZAR     ; e8
	const SKARMORY     ; e9
	const TORTERRA     ; ea
	const CHANDELURE   ; eb
	const MIMIKYU      ; ec
	const DIGLETT_A    ; ed
	const DUGTRIO_A    ; ee
	const VOLTORB_H    ; ef
	const ELECTRODE_H  ; f0
	const GROWLITHE_H  ; f1
	const ARCANINE_H   ; f2
	const EXEGGCUTE    ; f3
	const EXEGGUTOR    ; f4
	const NIDORAN_F    ; f5
	const NIDORINA     ; f6
	const NIDOQUEEN    ; f7
	const NIDORAN_M    ; f8
	const NIDORINO     ; f9
	const NIDOKING     ; fa
	const LUCARIO      ; fb
	const ARON         ; fc
	const LAIRON       ; fd
	const AGGRON       ; fe
	const AEGISLASH    ; ff
	const MISDREAVUS   ; 100
	const MISMAGIUS    ; 101
	const CHANSEY      ; 102
	const BLISSEY      ; 103
	const ROWLET       ; 104
	const DARTRIX      ; 105
	const DECIDUEYE    ; 106
	const LITTEN       ; 107
	const TORRACAT     ; 108
	const INCINEROAR   ; 109
	const POPPLIO      ; 10a
	const BRIONNE      ; 10b
	const PRIMARINA    ; 10c
	const EXPLOUD      ; 10d
	const SNORLAX      ; 10e
	const HAXORUS      ; 10f
	const DRATINI      ; 110
	const DRAGONAIR    ; 111
	const DRAGONITE    ; 112
	const LARVITAR     ; 113
	const PUPITAR      ; 114
	const TYRANITAR    ; 115
	const BAGON        ; 116
	const SHELGON      ; 117
	const SALAMENCE    ; 118
	const BELDUM       ; 119
	const METANG       ; 11a
	const METAGROSS    ; 11b
	const HYDREIGON    ; 11c
	const GOODRA       ; 11d
	const DRAGAPULT    ; 11e
	const BAXCALIBUR   ; 11f
	const PORYGON      ; 120
	const PORYGON2     ; 121
	const PORYGONZ     ; 122
	const OMANYTE      ; 123
	const OMASTAR      ; 124
	const LILEEP       ; 125
	const CRADILY      ; 126
	const AERODACTYL   ; 127
	const DURALUDON    ; 128
	const ROTOM        ; 129
	const ABSOL        ; 12a
	const GHOLDENGO    ; 12b
	const VOLCANION    ; 12c
	const DARKRAI      ; 12d
	const MELMETAL     ; 12e
	const ARTICUNO     ; 12f
	const ZAPDOS       ; 130
	const MOLTRES      ; 131
	const LUGIA        ; 132
	const RAIKOU       ; 133
	const ENTEI        ; 134
	const SUICUNE      ; 135
	const HO_OH        ; 136
	const LATIAS       ; 137
	const LATIOS       ; 138
	const KYOGRE       ; 139
	const GROUDON      ; 13a
	const RAYQUAZA     ; 13b
	const UNOWN        ; 13c
	const NOWN         ; 13d
	const JIRACHI      ; 13e
	const CELEBI       ; 13f
	const DITTO        ; 140
	const MEW          ; 141
	const MEWTWO       ; 142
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
