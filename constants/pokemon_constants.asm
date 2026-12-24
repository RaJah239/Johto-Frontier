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
	const TYPHLOSION_H ; 4
	const TOTODILE     ; 5
	const CROCONAW     ; 6
	const FERALIGATR   ; 7
	const CHIKORITA    ; 8
	const BAYLEEF      ; 9
	const MEGANIUM     ; a
	const TOGEPI       ; b
	const TOGETIC      ; c
	const TOGEKISS     ; d
	const PICHU        ; e
	const PIKACHU      ; f
	const RAICHU       ; 10
	const EEVEE        ; 11
	const ESPEON       ; 12
	const FLAREON      ; 13
	const GLACEON      ; 14
	const JOLTEON      ; 15
	const LEAFEON      ; 16
	const SYLVEON      ; 17
	const UMBREON      ; 18
	const VAPOREON     ; 19
	const RALTS        ; 1a
	const KIRLIA       ; 1b
	const GARDEVOIR    ; 1c
	const GALLADE      ; 1d
	const WURMPLE      ; 1e
	const SILCOON      ; 1f
	const BEAUTIFLY    ; 20
	const CASCOON      ; 21
	const DUSTOX       ; 22
	const BUNEARY      ; 23
	const LOPUNNY      ; 24
	const JOLTIK       ; 25
	const GALVANTULA   ; 26
	const PIDGEY       ; 27
	const PIDGEOTTO    ; 28
	const PIDGEOT      ; 29
	const SPINARAK     ; 2a
	const ARIADOS      ; 2b
	const HOOTHOOT     ; 2c
	const NOCTOWL      ; 2d
	const ZUBAT        ; 2e
	const GOLBAT       ; 2f
	const CROBAT       ; 30
	const PHANPY       ; 31
	const DONPHAN      ; 32
	const BALTOY       ; 33
	const CLAYDOL      ; 34
	const BRONZOR      ; 35
	const BRONZONG     ; 36
	const BELLSPROUT   ; 37
	const WEEPINBELL   ; 38
	const VICTREEBEL   ; 39
	const MAREEP       ; 3a
	const FLAAFFY      ; 3b
	const AMPHAROS     ; 3c
	const MARILL       ; 3d
	const AZUMARILL    ; 3e
	const POLIWAG      ; 3f
	const POLIWHIRL    ; 40
	const POLIWRATH    ; 41
	const POLITOED     ; 42
	const DRILBUR      ; 43
	const EXCADRILL    ; 44
	const TEDDIURSA    ; 45
	const URSARING     ; 46
	const URSALUNA     ; 47
	const URSALUNA_B   ; 48
	const MAWILE       ; 49
	const RHYHORN      ; 4a
	const RHYDON       ; 4b
	const RHYPERIOR    ; 4c
	const DUOSION      ; 4d
	const REUNICLUS    ; 4e
	const GASTLY       ; 4f
	const HAUNTER      ; 50
	const GENGAR       ; 51
	const SMEARGLE     ; 52
	const COTTONEE     ; 53
	const WHIMSICOTT   ; 54
	const SWABLU       ; 55
	const ALTARIA      ; 56
	const YANMA        ; 57
	const YANMEGA      ; 58
	const SKORUPI      ; 59
	const DRAPION      ; 5a
	const WOOPER       ; 5b
	const QUAGSIRE     ; 5c
	const HOUNDOUR     ; 5d
	const HOUNDOOM     ; 5e
	const MAGIKARP     ; 5f
	const GYARADOS     ; 60
	const FEEBAS       ; 61
	const MILOTIC      ; 62
	const GLIGAR       ; 63
	const GLISCOR      ; 64
	const MACHOP       ; 65
	const MACHOKE      ; 66
	const MACHAMP      ; 67
	const GIBLE        ; 68
	const GABITE       ; 69
	const GARCHOMP     ; 6a
	const ONIX         ; 6b
	const STEELIX      ; 6c
	const SPEAROW      ; 6d
	const FEAROW       ; 6e
	const DODUO        ; 6f
	const DODRIO       ; 70
	const PONYTA       ; 71
	const RAPIDASH     ; 72
	const PONYTA_G     ; 73
	const RAPIDASH_G   ; 74
	const SLOWPOKE     ; 75
	const SLOWBRO      ; 76
	const SLOWKING     ; 77
	const SLOWPOKE_G   ; 78
	const SLOWBRO_G    ; 79
	const SLOWKING_G   ; 7a
	const SHROOMISH    ; 7b
	const BRELOOM      ; 7c
	const TANGELA      ; 7d
	const TANGROWTH    ; 7e
	const FOONGUS      ; 7f
	const AMOONGUSS    ; 80
	const VENIPEDE     ; 81
	const WHIRLIPEDE   ; 82
	const SCOLIPEDE    ; 83
	const LARVESTA     ; 84
	const VOLCARONA    ; 85
	const SCYTHER      ; 86
	const SCIZOR       ; 87
	const KLEAVOR      ; 88
	const MANKEY       ; 89
	const PRIMEAPE     ; 8a
	const ANNIHILAPE   ; 8b
	const FERROSEED    ; 8c
	const FERROTHORN   ; 8d
	const HERACROSS    ; 8e
	const ROSELIA      ; 8f
	const ROSERADE     ; 90
	const ABRA         ; 91
	const KADABRA      ; 92
	const ALAKAZAM     ; 93
	const MEOWTH       ; 94
	const PERSIAN      ; 95
	const SNUBBULL     ; 96
	const GRANBULL     ; 97
	const DROWZEE      ; 98
	const HYPNO        ; 99
	const MR__MIME     ; 9a
	const VULPIX       ; 9b
	const NINETALES    ; 9c
	const VULPIX_A     ; 9d
	const NINETALES_A  ; 9e
	const BULBASAUR    ; 9f
	const IVYSAUR      ; a0
	const VENUSAUR     ; a1
	const SUDOWOODO    ; a2
	const KOFFING      ; a3
	const WEEZING      ; a4
	const GRIMER       ; a5
	const MUK          ; a6
	const MAGBY        ; a7
	const MAGMAR       ; a8
	const MAGMORTAR    ; a9
	const SABLEYE      ; aa

	; second 163 pokemon
