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

	; first 135 pokemon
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
	const SURSKIT      ; 69
	const MASQUERAIN   ; 6a
	const SKORUPI      ; 6b
	const DRAPION      ; 6c
	const TOXICROAK    ; 6d
	const WOOPER       ; 6e
	const QUAGSIRE     ; 6f
	const HOUNDOUR     ; 70
	const HOUNDOOM     ; 71
	const MAGIKARP     ; 72
	const GYARADOS     ; 73
	const FEEBAS       ; 74
	const MILOTIC      ; 75
	const GLIGAR       ; 76
	const GLISCOR      ; 77
	const MACHOP       ; 78
	const MACHOKE      ; 79
	const MACHAMP      ; 7a
	const GIBLE        ; 7b
	const GABITE       ; 7c
	const GARCHOMP     ; 7d
	const ONIX         ; 7e
	const STEELIX      ; 7f
	const SPEAROW      ; 80
	const FEAROW       ; 81
	const DODUO        ; 82
	const DODRIO       ; 83
	const PONYTA       ; 84
	const RAPIDASH     ; 85
	const PONYTA_G     ; 86
	const RAPIDASH_G   ; 87

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 88
	const SLOWBRO      ; 89
	const SLOWKING     ; 8a
	const SLOWPOKE_G   ; 8b
	const SLOWBRO_G    ; 8c
	const SLOWKING_G   ; 8d
	const SHROOMISH    ; 8e
	const BRELOOM      ; 8f
	const TANGELA      ; 90
	const TANGROWTH    ; 91
	const FOONGUS      ; 92
	const AMOONGUSS    ; 93
	const VENIPEDE     ; 94
	const WHIRLIPEDE   ; 95
	const SCOLIPEDE    ; 96
	const LARVESTA     ; 97
	const VOLCARONA    ; 98
	const SCYTHER      ; 99
	const SCIZOR       ; 9a
	const KLEAVOR      ; 9b
	const KARRABLAST   ; 9c
	const ESCAVALIER   ; 9d
	const SHELMET      ; 9e
	const ACCELGOR     ; 9f
	const MANKEY       ; a0
	const PRIMEAPE     ; a1
	const ANNIHILAPE   ; a2
	const FERROSEED    ; a3
	const FERROTHORN   ; a4
	const HERACROSS    ; a5
	const BUDEW        ; a6
	const ROSELIA      ; a7
	const ROSERADE     ; a8
	const ABRA         ; a9
	const KADABRA      ; aa
	const ALAKAZAM     ; ab
	const MEOWTH       ; ac
	const PERSIAN      ; ad
	const SNUBBULL     ; ae
	const GRANBULL     ; af
	const DROWZEE      ; b0
	const HYPNO        ; b1
	const MR__MIME     ; b2
	const VULPIX       ; b3
	const NINETALES    ; b4
	const VULPIX_A     ; b5
	const NINETALES_A  ; b6
	const BULBASAUR    ; b7
	const IVYSAUR      ; b8
	const VENUSAUR     ; b9
	const SUDOWOODO    ; ba
	const KOFFING      ; bb
	const WEEZING      ; bc
	const GRIMER       ; bd
	const MUK          ; be
	const MAGBY        ; bf
	const MAGMAR       ; c0
	const MAGMORTAR    ; c1
	const SABLEYE      ; c2
	const CHARMANDER   ; c3
	const CHARMELEON   ; c4
	const CHARIZARD    ; c5
	const MILTANK      ; c6
	const TAUROS       ; c7
	const TORCHIC      ; c8
	const COMBUSKEN    ; c9
	const BLAZIKEN     ; ca
	const LAPRAS       ; cb
	const SHELLDER     ; cc
	const CLOYSTER     ; cd
	const STARYU       ; ce
	const STARMIE      ; cf
	const VIKAVOLT     ; d0
	const ELEKID       ; d1
	const ELECTABUZZ   ; d2
	const ELECTIVIRE   ; d3
	const DUSKULL      ; d4
	const DUSCLOPS     ; d5
	const DUSKNOIR     ; d6
	const MAGNEMITE    ; d7
	const MAGNETON     ; d8
	const MAGNEZONE    ; d9
	const EELEKTROSS   ; da
	const SHUCKLE      ; db
	const CORSOLA      ; dc
	const CHINCHOU     ; dd
	const LANTURN      ; de
	const TENTACOOL    ; df
	const TENTACRUEL   ; e0
	const MAREANIE     ; e1
	const TOXAPEX      ; e2
	const HORSEA       ; e3
	const SEADRA       ; e4
	const KINGDRA      ; e5
	const DHELMISE     ; e6
	const DRAGALGE     ; e7
	const CLEFFA       ; e8
	const CLEFAIRY     ; e9
	const CLEFABLE     ; ea
	const SOLROCK      ; eb
	const LUNATONE     ; ec
	const ROGGENROLA   ; ed
	const BOLDORE      ; ee
	const GIGALITH     ; ef
	const SQUIRTLE     ; f0
	const WARTORTLE    ; f1
	const BLASTOISE    ; f2
	const MURKROW      ; f3
	const HONCHKROW    ; f4
	const NATU         ; f5
	const XATU         ; f6
	const MUDKIP       ; f7
	const MARSHTOMP    ; f8
	const SWAMPERT     ; f9
	const HOPPIP       ; fa
	const SKIPLOOM     ; fb
	const JUMPLUFF     ; fc
	const SNOVER       ; fd
	const ABOMASNOW    ; fe
	const TREECKO      ; ff
	const GROVYLE      ; 100
	const SCEPTILE     ; 101
	const DELIBIRD     ; 102
	const SMOOCHUM     ; 103
	const JYNX         ; 104
	const SNORUNT      ; 105
	const GLALIE       ; 106
	const FROSLASS     ; 107
	const SWINUB       ; 108
	const PILOSWINE    ; 109
	const MAMOSWINE    ; 10a

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10b
	const WEAVILE      ; 10c
	const SNEASEL_H    ; 10d
	const SNEASLER     ; 10e
	const CRABOMINABLE ; 10f
	const DONDOZO      ; 110
	const CYCLIZAR     ; 111
	const SKARMORY     ; 112
	const TORTERRA     ; 113
	const LITWICK      ; 114
	const LAMPENT      ; 115
	const CHANDELURE   ; 116
	const MIMIKYU      ; 117
	const DIGLETT_A    ; 118
	const DUGTRIO_A    ; 119
	const GEODUDE_A    ; 11a
	const GRAVELER_A   ; 11b
	const GOLEM_A      ; 11c
	const VOLTORB_H    ; 11d
	const ELECTRODE_H  ; 11e
	const GROWLITHE_H  ; 11f
	const ARCANINE_H   ; 120
	const EXEGGCUTE    ; 121
	const EXEGGUTOR    ; 122
	const NIDORAN_F    ; 123
	const NIDORINA     ; 124
	const NIDOQUEEN    ; 125
	const NIDORAN_M    ; 126
	const NIDORINO     ; 127
	const NIDOKING     ; 128
	const RIOLU        ; 129
	const LUCARIO      ; 12a
	const ARON         ; 12b
	const LAIRON       ; 12c
	const AGGRON       ; 12d
	const AEGISLASH    ; 12e
	const MISDREAVUS   ; 12f
	const MISMAGIUS    ; 130
	const HAPPINY      ; 131
	const CHANSEY      ; 132
	const BLISSEY      ; 133
	const ROWLET       ; 134
	const DARTRIX      ; 135
	const DECIDUEYE    ; 136
	const LITTEN       ; 137
	const TORRACAT     ; 138
	const INCINEROAR   ; 139
	const POPPLIO      ; 13a
	const BRIONNE      ; 13b
	const PRIMARINA    ; 13c
	const EXPLOUD      ; 13d
	const MUNCHLAX     ; 13e
	const SNORLAX      ; 13f
	const AXEW         ; 140
	const FRAXURE      ; 141
	const HAXORUS      ; 142
	const DRATINI      ; 143
	const DRAGONAIR    ; 144
	const DRAGONITE    ; 145
	const LARVITAR     ; 146
	const PUPITAR      ; 147
	const TYRANITAR    ; 148
	const BAGON        ; 149
	const SHELGON      ; 14a
	const SALAMENCE    ; 14b
	const BELDUM       ; 14c
	const METANG       ; 14d
	const METAGROSS    ; 14e
	const DEINO        ; 14f
	const ZWEILOUS     ; 150
	const HYDREIGON    ; 151
	const GOODRA       ; 152
	const DREEPY       ; 153
	const DRAKLOAK     ; 154
	const DRAGAPULT    ; 155
	const BAXCALIBUR   ; 156
	const PORYGON      ; 157
	const PORYGON2     ; 158
	const PORYGONZ     ; 159
	const OMANYTE      ; 15a
	const OMASTAR      ; 15b
	const LILEEP       ; 15c
	const CRADILY      ; 15d
	const AERODACTYL   ; 15e
	const DURALUDON    ; 15f
	const ROTOM        ; 160
	const ABSOL        ; 161
	const GHOLDENGO    ; 162
	const VOLCANION    ; 163
	const DARKRAI      ; 164
	const MELMETAL     ; 165
	const ARTICUNO     ; 166
	const ZAPDOS       ; 167
	const MOLTRES      ; 168
	const LUGIA        ; 169
	const RAIKOU       ; 16a
	const ENTEI        ; 16b
	const SUICUNE      ; 16c
	const HO_OH        ; 16d
	const LATIAS       ; 16e
	const LATIOS       ; 16f
	const KYOGRE       ; 170
	const GROUDON      ; 171
	const RAYQUAZA     ; 172
	const REGIROCK     ; 173
	const REGICE       ; 174
	const REGISTEEL    ; 175
	const REGIELEKI    ; 176
	const REGIDRAGO    ; 177
	const REGIGIGAS    ; 178
	const UNOWN        ; 179
	const NOWN         ; 17a
	const JIRACHI      ; 17b
	const CELEBI       ; 17c
	const DITTO        ; 17d
	const MEW          ; 17e
	const MEWTWO       ; 17f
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
