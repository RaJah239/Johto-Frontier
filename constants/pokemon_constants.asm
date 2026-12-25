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

	; first 138 pokemon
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
	const ONIX         ; 81
	const STEELIX      ; 82
	const SPEAROW      ; 83
	const FEAROW       ; 84
	const DODUO        ; 85
	const DODRIO       ; 86
	const PONYTA       ; 87
	const RAPIDASH     ; 88
	const PONYTA_G     ; 89
	const RAPIDASH_G   ; 8a

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8b
	const SLOWBRO      ; 8c
	const SLOWKING     ; 8d
	const SLOWPOKE_G   ; 8e
	const SLOWBRO_G    ; 8f
	const SLOWKING_G   ; 90
	const SHROOMISH    ; 91
	const BRELOOM      ; 92
	const TANGELA      ; 93
	const TANGROWTH    ; 94
	const FOONGUS      ; 95
	const AMOONGUSS    ; 96
	const VENIPEDE     ; 97
	const WHIRLIPEDE   ; 98
	const SCOLIPEDE    ; 99
	const LARVESTA     ; 9a
	const VOLCARONA    ; 9b
	const SCYTHER      ; 9c
	const SCIZOR       ; 9d
	const KLEAVOR      ; 9e
	const KARRABLAST   ; 9f
	const ESCAVALIER   ; a0
	const SHELMET      ; a1
	const ACCELGOR     ; a2
	const MANKEY       ; a3
	const PRIMEAPE     ; a4
	const ANNIHILAPE   ; a5
	const FERROSEED    ; a6
	const FERROTHORN   ; a7
	const HERACROSS    ; a8
	const BUDEW        ; a9
	const ROSELIA      ; aa
	const ROSERADE     ; ab
	const ABRA         ; ac
	const KADABRA      ; ad
	const ALAKAZAM     ; ae
	const MEOWTH       ; af
	const PERSIAN      ; b0
	const SNUBBULL     ; b1
	const GRANBULL     ; b2
	const DROWZEE      ; b3
	const HYPNO        ; b4
	const MR__MIME     ; b5
	const VULPIX       ; b6
	const NINETALES    ; b7
	const VULPIX_A     ; b8
	const NINETALES_A  ; b9
	const BULBASAUR    ; ba
	const IVYSAUR      ; bb
	const VENUSAUR     ; bc
	const SUDOWOODO    ; bd
	const KOFFING      ; be
	const WEEZING      ; bf
	const GRIMER       ; c0
	const MUK          ; c1
	const MAGBY        ; c2
	const MAGMAR       ; c3
	const MAGMORTAR    ; c4
	const SABLEYE      ; c5
	const CHARMANDER   ; c6
	const CHARMELEON   ; c7
	const CHARIZARD    ; c8
	const MILTANK      ; c9
	const TAUROS       ; ca
	const TORCHIC      ; cb
	const COMBUSKEN    ; cc
	const BLAZIKEN     ; cd
	const LAPRAS       ; ce
	const SHELLDER     ; cf
	const CLOYSTER     ; d0
	const STARYU       ; d1
	const STARMIE      ; d2
	const VIKAVOLT     ; d3
	const ELEKID       ; d4
	const ELECTABUZZ   ; d5
	const ELECTIVIRE   ; d6
	const DUSKULL      ; d7
	const DUSCLOPS     ; d8
	const DUSKNOIR     ; d9
	const MAGNEMITE    ; da
	const MAGNETON     ; db
	const MAGNEZONE    ; dc
	const EELEKTROSS   ; dd
	const SHUCKLE      ; de
	const CORSOLA      ; df
	const CHINCHOU     ; e0
	const LANTURN      ; e1
	const TENTACOOL    ; e2
	const TENTACRUEL   ; e3
	const MAREANIE     ; e4
	const TOXAPEX      ; e5
	const HORSEA       ; e6
	const SEADRA       ; e7
	const KINGDRA      ; e8
	const DHELMISE     ; e9
	const DRAGALGE     ; ea
	const CLEFFA       ; eb
	const CLEFAIRY     ; ec
	const CLEFABLE     ; ed
	const SOLROCK      ; ee
	const LUNATONE     ; ef
	const ROGGENROLA   ; f0
	const BOLDORE      ; f1
	const GIGALITH     ; f2
	const SQUIRTLE     ; f3
	const WARTORTLE    ; f4
	const BLASTOISE    ; f5
	const MURKROW      ; f6
	const HONCHKROW    ; f7
	const NATU         ; f8
	const XATU         ; f9
	const MUDKIP       ; fa
	const MARSHTOMP    ; fb
	const SWAMPERT     ; fc
	const HOPPIP       ; fd
	const SKIPLOOM     ; fe
	const JUMPLUFF     ; ff
	const SNOVER       ; 100
	const ABOMASNOW    ; 101
	const TREECKO      ; 102
	const GROVYLE      ; 103
	const SCEPTILE     ; 104
	const DELIBIRD     ; 105
	const SMOOCHUM     ; 106
	const JYNX         ; 107
	const SNORUNT      ; 108
	const GLALIE       ; 109
	const FROSLASS     ; 10a
	const SWINUB       ; 10b
	const PILOSWINE    ; 10c
	const MAMOSWINE    ; 10d

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10e
	const WEAVILE      ; 10f
	const SNEASEL_H    ; 110
	const SNEASLER     ; 111
	const CRABOMINABLE ; 112
	const DONDOZO      ; 113
	const CYCLIZAR     ; 114
	const SKARMORY     ; 115
	const TORTERRA     ; 116
	const LITWICK      ; 117
	const LAMPENT      ; 118
	const CHANDELURE   ; 119
	const MIMIKYU      ; 11a
	const DIGLETT_A    ; 11b
	const DUGTRIO_A    ; 11c
	const GEODUDE_A    ; 11d
	const GRAVELER_A   ; 11e
	const GOLEM_A      ; 11f
	const VOLTORB_H    ; 120
	const ELECTRODE_H  ; 121
	const GROWLITHE_H  ; 122
	const ARCANINE_H   ; 123
	const EXEGGCUTE    ; 124
	const EXEGGUTOR    ; 125
	const NIDORAN_F    ; 126
	const NIDORINA     ; 127
	const NIDOQUEEN    ; 128
	const NIDORAN_M    ; 129
	const NIDORINO     ; 12a
	const NIDOKING     ; 12b
	const RIOLU        ; 12c
	const LUCARIO      ; 12d
	const ARON         ; 12e
	const LAIRON       ; 12f
	const AGGRON       ; 130
	const AEGISLASH    ; 131
	const MISDREAVUS   ; 132
	const MISMAGIUS    ; 133
	const HAPPINY      ; 134
	const CHANSEY      ; 135
	const BLISSEY      ; 136
	const ROWLET       ; 137
	const DARTRIX      ; 138
	const DECIDUEYE    ; 139
	const LITTEN       ; 13a
	const TORRACAT     ; 13b
	const INCINEROAR   ; 13c
	const POPPLIO      ; 13d
	const BRIONNE      ; 13e
	const PRIMARINA    ; 13f
	const EXPLOUD      ; 140
	const MUNCHLAX     ; 141
	const SNORLAX      ; 142
	const AXEW         ; 143
	const FRAXURE      ; 144
	const HAXORUS      ; 145
	const DRATINI      ; 146
	const DRAGONAIR    ; 147
	const DRAGONITE    ; 148
	const LARVITAR     ; 149
	const PUPITAR      ; 14a
	const TYRANITAR    ; 14b
	const BAGON        ; 14c
	const SHELGON      ; 14d
	const SALAMENCE    ; 14e
	const BELDUM       ; 14f
	const METANG       ; 150
	const METAGROSS    ; 151
	const DEINO        ; 152
	const ZWEILOUS     ; 153
	const HYDREIGON    ; 154
	const GOODRA       ; 155
	const DREEPY       ; 156
	const DRAKLOAK     ; 157
	const DRAGAPULT    ; 158
	const BAXCALIBUR   ; 159
	const PORYGON      ; 15a
	const PORYGON2     ; 15b
	const PORYGONZ     ; 15c
	const OMANYTE      ; 15d
	const OMASTAR      ; 15e
	const LILEEP       ; 15f
	const CRADILY      ; 160
	const AERODACTYL   ; 161
	const DURALUDON    ; 162
	const ROTOM        ; 163
	const ABSOL        ; 164
	const GHOLDENGO    ; 165
	const VOLCANION    ; 166
	const DARKRAI      ; 167
	const MELMETAL     ; 168
	const ARTICUNO     ; 169
	const ZAPDOS       ; 16a
	const MOLTRES      ; 16b
	const LUGIA        ; 16c
	const RAIKOU       ; 16d
	const ENTEI        ; 16e
	const SUICUNE      ; 16f
	const HO_OH        ; 170
	const LATIAS       ; 171
	const LATIOS       ; 172
	const KYOGRE       ; 173
	const GROUDON      ; 174
	const RAYQUAZA     ; 175
	const REGIROCK     ; 176
	const REGICE       ; 177
	const REGISTEEL    ; 178
	const REGIELEKI    ; 179
	const REGIDRAGO    ; 17a
	const REGIGIGAS    ; 17b
	const UNOWN        ; 17c
	const NOWN         ; 17d
	const JIRACHI      ; 17e
	const CELEBI       ; 17f
	const DITTO        ; 180
	const MEW          ; 181
	const MEWTWO       ; 182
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
