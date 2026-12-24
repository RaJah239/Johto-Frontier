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
	const SLOWPOKE_G   ; 77
	const SLOWBRO_G    ; 78
	const SLOWKING_G   ; 79
	const SHROOMISH    ; 7a
	const BRELOOM      ; 7b
	const TANGELA      ; 7c
	const TANGROWTH    ; 7d
	const FOONGUS      ; 7e
	const AMOONGUSS    ; 7f
	const VENIPEDE     ; 80
	const WHIRLIPEDE   ; 81
	const SCOLIPEDE    ; 82
	const LARVESTA     ; 83
	const VOLCARONA    ; 84
	const SCYTHER      ; 85
	const SCIZOR       ; 86
	const KLEAVOR      ; 87
	const MANKEY       ; 88
	const PRIMEAPE     ; 89
	const ANNIHILAPE   ; 8a
	const FERROSEED    ; 8b
	const FERROTHORN   ; 8c
	const HERACROSS    ; 8d
	const ROSELIA      ; 8e
	const ROSERADE     ; 8f
	const ABRA         ; 90
	const KADABRA      ; 91
	const ALAKAZAM     ; 92
	const MEOWTH       ; 93
	const PERSIAN      ; 94
	const SNUBBULL     ; 95
	const GRANBULL     ; 96
	const DROWZEE      ; 97
	const HYPNO        ; 98
	const MR__MIME     ; 99
	const VULPIX       ; 9a
	const NINETALES    ; 9b
	const VULPIX_A     ; 9c
	const NINETALES_A  ; 9d
	const BULBASAUR    ; 9e
	const IVYSAUR      ; 9f
	const VENUSAUR     ; a0
	const SUDOWOODO    ; a1
	const KOFFING      ; a2
	const WEEZING      ; a3
	const GRIMER       ; a4
	const MUK          ; a5
	const MAGBY        ; a6
	const MAGMAR       ; a7
	const MAGMORTAR    ; a8
	const SABLEYE      ; a9

	; second 162 pokemon
