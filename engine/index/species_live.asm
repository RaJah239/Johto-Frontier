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
	cp MON_TABLE_ENTRIES + 1
	jr nc, .fail_plain
	; Direct read of the frozen binding: no allocation, so none of the
	; index_api bookkeeping (guard, farcall, cache ring) is needed. IE stays
	; masked while the table bank is selected, as the LCD handler assumes bank 5.
	push de
	push hl
	ld e, a
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wIndexActiveTables)
	ldh [rSVBK], a
	assert wIndexCollectionGuard == wIndexActiveTables + 1
	ld hl, wIndexActiveTables
	ld a, [hli]
	cp INDEX_TABLES_READY
	jr nz, .fail
	ld a, [hl]
	and a
	jr nz, .fail
	assert MON_TABLE_ENTRIES <= 127
	assert HIGH(wPokemonIndexTableEntries) == HIGH(wPokemonIndexTableEntriesEnd - 1)
	ld a, e
	dec a
	add a
	add LOW(wPokemonIndexTableEntries)
	ld l, a
	ld h, HIGH(wPokemonIndexTableEntries)
	ld a, [hli]
	ld c, a
	ld b, [hl]
	or b
	jr z, .fail ; unbound or freed
	pop af
	ldh [rSVBK], a
	ld a, d
	ldh [rIE], a
	pop hl
	pop de
	and a
	ret
.fail
	pop af
	ldh [rSVBK], a
	ld a, d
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

; In: A = live species byte. Out: A = packed icon palette byte (normal in the
; high nibble, shiny in the low), carry set when unavailable. BC/DE/HL preserved.
DynGetIconPalByte::
	push bc
	push de
	push hl
	call SpeciesLiveWord
	jr c, .fail
	newfarcall GetSpeciesIconPalPointer
	jr c, .fail
	call GetFarByte
	pop hl
	pop de
	pop bc
	and a
	ret
.fail
	pop hl
	pop de
	pop bc
	xor a
	scf
	ret

; In: A = live species byte. Out: HL = palette entry (4 bytes normal, 4 shiny;
; an override slot when one exists), A = the species byte. DE preserved.
DynGetMonPalettePointer::
	push de
	push af
	call SpeciesLiveWord
	jr nc, .have
	ld bc, $fffe
.have
	push bc
	newfarcall GetSpeciesPalettePointer
	pop bc
	push hl
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMonPalOverrideSlots)
	ldh [rSVBK], a
	newfarcall MonPalEdit_IndexEntryPtr
	jr c, .none
	inc hl ; persistent species key
	inc hl ; variant flags
	pop af
	ldh [rSVBK], a
	pop bc ; discard the ROM pointer
	pop af
	pop de
	ret
.none
	pop af
	ldh [rSVBK], a
	pop hl
	pop af
	pop de
	ret

; cp_species backend. In: A = live species byte, L = constant. Out: flags of
; cp (word vs constant). A/BC/DE preserved; HL clobbered.
DynCpSpecies::
	push bc
	push de
	push af
	ld d, l
	call SpeciesLiveWord
	ld e, 0 ; neither equal nor less
	jr c, .store
	ld a, b
	and a
	jr nz, .store
	ld a, c
	cp d
	push af
	pop de ; E = flags
.store
	ld hl, sp + 0
	ld [hl], e ; patch the saved F
	pop af
	pop de
	pop bc
	ret

; In: A = live species byte. Out: B = bank, DE = pointer, C = 8 tiles, like
; GetMiniEntry. HL clobbered. An unavailable identity gets the egg mini.
DynGetMiniGfx::
	call SpeciesLiveWord
	jr c, .egg
	ld e, 1 ; a form-less lookup of Unown uses the first form
	newfarcall GetSpeciesMiniPointer
	jr nc, .got
.egg
	ld hl, EggMini
	ld a, BANK(EggMini)
.got
	ld b, a
	ld d, h
	ld e, l
	ld c, 8
	ret

; Same, for the mask; an Unown uses wUnownLetter.
DynGetMiniMaskGfx::
	call SpeciesLiveWord
	jr c, .egg
	ld a, [wUnownLetter]
	ld e, a
	newfarcall GetSpeciesMiniMaskPointer
	jr nc, .got
