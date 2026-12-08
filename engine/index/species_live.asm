; Disposable dynamic-species build only (DYNAMIC_SPECIES). A live species byte
; is a runtime handle (1..MON_TABLE_ENTRIES) or the fixed EGG marker. These
; adapters resolve it to its stable global word and use the M3a word readers.
; Resolution never allocates. It masks IE for the table read only and leaves
; IF and IME untouched. Failure: carry set, BC = 0.

; A = live species byte -> BC = global word ($fffe for Egg). Preserves DE/HL.
SpeciesLiveWord::
	cp EGG
	jr z, .egg
	and a
	jr z, .fail_plain
	push de
	push hl
	ld e, a
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	ld a, e
	newfarcall GetPokemonIndexFromID
	jr c, .fail
	ld b, h
	ld c, l
	pop af
	ldh [rIE], a
	pop hl
	pop de
	and a
	ret
.fail
	pop af
	ldh [rIE], a
	pop hl
	pop de
.fail_plain
	ld bc, 0
	scf
	ret
.egg
	ld bc, $fffe
	and a
	ret

; Same contract as home GetBaseData: wCurSpecies -> wCurBaseData.
DynGetBaseData::
	push hl
	push de
	push bc
	ld a, [wCurSpecies]
	cp EGG
	jr z, .egg
	call SpeciesLiveWord
	jr c, .bad
	newfarcall GetSpeciesBaseDataPointer
	jr c, .bad
	ld de, wCurBaseData + 1
	ld bc, BASE_DATA_ROM_SIZE
	call FarCopyBytes
	jr .end
.bad
	; Unavailable identity: an empty record, never stale data.
	ld hl, wCurBaseData + 1
	ld bc, BASE_DATA_ROM_SIZE
	xor a
	call ByteFill
	jr .end
.egg
	ld a, $55 ; 5x5
	ld [wBasePicSize], a
.end
	ld a, [wCurSpecies]
	ld [wBaseDexNo], a
	jmp PopBCDEHL

; Same contract as home GetPokemonName: wNamedObjectIndex -> wStringBuffer1,
; DE = wStringBuffer1, HL preserved.
DynGetPokemonName::
	push hl
	ld a, [wNamedObjectIndex]
	call SpeciesLiveWord
	jr c, .bad
	newfarcall GetSpeciesNamePointer
	jr c, .bad
	ld de, wStringBuffer1
	ld bc, MON_NAME_LENGTH - 1
	call FarCopyBytes
	jr .end
.bad
	ld hl, wStringBuffer1
	ld bc, MON_NAME_LENGTH - 1
	ld a, "?"
	call ByteFill
.end
	ld hl, wStringBuffer1 + MON_NAME_LENGTH - 1
	ld [hl], "@"
	ld de, wStringBuffer1
	pop hl
	ret

; Cry token = byte offset from PokemonCries. PlayCry and LoadCry add it once
; in this build, so a record outside the dense run is reachable too. The
; fixture cries sit in the same bank directly after the ordinary table.
DynGetCryIndex::
	call SpeciesLiveWord
	ret c
	newfarcall GetSpeciesCryPointer
	ret c
	ld a, l
	sub LOW(PokemonCries)
	ld c, a
	ld a, h
	sbc HIGH(PokemonCries)
	ld b, a
	and a
	ret

; B = bank, HL = pointer to the compressed front picture of wCurPartySpecies
; (Unown form wUnownLetter). DE preserved. An unavailable identity draws the
; egg picture, never stale or arbitrary data.
DynGetFrontpicPointer::
	push de
	ld a, [wCurPartySpecies]
	call SpeciesLiveWord
	jr c, .egg
	ld a, [wUnownLetter]
	ld e, a
	newfarcall GetSpeciesFrontpicPointer
	jr nc, .done
.egg
	ld hl, EggPic
	ld a, BANK(EggPic)
.done
	ld b, a
	pop de
	ret

; In: B = live species byte, C = Unown letter (read by the caller before it
; switched WRAM bank). Out: A = bank, HL = pointer to the compressed back
; picture. DE preserved.
DynGetBackpicPointer::
	push de
	ld e, c
	ld a, b
	call SpeciesLiveWord
	jr c, .egg
	newfarcall GetSpeciesBackpicPointer
	jr nc, .done
.egg
	ld hl, EggPic
	ld a, BANK(EggPic)
.done
	pop de
	ret
