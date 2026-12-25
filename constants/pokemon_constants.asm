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

	; first 137 pokemon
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
	const WAILORD      ; 77
	const GLIGAR       ; 78
	const GLISCOR      ; 79
	const MACHOP       ; 7a
	const MACHOKE      ; 7b
	const MACHAMP      ; 7c
	const GIBLE        ; 7d
	const GABITE       ; 7e
	const GARCHOMP     ; 7f
	const ONIX         ; 80
	const STEELIX      ; 81
	const SPEAROW      ; 82
	const FEAROW       ; 83
	const DODUO        ; 84
	const DODRIO       ; 85
	const PONYTA       ; 86
	const RAPIDASH     ; 87
	const PONYTA_G     ; 88
	const RAPIDASH_G   ; 89

	; second 131 pokemon
DEF JOHTO_POKEMON EQU const_value
	const SLOWPOKE     ; 8a
	const SLOWBRO      ; 8b
	const SLOWKING     ; 8c
	const SLOWPOKE_G   ; 8d
	const SLOWBRO_G    ; 8e
	const SLOWKING_G   ; 8f
	const SHROOMISH    ; 90
	const BRELOOM      ; 91
	const TANGELA      ; 92
	const TANGROWTH    ; 93
	const FOONGUS      ; 94
	const AMOONGUSS    ; 95
	const VENIPEDE     ; 96
	const WHIRLIPEDE   ; 97
	const SCOLIPEDE    ; 98
	const LARVESTA     ; 99
	const VOLCARONA    ; 9a
	const SCYTHER      ; 9b
	const SCIZOR       ; 9c
	const KLEAVOR      ; 9d
	const KARRABLAST   ; 9e
	const ESCAVALIER   ; 9f
	const SHELMET      ; a0
	const ACCELGOR     ; a1
	const MANKEY       ; a2
	const PRIMEAPE     ; a3
	const ANNIHILAPE   ; a4
	const FERROSEED    ; a5
	const FERROTHORN   ; a6
	const HERACROSS    ; a7
	const BUDEW        ; a8
	const ROSELIA      ; a9
	const ROSERADE     ; aa
	const ABRA         ; ab
	const KADABRA      ; ac
	const ALAKAZAM     ; ad
	const MEOWTH       ; ae
	const PERSIAN      ; af
	const SNUBBULL     ; b0
	const GRANBULL     ; b1
	const DROWZEE      ; b2
	const HYPNO        ; b3
	const MR__MIME     ; b4
	const VULPIX       ; b5
	const NINETALES    ; b6
	const VULPIX_A     ; b7
	const NINETALES_A  ; b8
	const BULBASAUR    ; b9
	const IVYSAUR      ; ba
	const VENUSAUR     ; bb
	const SUDOWOODO    ; bc
	const KOFFING      ; bd
	const WEEZING      ; be
	const GRIMER       ; bf
	const MUK          ; c0
	const MAGBY        ; c1
	const MAGMAR       ; c2
	const MAGMORTAR    ; c3
	const SABLEYE      ; c4
	const CHARMANDER   ; c5
	const CHARMELEON   ; c6
	const CHARIZARD    ; c7
	const MILTANK      ; c8
	const TAUROS       ; c9
	const TORCHIC      ; ca
	const COMBUSKEN    ; cb
	const BLAZIKEN     ; cc
	const LAPRAS       ; cd
	const SHELLDER     ; ce
	const CLOYSTER     ; cf
	const STARYU       ; d0
	const STARMIE      ; d1
	const VIKAVOLT     ; d2
	const ELEKID       ; d3
	const ELECTABUZZ   ; d4
	const ELECTIVIRE   ; d5
	const DUSKULL      ; d6
	const DUSCLOPS     ; d7
	const DUSKNOIR     ; d8
	const MAGNEMITE    ; d9
	const MAGNETON     ; da
	const MAGNEZONE    ; db
	const EELEKTROSS   ; dc
	const SHUCKLE      ; dd
	const CORSOLA      ; de
	const CHINCHOU     ; df
	const LANTURN      ; e0
	const TENTACOOL    ; e1
	const TENTACRUEL   ; e2
	const MAREANIE     ; e3
	const TOXAPEX      ; e4
	const HORSEA       ; e5
	const SEADRA       ; e6
	const KINGDRA      ; e7
	const DHELMISE     ; e8
	const DRAGALGE     ; e9
	const CLEFFA       ; ea
	const CLEFAIRY     ; eb
	const CLEFABLE     ; ec
	const SOLROCK      ; ed
	const LUNATONE     ; ee
	const ROGGENROLA   ; ef
	const BOLDORE      ; f0
	const GIGALITH     ; f1
	const SQUIRTLE     ; f2
	const WARTORTLE    ; f3
	const BLASTOISE    ; f4
	const MURKROW      ; f5
	const HONCHKROW    ; f6
	const NATU         ; f7
	const XATU         ; f8
	const MUDKIP       ; f9
	const MARSHTOMP    ; fa
	const SWAMPERT     ; fb
	const HOPPIP       ; fc
	const SKIPLOOM     ; fd
	const JUMPLUFF     ; fe
	const SNOVER       ; ff
	const ABOMASNOW    ; 100
	const TREECKO      ; 101
	const GROVYLE      ; 102
	const SCEPTILE     ; 103
	const DELIBIRD     ; 104
	const SMOOCHUM     ; 105
	const JYNX         ; 106
	const SNORUNT      ; 107
	const GLALIE       ; 108
	const FROSLASS     ; 109
	const SWINUB       ; 10a
	const PILOSWINE    ; 10b
	const MAMOSWINE    ; 10c

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 10d
	const WEAVILE      ; 10e
	const SNEASEL_H    ; 10f
	const SNEASLER     ; 110
	const CRABOMINABLE ; 111
	const DONDOZO      ; 112
	const CYCLIZAR     ; 113
	const SKARMORY     ; 114
	const TORTERRA     ; 115
	const LITWICK      ; 116
	const LAMPENT      ; 117
	const CHANDELURE   ; 118
	const MIMIKYU      ; 119
	const DIGLETT_A    ; 11a
	const DUGTRIO_A    ; 11b
	const GEODUDE_A    ; 11c
	const GRAVELER_A   ; 11d
	const GOLEM_A      ; 11e
	const VOLTORB_H    ; 11f
	const ELECTRODE_H  ; 120
	const GROWLITHE_H  ; 121
	const ARCANINE_H   ; 122
	const EXEGGCUTE    ; 123
	const EXEGGUTOR    ; 124
	const NIDORAN_F    ; 125
	const NIDORINA     ; 126
	const NIDOQUEEN    ; 127
	const NIDORAN_M    ; 128
	const NIDORINO     ; 129
	const NIDOKING     ; 12a
	const RIOLU        ; 12b
	const LUCARIO      ; 12c
	const ARON         ; 12d
	const LAIRON       ; 12e
	const AGGRON       ; 12f
	const AEGISLASH    ; 130
	const MISDREAVUS   ; 131
	const MISMAGIUS    ; 132
	const HAPPINY      ; 133
	const CHANSEY      ; 134
	const BLISSEY      ; 135
	const ROWLET       ; 136
	const DARTRIX      ; 137
	const DECIDUEYE    ; 138
	const LITTEN       ; 139
	const TORRACAT     ; 13a
	const INCINEROAR   ; 13b
	const POPPLIO      ; 13c
	const BRIONNE      ; 13d
	const PRIMARINA    ; 13e
	const EXPLOUD      ; 13f
	const MUNCHLAX     ; 140
	const SNORLAX      ; 141
	const AXEW         ; 142
	const FRAXURE      ; 143
	const HAXORUS      ; 144
	const DRATINI      ; 145
	const DRAGONAIR    ; 146
	const DRAGONITE    ; 147
	const LARVITAR     ; 148
	const PUPITAR      ; 149
	const TYRANITAR    ; 14a
	const BAGON        ; 14b
	const SHELGON      ; 14c
	const SALAMENCE    ; 14d
	const BELDUM       ; 14e
	const METANG       ; 14f
	const METAGROSS    ; 150
	const DEINO        ; 151
	const ZWEILOUS     ; 152
	const HYDREIGON    ; 153
	const GOODRA       ; 154
	const DREEPY       ; 155
	const DRAKLOAK     ; 156
	const DRAGAPULT    ; 157
	const BAXCALIBUR   ; 158
	const PORYGON      ; 159
	const PORYGON2     ; 15a
	const PORYGONZ     ; 15b
	const OMANYTE      ; 15c
	const OMASTAR      ; 15d
	const LILEEP       ; 15e
	const CRADILY      ; 15f
	const AERODACTYL   ; 160
	const DURALUDON    ; 161
	const ROTOM        ; 162
	const ABSOL        ; 163
	const GHOLDENGO    ; 164
	const VOLCANION    ; 165
	const DARKRAI      ; 166
	const MELMETAL     ; 167
	const ARTICUNO     ; 168
	const ZAPDOS       ; 169
	const MOLTRES      ; 16a
	const LUGIA        ; 16b
	const RAIKOU       ; 16c
	const ENTEI        ; 16d
	const SUICUNE      ; 16e
	const HO_OH        ; 16f
	const LATIAS       ; 170
	const LATIOS       ; 171
	const KYOGRE       ; 172
	const GROUDON      ; 173
	const RAYQUAZA     ; 174
	const REGIROCK     ; 175
	const REGICE       ; 176
	const REGISTEEL    ; 177
	const REGIELEKI    ; 178
	const REGIDRAGO    ; 179
	const REGIGIGAS    ; 17a
	const UNOWN        ; 17b
	const NOWN         ; 17c
	const JIRACHI      ; 17d
	const CELEBI       ; 17e
	const DITTO        ; 17f
	const MEW          ; 180
	const MEWTWO       ; 181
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
