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
	const BAYLEEF      ; 5
	const MEGANIUM     ; 6
	const TOGEPI       ; 7
	const TOGETIC      ; 8
	const TOGEKISS     ; 9
	const PIKACHU      ; a
	const RAICHU       ; b
	const EEVEE        ; c
	const ESPEON       ; d
	const FLAREON      ; e
	const GLACEON      ; f
	const JOLTEON      ; 10
	const LEAFEON      ; 11
	const SYLVEON      ; 12
	const UMBREON      ; 13
	const VAPOREON     ; 14
	const KIRLIA       ; 15
	const GARDEVOIR    ; 16
	const GALLADE      ; 17
	const WURMPLE      ; 18
	const SILCOON      ; 19
	const BEAUTIFLY    ; 1a
	const CASCOON      ; 1b
	const DUSTOX       ; 1c
	const BUNEARY      ; 1d
	const LOPUNNY      ; 1e
	const JOLTIK       ; 1f
	const GALVANTULA   ; 20
	const PIDGEOTTO    ; 21
	const PIDGEOT      ; 22
	const SPINARAK     ; 23
	const ARIADOS      ; 24
	const HOOTHOOT     ; 25
	const NOCTOWL      ; 26
	const GOLBAT       ; 27
	const CROBAT       ; 28
	const PHANPY       ; 29
	const DONPHAN      ; 2a
	const BALTOY       ; 2b
	const CLAYDOL      ; 2c
	const BRONZOR      ; 2d
	const BRONZONG     ; 2e
	const BELLSPROUT   ; 2f
	const WEEPINBELL   ; 30
	const VICTREEBEL   ; 31
	const FLAAFFY      ; 32
	const AMPHAROS     ; 33
	const MARILL       ; 34
	const AZUMARILL    ; 35
	const POLIWHIRL    ; 36
	const POLIWRATH    ; 37
	const POLITOED     ; 38
	const DRILBUR      ; 39
	const EXCADRILL    ; 3a
	const TEDDIURSA    ; 3b
	const URSARING     ; 3c
	const URSALUNA     ; 3d
	const URSALUNA_B   ; 3e
	const MAWILE       ; 3f
	const RHYHORN      ; 40
	const RHYDON       ; 41
	const RHYPERIOR    ; 42
	const DUOSION      ; 43
	const REUNICLUS    ; 44
	const HAUNTER      ; 45
	const GENGAR       ; 46
	const SMEARGLE     ; 47
	const COTTONEE     ; 48
	const WHIMSICOTT   ; 49
	const SWABLU       ; 4a
	const ALTARIA      ; 4b
	const YANMA        ; 4c
	const YANMEGA      ; 4d
	const SKORUPI      ; 4e
	const DRAPION      ; 4f
	const WOOPER       ; 50
	const QUAGSIRE     ; 51
	const HOUNDOUR     ; 52
	const HOUNDOOM     ; 53
	const MAGIKARP     ; 54
	const GYARADOS     ; 55
	const FEEBAS       ; 56
	const MILOTIC      ; 57
	const GLIGAR       ; 58
	const GLISCOR      ; 59
	const MACHOKE      ; 5a
	const MACHAMP      ; 5b
	const GABITE       ; 5c
	const GARCHOMP     ; 5d
	const ONIX         ; 5e
	const STEELIX      ; 5f
	const DODUO        ; 60
	const DODRIO       ; 61
	const PONYTA       ; 62
	const RAPIDASH     ; 63
	const SLOWPOKE     ; 64
	const SLOWBRO      ; 65
	const SLOWKING     ; 66
	const SHROOMISH    ; 67
	const BRELOOM      ; 68
	const FOONGUS      ; 69
	const AMOONGUSS    ; 6a
	const VENIPEDE     ; 6b
	const WHIRLIPEDE   ; 6c
	const SCOLIPEDE    ; 6d
	const LARVESTA     ; 6e
	const VOLCARONA    ; 6f
	const SCYTHER      ; 70
	const SCIZOR       ; 71
	const KLEAVOR      ; 72
	const MANKEY       ; 73
	const PRIMEAPE     ; 74
	const ANNIHILAPE   ; 75
	const FERROSEED    ; 76
	const FERROTHORN   ; 77
	const HERACROSS    ; 78
	const ROSELIA      ; 79
	const ROSERADE     ; 7a
	const KADABRA      ; 7b
	const ALAKAZAM     ; 7c
	const MEOWTH       ; 7d
	const PERSIAN      ; 7e
	const SNUBBULL     ; 7f
	const GRANBULL     ; 80
	const DROWZEE      ; 81
	const HYPNO        ; 82
	const MR__MIME     ; 83
	const VULPIX       ; 84
	const NINETALES    ; 85
	const NINETALES_A  ; 86
	const BULBASAUR    ; 87
	const IVYSAUR      ; 88
	const VENUSAUR     ; 89
	const SUDOWOODO    ; 8a
	const KOFFING      ; 8b
	const WEEZING      ; 8c
	const GRIMER       ; 8d
	const MUK          ; 8e
	const MAGMAR       ; 8f
	const MAGMORTAR    ; 90
	const SABLEYE      ; 91
	const CHARMANDER   ; 92
	const CHARMELEON   ; 93
	const CHARIZARD    ; 94
	const MILTANK      ; 95
	const TAUROS       ; 96
	const COMBUSKEN    ; 97
	const BLAZIKEN     ; 98
	const LAPRAS       ; 99
	const SHELLDER     ; 9a
	const CLOYSTER     ; 9b
	const STARYU       ; 9c
	const STARMIE      ; 9d
	const VIKAVOLT     ; 9e

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; 9f
	const DUSCLOPS     ; a0
	const DUSKNOIR     ; a1
	const MAGNETON     ; a2
	const MAGNEZONE    ; a3
	const EELEKTROSS   ; a4
	const SHUCKLE      ; a5
	const CORSOLA      ; a6
	const CHINCHOU     ; a7
	const LANTURN      ; a8
	const TENTACOOL    ; a9
	const TENTACRUEL   ; aa
	const SEADRA       ; ab
	const KINGDRA      ; ac
	const DHELMISE     ; ad
	const DRAGALGE     ; ae
	const CLEFAIRY     ; af
	const CLEFABLE     ; b0
	const SOLROCK      ; b1
	const LUNATONE     ; b2
	const SQUIRTLE     ; b3
	const WARTORTLE    ; b4
	const BLASTOISE    ; b5
	const HONCHKROW    ; b6
	const MARSHTOMP    ; b7
	const SWAMPERT     ; b8
	const JUMPLUFF     ; b9
	const SNOVER       ; ba
	const ABOMASNOW    ; bb
	const GROVYLE      ; bc
	const SCEPTILE     ; bd
	const DELIBIRD     ; be
	const JYNX         ; bf
	const SNORUNT      ; c0
	const GLALIE       ; c1
	const FROSLASS     ; c2
	const PILOSWINE    ; c3
	const MAMOSWINE    ; c4
	const SNEASEL      ; c5
	const WEAVILE      ; c6
	const SNEASLER     ; c7
	const CRABOMINABLE ; c8
	const DONDOZO      ; c9
	const CYCLIZAR     ; ca
	const SKARMORY     ; cb
	const TORTERRA     ; cc
	const CHANDELURE   ; cd
	const MIMIKYU      ; ce
	const DUGTRIO_A    ; cf
	const LUCARIO      ; d0
	const AGGRON       ; d1
	const AEGISLASH    ; d2
	const MISDREAVUS   ; d3
	const MISMAGIUS    ; d4
	const CHANSEY      ; d5
	const BLISSEY      ; d6
	const PRIMARINA    ; d7
	const EXPLOUD      ; d8
	const SNORLAX      ; d9
	const HAXORUS      ; da
	const DRAGONITE    ; db
	const TYRANITAR    ; dc
	const SALAMENCE    ; dd
	const METAGROSS    ; de
	const HYDREIGON    ; df
	const GOODRA       ; e0
	const DRAGAPULT    ; e1
	const BAXCALIBUR   ; e2
	const PORYGON      ; e3
	const PORYGON2     ; e4
	const PORYGONZ     ; e5
	const OMANYTE      ; e6
	const OMASTAR      ; e7
	const LILEEP       ; e8
	const CRADILY      ; e9
	const AERODACTYL   ; ea
	const DURALUDON    ; eb
	const ROTOM        ; ec
	const ABSOL        ; ed
	const GHOLDENGO    ; ee
	const VOLCANION    ; ef
	const DARKRAI      ; f0
	const MELMETAL     ; f1
	const ARTICUNO     ; f2
	const ZAPDOS       ; f3
	const MOLTRES      ; f4
	const LUGIA        ; f5
	const RAIKOU       ; f6
	const ENTEI        ; f7
	const SUICUNE      ; f8
	const HO_OH        ; f9
	const UNOWN        ; fa
	const NOWN         ; fb
	const JIRACHI      ; fc
	const CELEBI       ; fd
	const DITTO        ; fe
	const MEW          ; ff
	const MEWTWO       ; 100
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
