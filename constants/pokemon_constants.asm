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
	const ABRA         ; 7e
	const KADABRA      ; 7f
	const ALAKAZAM     ; 80
	const MEOWTH       ; 81
	const PERSIAN      ; 82
	const SNUBBULL     ; 83
	const GRANBULL     ; 84
	const DROWZEE      ; 85
	const HYPNO        ; 86
	const MR__MIME     ; 87
	const VULPIX       ; 88
	const NINETALES    ; 89
	const NINETALES_A  ; 8a
	const BULBASAUR    ; 8b
	const IVYSAUR      ; 8c
	const VENUSAUR     ; 8d
	const SUDOWOODO    ; 8e
	const KOFFING      ; 8f
	const WEEZING      ; 90
	const GRIMER       ; 91
	const MUK          ; 92
	const MAGMAR       ; 93
	const MAGMORTAR    ; 94
	const SABLEYE      ; 95
	const CHARMANDER   ; 96
	const CHARMELEON   ; 97
	const CHARIZARD    ; 98
	const MILTANK      ; 99
	const TAUROS       ; 9a
	const COMBUSKEN    ; 9b
	const BLAZIKEN     ; 9c
	const LAPRAS       ; 9d
	const SHELLDER     ; 9e
	const CLOYSTER     ; 9f
	const STARYU       ; a0
	const STARMIE      ; a1
	const VIKAVOLT     ; a2

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a3
	const DUSCLOPS     ; a4
	const DUSKNOIR     ; a5
	const MAGNETON     ; a6
	const MAGNEZONE    ; a7
	const EELEKTROSS   ; a8
	const SHUCKLE      ; a9
	const CORSOLA      ; aa
	const CHINCHOU     ; ab
	const LANTURN      ; ac
	const TENTACOOL    ; ad
	const TENTACRUEL   ; ae
	const SEADRA       ; af
	const KINGDRA      ; b0
	const DHELMISE     ; b1
	const DRAGALGE     ; b2
	const CLEFAIRY     ; b3
	const CLEFABLE     ; b4
	const SOLROCK      ; b5
	const LUNATONE     ; b6
	const SQUIRTLE     ; b7
	const WARTORTLE    ; b8
	const BLASTOISE    ; b9
	const HONCHKROW    ; ba
	const MARSHTOMP    ; bb
	const SWAMPERT     ; bc
	const JUMPLUFF     ; bd
	const SNOVER       ; be
	const ABOMASNOW    ; bf
	const GROVYLE      ; c0
	const SCEPTILE     ; c1
	const DELIBIRD     ; c2
	const JYNX         ; c3
	const SNORUNT      ; c4
	const GLALIE       ; c5
	const FROSLASS     ; c6
	const PILOSWINE    ; c7
	const MAMOSWINE    ; c8
	const SNEASEL      ; c9
	const WEAVILE      ; ca
	const SNEASLER     ; cb
	const CRABOMINABLE ; cc
	const DONDOZO      ; cd
	const CYCLIZAR     ; ce
	const SKARMORY     ; cf
	const TORTERRA     ; d0
	const CHANDELURE   ; d1
	const MIMIKYU      ; d2
	const DUGTRIO_A    ; d3
	const LUCARIO      ; d4
	const AGGRON       ; d5
	const AEGISLASH    ; d6
	const MISDREAVUS   ; d7
	const MISMAGIUS    ; d8
	const CHANSEY      ; d9
	const BLISSEY      ; da
	const PRIMARINA    ; db
	const EXPLOUD      ; dc
	const SNORLAX      ; dd
	const HAXORUS      ; de
	const DRAGONITE    ; df
	const TYRANITAR    ; e0
	const SALAMENCE    ; e1
	const METAGROSS    ; e2
	const HYDREIGON    ; e3
	const GOODRA       ; e4
	const DRAGAPULT    ; e5
	const BAXCALIBUR   ; e6
	const PORYGON      ; e7
	const PORYGON2     ; e8
	const PORYGONZ     ; e9
	const OMANYTE      ; ea
	const OMASTAR      ; eb
	const LILEEP       ; ec
	const CRADILY      ; ed
	const AERODACTYL   ; ee
	const DURALUDON    ; ef
	const ROTOM        ; f0
	const ABSOL        ; f1
	const GHOLDENGO    ; f2
	const VOLCANION    ; f3
	const DARKRAI      ; f4
	const MELMETAL     ; f5
	const ARTICUNO     ; f6
	const ZAPDOS       ; f7
	const MOLTRES      ; f8
	const LUGIA        ; f9
	const RAIKOU       ; fa
	const ENTEI        ; fb
	const SUICUNE      ; fc
	const HO_OH        ; fd
	const UNOWN        ; fe
	const NOWN         ; ff
	const JIRACHI      ; 100
	const CELEBI       ; 101
	const DITTO        ; 102
	const MEW          ; 103
	const MEWTWO       ; 104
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
