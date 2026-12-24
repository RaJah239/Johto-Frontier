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

	; first 119 pokemon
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
	const AZURILL      ; 3d
	const MARILL       ; 3e
	const AZUMARILL    ; 3f
	const POLIWAG      ; 40
	const POLIWHIRL    ; 41
	const POLIWRATH    ; 42
	const POLITOED     ; 43
	const DRILBUR      ; 44
	const EXCADRILL    ; 45
	const ORTHWORM     ; 46
	const TEDDIURSA    ; 47
	const URSARING     ; 48
	const URSALUNA     ; 49
	const URSALUNA_B   ; 4a
	const MAWILE       ; 4b
	const SOLOSIS      ; 4c
	const RHYHORN      ; 4d
	const RHYDON       ; 4e
	const RHYPERIOR    ; 4f
	const DUOSION      ; 50
	const REUNICLUS    ; 51
	const GASTLY       ; 52
	const HAUNTER      ; 53
	const GENGAR       ; 54
	const SMEARGLE     ; 55
	const COTTONEE     ; 56
	const WHIMSICOTT   ; 57
	const SWABLU       ; 58
	const ALTARIA      ; 59
	const YANMA        ; 5a
	const YANMEGA      ; 5b
	const SKORUPI      ; 5c
	const DRAPION      ; 5d
	const WOOPER       ; 5e
	const QUAGSIRE     ; 5f
	const HOUNDOUR     ; 60
	const HOUNDOOM     ; 61
	const MAGIKARP     ; 62
	const GYARADOS     ; 63
	const FEEBAS       ; 64
	const MILOTIC      ; 65
	const GLIGAR       ; 66
	const GLISCOR      ; 67
	const MACHOP       ; 68
	const MACHOKE      ; 69
	const MACHAMP      ; 6a
	const GIBLE        ; 6b
	const GABITE       ; 6c
	const GARCHOMP     ; 6d
	const ONIX         ; 6e
	const STEELIX      ; 6f
	const SPEAROW      ; 70
	const FEAROW       ; 71
	const DODUO        ; 72
	const DODRIO       ; 73
	const PONYTA       ; 74
	const RAPIDASH     ; 75
	const PONYTA_G     ; 76
	const RAPIDASH_G   ; 77

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 78
	const SLOWBRO      ; 79
	const SLOWKING     ; 7a
	const SLOWPOKE_G   ; 7b
	const SLOWBRO_G    ; 7c
	const SLOWKING_G   ; 7d
	const SHROOMISH    ; 7e
	const BRELOOM      ; 7f
	const TANGELA      ; 80
	const TANGROWTH    ; 81
	const FOONGUS      ; 82
	const AMOONGUSS    ; 83
	const VENIPEDE     ; 84
	const WHIRLIPEDE   ; 85
	const SCOLIPEDE    ; 86
	const LARVESTA     ; 87
	const VOLCARONA    ; 88
	const SCYTHER      ; 89
	const SCIZOR       ; 8a
	const KLEAVOR      ; 8b
	const KARRABLAST   ; 8c
	const ESCAVALIER   ; 8d
	const SHELMET      ; 8e
	const ACCELGOR     ; 8f
	const MANKEY       ; 90
	const PRIMEAPE     ; 91
	const ANNIHILAPE   ; 92
	const FERROSEED    ; 93
	const FERROTHORN   ; 94
	const HERACROSS    ; 95
	const BUDEW        ; 96
	const ROSELIA      ; 97
	const ROSERADE     ; 98
	const ABRA         ; 99
	const KADABRA      ; 9a
	const ALAKAZAM     ; 9b
	const MEOWTH       ; 9c
	const PERSIAN      ; 9d
	const SNUBBULL     ; 9e
	const GRANBULL     ; 9f
	const DROWZEE      ; a0
	const HYPNO        ; a1
	const MR__MIME     ; a2
	const VULPIX       ; a3
	const NINETALES    ; a4
	const VULPIX_A     ; a5
	const NINETALES_A  ; a6
	const BULBASAUR    ; a7
	const IVYSAUR      ; a8
	const VENUSAUR     ; a9
	const SUDOWOODO    ; aa
	const KOFFING      ; ab
	const WEEZING      ; ac
	const GRIMER       ; ad
	const MUK          ; ae
	const MAGBY        ; af
	const MAGMAR       ; b0
	const MAGMORTAR    ; b1
	const SABLEYE      ; b2
	const CHARMANDER   ; b3
	const CHARMELEON   ; b4
	const CHARIZARD    ; b5
	const MILTANK      ; b6
	const TAUROS       ; b7
	const TORCHIC      ; b8
	const COMBUSKEN    ; b9
	const BLAZIKEN     ; ba
	const LAPRAS       ; bb
	const SHELLDER     ; bc
	const CLOYSTER     ; bd
	const STARYU       ; be
	const STARMIE      ; bf
	const VIKAVOLT     ; c0
	const ELEKID       ; c1
	const ELECTABUZZ   ; c2
	const ELECTIVIRE   ; c3
	const DUSKULL      ; c4
	const DUSCLOPS     ; c5
	const DUSKNOIR     ; c6
	const MAGNEMITE    ; c7
	const MAGNETON     ; c8
	const MAGNEZONE    ; c9
	const EELEKTROSS   ; ca
	const SHUCKLE      ; cb
	const CORSOLA      ; cc
	const CHINCHOU     ; cd
	const LANTURN      ; ce
	const TENTACOOL    ; cf
	const TENTACRUEL   ; d0
	const MAREANIE     ; d1
	const TOXAPEX      ; d2
	const HORSEA       ; d3
	const SEADRA       ; d4
	const KINGDRA      ; d5
	const DHELMISE     ; d6
	const DRAGALGE     ; d7
	const CLEFFA       ; d8
	const CLEFAIRY     ; d9
	const CLEFABLE     ; da
	const SOLROCK      ; db
	const LUNATONE     ; dc
	const ROGGENROLA   ; dd
	const BOLDORE      ; de
	const GIGALITH     ; df
	const SQUIRTLE     ; e0
	const WARTORTLE    ; e1
	const BLASTOISE    ; e2
	const MURKROW      ; e3
	const HONCHKROW    ; e4
	const NATU         ; e5
	const XATU         ; e6
	const MUDKIP       ; e7
	const MARSHTOMP    ; e8
	const SWAMPERT     ; e9
	const HOPPIP       ; ea
	const SKIPLOOM     ; eb
	const JUMPLUFF     ; ec
	const SNOVER       ; ed
	const ABOMASNOW    ; ee
	const TREECKO      ; ef
	const GROVYLE      ; f0
	const SCEPTILE     ; f1
	const DELIBIRD     ; f2
	const SMOOCHUM     ; f3
	const JYNX         ; f4
	const SNORUNT      ; f5
	const GLALIE       ; f6
	const FROSLASS     ; f7
	const SWINUB       ; f8
	const PILOSWINE    ; f9
	const MAMOSWINE    ; fa

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; fb
	const WEAVILE      ; fc
	const SNEASEL_H    ; fd
	const SNEASLER     ; fe
	const CRABOMINABLE ; ff
	const DONDOZO      ; 100
	const CYCLIZAR     ; 101
	const SKARMORY     ; 102
	const TORTERRA     ; 103
	const LITWICK      ; 104
	const LAMPENT      ; 105
	const CHANDELURE   ; 106
	const MIMIKYU      ; 107
	const DIGLETT_A    ; 108
	const DUGTRIO_A    ; 109
	const GEODUDE_A    ; 10a
	const GRAVELER_A   ; 10b
	const GOLEM_A      ; 10c
	const VOLTORB_H    ; 10d
	const ELECTRODE_H  ; 10e
	const GROWLITHE_H  ; 10f
	const ARCANINE_H   ; 110
	const EXEGGCUTE    ; 111
	const EXEGGUTOR    ; 112
	const NIDORAN_F    ; 113
	const NIDORINA     ; 114
	const NIDOQUEEN    ; 115
	const NIDORAN_M    ; 116
	const NIDORINO     ; 117
	const NIDOKING     ; 118
	const RIOLU        ; 119
	const LUCARIO      ; 11a
	const ARON         ; 11b
	const LAIRON       ; 11c
	const AGGRON       ; 11d
	const AEGISLASH    ; 11e
	const MISDREAVUS   ; 11f
	const MISMAGIUS    ; 120
	const HAPPINY      ; 121
	const CHANSEY      ; 122
	const BLISSEY      ; 123
	const ROWLET       ; 124
	const DARTRIX      ; 125
	const DECIDUEYE    ; 126
	const LITTEN       ; 127
	const TORRACAT     ; 128
	const INCINEROAR   ; 129
	const POPPLIO      ; 12a
	const BRIONNE      ; 12b
	const PRIMARINA    ; 12c
	const EXPLOUD      ; 12d
	const MUNCHLAX     ; 12e
	const SNORLAX      ; 12f
	const AXEW         ; 130
	const FRAXURE      ; 131
	const HAXORUS      ; 132
	const DRATINI      ; 133
	const DRAGONAIR    ; 134
	const DRAGONITE    ; 135
	const LARVITAR     ; 136
	const PUPITAR      ; 137
	const TYRANITAR    ; 138
	const BAGON        ; 139
	const SHELGON      ; 13a
	const SALAMENCE    ; 13b
	const BELDUM       ; 13c
	const METANG       ; 13d
	const METAGROSS    ; 13e
	const DEINO        ; 13f
	const ZWEILOUS     ; 140
	const HYDREIGON    ; 141
	const GOODRA       ; 142
	const DREEPY       ; 143
	const DRAKLOAK     ; 144
	const DRAGAPULT    ; 145
	const BAXCALIBUR   ; 146
	const PORYGON      ; 147
	const PORYGON2     ; 148
	const PORYGONZ     ; 149
	const OMANYTE      ; 14a
	const OMASTAR      ; 14b
	const LILEEP       ; 14c
	const CRADILY      ; 14d
	const AERODACTYL   ; 14e
	const DURALUDON    ; 14f
	const ROTOM        ; 150
	const ABSOL        ; 151
	const GHOLDENGO    ; 152
	const VOLCANION    ; 153
	const DARKRAI      ; 154
	const MELMETAL     ; 155
	const ARTICUNO     ; 156
	const ZAPDOS       ; 157
	const MOLTRES      ; 158
	const LUGIA        ; 159
	const RAIKOU       ; 15a
	const ENTEI        ; 15b
	const SUICUNE      ; 15c
	const HO_OH        ; 15d
	const LATIAS       ; 15e
	const LATIOS       ; 15f
	const KYOGRE       ; 160
	const GROUDON      ; 161
	const RAYQUAZA     ; 162
	const REGIROCK     ; 163
	const REGICE       ; 164
	const REGISTEEL    ; 165
	const REGIELEKI    ; 166
	const REGIDRAGO    ; 167
	const REGIGIGAS    ; 168
	const UNOWN        ; 169
	const NOWN         ; 16a
	const JIRACHI      ; 16b
	const CELEBI       ; 16c
	const DITTO        ; 16d
	const MEW          ; 16e
	const MEWTWO       ; 16f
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
