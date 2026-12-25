; PokemonPicPointers and UnownPicPointers are assumed to start at the same
; address, but in different banks. This is enforced in layout.link.


SECTION "Pic Pointers", ROMX

INCLUDE "data/pokemon/pic_pointers.asm"


SECTION "Unown Pic Pointers", ROMX

INCLUDE "data/pokemon/unown_pic_pointers.asm"


SECTION "Trainer Pic Pointers", ROMX

INCLUDE "data/trainers/pic_pointers.asm"


SECTION "Pics 1", ROMX
SuicuneFrontpic:     INCBIN "gfx/pokemon/suicune/front.animated.2bpp.lz"
EnteiFrontpic:       INCBIN "gfx/pokemon/entei/front.animated.2bpp.lz"
DuraludonFrontpic:   INCBIN "gfx/pokemon/duraludon/front.animated.2bpp.lz"
TaurosFrontpic:      INCBIN "gfx/pokemon/tauros/front.animated.2bpp.lz"
ArticunoFrontpic:    INCBIN "gfx/pokemon/articuno/front.animated.2bpp.lz"
LugiaFrontpic:       INCBIN "gfx/pokemon/lugia/front.animated.2bpp.lz"
RaikouFrontpic:      INCBIN "gfx/pokemon/raikou/front.animated.2bpp.lz"
CrabominableFrontpic:INCBIN "gfx/pokemon/crabominable/front.animated.2bpp.lz"
FeraligatrFrontpic:  INCBIN "gfx/pokemon/feraligatr/front.animated.2bpp.lz"
HydreigonFrontpic:   INCBIN "gfx/pokemon/hydreigon/front.animated.2bpp.lz"
ScolipedeFrontpic:   INCBIN "gfx/pokemon/scolipede/front.animated.2bpp.lz"
HoOhFrontpic:        INCBIN "gfx/pokemon/ho_oh/front.animated.2bpp.lz"


SECTION "Pics 2", ROMX

BlastoiseFrontpic:   INCBIN "gfx/pokemon/blastoise/front.animated.2bpp.lz"
RapidashFrontpic:    INCBIN "gfx/pokemon/rapidash/front.animated.2bpp.lz"
MeganiumFrontpic:    INCBIN "gfx/pokemon/meganium/front.animated.2bpp.lz"
FoongusFrontpic:     INCBIN "gfx/pokemon/foongus/front.animated.2bpp.lz"
ScizorFrontpic:      INCBIN "gfx/pokemon/scizor/front.animated.2bpp.lz"
TorterraFrontpic:    INCBIN "gfx/pokemon/torterra/front.animated.2bpp.lz"
ExploudFrontpic:     INCBIN "gfx/pokemon/exploud/front.animated.2bpp.lz"
TyranitarFrontpic:   INCBIN "gfx/pokemon/tyranitar/front.animated.2bpp.lz"
MoltresFrontpic:     INCBIN "gfx/pokemon/moltres/front.animated.2bpp.lz"
ZapdosFrontpic:      INCBIN "gfx/pokemon/zapdos/front.animated.2bpp.lz"
DrapionFrontpic:     INCBIN "gfx/pokemon/drapion/front.animated.2bpp.lz"
MewtwoFrontpic:      INCBIN "gfx/pokemon/mewtwo/front.animated.2bpp.lz"
MelmetalFrontpic:    INCBIN "gfx/pokemon/melmetal/front.animated.2bpp.lz"
BreloomFrontpic:     INCBIN "gfx/pokemon/breloom/front.animated.2bpp.lz"


SECTION "Pics 3", ROMX

SteelixFrontpic:     INCBIN "gfx/pokemon/steelix/front.animated.2bpp.lz"
SlowkingFrontpic:    INCBIN "gfx/pokemon/slowking/front.animated.2bpp.lz"
GyaradosFrontpic:    INCBIN "gfx/pokemon/gyarados/front.animated.2bpp.lz"
GliscorFrontpic:     INCBIN "gfx/pokemon/gliscor/front.animated.2bpp.lz"
UrsalunaFrontpic:    INCBIN "gfx/pokemon/ursaluna/front.animated.2bpp.lz"
AltariaFrontpic:     INCBIN "gfx/pokemon/altaria/front.animated.2bpp.lz"
MagnezoneFrontpic:   INCBIN "gfx/pokemon/magnezone/front.animated.2bpp.lz"
PidgeotFrontpic:     INCBIN "gfx/pokemon/pidgeot/front.animated.2bpp.lz"
SlowbroFrontpic:     INCBIN "gfx/pokemon/slowbro/front.animated.2bpp.lz"
BlazikenFrontpic:    INCBIN "gfx/pokemon/blaziken/front.animated.2bpp.lz"
WeezingFrontpic:     INCBIN "gfx/pokemon/weezing/front.animated.2bpp.lz"
LucarioFrontpic:     INCBIN "gfx/pokemon/lucario/front.animated.2bpp.lz"
SkarmoryFrontpic:    INCBIN "gfx/pokemon/skarmory/front.animated.2bpp.lz"
DragalgeFrontpic:    INCBIN "gfx/pokemon/dragalge/front.animated.2bpp.lz"


SECTION "Pics 4", ROMX

DodrioFrontpic:      INCBIN "gfx/pokemon/dodrio/front.animated.2bpp.lz"
TogekissFrontpic:    INCBIN "gfx/pokemon/togekiss/front.animated.2bpp.lz"
GardevoirFrontpic:   INCBIN "gfx/pokemon/gardevoir/front.animated.2bpp.lz"
OnixFrontpic:        INCBIN "gfx/pokemon/onix/front.animated.2bpp.lz"
BlisseyFrontpic:     INCBIN "gfx/pokemon/blissey/front.animated.2bpp.lz"
WhirlipedeFrontpic:  INCBIN "gfx/pokemon/whirlipede/front.animated.2bpp.lz"
SalamenceFrontpic:   INCBIN "gfx/pokemon/salamence/front.animated.2bpp.lz"
GarchompFrontpic:    INCBIN "gfx/pokemon/garchomp/front.animated.2bpp.lz"
ScytherFrontpic:     INCBIN "gfx/pokemon/scyther/front.animated.2bpp.lz"
AerodactylFrontpic:  INCBIN "gfx/pokemon/aerodactyl/front.animated.2bpp.lz"
JumpluffFrontpic:    INCBIN "gfx/pokemon/jumpluff/front.animated.2bpp.lz"
MukFrontpic:         INCBIN "gfx/pokemon/muk/front.animated.2bpp.lz"
CroconawFrontpic:    INCBIN "gfx/pokemon/croconaw/front.animated.2bpp.lz"
HypnoFrontpic:       INCBIN "gfx/pokemon/hypno/front.animated.2bpp.lz"


SECTION "Pics 5", ROMX

GolbatFrontpic:      INCBIN "gfx/pokemon/golbat/front.animated.2bpp.lz"
BronzongFrontpic:    INCBIN "gfx/pokemon/bronzong/front.animated.2bpp.lz"
KadabraFrontpic:     INCBIN "gfx/pokemon/kadabra/front.animated.2bpp.lz"
MiloticFrontpic:     INCBIN "gfx/pokemon/milotic/front.animated.2bpp.lz"
PersianFrontpic:     INCBIN "gfx/pokemon/persian/front.animated.2bpp.lz"
MarshtompFrontpic:   INCBIN "gfx/pokemon/marshtomp/front.animated.2bpp.lz"
LopunnyFrontpic:     INCBIN "gfx/pokemon/lopunny/front.animated.2bpp.lz"
GalvantulaFrontpic:  INCBIN "gfx/pokemon/galvantula/front.animated.2bpp.lz"
CradilyFrontpic:     INCBIN "gfx/pokemon/cradily/front.animated.2bpp.lz"
ElectabuzzFrontpic:  INCBIN "gfx/pokemon/electabuzz/front.animated.2bpp.lz"
EelektrossFrontpic:  INCBIN "gfx/pokemon/eelektross/front.animated.2bpp.lz"
KingdraFrontpic:     INCBIN "gfx/pokemon/kingdra/front.animated.2bpp.lz"
CharmeleonFrontpic:  INCBIN "gfx/pokemon/charmeleon/front.animated.2bpp.lz"
MachampFrontpic:     INCBIN "gfx/pokemon/machamp/front.animated.2bpp.lz"
AlakazamFrontpic:    INCBIN "gfx/pokemon/alakazam/front.animated.2bpp.lz"


SECTION "Pics 6", ROMX

AriadosFrontpic:     INCBIN "gfx/pokemon/ariados/front.animated.2bpp.lz"
NoctowlFrontpic:     INCBIN "gfx/pokemon/noctowl/front.animated.2bpp.lz"
WartortleFrontpic:   INCBIN "gfx/pokemon/wartortle/front.animated.2bpp.lz"
LaprasFrontpic:      INCBIN "gfx/pokemon/lapras/front.animated.2bpp.lz"
FroslassFrontpic:    INCBIN "gfx/pokemon/froslass/front.animated.2bpp.lz"
GabiteFrontpic:      INCBIN "gfx/pokemon/gabite/front.animated.2bpp.lz"
UrsaringFrontpic:    INCBIN "gfx/pokemon/ursaring/front.animated.2bpp.lz"
HoundoomFrontpic:    INCBIN "gfx/pokemon/houndoom/front.animated.2bpp.lz"
DarkraiFrontpic:     INCBIN "gfx/pokemon/darkrai/front.animated.2bpp.lz"
AmpharosFrontpic:    INCBIN "gfx/pokemon/ampharos/front.animated.2bpp.lz"
MamoswineFrontpic:   INCBIN "gfx/pokemon/mamoswine/front.animated.2bpp.lz"
DragapultFrontpic:   INCBIN "gfx/pokemon/dragapult/front.animated.2bpp.lz"
SwampertFrontpic:    INCBIN "gfx/pokemon/swampert/front.animated.2bpp.lz"
BayleefFrontpic:     INCBIN "gfx/pokemon/bayleef/front.animated.2bpp.lz"
DugtrioAFrontpic:    INCBIN "gfx/pokemon/dugtrio_a/front.animated.2bpp.lz"


SECTION "Pics 7", ROMX

KleavorFrontpic:     INCBIN "gfx/pokemon/kleavor/front.animated.2bpp.lz"
ChandelureFrontpic:  INCBIN "gfx/pokemon/chandelure/front.animated.2bpp.lz"
DrowzeeFrontpic:     INCBIN "gfx/pokemon/drowzee/front.animated.2bpp.lz"
SneaselFrontpic:     INCBIN "gfx/pokemon/sneasel/front.animated.2bpp.lz"
CascoonFrontpic:     INCBIN "gfx/pokemon/cascoon/front.animated.2bpp.lz"
SnorlaxFrontpic:     INCBIN "gfx/pokemon/snorlax/front.animated.2bpp.lz"
ClaydolFrontpic:     INCBIN "gfx/pokemon/claydol/front.animated.2bpp.lz"
YanmaFrontpic:       INCBIN "gfx/pokemon/yanma/front.animated.2bpp.lz"
SmeargleFrontpic:    INCBIN "gfx/pokemon/smeargle/front.animated.2bpp.lz"
ClefableFrontpic:    INCBIN "gfx/pokemon/clefable/front.animated.2bpp.lz"
RhydonFrontpic:      INCBIN "gfx/pokemon/rhydon/front.animated.2bpp.lz"
GlalieFrontpic:      INCBIN "gfx/pokemon/glalie/front.animated.2bpp.lz"
StarmieFrontpic:     INCBIN "gfx/pokemon/starmie/front.animated.2bpp.lz"
BeautiflyFrontpic:   INCBIN "gfx/pokemon/beautifly/front.animated.2bpp.lz"
GengarFrontpic:      INCBIN "gfx/pokemon/gengar/front.animated.2bpp.lz"
OmastarFrontpic:     INCBIN "gfx/pokemon/omastar/front.animated.2bpp.lz"


SECTION "Pics 8", ROMX

DhelmiseFrontpic:    INCBIN "gfx/pokemon/dhelmise/front.animated.2bpp.lz"
CrobatFrontpic:      INCBIN "gfx/pokemon/crobat/front.animated.2bpp.lz"
ChanseyFrontpic:     INCBIN "gfx/pokemon/chansey/front.animated.2bpp.lz"
BaxcaliburFrontpic:  INCBIN "gfx/pokemon/baxcalibur/front.animated.2bpp.lz"
SnubbullFrontpic:    INCBIN "gfx/pokemon/snubbull/front.animated.2bpp.lz"
GranbullFrontpic:    INCBIN "gfx/pokemon/granbull/front.animated.2bpp.lz"
MiltankFrontpic:     INCBIN "gfx/pokemon/miltank/front.animated.2bpp.lz"
HaunterFrontpic:     INCBIN "gfx/pokemon/haunter/front.animated.2bpp.lz"
AmoongussFrontpic:   INCBIN "gfx/pokemon/amoonguss/front.animated.2bpp.lz"
UmbreonFrontpic:     INCBIN "gfx/pokemon/umbreon/front.animated.2bpp.lz"
PoliwrathFrontpic:   INCBIN "gfx/pokemon/poliwrath/front.animated.2bpp.lz"
VolcaronaFrontpic:   INCBIN "gfx/pokemon/volcarona/front.animated.2bpp.lz"
PorygonZFrontpic:    INCBIN "gfx/pokemon/porygonz/front.animated.2bpp.lz"
DusknoirFrontpic:    INCBIN "gfx/pokemon/dusknoir/front.animated.2bpp.lz"
JynxFrontpic:        INCBIN "gfx/pokemon/jynx/front.animated.2bpp.lz"
SylveonFrontpic:     INCBIN "gfx/pokemon/sylveon/front.animated.2bpp.lz"


