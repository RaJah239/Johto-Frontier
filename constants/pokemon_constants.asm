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
	const TOGEPI     ; 7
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
	const DUOSION      ; 40
	const REUNICLUS    ; 41
	const HAUNTER      ; 42
	const GENGAR       ; 43
	const SMEARGLE     ; 44
	const COTTONEE     ; 45
	const WHIMSICOTT   ; 46
	const SWABLU       ; 47
	const ALTARIA      ; 48
	const YANMA        ; 49
	const YANMEGA      ; 4a
	const SKORUPI      ; 4b
	const DRAPION      ; 4c
	const WOOPER       ; 4d
	const QUAGSIRE     ; 4e
	const HOUNDOUR     ; 4f
	const HOUNDOOM     ; 50
	const MAGIKARP     ; 51
	const GYARADOS     ; 52
	const FEEBAS       ; 53
	const MILOTIC      ; 54
	const GLIGAR       ; 55
	const GLISCOR      ; 56
	const MACHOKE      ; 57
	const MACHAMP      ; 58
	const GABITE       ; 59
	const GARCHOMP     ; 5a
	const ONIX         ; 5b
	const STEELIX      ; 5c
	const DODUO        ; 5d
	const DODRIO       ; 5e
	const PONYTA       ; 5f
	const RAPIDASH     ; 60
	const SLOWPOKE     ; 61
	const SLOWBRO      ; 62
	const SLOWKING     ; 63
	const SHROOMISH    ; 64
	const BRELOOM      ; 65
	const FOONGUS      ; 66
	const AMOONGUSS    ; 67
	const VENIPEDE     ; 68
	const WHIRLIPEDE   ; 69
	const SCOLIPEDE    ; 6a
	const LARVESTA     ; 6b
	const VOLCARONA    ; 6c
	const SCYTHER      ; 6d
	const SCIZOR       ; 6e
	const KLEAVOR      ; 6f
	const MANKEY       ; 70
	const PRIMEAPE     ; 71
	const ANNIHILAPE   ; 72
	const FERROSEED    ; 73
	const FERROTHORN   ; 74
	const HERACROSS    ; 75
	const ROSELIA      ; 76
	const ROSERADE     ; 77
	const KADABRA      ; 78
	const ALAKAZAM     ; 79
	const MEOWTH       ; 7a
	const PERSIAN      ; 7b
	const SNUBBULL     ; 7c
	const GRANBULL     ; 7d
	const DROWZEE      ; 7e
	const HYPNO        ; 7f
	const MR__MIME     ; 80
	const VULPIX       ; 81
	const NINETALES    ; 82
	const NINETALES_A  ; 83
	const IVYSAUR      ; 84
	const VENUSAUR     ; 85
	const SUDOWOODO    ; 86
	const KOFFING      ; 87
	const WEEZING      ; 88
	const GRIMER       ; 89
	const MUK          ; 8a
	const SABLEYE      ; 8b
	const CHARMELEON   ; 8c
	const CHARIZARD    ; 8d
	const MILTANK      ; 8e
	const TAUROS       ; 8f
	const COMBUSKEN    ; 90
	const BLAZIKEN     ; 91
	const LAPRAS       ; 92
	const SHELLDER     ; 93
	const CLOYSTER     ; 94
	const STARYU       ; 95
	const STARMIE      ; 96
	const VIKAVOLT     ; 97

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; 98
	const DUSCLOPS     ; 99
	const DUSKNOIR     ; 9a
	const MAGNETON     ; 9b
	const MAGNEZONE    ; 9c
	const EELEKTROSS   ; 9d
	const SHUCKLE      ; 9e
	const CORSOLA      ; 9f
	const CHINCHOU     ; a0
	const LANTURN      ; a1
	const TENTACOOL    ; a2
	const TENTACRUEL   ; a3
	const SEADRA       ; a4
	const KINGDRA      ; a5
	const DHELMISE     ; a6
	const DRAGALGE     ; a7
	const CLEFAIRY     ; a8
	const CLEFABLE     ; a9
	const SOLROCK      ; aa
	const LUNATONE     ; ab
	const WARTORTLE    ; ac
	const BLASTOISE    ; ad
	const HONCHKROW    ; ae
	const MARSHTOMP    ; af
	const SWAMPERT     ; b0
	const JUMPLUFF     ; b1
	const SNOVER       ; b2
	const ABOMASNOW    ; b3
	const GROVYLE      ; b4
	const SCEPTILE     ; b5
	const DELIBIRD     ; b6
	const JYNX         ; b7
	const SNORUNT      ; b8
	const GLALIE       ; b9
	const FROSLASS     ; ba
	const PILOSWINE    ; bb
	const MAMOSWINE    ; bc
	const SNEASEL      ; bd
	const WEAVILE      ; be
	const SNEASLER     ; bf
	const CRABOMINABLE ; c0
	const DONDOZO      ; c1
	const CYCLIZAR     ; c2
	const RHYDON       ; c3
	const RHYPERIOR    ; c4
	const SKARMORY     ; c5
	const TORTERRA     ; c6
	const CHANDELURE   ; c7
	const MIMIKYU      ; c8
	const DUGTRIO_A    ; c9
	const LUCARIO      ; ca
	const AGGRON       ; cb
	const AEGISLASH    ; cc
	const MISDREAVUS   ; cd
	const MISMAGIUS    ; ce
	const CHANSEY      ; cf
	const BLISSEY      ; d0
	const MAGMORTAR    ; d1
	const PRIMARINA    ; d2
	const EXPLOUD      ; d3
	const SNORLAX      ; d4
	const HAXORUS      ; d5
	const DRAGONITE    ; d6
	const TYRANITAR    ; d7
	const SALAMENCE    ; d8
	const METAGROSS    ; d9
	const HYDREIGON    ; da
	const GOODRA       ; db
	const DRAGAPULT    ; dc
	const BAXCALIBUR   ; dd
	const PORYGON      ; de
	const PORYGON2     ; df
	const PORYGONZ     ; e0
	const OMANYTE      ; e1
	const OMASTAR      ; e2
	const LILEEP       ; e3
	const CRADILY      ; e4
	const AERODACTYL   ; e5
	const DURALUDON    ; e6
	const ROTOM        ; e7
	const ABSOL        ; e8
	const GHOLDENGO    ; e9
	const VOLCANION    ; ea
	const DARKRAI      ; eb
	const MELMETAL     ; ec
	const ARTICUNO     ; ed
	const ZAPDOS       ; ee
	const MOLTRES      ; ef
	const LUGIA        ; f0
	const RAIKOU       ; f1
	const ENTEI        ; f2
	const SUICUNE      ; f3
	const HO_OH        ; f4
	const UNOWN        ; f5
	const NOWN         ; f6
	const JIRACHI      ; f7
	const CELEBI       ; f8
	const DITTO        ; f9
	const MEW          ; fa
	const MEWTWO       ; fb
DEF NUM_POKEMON EQU const_value - 1
	const EGG        ; fd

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
; Each override entry is: species, flags, normal colors (4 bytes), shiny colors (4 bytes).
DEF MAX_MON_PAL_OVERRIDES EQU 32
DEF MON_PAL_OVERRIDE_SIZE EQU 10
; Bits in the flags byte.
DEF MON_PAL_FLAG_NORMAL EQU 0
DEF MON_PAL_FLAG_SHINY EQU 1
