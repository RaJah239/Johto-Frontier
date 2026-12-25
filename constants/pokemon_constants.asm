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

	; first 123 pokemon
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
	const HELIOLISK    ; 27
	const PIDGEY       ; 28
	const PIDGEOTTO    ; 29
	const PIDGEOT      ; 2a
	const SPINARAK     ; 2b
	const ARIADOS      ; 2c
	const HOOTHOOT     ; 2d
	const NOCTOWL      ; 2e
	const ZUBAT        ; 2f
	const GOLBAT       ; 30
	const CROBAT       ; 31
	const PHANPY       ; 32
	const DONPHAN      ; 33
	const BALTOY       ; 34
	const CLAYDOL      ; 35
	const BRONZOR      ; 36
	const BRONZONG     ; 37
	const BELLSPROUT   ; 38
	const WEEPINBELL   ; 39
	const VICTREEBEL   ; 3a
	const MAREEP       ; 3b
	const FLAAFFY      ; 3c
	const AMPHAROS     ; 3d
	const AZURILL      ; 3e
	const MARILL       ; 3f
	const AZUMARILL    ; 40
	const POLIWAG      ; 41
	const POLIWHIRL    ; 42
	const POLIWRATH    ; 43
	const POLITOED     ; 44
	const LOTAD        ; 45
	const LOMBRE       ; 46
	const LUDICOLO     ; 47
	const DRILBUR      ; 48
	const EXCADRILL    ; 49
	const ORTHWORM     ; 4a
	const TEDDIURSA    ; 4b
	const URSARING     ; 4c
	const URSALUNA     ; 4d
	const URSALUNA_B   ; 4e
	const MAWILE       ; 4f
	const SOLOSIS      ; 50
	const RHYHORN      ; 51
	const RHYDON       ; 52
	const RHYPERIOR    ; 53
	const DUOSION      ; 54
	const REUNICLUS    ; 55
	const GASTLY       ; 56
	const HAUNTER      ; 57
	const GENGAR       ; 58
	const SMEARGLE     ; 59
	const COTTONEE     ; 5a
	const WHIMSICOTT   ; 5b
	const SWABLU       ; 5c
	const ALTARIA      ; 5d
	const YANMA        ; 5e
	const YANMEGA      ; 5f
	const SKORUPI      ; 60
	const DRAPION      ; 61
	const WOOPER       ; 62
	const QUAGSIRE     ; 63
	const HOUNDOUR     ; 64
	const HOUNDOOM     ; 65
	const MAGIKARP     ; 66
	const GYARADOS     ; 67
	const FEEBAS       ; 68
	const MILOTIC      ; 69
	const GLIGAR       ; 6a
	const GLISCOR      ; 6b
	const MACHOP       ; 6c
	const MACHOKE      ; 6d
	const MACHAMP      ; 6e
	const GIBLE        ; 6f
	const GABITE       ; 70
	const GARCHOMP     ; 71
	const ONIX         ; 72
	const STEELIX      ; 73
	const SPEAROW      ; 74
	const FEAROW       ; 75
	const DODUO        ; 76
	const DODRIO       ; 77
	const PONYTA       ; 78
	const RAPIDASH     ; 79
	const PONYTA_G     ; 7a
	const RAPIDASH_G   ; 7b

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7c
	const SLOWBRO      ; 7d
	const SLOWKING     ; 7e
	const SLOWPOKE_G   ; 7f
	const SLOWBRO_G    ; 80
	const SLOWKING_G   ; 81
	const SHROOMISH    ; 82
	const BRELOOM      ; 83
	const TANGELA      ; 84
	const TANGROWTH    ; 85
	const FOONGUS      ; 86
	const AMOONGUSS    ; 87
	const VENIPEDE     ; 88
	const WHIRLIPEDE   ; 89
	const SCOLIPEDE    ; 8a
	const LARVESTA     ; 8b
	const VOLCARONA    ; 8c
	const SCYTHER      ; 8d
	const SCIZOR       ; 8e
	const KLEAVOR      ; 8f
	const KARRABLAST   ; 90
	const ESCAVALIER   ; 91
	const SHELMET      ; 92
	const ACCELGOR     ; 93
	const MANKEY       ; 94
	const PRIMEAPE     ; 95
	const ANNIHILAPE   ; 96
	const FERROSEED    ; 97
	const FERROTHORN   ; 98
	const HERACROSS    ; 99
	const BUDEW        ; 9a
	const ROSELIA      ; 9b
	const ROSERADE     ; 9c
	const ABRA         ; 9d
	const KADABRA      ; 9e
	const ALAKAZAM     ; 9f
	const MEOWTH       ; a0
	const PERSIAN      ; a1
	const SNUBBULL     ; a2
	const GRANBULL     ; a3
	const DROWZEE      ; a4
	const HYPNO        ; a5
	const MR__MIME     ; a6
	const VULPIX       ; a7
	const NINETALES    ; a8
	const VULPIX_A     ; a9
	const NINETALES_A  ; aa
	const BULBASAUR    ; ab
	const IVYSAUR      ; ac
	const VENUSAUR     ; ad
	const SUDOWOODO    ; ae
	const KOFFING      ; af
	const WEEZING      ; b0
	const GRIMER       ; b1
	const MUK          ; b2
	const MAGBY        ; b3
	const MAGMAR       ; b4
	const MAGMORTAR    ; b5
	const SABLEYE      ; b6
	const CHARMANDER   ; b7
	const CHARMELEON   ; b8
	const CHARIZARD    ; b9
	const MILTANK      ; ba
	const TAUROS       ; bb
	const TORCHIC      ; bc
	const COMBUSKEN    ; bd
	const BLAZIKEN     ; be
	const LAPRAS       ; bf
	const SHELLDER     ; c0
	const CLOYSTER     ; c1
	const STARYU       ; c2
	const STARMIE      ; c3
	const VIKAVOLT     ; c4
	const ELEKID       ; c5
	const ELECTABUZZ   ; c6
	const ELECTIVIRE   ; c7
	const DUSKULL      ; c8
	const DUSCLOPS     ; c9
	const DUSKNOIR     ; ca
	const MAGNEMITE    ; cb
	const MAGNETON     ; cc
	const MAGNEZONE    ; cd
	const EELEKTROSS   ; ce
	const SHUCKLE      ; cf
	const CORSOLA      ; d0
	const CHINCHOU     ; d1
	const LANTURN      ; d2
	const TENTACOOL    ; d3
	const TENTACRUEL   ; d4
	const MAREANIE     ; d5
	const TOXAPEX      ; d6
	const HORSEA       ; d7
	const SEADRA       ; d8
	const KINGDRA      ; d9
	const DHELMISE     ; da
	const DRAGALGE     ; db
	const CLEFFA       ; dc
	const CLEFAIRY     ; dd
	const CLEFABLE     ; de
	const SOLROCK      ; df
	const LUNATONE     ; e0
	const ROGGENROLA   ; e1
	const BOLDORE      ; e2
	const GIGALITH     ; e3
	const SQUIRTLE     ; e4
	const WARTORTLE    ; e5
	const BLASTOISE    ; e6
	const MURKROW      ; e7
	const HONCHKROW    ; e8
	const NATU         ; e9
	const XATU         ; ea
	const MUDKIP       ; eb
	const MARSHTOMP    ; ec
	const SWAMPERT     ; ed
	const HOPPIP       ; ee
	const SKIPLOOM     ; ef
	const JUMPLUFF     ; f0
	const SNOVER       ; f1
	const ABOMASNOW    ; f2
	const TREECKO      ; f3
	const GROVYLE      ; f4
	const SCEPTILE     ; f5
	const DELIBIRD     ; f6
	const SMOOCHUM     ; f7
	const JYNX         ; f8
	const SNORUNT      ; f9
	const GLALIE       ; fa
	const FROSLASS     ; fb
	const SWINUB       ; fc
	const PILOSWINE    ; fd
	const MAMOSWINE    ; fe

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; ff
	const WEAVILE      ; 100
	const SNEASEL_H    ; 101
	const SNEASLER     ; 102
	const CRABOMINABLE ; 103
	const DONDOZO      ; 104
	const CYCLIZAR     ; 105
	const SKARMORY     ; 106
	const TORTERRA     ; 107
	const LITWICK      ; 108
	const LAMPENT      ; 109
	const CHANDELURE   ; 10a
	const MIMIKYU      ; 10b
	const DIGLETT_A    ; 10c
	const DUGTRIO_A    ; 10d
	const GEODUDE_A    ; 10e
	const GRAVELER_A   ; 10f
	const GOLEM_A      ; 110
	const VOLTORB_H    ; 111
	const ELECTRODE_H  ; 112
	const GROWLITHE_H  ; 113
	const ARCANINE_H   ; 114
	const EXEGGCUTE    ; 115
	const EXEGGUTOR    ; 116
	const NIDORAN_F    ; 117
	const NIDORINA     ; 118
	const NIDOQUEEN    ; 119
	const NIDORAN_M    ; 11a
	const NIDORINO     ; 11b
	const NIDOKING     ; 11c
	const RIOLU        ; 11d
	const LUCARIO      ; 11e
	const ARON         ; 11f
	const LAIRON       ; 120
	const AGGRON       ; 121
	const AEGISLASH    ; 122
	const MISDREAVUS   ; 123
	const MISMAGIUS    ; 124
	const HAPPINY      ; 125
	const CHANSEY      ; 126
	const BLISSEY      ; 127
	const ROWLET       ; 128
	const DARTRIX      ; 129
	const DECIDUEYE    ; 12a
	const LITTEN       ; 12b
	const TORRACAT     ; 12c
	const INCINEROAR   ; 12d
	const POPPLIO      ; 12e
	const BRIONNE      ; 12f
	const PRIMARINA    ; 130
	const EXPLOUD      ; 131
	const MUNCHLAX     ; 132
	const SNORLAX      ; 133
	const AXEW         ; 134
	const FRAXURE      ; 135
	const HAXORUS      ; 136
	const DRATINI      ; 137
	const DRAGONAIR    ; 138
	const DRAGONITE    ; 139
	const LARVITAR     ; 13a
	const PUPITAR      ; 13b
	const TYRANITAR    ; 13c
	const BAGON        ; 13d
	const SHELGON      ; 13e
	const SALAMENCE    ; 13f
	const BELDUM       ; 140
	const METANG       ; 141
	const METAGROSS    ; 142
	const DEINO        ; 143
	const ZWEILOUS     ; 144
	const HYDREIGON    ; 145
	const GOODRA       ; 146
	const DREEPY       ; 147
	const DRAKLOAK     ; 148
	const DRAGAPULT    ; 149
	const BAXCALIBUR   ; 14a
	const PORYGON      ; 14b
	const PORYGON2     ; 14c
	const PORYGONZ     ; 14d
	const OMANYTE      ; 14e
	const OMASTAR      ; 14f
	const LILEEP       ; 150
	const CRADILY      ; 151
	const AERODACTYL   ; 152
	const DURALUDON    ; 153
	const ROTOM        ; 154
	const ABSOL        ; 155
	const GHOLDENGO    ; 156
	const VOLCANION    ; 157
	const DARKRAI      ; 158
	const MELMETAL     ; 159
	const ARTICUNO     ; 15a
	const ZAPDOS       ; 15b
	const MOLTRES      ; 15c
	const LUGIA        ; 15d
	const RAIKOU       ; 15e
	const ENTEI        ; 15f
	const SUICUNE      ; 160
	const HO_OH        ; 161
	const LATIAS       ; 162
	const LATIOS       ; 163
	const KYOGRE       ; 164
	const GROUDON      ; 165
	const RAYQUAZA     ; 166
	const REGIROCK     ; 167
	const REGICE       ; 168
	const REGISTEEL    ; 169
	const REGIELEKI    ; 16a
	const REGIDRAGO    ; 16b
	const REGIGIGAS    ; 16c
	const UNOWN        ; 16d
	const NOWN         ; 16e
	const JIRACHI      ; 16f
	const CELEBI       ; 170
	const DITTO        ; 171
	const MEW          ; 172
	const MEWTWO       ; 173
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
