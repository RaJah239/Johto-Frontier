; Frozen saved-player owner adapter, isolated target only. Never call a
; full capture while WRAM1 contains Factory rentals. Scoped transactions
; copy the selected game's serialized bytes instead. No live mutation on
; capture. All offsets derive from the unchanged production RAM symbols.
IF DEF(STORAGE_SPLIT_DOMAINS)
; Record staging during a collecting dynamic load can use all 58 STAGE bytes.
; Keep owner loop context in released bitmap scratch, not inside that buffer.
DEF STORAGE_GAME_CONTEXT EQU V2_BITMAP + 20
DEF STORAGE_GAME_COUNT EQU V2_BITMAP + 21
DEF STORAGE_GAME_INDEX EQU V2_BITMAP + 22
DEF STORAGE_GAME_OFFSET EQU V2_CORE_HDR_SIZE
ELSE
DEF STORAGE_GAME_CONTEXT EQU $d559 ; 0 normal, 1..6 hidden contest length
DEF STORAGE_GAME_COUNT EQU $d55a
DEF STORAGE_GAME_INDEX EQU $d55b
DEF STORAGE_GAME_OFFSET EQU $27
ENDC
DEF STORAGE_GAME_SEEN EQU $db85
DEF STORAGE_GAME_HIGHS EQU STORAGE_GAME_SEEN + 64
assert wSelectedFollower + 1 == STORAGE_GAME_SEEN
assert STORAGE_GAME_HIGHS + 55 == $dbfc
assert wPokemonDataEnd - wPlayerData == 2934

; A target image, B species mode, C explicit frozen contest context.
; The target must already be invalidated. Any failure leaves it invalid.
StorageCaptureGame::
	call StorageSelectImage
	ret c
	ld a, b
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_OWNER_MODE], a
	ld a, c
	cp 7
	jmp nc, StorageReferenceFailure
	ld [STORAGE_GAME_CONTEXT], a
	call StorageRequireInvalidImage
	ret c
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld hl, wPlayerData
	ld de, STORAGE_GAME_OFFSET
	ld bc, wPokemonDataEnd - wPlayerData
	newfarcall StorageV2_CaptureCoreWRAM1
	ret c
ELSE
	ld hl, wPlayerData
	call StorageGamePointer
	ld d, h
	ld e, l
	ld hl, wPlayerData
	ld bc, 366 ; 366 * 8 + 6 = 2934 bytes
	ld a, 1
	ldh [rSVBK], a
.copy8
	ld a, [hli]
.write_game
	ld [de], a
	inc de
REPT 7
	ld a, [hli]
	ld [de], a
	inc de
ENDR
	dec bc
	ld a, b
	or c
	jr nz, .copy8
	ld b, 6
.copy_tail
	ld a, [hli]
	ld [de], a
	inc de
	dec b
	jr nz, .copy_tail
	ld a, 5
	ldh [rSVBK], a
ENDC
	jr .highs
.zero
	xor a
.zero_loop
	ld [hli], a
	dec b
	jr nz, .zero_loop
	ret
.highs
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld de, (STORAGE_GAME_OFFSET + STORAGE_GAME_HIGHS - wPlayerData) & $ffff
	ld bc, 55
	xor a
	newfarcall StorageV2_CaptureCoreFill
	ret c
ELSE
	ld hl, STORAGE_GAME_HIGHS
	call StorageGamePointer
	ld b, 55
	call .zero
ENDC
	ld hl, wPartyCount
	call StorageReadLiveByte
	cp 7
	jmp nc, StorageReferenceFailure
	ld b, a
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .normal
	ld a, b
	cp 1
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_GAME_CONTEXT]
	jr .count
.normal
	ld a, b
.count
	ld [STORAGE_GAME_COUNT], a
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageGameFieldOwned
	ld de, 0
	jr z, .write
	call StorageGameLiveFieldPointer
	call StorageReadLiveByte
	ld b, a
	ld a, c
	cp 50
	jr nc, .species
	call StorageGameFieldIsMove
	jr z, .species
IF DEF(DYNAMIC_MOVES)
	; A live move byte is a handle: persist its stable word, never the handle.
	ld de, 0
	ld a, b
	and a
	jr z, .write
	push bc
	newfarcall MoveLiveWord
	ld d, b
	ld e, c
	pop bc
	jmp c, StorageReferenceFailure
	jr .write
ELSE
	ld a, b
	cp NUM_ATTACKS + 1
	jmp nc, StorageReferenceFailure
	ld e, b
	ld d, 0
	jr .write
