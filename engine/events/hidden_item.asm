HiddenItemScript::
	opentext
	readmem wHiddenItemID
	getitemname STRING_BUFFER_3, USE_SCRIPT_VAR
	callasm .append_tmhm_move_name
	writetext .PlayerFoundItemText
	giveitem ITEM_FROM_MEM
	special ShowItemIcon
	iffalse .bag_full
	callasm SetMemEvent
	specialsound
	itemnotify
	sjump .finish

.bag_full
	promptbutton
	pocketisfull
	waitbutton

.finish
	closetext
	end

.append_tmhm_move_name
	ld de, wStringBuffer3 + STRLEN("TM##")
	farjp AppendTMHMMoveName

.PlayerFoundItemText:
	text_farend _PlayerFoundItemText

SetMemEvent:
	ld hl, wHiddenItemEvent
	ld a, [hli]
	ld d, [hl]
	ld e, a
	ld b, SET_FLAG
	jmp EventFlagAction
