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

	; first 115 pokemon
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
	const RHYHORN      ; 4b
	const RHYDON       ; 4c
	const RHYPERIOR    ; 4d
	const DUOSION      ; 4e
	const REUNICLUS    ; 4f
	const GASTLY       ; 50
	const HAUNTER      ; 51
	const GENGAR       ; 52
	const SMEARGLE     ; 53
	const COTTONEE     ; 54
	const WHIMSICOTT   ; 55
	const SWABLU       ; 56
	const ALTARIA      ; 57
	const YANMA        ; 58
	const YANMEGA      ; 59
	const SKORUPI      ; 5a
	const DRAPION      ; 5b
	const WOOPER       ; 5c
	const QUAGSIRE     ; 5d
	const HOUNDOUR     ; 5e
	const HOUNDOOM     ; 5f
	const MAGIKARP     ; 60
	const GYARADOS     ; 61
	const FEEBAS       ; 62
	const MILOTIC      ; 63
	const GLIGAR       ; 64
	const GLISCOR      ; 65
	const MACHOP       ; 66
	const MACHOKE      ; 67
	const MACHAMP      ; 68
	const GIBLE        ; 69
	const GABITE       ; 6a
	const GARCHOMP     ; 6b
	const ONIX         ; 6c
	const STEELIX      ; 6d
	const SPEAROW      ; 6e
	const FEAROW       ; 6f
	const DODUO        ; 70
	const DODRIO       ; 71
	const PONYTA       ; 72
	const RAPIDASH     ; 73

	; second 129 pokemon
