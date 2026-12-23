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

	; first 167 pokemon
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
	const GABITE       ; 67
	const GARCHOMP     ; 68
	const ONIX         ; 69
	const STEELIX      ; 6a
	const DODUO        ; 6b
	const DODRIO       ; 6c
	const PONYTA       ; 6d
	const RAPIDASH     ; 6e
	const SLOWPOKE     ; 6f
	const SLOWBRO      ; 70
	const SLOWKING     ; 71
	const SHROOMISH    ; 72
	const BRELOOM      ; 73
	const FOONGUS      ; 74
	const AMOONGUSS    ; 75
	const VENIPEDE     ; 76
	const WHIRLIPEDE   ; 77
	const SCOLIPEDE    ; 78
	const LARVESTA     ; 79
	const VOLCARONA    ; 7a
	const SCYTHER      ; 7b
	const SCIZOR       ; 7c
	const KLEAVOR      ; 7d
	const MANKEY       ; 7e
	const PRIMEAPE     ; 7f
	const ANNIHILAPE   ; 80
	const FERROSEED    ; 81
	const FERROTHORN   ; 82
	const HERACROSS    ; 83
	const ROSELIA      ; 84
	const ROSERADE     ; 85
	const ABRA         ; 86
	const KADABRA      ; 87
	const ALAKAZAM     ; 88
	const MEOWTH       ; 89
	const PERSIAN      ; 8a
	const SNUBBULL     ; 8b
	const GRANBULL     ; 8c
	const DROWZEE      ; 8d
	const HYPNO        ; 8e
	const MR__MIME     ; 8f
	const VULPIX       ; 90
	const NINETALES    ; 91
	const VULPIX_A     ; 92
	const NINETALES_A  ; 93
	const BULBASAUR    ; 94
	const IVYSAUR      ; 95
	const VENUSAUR     ; 96
	const SUDOWOODO    ; 97
	const KOFFING      ; 98
	const WEEZING      ; 99
	const GRIMER       ; 9a
	const MUK          ; 9b
	const MAGBY        ; 9c
	const MAGMAR       ; 9d
	const MAGMORTAR    ; 9e
	const SABLEYE      ; 9f
	const CHARMANDER   ; a0
	const CHARMELEON   ; a1
	const CHARIZARD    ; a2
	const MILTANK      ; a3
	const TAUROS       ; a4
	const TORCHIC      ; a5
	const COMBUSKEN    ; a6
	const BLAZIKEN     ; a7

	; second 151 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; a8
	const SHELLDER     ; a9
	const CLOYSTER     ; aa
	const STARYU       ; ab
	const STARMIE      ; ac
	const VIKAVOLT     ; ad
	const ELEKID       ; ae
	const ELECTABUZZ   ; af
	const ELECTIVIRE   ; b0
	const DUSKULL      ; b1
	const DUSCLOPS     ; b2
	const DUSKNOIR     ; b3
	const MAGNEMITE    ; b4
	const MAGNETON     ; b5
	const MAGNEZONE    ; b6
	const EELEKTROSS   ; b7
	const SHUCKLE      ; b8
	const CORSOLA      ; b9
	const CHINCHOU     ; ba
	const LANTURN      ; bb
	const TENTACOOL    ; bc
	const TENTACRUEL   ; bd
	const HORSEA       ; be
	const SEADRA       ; bf
	const KINGDRA      ; c0
	const DHELMISE     ; c1
	const DRAGALGE     ; c2
	const CLEFFA       ; c3
	const CLEFAIRY     ; c4
	const CLEFABLE     ; c5
	const SOLROCK      ; c6
	const LUNATONE     ; c7
	const SQUIRTLE     ; c8
	const WARTORTLE    ; c9
	const BLASTOISE    ; ca
	const MURKROW      ; cb
	const HONCHKROW    ; cc
	const MUDKIP       ; cd
	const MARSHTOMP    ; ce
	const SWAMPERT     ; cf
	const JUMPLUFF     ; d0
	const SNOVER       ; d1
	const ABOMASNOW    ; d2
	const TREECKO      ; d3
	const GROVYLE      ; d4
	const SCEPTILE     ; d5
	const DELIBIRD     ; d6
	const SMOOCHUM     ; d7
	const JYNX         ; d8
	const SNORUNT      ; d9
	const GLALIE       ; da
	const FROSLASS     ; db
	const SWINUB       ; dc
	const PILOSWINE    ; dd
	const MAMOSWINE    ; de
	const SNEASEL      ; df
	const WEAVILE      ; e0
	const SNEASLER     ; e1
	const CRABOMINABLE ; e2
	const DONDOZO      ; e3
	const CYCLIZAR     ; e4
	const SKARMORY     ; e5
	const TORTERRA     ; e6
	const CHANDELURE   ; e7
	const MIMIKYU      ; e8
	const DIGLETT_A    ; e9
	const DUGTRIO_A    ; ea
	const VOLTORB_H    ; eb
	const ELECTRODE_H  ; ec
	const GROWLITHE_H  ; ed
	const ARCANINE_H   ; ee
	const EXEGGCUTE    ; ef
	const EXEGGUTOR    ; f0
	const NIDORAN_F    ; f1
	const NIDORINA     ; f2
	const NIDOQUEEN    ; f3
	const NIDORAN_M    ; f4
	const NIDORINO     ; f5
	const NIDOKING     ; f6
	const LUCARIO      ; f7
	const ARON         ; f8
	const LAIRON       ; f9
	const AGGRON       ; fa
	const AEGISLASH    ; fb
	const MISDREAVUS   ; fc
	const MISMAGIUS    ; fd
	const CHANSEY      ; fe
	const BLISSEY      ; ff
	const ROWLET       ; 100
	const DARTRIX      ; 101
	const DECIDUEYE    ; 102
	const LITTEN       ; 103
	const TORRACAT     ; 104
	const INCINEROAR   ; 105
	const POPPLIO      ; 106
	const BRIONNE      ; 107
	const PRIMARINA    ; 108
	const EXPLOUD      ; 109
	const SNORLAX      ; 10a
	const HAXORUS      ; 10b
	const DRATINI      ; 10c
	const DRAGONAIR    ; 10d
	const DRAGONITE    ; 10e
	const LARVITAR     ; 10f
	const PUPITAR      ; 110
	const TYRANITAR    ; 111
	const BAGON        ; 112
	const SHELGON      ; 113
	const SALAMENCE    ; 114
	const BELDUM       ; 115
	const METANG       ; 116
	const METAGROSS    ; 117
	const HYDREIGON    ; 118
	const GOODRA       ; 119
	const DRAGAPULT    ; 11a
	const BAXCALIBUR   ; 11b
	const PORYGON      ; 11c
	const PORYGON2     ; 11d
	const PORYGONZ     ; 11e
	const OMANYTE      ; 11f
	const OMASTAR      ; 120
	const LILEEP       ; 121
	const CRADILY      ; 122
	const AERODACTYL   ; 123
	const DURALUDON    ; 124
	const ROTOM        ; 125
	const ABSOL        ; 126
	const GHOLDENGO    ; 127
	const VOLCANION    ; 128
	const DARKRAI      ; 129
	const MELMETAL     ; 12a
	const ARTICUNO     ; 12b
	const ZAPDOS       ; 12c
	const MOLTRES      ; 12d
	const LUGIA        ; 12e
	const RAIKOU       ; 12f
	const ENTEI        ; 130
	const SUICUNE      ; 131
	const HO_OH        ; 132
	const LATIAS       ; 133
	const LATIOS       ; 134
	const KYOGRE       ; 135
	const GROUDON      ; 136
	const RAYQUAZA     ; 137
	const UNOWN        ; 138
	const NOWN         ; 139
	const JIRACHI      ; 13a
	const CELEBI       ; 13b
	const DITTO        ; 13c
	const MEW          ; 13d
	const MEWTWO       ; 13e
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
