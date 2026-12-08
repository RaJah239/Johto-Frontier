; Global species readers; no translation allocation, WRAM or interrupt masking.
; Call with newfarcall. BC = stable global species word; E = Unown form 1..26
; for form-aware asset readers. Non-Unown species ignore E.
; Output A:HL = far pointer, carry clear; failure A=HL=0, carry set.
; BC/AF/HL clobbered; DE, ROM/WRAM banks, IE and stack preserved.
; Descriptor reader takes HL in this bank, BC word index; Z denotes null.
; Adapted from pokecrystal16 home/indirection.asm at the M0 reference.

INCLUDE "engine/index/species_indirect.asm"

SpeciesPointerFailure:
	ld hl, 0
	xor a
	scf
	ret

; Dereference a far-pointer entry, preserving DE.
SpeciesFarEntry:
	call LoadSpeciesIndirectPointer
	jr z, SpeciesPointerFailure
	push de
	ld d, a
	call GetFarByte
	ld e, a
	inc hl
	ld a, d
	call GetFarWord
	ld a, e
	pop de
	cp $ff
	jr z, SpeciesPointerFailure
	and a
	ret

SpeciesNearEntry:
	call LoadSpeciesIndirectPointer
	jr z, SpeciesPointerFailure
	push af
	call GetFarWord
	pop af
	and a
	ret

INCLUDE "macros/species_tables.asm"

GetSpeciesFrontpicPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jr nz, SpeciesPointerFailure
	ld hl, EggPic
	ld a, BANK(EggPic)
	and a
	ret
.ordinary
	ld hl, SpeciesFrontpicTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jr z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jr nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownFrontpicTable
.lookup
	jr SpeciesFarEntry
SpeciesFrontpicTable:
	species_table 6
	species_run NUM_POKEMON, PokemonPicPointers, 6, 0
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, PokemonPicPointers, 6, 0
	species_fixture_high PokemonPicPointers, 8, PokemonPicPointers, 9, 6, 0
ENDC
	db 0
SpeciesUnownFrontpicTable:
	species_table 6
	species_run NUM_UNOWN, UnownPicPointers, 6, 0
	db 0

GetSpeciesBackpicPointer::
	ld a, b
	cp $ff
	jr z, SpeciesPointerFailure
.ordinary
	ld hl, SpeciesBackpicTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jr_fix z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jr_fix nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownBackpicTable
.lookup
	jr_fix SpeciesFarEntry
SpeciesBackpicTable:
	species_table 6
	species_run NUM_POKEMON, PokemonPicPointers, 6, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, PokemonPicPointers, 6, 3
	species_fixture_high PokemonPicPointers, 8, PokemonPicPointers, 9, 6, 3
ENDC
	db 0
SpeciesUnownBackpicTable:
	species_table 6
	species_run NUM_UNOWN, UnownPicPointers, 6, 3
	db 0

GetSpeciesIconPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggIcon
	ld a, BANK(EggIcon)
	and a
	ret
.ordinary
	ld hl, SpeciesIconTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownIconTable
.lookup
	jmp SpeciesFarEntry
SpeciesIconTable:
	species_table 3
	species_run 253, SpeciesIconEntries, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, SpeciesIconEntries, 3
	species_fixture_high SpeciesIconEntries, 8, SpeciesIconEntries, 9, 3, 0
ENDC
	db 0
