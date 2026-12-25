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

	; first 136 pokemon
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
	const CROAGUNK     ; 6d
	const TOXICROAK    ; 6e
	const WOOPER       ; 6f
	const QUAGSIRE     ; 70
	const HOUNDOUR     ; 71
	const HOUNDOOM     ; 72
	const MAGIKARP     ; 73
	const GYARADOS     ; 74
	const FEEBAS       ; 75
	const MILOTIC      ; 76
	const GLIGAR       ; 77
	const GLISCOR      ; 78
	const MACHOP       ; 79
	const MACHOKE      ; 7a
	const MACHAMP      ; 7b
	const GIBLE        ; 7c
	const GABITE       ; 7d
	const GARCHOMP     ; 7e
	const ONIX         ; 7f
	const STEELIX      ; 80
	const SPEAROW      ; 81
	const FEAROW       ; 82
	const DODUO        ; 83
	const DODRIO       ; 84
	const PONYTA       ; 85
	const RAPIDASH     ; 86
	const PONYTA_G     ; 87
	const RAPIDASH_G   ; 88

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 89
	const SLOWBRO      ; 8a
	const SLOWKING     ; 8b
	const SLOWPOKE_G   ; 8c
	const SLOWBRO_G    ; 8d
	const SLOWKING_G   ; 8e
	const SHROOMISH    ; 8f
	const BRELOOM      ; 90
	const TANGELA      ; 91
	const TANGROWTH    ; 92
	const FOONGUS      ; 93
	const AMOONGUSS    ; 94
	const VENIPEDE     ; 95
	const WHIRLIPEDE   ; 96
	const SCOLIPEDE    ; 97
	const LARVESTA     ; 98
	const VOLCARONA    ; 99
	const SCYTHER      ; 9a
	const SCIZOR       ; 9b
	const KLEAVOR      ; 9c
	const KARRABLAST   ; 9d
	const ESCAVALIER   ; 9e
	const SHELMET      ; 9f
	const ACCELGOR     ; a0
	const MANKEY       ; a1
	const PRIMEAPE     ; a2
	const ANNIHILAPE   ; a3
	const FERROSEED    ; a4
	const FERROTHORN   ; a5
	const HERACROSS    ; a6
	const BUDEW        ; a7
	const ROSELIA      ; a8
	const ROSERADE     ; a9
	const ABRA         ; aa
	const KADABRA      ; ab
	const ALAKAZAM     ; ac
	const MEOWTH       ; ad
	const PERSIAN      ; ae
	const SNUBBULL     ; af
	const GRANBULL     ; b0
	const DROWZEE      ; b1
	const HYPNO        ; b2
	const MR__MIME     ; b3
	const VULPIX       ; b4
	const NINETALES    ; b5
	const VULPIX_A     ; b6
	const NINETALES_A  ; b7
	const BULBASAUR    ; b8
	const IVYSAUR      ; b9
	const VENUSAUR     ; ba
	const SUDOWOODO    ; bb
	const KOFFING      ; bc
	const WEEZING      ; bd
	const GRIMER       ; be
	const MUK          ; bf
	const MAGBY        ; c0
	const MAGMAR       ; c1
	const MAGMORTAR    ; c2
	const SABLEYE      ; c3
	const CHARMANDER   ; c4
	const CHARMELEON   ; c5
	const CHARIZARD    ; c6
	const MILTANK      ; c7
	const TAUROS       ; c8
	const TORCHIC      ; c9
	const COMBUSKEN    ; ca
	const BLAZIKEN     ; cb
	const LAPRAS       ; cc
	const SHELLDER     ; cd
	const CLOYSTER     ; ce
	const STARYU       ; cf
	const STARMIE      ; d0
	const VIKAVOLT     ; d1
	const ELEKID       ; d2
	const ELECTABUZZ   ; d3
	const ELECTIVIRE   ; d4
	const DUSKULL      ; d5
	const DUSCLOPS     ; d6
	const DUSKNOIR     ; d7
	const MAGNEMITE    ; d8
	const MAGNETON     ; d9
	const MAGNEZONE    ; da
	const EELEKTROSS   ; db
	const SHUCKLE      ; dc
	const CORSOLA      ; dd
	const CHINCHOU     ; de
	const LANTURN      ; df
	const TENTACOOL    ; e0
	const TENTACRUEL   ; e1
	const MAREANIE     ; e2
	const TOXAPEX      ; e3
	const HORSEA       ; e4
	const SEADRA       ; e5
	const KINGDRA      ; e6
	const DHELMISE     ; e7
	const DRAGALGE     ; e8
	const CLEFFA       ; e9
	const CLEFAIRY     ; ea
	const CLEFABLE     ; eb
	const SOLROCK      ; ec
	const LUNATONE     ; ed
	const ROGGENROLA   ; ee
	const BOLDORE      ; ef
	const GIGALITH     ; f0
	const SQUIRTLE     ; f1
	const WARTORTLE    ; f2
	const BLASTOISE    ; f3
	const MURKROW      ; f4
	const HONCHKROW    ; f5
	const NATU         ; f6
	const XATU         ; f7
	const MUDKIP       ; f8
	const MARSHTOMP    ; f9
	const SWAMPERT     ; fa
	const HOPPIP       ; fb
	const SKIPLOOM     ; fc
	const JUMPLUFF     ; fd
	const SNOVER       ; fe
	const ABOMASNOW    ; ff
	const TREECKO      ; 100
	const GROVYLE      ; 101
	const SCEPTILE     ; 102
	const DELIBIRD     ; 103
	const SMOOCHUM     ; 104
	const JYNX         ; 105
	const SNORUNT      ; 106
	const GLALIE       ; 107
	const FROSLASS     ; 108
	const SWINUB       ; 109
	const PILOSWINE    ; 10a
	const MAMOSWINE    ; 10b

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10c
	const WEAVILE      ; 10d
	const SNEASEL_H    ; 10e
	const SNEASLER     ; 10f
	const CRABOMINABLE ; 110
	const DONDOZO      ; 111
	const CYCLIZAR     ; 112
	const SKARMORY     ; 113
	const TORTERRA     ; 114
	const LITWICK      ; 115
	const LAMPENT      ; 116
	const CHANDELURE   ; 117
	const MIMIKYU      ; 118
	const DIGLETT_A    ; 119
	const DUGTRIO_A    ; 11a
	const GEODUDE_A    ; 11b
	const GRAVELER_A   ; 11c
	const GOLEM_A      ; 11d
	const VOLTORB_H    ; 11e
	const ELECTRODE_H  ; 11f
	const GROWLITHE_H  ; 120
	const ARCANINE_H   ; 121
	const EXEGGCUTE    ; 122
	const EXEGGUTOR    ; 123
	const NIDORAN_F    ; 124
	const NIDORINA     ; 125
	const NIDOQUEEN    ; 126
	const NIDORAN_M    ; 127
	const NIDORINO     ; 128
	const NIDOKING     ; 129
	const RIOLU        ; 12a
	const LUCARIO      ; 12b
	const ARON         ; 12c
	const LAIRON       ; 12d
	const AGGRON       ; 12e
	const AEGISLASH    ; 12f
	const MISDREAVUS   ; 130
	const MISMAGIUS    ; 131
	const HAPPINY      ; 132
	const CHANSEY      ; 133
	const BLISSEY      ; 134
	const ROWLET       ; 135
	const DARTRIX      ; 136
	const DECIDUEYE    ; 137
	const LITTEN       ; 138
	const TORRACAT     ; 139
	const INCINEROAR   ; 13a
	const POPPLIO      ; 13b
	const BRIONNE      ; 13c
	const PRIMARINA    ; 13d
	const EXPLOUD      ; 13e
	const MUNCHLAX     ; 13f
	const SNORLAX      ; 140
	const AXEW         ; 141
	const FRAXURE      ; 142
	const HAXORUS      ; 143
	const DRATINI      ; 144
	const DRAGONAIR    ; 145
	const DRAGONITE    ; 146
	const LARVITAR     ; 147
	const PUPITAR      ; 148
	const TYRANITAR    ; 149
	const BAGON        ; 14a
	const SHELGON      ; 14b
	const SALAMENCE    ; 14c
	const BELDUM       ; 14d
	const METANG       ; 14e
	const METAGROSS    ; 14f
	const DEINO        ; 150
	const ZWEILOUS     ; 151
	const HYDREIGON    ; 152
	const GOODRA       ; 153
	const DREEPY       ; 154
	const DRAKLOAK     ; 155
	const DRAGAPULT    ; 156
	const BAXCALIBUR   ; 157
	const PORYGON      ; 158
	const PORYGON2     ; 159
	const PORYGONZ     ; 15a
	const OMANYTE      ; 15b
	const OMASTAR      ; 15c
	const LILEEP       ; 15d
	const CRADILY      ; 15e
	const AERODACTYL   ; 15f
	const DURALUDON    ; 160
	const ROTOM        ; 161
	const ABSOL        ; 162
	const GHOLDENGO    ; 163
	const VOLCANION    ; 164
	const DARKRAI      ; 165
	const MELMETAL     ; 166
	const ARTICUNO     ; 167
	const ZAPDOS       ; 168
	const MOLTRES      ; 169
	const LUGIA        ; 16a
	const RAIKOU       ; 16b
	const ENTEI        ; 16c
	const SUICUNE      ; 16d
	const HO_OH        ; 16e
	const LATIAS       ; 16f
	const LATIOS       ; 170
	const KYOGRE       ; 171
	const GROUDON      ; 172
	const RAYQUAZA     ; 173
	const REGIROCK     ; 174
	const REGICE       ; 175
	const REGISTEEL    ; 176
	const REGIELEKI    ; 177
	const REGIDRAGO    ; 178
	const REGIGIGAS    ; 179
	const UNOWN        ; 17a
	const NOWN         ; 17b
	const JIRACHI      ; 17c
	const CELEBI       ; 17d
	const DITTO        ; 17e
	const MEW          ; 17f
	const MEWTWO       ; 180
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