DEF JOHTO_POKEMON EQU const_value
	const CHARMANDER   ; aa
	const CHARMELEON   ; ab
	const CHARIZARD    ; ac
	const MILTANK      ; ad
	const TAUROS       ; ae
	const TORCHIC      ; af
	const COMBUSKEN    ; b0
	const BLAZIKEN     ; b1
	const LAPRAS       ; b2
	const SHELLDER     ; b3
	const CLOYSTER     ; b4
	const STARYU       ; b5
	const STARMIE      ; b6
	const VIKAVOLT     ; b7
	const ELEKID       ; b8
	const ELECTABUZZ   ; b9
	const ELECTIVIRE   ; ba
	const DUSKULL      ; bb
	const DUSCLOPS     ; bc
	const DUSKNOIR     ; bd
	const MAGNEMITE    ; be
	const MAGNETON     ; bf
	const MAGNEZONE    ; c0
	const EELEKTROSS   ; c1
	const SHUCKLE      ; c2
	const CORSOLA      ; c3
	const CHINCHOU     ; c4
	const LANTURN      ; c5
	const TENTACOOL    ; c6
	const TENTACRUEL   ; c7
	const HORSEA       ; c8
	const SEADRA       ; c9
	const KINGDRA      ; ca
	const DHELMISE     ; cb
	const DRAGALGE     ; cc
	const CLEFFA       ; cd
	const CLEFAIRY     ; ce
	const CLEFABLE     ; cf
	const SOLROCK      ; d0
	const LUNATONE     ; d1
	const SQUIRTLE     ; d2
	const WARTORTLE    ; d3
	const BLASTOISE    ; d4
	const MURKROW      ; d5
	const HONCHKROW    ; d6
	const MUDKIP       ; d7
	const MARSHTOMP    ; d8
	const SWAMPERT     ; d9
	const JUMPLUFF     ; da
	const SNOVER       ; db
	const ABOMASNOW    ; dc
	const TREECKO      ; dd
	const GROVYLE      ; de
	const SCEPTILE     ; df
	const DELIBIRD     ; e0
	const SMOOCHUM     ; e1
	const JYNX         ; e2
	const SNORUNT      ; e3
	const GLALIE       ; e4
	const FROSLASS     ; e5
	const SWINUB       ; e6
	const PILOSWINE    ; e7
	const MAMOSWINE    ; e8
	const SNEASEL      ; e9
	const WEAVILE      ; ea
	const SNEASLER     ; eb
	const CRABOMINABLE ; ec
	const DONDOZO      ; ed
	const CYCLIZAR     ; ee
	const SKARMORY     ; ef
	const TORTERRA     ; f0
	const CHANDELURE   ; f1
	const MIMIKYU      ; f2
	const DIGLETT_A    ; f3
	const DUGTRIO_A    ; f4
	const GEODUDE_A    ; f5
	const GRAVELER_A   ; f6
	const GOLEM_A      ; f7
	const VOLTORB_H    ; f8
	const ELECTRODE_H  ; f9
	const GROWLITHE_H  ; fa
	const ARCANINE_H   ; fb
	const EXEGGCUTE    ; fc
	const EXEGGUTOR    ; fd
	const NIDORAN_F    ; fe
	const NIDORINA     ; ff
	const NIDOQUEEN    ; 100
	const NIDORAN_M    ; 101
	const NIDORINO     ; 102
	const NIDOKING     ; 103
	const LUCARIO      ; 104
	const ARON         ; 105
	const LAIRON       ; 106
	const AGGRON       ; 107
	const AEGISLASH    ; 108
	const MISDREAVUS   ; 109
	const MISMAGIUS    ; 10a
	const CHANSEY      ; 10b
	const BLISSEY      ; 10c
	const ROWLET       ; 10d
	const DARTRIX      ; 10e
	const DECIDUEYE    ; 10f
	const LITTEN       ; 110
	const TORRACAT     ; 111
	const INCINEROAR   ; 112
	const POPPLIO      ; 113
	const BRIONNE      ; 114
	const PRIMARINA    ; 115
	const EXPLOUD      ; 116
	const SNORLAX      ; 117
	const HAXORUS      ; 118
	const DRATINI      ; 119
	const DRAGONAIR    ; 11a
	const DRAGONITE    ; 11b
	const LARVITAR     ; 11c
	const PUPITAR      ; 11d
	const TYRANITAR    ; 11e
	const BAGON        ; 11f
	const SHELGON      ; 120
	const SALAMENCE    ; 121
	const BELDUM       ; 122
	const METANG       ; 123
	const METAGROSS    ; 124
	const HYDREIGON    ; 125
	const GOODRA       ; 126
	const DRAGAPULT    ; 127
	const BAXCALIBUR   ; 128
	const PORYGON      ; 129
	const PORYGON2     ; 12a
	const PORYGONZ     ; 12b
	const OMANYTE      ; 12c
	const OMASTAR      ; 12d
	const LILEEP       ; 12e
	const CRADILY      ; 12f
	const AERODACTYL   ; 130
	const DURALUDON    ; 131
	const ROTOM        ; 132
	const ABSOL        ; 133
	const GHOLDENGO    ; 134
	const VOLCANION    ; 135
	const DARKRAI      ; 136
	const MELMETAL     ; 137
	const ARTICUNO     ; 138
	const ZAPDOS       ; 139
	const MOLTRES      ; 13a
	const LUGIA        ; 13b
	const RAIKOU       ; 13c
	const ENTEI        ; 13d
	const SUICUNE      ; 13e
	const HO_OH        ; 13f
	const LATIAS       ; 140
	const LATIOS       ; 141
	const KYOGRE       ; 142
	const GROUDON      ; 143
	const RAYQUAZA     ; 144
	const UNOWN        ; 145
	const NOWN         ; 146
	const JIRACHI      ; 147
	const CELEBI       ; 148
	const DITTO        ; 149
	const MEW          ; 14a
	const MEWTWO       ; 14b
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