.egg
	ld bc, $fffe
	ld e, 0
	newfarcall GetSpeciesMiniMaskPointer
	jr nc, .got
	ld hl, EggMini
	ld a, BANK(EggMini)
.got
	ld b, a
	ld d, h
	ld e, l
	ld c, 8
	ret

; Overworld icon: A = live species byte (Unown: wUnownLetter, else form 1).
; Out: DE = pointer, B = bank, C = 8 tiles. HL clobbered.
DynLoadOverworldIcon::
	call SpeciesLiveWord
	jr c, .egg
	ld a, [wUnownLetter]
	and a
	jr nz, .letter
	inc a
.letter
	ld e, a
	newfarcall GetSpeciesIconPointer
	jr nc, .got
.egg
	ld hl, EggIcon
	ld a, BANK(EggIcon)
.got
	ld b, a
	ld d, h
	ld e, l
	ld c, 8
	ret

; Pokemon picture animation pointers, resolved from wPokeAnimSpecies. An
; unavailable identity falls back to the egg data, as the Egg branch does.
; \1 reader, \2 egg data, \3 bank var, \4 addr var
MACRO dyn_poke_anim_body
	ld a, [wPokeAnimSpecies]
	call SpeciesLiveWord
	jr c, .egg\@
	ld a, [wPokeAnimUnownLetter]
	ld e, a
	newfarcall \1
	jr nc, .got\@
.egg\@
	ld hl, \2
	ld a, BANK(\2)
.got\@
	ld [\3], a
	ld a, l
	ld [\4], a
	ld a, h
	ld [\4 + 1], a
	ret
ENDM

DynGetMonAnimPointer::
	ld a, [wPokeAnimIdleFlag]
	and a
	jr nz, DynGetMonIdleAnimPointer
	dyn_poke_anim_body GetSpeciesAnimationPointer, EggAnimation, wPokeAnimPointerBank, wPokeAnimPointerAddr
DynGetMonIdleAnimPointer:
	dyn_poke_anim_body GetSpeciesIdleAnimationPointer, EggAnimationIdle, wPokeAnimPointerBank, wPokeAnimPointerAddr
DynGetMonFramesPointer::
	dyn_poke_anim_body GetSpeciesFramesPointer, EggFrames, wPokeAnimFramesBank, wPokeAnimFramesAddr
DynGetMonBitmaskPointer::
	dyn_poke_anim_body GetSpeciesBitmaskPointer, EggBitmasks, wPokeAnimBitmaskBank, wPokeAnimBitmaskAddr

; In: A = live species byte. Out: DE = footprint (4 tiles of 1bpp), B = bank.
; An unavailable identity yields the first footprint, never stale data.
DynGetFootprint::
	call SpeciesLiveWord
	jr c, .first
	newfarcall GetSpeciesFootprintPointer
	jr nc, .got
.first
	ld hl, Footprints
	ld a, BANK(Footprints)
.got
	ld b, a
	ld d, h
	ld e, l
	ret

; In: A = live species byte. Out: HL = near pointer into the Evolutions and
; Attacks bank; carry set (HL = 0) when unavailable. BC/DE preserved.
DynGetEvosAttacks::
	push bc
	push de
	call SpeciesLiveWord
	jr c, .fail
	newfarcall GetSpeciesEvosAttacksPointer
	jr c, .fail
	pop de
	pop bc
	and a
	ret
.fail
	pop de
	pop bc
	ld hl, DynEmptyEvosAttacks
	scf
	ret

; Same for the egg move list; HL points into the EggMovePointers bank.
DynGetEggMoves::
	push bc
	push de
	call SpeciesLiveWord
	jr c, .fail
	newfarcall GetSpeciesEggMovePointer
	jr c, .fail
	pop de
	pop bc
	and a
	ret
.fail
	pop de
	pop bc
	ld hl, NoEggMoves
	scf
	ret

; Pokedex entry: A = live species byte -> B = bank, DE = pointer (carry on
; failure, BC = DE = 0). HL preserved.
DynGetDexEntry::
	push hl
	call SpeciesLiveWord
	jr c, .fail
	newfarcall GetSpeciesDexEntryPointer
	jr c, .fail
	ld b, a
	ld d, h
	ld e, l
	pop hl
	and a
	ret
