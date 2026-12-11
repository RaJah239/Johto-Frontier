CheckCurPartyMonFainted:
	ld hl, wPartyMon1HP
	ld de, PARTYMON_STRUCT_LENGTH
	ld b, $0
.loop
	ld a, [wCurPartyMon]
	cp b
	jr z, .skip
	ld a, [hli]
	or [hl]
	jr nz, .notfainted
	dec hl

.skip
	inc b
	ld a, [wPartyCount]
	cp b
	jr z, .done
	add hl, de
	jr .loop

.done
	scf
	ret

.notfainted
	and a
	ret

SwapStorageBoxSlots:
; Swaps slots from de to bc. Preserves de, while bc is changed to a proper slot
; if c is 0, otherwise preserved. Equivalent to bc->de except c may be 0 to mean
; "put anywhere in the party/box". Returns the following in a:
; 0: Successful swap
; 1: Save is required to perform the swap
; 2: The party is full
; 3: The box is full
; 4: Doing this would remove the last healthy mon in party
; 5: Can't move partymon to Box, because they're holding Mail.
	; Compare source->dest to see if we're "moving" something with itself.
	ld h, -1
	ld a, b
	cp d
	ld a, c
	jr nz, .not_equal
	ld h, e
	cp e
	jr nz, .not_equal
.done
	xor a
	ret
.not_equal
	; Convert destination slot 0 to a real destination, if we can.
	push de
	and a ; a is c from beforehand.
	jr nz, .got_dest

	ld e, PARTY_LENGTH
	ld a, b
	and a
	jr z, .dest_loop
	ld e, MONS_PER_BOX
