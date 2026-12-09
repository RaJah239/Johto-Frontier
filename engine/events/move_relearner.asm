MoveRelearner:
	; Loads and prints the "MoveReminderIntroText" text and places
	; the player's current money at the top right corner of the
	; screen. Then prompts the player to select "YES" or "NO".
	; Relative jump to the ".cancel" local jump
	; if the player selected "NO" and continue
	; if the player selected "YES".
	ld hl, MoveReminderIntroText
	call PrintText
	farcall PlaceMoneyTopRight
	call YesNoBox
	jr c, .cancel

	; Calls the "CheckCostAgainstPlayerMoney" label. Relative jump
	; to the ".not_enough_money" local jump if the player does
	; not have enough money and continue if they do.
	call CheckCostAgainstPlayerMoney
	jr c, .not_enough_money

	; Loads and prints the "MoveReminderWhichMonText" text.
	ld hl, MoveReminderWhichMonText
	call PrintText
; This code falls through into the ".loop_party_menu" local jump.

; This is where the party menu loop begins.
; Loads the party menu to select a Pokémon. Relative jump
; to the ".cancel" local jump if the player leaves
; the party menu without selecting anything.
.loop_party_menu
	farcall SelectMonFromParty
	jr c, .cancel

	; Checks if the current selection is an egg. Relative jump to
	; the ".is_an_egg" local jump if so and continue if not.
	ld a, [wCurPartySpecies]
	cp EGG
	jr z, .is_an_egg

	; Checks if the current selection is not a Pokémon. Relative jump to
	; the ".not_a_pokemon" local jump if so and continue if not.
	; Prevents continuing if glitched Pokémon are selected.
	call IsAPokemon
	jr c, .not_a_pokemon

	; Checks for any moves that can be learned. Relative
	; jump to the ".no_moves_to_learn" local jump if
	; there are none and continue if there are.
	call GetRemindableMoves
	jr z, .no_moves_to_learn

	; Loads and prints the "MoveReminderWhichMoveText" text.
	ld hl, MoveReminderWhichMoveText
	call PrintText
; This code falls through into the ".loop_move_menu" local jump.

; This is where the move menu loop begins.

; Generates the Move Reminder's menu. Relative jump to the
; ".loop_party_menu" local jump if the player leaves
; the menu and continue if they do not.
.loop_move_menu
	call ChooseMoveToLearn
	jr c, .loop_party_menu

	; If the player selects a move, load the move's name and copy
	; it for later. This is used for displaying the move's
	; name in some of the text boxes while learning a move.
IF DEF(DYNAMIC_MOVES)
	ld a, [wMenuSelection]
	call MoveList_OrdinalWord
	jr c, .recheck_for_moves ; the list no longer resolves: rebuild it
	call MoveList_AcquireAndName
	jr c, .loop_move_menu ; no handle: nothing is taught or charged
ELSE
	ld a, [wMenuSelection]
	ld [wNamedObjectIndex], a
	call GetStaticMoveName
	call CopyName1
	acquire_putative_move .loop_move_menu
ENDC

; Begins the process of learning a move.

	; The "LearnMove" label sets the value of the "b" register to "1"
	; when a move is successfully learned and sets it to "0" if
	; cancelled at any point in the move learning process.
	predef LearnMove

	; Relative jump to the ".move_learned" local jump if
	; a move has been learned and continue if not.
	ld a, b
	dec a
	jr z, .move_learned
; This code falls through into the ".recheck_for_moves" local jump.

; Rechecks for any moves that can be learned. Relative
; jump to the ".no_moves_to_learn" local jump if
; there are none and relative jump to the
; ".loop_move_menu" local jump if there are.
.recheck_for_moves
	call GetRemindableMoves
	jr z, .no_moves_to_learn
	jr .loop_move_menu

; Loads and prints the "MoveReminderCancelText" text.
; This ends the dialogue.
.cancel
	ld hl, MoveReminderCancelText
	jmp PrintText

; Loads and prints the "MoveReminderEggText" text and then waits for
; the player to press a button for the text to progress. Then
; relative jump to the ".loop_party_menu" local jump.
.is_an_egg
	ld hl, MoveReminderEggText
	call PrintText
	jr .loop_party_menu

