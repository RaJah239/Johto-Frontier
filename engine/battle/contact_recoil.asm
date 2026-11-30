; ==========================================================
; === Contact recoil: Rocky Helmet and Ability: Rough Skin ===
; ==========================================================
; A move that makes contact and hurts the target's HP (not its Substitute)
; costs its user 1/8 of its max HP when the target has Rough Skin (its popup
; shows first) and another 1/8 when it holds a Rocky Helmet.
; It's applied from BattleCommand_CheckFaint, right after the hit (text,
; then the HP bar), before Life Orb's recoil. A Magic Guard user takes no
; damage. If the recoil knocks the user out, the rest of its move is cut off.
;
; Contact = a physical move that isn't in NonContactMoves, or Drain Kiss.
; wContactHitPending is set by BattleCommand_ApplyDamage when a hit lands on
; the target's HP and consumed here: Counter, Mirror Coat and other damage
; that doesn't come from ApplyDamage never trigger it.

ApplyContactRecoil::
; Carry if the user fainted from the recoil (the move must end).
	ld hl, wContactHitPending
	ld a, [hl]
	and a
	ret z
	ld [hl], 0
	call IsContactMove
	jr nc, .none
	; the user must still be standing
	call GetCurrentMon
	ld a, [hli]
	or [hl]
	jr z, .none
	; Magic Guard: no indirect damage
	call GetCurrentMon
	ld hl, MagicGuardPokemon
	call IsInAbilityList
	jr c, .none

	; Rough Skin (its popup slides over the target; skipped when Neutralizing
	; Gas suppresses it)
	call GetOpposingMon
	ld hl, RoughSkinPokemon
	call IsInByteArray
	jr nc, .helmet
	ldh a, [hBattleTurn]
	xor 1
	ld c, a
	ld b, BANK(@)
	ld de, RoughSkinText
	farcall ShowAbilityPopup
	jr c, .helmet
	ld hl, RoughSkinBattleText
	call .damage
	jr z, .fainted

.helmet
	farcall GetOpponentItem
	ld a, b
	cp HELD_ROCKY_HELMET
	jr nz, .none
	ld hl, RockyHelmetRecoilText
	call .damage
	jr nz, .none
.fainted
	scf
	ret

.none
	and a
	ret

.damage
; Print the text at hl, then the user loses 1/8 of its max HP. z if it fainted.
	call StdBattleTextbox
	farcall GetEighthMaxHP
	farcall SubtractHPFromUser
	farjp HasUserFainted

IsContactMove:
; Carry if the move being used makes contact.
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	ld c, a
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	; fallthrough

ContactMoveCheck::
; c = a move, a = its type byte (the category is in its top bits). Carry if
; it makes contact. The AI uses it too (farcall).
	ld b, a
	ld a, c
	cp DRAIN_KISS
	jr z, .contact
	ld a, b
	and STATUS ; (the category bits)
	cp PHYSICAL
	jr nz, .no
	ld a, c
	ld hl, NonContactMoves
	call IsInByteArray
	ccf
	ret

.contact
	scf
	ret

.no
	and a
	ret

RoughSkinText: db "Rough Skin@"

RoughSkinPokemon:
INCLUDE "data/abilities/rough_skin_mons.asm"

; Physical moves that don't touch the target.
NonContactMoves:
	db AVALANCHE
	db BULLDOZE
	db EARTHQUAKE
	db EXPLOSION
	db GUNK_SHOT
	db HIDDEN_FORCE
	db ICE_SHARD
	db ICICLE_CRASH
	db POISON_STING
	db ROCK_BLAST
	db ROCK_SLIDE
	db ROCK_THROW
	db ROCK_TOMB
	db SACRED_FIRE
	db SAND_TOMB
	db SEED_BOMB
	db SKY_ATTACK
	db STONE_EDGE
	db TREMOR
	db VOLT_SWITCH
	db -1 ; end
