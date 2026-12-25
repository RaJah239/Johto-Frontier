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

	; second 133 pokemon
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
	const SKITTY       ; b6
	const DELCATTY     ; b7
	const SNUBBULL     ; b8
	const GRANBULL     ; b9
	const DROWZEE      ; ba
	const HYPNO        ; bb
	const MR__MIME     ; bc
	const VULPIX       ; bd
	const NINETALES    ; be
	const VULPIX_A     ; bf
	const NINETALES_A  ; c0
	const BULBASAUR    ; c1
	const IVYSAUR      ; c2
	const VENUSAUR     ; c3
	const SUDOWOODO    ; c4
	const KOFFING      ; c5
	const WEEZING      ; c6
	const GRIMER       ; c7
	const MUK          ; c8
	const MAGBY        ; c9
	const MAGMAR       ; ca
	const MAGMORTAR    ; cb
	const SABLEYE      ; cc
	const CHARMANDER   ; cd
	const CHARMELEON   ; ce
	const CHARIZARD    ; cf
	const MILTANK      ; d0
	const TAUROS       ; d1
	const TORCHIC      ; d2
	const COMBUSKEN    ; d3
	const BLAZIKEN     ; d4
	const LAPRAS       ; d5
	const SHELLDER     ; d6
	const CLOYSTER     ; d7
	const STARYU       ; d8
	const STARMIE      ; d9
	const VIKAVOLT     ; da
	const ELEKID       ; db
	const ELECTABUZZ   ; dc
	const ELECTIVIRE   ; dd
	const DUSKULL      ; de
	const DUSCLOPS     ; df
	const DUSKNOIR     ; e0
	const MAGNEMITE    ; e1
	const MAGNETON     ; e2
	const MAGNEZONE    ; e3
	const EELEKTROSS   ; e4
	const SHUCKLE      ; e5
	const CORSOLA      ; e6
	const CHINCHOU     ; e7
	const LANTURN      ; e8
	const TENTACOOL    ; e9
	const TENTACRUEL   ; ea
	const MAREANIE     ; eb
	const TOXAPEX      ; ec
	const HORSEA       ; ed
	const SEADRA       ; ee
	const KINGDRA      ; ef
	const DHELMISE     ; f0
	const DRAGALGE     ; f1
	const CLEFFA       ; f2
	const CLEFAIRY     ; f3
	const CLEFABLE     ; f4
	const SOLROCK      ; f5
	const LUNATONE     ; f6
	const ROGGENROLA   ; f7
	const BOLDORE      ; f8
	const GIGALITH     ; f9
	const SQUIRTLE     ; fa
	const WARTORTLE    ; fb
	const BLASTOISE    ; fc
	const MURKROW      ; fd
	const HONCHKROW    ; fe
	const NATU         ; ff
	const XATU         ; 100
	const MUDKIP       ; 101
	const MARSHTOMP    ; 102
	const SWAMPERT     ; 103
	const HOPPIP       ; 104
	const SKIPLOOM     ; 105
	const JUMPLUFF     ; 106
	const SNOVER       ; 107
	const ABOMASNOW    ; 108
	const TREECKO      ; 109
	const GROVYLE      ; 10a
	const SCEPTILE     ; 10b
	const DELIBIRD     ; 10c
	const SMOOCHUM     ; 10d
	const JYNX         ; 10e
	const SNORUNT      ; 10f
	const GLALIE       ; 110
	const FROSLASS     ; 111
	const SWINUB       ; 112
	const PILOSWINE    ; 113
	const MAMOSWINE    ; 114

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 115
	const WEAVILE      ; 116
	const SNEASEL_H    ; 117
	const SNEASLER     ; 118
	const CRABOMINABLE ; 119
	const DONDOZO      ; 11a
	const CYCLIZAR     ; 11b
	const SKARMORY     ; 11c
	const TORTERRA     ; 11d
	const LITWICK      ; 11e
	const LAMPENT      ; 11f
	const CHANDELURE   ; 120
	const MIMIKYU      ; 121
	const DIGLETT_A    ; 122
	const DUGTRIO_A    ; 123
	const GEODUDE_A    ; 124
	const GRAVELER_A   ; 125
	const GOLEM_A      ; 126
	const VOLTORB_H    ; 127
	const ELECTRODE_H  ; 128
	const GROWLITHE_H  ; 129
	const ARCANINE_H   ; 12a
	const EXEGGCUTE    ; 12b
	const EXEGGUTOR    ; 12c
	const NIDORAN_F    ; 12d
	const NIDORINA     ; 12e
	const NIDOQUEEN    ; 12f
	const NIDORAN_M    ; 130
	const NIDORINO     ; 131
	const NIDOKING     ; 132
	const RIOLU        ; 133
	const LUCARIO      ; 134
	const ARON         ; 135
	const LAIRON       ; 136
	const AGGRON       ; 137
	const AEGISLASH    ; 138
	const MISDREAVUS   ; 139
	const MISMAGIUS    ; 13a
	const HAPPINY      ; 13b
	const CHANSEY      ; 13c
	const BLISSEY      ; 13d
	const ROWLET       ; 13e
	const DARTRIX      ; 13f
	const DECIDUEYE    ; 140
	const LITTEN       ; 141
	const TORRACAT     ; 142
	const INCINEROAR   ; 143
	const POPPLIO      ; 144
	const BRIONNE      ; 145
	const PRIMARINA    ; 146
	const EXPLOUD      ; 147
	const MUNCHLAX     ; 148
	const SNORLAX      ; 149
	const AXEW         ; 14a
	const FRAXURE      ; 14b
	const HAXORUS      ; 14c
	const DRATINI      ; 14d
	const DRAGONAIR    ; 14e
	const DRAGONITE    ; 14f
	const LARVITAR     ; 150
	const PUPITAR      ; 151
	const TYRANITAR    ; 152
	const BAGON        ; 153
	const SHELGON      ; 154
	const SALAMENCE    ; 155
	const BELDUM       ; 156
	const METANG       ; 157
	const METAGROSS    ; 158
	const DEINO        ; 159
	const ZWEILOUS     ; 15a
	const HYDREIGON    ; 15b
	const GOODRA       ; 15c
	const DREEPY       ; 15d
	const DRAKLOAK     ; 15e
	const DRAGAPULT    ; 15f
	const BAXCALIBUR   ; 160
	const PORYGON      ; 161
	const PORYGON2     ; 162
	const PORYGONZ     ; 163
	const OMANYTE      ; 164
	const OMASTAR      ; 165
	const LILEEP       ; 166
	const CRADILY      ; 167
	const AERODACTYL   ; 168
	const DURALUDON    ; 169
	const ROTOM        ; 16a
	const ABSOL        ; 16b
	const GHOLDENGO    ; 16c
	const VOLCANION    ; 16d
	const DARKRAI      ; 16e
	const MELMETAL     ; 16f
	const ARTICUNO     ; 170
	const ZAPDOS       ; 171
	const MOLTRES      ; 172
	const LUGIA        ; 173
	const RAIKOU       ; 174
	const ENTEI        ; 175
	const SUICUNE      ; 176
	const HO_OH        ; 177
	const LATIAS       ; 178
	const LATIOS       ; 179
	const KYOGRE       ; 17a
	const GROUDON      ; 17b
	const RAYQUAZA     ; 17c
	const REGIROCK     ; 17d
	const REGICE       ; 17e
	const REGISTEEL    ; 17f
	const REGIELEKI    ; 180
	const REGIDRAGO    ; 181
	const REGIGIGAS    ; 182
	const UNOWN        ; 183
	const NOWN         ; 184
	const JIRACHI      ; 185
	const CELEBI       ; 186
	const DITTO        ; 187
	const MEW          ; 188
	const MEWTWO       ; 189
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
