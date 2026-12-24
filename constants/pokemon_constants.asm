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
	const SLOWBRO_G    ; 77
	const SLOWKING_G   ; 78
	const SHROOMISH    ; 79
	const BRELOOM      ; 7a
	const TANGELA      ; 7b
	const TANGROWTH    ; 7c
	const FOONGUS      ; 7d
	const AMOONGUSS    ; 7e
	const VENIPEDE     ; 7f
	const WHIRLIPEDE   ; 80
	const SCOLIPEDE    ; 81
	const LARVESTA     ; 82
	const VOLCARONA    ; 83
	const SCYTHER      ; 84
	const SCIZOR       ; 85
	const KLEAVOR      ; 86
	const MANKEY       ; 87
	const PRIMEAPE     ; 88
	const ANNIHILAPE   ; 89
	const FERROSEED    ; 8a
	const FERROTHORN   ; 8b
	const HERACROSS    ; 8c
	const ROSELIA      ; 8d
	const ROSERADE     ; 8e
	const ABRA         ; 8f
	const KADABRA      ; 90
	const ALAKAZAM     ; 91
	const MEOWTH       ; 92
	const PERSIAN      ; 93
	const SNUBBULL     ; 94
	const GRANBULL     ; 95
	const DROWZEE      ; 96
	const HYPNO        ; 97
	const MR__MIME     ; 98
	const VULPIX       ; 99
	const NINETALES    ; 9a
	const VULPIX_A     ; 9b
	const NINETALES_A  ; 9c
	const BULBASAUR    ; 9d
	const IVYSAUR      ; 9e
	const VENUSAUR     ; 9f
	const SUDOWOODO    ; a0
	const KOFFING      ; a1
	const WEEZING      ; a2
	const GRIMER       ; a3
	const MUK          ; a4
	const MAGBY        ; a5
	const MAGMAR       ; a6
	const MAGMORTAR    ; a7
	const SABLEYE      ; a8

	; second 162 pokemon