ENDC
.species
	ld a, b
	call StorageResolveSpeciesID
	ret c
	ld d, h
	ld e, l
.write
	call StorageWriteGameWord
IF DEF(STORAGE_SPLIT_DOMAINS)
	ret c
ENDC
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
	; Tags are derived from the frozen list/struct relation, not species
	; low bytes. The temporary contest end never discards hidden members.
	xor a
	ld [STORAGE_GAME_INDEX], a
.tag
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	ld a, [STORAGE_GAME_COUNT]
	cp c
	ld b, 0
	jr c, .write_tag
	ld b, $ff
	jr z, .check_end
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	call StorageReadLiveByte
	ld b, a
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .check_list
	ld a, c
	cp 1
	jr nz, .check_list
	ld a, b
	cp $ff
	jmp nz, StorageReferenceFailure
	ld hl, wBugContestSecondPartySpecies
	call StorageReadLiveByte
	ld b, a
.check_list
	ld a, c
	ld hl, wPartyMon1Species
	push bc
	ld bc, 48
	call AddNTimes
	pop bc
	call StorageReadLiveByte
	cp b
	ld b, 1
	jr z, .tag_ready
	; An egg list tag is legal with an ordinary underlying species.
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .egg_list
	ld a, c
	cp 1
	jr nz, .egg_list
	ld hl, wBugContestSecondPartySpecies
.egg_list
	call StorageReadLiveByte
	cp EGG
	jmp nz, StorageReferenceFailure
	ld b, 2
.tag_ready
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .write_tag
	ld a, c
	cp 1
	jr nz, .write_tag
	ld b, $ff
	jr .write_tag
.check_end
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	call StorageReadLiveByte
	cp $ff
	jmp nz, StorageReferenceFailure
.write_tag
	ld a, c
	cp 6
	jr nz, .store_tag
	ld b, $ff
.store_tag
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	call StorageGamePointer
.write_tag_value
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld a, b
	call StorageV2_GameWriteByte
	ret c
ELSE
	ld [hl], b
ENDC
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 7
	jmp c, .tag
	; The live seen/caught sets are the 64-byte image sets, copied verbatim.
.check
	ld a, [STORAGE_TARGET]
	jr StorageCheckGame

; A selected image; complete semantic preflight. No SRAM/live writes.
StorageCheckGame::
	call StorageSelectImage
	ret c
	ld c, 53
	call StorageReadGameWord
	ld a, h
	or l
	ld [STORAGE_GAME_CONTEXT], a ; zero/nonzero; never a runtime handle
	ld hl, wPartyCount
	call StorageGamePointer
	ld a, [hl]
	cp 7
	jmp nc, StorageReferenceFailure
	ld [STORAGE_GAME_COUNT], a
	ld b, a
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .fields
	ld a, b
	cp 1
	jmp nz, StorageReferenceFailure
	ld c, 53
	call StorageReadGameWord
	ld a, h
	and l
	inc a ; ffff is a hidden one-member party
	jr z, .fields
	ld b, 2
.hidden_length
	ld hl, wPartySpecies
	ld e, b
	ld d, 0
	add hl, de
	call StorageGamePointer
	ld a, [hl]
	cp $ff
	jr z, .hidden_count
	inc b
	ld a, b
	cp 6
	jr c, .hidden_length
.hidden_count
	ld a, b
	ld [STORAGE_GAME_COUNT], a
.fields
	call StorageCheckDayCareState
	ret c
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageGameFieldOwned
	push af
	call StorageReadGameWord
	pop af
	jr nz, .owned
	ld a, h
	or l
	jmp nz, StorageReferenceFailure
	jr .next
.owned
	ld a, c
	cp 50
	jr nc, .scalar
	call StorageGameFieldIsMove
	jr z, .ordinary
	call StorageCheckMoveWord
	ret c
	jr .next
.scalar
	cp 53
	jr z, .second
	ld a, h
	or l
	jr z, .next ; optional contest/roamer/pokepic absence
	jr .ordinary
.second
	ld a, h
	cp $ff
	jr nz, .ordinary
	ld a, l
	cp $fe
	jr z, .next
	inc a
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_GAME_COUNT]
	cp 1
	jmp nz, StorageReferenceFailure
	jr .next
.ordinary
	ld a, c
	cp 45
	jr c, .required
	cp 50
	jr nc, .required
	ld a, h
	or l
	jr z, .next
.required
	push bc
	call StorageMemberCheck
	pop bc
	ret c
