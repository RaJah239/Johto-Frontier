; Event scripting commands.

AppendTMHMMoveName::
; a = item ID
	ld a, [wNamedObjectIndex]
	cp TM01
	ret c
; save item name buffer
	push de
; a = TM/HM number
	ld c, a
	farcall GetTMHMNumber
	ld a, c
; a = move ID
	ld [wTempTMHM], a
	farcall GetTMHMMove
	ld a, [wTempTMHM]
; wStringBuffer1 = move name
	ld [wNamedObjectIndex], a
	call GetMoveName
; hl = item name buffer
	pop hl
; append wStringBuffer1 to item name buffer
	ld [hl], " "
	inc hl
	ld de, wStringBuffer1
	jmp CopyName2

EnableScriptMode::
	push af
	ld a, SCRIPT_READ
	ld [wScriptMode], a
	pop af
	ret

ScriptEvents::
	call StartScript
.loop
	ld a, [wScriptMode]
	ld hl, .modes
	call JumpTable
	call CheckScript
	jr nz, .loop
	ret

.modes
	dw EndScript
	dw RunScriptCommand
	dw WaitScriptMovement
	dw WaitScript

EndScript:
	jmp StopScript

WaitScript:
	call StopScript

	ld hl, wScriptDelay
	dec [hl]
	ret nz

	farcall UnfreezeAllObjects

	ld a, SCRIPT_READ
	ld [wScriptMode], a
	jmp StartScript

WaitScriptMovement:
	call StopScript

	ld hl, wStateFlags
	bit SCRIPTED_MOVEMENT_STATE_F, [hl]
	ret nz

	farcall UnfreezeAllObjects

	ld a, SCRIPT_READ
	ld [wScriptMode], a
	jmp StartScript

RunScriptCommand:
	call GetScriptByte
	ld hl, ScriptCommandTable
	jmp JumpTable

ScriptCommandTable:
; entries correspond to *_command constants (see macros/scripts/events.asm)
	table_width 2, ScriptCommandTable
	dw Script_scall                      ; 00
	dw Script_farscall                   ; 01
	dw Script_memcall                    ; 02
	dw Script_sjump                      ; 03
	dw Script_farsjump                   ; 04
	dw Script_memjump                    ; 05
	dw Script_ifequal                    ; 06
	dw Script_ifnotequal                 ; 07
	dw Script_iffalse                    ; 08
	dw Script_iftrue                     ; 09
	dw Script_ifgreater                  ; 0a
	dw Script_ifless                     ; 0b
	dw Script_jumpstd                    ; 0c
	dw Script_callstd                    ; 0d
	dw Script_callasm                    ; 0e
	dw Script_special                    ; 0f
	dw Script_memcallasm                 ; 10
	dw Script_checkmapscene              ; 11
	dw Script_setmapscene                ; 12
	dw Script_checkscene                 ; 13
	dw Script_setscene                   ; 14
	dw Script_setval                     ; 15
	dw Script_addval                     ; 16
	dw Script_random                     ; 17
	dw Script_checkver                   ; 18
	dw Script_readmem                    ; 19
	dw Script_writemem                   ; 1a
	dw Script_loadmem                    ; 1b
	dw Script_readvar                    ; 1c
	dw Script_writevar                   ; 1d
	dw Script_loadvar                    ; 1e
	dw Script_giveitem                   ; 1f
	dw Script_takeitem                   ; 20
	dw Script_checkitem                  ; 21
	dw Script_givemoney                  ; 22
	dw Script_takemoney                  ; 23
	dw Script_checkmoney                 ; 24
	dw Script_givecoins                  ; 25
	dw Script_takecoins                  ; 26
	dw Script_checkcoins                 ; 27
	dw Script_addcellnum                 ; 28
	dw Script_delcellnum                 ; 29
	dw Script_checkcellnum               ; 2a
	dw Script_checktime                  ; 2b
	dw Script_checkpoke                  ; 2c
	dw Script_checkpokelevel
	dw Script_givepoke                   ; 2e
	dw Script_giveegg                    ; 2f
	dw Script_givepokemail               ; 30
	dw Script_checkpokemail              ; 31
	dw Script_checkevent                 ; 32
	dw Script_clearevent                 ; 33
	dw Script_setevent                   ; 34
	dw Script_checkflag                  ; 35
	dw Script_clearflag                  ; 36
	dw Script_setflag                    ; 37
	dw Script_wildon                     ; 38
	dw Script_wildoff                    ; 39
	dw Script_xycompare                  ; 3a
	dw Script_warpmod                    ; 3b
	dw Script_blackoutmod                ; 3c ; unused but can be useful
	dw Script_warp                       ; 3d
	dw Script_getmoney                   ; 3e
	dw Script_getcoins                   ; 3f
	dw Script_getnum                     ; 40
	dw Script_getmonname                 ; 41
	dw Script_getitemname                ; 42
	dw Script_getcurlandmarkname         ; 43
	dw Script_gettrainername             ; 44
	dw Script_getstring                  ; 45
	dw Script_itemnotify                 ; 46
	dw Script_pocketisfull               ; 47
	dw Script_opentext                   ; 48
	dw Script_reanchormap                ; 49
	dw Script_closetext                  ; 4a
	dw Script_writeunusedbyte            ; 4b
	dw Script_farwritetext               ; 4c
	dw Script_writetext                  ; 4d
	dw Script_repeattext                 ; 4e
	dw Script_yesorno                    ; 4f
	dw Script_loadmenu                   ; 50
	dw Script_closewindow                ; 51
	dw Script_jumptextfaceplayer         ; 52
	dw Script_farjumptext                ; 53
	dw Script_jumptext                   ; 54
	dw Script_waitbutton                 ; 55
	dw Script_promptbutton               ; 56
	dw Script_pokepic                    ; 57
	dw Script_closepokepic               ; 58
	dw Script__2dmenu                    ; 59
	dw Script_verticalmenu               ; 5a
	dw Script_loadpikachudata            ; 5b
	dw Script_randomwildmon              ; 5c
	dw Script_loadtemptrainer            ; 5d
	dw Script_loadwildmon                ; 5e
	dw Script_loadtrainer                ; 5f
	dw Script_startbattle                ; 60
	dw Script_reloadmapafterbattle       ; 61
	dw Script_catchtutorial              ; 62
	dw Script_trainertext                ; 63
	dw Script_trainerflagaction          ; 64
	dw Script_winlosstext                ; 65
	dw Script_scripttalkafter            ; 66
	dw Script_endifjustbattled           ; 67
	dw Script_checkjustbattled           ; 68
	dw Script_setlasttalked              ; 69
	dw Script_applymovement              ; 6a
	dw Script_applymovementlasttalked    ; 6b
	dw Script_faceplayer                 ; 6c
	dw Script_faceobject                 ; 6d
	dw Script_variablesprite             ; 6e
	dw Script_disappear                  ; 6f
	dw Script_appear                     ; 70
	dw Script_follow                     ; 71
	dw Script_stopfollow                 ; 72
	dw Script_moveobject                 ; 73
	dw Script_writeobjectxy              ; 74
	dw Script_loademote                  ; 75
	dw Script_showemote                  ; 76
	dw Script_turnobject                 ; 77
	dw Script_follownotexact             ; 78
	dw Script_earthquake                 ; 79
	dw Script_changemapblocks            ; 7a
	dw Script_changeblock                ; 7b
	dw Script_reloadmap                  ; 7c
	dw Script_refreshmap                 ; 7d
	dw Script_usestonetable              ; 7e
	dw Script_clearstonetable            ; 7f
	dw Script_playmusic                  ; 80
	dw Script_encountermusic             ; 81
	dw Script_musicfadeout               ; 82
	dw Script_playmapmusic               ; 83
	dw Script_dontrestartmapmusic        ; 84
	dw Script_cry                        ; 85
	dw Script_playsound                  ; 86
	dw Script_waitsfx                    ; 87
	dw Script_warpsound                  ; 88
	dw Script_specialsound               ; 89
	dw Script_autoinput                  ; 8a
	dw Script_newloadmap                 ; 8b
	dw Script_pause                      ; 8c
	dw Script_deactivatefacing           ; 8d
	dw Script_sdefer                     ; 8e
	dw Script_warpcheck                  ; 8f
	dw Script_stopandsjump               ; 90
	dw Script_endcallback                ; 91
	dw Script_end                        ; 92
	dw Script_reloadend                  ; 93
	dw Script_endall                     ; 94
	dw Script_pokemart                   ; 95
	dw Script_elevator                   ; 96
	dw Script_trade                      ; 97
	dw Script_askforphonenumber          ; 98
	dw Script_phonecall                  ; 99
	dw Script_hangup                     ; 9a
	dw Script_describedecoration         ; 9b
	dw Script_specialphonecall           ; 9c
	dw Script_checkphonecall             ; 9d
	dw Script_verbosegiveitem            ; 9e
	dw Script_verbosegiveitemvar         ; 9f
	dw Script_swarm                      ; a0
	dw Script_halloffame                 ; a1
	dw Script_credits                    ; a2
	dw Script_warpfacing                 ; a3
	dw Script_battletowertext            ; a4
	dw Script_getlandmarkname            ; a5
	dw Script_gettrainerclassname        ; a6
	dw Script_getname                    ; a7
	dw Script_wait                       ; a8
	dw Script_checksave                  ; a9
	dw Script_isdialogueminimal			 ; aa
	dw Script_writetextcheckdialogue	 ; ab
	dw Script_isquicknurseset            ; ac
	dw Script_isfieldactionssettoquick   ; ad
	dw Script_ispokepicsonoroff
	dw Script_nooryes                    ; af
	dw Script_iftrue_jumptextfaceplayer  ;
	dw Script_jumpthistextfaceplayer     ;
	dw Script_endtext                    ;
	dw Script_waitendtext                ;
	dw Script_jumpthisopenedtext         ;
	dw Script_jumpopenedtext             ;
	dw Script_iftrue_jumptext            ;
	dw Script_iffalse_jumptext           ;
	dw Script_iffalse_jumptextfaceplayer ;
	dw Script_iftrue_jumpopenedtext      ;
	dw Script_iffalse_jumpopenedtext     ;
	dw Script_jumpthistext               ;
	dw Script_showtext                   ;
	dw Script_showtextfaceplayer         ;
	dw Script_iftrue_end                 ;
	dw Script_iffalse_endtext            ;
	dw Script_writethistext              ;
	dw Script_jumpstashedtext            ;
	dw Script_showthistext               ;
	dw Script_showthistextfaceplayer     ;
	dw Script_faceplayeropentext         ;
	dw Script_waitclosetext              ;
	dw Script_verbosegiveuptothreeitems  ;
	dw Script_setmonval                  ;
	dw Script_setmoveval                 ;
	dw Script_givebp                     ;
	dw Script_takebp                     ;
	dw Script_checkbp                    ;
	assert_table_length NUM_EVENT_COMMANDS