DEF JOHTO_POKEMON EQU const_value
	const CHARMANDER   ; a9
	const CHARMELEON   ; aa
	const CHARIZARD    ; ab
	const MILTANK      ; ac
	const TAUROS       ; ad
	const TORCHIC      ; ae
	const COMBUSKEN    ; af
	const BLAZIKEN     ; b0
	const LAPRAS       ; b1
	const SHELLDER     ; b2
	const CLOYSTER     ; b3
	const STARYU       ; b4
	const STARMIE      ; b5
	const VIKAVOLT     ; b6
	const ELEKID       ; b7
	const ELECTABUZZ   ; b8
	const ELECTIVIRE   ; b9
	const DUSKULL      ; ba
	const DUSCLOPS     ; bb
	const DUSKNOIR     ; bc
	const MAGNEMITE    ; bd
	const MAGNETON     ; be
	const MAGNEZONE    ; bf
	const EELEKTROSS   ; c0
	const SHUCKLE      ; c1
	const CORSOLA      ; c2
	const CHINCHOU     ; c3
	const LANTURN      ; c4
	const TENTACOOL    ; c5
	const TENTACRUEL   ; c6
	const HORSEA       ; c7
	const SEADRA       ; c8
	const KINGDRA      ; c9
	const DHELMISE     ; ca
	const DRAGALGE     ; cb
	const CLEFFA       ; cc
	const CLEFAIRY     ; cd
	const CLEFABLE     ; ce
	const SOLROCK      ; cf
	const LUNATONE     ; d0
	const SQUIRTLE     ; d1
	const WARTORTLE    ; d2
	const BLASTOISE    ; d3
	const MURKROW      ; d4
	const HONCHKROW    ; d5
	const MUDKIP       ; d6
	const MARSHTOMP    ; d7
	const SWAMPERT     ; d8
	const JUMPLUFF     ; d9
	const SNOVER       ; da
	const ABOMASNOW    ; db
	const TREECKO      ; dc
	const GROVYLE      ; dd
	const SCEPTILE     ; de
	const DELIBIRD     ; df
	const SMOOCHUM     ; e0
	const JYNX         ; e1
	const SNORUNT      ; e2
	const GLALIE       ; e3
	const FROSLASS     ; e4
	const SWINUB       ; e5
	const PILOSWINE    ; e6
	const MAMOSWINE    ; e7
	const SNEASEL      ; e8
	const WEAVILE      ; e9
	const SNEASLER     ; ea
	const CRABOMINABLE ; eb
	const DONDOZO      ; ec
	const CYCLIZAR     ; ed
	const SKARMORY     ; ee
	const TORTERRA     ; ef
	const CHANDELURE   ; f0
	const MIMIKYU      ; f1
	const DIGLETT_A    ; f2
	const DUGTRIO_A    ; f3
	const GEODUDE_A    ; f4
	const GRAVELER_A   ; f5
	const GOLEM_A      ; f6
	const VOLTORB_H    ; f7
	const ELECTRODE_H  ; f8
	const GROWLITHE_H  ; f9
	const ARCANINE_H   ; fa
	const EXEGGCUTE    ; fb
	const EXEGGUTOR    ; fc
	const NIDORAN_F    ; fd
	const NIDORINA     ; fe
	const NIDOQUEEN    ; ff
	const NIDORAN_M    ; 100
	const NIDORINO     ; 101
	const NIDOKING     ; 102
	const LUCARIO      ; 103
	const ARON         ; 104
	const LAIRON       ; 105
	const AGGRON       ; 106
	const AEGISLASH    ; 107
	const MISDREAVUS   ; 108
	const MISMAGIUS    ; 109
	const CHANSEY      ; 10a
	const BLISSEY      ; 10b
	const ROWLET       ; 10c
	const DARTRIX      ; 10d
	const DECIDUEYE    ; 10e
	const LITTEN       ; 10f
	const TORRACAT     ; 110
	const INCINEROAR   ; 111
	const POPPLIO      ; 112
	const BRIONNE      ; 113
	const PRIMARINA    ; 114
	const EXPLOUD      ; 115
	const SNORLAX      ; 116
	const HAXORUS      ; 117
	const DRATINI      ; 118
	const DRAGONAIR    ; 119
	const DRAGONITE    ; 11a
	const LARVITAR     ; 11b
	const PUPITAR      ; 11c
	const TYRANITAR    ; 11d
	const BAGON        ; 11e
	const SHELGON      ; 11f
	const SALAMENCE    ; 120
	const BELDUM       ; 121
	const METANG       ; 122
	const METAGROSS    ; 123
	const HYDREIGON    ; 124
	const GOODRA       ; 125
	const DRAGAPULT    ; 126
	const BAXCALIBUR   ; 127
	const PORYGON      ; 128
	const PORYGON2     ; 129
	const PORYGONZ     ; 12a
	const OMANYTE      ; 12b
	const OMASTAR      ; 12c
	const LILEEP       ; 12d
	const CRADILY      ; 12e
	const AERODACTYL   ; 12f
	const DURALUDON    ; 130
	const ROTOM        ; 131
	const ABSOL        ; 132
	const GHOLDENGO    ; 133
	const VOLCANION    ; 134
	const DARKRAI      ; 135
	const MELMETAL     ; 136
	const ARTICUNO     ; 137
	const ZAPDOS       ; 138
	const MOLTRES      ; 139
	const LUGIA        ; 13a
	const RAIKOU       ; 13b
	const ENTEI        ; 13c
	const SUICUNE      ; 13d
	const HO_OH        ; 13e
	const LATIAS       ; 13f
	const LATIOS       ; 140
	const KYOGRE       ; 141
	const GROUDON      ; 142
	const RAYQUAZA     ; 143
	const UNOWN        ; 144
	const NOWN         ; 145
	const JIRACHI      ; 146
	const CELEBI       ; 147
	const DITTO        ; 148
	const MEW          ; 149
	const MEWTWO       ; 14a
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