.next
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
	xor a
	ld [STORAGE_GAME_INDEX], a
.tag
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	call StorageGamePointer
	ld b, [hl]
	ld a, c
	cp 6
	jr z, .end
	ld a, [STORAGE_GAME_COUNT]
	cp c
	jr c, .unused
	jr z, .end
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jr z, .normal_tag
	ld a, c
	cp 1
	jr nz, .normal_tag
	ld a, b
	cp $ff
	jmp nz, StorageReferenceFailure
	; The second scalar must agree with the hidden underlying word or egg.
	ld c, 53
	call StorageReadGameWord
	ld a, h
	cp $ff
	jr nz, .compare_second
	ld a, l
	cp $fe
	jmp nz, StorageReferenceFailure
	jr .next_tag
.compare_second
	push hl
	ld c, 5
	call StorageReadGameWord
	pop de
	ld a, l
	cp e
	jmp nz, StorageReferenceFailure
	ld a, h
	cp d
	jmp nz, StorageReferenceFailure
	jr .next_tag
.normal_tag
	ld a, b
	dec a
	cp 2
	jmp nc, StorageReferenceFailure
	jr .next_tag
.unused
	ld a, b
	and a
	jmp nz, StorageReferenceFailure
	jr .next_tag
.end
	ld a, b
	cp $ff
	jmp nz, StorageReferenceFailure
.next_tag
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 7
	jr c, .tag
	call StorageCheckGameNames
	ret c
	ld hl, STORAGE_GAME_SEEN
	call StorageGamePointer
	call StorageCheckDexSet
	ret c
	ld hl, wPokedexCaught
	call StorageGamePointer
	jr StorageCheckDexSet

; Species flags have no implicit byte/table interpretation. Check each set
; bit against the installed catalog, including holes, using full words.
StorageCheckDexSet:
	ld de, 1
	ld c, 64
.byte
	ld b, [hl]
	push hl
	ld l, 8
.bit
	srl b
	jr nc, .advance
	push bc
	push de
	push hl
	ld h, d
	ld l, e
	call StorageMemberCheck
	pop hl
	pop de
	pop bc
	jr c, .bad
.advance
	inc de
	dec l
	jr nz, .bit
	pop hl
	inc hl
	dec c
	jr nz, .byte
	and a
	ret
.bad
	pop hl
	scf
	ret

; Static load preflights the complete game and every live identity before
; copying any byte. It neither resets nor reads mutable translation maps.
IF DEF(DYNAMIC_SPECIES)
StorageLoadGame::
	; StorageCheckGame admits every set bit by its stable word.
	call StorageCheckGame
	ret c
	xor a
	ld [STORAGE_OWNER_KIND], a
	call StorageDynAcquireFields
	ret c
	ld hl, wPlayerData
	call StorageGamePointer
	ld de, wPlayerData
	ld bc, 2934
	call StorageLoadGameBytes
	call StorageDynWriteHandles
IF DEF(DYNAMIC_MOVES)
	call StorageDynWriteMoveHandles
ENDC
	call StorageRestoreList
	call StorageDynReleasePins
	jmp StorageLoadGameTail

StorageLoadPartyOnly::
	call StorageCheckGame
	ret c
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jmp nz, StorageReferenceFailure
	ld a, 1
	ld [STORAGE_OWNER_KIND], a
	call StorageDynAcquireFields
	ret c
	ld hl, wPokemonData
	call StorageGamePointer
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call StorageLoadGameBytes
	call StorageDynWriteHandles
IF DEF(DYNAMIC_MOVES)
	call StorageDynWriteMoveHandles
ENDC
	call StorageRestoreList
	call StorageDynReleasePins
	and a
	ret

; Z when the field takes part in this load (STORAGE_OWNER_KIND 1 = the
; party block only). C = field. Preserves BC.
StorageDynFieldInScope:
	ld a, [STORAGE_OWNER_KIND]
	and a
	ret z
	ld a, c
	cp 50
	jr c, .in
	cp 53
	jr z, .in
	or 1 ; NZ
	ret
.in
	xor a
	ret

; Z when the field is an owned species field this load must resolve.
StorageDynFieldIsSpecies:
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageDynFieldInScope
	ret nz
	call StorageGameFieldOwned
	jr z, .no
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	cp 50
	jr nc, .yes
	call StorageGameFieldIsMove
	ret
.yes
	xor a
	ret
.no
	or 1
	ret

