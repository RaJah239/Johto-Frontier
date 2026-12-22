SECTION "Evolutions and Attacks", ROMX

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
; in: a = species ID; out: hl = its EvosAttacks data in this bank, found by
; the species' 16-bit index; preserves bc, de
; From other banks, call with newfarcall.
	push de
	push bc
	ld de, EvosAttacksPointers
	ld bc, 2
	call GetSpeciesTableEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc
	pop de
	ret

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

MagikarpEvosAttacks:
	evo EVOLVE_LEVEL, 20, GYARADOS
GyaradosEvosAttacks:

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
ElectabuzzEvosAttacks:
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
