; Production adapter for the approved M3d-1 storage kernel. It shares the
; kernel's ROM bank, so private kernel labels are called directly. Every
; public entry opens SRAM bank 1, selects WRAM bank 5 for the kernel scratch
; and restores both. Gameplay IDs remain static (owner mode 0).

DEF STORAGE_MODE_STATIC EQU 0
IF DEF(DYNAMIC_SPECIES)
DEF STORAGE_MODE_LIVE EQU 1 ; live species cells are handles: save stable words
ELSE
DEF STORAGE_MODE_LIVE EQU STORAGE_MODE_STATIC
ENDC

; HL = routine in this bank. Returns its carry and A. Clobbers B, C, D, E, H, L.
StorageBracket:
	ldh a, [rSVBK]
	push af
	ld a, 5
	ldh [rSVBK], a
	push hl
	ld a, 1
	call OpenSRAM
	pop hl
	call _hl_
	ld b, a
	sbc a
	ld c, a
	call CloseSRAM
	pop af
	ldh [rSVBK], a
	ld a, c
	add a
	ld a, b
	ret

; Frozen contest context for StorageCaptureGame (C): zero outside the Bug
; Contest, otherwise the real party length hidden by ContestDropOffMons.
; The party lives in WRAM bank 1, so it is read through StorageReadLiveByte.
StorageContestContext:
	ld hl, wStatusFlags2
	call StorageReadLiveByte
	bit STATUSFLAGS2_BUG_CONTEST_TIMER_F, a
	jr z, .none
	ld hl, wPartyCount
	call StorageReadLiveByte
	cp 1
	jr nz, .none
	ld hl, wBugContestSecondPartySpecies
	call StorageReadLiveByte
	ld c, 1
	cp -1
	ret z
	inc c
	ld hl, wPartySpecies + 2
.scan
	push bc
	call StorageReadLiveByte
	pop bc
	cp -1
	ret z
	inc hl
	inc c
	ld a, c
	cp PARTY_LENGTH
	jr c, .scan
	ret
.none
	ld c, 0
	ret

; Boot preview: admit a complete image, then expose only options and the
; few menu fields. Success returns the selected bank; failure the kernel
; code (2 ambiguous, 3 blank, 4 interrupted, 5 unsupported, 6 corrupt).
StorageProdPreview::
	ld hl, .body
	jr StorageBracket
.body
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	ret c
	call StorageSelectImage
	ld de, $20
	ld hl, wOptions
	ld bc, 7
	call StorageLiveIn
	ld de, $d15
	ld hl, wOptions5
	ld bc, 1
	call StorageLiveIn
	ld de, $27 + wStartDay - wPlayerData
	ld hl, wStartDay
	ld bc, 8
	call StorageLiveIn
	ld de, $27 + wStatusFlags - wPlayerData
	ld hl, wStatusFlags
	ld bc, 1
	call StorageLiveIn
	ld de, $27 + wNumKeyItems - wPlayerData
	ld hl, wNumKeyItems
	ld bc, wNumBalls - wNumKeyItems
	call StorageLiveIn
	ld de, $27 + wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8 - wPlayerData
	ld hl, wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8
	ld bc, 1
	call StorageLiveIn
	and a
	ret

; DE image offset, HL live WRAM destination (bank 0 or 1), BC length. The
; SRAM image is STORAGE_TARGET. Clobbers all registers. Returns nc.
StorageLiveIn:
	push hl
	push bc
	call StorageOffsetPointer
	pop bc
	pop de
.byte
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld a, [hli]
	push af
	ld a, 1
	ldh [rSVBK], a
	pop af
	ld [de], a
	inc de
	ld a, 5
	ldh [rSVBK], a
	dec bc
	ld a, b
	or c
	jr nz, .byte
	and a
	ret

; Complete load. Healthy selection restores working data and mirrors the
; peer; corrupt or interrupted media is repaired once, but media whose
; owners are merely unavailable is never rewritten. Live state changes only
; after complete preflight.
StorageProdLoad::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBootClockFlags
	push af
	call .load
	pop bc
	ret c
	jmp StorageMergeClockFlags
.load
	xor a
	ld [STORAGE_ALLOCATION_STATUS], a
	call StorageSelectCommittedImage
	jr nc, .selected
	cp 4
	jr z, .repair
	cp 6
	jr z, .repair
	scf
	ret
