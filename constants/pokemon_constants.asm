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

	; first 132 pokemon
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
	const SKORUPI      ; 69
	const DRAPION      ; 6a
	const WOOPER       ; 6b
	const QUAGSIRE     ; 6c
	const HOUNDOUR     ; 6d
	const HOUNDOOM     ; 6e
	const MAGIKARP     ; 6f
	const GYARADOS     ; 70
	const FEEBAS       ; 71
	const MILOTIC      ; 72
	const GLIGAR       ; 73
	const GLISCOR      ; 74
	const MACHOP       ; 75
	const MACHOKE      ; 76
	const MACHAMP      ; 77
	const GIBLE        ; 78
	const GABITE       ; 79
	const GARCHOMP     ; 7a
	const ONIX         ; 7b
	const STEELIX      ; 7c
	const SPEAROW      ; 7d
	const FEAROW       ; 7e
	const DODUO        ; 7f
	const DODRIO       ; 80
	const PONYTA       ; 81
	const RAPIDASH     ; 82
	const PONYTA_G     ; 83
	const RAPIDASH_G   ; 84

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 85
	const SLOWBRO      ; 86
	const SLOWKING     ; 87
	const SLOWPOKE_G   ; 88
	const SLOWBRO_G    ; 89
	const SLOWKING_G   ; 8a
	const SHROOMISH    ; 8b
	const BRELOOM      ; 8c
	const TANGELA      ; 8d
	const TANGROWTH    ; 8e
	const FOONGUS      ; 8f
	const AMOONGUSS    ; 90
	const VENIPEDE     ; 91
	const WHIRLIPEDE   ; 92
	const SCOLIPEDE    ; 93
	const LARVESTA     ; 94
	const VOLCARONA    ; 95
	const SCYTHER      ; 96
	const SCIZOR       ; 97
	const KLEAVOR      ; 98
	const KARRABLAST   ; 99
	const ESCAVALIER   ; 9a
	const SHELMET      ; 9b
	const ACCELGOR     ; 9c
	const MANKEY       ; 9d
	const PRIMEAPE     ; 9e
	const ANNIHILAPE   ; 9f
	const FERROSEED    ; a0
	const FERROTHORN   ; a1
	const HERACROSS    ; a2
	const BUDEW        ; a3
	const ROSELIA      ; a4
	const ROSERADE     ; a5
	const ABRA         ; a6
	const KADABRA      ; a7
	const ALAKAZAM     ; a8
	const MEOWTH       ; a9
	const PERSIAN      ; aa
	const SNUBBULL     ; ab
	const GRANBULL     ; ac
	const DROWZEE      ; ad
	const HYPNO        ; ae
	const MR__MIME     ; af
	const VULPIX       ; b0
	const NINETALES    ; b1
	const VULPIX_A     ; b2
	const NINETALES_A  ; b3
	const BULBASAUR    ; b4
	const IVYSAUR      ; b5
	const VENUSAUR     ; b6
	const SUDOWOODO    ; b7
	const KOFFING      ; b8
	const WEEZING      ; b9
	const GRIMER       ; ba
	const MUK          ; bb
	const MAGBY        ; bc
	const MAGMAR       ; bd
	const MAGMORTAR    ; be
	const SABLEYE      ; bf
	const CHARMANDER   ; c0
	const CHARMELEON   ; c1
	const CHARIZARD    ; c2
	const MILTANK      ; c3
	const TAUROS       ; c4
	const TORCHIC      ; c5
	const COMBUSKEN    ; c6
	const BLAZIKEN     ; c7
	const LAPRAS       ; c8
	const SHELLDER     ; c9
	const CLOYSTER     ; ca
	const STARYU       ; cb
	const STARMIE      ; cc
	const VIKAVOLT     ; cd
	const ELEKID       ; ce
	const ELECTABUZZ   ; cf
	const ELECTIVIRE   ; d0
	const DUSKULL      ; d1
	const DUSCLOPS     ; d2
	const DUSKNOIR     ; d3
	const MAGNEMITE    ; d4
	const MAGNETON     ; d5
	const MAGNEZONE    ; d6
	const EELEKTROSS   ; d7
	const SHUCKLE      ; d8
	const CORSOLA      ; d9
	const CHINCHOU     ; da
	const LANTURN      ; db
	const TENTACOOL    ; dc
	const TENTACRUEL   ; dd
	const MAREANIE     ; de
	const TOXAPEX      ; df
	const HORSEA       ; e0
	const SEADRA       ; e1
	const KINGDRA      ; e2
	const DHELMISE     ; e3
	const DRAGALGE     ; e4
	const CLEFFA       ; e5
	const CLEFAIRY     ; e6
	const CLEFABLE     ; e7
	const SOLROCK      ; e8
	const LUNATONE     ; e9
	const ROGGENROLA   ; ea
	const BOLDORE      ; eb
	const GIGALITH     ; ec
	const SQUIRTLE     ; ed
	const WARTORTLE    ; ee
	const BLASTOISE    ; ef
	const MURKROW      ; f0
	const HONCHKROW    ; f1
	const NATU         ; f2
	const XATU         ; f3
	const MUDKIP       ; f4
	const MARSHTOMP    ; f5
	const SWAMPERT     ; f6
	const HOPPIP       ; f7
	const SKIPLOOM     ; f8
	const JUMPLUFF     ; f9
	const SNOVER       ; fa
	const ABOMASNOW    ; fb
	const TREECKO      ; fc
	const GROVYLE      ; fd
	const SCEPTILE     ; fe
	const DELIBIRD     ; ff
	const SMOOCHUM     ; 100
	const JYNX         ; 101
	const SNORUNT      ; 102
	const GLALIE       ; 103
	const FROSLASS     ; 104
	const SWINUB       ; 105
	const PILOSWINE    ; 106
	const MAMOSWINE    ; 107

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 108
	const WEAVILE      ; 109
	const SNEASEL_H    ; 10a
	const SNEASLER     ; 10b
	const CRABOMINABLE ; 10c
	const DONDOZO      ; 10d
	const CYCLIZAR     ; 10e
	const SKARMORY     ; 10f
	const TORTERRA     ; 110
	const LITWICK      ; 111
	const LAMPENT      ; 112
	const CHANDELURE   ; 113
	const MIMIKYU      ; 114
	const DIGLETT_A    ; 115
	const DUGTRIO_A    ; 116
	const GEODUDE_A    ; 117
	const GRAVELER_A   ; 118
	const GOLEM_A      ; 119
	const VOLTORB_H    ; 11a
	const ELECTRODE_H  ; 11b
	const GROWLITHE_H  ; 11c
	const ARCANINE_H   ; 11d
	const EXEGGCUTE    ; 11e
	const EXEGGUTOR    ; 11f
	const NIDORAN_F    ; 120
	const NIDORINA     ; 121
	const NIDOQUEEN    ; 122
	const NIDORAN_M    ; 123
	const NIDORINO     ; 124
	const NIDOKING     ; 125
	const RIOLU        ; 126
	const LUCARIO      ; 127
	const ARON         ; 128
	const LAIRON       ; 129
	const AGGRON       ; 12a
	const AEGISLASH    ; 12b
	const MISDREAVUS   ; 12c
	const MISMAGIUS    ; 12d
	const HAPPINY      ; 12e
	const CHANSEY      ; 12f
	const BLISSEY      ; 130
	const ROWLET       ; 131
	const DARTRIX      ; 132
	const DECIDUEYE    ; 133
	const LITTEN       ; 134
	const TORRACAT     ; 135
	const INCINEROAR   ; 136
	const POPPLIO      ; 137
	const BRIONNE      ; 138
	const PRIMARINA    ; 139
	const EXPLOUD      ; 13a
	const MUNCHLAX     ; 13b
	const SNORLAX      ; 13c
	const AXEW         ; 13d
	const FRAXURE      ; 13e
	const HAXORUS      ; 13f
	const DRATINI      ; 140
	const DRAGONAIR    ; 141
	const DRAGONITE    ; 142
	const LARVITAR     ; 143
	const PUPITAR      ; 144
	const TYRANITAR    ; 145
	const BAGON        ; 146
	const SHELGON      ; 147
	const SALAMENCE    ; 148
	const BELDUM       ; 149
	const METANG       ; 14a
	const METAGROSS    ; 14b
	const DEINO        ; 14c
	const ZWEILOUS     ; 14d
	const HYDREIGON    ; 14e
	const GOODRA       ; 14f
	const DREEPY       ; 150
	const DRAKLOAK     ; 151
	const DRAGAPULT    ; 152
	const BAXCALIBUR   ; 153
	const PORYGON      ; 154
	const PORYGON2     ; 155
	const PORYGONZ     ; 156
	const OMANYTE      ; 157
	const OMASTAR      ; 158
	const LILEEP       ; 159
	const CRADILY      ; 15a
	const AERODACTYL   ; 15b
	const DURALUDON    ; 15c
	const ROTOM        ; 15d
	const ABSOL        ; 15e
	const GHOLDENGO    ; 15f
	const VOLCANION    ; 160
	const DARKRAI      ; 161
	const MELMETAL     ; 162
	const ARTICUNO     ; 163
	const ZAPDOS       ; 164
	const MOLTRES      ; 165
	const LUGIA        ; 166
	const RAIKOU       ; 167
	const ENTEI        ; 168
	const SUICUNE      ; 169
	const HO_OH        ; 16a
	const LATIAS       ; 16b
	const LATIOS       ; 16c
	const KYOGRE       ; 16d
	const GROUDON      ; 16e
	const RAYQUAZA     ; 16f
	const REGIROCK     ; 170
	const REGICE       ; 171
	const REGISTEEL    ; 172
	const REGIELEKI    ; 173
	const REGIDRAGO    ; 174
	const REGIGIGAS    ; 175
	const UNOWN        ; 176
	const NOWN         ; 177
	const JIRACHI      ; 178
	const CELEBI       ; 179
	const DITTO        ; 17a
	const MEW          ; 17b
	const MEWTWO       ; 17c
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