SpeciesIconEntries:
	dba QuilavaIcon
	dba TyphlosionIcon
	dba CroconawIcon
	dba FeraligatrIcon
	dba BayleefIcon
	dba MeganiumIcon
	dba TogeticIcon
	dba TogekissIcon
	dba PikachuIcon
	dba RaichuIcon
	dba EeveeIcon
	dba EspeonIcon
	dba FlareonIcon
	dba GlaceonIcon
	dba JolteonIcon
	dba LeafeonIcon
	dba SylveonIcon
	dba UmbreonIcon
	dba VaporeonIcon
	dba KirliaIcon
	dba GardevoirIcon
	dba GalladeIcon
	dba WurmpleIcon
	dba SilcoonIcon
	dba BeautiflyIcon
	dba CascoonIcon
	dba DustoxIcon
	dba BunearyIcon
	dba LopunnyIcon
	dba JoltikIcon
	dba GalvantulaIcon
	dba PidgeottoIcon
	dba PidgeotIcon
	dba SpinarakIcon
	dba AriadosIcon
	dba HoothootIcon
	dba NoctowlIcon
	dba GolbatIcon
	dba CrobatIcon
	dba PhanpyIcon
	dba DonphanIcon
	dba BaltoyIcon
	dba ClaydolIcon
	dba BronzorIcon
	dba BronzongIcon
	dba BellsproutIcon
	dba WeepinbellIcon
	dba VictreebelIcon
	dba FlaaffyIcon
	dba AmpharosIcon
	dba MarillIcon
	dba AzumarillIcon
	dba PoliwhirlIcon
	dba PoliwrathIcon
	dba PolitoedIcon
	dba DrilburIcon
	dba ExcadrillIcon
	dba UrsaringIcon
	dba UrsalunaIcon
	dba UrsalunaBIcon
	dba MawileIcon
	dba DuosionIcon
	dba ReuniclusIcon
	dba HaunterIcon
	dba GengarIcon
	dba SmeargleIcon
	dba CottoneeIcon
	dba WhimsicottIcon
	dba SwabluIcon
	dba AltariaIcon
	dba YanmaIcon
	dba YanmegaIcon
	dba SkorupiIcon
	dba DrapionIcon
	dba WooperIcon
	dba QuagsireIcon
	dba HoundourIcon
	dba HoundoomIcon
	dba MagikarpIcon
	dba GyaradosIcon
	dba FeebasIcon
	dba MiloticIcon
	dba GligarIcon
	dba GliscorIcon
	dba MachokeIcon
	dba MachampIcon
	dba GabiteIcon
	dba GarchompIcon
	dba OnixIcon
	dba SteelixIcon
	dba DoduoIcon
	dba DodrioIcon
	dba PonytaIcon
	dba RapidashIcon
	dba SlowpokeIcon
	dba SlowbroIcon
	dba SlowkingIcon
	dba ShroomishIcon
	dba BreloomIcon
	dba FoongusIcon
	dba AmoongussIcon
	dba VenipedeIcon
	dba WhirlipedeIcon
	dba ScolipedeIcon
	dba LarvestaIcon
	dba VolcaronaIcon
	dba ScytherIcon
	dba ScizorIcon
	dba KleavorIcon
	dba MankeyIcon
	dba PrimeapeIcon
	dba AnnihilapeIcon
	dba DipplinIcon
	dba HydrappleIcon
	dba FerroseedIcon
	dba FerrothornIcon
	dba HeracrossIcon
	dba RoseliaIcon
	dba RoseradeIcon
	dba KadabraIcon
	dba AlakazamIcon
	dba MeowthIcon
	dba PersianIcon
	dba SnubbullIcon
	dba GranbullIcon
	dba DrowzeeIcon
	dba HypnoIcon
	dba MrMimeIcon
	dba VulpixIcon
	dba NinetalesIcon
	dba NinetalesAIcon
	dba IvysaurIcon
	dba VenusaurIcon
	dba SudowoodoIcon
	dba KoffingIcon
	dba WeezingIcon
	dba GrimerIcon
	dba MukIcon
	dba SableyeIcon
	dba CharmeleonIcon
	dba CharizardIcon
	dba MiltankIcon
	dba TaurosIcon
	dba CombuskenIcon
	dba BlazikenIcon
	dba LaprasIcon
	dba ShellderIcon
	dba CloysterIcon
	dba StaryuIcon
	dba StarmieIcon
	dba VikavoltIcon
	dba ElectabuzzIcon
	dba DusclopsIcon
	dba DusknoirIcon
	dba MagnetonIcon
	dba MagnezoneIcon
	dba EelektrossIcon
	dba ShuckleIcon
	dba CorsolaIcon
	dba ChinchouIcon
	dba LanturnIcon
	dba TentacoolIcon
	dba TentacruelIcon
	dba SeadraIcon
	dba KingdraIcon
	dba DhelmiseIcon
	dba DragalgeIcon
	dba ClefairyIcon
	dba ClefableIcon
	dba SolrockIcon
	dba LunatoneIcon
	dba WartortleIcon
	dba BlastoiseIcon
	dba HonchkrowIcon
	dba MarshtompIcon
	dba SwampertIcon
	dba JumpluffIcon
	dba SnoverIcon
	dba AbomasnowIcon
	dba GrovyleIcon
	dba SceptileIcon
	dba DelibirdIcon
	dba JynxIcon
	dba SnoruntIcon
	dba GlalieIcon
	dba FroslassIcon
	dba Piloswine
	dba MamoswineIcon
	dba SneaselIcon
	dba WeavileIcon
	dba SneaslerIcon
	dba CrabominableIcon
	dba DondozoIcon
	dba CyclizarIcon
	dba KrookodileIcon
	dba RhydonIcon
	dba RhyperiorIcon
	dba SkarmoryIcon
	dba TorterraIcon
	dba ChandelureIcon
	dba MimikyuIcon
	dba DugtrioAIcon
	dba LucarioIcon
	dba AggronIcon
	dba AegislashIcon
	dba MisdreavusIcon
	dba MismagiusIcon
	dba ChanseyIcon
	dba BlisseyIcon
	dba MagmortarIcon
	dba PrimarinaIcon
	dba ExploudIcon
	dba SnorlaxIcon
	dba TyrantrumIcon
	dba HaxorusIcon
	dba DragoniteIcon
	dba TyranitarIcon
	dba SalamenceIcon
	dba MetagrossIcon
	dba HydreigonIcon
	dba GoodraIcon
	dba DragapultIcon
	dba BaxcaliburIcon
	dba PorygonIcon
	dba Porygon2Icon
	dba PorygonZIcon
	dba OmanyteIcon
	dba OmastarIcon
	dba LileepIcon
	dba CradilyIcon
	dba AerodactylIcon
	dba DuraludonIcon
	dba RotomIcon
	dba AbsolIcon
	dba GholdengoIcon
	dba VolcanionIcon
	dba DarkraiIcon
	dba MelmetalIcon
	dba ArticunoIcon
	dba ZapdosIcon
	dba MoltresIcon
	dba LugiaIcon
	dba RaikouIcon
	dba EnteiIcon
	dba SuicuneIcon
	dba HoOhIcon
	dba UnownIcon
	dba NownIcon
	dba JirachiIcon
	dba CelebiIcon
	dba DittoIcon
	dba MewIcon
	dba MewtwoIcon