; Loads and prints the "MoveReminderNotaMonText" text and then waits
; for the player to press a button for the text to progress. Then
; relative jump to the ".loop_party_menu" local jump.
.not_a_pokemon
	ld hl, MoveReminderNotaMonText
	call PrintText
	jr .loop_party_menu

; Loads and prints the "MoveReminderNoMovesText" text and then waits
; for the player to press a button for the text to progress. Then
; relative jump to the ".loop_party_menu" local jump.
.no_moves_to_learn
	ld hl, MoveReminderNoMovesText
	call PrintText
	jr .loop_party_menu

; Loads and prints the "MoveReminderNotEnoughMoneyText" text.
; This will end the dialogue.
.not_enough_money
	ld hl, MoveReminderNotEnoughMoneyText
	jmp PrintText

; Exits the menu and goes back to the map with a
; speech text box open and then loads and prints
; the "MoveReminderMoveLearnedText" text.

.move_learned
	call ReturnToMapWithSpeechTextbox
	ld hl, MoveReminderMoveLearnedText
	call PrintText
; This code falls through into the ".pay_for_move" local jump.

; Places the player's current money at the top right corner of
; the screen, retrieves the amount of money defined in the
; "MoveCost" label, removes the defined amount of money from
; the player, plays the "SFX_TRANSACTION" sound effect and
; finally prints the "MoveReminderPaymentReceivedText" text.
.pay_for_move
	farcall PlaceMoneyTopRight
	ld hl, MoveCost
	ld de, hMoneyTemp
	ld bc, 3
	call CopyBytes
	call ApplyTilemap
	call PromptButton
	call WaitSFX
	ld bc, hMoneyTemp
	ld de, wMoney
	farcall TakeMoney
	farcall PlaceMoneyTopRight
	ld de, SFX_TRANSACTION
	call PlaySFX
	call WaitSFX
	ld hl, MoveReminderPaymentReceivedText
	call PrintText

	; Calls the "CheckCostAgainstPlayerMoney" label. Relative
	; jump to the ".not_enough_money" local jump if the
	; player does not have enough money and relative jump
	; to the ".recheck_for_moves" local jump if they do.
	call CheckCostAgainstPlayerMoney
	jr c, .not_enough_money
	jr .recheck_for_moves

; Compares the value of "MoveCost" to
; the amount of money the player has.
CheckCostAgainstPlayerMoney:
	ld hl, MoveCost
	ld de, hMoneyTemp
	ld bc, 3
	call CopyBytes
	ld bc, hMoneyTemp
	ld de, wMoney
	farjp CompareMoney

; The cost for learning a move.
MoveCost:
	dt 9800

; Checks for moves that can be learned and returns
; a zero flag if there are none.
IF DEF(DYNAMIC_MOVES)
GetRemindableMoves:
	ld d, 0 ; the level-up learnset
	jmp MoveList_Build

ELSE
GetRemindableMoves:

	; The "wd002" wram label is being used to store
	; the moves for placement in the move list.
	ld hl, wd002
	xor a
	ld [hli], a
	ld [hl], $ff

	; Retrieves and stores the species of
	; the currently selected Pokémon.
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartySpecies], a

	; Retrieves and stores the level of the
	; currently selected Pokémon.
	push af
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartyLevel], a

	; The "b" register will contain the number of
	; moves in the move list and "wd002 + 1"
	; is where the move list begins.
	ld b, 0
	ld de, wd002 + 1

	; Retrieves the currently selected Pokémon's evolution
	; and attack address from the "EvosAttacksPointers"
	; table that is located in another bank. This is the
	; list of evolutions and learnset of every Pokémon.
IF DEF(DYNAMIC_SPECIES)
	ld a, [wCurPartySpecies]
	push bc
	newfarcall DynGetEvosAttacks
ELSE
	ld a, [wCurPartySpecies]
	dec a
	push bc
	ld c, a
	ld hl, EvosAttacksPointers
	add hl, bc
	add hl, bc
	ld a, BANK(EvosAttacksPointers)
	call GetFarWord
ENDC