SECTION "Pics 9", ROMX

SkorupiFrontpic:     INCBIN "gfx/pokemon/skorupi/front.animated.2bpp.lz"
SudowoodoFrontpic:   INCBIN "gfx/pokemon/sudowoodo/front.animated.2bpp.lz"
PikachuFrontpic:     INCBIN "gfx/pokemon/pikachu/front.animated.2bpp.lz"
SeadraFrontpic:      INCBIN "gfx/pokemon/seadra/front.animated.2bpp.lz"
NownFrontpic:        INCBIN "gfx/pokemon/nown/front.animated.2bpp.lz"
WeepinbellFrontpic:  INCBIN "gfx/pokemon/weepinbell/front.animated.2bpp.lz"
PoliwhirlFrontpic:   INCBIN "gfx/pokemon/poliwhirl/front.animated.2bpp.lz"
CorsolaFrontpic:     INCBIN "gfx/pokemon/corsola/front.animated.2bpp.lz"
FirebreatherPic:     INCBIN "gfx/trainers/firebreather.2bpp.lz"
VenipedeFrontpic:    INCBIN "gfx/pokemon/venipede/front.animated.2bpp.lz"
ChinchouFrontpic:    INCBIN "gfx/pokemon/chinchou/front.animated.2bpp.lz"
BunearyFrontpic:     INCBIN "gfx/pokemon/buneary/front.animated.2bpp.lz"
ChampionPic:         INCBIN "gfx/trainers/champion.2bpp.lz"
ShroomishFrontpic:   INCBIN "gfx/pokemon/shroomish/front.animated.2bpp.lz"
MagikarpFrontpic:    INCBIN "gfx/pokemon/magikarp/front.animated.2bpp.lz"
MawileFrontpic:      INCBIN "gfx/pokemon/mawile/front.animated.2bpp.lz"
IvysaurFrontpic:     INCBIN "gfx/pokemon/ivysaur/front.animated.2bpp.lz"
BlackbeltTPic:       INCBIN "gfx/trainers/blackbelt_t.2bpp.lz"
BikerPic:            INCBIN "gfx/trainers/biker.2bpp.lz"
PorygonFrontpic:     INCBIN "gfx/pokemon/porygon/front.animated.2bpp.lz"
BrunoPic:            INCBIN "gfx/trainers/bruno.2bpp.lz"
GrimerFrontpic:      INCBIN "gfx/pokemon/grimer/front.animated.2bpp.lz"
StaryuFrontpic:      INCBIN "gfx/pokemon/staryu/front.animated.2bpp.lz"
HikerPic:            INCBIN "gfx/trainers/hiker.2bpp.lz"


SECTION "Pics 10", ROMX

MisdreavusFrontpic:  INCBIN "gfx/pokemon/misdreavus/front.animated.2bpp.lz"
HoundourFrontpic:    INCBIN "gfx/pokemon/houndour/front.animated.2bpp.lz"
MankeyFrontpic:      INCBIN "gfx/pokemon/mankey/front.animated.2bpp.lz"
CelebiFrontpic:      INCBIN "gfx/pokemon/celebi/front.animated.2bpp.lz"
MediumPic:           INCBIN "gfx/trainers/medium.2bpp.lz"
FerrothornFrontpic:  INCBIN "gfx/pokemon/ferrothorn/front.animated.2bpp.lz"
BronzorFrontpic:     INCBIN "gfx/pokemon/bronzor/front.animated.2bpp.lz"
FisherPic:           INCBIN "gfx/trainers/fisher.2bpp.lz"
BaltoyFrontpic:      INCBIN "gfx/pokemon/baltoy/front.animated.2bpp.lz"
LarvestaFrontpic:    INCBIN "gfx/pokemon/larvesta/front.animated.2bpp.lz"
CrabominableBackpic: INCBIN "gfx/pokemon/crabominable/back.2bpp.lz"
PokefanmPic:         INCBIN "gfx/trainers/pokefan_m.2bpp.lz"
BoarderPic:          INCBIN "gfx/trainers/boarder.2bpp.lz"
SwabluFrontpic:      INCBIN "gfx/pokemon/swablu/front.animated.2bpp.lz"
DuosionFrontpic:     INCBIN "gfx/pokemon/duosion/front.animated.2bpp.lz"
ScolipedeBackpic:    INCBIN "gfx/pokemon/scolipede/back.2bpp.lz"
KoffingFrontpic:     INCBIN "gfx/pokemon/koffing/front.animated.2bpp.lz"
JoltikFrontpic:      INCBIN "gfx/pokemon/joltik/front.animated.2bpp.lz"
AlakazamBackpic:     INCBIN "gfx/pokemon/alakazam/back.2bpp.lz"
LanturnFrontpic:     INCBIN "gfx/pokemon/lanturn/front.animated.2bpp.lz"
GalladeFrontpic:     INCBIN "gfx/pokemon/gallade/front.animated.2bpp.lz"
AbomasnowFrontpic:   INCBIN "gfx/pokemon/abomasnow/front.animated.2bpp.lz"
RoseradeFrontpic:    INCBIN "gfx/pokemon/roserade/front.animated.2bpp.lz"
ChuckPic:            INCBIN "gfx/trainers/chuck.2bpp.lz"
EeveeFrontpic:       INCBIN "gfx/pokemon/eevee/front.animated.2bpp.lz"


SECTION "Pics 11", ROMX

DodrioBackpic:       INCBIN "gfx/pokemon/dodrio/back.2bpp.lz"
ClefairyFrontpic:    INCBIN "gfx/pokemon/clefairy/front.animated.2bpp.lz"
FeebasFrontpic:      INCBIN "gfx/pokemon/feebas/front.animated.2bpp.lz"
PrimarinaFrontpic:   INCBIN "gfx/pokemon/primarina/front.animated.2bpp.lz"
SlowpokeFrontpic:    INCBIN "gfx/pokemon/slowpoke/front.animated.2bpp.lz"
AbsolFrontpic:       INCBIN "gfx/pokemon/absol/front.animated.2bpp.lz"
JugglerPic:          INCBIN "gfx/trainers/juggler.2bpp.lz"
MarillFrontpic:      INCBIN "gfx/pokemon/marill/front.animated.2bpp.lz"
GuitaristPic:        INCBIN "gfx/trainers/guitarist.2bpp.lz"
PokefanfPic:         INCBIN "gfx/trainers/pokefan_f.2bpp.lz"
GalvantulaBackpic:   INCBIN "gfx/pokemon/galvantula/back.2bpp.lz"
ClairPic:            INCBIN "gfx/trainers/clair.2bpp.lz"
PokemaniacPic:       INCBIN "gfx/trainers/pokemaniac.2bpp.lz"
WeavileFrontpic:     INCBIN "gfx/pokemon/weavile/front.animated.2bpp.lz"
SkierPic:            INCBIN "gfx/trainers/skier.2bpp.lz"
BellsproutFrontpic:  INCBIN "gfx/pokemon/bellsprout/front.animated.2bpp.lz"
SceptileFrontpic:    INCBIN "gfx/pokemon/sceptile/front.animated.2bpp.lz"
TentacoolFrontpic:   INCBIN "gfx/pokemon/tentacool/front.animated.2bpp.lz"
CyclizarFrontpic:    INCBIN "gfx/pokemon/cyclizar/front.animated.2bpp.lz"
GyaradosBackpic:     INCBIN "gfx/pokemon/gyarados/back.2bpp.lz"
HydreigonBackpic:    INCBIN "gfx/pokemon/hydreigon/back.2bpp.lz"
YanmaBackpic:        INCBIN "gfx/pokemon/yanma/back.2bpp.lz"
AnnihilapeBackpic:   INCBIN "gfx/pokemon/annihilape/back.2bpp.lz"
LassPic:             INCBIN "gfx/trainers/lass.2bpp.lz"
ClefableBackpic:     INCBIN "gfx/pokemon/clefable/back.2bpp.lz"
DoduoFrontpic:       INCBIN "gfx/pokemon/doduo/front.animated.2bpp.lz"
FeraligatrBackpic:   INCBIN "gfx/pokemon/feraligatr/back.2bpp.lz"
MagnetonBackpic:     INCBIN "gfx/pokemon/magneton/back.2bpp.lz"


SECTION "Pics 12", ROMX

DuraludonBackpic:    INCBIN "gfx/pokemon/duraludon/back.2bpp.lz"
MoltresBackpic:      INCBIN "gfx/pokemon/moltres/back.2bpp.lz"
AmoongussBackpic:    INCBIN "gfx/pokemon/amoonguss/back.2bpp.lz"
PhanpyFrontpic:      INCBIN "gfx/pokemon/phanpy/front.animated.2bpp.lz"
UrsalunaBackpic:     INCBIN "gfx/pokemon/ursaluna/back.2bpp.lz"
TyranitarBackpic:    INCBIN "gfx/pokemon/tyranitar/back.2bpp.lz"
ExcadrillBackpic:    INCBIN "gfx/pokemon/excadrill/back.2bpp.lz"
SeadraBackpic:       INCBIN "gfx/pokemon/seadra/back.2bpp.lz"
TwinsPic:            INCBIN "gfx/trainers/twins.2bpp.lz"
DragapultBackpic:    INCBIN "gfx/pokemon/dragapult/back.2bpp.lz"
BeautiflyBackpic:    INCBIN "gfx/pokemon/beautifly/back.2bpp.lz"
LeafeonBackpic:      INCBIN "gfx/pokemon/leafeon/back.2bpp.lz"
BayleefBackpic:      INCBIN "gfx/pokemon/bayleef/back.2bpp.lz"
VulpixFrontpic:      INCBIN "gfx/pokemon/vulpix/front.animated.2bpp.lz"
RapidashBackpic:     INCBIN "gfx/pokemon/rapidash/back.2bpp.lz"
DoduoBackpic:        INCBIN "gfx/pokemon/doduo/back.2bpp.lz"
SnoverFrontpic:      INCBIN "gfx/pokemon/snover/front.animated.2bpp.lz"
MankeyBackpic:       INCBIN "gfx/pokemon/mankey/back.2bpp.lz"
DugtrioABackpic:     INCBIN "gfx/pokemon/dugtrio_a/back.2bpp.lz"
HypnoBackpic:        INCBIN "gfx/pokemon/hypno/back.2bpp.lz"
QuilavaBackpic:      INCBIN "gfx/pokemon/quilava/back.2bpp.lz"
CroconawBackpic:     INCBIN "gfx/pokemon/croconaw/back.2bpp.lz"
DrilburBackpic:      INCBIN "gfx/pokemon/drilbur/back.2bpp.lz"
SailorPic:           INCBIN "gfx/trainers/sailor.2bpp.lz"
BeautyPic:           INCBIN "gfx/trainers/beauty.2bpp.lz"
SceptileBackpic:     INCBIN "gfx/pokemon/sceptile/back.2bpp.lz"
RoseliaFrontpic:     INCBIN "gfx/pokemon/roselia/front.animated.2bpp.lz"
IvysaurBackpic:      INCBIN "gfx/pokemon/ivysaur/back.2bpp.lz"
GruntmPic:           INCBIN "gfx/trainers/grunt_m.2bpp.lz"
OmanyteBackpic:      INCBIN "gfx/pokemon/omanyte/back.2bpp.lz"
MiloticBackpic:      INCBIN "gfx/pokemon/milotic/back.2bpp.lz"
DarkraiBackpic:      INCBIN "gfx/pokemon/darkrai/back.2bpp.lz"
TorterraBackpic:     INCBIN "gfx/pokemon/torterra/back.2bpp.lz"
ExploudBackpic:      INCBIN "gfx/pokemon/exploud/back.2bpp.lz"
MamoswineBackpic:    INCBIN "gfx/pokemon/mamoswine/back.2bpp.lz"
VolcaronaBackpic:    INCBIN "gfx/pokemon/volcarona/back.2bpp.lz"


SECTION "Pics 13", ROMX

WeavileBackpic:      INCBIN "gfx/pokemon/weavile/back.2bpp.lz"
ScientistPic:        INCBIN "gfx/trainers/scientist.2bpp.lz"
CloysterBackpic:     INCBIN "gfx/pokemon/cloyster/back.2bpp.lz"
GligarBackpic:       INCBIN "gfx/pokemon/gligar/back.2bpp.lz"
TyphlosionBackpic:   INCBIN "gfx/pokemon/typhlosion/back.2bpp.lz"
CharmeleonBackpic:   INCBIN "gfx/pokemon/charmeleon/back.2bpp.lz"
DondozoFrontpic:     INCBIN "gfx/pokemon/dondozo/front.animated.2bpp.lz"
ElectabuzzBackpic:   INCBIN "gfx/pokemon/electabuzz/back.2bpp.lz"
DustoxBackpic:       INCBIN "gfx/pokemon/dustox/back.2bpp.lz"
HeracrossBackpic:    INCBIN "gfx/pokemon/heracross/back.2bpp.lz"
UnownDFrontpic:      INCBIN "gfx/pokemon/unown_d/front.animated.2bpp.lz"
MiltankBackpic:      INCBIN "gfx/pokemon/miltank/back.2bpp.lz"
SteelixBackpic:      INCBIN "gfx/pokemon/steelix/back.2bpp.lz"
PersianBackpic:      INCBIN "gfx/pokemon/persian/back.2bpp.lz"
LtSurgePic:          INCBIN "gfx/trainers/lt_surge.2bpp.lz"
TeacherPic:          INCBIN "gfx/trainers/teacher.2bpp.lz"
EggPic:              INCBIN "gfx/pokemon/egg/front.animated.2bpp.lz"
EeveeBackpic:        INCBIN "gfx/pokemon/eevee/back.2bpp.lz"
ShuckleFrontpic:     INCBIN "gfx/pokemon/shuckle/front.animated.2bpp.lz"
PonytaBackpic:       INCBIN "gfx/pokemon/ponyta/back.2bpp.lz"
DusclopsFrontpic:    INCBIN "gfx/pokemon/dusclops/front.animated.2bpp.lz"
OnixBackpic:         INCBIN "gfx/pokemon/onix/back.2bpp.lz"
KoffingBackpic:      INCBIN "gfx/pokemon/koffing/back.2bpp.lz"
BirdKeeperPic:       INCBIN "gfx/trainers/bird_keeper.2bpp.lz"
FalknerPic:          INCBIN "gfx/trainers/falkner.2bpp.lz"
KarenPic:            INCBIN "gfx/trainers/karen.2bpp.lz"
TentacruelBackpic:   INCBIN "gfx/pokemon/tentacruel/back.2bpp.lz"
PrimarinaBackpic:    INCBIN "gfx/pokemon/primarina/back.2bpp.lz"
KogaPic:             INCBIN "gfx/trainers/koga.2bpp.lz"
WhirlipedeBackpic:   INCBIN "gfx/pokemon/whirlipede/back.2bpp.lz"
RaichuBackpic:       INCBIN "gfx/pokemon/raichu/back.2bpp.lz"
GarchompBackpic:     INCBIN "gfx/pokemon/garchomp/back.2bpp.lz"
SwimmermPic:         INCBIN "gfx/trainers/swimmer_m.2bpp.lz"
GlaceonFrontpic:     INCBIN "gfx/pokemon/glaceon/front.animated.2bpp.lz"