SpeciesUnownIconTable:
	species_table 3
	species_run NUM_UNOWN, SpeciesUnownIconEntries, 3
	db 0
SpeciesUnownIconEntries:
	dba UnownAIcon
	dba UnownBIcon
	dba UnownCIcon
	dba UnownDIcon
	dba UnownEIcon
	dba UnownFIcon
	dba UnownGIcon
	dba UnownHIcon
	dba UnownIIcon
	dba UnownJIcon
	dba UnownKIcon
	dba UnownLIcon
	dba UnownMIcon
	dba UnownNIcon
	dba UnownOIcon
	dba UnownPIcon
	dba UnownQIcon
	dba UnownRIcon
	dba UnownSIcon
	dba UnownTIcon
	dba UnownUIcon
	dba UnownVIcon
	dba UnownWIcon
	dba UnownXIcon
	dba UnownYIcon
	dba UnownZIcon
GetSpeciesMiniPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggMini
	ld a, BANK(EggMini)
	and a
	ret
.ordinary
	ld hl, SpeciesMiniTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownMiniTable
.lookup
	jmp SpeciesFarEntry
SpeciesMiniTable:
	species_table 3
	species_run NUM_POKEMON, MiniIconPointers, 3, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, MiniIconPointers, 3, 3
	species_fixture_high MiniIconPointers, 8, MiniIconPointers, 9, 3, 3
ENDC
	db 0
SpeciesUnownMiniTable:
	species_table 3
	species_run NUM_UNOWN, MiniUnownPointers, 3, 0
	db 0

GetSpeciesMiniMaskPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggMiniMask
	ld a, BANK(EggMiniMask)
	and a
	ret
.ordinary
	ld hl, SpeciesMiniMaskTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownMiniMaskTable
.lookup
	jmp SpeciesFarEntry
SpeciesMiniMaskTable:
	species_table 3
	species_run NUM_POKEMON, MiniMaskPointers, 3, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, MiniMaskPointers, 3, 3
	species_fixture_high MiniMaskPointers, 8, MiniMaskPointers, 9, 3, 3
ENDC
	db 0
SpeciesUnownMiniMaskTable:
	species_table 3
	species_run NUM_UNOWN, MiniUnownMaskPointers, 3, 0
	db 0

GetSpeciesAnimationPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggAnimation
	ld a, BANK(EggAnimation)
	and a
	ret
.ordinary
	ld hl, SpeciesAnimationTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownAnimationTable
.lookup
	jmp SpeciesNearEntry
SpeciesAnimationTable:
	species_table 2
	species_run NUM_POKEMON, AnimationPointers, 2, 0
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, AnimationPointers, 2, 0
	species_fixture_high AnimationPointers, 8, AnimationPointers, 9, 2, 0
ENDC
	db 0
SpeciesUnownAnimationTable:
	species_table 2
	species_run NUM_UNOWN, UnownAnimationPointers, 2, 0
	db 0

GetSpeciesIdleAnimationPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggAnimationIdle
	ld a, BANK(EggAnimationIdle)
	and a
	ret
.ordinary
	ld hl, SpeciesIdleAnimationTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownIdleAnimationTable
.lookup
	jmp SpeciesNearEntry
SpeciesIdleAnimationTable:
	species_table 2
	species_run NUM_POKEMON, AnimationIdlePointers, 2, 0
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, AnimationIdlePointers, 2, 0
	species_fixture_high AnimationIdlePointers, 8, AnimationIdlePointers, 9, 2, 0
ENDC
	db 0
SpeciesUnownIdleAnimationTable:
	species_table 2
	species_run NUM_UNOWN, UnownAnimationIdlePointers, 2, 0
	db 0

GetSpeciesFramesPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggFrames
	ld a, BANK(EggFrames)
	and a
	ret
.ordinary
	ld hl, SpeciesFramesTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownFramesTable
.lookup
	jmp SpeciesFarEntry
SpeciesFramesTable:
	species_table 3
	species_run 253, SpeciesFramesEntries, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, SpeciesFramesEntries, 3
	species_fixture_high SpeciesFramesEntries, 8, SpeciesFramesEntries, 9, 3, 0
ENDC
	db 0