Script_faceplayeropentext:
	call Script_faceplayer
	jmp Script_opentext

Script_waitclosetext:
	call Script_waitbutton
	jmp Script_closetext

Script_showthistextfaceplayer:
	push hl
	call Script_faceplayer
	call Script_opentext
	pop hl
	jr _Do_showthistext

Script_showthistext:
	push hl
	call Script_opentext
	pop hl
_Do_showthistext:
	call Script_writethistext
	call Script_waitbutton
	call HDMATransferTilemapAndAttrmap_Menu
	jmp CloseText

Script_jumpstashedtext:
	ld a, [wScriptBank]
	ld [wScriptTextBank], a
	ld a, [wStashedTextPointer]
	ld [wScriptTextAddr], a
	ld a, [wStashedTextPointer + 1]
	ld [wScriptTextAddr + 1], a
	ld b, BANK(AfterBattleTextScript)
	ld hl, AfterBattleTextScript
	jmp ScriptJump

AfterBattleTextScript:
	opentext
	repeattext -1, -1
	waitbutton
	end

Script_writethistext:
	ld hl, wScriptPos
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wScriptBank]
	ld b, a
	call MapTextbox
	ld a, l
	ld [wScriptPos], a
	ld a, h
	ld [wScriptPos + 1], a
	ret

StartScript:
	ld hl, wScriptFlags
	set SCRIPT_RUNNING, [hl]
	ret

Script_isfieldactionssettoquick:
	xor a
	ld [wScriptVar], a
	ld a, [wOptions3]
	bit FIELD_ACTIONS, a
	ret z ; if z=0 we're in normal mode, therefore return since we already wrote 0 to wScriptVar (False)
	xor a
	inc a
	ld [wScriptVar], a
	ret

Script_ispokepicsonoroff:
	xor a
	ld [wScriptVar], a
	ld a, [wOptions4]
	bit POKE_PICS, a
	ret z
	xor a
	inc a
	ld [wScriptVar], a
	ret

Script_isquicknurseset:
	xor a
	ld [wScriptVar], a
	ld a, [wOptions2]
	bit NURSE_HEAL, a
	ret nz ; if z=0 we're in normal mode, therefore return since we already wrote 0 to wScriptVar (False)
	xor a
	inc a
	ld [wScriptVar], a
	ret

CheckScript:
	ld hl, wScriptFlags
	bit SCRIPT_RUNNING, [hl]
	ret

StopScript:
	ld hl, wScriptFlags
	res SCRIPT_RUNNING, [hl]
	ret

Script_callasm:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, b
	jmp FarCall_hl

Script_special:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	farjp Special

Script_memcallasm:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld b, [hl]
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, b
	jmp FarCall_hl

Script_iftrue_jumptextfaceplayer:
	ld a, [wScriptVar]
	and a
	jr nz, Script_jumptextfaceplayer
	jmp SkipTwoScriptBytes

Script_iffalse_jumptextfaceplayer:
	ld a, [wScriptVar]
	and a
	jmp nz, SkipTwoScriptBytes
	; fallthrough

Script_jumptextfaceplayer:
	call _GetTextPointer
	jr _Do_textfaceplayer

Script_jumpthistextfaceplayer:
	call _GetThisTextPointer
_Do_textfaceplayer:
	ld b, BANK(JumpTextFacePlayerScript)
	ld hl, JumpTextFacePlayerScript
	jmp ScriptJump

Script_iftrue_jumptext:
	ld a, [wScriptVar]
	and a
	jr nz, Script_jumptext
	jmp SkipTwoScriptBytes

Script_iffalse_jumptext:
	ld a, [wScriptVar]
	and a
	jmp nz, SkipTwoScriptBytes
	; fallthrough

Script_jumptext:
	call _GetTextPointer
	jr _Do_jumptext

Script_jumpthistext:
	call _GetThisTextPointer
_Do_jumptext:
	ld b, BANK(JumpTextScript)
	ld hl, JumpTextScript
	jmp ScriptJump