.selected
	call StorageCheckStaticPayload
	ret c
	ld a, [STORAGE_TARGET]
	push af
	xor 1
	call StorageSelectImage
	call StorageImageBase
	call StorageCheckCommittedHeader
	pop bc ; B = selected bank
	ld a, b
	jr c, .restore_mirror
	push bc
	call StorageRestorePingPongCommitted
	pop bc
	jr nc, .live
	ld a, b
.restore_mirror
	call StorageRestoreSelectedCommitted
	ret c
	jr .live
.repair
	call StorageRepairAndRecover
	ret c
	call StorageCheckStaticPayload
	ret c
.live
	call StorageLoadRestoredStatic
	ret c
	; A challenge saved in the received-reward state resumes as won.
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .done
	ld a, BATTLETOWER_WON_CHALLENGE
	ld [sBattleTowerChallengeState], a
.done
	ld a, [wStorageSessionMagic]
	cp $53
	jr z, .session_ok
	ld a, [STORAGE_ALLOCATION_STATUS]
	cp $83
	jr z, .record_session
.session_ok
	and a
	ret
.record_session
	jmp StorageSessionRecord

; Full atomic save. Anything but SAVE_FILE_VALID is a new game or media
; the caller has already authorized overwriting: the explicit initialization.
; Otherwise a complete committed source is required. Hall of Fame is
; retained from the source image.
StorageProdSaveFull::
	ld hl, .body
	jmp StorageBracket
.body
	ld a, [wSaveFileExists]
	cp SAVE_FILE_VALID
	jr nz, .authorized
	call StorageBeginTransaction
	jr .begun
.authorized
	call StorageInitializeAuthorizedDraft
.begun
	ret c
	call StorageSaveBody
	jmp c, StorageAbortTransaction
	jmp StorageScopedCommit

; Everything but the commit. Shared with the Hall of Fame induction save.
StorageSaveBody:
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sBattleTowerChallengeState]
	cp BATTLETOWER_RECEIVED_REWARD
	jr nz, .tower_ok
	xor a
	ld [sBattleTowerChallengeState], a
.tower_ok
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	call StorageCaptureWorking
	ret c
	call StorageContestContext
	ld b, STORAGE_MODE_LIVE
	ld a, [STORAGE_TARGET]
	call StorageCaptureGame
	ret c
	ld a, [STORAGE_TARGET]
	call StorageCapturePalettes
	ret c
	ld a, [STORAGE_TARGET]
	jmp StorageCaptureExtras

; Champion save: the induction is staged in the same invalid image. The
; caller has copied the 104-byte display team into wOTPartyMons (WRAM 1).
StorageProdSaveHall::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBeginTransaction
	ret c
	call StorageSaveBody
	jr c, StorageAbortTransaction
	ld de, wOTPartyMons
	ld b, STORAGE_MODE_LIVE
	ld a, [STORAGE_TARGET]
	call StorageStageHallInduction
	jr c, StorageAbortTransaction
	jr StorageScopedCommit

; One consistency group, committed atomically over the selected image.
; Options, clock and PRNG, link records, inventory, Tower rewards, Tower
; and Factory state, palettes, and the link-trade Pokemon and mail block.
MACRO storage_scoped_entry
\1::
	ld hl, .body
	jmp StorageBracket
.body
	ld hl, \2
	jr StorageScopedGroup
ENDM

	storage_scoped_entry StorageProdSaveClock, StorageCaptureClockAndRandom
	storage_scoped_entry StorageProdSaveLink, StorageCaptureLinkGroup
	storage_scoped_entry StorageProdSaveInventory, StorageCaptureInventoryGroup

; HL = capture routine taking the draft bank in A and B/C = species mode and
; context. A precommit failure restores the committed pair; a committed but
; degraded result (A=2) is reported without recovery.
StorageScopedGroup:
	push hl
	call StorageBeginTransaction
	pop hl
	ret c
	ld bc, STORAGE_MODE_LIVE << 8
	ld a, [STORAGE_TARGET]
	call _hl_
	jr c, StorageAbortTransaction
StorageScopedCommit:
	ld a, [STORAGE_TARGET]
	call StorageCommitDraft
	ret nc
	cp 2
	ret z
	; fallthrough
StorageAbortTransaction:
	push af
	call StorageSessionInvalidate
	call StorageRecoverCommitted
	pop af
	scf
	ret

	storage_scoped_entry StorageProdSaveTowerReward, StorageCaptureTowerRewardGroup
	storage_scoped_entry StorageProdSaveTrade, StorageCapturePokemonMailGroup
	storage_scoped_entry StorageProdSavePalettes, StorageCapturePalettes