.fail
	pop hl
	ld bc, 0
	ld d, b
	ld e, b
	scf
	ret

; A = live species byte -> A = static ID (the word, when ordinary); EGG stays
; EGG. Carry and A = 0 when unresolved or not a static ID. BC/DE/HL preserved.
DynLiveToStatic::
	cp EGG
	ret z
	push bc
	call SpeciesLiveWord ; preserves DE/HL
	jr c, .fail
	ld a, b
	and a
	jr nz, .fail
	ld a, c
	cp NUM_POKEMON + 1
	jr nc, .fail
	pop bc
	and a
	ret
.fail
	pop bc
	xor a
	scf
	ret

; A = static species ID, B = SPECIES_OWNER_*. -> A = live byte. EGG and 0 pass
; through. Carry and A = 0 when the ID is not ordinary or no slot can be found
; even after one collection for the owner. BC/DE/HL preserved except B/C
; (the macro saves BC).
DynStaticToLive::
	cp EGG
	ret z
	and a
	ret z
	push hl
	ld l, a
	ld h, 0
	call DynAcquireWord
	pop hl
	ret

; In: B = owner, HL = ordinary stable word. Out: A = handle, HL = the
; word, nc; carry and A = 0 on failure. DE preserved. Retries once after a
; collection for that owner and builds the tables on first use.
DynAcquireWord::
	push de
	push hl ; the word survives a failed attempt, which zeroes HL
	ld c, 2 ; attempts: acquire, collect, acquire
	ldh a, [rIE]
	ld d, a
	xor a
	ldh [rIE], a
.retry
	pop hl
	push hl
	ld a, b
	newfarcall TryAcquireSpeciesHandle
	jr nc, .done
	jr z, .rejected ; not merely full
	dec c
	jr z, .fail
	ld a, b
	newfarcall CollectSpeciesForOwner
	jr .retry
.rejected
	; The tables are reset with the rest of WRAM and never initialised on
	; boot: build them on first use, then retry the same attempt.
	ldh a, [rSVBK]
	ld e, a
	ld a, BANK(wIndexActiveTables)
	ldh [rSVBK], a
	ld a, [wIndexActiveTables]
	cp INDEX_TABLES_READY
	ld a, e
	ldh [rSVBK], a
	jr z, .fail
	xor a
	newfarcall InitIndexTables
	jr nc, .retry
.fail
	xor a
	scf
.done
	ld e, a
	ld a, d
	ldh [rIE], a
	ld a, e
	pop hl ; the word
	pop de
	ret

; In: B = owner, HL = stable word. Acquire and pin. Out: A = handle, nc.
; Pins are released together by DynClearPins; the caller owns every pin.
DynWordToLivePinned::
	push de
	ldh a, [rIE]
	push af
	xor a
	ldh [rIE], a
	call DynAcquireWord
	jr c, .out
	newfarcall PinSpeciesHandle
.out
	ld b, a
	sbc a
	ld c, a
	pop af
	ldh [rIE], a
	ld a, c
	add a
	ld a, b
	pop de
	ret

; Nc when no pin is held. Registers other than A and carry preserved.
DynPinsFree::
	push de
	push hl
	push bc
	ldh a, [rIE]
	ld b, a
	xor a
	ldh [rIE], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokemonIndexTableLockedEntries)
	ldh [rSVBK], a
	ld hl, wPokemonIndexTableLockedEntries
	ld c, MON_TABLE_LOCKED_ENTRIES
	ld d, 0
.scan
	ld a, [hli]
	or d
	ld d, a
	dec c
	jr nz, .scan
	pop af
	ldh [rSVBK], a
	ld a, b
	ldh [rIE], a
	ld a, d
	add $ff ; carry when any pin is held
	pop bc
	pop hl
	pop de
	ret

; Release every pin taken by DynWordToLivePinned. Only called when
; DynPinsFree held at entry, so no foreign pin exists.
DynClearPins::
	push hl
	push bc
	ldh a, [rIE]
	ld b, a
	xor a
	ldh [rIE], a
	ldh a, [rSVBK]
	push af
	ld a, BANK(wPokemonIndexTableLockedEntries)
	ldh [rSVBK], a
	ld hl, wPokemonIndexTableLockedEntries
	ld c, MON_TABLE_LOCKED_ENTRIES
	xor a
