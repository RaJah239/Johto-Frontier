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

	; second 134 pokemon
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
	const BONSLY       ; c4
	const SUDOWOODO    ; c5
	const KOFFING      ; c6
	const WEEZING      ; c7
	const GRIMER       ; c8
	const MUK          ; c9
	const MAGBY        ; ca
	const MAGMAR       ; cb
	const MAGMORTAR    ; cc
	const SABLEYE      ; cd
	const CHARMANDER   ; ce
	const CHARMELEON   ; cf
	const CHARIZARD    ; d0
	const MILTANK      ; d1
	const TAUROS       ; d2
	const TORCHIC      ; d3
	const COMBUSKEN    ; d4
	const BLAZIKEN     ; d5
	const LAPRAS       ; d6
	const SHELLDER     ; d7
	const CLOYSTER     ; d8
	const STARYU       ; d9
	const STARMIE      ; da
	const VIKAVOLT     ; db
	const ELEKID       ; dc
	const ELECTABUZZ   ; dd
	const ELECTIVIRE   ; de
	const DUSKULL      ; df
	const DUSCLOPS     ; e0
	const DUSKNOIR     ; e1
	const MAGNEMITE    ; e2
	const MAGNETON     ; e3
	const MAGNEZONE    ; e4
	const EELEKTROSS   ; e5
	const SHUCKLE      ; e6
	const CORSOLA      ; e7
	const CHINCHOU     ; e8
	const LANTURN      ; e9
	const TENTACOOL    ; ea
	const TENTACRUEL   ; eb
	const MAREANIE     ; ec
	const TOXAPEX      ; ed
	const HORSEA       ; ee
	const SEADRA       ; ef
	const KINGDRA      ; f0
	const DHELMISE     ; f1
	const DRAGALGE     ; f2
	const CLEFFA       ; f3
	const CLEFAIRY     ; f4
	const CLEFABLE     ; f5
	const SOLROCK      ; f6
	const LUNATONE     ; f7
	const ROGGENROLA   ; f8
	const BOLDORE      ; f9
	const GIGALITH     ; fa
	const SQUIRTLE     ; fb
	const WARTORTLE    ; fc
	const BLASTOISE    ; fd
	const MURKROW      ; fe
	const HONCHKROW    ; ff
	const NATU         ; 100
	const XATU         ; 101
	const MUDKIP       ; 102
	const MARSHTOMP    ; 103
	const SWAMPERT     ; 104
	const HOPPIP       ; 105
	const SKIPLOOM     ; 106
	const JUMPLUFF     ; 107
	const SNOVER       ; 108
	const ABOMASNOW    ; 109
	const TREECKO      ; 10a
	const GROVYLE      ; 10b
	const SCEPTILE     ; 10c
	const DELIBIRD     ; 10d
	const SMOOCHUM     ; 10e
	const JYNX         ; 10f
	const SNORUNT      ; 110
	const GLALIE       ; 111
	const FROSLASS     ; 112
	const SWINUB       ; 113
	const PILOSWINE    ; 114
	const MAMOSWINE    ; 115

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 116
	const WEAVILE      ; 117
	const SNEASEL_H    ; 118
	const SNEASLER     ; 119
	const CRABOMINABLE ; 11a
	const DONDOZO      ; 11b
	const CYCLIZAR     ; 11c
	const SKARMORY     ; 11d
	const TORTERRA     ; 11e
	const LITWICK      ; 11f
	const LAMPENT      ; 120
	const CHANDELURE   ; 121
	const MIMIKYU      ; 122
	const DIGLETT_A    ; 123
	const DUGTRIO_A    ; 124
	const GEODUDE_A    ; 125
	const GRAVELER_A   ; 126
	const GOLEM_A      ; 127
	const VOLTORB_H    ; 128
	const ELECTRODE_H  ; 129
	const GROWLITHE_H  ; 12a
	const ARCANINE_H   ; 12b
	const EXEGGCUTE    ; 12c
	const EXEGGUTOR    ; 12d
	const NIDORAN_F    ; 12e
	const NIDORINA     ; 12f
	const NIDOQUEEN    ; 130
	const NIDORAN_M    ; 131
	const NIDORINO     ; 132
	const NIDOKING     ; 133
	const RIOLU        ; 134
	const LUCARIO      ; 135
	const ARON         ; 136
	const LAIRON       ; 137
	const AGGRON       ; 138
	const AEGISLASH    ; 139
	const MISDREAVUS   ; 13a
	const MISMAGIUS    ; 13b
	const HAPPINY      ; 13c
	const CHANSEY      ; 13d
	const BLISSEY      ; 13e
	const ROWLET       ; 13f
	const DARTRIX      ; 140
	const DECIDUEYE    ; 141
	const LITTEN       ; 142
	const TORRACAT     ; 143
	const INCINEROAR   ; 144
	const POPPLIO      ; 145
	const BRIONNE      ; 146
	const PRIMARINA    ; 147
	const EXPLOUD      ; 148
	const MUNCHLAX     ; 149
	const SNORLAX      ; 14a
	const AXEW         ; 14b
	const FRAXURE      ; 14c
	const HAXORUS      ; 14d
	const DRATINI      ; 14e
	const DRAGONAIR    ; 14f
	const DRAGONITE    ; 150
	const LARVITAR     ; 151
	const PUPITAR      ; 152
	const TYRANITAR    ; 153
	const BAGON        ; 154
	const SHELGON      ; 155
	const SALAMENCE    ; 156
	const BELDUM       ; 157
	const METANG       ; 158
	const METAGROSS    ; 159
	const DEINO        ; 15a
	const ZWEILOUS     ; 15b
	const HYDREIGON    ; 15c
	const GOODRA       ; 15d
	const DREEPY       ; 15e
	const DRAKLOAK     ; 15f
	const DRAGAPULT    ; 160
	const BAXCALIBUR   ; 161
	const PORYGON      ; 162
	const PORYGON2     ; 163
	const PORYGONZ     ; 164
	const OMANYTE      ; 165
	const OMASTAR      ; 166
	const LILEEP       ; 167
	const CRADILY      ; 168
	const AERODACTYL   ; 169
	const DURALUDON    ; 16a
	const ROTOM        ; 16b
	const ABSOL        ; 16c
	const GHOLDENGO    ; 16d
	const VOLCANION    ; 16e
	const DARKRAI      ; 16f
	const MELMETAL     ; 170
	const ARTICUNO     ; 171
	const ZAPDOS       ; 172
	const MOLTRES      ; 173
	const LUGIA        ; 174
	const RAIKOU       ; 175
	const ENTEI        ; 176
	const SUICUNE      ; 177
	const HO_OH        ; 178
	const LATIAS       ; 179
	const LATIOS       ; 17a
	const KYOGRE       ; 17b
	const GROUDON      ; 17c
	const RAYQUAZA     ; 17d
	const REGIROCK     ; 17e
	const REGICE       ; 17f
	const REGISTEEL    ; 180
	const REGIELEKI    ; 181
	const REGIDRAGO    ; 182
	const REGIGIGAS    ; 183
	const UNOWN        ; 184
	const NOWN         ; 185
	const JIRACHI      ; 186
	const CELEBI       ; 187
	const DITTO        ; 188
	const MEW          ; 189
	const MEWTWO       ; 18a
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