; Skips the evolution data to start at the learnset for the
; currently selected Pokémon in the "EvosAttacksPointers"
; table. This is "db 0 ; no more evolutions".
.skip_evos
	ld a, BANK("Evolutions and Attacks")
	newfarcall SkipSpeciesEvolutions

; Loops through the move list until it reaches
; the end of the "EvosAttacksPointers" table
; for the currently selected Pokémon. This is
; "db 0 ; no more level-up moves".

; It then compares the currently selected Pokémon's
; level with the level the move is learned at and
; if the Pokémon's level is higher, it will
; attempt to add the move to the move list.
.loop_moves
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	and a
	jr z, .done
	ld c, a
	ld a, [wCurPartyLevel]
	cp c
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte ; low byte of the move word
	inc hl
	ld c, a
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte ; high byte
	inc hl
	jr c, .loop_moves ; level too high (flags from the cp above)

	; A move word that is not a static identity (high byte set, zero, or
	; above NUM_ATTACKS) can never reach the one-byte menu list: skip it.
	and a
	jr nz, .loop_moves
	ld a, c
	and a
	jr z, .loop_moves
	cp NUM_ATTACKS + 1
	jr nc, .loop_moves

	; Checks if the move is already in the
	; move list or already learned by the
	; Pokémon. If both are false, then the
	; move will be added to the move list.
	call CheckAlreadyInList
	jr c, .loop_moves
	call CheckPokemonAlreadyKnowsMove
	jr c, .loop_moves
	ld a, c
	ld [de], a
	inc de
	ld a, $ff
	ld [de], a
	pop bc
	inc b
	push bc
	jr .loop_moves

; Adds all the possible moves the currently
; selected Pokémon can learn into "wd002".
; Which is the move list.
.done
	pop bc
	pop af
	ld [wCurPartySpecies], a
	ld a, b
	ld [wd002], a
	and a
	ret

ENDC

; Checks if there is a move already placed
; in the move list. This prevents
; duplicate entries in the move list.
CheckAlreadyInList:
	push hl
	ld hl, wd002 + 1
.loop
	ld a, [hli]
	inc a
	jr z, .nope
	dec a
	cp c
	jr nz, .loop
	pop hl
	scf
	ret
.nope
	pop hl
	and a
	ret

; Checks if a Pokémon already knows a move. This
; prevents the player teaching the currently
; selected Pokémon a move it already knows.
CheckPokemonAlreadyKnowsMove:
	push hl
	push bc
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld b, 4
.loop
	ld a, [hli]
	cp_move_c
	jr z, .yes
	dec b
	jr nz, .loop
	pop bc
	pop hl
	and a
	ret
.yes
	pop bc
	pop hl
	scf
	ret

; The shared move-details menu renderer now lives in
; "engine/events/move_details_menu.asm" and consumes the
; move list stored in "wd002".
; This is the text that displays when the player
; first talks to the move reminder.
MoveReminderIntroText:
	text "Hi, I'm the Move"
	line "Reminder!"

	para "For ¥9,800 I can"
	line "make #MON"
	cont "remember a move."

	para "Are you"
	line "interested?"
	done

; This is the text that displays just
; before the party menu opens.
MoveReminderWhichMonText:
	text "Which #MON?"
	prompt

; This is the text that displays after
; a Pokémon has been selected.
MoveReminderWhichMoveText:
	text "Which move should"
	line "it remember, then?"
	prompt

; This is the text that displays just before
; the player ends the dialogue
; with the move reminder.
MoveReminderCancelText:
	text "Come visit me"
	line "again."
	done

; This is the text that displays if the player
; selects an egg in the party menu.
MoveReminderEggText:
	text "An EGG can't learn"
	line "any moves!"
	prompt

; This is the text that displays if the player
; selects an entry in the party menu that
; is neither a Pokémon or an egg.
MoveReminderNotaMonText:
	text "What is that!?"

	para "I'm sorry, but I"
	line "can only teach"
	cont "moves to #MON!"
	prompt

; This is the text that displays if the player
; selects a Pokémon in the party menu that
; has no moves that can be learned.
MoveReminderNoMovesText:
	text "There are no moves"
	line "for this #MON"
	cont "to learn."
	prompt

