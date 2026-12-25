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

	; first 124 pokemon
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
	const AZURILL      ; 3f
	const MARILL       ; 40
	const AZUMARILL    ; 41
	const POLIWAG      ; 42
	const POLIWHIRL    ; 43
	const POLIWRATH    ; 44
	const POLITOED     ; 45
	const LOTAD        ; 46
	const LOMBRE       ; 47
	const LUDICOLO     ; 48
	const DRILBUR      ; 49
	const EXCADRILL    ; 4a
	const ORTHWORM     ; 4b
	const TEDDIURSA    ; 4c
	const URSARING     ; 4d
	const URSALUNA     ; 4e
	const URSALUNA_B   ; 4f
	const MAWILE       ; 50
	const SOLOSIS      ; 51
	const RHYHORN      ; 52
	const RHYDON       ; 53
	const RHYPERIOR    ; 54
	const DUOSION      ; 55
	const REUNICLUS    ; 56
	const GASTLY       ; 57
	const HAUNTER      ; 58
	const GENGAR       ; 59
	const SMEARGLE     ; 5a
	const COTTONEE     ; 5b
	const WHIMSICOTT   ; 5c
	const SWABLU       ; 5d
	const ALTARIA      ; 5e
	const YANMA        ; 5f
	const YANMEGA      ; 60
	const SKORUPI      ; 61
	const DRAPION      ; 62
	const WOOPER       ; 63
	const QUAGSIRE     ; 64
	const HOUNDOUR     ; 65
	const HOUNDOOM     ; 66
	const MAGIKARP     ; 67
	const GYARADOS     ; 68
	const FEEBAS       ; 69
	const MILOTIC      ; 6a
	const GLIGAR       ; 6b
	const GLISCOR      ; 6c
	const MACHOP       ; 6d
	const MACHOKE      ; 6e
	const MACHAMP      ; 6f
	const GIBLE        ; 70
	const GABITE       ; 71
	const GARCHOMP     ; 72
	const ONIX         ; 73
	const STEELIX      ; 74
	const SPEAROW      ; 75
	const FEAROW       ; 76
	const DODUO        ; 77
	const DODRIO       ; 78
	const PONYTA       ; 79
	const RAPIDASH     ; 7a
	const PONYTA_G     ; 7b
	const RAPIDASH_G   ; 7c

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7d
	const SLOWBRO      ; 7e
	const SLOWKING     ; 7f
	const SLOWPOKE_G   ; 80
	const SLOWBRO_G    ; 81
	const SLOWKING_G   ; 82
	const SHROOMISH    ; 83
	const BRELOOM      ; 84
	const TANGELA      ; 85
	const TANGROWTH    ; 86
	const FOONGUS      ; 87
	const AMOONGUSS    ; 88
	const VENIPEDE     ; 89
	const WHIRLIPEDE   ; 8a
	const SCOLIPEDE    ; 8b
	const LARVESTA     ; 8c
	const VOLCARONA    ; 8d
	const SCYTHER      ; 8e
	const SCIZOR       ; 8f
	const KLEAVOR      ; 90
	const KARRABLAST   ; 91
	const ESCAVALIER   ; 92
	const SHELMET      ; 93
	const ACCELGOR     ; 94
	const MANKEY       ; 95
	const PRIMEAPE     ; 96
	const ANNIHILAPE   ; 97
	const FERROSEED    ; 98
	const FERROTHORN   ; 99
	const HERACROSS    ; 9a
	const BUDEW        ; 9b
	const ROSELIA      ; 9c
	const ROSERADE     ; 9d
	const ABRA         ; 9e
	const KADABRA      ; 9f
	const ALAKAZAM     ; a0
	const MEOWTH       ; a1
	const PERSIAN      ; a2
	const SNUBBULL     ; a3
	const GRANBULL     ; a4
	const DROWZEE      ; a5
	const HYPNO        ; a6
	const MR__MIME     ; a7
	const VULPIX       ; a8
	const NINETALES    ; a9
	const VULPIX_A     ; aa
	const NINETALES_A  ; ab
	const BULBASAUR    ; ac
	const IVYSAUR      ; ad
	const VENUSAUR     ; ae
	const SUDOWOODO    ; af
	const KOFFING      ; b0
	const WEEZING      ; b1
	const GRIMER       ; b2
	const MUK          ; b3
	const MAGBY        ; b4
	const MAGMAR       ; b5
	const MAGMORTAR    ; b6
	const SABLEYE      ; b7
	const CHARMANDER   ; b8
	const CHARMELEON   ; b9
	const CHARIZARD    ; ba
	const MILTANK      ; bb
	const TAUROS       ; bc
	const TORCHIC      ; bd
	const COMBUSKEN    ; be
	const BLAZIKEN     ; bf
	const LAPRAS       ; c0
	const SHELLDER     ; c1
	const CLOYSTER     ; c2
	const STARYU       ; c3
	const STARMIE      ; c4
	const VIKAVOLT     ; c5
	const ELEKID       ; c6
	const ELECTABUZZ   ; c7
	const ELECTIVIRE   ; c8
	const DUSKULL      ; c9
	const DUSCLOPS     ; ca
	const DUSKNOIR     ; cb
	const MAGNEMITE    ; cc
	const MAGNETON     ; cd
	const MAGNEZONE    ; ce
	const EELEKTROSS   ; cf
	const SHUCKLE      ; d0
	const CORSOLA      ; d1
	const CHINCHOU     ; d2
	const LANTURN      ; d3
	const TENTACOOL    ; d4
	const TENTACRUEL   ; d5
	const MAREANIE     ; d6
	const TOXAPEX      ; d7
	const HORSEA       ; d8
	const SEADRA       ; d9
	const KINGDRA      ; da
	const DHELMISE     ; db
	const DRAGALGE     ; dc
	const CLEFFA       ; dd
	const CLEFAIRY     ; de
	const CLEFABLE     ; df
	const SOLROCK      ; e0
	const LUNATONE     ; e1
	const ROGGENROLA   ; e2
	const BOLDORE      ; e3
	const GIGALITH     ; e4
	const SQUIRTLE     ; e5
	const WARTORTLE    ; e6
	const BLASTOISE    ; e7
	const MURKROW      ; e8
	const HONCHKROW    ; e9
	const NATU         ; ea
	const XATU         ; eb
	const MUDKIP       ; ec
	const MARSHTOMP    ; ed
	const SWAMPERT     ; ee
	const HOPPIP       ; ef
	const SKIPLOOM     ; f0
	const JUMPLUFF     ; f1
	const SNOVER       ; f2
	const ABOMASNOW    ; f3
	const TREECKO      ; f4
	const GROVYLE      ; f5
	const SCEPTILE     ; f6
	const DELIBIRD     ; f7
	const SMOOCHUM     ; f8
	const JYNX         ; f9
	const SNORUNT      ; fa
	const GLALIE       ; fb
	const FROSLASS     ; fc
	const SWINUB       ; fd
	const PILOSWINE    ; fe
	const MAMOSWINE    ; ff

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 100
	const WEAVILE      ; 101
	const SNEASEL_H    ; 102
	const SNEASLER     ; 103
	const CRABOMINABLE ; 104
	const DONDOZO      ; 105
	const CYCLIZAR     ; 106
	const SKARMORY     ; 107
	const TORTERRA     ; 108
	const LITWICK      ; 109
	const LAMPENT      ; 10a
	const CHANDELURE   ; 10b
	const MIMIKYU      ; 10c
	const DIGLETT_A    ; 10d
	const DUGTRIO_A    ; 10e
	const GEODUDE_A    ; 10f
	const GRAVELER_A   ; 110
	const GOLEM_A      ; 111
	const VOLTORB_H    ; 112
	const ELECTRODE_H  ; 113
	const GROWLITHE_H  ; 114
	const ARCANINE_H   ; 115
	const EXEGGCUTE    ; 116
	const EXEGGUTOR    ; 117
	const NIDORAN_F    ; 118
	const NIDORINA     ; 119
	const NIDOQUEEN    ; 11a
	const NIDORAN_M    ; 11b
	const NIDORINO     ; 11c
	const NIDOKING     ; 11d
	const RIOLU        ; 11e
	const LUCARIO      ; 11f
	const ARON         ; 120
	const LAIRON       ; 121
	const AGGRON       ; 122
	const AEGISLASH    ; 123
	const MISDREAVUS   ; 124
	const MISMAGIUS    ; 125
	const HAPPINY      ; 126
	const CHANSEY      ; 127
	const BLISSEY      ; 128
	const ROWLET       ; 129
	const DARTRIX      ; 12a
	const DECIDUEYE    ; 12b
	const LITTEN       ; 12c
	const TORRACAT     ; 12d
	const INCINEROAR   ; 12e
	const POPPLIO      ; 12f
	const BRIONNE      ; 130
	const PRIMARINA    ; 131
	const EXPLOUD      ; 132
	const MUNCHLAX     ; 133
	const SNORLAX      ; 134
	const AXEW         ; 135
	const FRAXURE      ; 136
	const HAXORUS      ; 137
	const DRATINI      ; 138
	const DRAGONAIR    ; 139
	const DRAGONITE    ; 13a
	const LARVITAR     ; 13b
	const PUPITAR      ; 13c
	const TYRANITAR    ; 13d
	const BAGON        ; 13e
	const SHELGON      ; 13f
	const SALAMENCE    ; 140
	const BELDUM       ; 141
	const METANG       ; 142
	const METAGROSS    ; 143
	const DEINO        ; 144
	const ZWEILOUS     ; 145
	const HYDREIGON    ; 146
	const GOODRA       ; 147
	const DREEPY       ; 148
	const DRAKLOAK     ; 149
	const DRAGAPULT    ; 14a
	const BAXCALIBUR   ; 14b
	const PORYGON      ; 14c
	const PORYGON2     ; 14d
	const PORYGONZ     ; 14e
	const OMANYTE      ; 14f
	const OMASTAR      ; 150
	const LILEEP       ; 151
	const CRADILY      ; 152
	const AERODACTYL   ; 153
	const DURALUDON    ; 154
	const ROTOM        ; 155
	const ABSOL        ; 156
	const GHOLDENGO    ; 157
	const VOLCANION    ; 158
	const DARKRAI      ; 159
	const MELMETAL     ; 15a
	const ARTICUNO     ; 15b
	const ZAPDOS       ; 15c
	const MOLTRES      ; 15d
	const LUGIA        ; 15e
	const RAIKOU       ; 15f
	const ENTEI        ; 160
	const SUICUNE      ; 161
	const HO_OH        ; 162
	const LATIAS       ; 163
	const LATIOS       ; 164
	const KYOGRE       ; 165
	const GROUDON      ; 166
	const RAYQUAZA     ; 167
	const REGIROCK     ; 168
	const REGICE       ; 169
	const REGISTEEL    ; 16a
	const REGIELEKI    ; 16b
	const REGIDRAGO    ; 16c
	const REGIGIGAS    ; 16d
	const UNOWN        ; 16e
	const NOWN         ; 16f
	const JIRACHI      ; 170
	const CELEBI       ; 171
	const DITTO        ; 172
	const MEW          ; 173
	const MEWTWO       ; 174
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