.dest_loop
	inc c
	call GetStorageBoxMon
	jr z, .got_dest
	ld a, c
	cp h
	jr nz, .dest_next

	; We encountered our current entry while seeking for blank entries. This
	; basically makes this a no-op (since there's no earlier blank entry), so
	; return early.
	pop de
	jr .done

.dest_next
	cp e
	jr nz, .dest_loop

	; Party (or Box) is full
	pop de
	cp MONS_PER_BOX
	ld a, 2
	ret c
	inc a
	ret

.got_dest
	pop de

	; Now that we have proper slots, preserve bcde from this point.
	push de
	push bc
	call .do_it
	pop bc
	pop de
	ret

.do_it
	; If d<b, swap bc and de. The reason for this is that we want to handle
	; party->box movement the same way as box->party.
	ld a, d
	cp b
	jr nc, .dont_swap
	push bc
	ld b, d
	ld c, e
	pop de
.dont_swap
	; At this point, b<=d. So if d is party, we're swapping party members, and
	; if b is nonparty (i.e. >0), we're swapping between box slots.
	; Otherwise, we're swapping a party slot bc to box slot de.
	ld a, d
	and a
	jr z, .party_swap
	ld a, b
	and a
	jr nz, .box_swap

	; We're swapping a party and box slot. First, verify that we're not losing
	; our last healthy mon and that the partymon isn't holding Mail.
	push de
	push bc
	ld a, c

	; This is required for CheckCurPartyMonFainted
	dec a
	ld [wCurPartyMon], a

	; Is the party slot occupied? Also writes the partymon to wBufferMon.
	call GetStorageBoxMon
	jr z, .not_last_healthy

	; Check if the partymon is holding Mail. We can't store Mail in a Box.
	ld a, [wBufferMonItem]
	call ItemIsMail_a
	ld a, 5
	jr c, .pop_bcde_and_return

	; Otherwise, check if it is our last healthy mon.
	call CheckCurPartyMonFainted
	jr nc, .not_last_healthy

	; Check if the box mon is healthy.
	pop bc
	pop de
	push de
	push bc
	push bc
	ld b, d
	ld c, e
	call GetStorageBoxMon
	jr z, .no_boxmon
	ld hl, wBufferMonHP
	ld a, [hli]
	or [hl]
.no_boxmon
	pop bc

	; Ensure that we return with wTempMon pointing towards the partymon.
	push af
	call GetStorageBoxMon
	pop af
	jr nz, .not_last_healthy

	; Doing this would lose us our last healthy mon, so abort.
	ld a, 4
.pop_bcde_and_return
	pop bc
	pop de
	ret

.not_last_healthy
	pop bc ; party slot
	pop hl ; box slot
	push hl
	push bc
	ld b, h
	ld c, l
	call GetStorageBoxPointer ; de = the box slot's current pointer
	pop bc
	pop hl
	push de ; previous pointer
	push bc ; party slot
	ld b, h
	ld c, l ; box slot
	ld a, [wBufferMonSlot]
	and a
	jr z, .empty_party_slot
	; Copy the party mon into the box slot copy-on-write. Nothing changes if
	; this fails, and the box mon stays where it is.
	call StoreBufferMonInBox
	jr nc, .stored
	pop bc
	pop de
	ld a, 1
	ret

.empty_party_slot
	call ReleaseBoxSlot
	jr nc, .stored
	pop bc
	pop de
	ld a, 1
	ret
.stored
	; Now write the previous box mon to the party, then we're done.
	pop bc
	pop de
	call SetStorageBoxPointer
	xor a
	ret

.party_swap
	; Check if we're placing a mon in a blank party slot. This means we're
	; shifting every other party member upwards, placing the held mon last.
	ld a, [wPartyCount]
	cp c
	jr c, .shift
	call SwapPartyMons
	xor a
	ret

.shift
	; Shift the held mon until it's last in the party.
	ld c, e
	call ShiftPartySlotToEnd
	xor a
	ret

.box_swap
	; Swaps box slot A in bc and box slot B in de.
	call BoxSlotToVirtual
	push bc
	ld b, d
	ld c, e
	call BoxSlotToVirtual
	ld d, b
	ld e, c
	pop bc
	newfarcall StorageProdSwapSlots
	sbc a
	and 1 ; save required if the directory refused
	ret

BoxSlotToVirtual:
; Converts box b (1-based) slot c (1-based) in bc to the zero-based visible
; slot 0-319. Preserves de.
	push de
	ld e, c
	dec e
	ld d, 0
	ld a, b
	dec a
	ld hl, 0
	ld bc, MONS_PER_BOX
	call AddNTimes
	add hl, de
	ld b, h
	ld c, l
	pop de
	ret

ReleaseBoxSlot:
; Empties box b slot c. Preserves bc.
	push bc
	call BoxSlotToVirtual
	newfarcall StorageProdReleaseSlot
	pop bc
	ret

StoreBufferMonInBox:
; Writes wBufferMon to box b slot c copy-on-write. Returns c on failure with
; nothing changed. Leaves wBufferMon decoded as it found it.
	push bc
	call EncodeBufferMonLayout
	pop bc
	call BoxSlotToVirtual
	newfarcall StorageProdWriteRecord
	push af
	call DecodeBufferMonLayout
	pop af
	ret

SwapPartyMonMail:
	push hl
	push de
	push bc
	dec c
	dec e
	ld d, c
	jr DoMailSwap

SwapPartyMons:
; Swap 1-indexed partymon c and e. Preserves bc, de, hl.
; Also used by the party menu's switch (_SwitchPartyMons).
	push hl
	push de
	push bc
	ld a, [wSelectedFollower]
	cp c
	jr z, .follower_from
	cp e
	jr nz, .follower_done
	ld a, c
	jr .save_follower
.follower_from
	ld a, e
.save_follower
	ld [wSelectedFollower], a
.follower_done
	dec c
	dec e
	ld d, c

	; Swap partymon struct
	ld hl, wPartyMon1
	ld bc, PARTYMON_STRUCT_LENGTH
	call DoPartySwap

	; Swap nickname
	ld hl, wPartyMonNicknames
	ld c, MON_NAME_LENGTH
	call DoPartySwap

	; Swap OT name
	ld hl, wPartyMonOTs
	ld c, NAME_LENGTH
	call DoPartySwap

	; Swap alt species
	ld hl, wPartySpecies
	ld c, 1
	call DoPartySwap

	; fallthrough
DoMailSwap:
	; Swap Mail
	ld a, BANK(sPartyMon1Mail)
	call OpenSRAM
	ld hl, sPartyMon1Mail
	ld bc, MAIL_SRAM_STRUCT_LENGTH
	call DoPartySwap
	call CloseSRAM
	jmp PopBCDEHL

DoPartySwap:
; Swaps bc bytes between hl+d*bc and hl+e*bc
	; Get pointers to swap
	push de
	push hl
	ld a, d
	call AddNTimes
	ld a, e
	ld d, h
	ld e, l
	pop hl
	call AddNTimes

	; Now hl and de points to which bytes to swap
	push de
	ld de, wSwitchMonBuffer
	push bc
	push hl
	call CopyBytes
	pop de
	pop bc
	pop hl
	push hl
	push bc
	call CopyBytes
	pop bc
	pop de
	ld hl, wSwitchMonBuffer
	call CopyBytes
	pop de
	ret

NewStorageBoxPointer:
; Sets bcde to an unused box storage location. Preserves wBufferMon. Returns:
; nc|z: Active box has free space
; nc|nz: Active box full, space found elsewhere
; c|z: Storage System filled completely.
; c|nz: Storage System has space, but the database is full. Save to free space.
	; Figure out if we have space in the storage system. Check active box first,
	; then other boxes in sequence until we loop back to the active box. We loop
	; upwards, despite downwards generally being more efficient for UI benefit,
	; since we want to place mons starting at the beginning of a box, rather
	; than the end).
	ld a, [wCurBox]
	inc a
	ld b, a
	ld d, NUM_BOXES
