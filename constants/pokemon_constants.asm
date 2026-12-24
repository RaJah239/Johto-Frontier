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

	; first 166 pokemon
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
	const PONYTA_G     ; 72
	const RAPIDASH_G   ; 73
	const SLOWPOKE     ; 74
	const SLOWBRO      ; 75
	const SLOWKING     ; 76
	const SHROOMISH    ; 77
	const BRELOOM      ; 78
	const TANGELA      ; 79
	const TANGROWTH    ; 7a
	const FOONGUS      ; 7b
	const AMOONGUSS    ; 7c
	const VENIPEDE     ; 7d
	const WHIRLIPEDE   ; 7e
	const SCOLIPEDE    ; 7f
	const LARVESTA     ; 80
	const VOLCARONA    ; 81
	const SCYTHER      ; 82
	const SCIZOR       ; 83
	const KLEAVOR      ; 84
	const MANKEY       ; 85
	const PRIMEAPE     ; 86
	const ANNIHILAPE   ; 87
	const FERROSEED    ; 88
	const FERROTHORN   ; 89
	const HERACROSS    ; 8a
	const ROSELIA      ; 8b
	const ROSERADE     ; 8c
	const ABRA         ; 8d
	const KADABRA      ; 8e
	const ALAKAZAM     ; 8f
	const MEOWTH       ; 90
	const PERSIAN      ; 91
	const SNUBBULL     ; 92
	const GRANBULL     ; 93
	const DROWZEE      ; 94
	const HYPNO        ; 95
	const MR__MIME     ; 96
	const VULPIX       ; 97
	const NINETALES    ; 98
	const VULPIX_A     ; 99
	const NINETALES_A  ; 9a
	const BULBASAUR    ; 9b
	const IVYSAUR      ; 9c
	const VENUSAUR     ; 9d
	const SUDOWOODO    ; 9e
	const KOFFING      ; 9f
	const WEEZING      ; a0
	const GRIMER       ; a1
	const MUK          ; a2
	const MAGBY        ; a3
	const MAGMAR       ; a4
	const MAGMORTAR    ; a5
	const SABLEYE      ; a6

	; second 162 pokemon
