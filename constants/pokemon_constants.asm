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
	const SLOWKING_G   ; 77
	const SHROOMISH    ; 78
	const BRELOOM      ; 79
	const TANGELA      ; 7a
	const TANGROWTH    ; 7b
	const FOONGUS      ; 7c
	const AMOONGUSS    ; 7d
	const VENIPEDE     ; 7e
	const WHIRLIPEDE   ; 7f
	const SCOLIPEDE    ; 80
	const LARVESTA     ; 81
	const VOLCARONA    ; 82
	const SCYTHER      ; 83
	const SCIZOR       ; 84
	const KLEAVOR      ; 85
	const MANKEY       ; 86
	const PRIMEAPE     ; 87
	const ANNIHILAPE   ; 88
	const FERROSEED    ; 89
	const FERROTHORN   ; 8a
	const HERACROSS    ; 8b
	const ROSELIA      ; 8c
	const ROSERADE     ; 8d
	const ABRA         ; 8e
	const KADABRA      ; 8f
	const ALAKAZAM     ; 90
	const MEOWTH       ; 91
	const PERSIAN      ; 92
	const SNUBBULL     ; 93
	const GRANBULL     ; 94
	const DROWZEE      ; 95
	const HYPNO        ; 96
	const MR__MIME     ; 97
	const VULPIX       ; 98
	const NINETALES    ; 99
	const VULPIX_A     ; 9a
	const NINETALES_A  ; 9b
	const BULBASAUR    ; 9c
	const IVYSAUR      ; 9d
	const VENUSAUR     ; 9e
	const SUDOWOODO    ; 9f
	const KOFFING      ; a0
	const WEEZING      ; a1
	const GRIMER       ; a2
	const MUK          ; a3
	const MAGBY        ; a4
	const MAGMAR       ; a5
	const MAGMORTAR    ; a6
	const SABLEYE      ; a7

	; second 162 pokemon