; Acquire and pin every ordinary identity the image owns before any live
; byte changes. Any failure unpins everything and leaves the live game as it
; was. Pins are only taken when none are held, so one clear releases all.
StorageDynAcquireFields:
	newfarcall DynPinsFree
	jmp c, StorageReferenceFailure
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	call StorageDynFieldIsSpecies
	jr nz, .next
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageReadGameWord
	call StorageDynOrdinary
	jr nz, .next
	ld b, SPECIES_OWNER_FIELD
	newfarcall DynWordToLivePinned
	jr nc, .next
	call StorageDynReleasePins
	jmp StorageReferenceFailure
.next
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
IF DEF(DYNAMIC_MOVES)
	call StorageDynReserveMoves
	ret nc
	call StorageDynReleasePins
	jmp StorageReferenceFailure
ELSE
	and a
	ret
ENDC

IF DEF(DYNAMIC_MOVES)
; Z when the field is an owned move field this load must restore.
StorageDynFieldIsMove:
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageDynFieldInScope
	ret nz
	call StorageGameFieldOwned
	jr z, .no
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	cp 50
	jr nc, .no
	call StorageGameFieldIsMove
	jr z, .no ; a species field
	xor a
	ret
.no
	or 1
	ret

; Validate every owned move word and reserve that many free handles, with at
; most one collection, before any live byte changes. The later acquisitions
; therefore cannot collect or fail. Carry on rejection (stack balanced).
StorageDynReserveMoves:
	ld de, 0
	push de ; the count
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	call StorageDynFieldIsMove
	jr nz, .next
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageReadGameWord
	ld a, h
	or l
	jr z, .next
	call StorageCheckMoveWord
	jr c, .bad
	pop de
	inc e
	push de
.next
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
	pop de
	ld a, e
	and a
	ret z
	newfarcall DynReserveMoves
	ret
.bad
	pop de
	scf
	ret
ENDC

; NZ for an empty, egg or end word. Preserves HL.
StorageDynOrdinary:
	ld a, h
	and a
	jr nz, .sentinel_or_high
	ld a, l
	and a
	jr z, .sentinel
	xor a
	ret
.sentinel_or_high
	cp $ff
	jr z, .sentinel
	xor a
	ret
.sentinel
	or 1
	ret

; The pinned handles become live bytes. Ordinary cells only; empty, egg and
; end sentinels were copied as their own low bytes.
StorageDynWriteHandles:
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	call StorageDynFieldIsSpecies
	jr nz, .next
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageReadGameWord
	call StorageDynOrdinary
	jr nz, .next
	ld b, SPECIES_OWNER_FIELD
	newfarcall DynAcquireWord ; bound and pinned: no allocation
	ld b, a
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageGameLiveFieldPointer
	ld d, h
	ld e, l
	ld a, b
	call StorageWriteLiveByte
.next
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
	ret

IF DEF(DYNAMIC_MOVES)
; Move cells: each word was validated and its handle reserved up front.
StorageDynWriteMoveHandles:
	xor a
	ld [STORAGE_GAME_INDEX], a
.field
	call StorageDynFieldIsMove
	jr nz, .next
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageReadGameWord
	ld a, h
	or l
	jr z, .next
	newfarcall DynAcquireMoveWord
	ld b, a
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	call StorageGameLiveFieldPointer
	ld d, h
	ld e, l
	ld a, b
	call StorageWriteLiveByte
.next
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	ld a, [hl]
	cp 55
	jr c, .field
	ret
ENDC

StorageDynReleasePins:
	newfarcall DynClearPins
	ret
ELSE
StorageLoadGame::
	call StorageCheckGame
	ret c
	ld hl, STORAGE_GAME_SEEN
	call StorageGamePointer
	call StorageCheckStaticDexSet
	ret c
	ld hl, wPokedexCaught
	call StorageGamePointer
	call StorageCheckStaticDexSet
	ret c
	call StorageLoadPreflight
	ret c
	ld hl, wPlayerData
	call StorageGamePointer
	ld de, wPlayerData
	ld bc, 2934
	call StorageLoadGameBytes
	call StorageRestoreList
	jmp StorageLoadGameTail

; Party block only: the player's saved party after a Tower, Factory or
; link flow. Everything else in the live game is left untouched.
StorageLoadPartyOnly::
	call StorageCheckGame
	ret c
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	jmp nz, StorageReferenceFailure
	call StorageLoadPreflight
	ret c
	ld hl, wPokemonData
	call StorageGamePointer
	ld de, wPokemonData
	ld bc, wPokemonDataEnd - wPokemonData
	call StorageLoadGameBytes
	call StorageRestoreList
	and a
	ret