Script_iftrue_jumpopenedtext:
	ld a, [wScriptVar]
	and a
	jr nz, Script_jumpopenedtext
	jmp SkipTwoScriptBytes

Script_iffalse_jumpopenedtext:
	ld a, [wScriptVar]
	and a
	jmp nz, SkipTwoScriptBytes
	; fallthrough

Script_jumpopenedtext:
	call _GetTextPointer
	jr _Do_jumpopenedtext

Script_jumpthisopenedtext:
	call _GetThisTextPointer
_Do_jumpopenedtext:
	ld b, BANK(JumpOpenedTextScript)
	ld hl, JumpOpenedTextScript
	jmp ScriptJump

Script_iftrue_end:
	ld a, [wScriptVar]
	and a
	ret z
	jmp Script_end

Script_iffalse_endtext:
	ld a, [wScriptVar]
	and a
	ret nz
	jr Script_endtext

Script_waitendtext:
	call Script_waitbutton
Script_endtext:
	call Script_closetext
	jmp Script_end

_GetTextPointer:
	ld a, [wScriptBank]
	ld [wScriptTextBank], a
	call GetScriptByte
	ld [wScriptTextAddr], a
	call GetScriptByte
	ld [wScriptTextAddr + 1], a
	ret

_GetThisTextPointer:
	ld a, [wScriptBank]
	ld [wScriptTextBank], a
	ld a, [wScriptPos]
	ld [wScriptTextAddr], a
	ld a, [wScriptPos + 1]
	ld [wScriptTextAddr + 1], a
	ret

JumpTextFacePlayerScript:
	faceplayer
JumpTextScript:
	isdialogueminimal
	iftrue .skipthis
	opentext
	repeattext -1, -1
	waitclosetext
.skipthis
	end

JumpOpenedTextScript:
	repeattext -1, -1
	waitendtext

Script_farjumptext:
	call GetScriptByte
	ld [wScriptTextBank], a
	call GetScriptByte
	ld [wScriptTextAddr], a
	call GetScriptByte
	ld [wScriptTextAddr + 1], a
	ld b, BANK(JumpTextScript)
	ld hl, JumpTextScript
	jmp ScriptJump

Script_writetext:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [wScriptBank]
	ld b, a
	jmp MapTextbox

Script_farwritetext:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	jmp MapTextbox

Script_repeattext:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	cp -1
	ret nz
	ld a, l
	cp -1
	ret nz
	ld hl, wScriptTextBank
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jmp MapTextbox

Script_waitbutton:
	jmp WaitButton

Script_promptbutton:
	ldh a, [hOAMUpdate]
	push af
	ld a, $1
	ldh [hOAMUpdate], a
	call WaitBGMap
	call PromptButton
	pop af
	ldh [hOAMUpdate], a
	ret

Script_yesorno:
	call ArmOWTurboAYesNo
	call YesNoBox
	; fallthrough

YesNoToScriptVar:
	ld a, FALSE ; no-optimize a = 0 (flags used)
	jr c, .no
	ld a, TRUE
.no
	ld [wScriptVar], a
	xor a
	ld [wOWTurboAYesNo], a ; disarm OW Turbo A
	ret

ArmOWTurboAYesNo:
; With OW Turbo A on, the box's menu presses A after OW_TURBO_A_FRAMES idle
; frames (OWTurboA_YesNoFrame), picking the answer under the cursor,
; unless a button already took this script back (wOWTurboAManual).
	ld a, [wOWTurboAManual]
	and a
	ld a, [wTextboxFrame]
	jr z, .arm
	xor a
.arm
	and 1 << OW_TURBO_A_F ; $80 = armed
	ld [wOWTurboAYesNo], a
	ret

Script_loadmenu:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld de, LoadMenuHeader
	ld a, [wScriptBank]
	call Call_a_de
	jmp UpdateSprites

Script_closewindow:
	call CloseWindow
	jmp UpdateSprites

Script_pokepic:
	call GetScriptSpecies
	ld [wCurPartySpecies], a
	farjp Pokepic

Script_closepokepic:
	farjp ClosePokepic

Script_verticalmenu:
	ld a, [wScriptBank]
	ld hl, VerticalMenu
	call FarCall_hl
	ld a, [wMenuCursorY]
	jr nc, .ok
	xor a
.ok
	ld [wScriptVar], a
	ret

Script__2dmenu:
	ld a, [wScriptBank]
	ld hl, _2DMenu
	call FarCall_hl
	ld a, [wMenuCursorPosition]
	jr nc, .ok
	xor a
.ok
	ld [wScriptVar], a
	ret

Script_battletowertext:
	call SetUpTextbox
	call GetScriptByte
	ld c, a
	farjp BattleTowerText

Script_verbosegiveitem:
	call Script_giveitem
	call CurItemName
	ld de, wStringBuffer1
	ld a, STRING_BUFFER_4
	call CopyConvertedText
	ld de, wStringBuffer4 + STRLEN("TM##")
	call AppendTMHMMoveName
	ld b, BANK(GiveItemScript)
	ld de, GiveItemScript
	jmp ScriptCall

Script_verbosegiveuptothreeitems:
; Like verbosegiveitem, but gives a random 1 to 3 of the item
; (ITEM_FROM_MEM: the item in wScriptVar).
	call GetScriptByte
	cp ITEM_FROM_MEM
	jr nz, .ok
	ld a, [wScriptVar]
.ok
	ld [wCurItem], a
.retry
	call Random
	and %11
	jr z, .retry ; 1, 2 or 3
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	ld a, TRUE
	jr c, .given
	xor a
.given
	ld [wScriptVar], a
	call CurItemName
	ld de, wStringBuffer1
	ld a, STRING_BUFFER_4
	call CopyConvertedText
	ld de, wStringBuffer4 + STRLEN("TM##")
	call AppendTMHMMoveName
	ld b, BANK(GiveItemsScript)
	ld de, GiveItemsScript
	jmp ScriptCall

GiveItemsScript:
; "<PLAYER> got / 3× ITEM." (wItemQuantityChange)
	writetext .ReceivedItemsText
	special ShowItemIcon
	iffalse GiveItemScript.Full
	waitsfx
	specialsound
	waitbutton
	itemnotify
	end

.ReceivedItemsText:
	text_far _ReceivedItemsText
	text_end

GiveItemScript:
	writetext .ReceivedItemText
	special ShowItemIcon
	iffalse .Full
	waitsfx
	specialsound
	waitbutton
	itemnotify
	end

.Full:
	promptbutton
	pocketisfull
	end

.ReceivedItemText:
	text_far _ReceivedItemText
	text_end

Script_verbosegiveitemvar:
	call GetScriptByte
	cp ITEM_FROM_MEM
	jr nz, .ok
	ld a, [wScriptVar]
.ok
	ld [wCurItem], a
	call GetScriptByte
	call GetVarAction
	ld a, [de]
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	ld a, TRUE
	jr c, .ok2
	xor a
.ok2
	ld [wScriptVar], a
	call CurItemName
	ld de, wStringBuffer1
	ld a, STRING_BUFFER_4
	call CopyConvertedText
	ld de, wStringBuffer4 + STRLEN("TM##")
	call AppendTMHMMoveName
	ld b, BANK(GiveItemScript)
	ld de, GiveItemScript
	jmp ScriptCall

Script_itemnotify:
	call GetPocketName
	call CurItemName
	ld b, BANK(PutItemInPocketText)
	ld hl, PutItemInPocketText
	jmp MapTextbox