SECTION "Pics 14", ROMX

SudowoodoBackpic:    INCBIN "gfx/pokemon/sudowoodo/back.2bpp.lz"
FlaaffyBackpic:      INCBIN "gfx/pokemon/flaaffy/back.2bpp.lz"
WurmpleFrontpic:     INCBIN "gfx/pokemon/wurmple/front.animated.2bpp.lz"
TogeticBackpic:      INCBIN "gfx/pokemon/togetic/back.2bpp.lz"
BugsyPic:            INCBIN "gfx/trainers/bugsy.2bpp.lz"
VenusaurBackpic:     INCBIN "gfx/pokemon/venusaur/back.2bpp.lz"
SnoruntBackpic:      INCBIN "gfx/pokemon/snorunt/back.2bpp.lz"
ScytherBackpic:      INCBIN "gfx/pokemon/scyther/back.2bpp.lz"
SwampertBackpic:     INCBIN "gfx/pokemon/swampert/back.2bpp.lz"
KirliaBackpic:       INCBIN "gfx/pokemon/kirlia/back.2bpp.lz"
SolrockBackpic:      INCBIN "gfx/pokemon/solrock/back.2bpp.lz"
CooltrainermPic:     INCBIN "gfx/trainers/cooltrainer_m.2bpp.lz"
BlastoiseBackpic:    INCBIN "gfx/pokemon/blastoise/back.2bpp.lz"
MisdreavusBackpic:   INCBIN "gfx/pokemon/misdreavus/back.2bpp.lz"
GalladeBackpic:      INCBIN "gfx/pokemon/gallade/back.2bpp.lz"
SnoruntFrontpic:     INCBIN "gfx/pokemon/snorunt/front.animated.2bpp.lz"
ScizorBackpic:       INCBIN "gfx/pokemon/scizor/back.2bpp.lz"
ChandelureBackpic:   INCBIN "gfx/pokemon/chandelure/back.2bpp.lz"
MarshtompBackpic:    INCBIN "gfx/pokemon/marshtomp/back.2bpp.lz"
SmeargleBackpic:     INCBIN "gfx/pokemon/smeargle/back.2bpp.lz"
CharizardBackpic:    INCBIN "gfx/pokemon/charizard/back.2bpp.lz"
MachampBackpic:      INCBIN "gfx/pokemon/machamp/back.2bpp.lz"
PrimeapeBackpic:     INCBIN "gfx/pokemon/primeape/back.2bpp.lz"
WartortleBackpic:    INCBIN "gfx/pokemon/wartortle/back.2bpp.lz"
KadabraBackpic:      INCBIN "gfx/pokemon/kadabra/back.2bpp.lz"
LopunnyBackpic:      INCBIN "gfx/pokemon/lopunny/back.2bpp.lz"
SkorupiBackpic:      INCBIN "gfx/pokemon/skorupi/back.2bpp.lz"
JumpluffBackpic:     INCBIN "gfx/pokemon/jumpluff/back.2bpp.lz"
BurglarPic:          INCBIN "gfx/trainers/burglar.2bpp.lz"
SwabluBackpic:       INCBIN "gfx/pokemon/swablu/back.2bpp.lz"
PikachuBackpic:      INCBIN "gfx/pokemon/pikachu/back.2bpp.lz"
SneaslerFrontpic:    INCBIN "gfx/pokemon/sneasler/front.animated.2bpp.lz"
RoseradeBackpic:     INCBIN "gfx/pokemon/roserade/back.2bpp.lz"
DusclopsBackpic:     INCBIN "gfx/pokemon/dusclops/back.2bpp.lz"
DittoFrontpic:       INCBIN "gfx/pokemon/ditto/front.animated.2bpp.lz"
KingdraBackpic:      INCBIN "gfx/pokemon/kingdra/back.2bpp.lz"
CamperPic:           INCBIN "gfx/trainers/camper.2bpp.lz"
WooperFrontpic:      INCBIN "gfx/pokemon/wooper/front.animated.2bpp.lz"
ClefairyBackpic:     INCBIN "gfx/pokemon/clefairy/back.2bpp.lz"
JoltikBackpic:       INCBIN "gfx/pokemon/joltik/back.2bpp.lz"


SECTION "Pics 15", ROMX

MewtwoBackpic:       INCBIN "gfx/pokemon/mewtwo/back.2bpp.lz"
MelmetalBackpic:     INCBIN "gfx/pokemon/melmetal/back.2bpp.lz"
PokemonProfPic:      INCBIN "gfx/trainers/oak.2bpp.lz"
CalPic:              INCBIN "gfx/trainers/cal.2bpp.lz"
SwimmerfPic:         INCBIN "gfx/trainers/swimmer_f.2bpp.lz"
OfficerPic:          INCBIN "gfx/trainers/officer.2bpp.lz"
MukBackpic:          INCBIN "gfx/pokemon/muk/back.2bpp.lz"
DelibirdBackpic:     INCBIN "gfx/pokemon/delibird/back.2bpp.lz"
SabrinaPic:          INCBIN "gfx/trainers/sabrina.2bpp.lz"
MagikarpBackpic:     INCBIN "gfx/pokemon/magikarp/back.2bpp.lz"
AriadosBackpic:      INCBIN "gfx/pokemon/ariados/back.2bpp.lz"
SneaselBackpic:      INCBIN "gfx/pokemon/sneasel/back.2bpp.lz"
UmbreonBackpic:      INCBIN "gfx/pokemon/umbreon/back.2bpp.lz"
RhydonBackpic:       INCBIN "gfx/pokemon/rhydon/back.2bpp.lz"
MimikyuBackpic:      INCBIN "gfx/pokemon/mimikyu/back.2bpp.lz"
SlowbroBackpic:      INCBIN "gfx/pokemon/slowbro/back.2bpp.lz"
PsychicTPic:         INCBIN "gfx/trainers/psychic_t.2bpp.lz"
AltariaBackpic:      INCBIN "gfx/pokemon/altaria/back.2bpp.lz"
WeezingBackpic:      INCBIN "gfx/pokemon/weezing/back.2bpp.lz"
EnteiBackpic:        INCBIN "gfx/pokemon/entei/back.2bpp.lz"
GruntfPic:           INCBIN "gfx/trainers/grunt_f.2bpp.lz"
HonchkrowFrontpic:   INCBIN "gfx/pokemon/honchkrow/front.animated.2bpp.lz"
PidgeotBackpic:      INCBIN "gfx/pokemon/pidgeot/back.2bpp.lz"
HoOhBackpic:         INCBIN "gfx/pokemon/ho_oh/back.2bpp.lz"
GabiteBackpic:       INCBIN "gfx/pokemon/gabite/back.2bpp.lz"
MewBackpic:          INCBIN "gfx/pokemon/mew/back.2bpp.lz"
VenipedeBackpic:     INCBIN "gfx/pokemon/venipede/back.2bpp.lz"
MachokeBackpic:      INCBIN "gfx/pokemon/machoke/back.2bpp.lz"
AerodactylBackpic:   INCBIN "gfx/pokemon/aerodactyl/back.2bpp.lz"
CottoneeFrontpic:    INCBIN "gfx/pokemon/cottonee/front.animated.2bpp.lz"
WeepinbellBackpic:   INCBIN "gfx/pokemon/weepinbell/back.2bpp.lz"
GlalieBackpic:       INCBIN "gfx/pokemon/glalie/back.2bpp.lz"
LunatoneBackpic:     INCBIN "gfx/pokemon/lunatone/back.2bpp.lz"
PorygonZBackpic:     INCBIN "gfx/pokemon/porygonz/back.2bpp.lz"
ReuniclusFrontpic:   INCBIN "gfx/pokemon/reuniclus/front.animated.2bpp.lz"
PoliwhirlBackpic:    INCBIN "gfx/pokemon/poliwhirl/back.2bpp.lz"
SnubbullBackpic:     INCBIN "gfx/pokemon/snubbull/back.2bpp.lz"
BronzongBackpic:     INCBIN "gfx/pokemon/bronzong/back.2bpp.lz"
GengarBackpic:       INCBIN "gfx/pokemon/gengar/back.2bpp.lz"
BunearyBackpic:      INCBIN "gfx/pokemon/buneary/back.2bpp.lz"
YoungsterPic:        INCBIN "gfx/trainers/youngster.2bpp.lz"
WillPic:             INCBIN "gfx/trainers/will.2bpp.lz"
SchoolboyPic:        INCBIN "gfx/trainers/schoolboy.2bpp.lz"


SECTION "Pics 16", ROMX

HoothootBackpic:     INCBIN "gfx/pokemon/hoothoot/back.2bpp.lz"
NoctowlBackpic:      INCBIN "gfx/pokemon/noctowl/back.2bpp.lz"
MortyPic:            INCBIN "gfx/trainers/morty.2bpp.lz"
FeebasBackpic:       INCBIN "gfx/pokemon/feebas/back.2bpp.lz"
SneaslerBackpic:     INCBIN "gfx/pokemon/sneasler/back.2bpp.lz"
VictreebelBackpic:   INCBIN "gfx/pokemon/victreebel/back.2bpp.lz"
MeowthBackpic:       INCBIN "gfx/pokemon/meowth/back.2bpp.lz"
MeganiumBackpic:     INCBIN "gfx/pokemon/meganium/back.2bpp.lz"
PicnickerPic:        INCBIN "gfx/trainers/picnicker.2bpp.lz"
YanmegaBackpic:      INCBIN "gfx/pokemon/yanmega/back.2bpp.lz"
PolitoedFrontpic:    INCBIN "gfx/pokemon/politoed/front.animated.2bpp.lz"
SuperNerdPic:        INCBIN "gfx/trainers/super_nerd.2bpp.lz"
HaunterBackpic:      INCBIN "gfx/pokemon/haunter/back.2bpp.lz"
MagmortarBackpic:    INCBIN "gfx/pokemon/magmortar/back.2bpp.lz"
RedPic:              INCBIN "gfx/trainers/red.2bpp.lz"
Porygon2Backpic:     INCBIN "gfx/pokemon/porygon2/back.2bpp.lz"
JasminePic:          INCBIN "gfx/trainers/jasmine.2bpp.lz"
FerrothornBackpic:   INCBIN "gfx/pokemon/ferrothorn/back.2bpp.lz"
CombuskenFrontpic:   INCBIN "gfx/pokemon/combusken/front.animated.2bpp.lz"
DhelmiseBackpic:     INCBIN "gfx/pokemon/dhelmise/back.2bpp.lz"
QuagsireBackpic:     INCBIN "gfx/pokemon/quagsire/back.2bpp.lz"
WhitneyPic:          INCBIN "gfx/trainers/whitney.2bpp.lz"
VolcanionBackpic:    INCBIN "gfx/pokemon/volcanion/back.2bpp.lz"
WhimsicottFrontpic:  INCBIN "gfx/pokemon/whimsicott/front.animated.2bpp.lz"
SnoverBackpic:       INCBIN "gfx/pokemon/snover/back.2bpp.lz"
BluePic:             INCBIN "gfx/trainers/blue.2bpp.lz"
GranbullBackpic:     INCBIN "gfx/pokemon/granbull/back.2bpp.lz"
GentlemanPic:        INCBIN "gfx/trainers/gentleman.2bpp.lz"
ExecutivemPic:       INCBIN "gfx/trainers/executive_m.2bpp.lz"
ShroomishBackpic:    INCBIN "gfx/pokemon/shroomish/back.2bpp.lz"
GlaceonBackpic:      INCBIN "gfx/pokemon/glaceon/back.2bpp.lz"
LaprasBackpic:       INCBIN "gfx/pokemon/lapras/back.2bpp.lz"
NownBackpic:         INCBIN "gfx/pokemon/nown/back.2bpp.lz"
ZapdosBackpic:       INCBIN "gfx/pokemon/zapdos/back.2bpp.lz"
PoliwrathBackpic:    INCBIN "gfx/pokemon/poliwrath/back.2bpp.lz"
CorsolaBackpic:      INCBIN "gfx/pokemon/corsola/back.2bpp.lz"
ChinchouBackpic:     INCBIN "gfx/pokemon/chinchou/back.2bpp.lz"
ChanseyBackpic:      INCBIN "gfx/pokemon/chansey/back.2bpp.lz"
AbomasnowBackpic:    INCBIN "gfx/pokemon/abomasnow/back.2bpp.lz"
SpinarakFrontpic:    INCBIN "gfx/pokemon/spinarak/front.animated.2bpp.lz"
Rival2Pic:           INCBIN "gfx/trainers/rival2.2bpp.lz"
UnownWFrontpic:      INCBIN "gfx/pokemon/unown_w/front.animated.2bpp.lz"
MawileBackpic:       INCBIN "gfx/pokemon/mawile/back.2bpp.lz"
MagnezoneBackpic:    INCBIN "gfx/pokemon/magnezone/back.2bpp.lz"
UnownCFrontpic:      INCBIN "gfx/pokemon/unown_c/front.animated.2bpp.lz"
MistyPic:            INCBIN "gfx/trainers/misty.2bpp.lz"


