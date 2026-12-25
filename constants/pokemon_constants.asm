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

	; first 143 pokemon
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
	const MAKUHITA     ; 7e
	const HARIYAMA     ; 7f
	const GIBLE        ; 80
	const GABITE       ; 81
	const GARCHOMP     ; 82
	const TRAPINCH     ; 83
	const VIBRAVA      ; 84
	const FLYGON       ; 85
	const ONIX         ; 86
	const STEELIX      ; 87
	const SPEAROW      ; 88
	const FEAROW       ; 89
	const DODUO        ; 8a
	const DODRIO       ; 8b
	const PONYTA       ; 8c
	const RAPIDASH     ; 8d
	const PONYTA_G     ; 8e
	const RAPIDASH_G   ; 8f

	; second 139 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 90
	const SLOWBRO      ; 91
	const SLOWKING     ; 92
	const SLOWPOKE_G   ; 93
	const SLOWBRO_G    ; 94
	const SLOWKING_G   ; 95
	const SHROOMISH    ; 96
	const BRELOOM      ; 97
	const TANGELA      ; 98
	const TANGROWTH    ; 99
	const FOONGUS      ; 9a
	const AMOONGUSS    ; 9b
	const VENIPEDE     ; 9c
	const WHIRLIPEDE   ; 9d
	const SCOLIPEDE    ; 9e
	const LARVESTA     ; 9f
	const VOLCARONA    ; a0
	const SCYTHER      ; a1
	const SCIZOR       ; a2
	const KLEAVOR      ; a3
	const KARRABLAST   ; a4
	const ESCAVALIER   ; a5
	const SHELMET      ; a6
	const ACCELGOR     ; a7
	const MANKEY       ; a8
	const PRIMEAPE     ; a9
	const ANNIHILAPE   ; aa
	const FERROSEED    ; ab
	const FERROTHORN   ; ac
	const HERACROSS    ; ad
	const PINSIR       ; ae
	const BUDEW        ; af
	const ROSELIA      ; b0
	const ROSERADE     ; b1
	const ABRA         ; b2
	const KADABRA      ; b3
	const ALAKAZAM     ; b4
	const MEOWTH       ; b5
	const PERSIAN      ; b6
	const SKITTY       ; b7
	const DELCATTY     ; b8
	const SNUBBULL     ; b9
	const GRANBULL     ; ba
	const DROWZEE      ; bb
	const HYPNO        ; bc
	const MR__MIME     ; bd
	const VULPIX       ; be
	const NINETALES    ; bf
	const VULPIX_A     ; c0
	const NINETALES_A  ; c1
	const BULBASAUR    ; c2
	const IVYSAUR      ; c3
	const VENUSAUR     ; c4
	const BONSLY       ; c5
	const SUDOWOODO    ; c6
	const KOFFING      ; c7
	const WEEZING      ; c8
	const GRIMER       ; c9
	const MUK          ; ca
	const MAGBY        ; cb
	const MAGMAR       ; cc
	const MAGMORTAR    ; cd
	const SABLEYE      ; ce
	const CHARMANDER   ; cf
	const CHARMELEON   ; d0
	const CHARIZARD    ; d1
	const MILTANK      ; d2
	const TAUROS       ; d3
	const TORCHIC      ; d4
	const COMBUSKEN    ; d5
	const BLAZIKEN     ; d6
	const LAPRAS       ; d7
	const SHELLDER     ; d8
	const CLOYSTER     ; d9
	const STARYU       ; da
	const STARMIE      ; db
	const VIKAVOLT     ; dc
	const ELEKID       ; dd
	const ELECTABUZZ   ; de
	const ELECTIVIRE   ; df
	const DUSKULL      ; e0
	const DUSCLOPS     ; e1
	const DUSKNOIR     ; e2
	const MAGNEMITE    ; e3
	const MAGNETON     ; e4
	const MAGNEZONE    ; e5
	const TYNAMO       ; e6
	const EELEKTRIK    ; e7
	const EELEKTROSS   ; e8
	const SHUCKLE      ; e9
	const CORSOLA      ; ea
	const CHINCHOU     ; eb
	const LANTURN      ; ec
	const TENTACOOL    ; ed
	const TENTACRUEL   ; ee
	const MAREANIE     ; ef
	const TOXAPEX      ; f0
	const HORSEA       ; f1
	const SEADRA       ; f2
	const KINGDRA      ; f3
	const DHELMISE     ; f4
	const DRAGALGE     ; f5
	const CLAUNCHER    ; f6
	const CLAWITZER    ; f7
	const CLEFFA       ; f8
	const CLEFAIRY     ; f9
	const CLEFABLE     ; fa
	const SOLROCK      ; fb
	const LUNATONE     ; fc
	const ROGGENROLA   ; fd
	const BOLDORE      ; fe
	const GIGALITH     ; ff
	const SQUIRTLE     ; 100
	const WARTORTLE    ; 101
	const BLASTOISE    ; 102
	const MURKROW      ; 103
	const HONCHKROW    ; 104
	const NATU         ; 105
	const XATU         ; 106
	const MUDKIP       ; 107
	const MARSHTOMP    ; 108
	const SWAMPERT     ; 109
	const HOPPIP       ; 10a
	const SKIPLOOM     ; 10b
	const JUMPLUFF     ; 10c
	const SNOVER       ; 10d
	const ABOMASNOW    ; 10e
	const TREECKO      ; 10f
	const GROVYLE      ; 110
	const SCEPTILE     ; 111
	const DELIBIRD     ; 112
	const SMOOCHUM     ; 113
	const JYNX         ; 114
	const SNORUNT      ; 115
	const GLALIE       ; 116
	const FROSLASS     ; 117
	const SWINUB       ; 118
	const PILOSWINE    ; 119
	const MAMOSWINE    ; 11a

	; third 132 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 11b
	const WEAVILE      ; 11c
	const SNEASEL_H    ; 11d
	const SNEASLER     ; 11e
	const CRABRAWLER   ; 11f
	const CRABOMINABLE ; 120
	const DONDOZO      ; 121
	const CYCLIZAR     ; 122
	const SKARMORY     ; 123
	const TURTWIG      ; 124
	const GROTLE       ; 125
	const TORTERRA     ; 126
	const CHIMCHAR     ; 127
	const MONFERNO     ; 128
	const INFERNAPE    ; 129
	const PIPLUP       ; 12a
	const PRINPLUP     ; 12b
	const EMPOLEON     ; 12c
	const LITWICK      ; 12d
	const LAMPENT      ; 12e
	const CHANDELURE   ; 12f
	const MIMIKYU      ; 130
	const DIGLETT_A    ; 131
	const DUGTRIO_A    ; 132
	const GEODUDE_A    ; 133
	const GRAVELER_A   ; 134
	const GOLEM_A      ; 135
	const VOLTORB_H    ; 136
	const ELECTRODE_H  ; 137
	const GROWLITHE_H  ; 138
	const ARCANINE_H   ; 139
	const EXEGGCUTE    ; 13a
	const EXEGGUTOR    ; 13b
	const NIDORAN_F    ; 13c
	const NIDORINA     ; 13d
	const NIDOQUEEN    ; 13e
	const NIDORAN_M    ; 13f
	const NIDORINO     ; 140
	const NIDOKING     ; 141
	const RIOLU        ; 142
	const LUCARIO      ; 143
	const ARON         ; 144
	const LAIRON       ; 145
	const AGGRON       ; 146
	const AEGISLASH    ; 147
	const MISDREAVUS   ; 148
	const MISMAGIUS    ; 149
	const HAPPINY      ; 14a
	const CHANSEY      ; 14b
	const BLISSEY      ; 14c
	const ROWLET       ; 14d
	const DARTRIX      ; 14e
	const DECIDUEYE    ; 14f
	const LITTEN       ; 150
	const TORRACAT     ; 151
	const INCINEROAR   ; 152
	const POPPLIO      ; 153
	const BRIONNE      ; 154
	const PRIMARINA    ; 155
	const WHISMUR      ; 156
	const LOUDRED      ; 157
	const EXPLOUD      ; 158
	const MUNCHLAX     ; 159
	const SNORLAX      ; 15a
	const AXEW         ; 15b
	const FRAXURE      ; 15c
	const HAXORUS      ; 15d
	const DRATINI      ; 15e
	const DRAGONAIR    ; 15f
	const DRAGONITE    ; 160
	const LARVITAR     ; 161
	const PUPITAR      ; 162
	const TYRANITAR    ; 163
	const BAGON        ; 164
	const SHELGON      ; 165
	const SALAMENCE    ; 166
	const BELDUM       ; 167
	const METANG       ; 168
	const METAGROSS    ; 169
	const DEINO        ; 16a
	const ZWEILOUS     ; 16b
	const HYDREIGON    ; 16c
	const GOOMY        ; 16d
	const SLIGGOO      ; 16e
	const GOODRA       ; 16f
	const DREEPY       ; 170
	const DRAKLOAK     ; 171
	const DRAGAPULT    ; 172
	const BAXCALIBUR   ; 173
	const PORYGON      ; 174
	const PORYGON2     ; 175
	const PORYGONZ     ; 176
	const OMANYTE      ; 177
	const OMASTAR      ; 178
	const LILEEP       ; 179
	const CRADILY      ; 17a
	const AMAURA       ; 17b
	const AURORUS      ; 17c
	const AERODACTYL   ; 17d
	const DURALUDON    ; 17e
	const ROTOM        ; 17f
	const ABSOL        ; 180
	const GHOLDENGO    ; 181
	const VOLCANION    ; 182
	const DARKRAI      ; 183
	const MELMETAL     ; 184
	const ARTICUNO     ; 185
	const ZAPDOS       ; 186
	const MOLTRES      ; 187
	const LUGIA        ; 188
	const RAIKOU       ; 189
	const ENTEI        ; 18a
	const SUICUNE      ; 18b
	const HO_OH        ; 18c
	const LATIAS       ; 18d
	const LATIOS       ; 18e
	const KYOGRE       ; 18f
	const GROUDON      ; 190
	const RAYQUAZA     ; 191
	const REGIROCK     ; 192
	const REGICE       ; 193
	const REGISTEEL    ; 194
	const REGIELEKI    ; 195
	const REGIDRAGO    ; 196
	const REGIGIGAS    ; 197
	const UNOWN        ; 198
	const NOWN         ; 199
	const JIRACHI      ; 19a
	const CELEBI       ; 19b
	const DITTO        ; 19c
	const MEW          ; 19d
	const MEWTWO       ; 19e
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
