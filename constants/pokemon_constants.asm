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
	const ZUBAT        ; 28
	const GOLBAT       ; 29
	const CROBAT       ; 2a
	const PHANPY       ; 2b
	const DONPHAN      ; 2c
	const BALTOY       ; 2d
	const CLAYDOL      ; 2e
	const BRONZOR      ; 2f
	const BRONZONG     ; 30
	const BELLSPROUT   ; 31
	const WEEPINBELL   ; 32
	const VICTREEBEL   ; 33
	const FLAAFFY      ; 34
	const AMPHAROS     ; 35
	const MARILL       ; 36
	const AZUMARILL    ; 37
	const POLIWHIRL    ; 38
	const POLIWRATH    ; 39
	const POLITOED     ; 3a
	const DRILBUR      ; 3b
	const EXCADRILL    ; 3c
	const TEDDIURSA    ; 3d
	const URSARING     ; 3e
	const URSALUNA     ; 3f
	const URSALUNA_B   ; 40
	const MAWILE       ; 41
	const RHYHORN      ; 42
	const RHYDON       ; 43
	const RHYPERIOR    ; 44
	const DUOSION      ; 45
	const REUNICLUS    ; 46
	const HAUNTER      ; 47
	const GENGAR       ; 48
	const SMEARGLE     ; 49
	const COTTONEE     ; 4a
	const WHIMSICOTT   ; 4b
	const SWABLU       ; 4c
	const ALTARIA      ; 4d
	const YANMA        ; 4e
	const YANMEGA      ; 4f
	const SKORUPI      ; 50
	const DRAPION      ; 51
	const WOOPER       ; 52
	const QUAGSIRE     ; 53
	const HOUNDOUR     ; 54
	const HOUNDOOM     ; 55
	const MAGIKARP     ; 56
	const GYARADOS     ; 57
	const FEEBAS       ; 58
	const MILOTIC      ; 59
	const GLIGAR       ; 5a
	const GLISCOR      ; 5b
	const MACHOKE      ; 5c
	const MACHAMP      ; 5d
	const GABITE       ; 5e
	const GARCHOMP     ; 5f
	const ONIX         ; 60
	const STEELIX      ; 61
	const DODUO        ; 62
	const DODRIO       ; 63
	const PONYTA       ; 64
	const RAPIDASH     ; 65
	const SLOWPOKE     ; 66
	const SLOWBRO      ; 67
	const SLOWKING     ; 68
	const SHROOMISH    ; 69
	const BRELOOM      ; 6a
	const FOONGUS      ; 6b
	const AMOONGUSS    ; 6c
	const VENIPEDE     ; 6d
	const WHIRLIPEDE   ; 6e
	const SCOLIPEDE    ; 6f
	const LARVESTA     ; 70
	const VOLCARONA    ; 71
	const SCYTHER      ; 72
	const SCIZOR       ; 73
	const KLEAVOR      ; 74
	const MANKEY       ; 75
	const PRIMEAPE     ; 76
	const ANNIHILAPE   ; 77
	const FERROSEED    ; 78
	const FERROTHORN   ; 79
	const HERACROSS    ; 7a
	const ROSELIA      ; 7b
	const ROSERADE     ; 7c
	const KADABRA      ; 7d
	const ALAKAZAM     ; 7e
	const MEOWTH       ; 7f
	const PERSIAN      ; 80
	const SNUBBULL     ; 81
	const GRANBULL     ; 82
	const DROWZEE      ; 83
	const HYPNO        ; 84
	const MR__MIME     ; 85
	const VULPIX       ; 86
	const NINETALES    ; 87
	const NINETALES_A  ; 88
	const BULBASAUR    ; 89
	const IVYSAUR      ; 8a
	const VENUSAUR     ; 8b
	const SUDOWOODO    ; 8c
	const KOFFING      ; 8d
	const WEEZING      ; 8e
	const GRIMER       ; 8f
	const MUK          ; 90
	const MAGMAR       ; 91
	const MAGMORTAR    ; 92
	const SABLEYE      ; 93
	const CHARMANDER   ; 94
	const CHARMELEON   ; 95
	const CHARIZARD    ; 96
	const MILTANK      ; 97
	const TAUROS       ; 98
	const COMBUSKEN    ; 99
	const BLAZIKEN     ; 9a
	const LAPRAS       ; 9b
	const SHELLDER     ; 9c
	const CLOYSTER     ; 9d
	const STARYU       ; 9e
	const STARMIE      ; 9f
	const VIKAVOLT     ; a0

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a1
	const DUSCLOPS     ; a2
	const DUSKNOIR     ; a3
	const MAGNETON     ; a4
	const MAGNEZONE    ; a5
	const EELEKTROSS   ; a6
	const SHUCKLE      ; a7
	const CORSOLA      ; a8
	const CHINCHOU     ; a9
	const LANTURN      ; aa
	const TENTACOOL    ; ab
	const TENTACRUEL   ; ac
	const SEADRA       ; ad
	const KINGDRA      ; ae
	const DHELMISE     ; af
	const DRAGALGE     ; b0
	const CLEFAIRY     ; b1
	const CLEFABLE     ; b2
	const SOLROCK      ; b3
	const LUNATONE     ; b4
	const SQUIRTLE     ; b5
	const WARTORTLE    ; b6
	const BLASTOISE    ; b7
	const HONCHKROW    ; b8
	const MARSHTOMP    ; b9
	const SWAMPERT     ; ba
	const JUMPLUFF     ; bb
	const SNOVER       ; bc
	const ABOMASNOW    ; bd
	const GROVYLE      ; be
	const SCEPTILE     ; bf
	const DELIBIRD     ; c0
	const JYNX         ; c1
	const SNORUNT      ; c2
	const GLALIE       ; c3
	const FROSLASS     ; c4
	const PILOSWINE    ; c5
	const MAMOSWINE    ; c6
	const SNEASEL      ; c7
	const WEAVILE      ; c8
	const SNEASLER     ; c9
	const CRABOMINABLE ; ca
	const DONDOZO      ; cb
	const CYCLIZAR     ; cc
	const SKARMORY     ; cd
	const TORTERRA     ; ce
	const CHANDELURE   ; cf
	const MIMIKYU      ; d0
	const DUGTRIO_A    ; d1
	const LUCARIO      ; d2
	const AGGRON       ; d3
	const AEGISLASH    ; d4
	const MISDREAVUS   ; d5
	const MISMAGIUS    ; d6
	const CHANSEY      ; d7
	const BLISSEY      ; d8
	const PRIMARINA    ; d9
	const EXPLOUD      ; da
	const SNORLAX      ; db
	const HAXORUS      ; dc
	const DRAGONITE    ; dd
	const TYRANITAR    ; de
	const SALAMENCE    ; df
	const METAGROSS    ; e0
	const HYDREIGON    ; e1
	const GOODRA       ; e2
	const DRAGAPULT    ; e3
	const BAXCALIBUR   ; e4
	const PORYGON      ; e5
	const PORYGON2     ; e6
	const PORYGONZ     ; e7
	const OMANYTE      ; e8
	const OMASTAR      ; e9
	const LILEEP       ; ea
	const CRADILY      ; eb
	const AERODACTYL   ; ec
	const DURALUDON    ; ed
	const ROTOM        ; ee
	const ABSOL        ; ef
	const GHOLDENGO    ; f0
	const VOLCANION    ; f1
	const DARKRAI      ; f2
	const MELMETAL     ; f3
	const ARTICUNO     ; f4
	const ZAPDOS       ; f5
	const MOLTRES      ; f6
	const LUGIA        ; f7
	const RAIKOU       ; f8
	const ENTEI        ; f9
	const SUICUNE      ; fa
	const HO_OH        ; fb
	const UNOWN        ; fc
	const NOWN         ; fd
	const JIRACHI      ; fe
	const CELEBI       ; ff
	const DITTO        ; 100
	const MEW          ; 101
	const MEWTWO       ; 102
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
