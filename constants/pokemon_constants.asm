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
; - Frames 3 (see gfx/pokemon/frames_3.asm)
; - MonMenuIconPals (see data/pokemon/menu_icon_pals.asm)

	; first 118 pokemon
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
	const ORTHWORM     ; 45
	const TEDDIURSA    ; 46
	const URSARING     ; 47
	const URSALUNA     ; 48
	const URSALUNA_B   ; 49
	const MAWILE       ; 4a
	const SOLOSIS      ; 4b
	const RHYHORN      ; 4c
	const RHYDON       ; 4d
	const RHYPERIOR    ; 4e
	const DUOSION      ; 4f
	const REUNICLUS    ; 50
	const GASTLY       ; 51
	const HAUNTER      ; 52
	const GENGAR       ; 53
	const SMEARGLE     ; 54
	const COTTONEE     ; 55
	const WHIMSICOTT   ; 56
	const SWABLU       ; 57
	const ALTARIA      ; 58
	const YANMA        ; 59
	const YANMEGA      ; 5a
	const SKORUPI      ; 5b
	const DRAPION      ; 5c
	const WOOPER       ; 5d
	const QUAGSIRE     ; 5e
	const HOUNDOUR     ; 5f
	const HOUNDOOM     ; 60
	const MAGIKARP     ; 61
	const GYARADOS     ; 62
	const FEEBAS       ; 63
	const MILOTIC      ; 64
	const GLIGAR       ; 65
	const GLISCOR      ; 66
	const MACHOP       ; 67
	const MACHOKE      ; 68
	const MACHAMP      ; 69
	const GIBLE        ; 6a
	const GABITE       ; 6b
	const GARCHOMP     ; 6c
	const ONIX         ; 6d
	const STEELIX      ; 6e
	const SPEAROW      ; 6f
	const FEAROW       ; 70
	const DODUO        ; 71
	const DODRIO       ; 72
	const PONYTA       ; 73
	const RAPIDASH     ; 74
	const PONYTA_G     ; 75
	const RAPIDASH_G   ; 76

	; second 130 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 77
	const SLOWBRO      ; 78
	const SLOWKING     ; 79
	const SLOWPOKE_G   ; 7a
	const SLOWBRO_G    ; 7b
	const SLOWKING_G   ; 7c
	const SHROOMISH    ; 7d
	const BRELOOM      ; 7e
	const TANGELA      ; 7f
	const TANGROWTH    ; 80
	const FOONGUS      ; 81
	const AMOONGUSS    ; 82
	const VENIPEDE     ; 83
	const WHIRLIPEDE   ; 84
	const SCOLIPEDE    ; 85
	const LARVESTA     ; 86
	const VOLCARONA    ; 87
	const SCYTHER      ; 88
	const SCIZOR       ; 89
	const KLEAVOR      ; 8a
	const KARRABLAST   ; 8b
	const ESCAVALIER   ; 8c
	const SHELMET      ; 8d
	const ACCELGOR     ; 8e
	const MANKEY       ; 8f
	const PRIMEAPE     ; 90
	const ANNIHILAPE   ; 91
	const FERROSEED    ; 92
	const FERROTHORN   ; 93
	const HERACROSS    ; 94
	const BUDEW        ; 95
	const ROSELIA      ; 96
	const ROSERADE     ; 97
	const ABRA         ; 98
	const KADABRA      ; 99
	const ALAKAZAM     ; 9a
	const MEOWTH       ; 9b
	const PERSIAN      ; 9c
	const SNUBBULL     ; 9d
	const GRANBULL     ; 9e
	const DROWZEE      ; 9f
	const HYPNO        ; a0
	const MR__MIME     ; a1
	const VULPIX       ; a2
	const NINETALES    ; a3
	const VULPIX_A     ; a4
	const NINETALES_A  ; a5
	const BULBASAUR    ; a6
	const IVYSAUR      ; a7
	const VENUSAUR     ; a8
	const SUDOWOODO    ; a9
	const KOFFING      ; aa
	const WEEZING      ; ab
	const GRIMER       ; ac
	const MUK          ; ad
	const MAGBY        ; ae
	const MAGMAR       ; af
	const MAGMORTAR    ; b0
	const SABLEYE      ; b1
	const CHARMANDER   ; b2
	const CHARMELEON   ; b3
	const CHARIZARD    ; b4
	const MILTANK      ; b5
	const TAUROS       ; b6
	const TORCHIC      ; b7
	const COMBUSKEN    ; b8
	const BLAZIKEN     ; b9
	const LAPRAS       ; ba
	const SHELLDER     ; bb
	const CLOYSTER     ; bc
	const STARYU       ; bd
	const STARMIE      ; be
	const VIKAVOLT     ; bf
	const ELEKID       ; c0
	const ELECTABUZZ   ; c1
	const ELECTIVIRE   ; c2
	const DUSKULL      ; c3
	const DUSCLOPS     ; c4
	const DUSKNOIR     ; c5
	const MAGNEMITE    ; c6
	const MAGNETON     ; c7
	const MAGNEZONE    ; c8
	const EELEKTROSS   ; c9
	const SHUCKLE      ; ca
	const CORSOLA      ; cb
	const CHINCHOU     ; cc
	const LANTURN      ; cd
	const TENTACOOL    ; ce
	const TENTACRUEL   ; cf
	const MAREANIE     ; d0
	const TOXAPEX      ; d1
	const HORSEA       ; d2
	const SEADRA       ; d3
	const KINGDRA      ; d4
	const DHELMISE     ; d5
	const DRAGALGE     ; d6
	const CLEFFA       ; d7
	const CLEFAIRY     ; d8
	const CLEFABLE     ; d9
	const SOLROCK      ; da
	const LUNATONE     ; db
	const ROGGENROLA   ; dc
	const BOLDORE      ; dd
	const GIGALITH     ; de
	const SQUIRTLE     ; df
	const WARTORTLE    ; e0
	const BLASTOISE    ; e1
	const MURKROW      ; e2
	const HONCHKROW    ; e3
	const NATU         ; e4
	const XATU         ; e5
	const MUDKIP       ; e6
	const MARSHTOMP    ; e7
	const SWAMPERT     ; e8
	const SKIPLOOM     ; e9
	const JUMPLUFF     ; ea
	const SNOVER       ; eb
	const ABOMASNOW    ; ec
	const TREECKO      ; ed
	const GROVYLE      ; ee
	const SCEPTILE     ; ef
	const DELIBIRD     ; f0
	const SMOOCHUM     ; f1
	const JYNX         ; f2
	const SNORUNT      ; f3
	const GLALIE       ; f4
	const FROSLASS     ; f5
	const SWINUB       ; f6
	const PILOSWINE    ; f7
	const MAMOSWINE    ; f8

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; f9
	const WEAVILE      ; fa
	const SNEASEL_H    ; fb
	const SNEASLER     ; fc
	const CRABOMINABLE ; fd
	const DONDOZO      ; fe
	const CYCLIZAR     ; ff
	const SKARMORY     ; 100
	const TORTERRA     ; 101
	const LITWICK      ; 102
	const LAMPENT      ; 103
	const CHANDELURE   ; 104
	const MIMIKYU      ; 105
	const DIGLETT_A    ; 106
	const DUGTRIO_A    ; 107
	const GEODUDE_A    ; 108
	const GRAVELER_A   ; 109
	const GOLEM_A      ; 10a
	const VOLTORB_H    ; 10b
	const ELECTRODE_H  ; 10c
	const GROWLITHE_H  ; 10d
	const ARCANINE_H   ; 10e
	const EXEGGCUTE    ; 10f
	const EXEGGUTOR    ; 110
	const NIDORAN_F    ; 111
	const NIDORINA     ; 112
	const NIDOQUEEN    ; 113
	const NIDORAN_M    ; 114
	const NIDORINO     ; 115
	const NIDOKING     ; 116
	const RIOLU        ; 117
	const LUCARIO      ; 118
	const ARON         ; 119
	const LAIRON       ; 11a
	const AGGRON       ; 11b
	const AEGISLASH    ; 11c
	const MISDREAVUS   ; 11d
	const MISMAGIUS    ; 11e
	const HAPPINY      ; 11f
	const CHANSEY      ; 120
	const BLISSEY      ; 121
	const ROWLET       ; 122
	const DARTRIX      ; 123
	const DECIDUEYE    ; 124
	const LITTEN       ; 125
	const TORRACAT     ; 126
	const INCINEROAR   ; 127
	const POPPLIO      ; 128
	const BRIONNE      ; 129
	const PRIMARINA    ; 12a
	const EXPLOUD      ; 12b
	const MUNCHLAX     ; 12c
	const SNORLAX      ; 12d
	const AXEW         ; 12e
	const FRAXURE      ; 12f
	const HAXORUS      ; 130
	const DRATINI      ; 131
	const DRAGONAIR    ; 132
	const DRAGONITE    ; 133
	const LARVITAR     ; 134
	const PUPITAR      ; 135
	const TYRANITAR    ; 136
	const BAGON        ; 137
	const SHELGON      ; 138
	const SALAMENCE    ; 139
	const BELDUM       ; 13a
	const METANG       ; 13b
	const METAGROSS    ; 13c
	const DEINO        ; 13d
	const ZWEILOUS     ; 13e
	const HYDREIGON    ; 13f
	const GOODRA       ; 140
	const DREEPY       ; 141
	const DRAKLOAK     ; 142
	const DRAGAPULT    ; 143
	const BAXCALIBUR   ; 144
	const PORYGON      ; 145
	const PORYGON2     ; 146
	const PORYGONZ     ; 147
	const OMANYTE      ; 148
	const OMASTAR      ; 149
	const LILEEP       ; 14a
	const CRADILY      ; 14b
	const AERODACTYL   ; 14c
	const DURALUDON    ; 14d
	const ROTOM        ; 14e
	const ABSOL        ; 14f
	const GHOLDENGO    ; 150
	const VOLCANION    ; 151
	const DARKRAI      ; 152
	const MELMETAL     ; 153
	const ARTICUNO     ; 154
	const ZAPDOS       ; 155
	const MOLTRES      ; 156
	const LUGIA        ; 157
	const RAIKOU       ; 158
	const ENTEI        ; 159
	const SUICUNE      ; 15a
	const HO_OH        ; 15b
	const LATIAS       ; 15c
	const LATIOS       ; 15d
	const KYOGRE       ; 15e
	const GROUDON      ; 15f
	const RAYQUAZA     ; 160
	const REGIROCK     ; 161
	const REGICE       ; 162
	const REGISTEEL    ; 163
	const REGIELEKI    ; 164
	const REGIDRAGO    ; 165
	const REGIGIGAS    ; 166
	const UNOWN        ; 167
	const NOWN         ; 168
	const JIRACHI      ; 169
	const CELEBI       ; 16a
	const DITTO        ; 16b
	const MEW          ; 16c
	const MEWTWO       ; 16d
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
