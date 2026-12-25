MACRO mon_cry
; index, pitch, length
	dw \1, \2, \3
ENDM

PokemonCries::
; entries correspond to constants/pokemon_constants.asm
	table_width MON_CRY_LENGTH, PokemonCries
	mon_cry CRY_CYNDAQUIL,   839,  128 ; CYNDAQUIL
	mon_cry CRY_CYNDAQUIL,    801,   288 ; QUILAVA
	mon_cry CRY_TYPHLOSION,  3840,   212 ; TYPHLOSION
	mon_cry CRY_TYPHLOSION,  $f00,  $0d4 ; TYPHLOSION_H
	mon_cry CRY_TOTODILE,   1132,  232 ; TOTODILE
	mon_cry CRY_TOTODILE,    1088,   272 ; CROCONAW
	mon_cry CRY_TOTODILE,    1020,   384 ; FERALIGATR
	mon_cry CRY_CHIKORITA,   -16,  176 ; CHIKORITA
	mon_cry CRY_CHIKORITA,    -34,   288 ; BAYLEEF
	mon_cry CRY_CHIKORITA,   -183,   512 ; MEGANIUM
	mon_cry CRY_TOGEPI,      $010,  $100 ; TOGEPI
	mon_cry CRY_TOGETIC,       59,    56 ; TOGETIC
	mon_cry CRY_TOGETIC,       59,    56 ; TOGEKISS
	mon_cry CRY_PICHU,     0,   320 ; PICHU
	mon_cry CRY_BULBASAUR,    238,   129 ; PIKACHU
	mon_cry CRY_RAICHU,       238,   136 ; RAICHU
	mon_cry CRY_VENONAT,      136,   224 ; EEVEE
	mon_cry CRY_AIPOM,        162,   320 ; ESPEON
	mon_cry CRY_VENONAT,       16,   160 ; FLAREON
	mon_cry CRY_VULPIX,       100,   240 ; GLACEON
	mon_cry CRY_VENONAT,       61,   256 ; JOLTEON
	mon_cry CRY_VULPIX,        40,   230 ; LEAFEON
	mon_cry CRY_VENONAT,     $0b0,  $16f ; SYLVEON Polisheddevs
	mon_cry CRY_VENONAT,     -233,   240 ; UMBREON
	mon_cry CRY_VENONAT,      170,   383 ; VAPOREON
	mon_cry CRY_BULBASAUR,   238,   129 ; RALTS
	mon_cry CRY_VILEPLUME,   $008,  $100 ; KIRLIA Celadonk
	mon_cry CRY_VILEPLUME,   $f22,   163 ; GARDEVOIR Celadonk
	mon_cry CRY_SPEAROW,     $070,  $170 ; GALLADE
	mon_cry CRY_CATERPIE,    $073,  $100 ; WURMPLE
	mon_cry CRY_BLASTOISE,   $182,  $091 ; SILCOON
	mon_cry CRY_CATERPIE,    $07b,  $0c0 ; BEAUTIFLY
	mon_cry CRY_BLASTOISE,   $192,  $091 ; CASCOON
	mon_cry CRY_WEEDLE,      $013,  $081 ; DUSTOX
	mon_cry CRY_BUNEARY,    -$012,  $09a ; BUNEARY Ax6
	mon_cry CRY_VULPIX,     -$00f,  $0a9 ; LOPUNNY Ax6
	mon_cry CRY_PIDGEY,      $16a,  $0d4 ; JOLTIK AzureKeys
	mon_cry CRY_NIDOQUEEN,   $035,  $0b6 ; GALVANTULA AzureKeys
	mon_cry CRY_PARAS,  $059,  $12a ; HELIOPTILE
	mon_cry CRY_HELIOLISK, -$005,  $0f8 ; HELIOLISK
	mon_cry CRY_PIDGEY,      223,  132 ; PIDGEY
	mon_cry CRY_PIDGEOTTO,     40,   320 ; PIDGEOTTO
	mon_cry CRY_PIDGEOTTO,     17,   383 ; PIDGEOT
	mon_cry CRY_SPINARAK,      17,   512 ; SPINARAK
	mon_cry CRY_SPINARAK,    -174,   482 ; ARIADOS
	mon_cry CRY_HOOTHOOT,     145,   216 ; HOOTHOOT
	mon_cry CRY_HOOTHOOT,       0,   416 ; NOCTOWL
	mon_cry CRY_SQUIRTLE,    224,  256 ; ZUBAT
	mon_cry CRY_SQUIRTLE,     250,   256 ; GOLBAT
	mon_cry CRY_SQUIRTLE,     -16,   320 ; CROBAT
	mon_cry CRY_SENTRET,       72,   560 ; PHANPY
	mon_cry CRY_DONPHAN,        0,   416 ; DONPHAN
	mon_cry CRY_SEEL,        $130,  $060 ; BALTOY SourApple
	mon_cry CRY_CLEFFA,      $e88,  $140 ; CLAYDOL SourApple
	mon_cry CRY_EKANS,       $101,  $086 ; BRONZOR Ax6
	mon_cry CRY_EKANS,       $12a,  $170 ; BRONZONG Ax6
	mon_cry CRY_PSYDUCK,       85,   129 ; BELLSPROUT
	mon_cry CRY_WEEPINBELL,    68,   160 ; WEEPINBELL
	mon_cry CRY_WEEPINBELL,   102,   332 ; VICTREEBEL
	mon_cry CRY_MAREEP,       34,  216 ; MAREEP
	mon_cry CRY_MAREEP,        -7,   384 ; FLAAFFY
	mon_cry CRY_AMPHAROS,    -124,   232 ; AMPHAROS
	mon_cry CRY_PICHU,  $f17,  $270 ; ELECTRIKE
	mon_cry CRY_MANECTRIC,  $f27,  $080 ; MANECTRIC
	mon_cry CRY_RATTATA,  $065,  $270 ; SHINX
	mon_cry CRY_PIDGEOTTO,  $010,  $180 ; LUXIO
	mon_cry CRY_RAICHU, -$038,  $0c8 ; LUXRAY
	mon_cry CRY_AZURILL,  $000,  $0ff ; AZURILL
	mon_cry CRY_MARILL,       283,   288 ; MARILL
	mon_cry CRY_MARILL,       182,   384 ; AZUMARILL
	mon_cry CRY_PIDGEY,      255,  383 ; POLIWAG
	mon_cry CRY_MARILL,       -40,   200 ; POLIWHIRL
	mon_cry CRY_MARILL,      -160,   300 ; POLIWRATH
	mon_cry CRY_MARILL,      -100,   260 ; POLITOED
	mon_cry CRY_SPINARAK,  $ff3,  $060 ; LOTAD
	mon_cry CRY_FEAROW,  $680,  $090 ; LOMBRE
	mon_cry CRY_KRABBY,  $0d0,  $0fa ; LUDICOLO
	mon_cry CRY_TEDDIURSA,  -$018,  $0b3 ; DRILBUR Ax6
	mon_cry CRY_NIDOQUEEN,  -$108,  $14d ; EXCADRILL Ax6
	mon_cry CRY_PIDGEOTTO, -$099,  $0f3 ; SANDILE
	mon_cry CRY_LAPRAS, -$1d8,  $15d ; KROKOROK
	mon_cry CRY_LAPRAS, -$209,  $1ca ; KROOKODILE
	mon_cry CRY_SLOWKING,  $104,  $200 ; ORTHWORM
	mon_cry CRY_TEDDIURSA,      $7a2,  $06e ; TEDDIURSA
	mon_cry CRY_TEDDIURSA,   1600,   216 ; URSARING
	mon_cry CRY_TEDDIURSA,   $58e,  $0c8 ; URSALUNA
	mon_cry CRY_TEDDIURSA,   $68c,  $0c8 ; URSALUNA_B
	mon_cry CRY_CLEFAIRY,     -40,   220 ; MAWILE
	mon_cry CRY_EKANS,  $200,  $090 ; SOLOSIS
	mon_cry CRY_CHARMANDER,      $000,  $100 ; RHYHORN
	mon_cry CRY_RHYDON,         0,   256 ; RHYDON
	mon_cry CRY_RHYDON,      -120,   450 ; RHYPERIOR SourApple
	mon_cry CRY_DROWZEE,       80,   200 ; DUOSION
	mon_cry CRY_DROWZEE,      -60,   300 ; REUNICLUS SourApple
	mon_cry CRY_METAPOD,       0,  256 ; GASTLY
	mon_cry CRY_METAPOD,       48,   192 ; HAUNTER
	mon_cry CRY_MUK,            0,   383 ; GENGAR
	mon_cry CRY_PICHU,       -538,   496 ; SMEARGLE
	mon_cry CRY_SUNFLORA,     120,   180 ; COTTONEE SourApple
	mon_cry CRY_SUNFLORA,      60,   240 ; WHIMSICOTT Celadonk
	mon_cry CRY_TOGETIC,     $010,  $017 ; SWABLU FrostedGeulleisia
	mon_cry CRY_NIDORAN_M,   $045,  $155 ; ALTARIA SourApple
	mon_cry CRY_TOTODILE,      49,   200 ; YANMA
	mon_cry CRY_TOTODILE,   -$16f,  $168 ; YANMEGA AzureKeys
	mon_cry CRY_GROWLITHE,  $1bd,  $0f0 ; SURSKIT
	mon_cry CRY_KRABBY,  $1b0,  $0c0 ; MASQUERAIN
	mon_cry CRY_AMPHAROS,    $1c8,  $190 ; SKORUPI AzureKeys
	mon_cry CRY_CLEFFA,     -$33e,  $200 ; DRAPION AzureKeys
	mon_cry CRY_DIGLETT, -$133,  $125 ; CROAGUNK
	mon_cry CRY_SLOWKING,  $002,  $2c6 ; TOXICROAK
	mon_cry CRY_WOOPER,       147,   175 ; WOOPER
	mon_cry CRY_WOOPER,      -198,   320 ; QUAGSIRE
	mon_cry CRY_CYNDAQUIL,     57,   320 ; HOUNDOUR
	mon_cry CRY_TOTODILE,    -266,   256 ; HOUNDOOM
	mon_cry CRY_EKANS,        128,   128 ; MAGIKARP
	mon_cry CRY_EKANS,          0,   256 ; GYARADOS
	mon_cry CRY_GRIMER,      $04d,  $0f0 ; FEEBAS SourApple
	mon_cry CRY_SQUIRTLE,    $084,  $23c ; MILOTIC SourApple
	mon_cry CRY_TEDDIURSA,  $58e,  $0c8 ; WAILMER
	mon_cry CRY_TEDDIURSA,  $5bf,  $188 ; WAILORD
	mon_cry CRY_GLIGAR,      -258,   256 ; GLIGAR
	mon_cry CRY_NIDOQUEEN,   $73d,  $1b0 ; GLISCOR AzureKeys
	mon_cry CRY_GROWLITHE,   238,  129 ; MACHOP
	mon_cry CRY_RHYDON,       180,   220 ; MACHOKE Ferropexola
	mon_cry CRY_RHYDON,        60,   300 ; MACHAMP Ferropexola
	mon_cry CRY_MUK,   $02d,  $0a0 ; MAKUHITA
	mon_cry CRY_MUK,   $e22,  $1d0 ; HARIYAMA
	mon_cry CRY_NIDORAN_F,  $e15,  $200 ; GIBLE
	mon_cry CRY_NIDORAN_F,   $e15,  $200 ; GABITE SourApple
	mon_cry CRY_RAICHU,      $f1f,  $130 ; GARCHOMP SourApple
	mon_cry CRY_CYNDAQUIL,  $2f4,  $129 ; TRAPINCH
	mon_cry CRY_SLUGMA,  $2c2,  $0f3 ; VIBRAVA
	mon_cry CRY_KRABBY,  $cda,  $132 ; FLYGON
	mon_cry CRY_EKANS,        255,   320 ; ONIX
	mon_cry CRY_TYPHLOSION,   239,   247 ; STEELIX
	mon_cry CRY_SPEAROW,     0,   256 ; SPEAROW
	mon_cry CRY_FEAROW,    64,   288 ; FEAROW
	mon_cry CRY_DIGLETT,      187,   129 ; DODUO
	mon_cry CRY_DIGLETT,      153,   160 ; DODRIO
	mon_cry CRY_WEEPINBELL,     0,   256 ; PONYTA
	mon_cry CRY_WEEPINBELL,    32,   320 ; RAPIDASH
	mon_cry CRY_WEEPINBELL,  $000,  $100 ; PONYTA_G
	mon_cry CRY_WEEPINBELL,  $020,  $140 ; RAPIDASH_G
	mon_cry CRY_SLOWPOKE,       0,   256 ; SLOWPOKE
	mon_cry CRY_GROWLITHE,      0,   256 ; SLOWBRO
	mon_cry CRY_SLOWKING,       0,   256 ; SLOWKING Ferropexola
	mon_cry CRY_SLOWPOKE,  $000,  $100 ; SLOWPOKE_G
	mon_cry CRY_GROWLITHE,  $000,  $100 ; SLOWBRO_G
	mon_cry CRY_SLOWKING,  $104,  $200 ; SLOWKING_G
	mon_cry CRY_SHROOMISH,    255,   112 ; SHROOMISH PiaCRT
	mon_cry CRY_BRELOOM,       80,   278 ; BRELOOM PiaCRT
	mon_cry CRY_GOLEM,     0,   256 ; TANGELA
	mon_cry CRY_GOLEM,     1,   512 ; TANGROWTH
	mon_cry CRY_SHROOMISH,    100,   160 ; FOONGUS SourApple
	mon_cry CRY_BRELOOM,        0,   250 ; AMOONGUSS
	mon_cry CRY_SPINARAK,   -$1c7,  $1b0 ; VENIPEDE AzureKeys
	mon_cry CRY_TYPHLOSION,  $301,  $095 ; WHIRLIPEDE AzureKeys
	mon_cry CRY_TYPHLOSION,  $210,  $095 ; SCOLIPEDE AzureKeys
	mon_cry CRY_CYNDAQUIL,  -$4c7,  $0f5 ; LARVESTA AzureKeys
	mon_cry CRY_METAPOD,    -$420,  $1a6 ; VOLCARONA AzureKeys
	mon_cry CRY_CATERPIE,       0,   256 ; SCYTHER
	mon_cry CRY_AMPHAROS,       0,   352 ; SCIZOR
	mon_cry CRY_CATERPIE,     -64,   256 ; KLEAVOR
	mon_cry CRY_KARRABLAST,  $00e,  $0d7 ; KARRABLAST
	mon_cry CRY_CUBCHOO, -$047,  $160 ; ESCAVALIER
	mon_cry CRY_SHELMET,  $00f,  $0af ; SHELMET
	mon_cry CRY_SHELMET, -$2c3,  $0c4 ; ACCELGOR
	mon_cry CRY_NIDOQUEEN,    221,   224 ; MANKEY
	mon_cry CRY_NIDOQUEEN,    175,   192 ; PRIMEAPE
	mon_cry CRY_NIDOQUEEN,   -275,   212 ; ANNIHILAPE
	mon_cry CRY_MANTINE,     $032,  $080 ; FERROSEED AzureKeys
	mon_cry CRY_MANTINE,     $184,  $0a0 ; FERROTHORN AzureKeys
	mon_cry CRY_AMPHAROS,      53,   224 ; HERACROSS
	mon_cry CRY_PIDGEOTTO,     0,   256 ; PINSIR
	mon_cry CRY_BUDEW,  $000,  $0ff ; BUDEW
	mon_cry CRY_WEEPINBELL,   120,   200 ; ROSELIA
	mon_cry CRY_WEEPINBELL,    40,   280 ; ROSERADE
	mon_cry CRY_METAPOD,     192,  129 ; ABRA
	mon_cry CRY_DROWZEE,      200,   220 ; KADABRA
	mon_cry CRY_DROWZEE,      140,   300 ; ALAKAZAM
	mon_cry CRY_CLEFAIRY,     119,   144 ; MEOWTH
	mon_cry CRY_CLEFAIRY,     153,   383 ; PERSIAN
	mon_cry CRY_GIRAFARIG,  $076,  $100 ; SKITTY
	mon_cry CRY_GIRAFARIG,  $058,  $400 ; DELCATTY
	mon_cry CRY_DUNSPARCE,    274,   232 ; SNUBBULL
	mon_cry CRY_DUNSPARCE,      0,   384 ; GRANBULL
	mon_cry CRY_DROWZEE,      136,   160 ; DROWZEE
	mon_cry CRY_DROWZEE,      238,   192 ; HYPNO
	mon_cry CRY_KRABBY,         8,   192 ; MR__MIME
	mon_cry CRY_VULPIX,         0,   256 ; VULPIX
	mon_cry CRY_VULPIX,      -120,   360 ; NINETALES
	mon_cry CRY_VULPIX,    79,   144 ; VULPIX_A
	mon_cry CRY_VULPIX,       -80,   380 ; NINETALES_A
	mon_cry CRY_BULBASAUR,   128,  129 ; BULBASAUR
	mon_cry CRY_BULBASAUR,    -40,   256 ; IVYSAUR Ax6
	mon_cry CRY_BULBASAUR,   -160,   400 ; VENUSAUR Ax6
	mon_cry CRY_SLOWPOKE,  $03c,  $15a ; BONSLY
	mon_cry CRY_CLEFFA,      3904,   384 ; SUDOWOODO
	mon_cry CRY_GOLEM,        230,   349 ; KOFFING
	mon_cry CRY_GOLEM,        255,   383 ; WEEZING
	mon_cry CRY_GRIMER,         0,   256 ; GRIMER
	mon_cry CRY_MUK,          239,   383 ; MUK
	mon_cry CRY_TEDDIURSA,   374,    58 ; MAGBY
	mon_cry CRY_CHARMANDER,      $0ff,  $0b0 ; MAGMAR
	mon_cry CRY_MAGCARGO,     -80,   380 ; MAGMORTAR
	mon_cry CRY_GIRAFARIG,    150,   200 ; SABLEYE
	mon_cry CRY_CHARMANDER,   96,  192 ; CHARMANDER
	mon_cry CRY_CHARMANDER,    32,   192 ; CHARMELEON
	mon_cry CRY_CHARMANDER,     0,   256 ; CHARIZARD
	mon_cry CRY_GLIGAR,      -461,   416 ; MILTANK
	mon_cry CRY_SQUIRTLE,      17,   192 ; TAUROS
	mon_cry CRY_BULBASAUR,   238,   129 ; TORCHIC
	mon_cry CRY_HOOTHOOT,    $0b9,  $124 ; COMBUSKEN Celadonk
	mon_cry CRY_TYPHLOSION,  $f43,  $100 ; BLAZIKEN SourApple
	mon_cry CRY_LAPRAS,         0,   256 ; LAPRAS
	mon_cry CRY_KRABBY,       200,   160 ; SHELLDER
	mon_cry CRY_KRABBY,      -100,   300 ; CLOYSTER
	mon_cry CRY_PARAS,          2,   160 ; STARYU
	mon_cry CRY_PARAS,          0,   256 ; STARMIE
	mon_cry CRY_VENONAT,      -60,   300 ; VIKAVOLT
	mon_cry CRY_SUNFLORA,  -728,   180 ; ELEKID
	mon_cry CRY_VOLTORB,      143,   383 ; ELECTABUZZ
	mon_cry CRY_KRABBY,   238,   352 ; ELECTIVIRE
	mon_cry CRY_KRABBY,   238,   352 ; DUSKULL
	mon_cry CRY_GRIMER,       -60,   300 ; DUSCLOPS
	mon_cry CRY_GRIMER,      -140,   400 ; DUSKNOIR
	mon_cry CRY_METAPOD,     128,  224 ; MAGNEMITE
	mon_cry CRY_METAPOD,       32,   320 ; MAGNETON
	mon_cry CRY_METAPOD,      -17,   512 ; MAGNEZONE
	mon_cry CRY_SENTRET,  $03a,  $2a8 ; TYNAMO
	mon_cry CRY_LAPRAS, -$159,  $145 ; EELEKTRIK
	mon_cry CRY_EKANS,       -140,   400 ; EELEKTROSS
	mon_cry CRY_DUNSPARCE,    656,   168 ; SHUCKLE
	mon_cry CRY_MAGCARGO,     161,   232 ; CORSOLA
	mon_cry CRY_CYNDAQUIL,    969,   320 ; CHINCHOU
	mon_cry CRY_CYNDAQUIL,    720,   272 ; LANTURN
	mon_cry CRY_VENONAT,        0,   256 ; TENTACOOL
	mon_cry CRY_VENONAT,      238,   383 ; TENTACRUEL
	mon_cry CRY_VOLTORB,  $d50,  $0d0 ; MAREANIE
	mon_cry CRY_VOLTORB,  $850,  $1d0 ; TOXAPEX
	mon_cry CRY_CLEFAIRY,    153,  144 ; HORSEA
	mon_cry CRY_CLEFAIRY,      60,   129 ; SEADRA
	mon_cry CRY_SLUGMA,       763,   256 ; KINGDRA
	mon_cry CRY_MUK,         -120,   360 ; DHELMISE
	mon_cry CRY_EKANS,        -60,   320 ; DRAGALGE
	mon_cry CRY_KRABBY,  $035,  $0ac ; CLAUNCHER
	mon_cry CRY_SQUIRTLE, -$026,  $097 ; CLAWITZER
	mon_cry CRY_CLEFFA,    97,   145 ; CLEFFA
	mon_cry CRY_CLEFAIRY,     204,   129 ; CLEFAIRY
	mon_cry CRY_CLEFAIRY,     170,   160 ; CLEFABLE
	mon_cry CRY_SQUIRTLE,   $ffda,  $097 ; SOLROCK
	mon_cry CRY_SQUIRTLE,   $feda,  $097 ; LUNATONE
	mon_cry CRY_SLOWKING, -$5a0,  $130 ; ROGGENROLA
	mon_cry CRY_VOLTORB,  $4bf,  $100 ; BOLDORE
	mon_cry CRY_LAPRAS, -$2c0,  $1b0 ; GIGALITH
	mon_cry CRY_SQUIRTLE,     96,  192 ; SQUIRTLE
	mon_cry CRY_SQUIRTLE,      32,   192 ; WARTORTLE
	mon_cry CRY_BLASTOISE,      0,   256 ; BLASTOISE
	mon_cry CRY_MARILL,      -31,  384 ; MURKROW
	mon_cry CRY_FEAROW,       -60,   300 ; HONCHKROW
	mon_cry CRY_NATU, -$067,  $100 ; NATU
	mon_cry CRY_NATU, -$0a7,  $168 ; XATU
	mon_cry CRY_BULBASAUR,   238,   129 ; MUDKIP
	mon_cry CRY_WOOPER,       -60,   280 ; MARSHTOMP
	mon_cry CRY_WOOPER,      -160,   400 ; SWAMPERT
	mon_cry CRY_CLEFFA,    59,   200 ; HOPPIP
	mon_cry CRY_CLEFFA,    39,   312 ; SKIPLOOM
	mon_cry CRY_SUNFLORA,      80,   220 ; JUMPLUFF
	mon_cry CRY_CYNDAQUIL,   $10e,  $050 ; SNOVER SourApple
	mon_cry CRY_NATU,        $a5e,  $160 ; ABOMASNOW SourApple
	mon_cry CRY_BULBASAUR,   238,   129 ; TREECKO
	mon_cry CRY_CHIKORITA,    100,   200 ; GROVYLE
	mon_cry CRY_CHIKORITA,    -80,   320 ; SCEPTILE AzureKeys
	mon_cry CRY_TEDDIURSA,      2,   106 ; DELIBIRD
	mon_cry CRY_MARILL,   104,   256 ; SMOOCHUM
	mon_cry CRY_DROWZEE,      255,   383 ; JYNX
	mon_cry CRY_PIDGEY,      $8a8,  $220 ; SNORUNT
	mon_cry CRY_BULBASAUR,   $fe0,  $150 ; GLALIE
	mon_cry CRY_PICHU,       $feb,  $500 ; FROSLASS
	mon_cry CRY_CYNDAQUIL,   510,  320 ; SWINUB
	mon_cry CRY_MAGCARGO,    -265,   256 ; PILOSWINE
	mon_cry CRY_TYPHLOSION, -$160,  $0d3 ; MAMOSWINE AzureKeys
	mon_cry CRY_WOOPER,        83,   175 ; SNEASEL
	mon_cry CRY_WOOPER,      $073,  $151 ; WEAVILE
	mon_cry CRY_WOOPER,  $053,  $0af ; SNEASEL_H
    mon_cry CRY_SNEASLER,       0,   256 ; SNEASLER PiaCRT
	mon_cry CRY_CRABRAWLER, -$349,  $0ab ; CRABRAWLER
	mon_cry CRY_KRABBY,      -180,   400 ; CRABOMINABLE
	mon_cry CRY_MANTINE,     -200,   500 ; DONDOZO SourApple
	mon_cry CRY_DUNSPARCE,    100,   280 ; CYCLIZAR SourApple
	mon_cry CRY_AMPHAROS,    2217,   384 ; SKARMORY
	mon_cry CRY_TOGETIC,  $d00,  $050 ; TURTWIG
	mon_cry CRY_MARILL,  $eec,  $180 ; GROTLE
	mon_cry CRY_ENTEI,       $eee,  $270 ; TORTERRA SourApple
	mon_cry CRY_CLEFAIRY,  $06a,  $200 ; CHIMCHAR
	mon_cry CRY_PIDGEOTTO,  $fef,  $200 ; MONFERNO
	mon_cry CRY_PIDGEOTTO,  $ef6,  $300 ; INFERNAPE
	mon_cry CRY_PSYDUCK,  $250,  $0a0 ; PIPLUP
	mon_cry CRY_RAICHU, -$006,  $0b0 ; PRINPLUP
	mon_cry CRY_BLASTOISE,  $093,  $15a ; EMPOLEON
	mon_cry CRY_WOOPER,  $030,  $0d0 ; LITWICK
	mon_cry CRY_CLEFAIRY, -$02e,  $1dd ; LAMPENT
	mon_cry CRY_ENTEI,       $078,  $4c0 ; CHANDELURE Ax6
	mon_cry CRY_PICHU,       -100,   160 ; MIMIKYU SourApple
	mon_cry CRY_DIGLETT,   170,   129 ; DIGLETT_A
	mon_cry CRY_DIGLETT,      -80,   260 ; DUGTRIO_A
	mon_cry CRY_VULPIX,  $0f0,  $090 ; GEODUDE_A
	mon_cry CRY_VULPIX,  $000,  $100 ; GRAVELER_A
	mon_cry CRY_GOLEM,  $0e0,  $0c0 ; GOLEM_A
	mon_cry CRY_VOLTORB,   237,   256 ; VOLTORB_H
	mon_cry CRY_VOLTORB,   168,   272 ; ELECTRODE_H
	mon_cry CRY_GROWLITHE,    32,   192 ; GROWLITHE_H
	mon_cry CRY_WEEDLE,     0,   256 ; ARCANINE_H
	mon_cry CRY_DIGLETT,     0,   256 ; EXEGGCUTE
	mon_cry CRY_DROWZEE,     0,   256 ; EXEGGUTOR
	mon_cry CRY_NIDORAN_F,     0,   256 ; NIDORAN_F
	mon_cry CRY_NIDORAN_F,    44,   352 ; NIDORINA
	mon_cry CRY_NIDOQUEEN,     0,   256 ; NIDOQUEEN
	mon_cry CRY_NIDORAN_M,     0,   256 ; NIDORAN_M
	mon_cry CRY_NIDORAN_M,    44,   320 ; NIDORINO
	mon_cry CRY_RAICHU,     0,   256 ; NIDOKING
	mon_cry CRY_SUNFLORA,  $702,  $100 ; RIOLU
	mon_cry CRY_SLUGMA,     -$25c,  $0e0 ; LUCARIO AzureKeys
	mon_cry CRY_BULBASAUR,   238,   129 ; ARON
	mon_cry CRY_BULBASAUR,   238,   129 ; LAIRON
	mon_cry CRY_RAICHU,      $100,  $136 ; AGGRON
	mon_cry CRY_WEEDLE,      $2fe,   $51 ; AEGISLASH
	mon_cry CRY_HOOTHOOT,     304,   232 ; MISDREAVUS
	mon_cry CRY_HOOTHOOT,    $1b4,  $1e8 ; MISMAGIUS
	mon_cry CRY_PIDGEOTTO,  $000,  $0a0 ; HAPPINY
	mon_cry CRY_PIDGEOTTO,     10,   320 ; CHANSEY
	mon_cry CRY_SLOWKING,     659,   320 ; BLISSEY
	mon_cry CRY_BULBASAUR,   238,   129 ; ROWLET
	mon_cry CRY_BULBASAUR,   238,   129 ; DARTRIX
	mon_cry CRY_BULBASAUR,   238,   129 ; DECIDUEYE
	mon_cry CRY_BULBASAUR,   238,   129 ; LITTEN
	mon_cry CRY_BULBASAUR,   238,   129 ; TORRACAT
	mon_cry CRY_BULBASAUR,   238,   129 ; INCINEROAR
	mon_cry CRY_SEEL,  -100,   320 ; POPPLIO
	mon_cry CRY_SEEL,  -100,   320 ; BRIONNE
	mon_cry CRY_SEEL,        -100,   320 ; PRIMARINA
	mon_cry CRY_TOGETIC,  $00b,  $04a ; WHISMUR
	mon_cry CRY_SLOWKING,  $8df,  $10a ; LOUDRED
	mon_cry CRY_LAPRAS,       100,   360 ; EXPLOUD
	mon_cry CRY_GRIMER,  $055,  $081 ; MUNCHLAX
	mon_cry CRY_GRIMER,        85,   129 ; SNORLAX
	mon_cry CRY_CATERPIE,  $83c,  $0c0 ; AXEW
	mon_cry CRY_EKANS,  $9c5,  $170 ; FRAXURE
	mon_cry CRY_EKANS,       $7d8,  $190 ; HAXORUS AzureKeys
	mon_cry CRY_BULBASAUR,    96,  192 ; DRATINI
	mon_cry CRY_BULBASAUR,    64,  256 ; DRAGONAIR
	mon_cry CRY_PIDGEOTTO,   -200,   450 ; DRAGONITE SourApple
	mon_cry CRY_RAIKOU,       95,  208 ; LARVITAR
	mon_cry CRY_SPINARAK,   -475,  336 ; PUPITAR
	mon_cry CRY_RAIKOU,      -256,   384 ; TYRANITAR
	mon_cry CRY_KRABBY,   238,   352 ; BAGON
	mon_cry CRY_KRABBY,   238,   352 ; SHELGON
	mon_cry CRY_RAICHU,      $f1f,  $130 ; SALAMENCE SourApple
	mon_cry CRY_KRABBY,   238,   352 ; BELDUM
	mon_cry CRY_KRABBY,   238,   352 ; METANG
	mon_cry CRY_METAPOD,     $def,  $25a ; METAGROSS
	mon_cry CRY_METAPOD,  $094,  $100 ; DEINO
	mon_cry CRY_VULPIX, -$0ee,  $090 ; ZWEILOUS
	mon_cry CRY_GOLEM,       -200,   450 ; HYDREIGON SourApple
	mon_cry CRY_GOOMY,  $0b4,  $0ea ; GOOMY
	mon_cry CRY_CHATOT, -$01a,  $2e6 ; SLIGGOO
	mon_cry CRY_SLOWPOKE,    -150,   420 ; GOODRA
	mon_cry CRY_NIDORAN_M,  $c00,  $300 ; DREEPY
	mon_cry CRY_KANGASKHAN,  $800,  $1d0 ; DRAKLOAK
	mon_cry CRY_FEAROW,      -200,   420 ; DRAGAPULT
	mon_cry CRY_RHYDON,      -220,   520 ; BAXCALIBUR
	mon_cry CRY_WEEPINBELL,   170,   383 ; PORYGON
	mon_cry CRY_GIRAFARIG,    115,   576 ; PORYGON2
	mon_cry CRY_RHYDON,      $050,  $180 ; PORYGON-Z
	mon_cry CRY_GROWLITHE,    240,   129 ; OMANYTE
	mon_cry CRY_GROWLITHE,    255,   192 ; OMASTAR
	mon_cry CRY_RATTATA,     $1fd,  $170 ; LILEEP SourApple
	mon_cry CRY_VILEPLUME,   $eea,  $200 ; CRADILY SourApple
	mon_cry CRY_AMAURA, -$002,  $13d ; AMAURA
	mon_cry CRY_BLASTOISE,  $103,  $0ea ; AURORUS
	mon_cry CRY_VILEPLUME,     32,  368  ; AERODACTYL
	mon_cry CRY_VULPIX,     -$107,  $0ca ; DURALUDON Ax6
	mon_cry CRY_ROTOM,         32,  556  ; ROTOM PiaCRT
	mon_cry CRY_SPEAROW,     $795,  $0a7 ; ABSOL SourApple
	mon_cry CRY_CHARMANDER,  $160,  $160 ; GHOLDENGO
	mon_cry CRY_ENTEI,        -80,   380 ; VOLCANION
	mon_cry CRY_RAICHU,     -$1f8,  $0e8 ; DARKRAI Ax6
	mon_cry CRY_GOLEM,       -300,   520 ; MELMETAL
	mon_cry CRY_RAICHU,       128,  192  ; ARTICUNO
	mon_cry CRY_FEAROW,       255,  256  ; ZAPDOS
	mon_cry CRY_RAICHU,       248,  192  ; MOLTRES
	mon_cry CRY_TYPHLOSION,     0,  256  ; LUGIA
	mon_cry CRY_RAIKOU,       558,  288  ; RAIKOU
	mon_cry CRY_ENTEI,          0,  416  ; ENTEI
	mon_cry CRY_MAGCARGO,       0,  384  ; SUICUNE
	mon_cry CRY_AIPOM,          0,  384  ; HO_OH
	mon_cry CRY_KRABBY,   238,   352 ; LATIAS
	mon_cry CRY_KRABBY,   238,   352 ; LATIOS
	mon_cry CRY_KRABBY,   238,   352 ; KYOGRE
	mon_cry CRY_KRABBY,   238,   352 ; GROUDON
	mon_cry CRY_KRABBY,   238,   352 ; RAYQUAZA
	mon_cry CRY_REGIROCK,  $000,  $0ff ; REGIROCK
	mon_cry CRY_REGICE,  $000,  $0ff ; REGICE
	mon_cry CRY_REGISTEEL,  $000,  $0ff ; REGISTEEL
	mon_cry CRY_REGIELEKI,  $000,  $0ff ; REGIELEKI
	mon_cry CRY_REGIDRAGO,  $000,  $0ff ; REGIDRAGO
	mon_cry CRY_REGIGIGAS,  $000,  $0ff ; REGIGIGAS
	mon_cry CRY_HOOTHOOT,     354,  256  ; UNOWN
	mon_cry CRY_HOOTHOOT,    $172,  $190 ; NOWN
	mon_cry CRY_CATERPIE,     $a2,   $a1 ; JIRACHI
	mon_cry CRY_ENTEI,        330,  273  ; CELEBI
	mon_cry CRY_PIDGEY,       255,  383  ; DITTO
	mon_cry CRY_PARAS,        238,  383  ; MEW
	mon_cry CRY_PARAS,        153,  383  ; MEWTWO
	assert_table_length NUM_POKEMON ; reserved indexes have no cry (GetCryIndex)