DEF JOHTO_POKEMON EQU const_value
	const CHARMANDER   ; a8
	const CHARMELEON   ; a9
	const CHARIZARD    ; aa
	const MILTANK      ; ab
	const TAUROS       ; ac
	const TORCHIC      ; ad
	const COMBUSKEN    ; ae
	const BLAZIKEN     ; af
	const LAPRAS       ; b0
	const SHELLDER     ; b1
	const CLOYSTER     ; b2
	const STARYU       ; b3
	const STARMIE      ; b4
	const VIKAVOLT     ; b5
	const ELEKID       ; b6
	const ELECTABUZZ   ; b7
	const ELECTIVIRE   ; b8
	const DUSKULL      ; b9
	const DUSCLOPS     ; ba
	const DUSKNOIR     ; bb
	const MAGNEMITE    ; bc
	const MAGNETON     ; bd
	const MAGNEZONE    ; be
	const EELEKTROSS   ; bf
	const SHUCKLE      ; c0
	const CORSOLA      ; c1
	const CHINCHOU     ; c2
	const LANTURN      ; c3
	const TENTACOOL    ; c4
	const TENTACRUEL   ; c5
	const HORSEA       ; c6
	const SEADRA       ; c7
	const KINGDRA      ; c8
	const DHELMISE     ; c9
	const DRAGALGE     ; ca
	const CLEFFA       ; cb
	const CLEFAIRY     ; cc
	const CLEFABLE     ; cd
	const SOLROCK      ; ce
	const LUNATONE     ; cf
	const SQUIRTLE     ; d0
	const WARTORTLE    ; d1
	const BLASTOISE    ; d2
	const MURKROW      ; d3
	const HONCHKROW    ; d4
	const MUDKIP       ; d5
	const MARSHTOMP    ; d6
	const SWAMPERT     ; d7
	const JUMPLUFF     ; d8
	const SNOVER       ; d9
	const ABOMASNOW    ; da
	const TREECKO      ; db
	const GROVYLE      ; dc
	const SCEPTILE     ; dd
	const DELIBIRD     ; de
	const SMOOCHUM     ; df
	const JYNX         ; e0
	const SNORUNT      ; e1
	const GLALIE       ; e2
	const FROSLASS     ; e3
	const SWINUB       ; e4
	const PILOSWINE    ; e5
	const MAMOSWINE    ; e6
	const SNEASEL      ; e7
	const WEAVILE      ; e8
	const SNEASLER     ; e9
	const CRABOMINABLE ; ea
	const DONDOZO      ; eb
	const CYCLIZAR     ; ec
	const SKARMORY     ; ed
	const TORTERRA     ; ee
	const CHANDELURE   ; ef
	const MIMIKYU      ; f0
	const DIGLETT_A    ; f1
	const DUGTRIO_A    ; f2
	const GEODUDE_A    ; f3
	const GRAVELER_A   ; f4
	const GOLEM_A      ; f5
	const VOLTORB_H    ; f6
	const ELECTRODE_H  ; f7
	const GROWLITHE_H  ; f8
	const ARCANINE_H   ; f9
	const EXEGGCUTE    ; fa
	const EXEGGUTOR    ; fb
	const NIDORAN_F    ; fc
	const NIDORINA     ; fd
	const NIDOQUEEN    ; fe
	const NIDORAN_M    ; ff
	const NIDORINO     ; 100
	const NIDOKING     ; 101
	const LUCARIO      ; 102
	const ARON         ; 103
	const LAIRON       ; 104
	const AGGRON       ; 105
	const AEGISLASH    ; 106
	const MISDREAVUS   ; 107
	const MISMAGIUS    ; 108
	const CHANSEY      ; 109
	const BLISSEY      ; 10a
	const ROWLET       ; 10b
	const DARTRIX      ; 10c
	const DECIDUEYE    ; 10d
	const LITTEN       ; 10e
	const TORRACAT     ; 10f
	const INCINEROAR   ; 110
	const POPPLIO      ; 111
	const BRIONNE      ; 112
	const PRIMARINA    ; 113
	const EXPLOUD      ; 114
	const SNORLAX      ; 115
	const HAXORUS      ; 116
	const DRATINI      ; 117
	const DRAGONAIR    ; 118
	const DRAGONITE    ; 119
	const LARVITAR     ; 11a
	const PUPITAR      ; 11b
	const TYRANITAR    ; 11c
	const BAGON        ; 11d
	const SHELGON      ; 11e
	const SALAMENCE    ; 11f
	const BELDUM       ; 120
	const METANG       ; 121
	const METAGROSS    ; 122
	const HYDREIGON    ; 123
	const GOODRA       ; 124
	const DRAGAPULT    ; 125
	const BAXCALIBUR   ; 126
	const PORYGON      ; 127
	const PORYGON2     ; 128
	const PORYGONZ     ; 129
	const OMANYTE      ; 12a
	const OMASTAR      ; 12b
	const LILEEP       ; 12c
	const CRADILY      ; 12d
	const AERODACTYL   ; 12e
	const DURALUDON    ; 12f
	const ROTOM        ; 130
	const ABSOL        ; 131
	const GHOLDENGO    ; 132
	const VOLCANION    ; 133
	const DARKRAI      ; 134
	const MELMETAL     ; 135
	const ARTICUNO     ; 136
	const ZAPDOS       ; 137
	const MOLTRES      ; 138
	const LUGIA        ; 139
	const RAIKOU       ; 13a
	const ENTEI        ; 13b
	const SUICUNE      ; 13c
	const HO_OH        ; 13d
	const LATIAS       ; 13e
	const LATIOS       ; 13f
	const KYOGRE       ; 140
	const GROUDON      ; 141
	const RAYQUAZA     ; 142
	const UNOWN        ; 143
	const NOWN         ; 144
	const JIRACHI      ; 145
	const CELEBI       ; 146
	const DITTO        ; 147
	const MEW          ; 148
	const MEWTWO       ; 149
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
