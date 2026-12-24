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

	; second 131 pokemon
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
	const BOLDORE      ; dc
	const GIGALITH     ; dd
	const SQUIRTLE     ; de
	const WARTORTLE    ; df
	const BLASTOISE    ; e0
	const MURKROW      ; e1
	const HONCHKROW    ; e2
	const NATU         ; e3
	const XATU         ; e4
	const MUDKIP       ; e5
	const MARSHTOMP    ; e6
	const SWAMPERT     ; e7
	const JUMPLUFF     ; e8
	const SNOVER       ; e9
	const ABOMASNOW    ; ea
	const TREECKO      ; eb
	const GROVYLE      ; ec
	const SCEPTILE     ; ed
	const DELIBIRD     ; ee
	const SMOOCHUM     ; ef
	const JYNX         ; f0
	const SNORUNT      ; f1
	const GLALIE       ; f2
	const FROSLASS     ; f3
	const SWINUB       ; f4
	const PILOSWINE    ; f5
	const MAMOSWINE    ; f6
	const SNEASEL      ; f7

	; third 115 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const WEAVILE      ; f8
	const SNEASEL_H    ; f9
	const SNEASLER     ; fa
	const CRABOMINABLE ; fb
	const DONDOZO      ; fc
	const CYCLIZAR     ; fd
	const SKARMORY     ; fe
	const TORTERRA     ; ff
	const LITWICK      ; 100
	const LAMPENT      ; 101
	const CHANDELURE   ; 102
	const MIMIKYU      ; 103
	const DIGLETT_A    ; 104
	const DUGTRIO_A    ; 105
	const GEODUDE_A    ; 106
	const GRAVELER_A   ; 107
	const GOLEM_A      ; 108
	const VOLTORB_H    ; 109
	const ELECTRODE_H  ; 10a
	const GROWLITHE_H  ; 10b
	const ARCANINE_H   ; 10c
	const EXEGGCUTE    ; 10d
	const EXEGGUTOR    ; 10e
	const NIDORAN_F    ; 10f
	const NIDORINA     ; 110
	const NIDOQUEEN    ; 111
	const NIDORAN_M    ; 112
	const NIDORINO     ; 113
	const NIDOKING     ; 114
	const RIOLU        ; 115
	const LUCARIO      ; 116
	const ARON         ; 117
	const LAIRON       ; 118
	const AGGRON       ; 119
	const AEGISLASH    ; 11a
	const MISDREAVUS   ; 11b
	const MISMAGIUS    ; 11c
	const CHANSEY      ; 11d
	const BLISSEY      ; 11e
	const ROWLET       ; 11f
	const DARTRIX      ; 120
	const DECIDUEYE    ; 121
	const LITTEN       ; 122
	const TORRACAT     ; 123
	const INCINEROAR   ; 124
	const POPPLIO      ; 125
	const BRIONNE      ; 126
	const PRIMARINA    ; 127
	const EXPLOUD      ; 128
	const MUNCHLAX     ; 129
	const SNORLAX      ; 12a
	const AXEW         ; 12b
	const FRAXURE      ; 12c
	const HAXORUS      ; 12d
	const DRATINI      ; 12e
	const DRAGONAIR    ; 12f
	const DRAGONITE    ; 130
	const LARVITAR     ; 131
	const PUPITAR      ; 132
	const TYRANITAR    ; 133
	const BAGON        ; 134
	const SHELGON      ; 135
	const SALAMENCE    ; 136
	const BELDUM       ; 137
	const METANG       ; 138
	const METAGROSS    ; 139
	const DEINO        ; 13a
	const ZWEILOUS     ; 13b
	const HYDREIGON    ; 13c
	const GOODRA       ; 13d
	const DREEPY       ; 13e
	const DRAKLOAK     ; 13f
	const DRAGAPULT    ; 140
	const BAXCALIBUR   ; 141
	const PORYGON      ; 142
	const PORYGON2     ; 143
	const PORYGONZ     ; 144
	const OMANYTE      ; 145
	const OMASTAR      ; 146
	const LILEEP       ; 147
	const CRADILY      ; 148
	const AERODACTYL   ; 149
	const DURALUDON    ; 14a
	const ROTOM        ; 14b
	const ABSOL        ; 14c
	const GHOLDENGO    ; 14d
	const VOLCANION    ; 14e
	const DARKRAI      ; 14f
	const MELMETAL     ; 150
	const ARTICUNO     ; 151
	const ZAPDOS       ; 152
	const MOLTRES      ; 153
	const LUGIA        ; 154
	const RAIKOU       ; 155
	const ENTEI        ; 156
	const SUICUNE      ; 157
	const HO_OH        ; 158
	const LATIAS       ; 159
	const LATIOS       ; 15a
	const KYOGRE       ; 15b
	const GROUDON      ; 15c
	const RAYQUAZA     ; 15d
	const REGIROCK     ; 15e
	const REGICE       ; 15f
	const REGISTEEL    ; 160
	const REGIELEKI    ; 161
	const REGIDRAGO    ; 162
	const REGIGIGAS    ; 163
	const UNOWN        ; 164
	const NOWN         ; 165
	const JIRACHI      ; 166
	const CELEBI       ; 167
	const DITTO        ; 168
	const MEW          ; 169
	const MEWTWO       ; 16a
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
