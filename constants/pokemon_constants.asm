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

	; second 132 pokemon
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
	const BUDEW        ; ae
	const ROSELIA      ; af
	const ROSERADE     ; b0
	const ABRA         ; b1
	const KADABRA      ; b2
	const ALAKAZAM     ; b3
	const MEOWTH       ; b4
	const PERSIAN      ; b5
	const DELCATTY     ; b6
	const SNUBBULL     ; b7
	const GRANBULL     ; b8
	const DROWZEE      ; b9
	const HYPNO        ; ba
	const MR__MIME     ; bb
	const VULPIX       ; bc
	const NINETALES    ; bd
	const VULPIX_A     ; be
	const NINETALES_A  ; bf
	const BULBASAUR    ; c0
	const IVYSAUR      ; c1
	const VENUSAUR     ; c2
	const SUDOWOODO    ; c3
	const KOFFING      ; c4
	const WEEZING      ; c5
	const GRIMER       ; c6
	const MUK          ; c7
	const MAGBY        ; c8
	const MAGMAR       ; c9
	const MAGMORTAR    ; ca
	const SABLEYE      ; cb
	const CHARMANDER   ; cc
	const CHARMELEON   ; cd
	const CHARIZARD    ; ce
	const MILTANK      ; cf
	const TAUROS       ; d0
	const TORCHIC      ; d1
	const COMBUSKEN    ; d2
	const BLAZIKEN     ; d3
	const LAPRAS       ; d4
	const SHELLDER     ; d5
	const CLOYSTER     ; d6
	const STARYU       ; d7
	const STARMIE      ; d8
	const VIKAVOLT     ; d9
	const ELEKID       ; da
	const ELECTABUZZ   ; db
	const ELECTIVIRE   ; dc
	const DUSKULL      ; dd
	const DUSCLOPS     ; de
	const DUSKNOIR     ; df
	const MAGNEMITE    ; e0
	const MAGNETON     ; e1
	const MAGNEZONE    ; e2
	const EELEKTROSS   ; e3
	const SHUCKLE      ; e4
	const CORSOLA      ; e5
	const CHINCHOU     ; e6
	const LANTURN      ; e7
	const TENTACOOL    ; e8
	const TENTACRUEL   ; e9
	const MAREANIE     ; ea
	const TOXAPEX      ; eb
	const HORSEA       ; ec
	const SEADRA       ; ed
	const KINGDRA      ; ee
	const DHELMISE     ; ef
	const DRAGALGE     ; f0
	const CLEFFA       ; f1
	const CLEFAIRY     ; f2
	const CLEFABLE     ; f3
	const SOLROCK      ; f4
	const LUNATONE     ; f5
	const ROGGENROLA   ; f6
	const BOLDORE      ; f7
	const GIGALITH     ; f8
	const SQUIRTLE     ; f9
	const WARTORTLE    ; fa
	const BLASTOISE    ; fb
	const MURKROW      ; fc
	const HONCHKROW    ; fd
	const NATU         ; fe
	const XATU         ; ff
	const MUDKIP       ; 100
	const MARSHTOMP    ; 101
	const SWAMPERT     ; 102
	const HOPPIP       ; 103
	const SKIPLOOM     ; 104
	const JUMPLUFF     ; 105
	const SNOVER       ; 106
	const ABOMASNOW    ; 107
	const TREECKO      ; 108
	const GROVYLE      ; 109
	const SCEPTILE     ; 10a
	const DELIBIRD     ; 10b
	const SMOOCHUM     ; 10c
	const JYNX         ; 10d
	const SNORUNT      ; 10e
	const GLALIE       ; 10f
	const FROSLASS     ; 110
	const SWINUB       ; 111
	const PILOSWINE    ; 112
	const MAMOSWINE    ; 113

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 114
	const WEAVILE      ; 115
	const SNEASEL_H    ; 116
	const SNEASLER     ; 117
	const CRABOMINABLE ; 118
	const DONDOZO      ; 119
	const CYCLIZAR     ; 11a
	const SKARMORY     ; 11b
	const TORTERRA     ; 11c
	const LITWICK      ; 11d
	const LAMPENT      ; 11e
	const CHANDELURE   ; 11f
	const MIMIKYU      ; 120
	const DIGLETT_A    ; 121
	const DUGTRIO_A    ; 122
	const GEODUDE_A    ; 123
	const GRAVELER_A   ; 124
	const GOLEM_A      ; 125
	const VOLTORB_H    ; 126
	const ELECTRODE_H  ; 127
	const GROWLITHE_H  ; 128
	const ARCANINE_H   ; 129
	const EXEGGCUTE    ; 12a
	const EXEGGUTOR    ; 12b
	const NIDORAN_F    ; 12c
	const NIDORINA     ; 12d
	const NIDOQUEEN    ; 12e
	const NIDORAN_M    ; 12f
	const NIDORINO     ; 130
	const NIDOKING     ; 131
	const RIOLU        ; 132
	const LUCARIO      ; 133
	const ARON         ; 134
	const LAIRON       ; 135
	const AGGRON       ; 136
	const AEGISLASH    ; 137
	const MISDREAVUS   ; 138
	const MISMAGIUS    ; 139
	const HAPPINY      ; 13a
	const CHANSEY      ; 13b
	const BLISSEY      ; 13c
	const ROWLET       ; 13d
	const DARTRIX      ; 13e
	const DECIDUEYE    ; 13f
	const LITTEN       ; 140
	const TORRACAT     ; 141
	const INCINEROAR   ; 142
	const POPPLIO      ; 143
	const BRIONNE      ; 144
	const PRIMARINA    ; 145
	const EXPLOUD      ; 146
	const MUNCHLAX     ; 147
	const SNORLAX      ; 148
	const AXEW         ; 149
	const FRAXURE      ; 14a
	const HAXORUS      ; 14b
	const DRATINI      ; 14c
	const DRAGONAIR    ; 14d
	const DRAGONITE    ; 14e
	const LARVITAR     ; 14f
	const PUPITAR      ; 150
	const TYRANITAR    ; 151
	const BAGON        ; 152
	const SHELGON      ; 153
	const SALAMENCE    ; 154
	const BELDUM       ; 155
	const METANG       ; 156
	const METAGROSS    ; 157
	const DEINO        ; 158
	const ZWEILOUS     ; 159
	const HYDREIGON    ; 15a
	const GOODRA       ; 15b
	const DREEPY       ; 15c
	const DRAKLOAK     ; 15d
	const DRAGAPULT    ; 15e
	const BAXCALIBUR   ; 15f
	const PORYGON      ; 160
	const PORYGON2     ; 161
	const PORYGONZ     ; 162
	const OMANYTE      ; 163
	const OMASTAR      ; 164
	const LILEEP       ; 165
	const CRADILY      ; 166
	const AERODACTYL   ; 167
	const DURALUDON    ; 168
	const ROTOM        ; 169
	const ABSOL        ; 16a
	const GHOLDENGO    ; 16b
	const VOLCANION    ; 16c
	const DARKRAI      ; 16d
	const MELMETAL     ; 16e
	const ARTICUNO     ; 16f
	const ZAPDOS       ; 170
	const MOLTRES      ; 171
	const LUGIA        ; 172
	const RAIKOU       ; 173
	const ENTEI        ; 174
	const SUICUNE      ; 175
	const HO_OH        ; 176
	const LATIAS       ; 177
	const LATIOS       ; 178
	const KYOGRE       ; 179
	const GROUDON      ; 17a
	const RAYQUAZA     ; 17b
	const REGIROCK     ; 17c
	const REGICE       ; 17d
	const REGISTEEL    ; 17e
	const REGIELEKI    ; 17f
	const REGIDRAGO    ; 180
	const REGIGIGAS    ; 181
	const UNOWN        ; 182
	const NOWN         ; 183
	const JIRACHI      ; 184
	const CELEBI       ; 185
	const DITTO        ; 186
	const MEW          ; 187
	const MEWTWO       ; 188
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