.clear
	ld [hli], a
	dec c
	jr nz, .clear
	pop af
	ldh [rSVBK], a
	ld a, b
	ldh [rIE], a
	pop bc
	pop hl
	and a
	ret

; Follower graphics. In: A = live species byte, DE = party mon struct (the
; Unown form lives in MON_UNOWN_FORM). Out: A = bank, HL = pointer; an
; unavailable identity gets the first follower. DE preserved.
DynGetFollowerGfx::
	push de
	ld c, a
	ld hl, MON_UNOWN_FORM
	add hl, de
	ld a, [hl]
	cp NUM_UNOWN
	jr c, .letter
	xor a
.letter
	inc a
	ld l, a ; form 1..26 survives SpeciesLiveWord
	ld a, c
	call SpeciesLiveWord
	jr c, .first
	ld e, l
	newfarcall GetSpeciesFollowerPointer
	jr nc, .done
.first
	ld hl, FollowerGraphics
	ld a, BANK(FollowerGraphics)
.done
	pop de
	ret

; A = static species ID, HL = a live species cell. Z when the cell holds a
; handle (or EGG) of the same stable word; NZ otherwise. A/BC/DE/HL preserved
; on Z, A clobbered on NZ.
DynCpStaticLiveHL::
	push bc
	ld c, a
	ld a, [hl]
	call DynLiveToStatic
	jr c, .different
	cp c
	ld a, c
	pop bc
	ret
.different
	ld a, c
	or 1 ; NZ
	pop bc
	ret

; A = live species byte -> HL = ROM address of its BaseData record. An
; unavailable identity yields the first record. BC/DE preserved.
DynGetBaseDataPtr::
	push bc
	push de
	call SpeciesLiveWord
	jr c, .first
	newfarcall GetSpeciesBaseDataPointer
	jr nc, .done
.first
	ld hl, BaseData
.done
	pop de
	pop bc
	ret

; Mail in SRAM holds the stable word: Species = low byte, SpeciesHigh = high.
; In: A = live species, DE = address of SpeciesHigh (SRAM open), the live byte
; already copied to DE-2. Writes both halves of the word. DE/HL preserved.
DynMailStoreWord::
	call SpeciesLiveWord
	jr nc, .ok
	ld bc, 0
.ok
	ld a, b
	ld [de], a
	dec de
	dec de
	ld a, c
	ld [de], a
	inc de
	inc de
	ret

; In: HL = address of Species in an SRAM mail struct (SRAM open). Out: A =
; live handle (EGG for the egg word), carry and A = 0 when none is available.
; DE/HL preserved.
DynMailLoadSpecies::
	push hl
	ld a, [hli]
	inc hl
	ld h, [hl]
	ld l, a
	ld a, h
	or l
	jr z, .none
	ld a, h
	inc a
	jr nz, .ordinary
	ld a, l
	cp $fe
	jr nz, .ordinary
	ld a, EGG
	jr .done
.ordinary
	ld b, SPECIES_OWNER_MAIL
	call DynAcquireWord
	jr .out
.none
	xor a
	scf
	jr .out
.done
	and a
.out
	pop hl
	ret

; Link wire boundary: the cable carries static IDs, never handles. In: HL =
; the party count byte of a wire party (list follows), DE = its first mon
; struct, B = 0 live -> static, 1 static -> live (owner LINK). Both the list
; entry and the struct species are rewritten. Carry when a species cannot be
; represented (a word above the static IDs) or no handle is available; the
; caller abandons the link.
DynLinkWireConvert::
	ld a, [hli]
	cp PARTY_LENGTH + 1
	jr nc, .fail
	and a
	ret z
	ld c, a
.loop
	push bc
	ld a, b
	and a
	ld a, [hl]
	jr nz, .live
	call DynLiveToStatic
	jr .have
.live
	ld b, SPECIES_OWNER_LINK
	call DynStaticToLive
.have
	pop bc
	jr c, .fail
	ld [hli], a
	ld [de], a
IF DEF(DYNAMIC_MOVES)
	; The member's moves cross the same boundary: B = direction.
	push hl
	push bc
	push de
	newfarcall DynLinkMoves
	pop de
	pop bc
	pop hl
	jr c, .fail
