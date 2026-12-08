; =============================
; === Ability: Suction Cups ===
; =============================
; A Suction Cups mon can't be forced out by Roar or Whirlwind (in a wild
; battle too: it doesn't flee or run). Its popup slides in over its HUD
; when one of them is used on it (BattleCommand_ForceSwitch).
; Also: with a Suction Cups mon in the party, every fishing rod bites
; (engine/events/fish.asm).

IsSuctionCupsSpecies::
; Carry if species a has Suction Cups. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld hl, SuctionCupsPokemon
	call IsInAbilityList
	jmp PopBCDEHL

IsSuctionCupsSpeciesRaw:
; The same, even when suppressed by Neutralizing Gas. Preserves bc, de, hl.
	push hl
	push de
	push bc
	live_to_static
	ld hl, SuctionCupsPokemon
	call IsInByteArray
	jmp PopBCDEHL

PartyHasSuctionCups::
; Carry if any mon in the party has Suction Cups. Preserves bc, de, hl.
	push hl
	push de
	push bc
	ld a, [wPartyCount]
	and a
	jr z, .done ; (no carry)
	ld c, a
	ld hl, wPartySpecies
.loop
	ld a, [hli]
	push hl
	push bc
	live_to_static
	ld hl, SuctionCupsPokemon
	call IsInByteArray
	pop bc
	pop hl
	jr c, .done
	dec c
	jr nz, .loop
	and a
.done
	jmp PopBCDEHL

SuctionCupsBlocksForceSwitch::
; Carry if the target (not hBattleTurn's mon) has Suction Cups: then show
; its popup over the target's HUD.
	call GetOpposingMon
	call IsSuctionCupsSpeciesRaw
	ret nc
	ld b, BANK(@)
	ldh a, [hBattleTurn]
	xor 1
	ld c, a ; the target's side
	ld de, SuctionCupsText
	farcall ShowAbilityPopup
	ccf ; (not if suppressed by Neutralizing Gas: its popup showed)
	ret

SuctionCupsText: db "Suction Cups@"
INCLUDE "data/abilities/trapping_abilities/suction_cups_mons.asm"