SECTION "Pics 17", ROMX

LarvestaBackpic:     INCBIN "gfx/pokemon/larvesta/back.2bpp.lz"
KleavorBackpic:      INCBIN "gfx/pokemon/kleavor/back.2bpp.lz"
TentacoolBackpic:    INCBIN "gfx/pokemon/tentacool/back.2bpp.lz"
ExecutivefPic:       INCBIN "gfx/trainers/executive_f.2bpp.lz"
AbsolBackpic:        INCBIN "gfx/pokemon/absol/back.2bpp.lz"
DondozoBackpic:      INCBIN "gfx/pokemon/dondozo/back.2bpp.lz"
HoundoomBackpic:     INCBIN "gfx/pokemon/houndoom/back.2bpp.lz"
BellsproutBackpic:   INCBIN "gfx/pokemon/bellsprout/back.2bpp.lz"
GrimerBackpic:       INCBIN "gfx/pokemon/grimer/back.2bpp.lz"
LanturnBackpic:      INCBIN "gfx/pokemon/lanturn/back.2bpp.lz"
PidgeottoBackpic:    INCBIN "gfx/pokemon/pidgeotto/back.2bpp.lz"
StaryuBackpic:       INCBIN "gfx/pokemon/staryu/back.2bpp.lz"
MismagiusBackpic:    INCBIN "gfx/pokemon/mismagius/back.2bpp.lz"
WhimsicottBackpic:   INCBIN "gfx/pokemon/whimsicott/back.2bpp.lz"
SableyeFrontpic:     INCBIN "gfx/pokemon/sableye/front.animated.2bpp.lz"
LugiaBackpic:        INCBIN "gfx/pokemon/lugia/back.2bpp.lz"
PrycePic:            INCBIN "gfx/trainers/pryce.2bpp.lz"
BrockPic:            INCBIN "gfx/trainers/brock.2bpp.lz"
UnownGFrontpic:      INCBIN "gfx/pokemon/unown_g/front.animated.2bpp.lz"
DrapionBackpic:      INCBIN "gfx/pokemon/drapion/back.2bpp.lz"
CradilyBackpic:      INCBIN "gfx/pokemon/cradily/back.2bpp.lz"
SalamenceBackpic:    INCBIN "gfx/pokemon/salamence/back.2bpp.lz"
NinetalesAFrontpic:  INCBIN "gfx/pokemon/ninetales_a/front.animated.2bpp.lz"
UrsaringBackpic:     INCBIN "gfx/pokemon/ursaring/back.2bpp.lz"
SagePic:             INCBIN "gfx/trainers/sage.2bpp.lz"
RoseliaBackpic:      INCBIN "gfx/pokemon/roselia/back.2bpp.lz"
PhanpyBackpic:       INCBIN "gfx/pokemon/phanpy/back.2bpp.lz"
UnownVFrontpic:      INCBIN "gfx/pokemon/unown_v/front.animated.2bpp.lz"
SylveonBackpic:      INCBIN "gfx/pokemon/sylveon/back.2bpp.lz"
PolitoedBackpic:     INCBIN "gfx/pokemon/politoed/back.2bpp.lz"
CrobatBackpic:       INCBIN "gfx/pokemon/crobat/back.2bpp.lz"
BlisseyBackpic:      INCBIN "gfx/pokemon/blissey/back.2bpp.lz"
AmpharosBackpic:     INCBIN "gfx/pokemon/ampharos/back.2bpp.lz"
AzumarillBackpic:    INCBIN "gfx/pokemon/azumarill/back.2bpp.lz"
DusknoirBackpic:     INCBIN "gfx/pokemon/dusknoir/back.2bpp.lz"
UnownSFrontpic:      INCBIN "gfx/pokemon/unown_s/front.animated.2bpp.lz"
HonchkrowBackpic:    INCBIN "gfx/pokemon/honchkrow/back.2bpp.lz"
WurmpleBackpic:      INCBIN "gfx/pokemon/wurmple/back.2bpp.lz"
UnownOFrontpic:      INCBIN "gfx/pokemon/unown_o/front.animated.2bpp.lz"
UnownTFrontpic:      INCBIN "gfx/pokemon/unown_t/front.animated.2bpp.lz"
ClaydolBackpic:      INCBIN "gfx/pokemon/claydol/back.2bpp.lz"
ArticunoBackpic:     INCBIN "gfx/pokemon/articuno/back.2bpp.lz"
DittoBackpic:        INCBIN "gfx/pokemon/ditto/back.2bpp.lz"
ReuniclusBackpic:    INCBIN "gfx/pokemon/reuniclus/back.2bpp.lz"
UnownHFrontpic:      INCBIN "gfx/pokemon/unown_h/front.animated.2bpp.lz"
CyclizarBackpic:     INCBIN "gfx/pokemon/cyclizar/back.2bpp.lz"
DrowzeeBackpic:      INCBIN "gfx/pokemon/drowzee/back.2bpp.lz"
NinetalesBackpic:    INCBIN "gfx/pokemon/ninetales/back.2bpp.lz"


SECTION "Pics 18", ROMX

SpinarakBackpic:     INCBIN "gfx/pokemon/spinarak/back.2bpp.lz"
RaikouBackpic:       INCBIN "gfx/pokemon/raikou/back.2bpp.lz"
UnownKFrontpic:      INCBIN "gfx/pokemon/unown_k/front.animated.2bpp.lz"
HoundourBackpic:     INCBIN "gfx/pokemon/houndour/back.2bpp.lz"
DuosionBackpic:      INCBIN "gfx/pokemon/duosion/back.2bpp.lz"
ShuckleBackpic:      INCBIN "gfx/pokemon/shuckle/back.2bpp.lz"
DragalgeBackpic:     INCBIN "gfx/pokemon/dragalge/back.2bpp.lz"
UnownBFrontpic:      INCBIN "gfx/pokemon/unown_b/front.animated.2bpp.lz"
SlowpokeBackpic:     INCBIN "gfx/pokemon/slowpoke/back.2bpp.lz"
HaxorusBackpic:      INCBIN "gfx/pokemon/haxorus/back.2bpp.lz"
DonphanBackpic:      INCBIN "gfx/pokemon/donphan/back.2bpp.lz"
WooperBackpic:       INCBIN "gfx/pokemon/wooper/back.2bpp.lz"
TaurosBackpic:       INCBIN "gfx/pokemon/tauros/back.2bpp.lz"
UnownXFrontpic:      INCBIN "gfx/pokemon/unown_x/front.animated.2bpp.lz"
UnownNFrontpic:      INCBIN "gfx/pokemon/unown_n/front.animated.2bpp.lz"
BaxcaliburBackpic:   INCBIN "gfx/pokemon/baxcalibur/back.2bpp.lz"
SableyeBackpic:      INCBIN "gfx/pokemon/sableye/back.2bpp.lz"
UnownJFrontpic:      INCBIN "gfx/pokemon/unown_j/front.animated.2bpp.lz"
EelektrossBackpic:   INCBIN "gfx/pokemon/eelektross/back.2bpp.lz"
UnownLFrontpic:      INCBIN "gfx/pokemon/unown_l/front.animated.2bpp.lz"
PiloswineBackpic:    INCBIN "gfx/pokemon/piloswine/back.2bpp.lz"
UnownMFrontpic:      INCBIN "gfx/pokemon/unown_m/front.animated.2bpp.lz"
UnownFFrontpic:      INCBIN "gfx/pokemon/unown_f/front.animated.2bpp.lz"
UnownAFrontpic:      INCBIN "gfx/pokemon/unown_a/front.animated.2bpp.lz"
FroslassBackpic:     INCBIN "gfx/pokemon/froslass/back.2bpp.lz"
UnownUFrontpic:      INCBIN "gfx/pokemon/unown_u/front.animated.2bpp.lz"
UnownQFrontpic:      INCBIN "gfx/pokemon/unown_q/front.animated.2bpp.lz"
UnownPFrontpic:      INCBIN "gfx/pokemon/unown_p/front.animated.2bpp.lz"
UnownCBackpic:       INCBIN "gfx/pokemon/unown_c/back.2bpp.lz"
JynxBackpic:         INCBIN "gfx/pokemon/jynx/back.2bpp.lz"
GolbatBackpic:       INCBIN "gfx/pokemon/golbat/back.2bpp.lz"
UnownYFrontpic:      INCBIN "gfx/pokemon/unown_y/front.animated.2bpp.lz"
UnownGBackpic:       INCBIN "gfx/pokemon/unown_g/back.2bpp.lz"
UnownIFrontpic:      INCBIN "gfx/pokemon/unown_i/front.animated.2bpp.lz"
UnownVBackpic:       INCBIN "gfx/pokemon/unown_v/back.2bpp.lz"
FerroseedBackpic:    INCBIN "gfx/pokemon/ferroseed/back.2bpp.lz"
UnownSBackpic:       INCBIN "gfx/pokemon/unown_s/back.2bpp.lz"
UnownRFrontpic:      INCBIN "gfx/pokemon/unown_r/front.animated.2bpp.lz"
UnownEBackpic:       INCBIN "gfx/pokemon/unown_e/back.2bpp.lz"
UnownJBackpic:       INCBIN "gfx/pokemon/unown_j/back.2bpp.lz"
UnownBBackpic:       INCBIN "gfx/pokemon/unown_b/back.2bpp.lz"
UnownOBackpic:       INCBIN "gfx/pokemon/unown_o/back.2bpp.lz"
UnownZBackpic:       INCBIN "gfx/pokemon/unown_z/back.2bpp.lz"
UnownWBackpic:       INCBIN "gfx/pokemon/unown_w/back.2bpp.lz"
UnownNBackpic:       INCBIN "gfx/pokemon/unown_n/back.2bpp.lz"
UnownABackpic:       INCBIN "gfx/pokemon/unown_a/back.2bpp.lz"
UnownMBackpic:       INCBIN "gfx/pokemon/unown_m/back.2bpp.lz"
UnownKBackpic:       INCBIN "gfx/pokemon/unown_k/back.2bpp.lz"
UnownTBackpic:       INCBIN "gfx/pokemon/unown_t/back.2bpp.lz"
UnownXBackpic:       INCBIN "gfx/pokemon/unown_x/back.2bpp.lz"
UnownLBackpic:       INCBIN "gfx/pokemon/unown_l/back.2bpp.lz"
UnownUBackpic:       INCBIN "gfx/pokemon/unown_u/back.2bpp.lz"
UnownQBackpic:       INCBIN "gfx/pokemon/unown_q/back.2bpp.lz"
UnownYBackpic:       INCBIN "gfx/pokemon/unown_y/back.2bpp.lz"
UnownPBackpic:       INCBIN "gfx/pokemon/unown_p/back.2bpp.lz"
UnownIBackpic:       INCBIN "gfx/pokemon/unown_i/back.2bpp.lz"
UnownRBackpic:       INCBIN "gfx/pokemon/unown_r/back.2bpp.lz"


SECTION "Pics 19", ROMX
VulpixBackpic:      INCBIN "gfx/pokemon/vulpix/back.2bpp.lz"
PidgeottoFrontpic:   INCBIN "gfx/pokemon/pidgeotto/front.animated.2bpp.lz"
SilcoonFrontpic:     INCBIN "gfx/pokemon/silcoon/front.animated.2bpp.lz"
PonytaFrontpic:      INCBIN "gfx/pokemon/ponyta/front.animated.2bpp.lz"
TogeticFrontpic:     INCBIN "gfx/pokemon/togetic/front.animated.2bpp.lz"
GholdengoFrontpic:   INCBIN "gfx/pokemon/gholdengo/front.animated.2bpp.lz"
GholdengoBackpic:    INCBIN "gfx/pokemon/gholdengo/back.2bpp.lz"
DrilburFrontpic:     INCBIN "gfx/pokemon/drilbur/front.animated.2bpp.lz"
Porygon2Frontpic:    INCBIN "gfx/pokemon/porygon2/front.animated.2bpp.lz"
BaltoyBackpic:       INCBIN "gfx/pokemon/baltoy/back.2bpp.lz"
ShellderFrontpic:    INCBIN "gfx/pokemon/shellder/front.animated.2bpp.lz"
PorygonBackpic:      INCBIN "gfx/pokemon/porygon/back.2bpp.lz"
GrovyleFrontpic:     INCBIN "gfx/pokemon/grovyle/front.animated.2bpp.lz"
PrimeapeFrontpic:    INCBIN "gfx/pokemon/primeape/front.animated.2bpp.lz"
UnownZFrontpic:      INCBIN "gfx/pokemon/unown_z/front.animated.2bpp.lz"
GardevoirBackpic:    INCBIN "gfx/pokemon/gardevoir/back.2bpp.lz"
MachokeFrontpic:     INCBIN "gfx/pokemon/machoke/front.animated.2bpp.lz"
MimikyuFrontpic:     INCBIN "gfx/pokemon/mimikyu/front.animated.2bpp.lz"
BugCatcherPic:       INCBIN "gfx/trainers/bug_catcher.2bpp.lz"
MeowthFrontpic:      INCBIN "gfx/pokemon/meowth/front.animated.2bpp.lz"
LileepFrontpic:      INCBIN "gfx/pokemon/lileep/front.animated.2bpp.lz"
CombuskenBackpic:    INCBIN "gfx/pokemon/combusken/back.2bpp.lz"
VolcanionFrontpic:   INCBIN "gfx/pokemon/volcanion/front.animated.2bpp.lz"
JaninePic:           INCBIN "gfx/trainers/janine.2bpp.lz"
ErikaPic:            INCBIN "gfx/trainers/erika.2bpp.lz"
VikavoltFrontpic:    INCBIN "gfx/pokemon/vikavolt/front.animated.2bpp.lz"
Rival1Pic:           INCBIN "gfx/trainers/rival1.2bpp.lz"


