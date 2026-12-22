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
	const MACHOP       ; 5d
	const MACHOKE      ; 5e
	const MACHAMP      ; 5f
	const GABITE       ; 60
	const GARCHOMP     ; 61
	const ONIX         ; 62
	const STEELIX      ; 63
	const DODUO        ; 64
	const DODRIO       ; 65
	const PONYTA       ; 66
	const RAPIDASH     ; 67
	const SLOWPOKE     ; 68
	const SLOWBRO      ; 69
	const SLOWKING     ; 6a
	const SHROOMISH    ; 6b
	const BRELOOM      ; 6c
	const FOONGUS      ; 6d
	const AMOONGUSS    ; 6e
	const VENIPEDE     ; 6f
	const WHIRLIPEDE   ; 70
	const SCOLIPEDE    ; 71
	const LARVESTA     ; 72
	const VOLCARONA    ; 73
	const SCYTHER      ; 74
	const SCIZOR       ; 75
	const KLEAVOR      ; 76
	const MANKEY       ; 77
	const PRIMEAPE     ; 78
	const ANNIHILAPE   ; 79
	const FERROSEED    ; 7a
	const FERROTHORN   ; 7b
	const HERACROSS    ; 7c
	const ROSELIA      ; 7d
	const ROSERADE     ; 7e
	const ABRA         ; 7f
	const KADABRA      ; 80
	const ALAKAZAM     ; 81
	const MEOWTH       ; 82
	const PERSIAN      ; 83
	const SNUBBULL     ; 84
	const GRANBULL     ; 85
	const DROWZEE      ; 86
	const HYPNO        ; 87
	const MR__MIME     ; 88
	const VULPIX       ; 89
	const NINETALES    ; 8a
	const NINETALES_A  ; 8b
	const BULBASAUR    ; 8c
	const IVYSAUR      ; 8d
	const VENUSAUR     ; 8e
	const SUDOWOODO    ; 8f
	const KOFFING      ; 90
	const WEEZING      ; 91
	const GRIMER       ; 92
	const MUK          ; 93
	const MAGMAR       ; 94
	const MAGMORTAR    ; 95
	const SABLEYE      ; 96
	const CHARMANDER   ; 97
	const CHARMELEON   ; 98
	const CHARIZARD    ; 99
	const MILTANK      ; 9a
	const TAUROS       ; 9b
	const COMBUSKEN    ; 9c
	const BLAZIKEN     ; 9d
	const LAPRAS       ; 9e
	const SHELLDER     ; 9f
	const CLOYSTER     ; a0
	const STARYU       ; a1
	const STARMIE      ; a2
	const VIKAVOLT     ; a3

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a4
	const DUSCLOPS     ; a5
	const DUSKNOIR     ; a6
	const MAGNEMITE    ; a7
	const MAGNETON     ; a8
	const MAGNEZONE    ; a9
	const EELEKTROSS   ; aa
	const SHUCKLE      ; ab
	const CORSOLA      ; ac
	const CHINCHOU     ; ad
	const LANTURN      ; ae
	const TENTACOOL    ; af
	const TENTACRUEL   ; b0
	const SEADRA       ; b1
	const KINGDRA      ; b2
	const DHELMISE     ; b3
	const DRAGALGE     ; b4
	const CLEFAIRY     ; b5
	const CLEFABLE     ; b6
	const SOLROCK      ; b7
	const LUNATONE     ; b8
	const SQUIRTLE     ; b9
	const WARTORTLE    ; ba
	const BLASTOISE    ; bb
	const HONCHKROW    ; bc
	const MARSHTOMP    ; bd
	const SWAMPERT     ; be
	const JUMPLUFF     ; bf
	const SNOVER       ; c0
	const ABOMASNOW    ; c1
	const GROVYLE      ; c2
	const SCEPTILE     ; c3
	const DELIBIRD     ; c4
	const JYNX         ; c5
	const SNORUNT      ; c6
	const GLALIE       ; c7
	const FROSLASS     ; c8
	const PILOSWINE    ; c9
	const MAMOSWINE    ; ca
	const SNEASEL      ; cb
	const WEAVILE      ; cc
	const SNEASLER     ; cd
	const CRABOMINABLE ; ce
	const DONDOZO      ; cf
	const CYCLIZAR     ; d0
	const SKARMORY     ; d1
	const TORTERRA     ; d2
	const CHANDELURE   ; d3
	const MIMIKYU      ; d4
	const DUGTRIO_A    ; d5
	const LUCARIO      ; d6
	const AGGRON       ; d7
	const AEGISLASH    ; d8
	const MISDREAVUS   ; d9
	const MISMAGIUS    ; da
	const CHANSEY      ; db
	const BLISSEY      ; dc
	const PRIMARINA    ; dd
	const EXPLOUD      ; de
	const SNORLAX      ; df
	const HAXORUS      ; e0
	const DRAGONITE    ; e1
	const TYRANITAR    ; e2
	const SALAMENCE    ; e3
	const METAGROSS    ; e4
	const HYDREIGON    ; e5
	const GOODRA       ; e6
	const DRAGAPULT    ; e7
	const BAXCALIBUR   ; e8
	const PORYGON      ; e9
	const PORYGON2     ; ea
	const PORYGONZ     ; eb
	const OMANYTE      ; ec
	const OMASTAR      ; ed
	const LILEEP       ; ee
	const CRADILY      ; ef
	const AERODACTYL   ; f0
	const DURALUDON    ; f1
	const ROTOM        ; f2
	const ABSOL        ; f3
	const GHOLDENGO    ; f4
	const VOLCANION    ; f5
	const DARKRAI      ; f6
	const MELMETAL     ; f7
	const ARTICUNO     ; f8
	const ZAPDOS       ; f9
	const MOLTRES      ; fa
	const LUGIA        ; fb
	const RAIKOU       ; fc
	const ENTEI        ; fd
	const SUICUNE      ; fe
	const HO_OH        ; ff
	const UNOWN        ; 100
	const NOWN         ; 101
	const JIRACHI      ; 102
	const CELEBI       ; 103
	const DITTO        ; 104
	const MEW          ; 105
	const MEWTWO       ; 106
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