ENDC

StorageLoadPreflight:
	ld c, 0
.preflight
	call StorageReadGameWord
	ld a, h
	and a
	jr z, .low
	cp $ff
	jmp nz, StorageReferenceFailure
	ld a, l
	cp $fe
	jmp c, StorageReferenceFailure
	jr .next
.low
	ld a, l
	cp EGG
	jmp nc, StorageReferenceFailure
.next
	inc c
	ld a, c
	cp 55
	jr c, .preflight
	and a
	ret

StorageLoadGameBytes:
.copy
	ld a, [hli]
	call StorageWriteLiveByte
	inc de
	dec bc
	ld a, b
	or c
	jr nz, .copy
	ret

; Restore ordinary byte list entries, retaining the hidden second end.
StorageRestoreList:
	xor a
	ld [STORAGE_GAME_INDEX], a
.list
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	ld a, [STORAGE_GAME_COUNT]
	cp c
	jr z, .lists_done
	ld hl, wPartySpecies
	ld e, c
	ld d, 0
	add hl, de
	call StorageGamePointer
	ld a, [hl]
	ld b, a
	cp 1
	jr nz, .list_value
	ld a, c
	add a
	add a
	add c
	ld c, a
IF DEF(DYNAMIC_SPECIES)
	call StorageGameLiveFieldPointer ; the handle written for this member
	call StorageReadLiveByte
	ld b, a
ELSE
	call StorageReadGameWord
	ld b, l
ENDC
	jr .store_list
.list_value
	cp 2
	jr nz, .store_list
	ld b, EGG
.store_list
	ld a, [STORAGE_GAME_INDEX]
	ld e, a
	ld d, 0
	ld hl, wPartySpecies
	add hl, de
	ld d, h
	ld e, l
	ld a, b
	call StorageWriteLiveByte
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	jr .list
.lists_done
	ret

StorageLoadGameTail:
	; Scalar sentinels use their existing byte values. Ordinary lows were
	; copied verbatim, as were both 64-byte dex sets; high bytes are
	; disposable serialization workspace.
	ld de, STORAGE_GAME_HIGHS
	ld b, 55
.clear_highs
	xor a
	call StorageWriteLiveByte
	inc de
	dec b
	jr nz, .clear_highs
	and a
	ret

StorageWriteLiveByte:
	push bc
	ld c, a
	ld a, 1
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	pop bc
	ret

StorageCheckStaticDexSet:
	ld de, 31
	add hl, de
	ld a, [hli]
	and $e0 ; static catalog ends at 253
	jmp nz, StorageReferenceFailure
	ld b, 32
.upper
	ld a, [hli]
	and a
	jmp nz, StorageReferenceFailure
	dec b
	jr nz, .upper
	ret

StorageCheckName11:
	ld b, 11
.character
	ld a, [hli]
	cp "@"
	jr z, .valid
	dec b
	jr nz, .character
	scf
	ret
.valid
	and a
	ret

StorageCheckDayCareState:
	ld hl, wDayCareMan
	call StorageGamePointer
	bit 5, [hl]
	jr z, .valid
	bit 0, [hl]
	jmp z, StorageReferenceFailure
	ld hl, wDayCareLady
	call StorageGamePointer
	bit 0, [hl]
	jmp z, StorageReferenceFailure
.valid
	and a
	ret

StorageCheckGameNames:
	xor a
	ld [STORAGE_GAME_INDEX], a
.party
	ld a, [STORAGE_GAME_INDEX]
	ld b, a
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr z, .parents
	ld hl, wPartyMonOTs
	call .party_name
	ret c
	ld hl, wPartyMonNicknames
	call .party_name
	ret c
	ld hl, STORAGE_GAME_INDEX
	inc [hl]
	jr .party
.parents
FOR game_name_parent, 0, 3
	ld c, 30 + game_name_parent * 5
	call StorageGameFieldOwned
	jr z, .skip_parent{d:game_name_parent}
	IF game_name_parent == 0
		ld hl, wBreedMon1Nickname
	ELIF game_name_parent == 1
		ld hl, wBreedMon2Nickname
	ELSE
		ld hl, wEggMonNickname
	ENDC
	call StorageGamePointer
	push hl
	call StorageCheckName11
	pop hl
	ret c
	ld de, 11
	add hl, de
	call StorageCheckName11
	ret c
.skip_parent{d:game_name_parent}
ENDR
	and a
	ret
