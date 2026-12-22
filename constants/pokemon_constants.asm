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
	const CYNDAQUIL    ; 1
	const QUILAVA      ; 2
	const TYPHLOSION   ; 3
	const TOTODILE     ; 4
	const CROCONAW     ; 5
	const FERALIGATR   ; 6
	const CHIKORITA    ; 7
	const BAYLEEF      ; 8
	const MEGANIUM     ; 9
	const TOGEPI       ; a
	const TOGETIC      ; b
	const TOGEKISS     ; c
	const PIKACHU      ; d
	const RAICHU       ; e
	const EEVEE        ; f
	const ESPEON       ; 10
	const FLAREON      ; 11
	const GLACEON      ; 12
	const JOLTEON      ; 13
	const LEAFEON      ; 14
	const SYLVEON      ; 15
	const UMBREON      ; 16
	const VAPOREON     ; 17
	const KIRLIA       ; 18
	const GARDEVOIR    ; 19
	const GALLADE      ; 1a
	const WURMPLE      ; 1b
	const SILCOON      ; 1c
	const BEAUTIFLY    ; 1d
	const CASCOON      ; 1e
	const DUSTOX       ; 1f
	const BUNEARY      ; 20
	const LOPUNNY      ; 21
	const JOLTIK       ; 22
	const GALVANTULA   ; 23
	const PIDGEY       ; 24
	const PIDGEOTTO    ; 25
	const PIDGEOT      ; 26
	const SPINARAK     ; 27
	const ARIADOS      ; 28
	const HOOTHOOT     ; 29
	const NOCTOWL      ; 2a
	const ZUBAT        ; 2b
	const GOLBAT       ; 2c
	const CROBAT       ; 2d
	const PHANPY       ; 2e
	const DONPHAN      ; 2f
	const BALTOY       ; 30
	const CLAYDOL      ; 31
	const BRONZOR      ; 32
	const BRONZONG     ; 33
	const BELLSPROUT   ; 34
	const WEEPINBELL   ; 35
	const VICTREEBEL   ; 36
	const FLAAFFY      ; 37
	const AMPHAROS     ; 38
	const MARILL       ; 39
	const AZUMARILL    ; 3a
	const POLIWAG      ; 3b
	const POLIWHIRL    ; 3c
	const POLIWRATH    ; 3d
	const POLITOED     ; 3e
	const DRILBUR      ; 3f
	const EXCADRILL    ; 40
	const TEDDIURSA    ; 41
	const URSARING     ; 42
	const URSALUNA     ; 43
	const URSALUNA_B   ; 44
	const MAWILE       ; 45
	const RHYHORN      ; 46
	const RHYDON       ; 47
	const RHYPERIOR    ; 48
	const DUOSION      ; 49
	const REUNICLUS    ; 4a
	const GASTLY       ; 4b
	const HAUNTER      ; 4c
	const GENGAR       ; 4d
	const SMEARGLE     ; 4e
	const COTTONEE     ; 4f
	const WHIMSICOTT   ; 50
	const SWABLU       ; 51
	const ALTARIA      ; 52
	const YANMA        ; 53
	const YANMEGA      ; 54
	const SKORUPI      ; 55
	const DRAPION      ; 56
	const WOOPER       ; 57
	const QUAGSIRE     ; 58
	const HOUNDOUR     ; 59
	const HOUNDOOM     ; 5a
	const MAGIKARP     ; 5b
	const GYARADOS     ; 5c
	const FEEBAS       ; 5d
	const MILOTIC      ; 5e
	const GLIGAR       ; 5f
	const GLISCOR      ; 60
	const MACHOP       ; 61
	const MACHOKE      ; 62
	const MACHAMP      ; 63
	const GABITE       ; 64
	const GARCHOMP     ; 65
	const ONIX         ; 66
	const STEELIX      ; 67
	const DODUO        ; 68
	const DODRIO       ; 69
	const PONYTA       ; 6a
	const RAPIDASH     ; 6b
	const SLOWPOKE     ; 6c
	const SLOWBRO      ; 6d
	const SLOWKING     ; 6e
	const SHROOMISH    ; 6f
	const BRELOOM      ; 70
	const FOONGUS      ; 71
	const AMOONGUSS    ; 72
	const VENIPEDE     ; 73
	const WHIRLIPEDE   ; 74
	const SCOLIPEDE    ; 75
	const LARVESTA     ; 76
	const VOLCARONA    ; 77
	const SCYTHER      ; 78
	const SCIZOR       ; 79
	const KLEAVOR      ; 7a
	const MANKEY       ; 7b
	const PRIMEAPE     ; 7c
	const ANNIHILAPE   ; 7d
	const FERROSEED    ; 7e
	const FERROTHORN   ; 7f
	const HERACROSS    ; 80
	const ROSELIA      ; 81
	const ROSERADE     ; 82
	const ABRA         ; 83
	const KADABRA      ; 84
	const ALAKAZAM     ; 85
	const MEOWTH       ; 86
	const PERSIAN      ; 87
	const SNUBBULL     ; 88
	const GRANBULL     ; 89
	const DROWZEE      ; 8a
	const HYPNO        ; 8b
	const MR__MIME     ; 8c
	const VULPIX       ; 8d
	const NINETALES    ; 8e
	const NINETALES_A  ; 8f
	const BULBASAUR    ; 90
	const IVYSAUR      ; 91
	const VENUSAUR     ; 92
	const SUDOWOODO    ; 93
	const KOFFING      ; 94
	const WEEZING      ; 95
	const GRIMER       ; 96
	const MUK          ; 97
	const MAGMAR       ; 98
	const MAGMORTAR    ; 99
	const SABLEYE      ; 9a
	const CHARMANDER   ; 9b
	const CHARMELEON   ; 9c
	const CHARIZARD    ; 9d
	const MILTANK      ; 9e
	const TAUROS       ; 9f
	const COMBUSKEN    ; a0
	const BLAZIKEN     ; a1
	const LAPRAS       ; a2
	const SHELLDER     ; a3
	const CLOYSTER     ; a4
	const STARYU       ; a5
	const STARMIE      ; a6
	const VIKAVOLT     ; a7

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a8
	const DUSCLOPS     ; a9
	const DUSKNOIR     ; aa
	const MAGNEMITE    ; ab
	const MAGNETON     ; ac
	const MAGNEZONE    ; ad
	const EELEKTROSS   ; ae
	const SHUCKLE      ; af
	const CORSOLA      ; b0
	const CHINCHOU     ; b1
	const LANTURN      ; b2
	const TENTACOOL    ; b3
	const TENTACRUEL   ; b4
	const HORSEA       ; b5
	const SEADRA       ; b6
	const KINGDRA      ; b7
	const DHELMISE     ; b8
	const DRAGALGE     ; b9
	const CLEFAIRY     ; ba
	const CLEFABLE     ; bb
	const SOLROCK      ; bc
	const LUNATONE     ; bd
	const SQUIRTLE     ; be
	const WARTORTLE    ; bf
	const BLASTOISE    ; c0
	const HONCHKROW    ; c1
	const MARSHTOMP    ; c2
	const SWAMPERT     ; c3
	const JUMPLUFF     ; c4
	const SNOVER       ; c5
	const ABOMASNOW    ; c6
	const GROVYLE      ; c7
	const SCEPTILE     ; c8
	const DELIBIRD     ; c9
	const JYNX         ; ca
	const SNORUNT      ; cb
	const GLALIE       ; cc
	const FROSLASS     ; cd
	const PILOSWINE    ; ce
	const MAMOSWINE    ; cf
	const SNEASEL      ; d0
	const WEAVILE      ; d1
	const SNEASLER     ; d2
	const CRABOMINABLE ; d3
	const DONDOZO      ; d4
	const CYCLIZAR     ; d5
	const SKARMORY     ; d6
	const TORTERRA     ; d7
	const CHANDELURE   ; d8
	const MIMIKYU      ; d9
	const DUGTRIO_A    ; da
	const LUCARIO      ; db
	const AGGRON       ; dc
	const AEGISLASH    ; dd
	const MISDREAVUS   ; de
	const MISMAGIUS    ; df
	const CHANSEY      ; e0
	const BLISSEY      ; e1
	const PRIMARINA    ; e2
	const EXPLOUD      ; e3
	const SNORLAX      ; e4
	const HAXORUS      ; e5
	const DRAGONITE    ; e6
	const TYRANITAR    ; e7
	const SALAMENCE    ; e8
	const METAGROSS    ; e9
	const HYDREIGON    ; ea
	const GOODRA       ; eb
	const DRAGAPULT    ; ec
	const BAXCALIBUR   ; ed
	const PORYGON      ; ee
	const PORYGON2     ; ef
	const PORYGONZ     ; f0
	const OMANYTE      ; f1
	const OMASTAR      ; f2
	const LILEEP       ; f3
	const CRADILY      ; f4
	const AERODACTYL   ; f5
	const DURALUDON    ; f6
	const ROTOM        ; f7
	const ABSOL        ; f8
	const GHOLDENGO    ; f9
	const VOLCANION    ; fa
	const DARKRAI      ; fb
	const MELMETAL     ; fc
	const ARTICUNO     ; fd
	const ZAPDOS       ; fe
	const MOLTRES      ; ff
	const LUGIA        ; 100
	const RAIKOU       ; 101
	const ENTEI        ; 102
	const SUICUNE      ; 103
	const HO_OH        ; 104
	const UNOWN        ; 105
	const NOWN         ; 106
	const JIRACHI      ; 107
	const CELEBI       ; 108
	const DITTO        ; 109
	const MEW          ; 10a
	const MEWTWO       ; 10b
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
