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

	; second 131 pokemon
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
	const SNUBBULL     ; b6
	const GRANBULL     ; b7
	const DROWZEE      ; b8
	const HYPNO        ; b9
	const MR__MIME     ; ba
	const VULPIX       ; bb
	const NINETALES    ; bc
	const VULPIX_A     ; bd
	const NINETALES_A  ; be
	const BULBASAUR    ; bf
	const IVYSAUR      ; c0
	const VENUSAUR     ; c1
	const SUDOWOODO    ; c2
	const KOFFING      ; c3
	const WEEZING      ; c4
	const GRIMER       ; c5
	const MUK          ; c6
	const MAGBY        ; c7
	const MAGMAR       ; c8
	const MAGMORTAR    ; c9
	const SABLEYE      ; ca
	const CHARMANDER   ; cb
	const CHARMELEON   ; cc
	const CHARIZARD    ; cd
	const MILTANK      ; ce
	const TAUROS       ; cf
	const TORCHIC      ; d0
	const COMBUSKEN    ; d1
	const BLAZIKEN     ; d2
	const LAPRAS       ; d3
	const SHELLDER     ; d4
	const CLOYSTER     ; d5
	const STARYU       ; d6
	const STARMIE      ; d7
	const VIKAVOLT     ; d8
	const ELEKID       ; d9
	const ELECTABUZZ   ; da
	const ELECTIVIRE   ; db
	const DUSKULL      ; dc
	const DUSCLOPS     ; dd
	const DUSKNOIR     ; de
	const MAGNEMITE    ; df
	const MAGNETON     ; e0
	const MAGNEZONE    ; e1
	const EELEKTROSS   ; e2
	const SHUCKLE      ; e3
	const CORSOLA      ; e4
	const CHINCHOU     ; e5
	const LANTURN      ; e6
	const TENTACOOL    ; e7
	const TENTACRUEL   ; e8
	const MAREANIE     ; e9
	const TOXAPEX      ; ea
	const HORSEA       ; eb
	const SEADRA       ; ec
	const KINGDRA      ; ed
	const DHELMISE     ; ee
	const DRAGALGE     ; ef
	const CLEFFA       ; f0
	const CLEFAIRY     ; f1
	const CLEFABLE     ; f2
	const SOLROCK      ; f3
	const LUNATONE     ; f4
	const ROGGENROLA   ; f5
	const BOLDORE      ; f6
	const GIGALITH     ; f7
	const SQUIRTLE     ; f8
	const WARTORTLE    ; f9
	const BLASTOISE    ; fa
	const MURKROW      ; fb
	const HONCHKROW    ; fc
	const NATU         ; fd
	const XATU         ; fe
	const MUDKIP       ; ff
	const MARSHTOMP    ; 100
	const SWAMPERT     ; 101
	const HOPPIP       ; 102
	const SKIPLOOM     ; 103
	const JUMPLUFF     ; 104
	const SNOVER       ; 105
	const ABOMASNOW    ; 106
	const TREECKO      ; 107
	const GROVYLE      ; 108
	const SCEPTILE     ; 109
	const DELIBIRD     ; 10a
	const SMOOCHUM     ; 10b
	const JYNX         ; 10c
	const SNORUNT      ; 10d
	const GLALIE       ; 10e
	const FROSLASS     ; 10f
	const SWINUB       ; 110
	const PILOSWINE    ; 111
	const MAMOSWINE    ; 112

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 113
	const WEAVILE      ; 114
	const SNEASEL_H    ; 115
	const SNEASLER     ; 116
	const CRABOMINABLE ; 117
	const DONDOZO      ; 118
	const CYCLIZAR     ; 119
	const SKARMORY     ; 11a
	const TORTERRA     ; 11b
	const LITWICK      ; 11c
	const LAMPENT      ; 11d
	const CHANDELURE   ; 11e
	const MIMIKYU      ; 11f
	const DIGLETT_A    ; 120
	const DUGTRIO_A    ; 121
	const GEODUDE_A    ; 122
	const GRAVELER_A   ; 123
	const GOLEM_A      ; 124
	const VOLTORB_H    ; 125
	const ELECTRODE_H  ; 126
	const GROWLITHE_H  ; 127
	const ARCANINE_H   ; 128
	const EXEGGCUTE    ; 129
	const EXEGGUTOR    ; 12a
	const NIDORAN_F    ; 12b
	const NIDORINA     ; 12c
	const NIDOQUEEN    ; 12d
	const NIDORAN_M    ; 12e
	const NIDORINO     ; 12f
	const NIDOKING     ; 130
	const RIOLU        ; 131
	const LUCARIO      ; 132
	const ARON         ; 133
	const LAIRON       ; 134
	const AGGRON       ; 135
	const AEGISLASH    ; 136
	const MISDREAVUS   ; 137
	const MISMAGIUS    ; 138
	const HAPPINY      ; 139
	const CHANSEY      ; 13a
	const BLISSEY      ; 13b
	const ROWLET       ; 13c
	const DARTRIX      ; 13d
	const DECIDUEYE    ; 13e
	const LITTEN       ; 13f
	const TORRACAT     ; 140
	const INCINEROAR   ; 141
	const POPPLIO      ; 142
	const BRIONNE      ; 143
	const PRIMARINA    ; 144
	const EXPLOUD      ; 145
	const MUNCHLAX     ; 146
	const SNORLAX      ; 147
	const AXEW         ; 148
	const FRAXURE      ; 149
	const HAXORUS      ; 14a
	const DRATINI      ; 14b
	const DRAGONAIR    ; 14c
	const DRAGONITE    ; 14d
	const LARVITAR     ; 14e
	const PUPITAR      ; 14f
	const TYRANITAR    ; 150
	const BAGON        ; 151
	const SHELGON      ; 152
	const SALAMENCE    ; 153
	const BELDUM       ; 154
	const METANG       ; 155
	const METAGROSS    ; 156
	const DEINO        ; 157
	const ZWEILOUS     ; 158
	const HYDREIGON    ; 159
	const GOODRA       ; 15a
	const DREEPY       ; 15b
	const DRAKLOAK     ; 15c
	const DRAGAPULT    ; 15d
	const BAXCALIBUR   ; 15e
	const PORYGON      ; 15f
	const PORYGON2     ; 160
	const PORYGONZ     ; 161
	const OMANYTE      ; 162
	const OMASTAR      ; 163
	const LILEEP       ; 164
	const CRADILY      ; 165
	const AERODACTYL   ; 166
	const DURALUDON    ; 167
	const ROTOM        ; 168
	const ABSOL        ; 169
	const GHOLDENGO    ; 16a
	const VOLCANION    ; 16b
	const DARKRAI      ; 16c
	const MELMETAL     ; 16d
	const ARTICUNO     ; 16e
	const ZAPDOS       ; 16f
	const MOLTRES      ; 170
	const LUGIA        ; 171
	const RAIKOU       ; 172
	const ENTEI        ; 173
	const SUICUNE      ; 174
	const HO_OH        ; 175
	const LATIAS       ; 176
	const LATIOS       ; 177
	const KYOGRE       ; 178
	const GROUDON      ; 179
	const RAYQUAZA     ; 17a
	const REGIROCK     ; 17b
	const REGICE       ; 17c
	const REGISTEEL    ; 17d
	const REGIELEKI    ; 17e
	const REGIDRAGO    ; 17f
	const REGIGIGAS    ; 180
	const UNOWN        ; 181
	const NOWN         ; 182
	const JIRACHI      ; 183
	const CELEBI       ; 184
	const DITTO        ; 185
	const MEW          ; 186
	const MEWTWO       ; 187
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