.outer_loop
	ld c, 1
.inner_loop
	push de
	call GetStorageBoxPointer
	ld a, e
	pop de
	and a
	jr z, .found_free_space
	ld a, c
	inc c
	cp MONS_PER_BOX
	jr nz, .inner_loop
	ld a, b
	inc b
	cp NUM_BOXES
	jr nz, .dont_wrap_box
	ld b, 1
.dont_wrap_box
	dec d
	jr nz, .outer_loop

	; Storage system completely filled.
	scf
	ret

.found_free_space
	; Check if there's a free database entry.
	call NewStoragePointer
	jr nc, .storage_ok

	; If we still have no space left, we need to save.
	or 1
	scf
	ret

.storage_ok
	; Returns z if the new storage was found in our active box, nz otherwise.
	; Always return nc.
	ld a, [wCurBox]
	inc a
	cp b
	ret z
	or 1
	ret

NewStoragePointer:
; Returns c if no entry can be reserved: a save is needed to free some.
; Preserves wBufferMon.
	call _CheckFreeDatabaseEntries
	and a
	jr nz, .found
	call FlushStorageSystem
	call _CheckFreeDatabaseEntries
	and a
	jr nz, .found
	ld a, 1
	scf
	ret
.found
	xor a
	ret

FlushStorageSystem:
; Drops references that no longer exist.
	farjp StorageProdRebuildMap

GetStorageBoxPointer:
; Returns the pokedb bank+entry in de for box b, slot c.
	; Ensure that we're dealing with an actual box and not a partymon.
	ld a, b
	and a
.crash
	jr z, .crash

	ld a, BANK(sNewBox1)
	call OpenSRAM

	push hl
	push bc
	ld a, b
	ld hl, sNewBox1Entries - (sNewBox2 - sNewBox1)
	ld bc, sNewBox2 - sNewBox1
	call AddNTimes
	pop bc
	push bc
	dec c
	ld b, 0
	push hl
	add hl, bc
	ld e, [hl]
	pop hl
	ld c, sNewBox1Banks - sNewBox1Entries
	add hl, bc
	pop bc
	push bc
	dec c
	ld d, 1 ; will cause a useless bankswitch in flag checking, but that's OK
	ld b, CHECK_FLAG
	predef SmallFarFlagAction
	pop bc
	jr z, .got_bank
	inc d
