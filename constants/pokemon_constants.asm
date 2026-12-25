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

	; first 142 pokemon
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
	const WAILMER      ; 77
	const WAILORD      ; 78
	const GLIGAR       ; 79
	const GLISCOR      ; 7a
	const MACHOP       ; 7b
	const MACHOKE      ; 7c
	const MACHAMP      ; 7d
	const HARIYAMA     ; 7e
	const GIBLE        ; 7f
	const GABITE       ; 80
	const GARCHOMP     ; 81
	const TRAPINCH     ; 82
	const VIBRAVA      ; 83
	const FLYGON       ; 84
	const ONIX         ; 85
	const STEELIX      ; 86
	const SPEAROW      ; 87
	const FEAROW       ; 88
	const DODUO        ; 89
	const DODRIO       ; 8a
	const PONYTA       ; 8b
	const RAPIDASH     ; 8c
	const PONYTA_G     ; 8d
	const RAPIDASH_G   ; 8e

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8f
	const SLOWBRO      ; 90
	const SLOWKING     ; 91
	const SLOWPOKE_G   ; 92
	const SLOWBRO_G    ; 93
	const SLOWKING_G   ; 94
	const SHROOMISH    ; 95
	const BRELOOM      ; 96
	const TANGELA      ; 97
	const TANGROWTH    ; 98
	const FOONGUS      ; 99
	const AMOONGUSS    ; 9a
	const VENIPEDE     ; 9b
	const WHIRLIPEDE   ; 9c
	const SCOLIPEDE    ; 9d
	const LARVESTA     ; 9e
	const VOLCARONA    ; 9f
	const SCYTHER      ; a0
	const SCIZOR       ; a1
	const KLEAVOR      ; a2
	const KARRABLAST   ; a3
	const ESCAVALIER   ; a4
	const SHELMET      ; a5
	const ACCELGOR     ; a6
	const MANKEY       ; a7
	const PRIMEAPE     ; a8
	const ANNIHILAPE   ; a9
	const FERROSEED    ; aa
	const FERROTHORN   ; ab
	const HERACROSS    ; ac
	const BUDEW        ; ad
	const ROSELIA      ; ae
	const ROSERADE     ; af
	const ABRA         ; b0
	const KADABRA      ; b1
	const ALAKAZAM     ; b2
	const MEOWTH       ; b3
	const PERSIAN      ; b4
	const SNUBBULL     ; b5
	const GRANBULL     ; b6
	const DROWZEE      ; b7
	const HYPNO        ; b8
	const MR__MIME     ; b9
	const VULPIX       ; ba
	const NINETALES    ; bb
	const VULPIX_A     ; bc
	const NINETALES_A  ; bd
	const BULBASAUR    ; be
	const IVYSAUR      ; bf
	const VENUSAUR     ; c0
	const SUDOWOODO    ; c1
	const KOFFING      ; c2
	const WEEZING      ; c3
	const GRIMER       ; c4
	const MUK          ; c5
	const MAGBY        ; c6
	const MAGMAR       ; c7
	const MAGMORTAR    ; c8
	const SABLEYE      ; c9
	const CHARMANDER   ; ca
	const CHARMELEON   ; cb
	const CHARIZARD    ; cc
	const MILTANK      ; cd
	const TAUROS       ; ce
	const TORCHIC      ; cf
	const COMBUSKEN    ; d0
	const BLAZIKEN     ; d1
	const LAPRAS       ; d2
	const SHELLDER     ; d3
	const CLOYSTER     ; d4
	const STARYU       ; d5
	const STARMIE      ; d6
	const VIKAVOLT     ; d7
	const ELEKID       ; d8
	const ELECTABUZZ   ; d9
	const ELECTIVIRE   ; da
	const DUSKULL      ; db
	const DUSCLOPS     ; dc
	const DUSKNOIR     ; dd
	const MAGNEMITE    ; de
	const MAGNETON     ; df
	const MAGNEZONE    ; e0
	const EELEKTROSS   ; e1
	const SHUCKLE      ; e2
	const CORSOLA      ; e3
	const CHINCHOU     ; e4
	const LANTURN      ; e5
	const TENTACOOL    ; e6
	const TENTACRUEL   ; e7
	const MAREANIE     ; e8
	const TOXAPEX      ; e9
	const HORSEA       ; ea
	const SEADRA       ; eb
	const KINGDRA      ; ec
	const DHELMISE     ; ed
	const DRAGALGE     ; ee
	const CLEFFA       ; ef
	const CLEFAIRY     ; f0
	const CLEFABLE     ; f1
	const SOLROCK      ; f2
	const LUNATONE     ; f3
	const ROGGENROLA   ; f4
	const BOLDORE      ; f5
	const GIGALITH     ; f6
	const SQUIRTLE     ; f7
	const WARTORTLE    ; f8
	const BLASTOISE    ; f9
	const MURKROW      ; fa
	const HONCHKROW    ; fb
	const NATU         ; fc
	const XATU         ; fd
	const MUDKIP       ; fe
	const MARSHTOMP    ; ff
	const SWAMPERT     ; 100
	const HOPPIP       ; 101
	const SKIPLOOM     ; 102
	const JUMPLUFF     ; 103
	const SNOVER       ; 104
	const ABOMASNOW    ; 105
	const TREECKO      ; 106
	const GROVYLE      ; 107
	const SCEPTILE     ; 108
	const DELIBIRD     ; 109
	const SMOOCHUM     ; 10a
	const JYNX         ; 10b
	const SNORUNT      ; 10c
	const GLALIE       ; 10d
	const FROSLASS     ; 10e
	const SWINUB       ; 10f
	const PILOSWINE    ; 110
	const MAMOSWINE    ; 111

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 112
	const WEAVILE      ; 113
	const SNEASEL_H    ; 114
	const SNEASLER     ; 115
	const CRABOMINABLE ; 116
	const DONDOZO      ; 117
	const CYCLIZAR     ; 118
	const SKARMORY     ; 119
	const TORTERRA     ; 11a
	const LITWICK      ; 11b
	const LAMPENT      ; 11c
	const CHANDELURE   ; 11d
	const MIMIKYU      ; 11e
	const DIGLETT_A    ; 11f
	const DUGTRIO_A    ; 120
	const GEODUDE_A    ; 121
	const GRAVELER_A   ; 122
	const GOLEM_A      ; 123
	const VOLTORB_H    ; 124
	const ELECTRODE_H  ; 125
	const GROWLITHE_H  ; 126
	const ARCANINE_H   ; 127
	const EXEGGCUTE    ; 128
	const EXEGGUTOR    ; 129
	const NIDORAN_F    ; 12a
	const NIDORINA     ; 12b
	const NIDOQUEEN    ; 12c
	const NIDORAN_M    ; 12d
	const NIDORINO     ; 12e
	const NIDOKING     ; 12f
	const RIOLU        ; 130
	const LUCARIO      ; 131
	const ARON         ; 132
	const LAIRON       ; 133
	const AGGRON       ; 134
	const AEGISLASH    ; 135
	const MISDREAVUS   ; 136
	const MISMAGIUS    ; 137
	const HAPPINY      ; 138
	const CHANSEY      ; 139
	const BLISSEY      ; 13a
	const ROWLET       ; 13b
	const DARTRIX      ; 13c
	const DECIDUEYE    ; 13d
	const LITTEN       ; 13e
	const TORRACAT     ; 13f
	const INCINEROAR   ; 140
	const POPPLIO      ; 141
	const BRIONNE      ; 142
	const PRIMARINA    ; 143
	const EXPLOUD      ; 144
	const MUNCHLAX     ; 145
	const SNORLAX      ; 146
	const AXEW         ; 147
	const FRAXURE      ; 148
	const HAXORUS      ; 149
	const DRATINI      ; 14a
	const DRAGONAIR    ; 14b
	const DRAGONITE    ; 14c
	const LARVITAR     ; 14d
	const PUPITAR      ; 14e
	const TYRANITAR    ; 14f
	const BAGON        ; 150
	const SHELGON      ; 151
	const SALAMENCE    ; 152
	const BELDUM       ; 153
	const METANG       ; 154
	const METAGROSS    ; 155
	const DEINO        ; 156
	const ZWEILOUS     ; 157
	const HYDREIGON    ; 158
	const GOODRA       ; 159
	const DREEPY       ; 15a
	const DRAKLOAK     ; 15b
	const DRAGAPULT    ; 15c
	const BAXCALIBUR   ; 15d
	const PORYGON      ; 15e
	const PORYGON2     ; 15f
	const PORYGONZ     ; 160
	const OMANYTE      ; 161
	const OMASTAR      ; 162
	const LILEEP       ; 163
	const CRADILY      ; 164
	const AERODACTYL   ; 165
	const DURALUDON    ; 166
	const ROTOM        ; 167
	const ABSOL        ; 168
	const GHOLDENGO    ; 169
	const VOLCANION    ; 16a
	const DARKRAI      ; 16b
	const MELMETAL     ; 16c
	const ARTICUNO     ; 16d
	const ZAPDOS       ; 16e
	const MOLTRES      ; 16f
	const LUGIA        ; 170
	const RAIKOU       ; 171
	const ENTEI        ; 172
	const SUICUNE      ; 173
	const HO_OH        ; 174
	const LATIAS       ; 175
	const LATIOS       ; 176
	const KYOGRE       ; 177
	const GROUDON      ; 178
	const RAYQUAZA     ; 179
	const REGIROCK     ; 17a
	const REGICE       ; 17b
	const REGISTEEL    ; 17c
	const REGIELEKI    ; 17d
	const REGIDRAGO    ; 17e
	const REGIGIGAS    ; 17f
	const UNOWN        ; 180
	const NOWN         ; 181
	const JIRACHI      ; 182
	const CELEBI       ; 183
	const DITTO        ; 184
	const MEW          ; 185
	const MEWTWO       ; 186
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