; Incremental GF(2) CRC32 scoped entries: wrap modified spans with
; StorageCRC32DraftSpanXor before and after capture so StorageSealDraft uses
; exact incremental CRC32 instead of hashing all 6,190 bytes.
StorageProdSaveOptions::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBeginIncrementalTransaction
	ret c
	call StorageXorOptionsSpans
	ld bc, STORAGE_MODE_LIVE << 8
	ld a, [STORAGE_TARGET]
	call StorageCaptureOptions
	jr c, StorageAbortTransaction
	call StorageVerifyOptionsSpans
	jr c, StorageAbortTransaction
	call StorageXorOptionsSpans
	jr StorageScopedCommit

StorageProdSaveTowerFactory::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBeginIncrementalTransaction
	ret c
	call StorageXorTowerFactorySpans
	ld bc, STORAGE_MODE_LIVE << 8
	ld a, [STORAGE_TARGET]
	call StorageCaptureTowerFactoryGroup
	jr c, StorageAbortTransaction
	call StorageVerifyTowerFactorySpans
	jr c, StorageAbortTransaction
	call StorageXorTowerFactorySpans
	jr StorageScopedCommit

StorageProdSaveTowerFactoryOptions::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBeginIncrementalTransaction
	ret c
	call StorageXorTowerFactorySpans
	ld de, $20
	ld bc, 7
	call StorageCRC32DraftSpanXor
	ld de, $d15
	ld bc, 2
	call StorageCRC32DraftSpanXor
	ld bc, STORAGE_MODE_LIVE << 8
	ld a, [STORAGE_TARGET]
	call StorageCaptureTowerFactoryOptionsGroup
	jmp c, StorageAbortTransaction
	call StorageVerifyTowerFactorySpans
	jmp c, StorageAbortTransaction
	call StorageVerifyOptionsSpans
	jmp c, StorageAbortTransaction
	call StorageXorTowerFactorySpans
	ld de, $20
	ld bc, 7
	call StorageCRC32DraftSpanXor
	ld de, $d15
	ld bc, 2
	call StorageCRC32DraftSpanXor
	jmp StorageScopedCommit

; Independently verify draft options bytes against live WRAM1 sources.
StorageVerifyOptionsSpans:
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld de, $20
	call StorageOffsetPointer ; HL = draft wOptions
	ld d, h
	ld e, l
	ld hl, wOptions
	call StorageReadLiveByte
	res NO_TEXT_SCROLL, a
	ld b, a
	ld a, [de]
	cp b
	jr nz, .fail
	inc hl
	inc de
	ld c, 6
.opt_loop
	call StorageReadLiveByte
	ld b, a
	ld a, [de]
	cp b
	jr nz, .fail
	inc hl
	inc de
	dec c
	jr nz, .opt_loop
	ld hl, wOptions5
	call StorageReadLiveByte
	ld b, a
	ld de, $d15
	call StorageOffsetPointer
	ld a, [hli]
	cp b
	jr nz, .fail
	ld a, b
	xor OPTIONS5_CHECK
	cp [hl]
	jr nz, .fail
	ld a, [STORAGE_GAME_CONTEXT]
	and a
	ret z
	jr StorageVerifyClockSpans
.fail
	scf
	ret

; Independently verify draft Tower/Factory + clock/PRNG bytes against sources.
StorageVerifyTowerFactorySpans:
	ld hl, StorageWorkingSpans + 2 * 7
	ld a, 4
	call StorageVerifyWorkingSpans
	ret c
	; Verify hRandomState (4B at $b9d).
	ld de, $b9d
	call StorageOffsetPointer
	ld d, h
	ld e, l
	ld hl, hRandomState
	ld c, 4
.rng_loop
	ld a, [hli]
	ld b, a
	ld a, [de]
	cp b
	jr nz, StorageVerifyOptionsSpans.fail
	inc de
	dec c
	jr nz, .rng_loop
StorageVerifyClockSpans:
	; Verify sStorageRTC (1B at $17ea) and hRTCDayHi (5B at $17eb).
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sStorageRTC]
	ld b, a
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld de, $17ea
	call StorageOffsetPointer
	ld a, [hli]
	cp b
	jr nz, StorageVerifyOptionsSpans.fail
	ld d, h
	ld e, l
	ld hl, hRTCDayHi
	ld c, 5