.got_bank
	pop hl
	jmp CloseSRAM

UpdateStorageBoxMonFromTemp:
; Updates storage pointed to by wBufferMonBox+wBufferMonSlot with content in
; wBufferMon. Boxes are written copy-on-write. Returns z if successful.
	ld a, [wBufferMonSlot]
	ld c, a
	ld a, [wBufferMonBox]
	ld b, a
	and a
	jr z, CopyBetweenPartyAndTemp
	call StoreBufferMonInBox
	sbc a
	and 1
	ret

RemoveStorageBoxMon:
; Erases box b slot c.
	ld a, b
	and a
	jmp nz, ReleaseBoxSlot
	ld e, 0
	; fallthrough
SetStorageBoxPointer:
; Sets party slot c to have storage pointer de, or empties the slot
; (shifting later party members upwards) if de is a null slot.
	push hl
	push de
	push bc

	; Get the mon from storage for party writing.
	call GetStorageMon
	jr nz, .not_empty

	; First, shift this partymon to the end, effectively shifting everything
	; past it upwards.
	call ShiftPartySlotToEnd

	; Then delete the partymon.
	ld hl, wPartyCount
	dec [hl]
	ld c, [hl]
	ld b, 0
	ld hl, wPartySpecies
	add hl, bc
	ld [hl], -1
	jmp PopBCDEHL

.not_empty
	; If this slot was previously empty, we'll append it to the party end.
	ld a, [wPartyCount]
	cp c
	jr nc, .partyslot_not_empty
	inc a
	ld c, a
	ld [wPartyCount], a
	ld l, a
	ld h, 0
	ld de, wPartySpecies
	add hl, de
	ld [hl], -1

.partyslot_not_empty
	; b is 0 from earlier, from referencing the party.
	call CopyBetweenPartyAndTemp
	jmp PopBCDEHL

ShiftPartySlotToEnd:
; Shift party slot c until the end.
	ld a, [wPartyCount]
	cp c
	ret z
	ld e, c
	inc c
	call SwapPartyMons
	jr ShiftPartySlotToEnd

CopyBetweenPartyAndTemp:
; Copies between partymon c (1-indexed) and temp. Doesn't preserve registers.
; Note that this will not update the party count if adding a new mon.
; If bit 7 of b is set, copies between wOTPartyMons instead of wPartyMons.
; If bit 0 of b is set, copies from party to temp, otherwise the reverse.
	dec c
	ld hl, wPartyMon1
	ld de, wBufferMon
	ld a, PARTYMON_STRUCT_LENGTH
	call .Copy

	ld hl, wPartyMonNicknames
	ld de, wBufferMonNickname
	ld a, MON_NAME_LENGTH
	call .Copy

	ld hl, wPartyMonOTs
	ld de, wBufferMonOT
	ld a, NAME_LENGTH
	call .Copy

	ld hl, wPartySpecies
	ld de, wBufferMonAltSpecies
	ld a, 1
	; fallthrough
.Copy:
; Copies c bytes from hl+c*a to de if b is 1, otherwise the reverse.
	push bc
	bit 7, b
	jr z, .got_party

	; Copies from OT party instead.
	push bc
	ld bc, wOTPartyMons - wPartyMons
	add hl, bc
	pop bc
.got_party
	ld b, 0
	push af
	call AddNTimes
	pop af
	pop bc
	push bc
	ld c, a
	bit 0, b
	call z, SwapHLDE
	ld b, 0
	call CopyBytes
	pop bc
	ret

