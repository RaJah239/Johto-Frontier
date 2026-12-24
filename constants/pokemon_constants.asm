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

	; first 173 pokemon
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
	const RAPIDASH_G   ; 72
	const SLOWPOKE     ; 73
	const SLOWBRO      ; 74
	const SLOWKING     ; 75
	const SHROOMISH    ; 76
	const BRELOOM      ; 77
	const TANGELA      ; 78
	const TANGROWTH    ; 79
	const FOONGUS      ; 7a
	const AMOONGUSS    ; 7b
	const VENIPEDE     ; 7c
	const WHIRLIPEDE   ; 7d
	const SCOLIPEDE    ; 7e
	const LARVESTA     ; 7f
	const VOLCARONA    ; 80
	const SCYTHER      ; 81
	const SCIZOR       ; 82
	const KLEAVOR      ; 83
	const MANKEY       ; 84
	const PRIMEAPE     ; 85
	const ANNIHILAPE   ; 86
	const FERROSEED    ; 87
	const FERROTHORN   ; 88
	const HERACROSS    ; 89
	const ROSELIA      ; 8a
	const ROSERADE     ; 8b
	const ABRA         ; 8c
	const KADABRA      ; 8d
	const ALAKAZAM     ; 8e
	const MEOWTH       ; 8f
	const PERSIAN      ; 90
	const SNUBBULL     ; 91
	const GRANBULL     ; 92
	const DROWZEE      ; 93
	const HYPNO        ; 94
	const MR__MIME     ; 95
	const VULPIX       ; 96
	const NINETALES    ; 97
	const VULPIX_A     ; 98
	const NINETALES_A  ; 99
	const BULBASAUR    ; 9a
	const IVYSAUR      ; 9b
	const VENUSAUR     ; 9c
	const SUDOWOODO    ; 9d
	const KOFFING      ; 9e
	const WEEZING      ; 9f
	const GRIMER       ; a0
	const MUK          ; a1
	const MAGBY        ; a2
	const MAGMAR       ; a3
	const MAGMORTAR    ; a4
	const SABLEYE      ; a5
	const CHARMANDER   ; a6
	const CHARMELEON   ; a7
	const CHARIZARD    ; a8
	const MILTANK      ; a9
	const TAUROS       ; aa
	const TORCHIC      ; ab
	const COMBUSKEN    ; ac
	const BLAZIKEN     ; ad

	; second 154 pokemon
