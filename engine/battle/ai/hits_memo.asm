; The 1-on-1 sim works out both sides' hits (MSim_ComputeEnemyHits,
; MSim_ComputePlayerHits) again and again for the same two mons: after each
; boost of a set-up plan, for each reply of the player's, and so on. The last
; MSIM_MEMO_ENTRIES results are kept with everything they depend on that can
; change while the AI thinks, and used again only when all of it is the same.

; the shared bytes, then each side's own (MemoSharedBytes, MemoSideRanges)
DEF MSIM_MEMO_SHARED EQU 6
DEF MSIM_MEMO_SIDE   EQU 12
	assert MSIM_MEMO_KEY + 1 + MSIM_MEMO_SHARED + 2 * MSIM_MEMO_SIDE == MSIM_MEMO_ENTRY

MACRO memo_key ; address, length: go on comparing hl (the entry) with it
	ld de, \1
	ld c, \2
	call MemoCompare
	ret nz
ENDM

MACRO memo_store_key
	ld de, \1
	ld c, \2
	call MemoCopy
ENDM

MACRO memo_key_wram0
; \1 = the macro. What the hits depend on, the likeliest differences first.
; (The enemy mon and Neutralizing Gas are in WRAMX: separate.)
	\1 wEnemyStats, wEnemyEvaLevel + 1 - wEnemyStats ; and the player's stages
	\1 wPlayerSubStatus1, wEnemyDisabledMove + 1 - wPlayerSubStatus1
	\1 wPlayerStats, NUM_BATTLE_STATS * 2
	\1 wBattleMonSpecies, wBattleMonStructEnd - wBattleMonSpecies
	\1 wPlayerSubstituteHP, 2 ; and wEnemySubstituteHP
	\1 wPlayerScreens, 2 ; and wEnemyScreens
	\1 wDisabledMove, 1
	\1 wCurEnemyMoveNum, 1
	\1 wBattleWeather, 1
	\1 wCriticalHit, 1
	\1 wTrickRoomCount, 1
ENDM

	assert wEnemySubstituteHP == wPlayerSubstituteHP + 1
	assert wEnemyScreens == wPlayerScreens + 1
	assert (wEnemyEvaLevel + 1 - wEnemyStats) + (wEnemyDisabledMove + 1 - wPlayerSubStatus1) + NUM_BATTLE_STATS * 2 + (wBattleMonStructEnd - wBattleMonSpecies) + 9 + (wEnemyMonStructEnd - wEnemyMonSpecies) + 1 == MSIM_MEMO_KEY

MSim_MemoBegin::
; (MSim_Begin) Forget the hits kept before this turn's thinking: what isn't in
; their key may have changed since (AI_SimMoveChoice kept wMSimActiveCached's
; hits earlier in the same think).
	ld a, [wMSimActiveCached]
	and a
	ret nz
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	xor a
	ld [wMSimMemoCount], a
	ld [wMSimMemoNext], a
	pop af
	ldh [rSVBK], a
	ret