EncodeBufferMonLayout:
; Lays party_struct wBufferMon out in-place as savemon_struct wEncodedBufferMon.
; Bytes identical to both structs do not need encoding.

	; Convert 4 PP bytes to 1 PP Up byte.
	ld hl, wBufferMonPP
	ld b, NUM_MOVES
	ld d, h
	ld e, l
.loop
	ld a, [de]
	srl [hl]
	srl [hl]
	and %11000000
	or [hl]
	ld [hl], a
	inc de
	dec b
	jr nz, .loop

	; Shift everything after PP Ups backwards.
	ld hl, wBufferMonHappiness
	ld de, wEncodedBufferMonHappiness
	ld bc, wEncodedBufferMonAltSpecies - wEncodedBufferMonHappiness
	call CopyBytes

	ld a, [wBufferMonAltSpecies]
	ld [wEncodedBufferMonAltSpecies], a

	; Move name-related bytes.
	ld hl, wBufferMonNickname
	ld de, wEncodedBufferMonNickname
	ld bc, MON_NAME_LENGTH - 1
	call CopyBytes
	ld hl, wBufferMonOT
	ld de, wEncodedBufferMonOT
	ld bc, PLAYER_NAME_LENGTH - 1
	call CopyBytes

	ret

DecodeBufferMonLayout:
; Lays savemon_struct wEncodedBufferMon out as party_struct wBufferMon. Returns nz.
	; Copy nickname and OT back to its original place. We need to do this backwards
	; due to overlap between wEncodedBufferMon(Nickname|OT) and wBufferMon(Nickname|OT).
	ld hl, wEncodedBufferMonOT + PLAYER_NAME_LENGTH - 2
	ld de, wBufferMonOT + PLAYER_NAME_LENGTH - 1
	lb bc, 2, PLAYER_NAME_LENGTH - 1

.outer_loop
	ld a, "@"
	ld [de], a
	dec de
.inner_loop
	ld a, [hld]
	ld [de], a
	dec de
	dec c
	jr nz, .inner_loop

	; If this is the first time we leave the loop, do mon nickname now.
	dec b
	ld de, wBufferMonNickname + MON_NAME_LENGTH - 1
	ld c, MON_NAME_LENGTH - 1
	jr nz, .outer_loop

	; Shift data past PP to leave room for PP data.
	; AltSpecies is after stats when decoded, so handle that first separately.
	ld hl, wEncodedBufferMonAltSpecies
	ld de, wBufferMonAltSpecies
	ld a, [hld]
	ld [de], a
	ld de, wBufferMonLevel
	lb bc, NUM_MOVES, wEncodedBufferMonLevel - wEncodedBufferMonPPUps
.reverse_copybytes_loop
	ld a, [hld]
	ld [de], a
	dec de
	dec c
	jr nz, .reverse_copybytes_loop

	; Write PP Up data.
	ld a, [hl]
.pp_loop
	push af
	and %11000000
	ld [de], a
	pop af
	add a
	add a
	dec de
	dec b
	jr nz, .pp_loop

	jr SetTempPartyMonData

INCLUDE "data/pc/bad_egg.asm"

SetTempPartyMonData:
	; Calculate stats
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	ld b, TRUE
	ld hl, wBufferMonEVs - 1
	ld de, wBufferMonMaxHP
	ld a, [wBufferMonLevel]
	ld [wCurPartyLevel], a
	predef CalcMonStats

	; Reset status condition
	xor a
	ld [wBufferMonStatus], a

	; Set HP to full
	ld hl, wBufferMonMaxHP
	ld de, wBufferMonHP
	ld a, [hli]
	ld [de], a
	inc de
	ld a, [hl]
	ld [de], a

	; Eggs have 0 current HP
	ld a, [wBufferMonAltSpecies]
	cp EGG
	jr nz, .not_egg
	xor a
	ld [de], a
	dec de
	ld [de], a

.not_egg
	ld hl, wBufferMonMoves
	ld de, wBufferMonPP
	newfarcall RestoreBufferPP
	or 1
	ret

