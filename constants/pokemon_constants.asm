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

	; first 131 pokemon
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
	const KROKOROK     ; 50
	const KROOKODILE   ; 51
	const ORTHWORM     ; 52
	const TEDDIURSA    ; 53
	const URSARING     ; 54
	const URSALUNA     ; 55
	const URSALUNA_B   ; 56
	const MAWILE       ; 57
	const SOLOSIS      ; 58
	const RHYHORN      ; 59
	const RHYDON       ; 5a
	const RHYPERIOR    ; 5b
	const DUOSION      ; 5c
	const REUNICLUS    ; 5d
	const GASTLY       ; 5e
	const HAUNTER      ; 5f
	const GENGAR       ; 60
	const SMEARGLE     ; 61
	const COTTONEE     ; 62
	const WHIMSICOTT   ; 63
	const SWABLU       ; 64
	const ALTARIA      ; 65
	const YANMA        ; 66
	const YANMEGA      ; 67
	const SKORUPI      ; 68
	const DRAPION      ; 69
	const WOOPER       ; 6a
	const QUAGSIRE     ; 6b
	const HOUNDOUR     ; 6c
	const HOUNDOOM     ; 6d
	const MAGIKARP     ; 6e
	const GYARADOS     ; 6f
	const FEEBAS       ; 70
	const MILOTIC      ; 71
	const GLIGAR       ; 72
	const GLISCOR      ; 73
	const MACHOP       ; 74
	const MACHOKE      ; 75
	const MACHAMP      ; 76
	const GIBLE        ; 77
	const GABITE       ; 78
	const GARCHOMP     ; 79
	const ONIX         ; 7a
	const STEELIX      ; 7b
	const SPEAROW      ; 7c
	const FEAROW       ; 7d
	const DODUO        ; 7e
	const DODRIO       ; 7f
	const PONYTA       ; 80
	const RAPIDASH     ; 81
	const PONYTA_G     ; 82
	const RAPIDASH_G   ; 83

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 84
	const SLOWBRO      ; 85
	const SLOWKING     ; 86
	const SLOWPOKE_G   ; 87
	const SLOWBRO_G    ; 88
	const SLOWKING_G   ; 89
	const SHROOMISH    ; 8a
	const BRELOOM      ; 8b
	const TANGELA      ; 8c
	const TANGROWTH    ; 8d
	const FOONGUS      ; 8e
	const AMOONGUSS    ; 8f
	const VENIPEDE     ; 90
	const WHIRLIPEDE   ; 91
	const SCOLIPEDE    ; 92
	const LARVESTA     ; 93
	const VOLCARONA    ; 94
	const SCYTHER      ; 95
	const SCIZOR       ; 96
	const KLEAVOR      ; 97
	const KARRABLAST   ; 98
	const ESCAVALIER   ; 99
	const SHELMET      ; 9a
	const ACCELGOR     ; 9b
	const MANKEY       ; 9c
	const PRIMEAPE     ; 9d
	const ANNIHILAPE   ; 9e
	const FERROSEED    ; 9f
	const FERROTHORN   ; a0
	const HERACROSS    ; a1
	const BUDEW        ; a2
	const ROSELIA      ; a3
	const ROSERADE     ; a4
	const ABRA         ; a5
	const KADABRA      ; a6
	const ALAKAZAM     ; a7
	const MEOWTH       ; a8
	const PERSIAN      ; a9
	const SNUBBULL     ; aa
	const GRANBULL     ; ab
	const DROWZEE      ; ac
	const HYPNO        ; ad
	const MR__MIME     ; ae
	const VULPIX       ; af
	const NINETALES    ; b0
	const VULPIX_A     ; b1
	const NINETALES_A  ; b2
	const BULBASAUR    ; b3
	const IVYSAUR      ; b4
	const VENUSAUR     ; b5
	const SUDOWOODO    ; b6
	const KOFFING      ; b7
	const WEEZING      ; b8
	const GRIMER       ; b9
	const MUK          ; ba
	const MAGBY        ; bb
	const MAGMAR       ; bc
	const MAGMORTAR    ; bd
	const SABLEYE      ; be
	const CHARMANDER   ; bf
	const CHARMELEON   ; c0
	const CHARIZARD    ; c1
	const MILTANK      ; c2
	const TAUROS       ; c3
	const TORCHIC      ; c4
	const COMBUSKEN    ; c5
	const BLAZIKEN     ; c6
	const LAPRAS       ; c7
	const SHELLDER     ; c8
	const CLOYSTER     ; c9
	const STARYU       ; ca
	const STARMIE      ; cb
	const VIKAVOLT     ; cc
	const ELEKID       ; cd
	const ELECTABUZZ   ; ce
	const ELECTIVIRE   ; cf
	const DUSKULL      ; d0
	const DUSCLOPS     ; d1
	const DUSKNOIR     ; d2
	const MAGNEMITE    ; d3
	const MAGNETON     ; d4
	const MAGNEZONE    ; d5
	const EELEKTROSS   ; d6
	const SHUCKLE      ; d7
	const CORSOLA      ; d8
	const CHINCHOU     ; d9
	const LANTURN      ; da
	const TENTACOOL    ; db
	const TENTACRUEL   ; dc
	const MAREANIE     ; dd
	const TOXAPEX      ; de
	const HORSEA       ; df
	const SEADRA       ; e0
	const KINGDRA      ; e1
	const DHELMISE     ; e2
	const DRAGALGE     ; e3
	const CLEFFA       ; e4
	const CLEFAIRY     ; e5
	const CLEFABLE     ; e6
	const SOLROCK      ; e7
	const LUNATONE     ; e8
	const ROGGENROLA   ; e9
	const BOLDORE      ; ea
	const GIGALITH     ; eb
	const SQUIRTLE     ; ec
	const WARTORTLE    ; ed
	const BLASTOISE    ; ee
	const MURKROW      ; ef
	const HONCHKROW    ; f0
	const NATU         ; f1
	const XATU         ; f2
	const MUDKIP       ; f3
	const MARSHTOMP    ; f4
	const SWAMPERT     ; f5
	const HOPPIP       ; f6
	const SKIPLOOM     ; f7
	const JUMPLUFF     ; f8
	const SNOVER       ; f9
	const ABOMASNOW    ; fa
	const TREECKO      ; fb
	const GROVYLE      ; fc
	const SCEPTILE     ; fd
	const DELIBIRD     ; fe
	const SMOOCHUM     ; ff
	const JYNX         ; 100
	const SNORUNT      ; 101
	const GLALIE       ; 102
	const FROSLASS     ; 103
	const SWINUB       ; 104
	const PILOSWINE    ; 105
	const MAMOSWINE    ; 106

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 107
	const WEAVILE      ; 108
	const SNEASEL_H    ; 109
	const SNEASLER     ; 10a
	const CRABOMINABLE ; 10b
	const DONDOZO      ; 10c
	const CYCLIZAR     ; 10d
	const SKARMORY     ; 10e
	const TORTERRA     ; 10f
	const LITWICK      ; 110
	const LAMPENT      ; 111
	const CHANDELURE   ; 112
	const MIMIKYU      ; 113
	const DIGLETT_A    ; 114
	const DUGTRIO_A    ; 115
	const GEODUDE_A    ; 116
	const GRAVELER_A   ; 117
	const GOLEM_A      ; 118
	const VOLTORB_H    ; 119
	const ELECTRODE_H  ; 11a
	const GROWLITHE_H  ; 11b
	const ARCANINE_H   ; 11c
	const EXEGGCUTE    ; 11d
	const EXEGGUTOR    ; 11e
	const NIDORAN_F    ; 11f
	const NIDORINA     ; 120
	const NIDOQUEEN    ; 121
	const NIDORAN_M    ; 122
	const NIDORINO     ; 123
	const NIDOKING     ; 124
	const RIOLU        ; 125
	const LUCARIO      ; 126
	const ARON         ; 127
	const LAIRON       ; 128
	const AGGRON       ; 129
	const AEGISLASH    ; 12a
	const MISDREAVUS   ; 12b
	const MISMAGIUS    ; 12c
	const HAPPINY      ; 12d
	const CHANSEY      ; 12e
	const BLISSEY      ; 12f
	const ROWLET       ; 130
	const DARTRIX      ; 131
	const DECIDUEYE    ; 132
	const LITTEN       ; 133
	const TORRACAT     ; 134
	const INCINEROAR   ; 135
	const POPPLIO      ; 136
	const BRIONNE      ; 137
	const PRIMARINA    ; 138
	const EXPLOUD      ; 139
	const MUNCHLAX     ; 13a
	const SNORLAX      ; 13b
	const AXEW         ; 13c
	const FRAXURE      ; 13d
	const HAXORUS      ; 13e
	const DRATINI      ; 13f
	const DRAGONAIR    ; 140
	const DRAGONITE    ; 141
	const LARVITAR     ; 142
	const PUPITAR      ; 143
	const TYRANITAR    ; 144
	const BAGON        ; 145
	const SHELGON      ; 146
	const SALAMENCE    ; 147
	const BELDUM       ; 148
	const METANG       ; 149
	const METAGROSS    ; 14a
	const DEINO        ; 14b
	const ZWEILOUS     ; 14c
	const HYDREIGON    ; 14d
	const GOODRA       ; 14e
	const DREEPY       ; 14f
	const DRAKLOAK     ; 150
	const DRAGAPULT    ; 151
	const BAXCALIBUR   ; 152
	const PORYGON      ; 153
	const PORYGON2     ; 154
	const PORYGONZ     ; 155
	const OMANYTE      ; 156
	const OMASTAR      ; 157
	const LILEEP       ; 158
	const CRADILY      ; 159
	const AERODACTYL   ; 15a
	const DURALUDON    ; 15b
	const ROTOM        ; 15c
	const ABSOL        ; 15d
	const GHOLDENGO    ; 15e
	const VOLCANION    ; 15f
	const DARKRAI      ; 160
	const MELMETAL     ; 161
	const ARTICUNO     ; 162
	const ZAPDOS       ; 163
	const MOLTRES      ; 164
	const LUGIA        ; 165
	const RAIKOU       ; 166
	const ENTEI        ; 167
	const SUICUNE      ; 168
	const HO_OH        ; 169
	const LATIAS       ; 16a
	const LATIOS       ; 16b
	const KYOGRE       ; 16c
	const GROUDON      ; 16d
	const RAYQUAZA     ; 16e
	const REGIROCK     ; 16f
	const REGICE       ; 170
	const REGISTEEL    ; 171
	const REGIELEKI    ; 172
	const REGIDRAGO    ; 173
	const REGIGIGAS    ; 174
	const UNOWN        ; 175
	const NOWN         ; 176
	const JIRACHI      ; 177
	const CELEBI       ; 178
	const DITTO        ; 179
	const MEW          ; 17a
	const MEWTWO       ; 17b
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