.rtc_loop
	ld a, [hli]
	ld b, a
	ld a, [de]
	cp b
	jr nz, StorageVerifyOptionsSpans.fail
	inc de
	dec c
	jr nz, .rtc_loop
	and a
	ret

StorageXorOptionsSpans:
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld de, $20
	ld bc, 7
	call StorageCRC32DraftSpanXor
	ld de, $d15
	ld bc, 2
	call StorageCRC32DraftSpanXor
	ld de, $17ea
	ld bc, 6
	jmp StorageCRC32DraftSpanXor

StorageXorTowerFactorySpans:
	ld a, [STORAGE_TARGET]
	ld [MBC3SRamBank], a
	ld de, $b9d
	ld bc, 4
	call StorageCRC32DraftSpanXor
	ld de, $132d
	ld bc, 888
	call StorageCRC32DraftSpanXor
	ld de, $17ea
	ld bc, 6
	jmp StorageCRC32DraftSpanXor

; Bank of the committed image the live game was admitted from. Carry when
; no complete image is held: a new game before its first save.
StorageCommittedBank:
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 7, a
	jr z, .none
	and 3
	jr z, .none
	ld a, [wStorageSessionMagic]
	cp $53
	jr nz, .from_mask
	ld a, [wStorageSessionMagic + 1]
	cp $56
	jr nz, .from_mask
	ld a, [wStorageSessionBank]
	and a
	ret
.from_mask
	ld a, [STORAGE_ALLOCATION_STATUS]
	and 3
	cp 1
	ld a, 1
	jr nz, .done
	xor a
.done
	and a
	ret
.none
	scf
	ret

; Nc when the saved player ID equals the live one.
StorageProdCompareID::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageCommittedBank
	ret c
	call StorageSelectImage
	ret c
	call StorageImageBase
	ld de, $27 + wPlayerID - wPlayerData
	add hl, de
	ld a, [hli]
	ld d, a
	ld e, [hl]
	ld hl, wPlayerID
	call StorageReadLiveByte
	cp d
	jr nz, .different
	ld hl, wPlayerID + 1
	call StorageReadLiveByte
	cp e
	ret z
.different
	scf
	ret

; Saved party after a Tower, Factory or link flow.
StorageProdLoadPokemonData::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageCommittedBank
	ret c
	call StorageSelectImage
	ret c
	jmp StorageLoadPartyOnly

; New game: disposable working state is cleared, and every complete image
; still on the cartridge keeps owning its PC records until the first save.
StorageProdNewGame::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageBootClockFlags
	push af
	call .init
	pop bc
	ret c
	jr StorageMergeClockFlags
.init
	call StorageInitializeWorking
	ret c
	; Committed-image mask: bit 0 image B, bit 1 image A.
	xor a
	call StorageCheckImage
	sbc a
	inc a
	push af
	ld a, 1
	call StorageCheckImage
	sbc a
	inc a
	add a
	pop bc
	or b
	jmp StorageBuildAdmittedAllocationMap

; Day-count flags recorded since this boot began survive the restore.
StorageBootClockFlags:
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sRTCStatusFlags]
	and $e0
	ret
StorageMergeClockFlags:
	ld a, 1
	ld [MBC3SRamBank], a
	ld a, [sRTCStatusFlags]
	or b
	ld [sRTCStatusFlags], a
	and a
	ret

IF DEF(DYNAMIC_MOVES)
; Staged live move byte -> staged stable word (slot \1). Carry on an unbound
; handle. Handles are never persisted.
MACRO storage_move_to_word
	ld bc, 0
	ld a, [STORAGE_STAGE + 2 + \1]
	and a
	jr z, .store\@
	newfarcall MoveLiveWord
	jr c, .move_fail
.store\@
	ld a, c
	ld [STORAGE_STAGE + 49 + \1 * 2], a
	ld a, b
	ld [STORAGE_STAGE + 50 + \1 * 2], a
ENDM

; Staged stable word (slot \1) -> staged live handle. Carry on rejection.
MACRO storage_word_to_move
	ld a, [STORAGE_STAGE + 49 + \1 * 2]
	ld l, a
	ld a, [STORAGE_STAGE + 50 + \1 * 2]
	ld h, a
	or l
	ld a, 0
	jr z, .put\@
	newfarcall DynAcquireMoveWord
	ret c
.put\@
	ld [STORAGE_STAGE + 2 + \1], a
ENDM

; Count the nonzero staged move words in C.
MACRO storage_count_move
	ld a, [STORAGE_STAGE + 49 + \1 * 2]
	ld b, a
	ld a, [STORAGE_STAGE + 50 + \1 * 2]
	or b
	jr z, .skip\@
	inc c