EnsureStorageSpace:
; Returns z if we have at least a unallocated storage entries left. This
; exists because rebuilding the map costs time, so we avoid it if we can.
	ld b, a

	; First, check if we have enough entries without rebuilding.
	push bc
	call _CheckFreeDatabaseEntries
	pop bc
	cp b
	sbc a
	ret z

	; Try again, this time with a rebuilt map.
	push bc
	call CheckFreeDatabaseEntries
	pop bc
	cp b
	sbc a
	ret

CheckFreeDatabaseEntries:
; Returns amount of unused storage entries left, or 255 if 255+. We don't
; really care if we have 255 or 314 entries left, only if we're running low.
	call FlushStorageSystem
	; fallthrough
_CheckFreeDatabaseEntries:
	farjp StorageProdFreeEntries

InitializeBoxes:
; Initializes the Storage System boxes as empty with default names and themes.
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld b, NUM_BOXES
	ld hl, sNewBox1
.name_loop
	push bc
	ld e, b
	ld bc, sNewBox1Name - sNewBox1
	xor a
	call ByteFill
	push hl
	push de
	ld de, .Box
	call CopyName2
	dec hl
	pop de
	ld a, NUM_BOXES + 1
	sub e
	sub 10
	jr c, .next
	ld [hl], "1"
	inc hl
	sub 10
.next
	ld [hli], a
	ld [hl], "@"
	pop hl
	ld c, sNewBox2 - sNewBox1Name
	add hl, bc
	pop bc
	dec b
	jr nz, .name_loop

	ld de, BillsPC_DefaultBoxThemes
	ld hl, sNewBox1Theme
.theme_loop
	ld a, [de]
	inc de
	inc a
	jr z, .done
	dec a
	ld [hl], a
	ld bc, sNewBox2 - sNewBox1
	add hl, bc
	jr .theme_loop
.done
	jmp CloseSRAM
.Box:
	db "BOX @"

INCLUDE "data/pc/default_box_themes.asm"

_PointBoxTheme:
; Return's [wCurBox]'s theme pointer in hl.
; Also opens [wCurBox]'s SRAM bank.
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld hl, sNewBox1Theme
	ld a, [wCurBox]
	ld bc, sNewBox2 - sNewBox1
	jmp AddNTimes

GetBoxTheme:
; Returns [wCurBox]'s theme in a.
	call _PointBoxTheme
	ld a, [hl]
	jmp CloseSRAM

SetBoxTheme:
; Sets [wCurBox]'s theme to a.
	push af
	call _PointBoxTheme
	pop af
	ld [hl], a
	jmp CloseSRAM

GetBoxName:
; Writes name of box b to string buffer 1.
	ld c, 0
	call CopyBoxName

	; Ensure that there's a terminator at the end. This isn't included as part
	; of saved box name.
	ld a, "@"
	ld [wStringBuffer1 + BOX_NAME_LENGTH], a
	ret

SetBoxName:
; Writes name from string buffer 1 to box b.
	ld c, 1
	; fallthrough
CopyBoxName:
; Copies between box b and string buffer 1 depending on value of c.
; c=0: Copy from box b to string buffer 1.
; c=1: Copy from string buffer 1 to box b.
	ld a, BANK(sNewBox1)
	call OpenSRAM
	ld hl, sNewBox1Name
	ld a, b
	dec a
	push bc
	ld bc, sNewBox2 - sNewBox1
	call AddNTimes
	pop bc
	ld de, wStringBuffer1
	dec c
	call z, SwapHLDE
	ld bc, BOX_NAME_LENGTH
	call CopyBytes
	jmp CloseSRAM

PrevStorageBoxMon:
; Reads wBufferMonBox+wBufferMonSlot and attempts to load a previous mon.
; Returns nz upon success, otherwise z. If there is no previous mon,
; wBufferMonBox+wBufferMonSlot is unchanged.
	push bc
	ld a, [wBufferMonSlot]
	ld b, a
	ld c, a
