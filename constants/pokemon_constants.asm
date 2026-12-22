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
	const IVYSAUR      ; 87
	const VENUSAUR     ; 88
	const SUDOWOODO    ; 89
	const KOFFING      ; 8a
	const WEEZING      ; 8b
	const GRIMER       ; 8c
	const MUK          ; 8d
	const MAGMAR       ; 8e
	const MAGMORTAR    ; 8f
	const SABLEYE      ; 90
	const CHARMELEON   ; 91
	const CHARIZARD    ; 92
	const MILTANK      ; 93
	const TAUROS       ; 94
	const COMBUSKEN    ; 95
	const BLAZIKEN     ; 96
	const LAPRAS       ; 97
	const SHELLDER     ; 98
	const CLOYSTER     ; 99
	const STARYU       ; 9a
	const STARMIE      ; 9b
	const VIKAVOLT     ; 9c

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; 9d
	const DUSCLOPS     ; 9e
	const DUSKNOIR     ; 9f
	const MAGNETON     ; a0
	const MAGNEZONE    ; a1
	const EELEKTROSS   ; a2
	const SHUCKLE      ; a3
	const CORSOLA      ; a4
	const CHINCHOU     ; a5
	const LANTURN      ; a6
	const TENTACOOL    ; a7
	const TENTACRUEL   ; a8
	const SEADRA       ; a9
	const KINGDRA      ; aa
	const DHELMISE     ; ab
	const DRAGALGE     ; ac
	const CLEFAIRY     ; ad
	const CLEFABLE     ; ae
	const SOLROCK      ; af
	const LUNATONE     ; b0
	const WARTORTLE    ; b1
	const BLASTOISE    ; b2
	const HONCHKROW    ; b3
	const MARSHTOMP    ; b4
	const SWAMPERT     ; b5
	const JUMPLUFF     ; b6
	const SNOVER       ; b7
	const ABOMASNOW    ; b8
	const GROVYLE      ; b9
	const SCEPTILE     ; ba
	const DELIBIRD     ; bb
	const JYNX         ; bc
	const SNORUNT      ; bd
	const GLALIE       ; be
	const FROSLASS     ; bf
	const PILOSWINE    ; c0
	const MAMOSWINE    ; c1
	const SNEASEL      ; c2
	const WEAVILE      ; c3
	const SNEASLER     ; c4
	const CRABOMINABLE ; c5
	const DONDOZO      ; c6
	const CYCLIZAR     ; c7
	const SKARMORY     ; c8
	const TORTERRA     ; c9
	const CHANDELURE   ; ca
	const MIMIKYU      ; cb
	const DUGTRIO_A    ; cc
	const LUCARIO      ; cd
	const AGGRON       ; ce
	const AEGISLASH    ; cf
	const MISDREAVUS   ; d0
	const MISMAGIUS    ; d1
	const CHANSEY      ; d2
	const BLISSEY      ; d3
	const PRIMARINA    ; d4
	const EXPLOUD      ; d5
	const SNORLAX      ; d6
	const HAXORUS      ; d7
	const DRAGONITE    ; d8
	const TYRANITAR    ; d9
	const SALAMENCE    ; da
	const METAGROSS    ; db
	const HYDREIGON    ; dc
	const GOODRA       ; dd
	const DRAGAPULT    ; de
	const BAXCALIBUR   ; df
	const PORYGON      ; e0
	const PORYGON2     ; e1
	const PORYGONZ     ; e2
	const OMANYTE      ; e3
	const OMASTAR      ; e4
	const LILEEP       ; e5
	const CRADILY      ; e6
	const AERODACTYL   ; e7
	const DURALUDON    ; e8
	const ROTOM        ; e9
	const ABSOL        ; ea
	const GHOLDENGO    ; eb
	const VOLCANION    ; ec
	const DARKRAI      ; ed
	const MELMETAL     ; ee
	const ARTICUNO     ; ef
	const ZAPDOS       ; f0
	const MOLTRES      ; f1
	const LUGIA        ; f2
	const RAIKOU       ; f3
	const ENTEI        ; f4
	const SUICUNE      ; f5
	const HO_OH        ; f6
	const UNOWN        ; f7
	const NOWN         ; f8
	const JIRACHI      ; f9
	const CELEBI       ; fa
	const DITTO        ; fb
	const MEW          ; fc
	const MEWTWO       ; fd
if DEF(_DEBUG)
; Placeholders (debug builds only) to test indexes past the 8-bit range:
; copies of Mewtwo, evolving 254 -> 255 -> 256 by level.
	const PLACEHOLDER_254 ; fe
	const PLACEHOLDER_255 ; ff
	const PLACEHOLDER_256 ; 100
endc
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