DEF JOHTO_POKEMON EQU const_value
	const CHARMANDER   ; ab
	const CHARMELEON   ; ac
	const CHARIZARD    ; ad
	const MILTANK      ; ae
	const TAUROS       ; af
	const TORCHIC      ; b0
	const COMBUSKEN    ; b1
	const BLAZIKEN     ; b2
	const LAPRAS       ; b3
	const SHELLDER     ; b4
	const CLOYSTER     ; b5
	const STARYU       ; b6
	const STARMIE      ; b7
	const VIKAVOLT     ; b8
	const ELEKID       ; b9
	const ELECTABUZZ   ; ba
	const ELECTIVIRE   ; bb
	const DUSKULL      ; bc
	const DUSCLOPS     ; bd
	const DUSKNOIR     ; be
	const MAGNEMITE    ; bf
	const MAGNETON     ; c0
	const MAGNEZONE    ; c1
	const EELEKTROSS   ; c2
	const SHUCKLE      ; c3
	const CORSOLA      ; c4
	const CHINCHOU     ; c5
	const LANTURN      ; c6
	const TENTACOOL    ; c7
	const TENTACRUEL   ; c8
	const HORSEA       ; c9
	const SEADRA       ; ca
	const KINGDRA      ; cb
	const DHELMISE     ; cc
	const DRAGALGE     ; cd
	const CLEFFA       ; ce
	const CLEFAIRY     ; cf
	const CLEFABLE     ; d0
	const SOLROCK      ; d1
	const LUNATONE     ; d2
	const SQUIRTLE     ; d3
	const WARTORTLE    ; d4
	const BLASTOISE    ; d5
	const MURKROW      ; d6
	const HONCHKROW    ; d7
	const MUDKIP       ; d8
	const MARSHTOMP    ; d9
	const SWAMPERT     ; da
	const JUMPLUFF     ; db
	const SNOVER       ; dc
	const ABOMASNOW    ; dd
	const TREECKO      ; de
	const GROVYLE      ; df
	const SCEPTILE     ; e0
	const DELIBIRD     ; e1
	const SMOOCHUM     ; e2
	const JYNX         ; e3
	const SNORUNT      ; e4
	const GLALIE       ; e5
	const FROSLASS     ; e6
	const SWINUB       ; e7
	const PILOSWINE    ; e8
	const MAMOSWINE    ; e9
	const SNEASEL      ; ea
	const WEAVILE      ; eb
	const SNEASEL_H    ; ec
	const SNEASLER     ; ed
	const CRABOMINABLE ; ee
	const DONDOZO      ; ef
	const CYCLIZAR     ; f0
	const SKARMORY     ; f1
	const TORTERRA     ; f2
	const CHANDELURE   ; f3
	const MIMIKYU      ; f4
	const DIGLETT_A    ; f5
	const DUGTRIO_A    ; f6
	const GEODUDE_A    ; f7
	const GRAVELER_A   ; f8
	const GOLEM_A      ; f9
	const VOLTORB_H    ; fa
	const ELECTRODE_H  ; fb
	const GROWLITHE_H  ; fc
	const ARCANINE_H   ; fd
	const EXEGGCUTE    ; fe
	const EXEGGUTOR    ; ff
	const NIDORAN_F    ; 100
	const NIDORINA     ; 101
	const NIDOQUEEN    ; 102
	const NIDORAN_M    ; 103
	const NIDORINO     ; 104
	const NIDOKING     ; 105
	const LUCARIO      ; 106
	const ARON         ; 107
	const LAIRON       ; 108
	const AGGRON       ; 109
	const AEGISLASH    ; 10a
	const MISDREAVUS   ; 10b
	const MISMAGIUS    ; 10c
	const CHANSEY      ; 10d
	const BLISSEY      ; 10e
	const ROWLET       ; 10f
	const DARTRIX      ; 110
	const DECIDUEYE    ; 111
	const LITTEN       ; 112
	const TORRACAT     ; 113
	const INCINEROAR   ; 114
	const POPPLIO      ; 115
	const BRIONNE      ; 116
	const PRIMARINA    ; 117
	const EXPLOUD      ; 118
	const SNORLAX      ; 119
	const HAXORUS      ; 11a
	const DRATINI      ; 11b
	const DRAGONAIR    ; 11c
	const DRAGONITE    ; 11d
	const LARVITAR     ; 11e
	const PUPITAR      ; 11f
	const TYRANITAR    ; 120
	const BAGON        ; 121
	const SHELGON      ; 122
	const SALAMENCE    ; 123
	const BELDUM       ; 124
	const METANG       ; 125
	const METAGROSS    ; 126
	const HYDREIGON    ; 127
	const GOODRA       ; 128
	const DRAGAPULT    ; 129
	const BAXCALIBUR   ; 12a
	const PORYGON      ; 12b
	const PORYGON2     ; 12c
	const PORYGONZ     ; 12d
	const OMANYTE      ; 12e
	const OMASTAR      ; 12f
	const LILEEP       ; 130
	const CRADILY      ; 131
	const AERODACTYL   ; 132
	const DURALUDON    ; 133
	const ROTOM        ; 134
	const ABSOL        ; 135
	const GHOLDENGO    ; 136
	const VOLCANION    ; 137
	const DARKRAI      ; 138
	const MELMETAL     ; 139
	const ARTICUNO     ; 13a
	const ZAPDOS       ; 13b
	const MOLTRES      ; 13c
	const LUGIA        ; 13d
	const RAIKOU       ; 13e
	const ENTEI        ; 13f
	const SUICUNE      ; 140
	const HO_OH        ; 141
	const LATIAS       ; 142
	const LATIOS       ; 143
	const KYOGRE       ; 144
	const GROUDON      ; 145
	const RAYQUAZA     ; 146
	const UNOWN        ; 147
	const NOWN         ; 148
	const JIRACHI      ; 149
	const CELEBI       ; 14a
	const DITTO        ; 14b
	const MEW          ; 14c
	const MEWTWO       ; 14d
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
