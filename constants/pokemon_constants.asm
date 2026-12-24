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

	; first 172 pokemon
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
	const TANGELA      ; 77
	const TANGROWTH    ; 78
	const FOONGUS      ; 79
	const AMOONGUSS    ; 7a
	const VENIPEDE     ; 7b
	const WHIRLIPEDE   ; 7c
	const SCOLIPEDE    ; 7d
	const LARVESTA     ; 7e
	const VOLCARONA    ; 7f
	const SCYTHER      ; 80
	const SCIZOR       ; 81
	const KLEAVOR      ; 82
	const MANKEY       ; 83
	const PRIMEAPE     ; 84
	const ANNIHILAPE   ; 85
	const FERROSEED    ; 86
	const FERROTHORN   ; 87
	const HERACROSS    ; 88
	const ROSELIA      ; 89
	const ROSERADE     ; 8a
	const ABRA         ; 8b
	const KADABRA      ; 8c
	const ALAKAZAM     ; 8d
	const MEOWTH       ; 8e
	const PERSIAN      ; 8f
	const SNUBBULL     ; 90
	const GRANBULL     ; 91
	const DROWZEE      ; 92
	const HYPNO        ; 93
	const MR__MIME     ; 94
	const VULPIX       ; 95
	const NINETALES    ; 96
	const VULPIX_A     ; 97
	const NINETALES_A  ; 98
	const BULBASAUR    ; 99
	const IVYSAUR      ; 9a
	const VENUSAUR     ; 9b
	const SUDOWOODO    ; 9c
	const KOFFING      ; 9d
	const WEEZING      ; 9e
	const GRIMER       ; 9f
	const MUK          ; a0
	const MAGBY        ; a1
	const MAGMAR       ; a2
	const MAGMORTAR    ; a3
	const SABLEYE      ; a4
	const CHARMANDER   ; a5
	const CHARMELEON   ; a6
	const CHARIZARD    ; a7
	const MILTANK      ; a8
	const TAUROS       ; a9
	const TORCHIC      ; aa
	const COMBUSKEN    ; ab
	const BLAZIKEN     ; ac

	; second 153 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; ad
	const SHELLDER     ; ae
	const CLOYSTER     ; af
	const STARYU       ; b0
	const STARMIE      ; b1
	const VIKAVOLT     ; b2
	const ELEKID       ; b3
	const ELECTABUZZ   ; b4
	const ELECTIVIRE   ; b5
	const DUSKULL      ; b6
	const DUSCLOPS     ; b7
	const DUSKNOIR     ; b8
	const MAGNEMITE    ; b9
	const MAGNETON     ; ba
	const MAGNEZONE    ; bb
	const EELEKTROSS   ; bc
	const SHUCKLE      ; bd
	const CORSOLA      ; be
	const CHINCHOU     ; bf
	const LANTURN      ; c0
	const TENTACOOL    ; c1
	const TENTACRUEL   ; c2
	const HORSEA       ; c3
	const SEADRA       ; c4
	const KINGDRA      ; c5
	const DHELMISE     ; c6
	const DRAGALGE     ; c7
	const CLEFFA       ; c8
	const CLEFAIRY     ; c9
	const CLEFABLE     ; ca
	const SOLROCK      ; cb
	const LUNATONE     ; cc
	const SQUIRTLE     ; cd
	const WARTORTLE    ; ce
	const BLASTOISE    ; cf
	const MURKROW      ; d0
	const HONCHKROW    ; d1
	const MUDKIP       ; d2
	const MARSHTOMP    ; d3
	const SWAMPERT     ; d4
	const JUMPLUFF     ; d5
	const SNOVER       ; d6
	const ABOMASNOW    ; d7
	const TREECKO      ; d8
	const GROVYLE      ; d9
	const SCEPTILE     ; da
	const DELIBIRD     ; db
	const SMOOCHUM     ; dc
	const JYNX         ; dd
	const SNORUNT      ; de
	const GLALIE       ; df
	const FROSLASS     ; e0
	const SWINUB       ; e1
	const PILOSWINE    ; e2
	const MAMOSWINE    ; e3
	const SNEASEL      ; e4
	const WEAVILE      ; e5
	const SNEASLER     ; e6
	const CRABOMINABLE ; e7
	const DONDOZO      ; e8
	const CYCLIZAR     ; e9
	const SKARMORY     ; ea
	const TORTERRA     ; eb
	const CHANDELURE   ; ec
	const MIMIKYU      ; ed
	const DIGLETT_A    ; ee
	const DUGTRIO_A    ; ef
	const GRAVELER_A   ; f0
	const GOLEM_A      ; f1
	const VOLTORB_H    ; f2
	const ELECTRODE_H  ; f3
	const GROWLITHE_H  ; f4
	const ARCANINE_H   ; f5
	const EXEGGCUTE    ; f6
	const EXEGGUTOR    ; f7
	const NIDORAN_F    ; f8
	const NIDORINA     ; f9
	const NIDOQUEEN    ; fa
	const NIDORAN_M    ; fb
	const NIDORINO     ; fc
	const NIDOKING     ; fd
	const LUCARIO      ; fe
	const ARON         ; ff
	const LAIRON       ; 100
	const AGGRON       ; 101
	const AEGISLASH    ; 102
	const MISDREAVUS   ; 103
	const MISMAGIUS    ; 104
	const CHANSEY      ; 105
	const BLISSEY      ; 106
	const ROWLET       ; 107
	const DARTRIX      ; 108
	const DECIDUEYE    ; 109
	const LITTEN       ; 10a
	const TORRACAT     ; 10b
	const INCINEROAR   ; 10c
	const POPPLIO      ; 10d
	const BRIONNE      ; 10e
	const PRIMARINA    ; 10f
	const EXPLOUD      ; 110
	const SNORLAX      ; 111
	const HAXORUS      ; 112
	const DRATINI      ; 113
	const DRAGONAIR    ; 114
	const DRAGONITE    ; 115
	const LARVITAR     ; 116
	const PUPITAR      ; 117
	const TYRANITAR    ; 118
	const BAGON        ; 119
	const SHELGON      ; 11a
	const SALAMENCE    ; 11b
	const BELDUM       ; 11c
	const METANG       ; 11d
	const METAGROSS    ; 11e
	const HYDREIGON    ; 11f
	const GOODRA       ; 120
	const DRAGAPULT    ; 121
	const BAXCALIBUR   ; 122
	const PORYGON      ; 123
	const PORYGON2     ; 124
	const PORYGONZ     ; 125
	const OMANYTE      ; 126
	const OMASTAR      ; 127
	const LILEEP       ; 128
	const CRADILY      ; 129
	const AERODACTYL   ; 12a
	const DURALUDON    ; 12b
	const ROTOM        ; 12c
	const ABSOL        ; 12d
	const GHOLDENGO    ; 12e
	const VOLCANION    ; 12f
	const DARKRAI      ; 130
	const MELMETAL     ; 131
	const ARTICUNO     ; 132
	const ZAPDOS       ; 133
	const MOLTRES      ; 134
	const LUGIA        ; 135
	const RAIKOU       ; 136
	const ENTEI        ; 137
	const SUICUNE      ; 138
	const HO_OH        ; 139
	const LATIAS       ; 13a
	const LATIOS       ; 13b
	const KYOGRE       ; 13c
	const GROUDON      ; 13d
	const RAYQUAZA     ; 13e
	const UNOWN        ; 13f
	const NOWN         ; 140
	const JIRACHI      ; 141
	const CELEBI       ; 142
	const DITTO        ; 143
	const MEW          ; 144
	const MEWTWO       ; 145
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
