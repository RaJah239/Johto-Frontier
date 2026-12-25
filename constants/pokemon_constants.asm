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

	; first 122 pokemon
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
	const LOTAD        ; 44
	const LOMBRE       ; 45
	const LUDICOLO     ; 46
	const DRILBUR      ; 47
	const EXCADRILL    ; 48
	const ORTHWORM     ; 49
	const TEDDIURSA    ; 4a
	const URSARING     ; 4b
	const URSALUNA     ; 4c
	const URSALUNA_B   ; 4d
	const MAWILE       ; 4e
	const SOLOSIS      ; 4f
	const RHYHORN      ; 50
	const RHYDON       ; 51
	const RHYPERIOR    ; 52
	const DUOSION      ; 53
	const REUNICLUS    ; 54
	const GASTLY       ; 55
	const HAUNTER      ; 56
	const GENGAR       ; 57
	const SMEARGLE     ; 58
	const COTTONEE     ; 59
	const WHIMSICOTT   ; 5a
	const SWABLU       ; 5b
	const ALTARIA      ; 5c
	const YANMA        ; 5d
	const YANMEGA      ; 5e
	const SKORUPI      ; 5f
	const DRAPION      ; 60
	const WOOPER       ; 61
	const QUAGSIRE     ; 62
	const HOUNDOUR     ; 63
	const HOUNDOOM     ; 64
	const MAGIKARP     ; 65
	const GYARADOS     ; 66
	const FEEBAS       ; 67
	const MILOTIC      ; 68
	const GLIGAR       ; 69
	const GLISCOR      ; 6a
	const MACHOP       ; 6b
	const MACHOKE      ; 6c
	const MACHAMP      ; 6d
	const GIBLE        ; 6e
	const GABITE       ; 6f
	const GARCHOMP     ; 70
	const ONIX         ; 71
	const STEELIX      ; 72
	const SPEAROW      ; 73
	const FEAROW       ; 74
	const DODUO        ; 75
	const DODRIO       ; 76
	const PONYTA       ; 77
	const RAPIDASH     ; 78
	const PONYTA_G     ; 79
	const RAPIDASH_G   ; 7a

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 7b
	const SLOWBRO      ; 7c
	const SLOWKING     ; 7d
	const SLOWPOKE_G   ; 7e
	const SLOWBRO_G    ; 7f
	const SLOWKING_G   ; 80
	const SHROOMISH    ; 81
	const BRELOOM      ; 82
	const TANGELA      ; 83
	const TANGROWTH    ; 84
	const FOONGUS      ; 85
	const AMOONGUSS    ; 86
	const VENIPEDE     ; 87
	const WHIRLIPEDE   ; 88
	const SCOLIPEDE    ; 89
	const LARVESTA     ; 8a
	const VOLCARONA    ; 8b
	const SCYTHER      ; 8c
	const SCIZOR       ; 8d
	const KLEAVOR      ; 8e
	const KARRABLAST   ; 8f
	const ESCAVALIER   ; 90
	const SHELMET      ; 91
	const ACCELGOR     ; 92
	const MANKEY       ; 93
	const PRIMEAPE     ; 94
	const ANNIHILAPE   ; 95
	const FERROSEED    ; 96
	const FERROTHORN   ; 97
	const HERACROSS    ; 98
	const BUDEW        ; 99
	const ROSELIA      ; 9a
	const ROSERADE     ; 9b
	const ABRA         ; 9c
	const KADABRA      ; 9d
	const ALAKAZAM     ; 9e
	const MEOWTH       ; 9f
	const PERSIAN      ; a0
	const SNUBBULL     ; a1
	const GRANBULL     ; a2
	const DROWZEE      ; a3
	const HYPNO        ; a4
	const MR__MIME     ; a5
	const VULPIX       ; a6
	const NINETALES    ; a7
	const VULPIX_A     ; a8
	const NINETALES_A  ; a9
	const BULBASAUR    ; aa
	const IVYSAUR      ; ab
	const VENUSAUR     ; ac
	const SUDOWOODO    ; ad
	const KOFFING      ; ae
	const WEEZING      ; af
	const GRIMER       ; b0
	const MUK          ; b1
	const MAGBY        ; b2
	const MAGMAR       ; b3
	const MAGMORTAR    ; b4
	const SABLEYE      ; b5
	const CHARMANDER   ; b6
	const CHARMELEON   ; b7
	const CHARIZARD    ; b8
	const MILTANK      ; b9
	const TAUROS       ; ba
	const TORCHIC      ; bb
	const COMBUSKEN    ; bc
	const BLAZIKEN     ; bd
	const LAPRAS       ; be
	const SHELLDER     ; bf
	const CLOYSTER     ; c0
	const STARYU       ; c1
	const STARMIE      ; c2
	const VIKAVOLT     ; c3
	const ELEKID       ; c4
	const ELECTABUZZ   ; c5
	const ELECTIVIRE   ; c6
	const DUSKULL      ; c7
	const DUSCLOPS     ; c8
	const DUSKNOIR     ; c9
	const MAGNEMITE    ; ca
	const MAGNETON     ; cb
	const MAGNEZONE    ; cc
	const EELEKTROSS   ; cd
	const SHUCKLE      ; ce
	const CORSOLA      ; cf
	const CHINCHOU     ; d0
	const LANTURN      ; d1
	const TENTACOOL    ; d2
	const TENTACRUEL   ; d3
	const MAREANIE     ; d4
	const TOXAPEX      ; d5
	const HORSEA       ; d6
	const SEADRA       ; d7
	const KINGDRA      ; d8
	const DHELMISE     ; d9
	const DRAGALGE     ; da
	const CLEFFA       ; db
	const CLEFAIRY     ; dc
	const CLEFABLE     ; dd
	const SOLROCK      ; de
	const LUNATONE     ; df
	const ROGGENROLA   ; e0
	const BOLDORE      ; e1
	const GIGALITH     ; e2
	const SQUIRTLE     ; e3
	const WARTORTLE    ; e4
	const BLASTOISE    ; e5
	const MURKROW      ; e6
	const HONCHKROW    ; e7
	const NATU         ; e8
	const XATU         ; e9
	const MUDKIP       ; ea
	const MARSHTOMP    ; eb
	const SWAMPERT     ; ec
	const HOPPIP       ; ed
	const SKIPLOOM     ; ee
	const JUMPLUFF     ; ef
	const SNOVER       ; f0
	const ABOMASNOW    ; f1
	const TREECKO      ; f2
	const GROVYLE      ; f3
	const SCEPTILE     ; f4
	const DELIBIRD     ; f5
	const SMOOCHUM     ; f6
	const JYNX         ; f7
	const SNORUNT      ; f8
	const GLALIE       ; f9
	const FROSLASS     ; fa
	const SWINUB       ; fb
	const PILOSWINE    ; fc
	const MAMOSWINE    ; fd

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; fe
	const WEAVILE      ; ff
	const SNEASEL_H    ; 100
	const SNEASLER     ; 101
	const CRABOMINABLE ; 102
	const DONDOZO      ; 103
	const CYCLIZAR     ; 104
	const SKARMORY     ; 105
	const TORTERRA     ; 106
	const LITWICK      ; 107
	const LAMPENT      ; 108
	const CHANDELURE   ; 109
	const MIMIKYU      ; 10a
	const DIGLETT_A    ; 10b
	const DUGTRIO_A    ; 10c
	const GEODUDE_A    ; 10d
	const GRAVELER_A   ; 10e
	const GOLEM_A      ; 10f
	const VOLTORB_H    ; 110
	const ELECTRODE_H  ; 111
	const GROWLITHE_H  ; 112
	const ARCANINE_H   ; 113
	const EXEGGCUTE    ; 114
	const EXEGGUTOR    ; 115
	const NIDORAN_F    ; 116
	const NIDORINA     ; 117
	const NIDOQUEEN    ; 118
	const NIDORAN_M    ; 119
	const NIDORINO     ; 11a
	const NIDOKING     ; 11b
	const RIOLU        ; 11c
	const LUCARIO      ; 11d
	const ARON         ; 11e
	const LAIRON       ; 11f
	const AGGRON       ; 120
	const AEGISLASH    ; 121
	const MISDREAVUS   ; 122
	const MISMAGIUS    ; 123
	const HAPPINY      ; 124
	const CHANSEY      ; 125
	const BLISSEY      ; 126
	const ROWLET       ; 127
	const DARTRIX      ; 128
	const DECIDUEYE    ; 129
	const LITTEN       ; 12a
	const TORRACAT     ; 12b
	const INCINEROAR   ; 12c
	const POPPLIO      ; 12d
	const BRIONNE      ; 12e
	const PRIMARINA    ; 12f
	const EXPLOUD      ; 130
	const MUNCHLAX     ; 131
	const SNORLAX      ; 132
	const AXEW         ; 133
	const FRAXURE      ; 134
	const HAXORUS      ; 135
	const DRATINI      ; 136
	const DRAGONAIR    ; 137
	const DRAGONITE    ; 138
	const LARVITAR     ; 139
	const PUPITAR      ; 13a
	const TYRANITAR    ; 13b
	const BAGON        ; 13c
	const SHELGON      ; 13d
	const SALAMENCE    ; 13e
	const BELDUM       ; 13f
	const METANG       ; 140
	const METAGROSS    ; 141
	const DEINO        ; 142
	const ZWEILOUS     ; 143
	const HYDREIGON    ; 144
	const GOODRA       ; 145
	const DREEPY       ; 146
	const DRAKLOAK     ; 147
	const DRAGAPULT    ; 148
	const BAXCALIBUR   ; 149
	const PORYGON      ; 14a
	const PORYGON2     ; 14b
	const PORYGONZ     ; 14c
	const OMANYTE      ; 14d
	const OMASTAR      ; 14e
	const LILEEP       ; 14f
	const CRADILY      ; 150
	const AERODACTYL   ; 151
	const DURALUDON    ; 152
	const ROTOM        ; 153
	const ABSOL        ; 154
	const GHOLDENGO    ; 155
	const VOLCANION    ; 156
	const DARKRAI      ; 157
	const MELMETAL     ; 158
	const ARTICUNO     ; 159
	const ZAPDOS       ; 15a
	const MOLTRES      ; 15b
	const LUGIA        ; 15c
	const RAIKOU       ; 15d
	const ENTEI        ; 15e
	const SUICUNE      ; 15f
	const HO_OH        ; 160
	const LATIAS       ; 161
	const LATIOS       ; 162
	const KYOGRE       ; 163
	const GROUDON      ; 164
	const RAYQUAZA     ; 165
	const REGIROCK     ; 166
	const REGICE       ; 167
	const REGISTEEL    ; 168
	const REGIELEKI    ; 169
	const REGIDRAGO    ; 16a
	const REGIGIGAS    ; 16b
	const UNOWN        ; 16c
	const NOWN         ; 16d
	const JIRACHI      ; 16e
	const CELEBI       ; 16f
	const DITTO        ; 170
	const MEW          ; 171
	const MEWTWO       ; 172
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
