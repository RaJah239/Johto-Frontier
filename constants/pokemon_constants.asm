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

	; first 134 pokemon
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
	const WOOPER       ; 6d
	const QUAGSIRE     ; 6e
	const HOUNDOUR     ; 6f
	const HOUNDOOM     ; 70
	const MAGIKARP     ; 71
	const GYARADOS     ; 72
	const FEEBAS       ; 73
	const MILOTIC      ; 74
	const GLIGAR       ; 75
	const GLISCOR      ; 76
	const MACHOP       ; 77
	const MACHOKE      ; 78
	const MACHAMP      ; 79
	const GIBLE        ; 7a
	const GABITE       ; 7b
	const GARCHOMP     ; 7c
	const ONIX         ; 7d
	const STEELIX      ; 7e
	const SPEAROW      ; 7f
	const FEAROW       ; 80
	const DODUO        ; 81
	const DODRIO       ; 82
	const PONYTA       ; 83
	const RAPIDASH     ; 84
	const PONYTA_G     ; 85
	const RAPIDASH_G   ; 86

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 87
	const SLOWBRO      ; 88
	const SLOWKING     ; 89
	const SLOWPOKE_G   ; 8a
	const SLOWBRO_G    ; 8b
	const SLOWKING_G   ; 8c
	const SHROOMISH    ; 8d
	const BRELOOM      ; 8e
	const TANGELA      ; 8f
	const TANGROWTH    ; 90
	const FOONGUS      ; 91
	const AMOONGUSS    ; 92
	const VENIPEDE     ; 93
	const WHIRLIPEDE   ; 94
	const SCOLIPEDE    ; 95
	const LARVESTA     ; 96
	const VOLCARONA    ; 97
	const SCYTHER      ; 98
	const SCIZOR       ; 99
	const KLEAVOR      ; 9a
	const KARRABLAST   ; 9b
	const ESCAVALIER   ; 9c
	const SHELMET      ; 9d
	const ACCELGOR     ; 9e
	const MANKEY       ; 9f
	const PRIMEAPE     ; a0
	const ANNIHILAPE   ; a1
	const FERROSEED    ; a2
	const FERROTHORN   ; a3
	const HERACROSS    ; a4
	const BUDEW        ; a5
	const ROSELIA      ; a6
	const ROSERADE     ; a7
	const ABRA         ; a8
	const KADABRA      ; a9
	const ALAKAZAM     ; aa
	const MEOWTH       ; ab
	const PERSIAN      ; ac
	const SNUBBULL     ; ad
	const GRANBULL     ; ae
	const DROWZEE      ; af
	const HYPNO        ; b0
	const MR__MIME     ; b1
	const VULPIX       ; b2
	const NINETALES    ; b3
	const VULPIX_A     ; b4
	const NINETALES_A  ; b5
	const BULBASAUR    ; b6
	const IVYSAUR      ; b7
	const VENUSAUR     ; b8
	const SUDOWOODO    ; b9
	const KOFFING      ; ba
	const WEEZING      ; bb
	const GRIMER       ; bc
	const MUK          ; bd
	const MAGBY        ; be
	const MAGMAR       ; bf
	const MAGMORTAR    ; c0
	const SABLEYE      ; c1
	const CHARMANDER   ; c2
	const CHARMELEON   ; c3
	const CHARIZARD    ; c4
	const MILTANK      ; c5
	const TAUROS       ; c6
	const TORCHIC      ; c7
	const COMBUSKEN    ; c8
	const BLAZIKEN     ; c9
	const LAPRAS       ; ca
	const SHELLDER     ; cb
	const CLOYSTER     ; cc
	const STARYU       ; cd
	const STARMIE      ; ce
	const VIKAVOLT     ; cf
	const ELEKID       ; d0
	const ELECTABUZZ   ; d1
	const ELECTIVIRE   ; d2
	const DUSKULL      ; d3
	const DUSCLOPS     ; d4
	const DUSKNOIR     ; d5
	const MAGNEMITE    ; d6
	const MAGNETON     ; d7
	const MAGNEZONE    ; d8
	const EELEKTROSS   ; d9
	const SHUCKLE      ; da
	const CORSOLA      ; db
	const CHINCHOU     ; dc
	const LANTURN      ; dd
	const TENTACOOL    ; de
	const TENTACRUEL   ; df
	const MAREANIE     ; e0
	const TOXAPEX      ; e1
	const HORSEA       ; e2
	const SEADRA       ; e3
	const KINGDRA      ; e4
	const DHELMISE     ; e5
	const DRAGALGE     ; e6
	const CLEFFA       ; e7
	const CLEFAIRY     ; e8
	const CLEFABLE     ; e9
	const SOLROCK      ; ea
	const LUNATONE     ; eb
	const ROGGENROLA   ; ec
	const BOLDORE      ; ed
	const GIGALITH     ; ee
	const SQUIRTLE     ; ef
	const WARTORTLE    ; f0
	const BLASTOISE    ; f1
	const MURKROW      ; f2
	const HONCHKROW    ; f3
	const NATU         ; f4
	const XATU         ; f5
	const MUDKIP       ; f6
	const MARSHTOMP    ; f7
	const SWAMPERT     ; f8
	const HOPPIP       ; f9
	const SKIPLOOM     ; fa
	const JUMPLUFF     ; fb
	const SNOVER       ; fc
	const ABOMASNOW    ; fd
	const TREECKO      ; fe
	const GROVYLE      ; ff
	const SCEPTILE     ; 100
	const DELIBIRD     ; 101
	const SMOOCHUM     ; 102
	const JYNX         ; 103
	const SNORUNT      ; 104
	const GLALIE       ; 105
	const FROSLASS     ; 106
	const SWINUB       ; 107
	const PILOSWINE    ; 108
	const MAMOSWINE    ; 109

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10a
	const WEAVILE      ; 10b
	const SNEASEL_H    ; 10c
	const SNEASLER     ; 10d
	const CRABOMINABLE ; 10e
	const DONDOZO      ; 10f
	const CYCLIZAR     ; 110
	const SKARMORY     ; 111
	const TORTERRA     ; 112
	const LITWICK      ; 113
	const LAMPENT      ; 114
	const CHANDELURE   ; 115
	const MIMIKYU      ; 116
	const DIGLETT_A    ; 117
	const DUGTRIO_A    ; 118
	const GEODUDE_A    ; 119
	const GRAVELER_A   ; 11a
	const GOLEM_A      ; 11b
	const VOLTORB_H    ; 11c
	const ELECTRODE_H  ; 11d
	const GROWLITHE_H  ; 11e
	const ARCANINE_H   ; 11f
	const EXEGGCUTE    ; 120
	const EXEGGUTOR    ; 121
	const NIDORAN_F    ; 122
	const NIDORINA     ; 123
	const NIDOQUEEN    ; 124
	const NIDORAN_M    ; 125
	const NIDORINO     ; 126
	const NIDOKING     ; 127
	const RIOLU        ; 128
	const LUCARIO      ; 129
	const ARON         ; 12a
	const LAIRON       ; 12b
	const AGGRON       ; 12c
	const AEGISLASH    ; 12d
	const MISDREAVUS   ; 12e
	const MISMAGIUS    ; 12f
	const HAPPINY      ; 130
	const CHANSEY      ; 131
	const BLISSEY      ; 132
	const ROWLET       ; 133
	const DARTRIX      ; 134
	const DECIDUEYE    ; 135
	const LITTEN       ; 136
	const TORRACAT     ; 137
	const INCINEROAR   ; 138
	const POPPLIO      ; 139
	const BRIONNE      ; 13a
	const PRIMARINA    ; 13b
	const EXPLOUD      ; 13c
	const MUNCHLAX     ; 13d
	const SNORLAX      ; 13e
	const AXEW         ; 13f
	const FRAXURE      ; 140
	const HAXORUS      ; 141
	const DRATINI      ; 142
	const DRAGONAIR    ; 143
	const DRAGONITE    ; 144
	const LARVITAR     ; 145
	const PUPITAR      ; 146
	const TYRANITAR    ; 147
	const BAGON        ; 148
	const SHELGON      ; 149
	const SALAMENCE    ; 14a
	const BELDUM       ; 14b
	const METANG       ; 14c
	const METAGROSS    ; 14d
	const DEINO        ; 14e
	const ZWEILOUS     ; 14f
	const HYDREIGON    ; 150
	const GOODRA       ; 151
	const DREEPY       ; 152
	const DRAKLOAK     ; 153
	const DRAGAPULT    ; 154
	const BAXCALIBUR   ; 155
	const PORYGON      ; 156
	const PORYGON2     ; 157
	const PORYGONZ     ; 158
	const OMANYTE      ; 159
	const OMASTAR      ; 15a
	const LILEEP       ; 15b
	const CRADILY      ; 15c
	const AERODACTYL   ; 15d
	const DURALUDON    ; 15e
	const ROTOM        ; 15f
	const ABSOL        ; 160
	const GHOLDENGO    ; 161
	const VOLCANION    ; 162
	const DARKRAI      ; 163
	const MELMETAL     ; 164
	const ARTICUNO     ; 165
	const ZAPDOS       ; 166
	const MOLTRES      ; 167
	const LUGIA        ; 168
	const RAIKOU       ; 169
	const ENTEI        ; 16a
	const SUICUNE      ; 16b
	const HO_OH        ; 16c
	const LATIAS       ; 16d
	const LATIOS       ; 16e
	const KYOGRE       ; 16f
	const GROUDON      ; 170
	const RAYQUAZA     ; 171
	const REGIROCK     ; 172
	const REGICE       ; 173
	const REGISTEEL    ; 174
	const REGIELEKI    ; 175
	const REGIDRAGO    ; 176
	const REGIGIGAS    ; 177
	const UNOWN        ; 178
	const NOWN         ; 179
	const JIRACHI      ; 17a
	const CELEBI       ; 17b
	const DITTO        ; 17c
	const MEW          ; 17d
	const MEWTWO       ; 17e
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