Script_pocketisfull:
	call GetPocketName
	call CurItemName
	ld b, BANK(PocketIsFullText)
	ld hl, PocketIsFullText
	jmp MapTextbox

Script_specialsound:
	farcall CheckItemPocket
	ld a, [wItemAttributeValue]
	cp TM_HM
	ld de, SFX_GET_TM
	jr z, .play
	ld de, SFX_ITEM
.play
	call PlaySFX
	jmp WaitSFX

GetPocketName:
	farcall CheckItemPocket
	ld a, [wItemAttributeValue]
	dec a
	ld hl, ItemPocketNames
	maskbits NUM_POCKETS
	add a
	ld e, a
	ld d, 0
	add hl, de
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld hl, wStringBuffer3
	jmp CopyName2

INCLUDE "data/items/pocket_names.asm"

CurItemName:
	ld a, [wCurItem]
	ld [wNamedObjectIndex], a
	jmp GetItemName

PutItemInPocketText:
	text_far _PutItemInPocketText
	text_end

PocketIsFullText:
	text_far _PocketIsFullText
	text_end

Script_pokemart:
	call GetScriptByte
	ld c, a
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld b, a
	farjp OpenMartDialog

Script_elevator:
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld b, a
	farcall Elevator
	ret c
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_trade:
	call GetScriptByte
	ld e, a
	farjp NPCTrade

Script_phonecall:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld b, a
	farjp PhoneCall

Script_hangup:
	farjp HangUp

Script_askforphonenumber:
	call YesNoBox
	jr c, .refused
	call GetScriptByte
	ld c, a
	farcall AddPhoneNumber
	jr c, .phonefull
	xor a ; PHONE_CONTACT_GOT
	jr .done
.phonefull
	ld a, PHONE_CONTACTS_FULL
	jr .done
.refused
	call GetScriptByte
	ld a, PHONE_CONTACT_REFUSED
.done
	ld [wScriptVar], a
	ret

Script_describedecoration:
	call GetScriptByte
	ld b, a
	farcall DescribeDecoration
	ld h, d
	ld l, e
	jmp ScriptJump

Script_swarm:
	call GetScriptByte
	ld d, a
	call GetScriptByte
	ld e, a
	farjp StoreSwarmMapIndices

Script_trainertext:
	call GetScriptByte
	ld c, a
	ld b, 0
	ld hl, wSeenTextPointer
	add hl, bc
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wSeenTrainerBank]
	ld b, a
	jmp MapTextbox

Script_scripttalkafter:
	ld hl, wScriptAfterPointer
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld a, [wSeenTrainerBank]
	ld b, a
	jmp ScriptJump

Script_trainerflagaction:
	xor a
	ld [wScriptVar], a
	ld hl, wTempTrainerEventFlag
	ld e, [hl]
	inc hl
	ld d, [hl]
	call GetScriptByte
	ld b, a
	call EventFlagAction
	ld a, c
	and a
	ret z
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_winlosstext:
	ld hl, wWinTextPointer
	call GetScriptByte
	ld [hli], a
	call GetScriptByte
	ld [hli], a
	ld hl, wLossTextPointer
	call GetScriptByte
	ld [hli], a
	call GetScriptByte
	ld [hli], a
	ret

Script_endifjustbattled:
	ld a, [wRunningTrainerBattleScript]
	and a
	ret z
	jmp Script_end

Script_checkjustbattled:
	ld a, TRUE
	ld [wScriptVar], a
	ld a, [wRunningTrainerBattleScript]
	and a
	ret nz
	xor a
	ld [wScriptVar], a
	ret

Script_encountermusic:
	ld a, [wOtherTrainerClass]
	ld e, a
	farjp PlayTrainerEncounterMusic

Script_playmapmusic:
	jmp PlayMapMusic

Script_playmusic:
	ld e, MUSIC_NONE
	call PlayMusic
	xor a
	ld [wMusicFade], a
	call MaxVolume
	call GetScriptByte
	ld e, a
	jmp PlayMusic

Script_musicfadeout:
	call GetScriptByte
	ld [wMusicFadeID], a
	call GetScriptByte
	ld [wMusicFadeID + 1], a
	call GetScriptByte
	and ~(1 << MUSIC_FADE_IN_F)
	ld [wMusicFade], a
	ret

Script_playsound:
	call GetScriptByte
	ld e, a
	ld d, 0
	jmp PlaySFX

Script_waitsfx:
	jmp WaitSFX

Script_warpsound:
	farcall GetWarpSFX
	jmp PlaySFX

Script_cry:
	call GetScriptSpecies
	jmp PlayMonCry

Script_setmonval:
	call GetScriptWordHL
	call GetPokemonIDFromIndex
	ld [wScriptVar], a
	ret

Script_setmoveval:
	call GetScriptWordHL
	call GetMoveIDFromIndex
	ld [wScriptVar], a
	ret

GetScriptSpecies:
; Read a 16-bit species index from the script; out: a = its ID (index 0: wScriptVar)
	call GetScriptWordHL
	ld a, h
	or l
	ld a, [wScriptVar]
	ret z
	jmp GetPokemonIDFromIndex

GetScriptWordHL:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ret

GetScriptObject:
	and a ; PLAYER?
	ret z
	cp LAST_TALKED
	ret z
	dec a
	ret

Script_setlasttalked:
	call GetScriptByte
	call GetScriptObject
	ldh [hLastTalked], a
	ret

Script_applymovement:
	call GetScriptByte
	call GetScriptObject
	ld c, a

ApplyMovement:
	push bc
	ld a, c
	farcall FreezeAllOtherObjects
	pop bc

	push bc
	call UnfreezeFollowerObject
	pop bc

	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [wScriptBank]
	ld b, a
	call GetMovementData
	ret c

	ld a, SCRIPT_WAIT_MOVEMENT
	ld [wScriptMode], a
	jmp StopScript

UnfreezeFollowerObject:
	farjp _UnfreezeFollowerObject

Script_applymovementlasttalked:
; apply movement to last talked

	ldh a, [hLastTalked]
	ld c, a
	jr ApplyMovement

Script_faceplayer:
	ldh a, [hLastTalked]
	and a
	ret z
	ld d, $0
	ldh a, [hLastTalked]
	ld e, a
	farcall GetRelativeFacing
	ld a, d
	add a
	add a
	ld e, a
	ldh a, [hLastTalked]
	ld d, a
	jr ApplyObjectFacing

Script_faceobject:
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr c, .ok
	ldh a, [hLastTalked]
.ok
	ld e, a
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr nz, .ok2
	ldh a, [hLastTalked]
.ok2
	ld d, a
	push de
	farcall GetRelativeFacing
	pop bc
	ret c
	ld a, d
	add a
	add a
	ld e, a
	ld d, c
	jr ApplyObjectFacing

Script_turnobject:
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr nz, .ok
	ldh a, [hLastTalked]
.ok
	ld d, a
	call GetScriptByte
	add a
	add a
	ld e, a
	; fallthrough

ApplyObjectFacing:
	ld a, d
	push de
	call CheckObjectVisibility
	jr c, .not_visible
	ld hl, OBJECT_SPRITE
	add hl, bc
	ld a, [hl]
	push bc
	call DoesSpriteHaveFacings
	pop bc
	jr c, .not_visible ; STILL_SPRITE
	ld hl, OBJECT_FLAGS1
	add hl, bc
	bit FIXED_FACING_F, [hl]
	jr nz, .not_visible
	pop de
	ld a, e
	call SetSpriteDirection
	ld hl, wStateFlags
	bit TEXT_STATE_F, [hl]
	call z, .DisableTextTiles
