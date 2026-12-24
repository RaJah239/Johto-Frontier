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

	; first 120 pokemon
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
	const LUDICOLO     ; 44
	const DRILBUR      ; 45
	const EXCADRILL    ; 46
	const ORTHWORM     ; 47
	const TEDDIURSA    ; 48
	const URSARING     ; 49
	const URSALUNA     ; 4a
	const URSALUNA_B   ; 4b
	const MAWILE       ; 4c
	const SOLOSIS      ; 4d
	const RHYHORN      ; 4e
	const RHYDON       ; 4f
	const RHYPERIOR    ; 50
	const DUOSION      ; 51
	const REUNICLUS    ; 52
	const GASTLY       ; 53
	const HAUNTER      ; 54
	const GENGAR       ; 55
	const SMEARGLE     ; 56
	const COTTONEE     ; 57
	const WHIMSICOTT   ; 58
	const SWABLU       ; 59
	const ALTARIA      ; 5a
	const YANMA        ; 5b
	const YANMEGA      ; 5c
	const SKORUPI      ; 5d
	const DRAPION      ; 5e
	const WOOPER       ; 5f
	const QUAGSIRE     ; 60
	const HOUNDOUR     ; 61
	const HOUNDOOM     ; 62
	const MAGIKARP     ; 63
	const GYARADOS     ; 64
	const FEEBAS       ; 65
	const MILOTIC      ; 66
	const GLIGAR       ; 67
	const GLISCOR      ; 68
	const MACHOP       ; 69
	const MACHOKE      ; 6a
	const MACHAMP      ; 6b
	const GIBLE        ; 6c
	const GABITE       ; 6d
	const GARCHOMP     ; 6e
	const ONIX         ; 6f
	const STEELIX      ; 70
	const SPEAROW      ; 71
	const FEAROW       ; 72
	const DODUO        ; 73
	const DODRIO       ; 74
	const PONYTA       ; 75
	const RAPIDASH     ; 76
	const PONYTA_G     ; 77
	const RAPIDASH_G   ; 78

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 79
	const SLOWBRO      ; 7a
	const SLOWKING     ; 7b
	const SLOWPOKE_G   ; 7c
	const SLOWBRO_G    ; 7d
	const SLOWKING_G   ; 7e
	const SHROOMISH    ; 7f
	const BRELOOM      ; 80
	const TANGELA      ; 81
	const TANGROWTH    ; 82
	const FOONGUS      ; 83
	const AMOONGUSS    ; 84
	const VENIPEDE     ; 85
	const WHIRLIPEDE   ; 86
	const SCOLIPEDE    ; 87
	const LARVESTA     ; 88
	const VOLCARONA    ; 89
	const SCYTHER      ; 8a
	const SCIZOR       ; 8b
	const KLEAVOR      ; 8c
	const KARRABLAST   ; 8d
	const ESCAVALIER   ; 8e
	const SHELMET      ; 8f
	const ACCELGOR     ; 90
	const MANKEY       ; 91
	const PRIMEAPE     ; 92
	const ANNIHILAPE   ; 93
	const FERROSEED    ; 94
	const FERROTHORN   ; 95
	const HERACROSS    ; 96
	const BUDEW        ; 97
	const ROSELIA      ; 98
	const ROSERADE     ; 99
	const ABRA         ; 9a
	const KADABRA      ; 9b
	const ALAKAZAM     ; 9c
	const MEOWTH       ; 9d
	const PERSIAN      ; 9e
	const SNUBBULL     ; 9f
	const GRANBULL     ; a0
	const DROWZEE      ; a1
	const HYPNO        ; a2
	const MR__MIME     ; a3
	const VULPIX       ; a4
	const NINETALES    ; a5
	const VULPIX_A     ; a6
	const NINETALES_A  ; a7
	const BULBASAUR    ; a8
	const IVYSAUR      ; a9
	const VENUSAUR     ; aa
	const SUDOWOODO    ; ab
	const KOFFING      ; ac
	const WEEZING      ; ad
	const GRIMER       ; ae
	const MUK          ; af
	const MAGBY        ; b0
	const MAGMAR       ; b1
	const MAGMORTAR    ; b2
	const SABLEYE      ; b3
	const CHARMANDER   ; b4
	const CHARMELEON   ; b5
	const CHARIZARD    ; b6
	const MILTANK      ; b7
	const TAUROS       ; b8
	const TORCHIC      ; b9
	const COMBUSKEN    ; ba
	const BLAZIKEN     ; bb
	const LAPRAS       ; bc
	const SHELLDER     ; bd
	const CLOYSTER     ; be
	const STARYU       ; bf
	const STARMIE      ; c0
	const VIKAVOLT     ; c1
	const ELEKID       ; c2
	const ELECTABUZZ   ; c3
	const ELECTIVIRE   ; c4
	const DUSKULL      ; c5
	const DUSCLOPS     ; c6
	const DUSKNOIR     ; c7
	const MAGNEMITE    ; c8
	const MAGNETON     ; c9
	const MAGNEZONE    ; ca
	const EELEKTROSS   ; cb
	const SHUCKLE      ; cc
	const CORSOLA      ; cd
	const CHINCHOU     ; ce
	const LANTURN      ; cf
	const TENTACOOL    ; d0
	const TENTACRUEL   ; d1
	const MAREANIE     ; d2
	const TOXAPEX      ; d3
	const HORSEA       ; d4
	const SEADRA       ; d5
	const KINGDRA      ; d6
	const DHELMISE     ; d7
	const DRAGALGE     ; d8
	const CLEFFA       ; d9
	const CLEFAIRY     ; da
	const CLEFABLE     ; db
	const SOLROCK      ; dc
	const LUNATONE     ; dd
	const ROGGENROLA   ; de
	const BOLDORE      ; df
	const GIGALITH     ; e0
	const SQUIRTLE     ; e1
	const WARTORTLE    ; e2
	const BLASTOISE    ; e3
	const MURKROW      ; e4
	const HONCHKROW    ; e5
	const NATU         ; e6
	const XATU         ; e7
	const MUDKIP       ; e8
	const MARSHTOMP    ; e9
	const SWAMPERT     ; ea
	const HOPPIP       ; eb
	const SKIPLOOM     ; ec
	const JUMPLUFF     ; ed
	const SNOVER       ; ee
	const ABOMASNOW    ; ef
	const TREECKO      ; f0
	const GROVYLE      ; f1
	const SCEPTILE     ; f2
	const DELIBIRD     ; f3
	const SMOOCHUM     ; f4
	const JYNX         ; f5
	const SNORUNT      ; f6
	const GLALIE       ; f7
	const FROSLASS     ; f8
	const SWINUB       ; f9
	const PILOSWINE    ; fa
	const MAMOSWINE    ; fb

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; fc
	const WEAVILE      ; fd
	const SNEASEL_H    ; fe
	const SNEASLER     ; ff
	const CRABOMINABLE ; 100
	const DONDOZO      ; 101
	const CYCLIZAR     ; 102
	const SKARMORY     ; 103
	const TORTERRA     ; 104
	const LITWICK      ; 105
	const LAMPENT      ; 106
	const CHANDELURE   ; 107
	const MIMIKYU      ; 108
	const DIGLETT_A    ; 109
	const DUGTRIO_A    ; 10a
	const GEODUDE_A    ; 10b
	const GRAVELER_A   ; 10c
	const GOLEM_A      ; 10d
	const VOLTORB_H    ; 10e
	const ELECTRODE_H  ; 10f
	const GROWLITHE_H  ; 110
	const ARCANINE_H   ; 111
	const EXEGGCUTE    ; 112
	const EXEGGUTOR    ; 113
	const NIDORAN_F    ; 114
	const NIDORINA     ; 115
	const NIDOQUEEN    ; 116
	const NIDORAN_M    ; 117
	const NIDORINO     ; 118
	const NIDOKING     ; 119
	const RIOLU        ; 11a
	const LUCARIO      ; 11b
	const ARON         ; 11c
	const LAIRON       ; 11d
	const AGGRON       ; 11e
	const AEGISLASH    ; 11f
	const MISDREAVUS   ; 120
	const MISMAGIUS    ; 121
	const HAPPINY      ; 122
	const CHANSEY      ; 123
	const BLISSEY      ; 124
	const ROWLET       ; 125
	const DARTRIX      ; 126
	const DECIDUEYE    ; 127
	const LITTEN       ; 128
	const TORRACAT     ; 129
	const INCINEROAR   ; 12a
	const POPPLIO      ; 12b
	const BRIONNE      ; 12c
	const PRIMARINA    ; 12d
	const EXPLOUD      ; 12e
	const MUNCHLAX     ; 12f
	const SNORLAX      ; 130
	const AXEW         ; 131
	const FRAXURE      ; 132
	const HAXORUS      ; 133
	const DRATINI      ; 134
	const DRAGONAIR    ; 135
	const DRAGONITE    ; 136
	const LARVITAR     ; 137
	const PUPITAR      ; 138
	const TYRANITAR    ; 139
	const BAGON        ; 13a
	const SHELGON      ; 13b
	const SALAMENCE    ; 13c
	const BELDUM       ; 13d
	const METANG       ; 13e
	const METAGROSS    ; 13f
	const DEINO        ; 140
	const ZWEILOUS     ; 141
	const HYDREIGON    ; 142
	const GOODRA       ; 143
	const DREEPY       ; 144
	const DRAKLOAK     ; 145
	const DRAGAPULT    ; 146
	const BAXCALIBUR   ; 147
	const PORYGON      ; 148
	const PORYGON2     ; 149
	const PORYGONZ     ; 14a
	const OMANYTE      ; 14b
	const OMASTAR      ; 14c
	const LILEEP       ; 14d
	const CRADILY      ; 14e
	const AERODACTYL   ; 14f
	const DURALUDON    ; 150
	const ROTOM        ; 151
	const ABSOL        ; 152
	const GHOLDENGO    ; 153
	const VOLCANION    ; 154
	const DARKRAI      ; 155
	const MELMETAL     ; 156
	const ARTICUNO     ; 157
	const ZAPDOS       ; 158
	const MOLTRES      ; 159
	const LUGIA        ; 15a
	const RAIKOU       ; 15b
	const ENTEI        ; 15c
	const SUICUNE      ; 15d
	const HO_OH        ; 15e
	const LATIAS       ; 15f
	const LATIOS       ; 160
	const KYOGRE       ; 161
	const GROUDON      ; 162
	const RAYQUAZA     ; 163
	const REGIROCK     ; 164
	const REGICE       ; 165
	const REGISTEEL    ; 166
	const REGIELEKI    ; 167
	const REGIDRAGO    ; 168
	const REGIGIGAS    ; 169
	const UNOWN        ; 16a
	const NOWN         ; 16b
	const JIRACHI      ; 16c
	const CELEBI       ; 16d
	const DITTO        ; 16e
	const MEW          ; 16f
	const MEWTWO       ; 170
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
