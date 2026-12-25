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

	; first 130 pokemon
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
	const SHINX        ; 41
	const LUXIO        ; 42
	const LUXRAY       ; 43
	const AZURILL      ; 44
	const MARILL       ; 45
	const AZUMARILL    ; 46
	const POLIWAG      ; 47
	const POLIWHIRL    ; 48
	const POLIWRATH    ; 49
	const POLITOED     ; 4a
	const LOTAD        ; 4b
	const LOMBRE       ; 4c
	const LUDICOLO     ; 4d
	const DRILBUR      ; 4e
	const EXCADRILL    ; 4f
	const KROOKODILE   ; 50
	const ORTHWORM     ; 51
	const TEDDIURSA    ; 52
	const URSARING     ; 53
	const URSALUNA     ; 54
	const URSALUNA_B   ; 55
	const MAWILE       ; 56
	const SOLOSIS      ; 57
	const RHYHORN      ; 58
	const RHYDON       ; 59
	const RHYPERIOR    ; 5a
	const DUOSION      ; 5b
	const REUNICLUS    ; 5c
	const GASTLY       ; 5d
	const HAUNTER      ; 5e
	const GENGAR       ; 5f
	const SMEARGLE     ; 60
	const COTTONEE     ; 61
	const WHIMSICOTT   ; 62
	const SWABLU       ; 63
	const ALTARIA      ; 64
	const YANMA        ; 65
	const YANMEGA      ; 66
	const SKORUPI      ; 67
	const DRAPION      ; 68
	const WOOPER       ; 69
	const QUAGSIRE     ; 6a
	const HOUNDOUR     ; 6b
	const HOUNDOOM     ; 6c
	const MAGIKARP     ; 6d
	const GYARADOS     ; 6e
	const FEEBAS       ; 6f
	const MILOTIC      ; 70
	const GLIGAR       ; 71
	const GLISCOR      ; 72
	const MACHOP       ; 73
	const MACHOKE      ; 74
	const MACHAMP      ; 75
	const GIBLE        ; 76
	const GABITE       ; 77
	const GARCHOMP     ; 78
	const ONIX         ; 79
	const STEELIX      ; 7a
	const SPEAROW      ; 7b
	const FEAROW       ; 7c
	const DODUO        ; 7d
	const DODRIO       ; 7e
	const PONYTA       ; 7f
	const RAPIDASH     ; 80
	const PONYTA_G     ; 81
	const RAPIDASH_G   ; 82

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 83
	const SLOWBRO      ; 84
	const SLOWKING     ; 85
	const SLOWPOKE_G   ; 86
	const SLOWBRO_G    ; 87
	const SLOWKING_G   ; 88
	const SHROOMISH    ; 89
	const BRELOOM      ; 8a
	const TANGELA      ; 8b
	const TANGROWTH    ; 8c
	const FOONGUS      ; 8d
	const AMOONGUSS    ; 8e
	const VENIPEDE     ; 8f
	const WHIRLIPEDE   ; 90
	const SCOLIPEDE    ; 91
	const LARVESTA     ; 92
	const VOLCARONA    ; 93
	const SCYTHER      ; 94
	const SCIZOR       ; 95
	const KLEAVOR      ; 96
	const KARRABLAST   ; 97
	const ESCAVALIER   ; 98
	const SHELMET      ; 99
	const ACCELGOR     ; 9a
	const MANKEY       ; 9b
	const PRIMEAPE     ; 9c
	const ANNIHILAPE   ; 9d
	const FERROSEED    ; 9e
	const FERROTHORN   ; 9f
	const HERACROSS    ; a0
	const BUDEW        ; a1
	const ROSELIA      ; a2
	const ROSERADE     ; a3
	const ABRA         ; a4
	const KADABRA      ; a5
	const ALAKAZAM     ; a6
	const MEOWTH       ; a7
	const PERSIAN      ; a8
	const SNUBBULL     ; a9
	const GRANBULL     ; aa
	const DROWZEE      ; ab
	const HYPNO        ; ac
	const MR__MIME     ; ad
	const VULPIX       ; ae
	const NINETALES    ; af
	const VULPIX_A     ; b0
	const NINETALES_A  ; b1
	const BULBASAUR    ; b2
	const IVYSAUR      ; b3
	const VENUSAUR     ; b4
	const SUDOWOODO    ; b5
	const KOFFING      ; b6
	const WEEZING      ; b7
	const GRIMER       ; b8
	const MUK          ; b9
	const MAGBY        ; ba
	const MAGMAR       ; bb
	const MAGMORTAR    ; bc
	const SABLEYE      ; bd
	const CHARMANDER   ; be
	const CHARMELEON   ; bf
	const CHARIZARD    ; c0
	const MILTANK      ; c1
	const TAUROS       ; c2
	const TORCHIC      ; c3
	const COMBUSKEN    ; c4
	const BLAZIKEN     ; c5
	const LAPRAS       ; c6
	const SHELLDER     ; c7
	const CLOYSTER     ; c8
	const STARYU       ; c9
	const STARMIE      ; ca
	const VIKAVOLT     ; cb
	const ELEKID       ; cc
	const ELECTABUZZ   ; cd
	const ELECTIVIRE   ; ce
	const DUSKULL      ; cf
	const DUSCLOPS     ; d0
	const DUSKNOIR     ; d1
	const MAGNEMITE    ; d2
	const MAGNETON     ; d3
	const MAGNEZONE    ; d4
	const EELEKTROSS   ; d5
	const SHUCKLE      ; d6
	const CORSOLA      ; d7
	const CHINCHOU     ; d8
	const LANTURN      ; d9
	const TENTACOOL    ; da
	const TENTACRUEL   ; db
	const MAREANIE     ; dc
	const TOXAPEX      ; dd
	const HORSEA       ; de
	const SEADRA       ; df
	const KINGDRA      ; e0
	const DHELMISE     ; e1
	const DRAGALGE     ; e2
	const CLEFFA       ; e3
	const CLEFAIRY     ; e4
	const CLEFABLE     ; e5
	const SOLROCK      ; e6
	const LUNATONE     ; e7
	const ROGGENROLA   ; e8
	const BOLDORE      ; e9
	const GIGALITH     ; ea
	const SQUIRTLE     ; eb
	const WARTORTLE    ; ec
	const BLASTOISE    ; ed
	const MURKROW      ; ee
	const HONCHKROW    ; ef
	const NATU         ; f0
	const XATU         ; f1
	const MUDKIP       ; f2
	const MARSHTOMP    ; f3
	const SWAMPERT     ; f4
	const HOPPIP       ; f5
	const SKIPLOOM     ; f6
	const JUMPLUFF     ; f7
	const SNOVER       ; f8
	const ABOMASNOW    ; f9
	const TREECKO      ; fa
	const GROVYLE      ; fb
	const SCEPTILE     ; fc
	const DELIBIRD     ; fd
	const SMOOCHUM     ; fe
	const JYNX         ; ff
	const SNORUNT      ; 100
	const GLALIE       ; 101
	const FROSLASS     ; 102
	const SWINUB       ; 103
	const PILOSWINE    ; 104
	const MAMOSWINE    ; 105

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 106
	const WEAVILE      ; 107
	const SNEASEL_H    ; 108
	const SNEASLER     ; 109
	const CRABOMINABLE ; 10a
	const DONDOZO      ; 10b
	const CYCLIZAR     ; 10c
	const SKARMORY     ; 10d
	const TORTERRA     ; 10e
	const LITWICK      ; 10f
	const LAMPENT      ; 110
	const CHANDELURE   ; 111
	const MIMIKYU      ; 112
	const DIGLETT_A    ; 113
	const DUGTRIO_A    ; 114
	const GEODUDE_A    ; 115
	const GRAVELER_A   ; 116
	const GOLEM_A      ; 117
	const VOLTORB_H    ; 118
	const ELECTRODE_H  ; 119
	const GROWLITHE_H  ; 11a
	const ARCANINE_H   ; 11b
	const EXEGGCUTE    ; 11c
	const EXEGGUTOR    ; 11d
	const NIDORAN_F    ; 11e
	const NIDORINA     ; 11f
	const NIDOQUEEN    ; 120
	const NIDORAN_M    ; 121
	const NIDORINO     ; 122
	const NIDOKING     ; 123
	const RIOLU        ; 124
	const LUCARIO      ; 125
	const ARON         ; 126
	const LAIRON       ; 127
	const AGGRON       ; 128
	const AEGISLASH    ; 129
	const MISDREAVUS   ; 12a
	const MISMAGIUS    ; 12b
	const HAPPINY      ; 12c
	const CHANSEY      ; 12d
	const BLISSEY      ; 12e
	const ROWLET       ; 12f
	const DARTRIX      ; 130
	const DECIDUEYE    ; 131
	const LITTEN       ; 132
	const TORRACAT     ; 133
	const INCINEROAR   ; 134
	const POPPLIO      ; 135
	const BRIONNE      ; 136
	const PRIMARINA    ; 137
	const EXPLOUD      ; 138
	const MUNCHLAX     ; 139
	const SNORLAX      ; 13a
	const AXEW         ; 13b
	const FRAXURE      ; 13c
	const HAXORUS      ; 13d
	const DRATINI      ; 13e
	const DRAGONAIR    ; 13f
	const DRAGONITE    ; 140
	const LARVITAR     ; 141
	const PUPITAR      ; 142
	const TYRANITAR    ; 143
	const BAGON        ; 144
	const SHELGON      ; 145
	const SALAMENCE    ; 146
	const BELDUM       ; 147
	const METANG       ; 148
	const METAGROSS    ; 149
	const DEINO        ; 14a
	const ZWEILOUS     ; 14b
	const HYDREIGON    ; 14c
	const GOODRA       ; 14d
	const DREEPY       ; 14e
	const DRAKLOAK     ; 14f
	const DRAGAPULT    ; 150
	const BAXCALIBUR   ; 151
	const PORYGON      ; 152
	const PORYGON2     ; 153
	const PORYGONZ     ; 154
	const OMANYTE      ; 155
	const OMASTAR      ; 156
	const LILEEP       ; 157
	const CRADILY      ; 158
	const AERODACTYL   ; 159
	const DURALUDON    ; 15a
	const ROTOM        ; 15b
	const ABSOL        ; 15c
	const GHOLDENGO    ; 15d
	const VOLCANION    ; 15e
	const DARKRAI      ; 15f
	const MELMETAL     ; 160
	const ARTICUNO     ; 161
	const ZAPDOS       ; 162
	const MOLTRES      ; 163
	const LUGIA        ; 164
	const RAIKOU       ; 165
	const ENTEI        ; 166
	const SUICUNE      ; 167
	const HO_OH        ; 168
	const LATIAS       ; 169
	const LATIOS       ; 16a
	const KYOGRE       ; 16b
	const GROUDON      ; 16c
	const RAYQUAZA     ; 16d
	const REGIROCK     ; 16e
	const REGICE       ; 16f
	const REGISTEEL    ; 170
	const REGIELEKI    ; 171
	const REGIDRAGO    ; 172
	const REGIGIGAS    ; 173
	const UNOWN        ; 174
	const NOWN         ; 175
	const JIRACHI      ; 176
	const CELEBI       ; 177
	const DITTO        ; 178
	const MEW          ; 179
	const MEWTWO       ; 17a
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
