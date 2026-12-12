; M3d-1 Factory member wire format; no PC healing or checksum embedding.
; Exclusive bank-5 staging at $d4a7: 48 struct bytes, five stable words
; at 48..57, and its snapshot list byte at 58. OTs/names remain verbatim
; in the 428-byte snapshot. No new persistent sidecar or handle dictionary.
; Encode consumes authoritative words supplied by the owner adapter.
; Decode returns those words and zero live padding. No allocation/lookup.
; This structural helper does not certify a six-member team or membership.
; Preserve BC/DE/HL; carry reports rejection without changing staging.
assert PARTYMON_STRUCT_LENGTH == 48
assert MON_MOVES == 2 && MON_CAUGHTBALL == 17 && MON_UNOWN_FORM == 20
IF DEF(STORAGE_SPLIT_DOMAINS)
DEF STORAGE_FACTORY_STAGE EQU V2_STAGE
ELSE
DEF STORAGE_FACTORY_STAGE EQU $d4a7
ENDC

MACRO storage_factory_read
	ld a, [STORAGE_FACTORY_STAGE + \1]
ENDM
MACRO storage_factory_write
	ld [STORAGE_FACTORY_STAGE + \1], a
ENDM

StorageFactoryEncodeMember::
	push bc
	push de
	push hl
	call StorageFactoryCheckStage
	jr c, .done
	storage_factory_read 49
	ld b, a
	storage_factory_read 48
	ld c, a
	call StorageFactoryCheckSpecies
	jr c, .done
FOR storage_slot, 0, 4
	storage_factory_read 51 + storage_slot * 2
	cp $10
	jr nc, .bad
ENDR
	storage_factory_read 49
	storage_factory_write 58
	storage_factory_read 48
	storage_factory_write 0
FOR storage_slot, 0, 4
	storage_factory_read 50 + storage_slot * 2
	storage_factory_write 2 + storage_slot
ENDR
	storage_factory_read 51
	ld b, a
	storage_factory_read 53
	swap a
	or b
	storage_factory_write 18
	storage_factory_read 55
	ld b, a
	storage_factory_read 57
	swap a
	or b
	storage_factory_write 19
	and a
	jr .done
.bad
	scf
.done
	pop hl
	pop de
	pop bc
	ret

StorageFactoryDecodeMember::
	push bc
	push de
	push hl
	call StorageFactoryCheckStage
	jr c, .done
	storage_factory_read 58
	ld b, a
	storage_factory_read 0
	ld c, a
	call StorageFactoryCheckSpecies
	jr c, .done
	storage_factory_read 0
	storage_factory_write 48
	storage_factory_read 58
	storage_factory_write 49
FOR storage_slot, 0, 4
	storage_factory_read 2 + storage_slot
	storage_factory_write 50 + storage_slot * 2
	storage_factory_read 18 + storage_slot / 2
	IF storage_slot & 1
		swap a
	ENDC
	and $f
	storage_factory_write 51 + storage_slot * 2
ENDR
	xor a
	storage_factory_write 18
	storage_factory_write 19
.done
	pop hl
	pop de
	pop bc
	ret

StorageFactoryCheckStage:
	ld a, h
	cp HIGH(STORAGE_FACTORY_STAGE)
	jr nz, .bad
	ld a, l
	cp LOW(STORAGE_FACTORY_STAGE)
	ret z
.bad
	scf
	ret

; BC = full ordinary species. Factory snapshots forbid eggs and empties.
StorageFactoryCheckSpecies:
	ld a, b
	cp 2
	jr c, .ordinary
	jr nz, .bad
	ld a, c
	and a
	ret z
.bad
	scf
	ret
.ordinary
	or c
	jr z, .bad
	and a
	ret

PURGE storage_factory_read, storage_factory_write