SpeciesFramesEntries:
	dba QuilavaFrames
	dba TyphlosionFrames
	dba CroconawFrames
	dba FeraligatrFrames
	dba BayleefFrames
	dba MeganiumFrames
	dba TogeticFrames
	dba TogekissFrames
	dba PikachuFrames
	dba RaichuFrames
	dba EeveeFrames
	dba EspeonFrames
	dba FlareonFrames
	dba GlaceonFrames
	dba JolteonFrames
	dba LeafeonFrames
	dba SylveonFrames
	dba UmbreonFrames
	dba VaporeonFrames
	dba KirliaFrames
	dba GardevoirFrames
	dba GalladeFrames
	dba WurmpleFrames
	dba SilcoonFrames
	dba BeautiflyFrames
	dba CascoonFrames
	dba DustoxFrames
	dba BunearyFrames
	dba LopunnyFrames
	dba JoltikFrames
	dba GalvantulaFrames
	dba PidgeottoFrames
	dba PidgeotFrames
	dba SpinarakFrames
	dba AriadosFrames
	dba HoothootFrames
	dba NoctowlFrames
	dba GolbatFrames
	dba CrobatFrames
	dba PhanpyFrames
	dba DonphanFrames
	dba BaltoyFrames
	dba ClaydolFrames
	dba BronzorFrames
	dba BronzongFrames
	dba BellsproutFrames
	dba WeepinbellFrames
	dba VictreebelFrames
	dba FlaaffyFrames
	dba AmpharosFrames
	dba MarillFrames
	dba AzumarillFrames
	dba PoliwhirlFrames
	dba PoliwrathFrames
	dba PolitoedFrames
	dba DrilburFrames
	dba ExcadrillFrames
	dba UrsaringFrames
	dba UrsalunaFrames
	dba UrsalunaBFrames
	dba MawileFrames
	dba DuosionFrames
	dba ReuniclusFrames
	dba HaunterFrames
	dba GengarFrames
	dba SmeargleFrames
	dba CottoneeFrames
	dba WhimsicottFrames
	dba SwabluFrames
	dba AltariaFrames
	dba YanmaFrames
	dba YanmegaFrames
	dba SkorupiFrames
	dba DrapionFrames
	dba WooperFrames
	dba QuagsireFrames
	dba HoundourFrames
	dba HoundoomFrames
	dba MagikarpFrames
	dba GyaradosFrames
	dba FeebasFrames
	dba MiloticFrames
	dba GligarFrames
	dba GliscorFrames
	dba MachokeFrames
	dba MachampFrames
	dba GabiteFrames
	dba GarchompFrames
	dba OnixFrames
	dba SteelixFrames
	dba DoduoFrames
	dba DodrioFrames
	dba PonytaFrames
	dba RapidashFrames
	dba SlowpokeFrames
	dba SlowbroFrames
	dba SlowkingFrames
	dba ShroomishFrames
	dba BreloomFrames
	dba FoongusFrames
	dba AmoongussFrames
	dba VenipedeFrames
	dba WhirlipedeFrames
	dba ScolipedeFrames
	dba LarvestaFrames
	dba VolcaronaFrames
	dba ScytherFrames
	dba ScizorFrames
	dba KleavorFrames
	dba MankeyFrames
	dba PrimeapeFrames
	dba AnnihilapeFrames
	dba DipplinFrames
	dba HydrappleFrames
	dba FerroseedFrames
	dba FerrothornFrames
	dba HeracrossFrames
	dba RoseliaFrames
	dba RoseradeFrames
	dba KadabraFrames
	dba AlakazamFrames
	dba MeowthFrames
	dba PersianFrames
	dba SnubbullFrames
	dba GranbullFrames
	dba DrowzeeFrames
	dba HypnoFrames
	dba MrMimeFrames
	dba VulpixFrames
	dba NinetalesFrames
	dba NinetalesAFrames
	dba IvysaurFrames
	dba VenusaurFrames
	dba SudowoodoFrames
	dba KoffingFrames
	dba WeezingFrames
	dba GrimerFrames
	dba MukFrames
	dba SableyeFrames
	dba CharmeleonFrames
	dba CharizardFrames
	dba MiltankFrames
	dba TaurosFrames
	dba CombuskenFrames
	dba BlazikenFrames
	dba LaprasFrames
	dba ShellderFrames
	dba CloysterFrames
	dba StaryuFrames
	dba StarmieFrames
	dba VikavoltFrames
	dba ElectabuzzFrames
	dba DusclopsFrames
	dba DusknoirFrames
	dba MagnetonFrames
	dba MagnezoneFrames
	dba EelektrossFrames
	dba ShuckleFrames
	dba CorsolaFrames
	dba ChinchouFrames
	dba LanturnFrames
	dba TentacoolFrames
	dba TentacruelFrames
	dba SeadraFrames
	dba KingdraFrames
	dba DhelmiseFrames
	dba DragalgeFrames
	dba ClefairyFrames
	dba ClefableFrames
	dba SolrockFrames
	dba LunatoneFrames
	dba WartortleFrames
	dba BlastoiseFrames
	dba HonchkrowFrames
	dba MarshtompFrames
	dba SwampertFrames
	dba JumpluffFrames
	dba SnoverFrames
	dba AbomasnowFrames
	dba GrovyleFrames
	dba SceptileFrames
	dba DelibirdFrames
	dba JynxFrames
	dba SnoruntFrames
	dba GlalieFrames
	dba FroslassFrames
	dba PiloswineFrames
	dba MamoswineFrames
	dba SneaselFrames
	dba WeavileFrames
	dba SneaslerFrames
	dba CrabominableFrames
	dba DondozoFrames
	dba CyclizarFrames
	dba KrookodileFrames
	dba RhydonFrames
	dba RhyperiorFrames
	dba SkarmoryFrames
	dba TorterraFrames
	dba ChandelureFrames
	dba MimikyuFrames
	dba DugtrioAFrames
	dba LucarioFrames
	dba AggronFrames
	dba AegislashFrames
	dba MisdreavusFrames
	dba MismagiusFrames
	dba ChanseyFrames
	dba BlisseyFrames
	dba MagmortarFrames
	dba PrimarinaFrames
	dba ExploudFrames
	dba SnorlaxFrames
	dba TyrantrumFrames
	dba HaxorusFrames
	dba DragoniteFrames
	dba TyranitarFrames
	dba SalamenceFrames
	dba MetagrossFrames
	dba HydreigonFrames
	dba GoodraFrames
	dba DragapultFrames
	dba BaxcaliburFrames
	dba PorygonFrames
	dba Porygon2Frames
	dba PorygonZFrames
	dba OmanyteFrames
	dba OmastarFrames
	dba LileepFrames
	dba CradilyFrames
	dba AerodactylFrames
	dba DuraludonFrames
	dba RotomFrames
	dba AbsolFrames
	dba GholdengoFrames
	dba VolcanionFrames
	dba DarkraiFrames
	dba MelmetalFrames
	dba ArticunoFrames
	dba ZapdosFrames
	dba MoltresFrames
	dba LugiaFrames
	dba RaikouFrames
	dba EnteiFrames
	dba SuicuneFrames
	dba HoOhFrames
	dba UnownFrames
	dba NownFrames
	dba JirachiFrames
	dba CelebiFrames
	dba DittoFrames
	dba MewFrames
	dba MewtwoFrames
