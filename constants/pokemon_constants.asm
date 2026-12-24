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

	; first 170 pokemon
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
	const FOONGUS      ; 77
	const AMOONGUSS    ; 78
	const VENIPEDE     ; 79
	const WHIRLIPEDE   ; 7a
	const SCOLIPEDE    ; 7b
	const LARVESTA     ; 7c
	const VOLCARONA    ; 7d
	const SCYTHER      ; 7e
	const SCIZOR       ; 7f
	const KLEAVOR      ; 80
	const MANKEY       ; 81
	const PRIMEAPE     ; 82
	const ANNIHILAPE   ; 83
	const FERROSEED    ; 84
	const FERROTHORN   ; 85
	const HERACROSS    ; 86
	const ROSELIA      ; 87
	const ROSERADE     ; 88
	const ABRA         ; 89
	const KADABRA      ; 8a
	const ALAKAZAM     ; 8b
	const MEOWTH       ; 8c
	const PERSIAN      ; 8d
	const SNUBBULL     ; 8e
	const GRANBULL     ; 8f
	const DROWZEE      ; 90
	const HYPNO        ; 91
	const MR__MIME     ; 92
	const VULPIX       ; 93
	const NINETALES    ; 94
	const VULPIX_A     ; 95
	const NINETALES_A  ; 96
	const BULBASAUR    ; 97
	const IVYSAUR      ; 98
	const VENUSAUR     ; 99
	const SUDOWOODO    ; 9a
	const KOFFING      ; 9b
	const WEEZING      ; 9c
	const GRIMER       ; 9d
	const MUK          ; 9e
	const MAGBY        ; 9f
	const MAGMAR       ; a0
	const MAGMORTAR    ; a1
	const SABLEYE      ; a2
	const CHARMANDER   ; a3
	const CHARMELEON   ; a4
	const CHARIZARD    ; a5
	const MILTANK      ; a6
	const TAUROS       ; a7
	const TORCHIC      ; a8
	const COMBUSKEN    ; a9
	const BLAZIKEN     ; aa

	; second 151 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; ab
	const SHELLDER     ; ac
	const CLOYSTER     ; ad
	const STARYU       ; ae
	const STARMIE      ; af
	const VIKAVOLT     ; b0
	const ELEKID       ; b1
	const ELECTABUZZ   ; b2
	const ELECTIVIRE   ; b3
	const DUSKULL      ; b4
	const DUSCLOPS     ; b5
	const DUSKNOIR     ; b6
	const MAGNEMITE    ; b7
	const MAGNETON     ; b8
	const MAGNEZONE    ; b9
	const EELEKTROSS   ; ba
	const SHUCKLE      ; bb
	const CORSOLA      ; bc
	const CHINCHOU     ; bd
	const LANTURN      ; be
	const TENTACOOL    ; bf
	const TENTACRUEL   ; c0
	const HORSEA       ; c1
	const SEADRA       ; c2
	const KINGDRA      ; c3
	const DHELMISE     ; c4
	const DRAGALGE     ; c5
	const CLEFFA       ; c6
	const CLEFAIRY     ; c7
	const CLEFABLE     ; c8
	const SOLROCK      ; c9
	const LUNATONE     ; ca
	const SQUIRTLE     ; cb
	const WARTORTLE    ; cc
	const BLASTOISE    ; cd
	const MURKROW      ; ce
	const HONCHKROW    ; cf
	const MUDKIP       ; d0
	const MARSHTOMP    ; d1
	const SWAMPERT     ; d2
	const JUMPLUFF     ; d3
	const SNOVER       ; d4
	const ABOMASNOW    ; d5
	const TREECKO      ; d6
	const GROVYLE      ; d7
	const SCEPTILE     ; d8
	const DELIBIRD     ; d9
	const SMOOCHUM     ; da
	const JYNX         ; db
	const SNORUNT      ; dc
	const GLALIE       ; dd
	const FROSLASS     ; de
	const SWINUB       ; df
	const PILOSWINE    ; e0
	const MAMOSWINE    ; e1
	const SNEASEL      ; e2
	const WEAVILE      ; e3
	const SNEASLER     ; e4
	const CRABOMINABLE ; e5
	const DONDOZO      ; e6
	const CYCLIZAR     ; e7
	const SKARMORY     ; e8
	const TORTERRA     ; e9
	const CHANDELURE   ; ea
	const MIMIKYU      ; eb
	const DIGLETT_A    ; ec
	const DUGTRIO_A    ; ed
	const VOLTORB_H    ; ee
	const ELECTRODE_H  ; ef
	const GROWLITHE_H  ; f0
	const ARCANINE_H   ; f1
	const EXEGGCUTE    ; f2
	const EXEGGUTOR    ; f3
	const NIDORAN_F    ; f4
	const NIDORINA     ; f5
	const NIDOQUEEN    ; f6
	const NIDORAN_M    ; f7
	const NIDORINO     ; f8
	const NIDOKING     ; f9
	const LUCARIO      ; fa
	const ARON         ; fb
	const LAIRON       ; fc
	const AGGRON       ; fd
	const AEGISLASH    ; fe
	const MISDREAVUS   ; ff
	const MISMAGIUS    ; 100
	const CHANSEY      ; 101
	const BLISSEY      ; 102
	const ROWLET       ; 103
	const DARTRIX      ; 104
	const DECIDUEYE    ; 105
	const LITTEN       ; 106
	const TORRACAT     ; 107
	const INCINEROAR   ; 108
	const POPPLIO      ; 109
	const BRIONNE      ; 10a
	const PRIMARINA    ; 10b
	const EXPLOUD      ; 10c
	const SNORLAX      ; 10d
	const HAXORUS      ; 10e
	const DRATINI      ; 10f
	const DRAGONAIR    ; 110
	const DRAGONITE    ; 111
	const LARVITAR     ; 112
	const PUPITAR      ; 113
	const TYRANITAR    ; 114
	const BAGON        ; 115
	const SHELGON      ; 116
	const SALAMENCE    ; 117
	const BELDUM       ; 118
	const METANG       ; 119
	const METAGROSS    ; 11a
	const HYDREIGON    ; 11b
	const GOODRA       ; 11c
	const DRAGAPULT    ; 11d
	const BAXCALIBUR   ; 11e
	const PORYGON      ; 11f
	const PORYGON2     ; 120
	const PORYGONZ     ; 121
	const OMANYTE      ; 122
	const OMASTAR      ; 123
	const LILEEP       ; 124
	const CRADILY      ; 125
	const AERODACTYL   ; 126
	const DURALUDON    ; 127
	const ROTOM        ; 128
	const ABSOL        ; 129
	const GHOLDENGO    ; 12a
	const VOLCANION    ; 12b
	const DARKRAI      ; 12c
	const MELMETAL     ; 12d
	const ARTICUNO     ; 12e
	const ZAPDOS       ; 12f
	const MOLTRES      ; 130
	const LUGIA        ; 131
	const RAIKOU       ; 132
	const ENTEI        ; 133
	const SUICUNE      ; 134
	const HO_OH        ; 135
	const LATIAS       ; 136
	const LATIOS       ; 137
	const KYOGRE       ; 138
	const GROUDON      ; 139
	const RAYQUAZA     ; 13a
	const UNOWN        ; 13b
	const NOWN         ; 13c
	const JIRACHI      ; 13d
	const CELEBI       ; 13e
	const DITTO        ; 13f
	const MEW          ; 140
	const MEWTWO       ; 141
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
