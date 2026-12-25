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

	; first 125 pokemon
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
	const MANECTRIC    ; 3f
	const AZURILL      ; 40
	const MARILL       ; 41
	const AZUMARILL    ; 42
	const POLIWAG      ; 43
	const POLIWHIRL    ; 44
	const POLIWRATH    ; 45
	const POLITOED     ; 46
	const LOTAD        ; 47
	const LOMBRE       ; 48
	const LUDICOLO     ; 49
	const DRILBUR      ; 4a
	const EXCADRILL    ; 4b
	const ORTHWORM     ; 4c
	const TEDDIURSA    ; 4d
	const URSARING     ; 4e
	const URSALUNA     ; 4f
	const URSALUNA_B   ; 50
	const MAWILE       ; 51
	const SOLOSIS      ; 52
	const RHYHORN      ; 53
	const RHYDON       ; 54
	const RHYPERIOR    ; 55
	const DUOSION      ; 56
	const REUNICLUS    ; 57
	const GASTLY       ; 58
	const HAUNTER      ; 59
	const GENGAR       ; 5a
	const SMEARGLE     ; 5b
	const COTTONEE     ; 5c
	const WHIMSICOTT   ; 5d
	const SWABLU       ; 5e
	const ALTARIA      ; 5f
	const YANMA        ; 60
	const YANMEGA      ; 61
	const SKORUPI      ; 62
	const DRAPION      ; 63
	const WOOPER       ; 64
	const QUAGSIRE     ; 65
	const HOUNDOUR     ; 66
	const HOUNDOOM     ; 67
	const MAGIKARP     ; 68
	const GYARADOS     ; 69
	const FEEBAS       ; 6a
	const MILOTIC      ; 6b
	const GLIGAR       ; 6c
	const GLISCOR      ; 6d
	const MACHOP       ; 6e
	const MACHOKE      ; 6f
	const MACHAMP      ; 70
	const GIBLE        ; 71
	const GABITE       ; 72
	const GARCHOMP     ; 73
	const ONIX         ; 74
	const STEELIX      ; 75
	const SPEAROW      ; 76
	const FEAROW       ; 77
	const DODUO        ; 78
	const DODRIO       ; 79
	const PONYTA       ; 7a
	const RAPIDASH     ; 7b
	const PONYTA_G     ; 7c
	const RAPIDASH_G   ; 7d

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7e
	const SLOWBRO      ; 7f
	const SLOWKING     ; 80
	const SLOWPOKE_G   ; 81
	const SLOWBRO_G    ; 82
	const SLOWKING_G   ; 83
	const SHROOMISH    ; 84
	const BRELOOM      ; 85
	const TANGELA      ; 86
	const TANGROWTH    ; 87
	const FOONGUS      ; 88
	const AMOONGUSS    ; 89
	const VENIPEDE     ; 8a
	const WHIRLIPEDE   ; 8b
	const SCOLIPEDE    ; 8c
	const LARVESTA     ; 8d
	const VOLCARONA    ; 8e
	const SCYTHER      ; 8f
	const SCIZOR       ; 90
	const KLEAVOR      ; 91
	const KARRABLAST   ; 92
	const ESCAVALIER   ; 93
	const SHELMET      ; 94
	const ACCELGOR     ; 95
	const MANKEY       ; 96
	const PRIMEAPE     ; 97
	const ANNIHILAPE   ; 98
	const FERROSEED    ; 99
	const FERROTHORN   ; 9a
	const HERACROSS    ; 9b
	const BUDEW        ; 9c
	const ROSELIA      ; 9d
	const ROSERADE     ; 9e
	const ABRA         ; 9f
	const KADABRA      ; a0
	const ALAKAZAM     ; a1
	const MEOWTH       ; a2
	const PERSIAN      ; a3
	const SNUBBULL     ; a4
	const GRANBULL     ; a5
	const DROWZEE      ; a6
	const HYPNO        ; a7
	const MR__MIME     ; a8
	const VULPIX       ; a9
	const NINETALES    ; aa
	const VULPIX_A     ; ab
	const NINETALES_A  ; ac
	const BULBASAUR    ; ad
	const IVYSAUR      ; ae
	const VENUSAUR     ; af
	const SUDOWOODO    ; b0
	const KOFFING      ; b1
	const WEEZING      ; b2
	const GRIMER       ; b3
	const MUK          ; b4
	const MAGBY        ; b5
	const MAGMAR       ; b6
	const MAGMORTAR    ; b7
	const SABLEYE      ; b8
	const CHARMANDER   ; b9
	const CHARMELEON   ; ba
	const CHARIZARD    ; bb
	const MILTANK      ; bc
	const TAUROS       ; bd
	const TORCHIC      ; be
	const COMBUSKEN    ; bf
	const BLAZIKEN     ; c0
	const LAPRAS       ; c1
	const SHELLDER     ; c2
	const CLOYSTER     ; c3
	const STARYU       ; c4
	const STARMIE      ; c5
	const VIKAVOLT     ; c6
	const ELEKID       ; c7
	const ELECTABUZZ   ; c8
	const ELECTIVIRE   ; c9
	const DUSKULL      ; ca
	const DUSCLOPS     ; cb
	const DUSKNOIR     ; cc
	const MAGNEMITE    ; cd
	const MAGNETON     ; ce
	const MAGNEZONE    ; cf
	const EELEKTROSS   ; d0
	const SHUCKLE      ; d1
	const CORSOLA      ; d2
	const CHINCHOU     ; d3
	const LANTURN      ; d4
	const TENTACOOL    ; d5
	const TENTACRUEL   ; d6
	const MAREANIE     ; d7
	const TOXAPEX      ; d8
	const HORSEA       ; d9
	const SEADRA       ; da
	const KINGDRA      ; db
	const DHELMISE     ; dc
	const DRAGALGE     ; dd
	const CLEFFA       ; de
	const CLEFAIRY     ; df
	const CLEFABLE     ; e0
	const SOLROCK      ; e1
	const LUNATONE     ; e2
	const ROGGENROLA   ; e3
	const BOLDORE      ; e4
	const GIGALITH     ; e5
	const SQUIRTLE     ; e6
	const WARTORTLE    ; e7
	const BLASTOISE    ; e8
	const MURKROW      ; e9
	const HONCHKROW    ; ea
	const NATU         ; eb
	const XATU         ; ec
	const MUDKIP       ; ed
	const MARSHTOMP    ; ee
	const SWAMPERT     ; ef
	const HOPPIP       ; f0
	const SKIPLOOM     ; f1
	const JUMPLUFF     ; f2
	const SNOVER       ; f3
	const ABOMASNOW    ; f4
	const TREECKO      ; f5
	const GROVYLE      ; f6
	const SCEPTILE     ; f7
	const DELIBIRD     ; f8
	const SMOOCHUM     ; f9
	const JYNX         ; fa
	const SNORUNT      ; fb
	const GLALIE       ; fc
	const FROSLASS     ; fd
	const SWINUB       ; fe
	const PILOSWINE    ; ff
	const MAMOSWINE    ; 100

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 101
	const WEAVILE      ; 102
	const SNEASEL_H    ; 103
	const SNEASLER     ; 104
	const CRABOMINABLE ; 105
	const DONDOZO      ; 106
	const CYCLIZAR     ; 107
	const SKARMORY     ; 108
	const TORTERRA     ; 109
	const LITWICK      ; 10a
	const LAMPENT      ; 10b
	const CHANDELURE   ; 10c
	const MIMIKYU      ; 10d
	const DIGLETT_A    ; 10e
	const DUGTRIO_A    ; 10f
	const GEODUDE_A    ; 110
	const GRAVELER_A   ; 111
	const GOLEM_A      ; 112
	const VOLTORB_H    ; 113
	const ELECTRODE_H  ; 114
	const GROWLITHE_H  ; 115
	const ARCANINE_H   ; 116
	const EXEGGCUTE    ; 117
	const EXEGGUTOR    ; 118
	const NIDORAN_F    ; 119
	const NIDORINA     ; 11a
	const NIDOQUEEN    ; 11b
	const NIDORAN_M    ; 11c
	const NIDORINO     ; 11d
	const NIDOKING     ; 11e
	const RIOLU        ; 11f
	const LUCARIO      ; 120
	const ARON         ; 121
	const LAIRON       ; 122
	const AGGRON       ; 123
	const AEGISLASH    ; 124
	const MISDREAVUS   ; 125
	const MISMAGIUS    ; 126
	const HAPPINY      ; 127
	const CHANSEY      ; 128
	const BLISSEY      ; 129
	const ROWLET       ; 12a
	const DARTRIX      ; 12b
	const DECIDUEYE    ; 12c
	const LITTEN       ; 12d
	const TORRACAT     ; 12e
	const INCINEROAR   ; 12f
	const POPPLIO      ; 130
	const BRIONNE      ; 131
	const PRIMARINA    ; 132
	const EXPLOUD      ; 133
	const MUNCHLAX     ; 134
	const SNORLAX      ; 135
	const AXEW         ; 136
	const FRAXURE      ; 137
	const HAXORUS      ; 138
	const DRATINI      ; 139
	const DRAGONAIR    ; 13a
	const DRAGONITE    ; 13b
	const LARVITAR     ; 13c
	const PUPITAR      ; 13d
	const TYRANITAR    ; 13e
	const BAGON        ; 13f
	const SHELGON      ; 140
	const SALAMENCE    ; 141
	const BELDUM       ; 142
	const METANG       ; 143
	const METAGROSS    ; 144
	const DEINO        ; 145
	const ZWEILOUS     ; 146
	const HYDREIGON    ; 147
	const GOODRA       ; 148
	const DREEPY       ; 149
	const DRAKLOAK     ; 14a
	const DRAGAPULT    ; 14b
	const BAXCALIBUR   ; 14c
	const PORYGON      ; 14d
	const PORYGON2     ; 14e
	const PORYGONZ     ; 14f
	const OMANYTE      ; 150
	const OMASTAR      ; 151
	const LILEEP       ; 152
	const CRADILY      ; 153
	const AERODACTYL   ; 154
	const DURALUDON    ; 155
	const ROTOM        ; 156
	const ABSOL        ; 157
	const GHOLDENGO    ; 158
	const VOLCANION    ; 159
	const DARKRAI      ; 15a
	const MELMETAL     ; 15b
	const ARTICUNO     ; 15c
	const ZAPDOS       ; 15d
	const MOLTRES      ; 15e
	const LUGIA        ; 15f
	const RAIKOU       ; 160
	const ENTEI        ; 161
	const SUICUNE      ; 162
	const HO_OH        ; 163
	const LATIAS       ; 164
	const LATIOS       ; 165
	const KYOGRE       ; 166
	const GROUDON      ; 167
	const RAYQUAZA     ; 168
	const REGIROCK     ; 169
	const REGICE       ; 16a
	const REGISTEEL    ; 16b
	const REGIELEKI    ; 16c
	const REGIDRAGO    ; 16d
	const REGIGIGAS    ; 16e
	const UNOWN        ; 16f
	const NOWN         ; 170
	const JIRACHI      ; 171
	const CELEBI       ; 172
	const DITTO        ; 173
	const MEW          ; 174
	const MEWTWO       ; 175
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