; This is the text that displays if the player
; does not have enough money to learn a move.
MoveReminderNotEnoughMoneyText:
	text "Hm… You don't have"
	line "enough money."

	para "Please come back"
	line "when you do."
	done

; This is the text that displays after a
; Pokémon successfully learns a move.
MoveReminderMoveLearnedText:
	text "Done! Your #MON"
	line "remembered the"
	cont "move."
	done

; This is the text that displays after the
; Move Reminder accepts payment.
MoveReminderPaymentReceivedText:
	text "Pleasure doing"
	line "business with"
	cont "you!"
	prompt

IF DEF(DYNAMIC_MOVES)
; ---- Stable-word move lists ----
; The Move Reminder and Egg Master offer the entries of one source: the species'
; level-up learnset (D = 0) or its egg-move list (D = MOVE_LIST_EGG). Nothing but the
; offered set is stored, in wd002:
;   +0 the number of offered moves (the menu's list size)
;   +1 the source kind, 0 or MOVE_LIST_EGG
;   +2 a bitmap of the offered source entries, bit (ordinal - 1) for the 1-based
;      ordinal of the entry in its source (MOVE_LIST_BYTES bytes)
; The menu runs on SCROLLINGMENU_ITEMS_RANK: its item N is the Nth offered move.
; A word is read from the source only when it is shown or chosen, so no handle is
; held for browsing and a word above 255 is never truncated.
; Capacity: a source of up to MOVE_LIST_MAX entries, every one of which may be offered
; (250 moves), in the same 34 bytes; a longer source is refused whole (nothing is
; offered), never cut short. tools/content_tools.py rejects such a source at build time.
DEF MOVE_LIST_EGG EQU $80
DEF MOVE_LIST_MAX EQU 250
DEF MOVE_LIST_BYTES EQU (MOVE_LIST_MAX + 7) / 8
	assert MOVE_LIST_BYTES + 2 <= $36
	assert LOW(wd002 + 2) + MOVE_LIST_BYTES < $100

MoveList_Start:
; D = list kind. wCurPartyMon's source -> HL = its first entry. Preserves BC, DE.
	push bc
	push de
	ld a, MON_SPECIES
	call GetPartyParamLocation
	ld a, [hl]
	pop de
	push de
	ld b, a
	ld a, d
	and a
	ld a, b
	jr nz, .egg
	newfarcall DynGetEvosAttacks
	ld a, BANK("Evolutions and Attacks")
	newfarcall SkipSpeciesEvolutions
	jr .done
.egg
	newfarcall DynGetEggMoves
.done
	pop de
	pop bc
	ret

MoveList_ReadEntry:
; HL = cursor in the source of kind D: level then word for the learnset, a word
; for the egg list. BC = the word, HL = past the entry, A = 0 when the entry is
; offered at the Pokemon's level (an egg move always is), else 1. Carry and
; BC = 0 at the end of the list. Preserves D, E.
	ld a, d
	and a
	jr nz, .egg
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	and a
	jr z, .end
	push af
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	ld c, a
	ld a, BANK("Evolutions and Attacks")
	call GetFarByte
	inc hl
	ld b, a
	pop af
	push hl
	ld hl, wCurPartyLevel
	cp [hl]
	pop hl
	ld a, 0
	jr c, .done
	jr z, .done
	inc a
.done
	and a
	ret

.egg
	ld a, BANK("Egg Moves")
	call GetFarByte
	inc hl
	ld c, a
	ld a, BANK("Egg Moves")
	call GetFarByte
	inc hl
	ld b, a
	and c
	inc a
	jr z, .end ; $ffff terminator
	xor a
	ret

.end
	ld bc, 0
	scf
	ret

MoveList_BitPos:
; A = a source ordinal (1..MOVE_LIST_MAX) -> HL = the bitmap byte, A = its bit's mask.
; Clobbers C.
	dec a
	ld c, a
	srl a
	srl a
	srl a
	add LOW(wd002 + 2)
	ld l, a
	ld h, HIGH(wd002)
	ld a, c
	and 7
	ld c, a
	ld a, 1
	ret z
.shift
	sla a
	dec c
	jr nz, .shift
	ret

MoveList_OrdinalWord:
; A = a menu item (the rank of an offered move, 1..n) -> BC = its word. Carry and
; BC = 0 when it no longer resolves. Clobbers A, D, E, HL.
	and a
	jr z, .none
	push af
	ld a, [wd002 + 1]
	ld d, a
	call MoveList_Start
	ld e, 0
.next
	call MoveList_ReadEntry
	jr c, .gone
	inc e
	push bc
	push hl
	ld a, e
	call MoveList_BitPos
	and [hl]
	pop hl
	pop bc
	jr z, .next ; not offered
	pop af
	dec a
	jr z, .found
	push af
	jr .next
.found
	and a
	ret
.gone
	pop af
.none
	ld bc, 0
	scf
	ret

MoveList_AcquireAndName:
; BC = an installed word -> its name in wNamedObjectIndex's place (CopyName1) and
; wPutativeTMHMMove = a live handle (allocating, checked). Carry when no handle
; is available: nothing has changed then.
	ld h, b
	ld l, c
	push hl
	newfarcall GetMoveWordName
	call CopyName1
	pop hl
	word_to_live_move
	ret c
	ld [wPutativeTMHMMove], a
	ret

MoveList_PartyKnows:
; BC = a word. Carry when wCurPartyMon knows it. Preserves BC, DE, HL.
	push hl
	push de
	ld a, MON_MOVES
	call GetPartyParamLocation
	ld d, NUM_MOVES
.loop
	ld a, [hli]
	push hl
	ld h, b
	ld l, c
	newfarcall DynLiveEqValue
	pop hl
	jr z, .yes
	dec d
	jr nz, .loop
	pop de
	pop hl
	and a
	ret
.yes
	pop de
	pop hl
	scf
	ret

MoveList_EarlierSame:
; D = kind, E = an entry's ordinal, wStringBuffer1 = its word; the list start is
; on the stack above the caller's return address and one pushed word. Carry when
; an earlier offered entry has the same word. Preserves DE.
	ld hl, sp + 4
	ld a, [hli]
	ld h, [hl]
	ld l, a
	push de
	dec e
.next
	ld a, e
	and a
	jr z, .none
	call MoveList_ReadEntry
	jr c, .none
	dec e
	and a
	jr nz, .next ; not offered at this level: no duplicate
	ld a, [wStringBuffer1]
	cp c
	jr nz, .next
	ld a, [wStringBuffer1 + 1]
	cp b
	jr nz, .next
	pop de
	scf
	ret
.none
	pop de
	and a
	ret

MoveList_Build:
; D = kind. Builds the list for wCurPartyMon in wd002: the source entries at or
; below its level that are installed, not known and not repeated, in source order.
; Z when nothing is offered.
	ld hl, wd002
	xor a
	ld [hli], a
	ld a, d
	ld [hli], a
	ld c, MOVE_LIST_BYTES
	xor a
.clear
	ld [hli], a
	dec c
	jr nz, .clear
	ld a, MON_LEVEL
	call GetPartyParamLocation
	ld a, [hl]
	ld [wCurPartyLevel], a
	call MoveList_Start
	push hl ; the source start
	ld e, 0
.loop
	ld a, e
	cp MOVE_LIST_MAX
	jr nc, .last
	call MoveList_ReadEntry
	jr c, .done
	inc e
	and a
	jr nz, .loop ; not learnable yet
	ld a, c
	ld [wStringBuffer1], a
	ld a, b
	ld [wStringBuffer1 + 1], a
	push hl
	push de
	ld h, b
	ld l, c
	newfarcall GetMoveWordInstalled
	pop de
	pop hl
	jr c, .loop ; an uninstalled word is never offered
	call MoveList_PartyKnows
	jr c, .loop
	push hl
	call MoveList_EarlierSame
	pop hl
	jr c, .loop
	push hl
	ld a, e
	call MoveList_BitPos
	or [hl]
	ld [hl], a
	ld hl, wd002
	inc [hl]
	pop hl
	jr .loop
.last
; every ordinal is used: the source must end here, or the list cannot be shown whole
	call MoveList_ReadEntry
	jr c, .done
	xor a
	ld [wd002], a
.done
	pop hl
	ld a, [wd002]
	and a
	ret
ENDC
