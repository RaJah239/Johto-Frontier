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

	; first 168 pokemon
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
	const MAREEP       ; 37
	const FLAAFFY      ; 38
	const AMPHAROS     ; 39
	const MARILL       ; 3a
	const AZUMARILL    ; 3b
	const POLIWAG      ; 3c
	const POLIWHIRL    ; 3d
	const POLIWRATH    ; 3e
	const POLITOED     ; 3f
	const DRILBUR      ; 40
	const EXCADRILL    ; 41
	const TEDDIURSA    ; 42
	const URSARING     ; 43
	const URSALUNA     ; 44
	const URSALUNA_B   ; 45
	const MAWILE       ; 46
	const RHYHORN      ; 47
	const RHYDON       ; 48
	const RHYPERIOR    ; 49
	const DUOSION      ; 4a
	const REUNICLUS    ; 4b
	const GASTLY       ; 4c
	const HAUNTER      ; 4d
	const GENGAR       ; 4e
	const SMEARGLE     ; 4f
	const COTTONEE     ; 50
	const WHIMSICOTT   ; 51
	const SWABLU       ; 52
	const ALTARIA      ; 53
	const YANMA        ; 54
	const YANMEGA      ; 55
	const SKORUPI      ; 56
	const DRAPION      ; 57
	const WOOPER       ; 58
	const QUAGSIRE     ; 59
	const HOUNDOUR     ; 5a
	const HOUNDOOM     ; 5b
	const MAGIKARP     ; 5c
	const GYARADOS     ; 5d
	const FEEBAS       ; 5e
	const MILOTIC      ; 5f
	const GLIGAR       ; 60
	const GLISCOR      ; 61
	const MACHOP       ; 62
	const MACHOKE      ; 63
	const MACHAMP      ; 64
	const GABITE       ; 65
	const GARCHOMP     ; 66
	const ONIX         ; 67
	const STEELIX      ; 68
	const DODUO        ; 69
	const DODRIO       ; 6a
	const PONYTA       ; 6b
	const RAPIDASH     ; 6c
	const SLOWPOKE     ; 6d
	const SLOWBRO      ; 6e
	const SLOWKING     ; 6f
	const SHROOMISH    ; 70
	const BRELOOM      ; 71
	const FOONGUS      ; 72
	const AMOONGUSS    ; 73
	const VENIPEDE     ; 74
	const WHIRLIPEDE   ; 75
	const SCOLIPEDE    ; 76
	const LARVESTA     ; 77
	const VOLCARONA    ; 78
	const SCYTHER      ; 79
	const SCIZOR       ; 7a
	const KLEAVOR      ; 7b
	const MANKEY       ; 7c
	const PRIMEAPE     ; 7d
	const ANNIHILAPE   ; 7e
	const FERROSEED    ; 7f
	const FERROTHORN   ; 80
	const HERACROSS    ; 81
	const ROSELIA      ; 82
	const ROSERADE     ; 83
	const ABRA         ; 84
	const KADABRA      ; 85
	const ALAKAZAM     ; 86
	const MEOWTH       ; 87
	const PERSIAN      ; 88
	const SNUBBULL     ; 89
	const GRANBULL     ; 8a
	const DROWZEE      ; 8b
	const HYPNO        ; 8c
	const MR__MIME     ; 8d
	const VULPIX       ; 8e
	const NINETALES    ; 8f
	const NINETALES_A  ; 90
	const BULBASAUR    ; 91
	const IVYSAUR      ; 92
	const VENUSAUR     ; 93
	const SUDOWOODO    ; 94
	const KOFFING      ; 95
	const WEEZING      ; 96
	const GRIMER       ; 97
	const MUK          ; 98
	const MAGMAR       ; 99
	const MAGMORTAR    ; 9a
	const SABLEYE      ; 9b
	const CHARMANDER   ; 9c
	const CHARMELEON   ; 9d
	const CHARIZARD    ; 9e
	const MILTANK      ; 9f
	const TAUROS       ; a0
	const COMBUSKEN    ; a1
	const BLAZIKEN     ; a2
	const LAPRAS       ; a3
	const SHELLDER     ; a4
	const CLOYSTER     ; a5
	const STARYU       ; a6
	const STARMIE      ; a7
	const VIKAVOLT     ; a8

	; second 106 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; a9
	const DUSCLOPS     ; aa
	const DUSKNOIR     ; ab
	const MAGNEMITE    ; ac
	const MAGNETON     ; ad
	const MAGNEZONE    ; ae
	const EELEKTROSS   ; af
	const SHUCKLE      ; b0
	const CORSOLA      ; b1
	const CHINCHOU     ; b2
	const LANTURN      ; b3
	const TENTACOOL    ; b4
	const TENTACRUEL   ; b5
	const HORSEA       ; b6
	const SEADRA       ; b7
	const KINGDRA      ; b8
	const DHELMISE     ; b9
	const DRAGALGE     ; ba
	const CLEFAIRY     ; bb
	const CLEFABLE     ; bc
	const SOLROCK      ; bd
	const LUNATONE     ; be
	const SQUIRTLE     ; bf
	const WARTORTLE    ; c0
	const BLASTOISE    ; c1
	const MURKROW      ; c2
	const HONCHKROW    ; c3
	const MARSHTOMP    ; c4
	const SWAMPERT     ; c5
	const JUMPLUFF     ; c6
	const SNOVER       ; c7
	const ABOMASNOW    ; c8
	const GROVYLE      ; c9
	const SCEPTILE     ; ca
	const DELIBIRD     ; cb
	const JYNX         ; cc
	const SNORUNT      ; cd
	const GLALIE       ; ce
	const FROSLASS     ; cf
	const SWINUB       ; d0
	const PILOSWINE    ; d1
	const MAMOSWINE    ; d2
	const SNEASEL      ; d3
	const WEAVILE      ; d4
	const SNEASLER     ; d5
	const CRABOMINABLE ; d6
	const DONDOZO      ; d7
	const CYCLIZAR     ; d8
	const SKARMORY     ; d9
	const TORTERRA     ; da
	const CHANDELURE   ; db
	const MIMIKYU      ; dc
	const DUGTRIO_A    ; dd
	const LUCARIO      ; de
	const AGGRON       ; df
	const AEGISLASH    ; e0
	const MISDREAVUS   ; e1
	const MISMAGIUS    ; e2
	const CHANSEY      ; e3
	const BLISSEY      ; e4
	const PRIMARINA    ; e5
	const EXPLOUD      ; e6
	const SNORLAX      ; e7
	const HAXORUS      ; e8
	const DRATINI      ; e9
	const DRAGONAIR    ; ea
	const DRAGONITE    ; eb
	const LARVITAR     ; ec
	const PUPITAR      ; ed
	const TYRANITAR    ; ee
	const SALAMENCE    ; ef
	const METAGROSS    ; f0
	const HYDREIGON    ; f1
	const GOODRA       ; f2
	const DRAGAPULT    ; f3
	const BAXCALIBUR   ; f4
	const PORYGON      ; f5
	const PORYGON2     ; f6
	const PORYGONZ     ; f7
	const OMANYTE      ; f8
	const OMASTAR      ; f9
	const LILEEP       ; fa
	const CRADILY      ; fb
	const AERODACTYL   ; fc
	const DURALUDON    ; fd
	const ROTOM        ; fe
	const ABSOL        ; ff
	const GHOLDENGO    ; 100
	const VOLCANION    ; 101
	const DARKRAI      ; 102
	const MELMETAL     ; 103
	const ARTICUNO     ; 104
	const ZAPDOS       ; 105
	const MOLTRES      ; 106
	const LUGIA        ; 107
	const RAIKOU       ; 108
	const ENTEI        ; 109
	const SUICUNE      ; 10a
	const HO_OH        ; 10b
	const UNOWN        ; 10c
	const NOWN         ; 10d
	const JIRACHI      ; 10e
	const CELEBI       ; 10f
	const DITTO        ; 110
	const MEW          ; 111
	const MEWTWO       ; 112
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