.loop
	dec c
	jr z, .restore_slot
	push bc
	ld a, [wBufferMonBox]
	ld b, a
	call GetStorageBoxMon
	pop bc
	jr nz, .done
	jr .loop
.restore_slot
	ld a, b
	ld [wBufferMonSlot], a
.done
	pop bc
	ret

NextStorageBoxMon:
; Reads wBufferMonBox+wBufferMonSlot and attempts to load the next mon.
; Returns nz upon success, otherwise z. If there is no next mon,
; wBufferMonBox+wBufferMonSlot is unchanged.
	push bc
	ld a, [wBufferMonSlot]
	ld b, a
	ld c, a
.loop
	ld a, c
	inc c
	cp MONS_PER_BOX
	jr z, .restore_slot
.get_storage
	push bc
	ld a, [wBufferMonBox]
	ld b, a
	call GetStorageBoxMon
	pop bc
	jr nz, .done
	; If we're dealing with a party, we ran past the amount of mons we have.
	ld a, [wBufferMonBox]
	and $7f
	jr nz, .loop
	; fallthrough
.restore_slot
	ld a, b
	ld [wBufferMonSlot], a
.done
	pop bc
	ret

GetStorageBoxMon:
; Reads storage bank+entry from box b slot c and put it in wBufferMon.
; This function supports handling the OT party by setting b to $80.
; If there is a checksum error, put Bad Egg data in wBufferMon instead.
; Returns c in case of a Bad Egg, z if the requested mon doesn't exist,
; nz|nc otherwise. If b==0, read from party list. c is 1-indexed.
	xor a
	ld [wBufferMonSlot], a
	; Check if we're reading party or box data.
	ld a, b
	ld [wBufferMonBox], a
	and $7f
	jr z, .read_party
	push de
	call GetStorageBoxPointer
	call GetStorageMon
	pop de
	ret z
	ld a, c
	ld [wBufferMonSlot], a
	ret

.read_party
	and a
	ld a, [wPartyCount]
	jr z, .got_partycount
	ld a, [wOTPartyCount]
.got_partycount
	cp c
	jr nc, .party_not_empty
	xor a
	ret
.party_not_empty
	ld a, c
	ld [wBufferMonSlot], a
	push hl
	push de
	push bc
	inc b
	call CopyBetweenPartyAndTemp

	; Calculate stats
	ld a, [wBufferMonSpecies]
	ld [wCurSpecies], a
	call GetBaseData
	or 1
	jmp PopBCDEHL

GetStorageMon:
; Reads storage pool d, entry e and put it in wBufferMon.
; If there is a checksum error, put Bad Egg data in wBufferMon instead.
; Returns c in case of a Bad Egg, z if the requested mon doesn't exist,
; nz|nc otherwise.
	push hl
	push de
	push bc
	ld a, e
	and a
	jr z, .done ; null entry
	newfarcall StorageProdReadRecord
	jr c, .bad_egg
	call DecodeBufferMonLayout
	jr .done
.bad_egg
	ld hl, BadEgg
	ld de, wBufferMon
	ld bc, BadEggEnd - BadEgg
	call CopyBytes
IF DEF(DYNAMIC_SPECIES)
	ld a, DITTO ; the record holds a static ID
	static_to_live SPECIES_OWNER_PC
	jr nc, .bad_egg_species
	ld a, EGG ; no handle: stay a plain Egg
.bad_egg_species
	ld [wBufferMonSpecies], a
ENDC
IF DEF(DYNAMIC_MOVES)
	; The template's one move is a static ID: give it a live handle.
	ld hl, TACKLE
	newfarcall DynAcquireMoveWord
	jr nc, .bad_egg_move
	xor a ; no handle: the Bad Egg knows no move
.bad_egg_move
	ld [wBufferMonMoves], a
ENDC
	call SetTempPartyMonData
	scf
.done
	jmp PopBCDEHL
