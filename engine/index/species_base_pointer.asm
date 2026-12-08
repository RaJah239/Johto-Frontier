GetSpeciesBaseDataPointer::
	ld hl, SpeciesBaseDataTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesBaseDataTable:
	species_table BASE_DATA_ROM_SIZE
	species_run NUM_POKEMON, BaseData, BASE_DATA_ROM_SIZE
IF DEF(SPECIES_FIXTURES)
	; Fixture: words 254..260 reuse records 1..7 so installed identities
	; above 255 exist in the disposable build. Other tables reject them.
	species_run 7, BaseData, BASE_DATA_ROM_SIZE
	species_fixture_high BaseData, 8, BaseData, 9, BASE_DATA_ROM_SIZE, 0
ENDC
	db 0
