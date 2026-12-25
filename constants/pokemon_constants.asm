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

	; first 133 pokemon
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
	const SANDILE      ; 50
	const KROKOROK     ; 51
	const KROOKODILE   ; 52
	const ORTHWORM     ; 53
	const TEDDIURSA    ; 54
	const URSARING     ; 55
	const URSALUNA     ; 56
	const URSALUNA_B   ; 57
	const MAWILE       ; 58
	const SOLOSIS      ; 59
	const RHYHORN      ; 5a
	const RHYDON       ; 5b
	const RHYPERIOR    ; 5c
	const DUOSION      ; 5d
	const REUNICLUS    ; 5e
	const GASTLY       ; 5f
	const HAUNTER      ; 60
	const GENGAR       ; 61
	const SMEARGLE     ; 62
	const COTTONEE     ; 63
	const WHIMSICOTT   ; 64
	const SWABLU       ; 65
	const ALTARIA      ; 66
	const YANMA        ; 67
	const YANMEGA      ; 68
	const MASQUERAIN   ; 69
	const SKORUPI      ; 6a
	const DRAPION      ; 6b
	const WOOPER       ; 6c
	const QUAGSIRE     ; 6d
	const HOUNDOUR     ; 6e
	const HOUNDOOM     ; 6f
	const MAGIKARP     ; 70
	const GYARADOS     ; 71
	const FEEBAS       ; 72
	const MILOTIC      ; 73
	const GLIGAR       ; 74
	const GLISCOR      ; 75
	const MACHOP       ; 76
	const MACHOKE      ; 77
	const MACHAMP      ; 78
	const GIBLE        ; 79
	const GABITE       ; 7a
	const GARCHOMP     ; 7b
	const ONIX         ; 7c
	const STEELIX      ; 7d
	const SPEAROW      ; 7e
	const FEAROW       ; 7f
	const DODUO        ; 80
	const DODRIO       ; 81
	const PONYTA       ; 82
	const RAPIDASH     ; 83
	const PONYTA_G     ; 84
	const RAPIDASH_G   ; 85

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 86
	const SLOWBRO      ; 87
	const SLOWKING     ; 88
	const SLOWPOKE_G   ; 89
	const SLOWBRO_G    ; 8a
	const SLOWKING_G   ; 8b
	const SHROOMISH    ; 8c
	const BRELOOM      ; 8d
	const TANGELA      ; 8e
	const TANGROWTH    ; 8f
	const FOONGUS      ; 90
	const AMOONGUSS    ; 91
	const VENIPEDE     ; 92
	const WHIRLIPEDE   ; 93
	const SCOLIPEDE    ; 94
	const LARVESTA     ; 95
	const VOLCARONA    ; 96
	const SCYTHER      ; 97
	const SCIZOR       ; 98
	const KLEAVOR      ; 99
	const KARRABLAST   ; 9a
	const ESCAVALIER   ; 9b
	const SHELMET      ; 9c
	const ACCELGOR     ; 9d
	const MANKEY       ; 9e
	const PRIMEAPE     ; 9f
	const ANNIHILAPE   ; a0
	const FERROSEED    ; a1
	const FERROTHORN   ; a2
	const HERACROSS    ; a3
	const BUDEW        ; a4
	const ROSELIA      ; a5
	const ROSERADE     ; a6
	const ABRA         ; a7
	const KADABRA      ; a8
	const ALAKAZAM     ; a9
	const MEOWTH       ; aa
	const PERSIAN      ; ab
	const SNUBBULL     ; ac
	const GRANBULL     ; ad
	const DROWZEE      ; ae
	const HYPNO        ; af
	const MR__MIME     ; b0
	const VULPIX       ; b1
	const NINETALES    ; b2
	const VULPIX_A     ; b3
	const NINETALES_A  ; b4
	const BULBASAUR    ; b5
	const IVYSAUR      ; b6
	const VENUSAUR     ; b7
	const SUDOWOODO    ; b8
	const KOFFING      ; b9
	const WEEZING      ; ba
	const GRIMER       ; bb
	const MUK          ; bc
	const MAGBY        ; bd
	const MAGMAR       ; be
	const MAGMORTAR    ; bf
	const SABLEYE      ; c0
	const CHARMANDER   ; c1
	const CHARMELEON   ; c2
	const CHARIZARD    ; c3
	const MILTANK      ; c4
	const TAUROS       ; c5
	const TORCHIC      ; c6
	const COMBUSKEN    ; c7
	const BLAZIKEN     ; c8
	const LAPRAS       ; c9
	const SHELLDER     ; ca
	const CLOYSTER     ; cb
	const STARYU       ; cc
	const STARMIE      ; cd
	const VIKAVOLT     ; ce
	const ELEKID       ; cf
	const ELECTABUZZ   ; d0
	const ELECTIVIRE   ; d1
	const DUSKULL      ; d2
	const DUSCLOPS     ; d3
	const DUSKNOIR     ; d4
	const MAGNEMITE    ; d5
	const MAGNETON     ; d6
	const MAGNEZONE    ; d7
	const EELEKTROSS   ; d8
	const SHUCKLE      ; d9
	const CORSOLA      ; da
	const CHINCHOU     ; db
	const LANTURN      ; dc
	const TENTACOOL    ; dd
	const TENTACRUEL   ; de
	const MAREANIE     ; df
	const TOXAPEX      ; e0
	const HORSEA       ; e1
	const SEADRA       ; e2
	const KINGDRA      ; e3
	const DHELMISE     ; e4
	const DRAGALGE     ; e5
	const CLEFFA       ; e6
	const CLEFAIRY     ; e7
	const CLEFABLE     ; e8
	const SOLROCK      ; e9
	const LUNATONE     ; ea
	const ROGGENROLA   ; eb
	const BOLDORE      ; ec
	const GIGALITH     ; ed
	const SQUIRTLE     ; ee
	const WARTORTLE    ; ef
	const BLASTOISE    ; f0
	const MURKROW      ; f1
	const HONCHKROW    ; f2
	const NATU         ; f3
	const XATU         ; f4
	const MUDKIP       ; f5
	const MARSHTOMP    ; f6
	const SWAMPERT     ; f7
	const HOPPIP       ; f8
	const SKIPLOOM     ; f9
	const JUMPLUFF     ; fa
	const SNOVER       ; fb
	const ABOMASNOW    ; fc
	const TREECKO      ; fd
	const GROVYLE      ; fe
	const SCEPTILE     ; ff
	const DELIBIRD     ; 100
	const SMOOCHUM     ; 101
	const JYNX         ; 102
	const SNORUNT      ; 103
	const GLALIE       ; 104
	const FROSLASS     ; 105
	const SWINUB       ; 106
	const PILOSWINE    ; 107
	const MAMOSWINE    ; 108

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 109
	const WEAVILE      ; 10a
	const SNEASEL_H    ; 10b
	const SNEASLER     ; 10c
	const CRABOMINABLE ; 10d
	const DONDOZO      ; 10e
	const CYCLIZAR     ; 10f
	const SKARMORY     ; 110
	const TORTERRA     ; 111
	const LITWICK      ; 112
	const LAMPENT      ; 113
	const CHANDELURE   ; 114
	const MIMIKYU      ; 115
	const DIGLETT_A    ; 116
	const DUGTRIO_A    ; 117
	const GEODUDE_A    ; 118
	const GRAVELER_A   ; 119
	const GOLEM_A      ; 11a
	const VOLTORB_H    ; 11b
	const ELECTRODE_H  ; 11c
	const GROWLITHE_H  ; 11d
	const ARCANINE_H   ; 11e
	const EXEGGCUTE    ; 11f
	const EXEGGUTOR    ; 120
	const NIDORAN_F    ; 121
	const NIDORINA     ; 122
	const NIDOQUEEN    ; 123
	const NIDORAN_M    ; 124
	const NIDORINO     ; 125
	const NIDOKING     ; 126
	const RIOLU        ; 127
	const LUCARIO      ; 128
	const ARON         ; 129
	const LAIRON       ; 12a
	const AGGRON       ; 12b
	const AEGISLASH    ; 12c
	const MISDREAVUS   ; 12d
	const MISMAGIUS    ; 12e
	const HAPPINY      ; 12f
	const CHANSEY      ; 130
	const BLISSEY      ; 131
	const ROWLET       ; 132
	const DARTRIX      ; 133
	const DECIDUEYE    ; 134
	const LITTEN       ; 135
	const TORRACAT     ; 136
	const INCINEROAR   ; 137
	const POPPLIO      ; 138
	const BRIONNE      ; 139
	const PRIMARINA    ; 13a
	const EXPLOUD      ; 13b
	const MUNCHLAX     ; 13c
	const SNORLAX      ; 13d
	const AXEW         ; 13e
	const FRAXURE      ; 13f
	const HAXORUS      ; 140
	const DRATINI      ; 141
	const DRAGONAIR    ; 142
	const DRAGONITE    ; 143
	const LARVITAR     ; 144
	const PUPITAR      ; 145
	const TYRANITAR    ; 146
	const BAGON        ; 147
	const SHELGON      ; 148
	const SALAMENCE    ; 149
	const BELDUM       ; 14a
	const METANG       ; 14b
	const METAGROSS    ; 14c
	const DEINO        ; 14d
	const ZWEILOUS     ; 14e
	const HYDREIGON    ; 14f
	const GOODRA       ; 150
	const DREEPY       ; 151
	const DRAKLOAK     ; 152
	const DRAGAPULT    ; 153
	const BAXCALIBUR   ; 154
	const PORYGON      ; 155
	const PORYGON2     ; 156
	const PORYGONZ     ; 157
	const OMANYTE      ; 158
	const OMASTAR      ; 159
	const LILEEP       ; 15a
	const CRADILY      ; 15b
	const AERODACTYL   ; 15c
	const DURALUDON    ; 15d
	const ROTOM        ; 15e
	const ABSOL        ; 15f
	const GHOLDENGO    ; 160
	const VOLCANION    ; 161
	const DARKRAI      ; 162
	const MELMETAL     ; 163
	const ARTICUNO     ; 164
	const ZAPDOS       ; 165
	const MOLTRES      ; 166
	const LUGIA        ; 167
	const RAIKOU       ; 168
	const ENTEI        ; 169
	const SUICUNE      ; 16a
	const HO_OH        ; 16b
	const LATIAS       ; 16c
	const LATIOS       ; 16d
	const KYOGRE       ; 16e
	const GROUDON      ; 16f
	const RAYQUAZA     ; 170
	const REGIROCK     ; 171
	const REGICE       ; 172
	const REGISTEEL    ; 173
	const REGIELEKI    ; 174
	const REGIDRAGO    ; 175
	const REGIGIGAS    ; 176
	const UNOWN        ; 177
	const NOWN         ; 178
	const JIRACHI      ; 179
	const CELEBI       ; 17a
	const DITTO        ; 17b
	const MEW          ; 17c
	const MEWTWO       ; 17d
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
