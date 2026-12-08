; Species lists (abilities, AI, battle rules) are byte arrays of static IDs.
; A species with a stable word above NUM_POKEMON joins a list through this
; table instead, so its identity is never mapped onto a static species.
; Entry: db bank, dw list, dw word list (words, 0-terminated). $ff ends it.
; The production roster has no such species: the table is empty there.

MACRO extended_list
	db BANK(\1)
	dw \1
	dw \2
ENDM

ExtendedSpeciesLists::
IF DEF(SPECIES_FIXTURES)
	; Disposable fixtures: words 256 and 331 get Sturdy and Rough Skin, 257
	; (low byte 1, like static Bulbasaur) and 512 (low byte 0) do not.
	extended_list SturdyPokemon, FixtureSturdyWords
	extended_list SturdyPokemon_AI, FixtureSturdyWords
	extended_list RoughSkinPokemon, FixtureSturdyWords
	extended_list RoughSkinPokemon_AI, FixtureSturdyWords
	extended_list LevitatePokemon, FixtureLevitateWords
	extended_list StayInPokemon_AI, FixtureStayInWords
	extended_list GroundedPokemon, FixtureGroundedWords
	extended_list GroundedPokemon_AI, FixtureGroundedWords
ENDC
	db $ff

IF DEF(SPECIES_FIXTURES)
FixtureSturdyWords:
	dw 256, 331, 0
FixtureLevitateWords:
	dw 512, 0
FixtureStayInWords:
	dw 331, 0
FixtureGroundedWords:
	dw 256, 0
ENDC