.text_state
	jmp UpdateSprites

.not_visible
	pop de
	scf
	ret

.DisableTextTiles:
	call LoadOverworldTilemap
	hlcoord 0, 0
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
.loop
	res 7, [hl]
	inc hl
	dec bc
	ld a, b
	or c
	jr nz, .loop
	ret

Script_variablesprite:
	call GetScriptByte
	ld e, a
	ld d, 0
	ld hl, wVariableSprites
	add hl, de
	call GetScriptByte
	ld [hl], a
	xor a
	ldh [hUsedSpriteIndex], a
	farjp ReloadSpriteIndex

Script_appear:
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr nz, .ok
	ldh a, [hLastTalked]
.ok
	call UnmaskCopyMapObjectStruct
	ldh a, [hMapObjectIndex]
	ld b, 0 ; clear
	; fallthrough

ApplyEventActionAppearDisappear:
	push bc
	call GetMapObject
	ld hl, MAPOBJECT_EVENT_FLAG
	add hl, bc
	pop bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, -1
	cp e
	jmp nz, EventFlagAction
	cp d
	jmp nz, EventFlagAction
	xor a
	ret

Script_disappear:
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr nz, .ok
	ldh a, [hLastTalked]
.ok
	call DeleteObjectStruct
	ldh a, [hMapObjectIndex]
	ld b, 1 ; set
	call ApplyEventActionAppearDisappear
	farjp _UpdateSprites

Script_follow:
	call GetScriptByte
	call GetScriptObject
	ld b, a
	call GetScriptByte
	call GetScriptObject
	ld c, a
	ld a, b
	and a ; PLAYER?
	jr nz, .start
	push bc
	farcall StowPartyFollowerForScript
	pop bc
.start
	farjp StartFollow

Script_stopfollow:
	farjp StopFollow

Script_moveobject:
	call GetScriptByte
	call GetScriptObject
	ld b, a
	call GetScriptByte
	add 4
	ld d, a
	call GetScriptByte
	add 4
	ld e, a
	farjp CopyDECoordsToMapObject

Script_writeobjectxy:
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr nz, .ok
	ldh a, [hLastTalked]
.ok
	ld b, a
	farjp WriteObjectXY

Script_follownotexact:
	call GetScriptByte
	call GetScriptObject
	ld b, a
	call GetScriptByte
	call GetScriptObject
	ld c, a
	farjp FollowNotExact

Script_loademote:
	call GetScriptByte
	cp EMOTE_FROM_MEM
	jr nz, .not_var_emote
	ld a, [wScriptVar]
.not_var_emote
	ld c, a
	farjp LoadEmote

Script_showemote:
	call GetScriptByte
	ld [wScriptVar], a
	call GetScriptByte
	call GetScriptObject
	cp LAST_TALKED
	jr z, .ok
	ldh [hLastTalked], a
.ok
	call GetScriptByte
	ld [wScriptDelay], a
	ld b, BANK(ShowEmoteScript)
	ld de, ShowEmoteScript
	jmp ScriptCall

ShowEmoteScript:
	loademote EMOTE_FROM_MEM
	applymovementlasttalked .Show
	pause 0
	applymovementlasttalked .Hide
	end

.Show:
	show_emote
	step_sleep 1
	step_end

.Hide:
	hide_emote
	step_sleep 1
	step_end

Script_earthquake:
	ld hl, EarthquakeMovement
	ld de, wEarthquakeMovementDataBuffer
	ld bc, EarthquakeMovement.End - EarthquakeMovement
	rst CopyBytes
	call GetScriptByte
	ld [wEarthquakeMovementDataBuffer + 1], a
	and %00111111
	ld [wEarthquakeMovementDataBuffer + 3], a
	ld b, BANK(.script)
	ld de, .script
	jmp ScriptCall

.script
	applymovement PLAYER, wEarthquakeMovementDataBuffer
	end

EarthquakeMovement:
	step_shake 16 ; the 16 gets overwritten with the script byte
	step_sleep 16 ; the 16 gets overwritten with the lower 6 bits of the script byte
	step_end
.End

Script_loadpikachudata:
	ldspecies PIKACHU
	ld [wTempWildMonSpecies], a
	ld a, 5
	ld [wCurPartyLevel], a
	ret

Script_randomwildmon:
	xor a
	ld [wBattleScriptFlags], a
	ret

Script_loadtemptrainer:
	ld a, (1 << 7) | 1
	ld [wBattleScriptFlags], a
	ld a, [wTempTrainerClass]
	ld [wOtherTrainerClass], a
	ld a, [wTempTrainerID]
	ld [wOtherTrainerID], a
	ret

Script_loadwildmon:
	ld a, (1 << 7)
	ld [wBattleScriptFlags], a
	call GetScriptSpecies
	ld [wTempWildMonSpecies], a
	call GetScriptByte
	ld [wCurPartyLevel], a
	ret

Script_loadtrainer:
	ld a, (1 << 7) | 1
	ld [wBattleScriptFlags], a
	call GetScriptByte
	ld [wOtherTrainerClass], a
	call GetScriptByte
	ld [wOtherTrainerID], a
	ret

Script_startbattle:
	call BufferScreen
	farcall StartBattle
	ld a, [wBattleResult]
	and ~BATTLERESULT_BITMASK
	ld [wScriptVar], a
	ret

Script_catchtutorial:
	call GetScriptByte
	ld [wBattleType], a
	call BufferScreen
	farcall CatchTutorial
	jr Script_reloadmap

Script_reloadmapafterbattle:
	ld hl, wBattleScriptFlags
	ld d, [hl]
	ld [hl], 0
	ld hl, wWildBattlePanic
	ld [hl], d
	ld a, [wBattleResult]
	and ~BATTLERESULT_BITMASK
	cp LOSE
	jr nz, .notblackedout
	ld b, BANK(Script_BattleWhiteout)
	ld hl, Script_BattleWhiteout
	jmp ScriptJump

.notblackedout
	bit 0, d
	jr z, .was_wild
	farcall MomTriesToBuySomething
	jr Script_reloadmap

.was_wild
; In a Safari Game, the last ball ends the game right after any wild battle
; (walking, fishing, Headbutt, Rock Smash, Sweet Scent).
	ld hl, wStatusFlags2
	bit STATUSFLAGS2_SAFARI_GAME_F, [hl]
	jr z, .not_out_of_safari_balls
	ld a, [wSafariBallsRemaining]
	and a
	jr nz, .not_out_of_safari_balls
	ld b, BANK(SafariZoneOutOfBallsScript)
	ld hl, SafariZoneOutOfBallsScript
	call ScriptJump
	jr Script_reloadmap

.not_out_of_safari_balls
	ld a, [wBattleResult]
	bit BATTLERESULT_BOX_FULL, a
	jr z, Script_reloadmap
	ld b, BANK(Script_SpecialBillCall)
	ld de, Script_SpecialBillCall
	call LoadMemScript
	; fallthrough

Script_reloadmap:
	xor a
	ld [wBattleScriptFlags], a
	ld a, MAPSETUP_RELOADMAP
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus
	jmp StopScript

Script_scall:
	ld a, [wScriptBank]
	ld b, a
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	jr ScriptCall

Script_farscall:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	jr ScriptCall

Script_memcall:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld b, [hl]
	inc hl
	ld e, [hl]
	inc hl
	ld d, [hl]
	; fallthrough

