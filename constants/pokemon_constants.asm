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

	; first 129 pokemon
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
	const ORTHWORM     ; 50
	const TEDDIURSA    ; 51
	const URSARING     ; 52
	const URSALUNA     ; 53
	const URSALUNA_B   ; 54
	const MAWILE       ; 55
	const SOLOSIS      ; 56
	const RHYHORN      ; 57
	const RHYDON       ; 58
	const RHYPERIOR    ; 59
	const DUOSION      ; 5a
	const REUNICLUS    ; 5b
	const GASTLY       ; 5c
	const HAUNTER      ; 5d
	const GENGAR       ; 5e
	const SMEARGLE     ; 5f
	const COTTONEE     ; 60
	const WHIMSICOTT   ; 61
	const SWABLU       ; 62
	const ALTARIA      ; 63
	const YANMA        ; 64
	const YANMEGA      ; 65
	const SKORUPI      ; 66
	const DRAPION      ; 67
	const WOOPER       ; 68
	const QUAGSIRE     ; 69
	const HOUNDOUR     ; 6a
	const HOUNDOOM     ; 6b
	const MAGIKARP     ; 6c
	const GYARADOS     ; 6d
	const FEEBAS       ; 6e
	const MILOTIC      ; 6f
	const GLIGAR       ; 70
	const GLISCOR      ; 71
	const MACHOP       ; 72
	const MACHOKE      ; 73
	const MACHAMP      ; 74
	const GIBLE        ; 75
	const GABITE       ; 76
	const GARCHOMP     ; 77
	const ONIX         ; 78
	const STEELIX      ; 79
	const SPEAROW      ; 7a
	const FEAROW       ; 7b
	const DODUO        ; 7c
	const DODRIO       ; 7d
	const PONYTA       ; 7e
	const RAPIDASH     ; 7f
	const PONYTA_G     ; 80
	const RAPIDASH_G   ; 81

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 82
	const SLOWBRO      ; 83
	const SLOWKING     ; 84
	const SLOWPOKE_G   ; 85
	const SLOWBRO_G    ; 86
	const SLOWKING_G   ; 87
	const SHROOMISH    ; 88
	const BRELOOM      ; 89
	const TANGELA      ; 8a
	const TANGROWTH    ; 8b
	const FOONGUS      ; 8c
	const AMOONGUSS    ; 8d
	const VENIPEDE     ; 8e
	const WHIRLIPEDE   ; 8f
	const SCOLIPEDE    ; 90
	const LARVESTA     ; 91
	const VOLCARONA    ; 92
	const SCYTHER      ; 93
	const SCIZOR       ; 94
	const KLEAVOR      ; 95
	const KARRABLAST   ; 96
	const ESCAVALIER   ; 97
	const SHELMET      ; 98
	const ACCELGOR     ; 99
	const MANKEY       ; 9a
	const PRIMEAPE     ; 9b
	const ANNIHILAPE   ; 9c
	const FERROSEED    ; 9d
	const FERROTHORN   ; 9e
	const HERACROSS    ; 9f
	const BUDEW        ; a0
	const ROSELIA      ; a1
	const ROSERADE     ; a2
	const ABRA         ; a3
	const KADABRA      ; a4
	const ALAKAZAM     ; a5
	const MEOWTH       ; a6
	const PERSIAN      ; a7
	const SNUBBULL     ; a8
	const GRANBULL     ; a9
	const DROWZEE      ; aa
	const HYPNO        ; ab
	const MR__MIME     ; ac
	const VULPIX       ; ad
	const NINETALES    ; ae
	const VULPIX_A     ; af
	const NINETALES_A  ; b0
	const BULBASAUR    ; b1
	const IVYSAUR      ; b2
	const VENUSAUR     ; b3
	const SUDOWOODO    ; b4
	const KOFFING      ; b5
	const WEEZING      ; b6
	const GRIMER       ; b7
	const MUK          ; b8
	const MAGBY        ; b9
	const MAGMAR       ; ba
	const MAGMORTAR    ; bb
	const SABLEYE      ; bc
	const CHARMANDER   ; bd
	const CHARMELEON   ; be
	const CHARIZARD    ; bf
	const MILTANK      ; c0
	const TAUROS       ; c1
	const TORCHIC      ; c2
	const COMBUSKEN    ; c3
	const BLAZIKEN     ; c4
	const LAPRAS       ; c5
	const SHELLDER     ; c6
	const CLOYSTER     ; c7
	const STARYU       ; c8
	const STARMIE      ; c9
	const VIKAVOLT     ; ca
	const ELEKID       ; cb
	const ELECTABUZZ   ; cc
	const ELECTIVIRE   ; cd
	const DUSKULL      ; ce
	const DUSCLOPS     ; cf
	const DUSKNOIR     ; d0
	const MAGNEMITE    ; d1
	const MAGNETON     ; d2
	const MAGNEZONE    ; d3
	const EELEKTROSS   ; d4
	const SHUCKLE      ; d5
	const CORSOLA      ; d6
	const CHINCHOU     ; d7
	const LANTURN      ; d8
	const TENTACOOL    ; d9
	const TENTACRUEL   ; da
	const MAREANIE     ; db
	const TOXAPEX      ; dc
	const HORSEA       ; dd
	const SEADRA       ; de
	const KINGDRA      ; df
	const DHELMISE     ; e0
	const DRAGALGE     ; e1
	const CLEFFA       ; e2
	const CLEFAIRY     ; e3
	const CLEFABLE     ; e4
	const SOLROCK      ; e5
	const LUNATONE     ; e6
	const ROGGENROLA   ; e7
	const BOLDORE      ; e8
	const GIGALITH     ; e9
	const SQUIRTLE     ; ea
	const WARTORTLE    ; eb
	const BLASTOISE    ; ec
	const MURKROW      ; ed
	const HONCHKROW    ; ee
	const NATU         ; ef
	const XATU         ; f0
	const MUDKIP       ; f1
	const MARSHTOMP    ; f2
	const SWAMPERT     ; f3
	const HOPPIP       ; f4
	const SKIPLOOM     ; f5
	const JUMPLUFF     ; f6
	const SNOVER       ; f7
	const ABOMASNOW    ; f8
	const TREECKO      ; f9
	const GROVYLE      ; fa
	const SCEPTILE     ; fb
	const DELIBIRD     ; fc
	const SMOOCHUM     ; fd
	const JYNX         ; fe
	const SNORUNT      ; ff
	const GLALIE       ; 100
	const FROSLASS     ; 101
	const SWINUB       ; 102
	const PILOSWINE    ; 103
	const MAMOSWINE    ; 104

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 105
	const WEAVILE      ; 106
	const SNEASEL_H    ; 107
	const SNEASLER     ; 108
	const CRABOMINABLE ; 109
	const DONDOZO      ; 10a
	const CYCLIZAR     ; 10b
	const SKARMORY     ; 10c
	const TORTERRA     ; 10d
	const LITWICK      ; 10e
	const LAMPENT      ; 10f
	const CHANDELURE   ; 110
	const MIMIKYU      ; 111
	const DIGLETT_A    ; 112
	const DUGTRIO_A    ; 113
	const GEODUDE_A    ; 114
	const GRAVELER_A   ; 115
	const GOLEM_A      ; 116
	const VOLTORB_H    ; 117
	const ELECTRODE_H  ; 118
	const GROWLITHE_H  ; 119
	const ARCANINE_H   ; 11a
	const EXEGGCUTE    ; 11b
	const EXEGGUTOR    ; 11c
	const NIDORAN_F    ; 11d
	const NIDORINA     ; 11e
	const NIDOQUEEN    ; 11f
	const NIDORAN_M    ; 120
	const NIDORINO     ; 121
	const NIDOKING     ; 122
	const RIOLU        ; 123
	const LUCARIO      ; 124
	const ARON         ; 125
	const LAIRON       ; 126
	const AGGRON       ; 127
	const AEGISLASH    ; 128
	const MISDREAVUS   ; 129
	const MISMAGIUS    ; 12a
	const HAPPINY      ; 12b
	const CHANSEY      ; 12c
	const BLISSEY      ; 12d
	const ROWLET       ; 12e
	const DARTRIX      ; 12f
	const DECIDUEYE    ; 130
	const LITTEN       ; 131
	const TORRACAT     ; 132
	const INCINEROAR   ; 133
	const POPPLIO      ; 134
	const BRIONNE      ; 135
	const PRIMARINA    ; 136
	const EXPLOUD      ; 137
	const MUNCHLAX     ; 138
	const SNORLAX      ; 139
	const AXEW         ; 13a
	const FRAXURE      ; 13b
	const HAXORUS      ; 13c
	const DRATINI      ; 13d
	const DRAGONAIR    ; 13e
	const DRAGONITE    ; 13f
	const LARVITAR     ; 140
	const PUPITAR      ; 141
	const TYRANITAR    ; 142
	const BAGON        ; 143
	const SHELGON      ; 144
	const SALAMENCE    ; 145
	const BELDUM       ; 146
	const METANG       ; 147
	const METAGROSS    ; 148
	const DEINO        ; 149
	const ZWEILOUS     ; 14a
	const HYDREIGON    ; 14b
	const GOODRA       ; 14c
	const DREEPY       ; 14d
	const DRAKLOAK     ; 14e
	const DRAGAPULT    ; 14f
	const BAXCALIBUR   ; 150
	const PORYGON      ; 151
	const PORYGON2     ; 152
	const PORYGONZ     ; 153
	const OMANYTE      ; 154
	const OMASTAR      ; 155
	const LILEEP       ; 156
	const CRADILY      ; 157
	const AERODACTYL   ; 158
	const DURALUDON    ; 159
	const ROTOM        ; 15a
	const ABSOL        ; 15b
	const GHOLDENGO    ; 15c
	const VOLCANION    ; 15d
	const DARKRAI      ; 15e
	const MELMETAL     ; 15f
	const ARTICUNO     ; 160
	const ZAPDOS       ; 161
	const MOLTRES      ; 162
	const LUGIA        ; 163
	const RAIKOU       ; 164
	const ENTEI        ; 165
	const SUICUNE      ; 166
	const HO_OH        ; 167
	const LATIAS       ; 168
	const LATIOS       ; 169
	const KYOGRE       ; 16a
	const GROUDON      ; 16b
	const RAYQUAZA     ; 16c
	const REGIROCK     ; 16d
	const REGICE       ; 16e
	const REGISTEEL    ; 16f
	const REGIELEKI    ; 170
	const REGIDRAGO    ; 171
	const REGIGIGAS    ; 172
	const UNOWN        ; 173
	const NOWN         ; 174
	const JIRACHI      ; 175
	const CELEBI       ; 176
	const DITTO        ; 177
	const MEW          ; 178
	const MEWTWO       ; 179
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
