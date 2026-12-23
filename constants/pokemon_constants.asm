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

	; first 168 pokemon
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
	const DODUO        ; 6c
	const DODRIO       ; 6d
	const PONYTA       ; 6e
	const RAPIDASH     ; 6f
	const SLOWPOKE     ; 70
	const SLOWBRO      ; 71
	const SLOWKING     ; 72
	const SHROOMISH    ; 73
	const BRELOOM      ; 74
	const FOONGUS      ; 75
	const AMOONGUSS    ; 76
	const VENIPEDE     ; 77
	const WHIRLIPEDE   ; 78
	const SCOLIPEDE    ; 79
	const LARVESTA     ; 7a
	const VOLCARONA    ; 7b
	const SCYTHER      ; 7c
	const SCIZOR       ; 7d
	const KLEAVOR      ; 7e
	const MANKEY       ; 7f
	const PRIMEAPE     ; 80
	const ANNIHILAPE   ; 81
	const FERROSEED    ; 82
	const FERROTHORN   ; 83
	const HERACROSS    ; 84
	const ROSELIA      ; 85
	const ROSERADE     ; 86
	const ABRA         ; 87
	const KADABRA      ; 88
	const ALAKAZAM     ; 89
	const MEOWTH       ; 8a
	const PERSIAN      ; 8b
	const SNUBBULL     ; 8c
	const GRANBULL     ; 8d
	const DROWZEE      ; 8e
	const HYPNO        ; 8f
	const MR__MIME     ; 90
	const VULPIX       ; 91
	const NINETALES    ; 92
	const VULPIX_A     ; 93
	const NINETALES_A  ; 94
	const BULBASAUR    ; 95
	const IVYSAUR      ; 96
	const VENUSAUR     ; 97
	const SUDOWOODO    ; 98
	const KOFFING      ; 99
	const WEEZING      ; 9a
	const GRIMER       ; 9b
	const MUK          ; 9c
	const MAGBY        ; 9d
	const MAGMAR       ; 9e
	const MAGMORTAR    ; 9f
	const SABLEYE      ; a0
	const CHARMANDER   ; a1
	const CHARMELEON   ; a2
	const CHARIZARD    ; a3
	const MILTANK      ; a4
	const TAUROS       ; a5
	const TORCHIC      ; a6
	const COMBUSKEN    ; a7
	const BLAZIKEN     ; a8

	; second 151 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; a9
	const SHELLDER     ; aa
	const CLOYSTER     ; ab
	const STARYU       ; ac
	const STARMIE      ; ad
	const VIKAVOLT     ; ae
	const ELEKID       ; af
	const ELECTABUZZ   ; b0
	const ELECTIVIRE   ; b1
	const DUSKULL      ; b2
	const DUSCLOPS     ; b3
	const DUSKNOIR     ; b4
	const MAGNEMITE    ; b5
	const MAGNETON     ; b6
	const MAGNEZONE    ; b7
	const EELEKTROSS   ; b8
	const SHUCKLE      ; b9
	const CORSOLA      ; ba
	const CHINCHOU     ; bb
	const LANTURN      ; bc
	const TENTACOOL    ; bd
	const TENTACRUEL   ; be
	const HORSEA       ; bf
	const SEADRA       ; c0
	const KINGDRA      ; c1
	const DHELMISE     ; c2
	const DRAGALGE     ; c3
	const CLEFFA       ; c4
	const CLEFAIRY     ; c5
	const CLEFABLE     ; c6
	const SOLROCK      ; c7
	const LUNATONE     ; c8
	const SQUIRTLE     ; c9
	const WARTORTLE    ; ca
	const BLASTOISE    ; cb
	const MURKROW      ; cc
	const HONCHKROW    ; cd
	const MUDKIP       ; ce
	const MARSHTOMP    ; cf
	const SWAMPERT     ; d0
	const JUMPLUFF     ; d1
	const SNOVER       ; d2
	const ABOMASNOW    ; d3
	const TREECKO      ; d4
	const GROVYLE      ; d5
	const SCEPTILE     ; d6
	const DELIBIRD     ; d7
	const SMOOCHUM     ; d8
	const JYNX         ; d9
	const SNORUNT      ; da
	const GLALIE       ; db
	const FROSLASS     ; dc
	const SWINUB       ; dd
	const PILOSWINE    ; de
	const MAMOSWINE    ; df
	const SNEASEL      ; e0
	const WEAVILE      ; e1
	const SNEASLER     ; e2
	const CRABOMINABLE ; e3
	const DONDOZO      ; e4
	const CYCLIZAR     ; e5
	const SKARMORY     ; e6
	const TORTERRA     ; e7
	const CHANDELURE   ; e8
	const MIMIKYU      ; e9
	const DIGLETT_A    ; ea
	const DUGTRIO_A    ; eb
	const VOLTORB_H    ; ec
	const ELECTRODE_H  ; ed
	const GROWLITHE_H  ; ee
	const ARCANINE_H   ; ef
	const EXEGGCUTE    ; f0
	const EXEGGUTOR    ; f1
	const NIDORAN_F    ; f2
	const NIDORINA     ; f3
	const NIDOQUEEN    ; f4
	const NIDORAN_M    ; f5
	const NIDORINO     ; f6
	const NIDOKING     ; f7
	const LUCARIO      ; f8
	const ARON         ; f9
	const LAIRON       ; fa
	const AGGRON       ; fb
	const AEGISLASH    ; fc
	const MISDREAVUS   ; fd
	const MISMAGIUS    ; fe
	const CHANSEY      ; ff
	const BLISSEY      ; 100
	const ROWLET       ; 101
	const DARTRIX      ; 102
	const DECIDUEYE    ; 103
	const LITTEN       ; 104
	const TORRACAT     ; 105
	const INCINEROAR   ; 106
	const POPPLIO      ; 107
	const BRIONNE      ; 108
	const PRIMARINA    ; 109
	const EXPLOUD      ; 10a
	const SNORLAX      ; 10b
	const HAXORUS      ; 10c
	const DRATINI      ; 10d
	const DRAGONAIR    ; 10e
	const DRAGONITE    ; 10f
	const LARVITAR     ; 110
	const PUPITAR      ; 111
	const TYRANITAR    ; 112
	const BAGON        ; 113
	const SHELGON      ; 114
	const SALAMENCE    ; 115
	const BELDUM       ; 116
	const METANG       ; 117
	const METAGROSS    ; 118
	const HYDREIGON    ; 119
	const GOODRA       ; 11a
	const DRAGAPULT    ; 11b
	const BAXCALIBUR   ; 11c
	const PORYGON      ; 11d
	const PORYGON2     ; 11e
	const PORYGONZ     ; 11f
	const OMANYTE      ; 120
	const OMASTAR      ; 121
	const LILEEP       ; 122
	const CRADILY      ; 123
	const AERODACTYL   ; 124
	const DURALUDON    ; 125
	const ROTOM        ; 126
	const ABSOL        ; 127
	const GHOLDENGO    ; 128
	const VOLCANION    ; 129
	const DARKRAI      ; 12a
	const MELMETAL     ; 12b
	const ARTICUNO     ; 12c
	const ZAPDOS       ; 12d
	const MOLTRES      ; 12e
	const LUGIA        ; 12f
	const RAIKOU       ; 130
	const ENTEI        ; 131
	const SUICUNE      ; 132
	const HO_OH        ; 133
	const LATIAS       ; 134
	const LATIOS       ; 135
	const KYOGRE       ; 136
	const GROUDON      ; 137
	const RAYQUAZA     ; 138
	const UNOWN        ; 139
	const NOWN         ; 13a
	const JIRACHI      ; 13b
	const CELEBI       ; 13c
	const DITTO        ; 13d
	const MEW          ; 13e
	const MEWTWO       ; 13f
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