MSim_MemoHits::
; The hits of side a (MSIM_SIDE_ENEMY, MSIM_SIDE_PLAYER): kept ones for the
; same state, or else worked out now (MSim_WorkOut*Hits) and kept.
	ld b, a
	ld a, [wMSimT1Kind]
	cp MSIM_T1_CAPTURE
	jr z, MemoWorkOut ; (the move's damage goes elsewhere)
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	push bc
	call MemoFind
	pop bc
	ld a, b
	inc a ; (bit 0: the enemy's hits are kept, bit 1: the player's)
	and [hl]
	jr z, .work_out
	; kept: put them back
	inc hl
	call MemoSharedMasks
.load_shared
	call MemoNextShared
	push bc
	push hl
	ld a, [hl]
	ld h, d
	ld l, e
	call MemoMerge
	pop hl
	pop bc
	inc hl
	dec b
	jr nz, .load_shared
	call MemoSideRanges
.load_range
	call MemoNextRange
	jr z, .loaded
.load
	ld a, [hli]
	ld [de], a
	inc de
	dec c
	jr nz, .load
	jr .load_range
.loaded
	pop af
	ldh [rSVBK], a
	ret

.work_out
	pop af
	ldh [rSVBK], a
	push bc
	call MemoWorkOut
	pop bc
	ldh a, [rSVBK]
	push af
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	ld hl, wMSimMemoEntry
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	inc a
	or [hl]
	ld [hli], a
	call MemoSharedMasks
.store_shared
	call MemoNextShared
	push bc
	ld a, [de]
	call MemoMerge
	pop bc
	inc hl
	dec b
	jr nz, .store_shared
	call MemoSideRanges
.store_range
	call MemoNextRange
	jr z, .loaded
.store
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, .store
	jr .store_range

MemoWorkOut:
; Work out side b's hits.
	ld a, b
	and a
	jr nz, .player
	farjp MSim_WorkOutEnemyHits
.player
	farjp MSim_WorkOutPlayerHits

MemoMerge:
; The bits c of [hl] = those of a.
	xor [hl]
	and c
	xor [hl]
	ld [hl], a
	ret

MemoSharedMasks:
; b = side: wMSimMemoTable = the bytes both sides' hits share, b = how many,
; and wMSimMemoSide = the side.
	ld a, b
	ld [wMSimMemoSide], a
	ld a, LOW(.Table)
	ld [wMSimMemoTable], a
	ld a, HIGH(.Table)
	ld [wMSimMemoTable + 1], a
	ld b, MSIM_MEMO_SHARED
	ret

.Table:
; address, the enemy's bits, the player's
	dwb wMSimFlags, 1 << MSIM_E_BEST_PRIO_F | 1 << MSIM_E_BEST_DRAIN_F
	db 1 << MSIM_P_BEST_PRIO_F | 1 << MSIM_P_BEST_DRAIN_F
	dwb wMSimDrainRates, 1 << MSIM_E_DRAIN_KISS_F | 1 << MSIM_E_SPECIAL_F | 1 << MSIM_E_BEST_FLAIL_F
	db 1 << MSIM_P_DRAIN_KISS_F | 1 << MSIM_P_SPECIAL_F | 1 << MSIM_P_COUNTER_F | 1 << MSIM_P_MIRROR_COAT_F | 1 << MSIM_P_BEST_FLAIL_F
	dwb wMSimRecoil, 1 << MSIM_E_RECOIL_F | 1 << MSIM_E_TRAPS_F
	db 1 << MSIM_P_RECOIL_F | 1 << MSIM_P_TRAPS_F
	dwb wMSimPunish, $0f
	db $f0
	dwb wMSimKnock, 1 << MSIM_K_E_PENDING | 1 << MSIM_K_E_HELM
	db 1 << MSIM_K_P_PENDING | 1 << MSIM_K_P_HELM
	dwb wMSimChoice, 1 << MSIM_CH_E | 1 << MSIM_SWIPE_E
	db 1 << MSIM_CH_P | 1 << MSIM_SWIPE_P

MemoNextShared:
; de = the next shared byte, c = the side's bits in it. Preserves b, hl.
	push hl
	ld hl, wMSimMemoTable
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld c, a
	ld a, [wMSimMemoSide]
	and a
	ld a, [hli]
	jr z, .got_bits
	ld c, a
.got_bits
	ld a, l
	ld [wMSimMemoTable], a
	ld a, h
	ld [wMSimMemoTable + 1], a
	pop hl
	ret

MemoSideRanges:
; (hl = the entry after the shared bytes) hl = the side's own bytes there,
; and MemoNextRange goes through where they belong.
	ld de, .Enemy
	ld a, [wMSimMemoSide]
	and a
	jr z, .got_side
	ld de, MSIM_MEMO_SIDE
	add hl, de
	ld de, .Player
.got_side
	ld a, e
	ld [wMSimMemoTable], a
	ld a, d
	ld [wMSimMemoTable + 1], a
	ret

.Enemy:
	dwb wMSimEnemyDmg, 4 ; and wMSimEnemyPrioDmg
	dwb wMSimEnemyGWDmg, 2
	dwb wMSimEnemyHBDmg, 2
	dwb wMSimContact, 4
	dwb 0, 0
.Player:
	dwb wMSimPlayerDmg, 4 ; and wMSimPlayerPrioDmg
	dwb wMSimPlayerGWDmg, 2
	dwb wMSimPlayerHBDmg, 2
	dwb wMSimContact + 4, 4
	dwb 0, 0

MemoNextRange:
; de = the next range's address, c = its length; z if there's none.
; Preserves hl.
	push hl
	ld hl, wMSimMemoTable
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	ld a, [hli]
	ld c, a
	ld a, l
	ld [wMSimMemoTable], a
	ld a, h
	ld [wMSimMemoTable + 1], a
	pop hl
	ld a, c
	and a
	ret

MemoFind:
; hl = the entry for the state now, past its key (also in wMSimMemoEntry): the
; one it has, or the oldest one, emptied and given this key.
	ld hl, wMSimMemo
	ld a, [wMSimMemoCount]
	and a
	jr z, .new
	ld b, a
.loop
	push hl
	call .Compare
	pop hl
	ld de, MSIM_MEMO_KEY
	jmp z, .found
	ld de, MSIM_MEMO_ENTRY
	add hl, de
	dec b
	jr nz, .loop
	; (hl = the first unused entry, if any)
.new
	ld a, [wMSimMemoCount]
	cp MSIM_MEMO_ENTRIES
	jr nc, .oldest
	inc a
	ld [wMSimMemoCount], a
	jr .store_key
.oldest
	ld a, [wMSimMemoNext]
	ld hl, wMSimMemo
	ld bc, MSIM_MEMO_ENTRY
	call AddNTimes
	ld a, [wMSimMemoNext]
	inc a
	cp MSIM_MEMO_ENTRIES
	jr c, .got_next
	xor a
.got_next
	ld [wMSimMemoNext], a
.store_key
	memo_key_wram0 memo_store_key
	ld a, 1
	ldh [rSVBK], a
	ld a, [wNeutralizingGas]
	ld b, a
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	ld de, wEnemyMonSpecies
	ld c, wEnemyMonStructEnd - wEnemyMonSpecies
.store_enemy
	ld a, 1
	ldh [rSVBK], a
	ld a, [de]
	ld b, a
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	ld a, b
	ld [hli], a
	inc de
	dec c
	jr nz, .store_enemy
	ld [hl], c ; (0: neither side's hits yet)
	jr .got_entry
.found
	add hl, de
.got_entry
	ld a, l
	ld [wMSimMemoEntry], a
	ld a, h
	ld [wMSimMemoEntry + 1], a
	ret

.Compare:
; z if entry hl's key is the state now. Preserves b.
	memo_key_wram0 memo_key
	push bc
	ld a, 1
	ldh [rSVBK], a
	ld a, [wNeutralizingGas]
	ld b, a
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	ld a, [hli]
	cp b
	jr nz, .different
	ld de, wEnemyMonSpecies
	ld c, wEnemyMonStructEnd - wEnemyMonSpecies
.compare_enemy
	ld a, 1
	ldh [rSVBK], a
	ld a, [de]
	ld b, a
	ld a, BANK(wMSimMemo)
	ldh [rSVBK], a
	ld a, [hli]
	cp b
	jr nz, .different
	inc de
	dec c
	jr nz, .compare_enemy
.different
	pop bc
	ret

MemoCompare:
; z if the c bytes at de and hl are the same; hl and de move past them.
	ld a, [de]
	cp [hl]
	ret nz
	inc hl
	inc de
	dec c
	jr nz, MemoCompare
	ret

MemoCopy:
; Copy c bytes from de to hl.
	ld a, [de]
	ld [hli], a
	inc de
	dec c
	jr nz, MemoCopy
	ret