SECTION "Pics 20", ROMX
UnownEFrontpic:      INCBIN "gfx/pokemon/unown_e/front.animated.2bpp.lz"
AnnihilapeFrontpic:  INCBIN "gfx/pokemon/annihilape/front.animated.2bpp.lz"
UnownDBackpic:       INCBIN "gfx/pokemon/unown_d/back.2bpp.lz"
HaxorusFrontpic:     INCBIN "gfx/pokemon/haxorus/front.animated.2bpp.lz"
SnorlaxBackpic:      INCBIN "gfx/pokemon/snorlax/back.2bpp.lz"
UnownHBackpic:       INCBIN "gfx/pokemon/unown_h/back.2bpp.lz"
QuilavaFrontpic:     INCBIN "gfx/pokemon/quilava/front.animated.2bpp.lz"
QuagsireFrontpic:    INCBIN "gfx/pokemon/quagsire/front.animated.2bpp.lz"
UnownFBackpic:       INCBIN "gfx/pokemon/unown_f/back.2bpp.lz"
HoothootFrontpic:    INCBIN "gfx/pokemon/hoothoot/front.animated.2bpp.lz"
LileepBackpic:       INCBIN "gfx/pokemon/lileep/back.2bpp.lz"
GliscorBackpic:      INCBIN "gfx/pokemon/gliscor/back.2bpp.lz"
KirliaFrontpic:      INCBIN "gfx/pokemon/kirlia/front.animated.2bpp.lz"
HeracrossFrontpic:   INCBIN "gfx/pokemon/heracross/front.animated.2bpp.lz"
VikavoltBackpic:     INCBIN "gfx/pokemon/vikavolt/back.2bpp.lz"
StarmieBackpic:      INCBIN "gfx/pokemon/starmie/back.2bpp.lz"


SECTION "Pics 21", ROMX
RotomBackpic:        INCBIN "gfx/pokemon/rotom/back.2bpp.lz"
SilcoonBackpic:      INCBIN "gfx/pokemon/silcoon/back.2bpp.lz"
FoongusBackpic:      INCBIN "gfx/pokemon/foongus/back.2bpp.lz"
MewFrontpic:         INCBIN "gfx/pokemon/mew/front.animated.2bpp.lz"
CottoneeBackpic:     INCBIN "gfx/pokemon/cottonee/back.2bpp.lz"
TogepiFrontpic:     INCBIN "gfx/pokemon/togepi/front.animated.2bpp.lz"
TogepiBackpic:      INCBIN "gfx/pokemon/togepi/back.2bpp.lz"
TeddiursaFrontpic:          INCBIN "gfx/pokemon/teddiursa/front.animated.2bpp.lz"
TeddiursaBackpic:           INCBIN "gfx/pokemon/teddiursa/back.2bpp.lz"
RhyhornFrontpic:            INCBIN "gfx/pokemon/rhyhorn/front.animated.2bpp.lz"
RhyhornBackpic:             INCBIN "gfx/pokemon/rhyhorn/back.2bpp.lz"
MagmarFrontpic:             INCBIN "gfx/pokemon/magmar/front.animated.2bpp.lz"
MagmarBackpic:              INCBIN "gfx/pokemon/magmar/back.2bpp.lz"


SECTION "Pics 22", ROMX
LucarioBackpic:      INCBIN "gfx/pokemon/lucario/back.2bpp.lz"
OmastarBackpic:      INCBIN "gfx/pokemon/omastar/back.2bpp.lz"
MismagiusFrontpic:   INCBIN "gfx/pokemon/mismagius/front.animated.2bpp.lz"


SECTION "Pics 23", ROMX
GrovyleBackpic:      INCBIN "gfx/pokemon/grovyle/back.2bpp.lz"
MagmortarFrontpic:   INCBIN "gfx/pokemon/magmortar/front.animated.2bpp.lz"
NinetalesABackpic:   INCBIN "gfx/pokemon/ninetales_a/back.2bpp.lz"
DonphanFrontpic:     INCBIN "gfx/pokemon/donphan/front.animated.2bpp.lz"


SECTION "Pics 24", ROMX
RotomFrontpic:       INCBIN "gfx/pokemon/rotom/front.animated.2bpp.lz"
YanmegaFrontpic:     INCBIN "gfx/pokemon/yanmega/front.animated.2bpp.lz"
DelibirdFrontpic:    INCBIN "gfx/pokemon/delibird/front.animated.2bpp.lz"
DragoniteBackpic:    INCBIN "gfx/pokemon/dragonite/back.2bpp.lz"


SECTION "Pics 25", ROMX
SolrockFrontpic:     INCBIN "gfx/pokemon/solrock/front.animated.2bpp.lz"
VenusaurFrontpic:    INCBIN "gfx/pokemon/venusaur/front.animated.2bpp.lz"
FlaaffyFrontpic:     INCBIN "gfx/pokemon/flaaffy/front.animated.2bpp.lz"
RhyperiorFrontpic:   INCBIN "gfx/pokemon/rhyperior/front.animated.2bpp.lz"
RaichuFrontpic:      INCBIN "gfx/pokemon/raichu/front.animated.2bpp.lz"
LunatoneFrontpic:    INCBIN "gfx/pokemon/lunatone/front.animated.2bpp.lz"
SkarmoryBackpic:     INCBIN "gfx/pokemon/skarmory/back.2bpp.lz"
ShellderBackpic:     INCBIN "gfx/pokemon/shellder/back.2bpp.lz"
FerroseedFrontpic:   INCBIN "gfx/pokemon/ferroseed/front.animated.2bpp.lz"
SlowkingBackpic:     INCBIN "gfx/pokemon/slowking/back.2bpp.lz"
KimonoGirlPic:       INCBIN "gfx/trainers/kimono_girl.2bpp.lz"
AzumarillFrontpic:   INCBIN "gfx/pokemon/azumarill/front.animated.2bpp.lz"
CooltrainerfPic:     INCBIN "gfx/trainers/cooltrainer_f.2bpp.lz"
MysticalmanPic:      INCBIN "gfx/trainers/mysticalman.2bpp.lz"
VictreebelFrontpic:  INCBIN "gfx/pokemon/victreebel/front.animated.2bpp.lz"
DragoniteFrontpic:   INCBIN "gfx/pokemon/dragonite/front.animated.2bpp.lz"
TentacruelFrontpic:  INCBIN "gfx/pokemon/tentacruel/front.animated.2bpp.lz"
MarillBackpic:       INCBIN "gfx/pokemon/marill/back.2bpp.lz"
CharizardFrontpic:   INCBIN "gfx/pokemon/charizard/front.animated.2bpp.lz"
BronzorBackpic:      INCBIN "gfx/pokemon/bronzor/back.2bpp.lz"


SECTION "Pics 26", ROMX
NinetalesFrontpic:   INCBIN "gfx/pokemon/ninetales/front.animated.2bpp.lz"
OmanyteFrontpic:     INCBIN "gfx/pokemon/omanyte/front.animated.2bpp.lz"
MagnetonFrontpic:    INCBIN "gfx/pokemon/magneton/front.animated.2bpp.lz"
LeafeonFrontpic:     INCBIN "gfx/pokemon/leafeon/front.animated.2bpp.lz"
GligarFrontpic:      INCBIN "gfx/pokemon/gligar/front.animated.2bpp.lz"
TyphlosionFrontpic:  INCBIN "gfx/pokemon/typhlosion/front.animated.2bpp.lz"
TogekissBackpic:     INCBIN "gfx/pokemon/togekiss/back.2bpp.lz"
SuicuneBackpic:      INCBIN "gfx/pokemon/suicune/back.2bpp.lz"
BreloomBackpic:      INCBIN "gfx/pokemon/breloom/back.2bpp.lz"
CloysterFrontpic:    INCBIN "gfx/pokemon/cloyster/front.animated.2bpp.lz"
RhyperiorBackpic:    INCBIN "gfx/pokemon/rhyperior/back.2bpp.lz"
CelebiBackpic:       INCBIN "gfx/pokemon/celebi/back.2bpp.lz"
BlazikenBackpic:     INCBIN "gfx/pokemon/blaziken/back.2bpp.lz"
PiloswineFrontpic:   INCBIN "gfx/pokemon/piloswine/front.animated.2bpp.lz"
CascoonBackpic:      INCBIN "gfx/pokemon/cascoon/back.2bpp.lz"
KrisPic:             INCBIN "gfx/trainers/kris.2bpp.lz"
GiovanniPic:         INCBIN "gfx/trainers/giovanni.2bpp.lz"
ProtonPic:           INCBIN "gfx/trainers/proton.2bpp.lz"
PetrelPic:           INCBIN "gfx/trainers/petrel.2bpp.lz"
LoreleiPic:          INCBIN "gfx/trainers/lorelei.2bpp.lz"
AgathaPic:           INCBIN "gfx/trainers/agatha.2bpp.lz"
ScarletPic:          INCBIN "gfx/trainers/scarlet.2bpp.lz"
ArianaPic:           INCBIN "gfx/trainers/ariana.2bpp.lz"
ArcherPic:           INCBIN "gfx/trainers/archer.2bpp.lz"
MaximaPic:           INCBIN "gfx/trainers/maxima.2bpp.lz"
NursePic:            INCBIN "gfx/trainers/nurse.2bpp.lz"
InsafPic:            INCBIN "gfx/trainers/insaf.2bpp.lz"
CalPicF:             INCBIN "gfx/trainers/kris.2bpp.lz"


SECTION "Pics 27", ROMX
BlainePic:           INCBIN "gfx/trainers/blaine.2bpp.lz"
GreenPic:            INCBIN "gfx/trainers/green.2bpp.lz"
DustoxFrontpic:      INCBIN "gfx/pokemon/dustox/front.animated.2bpp.lz"
ExcadrillFrontpic:   INCBIN "gfx/pokemon/excadrill/front.animated.2bpp.lz"


SECTION "Pics 28", ROMX
EspeonFrontpic:      INCBIN "gfx/pokemon/espeon/front.animated.2bpp.lz"
EspeonBackpic:       INCBIN "gfx/pokemon/espeon/back.2bpp.lz"
FlareonFrontpic:     INCBIN "gfx/pokemon/flareon/front.animated.2bpp.lz"
FlareonBackpic:      INCBIN "gfx/pokemon/flareon/back.2bpp.lz"
JolteonFrontpic:     INCBIN "gfx/pokemon/jolteon/front.animated.2bpp.lz"
JolteonBackpic:      INCBIN "gfx/pokemon/jolteon/back.2bpp.lz"
VaporeonFrontpic:    INCBIN "gfx/pokemon/vaporeon/front.animated.2bpp.lz"
VaporeonBackpic:     INCBIN "gfx/pokemon/vaporeon/back.2bpp.lz"
UrsalunaBFrontpic:   INCBIN "gfx/pokemon/ursaluna_b/front.animated.2bpp.lz"
UrsalunaBBackpic:    INCBIN "gfx/pokemon/ursaluna_b/back.2bpp.lz"
GoodraFrontpic:      INCBIN "gfx/pokemon/goodra/front.animated.2bpp.lz"


SECTION "Pics 29", ROMX
GoodraBackpic:       INCBIN "gfx/pokemon/goodra/back.2bpp.lz"
MrMimeFrontpic:      INCBIN "gfx/pokemon/mr_mime/front.animated.2bpp.lz"
MrMimeBackpic:       INCBIN "gfx/pokemon/mr_mime/back.2bpp.lz"
AggronFrontpic:      INCBIN "gfx/pokemon/aggron/front.animated.2bpp.lz"
AggronBackpic:       INCBIN "gfx/pokemon/aggron/back.2bpp.lz"
AegislashFrontpic:   INCBIN "gfx/pokemon/aegislash/front.animated.2bpp.lz"
AegislashBackpic:    INCBIN "gfx/pokemon/aegislash/back.2bpp.lz"
MetagrossFrontpic:   INCBIN "gfx/pokemon/metagross/front.animated.2bpp.lz"
MetagrossBackpic:    INCBIN "gfx/pokemon/metagross/back.2bpp.lz"
JirachiFrontpic:     INCBIN "gfx/pokemon/jirachi/front.animated.2bpp.lz"
JirachiBackpic:      INCBIN "gfx/pokemon/jirachi/back.2bpp.lz"


SECTION "Pics Bulbasaur", ROMX
BulbasaurFrontpic:   INCBIN "gfx/pokemon/bulbasaur/front.animated.2bpp.lz"
BulbasaurBackpic:    INCBIN "gfx/pokemon/bulbasaur/back.2bpp.lz"


