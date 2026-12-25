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

	; first 127 pokemon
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
	const LUXRAY       ; 41
	const AZURILL      ; 42
	const MARILL       ; 43
	const AZUMARILL    ; 44
	const POLIWAG      ; 45
	const POLIWHIRL    ; 46
	const POLIWRATH    ; 47
	const POLITOED     ; 48
	const LOTAD        ; 49
	const LOMBRE       ; 4a
	const LUDICOLO     ; 4b
	const DRILBUR      ; 4c
	const EXCADRILL    ; 4d
	const ORTHWORM     ; 4e
	const TEDDIURSA    ; 4f
	const URSARING     ; 50
	const URSALUNA     ; 51
	const URSALUNA_B   ; 52
	const MAWILE       ; 53
	const SOLOSIS      ; 54
	const RHYHORN      ; 55
	const RHYDON       ; 56
	const RHYPERIOR    ; 57
	const DUOSION      ; 58
	const REUNICLUS    ; 59
	const GASTLY       ; 5a
	const HAUNTER      ; 5b
	const GENGAR       ; 5c
	const SMEARGLE     ; 5d
	const COTTONEE     ; 5e
	const WHIMSICOTT   ; 5f
	const SWABLU       ; 60
	const ALTARIA      ; 61
	const YANMA        ; 62
	const YANMEGA      ; 63
	const SKORUPI      ; 64
	const DRAPION      ; 65
	const WOOPER       ; 66
	const QUAGSIRE     ; 67
	const HOUNDOUR     ; 68
	const HOUNDOOM     ; 69
	const MAGIKARP     ; 6a
	const GYARADOS     ; 6b
	const FEEBAS       ; 6c
	const MILOTIC      ; 6d
	const GLIGAR       ; 6e
	const GLISCOR      ; 6f
	const MACHOP       ; 70
	const MACHOKE      ; 71
	const MACHAMP      ; 72
	const GIBLE        ; 73
	const GABITE       ; 74
	const GARCHOMP     ; 75
	const ONIX         ; 76
	const STEELIX      ; 77
	const SPEAROW      ; 78
	const FEAROW       ; 79
	const DODUO        ; 7a
	const DODRIO       ; 7b
	const PONYTA       ; 7c
	const RAPIDASH     ; 7d
	const PONYTA_G     ; 7e
	const RAPIDASH_G   ; 7f

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 80
	const SLOWBRO      ; 81
	const SLOWKING     ; 82
	const SLOWPOKE_G   ; 83
	const SLOWBRO_G    ; 84
	const SLOWKING_G   ; 85
	const SHROOMISH    ; 86
	const BRELOOM      ; 87
	const TANGELA      ; 88
	const TANGROWTH    ; 89
	const FOONGUS      ; 8a
	const AMOONGUSS    ; 8b
	const VENIPEDE     ; 8c
	const WHIRLIPEDE   ; 8d
	const SCOLIPEDE    ; 8e
	const LARVESTA     ; 8f
	const VOLCARONA    ; 90
	const SCYTHER      ; 91
	const SCIZOR       ; 92
	const KLEAVOR      ; 93
	const KARRABLAST   ; 94
	const ESCAVALIER   ; 95
	const SHELMET      ; 96
	const ACCELGOR     ; 97
	const MANKEY       ; 98
	const PRIMEAPE     ; 99
	const ANNIHILAPE   ; 9a
	const FERROSEED    ; 9b
	const FERROTHORN   ; 9c
	const HERACROSS    ; 9d
	const BUDEW        ; 9e
	const ROSELIA      ; 9f
	const ROSERADE     ; a0
	const ABRA         ; a1
	const KADABRA      ; a2
	const ALAKAZAM     ; a3
	const MEOWTH       ; a4
	const PERSIAN      ; a5
	const SNUBBULL     ; a6
	const GRANBULL     ; a7
	const DROWZEE      ; a8
	const HYPNO        ; a9
	const MR__MIME     ; aa
	const VULPIX       ; ab
	const NINETALES    ; ac
	const VULPIX_A     ; ad
	const NINETALES_A  ; ae
	const BULBASAUR    ; af
	const IVYSAUR      ; b0
	const VENUSAUR     ; b1
	const SUDOWOODO    ; b2
	const KOFFING      ; b3
	const WEEZING      ; b4
	const GRIMER       ; b5
	const MUK          ; b6
	const MAGBY        ; b7
	const MAGMAR       ; b8
	const MAGMORTAR    ; b9
	const SABLEYE      ; ba
	const CHARMANDER   ; bb
	const CHARMELEON   ; bc
	const CHARIZARD    ; bd
	const MILTANK      ; be
	const TAUROS       ; bf
	const TORCHIC      ; c0
	const COMBUSKEN    ; c1
	const BLAZIKEN     ; c2
	const LAPRAS       ; c3
	const SHELLDER     ; c4
	const CLOYSTER     ; c5
	const STARYU       ; c6
	const STARMIE      ; c7
	const VIKAVOLT     ; c8
	const ELEKID       ; c9
	const ELECTABUZZ   ; ca
	const ELECTIVIRE   ; cb
	const DUSKULL      ; cc
	const DUSCLOPS     ; cd
	const DUSKNOIR     ; ce
	const MAGNEMITE    ; cf
	const MAGNETON     ; d0
	const MAGNEZONE    ; d1
	const EELEKTROSS   ; d2
	const SHUCKLE      ; d3
	const CORSOLA      ; d4
	const CHINCHOU     ; d5
	const LANTURN      ; d6
	const TENTACOOL    ; d7
	const TENTACRUEL   ; d8
	const MAREANIE     ; d9
	const TOXAPEX      ; da
	const HORSEA       ; db
	const SEADRA       ; dc
	const KINGDRA      ; dd
	const DHELMISE     ; de
	const DRAGALGE     ; df
	const CLEFFA       ; e0
	const CLEFAIRY     ; e1
	const CLEFABLE     ; e2
	const SOLROCK      ; e3
	const LUNATONE     ; e4
	const ROGGENROLA   ; e5
	const BOLDORE      ; e6
	const GIGALITH     ; e7
	const SQUIRTLE     ; e8
	const WARTORTLE    ; e9
	const BLASTOISE    ; ea
	const MURKROW      ; eb
	const HONCHKROW    ; ec
	const NATU         ; ed
	const XATU         ; ee
	const MUDKIP       ; ef
	const MARSHTOMP    ; f0
	const SWAMPERT     ; f1
	const HOPPIP       ; f2
	const SKIPLOOM     ; f3
	const JUMPLUFF     ; f4
	const SNOVER       ; f5
	const ABOMASNOW    ; f6
	const TREECKO      ; f7
	const GROVYLE      ; f8
	const SCEPTILE     ; f9
	const DELIBIRD     ; fa
	const SMOOCHUM     ; fb
	const JYNX         ; fc
	const SNORUNT      ; fd
	const GLALIE       ; fe
	const FROSLASS     ; ff
	const SWINUB       ; 100
	const PILOSWINE    ; 101
	const MAMOSWINE    ; 102

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 103
	const WEAVILE      ; 104
	const SNEASEL_H    ; 105
	const SNEASLER     ; 106
	const CRABOMINABLE ; 107
	const DONDOZO      ; 108
	const CYCLIZAR     ; 109
	const SKARMORY     ; 10a
	const TORTERRA     ; 10b
	const LITWICK      ; 10c
	const LAMPENT      ; 10d
	const CHANDELURE   ; 10e
	const MIMIKYU      ; 10f
	const DIGLETT_A    ; 110
	const DUGTRIO_A    ; 111
	const GEODUDE_A    ; 112
	const GRAVELER_A   ; 113
	const GOLEM_A      ; 114
	const VOLTORB_H    ; 115
	const ELECTRODE_H  ; 116
	const GROWLITHE_H  ; 117
	const ARCANINE_H   ; 118
	const EXEGGCUTE    ; 119
	const EXEGGUTOR    ; 11a
	const NIDORAN_F    ; 11b
	const NIDORINA     ; 11c
	const NIDOQUEEN    ; 11d
	const NIDORAN_M    ; 11e
	const NIDORINO     ; 11f
	const NIDOKING     ; 120
	const RIOLU        ; 121
	const LUCARIO      ; 122
	const ARON         ; 123
	const LAIRON       ; 124
	const AGGRON       ; 125
	const AEGISLASH    ; 126
	const MISDREAVUS   ; 127
	const MISMAGIUS    ; 128
	const HAPPINY      ; 129
	const CHANSEY      ; 12a
	const BLISSEY      ; 12b
	const ROWLET       ; 12c
	const DARTRIX      ; 12d
	const DECIDUEYE    ; 12e
	const LITTEN       ; 12f
	const TORRACAT     ; 130
	const INCINEROAR   ; 131
	const POPPLIO      ; 132
	const BRIONNE      ; 133
	const PRIMARINA    ; 134
	const EXPLOUD      ; 135
	const MUNCHLAX     ; 136
	const SNORLAX      ; 137
	const AXEW         ; 138
	const FRAXURE      ; 139
	const HAXORUS      ; 13a
	const DRATINI      ; 13b
	const DRAGONAIR    ; 13c
	const DRAGONITE    ; 13d
	const LARVITAR     ; 13e
	const PUPITAR      ; 13f
	const TYRANITAR    ; 140
	const BAGON        ; 141
	const SHELGON      ; 142
	const SALAMENCE    ; 143
	const BELDUM       ; 144
	const METANG       ; 145
	const METAGROSS    ; 146
	const DEINO        ; 147
	const ZWEILOUS     ; 148
	const HYDREIGON    ; 149
	const GOODRA       ; 14a
	const DREEPY       ; 14b
	const DRAKLOAK     ; 14c
	const DRAGAPULT    ; 14d
	const BAXCALIBUR   ; 14e
	const PORYGON      ; 14f
	const PORYGON2     ; 150
	const PORYGONZ     ; 151
	const OMANYTE      ; 152
	const OMASTAR      ; 153
	const LILEEP       ; 154
	const CRADILY      ; 155
	const AERODACTYL   ; 156
	const DURALUDON    ; 157
	const ROTOM        ; 158
	const ABSOL        ; 159
	const GHOLDENGO    ; 15a
	const VOLCANION    ; 15b
	const DARKRAI      ; 15c
	const MELMETAL     ; 15d
	const ARTICUNO     ; 15e
	const ZAPDOS       ; 15f
	const MOLTRES      ; 160
	const LUGIA        ; 161
	const RAIKOU       ; 162
	const ENTEI        ; 163
	const SUICUNE      ; 164
	const HO_OH        ; 165
	const LATIAS       ; 166
	const LATIOS       ; 167
	const KYOGRE       ; 168
	const GROUDON      ; 169
	const RAYQUAZA     ; 16a
	const REGIROCK     ; 16b
	const REGICE       ; 16c
	const REGISTEEL    ; 16d
	const REGIELEKI    ; 16e
	const REGIDRAGO    ; 16f
	const REGIGIGAS    ; 170
	const UNOWN        ; 171
	const NOWN         ; 172
	const JIRACHI      ; 173
	const CELEBI       ; 174
	const DITTO        ; 175
	const MEW          ; 176
	const MEWTWO       ; 177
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
