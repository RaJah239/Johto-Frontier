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

	; second 136 pokemon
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
	const CLEFFA       ; f5
	const CLEFAIRY     ; f6
	const CLEFABLE     ; f7
	const SOLROCK      ; f8
	const LUNATONE     ; f9
	const ROGGENROLA   ; fa
	const BOLDORE      ; fb
	const GIGALITH     ; fc
	const SQUIRTLE     ; fd
	const WARTORTLE    ; fe
	const BLASTOISE    ; ff
	const MURKROW      ; 100
	const HONCHKROW    ; 101
	const NATU         ; 102
	const XATU         ; 103
	const MUDKIP       ; 104
	const MARSHTOMP    ; 105
	const SWAMPERT     ; 106
	const HOPPIP       ; 107
	const SKIPLOOM     ; 108
	const JUMPLUFF     ; 109
	const SNOVER       ; 10a
	const ABOMASNOW    ; 10b
	const TREECKO      ; 10c
	const GROVYLE      ; 10d
	const SCEPTILE     ; 10e
	const DELIBIRD     ; 10f
	const SMOOCHUM     ; 110
	const JYNX         ; 111
	const SNORUNT      ; 112
	const GLALIE       ; 113
	const FROSLASS     ; 114
	const SWINUB       ; 115
	const PILOSWINE    ; 116
	const MAMOSWINE    ; 117

	; third 117 pokemon
DEF FRAMES_3_POKEMON EQU const_value
	const SNEASEL      ; 118
	const WEAVILE      ; 119
	const SNEASEL_H    ; 11a
	const SNEASLER     ; 11b
	const CRABOMINABLE ; 11c
	const DONDOZO      ; 11d
	const CYCLIZAR     ; 11e
	const SKARMORY     ; 11f
	const TORTERRA     ; 120
	const LITWICK      ; 121
	const LAMPENT      ; 122
	const CHANDELURE   ; 123
	const MIMIKYU      ; 124
	const DIGLETT_A    ; 125
	const DUGTRIO_A    ; 126
	const GEODUDE_A    ; 127
	const GRAVELER_A   ; 128
	const GOLEM_A      ; 129
	const VOLTORB_H    ; 12a
	const ELECTRODE_H  ; 12b
	const GROWLITHE_H  ; 12c
	const ARCANINE_H   ; 12d
	const EXEGGCUTE    ; 12e
	const EXEGGUTOR    ; 12f
	const NIDORAN_F    ; 130
	const NIDORINA     ; 131
	const NIDOQUEEN    ; 132
	const NIDORAN_M    ; 133
	const NIDORINO     ; 134
	const NIDOKING     ; 135
	const RIOLU        ; 136
	const LUCARIO      ; 137
	const ARON         ; 138
	const LAIRON       ; 139
	const AGGRON       ; 13a
	const AEGISLASH    ; 13b
	const MISDREAVUS   ; 13c
	const MISMAGIUS    ; 13d
	const HAPPINY      ; 13e
	const CHANSEY      ; 13f
	const BLISSEY      ; 140
	const ROWLET       ; 141
	const DARTRIX      ; 142
	const DECIDUEYE    ; 143
	const LITTEN       ; 144
	const TORRACAT     ; 145
	const INCINEROAR   ; 146
	const POPPLIO      ; 147
	const BRIONNE      ; 148
	const PRIMARINA    ; 149
	const EXPLOUD      ; 14a
	const MUNCHLAX     ; 14b
	const SNORLAX      ; 14c
	const AXEW         ; 14d
	const FRAXURE      ; 14e
	const HAXORUS      ; 14f
	const DRATINI      ; 150
	const DRAGONAIR    ; 151
	const DRAGONITE    ; 152
	const LARVITAR     ; 153
	const PUPITAR      ; 154
	const TYRANITAR    ; 155
	const BAGON        ; 156
	const SHELGON      ; 157
	const SALAMENCE    ; 158
	const BELDUM       ; 159
	const METANG       ; 15a
	const METAGROSS    ; 15b
	const DEINO        ; 15c
	const ZWEILOUS     ; 15d
	const HYDREIGON    ; 15e
	const GOODRA       ; 15f
	const DREEPY       ; 160
	const DRAKLOAK     ; 161
	const DRAGAPULT    ; 162
	const BAXCALIBUR   ; 163
	const PORYGON      ; 164
	const PORYGON2     ; 165
	const PORYGONZ     ; 166
	const OMANYTE      ; 167
	const OMASTAR      ; 168
	const LILEEP       ; 169
	const CRADILY      ; 16a
	const AERODACTYL   ; 16b
	const DURALUDON    ; 16c
	const ROTOM        ; 16d
	const ABSOL        ; 16e
	const GHOLDENGO    ; 16f
	const VOLCANION    ; 170
	const DARKRAI      ; 171
	const MELMETAL     ; 172
	const ARTICUNO     ; 173
	const ZAPDOS       ; 174
	const MOLTRES      ; 175
	const LUGIA        ; 176
	const RAIKOU       ; 177
	const ENTEI        ; 178
	const SUICUNE      ; 179
	const HO_OH        ; 17a
	const LATIAS       ; 17b
	const LATIOS       ; 17c
	const KYOGRE       ; 17d
	const GROUDON      ; 17e
	const RAYQUAZA     ; 17f
	const REGIROCK     ; 180
	const REGICE       ; 181
	const REGISTEEL    ; 182
	const REGIELEKI    ; 183
	const REGIDRAGO    ; 184
	const REGIGIGAS    ; 185
	const UNOWN        ; 186
	const NOWN         ; 187
	const JIRACHI      ; 188
	const CELEBI       ; 189
	const DITTO        ; 18a
	const MEW          ; 18b
	const MEWTWO       ; 18c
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
