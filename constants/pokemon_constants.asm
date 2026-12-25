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

	; first 139 pokemon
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
	const FLYGON       ; 81
	const ONIX         ; 82
	const STEELIX      ; 83
	const SPEAROW      ; 84
	const FEAROW       ; 85
	const DODUO        ; 86
	const DODRIO       ; 87
	const PONYTA       ; 88
	const RAPIDASH     ; 89
	const PONYTA_G     ; 8a
	const RAPIDASH_G   ; 8b

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8c
	const SLOWBRO      ; 8d
	const SLOWKING     ; 8e
	const SLOWPOKE_G   ; 8f
	const SLOWBRO_G    ; 90
	const SLOWKING_G   ; 91
	const SHROOMISH    ; 92
	const BRELOOM      ; 93
	const TANGELA      ; 94
	const TANGROWTH    ; 95
	const FOONGUS      ; 96
	const AMOONGUSS    ; 97
	const VENIPEDE     ; 98
	const WHIRLIPEDE   ; 99
	const SCOLIPEDE    ; 9a
	const LARVESTA     ; 9b
	const VOLCARONA    ; 9c
	const SCYTHER      ; 9d
	const SCIZOR       ; 9e
	const KLEAVOR      ; 9f
	const KARRABLAST   ; a0
	const ESCAVALIER   ; a1
	const SHELMET      ; a2
	const ACCELGOR     ; a3
	const MANKEY       ; a4
	const PRIMEAPE     ; a5
	const ANNIHILAPE   ; a6
	const FERROSEED    ; a7
	const FERROTHORN   ; a8
	const HERACROSS    ; a9
	const BUDEW        ; aa
	const ROSELIA      ; ab
	const ROSERADE     ; ac
	const ABRA         ; ad
	const KADABRA      ; ae
	const ALAKAZAM     ; af
	const MEOWTH       ; b0
	const PERSIAN      ; b1
	const SNUBBULL     ; b2
	const GRANBULL     ; b3
	const DROWZEE      ; b4
	const HYPNO        ; b5
	const MR__MIME     ; b6
	const VULPIX       ; b7
	const NINETALES    ; b8
	const VULPIX_A     ; b9
	const NINETALES_A  ; ba
	const BULBASAUR    ; bb
	const IVYSAUR      ; bc
	const VENUSAUR     ; bd
	const SUDOWOODO    ; be
	const KOFFING      ; bf
	const WEEZING      ; c0
	const GRIMER       ; c1
	const MUK          ; c2
	const MAGBY        ; c3
	const MAGMAR       ; c4
	const MAGMORTAR    ; c5
	const SABLEYE      ; c6
	const CHARMANDER   ; c7
	const CHARMELEON   ; c8
	const CHARIZARD    ; c9
	const MILTANK      ; ca
	const TAUROS       ; cb
	const TORCHIC      ; cc
	const COMBUSKEN    ; cd
	const BLAZIKEN     ; ce
	const LAPRAS       ; cf
	const SHELLDER     ; d0
	const CLOYSTER     ; d1
	const STARYU       ; d2
	const STARMIE      ; d3
	const VIKAVOLT     ; d4
	const ELEKID       ; d5
	const ELECTABUZZ   ; d6
	const ELECTIVIRE   ; d7
	const DUSKULL      ; d8
	const DUSCLOPS     ; d9
	const DUSKNOIR     ; da
	const MAGNEMITE    ; db
	const MAGNETON     ; dc
	const MAGNEZONE    ; dd
	const EELEKTROSS   ; de
	const SHUCKLE      ; df
	const CORSOLA      ; e0
	const CHINCHOU     ; e1
	const LANTURN      ; e2
	const TENTACOOL    ; e3
	const TENTACRUEL   ; e4
	const MAREANIE     ; e5
	const TOXAPEX      ; e6
	const HORSEA       ; e7
	const SEADRA       ; e8
	const KINGDRA      ; e9
	const DHELMISE     ; ea
	const DRAGALGE     ; eb
	const CLEFFA       ; ec
	const CLEFAIRY     ; ed
	const CLEFABLE     ; ee
	const SOLROCK      ; ef
	const LUNATONE     ; f0
	const ROGGENROLA   ; f1
	const BOLDORE      ; f2
	const GIGALITH     ; f3
	const SQUIRTLE     ; f4
	const WARTORTLE    ; f5
	const BLASTOISE    ; f6
	const MURKROW      ; f7
	const HONCHKROW    ; f8
	const NATU         ; f9
	const XATU         ; fa
	const MUDKIP       ; fb
	const MARSHTOMP    ; fc
	const SWAMPERT     ; fd
	const HOPPIP       ; fe
	const SKIPLOOM     ; ff
	const JUMPLUFF     ; 100
	const SNOVER       ; 101
	const ABOMASNOW    ; 102
	const TREECKO      ; 103
	const GROVYLE      ; 104
	const SCEPTILE     ; 105
	const DELIBIRD     ; 106
	const SMOOCHUM     ; 107
	const JYNX         ; 108
	const SNORUNT      ; 109
	const GLALIE       ; 10a
	const FROSLASS     ; 10b
	const SWINUB       ; 10c
	const PILOSWINE    ; 10d
	const MAMOSWINE    ; 10e

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10f
	const WEAVILE      ; 110
	const SNEASEL_H    ; 111
	const SNEASLER     ; 112
	const CRABOMINABLE ; 113
	const DONDOZO      ; 114
	const CYCLIZAR     ; 115
	const SKARMORY     ; 116
	const TORTERRA     ; 117
	const LITWICK      ; 118
	const LAMPENT      ; 119
	const CHANDELURE   ; 11a
	const MIMIKYU      ; 11b
	const DIGLETT_A    ; 11c
	const DUGTRIO_A    ; 11d
	const GEODUDE_A    ; 11e
	const GRAVELER_A   ; 11f
	const GOLEM_A      ; 120
	const VOLTORB_H    ; 121
	const ELECTRODE_H  ; 122
	const GROWLITHE_H  ; 123
	const ARCANINE_H   ; 124
	const EXEGGCUTE    ; 125
	const EXEGGUTOR    ; 126
	const NIDORAN_F    ; 127
	const NIDORINA     ; 128
	const NIDOQUEEN    ; 129
	const NIDORAN_M    ; 12a
	const NIDORINO     ; 12b
	const NIDOKING     ; 12c
	const RIOLU        ; 12d
	const LUCARIO      ; 12e
	const ARON         ; 12f
	const LAIRON       ; 130
	const AGGRON       ; 131
	const AEGISLASH    ; 132
	const MISDREAVUS   ; 133
	const MISMAGIUS    ; 134
	const HAPPINY      ; 135
	const CHANSEY      ; 136
	const BLISSEY      ; 137
	const ROWLET       ; 138
	const DARTRIX      ; 139
	const DECIDUEYE    ; 13a
	const LITTEN       ; 13b
	const TORRACAT     ; 13c
	const INCINEROAR   ; 13d
	const POPPLIO      ; 13e
	const BRIONNE      ; 13f
	const PRIMARINA    ; 140
	const EXPLOUD      ; 141
	const MUNCHLAX     ; 142
	const SNORLAX      ; 143
	const AXEW         ; 144
	const FRAXURE      ; 145
	const HAXORUS      ; 146
	const DRATINI      ; 147
	const DRAGONAIR    ; 148
	const DRAGONITE    ; 149
	const LARVITAR     ; 14a
	const PUPITAR      ; 14b
	const TYRANITAR    ; 14c
	const BAGON        ; 14d
	const SHELGON      ; 14e
	const SALAMENCE    ; 14f
	const BELDUM       ; 150
	const METANG       ; 151
	const METAGROSS    ; 152
	const DEINO        ; 153
	const ZWEILOUS     ; 154
	const HYDREIGON    ; 155
	const GOODRA       ; 156
	const DREEPY       ; 157
	const DRAKLOAK     ; 158
	const DRAGAPULT    ; 159
	const BAXCALIBUR   ; 15a
	const PORYGON      ; 15b
	const PORYGON2     ; 15c
	const PORYGONZ     ; 15d
	const OMANYTE      ; 15e
	const OMASTAR      ; 15f
	const LILEEP       ; 160
	const CRADILY      ; 161
	const AERODACTYL   ; 162
	const DURALUDON    ; 163
	const ROTOM        ; 164
	const ABSOL        ; 165
	const GHOLDENGO    ; 166
	const VOLCANION    ; 167
	const DARKRAI      ; 168
	const MELMETAL     ; 169
	const ARTICUNO     ; 16a
	const ZAPDOS       ; 16b
	const MOLTRES      ; 16c
	const LUGIA        ; 16d
	const RAIKOU       ; 16e
	const ENTEI        ; 16f
	const SUICUNE      ; 170
	const HO_OH        ; 171
	const LATIAS       ; 172
	const LATIOS       ; 173
	const KYOGRE       ; 174
	const GROUDON      ; 175
	const RAYQUAZA     ; 176
	const REGIROCK     ; 177
	const REGICE       ; 178
	const REGISTEEL    ; 179
	const REGIELEKI    ; 17a
	const REGIDRAGO    ; 17b
	const REGIGIGAS    ; 17c
	const UNOWN        ; 17d
	const NOWN         ; 17e
	const JIRACHI      ; 17f
	const CELEBI       ; 180
	const DITTO        ; 181
	const MEW          ; 182
	const MEWTWO       ; 183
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
