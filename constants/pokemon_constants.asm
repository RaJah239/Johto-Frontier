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
	const CHARMELEON   ; 92
	const CHARIZARD    ; 93
	const MILTANK      ; 94
	const TAUROS       ; 95
	const COMBUSKEN    ; 96
	const BLAZIKEN     ; 97
	const LAPRAS       ; 98
	const SHELLDER     ; 99
	const CLOYSTER     ; 9a
	const STARYU       ; 9b
	const STARMIE      ; 9c
	const VIKAVOLT     ; 9d

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; 9e
	const DUSCLOPS     ; 9f
	const DUSKNOIR     ; a0
	const MAGNETON     ; a1
	const MAGNEZONE    ; a2
	const EELEKTROSS   ; a3
	const SHUCKLE      ; a4
	const CORSOLA      ; a5
	const CHINCHOU     ; a6
	const LANTURN      ; a7
	const TENTACOOL    ; a8
	const TENTACRUEL   ; a9
	const SEADRA       ; aa
	const KINGDRA      ; ab
	const DHELMISE     ; ac
	const DRAGALGE     ; ad
	const CLEFAIRY     ; ae
	const CLEFABLE     ; af
	const SOLROCK      ; b0
	const LUNATONE     ; b1
	const WARTORTLE    ; b2
	const BLASTOISE    ; b3
	const HONCHKROW    ; b4
	const MARSHTOMP    ; b5
	const SWAMPERT     ; b6
	const JUMPLUFF     ; b7
	const SNOVER       ; b8
	const ABOMASNOW    ; b9
	const GROVYLE      ; ba
	const SCEPTILE     ; bb
	const DELIBIRD     ; bc
	const JYNX         ; bd
	const SNORUNT      ; be
	const GLALIE       ; bf
	const FROSLASS     ; c0
	const PILOSWINE    ; c1
	const MAMOSWINE    ; c2
	const SNEASEL      ; c3
	const WEAVILE      ; c4
	const SNEASLER     ; c5
	const CRABOMINABLE ; c6
	const DONDOZO      ; c7
	const CYCLIZAR     ; c8
	const SKARMORY     ; c9
	const TORTERRA     ; ca
	const CHANDELURE   ; cb
	const MIMIKYU      ; cc
	const DUGTRIO_A    ; cd
	const LUCARIO      ; ce
	const AGGRON       ; cf
	const AEGISLASH    ; d0
	const MISDREAVUS   ; d1
	const MISMAGIUS    ; d2
	const CHANSEY      ; d3
	const BLISSEY      ; d4
	const PRIMARINA    ; d5
	const EXPLOUD      ; d6
	const SNORLAX      ; d7
	const HAXORUS      ; d8
	const DRAGONITE    ; d9
	const TYRANITAR    ; da
	const SALAMENCE    ; db
	const METAGROSS    ; dc
	const HYDREIGON    ; dd
	const GOODRA       ; de
	const DRAGAPULT    ; df
	const BAXCALIBUR   ; e0
	const PORYGON      ; e1
	const PORYGON2     ; e2
	const PORYGONZ     ; e3
	const OMANYTE      ; e4
	const OMASTAR      ; e5
	const LILEEP       ; e6
	const CRADILY      ; e7
	const AERODACTYL   ; e8
	const DURALUDON    ; e9
	const ROTOM        ; ea
	const ABSOL        ; eb
	const GHOLDENGO    ; ec
	const VOLCANION    ; ed
	const DARKRAI      ; ee
	const MELMETAL     ; ef
	const ARTICUNO     ; f0
	const ZAPDOS       ; f1
	const MOLTRES      ; f2
	const LUGIA        ; f3
	const RAIKOU       ; f4
	const ENTEI        ; f5
	const SUICUNE      ; f6
	const HO_OH        ; f7
	const UNOWN        ; f8
	const NOWN         ; f9
	const JIRACHI      ; fa
	const CELEBI       ; fb
	const DITTO        ; fc
	const MEW          ; fd
	const MEWTWO       ; fe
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
