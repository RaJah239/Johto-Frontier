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
	const CROCONAW     ; 4
	const FERALIGATR   ; 5
	const CHIKORITA    ; 6
	const BAYLEEF      ; 7
	const MEGANIUM     ; 8
	const TOGEPI       ; 9
	const TOGETIC      ; a
	const TOGEKISS     ; b
	const PIKACHU      ; c
	const RAICHU       ; d
	const EEVEE        ; e
	const ESPEON       ; f
	const FLAREON      ; 10
	const GLACEON      ; 11
	const JOLTEON      ; 12
	const LEAFEON      ; 13
	const SYLVEON      ; 14
	const UMBREON      ; 15
	const VAPOREON     ; 16
	const KIRLIA       ; 17
	const GARDEVOIR    ; 18
	const GALLADE      ; 19
	const WURMPLE      ; 1a
	const SILCOON      ; 1b
	const BEAUTIFLY    ; 1c
	const CASCOON      ; 1d
	const DUSTOX       ; 1e
	const BUNEARY      ; 1f
	const LOPUNNY      ; 20
	const JOLTIK       ; 21
	const GALVANTULA   ; 22
	const PIDGEY       ; 23
	const PIDGEOTTO    ; 24
	const PIDGEOT      ; 25
	const SPINARAK     ; 26
	const ARIADOS      ; 27
	const HOOTHOOT     ; 28
	const NOCTOWL      ; 29
	const ZUBAT        ; 2a
	const GOLBAT       ; 2b
	const CROBAT       ; 2c
	const PHANPY       ; 2d
	const DONPHAN      ; 2e
	const BALTOY       ; 2f
	const CLAYDOL      ; 30
	const BRONZOR      ; 31
	const BRONZONG     ; 32
	const BELLSPROUT   ; 33
	const WEEPINBELL   ; 34
	const VICTREEBEL   ; 35
	const FLAAFFY      ; 36
	const AMPHAROS     ; 37
	const MARILL       ; 38
	const AZUMARILL    ; 39
	const POLIWAG      ; 3a
	const POLIWHIRL    ; 3b
	const POLIWRATH    ; 3c
	const POLITOED     ; 3d
	const DRILBUR      ; 3e
	const EXCADRILL    ; 3f
	const TEDDIURSA    ; 40
	const URSARING     ; 41
	const URSALUNA     ; 42
	const URSALUNA_B   ; 43
	const MAWILE       ; 44
	const RHYHORN      ; 45
	const RHYDON       ; 46
	const RHYPERIOR    ; 47
	const DUOSION      ; 48
	const REUNICLUS    ; 49
	const GASTLY       ; 4a
	const HAUNTER      ; 4b
	const GENGAR       ; 4c
	const SMEARGLE     ; 4d
	const COTTONEE     ; 4e
	const WHIMSICOTT   ; 4f
	const SWABLU       ; 50
	const ALTARIA      ; 51
	const YANMA        ; 52
	const YANMEGA      ; 53
	const SKORUPI      ; 54
	const DRAPION      ; 55
	const WOOPER       ; 56
	const QUAGSIRE     ; 57
	const HOUNDOUR     ; 58
	const HOUNDOOM     ; 59
	const MAGIKARP     ; 5a
	const GYARADOS     ; 5b
	const FEEBAS       ; 5c
	const MILOTIC      ; 5d
	const GLIGAR       ; 5e
	const GLISCOR      ; 5f
	const MACHOP       ; 60
	const MACHOKE      ; 61
	const MACHAMP      ; 62
	const GABITE       ; 63
	const GARCHOMP     ; 64
	const ONIX         ; 65
	const STEELIX      ; 66
	const DODUO        ; 67
	const DODRIO       ; 68
	const PONYTA       ; 69
	const RAPIDASH     ; 6a
	const SLOWPOKE     ; 6b
	const SLOWBRO      ; 6c
	const SLOWKING     ; 6d
	const SHROOMISH    ; 6e
	const BRELOOM      ; 6f
	const FOONGUS      ; 70
	const AMOONGUSS    ; 71
	const VENIPEDE     ; 72
	const WHIRLIPEDE   ; 73
	const SCOLIPEDE    ; 74
	const LARVESTA     ; 75
	const VOLCARONA    ; 76
	const SCYTHER      ; 77
	const SCIZOR       ; 78
	const KLEAVOR      ; 79
	const MANKEY       ; 7a
	const PRIMEAPE     ; 7b
	const ANNIHILAPE   ; 7c
	const FERROSEED    ; 7d
	const FERROTHORN   ; 7e
	const HERACROSS    ; 7f
	const ROSELIA      ; 80
	const ROSERADE     ; 81
	const ABRA         ; 82
	const KADABRA      ; 83
	const ALAKAZAM     ; 84
	const MEOWTH       ; 85
	const PERSIAN      ; 86
	const SNUBBULL     ; 87
	const GRANBULL     ; 88
	const DROWZEE      ; 89
	const HYPNO        ; 8a
	const MR__MIME     ; 8b
	const VULPIX       ; 8c
	const NINETALES    ; 8d
	const NINETALES_A  ; 8e
	const BULBASAUR    ; 8f
	const IVYSAUR      ; 90
	const VENUSAUR     ; 91
	const SUDOWOODO    ; 92
	const KOFFING      ; 93
	const WEEZING      ; 94
	const GRIMER       ; 95
	const MUK          ; 96
	const MAGMAR       ; 97
	const MAGMORTAR    ; 98
	const SABLEYE      ; 99
	const CHARMANDER   ; 9a
	const CHARMELEON   ; 9b
	const CHARIZARD    ; 9c
	const MILTANK      ; 9d
	const TAUROS       ; 9e
	const COMBUSKEN    ; 9f
	const BLAZIKEN     ; a0
	const LAPRAS       ; a1
	const SHELLDER     ; a2
	const CLOYSTER     ; a3
	const STARYU       ; a4
	const STARMIE      ; a5
	const VIKAVOLT     ; a6

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a7
	const DUSCLOPS     ; a8
	const DUSKNOIR     ; a9
	const MAGNEMITE    ; aa
	const MAGNETON     ; ab
	const MAGNEZONE    ; ac
	const EELEKTROSS   ; ad
	const SHUCKLE      ; ae
	const CORSOLA      ; af
	const CHINCHOU     ; b0
	const LANTURN      ; b1
	const TENTACOOL    ; b2
	const TENTACRUEL   ; b3
	const HORSEA       ; b4
	const SEADRA       ; b5
	const KINGDRA      ; b6
	const DHELMISE     ; b7
	const DRAGALGE     ; b8
	const CLEFAIRY     ; b9
	const CLEFABLE     ; ba
	const SOLROCK      ; bb
	const LUNATONE     ; bc
	const SQUIRTLE     ; bd
	const WARTORTLE    ; be
	const BLASTOISE    ; bf
	const HONCHKROW    ; c0
	const MARSHTOMP    ; c1
	const SWAMPERT     ; c2
	const JUMPLUFF     ; c3
	const SNOVER       ; c4
	const ABOMASNOW    ; c5
	const GROVYLE      ; c6
	const SCEPTILE     ; c7
	const DELIBIRD     ; c8
	const JYNX         ; c9
	const SNORUNT      ; ca
	const GLALIE       ; cb
	const FROSLASS     ; cc
	const PILOSWINE    ; cd
	const MAMOSWINE    ; ce
	const SNEASEL      ; cf
	const WEAVILE      ; d0
	const SNEASLER     ; d1
	const CRABOMINABLE ; d2
	const DONDOZO      ; d3
	const CYCLIZAR     ; d4
	const SKARMORY     ; d5
	const TORTERRA     ; d6
	const CHANDELURE   ; d7
	const MIMIKYU      ; d8
	const DUGTRIO_A    ; d9
	const LUCARIO      ; da
	const AGGRON       ; db
	const AEGISLASH    ; dc
	const MISDREAVUS   ; dd
	const MISMAGIUS    ; de
	const CHANSEY      ; df
	const BLISSEY      ; e0
	const PRIMARINA    ; e1
	const EXPLOUD      ; e2
	const SNORLAX      ; e3
	const HAXORUS      ; e4
	const DRAGONITE    ; e5
	const TYRANITAR    ; e6
	const SALAMENCE    ; e7
	const METAGROSS    ; e8
	const HYDREIGON    ; e9
	const GOODRA       ; ea
	const DRAGAPULT    ; eb
	const BAXCALIBUR   ; ec
	const PORYGON      ; ed
	const PORYGON2     ; ee
	const PORYGONZ     ; ef
	const OMANYTE      ; f0
	const OMASTAR      ; f1
	const LILEEP       ; f2
	const CRADILY      ; f3
	const AERODACTYL   ; f4
	const DURALUDON    ; f5
	const ROTOM        ; f6
	const ABSOL        ; f7
	const GHOLDENGO    ; f8
	const VOLCANION    ; f9
	const DARKRAI      ; fa
	const MELMETAL     ; fb
	const ARTICUNO     ; fc
	const ZAPDOS       ; fd
	const MOLTRES      ; fe
	const LUGIA        ; ff
	const RAIKOU       ; 100
	const ENTEI        ; 101
	const SUICUNE      ; 102
	const HO_OH        ; 103
	const UNOWN        ; 104
	const NOWN         ; 105
	const JIRACHI      ; 106
	const CELEBI       ; 107
	const DITTO        ; 108
	const MEW          ; 109
	const MEWTWO       ; 10a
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
