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

	; first 121 pokemon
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
	const LOMBRE       ; 44
	const LUDICOLO     ; 45
	const DRILBUR      ; 46
	const EXCADRILL    ; 47
	const ORTHWORM     ; 48
	const TEDDIURSA    ; 49
	const URSARING     ; 4a
	const URSALUNA     ; 4b
	const URSALUNA_B   ; 4c
	const MAWILE       ; 4d
	const SOLOSIS      ; 4e
	const RHYHORN      ; 4f
	const RHYDON       ; 50
	const RHYPERIOR    ; 51
	const DUOSION      ; 52
	const REUNICLUS    ; 53
	const GASTLY       ; 54
	const HAUNTER      ; 55
	const GENGAR       ; 56
	const SMEARGLE     ; 57
	const COTTONEE     ; 58
	const WHIMSICOTT   ; 59
	const SWABLU       ; 5a
	const ALTARIA      ; 5b
	const YANMA        ; 5c
	const YANMEGA      ; 5d
	const SKORUPI      ; 5e
	const DRAPION      ; 5f
	const WOOPER       ; 60
	const QUAGSIRE     ; 61
	const HOUNDOUR     ; 62
	const HOUNDOOM     ; 63
	const MAGIKARP     ; 64
	const GYARADOS     ; 65
	const FEEBAS       ; 66
	const MILOTIC      ; 67
	const GLIGAR       ; 68
	const GLISCOR      ; 69
	const MACHOP       ; 6a
	const MACHOKE      ; 6b
	const MACHAMP      ; 6c
	const GIBLE        ; 6d
	const GABITE       ; 6e
	const GARCHOMP     ; 6f
	const ONIX         ; 70
	const STEELIX      ; 71
	const SPEAROW      ; 72
	const FEAROW       ; 73
	const DODUO        ; 74
	const DODRIO       ; 75
	const PONYTA       ; 76
	const RAPIDASH     ; 77
	const PONYTA_G     ; 78
	const RAPIDASH_G   ; 79

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7a
	const SLOWBRO      ; 7b
	const SLOWKING     ; 7c
	const SLOWPOKE_G   ; 7d
	const SLOWBRO_G    ; 7e
	const SLOWKING_G   ; 7f
	const SHROOMISH    ; 80
	const BRELOOM      ; 81
	const TANGELA      ; 82
	const TANGROWTH    ; 83
	const FOONGUS      ; 84
	const AMOONGUSS    ; 85
	const VENIPEDE     ; 86
	const WHIRLIPEDE   ; 87
	const SCOLIPEDE    ; 88
	const LARVESTA     ; 89
	const VOLCARONA    ; 8a
	const SCYTHER      ; 8b
	const SCIZOR       ; 8c
	const KLEAVOR      ; 8d
	const KARRABLAST   ; 8e
	const ESCAVALIER   ; 8f
	const SHELMET      ; 90
	const ACCELGOR     ; 91
	const MANKEY       ; 92
	const PRIMEAPE     ; 93
	const ANNIHILAPE   ; 94
	const FERROSEED    ; 95
	const FERROTHORN   ; 96
	const HERACROSS    ; 97
	const BUDEW        ; 98
	const ROSELIA      ; 99
	const ROSERADE     ; 9a
	const ABRA         ; 9b
	const KADABRA      ; 9c
	const ALAKAZAM     ; 9d
	const MEOWTH       ; 9e
	const PERSIAN      ; 9f
	const SNUBBULL     ; a0
	const GRANBULL     ; a1
	const DROWZEE      ; a2
	const HYPNO        ; a3
	const MR__MIME     ; a4
	const VULPIX       ; a5
	const NINETALES    ; a6
	const VULPIX_A     ; a7
	const NINETALES_A  ; a8
	const BULBASAUR    ; a9
	const IVYSAUR      ; aa
	const VENUSAUR     ; ab
	const SUDOWOODO    ; ac
	const KOFFING      ; ad
	const WEEZING      ; ae
	const GRIMER       ; af
	const MUK          ; b0
	const MAGBY        ; b1
	const MAGMAR       ; b2
	const MAGMORTAR    ; b3
	const SABLEYE      ; b4
	const CHARMANDER   ; b5
	const CHARMELEON   ; b6
	const CHARIZARD    ; b7
	const MILTANK      ; b8
	const TAUROS       ; b9
	const TORCHIC      ; ba
	const COMBUSKEN    ; bb
	const BLAZIKEN     ; bc
	const LAPRAS       ; bd
	const SHELLDER     ; be
	const CLOYSTER     ; bf
	const STARYU       ; c0
	const STARMIE      ; c1
	const VIKAVOLT     ; c2
	const ELEKID       ; c3
	const ELECTABUZZ   ; c4
	const ELECTIVIRE   ; c5
	const DUSKULL      ; c6
	const DUSCLOPS     ; c7
	const DUSKNOIR     ; c8
	const MAGNEMITE    ; c9
	const MAGNETON     ; ca
	const MAGNEZONE    ; cb
	const EELEKTROSS   ; cc
	const SHUCKLE      ; cd
	const CORSOLA      ; ce
	const CHINCHOU     ; cf
	const LANTURN      ; d0
	const TENTACOOL    ; d1
	const TENTACRUEL   ; d2
	const MAREANIE     ; d3
	const TOXAPEX      ; d4
	const HORSEA       ; d5
	const SEADRA       ; d6
	const KINGDRA      ; d7
	const DHELMISE     ; d8
	const DRAGALGE     ; d9
	const CLEFFA       ; da
	const CLEFAIRY     ; db
	const CLEFABLE     ; dc
	const SOLROCK      ; dd
	const LUNATONE     ; de
	const ROGGENROLA   ; df
	const BOLDORE      ; e0
	const GIGALITH     ; e1
	const SQUIRTLE     ; e2
	const WARTORTLE    ; e3
	const BLASTOISE    ; e4
	const MURKROW      ; e5
	const HONCHKROW    ; e6
	const NATU         ; e7
	const XATU         ; e8
	const MUDKIP       ; e9
	const MARSHTOMP    ; ea
	const SWAMPERT     ; eb
	const HOPPIP       ; ec
	const SKIPLOOM     ; ed
	const JUMPLUFF     ; ee
	const SNOVER       ; ef
	const ABOMASNOW    ; f0
	const TREECKO      ; f1
	const GROVYLE      ; f2
	const SCEPTILE     ; f3
	const DELIBIRD     ; f4
	const SMOOCHUM     ; f5
	const JYNX         ; f6
	const SNORUNT      ; f7
	const GLALIE       ; f8
	const FROSLASS     ; f9
	const SWINUB       ; fa
	const PILOSWINE    ; fb
	const MAMOSWINE    ; fc

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; fd
	const WEAVILE      ; fe
	const SNEASEL_H    ; ff
	const SNEASLER     ; 100
	const CRABOMINABLE ; 101
	const DONDOZO      ; 102
	const CYCLIZAR     ; 103
	const SKARMORY     ; 104
	const TORTERRA     ; 105
	const LITWICK      ; 106
	const LAMPENT      ; 107
	const CHANDELURE   ; 108
	const MIMIKYU      ; 109
	const DIGLETT_A    ; 10a
	const DUGTRIO_A    ; 10b
	const GEODUDE_A    ; 10c
	const GRAVELER_A   ; 10d
	const GOLEM_A      ; 10e
	const VOLTORB_H    ; 10f
	const ELECTRODE_H  ; 110
	const GROWLITHE_H  ; 111
	const ARCANINE_H   ; 112
	const EXEGGCUTE    ; 113
	const EXEGGUTOR    ; 114
	const NIDORAN_F    ; 115
	const NIDORINA     ; 116
	const NIDOQUEEN    ; 117
	const NIDORAN_M    ; 118
	const NIDORINO     ; 119
	const NIDOKING     ; 11a
	const RIOLU        ; 11b
	const LUCARIO      ; 11c
	const ARON         ; 11d
	const LAIRON       ; 11e
	const AGGRON       ; 11f
	const AEGISLASH    ; 120
	const MISDREAVUS   ; 121
	const MISMAGIUS    ; 122
	const HAPPINY      ; 123
	const CHANSEY      ; 124
	const BLISSEY      ; 125
	const ROWLET       ; 126
	const DARTRIX      ; 127
	const DECIDUEYE    ; 128
	const LITTEN       ; 129
	const TORRACAT     ; 12a
	const INCINEROAR   ; 12b
	const POPPLIO      ; 12c
	const BRIONNE      ; 12d
	const PRIMARINA    ; 12e
	const EXPLOUD      ; 12f
	const MUNCHLAX     ; 130
	const SNORLAX      ; 131
	const AXEW         ; 132
	const FRAXURE      ; 133
	const HAXORUS      ; 134
	const DRATINI      ; 135
	const DRAGONAIR    ; 136
	const DRAGONITE    ; 137
	const LARVITAR     ; 138
	const PUPITAR      ; 139
	const TYRANITAR    ; 13a
	const BAGON        ; 13b
	const SHELGON      ; 13c
	const SALAMENCE    ; 13d
	const BELDUM       ; 13e
	const METANG       ; 13f
	const METAGROSS    ; 140
	const DEINO        ; 141
	const ZWEILOUS     ; 142
	const HYDREIGON    ; 143
	const GOODRA       ; 144
	const DREEPY       ; 145
	const DRAKLOAK     ; 146
	const DRAGAPULT    ; 147
	const BAXCALIBUR   ; 148
	const PORYGON      ; 149
	const PORYGON2     ; 14a
	const PORYGONZ     ; 14b
	const OMANYTE      ; 14c
	const OMASTAR      ; 14d
	const LILEEP       ; 14e
	const CRADILY      ; 14f
	const AERODACTYL   ; 150
	const DURALUDON    ; 151
	const ROTOM        ; 152
	const ABSOL        ; 153
	const GHOLDENGO    ; 154
	const VOLCANION    ; 155
	const DARKRAI      ; 156
	const MELMETAL     ; 157
	const ARTICUNO     ; 158
	const ZAPDOS       ; 159
	const MOLTRES      ; 15a
	const LUGIA        ; 15b
	const RAIKOU       ; 15c
	const ENTEI        ; 15d
	const SUICUNE      ; 15e
	const HO_OH        ; 15f
	const LATIAS       ; 160
	const LATIOS       ; 161
	const KYOGRE       ; 162
	const GROUDON      ; 163
	const RAYQUAZA     ; 164
	const REGIROCK     ; 165
	const REGICE       ; 166
	const REGISTEEL    ; 167
	const REGIELEKI    ; 168
	const REGIDRAGO    ; 169
	const REGIGIGAS    ; 16a
	const UNOWN        ; 16b
	const NOWN         ; 16c
	const JIRACHI      ; 16d
	const CELEBI       ; 16e
	const DITTO        ; 16f
	const MEW          ; 170
	const MEWTWO       ; 171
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