ScriptCall:
	ld hl, wScriptStackSize
	ld a, [hl]
 	cp 5
 	ret nc
 	push de
	inc [hl]
	ld e, a
	ld d, 0
	ld hl, wScriptStack
	add hl, de
	add hl, de
	add hl, de
	pop de
	ld a, [wScriptBank]
	ld [hli], a
	ld a, [wScriptPos]
	ld [hli], a
	ld a, [wScriptPos + 1]
	ld [hl], a
	ld a, b
	ld [wScriptBank], a
	ld a, e
	ld [wScriptPos], a
	ld a, d
	ld [wScriptPos + 1], a
	ret

CallCallback::
	jr ScriptCall

Script_sjump:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [wScriptBank]
	ld b, a
	jmp ScriptJump

Script_farsjump:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	jr ScriptJump

Script_memjump:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld b, [hl]
	inc hl
	ld a, [hli]
	ld h, [hl]
	ld l, a
	jr ScriptJump

Script_iffalse:
	ld a, [wScriptVar]
	and a
	jr nz, SkipTwoScriptBytes
	jr Script_sjump

Script_iftrue:
	ld a, [wScriptVar]
	and a
	jr nz, Script_sjump
	jr SkipTwoScriptBytes

Script_ifequal:
	call GetScriptByte
	ld hl, wScriptVar
	cp [hl]
	jr z, Script_sjump
	jr SkipTwoScriptBytes

Script_ifnotequal:
	call GetScriptByte
	ld hl, wScriptVar
	cp [hl]
	jr nz, Script_sjump
	jr SkipTwoScriptBytes

Script_ifgreater:
	ld a, [wScriptVar]
	ld b, a
	call GetScriptByte
	cp b
	jr c, Script_sjump
	jr SkipTwoScriptBytes

Script_ifless:
	call GetScriptByte
	ld b, a
	ld a, [wScriptVar]
	cp b
	jr c, Script_sjump
	jr SkipTwoScriptBytes

Script_jumpstd:
	call StdScript
	jr ScriptJump

Script_callstd:
	call StdScript
	ld d, h
	ld e, l
	jmp ScriptCall

StdScript:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld hl, StdScripts
	add hl, de
	add hl, de
	add hl, de
	ld a, BANK(StdScripts)
	call GetFarByte
	ld b, a
	inc hl
	ld a, BANK(StdScripts)
	jmp GetFarWord

SkipTwoScriptBytes:
	call GetScriptByte
	jmp GetScriptByte

ScriptJump:
	ld a, b
	ld [wScriptBank], a
	ld a, l
	ld [wScriptPos], a
	ld a, h
	ld [wScriptPos + 1], a
	ret

Script_sdefer:
	ld a, [wScriptBank]
	ld [wDeferredScriptBank], a
	call GetScriptByte
	ld [wDeferredScriptAddr], a
	call GetScriptByte
	ld [wDeferredScriptAddr + 1], a
	ld hl, wScriptFlags
	set 3, [hl]
	ret

Script_checkscene:
	call CheckScenes
	jr z, .no_scene
	ld [wScriptVar], a
	ret

.no_scene
	ld a, $ff
	ld [wScriptVar], a
	ret

Script_checkmapscene:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld c, a
	call GetMapSceneID
	ld a, d
	or e
	jr z, .no_scene
	ld a, [de]
	ld [wScriptVar], a
	ret

.no_scene
	ld a, $ff
	ld [wScriptVar], a
	ret

Script_setscene:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	jr DoScene

Script_setmapscene:
	call GetScriptByte
	ld b, a
	call GetScriptByte
	ld c, a
DoScene:
	call GetMapSceneID
	ld a, d
	or e
	ret z
	call GetScriptByte
	ld [de], a
	ret

Script_readmem:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [hl]
	ld [wScriptVar], a
	ret

Script_writemem:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [wScriptVar]
	ld [hl], a
	ret

Script_loadmem:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	call GetScriptByte
	ld [hl], a
	ret

Script_setval:
	call GetScriptByte
	ld [wScriptVar], a
	ret

Script_addval:
	call GetScriptByte
	ld hl, wScriptVar
	add [hl]
	ld [hl], a
	ret

Script_random:
	call GetScriptByte
	ld [wScriptVar], a
	and a
	ret z

	ld c, a
	call .Divide256byC
	and a
	jr z, .no_restriction ; 256 % b == 0
	ld b, a
	xor a
	sub b
	ld b, a
.loop
	push bc
	call Random
	pop bc
	ldh a, [hRandomAdd]
	cp b
	jr nc, .loop
	jr .finish

.no_restriction
	push bc
	call Random
	pop bc
	ldh a, [hRandomAdd]

.finish
	push af
	ld a, [wScriptVar]
	ld c, a
	pop af
	call SimpleDivide
	ld [wScriptVar], a
	ret

.Divide256byC:
	xor a
	ld b, a
	sub c
.mod_loop
	inc b
	sub c
	jr nc, .mod_loop
	dec b
	add c
	ret

Script_readvar:
	call GetScriptByte
	call GetVarAction
	ld a, [de]
	ld [wScriptVar], a
	ret

Script_writevar:
	call GetScriptByte
	call GetVarAction
	ld a, [wScriptVar]
	ld [de], a
	ret

Script_loadvar:
	call GetScriptByte
	call GetVarAction
	call GetScriptByte
	ld [de], a
	ret

GetVarAction:
	ld c, a
	farjp _GetVarAction

Script_checkver:
	ld a, [.gs_version]
	ld [wScriptVar], a
	ret

.gs_version:
	db GS_VERSION

Script_getmonname:
	call GetScriptSpecies
	ld [wNamedObjectIndex], a
	call GetPokemonName
	ld de, wStringBuffer1
	; fallthrough

GetStringBuffer:
	call GetScriptByte
	cp NUM_STRING_BUFFERS
	jr c, CopyConvertedText
	xor a
	; fallthrough

CopyConvertedText:
	ld hl, wStringBuffer3
	ld bc, STRING_BUFFER_LENGTH
	rst AddNTimes
	jmp CopyName2

Script_getitemname:
	call GetScriptByte
	and a ; USE_SCRIPT_VAR
	jr nz, .ok
	ld a, [wScriptVar]
.ok
	ld [wNamedObjectIndex], a
	call GetItemName
	ld de, wStringBuffer1
	jr GetStringBuffer

Script_getcurlandmarkname:
	ld a, [wMapGroup]
	ld b, a
	ld a, [wMapNumber]
	ld c, a
	call GetWorldMapLocation
	; fallthrough

ConvertLandmarkToText:
	ld e, a
	farcall GetLandmarkName
	ld de, wStringBuffer1
	jr GetStringBuffer

Script_getlandmarkname:
	call GetScriptByte
	jr ConvertLandmarkToText

Script_gettrainername:
	call GetScriptByte
	ld c, a
	call GetScriptByte
	ld b, a
	farcall GetTrainerName
	jr GetStringBuffer

Script_getname:
	call GetScriptByte
	ld [wNamedObjectType], a
	; fallthrough

ContinueToGetName:
	call GetScriptByte
	ld [wCurSpecies], a
	call GetName
	ld de, wStringBuffer1
	jr GetStringBuffer

Script_gettrainerclassname:
	ld a, TRAINER_NAME
	ld [wNamedObjectType], a
	jr ContinueToGetName

Script_getmoney:
	call ResetStringBuffer1
	call GetMoneyAccount
	ld hl, wStringBuffer1
	lb bc, PRINTNUM_LEFTALIGN | 3, 6
	call PrintNum
	ld de, wStringBuffer1
	jr GetStringBuffer