DEF JOHTO_POKEMON EQU const_value
	const LAPRAS       ; ae
	const SHELLDER     ; af
	const CLOYSTER     ; b0
	const STARYU       ; b1
	const STARMIE      ; b2
	const VIKAVOLT     ; b3
	const ELEKID       ; b4
	const ELECTABUZZ   ; b5
	const ELECTIVIRE   ; b6
	const DUSKULL      ; b7
	const DUSCLOPS     ; b8
	const DUSKNOIR     ; b9
	const MAGNEMITE    ; ba
	const MAGNETON     ; bb
	const MAGNEZONE    ; bc
	const EELEKTROSS   ; bd
	const SHUCKLE      ; be
	const CORSOLA      ; bf
	const CHINCHOU     ; c0
	const LANTURN      ; c1
	const TENTACOOL    ; c2
	const TENTACRUEL   ; c3
	const HORSEA       ; c4
	const SEADRA       ; c5
	const KINGDRA      ; c6
	const DHELMISE     ; c7
	const DRAGALGE     ; c8
	const CLEFFA       ; c9
	const CLEFAIRY     ; ca
	const CLEFABLE     ; cb
	const SOLROCK      ; cc
	const LUNATONE     ; cd
	const SQUIRTLE     ; ce
	const WARTORTLE    ; cf
	const BLASTOISE    ; d0
	const MURKROW      ; d1
	const HONCHKROW    ; d2
	const MUDKIP       ; d3
	const MARSHTOMP    ; d4
	const SWAMPERT     ; d5
	const JUMPLUFF     ; d6
	const SNOVER       ; d7
	const ABOMASNOW    ; d8
	const TREECKO      ; d9
	const GROVYLE      ; da
	const SCEPTILE     ; db
	const DELIBIRD     ; dc
	const SMOOCHUM     ; dd
	const JYNX         ; de
	const SNORUNT      ; df
	const GLALIE       ; e0
	const FROSLASS     ; e1
	const SWINUB       ; e2
	const PILOSWINE    ; e3
	const MAMOSWINE    ; e4
	const SNEASEL      ; e5
	const WEAVILE      ; e6
	const SNEASLER     ; e7
	const CRABOMINABLE ; e8
	const DONDOZO      ; e9
	const CYCLIZAR     ; ea
	const SKARMORY     ; eb
	const TORTERRA     ; ec
	const CHANDELURE   ; ed
	const MIMIKYU      ; ee
	const DIGLETT_A    ; ef
	const DUGTRIO_A    ; f0
	const GEODUDE_A    ; f1
	const GRAVELER_A   ; f2
	const GOLEM_A      ; f3
	const VOLTORB_H    ; f4
	const ELECTRODE_H  ; f5
	const GROWLITHE_H  ; f6
	const ARCANINE_H   ; f7
	const EXEGGCUTE    ; f8
	const EXEGGUTOR    ; f9
	const NIDORAN_F    ; fa
	const NIDORINA     ; fb
	const NIDOQUEEN    ; fc
	const NIDORAN_M    ; fd
	const NIDORINO     ; fe
	const NIDOKING     ; ff
	const LUCARIO      ; 100
	const ARON         ; 101
	const LAIRON       ; 102
	const AGGRON       ; 103
	const AEGISLASH    ; 104
	const MISDREAVUS   ; 105
	const MISMAGIUS    ; 106
	const CHANSEY      ; 107
	const BLISSEY      ; 108
	const ROWLET       ; 109
	const DARTRIX      ; 10a
	const DECIDUEYE    ; 10b
	const LITTEN       ; 10c
	const TORRACAT     ; 10d
	const INCINEROAR   ; 10e
	const POPPLIO      ; 10f
	const BRIONNE      ; 110
	const PRIMARINA    ; 111
	const EXPLOUD      ; 112
	const SNORLAX      ; 113
	const HAXORUS      ; 114
	const DRATINI      ; 115
	const DRAGONAIR    ; 116
	const DRAGONITE    ; 117
	const LARVITAR     ; 118
	const PUPITAR      ; 119
	const TYRANITAR    ; 11a
	const BAGON        ; 11b
	const SHELGON      ; 11c
	const SALAMENCE    ; 11d
	const BELDUM       ; 11e
	const METANG       ; 11f
	const METAGROSS    ; 120
	const HYDREIGON    ; 121
	const GOODRA       ; 122
	const DRAGAPULT    ; 123
	const BAXCALIBUR   ; 124
	const PORYGON      ; 125
	const PORYGON2     ; 126
	const PORYGONZ     ; 127
	const OMANYTE      ; 128
	const OMASTAR      ; 129
	const LILEEP       ; 12a
	const CRADILY      ; 12b
	const AERODACTYL   ; 12c
	const DURALUDON    ; 12d
	const ROTOM        ; 12e
	const ABSOL        ; 12f
	const GHOLDENGO    ; 130
	const VOLCANION    ; 131
	const DARKRAI      ; 132
	const MELMETAL     ; 133
	const ARTICUNO     ; 134
	const ZAPDOS       ; 135
	const MOLTRES      ; 136
	const LUGIA        ; 137
	const RAIKOU       ; 138
	const ENTEI        ; 139
	const SUICUNE      ; 13a
	const HO_OH        ; 13b
	const LATIAS       ; 13c
	const LATIOS       ; 13d
	const KYOGRE       ; 13e
	const GROUDON      ; 13f
	const RAYQUAZA     ; 140
	const UNOWN        ; 141
	const NOWN         ; 142
	const JIRACHI      ; 143
	const CELEBI       ; 144
	const DITTO        ; 145
	const MEW          ; 146
	const MEWTWO       ; 147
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