SECTION "Pics Charmander", ROMX
CharmanderFrontpic:  INCBIN "gfx/pokemon/charmander/front.animated.2bpp.lz"
CharmanderBackpic:   INCBIN "gfx/pokemon/charmander/back.2bpp.lz"


SECTION "Pics Squirtle", ROMX
SquirtleFrontpic:    INCBIN "gfx/pokemon/squirtle/front.animated.2bpp.lz"
SquirtleBackpic:     INCBIN "gfx/pokemon/squirtle/back.2bpp.lz"


SECTION "Pics Pidgey", ROMX
PidgeyFrontpic:      INCBIN "gfx/pokemon/pidgey/front.animated.2bpp.lz"
PidgeyBackpic:       INCBIN "gfx/pokemon/pidgey/back.2bpp.lz"


SECTION "Pics Zubat", ROMX
ZubatFrontpic:       INCBIN "gfx/pokemon/zubat/front.animated.2bpp.lz"
ZubatBackpic:        INCBIN "gfx/pokemon/zubat/back.2bpp.lz"


SECTION "Pics Poliwag", ROMX
PoliwagFrontpic:     INCBIN "gfx/pokemon/poliwag/front.animated.2bpp.lz"
PoliwagBackpic:      INCBIN "gfx/pokemon/poliwag/back.2bpp.lz"


SECTION "Pics Abra", ROMX
AbraFrontpic:        INCBIN "gfx/pokemon/abra/front.animated.2bpp.lz"
AbraBackpic:         INCBIN "gfx/pokemon/abra/back.2bpp.lz"


SECTION "Pics Machop", ROMX
MachopFrontpic:      INCBIN "gfx/pokemon/machop/front.animated.2bpp.lz"
MachopBackpic:       INCBIN "gfx/pokemon/machop/back.2bpp.lz"


SECTION "Pics Magnemite", ROMX
MagnemiteFrontpic:   INCBIN "gfx/pokemon/magnemite/front.animated.2bpp.lz"
MagnemiteBackpic:    INCBIN "gfx/pokemon/magnemite/back.2bpp.lz"


SECTION "Pics Gastly", ROMX
GastlyFrontpic:      INCBIN "gfx/pokemon/gastly/front.animated.2bpp.lz"
GastlyBackpic:       INCBIN "gfx/pokemon/gastly/back.2bpp.lz"


SECTION "Pics Horsea", ROMX
HorseaFrontpic:      INCBIN "gfx/pokemon/horsea/front.animated.2bpp.lz"
HorseaBackpic:       INCBIN "gfx/pokemon/horsea/back.2bpp.lz"


SECTION "Pics Chikorita", ROMX
ChikoritaFrontpic:   INCBIN "gfx/pokemon/chikorita/front.animated.2bpp.lz"
ChikoritaBackpic:    INCBIN "gfx/pokemon/chikorita/back.2bpp.lz"


SECTION "Pics Cyndaquil", ROMX
CyndaquilFrontpic:   INCBIN "gfx/pokemon/cyndaquil/front.animated.2bpp.lz"
CyndaquilBackpic:    INCBIN "gfx/pokemon/cyndaquil/back.2bpp.lz"


SECTION "Pics Totodile", ROMX
TotodileFrontpic:    INCBIN "gfx/pokemon/totodile/front.animated.2bpp.lz"
TotodileBackpic:     INCBIN "gfx/pokemon/totodile/back.2bpp.lz"


SECTION "Pics Mareep", ROMX
MareepFrontpic:      INCBIN "gfx/pokemon/mareep/front.animated.2bpp.lz"
MareepBackpic:       INCBIN "gfx/pokemon/mareep/back.2bpp.lz"


SECTION "Pics Murkrow", ROMX
MurkrowFrontpic:     INCBIN "gfx/pokemon/murkrow/front.animated.2bpp.lz"
MurkrowBackpic:      INCBIN "gfx/pokemon/murkrow/back.2bpp.lz"


SECTION "Pics Swinub", ROMX
SwinubFrontpic:      INCBIN "gfx/pokemon/swinub/front.animated.2bpp.lz"
SwinubBackpic:       INCBIN "gfx/pokemon/swinub/back.2bpp.lz"


SECTION "Pics Pupitar", ROMX
PupitarFrontpic:     INCBIN "gfx/pokemon/pupitar/front.animated.2bpp.lz"
PupitarBackpic:      INCBIN "gfx/pokemon/pupitar/back.2bpp.lz"


SECTION "Pics Larvitar", ROMX
LarvitarFrontpic:    INCBIN "gfx/pokemon/larvitar/front.animated.2bpp.lz"
LarvitarBackpic:     INCBIN "gfx/pokemon/larvitar/back.2bpp.lz"


SECTION "Pics Dragonair", ROMX
DragonairFrontpic:   INCBIN "gfx/pokemon/dragonair/front.animated.2bpp.lz"
DragonairBackpic:    INCBIN "gfx/pokemon/dragonair/back.2bpp.lz"


SECTION "Pics Dratini", ROMX
DratiniFrontpic:     INCBIN "gfx/pokemon/dratini/front.animated.2bpp.lz"
DratiniBackpic:      INCBIN "gfx/pokemon/dratini/back.2bpp.lz"

SECTION "Pics Treecko", ROMX
TreeckoFrontpic:     INCBIN "gfx/pokemon/treecko/front.animated.2bpp.lz"
TreeckoBackpic:      INCBIN "gfx/pokemon/treecko/back.2bpp.lz"

SECTION "Pics Torchic", ROMX
TorchicFrontpic:     INCBIN "gfx/pokemon/torchic/front.animated.2bpp.lz"
TorchicBackpic:      INCBIN "gfx/pokemon/torchic/back.2bpp.lz"

SECTION "Pics Mudkip", ROMX
MudkipFrontpic:      INCBIN "gfx/pokemon/mudkip/front.animated.2bpp.lz"
MudkipBackpic:       INCBIN "gfx/pokemon/mudkip/back.2bpp.lz"

SECTION "Pics Ralts", ROMX
RaltsFrontpic:       INCBIN "gfx/pokemon/ralts/front.animated.2bpp.lz"
RaltsBackpic:        INCBIN "gfx/pokemon/ralts/back.2bpp.lz"

SECTION "Pics Rowlet", ROMX
RowletFrontpic:      INCBIN "gfx/pokemon/rowlet/front.animated.2bpp.lz"
RowletBackpic:       INCBIN "gfx/pokemon/rowlet/back.2bpp.lz"

SECTION "Pics Dartrix", ROMX
DartrixFrontpic:     INCBIN "gfx/pokemon/dartrix/front.animated.2bpp.lz"
DartrixBackpic:      INCBIN "gfx/pokemon/dartrix/back.2bpp.lz"

SECTION "Pics Decidueye", ROMX
DecidueyeFrontpic:   INCBIN "gfx/pokemon/decidueye/front.animated.2bpp.lz"
DecidueyeBackpic:    INCBIN "gfx/pokemon/decidueye/back.2bpp.lz"

SECTION "Pics Litten", ROMX
LittenFrontpic:      INCBIN "gfx/pokemon/litten/front.animated.2bpp.lz"
LittenBackpic:       INCBIN "gfx/pokemon/litten/back.2bpp.lz"

SECTION "Pics Torracat", ROMX
TorracatFrontpic:    INCBIN "gfx/pokemon/torracat/front.animated.2bpp.lz"
TorracatBackpic:     INCBIN "gfx/pokemon/torracat/back.2bpp.lz"

SECTION "Pics Incineroar", ROMX
IncineroarFrontpic:  INCBIN "gfx/pokemon/incineroar/front.animated.2bpp.lz"
IncineroarBackpic:   INCBIN "gfx/pokemon/incineroar/back.2bpp.lz"

SECTION "Pics Popplio", ROMX
PopplioFrontpic:     INCBIN "gfx/pokemon/popplio/front.animated.2bpp.lz"
PopplioBackpic:      INCBIN "gfx/pokemon/popplio/back.2bpp.lz"

SECTION "Pics Brionne", ROMX
BrionneFrontpic:     INCBIN "gfx/pokemon/brionne/front.animated.2bpp.lz"
BrionneBackpic:      INCBIN "gfx/pokemon/brionne/back.2bpp.lz"

SECTION "Pics Aron", ROMX
AronFrontpic:        INCBIN "gfx/pokemon/aron/front.animated.2bpp.lz"
AronBackpic:         INCBIN "gfx/pokemon/aron/back.2bpp.lz"

SECTION "Pics Lairon", ROMX
LaironFrontpic:      INCBIN "gfx/pokemon/lairon/front.animated.2bpp.lz"
LaironBackpic:       INCBIN "gfx/pokemon/lairon/back.2bpp.lz"

SECTION "Pics Duskull", ROMX
DuskullFrontpic:     INCBIN "gfx/pokemon/duskull/front.animated.2bpp.lz"
DuskullBackpic:      INCBIN "gfx/pokemon/duskull/back.2bpp.lz"

SECTION "Pics Bagon", ROMX
BagonFrontpic:       INCBIN "gfx/pokemon/bagon/front.animated.2bpp.lz"
BagonBackpic:        INCBIN "gfx/pokemon/bagon/back.2bpp.lz"

SECTION "Pics Shelgon", ROMX
ShelgonFrontpic:     INCBIN "gfx/pokemon/shelgon/front.animated.2bpp.lz"
ShelgonBackpic:      INCBIN "gfx/pokemon/shelgon/back.2bpp.lz"

SECTION "Pics Beldum", ROMX
BeldumFrontpic:      INCBIN "gfx/pokemon/beldum/front.animated.2bpp.lz"
BeldumBackpic:       INCBIN "gfx/pokemon/beldum/back.2bpp.lz"

SECTION "Pics Metang", ROMX
MetangFrontpic:      INCBIN "gfx/pokemon/metang/front.animated.2bpp.lz"
MetangBackpic:       INCBIN "gfx/pokemon/metang/back.2bpp.lz"

SECTION "Pics Latias", ROMX
LatiasFrontpic:      INCBIN "gfx/pokemon/latias/front.animated.2bpp.lz"
LatiasBackpic:       INCBIN "gfx/pokemon/latias/back.2bpp.lz"

SECTION "Pics Latios", ROMX
LatiosFrontpic:      INCBIN "gfx/pokemon/latios/front.animated.2bpp.lz"
LatiosBackpic:       INCBIN "gfx/pokemon/latios/back.2bpp.lz"

SECTION "Pics Kyogre", ROMX
KyogreFrontpic:      INCBIN "gfx/pokemon/kyogre/front.animated.2bpp.lz"
KyogreBackpic:       INCBIN "gfx/pokemon/kyogre/back.2bpp.lz"

SECTION "Pics Groudon", ROMX
GroudonFrontpic:     INCBIN "gfx/pokemon/groudon/front.animated.2bpp.lz"
GroudonBackpic:      INCBIN "gfx/pokemon/groudon/back.2bpp.lz"

SECTION "Pics Rayquaza", ROMX
RayquazaFrontpic:    INCBIN "gfx/pokemon/rayquaza/front.animated.2bpp.lz"
RayquazaBackpic:     INCBIN "gfx/pokemon/rayquaza/back.2bpp.lz"

SECTION "Pics VulpixA", ROMX
VulpixAFrontpic:     INCBIN "gfx/pokemon/vulpix_a/front.animated.2bpp.lz"
VulpixABackpic:      INCBIN "gfx/pokemon/vulpix_a/back.2bpp.lz"

SECTION "Pics VoltorbH", ROMX
VoltorbHFrontpic:    INCBIN "gfx/pokemon/voltorb_h/front.animated.2bpp.lz"
VoltorbHBackpic:     INCBIN "gfx/pokemon/voltorb_h/back.2bpp.lz"

SECTION "Pics ElectrodeH", ROMX
ElectrodeHFrontpic:  INCBIN "gfx/pokemon/electrode_h/front.animated.2bpp.lz"
ElectrodeHBackpic:   INCBIN "gfx/pokemon/electrode_h/back.2bpp.lz"

SECTION "Pics GrowlitheH", ROMX
GrowlitheHFrontpic:  INCBIN "gfx/pokemon/growlithe_h/front.animated.2bpp.lz"
GrowlitheHBackpic:   INCBIN "gfx/pokemon/growlithe_h/back.2bpp.lz"

SECTION "Pics ArcanineH", ROMX
ArcanineHFrontpic:   INCBIN "gfx/pokemon/arcanine_h/front.animated.2bpp.lz"
ArcanineHBackpic:    INCBIN "gfx/pokemon/arcanine_h/back.2bpp.lz"

SECTION "Pics DiglettA", ROMX
DiglettAFrontpic:    INCBIN "gfx/pokemon/diglett_a/front.animated.2bpp.lz"
DiglettABackpic:     INCBIN "gfx/pokemon/diglett_a/back.2bpp.lz"

SECTION "Pics Elekid", ROMX
ElekidFrontpic:      INCBIN "gfx/pokemon/elekid/front.animated.2bpp.lz"
ElekidBackpic:       INCBIN "gfx/pokemon/elekid/back.2bpp.lz"

SECTION "Pics Magby", ROMX
MagbyFrontpic:       INCBIN "gfx/pokemon/magby/front.animated.2bpp.lz"
MagbyBackpic:        INCBIN "gfx/pokemon/magby/back.2bpp.lz"

SECTION "Pics Smoochum", ROMX
SmoochumFrontpic:    INCBIN "gfx/pokemon/smoochum/front.animated.2bpp.lz"
SmoochumBackpic:     INCBIN "gfx/pokemon/smoochum/back.2bpp.lz"

SECTION "Pics Electivire", ROMX
ElectivireFrontpic:  INCBIN "gfx/pokemon/electivire/front.animated.2bpp.lz"
ElectivireBackpic:   INCBIN "gfx/pokemon/electivire/back.2bpp.lz"

