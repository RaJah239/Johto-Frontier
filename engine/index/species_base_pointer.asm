GetSpeciesBaseDataPointer::
	ld hl, SpeciesBaseDataTable
	call LoadSpeciesIndirectPointer
	jmp z, SpeciesPointerFailure
	and a
	ret
SpeciesBaseDataTable:
	species_table BASE_DATA_ROM_SIZE
	species_run NUM_POKEMON, BaseData, BASE_DATA_ROM_SIZE
	db 0
