SECTION "Evolutions and Attacks", ROMX
; The tables and GetEvosAttacksPointer stay in one bank with
; engine/pokemon/evolve.asm (see layout.link), which reads the tables directly.
; Each mon's data is in one of the "Evolutions and Attacks N" sections below,
; and its EvosAttacksPointers entry (dba) holds its bank: read it with that bank
; (hEvosAttacksBank, set by GetEvosAttacksPointer). When a section is full, start
; a new one just before a mon's label (never between labels that share data).

; Evos+attacks data structure:
; - Evolution methods (species is a 16-bit index, so a 4-byte entry; 5 for EVOLVE_STAT):
;    * evo EVOLVE_LEVEL, level, species
;    * evo EVOLVE_ITEM, used item, species
;    * evo EVOLVE_TRADE, held item (or -1 for none), species
;    * evo EVOLVE_HAPPINESS, TR_* constant (ANYTIME, MORNDAY, EVENITE), species
;    * evo EVOLVE_STAT, level, ATK_*_DEF constant (LT, GT, EQ), species
; - db 0 ; no more evolutions
; - Learnset (in increasing level order; move is a 16-bit index, so 3 bytes):
;    * learnset level, move
; - db 0 ; no more level-up moves
; Readers must step field by field: an index byte may be 0.

MACRO evo
; \1: method, \2: parameter, [\3: second parameter (EVOLVE_STAT),] last: species
	db \1, \2
	if _NARG == 4
		assert \1 == EVOLVE_STAT, "only EVOLVE_STAT has two parameters"
		db \3
		dw \4
	else
		assert _NARG == 3 && \1 != EVOLVE_STAT, "evo: wrong argument count"
		dw \3
	endc
ENDM

MACRO learnset
; \1: level (1-100), \2: move
	assert 0 < (\1) && (\1) <= MAX_LEVEL, "learnset: bad level"
	db \1
	dw \2
ENDM

INCLUDE "data/pokemon/evolution_moves.asm"
INCLUDE "data/pokemon/evos_attacks_pointers.asm"

GetEvosAttacksPointer::
; in: a = species ID; out: a:hl = its EvosAttacks data, found by the species'
; 16-bit index, and hEvosAttacksBank = a; preserves bc, de
; From other banks, call with newfarcall.
	push de
	push bc
	ld de, EvosAttacksPointers
	ld bc, 3
	call GetSpeciesTableEntry
	ld a, [hli]
	ldh [hEvosAttacksBank], a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ldh a, [hEvosAttacksBank]
	pop bc
	pop de
	ret


SECTION "Evolutions and Attacks 1", ROMX

EvosAttacks::

CyndaquilEvosAttacks:
	evo EVOLVE_LEVEL, 14, QUILAVA
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 6, EMBER
	learnset 10, SMOKESCREEN
	learnset 13, QUICK_ATTACK
	learnset 16, DEFENSE_CURL
	learnset 23, SWIFT
	learnset 27, FLAME_CHARGE
	learnset 31, DIG
	learnset 40, FLAMETHROWER
	learnset 46, ROLLOUT
	db 0 ; no more level-up moves

QuilavaEvosAttacks:
	evo EVOLVE_LEVEL, 36, TYPHLOSION
TyphlosionEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 6, EMBER
	learnset 6, MUD_SLAP
	learnset 9, SMOKESCREEN
	learnset 12, FURY_STRIKES
	learnset 16, SPARK
	learnset 20, QUICK_ATTACK
	learnset 24, FLAME_CHARGE
	learnset 27, ROLLOUT
	learnset 31, FLAMETHROWER
	learnset 31, EARTH_POWER
	learnset 36, DOUBLE_EDGE
	db 0 ; no more level-up moves

