; Link trade and battle payloads carry 16-bit species and move indexes, so two
; games with different index-to-ID tables agree on every mon. The party structs
; sent hold index low bytes, and each struct's spare byte (MON_STATUS + 1) their
; high bits as PackMonIndexes packs them, with LINK_MON_EGG_F set for an Egg.
; The species list is not sent: it can hold EGG, equal to SERIAL_NO_DATA_BYTE,
; and outside the patched area the receiver drops that byte. UnpackLinkParty
; rebuilds the list from the structs.

DEF LINK_MON_EGG_F EQU 7
	assert LINK_MON_EGG_F >= MON_INDEX_MOVE1_F + NUM_MOVES, "Egg bit overlaps the move bits"

PackLinkParty::
; Converts the party copy that Link_PrepPartyData_Gen2 put in wLinkData to the
; link form. Its species list becomes 0 per mon, then -1.
	ld hl, wLinkData + SERIAL_PREAMBLE_LENGTH + NAME_LENGTH ; copy of wPartyCount
	ld a, [hli]
	cp PARTY_LENGTH + 1
	ret nc
	ld c, a
	ld b, a
	inc b
	xor a
	jr .zero_next
.zero
	ld [hli], a
.zero_next
	dec b
	jr nz, .zero
	ld a, PARTY_LENGTH + 1
	sub c
	ld b, a
	ld a, -1
.fill
	ld [hli], a
	dec b
	jr nz, .fill
	inc c
	dec c
	ret z
	inc hl
	inc hl ; past the player ID: hl = first mon
	ld de, wPartySpecies
.loop
	push bc ; c = mons left
	call PackMonIndexes
	ld b, a
	ld a, [de]
	inc de
	cp EGG
	jr nz, .not_egg
	set LINK_MON_EGG_F, b
.not_egg
	push hl
	ld a, b
	ld bc, MON_STATUS + 1
	add hl, bc
	ld [hl], a
	pop hl
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec c
	jr nz, .loop
	ret

UnpackLinkParty::
; Converts the OT party just copied from the link back to IDs, and rebuilds
; wOTPartySpecies from it. A count past PARTY_LENGTH (a corrupt link) becomes
; PARTY_LENGTH, so the list and count always agree.
	ld hl, wOTPartyCount
	ld a, [hl]
	cp PARTY_LENGTH + 1
	jr c, .count_ok
	ld a, PARTY_LENGTH
	ld [hl], a
.count_ok
	inc hl
	ld c, a
	ld d, h
	ld e, l ; de = wOTPartySpecies
	ld hl, wOTPartyMon1
	and a
	jr z, .done
.loop
	push hl
	push bc
	ld bc, MON_STATUS + 1
	add hl, bc
	pop bc
	ld b, [hl]
	ld [hl], 0
	pop hl
	ld a, b
	call UnpackMonIndexes ; ignores LINK_MON_EGG_F
	ld a, [hl]
	bit LINK_MON_EGG_F, b
	jr z, .got_species
	ld a, EGG
.got_species
	ld [de], a
	inc de
	push bc
	ld bc, PARTYMON_STRUCT_LENGTH
	add hl, bc
	pop bc
	dec c
	jr nz, .loop
.done
	ld a, -1
	ld [de], a
	ret

GetLinkTradeCheckByte::
; in: a = the species ID received, [wPlayerTrademonSpecies] = the one sent
; out: b = 1 if either is Mew, else 2 if either is Celebi, else 0
; Both games must work out the same byte, so call it before the trade adds or
; evolves a mon.
	ld c, a
	ld b, 1
	cpspecies MEW
	ret z
	ld a, [wPlayerTrademonSpecies]
	cpspecies MEW
	ret z
	inc b
	ld a, c
	cpspecies CELEBI
	ret z
	ld a, [wPlayerTrademonSpecies]
	cpspecies CELEBI
	ret z
	ld b, 0
	ret
