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
	const GASTLY       ; 48
	const HAUNTER      ; 49
	const GENGAR       ; 4a
	const SMEARGLE     ; 4b
	const COTTONEE     ; 4c
	const WHIMSICOTT   ; 4d
	const SWABLU       ; 4e
	const ALTARIA      ; 4f
	const YANMA        ; 50
	const YANMEGA      ; 51
	const SKORUPI      ; 52
	const DRAPION      ; 53
	const WOOPER       ; 54
	const QUAGSIRE     ; 55
	const HOUNDOUR     ; 56
	const HOUNDOOM     ; 57
	const MAGIKARP     ; 58
	const GYARADOS     ; 59
	const FEEBAS       ; 5a
	const MILOTIC      ; 5b
	const GLIGAR       ; 5c
	const GLISCOR      ; 5d
	const MACHOP       ; 5e
	const MACHOKE      ; 5f
	const MACHAMP      ; 60
	const GABITE       ; 61
	const GARCHOMP     ; 62
	const ONIX         ; 63
	const STEELIX      ; 64
	const DODUO        ; 65
	const DODRIO       ; 66
	const PONYTA       ; 67
	const RAPIDASH     ; 68
	const SLOWPOKE     ; 69
	const SLOWBRO      ; 6a
	const SLOWKING     ; 6b
	const SHROOMISH    ; 6c
	const BRELOOM      ; 6d
	const FOONGUS      ; 6e
	const AMOONGUSS    ; 6f
	const VENIPEDE     ; 70
	const WHIRLIPEDE   ; 71
	const SCOLIPEDE    ; 72
	const LARVESTA     ; 73
	const VOLCARONA    ; 74
	const SCYTHER      ; 75
	const SCIZOR       ; 76
	const KLEAVOR      ; 77
	const MANKEY       ; 78
	const PRIMEAPE     ; 79
	const ANNIHILAPE   ; 7a
	const FERROSEED    ; 7b
	const FERROTHORN   ; 7c
	const HERACROSS    ; 7d
	const ROSELIA      ; 7e
	const ROSERADE     ; 7f
	const ABRA         ; 80
	const KADABRA      ; 81
	const ALAKAZAM     ; 82
	const MEOWTH       ; 83
	const PERSIAN      ; 84
	const SNUBBULL     ; 85
	const GRANBULL     ; 86
	const DROWZEE      ; 87
	const HYPNO        ; 88
	const MR__MIME     ; 89
	const VULPIX       ; 8a
	const NINETALES    ; 8b
	const NINETALES_A  ; 8c
	const BULBASAUR    ; 8d
	const IVYSAUR      ; 8e
	const VENUSAUR     ; 8f
	const SUDOWOODO    ; 90
	const KOFFING      ; 91
	const WEEZING      ; 92
	const GRIMER       ; 93
	const MUK          ; 94
	const MAGMAR       ; 95
	const MAGMORTAR    ; 96
	const SABLEYE      ; 97
	const CHARMANDER   ; 98
	const CHARMELEON   ; 99
	const CHARIZARD    ; 9a
	const MILTANK      ; 9b
	const TAUROS       ; 9c
	const COMBUSKEN    ; 9d
	const BLAZIKEN     ; 9e
	const LAPRAS       ; 9f
	const SHELLDER     ; a0
	const CLOYSTER     ; a1
	const STARYU       ; a2
	const STARMIE      ; a3
	const VIKAVOLT     ; a4

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a5
	const DUSCLOPS     ; a6
	const DUSKNOIR     ; a7
	const MAGNEMITE    ; a8
	const MAGNETON     ; a9
	const MAGNEZONE    ; aa
	const EELEKTROSS   ; ab
	const SHUCKLE      ; ac
	const CORSOLA      ; ad
	const CHINCHOU     ; ae
	const LANTURN      ; af
	const TENTACOOL    ; b0
	const TENTACRUEL   ; b1
	const HORSEA       ; b2
	const SEADRA       ; b3
	const KINGDRA      ; b4
	const DHELMISE     ; b5
	const DRAGALGE     ; b6
	const CLEFAIRY     ; b7
	const CLEFABLE     ; b8
	const SOLROCK      ; b9
	const LUNATONE     ; ba
	const SQUIRTLE     ; bb
	const WARTORTLE    ; bc
	const BLASTOISE    ; bd
	const HONCHKROW    ; be
	const MARSHTOMP    ; bf
	const SWAMPERT     ; c0
	const JUMPLUFF     ; c1
	const SNOVER       ; c2
	const ABOMASNOW    ; c3
	const GROVYLE      ; c4
	const SCEPTILE     ; c5
	const DELIBIRD     ; c6
	const JYNX         ; c7
	const SNORUNT      ; c8
	const GLALIE       ; c9
	const FROSLASS     ; ca
	const PILOSWINE    ; cb
	const MAMOSWINE    ; cc
	const SNEASEL      ; cd
	const WEAVILE      ; ce
	const SNEASLER     ; cf
	const CRABOMINABLE ; d0
	const DONDOZO      ; d1
	const CYCLIZAR     ; d2
	const SKARMORY     ; d3
	const TORTERRA     ; d4
	const CHANDELURE   ; d5
	const MIMIKYU      ; d6
	const DUGTRIO_A    ; d7
	const LUCARIO      ; d8
	const AGGRON       ; d9
	const AEGISLASH    ; da
	const MISDREAVUS   ; db
	const MISMAGIUS    ; dc
	const CHANSEY      ; dd
	const BLISSEY      ; de
	const PRIMARINA    ; df
	const EXPLOUD      ; e0
	const SNORLAX      ; e1
	const HAXORUS      ; e2
	const DRAGONITE    ; e3
	const TYRANITAR    ; e4
	const SALAMENCE    ; e5
	const METAGROSS    ; e6
	const HYDREIGON    ; e7
	const GOODRA       ; e8
	const DRAGAPULT    ; e9
	const BAXCALIBUR   ; ea
	const PORYGON      ; eb
	const PORYGON2     ; ec
	const PORYGONZ     ; ed
	const OMANYTE      ; ee
	const OMASTAR      ; ef
	const LILEEP       ; f0
	const CRADILY      ; f1
	const AERODACTYL   ; f2
	const DURALUDON    ; f3
	const ROTOM        ; f4
	const ABSOL        ; f5
	const GHOLDENGO    ; f6
	const VOLCANION    ; f7
	const DARKRAI      ; f8
	const MELMETAL     ; f9
	const ARTICUNO     ; fa
	const ZAPDOS       ; fb
	const MOLTRES      ; fc
	const LUGIA        ; fd
	const RAIKOU       ; fe
	const ENTEI        ; ff
	const SUICUNE      ; 100
	const HO_OH        ; 101
	const UNOWN        ; 102
	const NOWN         ; 103
	const JIRACHI      ; 104
	const CELEBI       ; 105
	const DITTO        ; 106
	const MEW          ; 107
	const MEWTWO       ; 108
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