SECTION "Pics Exeggcute", ROMX
ExeggcuteFrontpic:   INCBIN "gfx/pokemon/exeggcute/front.animated.2bpp.lz"
ExeggcuteBackpic:    INCBIN "gfx/pokemon/exeggcute/back.2bpp.lz"

SECTION "Pics Exeggutor", ROMX
ExeggutorFrontpic:   INCBIN "gfx/pokemon/exeggutor/front.animated.2bpp.lz"
ExeggutorBackpic:    INCBIN "gfx/pokemon/exeggutor/back.2bpp.lz"

SECTION "Pics NidoranF", ROMX
NidoranFFrontpic:    INCBIN "gfx/pokemon/nidoran_f/front.animated.2bpp.lz"
NidoranFBackpic:     INCBIN "gfx/pokemon/nidoran_f/back.2bpp.lz"

SECTION "Pics Nidorina", ROMX
NidorinaFrontpic:    INCBIN "gfx/pokemon/nidorina/front.animated.2bpp.lz"
NidorinaBackpic:     INCBIN "gfx/pokemon/nidorina/back.2bpp.lz"

SECTION "Pics Nidoqueen", ROMX
NidoqueenFrontpic:   INCBIN "gfx/pokemon/nidoqueen/front.animated.2bpp.lz"
NidoqueenBackpic:    INCBIN "gfx/pokemon/nidoqueen/back.2bpp.lz"

SECTION "Pics NidoranM", ROMX
NidoranMFrontpic:    INCBIN "gfx/pokemon/nidoran_m/front.animated.2bpp.lz"
NidoranMBackpic:     INCBIN "gfx/pokemon/nidoran_m/back.2bpp.lz"

SECTION "Pics Nidorino", ROMX
NidorinoFrontpic:    INCBIN "gfx/pokemon/nidorino/front.animated.2bpp.lz"
NidorinoBackpic:     INCBIN "gfx/pokemon/nidorino/back.2bpp.lz"

SECTION "Pics Nidoking", ROMX
NidokingFrontpic:    INCBIN "gfx/pokemon/nidoking/front.animated.2bpp.lz"
NidokingBackpic:     INCBIN "gfx/pokemon/nidoking/back.2bpp.lz"

SECTION "Pics Cleffa", ROMX
CleffaFrontpic:      INCBIN "gfx/pokemon/cleffa/front.animated.2bpp.lz"
CleffaBackpic:       INCBIN "gfx/pokemon/cleffa/back.2bpp.lz"

SECTION "Pics Pichu", ROMX
PichuFrontpic:       INCBIN "gfx/pokemon/pichu/front.animated.2bpp.lz"
PichuBackpic:        INCBIN "gfx/pokemon/pichu/back.2bpp.lz"


SECTION "Pics Gible", ROMX
GibleFrontpic:       INCBIN "gfx/pokemon/gible/front.animated.2bpp.lz"
GibleBackpic:        INCBIN "gfx/pokemon/gible/back.2bpp.lz"


SECTION "Pics Fearow", ROMX
FearowFrontpic:INCBIN "gfx/pokemon/fearow/front.animated.2bpp.lz"
FearowBackpic:        INCBIN "gfx/pokemon/fearow/back.2bpp.lz"


SECTION "Pics Spearow", ROMX
SpearowFrontpic:INCBIN "gfx/pokemon/spearow/front.animated.2bpp.lz"
SpearowBackpic:       INCBIN "gfx/pokemon/spearow/back.2bpp.lz"


SECTION "Pics Tangrowth", ROMX
TangrowthFrontpic:INCBIN "gfx/pokemon/tangrowth/front.animated.2bpp.lz"
TangrowthBackpic:     INCBIN "gfx/pokemon/tangrowth/back.2bpp.lz"


SECTION "Pics Tangela", ROMX
TangelaFrontpic:INCBIN "gfx/pokemon/tangela/front.animated.2bpp.lz"
TangelaBackpic:       INCBIN "gfx/pokemon/tangela/back.2bpp.lz"


SECTION "Pics GolemA", ROMX
GolemAFrontpic:INCBIN "gfx/pokemon/golem_a/front.animated.2bpp.lz"
GolemABackpic:        INCBIN "gfx/pokemon/golem_a/back.2bpp.lz"


SECTION "Pics GravelerA", ROMX
GravelerAFrontpic:INCBIN "gfx/pokemon/graveler_a/front.animated.2bpp.lz"
GravelerABackpic:     INCBIN "gfx/pokemon/graveler_a/back.2bpp.lz"


SECTION "Pics GeodudeA", ROMX
GeodudeAFrontpic:INCBIN "gfx/pokemon/geodude_a/front.animated.2bpp.lz"
GeodudeABackpic:      INCBIN "gfx/pokemon/geodude_a/back.2bpp.lz"


SECTION "Pics RapidashG", ROMX
RapidashGFrontpic:INCBIN "gfx/pokemon/rapidash_g/front.animated.2bpp.lz"
RapidashGBackpic:     INCBIN "gfx/pokemon/rapidash_g/back.2bpp.lz"


SECTION "Pics PonytaG", ROMX
PonytaGFrontpic:INCBIN "gfx/pokemon/ponyta_g/front.animated.2bpp.lz"
PonytaGBackpic:       INCBIN "gfx/pokemon/ponyta_g/back.2bpp.lz"


SECTION "Pics SlowkingG", ROMX
SlowkingGFrontpic:INCBIN "gfx/pokemon/slowking_g/front.animated.2bpp.lz"
SlowkingGBackpic:     INCBIN "gfx/pokemon/slowking_g/back.2bpp.lz"


SECTION "Pics SlowbroG", ROMX
SlowbroGFrontpic:INCBIN "gfx/pokemon/slowbro_g/front.animated.2bpp.lz"
SlowbroGBackpic:      INCBIN "gfx/pokemon/slowbro_g/back.2bpp.lz"


SECTION "Pics SlowpokeG", ROMX
SlowpokeGFrontpic:INCBIN "gfx/pokemon/slowpoke_g/front.animated.2bpp.lz"
SlowpokeGBackpic:     INCBIN "gfx/pokemon/slowpoke_g/back.2bpp.lz"


SECTION "Pics TyphlosionH", ROMX
TyphlosionHFrontpic:INCBIN "gfx/pokemon/typhlosion_h/front.animated.2bpp.lz"
TyphlosionHBackpic:   INCBIN "gfx/pokemon/typhlosion_h/back.2bpp.lz"


SECTION "Pics SneaselH", ROMX
SneaselHFrontpic:INCBIN "gfx/pokemon/sneasel_h/front.animated.2bpp.lz"
SneaselHBackpic:      INCBIN "gfx/pokemon/sneasel_h/back.2bpp.lz"


SECTION "Pics Budew", ROMX
BudewFrontpic:INCBIN "gfx/pokemon/budew/front.animated.2bpp.lz"
BudewBackpic:         INCBIN "gfx/pokemon/budew/back.2bpp.lz"


SECTION "Pics Regirock", ROMX
RegirockFrontpic:INCBIN "gfx/pokemon/regirock/front.animated.2bpp.lz"
RegirockBackpic:      INCBIN "gfx/pokemon/regirock/back.2bpp.lz"


SECTION "Pics Regice", ROMX
RegiceFrontpic:INCBIN "gfx/pokemon/regice/front.animated.2bpp.lz"
RegiceBackpic:        INCBIN "gfx/pokemon/regice/back.2bpp.lz"


SECTION "Pics Registeel", ROMX
RegisteelFrontpic:INCBIN "gfx/pokemon/registeel/front.animated.2bpp.lz"
RegisteelBackpic:     INCBIN "gfx/pokemon/registeel/back.2bpp.lz"


SECTION "Pics Regieleki", ROMX
RegielekiFrontpic:INCBIN "gfx/pokemon/regieleki/front.animated.2bpp.lz"
RegielekiBackpic:     INCBIN "gfx/pokemon/regieleki/back.2bpp.lz"


SECTION "Pics Regidrago", ROMX
RegidragoFrontpic:INCBIN "gfx/pokemon/regidrago/front.animated.2bpp.lz"
RegidragoBackpic:     INCBIN "gfx/pokemon/regidrago/back.2bpp.lz"


SECTION "Pics Regigigas", ROMX
RegigigasFrontpic:INCBIN "gfx/pokemon/regigigas/front.animated.2bpp.lz"
RegigigasBackpic:     INCBIN "gfx/pokemon/regigigas/back.2bpp.lz"


SECTION "Pics Zweilous", ROMX
ZweilousFrontpic:INCBIN "gfx/pokemon/zweilous/front.animated.2bpp.lz"
ZweilousBackpic:      INCBIN "gfx/pokemon/zweilous/back.2bpp.lz"


SECTION "Pics Deino", ROMX
DeinoFrontpic:INCBIN "gfx/pokemon/deino/front.animated.2bpp.lz"
DeinoBackpic:         INCBIN "gfx/pokemon/deino/back.2bpp.lz"


SECTION "Pics Drakloak", ROMX
DrakloakFrontpic:INCBIN "gfx/pokemon/drakloak/front.animated.2bpp.lz"
DrakloakBackpic:      INCBIN "gfx/pokemon/drakloak/back.2bpp.lz"


SECTION "Pics Dreepy", ROMX
DreepyFrontpic:INCBIN "gfx/pokemon/dreepy/front.animated.2bpp.lz"
DreepyBackpic:        INCBIN "gfx/pokemon/dreepy/back.2bpp.lz"


SECTION "Pics Fraxure", ROMX
FraxureFrontpic:INCBIN "gfx/pokemon/fraxure/front.animated.2bpp.lz"
FraxureBackpic:       INCBIN "gfx/pokemon/fraxure/back.2bpp.lz"


SECTION "Pics Axew", ROMX
AxewFrontpic:INCBIN "gfx/pokemon/axew/front.animated.2bpp.lz"
AxewBackpic:          INCBIN "gfx/pokemon/axew/back.2bpp.lz"


SECTION "Pics Orthworm", ROMX
OrthwormFrontpic:INCBIN "gfx/pokemon/orthworm/front.animated.2bpp.lz"
OrthwormBackpic:      INCBIN "gfx/pokemon/orthworm/back.2bpp.lz"


SECTION "Pics Lampent", ROMX
LampentFrontpic:INCBIN "gfx/pokemon/lampent/front.animated.2bpp.lz"
LampentBackpic:       INCBIN "gfx/pokemon/lampent/back.2bpp.lz"


SECTION "Pics Litwick", ROMX
LitwickFrontpic:INCBIN "gfx/pokemon/litwick/front.animated.2bpp.lz"
LitwickBackpic:       INCBIN "gfx/pokemon/litwick/back.2bpp.lz"


SECTION "Pics Xatu", ROMX
XatuFrontpic:INCBIN "gfx/pokemon/xatu/front.animated.2bpp.lz"
XatuBackpic:          INCBIN "gfx/pokemon/xatu/back.2bpp.lz"


SECTION "Pics Natu", ROMX
NatuFrontpic:INCBIN "gfx/pokemon/natu/front.animated.2bpp.lz"
NatuBackpic:          INCBIN "gfx/pokemon/natu/back.2bpp.lz"


SECTION "Pics Escavalier", ROMX
EscavalierFrontpic:INCBIN "gfx/pokemon/escavalier/front.animated.2bpp.lz"
EscavalierBackpic:    INCBIN "gfx/pokemon/escavalier/back.2bpp.lz"


SECTION "Pics Karrablast", ROMX
KarrablastFrontpic:INCBIN "gfx/pokemon/karrablast/front.animated.2bpp.lz"
KarrablastBackpic:    INCBIN "gfx/pokemon/karrablast/back.2bpp.lz"


SECTION "Pics Accelgor", ROMX
AccelgorFrontpic:INCBIN "gfx/pokemon/accelgor/front.animated.2bpp.lz"
AccelgorBackpic:      INCBIN "gfx/pokemon/accelgor/back.2bpp.lz"


SECTION "Pics Shelmet", ROMX
ShelmetFrontpic:INCBIN "gfx/pokemon/shelmet/front.animated.2bpp.lz"
ShelmetBackpic:       INCBIN "gfx/pokemon/shelmet/back.2bpp.lz"


SECTION "Pics Munchlax", ROMX
MunchlaxFrontpic:INCBIN "gfx/pokemon/munchlax/front.animated.2bpp.lz"
MunchlaxBackpic:      INCBIN "gfx/pokemon/munchlax/back.2bpp.lz"


SECTION "Pics Riolu", ROMX
RioluFrontpic:INCBIN "gfx/pokemon/riolu/front.animated.2bpp.lz"
RioluBackpic:         INCBIN "gfx/pokemon/riolu/back.2bpp.lz"


SECTION "Pics Toxapex", ROMX
ToxapexFrontpic:INCBIN "gfx/pokemon/toxapex/front.animated.2bpp.lz"
ToxapexBackpic:       INCBIN "gfx/pokemon/toxapex/back.2bpp.lz"


SECTION "Pics Mareanie", ROMX
MareanieFrontpic:INCBIN "gfx/pokemon/mareanie/front.animated.2bpp.lz"
MareanieBackpic:      INCBIN "gfx/pokemon/mareanie/back.2bpp.lz"


SECTION "Pics Solosis", ROMX
SolosisFrontpic:INCBIN "gfx/pokemon/solosis/front.animated.2bpp.lz"
SolosisBackpic:       INCBIN "gfx/pokemon/solosis/back.2bpp.lz"


SECTION "Pics Gigalith", ROMX
GigalithFrontpic:INCBIN "gfx/pokemon/gigalith/front.animated.2bpp.lz"
GigalithBackpic:      INCBIN "gfx/pokemon/gigalith/back.2bpp.lz"


