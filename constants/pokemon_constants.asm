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

	; first 126 pokemon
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
	const HELIOPTILE   ; 27
	const HELIOLISK    ; 28
	const PIDGEY       ; 29
	const PIDGEOTTO    ; 2a
	const PIDGEOT      ; 2b
	const SPINARAK     ; 2c
	const ARIADOS      ; 2d
	const HOOTHOOT     ; 2e
	const NOCTOWL      ; 2f
	const ZUBAT        ; 30
	const GOLBAT       ; 31
	const CROBAT       ; 32
	const PHANPY       ; 33
	const DONPHAN      ; 34
	const BALTOY       ; 35
	const CLAYDOL      ; 36
	const BRONZOR      ; 37
	const BRONZONG     ; 38
	const BELLSPROUT   ; 39
	const WEEPINBELL   ; 3a
	const VICTREEBEL   ; 3b
	const MAREEP       ; 3c
	const FLAAFFY      ; 3d
	const AMPHAROS     ; 3e
	const ELECTRIKE    ; 3f
	const MANECTRIC    ; 40
	const AZURILL      ; 41
	const MARILL       ; 42
	const AZUMARILL    ; 43
	const POLIWAG      ; 44
	const POLIWHIRL    ; 45
	const POLIWRATH    ; 46
	const POLITOED     ; 47
	const LOTAD        ; 48
	const LOMBRE       ; 49
	const LUDICOLO     ; 4a
	const DRILBUR      ; 4b
	const EXCADRILL    ; 4c
	const ORTHWORM     ; 4d
	const TEDDIURSA    ; 4e
	const URSARING     ; 4f
	const URSALUNA     ; 50
	const URSALUNA_B   ; 51
	const MAWILE       ; 52
	const SOLOSIS      ; 53
	const RHYHORN      ; 54
	const RHYDON       ; 55
	const RHYPERIOR    ; 56
	const DUOSION      ; 57
	const REUNICLUS    ; 58
	const GASTLY       ; 59
	const HAUNTER      ; 5a
	const GENGAR       ; 5b
	const SMEARGLE     ; 5c
	const COTTONEE     ; 5d
	const WHIMSICOTT   ; 5e
	const SWABLU       ; 5f
	const ALTARIA      ; 60
	const YANMA        ; 61
	const YANMEGA      ; 62
	const SKORUPI      ; 63
	const DRAPION      ; 64
	const WOOPER       ; 65
	const QUAGSIRE     ; 66
	const HOUNDOUR     ; 67
	const HOUNDOOM     ; 68
	const MAGIKARP     ; 69
	const GYARADOS     ; 6a
	const FEEBAS       ; 6b
	const MILOTIC      ; 6c
	const GLIGAR       ; 6d
	const GLISCOR      ; 6e
	const MACHOP       ; 6f
	const MACHOKE      ; 70
	const MACHAMP      ; 71
	const GIBLE        ; 72
	const GABITE       ; 73
	const GARCHOMP     ; 74
	const ONIX         ; 75
	const STEELIX      ; 76
	const SPEAROW      ; 77
	const FEAROW       ; 78
	const DODUO        ; 79
	const DODRIO       ; 7a
	const PONYTA       ; 7b
	const RAPIDASH     ; 7c
	const PONYTA_G     ; 7d
	const RAPIDASH_G   ; 7e

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7f
	const SLOWBRO      ; 80
	const SLOWKING     ; 81
	const SLOWPOKE_G   ; 82
	const SLOWBRO_G    ; 83
	const SLOWKING_G   ; 84
	const SHROOMISH    ; 85
	const BRELOOM      ; 86
	const TANGELA      ; 87
	const TANGROWTH    ; 88
	const FOONGUS      ; 89
	const AMOONGUSS    ; 8a
	const VENIPEDE     ; 8b
	const WHIRLIPEDE   ; 8c
	const SCOLIPEDE    ; 8d
	const LARVESTA     ; 8e
	const VOLCARONA    ; 8f
	const SCYTHER      ; 90
	const SCIZOR       ; 91
	const KLEAVOR      ; 92
	const KARRABLAST   ; 93
	const ESCAVALIER   ; 94
	const SHELMET      ; 95
	const ACCELGOR     ; 96
	const MANKEY       ; 97
	const PRIMEAPE     ; 98
	const ANNIHILAPE   ; 99
	const FERROSEED    ; 9a
	const FERROTHORN   ; 9b
	const HERACROSS    ; 9c
	const BUDEW        ; 9d
	const ROSELIA      ; 9e
	const ROSERADE     ; 9f
	const ABRA         ; a0
	const KADABRA      ; a1
	const ALAKAZAM     ; a2
	const MEOWTH       ; a3
	const PERSIAN      ; a4
	const SNUBBULL     ; a5
	const GRANBULL     ; a6
	const DROWZEE      ; a7
	const HYPNO        ; a8
	const MR__MIME     ; a9
	const VULPIX       ; aa
	const NINETALES    ; ab
	const VULPIX_A     ; ac
	const NINETALES_A  ; ad
	const BULBASAUR    ; ae
	const IVYSAUR      ; af
	const VENUSAUR     ; b0
	const SUDOWOODO    ; b1
	const KOFFING      ; b2
	const WEEZING      ; b3
	const GRIMER       ; b4
	const MUK          ; b5
	const MAGBY        ; b6
	const MAGMAR       ; b7
	const MAGMORTAR    ; b8
	const SABLEYE      ; b9
	const CHARMANDER   ; ba
	const CHARMELEON   ; bb
	const CHARIZARD    ; bc
	const MILTANK      ; bd
	const TAUROS       ; be
	const TORCHIC      ; bf
	const COMBUSKEN    ; c0
	const BLAZIKEN     ; c1
	const LAPRAS       ; c2
	const SHELLDER     ; c3
	const CLOYSTER     ; c4
	const STARYU       ; c5
	const STARMIE      ; c6
	const VIKAVOLT     ; c7
	const ELEKID       ; c8
	const ELECTABUZZ   ; c9
	const ELECTIVIRE   ; ca
	const DUSKULL      ; cb
	const DUSCLOPS     ; cc
	const DUSKNOIR     ; cd
	const MAGNEMITE    ; ce
	const MAGNETON     ; cf
	const MAGNEZONE    ; d0
	const EELEKTROSS   ; d1
	const SHUCKLE      ; d2
	const CORSOLA      ; d3
	const CHINCHOU     ; d4
	const LANTURN      ; d5
	const TENTACOOL    ; d6
	const TENTACRUEL   ; d7
	const MAREANIE     ; d8
	const TOXAPEX      ; d9
	const HORSEA       ; da
	const SEADRA       ; db
	const KINGDRA      ; dc
	const DHELMISE     ; dd
	const DRAGALGE     ; de
	const CLEFFA       ; df
	const CLEFAIRY     ; e0
	const CLEFABLE     ; e1
	const SOLROCK      ; e2
	const LUNATONE     ; e3
	const ROGGENROLA   ; e4
	const BOLDORE      ; e5
	const GIGALITH     ; e6
	const SQUIRTLE     ; e7
	const WARTORTLE    ; e8
	const BLASTOISE    ; e9
	const MURKROW      ; ea
	const HONCHKROW    ; eb
	const NATU         ; ec
	const XATU         ; ed
	const MUDKIP       ; ee
	const MARSHTOMP    ; ef
	const SWAMPERT     ; f0
	const HOPPIP       ; f1
	const SKIPLOOM     ; f2
	const JUMPLUFF     ; f3
	const SNOVER       ; f4
	const ABOMASNOW    ; f5
	const TREECKO      ; f6
	const GROVYLE      ; f7
	const SCEPTILE     ; f8
	const DELIBIRD     ; f9
	const SMOOCHUM     ; fa
	const JYNX         ; fb
	const SNORUNT      ; fc
	const GLALIE       ; fd
	const FROSLASS     ; fe
	const SWINUB       ; ff
	const PILOSWINE    ; 100
	const MAMOSWINE    ; 101

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 102
	const WEAVILE      ; 103
	const SNEASEL_H    ; 104
	const SNEASLER     ; 105
	const CRABOMINABLE ; 106
	const DONDOZO      ; 107
	const CYCLIZAR     ; 108
	const SKARMORY     ; 109
	const TORTERRA     ; 10a
	const LITWICK      ; 10b
	const LAMPENT      ; 10c
	const CHANDELURE   ; 10d
	const MIMIKYU      ; 10e
	const DIGLETT_A    ; 10f
	const DUGTRIO_A    ; 110
	const GEODUDE_A    ; 111
	const GRAVELER_A   ; 112
	const GOLEM_A      ; 113
	const VOLTORB_H    ; 114
	const ELECTRODE_H  ; 115
	const GROWLITHE_H  ; 116
	const ARCANINE_H   ; 117
	const EXEGGCUTE    ; 118
	const EXEGGUTOR    ; 119
	const NIDORAN_F    ; 11a
	const NIDORINA     ; 11b
	const NIDOQUEEN    ; 11c
	const NIDORAN_M    ; 11d
	const NIDORINO     ; 11e
	const NIDOKING     ; 11f
	const RIOLU        ; 120
	const LUCARIO      ; 121
	const ARON         ; 122
	const LAIRON       ; 123
	const AGGRON       ; 124
	const AEGISLASH    ; 125
	const MISDREAVUS   ; 126
	const MISMAGIUS    ; 127
	const HAPPINY      ; 128
	const CHANSEY      ; 129
	const BLISSEY      ; 12a
	const ROWLET       ; 12b
	const DARTRIX      ; 12c
	const DECIDUEYE    ; 12d
	const LITTEN       ; 12e
	const TORRACAT     ; 12f
	const INCINEROAR   ; 130
	const POPPLIO      ; 131
	const BRIONNE      ; 132
	const PRIMARINA    ; 133
	const EXPLOUD      ; 134
	const MUNCHLAX     ; 135
	const SNORLAX      ; 136
	const AXEW         ; 137
	const FRAXURE      ; 138
	const HAXORUS      ; 139
	const DRATINI      ; 13a
	const DRAGONAIR    ; 13b
	const DRAGONITE    ; 13c
	const LARVITAR     ; 13d
	const PUPITAR      ; 13e
	const TYRANITAR    ; 13f
	const BAGON        ; 140
	const SHELGON      ; 141
	const SALAMENCE    ; 142
	const BELDUM       ; 143
	const METANG       ; 144
	const METAGROSS    ; 145
	const DEINO        ; 146
	const ZWEILOUS     ; 147
	const HYDREIGON    ; 148
	const GOODRA       ; 149
	const DREEPY       ; 14a
	const DRAKLOAK     ; 14b
	const DRAGAPULT    ; 14c
	const BAXCALIBUR   ; 14d
	const PORYGON      ; 14e
	const PORYGON2     ; 14f
	const PORYGONZ     ; 150
	const OMANYTE      ; 151
	const OMASTAR      ; 152
	const LILEEP       ; 153
	const CRADILY      ; 154
	const AERODACTYL   ; 155
	const DURALUDON    ; 156
	const ROTOM        ; 157
	const ABSOL        ; 158
	const GHOLDENGO    ; 159
	const VOLCANION    ; 15a
	const DARKRAI      ; 15b
	const MELMETAL     ; 15c
	const ARTICUNO     ; 15d
	const ZAPDOS       ; 15e
	const MOLTRES      ; 15f
	const LUGIA        ; 160
	const RAIKOU       ; 161
	const ENTEI        ; 162
	const SUICUNE      ; 163
	const HO_OH        ; 164
	const LATIAS       ; 165
	const LATIOS       ; 166
	const KYOGRE       ; 167
	const GROUDON      ; 168
	const RAYQUAZA     ; 169
	const REGIROCK     ; 16a
	const REGICE       ; 16b
	const REGISTEEL    ; 16c
	const REGIELEKI    ; 16d
	const REGIDRAGO    ; 16e
	const REGIGIGAS    ; 16f
	const UNOWN        ; 170
	const NOWN         ; 171
	const JIRACHI      ; 172
	const CELEBI       ; 173
	const DITTO        ; 174
	const MEW          ; 175
	const MEWTWO       ; 176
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
