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

	; first 128 pokemon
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
	const LUXIO        ; 41
	const LUXRAY       ; 42
	const AZURILL      ; 43
	const MARILL       ; 44
	const AZUMARILL    ; 45
	const POLIWAG      ; 46
	const POLIWHIRL    ; 47
	const POLIWRATH    ; 48
	const POLITOED     ; 49
	const LOTAD        ; 4a
	const LOMBRE       ; 4b
	const LUDICOLO     ; 4c
	const DRILBUR      ; 4d
	const EXCADRILL    ; 4e
	const ORTHWORM     ; 4f
	const TEDDIURSA    ; 50
	const URSARING     ; 51
	const URSALUNA     ; 52
	const URSALUNA_B   ; 53
	const MAWILE       ; 54
	const SOLOSIS      ; 55
	const RHYHORN      ; 56
	const RHYDON       ; 57
	const RHYPERIOR    ; 58
	const DUOSION      ; 59
	const REUNICLUS    ; 5a
	const GASTLY       ; 5b
	const HAUNTER      ; 5c
	const GENGAR       ; 5d
	const SMEARGLE     ; 5e
	const COTTONEE     ; 5f
	const WHIMSICOTT   ; 60
	const SWABLU       ; 61
	const ALTARIA      ; 62
	const YANMA        ; 63
	const YANMEGA      ; 64
	const SKORUPI      ; 65
	const DRAPION      ; 66
	const WOOPER       ; 67
	const QUAGSIRE     ; 68
	const HOUNDOUR     ; 69
	const HOUNDOOM     ; 6a
	const MAGIKARP     ; 6b
	const GYARADOS     ; 6c
	const FEEBAS       ; 6d
	const MILOTIC      ; 6e
	const GLIGAR       ; 6f
	const GLISCOR      ; 70
	const MACHOP       ; 71
	const MACHOKE      ; 72
	const MACHAMP      ; 73
	const GIBLE        ; 74
	const GABITE       ; 75
	const GARCHOMP     ; 76
	const ONIX         ; 77
	const STEELIX      ; 78
	const SPEAROW      ; 79
	const FEAROW       ; 7a
	const DODUO        ; 7b
	const DODRIO       ; 7c
	const PONYTA       ; 7d
	const RAPIDASH     ; 7e
	const PONYTA_G     ; 7f
	const RAPIDASH_G   ; 80

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 81
	const SLOWBRO      ; 82
	const SLOWKING     ; 83
	const SLOWPOKE_G   ; 84
	const SLOWBRO_G    ; 85
	const SLOWKING_G   ; 86
	const SHROOMISH    ; 87
	const BRELOOM      ; 88
	const TANGELA      ; 89
	const TANGROWTH    ; 8a
	const FOONGUS      ; 8b
	const AMOONGUSS    ; 8c
	const VENIPEDE     ; 8d
	const WHIRLIPEDE   ; 8e
	const SCOLIPEDE    ; 8f
	const LARVESTA     ; 90
	const VOLCARONA    ; 91
	const SCYTHER      ; 92
	const SCIZOR       ; 93
	const KLEAVOR      ; 94
	const KARRABLAST   ; 95
	const ESCAVALIER   ; 96
	const SHELMET      ; 97
	const ACCELGOR     ; 98
	const MANKEY       ; 99
	const PRIMEAPE     ; 9a
	const ANNIHILAPE   ; 9b
	const FERROSEED    ; 9c
	const FERROTHORN   ; 9d
	const HERACROSS    ; 9e
	const BUDEW        ; 9f
	const ROSELIA      ; a0
	const ROSERADE     ; a1
	const ABRA         ; a2
	const KADABRA      ; a3
	const ALAKAZAM     ; a4
	const MEOWTH       ; a5
	const PERSIAN      ; a6
	const SNUBBULL     ; a7
	const GRANBULL     ; a8
	const DROWZEE      ; a9
	const HYPNO        ; aa
	const MR__MIME     ; ab
	const VULPIX       ; ac
	const NINETALES    ; ad
	const VULPIX_A     ; ae
	const NINETALES_A  ; af
	const BULBASAUR    ; b0
	const IVYSAUR      ; b1
	const VENUSAUR     ; b2
	const SUDOWOODO    ; b3
	const KOFFING      ; b4
	const WEEZING      ; b5
	const GRIMER       ; b6
	const MUK          ; b7
	const MAGBY        ; b8
	const MAGMAR       ; b9
	const MAGMORTAR    ; ba
	const SABLEYE      ; bb
	const CHARMANDER   ; bc
	const CHARMELEON   ; bd
	const CHARIZARD    ; be
	const MILTANK      ; bf
	const TAUROS       ; c0
	const TORCHIC      ; c1
	const COMBUSKEN    ; c2
	const BLAZIKEN     ; c3
	const LAPRAS       ; c4
	const SHELLDER     ; c5
	const CLOYSTER     ; c6
	const STARYU       ; c7
	const STARMIE      ; c8
	const VIKAVOLT     ; c9
	const ELEKID       ; ca
	const ELECTABUZZ   ; cb
	const ELECTIVIRE   ; cc
	const DUSKULL      ; cd
	const DUSCLOPS     ; ce
	const DUSKNOIR     ; cf
	const MAGNEMITE    ; d0
	const MAGNETON     ; d1
	const MAGNEZONE    ; d2
	const EELEKTROSS   ; d3
	const SHUCKLE      ; d4
	const CORSOLA      ; d5
	const CHINCHOU     ; d6
	const LANTURN      ; d7
	const TENTACOOL    ; d8
	const TENTACRUEL   ; d9
	const MAREANIE     ; da
	const TOXAPEX      ; db
	const HORSEA       ; dc
	const SEADRA       ; dd
	const KINGDRA      ; de
	const DHELMISE     ; df
	const DRAGALGE     ; e0
	const CLEFFA       ; e1
	const CLEFAIRY     ; e2
	const CLEFABLE     ; e3
	const SOLROCK      ; e4
	const LUNATONE     ; e5
	const ROGGENROLA   ; e6
	const BOLDORE      ; e7
	const GIGALITH     ; e8
	const SQUIRTLE     ; e9
	const WARTORTLE    ; ea
	const BLASTOISE    ; eb
	const MURKROW      ; ec
	const HONCHKROW    ; ed
	const NATU         ; ee
	const XATU         ; ef
	const MUDKIP       ; f0
	const MARSHTOMP    ; f1
	const SWAMPERT     ; f2
	const HOPPIP       ; f3
	const SKIPLOOM     ; f4
	const JUMPLUFF     ; f5
	const SNOVER       ; f6
	const ABOMASNOW    ; f7
	const TREECKO      ; f8
	const GROVYLE      ; f9
	const SCEPTILE     ; fa
	const DELIBIRD     ; fb
	const SMOOCHUM     ; fc
	const JYNX         ; fd
	const SNORUNT      ; fe
	const GLALIE       ; ff
	const FROSLASS     ; 100
	const SWINUB       ; 101
	const PILOSWINE    ; 102
	const MAMOSWINE    ; 103

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 104
	const WEAVILE      ; 105
	const SNEASEL_H    ; 106
	const SNEASLER     ; 107
	const CRABOMINABLE ; 108
	const DONDOZO      ; 109
	const CYCLIZAR     ; 10a
	const SKARMORY     ; 10b
	const TORTERRA     ; 10c
	const LITWICK      ; 10d
	const LAMPENT      ; 10e
	const CHANDELURE   ; 10f
	const MIMIKYU      ; 110
	const DIGLETT_A    ; 111
	const DUGTRIO_A    ; 112
	const GEODUDE_A    ; 113
	const GRAVELER_A   ; 114
	const GOLEM_A      ; 115
	const VOLTORB_H    ; 116
	const ELECTRODE_H  ; 117
	const GROWLITHE_H  ; 118
	const ARCANINE_H   ; 119
	const EXEGGCUTE    ; 11a
	const EXEGGUTOR    ; 11b
	const NIDORAN_F    ; 11c
	const NIDORINA     ; 11d
	const NIDOQUEEN    ; 11e
	const NIDORAN_M    ; 11f
	const NIDORINO     ; 120
	const NIDOKING     ; 121
	const RIOLU        ; 122
	const LUCARIO      ; 123
	const ARON         ; 124
	const LAIRON       ; 125
	const AGGRON       ; 126
	const AEGISLASH    ; 127
	const MISDREAVUS   ; 128
	const MISMAGIUS    ; 129
	const HAPPINY      ; 12a
	const CHANSEY      ; 12b
	const BLISSEY      ; 12c
	const ROWLET       ; 12d
	const DARTRIX      ; 12e
	const DECIDUEYE    ; 12f
	const LITTEN       ; 130
	const TORRACAT     ; 131
	const INCINEROAR   ; 132
	const POPPLIO      ; 133
	const BRIONNE      ; 134
	const PRIMARINA    ; 135
	const EXPLOUD      ; 136
	const MUNCHLAX     ; 137
	const SNORLAX      ; 138
	const AXEW         ; 139
	const FRAXURE      ; 13a
	const HAXORUS      ; 13b
	const DRATINI      ; 13c
	const DRAGONAIR    ; 13d
	const DRAGONITE    ; 13e
	const LARVITAR     ; 13f
	const PUPITAR      ; 140
	const TYRANITAR    ; 141
	const BAGON        ; 142
	const SHELGON      ; 143
	const SALAMENCE    ; 144
	const BELDUM       ; 145
	const METANG       ; 146
	const METAGROSS    ; 147
	const DEINO        ; 148
	const ZWEILOUS     ; 149
	const HYDREIGON    ; 14a
	const GOODRA       ; 14b
	const DREEPY       ; 14c
	const DRAKLOAK     ; 14d
	const DRAGAPULT    ; 14e
	const BAXCALIBUR   ; 14f
	const PORYGON      ; 150
	const PORYGON2     ; 151
	const PORYGONZ     ; 152
	const OMANYTE      ; 153
	const OMASTAR      ; 154
	const LILEEP       ; 155
	const CRADILY      ; 156
	const AERODACTYL   ; 157
	const DURALUDON    ; 158
	const ROTOM        ; 159
	const ABSOL        ; 15a
	const GHOLDENGO    ; 15b
	const VOLCANION    ; 15c
	const DARKRAI      ; 15d
	const MELMETAL     ; 15e
	const ARTICUNO     ; 15f
	const ZAPDOS       ; 160
	const MOLTRES      ; 161
	const LUGIA        ; 162
	const RAIKOU       ; 163
	const ENTEI        ; 164
	const SUICUNE      ; 165
	const HO_OH        ; 166
	const LATIAS       ; 167
	const LATIOS       ; 168
	const KYOGRE       ; 169
	const GROUDON      ; 16a
	const RAYQUAZA     ; 16b
	const REGIROCK     ; 16c
	const REGICE       ; 16d
	const REGISTEEL    ; 16e
	const REGIELEKI    ; 16f
	const REGIDRAGO    ; 170
	const REGIGIGAS    ; 171
	const UNOWN        ; 172
	const NOWN         ; 173
	const JIRACHI      ; 174
	const CELEBI       ; 175
	const DITTO        ; 176
	const MEW          ; 177
	const MEWTWO       ; 178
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