SpeciesUnownFramesTable:
	species_table 3
	species_run NUM_UNOWN, SpeciesUnownFramesEntries, 3
	db 0
SpeciesUnownFramesEntries:
	dba UnownAFrames
	dba UnownBFrames
	dba UnownCFrames
	dba UnownDFrames
	dba UnownEFrames
	dba UnownFFrames
	dba UnownGFrames
	dba UnownHFrames
	dba UnownIFrames
	dba UnownJFrames
	dba UnownKFrames
	dba UnownLFrames
	dba UnownMFrames
	dba UnownNFrames
	dba UnownOFrames
	dba UnownPFrames
	dba UnownQFrames
	dba UnownRFrames
	dba UnownSFrames
	dba UnownTFrames
	dba UnownUFrames
	dba UnownVFrames
	dba UnownWFrames
	dba UnownXFrames
	dba UnownYFrames
	dba UnownZFrames
GetSpeciesBitmaskPointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, EggBitmasks
	ld a, BANK(EggBitmasks)
	and a
	ret
.ordinary
	ld hl, SpeciesBitmaskTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownBitmaskTable
.lookup
	jmp SpeciesNearEntry
SpeciesBitmaskTable:
	species_table 2
	species_run NUM_POKEMON, BitmasksPointers, 2, 0
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, BitmasksPointers, 2, 0
	species_fixture_high BitmasksPointers, 8, BitmasksPointers, 9, 2, 0
ENDC
	db 0
SpeciesUnownBitmaskTable:
	species_table 2
	species_run NUM_UNOWN, UnownBitmasksPointers, 2, 0
	db 0

GetSpeciesFollowerPointer::
	ld a, b
	cp $ff
	jmp z, SpeciesPointerFailure
.ordinary
	ld hl, SpeciesFollowerTable
	ld a, b
	and a
	jr nz, .lookup
	ld a, c
	cp UNOWN
	jr nz, .lookup
	ld a, e
	and a
	jmp z, SpeciesPointerFailure
	cp NUM_UNOWN + 1
	jmp nc, SpeciesPointerFailure
	ld c, a
	ld hl, SpeciesUnownFollowerTable
.lookup
	jmp SpeciesFarEntry