DEF JOHTO_POKEMON EQU const_value
	const PONYTA_G     ; 74
	const RAPIDASH_G   ; 75
	const SLOWPOKE     ; 76
	const SLOWBRO      ; 77
	const SLOWKING     ; 78
	const SLOWPOKE_G   ; 79
	const SLOWBRO_G    ; 7a
	const SLOWKING_G   ; 7b
	const SHROOMISH    ; 7c
	const BRELOOM      ; 7d
	const TANGELA      ; 7e
	const TANGROWTH    ; 7f
	const FOONGUS      ; 80
	const AMOONGUSS    ; 81
	const VENIPEDE     ; 82
	const WHIRLIPEDE   ; 83
	const SCOLIPEDE    ; 84
	const LARVESTA     ; 85
	const VOLCARONA    ; 86
	const SCYTHER      ; 87
	const SCIZOR       ; 88
	const KLEAVOR      ; 89
	const KARRABLAST   ; 8a
	const ESCAVALIER   ; 8b
	const SHELMET      ; 8c
	const ACCELGOR     ; 8d
	const MANKEY       ; 8e
	const PRIMEAPE     ; 8f
	const ANNIHILAPE   ; 90
	const FERROSEED    ; 91
	const FERROTHORN   ; 92
	const HERACROSS    ; 93
	const BUDEW        ; 94
	const ROSELIA      ; 95
	const ROSERADE     ; 96
	const ABRA         ; 97
	const KADABRA      ; 98
	const ALAKAZAM     ; 99
	const MEOWTH       ; 9a
	const PERSIAN      ; 9b
	const SNUBBULL     ; 9c
	const GRANBULL     ; 9d
	const DROWZEE      ; 9e
	const HYPNO        ; 9f
	const MR__MIME     ; a0
	const VULPIX       ; a1
	const NINETALES    ; a2
	const VULPIX_A     ; a3
	const NINETALES_A  ; a4
	const BULBASAUR    ; a5
	const IVYSAUR      ; a6
	const VENUSAUR     ; a7
	const SUDOWOODO    ; a8
	const KOFFING      ; a9
	const WEEZING      ; aa
	const GRIMER       ; ab
	const MUK          ; ac
	const MAGBY        ; ad
	const MAGMAR       ; ae
	const MAGMORTAR    ; af
	const SABLEYE      ; b0
	const CHARMANDER   ; b1
	const CHARMELEON   ; b2
	const CHARIZARD    ; b3
	const MILTANK      ; b4
	const TAUROS       ; b5
	const TORCHIC      ; b6
	const COMBUSKEN    ; b7
	const BLAZIKEN     ; b8
	const LAPRAS       ; b9
	const SHELLDER     ; ba
	const CLOYSTER     ; bb
	const STARYU       ; bc
	const STARMIE      ; bd
	const VIKAVOLT     ; be
	const ELEKID       ; bf
	const ELECTABUZZ   ; c0
	const ELECTIVIRE   ; c1
	const DUSKULL      ; c2
	const DUSCLOPS     ; c3
	const DUSKNOIR     ; c4
	const MAGNEMITE    ; c5
	const MAGNETON     ; c6
	const MAGNEZONE    ; c7
	const EELEKTROSS   ; c8
	const SHUCKLE      ; c9
	const CORSOLA      ; ca
	const CHINCHOU     ; cb
	const LANTURN      ; cc
	const TENTACOOL    ; cd
	const TENTACRUEL   ; ce
	const MAREANIE     ; cf
	const TOXAPEX      ; d0
	const HORSEA       ; d1
	const SEADRA       ; d2
	const KINGDRA      ; d3
	const DHELMISE     ; d4
	const DRAGALGE     ; d5
	const CLEFFA       ; d6
	const CLEFAIRY     ; d7
	const CLEFABLE     ; d8
	const SOLROCK      ; d9
	const LUNATONE     ; da
	const SQUIRTLE     ; db
	const WARTORTLE    ; dc
	const BLASTOISE    ; dd
	const MURKROW      ; de
	const HONCHKROW    ; df
	const NATU         ; e0
	const XATU         ; e1
	const MUDKIP       ; e2
	const MARSHTOMP    ; e3
	const SWAMPERT     ; e4
	const JUMPLUFF     ; e5
	const SNOVER       ; e6
	const ABOMASNOW    ; e7
	const TREECKO      ; e8
	const GROVYLE      ; e9
	const SCEPTILE     ; ea
	const DELIBIRD     ; eb
	const SMOOCHUM     ; ec
	const JYNX         ; ed
	const SNORUNT      ; ee
	const GLALIE       ; ef
	const FROSLASS     ; f0
	const SWINUB       ; f1
	const PILOSWINE    ; f2
	const MAMOSWINE    ; f3
	const SNEASEL      ; f4

	; third 115 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f5
	const SNEASEL_H    ; f6
	const SNEASLER     ; f7
	const CRABOMINABLE ; f8
	const DONDOZO      ; f9
	const CYCLIZAR     ; fa
	const SKARMORY     ; fb
	const TORTERRA     ; fc
	const LITWICK      ; fd
	const LAMPENT      ; fe
	const CHANDELURE   ; ff
	const MIMIKYU      ; 100
	const DIGLETT_A    ; 101
	const DUGTRIO_A    ; 102
	const GEODUDE_A    ; 103
	const GRAVELER_A   ; 104
	const GOLEM_A      ; 105
	const VOLTORB_H    ; 106
	const ELECTRODE_H  ; 107
	const GROWLITHE_H  ; 108
	const ARCANINE_H   ; 109
	const EXEGGCUTE    ; 10a
	const EXEGGUTOR    ; 10b
	const NIDORAN_F    ; 10c
	const NIDORINA     ; 10d
	const NIDOQUEEN    ; 10e
	const NIDORAN_M    ; 10f
	const NIDORINO     ; 110
	const NIDOKING     ; 111
	const RIOLU        ; 112
	const LUCARIO      ; 113
	const ARON         ; 114
	const LAIRON       ; 115
	const AGGRON       ; 116
	const AEGISLASH    ; 117
	const MISDREAVUS   ; 118
	const MISMAGIUS    ; 119
	const CHANSEY      ; 11a
	const BLISSEY      ; 11b
	const ROWLET       ; 11c
	const DARTRIX      ; 11d
	const DECIDUEYE    ; 11e
	const LITTEN       ; 11f
	const TORRACAT     ; 120
	const INCINEROAR   ; 121
	const POPPLIO      ; 122
	const BRIONNE      ; 123
	const PRIMARINA    ; 124
	const EXPLOUD      ; 125
	const MUNCHLAX     ; 126
	const SNORLAX      ; 127
	const AXEW         ; 128
	const FRAXURE      ; 129
	const HAXORUS      ; 12a
	const DRATINI      ; 12b
	const DRAGONAIR    ; 12c
	const DRAGONITE    ; 12d
	const LARVITAR     ; 12e
	const PUPITAR      ; 12f
	const TYRANITAR    ; 130
	const BAGON        ; 131
	const SHELGON      ; 132
	const SALAMENCE    ; 133
	const BELDUM       ; 134
	const METANG       ; 135
	const METAGROSS    ; 136
	const DEINO        ; 137
	const ZWEILOUS     ; 138
	const HYDREIGON    ; 139
	const GOODRA       ; 13a
	const DREEPY       ; 13b
	const DRAKLOAK     ; 13c
	const DRAGAPULT    ; 13d
	const BAXCALIBUR   ; 13e
	const PORYGON      ; 13f
	const PORYGON2     ; 140
	const PORYGONZ     ; 141
	const OMANYTE      ; 142
	const OMASTAR      ; 143
	const LILEEP       ; 144
	const CRADILY      ; 145
	const AERODACTYL   ; 146
	const DURALUDON    ; 147
	const ROTOM        ; 148
	const ABSOL        ; 149
	const GHOLDENGO    ; 14a
	const VOLCANION    ; 14b
	const DARKRAI      ; 14c
	const MELMETAL     ; 14d
	const ARTICUNO     ; 14e
	const ZAPDOS       ; 14f
	const MOLTRES      ; 150
	const LUGIA        ; 151
	const RAIKOU       ; 152
	const ENTEI        ; 153
	const SUICUNE      ; 154
	const HO_OH        ; 155
	const LATIAS       ; 156
	const LATIOS       ; 157
	const KYOGRE       ; 158
	const GROUDON      ; 159
	const RAYQUAZA     ; 15a
	const REGIROCK     ; 15b
	const REGICE       ; 15c
	const REGISTEEL    ; 15d
	const REGIELEKI    ; 15e
	const REGIDRAGO    ; 15f
	const REGIGIGAS    ; 160
	const UNOWN        ; 161
	const NOWN         ; 162
	const JIRACHI      ; 163
	const CELEBI       ; 164
	const DITTO        ; 165
	const MEW          ; 166
	const MEWTWO       ; 167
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
