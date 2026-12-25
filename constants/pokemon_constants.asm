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

	; second 138 pokemon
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
	const TYNAMO       ; e5
	const EELEKTRIK    ; e6
	const EELEKTROSS   ; e7
	const SHUCKLE      ; e8
	const CORSOLA      ; e9
	const CHINCHOU     ; ea
	const LANTURN      ; eb
	const TENTACOOL    ; ec
	const TENTACRUEL   ; ed
	const MAREANIE     ; ee
	const TOXAPEX      ; ef
	const HORSEA       ; f0
	const SEADRA       ; f1
	const KINGDRA      ; f2
	const DHELMISE     ; f3
	const DRAGALGE     ; f4
	const CLAUNCHER    ; f5
	const CLAWITZER    ; f6
	const CLEFFA       ; f7
	const CLEFAIRY     ; f8
	const CLEFABLE     ; f9
	const SOLROCK      ; fa
	const LUNATONE     ; fb
	const ROGGENROLA   ; fc
	const BOLDORE      ; fd
	const GIGALITH     ; fe
	const SQUIRTLE     ; ff
	const WARTORTLE    ; 100
	const BLASTOISE    ; 101
	const MURKROW      ; 102
	const HONCHKROW    ; 103
	const NATU         ; 104
	const XATU         ; 105
	const MUDKIP       ; 106
	const MARSHTOMP    ; 107
	const SWAMPERT     ; 108
	const HOPPIP       ; 109
	const SKIPLOOM     ; 10a
	const JUMPLUFF     ; 10b
	const SNOVER       ; 10c
	const ABOMASNOW    ; 10d
	const TREECKO      ; 10e
	const GROVYLE      ; 10f
	const SCEPTILE     ; 110
	const DELIBIRD     ; 111
	const SMOOCHUM     ; 112
	const JYNX         ; 113
	const SNORUNT      ; 114
	const GLALIE       ; 115
	const FROSLASS     ; 116
	const SWINUB       ; 117
	const PILOSWINE    ; 118
	const MAMOSWINE    ; 119

	; third 120 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 11a
	const WEAVILE      ; 11b
	const SNEASEL_H    ; 11c
	const SNEASLER     ; 11d
	const CRABRAWLER   ; 11e
	const CRABOMINABLE ; 11f
	const DONDOZO      ; 120
	const CYCLIZAR     ; 121
	const SKARMORY     ; 122
	const TURTWIG      ; 123
	const GROTLE       ; 124
	const TORTERRA     ; 125
	const LITWICK      ; 126
	const LAMPENT      ; 127
	const CHANDELURE   ; 128
	const MIMIKYU      ; 129
	const DIGLETT_A    ; 12a
	const DUGTRIO_A    ; 12b
	const GEODUDE_A    ; 12c
	const GRAVELER_A   ; 12d
	const GOLEM_A      ; 12e
	const VOLTORB_H    ; 12f
	const ELECTRODE_H  ; 130
	const GROWLITHE_H  ; 131
	const ARCANINE_H   ; 132
	const EXEGGCUTE    ; 133
	const EXEGGUTOR    ; 134
	const NIDORAN_F    ; 135
	const NIDORINA     ; 136
	const NIDOQUEEN    ; 137
	const NIDORAN_M    ; 138
	const NIDORINO     ; 139
	const NIDOKING     ; 13a
	const RIOLU        ; 13b
	const LUCARIO      ; 13c
	const ARON         ; 13d
	const LAIRON       ; 13e
	const AGGRON       ; 13f
	const AEGISLASH    ; 140
	const MISDREAVUS   ; 141
	const MISMAGIUS    ; 142
	const HAPPINY      ; 143
	const CHANSEY      ; 144
	const BLISSEY      ; 145
	const ROWLET       ; 146
	const DARTRIX      ; 147
	const DECIDUEYE    ; 148
	const LITTEN       ; 149
	const TORRACAT     ; 14a
	const INCINEROAR   ; 14b
	const POPPLIO      ; 14c
	const BRIONNE      ; 14d
	const PRIMARINA    ; 14e
	const EXPLOUD      ; 14f
	const MUNCHLAX     ; 150
	const SNORLAX      ; 151
	const AXEW         ; 152
	const FRAXURE      ; 153
	const HAXORUS      ; 154
	const DRATINI      ; 155
	const DRAGONAIR    ; 156
	const DRAGONITE    ; 157
	const LARVITAR     ; 158
	const PUPITAR      ; 159
	const TYRANITAR    ; 15a
	const BAGON        ; 15b
	const SHELGON      ; 15c
	const SALAMENCE    ; 15d
	const BELDUM       ; 15e
	const METANG       ; 15f
	const METAGROSS    ; 160
	const DEINO        ; 161
	const ZWEILOUS     ; 162
	const HYDREIGON    ; 163
	const GOODRA       ; 164
	const DREEPY       ; 165
	const DRAKLOAK     ; 166
	const DRAGAPULT    ; 167
	const BAXCALIBUR   ; 168
	const PORYGON      ; 169
	const PORYGON2     ; 16a
	const PORYGONZ     ; 16b
	const OMANYTE      ; 16c
	const OMASTAR      ; 16d
	const LILEEP       ; 16e
	const CRADILY      ; 16f
	const AERODACTYL   ; 170
	const DURALUDON    ; 171
	const ROTOM        ; 172
	const ABSOL        ; 173
	const GHOLDENGO    ; 174
	const VOLCANION    ; 175
	const DARKRAI      ; 176
	const MELMETAL     ; 177
	const ARTICUNO     ; 178
	const ZAPDOS       ; 179
	const MOLTRES      ; 17a
	const LUGIA        ; 17b
	const RAIKOU       ; 17c
	const ENTEI        ; 17d
	const SUICUNE      ; 17e
	const HO_OH        ; 17f
	const LATIAS       ; 180
	const LATIOS       ; 181
	const KYOGRE       ; 182
	const GROUDON      ; 183
	const RAYQUAZA     ; 184
	const REGIROCK     ; 185
	const REGICE       ; 186
	const REGISTEEL    ; 187
	const REGIELEKI    ; 188
	const REGIDRAGO    ; 189
	const REGIGIGAS    ; 18a
	const UNOWN        ; 18b
	const NOWN         ; 18c
	const JIRACHI      ; 18d
	const CELEBI       ; 18e
	const DITTO        ; 18f
	const MEW          ; 190
	const MEWTWO       ; 191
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