DEF JOHTO_POKEMON EQU const_value
	const CHARMANDER   ; a7
	const CHARMELEON   ; a8
	const CHARIZARD    ; a9
	const MILTANK      ; aa
	const TAUROS       ; ab
	const TORCHIC      ; ac
	const COMBUSKEN    ; ad
	const BLAZIKEN     ; ae
	const LAPRAS       ; af
	const SHELLDER     ; b0
	const CLOYSTER     ; b1
	const STARYU       ; b2
	const STARMIE      ; b3
	const VIKAVOLT     ; b4
	const ELEKID       ; b5
	const ELECTABUZZ   ; b6
	const ELECTIVIRE   ; b7
	const DUSKULL      ; b8
	const DUSCLOPS     ; b9
	const DUSKNOIR     ; ba
	const MAGNEMITE    ; bb
	const MAGNETON     ; bc
	const MAGNEZONE    ; bd
	const EELEKTROSS   ; be
	const SHUCKLE      ; bf
	const CORSOLA      ; c0
	const CHINCHOU     ; c1
	const LANTURN      ; c2
	const TENTACOOL    ; c3
	const TENTACRUEL   ; c4
	const HORSEA       ; c5
	const SEADRA       ; c6
	const KINGDRA      ; c7
	const DHELMISE     ; c8
	const DRAGALGE     ; c9
	const CLEFFA       ; ca
	const CLEFAIRY     ; cb
	const CLEFABLE     ; cc
	const SOLROCK      ; cd
	const LUNATONE     ; ce
	const SQUIRTLE     ; cf
	const WARTORTLE    ; d0
	const BLASTOISE    ; d1
	const MURKROW      ; d2
	const HONCHKROW    ; d3
	const MUDKIP       ; d4
	const MARSHTOMP    ; d5
	const SWAMPERT     ; d6
	const JUMPLUFF     ; d7
	const SNOVER       ; d8
	const ABOMASNOW    ; d9
	const TREECKO      ; da
	const GROVYLE      ; db
	const SCEPTILE     ; dc
	const DELIBIRD     ; dd
	const SMOOCHUM     ; de
	const JYNX         ; df
	const SNORUNT      ; e0
	const GLALIE       ; e1
	const FROSLASS     ; e2
	const SWINUB       ; e3
	const PILOSWINE    ; e4
	const MAMOSWINE    ; e5
	const SNEASEL      ; e6
	const WEAVILE      ; e7
	const SNEASLER     ; e8
	const CRABOMINABLE ; e9
	const DONDOZO      ; ea
	const CYCLIZAR     ; eb
	const SKARMORY     ; ec
	const TORTERRA     ; ed
	const CHANDELURE   ; ee
	const MIMIKYU      ; ef
	const DIGLETT_A    ; f0
	const DUGTRIO_A    ; f1
	const GEODUDE_A    ; f2
	const GRAVELER_A   ; f3
	const GOLEM_A      ; f4
	const VOLTORB_H    ; f5
	const ELECTRODE_H  ; f6
	const GROWLITHE_H  ; f7
	const ARCANINE_H   ; f8
	const EXEGGCUTE    ; f9
	const EXEGGUTOR    ; fa
	const NIDORAN_F    ; fb
	const NIDORINA     ; fc
	const NIDOQUEEN    ; fd
	const NIDORAN_M    ; fe
	const NIDORINO     ; ff
	const NIDOKING     ; 100
	const LUCARIO      ; 101
	const ARON         ; 102
	const LAIRON       ; 103
	const AGGRON       ; 104
	const AEGISLASH    ; 105
	const MISDREAVUS   ; 106
	const MISMAGIUS    ; 107
	const CHANSEY      ; 108
	const BLISSEY      ; 109
	const ROWLET       ; 10a
	const DARTRIX      ; 10b
	const DECIDUEYE    ; 10c
	const LITTEN       ; 10d
	const TORRACAT     ; 10e
	const INCINEROAR   ; 10f
	const POPPLIO      ; 110
	const BRIONNE      ; 111
	const PRIMARINA    ; 112
	const EXPLOUD      ; 113
	const SNORLAX      ; 114
	const HAXORUS      ; 115
	const DRATINI      ; 116
	const DRAGONAIR    ; 117
	const DRAGONITE    ; 118
	const LARVITAR     ; 119
	const PUPITAR      ; 11a
	const TYRANITAR    ; 11b
	const BAGON        ; 11c
	const SHELGON      ; 11d
	const SALAMENCE    ; 11e
	const BELDUM       ; 11f
	const METANG       ; 120
	const METAGROSS    ; 121
	const HYDREIGON    ; 122
	const GOODRA       ; 123
	const DRAGAPULT    ; 124
	const BAXCALIBUR   ; 125
	const PORYGON      ; 126
	const PORYGON2     ; 127
	const PORYGONZ     ; 128
	const OMANYTE      ; 129
	const OMASTAR      ; 12a
	const LILEEP       ; 12b
	const CRADILY      ; 12c
	const AERODACTYL   ; 12d
	const DURALUDON    ; 12e
	const ROTOM        ; 12f
	const ABSOL        ; 130
	const GHOLDENGO    ; 131
	const VOLCANION    ; 132
	const DARKRAI      ; 133
	const MELMETAL     ; 134
	const ARTICUNO     ; 135
	const ZAPDOS       ; 136
	const MOLTRES      ; 137
	const LUGIA        ; 138
	const RAIKOU       ; 139
	const ENTEI        ; 13a
	const SUICUNE      ; 13b
	const HO_OH        ; 13c
	const LATIAS       ; 13d
	const LATIOS       ; 13e
	const KYOGRE       ; 13f
	const GROUDON      ; 140
	const RAYQUAZA     ; 141
	const UNOWN        ; 142
	const NOWN         ; 143
	const JIRACHI      ; 144
	const CELEBI       ; 145
	const DITTO        ; 146
	const MEW          ; 147
	const MEWTWO       ; 148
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
