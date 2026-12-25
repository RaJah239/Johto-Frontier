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

	; first 140 pokemon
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
	const VIBRAVA      ; 81
	const FLYGON       ; 82
	const ONIX         ; 83
	const STEELIX      ; 84
	const SPEAROW      ; 85
	const FEAROW       ; 86
	const DODUO        ; 87
	const DODRIO       ; 88
	const PONYTA       ; 89
	const RAPIDASH     ; 8a
	const PONYTA_G     ; 8b
	const RAPIDASH_G   ; 8c

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8d
	const SLOWBRO      ; 8e
	const SLOWKING     ; 8f
	const SLOWPOKE_G   ; 90
	const SLOWBRO_G    ; 91
	const SLOWKING_G   ; 92
	const SHROOMISH    ; 93
	const BRELOOM      ; 94
	const TANGELA      ; 95
	const TANGROWTH    ; 96
	const FOONGUS      ; 97
	const AMOONGUSS    ; 98
	const VENIPEDE     ; 99
	const WHIRLIPEDE   ; 9a
	const SCOLIPEDE    ; 9b
	const LARVESTA     ; 9c
	const VOLCARONA    ; 9d
	const SCYTHER      ; 9e
	const SCIZOR       ; 9f
	const KLEAVOR      ; a0
	const KARRABLAST   ; a1
	const ESCAVALIER   ; a2
	const SHELMET      ; a3
	const ACCELGOR     ; a4
	const MANKEY       ; a5
	const PRIMEAPE     ; a6
	const ANNIHILAPE   ; a7
	const FERROSEED    ; a8
	const FERROTHORN   ; a9
	const HERACROSS    ; aa
	const BUDEW        ; ab
	const ROSELIA      ; ac
	const ROSERADE     ; ad
	const ABRA         ; ae
	const KADABRA      ; af
	const ALAKAZAM     ; b0
	const MEOWTH       ; b1
	const PERSIAN      ; b2
	const SNUBBULL     ; b3
	const GRANBULL     ; b4
	const DROWZEE      ; b5
	const HYPNO        ; b6
	const MR__MIME     ; b7
	const VULPIX       ; b8
	const NINETALES    ; b9
	const VULPIX_A     ; ba
	const NINETALES_A  ; bb
	const BULBASAUR    ; bc
	const IVYSAUR      ; bd
	const VENUSAUR     ; be
	const SUDOWOODO    ; bf
	const KOFFING      ; c0
	const WEEZING      ; c1
	const GRIMER       ; c2
	const MUK          ; c3
	const MAGBY        ; c4
	const MAGMAR       ; c5
	const MAGMORTAR    ; c6
	const SABLEYE      ; c7
	const CHARMANDER   ; c8
	const CHARMELEON   ; c9
	const CHARIZARD    ; ca
	const MILTANK      ; cb
	const TAUROS       ; cc
	const TORCHIC      ; cd
	const COMBUSKEN    ; ce
	const BLAZIKEN     ; cf
	const LAPRAS       ; d0
	const SHELLDER     ; d1
	const CLOYSTER     ; d2
	const STARYU       ; d3
	const STARMIE      ; d4
	const VIKAVOLT     ; d5
	const ELEKID       ; d6
	const ELECTABUZZ   ; d7
	const ELECTIVIRE   ; d8
	const DUSKULL      ; d9
	const DUSCLOPS     ; da
	const DUSKNOIR     ; db
	const MAGNEMITE    ; dc
	const MAGNETON     ; dd
	const MAGNEZONE    ; de
	const EELEKTROSS   ; df
	const SHUCKLE      ; e0
	const CORSOLA      ; e1
	const CHINCHOU     ; e2
	const LANTURN      ; e3
	const TENTACOOL    ; e4
	const TENTACRUEL   ; e5
	const MAREANIE     ; e6
	const TOXAPEX      ; e7
	const HORSEA       ; e8
	const SEADRA       ; e9
	const KINGDRA      ; ea
	const DHELMISE     ; eb
	const DRAGALGE     ; ec
	const CLEFFA       ; ed
	const CLEFAIRY     ; ee
	const CLEFABLE     ; ef
	const SOLROCK      ; f0
	const LUNATONE     ; f1
	const ROGGENROLA   ; f2
	const BOLDORE      ; f3
	const GIGALITH     ; f4
	const SQUIRTLE     ; f5
	const WARTORTLE    ; f6
	const BLASTOISE    ; f7
	const MURKROW      ; f8
	const HONCHKROW    ; f9
	const NATU         ; fa
	const XATU         ; fb
	const MUDKIP       ; fc
	const MARSHTOMP    ; fd
	const SWAMPERT     ; fe
	const HOPPIP       ; ff
	const SKIPLOOM     ; 100
	const JUMPLUFF     ; 101
	const SNOVER       ; 102
	const ABOMASNOW    ; 103
	const TREECKO      ; 104
	const GROVYLE      ; 105
	const SCEPTILE     ; 106
	const DELIBIRD     ; 107
	const SMOOCHUM     ; 108
	const JYNX         ; 109
	const SNORUNT      ; 10a
	const GLALIE       ; 10b
	const FROSLASS     ; 10c
	const SWINUB       ; 10d
	const PILOSWINE    ; 10e
	const MAMOSWINE    ; 10f

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 110
	const WEAVILE      ; 111
	const SNEASEL_H    ; 112
	const SNEASLER     ; 113
	const CRABOMINABLE ; 114
	const DONDOZO      ; 115
	const CYCLIZAR     ; 116
	const SKARMORY     ; 117
	const TORTERRA     ; 118
	const LITWICK      ; 119
	const LAMPENT      ; 11a
	const CHANDELURE   ; 11b
	const MIMIKYU      ; 11c
	const DIGLETT_A    ; 11d
	const DUGTRIO_A    ; 11e
	const GEODUDE_A    ; 11f
	const GRAVELER_A   ; 120
	const GOLEM_A      ; 121
	const VOLTORB_H    ; 122
	const ELECTRODE_H  ; 123
	const GROWLITHE_H  ; 124
	const ARCANINE_H   ; 125
	const EXEGGCUTE    ; 126
	const EXEGGUTOR    ; 127
	const NIDORAN_F    ; 128
	const NIDORINA     ; 129
	const NIDOQUEEN    ; 12a
	const NIDORAN_M    ; 12b
	const NIDORINO     ; 12c
	const NIDOKING     ; 12d
	const RIOLU        ; 12e
	const LUCARIO      ; 12f
	const ARON         ; 130
	const LAIRON       ; 131
	const AGGRON       ; 132
	const AEGISLASH    ; 133
	const MISDREAVUS   ; 134
	const MISMAGIUS    ; 135
	const HAPPINY      ; 136
	const CHANSEY      ; 137
	const BLISSEY      ; 138
	const ROWLET       ; 139
	const DARTRIX      ; 13a
	const DECIDUEYE    ; 13b
	const LITTEN       ; 13c
	const TORRACAT     ; 13d
	const INCINEROAR   ; 13e
	const POPPLIO      ; 13f
	const BRIONNE      ; 140
	const PRIMARINA    ; 141
	const EXPLOUD      ; 142
	const MUNCHLAX     ; 143
	const SNORLAX      ; 144
	const AXEW         ; 145
	const FRAXURE      ; 146
	const HAXORUS      ; 147
	const DRATINI      ; 148
	const DRAGONAIR    ; 149
	const DRAGONITE    ; 14a
	const LARVITAR     ; 14b
	const PUPITAR      ; 14c
	const TYRANITAR    ; 14d
	const BAGON        ; 14e
	const SHELGON      ; 14f
	const SALAMENCE    ; 150
	const BELDUM       ; 151
	const METANG       ; 152
	const METAGROSS    ; 153
	const DEINO        ; 154
	const ZWEILOUS     ; 155
	const HYDREIGON    ; 156
	const GOODRA       ; 157
	const DREEPY       ; 158
	const DRAKLOAK     ; 159
	const DRAGAPULT    ; 15a
	const BAXCALIBUR   ; 15b
	const PORYGON      ; 15c
	const PORYGON2     ; 15d
	const PORYGONZ     ; 15e
	const OMANYTE      ; 15f
	const OMASTAR      ; 160
	const LILEEP       ; 161
	const CRADILY      ; 162
	const AERODACTYL   ; 163
	const DURALUDON    ; 164
	const ROTOM        ; 165
	const ABSOL        ; 166
	const GHOLDENGO    ; 167
	const VOLCANION    ; 168
	const DARKRAI      ; 169
	const MELMETAL     ; 16a
	const ARTICUNO     ; 16b
	const ZAPDOS       ; 16c
	const MOLTRES      ; 16d
	const LUGIA        ; 16e
	const RAIKOU       ; 16f
	const ENTEI        ; 170
	const SUICUNE      ; 171
	const HO_OH        ; 172
	const LATIAS       ; 173
	const LATIOS       ; 174
	const KYOGRE       ; 175
	const GROUDON      ; 176
	const RAYQUAZA     ; 177
	const REGIROCK     ; 178
	const REGICE       ; 179
	const REGISTEEL    ; 17a
	const REGIELEKI    ; 17b
	const REGIDRAGO    ; 17c
	const REGIGIGAS    ; 17d
	const UNOWN        ; 17e
	const NOWN         ; 17f
	const JIRACHI      ; 180
	const CELEBI       ; 181
	const DITTO        ; 182
	const MEW          ; 183
	const MEWTWO       ; 184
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