; (each of these ends its own evolution list, so it doesn't pick up the
; next family's evolutions; the learnset is the shared default below)
PorygonEvosAttacks:
	evo EVOLVE_TRADE, UP_GRADE, PORYGON2
	db 0 ; no more evolutions
	learnset 1, SPLASH
	db 0 ; no more level-up moves

Porygon2EvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, PORYGONZ
	db 0 ; no more evolutions
	learnset 1, SPLASH
	db 0 ; no more level-up moves

ChanseyEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, BLISSEY
	db 0 ; no more evolutions
	learnset 1, SPLASH
	db 0 ; no more level-up moves

VulpixEvosAttacks:
	evo EVOLVE_ITEM, ICE_STONE, NINETALES_A
	db 0 ; no more evolutions
	learnset 1, PAIN_SPLIT
	db 0 ; no more level-up moves

BulbasaurEvosAttacks:
	evo EVOLVE_LEVEL, 16, IVYSAUR
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 7, LEECH_SEED
	learnset 10, VINE_WHIP
	learnset 13, POISONPOWDER
	learnset 13, SLEEP_POWDER
	learnset 15, MUD_SLAP
	learnset 28, GROWTH
	learnset 34, ANCIENTPOWER
	learnset 37, HEALING_LIGHT
	learnset 41, SOLARBEAM
	learnset 45, SLUDGE_BOMB
	learnset 48, GIGA_DRAIN
	db 0 ; no more level-up moves

CharmanderEvosAttacks:
	evo EVOLVE_LEVEL, 16, CHARMELEON
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 7, EMBER
	learnset 10, SMOKESCREEN
	learnset 15, METAL_CLAW
	learnset 22, FIRE_SPIN
	learnset 25, SCARY_FACE
	learnset 28, FLAME_CHARGE
	learnset 34, SLASH
	learnset 37, FLAMETHROWER
	learnset 43, DRAGON_PULSE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

SquirtleEvosAttacks:
	evo EVOLVE_LEVEL, 16, WARTORTLE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 7, WATER_GUN
	learnset 10, HARDEN
	learnset 13, AQUA_JET
	learnset 16, BITE
	learnset 19, RAPID_SPIN
	learnset 25, PROTECT
	learnset 34, BUBBLEBEAM
	learnset 40, SCALD
	learnset 43, RAIN_DANCE
	learnset 49, HYDRO_PUMP
	db 0 ; no more level-up moves

PidgeyEvosAttacks:
	evo EVOLVE_LEVEL, 18, PIDGEOTTO
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 8, GUST
	learnset 12, QUICK_ATTACK
	learnset 24, SWIFT
	learnset 28, AGILITY
	learnset 32, WING_ATTACK
	learnset 36, STEEL_WING
	learnset 44, AIR_SLASH
	learnset 48, HURRICANE
	db 0 ; no more level-up moves

ZubatEvosAttacks:
	evo EVOLVE_LEVEL, 22, GOLBAT
	db 0 ; no more evolutions
	learnset 1, LEECH_LIFE
	learnset 4, SUPERSONIC
	learnset 8, GUST
	learnset 12, BITE
	learnset 16, SLUDGE
	learnset 20, CONFUSE_RAY
	learnset 24, WING_ATTACK
	learnset 28, MEAN_LOOK
	learnset 32, AIR_SLASH
	learnset 36, ACROBATICS
	learnset 40, HAZE
	learnset 44, SLUDGE_BOMB
	db 0 ; no more level-up moves

PoliwagEvosAttacks:
	evo EVOLVE_LEVEL, 25, POLIWHIRL
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, WATER_GUN
	learnset 5, HYPNOSIS
	learnset 12, AQUA_JET
	learnset 15, MUD_SLAP
	learnset 19, BUBBLEBEAM
	learnset 24, RAIN_DANCE
	learnset 28, BODY_SLAM
	learnset 36, HYDRO_PUMP
	db 0 ; no more level-up moves

AbraEvosAttacks:
	evo EVOLVE_LEVEL, 16, KADABRA
	db 0 ; no more evolutions
	learnset 1, TELEPORT
	db 0 ; no more level-up moves

MachopEvosAttacks:
	evo EVOLVE_LEVEL, 28, MACHOKE
	db 0 ; no more evolutions
	learnset 1, LOW_KICK
	learnset 1, LEER
	learnset 7, KARATE_CHOP
	learnset 10, FOCUS_ENERGY
	learnset 13, SEISMIC_TOSS
	learnset 16, MACH_PUNCH
	learnset 19, FORESIGHT
	learnset 23, BULK_UP
	learnset 35, SCARY_FACE
	learnset 39, DRAIN_PUNCH
	learnset 47, DYNAMICPUNCH
	db 0 ; no more level-up moves

MagnemiteEvosAttacks:
	evo EVOLVE_LEVEL, 30, MAGNETON
	db 0 ; no more evolutions
	learnset 1, SUPERSONIC
	learnset 1, TACKLE
	learnset 5, THUNDERSHOCK
	learnset 8, THUNDER_WAVE
	learnset 14, LIGHT_SCREEN
	learnset 20, SPARK
	learnset 24, SWIFT
	learnset 27, SCREECH
	learnset 34, AGILITY
	learnset 37, THUNDERBOLT
	learnset 43, IRON_BASH
	learnset 49, FLASH_CANNON
	db 0 ; no more level-up moves

GastlyEvosAttacks:
	evo EVOLVE_LEVEL, 25, HAUNTER
	db 0 ; no more evolutions
	learnset 1, HYPNOSIS
	learnset 1, LICK
	learnset 7, SPITE
	learnset 13, MEAN_LOOK
	learnset 16, CURSE
	learnset 20, NIGHT_SHADE
	learnset 24, CONFUSE_RAY
	learnset 28, SLUDGE
	learnset 32, DARK_PULSE
	learnset 36, DREAM_EATER
	learnset 39, DESTINY_BOND
	learnset 42, HEX
	db 0 ; no more level-up moves

HorseaEvosAttacks:
	evo EVOLVE_LEVEL, 32, SEADRA
	db 0 ; no more evolutions
	learnset 1, WATER_GUN
	learnset 4, SMOKESCREEN
	learnset 7, LEER
	learnset 10, AQUA_JET
	learnset 18, FOCUS_ENERGY
	learnset 22, BUBBLEBEAM
	learnset 34, AGILITY
	learnset 38, RAIN_DANCE
	learnset 42, HYDRO_PUMP
	learnset 48, DRAGON_PULSE
	db 0 ; no more level-up moves

ChikoritaEvosAttacks:
	evo EVOLVE_LEVEL, 16, BAYLEEF
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 9, POISONPOWDER
	learnset 12, HEALING_LIGHT
	learnset 15, SLEEP_POWDER
	learnset 17, REFLECT
	learnset 20, DISARM_VOICE
	learnset 28, ANCIENTPOWER
	learnset 31, LIGHT_SCREEN
	learnset 34, BODY_SLAM
	learnset 39, SAFEGUARD
	learnset 42, GIGA_DRAIN
	learnset 45, OUTRAGE
	learnset 48, SOLARBEAM
	db 0 ; no more level-up moves

TotodileEvosAttacks:
	evo EVOLVE_LEVEL, 18, CROCONAW
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 6, WATER_GUN
	learnset 12, BITE
	learnset 15, SCARY_FACE
	learnset 19, METAL_CLAW
	learnset 25, SCALD
	learnset 28, CRUNCH
	learnset 34, ANCIENTPOWER
	learnset 37, SLASH
	learnset 41, SCREECH
	learnset 48, THRASH
	db 0 ; no more level-up moves

MareepEvosAttacks:
	evo EVOLVE_LEVEL, 15, FLAAFFY
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 4, THUNDER_WAVE
	learnset 8, THUNDERSHOCK
	learnset 11, MUD_SLAP
	learnset 21, SPARK
	learnset 30, THUNDERBOLT
	learnset 33, SAFEGUARD
	learnset 39, LIGHT_SCREEN
	learnset 42, THUNDER
	db 0 ; no more level-up moves

MurkrowEvosAttacks:
	evo EVOLVE_ITEM, MOON_STONE, HONCHKROW
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 6, PURSUIT
	learnset 10, GUST
	learnset 14, HAZE
	learnset 18, NIGHT_SHADE
	learnset 30, WING_ATTACK
	learnset 34, SWAGGER
	learnset 42, MEAN_LOOK
	learnset 50, NASTY_PLOT
	db 0 ; no more level-up moves

SwinubEvosAttacks:
	evo EVOLVE_LEVEL, 25, PILOSWINE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, FORESIGHT
	learnset 5, BITE
	learnset 8, POWDER_SNOW
	learnset 11, MUD_SLAP
	learnset 21, ICY_WIND
	learnset 25, SNOW
	learnset 35, BULLDOZE
	learnset 37, EARTHQUAKE
	learnset 41, BLIZZARD
	learnset 45, AMNESIA
	learnset 48, ICICLE_CRASH
	db 0 ; no more level-up moves

LarvitarEvosAttacks:
	evo EVOLVE_LEVEL, 30, PUPITAR
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 1, BITE
	learnset 5, ROCK_THROW
	learnset 9, SANDSTORM
	learnset 13, SCREECH
	learnset 21, SCARY_FACE
	learnset 24, ROCK_SLIDE
	learnset 28, THRASH
	learnset 32, DARK_PULSE
	learnset 36, CRUNCH
	learnset 40, EARTHQUAKE
	learnset 44, STONE_EDGE
	learnset 48, OUTRAGE
	db 0 ; no more level-up moves

PupitarEvosAttacks:
	evo EVOLVE_LEVEL, 55, TYRANITAR
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 1, BITE
	learnset 5, ROCK_THROW
	learnset 9, SANDSTORM
	learnset 13, SCREECH
	learnset 21, SCARY_FACE
	learnset 24, ROCK_SLIDE
	learnset 28, THRASH
	learnset 34, DARK_PULSE
	learnset 39, CRUNCH
	learnset 45, EARTHQUAKE
	db 0 ; no more level-up moves

DratiniEvosAttacks:
	evo EVOLVE_LEVEL, 30, DRAGONAIR
	db 0 ; no more evolutions
	learnset 1, WRAP
	learnset 1, LEER
	learnset 7, THUNDER_WAVE
	learnset 16, AQUA_JET
	learnset 21, DRAGON_RAGE
	learnset 33, AGILITY
	learnset 37, SAFEGUARD
	learnset 43, DRAGON_PULSE
	learnset 49, HYPER_BEAM
	db 0 ; no more level-up moves

DragonairEvosAttacks:
	evo EVOLVE_LEVEL, 55, DRAGONITE
	db 0 ; no more evolutions
	learnset 1, WRAP
	learnset 1, LEER
	learnset 7, THUNDER_WAVE
	learnset 16, AQUA_JET
	learnset 21, DRAGON_RAGE
	learnset 36, AGILITY
	learnset 41, SAFEGUARD
	learnset 47, DRAGON_PULSE
	db 0 ; no more level-up moves

PorygonZEvosAttacks:
BlisseyEvosAttacks:
CroconawEvosAttacks:
FeraligatrEvosAttacks:
BayleefEvosAttacks:
MeganiumEvosAttacks:
TogeticEvosAttacks:
TogekissEvosAttacks:
CharmeleonEvosAttacks:
CharizardEvosAttacks:
WartortleEvosAttacks:
BlastoiseEvosAttacks:
TorterraEvosAttacks:
PikachuEvosAttacks:
RaichuEvosAttacks:
EeveeEvosAttacks:
EspeonEvosAttacks:
FlareonEvosAttacks:
JolteonEvosAttacks:
VaporeonEvosAttacks:
SylveonEvosAttacks:
CombuskenEvosAttacks:
BlazikenEvosAttacks:
FeebasEvosAttacks:
MiloticEvosAttacks:
KirliaEvosAttacks:
GardevoirEvosAttacks:
GalladeEvosAttacks:
WurmpleEvosAttacks:
SilcoonEvosAttacks:
BeautiflyEvosAttacks:
CascoonEvosAttacks:
DustoxEvosAttacks:
YanmaEvosAttacks:
YanmegaEvosAttacks:
BunearyEvosAttacks:
LopunnyEvosAttacks:
PidgeottoEvosAttacks:
PidgeotEvosAttacks:
HoothootEvosAttacks:
NoctowlEvosAttacks:
GolbatEvosAttacks:
CrobatEvosAttacks:
MimikyuEvosAttacks:
RhyperiorEvosAttacks:
CyclizarEvosAttacks:
DondozoEvosAttacks:
CrabominableEvosAttacks:
SceptileEvosAttacks:
GrovyleEvosAttacks:
JumpluffEvosAttacks:
SwampertEvosAttacks:
MarshtompEvosAttacks:
HonchkrowEvosAttacks:
DragalgeEvosAttacks:
DhelmiseEvosAttacks:
EelektrossEvosAttacks:
DusknoirEvosAttacks:
DusclopsEvosAttacks:
VikavoltEvosAttacks:
CloysterEvosAttacks:
ShellderEvosAttacks:
SableyeEvosAttacks:
VenusaurEvosAttacks:
IvysaurEvosAttacks:
VolcanionEvosAttacks:
BaxcaliburEvosAttacks:
DragapultEvosAttacks:
GoodraEvosAttacks:
HydreigonEvosAttacks:
DragoniteEvosAttacks:
ExploudEvosAttacks:
PrimarinaEvosAttacks:
MagmortarEvosAttacks:
DugtrioAEvosAttacks:
NinetalesAEvosAttacks:
NinetalesEvosAttacks:
AlakazamEvosAttacks:
KadabraEvosAttacks:
RoseradeEvosAttacks:
RoseliaEvosAttacks:
AmoongussEvosAttacks:
FoongusEvosAttacks:
SlowkingEvosAttacks:
MachampEvosAttacks:
MachokeEvosAttacks:
WhimsicottEvosAttacks:
CottoneeEvosAttacks:
ReuniclusEvosAttacks:
DuosionEvosAttacks:
MawileEvosAttacks:
PolitoedEvosAttacks:
PoliwrathEvosAttacks:
PoliwhirlEvosAttacks:
LeafeonEvosAttacks:
GlaceonEvosAttacks:
UrsaringEvosAttacks:
UrsalunaEvosAttacks:
UrsalunaBEvosAttacks:
PhanpyEvosAttacks:
BellsproutEvosAttacks:
WeepinbellEvosAttacks:
VictreebelEvosAttacks:
FlaaffyEvosAttacks:
AmpharosEvosAttacks:
MarillEvosAttacks:
AzumarillEvosAttacks:
RhydonEvosAttacks:
DrilburEvosAttacks: ; lv 25 evo
ExcadrillEvosAttacks:
OnixEvosAttacks:
SteelixEvosAttacks:
HaunterEvosAttacks:
GengarEvosAttacks:
SwabluEvosAttacks:
AltariaEvosAttacks:
SmeargleEvosAttacks:
HoundourEvosAttacks:
HoundoomEvosAttacks:
WooperEvosAttacks: ; lv 25 evo
QuagsireEvosAttacks:
GligarEvosAttacks:
GliscorEvosAttacks:
GabiteEvosAttacks:
GarchompEvosAttacks:
DoduoEvosAttacks:
DodrioEvosAttacks:
PonytaEvosAttacks:
RapidashEvosAttacks:
SlowpokeEvosAttacks:
SlowbroEvosAttacks:
ShroomishEvosAttacks:
BreloomEvosAttacks:
SpinarakEvosAttacks:
AriadosEvosAttacks:
VenipedeEvosAttacks:
WhirlipedeEvosAttacks:
ScolipedeEvosAttacks:
JoltikEvosAttacks:
GalvantulaEvosAttacks:
SkorupiEvosAttacks:
DrapionEvosAttacks:
LarvestaEvosAttacks:
VolcaronaEvosAttacks:
MankeyEvosAttacks:
PrimeapeEvosAttacks:
AnnihilapeEvosAttacks:
FerroseedEvosAttacks:
FerrothornEvosAttacks:
ScytherEvosAttacks:
ScizorEvosAttacks:
KleavorEvosAttacks:
HeracrossEvosAttacks:
MeowthEvosAttacks:
PersianEvosAttacks:
SnubbullEvosAttacks:
GranbullEvosAttacks:
DrowzeeEvosAttacks:
HypnoEvosAttacks:
MrMimeEvosAttacks:
SudowoodoEvosAttacks:
KoffingEvosAttacks:
WeezingEvosAttacks:
GrimerEvosAttacks:
MukEvosAttacks:
ChandelureEvosAttacks:
MiltankEvosAttacks:
TaurosEvosAttacks:
MagnetonEvosAttacks:
MagnezoneEvosAttacks:
ShuckleEvosAttacks:
CorsolaEvosAttacks:
StaryuEvosAttacks:
StarmieEvosAttacks:
ChinchouEvosAttacks:
LanturnEvosAttacks:
TentacoolEvosAttacks:
TentacruelEvosAttacks:
SeadraEvosAttacks:
KingdraEvosAttacks:
LaprasEvosAttacks:
ClefairyEvosAttacks:
ClefableEvosAttacks:
SolrockEvosAttacks:
LunatoneEvosAttacks:
DelibirdEvosAttacks:
JynxEvosAttacks:
SnoruntEvosAttacks:
GlalieEvosAttacks:
FroslassEvosAttacks:
PiloswineEvosAttacks:
MamoswineEvosAttacks:
SneaselEvosAttacks:
WeavileEvosAttacks:
SneaslerEvosAttacks:
SnoverEvosAttacks:
AbomasnowEvosAttacks:
BaltoyEvosAttacks:
ClaydolEvosAttacks:
LucarioEvosAttacks:
BronzorEvosAttacks:
BronzongEvosAttacks:
SkarmoryEvosAttacks:
AggronEvosAttacks:
AegislashEvosAttacks:
MisdreavusEvosAttacks:
MismagiusEvosAttacks:
SnorlaxEvosAttacks:
TyranitarEvosAttacks:
SalamenceEvosAttacks:
MetagrossEvosAttacks:
HaxorusEvosAttacks:
OmanyteEvosAttacks:
OmastarEvosAttacks:
LileepEvosAttacks:
CradilyEvosAttacks:
AerodactylEvosAttacks:
RotomEvosAttacks:
AbsolEvosAttacks:
DuraludonEvosAttacks:
GholdengoEvosAttacks:
DarkraiEvosAttacks:
ArticunoEvosAttacks:
ZapdosEvosAttacks:
MoltresEvosAttacks:
LugiaEvosAttacks:
RaikouEvosAttacks:
EnteiEvosAttacks:
SuicuneEvosAttacks:
HoOhEvosAttacks:
UnownEvosAttacks:
JirachiEvosAttacks:
CelebiEvosAttacks:
DittoEvosAttacks:
MewEvosAttacks:
MewtwoEvosAttacks:
MelmetalEvosAttacks:
MagmarEvosAttacks:
RhyhornEvosAttacks:
TeddiursaEvosAttacks:
TogepiEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, SPLASH
	db 0 ; no more level-up moves

; to redo
DonphanEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, BRICK_BREAK
	learnset 1, BODY_PRESS
	learnset 1, BULK_UP
	learnset 1, COUNTER
	learnset 1, CLOSE_COMBAT
	db 0 ; no more level-up moves

NownEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, HIDDEN_POWER
	learnset 1, HIDDEN_FORCE
	learnset 1, RUNIC_POWER
	db 0 ; no more level-up moves

UmbreonEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, PAIN_SPLIT
	db 0 ; no more level-up moves

TreeckoEvosAttacks:
	evo EVOLVE_LEVEL, 16, GROVYLE
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, ABSORB
	learnset 4, QUICK_ATTACK
	learnset 7, MEGA_DRAIN
	learnset 16, LEECH_SEED
	learnset 19, RAZOR_LEAF
	learnset 25, DRAGON_RAGE
	learnset 28, SUBSTITUTE
	learnset 31, FALSE_SWIPE
	learnset 34, LEAF_BLADE
	learnset 40, GIGA_DRAIN
	learnset 43, NIGHT_SLASH
	learnset 46, SUNNY_DAY
	learnset 49, DRAGON_CLAW
	db 0 ; no more level-up moves

TorchicEvosAttacks:
	evo EVOLVE_LEVEL, 16, COMBUSKEN
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, EMBER
	learnset 4, QUICK_ATTACK
	learnset 7, PECK
	learnset 10, FLAME_CHARGE
	learnset 19, MACH_PUNCH
	learnset 28, FOCUS_ENERGY
	learnset 31, SLASH
	learnset 34, BULK_UP
	learnset 46, SUNNY_DAY
	learnset 49, FLAMETHROWER
	db 0 ; no more level-up moves

MudkipEvosAttacks:
	evo EVOLVE_LEVEL, 16, MARSHTOMP
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 1, WATER_GUN
	learnset 4, MUD_SLAP
	learnset 7, ROCK_THROW
	learnset 16, BULLDOZE
	learnset 22, ROCK_SLIDE
	learnset 28, AMNESIA
	learnset 31, SPIKES
	learnset 34, RAIN_DANCE
	learnset 40, SCREECH
	learnset 43, CURSE
	db 0 ; no more level-up moves

RaltsEvosAttacks:
	evo EVOLVE_LEVEL, 20, KIRLIA
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, CONFUSION
	learnset 4, TELEPORT
	learnset 10, CHARM
	learnset 13, CONFUSE_RAY
	learnset 19, HYPNOSIS
	learnset 22, PSYBEAM
	learnset 25, SAFEGUARD
	learnset 28, LIGHT_SCREEN
	learnset 31, REFLECT
	learnset 37, CALM_MIND
	learnset 40, PSYCHIC_M
	learnset 45, TRICK_ROOM
	learnset 46, MOONBLAST
	learnset 49, DREAM_EATER
	db 0 ; no more level-up moves

RowletEvosAttacks:
	evo EVOLVE_LEVEL, 17, DARTRIX
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 1, ABSORB
	learnset 4, ASTONISH
	learnset 7, PECK
	learnset 13, SPITE
	learnset 19, MEAN_LOOK
	learnset 22, RAZOR_LEAF
	learnset 31, HEX
	learnset 34, U_TURN
	learnset 37, SUCKER_PUNCH
	learnset 40, LEAF_BLADE
	learnset 43, SHADOW_CLAW
	learnset 46, SWORDS_DANCE
	learnset 49, GIGA_DRAIN
	db 0 ; no more level-up moves

DartrixEvosAttacks:
	evo EVOLVE_LEVEL, 34, DECIDUEYE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 1, ABSORB
	learnset 4, ASTONISH
	learnset 7, PECK
	learnset 13, SPITE
	learnset 19, MEAN_LOOK
	learnset 22, RAZOR_LEAF
	learnset 31, HEX
	learnset 34, U_TURN
	learnset 37, SUCKER_PUNCH
	learnset 40, LEAF_BLADE
	learnset 43, SHADOW_CLAW
	learnset 46, SWORDS_DANCE
	learnset 49, GIGA_DRAIN
	db 0 ; no more level-up moves

DecidueyeEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 1, ABSORB
	learnset 4, ASTONISH
	learnset 7, PECK
	learnset 13, SPITE
	learnset 19, MEAN_LOOK
	learnset 22, RAZOR_LEAF
	learnset 31, HEX
	learnset 34, U_TURN
	learnset 37, SUCKER_PUNCH
	learnset 40, LEAF_BLADE
	learnset 43, SHADOW_CLAW
	learnset 46, SWORDS_DANCE
	learnset 49, GIGA_DRAIN
	db 0 ; no more level-up moves

LittenEvosAttacks:
	evo EVOLVE_LEVEL, 17, TORRACAT
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, EMBER
	learnset 10, BITE
	learnset 13, FLAME_CHARGE
	learnset 16, SCARY_FACE
	learnset 19, LOW_KICK
	learnset 25, FACADE
	learnset 28, FIRE_FANG
	learnset 31, SEISMIC_TOSS
	learnset 34, SUCKER_PUNCH
	learnset 37, U_TURN
	learnset 40, BULK_UP
	learnset 43, KNOCK_OFF
	learnset 46, SWORDS_DANCE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

TorracatEvosAttacks:
	evo EVOLVE_LEVEL, 34, INCINEROAR
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, EMBER
	learnset 10, BITE
	learnset 13, FLAME_CHARGE
	learnset 16, SCARY_FACE
	learnset 19, LOW_KICK
	learnset 25, FACADE
	learnset 28, FIRE_FANG
	learnset 31, SEISMIC_TOSS
	learnset 34, SUCKER_PUNCH
	learnset 37, U_TURN
	learnset 40, BULK_UP
	learnset 43, KNOCK_OFF
	learnset 46, SWORDS_DANCE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

IncineroarEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, EMBER
	learnset 10, BITE
	learnset 13, FLAME_CHARGE
	learnset 16, SCARY_FACE
	learnset 19, LOW_KICK
	learnset 25, FACADE
	learnset 28, FIRE_FANG
	learnset 31, SEISMIC_TOSS
	learnset 34, SUCKER_PUNCH
	learnset 37, U_TURN
	learnset 40, BULK_UP
	learnset 43, KNOCK_OFF
	learnset 46, SWORDS_DANCE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

PopplioEvosAttacks:
	evo EVOLVE_LEVEL, 17, BRIONNE
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, WATER_GUN
	learnset 7, SING
	learnset 13, ICY_WIND
	learnset 16, ENCORE
	learnset 19, BUBBLEBEAM
	learnset 31, RAIN_DANCE
	learnset 34, CALM_MIND
	learnset 40, MOONBLAST
	learnset 43, PERISH_SONG
	learnset 46, MIRROR_COAT
	learnset 49, HEAL_BELL
	db 0 ; no more level-up moves

BrionneEvosAttacks:
	evo EVOLVE_LEVEL, 34, PRIMARINA
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, WATER_GUN
	learnset 7, SING
	learnset 13, ICY_WIND
	learnset 16, ENCORE
	learnset 19, BUBBLEBEAM
	learnset 31, RAIN_DANCE
	learnset 34, CALM_MIND
	learnset 40, MOONBLAST
	learnset 43, PERISH_SONG
	learnset 46, MIRROR_COAT
	learnset 49, HEAL_BELL
	db 0 ; no more level-up moves

AronEvosAttacks:
	evo EVOLVE_LEVEL, 25, LAIRON
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, HARDEN
	learnset 1, METAL_CLAW
	learnset 4, MUD_SLAP
	learnset 7, ROCK_THROW
	learnset 10, HEADBUTT
	learnset 13, ROCK_TOMB
	learnset 16, ROAR
	learnset 19, BULLDOZE
	learnset 25, SCREECH
	learnset 28, CURSE
	learnset 34, ROCK_SLIDE
	learnset 43, BODY_PRESS
	learnset 46, EARTHQUAKE
	learnset 49, DOUBLE_EDGE
	db 0 ; no more level-up moves

LaironEvosAttacks:
	evo EVOLVE_LEVEL, 45, AGGRON
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, HARDEN
	learnset 1, METAL_CLAW
	learnset 4, MUD_SLAP
	learnset 7, ROCK_THROW
	learnset 10, HEADBUTT
	learnset 13, ROCK_TOMB
	learnset 16, ROAR
	learnset 19, BULLDOZE
	learnset 25, SCREECH
	learnset 28, CURSE
	learnset 34, ROCK_SLIDE
	learnset 43, BODY_PRESS
	learnset 46, EARTHQUAKE
	learnset 49, DOUBLE_EDGE
	db 0 ; no more level-up moves

DuskullEvosAttacks:
	evo EVOLVE_LEVEL, 30, DUSCLOPS
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, NIGHT_SHADE
	learnset 1, ASTONISH
	learnset 5, DISABLE
	learnset 9, FORESIGHT
	learnset 13, CONFUSE_RAY
	learnset 21, HEX
	learnset 25, CURSE
	learnset 30, SHADOW_PUNCH
	learnset 33, PAIN_SPLIT
	learnset 39, MEAN_LOOK
	learnset 42, FIRE_PUNCH
	learnset 45, ICE_PUNCH
	learnset 46, TRICK_ROOM
	learnset 48, THUNDERPUNCH
	db 0 ; no more level-up moves

BagonEvosAttacks:
	evo EVOLVE_LEVEL, 30, SHELGON
	db 0 ; no more evolutions
	learnset 1, EMBER
	learnset 1, LEER
	learnset 1, BITE
	learnset 9, HEADBUTT
	learnset 13, SCARY_FACE
	learnset 21, FIRE_FANG
	learnset 29, ZEN_HEADBUTT
	learnset 30, PROTECT
	learnset 33, DRAGON_CLAW
	learnset 39, CRUNCH
	learnset 42, FOCUS_ENERGY
	learnset 45, DRAGON_DANCE
	learnset 48, FLAMETHROWER
	learnset 50, FLY
	db 0 ; no more level-up moves

ShelgonEvosAttacks:
	evo EVOLVE_LEVEL, 50, SALAMENCE
	db 0 ; no more evolutions
	learnset 1, EMBER
	learnset 1, LEER
	learnset 1, BITE
	learnset 9, HEADBUTT
	learnset 13, SCARY_FACE
	learnset 21, FIRE_FANG
	learnset 29, ZEN_HEADBUTT
	learnset 30, PROTECT
	learnset 33, DRAGON_CLAW
	learnset 39, CRUNCH
	learnset 42, FOCUS_ENERGY
	learnset 45, DRAGON_DANCE
	learnset 48, FLAMETHROWER
	learnset 50, FLY
	db 0 ; no more level-up moves

BeldumEvosAttacks:
	evo EVOLVE_LEVEL, 20, METANG
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, CONFUSION
	learnset 5, METAL_CLAW
	learnset 9, SCARY_FACE
	learnset 13, HEADBUTT
	learnset 17, PSYBEAM
	learnset 20, BULLET_PUNCH
	learnset 28, REFLECT
	learnset 31, ICE_PUNCH
	learnset 34, THUNDERPUNCH
	learnset 37, ZEN_HEADBUTT
	learnset 40, AGILITY
	learnset 43, PSYCHIC_M
	learnset 45, METEOR_MASH
	db 0 ; no more level-up moves

MetangEvosAttacks:
	evo EVOLVE_LEVEL, 45, METAGROSS
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, CONFUSION
	learnset 5, METAL_CLAW
	learnset 9, SCARY_FACE
	learnset 13, HEADBUTT
	learnset 17, PSYBEAM
	learnset 20, BULLET_PUNCH
	learnset 28, REFLECT
	learnset 31, ICE_PUNCH
	learnset 34, THUNDERPUNCH
	learnset 37, ZEN_HEADBUTT
	learnset 40, AGILITY
	learnset 43, PSYCHIC_M
	learnset 45, METEOR_MASH
	db 0 ; no more level-up moves

LatiasEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, CONFUSION
	learnset 5, CHARM
	learnset 10, RECOVER
	learnset 15, SAFEGUARD
	learnset 20, PSYBEAM
	learnset 25, LIGHT_SCREEN
	learnset 30, REFLECT
	learnset 45, CALM_MIND
	learnset 50, PSYCHIC_M
	db 0 ; no more level-up moves

LatiosEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, CONFUSION
	learnset 1, DRAGON_DANCE
	learnset 10, RECOVER
	learnset 15, SAFEGUARD
	learnset 20, PSYBEAM
	learnset 30, ZEN_HEADBUTT
	learnset 35, AGILITY
	learnset 45, CALM_MIND
	learnset 50, PSYCHIC_M
	db 0 ; no more level-up moves

KyogreEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, WATER_GUN
	learnset 1, ANCIENTPOWER
	learnset 7, SCARY_FACE
	learnset 30, RAIN_DANCE
	learnset 36, ICE_BEAM
	learnset 40, CALM_MIND
	learnset 43, SCALD
	learnset 46, REST
	learnset 50, HYDRO_PUMP
	db 0 ; no more level-up moves

GroudonEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, MUD_SLAP
	learnset 1, ANCIENTPOWER
	learnset 7, SCARY_FACE
	learnset 30, SUNNY_DAY
	learnset 33, BULK_UP
	learnset 36, EARTHQUAKE
	learnset 40, FIRE_PUNCH
	learnset 43, STONE_EDGE
	learnset 46, REST
	learnset 50, FIRE_BLAST
	db 0 ; no more level-up moves

RayquazaEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, ANCIENTPOWER
	learnset 7, SCARY_FACE
	learnset 14, WING_ATTACK
	learnset 27, EXTREMESPEED
	learnset 33, DRAGON_DANCE
	learnset 36, DRAGON_CLAW
	learnset 40, EARTHQUAKE
	learnset 46, REST
	learnset 50, FLY
	db 0 ; no more level-up moves

VulpixAEvosAttacks:
	evo EVOLVE_LEVEL, 30, NINETALES_A
	evo EVOLVE_ITEM, FIRE_STONE, VULPIX
	db 0 ; no more evolutions
	learnset 1, POWDER_SNOW
	learnset 4, QUICK_ATTACK
	learnset 7, DISABLE
	learnset 10, SPITE
	learnset 13, ICY_WIND
	learnset 22, AURORA_BEAM
	learnset 25, HEX
	learnset 31, FREEZE_DRY
	learnset 34, HYPNOSIS
	learnset 37, MIST
	learnset 40, ICE_BEAM
	learnset 49, CALM_MIND
	db 0 ; no more level-up moves

VoltorbHEvosAttacks:
	evo EVOLVE_LEVEL, 30, ELECTRODE_H
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, THUNDERSHOCK
	learnset 4, ABSORB
	learnset 7, STUN_SPORE
	learnset 19, SPARK
	learnset 25, RAZOR_LEAF
	learnset 28, LEECH_SEED
	learnset 31, LIGHT_SCREEN
	learnset 40, THUNDERBOLT
	learnset 43, GIGA_DRAIN
	learnset 46, MIRROR_COAT
	db 0 ; no more level-up moves

ElectrodeHEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, THUNDERSHOCK
	learnset 4, ABSORB
	learnset 7, STUN_SPORE
	learnset 19, SPARK
	learnset 25, RAZOR_LEAF
	learnset 28, LEECH_SEED
	learnset 31, LIGHT_SCREEN
	learnset 40, THUNDERBOLT
	learnset 43, GIGA_DRAIN
	learnset 46, MIRROR_COAT
	db 0 ; no more level-up moves

GrowlitheHEvosAttacks:
	evo EVOLVE_ITEM, FIRE_STONE, ARCANINE_H
	evo EVOLVE_LEVEL, 36, ARCANINE_H
	db 0 ; no more evolutions
	learnset 1, BITE
	learnset 1, EMBER
	learnset 4, ROAR
	learnset 7, ROCK_THROW
	learnset 10, QUICK_ATTACK
	learnset 13, FLAME_CHARGE
	learnset 16, FIRE_SPIN
	learnset 22, FIRE_FANG
	learnset 28, ROCK_BLAST
	learnset 34, CRUNCH
	learnset 37, ROCK_SLIDE
	learnset 43, BULLDOZE
	learnset 46, DOUBLE_EDGE
	db 0 ; no more level-up moves

ArcanineHEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, BITE
	learnset 1, EMBER
	learnset 4, ROAR
	learnset 7, ROCK_THROW
	learnset 10, QUICK_ATTACK
	learnset 13, FLAME_CHARGE
	learnset 16, FIRE_SPIN
	learnset 22, FIRE_FANG
	learnset 28, ROCK_BLAST
	learnset 34, CRUNCH
	learnset 37, ROCK_SLIDE
	learnset 43, BULLDOZE
	learnset 46, DOUBLE_EDGE
	db 0 ; no more level-up moves

DiglettAEvosAttacks:
	evo EVOLVE_LEVEL, 26, DUGTRIO_A
	db 0 ; no more evolutions
	learnset 1, METAL_CLAW
	learnset 4, GROWL
	learnset 7, ASTONISH
	learnset 13, ROCK_THROW
	learnset 16, BULLDOZE
	learnset 19, SUCKER_PUNCH
	learnset 22, PURSUIT
	learnset 25, SANDSTORM
	learnset 37, EARTHQUAKE
	learnset 40, ROCK_SLIDE
	learnset 43, SWORDS_DANCE
	learnset 46, METEOR_MASH
	learnset 49, KNOCK_OFF
	db 0 ; no more level-up moves

ElekidEvosAttacks:
	evo EVOLVE_LEVEL, 30, ELECTABUZZ
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, THUNDERSHOCK
	learnset 4, QUICK_ATTACK
	learnset 7, THUNDER_WAVE
	learnset 10, MACH_PUNCH
	learnset 16, LIGHT_SCREEN
	learnset 22, SCREECH
	learnset 25, THUNDERPUNCH
	learnset 31, LOW_KICK
	learnset 37, CONFUSE_RAY
	learnset 40, THUNDERBOLT
	db 0 ; no more level-up moves

MagbyEvosAttacks:
	evo EVOLVE_LEVEL, 30, MAGMAR
	db 0 ; no more evolutions
	learnset 1, EMBER
	learnset 1, LEER
	learnset 7, SMOKESCREEN
	learnset 10, MACH_PUNCH
	learnset 13, FIRE_SPIN
	learnset 19, SCARY_FACE
	learnset 22, FIRE_PUNCH
	learnset 31, LOW_KICK
	learnset 37, CONFUSE_RAY
	learnset 40, FLAMETHROWER
	learnset 50, BRICK_BREAK
	db 0 ; no more level-up moves

SmoochumEvosAttacks:
	evo EVOLVE_LEVEL, 30, JYNX
	db 0 ; no more evolutions
	learnset 1, LICK
	learnset 4, POWDER_SNOW
	learnset 7, CONFUSION
	learnset 10, LOVELY_KISS
	learnset 25, ICE_PUNCH
	learnset 28, PSYBEAM
	learnset 31, MEAN_LOOK
	learnset 34, HEX
	learnset 40, PSYCHIC_M
	learnset 43, ICE_BEAM
	learnset 45, TRICK_ROOM
	learnset 46, CALM_MIND
	db 0 ; no more level-up moves

ElectivireEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, THUNDERSHOCK
	learnset 4, QUICK_ATTACK
	learnset 7, THUNDER_WAVE
	learnset 10, MACH_PUNCH
	learnset 16, LIGHT_SCREEN
	learnset 22, SCREECH
	learnset 25, THUNDERPUNCH
	learnset 31, LOW_KICK
	learnset 37, CONFUSE_RAY
	learnset 40, THUNDERBOLT
	db 0 ; no more level-up moves

ExeggcuteEvosAttacks:
	evo EVOLVE_ITEM, LEAF_STONE, EXEGGUTOR
	evo EVOLVE_LEVEL, 36, EXEGGUTOR
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 1, HYPNOSIS
	learnset 7, REFLECT
	learnset 10, LEECH_SEED
	learnset 13, CONFUSION
	learnset 16, POISONPOWDER
	learnset 19, STUN_SPORE
	learnset 22, MEGA_DRAIN
	learnset 28, PSYBEAM
	learnset 31, SLEEP_POWDER
	learnset 34, GIGA_DRAIN
	learnset 40, PSYCHIC_M
	learnset 45, TRICK_ROOM
	learnset 50, CALM_MIND
	db 0 ; no more level-up moves

ExeggutorEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 1, HYPNOSIS
	learnset 7, REFLECT
	learnset 10, LEECH_SEED
	learnset 13, CONFUSION
	learnset 16, POISONPOWDER
	learnset 19, STUN_SPORE
	learnset 22, MEGA_DRAIN
	learnset 28, PSYBEAM
	learnset 31, SLEEP_POWDER
	learnset 34, GIGA_DRAIN
	learnset 40, PSYCHIC_M
	learnset 45, TRICK_ROOM
	learnset 50, CALM_MIND
	db 0 ; no more level-up moves

NidoranFEvosAttacks:
	evo EVOLVE_LEVEL, 16, NIDORINA
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, TACKLE
	learnset 7, POISON_STING
	learnset 13, BITE
	learnset 20, TOXIC_SPIKES
	learnset 22, STOMP
	learnset 28, SPIKES
	learnset 31, TOXIC
	learnset 34, BODY_SLAM
	learnset 37, CRUNCH
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, BODY_PRESS
	db 0 ; no more level-up moves

NidorinaEvosAttacks:
	evo EVOLVE_ITEM, MOON_STONE, NIDOQUEEN
	evo EVOLVE_LEVEL, 36, NIDOQUEEN
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, TACKLE
	learnset 7, POISON_STING
	learnset 13, BITE
	learnset 20, TOXIC_SPIKES
	learnset 22, STOMP
	learnset 28, SPIKES
	learnset 31, TOXIC
	learnset 34, BODY_SLAM
	learnset 37, CRUNCH
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, BODY_PRESS
	db 0 ; no more level-up moves

NidoqueenEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, TACKLE
	learnset 7, POISON_STING
	learnset 13, BITE
	learnset 20, TOXIC_SPIKES
	learnset 22, STOMP
	learnset 28, SPIKES
	learnset 31, TOXIC
	learnset 34, BODY_SLAM
	learnset 37, CRUNCH
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, BODY_PRESS
	db 0 ; no more level-up moves

NidoranMEvosAttacks:
	evo EVOLVE_LEVEL, 16, NIDORINO
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, PECK
	learnset 4, POISON_STING
	learnset 7, FOCUS_ENERGY
	learnset 19, HORN_ATTACK
	learnset 20, TOXIC_SPIKES
	learnset 25, SUCKER_PUNCH
	learnset 28, BULLDOZE
	learnset 34, BRICK_BREAK
	learnset 37, POISON_JAB
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, THRASH
	db 0 ; no more level-up moves


SECTION "Evolutions and Attacks 2", ROMX

NidorinoEvosAttacks:
	evo EVOLVE_ITEM, MOON_STONE, NIDOKING
	evo EVOLVE_LEVEL, 36, NIDOKING
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, PECK
	learnset 4, POISON_STING
	learnset 7, FOCUS_ENERGY
	learnset 19, HORN_ATTACK
	learnset 20, TOXIC_SPIKES
	learnset 25, SUCKER_PUNCH
	learnset 28, BULLDOZE
	learnset 34, BRICK_BREAK
	learnset 37, POISON_JAB
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, THRASH
	db 0 ; no more level-up moves

NidokingEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, PECK
	learnset 4, POISON_STING
	learnset 7, FOCUS_ENERGY
	learnset 19, HORN_ATTACK
	learnset 20, TOXIC_SPIKES
	learnset 25, SUCKER_PUNCH
	learnset 28, BULLDOZE
	learnset 34, BRICK_BREAK
	learnset 37, POISON_JAB
	learnset 40, EARTHQUAKE
	learnset 45, SLUDGE_BOMB
	learnset 48, THRASH
	db 0 ; no more level-up moves

CleffaEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, CLEFAIRY
	evo EVOLVE_LEVEL, 20, CLEFAIRY
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 7, ENCORE
	learnset 10, SING
	learnset 16, METRONOME
	learnset 34, LIGHT_SCREEN
	learnset 38, REFLECT
	learnset 41, MOONBLAST
	learnset 47, CALM_MIND
	db 0 ; no more level-up moves

PichuEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, PIKACHU
	evo EVOLVE_LEVEL, 20, PIKACHU
	db 0 ; no more evolutions
	learnset 1, THUNDERSHOCK
	learnset 1, GROWL
	learnset 7, QUICK_ATTACK
	learnset 10, THUNDER_WAVE
	learnset 16, DOUBLE_TEAM
	learnset 22, SPARK
	learnset 25, CHARM
	learnset 30, GROWTH
	learnset 32, AGILITY
	learnset 35, VOLT_SWITCH
	learnset 41, THUNDERBOLT
	learnset 44, LIGHT_SCREEN
	db 0 ; no more level-up moves

ElectabuzzEvosAttacks:
	evo EVOLVE_LEVEL, 40, ELECTIVIRE
	db 0 ; no more evolutions
	learnset 1, SPLASH
	db 0 ; no more level-up moves

GibleEvosAttacks:
	evo EVOLVE_LEVEL, 24, GABITE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 7, DRAGON_RAGE
	learnset 13, SANDSTORM
	learnset 19, SAND_TOMB
	learnset 25, SLASH
	learnset 27, DRAGON_CLAW
	learnset 31, DIG
	db 0 ; no more level-up moves

FearowEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 1, GROWL
	learnset 4, LEER
	learnset 8, PURSUIT
	learnset 11, FURY_STRIKES
	learnset 28, AGILITY
	learnset 32, WING_ATTACK
	learnset 36, FOCUS_ENERGY
	learnset 41, DRILL_PECK
	learnset 46, HURRICANE
	db 0 ; no more level-up moves

SpearowEvosAttacks:
	evo EVOLVE_LEVEL, 20, FEAROW
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 1, GROWL
	learnset 4, LEER
	learnset 8, PURSUIT
	learnset 11, FURY_STRIKES
	learnset 25, AGILITY
	learnset 29, WING_ATTACK
	learnset 31, FOCUS_ENERGY
	learnset 37, DRILL_PECK
	db 0 ; no more level-up moves

TangrowthEvosAttacks:
	db 0 ; no more evolutions
	learnset 4, SLEEP_POWDER
	learnset 7, ABSORB
	learnset 10, WRAP
	learnset 13, POISONPOWDER
	learnset 15, VINE_WHIP
	learnset 18, GROWTH
	learnset 21, MEGA_DRAIN
	learnset 24, STUN_SPORE
	learnset 37, GIGA_DRAIN
	learnset 43, ANCIENTPOWER
	learnset 48, BODY_SLAM
	db 0 ; no more level-up moves

TangelaEvosAttacks:
	evo EVOLVE_LEVEL, 37, TANGROWTH
	db 0 ; no more evolutions
	learnset 4, SLEEP_POWDER
	learnset 7, ABSORB
	learnset 10, WRAP
	learnset 13, POISONPOWDER
	learnset 15, VINE_WHIP
	learnset 18, GROWTH
	learnset 21, MEGA_DRAIN
	learnset 24, STUN_SPORE
	learnset 33, GIGA_DRAIN
	learnset 37, ANCIENTPOWER
	learnset 40, BODY_SLAM
	learnset 45, ENERGY_BALL
	db 0 ; no more level-up moves

GolemAEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, DEFENSE_CURL
	learnset 4, MUD_SLAP
	learnset 10, ROLLOUT
	learnset 12, SPARK
	learnset 16, ROCK_THROW
	learnset 18, ROCK_TOMB
	learnset 22, THUNDERPUNCH
	learnset 30, STEALTH_ROCK
	learnset 34, ROCK_BLAST
	learnset 44, EXPLOSION
	learnset 50, DOUBLE_EDGE
	db 0 ; no more level-up moves

GravelerAEvosAttacks:
	evo EVOLVE_TRADE, -1, GOLEM_A
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, DEFENSE_CURL
	learnset 4, MUD_SLAP
	learnset 10, ROLLOUT
	learnset 12, SPARK
	learnset 16, ROCK_THROW
	learnset 18, ROCK_TOMB
	learnset 22, THUNDERPUNCH
	learnset 30, STEALTH_ROCK
	learnset 34, ROCK_BLAST
	learnset 44, EXPLOSION
	learnset 50, DOUBLE_EDGE
	db 0 ; no more level-up moves

GeodudeAEvosAttacks:
	evo EVOLVE_LEVEL, 25, GRAVELER_A
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, DEFENSE_CURL
	learnset 4, MUD_SLAP
	learnset 10, ROLLOUT
	learnset 12, SPARK
	learnset 16, ROCK_THROW
	learnset 18, ROCK_TOMB
	learnset 22, THUNDERPUNCH
	learnset 28, STEALTH_ROCK
	learnset 30, ROCK_BLAST
	learnset 36, EXPLOSION
	learnset 40, DOUBLE_EDGE
	learnset 42, STONE_EDGE
	db 0 ; no more level-up moves

RapidashGEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 9, CONFUSION
	learnset 17, STOMP
	learnset 21, PSYBEAM
	learnset 37, AGILITY
	learnset 41, PSYCHIC_M
	learnset 49, MOONBLAST
	db 0 ; no more level-up moves

PonytaGEvosAttacks:
	evo EVOLVE_LEVEL, 30, RAPIDASH_G
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, GROWL
	learnset 9, CONFUSION
	learnset 17, STOMP
	learnset 21, PSYBEAM
	learnset 37, AGILITY
	learnset 41, PSYCHIC_M
	learnset 49, MOONBLAST
	db 0 ; no more level-up moves

SlowkingGEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, CURSE
	learnset 1, TACKLE
	learnset 5, GROWL
	learnset 9, WATER_GUN
	learnset 14, CONFUSION
	learnset 19, DISABLE
	learnset 23, HEADBUTT
	learnset 32, ZEN_HEADBUTT
	learnset 36, NASTY_PLOT
	learnset 41, SWAGGER
	learnset 45, PSYCHIC_M
	learnset 49, RAIN_DANCE
	db 0 ; no more level-up moves

SlowbroGEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, CURSE
	learnset 1, TACKLE
	learnset 5, GROWL
	learnset 9, WATER_GUN
	learnset 14, CONFUSION
	learnset 19, DISABLE
	learnset 23, HEADBUTT
	learnset 32, ZEN_HEADBUTT
	learnset 36, SLACK_OFF
	learnset 43, AMNESIA
	learnset 49, PSYCHIC_M
	db 0 ; no more level-up moves

SlowpokeGEvosAttacks:
	evo EVOLVE_TRADE, KINGS_ROCK, SLOWKING_G
	evo EVOLVE_LEVEL, 37, SLOWBRO_G
	db 0 ; no more evolutions
	learnset 1, CURSE
	learnset 1, TACKLE
	learnset 5, GROWL
	learnset 9, ACID
	learnset 14, CONFUSION
	learnset 19, DISABLE
	learnset 23, HEADBUTT
	learnset 32, ZEN_HEADBUTT
	learnset 36, SLACK_OFF
	learnset 41, AMNESIA
	learnset 45, PSYCHIC_M
	learnset 49, RAIN_DANCE
	db 0 ; no more level-up moves

TyphlosionHEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 6, SMOKESCREEN
	learnset 10, EMBER
	learnset 13, QUICK_ATTACK
	learnset 24, DEFENSE_CURL
	learnset 31, SWIFT
	learnset 35, FLAME_CHARGE
	learnset 48, FLAMETHROWER
	db 0 ; no more level-up moves

SneaselHEvosAttacks:
	evo EVOLVE_LEVEL, 40, SNEASLER
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 8, QUICK_ATTACK
	learnset 10, POISON_STING
	learnset 14, MACH_PUNCH
	learnset 20, AGILITY
	learnset 22, METAL_CLAW
	learnset 28, BRICK_BREAK
	learnset 32, SCREECH
	learnset 35, SLASH
	learnset 40, POISON_JAB
	learnset 44, GUNK_SHOT
	learnset 47, CLOSE_COMBAT
	db 0 ; no more level-up moves

BudewEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, ROSELIA
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 4, GROWTH
	learnset 7, ACID
	learnset 10, STUN_SPORE
	learnset 13, MEGA_DRAIN
	learnset 16, SLEEP_POWDER
	db 0 ; no more level-up moves

RegirockEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, EXPLOSION
	learnset 1, STOMP
	learnset 7, ROCK_THROW
	learnset 19, BULLDOZE
	learnset 25, CURSE
	learnset 31, ANCIENTPOWER
	learnset 43, STONE_EDGE
	db 0 ; no more level-up moves

RegiceEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, EXPLOSION
	learnset 1, STOMP
	learnset 7, ICY_WIND
	learnset 19, BULLDOZE
	learnset 25, CURSE
	learnset 31, ANCIENTPOWER
	learnset 37, AMNESIA
	learnset 43, ICE_BEAM
	db 0 ; no more level-up moves

RegisteelEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, EXPLOSION
	learnset 1, STOMP
	learnset 7, METAL_CLAW
	learnset 19, BULLDOZE
	learnset 25, CURSE
	learnset 31, ANCIENTPOWER
	learnset 37, AMNESIA
	learnset 43, IRON_HEAD
	db 0 ; no more level-up moves

RegielekiEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, EXPLOSION
	learnset 1, RAPID_SPIN
	learnset 7, THUNDERSHOCK
	learnset 19, BULLDOZE
	learnset 25, CURSE
	learnset 31, ANCIENTPOWER
	learnset 37, AGILITY
	learnset 43, THUNDERBOLT
	learnset 49, EXTREMESPEED
	db 0 ; no more level-up moves

RegidragoEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, EXPLOSION
	learnset 19, BULLDOZE
	learnset 25, CURSE
	learnset 31, ANCIENTPOWER
	learnset 37, DRAGON_DANCE
	learnset 43, DRAGON_CLAW
	db 0 ; no more level-up moves

RegigigasEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, KNOCK_OFF
	learnset 1, CONFUSE_RAY
	learnset 1, FORESIGHT
	learnset 40, PROTECT
	learnset 50, ZEN_HEADBUTT
	db 0 ; no more level-up moves

ZweilousEvosAttacks:
	evo EVOLVE_LEVEL, 50, HYDREIGON
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, DRAGON_RAGE
	learnset 4, FOCUS_ENERGY
	learnset 9, BITE
	learnset 12, HEADBUTT
	learnset 20, ROAR
	learnset 25, CRUNCH
	learnset 32, DRAGON_PULSE
	learnset 48, BODY_SLAM
	learnset 50, SCARY_FACE
	db 0 ; no more level-up moves

DeinoEvosAttacks:
	evo EVOLVE_LEVEL, 40, ZWEILOUS
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, DRAGON_RAGE
	learnset 4, FOCUS_ENERGY
	learnset 9, BITE
	learnset 12, HEADBUTT
	learnset 20, ROAR
	learnset 25, CRUNCH
	learnset 32, DRAGON_PULSE
	learnset 48, BODY_SLAM
	learnset 50, SCARY_FACE
	db 0 ; no more level-up moves

DrakloakEvosAttacks:
	evo EVOLVE_LEVEL, 50, DRAGAPULT
	db 0 ; no more evolutions
	learnset 1, DRAGON_PULSE
	learnset 1, ASTONISH
	learnset 1, DRAGON_RAGE
	learnset 1, QUICK_ATTACK
	learnset 1, BITE
	learnset 18, HEX
	learnset 24, AGILITY
	learnset 36, U_TURN
	learnset 42, DRAGON_DANCE
	db 0 ; no more level-up moves

DreepyEvosAttacks:
	evo EVOLVE_LEVEL, 40, DRAKLOAK
	db 0 ; no more evolutions
	learnset 1, ASTONISH
	learnset 1, DRAGON_RAGE
	learnset 1, QUICK_ATTACK
	learnset 1, BITE
	db 0 ; no more level-up moves

FraxureEvosAttacks:
	evo EVOLVE_LEVEL, 48, HAXORUS
	db 0 ; no more evolutions
	learnset 4, LEER
	learnset 7, BITE
	learnset 10, DRAGON_RAGE
	learnset 16, SCARY_FACE
	learnset 20, SLASH
	learnset 24, FALSE_SWIPE
	learnset 28, DRAGON_CLAW
	learnset 32, DRAGON_DANCE
	learnset 36, SWAGGER
	learnset 42, DRAGON_PULSE
	learnset 48, SWORDS_DANCE
	db 0 ; no more level-up moves

AxewEvosAttacks:
	evo EVOLVE_LEVEL, 38, FRAXURE
	db 0 ; no more evolutions
	learnset 4, LEER
	learnset 7, BITE
	learnset 10, DRAGON_RAGE
	learnset 16, SCARY_FACE
	learnset 20, SLASH
	learnset 24, FALSE_SWIPE
	learnset 28, DRAGON_CLAW
	learnset 32, DRAGON_DANCE
	learnset 36, SWAGGER
	learnset 41, DRAGON_PULSE
	learnset 46, SWORDS_DANCE
	db 0 ; no more level-up moves

OrthwormEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, WRAP
	learnset 1, HARDEN
	learnset 7, MUD_SLAP
	learnset 12, ROCK_TOMB
	learnset 16, BULLDOZE
	learnset 21, IRON_HEAD
	learnset 30, DIG
	learnset 34, SANDSTORM
	learnset 47, EARTHQUAKE
	db 0 ; no more level-up moves

LampentEvosAttacks:
	evo EVOLVE_LEVEL, 48, CHANDELURE
	db 0 ; no more evolutions
	learnset 1, EMBER
	learnset 1, ASTONISH
	learnset 7, FIRE_SPIN
	learnset 10, CONFUSE_RAY
	learnset 13, NIGHT_SHADE
	learnset 16, WILL_O_WISP
	learnset 24, DESTINY_BOND
	learnset 28, HEX
	learnset 45, CURSE
	db 0 ; no more level-up moves

LitwickEvosAttacks:
	evo EVOLVE_LEVEL, 41, LAMPENT
	db 0 ; no more evolutions
	learnset 1, EMBER
	learnset 1, ASTONISH
	learnset 7, FIRE_SPIN
	learnset 10, CONFUSE_RAY
	learnset 13, NIGHT_SHADE
	learnset 16, WILL_O_WISP
	learnset 24, DESTINY_BOND
	learnset 28, HEX
	learnset 43, CURSE
	learnset 49, SHADOW_BALL
	db 0 ; no more level-up moves

XatuEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, AIR_SLASH
	learnset 1, PECK
	learnset 1, LEER
	learnset 6, NIGHT_SHADE
	learnset 9, TELEPORT
	learnset 12, CONFUSION
	learnset 23, CONFUSE_RAY
	learnset 29, ROOST
	learnset 35, PSYCHIC_M
	learnset 39, AMNESIA
	learnset 43, BATON_PASS
	db 0 ; no more level-up moves

NatuEvosAttacks:
	evo EVOLVE_LEVEL, 25, XATU
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 1, LEER
	learnset 6, NIGHT_SHADE
	learnset 9, TELEPORT
	learnset 12, CONFUSION
	learnset 23, CONFUSE_RAY
	learnset 28, ROOST
	learnset 33, PSYCHIC_M
	learnset 36, AMNESIA
	learnset 39, BATON_PASS
	learnset 47, DARK_PULSE
	learnset 50, NASTY_PLOT
	db 0 ; no more level-up moves

EscavalierEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 4, LEER
	learnset 20, HEADBUTT
	learnset 25, FALSE_SWIPE
	learnset 28, BUG_BUZZ
	learnset 32, SLASH
	learnset 37, IRON_HEAD
	learnset 44, X_SCISSOR
	db 0 ; no more level-up moves

KarrablastEvosAttacks:
	evo EVOLVE_TRADE, -1, ESCAVALIER
	db 0 ; no more evolutions
	learnset 1, PECK
	learnset 4, LEER
	learnset 20, HEADBUTT
	learnset 25, FALSE_SWIPE
	learnset 28, BUG_BUZZ
	learnset 32, SLASH
	learnset 40, SCARY_FACE
	learnset 44, X_SCISSOR
	learnset 49, FLAIL
	db 0 ; no more level-up moves

AccelgorEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 4, ACID
	learnset 8, MEGA_DRAIN
	learnset 13, CURSE
	learnset 16, SIGNAL_BEAM
	learnset 20, REST
	learnset 25, GIGA_DRAIN
	learnset 28, PROTECT
	learnset 32, AGILITY
	learnset 37, BUG_BUZZ
	learnset 40, U_TURN
	learnset 49, RECOVER
	db 0 ; no more level-up moves

ShelmetEvosAttacks:
	evo EVOLVE_TRADE, -1, ACCELGOR
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 4, ACID
	learnset 8, MEGA_DRAIN
	learnset 13, CURSE
	learnset 16, SIGNAL_BEAM
	learnset 20, REST
	learnset 25, GIGA_DRAIN
	learnset 28, PROTECT
	learnset 37, BUG_BUZZ
	learnset 40, BODY_SLAM
	learnset 49, RECOVER
	learnset 50, POWER_GEM
	db 0 ; no more level-up moves

MunchlaxEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, SNORLAX
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, METRONOME
	learnset 1, LICK
	learnset 4, DEFENSE_CURL
	learnset 9, AMNESIA
	learnset 12, LICK
	learnset 17, HEADBUTT
	learnset 20, SCREECH
	learnset 25, BODY_SLAM
	learnset 28, REST
	learnset 36, ROLLOUT
	learnset 41, CURSE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

RioluEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, LUCARIO
	db 0 ; no more evolutions
	learnset 1, FORESIGHT
	learnset 1, QUICK_ATTACK
	learnset 6, COUNTER
	learnset 15, KARATE_CHOP
	learnset 24, SCREECH
	learnset 47, NASTY_PLOT
	learnset 50, DESTINY_BOND
	db 0 ; no more level-up moves

ToxapexEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, POISON_STING
	learnset 5, PECK
	learnset 9, BITE
	learnset 13, SPIKES
	learnset 21, TOXIC
	learnset 25, VENOSHOCK
	learnset 33, RECOVER
	learnset 37, POISON_JAB
	learnset 44, KNOCK_OFF
	db 0 ; no more level-up moves

MareanieEvosAttacks:
	evo EVOLVE_LEVEL, 38, TOXAPEX
	db 0 ; no more evolutions
	learnset 1, POISON_STING
	learnset 5, PECK
	learnset 9, BITE
	learnset 13, SPIKES
	learnset 21, TOXIC
	learnset 25, VENOSHOCK
	learnset 33, RECOVER
	learnset 37, POISON_JAB
	learnset 41, KNOCK_OFF
	db 0 ; no more level-up moves

SolosisEvosAttacks:
	evo EVOLVE_LEVEL, 32, DUOSION
	db 0 ; no more evolutions
	learnset 1, CONFUSION
	learnset 3, REFLECT
	learnset 7, ROLLOUT
	learnset 10, DEFENSE_CURL
	learnset 14, HIDDEN_POWER
	learnset 16, LIGHT_SCREEN
	learnset 19, CHARM
	learnset 24, RECOVER
	learnset 25, PSYBEAM
	learnset 33, PAIN_SPLIT
	learnset 37, PSYCHIC_M
	learnset 40, CALM_MIND
	learnset 46, MIRROR_COAT
	learnset 48, EXPLOSION
	db 0 ; no more level-up moves

GigalithEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, POWER_GEM
	learnset 1, TACKLE
	learnset 4, HARDEN
	learnset 14, ROCK_BLAST
	learnset 17, MUD_SLAP
	learnset 23, ROCK_TOMB
	learnset 30, ROCK_SLIDE
	learnset 36, SPIKES
	learnset 42, SANDSTORM
	learnset 48, STONE_EDGE
	db 0 ; no more level-up moves

BoldoreEvosAttacks:
	evo EVOLVE_TRADE, -1, GIGALITH
	db 0 ; no more evolutions
	learnset 1, POWER_GEM
	learnset 1, TACKLE
	learnset 4, HARDEN
	learnset 14, ROCK_BLAST
	learnset 17, MUD_SLAP
	learnset 23, ROCK_TOMB
	learnset 30, ROCK_SLIDE
	learnset 36, SPIKES
	learnset 42, SANDSTORM
	learnset 48, STONE_EDGE
	db 0 ; no more level-up moves

RoggenrolaEvosAttacks:
	evo EVOLVE_LEVEL, 25, BOLDORE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 4, HARDEN
	learnset 14, ROCK_BLAST
	learnset 17, MUD_SLAP
	learnset 23, ROCK_TOMB
	learnset 27, ROCK_SLIDE
	learnset 30, SPIKES
	learnset 33, SANDSTORM
	learnset 36, STONE_EDGE
	learnset 40, EXPLOSION
	db 0 ; no more level-up moves

HappinyEvosAttacks:
	evo EVOLVE_LEVEL, 16, CHANSEY
	db 0 ; no more evolutions
	learnset 1, SPLASH
	learnset 4, DEFENSE_CURL
	learnset 12, DISARM_VOICE
	learnset 16, SAFEGUARD
	learnset 20, CHARM
	db 0 ; no more level-up moves

SkiploomEvosAttacks:
	evo EVOLVE_LEVEL, 27, JUMPLUFF
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 7, TACKLE
	learnset 10, GUST
	learnset 13, POISONPOWDER
	learnset 15, LEECH_SEED
	learnset 17, SLEEP_POWDER
	learnset 22, MEGA_DRAIN
	learnset 31, ACROBATICS
	learnset 35, GIGA_DRAIN
	learnset 40, ENERGY_BALL
	db 0 ; no more level-up moves

HoppipEvosAttacks:
	evo EVOLVE_LEVEL, 18, SKIPLOOM
	db 0 ; no more evolutions
	learnset 1, ABSORB
	learnset 7, TACKLE
	learnset 10, GUST
	learnset 13, POISONPOWDER
	learnset 15, LEECH_SEED
	learnset 17, SLEEP_POWDER
	learnset 20, MEGA_DRAIN
	learnset 28, ACROBATICS
	learnset 32, GIGA_DRAIN
	learnset 36, ENERGY_BALL
	db 0 ; no more level-up moves

AzurillEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, MARILL
	db 0 ; no more evolutions
	learnset 1, SPLASH
	learnset 1, WATER_GUN
	learnset 10, CHARM
	learnset 13, BUBBLEBEAM
	db 0 ; no more level-up moves

LudicoloEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, BUBBLEBEAM
	learnset 1, MEGA_DRAIN
	learnset 1, FLAIL
	learnset 1, RAIN_DANCE
	learnset 50, ZEN_HEADBUTT
	db 0 ; no more level-up moves

LombreEvosAttacks:
	evo EVOLVE_ITEM, WATER_STONE, LUDICOLO
	db 0 ; no more evolutions
	learnset 1, ASTONISH
	learnset 3, GROWL
	learnset 6, ABSORB
	learnset 15, FAKE_OUT
	learnset 18, MEGA_DRAIN
	learnset 22, FLAIL
	learnset 26, BUBBLEBEAM
	learnset 38, KNOCK_OFF
	learnset 42, GIGA_DRAIN
	learnset 46, RAIN_DANCE
	learnset 50, ZEN_HEADBUTT
	db 0 ; no more level-up moves

LotadEvosAttacks:
	evo EVOLVE_LEVEL, 14, LOMBRE
	db 0 ; no more evolutions
	learnset 1, ASTONISH
	learnset 3, GROWL
	learnset 6, ABSORB
	learnset 15, MIST
	learnset 18, MEGA_DRAIN
	learnset 21, FLAIL
	learnset 24, BUBBLEBEAM
	learnset 32, GIGA_DRAIN
	learnset 36, RAIN_DANCE
	learnset 40, ZEN_HEADBUTT
	learnset 44, ENERGY_BALL
	db 0 ; no more level-up moves

HelioliskEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, LIGHT_SCREEN
	learnset 1, QUICK_ATTACK
	learnset 1, THUNDER
	db 0 ; no more level-up moves

HelioptileEvosAttacks:
	evo EVOLVE_ITEM, SUN_STONE, HELIOLISK
	db 0 ; no more evolutions
	learnset 6, THUNDERSHOCK
	learnset 13, MUD_SLAP
	learnset 17, QUICK_ATTACK
	learnset 31, THUNDER_WAVE
	learnset 40, BULLDOZE
	learnset 40, LIGHT_SCREEN
	learnset 45, THUNDERBOLT
	db 0 ; no more level-up moves

ManectricEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, FIRE_FANG
	learnset 1, TACKLE
	learnset 1, THUNDER_WAVE
	learnset 1, LEER
	learnset 1, HOWL
	learnset 10, QUICK_ATTACK
	learnset 20, BITE
	learnset 24, THUNDER_FANG
	learnset 30, ROAR
	learnset 36, DISCHARGE
	learnset 50, THUNDER
	db 0 ; no more level-up moves

ElectrikeEvosAttacks:
	evo EVOLVE_LEVEL, 26, MANECTRIC
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, THUNDER_WAVE
	learnset 4, LEER
	learnset 7, HOWL
	learnset 10, QUICK_ATTACK
	learnset 20, BITE
	learnset 24, THUNDER_FANG
	learnset 29, ROAR
	learnset 34, DISCHARGE
	learnset 44, THUNDER
	db 0 ; no more level-up moves

LuxrayEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 1, THUNDERSHOCK
	learnset 13, BITE
	learnset 18, SPARK
	learnset 23, ROAR
	learnset 28, THUNDER_FANG
	learnset 35, SCARY_FACE
	learnset 42, THUNDER_WAVE
	learnset 49, CRUNCH
	db 0 ; no more level-up moves

LuxioEvosAttacks:
	evo EVOLVE_LEVEL, 30, LUXRAY
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 1, THUNDERSHOCK
	learnset 13, BITE
	learnset 18, SPARK
	learnset 23, ROAR
	learnset 28, THUNDER_FANG
	learnset 33, SCARY_FACE
	learnset 38, THUNDER_WAVE
	learnset 43, CRUNCH
	learnset 48, DISCHARGE
	db 0 ; no more level-up moves

ShinxEvosAttacks:
	evo EVOLVE_LEVEL, 15, LUXIO
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, LEER
	learnset 5, THUNDERSHOCK
	learnset 13, BITE
	learnset 17, SPARK
	learnset 21, ROAR
	learnset 25, THUNDER_FANG
	learnset 29, SCARY_FACE
	learnset 33, THUNDER_WAVE
	learnset 37, CRUNCH
	learnset 41, DISCHARGE
	learnset 45, SWAGGER
	db 0 ; no more level-up moves

KrookodileEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, BITE
	learnset 13, SAND_TOMB
	learnset 25, DIG
	learnset 28, CRUNCH
	learnset 32, SWAGGER
	learnset 42, SANDSTORM
	learnset 48, FOUL_PLAY
	db 0 ; no more level-up moves

KrokorokEvosAttacks:
	evo EVOLVE_LEVEL, 40, KROOKODILE
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 7, BITE
	learnset 13, SAND_TOMB
	learnset 25, DIG
	learnset 28, CRUNCH
	learnset 32, SWAGGER
	learnset 40, SANDSTORM
	learnset 44, FOUL_PLAY
	learnset 48, EARTHQUAKE
	db 0 ; no more level-up moves

SandileEvosAttacks:
	evo EVOLVE_LEVEL, 29, KROKOROK
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 7, BITE
	learnset 13, SAND_TOMB
	learnset 25, DIG
	learnset 28, CRUNCH
	learnset 31, SWAGGER
	learnset 37, SANDSTORM
	learnset 40, FOUL_PLAY
	learnset 43, EARTHQUAKE
	learnset 46, THRASH
	db 0 ; no more level-up moves

MasquerainEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, QUICK_ATTACK
	learnset 1, FORESIGHT
	learnset 17, GUST
	learnset 22, SCARY_FACE
	learnset 26, STUN_SPORE
	learnset 32, SIGNAL_BEAM
	learnset 38, AIR_SLASH
	learnset 42, BUG_BUZZ
	learnset 48, WHIRLWIND
	db 0 ; no more level-up moves

SurskitEvosAttacks:
	evo EVOLVE_LEVEL, 22, MASQUERAIN
	db 0 ; no more evolutions
	learnset 6, QUICK_ATTACK
	learnset 14, FORESIGHT
	learnset 17, BUBBLEBEAM
	learnset 22, AGILITY
	learnset 25, MIST
	learnset 25, HAZE
	learnset 30, AQUA_JET
	learnset 35, BATON_PASS
	db 0 ; no more level-up moves

ToxicroakEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, POISON_STING
	learnset 1, MUD_SLAP
	learnset 1, ASTONISH
	learnset 1, TAUNT
	learnset 15, PURSUIT
	learnset 17, FEINT_ATTACK
	learnset 22, REVENGE
	learnset 24, SWAGGER
	learnset 29, MUD_BOMB
	learnset 31, POISON_JAB
	learnset 36, TOXIC
	learnset 40, SUCKER_PUNCH
	learnset 46, NASTY_PLOT
	learnset 50, SLUDGE_BOMB
	db 0 ; no more level-up moves

CroagunkEvosAttacks:
	evo EVOLVE_LEVEL, 37, TOXICROAK
	db 0 ; no more evolutions
	learnset 1, POISON_STING
	learnset 3, MUD_SLAP
	learnset 8, ASTONISH
	learnset 10, TAUNT
	learnset 15, PURSUIT
	learnset 17, FEINT_ATTACK
	learnset 22, REVENGE
	learnset 24, SWAGGER
	learnset 29, MUD_BOMB
	learnset 31, POISON_JAB
	learnset 36, TOXIC
	learnset 38, SUCKER_PUNCH
	learnset 43, NASTY_PLOT
	learnset 45, SLUDGE_BOMB
	db 0 ; no more level-up moves

WailordEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, SPLASH
	learnset 1, GROWL
	learnset 1, WATER_GUN
	learnset 1, ASTONISH
	learnset 13, MIST
	learnset 16, WATER_PULSE
	learnset 19, ROLLOUT
	learnset 22, WHIRLPOOL
	learnset 33, BODY_SLAM
	learnset 37, REST
	learnset 43, AMNESIA
	learnset 48, HYDRO_PUMP
	db 0 ; no more level-up moves

WailmerEvosAttacks:
	evo EVOLVE_LEVEL, 40, WAILORD
	db 0 ; no more evolutions
	learnset 1, SPLASH
	learnset 4, GROWL
	learnset 7, WATER_GUN
	learnset 10, ASTONISH
	learnset 13, MIST
	learnset 16, WATER_PULSE
	learnset 19, ROLLOUT
	learnset 22, WHIRLPOOL
	learnset 33, BODY_SLAM
	learnset 37, REST
	learnset 41, AMNESIA
	learnset 45, HYDRO_PUMP
	db 0 ; no more level-up moves

FlygonEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, DRAGON_DANCE
	learnset 1, FEINT_ATTACK
	learnset 5, MUD_SLAP
	learnset 8, BULLDOZE
	learnset 12, SAND_TOMB
	learnset 15, ROCK_SLIDE
	learnset 19, SUPERSONIC
	learnset 22, SCREECH
	learnset 26, EARTH_POWER
	learnset 29, BUG_BUZZ
	learnset 33, EARTHQUAKE
	learnset 35, DRAGONBREATH
	learnset 44, SANDSTORM
	learnset 45, DRAGON_CLAW
	db 0 ; no more level-up moves

VibravaEvosAttacks:
	evo EVOLVE_LEVEL, 45, FLYGON
	db 0 ; no more evolutions
	learnset 1, FEINT_ATTACK
	learnset 5, MUD_SLAP
	learnset 8, BULLDOZE
	learnset 12, SAND_TOMB
	learnset 15, ROCK_SLIDE
	learnset 19, SUPERSONIC
	learnset 22, SCREECH
	learnset 26, EARTH_POWER
	learnset 29, BUG_BUZZ
	learnset 33, EARTHQUAKE
	learnset 35, DRAGONBREATH
	learnset 44, SANDSTORM
	learnset 49, HYPER_BEAM
	db 0 ; no more level-up moves

TrapinchEvosAttacks:
	evo EVOLVE_LEVEL, 35, VIBRAVA
	db 0 ; no more evolutions
	learnset 1, BITE
	learnset 1, FEINT_ATTACK
	learnset 5, MUD_SLAP
	learnset 8, BULLDOZE
	learnset 12, SAND_TOMB
	learnset 15, ROCK_SLIDE
	learnset 19, DIG
	learnset 22, CRUNCH
	learnset 26, EARTH_POWER
	learnset 29, FLAIL
	learnset 33, EARTHQUAKE
	learnset 36, SUPERPOWER
	learnset 40, SANDSTORM
	learnset 43, HYPER_BEAM
	db 0 ; no more level-up moves

HariyamaEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, FOCUS_ENERGY
	learnset 11, FAKE_OUT
	learnset 15, REVENGE
	learnset 18, WHIRLWIND
	learnset 22, KNOCK_OFF
	learnset 31, BELLY_DRUM
	learnset 35, SEISMIC_TOSS
	learnset 49, CLOSE_COMBAT
	db 0 ; no more level-up moves

MakuhitaEvosAttacks:
	evo EVOLVE_LEVEL, 24, HARIYAMA
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, FOCUS_ENERGY
	learnset 11, FAKE_OUT
	learnset 15, REVENGE
	learnset 18, WHIRLWIND
	learnset 22, KNOCK_OFF
	learnset 29, BELLY_DRUM
	learnset 32, SEISMIC_TOSS
	learnset 42, CLOSE_COMBAT
	learnset 45, REVERSAL
	db 0 ; no more level-up moves

DelcattyEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, FAKE_OUT
	learnset 1, SING
	learnset 1, ATTRACT
	db 0 ; no more level-up moves

SkittyEvosAttacks:
	evo EVOLVE_ITEM, MOON_STONE, DELCATTY
	db 0 ; no more evolutions
	learnset 1, FAKE_OUT
	learnset 1, GROWL
	learnset 1, TACKLE
	learnset 4, FORESIGHT
	learnset 8, SING
	learnset 11, ATTRACT
	learnset 18, FEINT_ATTACK
	learnset 22, CHARM
	learnset 32, COVET
	learnset 36, HEAL_BELL
	learnset 39, DOUBLE_EDGE
	learnset 43, TICKLE
	learnset 46, PLAY_ROUGH
	db 0 ; no more level-up moves

BonslyEvosAttacks:
	evo EVOLVE_HAPPINESS, TR_ANYTIME, SUDOWOODO
	db 0 ; no more evolutions
	learnset 1, FLAIL
	learnset 6, LOW_KICK
	learnset 10, ROCK_THROW
	learnset 19, FEINT_ATTACK
	learnset 24, ROCK_TOMB
	learnset 28, COUNTER
	learnset 33, ROCK_SLIDE
	learnset 37, SUCKER_PUNCH
	learnset 42, DOUBLE_EDGE
	db 0 ; no more level-up moves

EelektrikEvosAttacks:
	evo EVOLVE_ITEM, THUNDERSTONE, EELEKTROSS
	db 0 ; no more evolutions
	learnset 1, HEADBUTT
	learnset 1, THUNDER_WAVE
	learnset 1, SPARK
	learnset 19, ACID
	learnset 29, DISCHARGE
	learnset 44, CRUNCH
	learnset 49, THUNDERBOLT
	db 0 ; no more level-up moves

TynamoEvosAttacks:
	evo EVOLVE_LEVEL, 39, EELEKTRIK
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, THUNDER_WAVE
	learnset 1, SPARK
	db 0 ; no more level-up moves

ClawitzerEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, DARK_PULSE
	learnset 1, DRAGON_PULSE
	learnset 1, SPLASH
	learnset 1, WATER_GUN
	learnset 12, FLAIL
	learnset 16, AQUA_JET
	learnset 20, ROCK_THROW
	learnset 23, BUBBLEBEAM
	learnset 31, WATER_PULSE
	learnset 34, SWORDS_DANCE
	learnset 41, AURA_SPHERE
	db 0 ; no more level-up moves

ClauncherEvosAttacks:
	evo EVOLVE_LEVEL, 37, CLAWITZER
	db 0 ; no more evolutions
	learnset 1, SPLASH
	learnset 1, WATER_GUN
	learnset 12, FLAIL
	learnset 16, AQUA_JET
	learnset 20, ROCK_THROW
	learnset 23, BUBBLEBEAM
	learnset 31, WATER_PULSE
	learnset 34, SWORDS_DANCE
	learnset 38, AURA_SPHERE
	learnset 45, MUDDY_WATER
	db 0 ; no more level-up moves

CrabrawlerEvosAttacks:
	evo EVOLVE_ITEM, ICE_STONE, CRABOMINABLE
	db 0 ; no more evolutions
	learnset 9, LEER
	learnset 13, PURSUIT
	learnset 17, BUBBLEBEAM
	learnset 22, WORK_UP
	learnset 22, DIZZY_PUNCH
	learnset 22, FEINT_ATTACK
	learnset 25, REVERSAL
	learnset 37, DYNAMICPUNCH
	learnset 42, CLOSE_COMBAT
	db 0 ; no more level-up moves

GrotleEvosAttacks:
	evo EVOLVE_LEVEL, 32, TORTERRA
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 9, ABSORB
	learnset 13, RAZOR_LEAF
	learnset 17, CURSE
	learnset 21, BITE
	learnset 27, MEGA_DRAIN
	learnset 32, LEECH_SEED
	learnset 42, CRUNCH
	learnset 47, GIGA_DRAIN
	db 0 ; no more level-up moves

TurtwigEvosAttacks:
	evo EVOLVE_LEVEL, 18, GROTLE
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 9, ABSORB
	learnset 13, RAZOR_LEAF
	learnset 17, CURSE
	learnset 21, BITE
	learnset 25, MEGA_DRAIN
	learnset 29, LEECH_SEED
	learnset 37, CRUNCH
	learnset 41, GIGA_DRAIN
	learnset 45, LEAF_STORM
	db 0 ; no more level-up moves

EmpoleonEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, PECK
	learnset 15, BUBBLEBEAM
	learnset 16, METAL_CLAW
	learnset 20, SWAGGER
	learnset 36, WHIRLPOOL
	learnset 36, AQUA_JET
	learnset 43, MIST
	learnset 49, DRILL_PECK
	db 0 ; no more level-up moves

PrinplupEvosAttacks:
	evo EVOLVE_LEVEL, 36, EMPOLEON
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 12, PECK
	learnset 15, BUBBLEBEAM
	learnset 16, METAL_CLAW
	learnset 36, WHIRLPOOL
	learnset 40, MIST
	learnset 46, DRILL_PECK
	learnset 50, HYDRO_PUMP
	db 0 ; no more level-up moves

PiplupEvosAttacks:
	evo EVOLVE_LEVEL, 16, PRINPLUP
	db 0 ; no more evolutions
	learnset 4, GROWL
	learnset 12, PECK
	learnset 15, BUBBLEBEAM
	learnset 30, WHIRLPOOL
	learnset 34, MIST
	learnset 37, DRILL_PECK
	learnset 41, HYDRO_PUMP
	db 0 ; no more level-up moves

InfernapeEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, EMBER
	learnset 1, TAUNT
	learnset 14, MACH_PUNCH
	learnset 26, FAKE_OUT
	learnset 29, NASTY_PLOT
	learnset 36, CLOSE_COMBAT
	learnset 42, FIRE_SPIN
	db 0 ; no more level-up moves

MonfernoEvosAttacks:
	evo EVOLVE_LEVEL, 36, INFERNAPE
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 1, EMBER
	learnset 9, TAUNT
	learnset 14, MACH_PUNCH
	learnset 26, FAKE_OUT
	learnset 29, NASTY_PLOT
	learnset 36, CLOSE_COMBAT
	learnset 39, FIRE_SPIN
	learnset 46, FOCUS_ENERGY
	learnset 49, REST
	db 0 ; no more level-up moves

ChimcharEvosAttacks:
	evo EVOLVE_LEVEL, 14, MONFERNO
	db 0 ; no more evolutions
	learnset 1, LEER
	learnset 7, EMBER
	learnset 9, TAUNT
	learnset 23, ENCORE
	learnset 25, NASTY_PLOT
	learnset 31, COVET
	learnset 33, FIRE_SPIN
	learnset 39, FOCUS_ENERGY
	learnset 41, REST
	learnset 47, FLAMETHROWER
	db 0 ; no more level-up moves

LoudredEvosAttacks:
	evo EVOLVE_LEVEL, 40, EXPLOUD
	db 0 ; no more evolutions
	learnset 1, ASTONISH
	learnset 12, HOWL
	learnset 16, SCREECH
	learnset 20, SUPERSONIC
	learnset 20, BITE
	learnset 25, STOMP
	learnset 30, ROAR
	learnset 35, REST
	learnset 40, SLEEP_TALK
	db 0 ; no more level-up moves

WhismurEvosAttacks:
	evo EVOLVE_LEVEL, 20, LOUDRED
	db 0 ; no more evolutions
	learnset 8, ASTONISH
	learnset 12, HOWL
	learnset 16, SCREECH
	learnset 20, SUPERSONIC
	learnset 24, STOMP
	learnset 28, ROAR
	learnset 32, REST
	learnset 36, SLEEP_TALK
	db 0 ; no more level-up moves

SliggooEvosAttacks:
	evo EVOLVE_LEVEL, 50, GOODRA
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, ABSORB
	learnset 9, DRAGONBREATH
	learnset 18, PROTECT
	learnset 23, WATER_PULSE
	learnset 27, RAIN_DANCE
	learnset 32, DRAGON_PULSE
	learnset 36, FLAIL
	learnset 40, ACID
	learnset 43, CURSE
	learnset 49, BODY_SLAM
	db 0 ; no more level-up moves

GoomyEvosAttacks:
	evo EVOLVE_LEVEL, 40, SLIGGOO
	db 0 ; no more evolutions
	learnset 1, TACKLE
	learnset 1, ABSORB
	learnset 9, DRAGONBREATH
	learnset 18, PROTECT
	learnset 23, WATER_PULSE
	learnset 27, RAIN_DANCE
	learnset 32, DRAGON_PULSE
	learnset 36, FLAIL
	learnset 41, CURSE
	learnset 45, BODY_SLAM
	learnset 50, MUDDY_WATER
	db 0 ; no more level-up moves

AurorusEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, POWDER_SNOW
	learnset 1, THUNDER_WAVE
	learnset 10, ROCK_THROW
	learnset 13, ICY_WIND
	learnset 18, MIST
	learnset 20, AURORA_BEAM
	learnset 26, ANCIENTPOWER
	learnset 30, ENCORE
	learnset 34, FREEZE_DRY
	learnset 38, LIGHT_SCREEN
	learnset 43, ICE_BEAM
	learnset 46, HYPER_BEAM
	learnset 50, BLIZZARD
	db 0 ; no more level-up moves

AmauraEvosAttacks:
	evo EVOLVE_LEVEL, 39, AURORUS
	db 0 ; no more evolutions
	learnset 1, GROWL
	learnset 1, POWDER_SNOW
	learnset 5, THUNDER_WAVE
	learnset 10, ROCK_THROW
	learnset 13, ICY_WIND
	learnset 18, MIST
	learnset 20, AURORA_BEAM
	learnset 26, ANCIENTPOWER
	learnset 30, ENCORE
	learnset 34, FREEZE_DRY
	learnset 38, LIGHT_SCREEN
	learnset 41, ICE_BEAM
	learnset 44, HYPER_BEAM
	learnset 47, BLIZZARD
	db 0 ; no more level-up moves

MagikarpEvosAttacks:
	evo EVOLVE_LEVEL, 20, GYARADOS
GyaradosEvosAttacks:
PinsirEvosAttacks:
	db 0 ; no more evolutions
	learnset 1, FOCUS_ENERGY
	learnset 1, TACKLE
	learnset 4, WRAP
	learnset 8, BUG_BITE
	learnset 12, SEISMIC_TOSS
	learnset 15, HARDEN
	learnset 21, ROCK_THROW
	learnset 28, X_SCISSOR
	learnset 33, FEINT_ATTACK
	learnset 38, FOCUS_BLAST
	learnset 44, MEGAHORN
	learnset 50, SWORDS_DANCE
	db 0 ; no more level-up moves
