; Static publication is a separate gate from wire/catalog validity. Check
; every durable owner before any option, identity or gameplay byte is exposed.
StorageCheckStaticImage::
	call StorageCheckImage
	ret c
StorageCheckStaticPayload::
IF DEF(DYNAMIC_SPECIES)
	jr .game_done ; live game words are full stable words
ENDC
	ld c, 0
.game_word
	call StorageReadGameWord
	ld a, h
	cp $ff ; only contextual game sentinels, already semantically admitted
	jr z, .next_game
	and a
	jmp nz, StorageReferenceFailure
	ld a, l
	cp EGG
	jmp nc, StorageReferenceFailure
.next_game
	inc c
	ld a, c
	cp 55
	jr c, .game_word
.game_done
IF !DEF(DYNAMIC_SPECIES) ; mapped images were admitted by word per bit
	ld hl, STORAGE_GAME_SEEN
	call StorageGamePointer
	call StorageCheckStaticDexSet
	ret c
	ld hl, wPokedexCaught
	call StorageGamePointer
	call StorageCheckStaticDexSet
	ret c
ENDC
	ld de, $ba3
	call StorageOffsetPointer
	ld b, 32
	ld c, 11
IF DEF(DYNAMIC_SPECIES)
	call StorageCheckMemberWords
ELSE
	call StorageCheckStaticWords
ENDC
	ret c
	ld de, $1699
	call StorageOffsetPointer
	ld b, 6
	ld c, 2
IF DEF(DYNAMIC_SPECIES)
	call StorageCheckMemberWords
ELSE
	call StorageCheckStaticWords
ENDC
	ret c
	ld de, $16a6
	call StorageOffsetPointer
	ld b, 6
	ld c, 18
IF DEF(DYNAMIC_SPECIES)
	call StorageCheckMemberWords
ELSE
	call StorageCheckStaticWords
ENDC
	ret c
	ld de, $1714
	call StorageOffsetPointer
	ld b, 6
	ld c, 18
IF DEF(DYNAMIC_SPECIES)
	call StorageCheckMemberWords
ELSE
	call StorageCheckStaticWords
ENDC
	ret c
	ld c, 0
.mail
	call StorageMailPointer
	ret c
	ld de, 45
	add hl, de
IF DEF(DYNAMIC_SPECIES)
	ld e, [hl]
	inc hl
	inc hl
	ld d, [hl]
	ld a, d
	or e
	jr z, .mail_next
	ld h, d
	ld l, e
	call StorageMemberCheck
	ret c
.mail_next
ELSE
	ld a, [hli]
	cp EGG
	jmp nc, StorageReferenceFailure
	inc hl
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
ENDC
	ld a, [STORAGE_OWNER_INDEX]
	inc a
	ld c, a
	cp 16
	jr c, .mail
	ld c, 0
.snapshot
	ld a, [STORAGE_TARGET]
	call StorageFactorySnapshotPointer
	ret c
	ld a, [hl]
	and a
	jr z, .next_snapshot
	xor a
	ld [STORAGE_OWNER_INDEX], a
.member
	ld a, [STORAGE_OWNER_KIND]
	ld c, a
	ld a, [STORAGE_OWNER_INDEX]
	ld e, a
	ld a, [STORAGE_TARGET]
	call StorageReadFactoryMember
	ret c
IF !DEF(DYNAMIC_SPECIES)
	ld a, [STORAGE_STAGE + 49]
	and a
	jmp nz, StorageReferenceFailure
	ld a, [STORAGE_STAGE + 48]
	cp EGG
	jmp nc, StorageReferenceFailure
ENDC
	ld hl, STORAGE_OWNER_INDEX
	inc [hl]
	ld a, [hl]
	cp 6
	jr c, .member
.next_snapshot
	ld a, [STORAGE_OWNER_KIND]
	and a
	ret nz
	ld c, 1
	jr .snapshot

IF !DEF(DYNAMIC_SPECIES)
StorageCheckStaticWords:
.word
	ld a, [hli]
	cp EGG
	jmp nc, StorageReferenceFailure
	ld a, [hl]
	and a
	jmp nz, StorageReferenceFailure
	ld e, c
	ld d, 0
	dec e
	add hl, de
	dec b
	jr nz, .word
	and a
	ret
ELSE
; Hall, palette, and Tower members are full stable words; zero is an unused member.
StorageCheckMemberWords:
.word
	push bc
	ld a, [hli]
	ld e, a
	ld a, [hl]
	ld d, a
	or e
	jr z, .next
	push hl
	ld h, d
	ld l, e
	call StorageMemberCheck
	pop hl
	jr c, .bad
.next
	pop bc
	ld e, c
	ld d, 0
	dec e
	add hl, de
	dec b
	jr nz, .word
	and a
	ret
.bad
	pop bc
	jmp StorageReferenceFailure
ENDC

StorageLoadSelectedStatic::
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	ret c
	call StorageCheckStaticPayload
	ret c ; a valid unavailable image must never be rewritten for load failure
	ld a, [STORAGE_TARGET]
	call StorageRestoreSelectedCommitted
	ret c
StorageLoadRestoredStatic::
	ld a, [STORAGE_TARGET]
	call StorageLoadGame
	ret c
	ld a, [STORAGE_TARGET]
	call StorageLoadPalettes
	ret c
	ld a, 1
	jmp StorageTransferExtras ; full image and static publication already admitted
