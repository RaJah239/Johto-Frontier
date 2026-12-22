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
	const PIDGEY       ; 21
	const PIDGEOTTO    ; 22
	const PIDGEOT      ; 23
	const SPINARAK     ; 24
	const ARIADOS      ; 25
	const HOOTHOOT     ; 26
	const NOCTOWL      ; 27
	const GOLBAT       ; 28
	const CROBAT       ; 29
	const PHANPY       ; 2a
	const DONPHAN      ; 2b
	const BALTOY       ; 2c
	const CLAYDOL      ; 2d
	const BRONZOR      ; 2e
	const BRONZONG     ; 2f
	const BELLSPROUT   ; 30
	const WEEPINBELL   ; 31
	const VICTREEBEL   ; 32
	const FLAAFFY      ; 33
	const AMPHAROS     ; 34
	const MARILL       ; 35
	const AZUMARILL    ; 36
	const POLIWHIRL    ; 37
	const POLIWRATH    ; 38
	const POLITOED     ; 39
	const DRILBUR      ; 3a
	const EXCADRILL    ; 3b
	const TEDDIURSA    ; 3c
	const URSARING     ; 3d
	const URSALUNA     ; 3e
	const URSALUNA_B   ; 3f
	const MAWILE       ; 40
	const RHYHORN      ; 41
	const RHYDON       ; 42
	const RHYPERIOR    ; 43
	const DUOSION      ; 44
	const REUNICLUS    ; 45
	const HAUNTER      ; 46
	const GENGAR       ; 47
	const SMEARGLE     ; 48
	const COTTONEE     ; 49
	const WHIMSICOTT   ; 4a
	const SWABLU       ; 4b
	const ALTARIA      ; 4c
	const YANMA        ; 4d
	const YANMEGA      ; 4e
	const SKORUPI      ; 4f
	const DRAPION      ; 50
	const WOOPER       ; 51
	const QUAGSIRE     ; 52
	const HOUNDOUR     ; 53
	const HOUNDOOM     ; 54
	const MAGIKARP     ; 55
	const GYARADOS     ; 56
	const FEEBAS       ; 57
	const MILOTIC      ; 58
	const GLIGAR       ; 59
	const GLISCOR      ; 5a
	const MACHOKE      ; 5b
	const MACHAMP      ; 5c
	const GABITE       ; 5d
	const GARCHOMP     ; 5e
	const ONIX         ; 5f
	const STEELIX      ; 60
	const DODUO        ; 61
	const DODRIO       ; 62
	const PONYTA       ; 63
	const RAPIDASH     ; 64
	const SLOWPOKE     ; 65
	const SLOWBRO      ; 66
	const SLOWKING     ; 67
	const SHROOMISH    ; 68
	const BRELOOM      ; 69
	const FOONGUS      ; 6a
	const AMOONGUSS    ; 6b
	const VENIPEDE     ; 6c
	const WHIRLIPEDE   ; 6d
	const SCOLIPEDE    ; 6e
	const LARVESTA     ; 6f
	const VOLCARONA    ; 70
	const SCYTHER      ; 71
	const SCIZOR       ; 72
	const KLEAVOR      ; 73
	const MANKEY       ; 74
	const PRIMEAPE     ; 75
	const ANNIHILAPE   ; 76
	const FERROSEED    ; 77
	const FERROTHORN   ; 78
	const HERACROSS    ; 79
	const ROSELIA      ; 7a
	const ROSERADE     ; 7b
	const KADABRA      ; 7c
	const ALAKAZAM     ; 7d
	const MEOWTH       ; 7e
	const PERSIAN      ; 7f
	const SNUBBULL     ; 80
	const GRANBULL     ; 81
	const DROWZEE      ; 82
	const HYPNO        ; 83
	const MR__MIME     ; 84
	const VULPIX       ; 85
	const NINETALES    ; 86
	const NINETALES_A  ; 87
	const BULBASAUR    ; 88
	const IVYSAUR      ; 89
	const VENUSAUR     ; 8a
	const SUDOWOODO    ; 8b
	const KOFFING      ; 8c
	const WEEZING      ; 8d
	const GRIMER       ; 8e
	const MUK          ; 8f
	const MAGMAR       ; 90
	const MAGMORTAR    ; 91
	const SABLEYE      ; 92
	const CHARMANDER   ; 93
	const CHARMELEON   ; 94
	const CHARIZARD    ; 95
	const MILTANK      ; 96
	const TAUROS       ; 97
	const COMBUSKEN    ; 98
	const BLAZIKEN     ; 99
	const LAPRAS       ; 9a
	const SHELLDER     ; 9b
	const CLOYSTER     ; 9c
	const STARYU       ; 9d
	const STARMIE      ; 9e
	const VIKAVOLT     ; 9f

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a0
	const DUSCLOPS     ; a1
	const DUSKNOIR     ; a2
	const MAGNETON     ; a3
	const MAGNEZONE    ; a4
	const EELEKTROSS   ; a5
	const SHUCKLE      ; a6
	const CORSOLA      ; a7
	const CHINCHOU     ; a8
	const LANTURN      ; a9
	const TENTACOOL    ; aa
	const TENTACRUEL   ; ab
	const SEADRA       ; ac
	const KINGDRA      ; ad
	const DHELMISE     ; ae
	const DRAGALGE     ; af
	const CLEFAIRY     ; b0
	const CLEFABLE     ; b1
	const SOLROCK      ; b2
	const LUNATONE     ; b3
	const SQUIRTLE     ; b4
	const WARTORTLE    ; b5
	const BLASTOISE    ; b6
	const HONCHKROW    ; b7
	const MARSHTOMP    ; b8
	const SWAMPERT     ; b9
	const JUMPLUFF     ; ba
	const SNOVER       ; bb
	const ABOMASNOW    ; bc
	const GROVYLE      ; bd
	const SCEPTILE     ; be
	const DELIBIRD     ; bf
	const JYNX         ; c0
	const SNORUNT      ; c1
	const GLALIE       ; c2
	const FROSLASS     ; c3
	const PILOSWINE    ; c4
	const MAMOSWINE    ; c5
	const SNEASEL      ; c6
	const WEAVILE      ; c7
	const SNEASLER     ; c8
	const CRABOMINABLE ; c9
	const DONDOZO      ; ca
	const CYCLIZAR     ; cb
	const SKARMORY     ; cc
	const TORTERRA     ; cd
	const CHANDELURE   ; ce
	const MIMIKYU      ; cf
	const DUGTRIO_A    ; d0
	const LUCARIO      ; d1
	const AGGRON       ; d2
	const AEGISLASH    ; d3
	const MISDREAVUS   ; d4
	const MISMAGIUS    ; d5
	const CHANSEY      ; d6
	const BLISSEY      ; d7
	const PRIMARINA    ; d8
	const EXPLOUD      ; d9
	const SNORLAX      ; da
	const HAXORUS      ; db
	const DRAGONITE    ; dc
	const TYRANITAR    ; dd
	const SALAMENCE    ; de
	const METAGROSS    ; df
	const HYDREIGON    ; e0
	const GOODRA       ; e1
	const DRAGAPULT    ; e2
	const BAXCALIBUR   ; e3
	const PORYGON      ; e4
	const PORYGON2     ; e5
	const PORYGONZ     ; e6
	const OMANYTE      ; e7
	const OMASTAR      ; e8
	const LILEEP       ; e9
	const CRADILY      ; ea
	const AERODACTYL   ; eb
	const DURALUDON    ; ec
	const ROTOM        ; ed
	const ABSOL        ; ee
	const GHOLDENGO    ; ef
	const VOLCANION    ; f0
	const DARKRAI      ; f1
	const MELMETAL     ; f2
	const ARTICUNO     ; f3
	const ZAPDOS       ; f4
	const MOLTRES      ; f5
	const LUGIA        ; f6
	const RAIKOU       ; f7
	const ENTEI        ; f8
	const SUICUNE      ; f9
	const HO_OH        ; fa
	const UNOWN        ; fb
	const NOWN         ; fc
	const JIRACHI      ; fd
	const CELEBI       ; fe
	const DITTO        ; ff
	const MEW          ; 100
	const MEWTWO       ; 101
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
