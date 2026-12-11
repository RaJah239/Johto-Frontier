; Evolution methods/parameters remain bytes; only the target is a word.
MACRO evolution
	rept _NARG - 1
		db \1
		shift
	endr
	dw \1
ENDM

; Level-up learnset entry: the level (1..100) and the stable move word.
; Level 0 ends the list, so a word never doubles as a terminator.
MACRO learn
	assert \1 >= 1 && \1 <= 100, "learn level"
	assert \2 >= 1 && \2 <= MOVE_WORD_MAX, "learn move word"
	db \1
	dw \2
ENDM

SECTION "Evolutions and Attacks", ROMX

EvosAttacks_EarlierSame::
; HL = learnset start (in this bank), BC = target move word, E = earlier count (>= 1).
; Carry if an earlier entry with level <= [wCurPartyLevel] has move word BC.
	ld a, [wCurPartyLevel]
	ld d, a
.loop
	ld a, [hli] ; entry level
	and a
	ret z ; terminator (carry clear)
	cp d
	jr z, .check_word
	jr nc, .skip_word ; level > wCurPartyLevel: not offered
.check_word
	ld a, [hli] ; move lo
	cp c
	jr nz, .skip_hi
	ld a, [hli] ; move hi
	cp b
	jr nz, .next
	scf
	ret
.skip_word
	inc hl
.skip_hi
	inc hl
.next
	dec e
	jr nz, .loop
	and a
	ret

; Evos+attacks data structure:
; - Evolution methods:
;    * evolution EVOLVE_LEVEL, level, species
;    * evolution EVOLVE_ITEM, used item, species
;    * evolution EVOLVE_TRADE, held item (or -1 for none), species
;    * evolution EVOLVE_HAPPINESS, TR_* constant (ANYTIME, MORNDAY, EVENITE), species
;    * evolution EVOLVE_STAT, level, ATK_*_DEF constant (LT, GT, EQ), species
; - db 0 ; no more evolutions
; - Learnset (in increasing level order):
;    * learn level, move (a level byte and a move word)
; - db 0 ; no more level-up moves

INCLUDE "data/pokemon/evolution_moves.asm"
INCLUDE "data/pokemon/evos_attacks_pointers.asm"

EvosAttacks::

QuilavaEvosAttacks:
	evolution EVOLVE_LEVEL, 36, TYPHLOSION
TyphlosionEvosAttacks:
	db 0 ; no more evolutions
	learn 1, TACKLE
	learn 1, LEER
	learn 6, EMBER
	learn 6, MUD_SLAP
	learn 9, SMOKESCREEN
	learn 12, FURY_STRIKES
	learn 16, SPARK
	learn 20, QUICK_ATTACK
	learn 24, FLAME_CHARGE
	learn 27, ROLLOUT
	learn 31, FLAMETHROWER
	learn 31, EARTH_POWER
	learn 36, DOUBLE_EDGE
	db 0 ; no more level-up moves

; (each of these ends its own evolution list, so it doesn't pick up the
; next family's evolutions; the learnset is the shared default below)
PorygonEvosAttacks:
	evolution EVOLVE_TRADE, UP_GRADE, PORYGON2
	db 0 ; no more evolutions
	learn 1, SPLASH
	db 0 ; no more level-up moves

Porygon2EvosAttacks:
	evolution EVOLVE_HAPPINESS, TR_ANYTIME, PORYGONZ
	db 0 ; no more evolutions
	learn 1, SPLASH
	db 0 ; no more level-up moves

ChanseyEvosAttacks:
	evolution EVOLVE_HAPPINESS, TR_ANYTIME, BLISSEY
	db 0 ; no more evolutions
	learn 1, SPLASH
	db 0 ; no more level-up moves

VulpixEvosAttacks:
	evolution EVOLVE_ITEM, ICE_STONE, NINETALES_A
	db 0 ; no more evolutions
	learn 1, PAIN_SPLIT
	db 0 ; no more level-up moves

MagikarpEvosAttacks:
	evolution EVOLVE_LEVEL, 20, GYARADOS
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
KrookodileEvosAttacks:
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
TyrantrumEvosAttacks:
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
HydrappleEvosAttacks:
DipplinEvosAttacks:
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
	db 0 ; no more evolutions
	learn 1, SPLASH
	db 0 ; no more level-up moves

; to redo
DonphanEvosAttacks:
	db 0 ; no more evolutions
	learn 1, BRICK_BREAK
	learn 1, BODY_PRESS
	learn 1, BULK_UP
	learn 1, COUNTER
	learn 1, CLOSE_COMBAT
	db 0 ; no more level-up moves

NownEvosAttacks:
	db 0 ; no more evolutions
	learn 1, HIDDEN_POWER
	learn 1, HIDDEN_FORCE
	learn 1, RUNIC_POWER
	db 0 ; no more level-up moves

UmbreonEvosAttacks:
	db 0 ; no more evolutions
	learn 1, PAIN_SPLIT
	db 0 ; no more level-up moves

IF DEF(DYNAMIC_SPECIES)
; Failure record of DynGetEvosAttacks: no evolutions, no level-up moves.
DynEmptyEvosAttacks::
	db 0, 0
ENDC

IF DEF(SPECIES_FIXTURES)
; Disposable fixtures: static 8 evolves into word 331, which evolves into 512.
FixtureEvosPointers::
	dw Fixture331EvosAttacks
	dw Fixture512EvosAttacks
FixtureTogekissEvosAttacks:
	evolution EVOLVE_LEVEL, 50, 331
	db 0 ; no more evolutions
	learn 1, TACKLE
	db 0 ; no more level-up moves
Fixture331EvosAttacks:
	evolution EVOLVE_LEVEL, 10, 512
	db 0 ; no more evolutions
	learn 1, TACKLE
	; Extended words (fixtures only): $00ff, $0100, $0101, $0200 and $0fff.
	learn 2, 255
	learn 3, 256
	learn 4, 257
	learn 5, 512
	learn 6, 4095
	learn 7, GROWL
	learn 5, LEER
	db 0 ; no more level-up moves
Fixture512EvosAttacks:
	db 0 ; no more evolutions
	learn 1, TACKLE
	learn 9, LEER
	db 0 ; no more level-up moves
ENDC