ENDC
	push hl
	ld hl, PARTYMON_STRUCT_LENGTH
	add hl, de
	ld d, h
	ld e, l
	pop hl
	dec c
	jr nz, .loop
	and a
	ret
.fail
	scf
	ret

; A = bank of the caller's list, HL = list address (ROM0 or that bank),
; BC = stable word. Carry when the word is registered for that exact list in
; ExtendedSpeciesLists. Nothing is ever substituted: a word matches only its
; own entry, never a static ID that shares its low byte. Clobbers A, BC, DE, HL.
IsExtendedWordInList::
	push bc
	ld d, a
	ld a, h
	cp $40
	jr nc, .keyed
	ld d, 0 ; ROM0 lists have a bank-independent key
.keyed
	ld b, h
	ld c, l
	ld hl, ExtendedSpeciesLists
.next
	ld a, [hli]
	inc a
	jr z, .absent ; $ff ends the table
	dec a
	cp d
	jr nz, .skip4
	ld a, [hli]
	cp c
	jr nz, .skip3
	ld a, [hli]
	cp b
	jr nz, .skip2
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop bc
.scan
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	jr z, .none ; the word list ends with a zero word
	ld a, e
	cp c
	jr nz, .scan
	ld a, d
	cp b
	jr nz, .scan
	scf
	ret
.none
	and a
	ret
.skip4
	inc hl
.skip3
	inc hl
.skip2
	inc hl
	inc hl
	jr .next
.absent
	pop bc
	and a
	ret

INCLUDE "data/pokemon/extended_lists.asm"

; A = bank, HL = ROM species word, B = SPECIES_OWNER_*. Binds any installed
; word (not only static IDs) to a live handle for that owner. A = handle; carry
; and A = 0 when the word is zero, reserved, not installed or no handle is
; free. Source HL unchanged; B clobbered.
GetFarSpeciesLive::
	push hl
	call GetFarWord
	call DynAcquireWord
	pop hl
	ret

; A = bank, HL = ROM word, DE = a live species cell. Z when the cell holds a
; handle of that exact stable word; NZ otherwise. Allocates nothing.
; Preserves BC, DE and HL.
CpFarSpeciesWordLive::
	push bc
	push hl
	call GetFarWord
	push hl
	ld a, [de]
	call SpeciesLiveWord ; preserves DE/HL
	pop hl
	jr c, .different
	ld a, h
	cp b
	jr nz, .out
	ld a, l
	cp c
	jr .out
.different
	or 1
.out
	pop hl
	pop bc
	ret

; A = bank, HL = ROM word. Nc when it is an installed ordinary stable word
; (any value up to the dex capacity, not only static IDs); carry otherwise.
; Allocates nothing. HL, BC and DE preserved; A clobbered.
GetFarSpeciesInstalled::
	push bc
	push hl
	call GetFarWord
	ld b, h
	ld c, l
	newfarcall GetSpeciesBaseDataPointer
	pop hl
	pop bc
	ret

; A = live species byte, B = bank of the caller's list, HL = list in ROM0 or
; that bank. The byte list itself is scanned by the caller (it is only mapped in
; the caller's bank); this decides which identities need that scan.
; Out: ordinary static ID: nc, A = the static ID (nonzero) -> caller scans.
;      extended word: carry when its own ExtendedSpeciesLists entry for the
;      list contains it; never a static ID with the same low byte.
;      Egg or unavailable identity: nc, A = 0 (in no list).
; HL preserved; BC, DE clobbered.
IsLiveInListWord::
	push hl
	push bc
	call SpeciesLiveWord ; BC = word, carry when unavailable
	jr c, .absent
	ld a, b
	and a
	jr nz, .extended
	ld a, c
	cp NUM_POKEMON + 1
	jr nc, .extended
	pop bc
	pop hl
	and a
	ret ; nc, A = static ID (never zero for an installed ordinary word)
.extended
	pop de ; D = caller bank
	ld a, d
	pop hl
	push hl
	call IsExtendedWordInList
	pop hl
	ld a, 0
	ret
.absent
	pop bc
	pop hl
	xor a
	ret