SpeciesFollowerTable:
	species_table 3
	species_run NUM_POKEMON, FollowerGraphics, 3, 0
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, FollowerGraphics, 3, 0
	species_fixture_high FollowerGraphics, 8, FollowerGraphics, 9, 3, 0
ENDC
	db 0
SpeciesUnownFollowerTable:
	species_table 3
	species_run NUM_UNOWN, UnownFollowerGraphics, 3, 0
	db 0

INCLUDE "engine/index/species_base_pointer.asm"

GetSpeciesNamePointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, PokemonNames + (EGG - 1) * (MON_NAME_LENGTH - 1)
	ld a, BANK(PokemonNames)
	and a
	ret
.ordinary
	ld hl, SpeciesNameTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesNameTable:
	species_table MON_NAME_LENGTH - 1
	species_run NUM_POKEMON, PokemonNames, MON_NAME_LENGTH - 1
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, FixtureNames, MON_NAME_LENGTH - 1
	species_fixture_high FixtureNames, 8, FixtureNames, 9, MON_NAME_LENGTH - 1, 0
ENDC
	db 0
GetSpeciesCryPointer::
	ld hl, SpeciesCryTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesCryTable:
	species_table MON_CRY_LENGTH
	species_run NUM_POKEMON, PokemonCries, MON_CRY_LENGTH
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, FixtureCries, MON_CRY_LENGTH
	species_fixture_high FixtureCries, 8, FixtureCries, 9, MON_CRY_LENGTH, 0
ENDC
	db 0
GetSpeciesPalettePointer::
	ld a, b
	cp $ff
	jr nz, .ordinary
	ld a, c
	cp $fe
	jmp nz, SpeciesPointerFailure
	ld hl, PokemonPalettes + EGG * 8
	ld a, BANK(PokemonPalettes)
	and a
	ret
.ordinary
	ld hl, SpeciesPaletteTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesPaletteTable:
	species_table 8
	species_run NUM_POKEMON, PokemonPalettes, 8, 8
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, PokemonPalettes, 8, 8
	species_fixture_high PokemonPalettes, 8, PokemonPalettes, 9, 8, 8
ENDC
	db 0
GetSpeciesFootprintPointer::
	ld hl, SpeciesFootprintTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesFootprintTable:
	species_table 32
	species_run NUM_POKEMON, Footprints, 32
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, Footprints, 32
	species_fixture_high Footprints, 8, Footprints, 9, 32, 0
ENDC
	db 0

IF DEF(DYNAMIC_SPECIES)
; Dynamic-build readers for tables the release reads by static index.
GetSpeciesIconPalPointer::
	ld hl, SpeciesIconPalTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesIconPalTable:
	species_table 1
	species_run NUM_POKEMON, MonMenuIconPals, 1
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, MonMenuIconPals, 1
	species_fixture_high MonMenuIconPals, 8, MonMenuIconPals, 9, 1, 0
ENDC
	db 0
GetSpeciesDexEntryPointer::
	ld hl, SpeciesDexEntryTable
	jmp SpeciesFarEntry
SpeciesDexEntryTable:
	species_table 3
	species_run NUM_POKEMON, PokedexDataPointerTable, 3
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, PokedexDataPointerTable, 3
	species_fixture_high PokedexDataPointerTable, 8, PokedexDataPointerTable, 9, 3, 0
ENDC
	db 0
GetSpeciesEvosAttacksPointer::
	ld hl, SpeciesEvosAttacksTable
	jmp SpeciesNearEntry
SpeciesEvosAttacksTable:
	species_table 2
	species_run NUM_POKEMON, EvosAttacksPointers, 2
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, EvosAttacksPointers, 2
	species_fixture_high FixtureEvosPointers, 1, FixtureEvosPointers, 2, 2, 0
ENDC
	db 0
GetSpeciesEggMovePointer::
	ld hl, SpeciesEggMoveTable
	jmp SpeciesNearEntry
SpeciesEggMoveTable:
	species_table 2
	species_run NUM_POKEMON, EggMovePointers, 2
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so they have complete assets
	species_run 7, EggMovePointers, 2
	species_fixture_high EggMovePointers, 8, EggMovePointers, 9, 2, 0
ENDC
	db 0
ENDC
