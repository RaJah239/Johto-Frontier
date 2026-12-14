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
	const URSARING     ; 3b
	const URSALUNA     ; 3c
	const URSALUNA_B   ; 3d
	const MAWILE       ; 3e
	const DUOSION      ; 3f
	const REUNICLUS    ; 40
	const HAUNTER      ; 41
	const GENGAR       ; 42
	const SMEARGLE     ; 43
	const COTTONEE     ; 44
	const WHIMSICOTT   ; 45
	const SWABLU       ; 46
	const ALTARIA      ; 47
	const YANMA        ; 48
	const YANMEGA      ; 49
	const SKORUPI      ; 4a
	const DRAPION      ; 4b
	const WOOPER       ; 4c
	const QUAGSIRE     ; 4d
	const HOUNDOUR     ; 4e
	const HOUNDOOM     ; 4f
	const MAGIKARP     ; 50
	const GYARADOS     ; 51
	const FEEBAS       ; 52
	const MILOTIC      ; 53
	const GLIGAR       ; 54
	const GLISCOR      ; 55
	const MACHOKE      ; 56
	const MACHAMP      ; 57
	const GABITE       ; 58
	const GARCHOMP     ; 59
	const ONIX         ; 5a
	const STEELIX      ; 5b
	const DODUO        ; 5c
	const DODRIO       ; 5d
	const PONYTA       ; 5e
	const RAPIDASH     ; 5f
	const SLOWPOKE     ; 60
	const SLOWBRO      ; 61
	const SLOWKING     ; 62
	const SHROOMISH    ; 63
	const BRELOOM      ; 64
	const FOONGUS      ; 65
	const AMOONGUSS    ; 66
	const VENIPEDE     ; 67
	const WHIRLIPEDE   ; 68
	const SCOLIPEDE    ; 69
	const LARVESTA     ; 6a
	const VOLCARONA    ; 6b
	const SCYTHER      ; 6c
	const SCIZOR       ; 6d
	const KLEAVOR      ; 6e
	const MANKEY       ; 6f
	const PRIMEAPE     ; 70
	const ANNIHILAPE   ; 71
	const FERROSEED    ; 72
	const FERROTHORN   ; 73
	const HERACROSS    ; 74
	const ROSELIA      ; 75
	const ROSERADE     ; 76
	const KADABRA      ; 77
	const ALAKAZAM     ; 78
	const MEOWTH       ; 79
	const PERSIAN      ; 7a
	const SNUBBULL     ; 7b
	const GRANBULL     ; 7c
	const DROWZEE      ; 7d
	const HYPNO        ; 7e
	const MR__MIME     ; 7f
	const VULPIX       ; 80
	const NINETALES    ; 81
	const NINETALES_A  ; 82
	const IVYSAUR      ; 83
	const VENUSAUR     ; 84
	const SUDOWOODO    ; 85
	const KOFFING      ; 86
	const WEEZING      ; 87
	const GRIMER       ; 88
	const MUK          ; 89
	const SABLEYE      ; 8a
	const CHARMELEON   ; 8b
	const CHARIZARD    ; 8c
	const MILTANK      ; 8d
	const TAUROS       ; 8e
	const COMBUSKEN    ; 8f
	const BLAZIKEN     ; 90
	const LAPRAS       ; 91
	const SHELLDER     ; 92
	const CLOYSTER     ; 93
	const STARYU       ; 94
	const STARMIE      ; 95
	const VIKAVOLT     ; 96

	; second 101 pokemon
DEF JOHTO_POKEMON EQU const_value
	const ELECTABUZZ   ; 97
	const DUSCLOPS     ; 98
	const DUSKNOIR     ; 99
	const MAGNETON     ; 9a
	const MAGNEZONE    ; 9b
	const EELEKTROSS   ; 9c
	const SHUCKLE      ; 9d
	const CORSOLA      ; 9e
	const CHINCHOU     ; 9f
	const LANTURN      ; a0
	const TENTACOOL    ; a1
	const TENTACRUEL   ; a2
	const SEADRA       ; a3
	const KINGDRA      ; a4
	const DHELMISE     ; a5
	const DRAGALGE     ; a6
	const CLEFAIRY     ; a7
	const CLEFABLE     ; a8
	const SOLROCK      ; a9
	const LUNATONE     ; aa
	const WARTORTLE    ; ab
	const BLASTOISE    ; ac
	const HONCHKROW    ; ad
	const MARSHTOMP    ; ae
	const SWAMPERT     ; af
	const JUMPLUFF     ; b0
	const SNOVER       ; b1
	const ABOMASNOW    ; b2
	const GROVYLE      ; b3
	const SCEPTILE     ; b4
	const DELIBIRD     ; b5
	const JYNX         ; b6
	const SNORUNT      ; b7
	const GLALIE       ; b8
	const FROSLASS     ; b9
	const PILOSWINE    ; ba
	const MAMOSWINE    ; bb
	const SNEASEL      ; bc
	const WEAVILE      ; bd
	const SNEASLER     ; be
	const CRABOMINABLE ; bf
	const DONDOZO      ; c0
	const CYCLIZAR     ; c1
	const RHYDON       ; c2
	const RHYPERIOR    ; c3
	const SKARMORY     ; c4
	const TORTERRA     ; c5
	const CHANDELURE   ; c6
	const MIMIKYU      ; c7
	const DUGTRIO_A    ; c8
	const LUCARIO      ; c9
	const AGGRON       ; ca
	const AEGISLASH    ; cb
	const MISDREAVUS   ; cc
	const MISMAGIUS    ; cd
	const CHANSEY      ; ce
	const BLISSEY      ; cf
	const MAGMORTAR    ; d0
	const PRIMARINA    ; d1
	const EXPLOUD      ; d2
	const SNORLAX      ; d3
	const HAXORUS      ; d4
	const DRAGONITE    ; d5
	const TYRANITAR    ; d6
	const SALAMENCE    ; d7
	const METAGROSS    ; d8
	const HYDREIGON    ; d9
	const GOODRA       ; da
	const DRAGAPULT    ; db
	const BAXCALIBUR   ; dc
	const PORYGON      ; dd
	const PORYGON2     ; de
	const PORYGONZ     ; df
	const OMANYTE      ; e0
	const OMASTAR      ; e1
	const LILEEP       ; e2
	const CRADILY      ; e3
	const AERODACTYL   ; e4
	const DURALUDON    ; e5
	const ROTOM        ; e6
	const ABSOL        ; e7
	const GHOLDENGO    ; e8
	const VOLCANION    ; e9
	const DARKRAI      ; ea
	const MELMETAL     ; eb
	const ARTICUNO     ; ec
	const ZAPDOS       ; ed
	const MOLTRES      ; ee
	const LUGIA        ; ef
	const RAIKOU       ; f0
	const ENTEI        ; f1
	const SUICUNE      ; f2
	const HO_OH        ; f3
	const UNOWN        ; f4
	const NOWN         ; f5
	const JIRACHI      ; f6
	const CELEBI       ; f7
	const DITTO        ; f8
	const MEW          ; f9
	const MEWTWO       ; fa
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