Script_getcoins:
	call ResetStringBuffer1
	ld hl, wStringBuffer1
	ld de, wCoins
	lb bc, PRINTNUM_LEFTALIGN | 2, 6
	call PrintNum
	ld de, wStringBuffer1
	jmp GetStringBuffer

Script_getnum:
	call ResetStringBuffer1
	ld de, wScriptVar
	ld hl, wStringBuffer1
	lb bc, PRINTNUM_LEFTALIGN | 1, 3
	call PrintNum
	ld de, wStringBuffer1
	jmp GetStringBuffer

ResetStringBuffer1:
	ld hl, wStringBuffer1
	ld bc, NAME_LENGTH
	ld a, "@"
	jmp _ByteFill

Script_getstring:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld hl, CopyName1
	call FarCall_hl
	ld de, wStringBuffer2
	jmp GetStringBuffer

Script_givepokemail:
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	ld a, [wScriptBank]
	call GetFarByte
	ld b, a
	push bc
	inc hl
	ld bc, MAIL_MSG_LENGTH
	ld de, wMonMailMessageBuffer
	ld a, [wScriptBank]
	call FarCopyBytes
	pop bc
	farjp GivePokeMail

Script_checkpokemail:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld a, [wScriptBank]
	ld b, a
	farjp CheckPokeMail

Script_giveitem:
	call GetScriptByte
	cp ITEM_FROM_MEM
	jr nz, .ok
	ld a, [wScriptVar]
.ok
	ld [wCurItem], a
	call GetScriptByte
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call ReceiveItem
	jr nc, .full
	ld a, TRUE
	ld [wScriptVar], a
	ret

.full
	xor a
	ld [wScriptVar], a
	ret

Script_takeitem:
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld [wCurItem], a
	call GetScriptByte
	ld [wItemQuantityChange], a
	ld a, -1
	ld [wCurItemQuantity], a
	ld hl, wNumItems
	call TossItem
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_checkitem:
; parameters: item, quantity
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld [wCurItem], a
	call GetScriptByte
	ld [wItemQuantityChange], a
	ld hl, wNumItems
	call CheckItem
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_givemoney:
	call GetMoneyAccount
	call LoadMoneyAmountToMem
	farjp GiveMoney

Script_takemoney:
	call GetMoneyAccount
	call LoadMoneyAmountToMem
	farjp TakeMoney

Script_checkmoney:
	call GetMoneyAccount
	call LoadMoneyAmountToMem
	farcall CompareMoney
	; fallthrough

CompareMoneyAction:
	jr c, .less
	jr z, .exact
	ld a, HAVE_MORE
	jr .done
.exact
	ld a, HAVE_AMOUNT
	jr .done
.less
	ld a, HAVE_LESS
.done
	ld [wScriptVar], a
	ret

GetMoneyAccount:
	call GetScriptByte
	and a
	ld de, wMoney ; YOUR_MONEY
	ret z
	ld de, wMomsMoney ; MOMS_MONEY
	ret

LoadMoneyAmountToMem:
	ld bc, hMoneyTemp
	push bc
	call GetScriptByte
	ld [bc], a
	inc bc
	call GetScriptByte
	ld [bc], a
	inc bc
	call GetScriptByte
	ld [bc], a
	pop bc
	ret

Script_givecoins:
	call LoadCoinAmountToMem
	farjp GiveCoins

Script_takecoins:
	call LoadCoinAmountToMem
	farjp TakeCoins

Script_checkcoins:
	call LoadCoinAmountToMem
	farcall CheckCoins
	jr CompareMoneyAction

Script_givebp:
	call LoadMoneyAmountToMem
	farjp GiveBP

Script_takebp:
	call LoadMoneyAmountToMem
	farjp TakeBP

Script_checkbp:
	call LoadMoneyAmountToMem
	farcall CompareBP
	jr CompareMoneyAction

LoadCoinAmountToMem:
	call GetScriptByte
	ldh [hMoneyTemp + 1], a
	call GetScriptByte
	ldh [hMoneyTemp], a
	ld bc, hMoneyTemp
	ret

Script_checktime:
	xor a
	ld [wScriptVar], a
	farcall CheckTime
	call GetScriptByte
	and c
	ret z
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_checkpoke:
	call GetScriptSpecies
	ld b, a
	xor a
	ld [wScriptVar], a
	ld a, b
	ld hl, wPartySpecies
	call IsInByteArray
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_checkpokelevel:
	call GetScriptSpecies
	ld c, a ; species
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld d, a ; min level
	ld hl, wPartySpecies
	ld e, PARTY_LENGTH
.loop:
	dec e
	ret z
	ld a, [hli]
	cp c
	jr nz, .loop
	; found species at index (PARTY_LENGTH - e - 1)
	ld a, PARTY_LENGTH - 1
	sub e
	ld e, a
	ld hl, wPartyMon1Level
	ld bc, PARTYMON_STRUCT_LENGTH
.loop2:
	and a
	jr z, .check
	add hl, bc
	dec a
	jr .loop2
.check:
	ld a, [hl]
	cp d
	ret c
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_addcellnum:
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld c, a
	farcall AddPhoneNumber
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_delcellnum:
	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld c, a
	farcall DelCellNum
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_checkcellnum:
; returns false if the cell number is not in your phone

	xor a
	ld [wScriptVar], a
	call GetScriptByte
	ld c, a
	farcall CheckCellNum
	ret nc
	ld a, TRUE
	ld [wScriptVar], a
	ret

Script_specialphonecall:
	call GetScriptByte
	ld [wSpecialPhoneCallID], a
	call GetScriptByte
	ld [wSpecialPhoneCallID + 1], a
	ret

Script_checkphonecall:
; returns false if no special phone call is stored

	ld a, [wSpecialPhoneCallID]
	and a
	jr z, .ok
	ld a, TRUE
.ok
	ld [wScriptVar], a
	ret

Script_givepoke:
	call GetScriptSpecies
	ld [wCurPartySpecies], a
	call GetScriptByte
	ld [wCurPartyLevel], a
	call GetScriptByte
	ld [wCurItem], a
	call GetScriptByte
	and a
	ld b, a
	jr z, .ok
	ld hl, wScriptPos
	ld e, [hl]
	inc hl
	ld d, [hl]
	call GetScriptByte
	call GetScriptByte
	call GetScriptByte
	call GetScriptByte
.ok
	farcall GivePoke
	ld a, b
	ld [wScriptVar], a
	ret

Script_giveegg:
; if no room in the party, return 0 in wScriptVar; else, return 2

	call GetScriptSpecies
	ld [wCurPartySpecies], a
	xor a ; PARTYMON
	ld [wScriptVar], a
	ld [wMonType], a
	call GetScriptByte
	ld [wCurPartyLevel], a
	farcall GiveEgg
	ret nc
	ld a, 2
	ld [wScriptVar], a
	ret

Script_setevent:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, SET_FLAG
	jmp EventFlagAction

Script_clearevent:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, RESET_FLAG
	jmp EventFlagAction

Script_checkevent:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr z, .false
	ld a, TRUE
.false
	ld [wScriptVar], a
	ret

Script_setflag:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, SET_FLAG
	farjp EngineFlagAction

Script_clearflag:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, RESET_FLAG
	farjp EngineFlagAction

Script_checkflag:
	call GetScriptByte
	ld e, a
	call GetScriptByte
	ld d, a
	ld b, CHECK_FLAG
	farcall EngineFlagAction
	ld a, c
	and a
	jr z, .false
	ld a, TRUE
