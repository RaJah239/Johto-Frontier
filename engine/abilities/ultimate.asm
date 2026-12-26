; =========================
; === Ability: Ultimate ===
; =========================
; While an Ultimate mon is out, every other ability on the field is
; suppressed, as by Neutralizing Gas, Neutralizing Gas and Mold Breaker
; included (wNeutralizingGas: NeutralizingGasBits). Nothing suppresses
; Ultimate, and two Ultimate mons each keep their immunities.
;
; It takes no recoil from recoil moves (Struggle's still hurts), no Life Orb
; cost, and its own Toxic / Flame Orb doesn't status it (docs/engine_audit.md
; N16). What else it does to itself still works: Rest, Outrage's confusion,
; Close Combat's drops, Jump Kick's crash, its own Perish Song and Haze...
; The foe can't touch an Ultimate mon with any of these:
; - status, confusion, flinching, infatuation and stat drops, from status
;   moves (UltimateMoveCheck) and from damaging moves' side effects
;   (UltimateStatusSecondary, BattleCommand_StatDown / ConfuseTarget /
;   FlinchTarget / HeldFlinch);
; - Roar / Whirlwind, Counter / Mirror Coat, a Ghost type's Curse, Leech
;   Seed, Disable, Encore, Taunt, Attract, Swagger, Mean Look / Spider Web,
;   Spite, Pain Split, Transform, Trick, Destiny Bond, Seismic Toss / Super
;   Fang (and any fixed damage), Explosion (it fails: the user doesn't faint):
;   the move fails (UltimateMoveCheck);
; - trapping moves don't trap it (their hit still lands); Knock Off, Thief /
;   Bug Bite don't take its item (Knock Off gets no damage boost either);
; - Haze doesn't reset its stats; the foe's Perish Song doesn't count it down;
;   a Destiny Bond the foe set before it came in doesn't take it down;
; - entry hazards and sandstorm don't hurt it (sandstorm silently: no popup).
;
; Its popup slides in over its HUD once each time it's sent out
; (AnnounceNeutralizingGas, SEND_OUT_POPUP_ULTIMATE), then each time it
; blocks something, or stands in for an ability it suppresses.

NeutralizingGasBits::
; a = wNeutralizingGas for the mons out now: bit 1 = the enemy's ability is
; suppressed, bit 0 = the player's. Ultimate beats Neutralizing Gas, which
; beats any other ability; two of the same suppress nothing. Use with
; newfarcall; preserves bc, de, hl.
	push bc
	ld a, [wEnemyMonSpecies]
	call .Strength
	ld c, b
	ld a, [wBattleMonSpecies]
	call .Strength
	ld a, b
	cp c
	ld a, 0
	jr z, .done ; the same: nothing is suppressed
	ld a, %10 ; the player's is stronger: the enemy's ability is suppressed
	jr nc, .done
	ld a, %01
.done
	pop bc
	ret

.Strength:
; b = 2 if species a has Ultimate, 1 for Neutralizing Gas, else 0.
	ld b, 2
	call IsUltimateSpecies
	ret c
	dec b
	newfarcall IsNeutralizingGasSpecies
	ret c
	dec b
	ret

UltimateTargetActive:
; Carry if the target (hBattleTurn's foe) has Ultimate and is standing.
; Preserves bc, de, hl.
	push hl
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyMonHP
	ld a, [wEnemyMonSpecies]
	jr z, .got_target
	ld hl, wBattleMonHP
	ld a, [wBattleMonSpecies]
.got_target
	call IsUltimateSpecies
	jr nc, .done
	ld a, [hli]
	or [hl]
	jr z, .done ; (no carry)
	scf
.done
	pop hl
	ret

UltimateBlocksTarget::
; Carry if the target (hBattleTurn's foe) has Ultimate: its popup slides in
; over it. Use with newfarcall; preserves bc, de, hl.
	call UltimateTargetActive
	ret nc
	push hl
	push de
	push bc
	ld b, BANK(UltimatePopupText)
	ld de, UltimatePopupText
	call ShowDefensiveAbilityBanner
	scf
	jmp PopBCDEHL

UltimateBlocksUser::
; Carry if the mon whose turn it is (hBattleTurn) has Ultimate: its popup
; slides in over it. Use with newfarcall; preserves bc, de, hl.
	push hl
	push de
	push bc
	call GetCurrentMon
	call IsUltimateSpecies
	jr nc, .done
	ldh a, [hBattleTurn]
	ld c, a
	ld b, BANK(UltimatePopupText)
	ld de, UltimatePopupText
	farcall ShowAbilityPopup
	scf
.done
	jmp PopBCDEHL

UltimateMoveCheck::
; (BattleCommand_DoTurn, once the user has paid for its move) A move Ultimate
; blocks, aimed at an Ultimate mon, fails: the popup slides in over it, then
; "It doesn't affect <TARGET>!". Then Magic Bounce's check. Use with farjp.
	call .Check
	farjp MagicBounceCheck ; engine/abilities/magic_bounce.asm

.Check:
	; doturn ended the move (out of PP)?
	ld hl, wBattleScriptBufferAddress
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [hl]
	cp endmove_command
	ret z
	call UltimateTargetActive
	ret nc
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	cp EFFECT_CURSE
	jr z, .curse
	ld hl, UltimateBlockedEffects
	call IsInByteArray
	ret nc
.blocked
	call UltimateBlocksTarget
	farcall AnimateFailedMove
	ld hl, DoesntAffectText
	call StdBattleTextbox
	farjp EndMoveEffect

.curse
	; only a Ghost type's Curse is aimed at the target
	ld hl, wBattleMonType1
	ldh a, [hBattleTurn]
	and a
	jr z, .got_types
	ld hl, wEnemyMonType1
.got_types
	ld a, [hli]
	cp GHOST
	jr z, .blocked
	ld a, [hl]
	cp GHOST
	ret nz
	jr .blocked

UltimateBlockedEffects:
; moves that fail when aimed at an Ultimate mon (and a Ghost type's Curse)
	db EFFECT_SLEEP
	db EFFECT_POISON
	db EFFECT_TOXIC
	db EFFECT_PARALYZE
	db EFFECT_BURN
	db EFFECT_CONFUSE
	db EFFECT_SWAGGER
	db EFFECT_ATTACK_DOWN
	db EFFECT_DEFENSE_DOWN
	db EFFECT_SPEED_DOWN
	db EFFECT_SP_ATK_DOWN
	db EFFECT_SP_DEF_DOWN
	db EFFECT_ACCURACY_DOWN
	db EFFECT_EVASION_DOWN
	db EFFECT_ATTACK_DOWN_2
	db EFFECT_DEFENSE_DOWN_2
	db EFFECT_SPEED_DOWN_2
	db EFFECT_SP_ATK_DOWN_2
	db EFFECT_SP_DEF_DOWN_2
	db EFFECT_ACCURACY_DOWN_2
	db EFFECT_EVASION_DOWN_2
	db EFFECT_TICKLE
	db EFFECT_LEECH_SEED
	db EFFECT_DISABLE
	db EFFECT_ENCORE
	db EFFECT_TAUNT
	db EFFECT_ATTRACT
	db EFFECT_MEAN_LOOK
	db EFFECT_FORCE_SWITCH
	db EFFECT_COUNTER
	db EFFECT_MIRROR_COAT
	db EFFECT_SUPER_FANG
	db EFFECT_STATIC_DAMAGE
	db EFFECT_LEVEL_DAMAGE
	db EFFECT_PAIN_SPLIT
	db EFFECT_SPITE
	db EFFECT_TRICK
	db EFFECT_TRANSFORM
	db EFFECT_DESTINY_BOND
	db EFFECT_EXPLOSION
	db -1

UltimateStatusSecondary::
; hl = the BattleCommand_*Target about to give the target a status (a
; damaging move's side effect). Carry if it doesn't land: the target has
; Ultimate (its popup slides in), or Magic Bounce sends it back. Use with
; newfarcall.
	call UltimateBlocksTarget
	ret c
	farjp MagicBounceSecondary ; engine/abilities/magic_bounce.asm

UltimateKeepsItem::
; Knock Off, Thief and Bug Bite: carry if the target keeps its item, as it
; has Ultimate or Sticky Hold (their popup slides in). Use with newfarcall;
; preserves bc, de, hl.
	call UltimateBlocksTarget
	ret c
	farjp StickyHoldBlocks ; engine/abilities/sticky_hold.asm

UltimateFixedDamage::
; (BattleCommand_ConstantDamage) a:b = the fixed damage; 0 against an Ultimate
; target. Silent: the move itself fails at UltimateMoveCheck (this is for the
; AI's and the move info's damage). Use with newfarcall.
	ld c, a ; (UltimateTargetActive doesn't keep a)
	call UltimateTargetActive
	ld a, c
	ret nc
	xor a
	ld b, a
	ret

UltimateQueueEntry::
; (SpikesDamage) The hBattleTurn side sent out a mon: its entry abilities are
; queued. An Ultimate mon ignores the entry hazards on its side: they're
; skipped (wEntryHazardSkipMask), and its popup slides in if there are any
; (once: it's its send-out popup). Use with newfarcall.
	farcall QueueEntryAbilities ; engine/abilities/entry_abilities.asm
	call GetCurrentMon
	call IsUltimateSpecies
	ret nc
	ld a, HAZARDS_MASK
	ld [wEntryHazardSkipMask], a
	ld hl, wPlayerScreens
	ldh a, [hBattleTurn]
	and a
	jr z, .got_screens
	ld hl, wEnemyScreens
.got_screens
	ld a, [hl]
	and HAZARDS_MASK
	ret z
	ldh a, [hBattleTurn]
	lb bc, BANK(UltimatePopupText), SEND_OUT_POPUP_ULTIMATE
	ld de, UltimatePopupText
	farjp _ShowOncePerSendOutPopupOnSide ; engine/abilities/send_out_popup.asm

HazeResetStats::
; (BattleCommand_ResetStats) Haze: every stat stage back to normal, except an
; Ultimate target's (its popup slides in). Use with farjp.
	ld hl, wPlayerStatLevels
	ldh a, [hBattleTurn]
	and a
	jr z, .got_user
	ld hl, wEnemyStatLevels
.got_user
	call .Fill
	call UltimateTargetActive
	jr c, .target_done
	ld hl, wEnemyStatLevels
	ldh a, [hBattleTurn]
	and a
	jr z, .got_target
	ld hl, wPlayerStatLevels
.got_target
	call .Fill
.target_done
	ldh a, [hBattleTurn]
	push af
	xor a
	ldh [hBattleTurn], a
	farcall CalcPlayerStats
	ld a, 1
	ldh [hBattleTurn], a
	farcall CalcEnemyStats
	pop af
	ldh [hBattleTurn], a
	farcall AnimateCurrentMove
	call UltimateBlocksTarget
	ld hl, EliminatedStatsText
	jmp StdBattleTextbox

.Fill:
	ld a, BASE_STAT_LEVEL
	ld b, NUM_LEVEL_STATS
.loop
	ld [hli], a
	dec b
	jr nz, .loop
	ret

UltimatePerishSong::
; (BattleCommand_PerishSong) Carry if the target has Ultimate: the song only
; counts the user down (it fails if the user is perishing already). Its popup
; slides in. Use with newfarcall.
	call UltimateTargetActive
	ret nc
	ld a, BATTLE_VARS_SUBSTATUS1
	call GetBattleVarAddr
	bit SUBSTATUS_PERISH, [hl]
	jr nz, .failed
	set SUBSTATUS_PERISH, [hl]
	ld hl, wPlayerPerishCount
	ldh a, [hBattleTurn]
	and a
	jr z, .got_count
	ld hl, wEnemyPerishCount
.got_count
	ld [hl], 4
	farcall AnimateCurrentMove
	call UltimateBlocksTarget
	ld hl, StartPerishText
	call StdBattleTextbox
	scf
	ret

.failed
	call UltimateBlocksTarget
	farcall AnimateFailedMove
	farcall PrintButItFailed
	scf
	ret

; ======================
; === Ultimate: AI   ===
; ======================

AI_UltimateBlocksMove::
; Carry if the player's mon has Ultimate and the enemy's move
; (wEnemyMoveStruct) can't affect it: one UltimateMoveCheck fails, a Ghost
; type's Curse, Perish Song (it would only count the enemy's own mon down) or
; Haze (unless it would reset the enemy's own lowered stages). Then Magic
; Bounce's check (AI_MagicBounceBlocksMove). Use with newfarcall; preserves
; bc, de, hl.
	call .Ultimate
	ret c
	farjp AI_MagicBounceBlocksMove ; engine/abilities/magic_bounce.asm

.Ultimate:
	ld a, [wBattleMonSpecies]
	call IsUltimateSpecies
	ret nc
	push hl
	push de
	push bc
	ld a, [wEnemyMoveStruct + MOVE_EFFECT]
	cp EFFECT_CURSE
	jr z, .curse
	cp EFFECT_PERISH_SONG
	jr z, .yes
	cp EFFECT_RESET_STATS
	jr z, .haze
	ld hl, UltimateBlockedEffects
	call IsInByteArray
	jr .done
.haze
	ld hl, wEnemyStatLevels
	ld b, NUM_LEVEL_STATS
.levels
	ld a, [hli]
	cp BASE_STAT_LEVEL
	jr c, .no ; lowered: worth it
	dec b
	jr nz, .levels
	jr .yes
.curse
	ld a, [wEnemyMonType1]
	cp GHOST
	jr z, .yes
	ld a, [wEnemyMonType2]
	cp GHOST
	jr z, .yes
.no
	and a
	jr .done
.yes
	scf
.done
	jmp PopBCDEHL

AI_UltimateEnemyImmune::
; Carry if the enemy's mon has Ultimate and the player's move
; (wPlayerMoveStruct) is one UltimateMoveCheck makes fail. Use with
; newfarcall; preserves bc, de, hl.
	ld a, [wEnemyMonSpecies]
	call IsUltimateSpecies
	ret nc
	push hl
	push de
	push bc
	ld a, [wPlayerMoveStruct + MOVE_EFFECT]
	ld hl, UltimateBlockedEffects
	call IsInByteArray
	jmp PopBCDEHL

IsSandImmuneSpecies::
; Carry if species a takes no sandstorm damage by its ability: Overcoat or
; Ultimate (for the AI's sim). Use with newfarcall; preserves bc, de, hl.
	call IsUltimateSpecies
	ret c
	farjp IsOvercoatSpecies ; engine/abilities/overcoat.asm
