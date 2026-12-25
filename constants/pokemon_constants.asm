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

	; first 141 pokemon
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
	const GIBLE        ; 7e
	const GABITE       ; 7f
	const GARCHOMP     ; 80
	const TRAPINCH     ; 81
	const VIBRAVA      ; 82
	const FLYGON       ; 83
	const ONIX         ; 84
	const STEELIX      ; 85
	const SPEAROW      ; 86
	const FEAROW       ; 87
	const DODUO        ; 88
	const DODRIO       ; 89
	const PONYTA       ; 8a
	const RAPIDASH     ; 8b
	const PONYTA_G     ; 8c
	const RAPIDASH_G   ; 8d

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8e
	const SLOWBRO      ; 8f
	const SLOWKING     ; 90
	const SLOWPOKE_G   ; 91
	const SLOWBRO_G    ; 92
	const SLOWKING_G   ; 93
	const SHROOMISH    ; 94
	const BRELOOM      ; 95
	const TANGELA      ; 96
	const TANGROWTH    ; 97
	const FOONGUS      ; 98
	const AMOONGUSS    ; 99
	const VENIPEDE     ; 9a
	const WHIRLIPEDE   ; 9b
	const SCOLIPEDE    ; 9c
	const LARVESTA     ; 9d
	const VOLCARONA    ; 9e
	const SCYTHER      ; 9f
	const SCIZOR       ; a0
	const KLEAVOR      ; a1
	const KARRABLAST   ; a2
	const ESCAVALIER   ; a3
	const SHELMET      ; a4
	const ACCELGOR     ; a5
	const MANKEY       ; a6
	const PRIMEAPE     ; a7
	const ANNIHILAPE   ; a8
	const FERROSEED    ; a9
	const FERROTHORN   ; aa
	const HERACROSS    ; ab
	const BUDEW        ; ac
	const ROSELIA      ; ad
	const ROSERADE     ; ae
	const ABRA         ; af
	const KADABRA      ; b0
	const ALAKAZAM     ; b1
	const MEOWTH       ; b2
	const PERSIAN      ; b3
	const SNUBBULL     ; b4
	const GRANBULL     ; b5
	const DROWZEE      ; b6
	const HYPNO        ; b7
	const MR__MIME     ; b8
	const VULPIX       ; b9
	const NINETALES    ; ba
	const VULPIX_A     ; bb
	const NINETALES_A  ; bc
	const BULBASAUR    ; bd
	const IVYSAUR      ; be
	const VENUSAUR     ; bf
	const SUDOWOODO    ; c0
	const KOFFING      ; c1
	const WEEZING      ; c2
	const GRIMER       ; c3
	const MUK          ; c4
	const MAGBY        ; c5
	const MAGMAR       ; c6
	const MAGMORTAR    ; c7
	const SABLEYE      ; c8
	const CHARMANDER   ; c9
	const CHARMELEON   ; ca
	const CHARIZARD    ; cb
	const MILTANK      ; cc
	const TAUROS       ; cd
	const TORCHIC      ; ce
	const COMBUSKEN    ; cf
	const BLAZIKEN     ; d0
	const LAPRAS       ; d1
	const SHELLDER     ; d2
	const CLOYSTER     ; d3
	const STARYU       ; d4
	const STARMIE      ; d5
	const VIKAVOLT     ; d6
	const ELEKID       ; d7
	const ELECTABUZZ   ; d8
	const ELECTIVIRE   ; d9
	const DUSKULL      ; da
	const DUSCLOPS     ; db
	const DUSKNOIR     ; dc
	const MAGNEMITE    ; dd
	const MAGNETON     ; de
	const MAGNEZONE    ; df
	const EELEKTROSS   ; e0
	const SHUCKLE      ; e1
	const CORSOLA      ; e2
	const CHINCHOU     ; e3
	const LANTURN      ; e4
	const TENTACOOL    ; e5
	const TENTACRUEL   ; e6
	const MAREANIE     ; e7
	const TOXAPEX      ; e8
	const HORSEA       ; e9
	const SEADRA       ; ea
	const KINGDRA      ; eb
	const DHELMISE     ; ec
	const DRAGALGE     ; ed
	const CLEFFA       ; ee
	const CLEFAIRY     ; ef
	const CLEFABLE     ; f0
	const SOLROCK      ; f1
	const LUNATONE     ; f2
	const ROGGENROLA   ; f3
	const BOLDORE      ; f4
	const GIGALITH     ; f5
	const SQUIRTLE     ; f6
	const WARTORTLE    ; f7
	const BLASTOISE    ; f8
	const MURKROW      ; f9
	const HONCHKROW    ; fa
	const NATU         ; fb
	const XATU         ; fc
	const MUDKIP       ; fd
	const MARSHTOMP    ; fe
	const SWAMPERT     ; ff
	const HOPPIP       ; 100
	const SKIPLOOM     ; 101
	const JUMPLUFF     ; 102
	const SNOVER       ; 103
	const ABOMASNOW    ; 104
	const TREECKO      ; 105
	const GROVYLE      ; 106
	const SCEPTILE     ; 107
	const DELIBIRD     ; 108
	const SMOOCHUM     ; 109
	const JYNX         ; 10a
	const SNORUNT      ; 10b
	const GLALIE       ; 10c
	const FROSLASS     ; 10d
	const SWINUB       ; 10e
	const PILOSWINE    ; 10f
	const MAMOSWINE    ; 110

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 111
	const WEAVILE      ; 112
	const SNEASEL_H    ; 113
	const SNEASLER     ; 114
	const CRABOMINABLE ; 115
	const DONDOZO      ; 116
	const CYCLIZAR     ; 117
	const SKARMORY     ; 118
	const TORTERRA     ; 119
	const LITWICK      ; 11a
	const LAMPENT      ; 11b
	const CHANDELURE   ; 11c
	const MIMIKYU      ; 11d
	const DIGLETT_A    ; 11e
	const DUGTRIO_A    ; 11f
	const GEODUDE_A    ; 120
	const GRAVELER_A   ; 121
	const GOLEM_A      ; 122
	const VOLTORB_H    ; 123
	const ELECTRODE_H  ; 124
	const GROWLITHE_H  ; 125
	const ARCANINE_H   ; 126
	const EXEGGCUTE    ; 127
	const EXEGGUTOR    ; 128
	const NIDORAN_F    ; 129
	const NIDORINA     ; 12a
	const NIDOQUEEN    ; 12b
	const NIDORAN_M    ; 12c
	const NIDORINO     ; 12d
	const NIDOKING     ; 12e
	const RIOLU        ; 12f
	const LUCARIO      ; 130
	const ARON         ; 131
	const LAIRON       ; 132
	const AGGRON       ; 133
	const AEGISLASH    ; 134
	const MISDREAVUS   ; 135
	const MISMAGIUS    ; 136
	const HAPPINY      ; 137
	const CHANSEY      ; 138
	const BLISSEY      ; 139
	const ROWLET       ; 13a
	const DARTRIX      ; 13b
	const DECIDUEYE    ; 13c
	const LITTEN       ; 13d
	const TORRACAT     ; 13e
	const INCINEROAR   ; 13f
	const POPPLIO      ; 140
	const BRIONNE      ; 141
	const PRIMARINA    ; 142
	const EXPLOUD      ; 143
	const MUNCHLAX     ; 144
	const SNORLAX      ; 145
	const AXEW         ; 146
	const FRAXURE      ; 147
	const HAXORUS      ; 148
	const DRATINI      ; 149
	const DRAGONAIR    ; 14a
	const DRAGONITE    ; 14b
	const LARVITAR     ; 14c
	const PUPITAR      ; 14d
	const TYRANITAR    ; 14e
	const BAGON        ; 14f
	const SHELGON      ; 150
	const SALAMENCE    ; 151
	const BELDUM       ; 152
	const METANG       ; 153
	const METAGROSS    ; 154
	const DEINO        ; 155
	const ZWEILOUS     ; 156
	const HYDREIGON    ; 157
	const GOODRA       ; 158
	const DREEPY       ; 159
	const DRAKLOAK     ; 15a
	const DRAGAPULT    ; 15b
	const BAXCALIBUR   ; 15c
	const PORYGON      ; 15d
	const PORYGON2     ; 15e
	const PORYGONZ     ; 15f
	const OMANYTE      ; 160
	const OMASTAR      ; 161
	const LILEEP       ; 162
	const CRADILY      ; 163
	const AERODACTYL   ; 164
	const DURALUDON    ; 165
	const ROTOM        ; 166
	const ABSOL        ; 167
	const GHOLDENGO    ; 168
	const VOLCANION    ; 169
	const DARKRAI      ; 16a
	const MELMETAL     ; 16b
	const ARTICUNO     ; 16c
	const ZAPDOS       ; 16d
	const MOLTRES      ; 16e
	const LUGIA        ; 16f
	const RAIKOU       ; 170
	const ENTEI        ; 171
	const SUICUNE      ; 172
	const HO_OH        ; 173
	const LATIAS       ; 174
	const LATIOS       ; 175
	const KYOGRE       ; 176
	const GROUDON      ; 177
	const RAYQUAZA     ; 178
	const REGIROCK     ; 179
	const REGICE       ; 17a
	const REGISTEEL    ; 17b
	const REGIELEKI    ; 17c
	const REGIDRAGO    ; 17d
	const REGIGIGAS    ; 17e
	const UNOWN        ; 17f
	const NOWN         ; 180
	const JIRACHI      ; 181
	const CELEBI       ; 182
	const DITTO        ; 183
	const MEW          ; 184
	const MEWTWO       ; 185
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