SECTION "Pics Boldore", ROMX
BoldoreFrontpic:INCBIN "gfx/pokemon/boldore/front.animated.2bpp.lz"
BoldoreBackpic:       INCBIN "gfx/pokemon/boldore/back.2bpp.lz"


SECTION "Pics Roggenrola", ROMX
RoggenrolaFrontpic:INCBIN "gfx/pokemon/roggenrola/front.animated.2bpp.lz"
RoggenrolaBackpic:    INCBIN "gfx/pokemon/roggenrola/back.2bpp.lz"


SECTION "Pics Happiny", ROMX
HappinyFrontpic:INCBIN "gfx/pokemon/happiny/front.animated.2bpp.lz"
HappinyBackpic:       INCBIN "gfx/pokemon/happiny/back.2bpp.lz"


SECTION "Pics Skiploom", ROMX
SkiploomFrontpic:INCBIN "gfx/pokemon/skiploom/front.animated.2bpp.lz"
SkiploomBackpic:      INCBIN "gfx/pokemon/skiploom/back.2bpp.lz"


SECTION "Pics Hoppip", ROMX
HoppipFrontpic:INCBIN "gfx/pokemon/hoppip/front.animated.2bpp.lz"
HoppipBackpic:        INCBIN "gfx/pokemon/hoppip/back.2bpp.lz"


SECTION "Pics Azurill", ROMX
AzurillFrontpic:INCBIN "gfx/pokemon/azurill/front.animated.2bpp.lz"
AzurillBackpic:       INCBIN "gfx/pokemon/azurill/back.2bpp.lz"


SECTION "Pics Ludicolo", ROMX
LudicoloFrontpic:INCBIN "gfx/pokemon/ludicolo/front.animated.2bpp.lz"
LudicoloBackpic:      INCBIN "gfx/pokemon/ludicolo/back.2bpp.lz"


SECTION "Pics Lombre", ROMX
LombreFrontpic:INCBIN "gfx/pokemon/lombre/front.animated.2bpp.lz"
LombreBackpic:        INCBIN "gfx/pokemon/lombre/back.2bpp.lz"


SECTION "Pics Lotad", ROMX
LotadFrontpic:INCBIN "gfx/pokemon/lotad/front.animated.2bpp.lz"
LotadBackpic:         INCBIN "gfx/pokemon/lotad/back.2bpp.lz"


SECTION "Pics Heliolisk", ROMX
HelioliskFrontpic:INCBIN "gfx/pokemon/heliolisk/front.animated.2bpp.lz"
HelioliskBackpic:     INCBIN "gfx/pokemon/heliolisk/back.2bpp.lz"


SECTION "Pics Helioptile", ROMX
HelioptileFrontpic:INCBIN "gfx/pokemon/helioptile/front.animated.2bpp.lz"
HelioptileBackpic:    INCBIN "gfx/pokemon/helioptile/back.2bpp.lz"


SECTION "Pics Manectric", ROMX
ManectricFrontpic:INCBIN "gfx/pokemon/manectric/front.animated.2bpp.lz"
ManectricBackpic:     INCBIN "gfx/pokemon/manectric/back.2bpp.lz"


SECTION "Pics Electrike", ROMX
ElectrikeFrontpic:INCBIN "gfx/pokemon/electrike/front.animated.2bpp.lz"
ElectrikeBackpic:     INCBIN "gfx/pokemon/electrike/back.2bpp.lz"


SECTION "Pics Luxray", ROMX
LuxrayFrontpic:INCBIN "gfx/pokemon/luxray/front.animated.2bpp.lz"
LuxrayBackpic:        INCBIN "gfx/pokemon/luxray/back.2bpp.lz"


SECTION "Pics Luxio", ROMX
LuxioFrontpic:INCBIN "gfx/pokemon/luxio/front.animated.2bpp.lz"
LuxioBackpic:         INCBIN "gfx/pokemon/luxio/back.2bpp.lz"


SECTION "Pics Shinx", ROMX
ShinxFrontpic:INCBIN "gfx/pokemon/shinx/front.animated.2bpp.lz"
ShinxBackpic:         INCBIN "gfx/pokemon/shinx/back.2bpp.lz"


SECTION "Pics Krookodile", ROMX
KrookodileFrontpic:INCBIN "gfx/pokemon/krookodile/front.animated.2bpp.lz"
KrookodileBackpic:    INCBIN "gfx/pokemon/krookodile/back.2bpp.lz"


SECTION "Pics Krokorok", ROMX
KrokorokFrontpic:INCBIN "gfx/pokemon/krokorok/front.animated.2bpp.lz"
KrokorokBackpic:      INCBIN "gfx/pokemon/krokorok/back.2bpp.lz"


SECTION "Pics Sandile", ROMX
SandileFrontpic:INCBIN "gfx/pokemon/sandile/front.animated.2bpp.lz"
SandileBackpic:       INCBIN "gfx/pokemon/sandile/back.2bpp.lz"


SECTION "Pics Masquerain", ROMX
MasquerainFrontpic:INCBIN "gfx/pokemon/masquerain/front.animated.2bpp.lz"
MasquerainBackpic:    INCBIN "gfx/pokemon/masquerain/back.2bpp.lz"


SECTION "Pics Surskit", ROMX
SurskitFrontpic:INCBIN "gfx/pokemon/surskit/front.animated.2bpp.lz"
SurskitBackpic:       INCBIN "gfx/pokemon/surskit/back.2bpp.lz"


SECTION "Pics Toxicroak", ROMX
ToxicroakFrontpic:INCBIN "gfx/pokemon/toxicroak/front.animated.2bpp.lz"
ToxicroakBackpic:     INCBIN "gfx/pokemon/toxicroak/back.2bpp.lz"


SECTION "Pics Croagunk", ROMX
CroagunkFrontpic:INCBIN "gfx/pokemon/croagunk/front.animated.2bpp.lz"
CroagunkBackpic:      INCBIN "gfx/pokemon/croagunk/back.2bpp.lz"


SECTION "Pics Wailord", ROMX
WailordFrontpic:INCBIN "gfx/pokemon/wailord/front.animated.2bpp.lz"
WailordBackpic:       INCBIN "gfx/pokemon/wailord/back.2bpp.lz"


SECTION "Pics Wailmer", ROMX
WailmerFrontpic:INCBIN "gfx/pokemon/wailmer/front.animated.2bpp.lz"
WailmerBackpic:       INCBIN "gfx/pokemon/wailmer/back.2bpp.lz"


SECTION "Pics Flygon", ROMX
FlygonFrontpic:INCBIN "gfx/pokemon/flygon/front.animated.2bpp.lz"
FlygonBackpic:        INCBIN "gfx/pokemon/flygon/back.2bpp.lz"


SECTION "Pics Vibrava", ROMX
VibravaFrontpic:INCBIN "gfx/pokemon/vibrava/front.animated.2bpp.lz"
VibravaBackpic:       INCBIN "gfx/pokemon/vibrava/back.2bpp.lz"


SECTION "Pics Trapinch", ROMX
TrapinchFrontpic:INCBIN "gfx/pokemon/trapinch/front.animated.2bpp.lz"
TrapinchBackpic:      INCBIN "gfx/pokemon/trapinch/back.2bpp.lz"


SECTION "Pics Hariyama", ROMX
HariyamaFrontpic:INCBIN "gfx/pokemon/hariyama/front.animated.2bpp.lz"
HariyamaBackpic:      INCBIN "gfx/pokemon/hariyama/back.2bpp.lz"


SECTION "Pics Makuhita", ROMX
MakuhitaFrontpic:INCBIN "gfx/pokemon/makuhita/front.animated.2bpp.lz"
MakuhitaBackpic:      INCBIN "gfx/pokemon/makuhita/back.2bpp.lz"


SECTION "Pics Delcatty", ROMX
DelcattyFrontpic:INCBIN "gfx/pokemon/delcatty/front.animated.2bpp.lz"
DelcattyBackpic:      INCBIN "gfx/pokemon/delcatty/back.2bpp.lz"


SECTION "Pics Skitty", ROMX
SkittyFrontpic:INCBIN "gfx/pokemon/skitty/front.animated.2bpp.lz"
SkittyBackpic:        INCBIN "gfx/pokemon/skitty/back.2bpp.lz"


SECTION "Pics Bonsly", ROMX
BonslyFrontpic:INCBIN "gfx/pokemon/bonsly/front.animated.2bpp.lz"
BonslyBackpic:        INCBIN "gfx/pokemon/bonsly/back.2bpp.lz"


SECTION "Pics Eelektrik", ROMX
EelektrikFrontpic:INCBIN "gfx/pokemon/eelektrik/front.animated.2bpp.lz"
EelektrikBackpic:     INCBIN "gfx/pokemon/eelektrik/back.2bpp.lz"


SECTION "Pics Tynamo", ROMX
TynamoFrontpic:INCBIN "gfx/pokemon/tynamo/front.animated.2bpp.lz"
TynamoBackpic:        INCBIN "gfx/pokemon/tynamo/back.2bpp.lz"


SECTION "Pics Clawitzer", ROMX
ClawitzerFrontpic:INCBIN "gfx/pokemon/clawitzer/front.animated.2bpp.lz"
ClawitzerBackpic:     INCBIN "gfx/pokemon/clawitzer/back.2bpp.lz"


SECTION "Pics Clauncher", ROMX
ClauncherFrontpic:INCBIN "gfx/pokemon/clauncher/front.animated.2bpp.lz"
ClauncherBackpic:     INCBIN "gfx/pokemon/clauncher/back.2bpp.lz"


SECTION "Pics Crabrawler", ROMX
CrabrawlerFrontpic:INCBIN "gfx/pokemon/crabrawler/front.animated.2bpp.lz"
CrabrawlerBackpic:    INCBIN "gfx/pokemon/crabrawler/back.2bpp.lz"


SECTION "Pics Grotle", ROMX
GrotleFrontpic:INCBIN "gfx/pokemon/grotle/front.animated.2bpp.lz"
GrotleBackpic:        INCBIN "gfx/pokemon/grotle/back.2bpp.lz"


SECTION "Pics Turtwig", ROMX
TurtwigFrontpic:INCBIN "gfx/pokemon/turtwig/front.animated.2bpp.lz"
TurtwigBackpic:       INCBIN "gfx/pokemon/turtwig/back.2bpp.lz"


SECTION "Pics Empoleon", ROMX
EmpoleonFrontpic:INCBIN "gfx/pokemon/empoleon/front.animated.2bpp.lz"
EmpoleonBackpic:      INCBIN "gfx/pokemon/empoleon/back.2bpp.lz"


SECTION "Pics Prinplup", ROMX
PrinplupFrontpic:INCBIN "gfx/pokemon/prinplup/front.animated.2bpp.lz"
PrinplupBackpic:      INCBIN "gfx/pokemon/prinplup/back.2bpp.lz"


SECTION "Pics Piplup", ROMX
PiplupFrontpic:INCBIN "gfx/pokemon/piplup/front.animated.2bpp.lz"
PiplupBackpic:        INCBIN "gfx/pokemon/piplup/back.2bpp.lz"


SECTION "Pics Infernape", ROMX
InfernapeFrontpic:INCBIN "gfx/pokemon/infernape/front.animated.2bpp.lz"
InfernapeBackpic:     INCBIN "gfx/pokemon/infernape/back.2bpp.lz"


SECTION "Pics Monferno", ROMX
MonfernoFrontpic:INCBIN "gfx/pokemon/monferno/front.animated.2bpp.lz"
MonfernoBackpic:      INCBIN "gfx/pokemon/monferno/back.2bpp.lz"


SECTION "Pics Chimchar", ROMX
ChimcharFrontpic:INCBIN "gfx/pokemon/chimchar/front.animated.2bpp.lz"
ChimcharBackpic:      INCBIN "gfx/pokemon/chimchar/back.2bpp.lz"


SECTION "Pics Loudred", ROMX
LoudredFrontpic:INCBIN "gfx/pokemon/loudred/front.animated.2bpp.lz"
LoudredBackpic:       INCBIN "gfx/pokemon/loudred/back.2bpp.lz"


SECTION "Pics Whismur", ROMX
WhismurFrontpic:INCBIN "gfx/pokemon/whismur/front.animated.2bpp.lz"
WhismurBackpic:       INCBIN "gfx/pokemon/whismur/back.2bpp.lz"


SECTION "Pics Sliggoo", ROMX
SliggooFrontpic:INCBIN "gfx/pokemon/sliggoo/front.animated.2bpp.lz"
SliggooBackpic:       INCBIN "gfx/pokemon/sliggoo/back.2bpp.lz"


SECTION "Pics Goomy", ROMX
GoomyFrontpic:INCBIN "gfx/pokemon/goomy/front.animated.2bpp.lz"
GoomyBackpic:         INCBIN "gfx/pokemon/goomy/back.2bpp.lz"


SECTION "Pics Aurorus", ROMX
AurorusFrontpic:INCBIN "gfx/pokemon/aurorus/front.animated.2bpp.lz"
AurorusBackpic:       INCBIN "gfx/pokemon/aurorus/back.2bpp.lz"


SECTION "Pics Amaura", ROMX
AmauraFrontpic:INCBIN "gfx/pokemon/amaura/front.animated.2bpp.lz"
AmauraBackpic:        INCBIN "gfx/pokemon/amaura/back.2bpp.lz"


SECTION "Pics Pinsir", ROMX
PinsirFrontpic:INCBIN "gfx/pokemon/pinsir/front.animated.2bpp.lz"
PinsirBackpic:        INCBIN "gfx/pokemon/pinsir/back.2bpp.lz"