.skip\@
ENDM
ENDC

; PC record access. DE = pool (1..2) and entry (1..174).
; Decodes into wEncodedBufferMon (47 raw savemon bytes). Carry on failure.
StorageProdReadRecord::
	ld hl, .body
	jmp StorageBracket
.body
	ld a, d
	inc a
	ld [MBC3SRamBank], a
	ld hl, $a000
	ld bc, 47
	ld a, e
	dec a
	call AddNTimes
	ld de, STORAGE_STAGE
	ld bc, 47
	call CopyBytes
	ld hl, STORAGE_STAGE
	call PackedPC_Decode
	ret c
IF DEF(DYNAMIC_MOVES)
	; Reserve every handle first so the acquisitions cannot collect and a
	; failure publishes nothing.
	ld c, 0
FOR storage_slot, 4
	storage_count_move storage_slot
ENDR
	ld a, c
	and a
	jr z, .moves_acquire
	newfarcall DynReserveMoves
	ret c
.moves_acquire
FOR storage_slot, 4
	storage_word_to_move storage_slot
ENDR
ENDC
IF DEF(DYNAMIC_SPECIES)
	; The record keeps a full stable word: bind it to a live handle (the PC
	; buffer owner) before anything is published to the caller's buffer.
	ld a, [STORAGE_STAGE + 47]
	ld l, a
	ld a, [STORAGE_STAGE + 48]
	ld h, a
	ld b, SPECIES_OWNER_PC
	newfarcall DynAcquireWord
	ret c
	ld [STORAGE_STAGE], a
	ld b, a
	ld a, [STORAGE_STAGE + 29]
	cp EGG
	jr z, .tag_done
	ld a, b ; the list tag mirrors the live species byte
	ld [STORAGE_STAGE + 29], a
.tag_done
ENDC
	ld hl, STORAGE_STAGE
	ld de, wEncodedBufferMon
	ld b, 47
.copy
	ld a, [hli]
	ld c, a
	ld a, 1
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	ld a, 5
	ldh [rSVBK], a
	inc de
	dec b
	jr nz, .copy
	and a
	ret

; BC = zero-based visible slot. The 47 raw bytes in wEncodedBufferMon are
; checked, packed and published copy-on-write. Carry with A=1 when a save
; is needed to free entries, A=2 when none can be freed. A rebuilt map
; then releases the entry the slot no longer references.
StorageProdWriteRecord::
	ld hl, .body
	jmp StorageBracket
.body
	push bc
	ld hl, wEncodedBufferMon
	ld de, STORAGE_STAGE
	ld b, 47
.copy
	ld a, 1
	ldh [rSVBK], a
	ld a, [hli]
	ld c, a
	ld a, 5
	ldh [rSVBK], a
	ld a, c
	ld [de], a
	inc de
	dec b
	jr nz, .copy
	ld hl, STORAGE_STAGE
IF DEF(DYNAMIC_SPECIES)
	; The live byte is a handle: store the stable word, never the handle.
	ld a, 1
	ld [STORAGE_OWNER_MODE], a
	ld a, [hl]
	call StorageResolveSpeciesID
IF DEF(DYNAMIC_MOVES)
	jmp c, .fail
ELSE
	jr c, .fail
ENDC
	ld a, l
	ld [STORAGE_STAGE + 47], a
	ld a, h
	ld [STORAGE_STAGE + 48], a
	; The list tag mirrors the species; on the wire it follows the word.
	ld a, [STORAGE_STAGE + 29]
	cp EGG
	jr z, .tag_done
	ld a, l
	ld [STORAGE_STAGE + 29], a
.tag_done
ELSE
	ld a, [hl]
	ld [STORAGE_STAGE + 47], a
ENDC
IF DEF(DYNAMIC_MOVES)
	; Live move bytes are handles: store the stable words, never handles.
FOR storage_slot, 4
	storage_move_to_word storage_slot
ENDR
	jr .moves_done
.move_fail
	jr .fail
.moves_done
ELSE
	ld a, [STORAGE_STAGE + 2]
	ld [STORAGE_STAGE + 49], a
	ld a, [STORAGE_STAGE + 3]
	ld [STORAGE_STAGE + 51], a
	ld a, [STORAGE_STAGE + 4]
	ld [STORAGE_STAGE + 53], a
	ld a, [STORAGE_STAGE + 5]
	ld [STORAGE_STAGE + 55], a
	xor a
	ld [STORAGE_STAGE + 50], a
	ld [STORAGE_STAGE + 52], a
	ld [STORAGE_STAGE + 54], a
	ld [STORAGE_STAGE + 56], a
