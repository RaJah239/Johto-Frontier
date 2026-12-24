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

	; first 116 pokemon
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

	; second 129 pokemon
DEF JOHTO_POKEMON EQU const_value
	const PONYTA_G     ; 75
	const RAPIDASH_G   ; 76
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
	const SQUIRTLE     ; dc
	const WARTORTLE    ; dd
	const BLASTOISE    ; de
	const MURKROW      ; df
	const HONCHKROW    ; e0
	const NATU         ; e1
	const XATU         ; e2
	const MUDKIP       ; e3
	const MARSHTOMP    ; e4
	const SWAMPERT     ; e5
	const JUMPLUFF     ; e6
	const SNOVER       ; e7
	const ABOMASNOW    ; e8
	const TREECKO      ; e9
	const GROVYLE      ; ea
	const SCEPTILE     ; eb
	const DELIBIRD     ; ec
	const SMOOCHUM     ; ed
	const JYNX         ; ee
	const SNORUNT      ; ef
	const GLALIE       ; f0
	const FROSLASS     ; f1
	const SWINUB       ; f2
	const PILOSWINE    ; f3
	const MAMOSWINE    ; f4
	const SNEASEL      ; f5

	; third 115 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f6
	const SNEASEL_H    ; f7
	const SNEASLER     ; f8
	const CRABOMINABLE ; f9
	const DONDOZO      ; fa
	const CYCLIZAR     ; fb
	const SKARMORY     ; fc
	const TORTERRA     ; fd
	const LITWICK      ; fe
	const LAMPENT      ; ff
	const CHANDELURE   ; 100
	const MIMIKYU      ; 101
	const DIGLETT_A    ; 102
	const DUGTRIO_A    ; 103
	const GEODUDE_A    ; 104
	const GRAVELER_A   ; 105
	const GOLEM_A      ; 106
	const VOLTORB_H    ; 107
	const ELECTRODE_H  ; 108
	const GROWLITHE_H  ; 109
	const ARCANINE_H   ; 10a
	const EXEGGCUTE    ; 10b
	const EXEGGUTOR    ; 10c
	const NIDORAN_F    ; 10d
	const NIDORINA     ; 10e
	const NIDOQUEEN    ; 10f
	const NIDORAN_M    ; 110
	const NIDORINO     ; 111
	const NIDOKING     ; 112
	const RIOLU        ; 113
	const LUCARIO      ; 114
	const ARON         ; 115
	const LAIRON       ; 116
	const AGGRON       ; 117
	const AEGISLASH    ; 118
	const MISDREAVUS   ; 119
	const MISMAGIUS    ; 11a
	const CHANSEY      ; 11b
	const BLISSEY      ; 11c
	const ROWLET       ; 11d
	const DARTRIX      ; 11e
	const DECIDUEYE    ; 11f
	const LITTEN       ; 120
	const TORRACAT     ; 121
	const INCINEROAR   ; 122
	const POPPLIO      ; 123
	const BRIONNE      ; 124
	const PRIMARINA    ; 125
	const EXPLOUD      ; 126
	const MUNCHLAX     ; 127
	const SNORLAX      ; 128
	const AXEW         ; 129
	const FRAXURE      ; 12a
	const HAXORUS      ; 12b
	const DRATINI      ; 12c
	const DRAGONAIR    ; 12d
	const DRAGONITE    ; 12e
	const LARVITAR     ; 12f
	const PUPITAR      ; 130
	const TYRANITAR    ; 131
	const BAGON        ; 132
	const SHELGON      ; 133
	const SALAMENCE    ; 134
	const BELDUM       ; 135
	const METANG       ; 136
	const METAGROSS    ; 137
	const DEINO        ; 138
	const ZWEILOUS     ; 139
	const HYDREIGON    ; 13a
	const GOODRA       ; 13b
	const DREEPY       ; 13c
	const DRAKLOAK     ; 13d
	const DRAGAPULT    ; 13e
	const BAXCALIBUR   ; 13f
	const PORYGON      ; 140
	const PORYGON2     ; 141
	const PORYGONZ     ; 142
	const OMANYTE      ; 143
	const OMASTAR      ; 144
	const LILEEP       ; 145
	const CRADILY      ; 146
	const AERODACTYL   ; 147
	const DURALUDON    ; 148
	const ROTOM        ; 149
	const ABSOL        ; 14a
	const GHOLDENGO    ; 14b
	const VOLCANION    ; 14c
	const DARKRAI      ; 14d
	const MELMETAL     ; 14e
	const ARTICUNO     ; 14f
	const ZAPDOS       ; 150
	const MOLTRES      ; 151
	const LUGIA        ; 152
	const RAIKOU       ; 153
	const ENTEI        ; 154
	const SUICUNE      ; 155
	const HO_OH        ; 156
	const LATIAS       ; 157
	const LATIOS       ; 158
	const KYOGRE       ; 159
	const GROUDON      ; 15a
	const RAYQUAZA     ; 15b
	const REGIROCK     ; 15c
	const REGICE       ; 15d
	const REGISTEEL    ; 15e
	const REGIELEKI    ; 15f
	const REGIDRAGO    ; 160
	const REGIGIGAS    ; 161
	const UNOWN        ; 162
	const NOWN         ; 163
	const JIRACHI      ; 164
	const CELEBI       ; 165
	const DITTO        ; 166
	const MEW          ; 167
	const MEWTWO       ; 168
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
