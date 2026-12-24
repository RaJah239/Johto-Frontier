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

	; first 169 pokemon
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
	const FEAROW       ; 6c
	const DODUO        ; 6d
	const DODRIO       ; 6e
	const PONYTA       ; 6f
	const RAPIDASH     ; 70
	const SLOWPOKE     ; 71
	const SLOWBRO      ; 72
	const SLOWKING     ; 73
	const SHROOMISH    ; 74
	const BRELOOM      ; 75
	const FOONGUS      ; 76
	const AMOONGUSS    ; 77
	const VENIPEDE     ; 78
	const WHIRLIPEDE   ; 79
	const SCOLIPEDE    ; 7a
	const LARVESTA     ; 7b
	const VOLCARONA    ; 7c
	const SCYTHER      ; 7d
	const SCIZOR       ; 7e
	const KLEAVOR      ; 7f
	const MANKEY       ; 80
	const PRIMEAPE     ; 81
	const ANNIHILAPE   ; 82
	const FERROSEED    ; 83
	const FERROTHORN   ; 84
	const HERACROSS    ; 85
	const ROSELIA      ; 86
	const ROSERADE     ; 87
	const ABRA         ; 88
	const KADABRA      ; 89
	const ALAKAZAM     ; 8a
	const MEOWTH       ; 8b
	const PERSIAN      ; 8c
	const SNUBBULL     ; 8d
	const GRANBULL     ; 8e
	const DROWZEE      ; 8f
	const HYPNO        ; 90
	const MR__MIME     ; 91
	const VULPIX       ; 92
	const NINETALES    ; 93
	const VULPIX_A     ; 94
	const NINETALES_A  ; 95
	const BULBASAUR    ; 96
	const IVYSAUR      ; 97
	const VENUSAUR     ; 98
	const SUDOWOODO    ; 99
	const KOFFING      ; 9a
	const WEEZING      ; 9b
	const GRIMER       ; 9c
	const MUK          ; 9d
	const MAGBY        ; 9e
	const MAGMAR       ; 9f
	const MAGMORTAR    ; a0
	const SABLEYE      ; a1
	const CHARMANDER   ; a2
	const CHARMELEON   ; a3
	const CHARIZARD    ; a4
	const MILTANK      ; a5
	const TAUROS       ; a6
	const TORCHIC      ; a7
	const COMBUSKEN    ; a8
	const BLAZIKEN     ; a9

	; second 151 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; aa
	const SHELLDER     ; ab
	const CLOYSTER     ; ac
	const STARYU       ; ad
	const STARMIE      ; ae
	const VIKAVOLT     ; af
	const ELEKID       ; b0
	const ELECTABUZZ   ; b1
	const ELECTIVIRE   ; b2
	const DUSKULL      ; b3
	const DUSCLOPS     ; b4
	const DUSKNOIR     ; b5
	const MAGNEMITE    ; b6
	const MAGNETON     ; b7
	const MAGNEZONE    ; b8
	const EELEKTROSS   ; b9
	const SHUCKLE      ; ba
	const CORSOLA      ; bb
	const CHINCHOU     ; bc
	const LANTURN      ; bd
	const TENTACOOL    ; be
	const TENTACRUEL   ; bf
	const HORSEA       ; c0
	const SEADRA       ; c1
	const KINGDRA      ; c2
	const DHELMISE     ; c3
	const DRAGALGE     ; c4
	const CLEFFA       ; c5
	const CLEFAIRY     ; c6
	const CLEFABLE     ; c7
	const SOLROCK      ; c8
	const LUNATONE     ; c9
	const SQUIRTLE     ; ca
	const WARTORTLE    ; cb
	const BLASTOISE    ; cc
	const MURKROW      ; cd
	const HONCHKROW    ; ce
	const MUDKIP       ; cf
	const MARSHTOMP    ; d0
	const SWAMPERT     ; d1
	const JUMPLUFF     ; d2
	const SNOVER       ; d3
	const ABOMASNOW    ; d4
	const TREECKO      ; d5
	const GROVYLE      ; d6
	const SCEPTILE     ; d7
	const DELIBIRD     ; d8
	const SMOOCHUM     ; d9
	const JYNX         ; da
	const SNORUNT      ; db
	const GLALIE       ; dc
	const FROSLASS     ; dd
	const SWINUB       ; de
	const PILOSWINE    ; df
	const MAMOSWINE    ; e0
	const SNEASEL      ; e1
	const WEAVILE      ; e2
	const SNEASLER     ; e3
	const CRABOMINABLE ; e4
	const DONDOZO      ; e5
	const CYCLIZAR     ; e6
	const SKARMORY     ; e7
	const TORTERRA     ; e8
	const CHANDELURE   ; e9
	const MIMIKYU      ; ea
	const DIGLETT_A    ; eb
	const DUGTRIO_A    ; ec
	const VOLTORB_H    ; ed
	const ELECTRODE_H  ; ee
	const GROWLITHE_H  ; ef
	const ARCANINE_H   ; f0
	const EXEGGCUTE    ; f1
	const EXEGGUTOR    ; f2
	const NIDORAN_F    ; f3
	const NIDORINA     ; f4
	const NIDOQUEEN    ; f5
	const NIDORAN_M    ; f6
	const NIDORINO     ; f7
	const NIDOKING     ; f8
	const LUCARIO      ; f9
	const ARON         ; fa
	const LAIRON       ; fb
	const AGGRON       ; fc
	const AEGISLASH    ; fd
	const MISDREAVUS   ; fe
	const MISMAGIUS    ; ff
	const CHANSEY      ; 100
	const BLISSEY      ; 101
	const ROWLET       ; 102
	const DARTRIX      ; 103
	const DECIDUEYE    ; 104
	const LITTEN       ; 105
	const TORRACAT     ; 106
	const INCINEROAR   ; 107
	const POPPLIO      ; 108
	const BRIONNE      ; 109
	const PRIMARINA    ; 10a
	const EXPLOUD      ; 10b
	const SNORLAX      ; 10c
	const HAXORUS      ; 10d
	const DRATINI      ; 10e
	const DRAGONAIR    ; 10f
	const DRAGONITE    ; 110
	const LARVITAR     ; 111
	const PUPITAR      ; 112
	const TYRANITAR    ; 113
	const BAGON        ; 114
	const SHELGON      ; 115
	const SALAMENCE    ; 116
	const BELDUM       ; 117
	const METANG       ; 118
	const METAGROSS    ; 119
	const HYDREIGON    ; 11a
	const GOODRA       ; 11b
	const DRAGAPULT    ; 11c
	const BAXCALIBUR   ; 11d
	const PORYGON      ; 11e
	const PORYGON2     ; 11f
	const PORYGONZ     ; 120
	const OMANYTE      ; 121
	const OMASTAR      ; 122
	const LILEEP       ; 123
	const CRADILY      ; 124
	const AERODACTYL   ; 125
	const DURALUDON    ; 126
	const ROTOM        ; 127
	const ABSOL        ; 128
	const GHOLDENGO    ; 129
	const VOLCANION    ; 12a
	const DARKRAI      ; 12b
	const MELMETAL     ; 12c
	const ARTICUNO     ; 12d
	const ZAPDOS       ; 12e
	const MOLTRES      ; 12f
	const LUGIA        ; 130
	const RAIKOU       ; 131
	const ENTEI        ; 132
	const SUICUNE      ; 133
	const HO_OH        ; 134
	const LATIAS       ; 135
	const LATIOS       ; 136
	const KYOGRE       ; 137
	const GROUDON      ; 138
	const RAYQUAZA     ; 139
	const UNOWN        ; 13a
	const NOWN         ; 13b
	const JIRACHI      ; 13c
	const CELEBI       ; 13d
	const DITTO        ; 13e
	const MEW          ; 13f
	const MEWTWO       ; 140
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
