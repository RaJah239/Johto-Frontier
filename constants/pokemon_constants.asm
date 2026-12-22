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
; - MonMenuIconPals (see data/pokemon/menu_icon_pals.asm)

	; first 151 pokemon
	const_def 1
	const QUILAVA      ; 1
	const TYPHLOSION   ; 2
	const CROCONAW     ; 3
	const FERALIGATR   ; 4
	const CHIKORITA    ; 5
	const BAYLEEF      ; 6
	const MEGANIUM     ; 7
	const TOGEPI       ; 8
	const TOGETIC      ; 9
	const TOGEKISS     ; a
	const PIKACHU      ; b
	const RAICHU       ; c
	const EEVEE        ; d
	const ESPEON       ; e
	const FLAREON      ; f
	const GLACEON      ; 10
	const JOLTEON      ; 11
	const LEAFEON      ; 12
	const SYLVEON      ; 13
	const UMBREON      ; 14
	const VAPOREON     ; 15
	const KIRLIA       ; 16
	const GARDEVOIR    ; 17
	const GALLADE      ; 18
	const WURMPLE      ; 19
	const SILCOON      ; 1a
	const BEAUTIFLY    ; 1b
	const CASCOON      ; 1c
	const DUSTOX       ; 1d
	const BUNEARY      ; 1e
	const LOPUNNY      ; 1f
	const JOLTIK       ; 20
	const GALVANTULA   ; 21
	const PIDGEY       ; 22
	const PIDGEOTTO    ; 23
	const PIDGEOT      ; 24
	const SPINARAK     ; 25
	const ARIADOS      ; 26
	const HOOTHOOT     ; 27
	const NOCTOWL      ; 28
	const ZUBAT        ; 29
	const GOLBAT       ; 2a
	const CROBAT       ; 2b
	const PHANPY       ; 2c
	const DONPHAN      ; 2d
	const BALTOY       ; 2e
	const CLAYDOL      ; 2f
	const BRONZOR      ; 30
	const BRONZONG     ; 31
	const BELLSPROUT   ; 32
	const WEEPINBELL   ; 33
	const VICTREEBEL   ; 34
	const FLAAFFY      ; 35
	const AMPHAROS     ; 36
	const MARILL       ; 37
	const AZUMARILL    ; 38
	const POLIWAG      ; 39
	const POLIWHIRL    ; 3a
	const POLIWRATH    ; 3b
	const POLITOED     ; 3c
	const DRILBUR      ; 3d
	const EXCADRILL    ; 3e
	const TEDDIURSA    ; 3f
	const URSARING     ; 40
	const URSALUNA     ; 41
	const URSALUNA_B   ; 42
	const MAWILE       ; 43
	const RHYHORN      ; 44
	const RHYDON       ; 45
	const RHYPERIOR    ; 46
	const DUOSION      ; 47
	const REUNICLUS    ; 48
	const GASTLY       ; 49
	const HAUNTER      ; 4a
	const GENGAR       ; 4b
	const SMEARGLE     ; 4c
	const COTTONEE     ; 4d
	const WHIMSICOTT   ; 4e
	const SWABLU       ; 4f
	const ALTARIA      ; 50
	const YANMA        ; 51
	const YANMEGA      ; 52
	const SKORUPI      ; 53
	const DRAPION      ; 54
	const WOOPER       ; 55
	const QUAGSIRE     ; 56
	const HOUNDOUR     ; 57
	const HOUNDOOM     ; 58
	const MAGIKARP     ; 59
	const GYARADOS     ; 5a
	const FEEBAS       ; 5b
	const MILOTIC      ; 5c
	const GLIGAR       ; 5d
	const GLISCOR      ; 5e
	const MACHOP       ; 5f
	const MACHOKE      ; 60
	const MACHAMP      ; 61
	const GABITE       ; 62
	const GARCHOMP     ; 63
	const ONIX         ; 64
	const STEELIX      ; 65
	const DODUO        ; 66
	const DODRIO       ; 67
	const PONYTA       ; 68
	const RAPIDASH     ; 69
	const SLOWPOKE     ; 6a
	const SLOWBRO      ; 6b
	const SLOWKING     ; 6c
	const SHROOMISH    ; 6d
	const BRELOOM      ; 6e
	const FOONGUS      ; 6f
	const AMOONGUSS    ; 70
	const VENIPEDE     ; 71
	const WHIRLIPEDE   ; 72
	const SCOLIPEDE    ; 73
	const LARVESTA     ; 74
	const VOLCARONA    ; 75
	const SCYTHER      ; 76
	const SCIZOR       ; 77
	const KLEAVOR      ; 78
	const MANKEY       ; 79
	const PRIMEAPE     ; 7a
	const ANNIHILAPE   ; 7b
	const FERROSEED    ; 7c
	const FERROTHORN   ; 7d
	const HERACROSS    ; 7e
	const ROSELIA      ; 7f
	const ROSERADE     ; 80
	const ABRA         ; 81
	const KADABRA      ; 82
	const ALAKAZAM     ; 83
	const MEOWTH       ; 84
	const PERSIAN      ; 85
	const SNUBBULL     ; 86
	const GRANBULL     ; 87
	const DROWZEE      ; 88
	const HYPNO        ; 89
	const MR__MIME     ; 8a
	const VULPIX       ; 8b
	const NINETALES    ; 8c
	const NINETALES_A  ; 8d
	const BULBASAUR    ; 8e
	const IVYSAUR      ; 8f
	const VENUSAUR     ; 90
	const SUDOWOODO    ; 91
	const KOFFING      ; 92
	const WEEZING      ; 93
	const GRIMER       ; 94
	const MUK          ; 95
	const MAGMAR       ; 96
	const MAGMORTAR    ; 97
	const SABLEYE      ; 98
	const CHARMANDER   ; 99
	const CHARMELEON   ; 9a
	const CHARIZARD    ; 9b
	const MILTANK      ; 9c
	const TAUROS       ; 9d
	const COMBUSKEN    ; 9e
	const BLAZIKEN     ; 9f
	const LAPRAS       ; a0
	const SHELLDER     ; a1
	const CLOYSTER     ; a2
	const STARYU       ; a3
	const STARMIE      ; a4
	const VIKAVOLT     ; a5

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a6
	const DUSCLOPS     ; a7
	const DUSKNOIR     ; a8
	const MAGNEMITE    ; a9
	const MAGNETON     ; aa
	const MAGNEZONE    ; ab
	const EELEKTROSS   ; ac
	const SHUCKLE      ; ad
	const CORSOLA      ; ae
	const CHINCHOU     ; af
	const LANTURN      ; b0
	const TENTACOOL    ; b1
	const TENTACRUEL   ; b2
	const HORSEA       ; b3
	const SEADRA       ; b4
	const KINGDRA      ; b5
	const DHELMISE     ; b6
	const DRAGALGE     ; b7
	const CLEFAIRY     ; b8
	const CLEFABLE     ; b9
	const SOLROCK      ; ba
	const LUNATONE     ; bb
	const SQUIRTLE     ; bc
	const WARTORTLE    ; bd
	const BLASTOISE    ; be
	const HONCHKROW    ; bf
	const MARSHTOMP    ; c0
	const SWAMPERT     ; c1
	const JUMPLUFF     ; c2
	const SNOVER       ; c3
	const ABOMASNOW    ; c4
	const GROVYLE      ; c5
	const SCEPTILE     ; c6
	const DELIBIRD     ; c7
	const JYNX         ; c8
	const SNORUNT      ; c9
	const GLALIE       ; ca
	const FROSLASS     ; cb
	const PILOSWINE    ; cc
	const MAMOSWINE    ; cd
	const SNEASEL      ; ce
	const WEAVILE      ; cf
	const SNEASLER     ; d0
	const CRABOMINABLE ; d1
	const DONDOZO      ; d2
	const CYCLIZAR     ; d3
	const SKARMORY     ; d4
	const TORTERRA     ; d5
	const CHANDELURE   ; d6
	const MIMIKYU      ; d7
	const DUGTRIO_A    ; d8
	const LUCARIO      ; d9
	const AGGRON       ; da
	const AEGISLASH    ; db
	const MISDREAVUS   ; dc
	const MISMAGIUS    ; dd
	const CHANSEY      ; de
	const BLISSEY      ; df
	const PRIMARINA    ; e0
	const EXPLOUD      ; e1
	const SNORLAX      ; e2
	const HAXORUS      ; e3
	const DRAGONITE    ; e4
	const TYRANITAR    ; e5
	const SALAMENCE    ; e6
	const METAGROSS    ; e7
	const HYDREIGON    ; e8
	const GOODRA       ; e9
	const DRAGAPULT    ; ea
	const BAXCALIBUR   ; eb
	const PORYGON      ; ec
	const PORYGON2     ; ed
	const PORYGONZ     ; ee
	const OMANYTE      ; ef
	const OMASTAR      ; f0
	const LILEEP       ; f1
	const CRADILY      ; f2
	const AERODACTYL   ; f3
	const DURALUDON    ; f4
	const ROTOM        ; f5
	const ABSOL        ; f6
	const GHOLDENGO    ; f7
	const VOLCANION    ; f8
	const DARKRAI      ; f9
	const MELMETAL     ; fa
	const ARTICUNO     ; fb
	const ZAPDOS       ; fc
	const MOLTRES      ; fd
	const LUGIA        ; fe
	const RAIKOU       ; ff
	const ENTEI        ; 100
	const SUICUNE      ; 101
	const HO_OH        ; 102
	const UNOWN        ; 103
	const NOWN         ; 104
	const JIRACHI      ; 105
	const CELEBI       ; 106
	const DITTO        ; 107
	const MEW          ; 108
	const MEWTWO       ; 109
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
