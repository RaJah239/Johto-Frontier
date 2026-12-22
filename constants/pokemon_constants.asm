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
	const POLIWAG      ; 38
	const POLIWHIRL    ; 39
	const POLIWRATH    ; 3a
	const POLITOED     ; 3b
	const DRILBUR      ; 3c
	const EXCADRILL    ; 3d
	const TEDDIURSA    ; 3e
	const URSARING     ; 3f
	const URSALUNA     ; 40
	const URSALUNA_B   ; 41
	const MAWILE       ; 42
	const RHYHORN      ; 43
	const RHYDON       ; 44
	const RHYPERIOR    ; 45
	const DUOSION      ; 46
	const REUNICLUS    ; 47
	const HAUNTER      ; 48
	const GENGAR       ; 49
	const SMEARGLE     ; 4a
	const COTTONEE     ; 4b
	const WHIMSICOTT   ; 4c
	const SWABLU       ; 4d
	const ALTARIA      ; 4e
	const YANMA        ; 4f
	const YANMEGA      ; 50
	const SKORUPI      ; 51
	const DRAPION      ; 52
	const WOOPER       ; 53
	const QUAGSIRE     ; 54
	const HOUNDOUR     ; 55
	const HOUNDOOM     ; 56
	const MAGIKARP     ; 57
	const GYARADOS     ; 58
	const FEEBAS       ; 59
	const MILOTIC      ; 5a
	const GLIGAR       ; 5b
	const GLISCOR      ; 5c
	const MACHOKE      ; 5d
	const MACHAMP      ; 5e
	const GABITE       ; 5f
	const GARCHOMP     ; 60
	const ONIX         ; 61
	const STEELIX      ; 62
	const DODUO        ; 63
	const DODRIO       ; 64
	const PONYTA       ; 65
	const RAPIDASH     ; 66
	const SLOWPOKE     ; 67
	const SLOWBRO      ; 68
	const SLOWKING     ; 69
	const SHROOMISH    ; 6a
	const BRELOOM      ; 6b
	const FOONGUS      ; 6c
	const AMOONGUSS    ; 6d
	const VENIPEDE     ; 6e
	const WHIRLIPEDE   ; 6f
	const SCOLIPEDE    ; 70
	const LARVESTA     ; 71
	const VOLCARONA    ; 72
	const SCYTHER      ; 73
	const SCIZOR       ; 74
	const KLEAVOR      ; 75
	const MANKEY       ; 76
	const PRIMEAPE     ; 77
	const ANNIHILAPE   ; 78
	const FERROSEED    ; 79
	const FERROTHORN   ; 7a
	const HERACROSS    ; 7b
	const ROSELIA      ; 7c
	const ROSERADE     ; 7d
	const KADABRA      ; 7e
	const ALAKAZAM     ; 7f
	const MEOWTH       ; 80
	const PERSIAN      ; 81
	const SNUBBULL     ; 82
	const GRANBULL     ; 83
	const DROWZEE      ; 84
	const HYPNO        ; 85
	const MR__MIME     ; 86
	const VULPIX       ; 87
	const NINETALES    ; 88
	const NINETALES_A  ; 89
	const BULBASAUR    ; 8a
	const IVYSAUR      ; 8b
	const VENUSAUR     ; 8c
	const SUDOWOODO    ; 8d
	const KOFFING      ; 8e
	const WEEZING      ; 8f
	const GRIMER       ; 90
	const MUK          ; 91
	const MAGMAR       ; 92
	const MAGMORTAR    ; 93
	const SABLEYE      ; 94
	const CHARMANDER   ; 95
	const CHARMELEON   ; 96
	const CHARIZARD    ; 97
	const MILTANK      ; 98
	const TAUROS       ; 99
	const COMBUSKEN    ; 9a
	const BLAZIKEN     ; 9b
	const LAPRAS       ; 9c
	const SHELLDER     ; 9d
	const CLOYSTER     ; 9e
	const STARYU       ; 9f
	const STARMIE      ; a0
	const VIKAVOLT     ; a1

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a2
	const DUSCLOPS     ; a3
	const DUSKNOIR     ; a4
	const MAGNETON     ; a5
	const MAGNEZONE    ; a6
	const EELEKTROSS   ; a7
	const SHUCKLE      ; a8
	const CORSOLA      ; a9
	const CHINCHOU     ; aa
	const LANTURN      ; ab
	const TENTACOOL    ; ac
	const TENTACRUEL   ; ad
	const SEADRA       ; ae
	const KINGDRA      ; af
	const DHELMISE     ; b0
	const DRAGALGE     ; b1
	const CLEFAIRY     ; b2
	const CLEFABLE     ; b3
	const SOLROCK      ; b4
	const LUNATONE     ; b5
	const SQUIRTLE     ; b6
	const WARTORTLE    ; b7
	const BLASTOISE    ; b8
	const HONCHKROW    ; b9
	const MARSHTOMP    ; ba
	const SWAMPERT     ; bb
	const JUMPLUFF     ; bc
	const SNOVER       ; bd
	const ABOMASNOW    ; be
	const GROVYLE      ; bf
	const SCEPTILE     ; c0
	const DELIBIRD     ; c1
	const JYNX         ; c2
	const SNORUNT      ; c3
	const GLALIE       ; c4
	const FROSLASS     ; c5
	const PILOSWINE    ; c6
	const MAMOSWINE    ; c7
	const SNEASEL      ; c8
	const WEAVILE      ; c9
	const SNEASLER     ; ca
	const CRABOMINABLE ; cb
	const DONDOZO      ; cc
	const CYCLIZAR     ; cd
	const SKARMORY     ; ce
	const TORTERRA     ; cf
	const CHANDELURE   ; d0
	const MIMIKYU      ; d1
	const DUGTRIO_A    ; d2
	const LUCARIO      ; d3
	const AGGRON       ; d4
	const AEGISLASH    ; d5
	const MISDREAVUS   ; d6
	const MISMAGIUS    ; d7
	const CHANSEY      ; d8
	const BLISSEY      ; d9
	const PRIMARINA    ; da
	const EXPLOUD      ; db
	const SNORLAX      ; dc
	const HAXORUS      ; dd
	const DRAGONITE    ; de
	const TYRANITAR    ; df
	const SALAMENCE    ; e0
	const METAGROSS    ; e1
	const HYDREIGON    ; e2
	const GOODRA       ; e3
	const DRAGAPULT    ; e4
	const BAXCALIBUR   ; e5
	const PORYGON      ; e6
	const PORYGON2     ; e7
	const PORYGONZ     ; e8
	const OMANYTE      ; e9
	const OMASTAR      ; ea
	const LILEEP       ; eb
	const CRADILY      ; ec
	const AERODACTYL   ; ed
	const DURALUDON    ; ee
	const ROTOM        ; ef
	const ABSOL        ; f0
	const GHOLDENGO    ; f1
	const VOLCANION    ; f2
	const DARKRAI      ; f3
	const MELMETAL     ; f4
	const ARTICUNO     ; f5
	const ZAPDOS       ; f6
	const MOLTRES      ; f7
	const LUGIA        ; f8
	const RAIKOU       ; f9
	const ENTEI        ; fa
	const SUICUNE      ; fb
	const HO_OH        ; fc
	const UNOWN        ; fd
	const NOWN         ; fe
	const JIRACHI      ; ff
	const CELEBI       ; 100
	const DITTO        ; 101
	const MEW          ; 102
	const MEWTWO       ; 103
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