.false
	ld [wScriptVar], a
	ret

Script_wildoff:
	ld hl, wStatusFlags
	set STATUSFLAGS_NO_WILD_ENCOUNTERS_F, [hl]
	ret

Script_wildon:
	ld hl, wStatusFlags
	res STATUSFLAGS_NO_WILD_ENCOUNTERS_F, [hl]
	ret

Script_xycompare:
	call GetScriptByte
	ld [wXYComparePointer], a
	call GetScriptByte
	ld [wXYComparePointer + 1], a
	ret

Script_warpfacing:
	call GetScriptByte
	maskbits NUM_DIRECTIONS
	ld c, a
	ld a, [wPlayerSpriteSetupFlags]
	set PLAYERSPRITESETUP_CUSTOM_FACING_F, a
	or c
	ld [wPlayerSpriteSetupFlags], a
	; fallthrough

Script_warp:
; This seems to be some sort of error handling case.
	call GetScriptByte
	and a
	jr z, .not_ok
	ld [wMapGroup], a
	call GetScriptByte
	ld [wMapNumber], a
	call GetScriptByte
	ld [wXCoord], a
	call GetScriptByte
	ld [wYCoord], a
	ld a, SPAWN_N_A
	ld [wDefaultSpawnpoint], a
	ld a, MAPSETUP_WARP
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus
	jmp StopScript

.not_ok
	call GetScriptByte
	call GetScriptByte
	call GetScriptByte
	ld a, SPAWN_N_A
	ld [wDefaultSpawnpoint], a
	ld a, MAPSETUP_BADWARP
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus
	jmp StopScript

Script_warpmod:
	call GetScriptByte
	ld [wBackupWarpNumber], a
	call GetScriptByte
	ld [wBackupMapGroup], a
	call GetScriptByte
	ld [wBackupMapNumber], a
	ret

Script_blackoutmod:
	call GetScriptByte
	ld [wLastSpawnMapGroup], a
	call GetScriptByte
	ld [wLastSpawnMapNumber], a
	ret

Script_dontrestartmapmusic:
	ld a, TRUE
	ld [wDontPlayMapMusicOnReload], a
	ret

Script_usestonetable:
	call GetScriptByte
	ld [wStoneTableAddress], a
	call GetScriptByte
	ld [wStoneTableAddress+1], a
	ret

Script_clearstonetable:
	xor a
	ld [wStoneTableAddress], a
	ld [wStoneTableAddress+1], a
	ret

Script_changemapblocks:
	call GetScriptByte
	ld [wMapBlocksBank], a
	call GetScriptByte
	ld [wMapBlocksPointer], a
	call GetScriptByte
	ld [wMapBlocksPointer + 1], a
	call ChangeMap
	jmp BufferScreen

Script_changeblock:
	call GetScriptByte
	add 4
	ld d, a
	call GetScriptByte
	add 4
	ld e, a
	call GetBlockLocation
	call GetScriptByte
	ld [hl], a
	jmp BufferScreen

Script_refreshmap::
	xor a
	ldh [hBGMapMode], a
	call LoadOverworldTilemapAndAttrmapPals
	call GetMovementPermissions
	farcall HDMATransferTilemapAndAttrmap_Overworld
	jmp UpdateSprites

Script_warpcheck:
	call WarpCheck
	ret nc
	jmp EnableEvents

Script_newloadmap:
	call GetScriptByte
	ldh [hMapEntryMethod], a
	ld a, MAPSTATUS_ENTER
	call LoadMapStatus
	jmp StopScript

Script_reloadend:
	call Script_newloadmap
	; fallthrough

Script_end:
	call ExitScriptSubroutine
	ret nc
	xor a
	ld [wScriptRunning], a
	ld a, SCRIPT_OFF
	ld [wScriptMode], a
	ld hl, wScriptFlags
	res 0, [hl]
	jmp StopScript

Script_opentext:
	jmp OpenText

Script_reanchormap:
	call ReanchorMap
	jmp GetScriptByte

Script_writeunusedbyte:
	call GetScriptByte
	ld [wUnusedScriptByte], a
	ret

Script_nooryes:
	call ArmOWTurboAYesNo
	call NoYesBox
	jmp YesNoToScriptVar

Script_showtextfaceplayer:
	call Script_faceplayer
	; fallthrough

Script_showtext:
	call Script_opentext
	call Script_writetext
	call Script_waitbutton
	; fallthrough

Script_closetext:
	call HDMATransferTilemapAndAttrmap_Menu
	jmp CloseText

Script_autoinput:
	call GetScriptByte
	push af
	call GetScriptByte
	ld l, a
	call GetScriptByte
	ld h, a
	pop af
	jmp StartAutoInput

Script_pause:
	call GetScriptByte
	and a
	jr z, .loop
	ld [wScriptDelay], a
.loop
	ld c, 2
	call DelayFrames
	ld hl, wScriptDelay
	dec [hl]
	jr nz, .loop
	ret

Script_deactivatefacing:
	call GetScriptByte
	and a
	jr z, .no_time
	ld [wScriptDelay], a
.no_time
	ld a, SCRIPT_WAIT
	ld [wScriptMode], a
	jmp StopScript

Script_stopandsjump:
	call StopScript
	jmp Script_sjump

Script_endcallback:
	call ExitScriptSubroutine
	ld hl, wScriptFlags
	res 0, [hl]
	jmp StopScript

ExitScriptSubroutine:
; Return carry if there's no parent to return to.

	ld hl, wScriptStackSize
	ld a, [hl]
	and a
	jr z, .done
	dec [hl]
	ld e, [hl]
	ld d, $0
	ld hl, wScriptStack
	add hl, de
	add hl, de
	add hl, de
	ld a, [hli]
	ld b, a
	ld [wScriptBank], a
	ld a, [hli]
	ld e, a
	ld [wScriptPos], a
	ld a, [hl]
	ld d, a
	ld [wScriptPos + 1], a
	and a
	ret

.done
	scf
	ret

Script_endall:
	xor a
	ld [wScriptStackSize], a
	ld [wScriptRunning], a
	ld a, SCRIPT_OFF
	ld [wScriptMode], a
	ld hl, wScriptFlags
	res 0, [hl]
	jmp StopScript

Script_halloffame:
	ld hl, wGameTimerPaused
	res GAME_TIMER_COUNTING_F, [hl]
	farcall HallOfFame
	ld hl, wGameTimerPaused
	set GAME_TIMER_COUNTING_F, [hl]
	jr ReturnFromCredits

Script_credits:
	farcall RedCredits
ReturnFromCredits:
	call Script_endall
	ld a, MAPSTATUS_DONE
	call LoadMapStatus
	jmp StopScript

Script_wait:
	push bc
	call GetScriptByte
.loop
	push af
	ld c, 6
	call DelayFrames
	pop af
	dec a
	jr nz, .loop
	pop bc
	ret

Script_checksave:
	farcall CheckSave
	ld a, c
	ld [wScriptVar], a
	ret

Script_isdialogueminimal:
	xor a
	ld [wScriptVar], a
	call CheckDialogueMode
	ret nz
	xor a
	inc a
	ld [wScriptVar], a
	ret
	
Script_writetextcheckdialogue:
	call CheckDialogueMode
	jr z, .minimal_mode
	call Script_writetext
	jmp SkipTwoScriptBytes

.minimal_mode
	call SkipTwoScriptBytes
	jmp Script_writetext