.party_name
	ld a, [STORAGE_GAME_INDEX]
	ld bc, 11
	call AddNTimes
	call StorageGamePointer
	jmp StorageCheckName11

; Image helpers preserve BC/DE. Every caller derives the canonical base
; from its bank rather than accepting an unchecked SRAM pointer.
StorageSelectImage:
	cp 2
	jmp nc, StorageReferenceFailure
	ld [STORAGE_TARGET], a
	ld [MBC3SRamBank], a
	and a
	ret
StorageImageBase:
	ld hl, $a000
	ld a, [STORAGE_TARGET]
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld [MBC3SRamBank], a
ENDC
	and a
	ret nz
	ld hl, $a600
	ret
StorageRequireInvalidImage:
	call StorageImageBase
	push de
	ld de, $1f
	add hl, de
	pop de
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
	ret
StorageGamePointer:
	push de
	ld de, (STORAGE_GAME_OFFSET - wPlayerData) & $ffff
	add hl, de
	ld a, [STORAGE_TARGET]
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld [MBC3SRamBank], a
ENDC
	and a
	ld de, $a000
	jr nz, .add
	ld de, $a600
.add
	add hl, de
	pop de
	ret
StorageGameLiveFieldPointer:
	ld l, c
	ld h, 0
	add hl, hl
	push de
	ld de, StorageGameFields
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	pop de
	ret
StorageReadGameWord::
	call StorageGameLiveFieldPointer
	call StorageGamePointer
	ld a, [hl]
	push af
	ld hl, STORAGE_GAME_HIGHS
	push de
	ld e, c
	ld d, 0
	add hl, de
	pop de
	call StorageGamePointer
	ld h, [hl]
	pop af
	ld l, a
	ret
StorageWriteGameWord:
	call StorageGameLiveFieldPointer
	call StorageGamePointer
.write_low
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld a, e
	call StorageV2_GameWriteByte
	ret c
ELSE
	ld [hl], e
ENDC
	push de
	ld hl, STORAGE_GAME_HIGHS
	ld e, c
	ld d, 0
	add hl, de
	pop de
	call StorageGamePointer
.write_high
IF DEF(STORAGE_SPLIT_DOMAINS)
	ld a, d
	jmp StorageV2_GameWriteByte
ELSE
	ld [hl], d
	ret
ENDC
StorageGameFieldIsMove:
	ld a, c
.mod
	sub 5
	jr nc, .mod
	add 5
	ret
StorageGameFieldOwned:
	ld a, c
	cp 30
	jr nc, .parents
	ld b, 0
.divide
	inc b
	sub 5
	jr nc, .divide
	ld a, [STORAGE_GAME_COUNT]
	cp b
	jr c, .no
	jr .yes
.parents
	cp 35
	ld hl, wDayCareMan
	jr c, .parent
	cp 40
	ld hl, wDayCareLady
	jr c, .parent
	cp 45
	jr nc, .other
	ld hl, wDayCareMan
	call StorageGamePointer
	ld a, [hl]
	and $60 ; compatible OR ready; ready survives a parent withdrawal
	ret
.parent
	call StorageGamePointer
	bit 0, [hl]
	ret
.other
	cp 50
	jr nc, .scalar
	; A zero contest species means no owned contest record. During capture
	; the copied low is still the original frozen source identity.
	ld c, 45
	call StorageReadGameWord
	ld a, h
	or l
	ld a, [STORAGE_GAME_INDEX]
	ld c, a
	ret
.scalar
	cp 53
	jr nz, .yes
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	ret
.no
	xor a
	ret
.yes
	ld a, 1
	and a
	ret

StorageGameFields:
FOR game_member, 0, 6
	dw wPartyMon1 + game_member * 48
FOR game_move, 0, 4
	dw wPartyMon1Moves + game_member * 48 + game_move
ENDR
ENDR
FOR game_struct, 0, 4
	IF game_struct == 0
		DEF game_base EQUS "wBreedMon1"
	ELIF game_struct == 1
		DEF game_base EQUS "wBreedMon2"
	ELIF game_struct == 2
		DEF game_base EQUS "wEggMon"
	ELSE
		DEF game_base EQUS "wContestMon"
	ENDC
	dw game_base
FOR game_move, 0, 4
	dw game_base + MON_MOVES + game_move
ENDR
	PURGE game_base
ENDR
	dw wRoamMon1Species, wRoamMon2Species, wRoamMon3Species
	dw wBugContestSecondPartySpecies, wPokepicWildSpecies
assert @ - StorageGameFields == 55 * 2