ENDC
IF !DEF(DYNAMIC_SPECIES)
	xor a
	ld [STORAGE_STAGE + 48], a
ENDC
	ld a, [STORAGE_STAGE + 29]
	sub EGG
	jr z, .egg
	ld a, 1
.egg
	; a = 0 for an egg, 1 for a normal mon
	xor 1
	ld [STORAGE_STAGE + 57], a
	ld hl, STORAGE_STAGE
	call PackedPC_Encode
	jr c, .fail
	pop bc
	push bc
	call StorageCOWPutRecord
	jr nc, .cow_ok
	cp 1
	jr nz, .cow_fail
	call StorageReclaimPingPongSlack
	jr c, .cow_fail
	pop bc
IF DEF(DYNAMIC_SPECIES) || DEF(DYNAMIC_MOVES)
	jmp .body
ELSE
	jr .body
ENDC
.cow_ok
	pop bc
	jr StorageRebuildMap
.cow_fail
	pop bc
	scf
	ret
.fail
	pop bc
	ret

; Release or swap visible slots, then drop references that vanished.
StorageProdReleaseSlot::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageReleaseWorkingSlot
	ret c
	jr StorageRebuildMap

StorageProdSwapSlots::
	ld hl, .body
	jmp StorageBracket
.body
	jmp StorageSwapWorkingSlots

; Rebuild the allocation map from the committed images and the working
; directory, with the mask the live game was admitted with.
StorageRebuildMap:
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 7, a
	jr z, .unavailable
	and 3
	jmp StorageBuildAdmittedAllocationMap
.unavailable
	and a
	ret

; Preserves BC, DE and HL.
StorageProdRebuildMap::
	push hl
	push de
	push bc
	ld hl, .body
	call StorageBracket
	pop bc
	pop de
	pop hl
	ret
.body
	call StorageRebuildMap
	ret c
	ld a, [STORAGE_ALLOCATION_STATUS]
	cp $83
	jr nz, .done
	ld a, [wStorageSessionMagic]
	cp $53
	jr nz, .done
	ld a, [wStorageSessionMagic + 1]
	cp $56
	jr nz, .done
	ld a, [wStorageSessionFlags]
	bit 1, a
	jr nz, .done
	call StorageCountTotalFreeSlots
	ld a, d
	and a
	jr nz, .done
	ld a, e
	cp 28
	jr nc, .done
	call StorageReclaimPingPongSlack
.done
	and a
	ret

; A = unreserved entries beyond the safety slack, saturated at 255. Zero
; while allocation is unavailable. Preserves BC, DE and HL.
StorageProdFreeEntries::
	push hl
	push de
	push bc
	ld hl, .body
	call StorageBracket
	pop bc
	pop de
	pop hl
	ret
.body
	ld a, [STORAGE_ALLOCATION_STATUS]
	bit 7, a
	jr z, .none
	ld a, 2
	ldh [rSVBK], a
	ld hl, STORAGE_ALLOCATION
	ld b, 22
	call StorageCountBits
	ld c, a
	ld b, 22
	call StorageCountBits
	ld b, a
	ld a, 5
	ldh [rSVBK], a
	; free = 348 - (used1 + used2); each pool contributes 174 - used.
	ld a, MONDB_ENTRIES
	sub c
	ld c, a
	ld a, MONDB_ENTRIES
	sub b
	add c
	jr nc, .slack
	ld a, 255
.slack
	sub MIN_MONDB_SLACK
	ret nc
.none
	xor a
	and a
	ret

; HL bitmap, B bytes -> A set bits (WRAM bank selected by the caller).
StorageCountBits:
	ld e, 0
.byte
	ld a, [hli]
	ld d, 8
.bit
	rra
	jr nc, .clear
	inc e
.clear
	dec d
	jr nz, .bit
	dec b
	jr nz, .byte
	ld a, e
	ret

; Saved Hall of Fame team C (0 latest, 1 first) into wOTPartyMons as the
; 104-byte display team. Carry when absent.
StorageProdLoadHallTeam::
	ld hl, .body
	jmp StorageBracket
.body
	call StorageCommittedBank
	ret c
	ld de, wOTPartyMons
	jmp StorageLoadHallTeam
