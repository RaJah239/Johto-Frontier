; ScriptCommandTable indexes (see engine/overworld/scripting.asm)
	const_def

	const scall_command ; $00
MACRO scall
	db scall_command
	dw \1 ; pointer
ENDM

	const farscall_command ; $01
MACRO farscall
	db farscall_command
	dba \1
ENDM

	const memcall_command ; $02
MACRO memcall
	db memcall_command
	dw \1 ; pointer
ENDM

	const sjump_command ; $03
MACRO sjump
	db sjump_command
	dw \1 ; pointer
ENDM

	const farsjump_command ; $04
MACRO farsjump
	db farsjump_command
	dba \1
ENDM

	const memjump_command ; $05
MACRO memjump
	db memjump_command
	dw \1 ; pointer
ENDM

	const ifequal_command ; $06
MACRO ifequal
	db ifequal_command
	db \1 ; byte
	dw \2 ; pointer
ENDM

	const ifnotequal_command ; $07
MACRO ifnotequal
	db ifnotequal_command
	db \1 ; byte
	dw \2 ; pointer
ENDM

	const iffalse_command ; $08
MACRO iffalse
	db iffalse_command
	dw \1 ; pointer
ENDM

	const iftrue_command ; $09
MACRO iftrue
	db iftrue_command
	dw \1 ; pointer
ENDM

	const ifgreater_command ; $0a
MACRO ifgreater
	db ifgreater_command
	db \1 ; byte
	dw \2 ; pointer
ENDM

	const ifless_command ; $0b
MACRO ifless
	db ifless_command
	db \1 ; byte
	dw \2 ; pointer
ENDM

	const jumpstd_command ; $0c
MACRO jumpstd
	db jumpstd_command
	dw (\1StdScript - StdScripts) / 3
ENDM

	const callstd_command ; $0d
MACRO callstd
	db callstd_command
	dw (\1StdScript - StdScripts) / 3
ENDM

	const callasm_command ; $0e
MACRO callasm
	db callasm_command
	dba \1
ENDM

	const special_command ; $0f
MACRO special
	db special_command
	dw (\1Special - SpecialsPointers) / 3
ENDM

	const memcallasm_command ; $10
MACRO memcallasm
	db memcallasm_command
	dw \1 ; asm
ENDM

	const checkmapscene_command ; $11
MACRO checkmapscene
	db checkmapscene_command
	map_id \1 ; map
ENDM

	const setmapscene_command ; $12
MACRO setmapscene
	db setmapscene_command
	map_id \1 ; map
	db \2 ; scene_id
ENDM

	const checkscene_command ; $13
MACRO checkscene
	db checkscene_command
ENDM

	const setscene_command ; $14
MACRO setscene
	db setscene_command
	db \1 ; scene_id
ENDM

	const setval_command ; $15
MACRO setval
	db setval_command
	db \1 ; value
ENDM

	const addval_command ; $16
MACRO addval
	db addval_command
	db \1 ; value
ENDM

	const random_command ; $17
MACRO random
	db random_command
	db \1 ; input
ENDM

	const checkver_command ; $18
MACRO checkver
	db checkver_command
ENDM

	const readmem_command ; $19
MACRO readmem
	db readmem_command
	dw \1 ; address
ENDM

	const writemem_command ; $1a
MACRO writemem
	db writemem_command
	dw \1 ; address
ENDM

	const loadmem_command ; $1b
MACRO loadmem
	db loadmem_command
	dw \1 ; address
	db \2 ; value
ENDM

	const readvar_command ; $1c
MACRO readvar
	db readvar_command
	db \1 ; variable_id
ENDM

	const writevar_command ; $1d
MACRO writevar
	db writevar_command
	db \1 ; variable_id
ENDM

	const loadvar_command ; $1e
MACRO loadvar
	if STRIN("\1", "VAR_") != 1
	; LEGACY: Support for the old name of "loadmem"
		loadmem \1, \2
	else
		db loadvar_command
		db \1 ; variable_id
		db \2 ; value
	endc
ENDM

	const giveitem_command ; $1f
MACRO giveitem
	if _NARG == 1
		giveitem \1, 1
	else
		db giveitem_command
		db \1 ; item
		db \2 ; quantity
	endc
ENDM

	const takeitem_command ; $20
MACRO takeitem
	if _NARG == 1
		takeitem \1, 1
	else
		db takeitem_command
		db \1 ; item
		db \2 ; quantity
	endc
ENDM

	const checkitem_command ; $21
MACRO checkitem

if _NARG == 1
	checkitem \1, 1
else
	db checkitem_command
	db \1 ; item
	db \2 ; quantity
endc
ENDM

	const givemoney_command ; $22
MACRO givemoney
	db givemoney_command
	db \1 ; account
	dt \2 ; money
ENDM

	const takemoney_command ; $23
MACRO takemoney
	db takemoney_command
	db \1 ; account
	dt \2 ; money
ENDM

	const checkmoney_command ; $24
MACRO checkmoney
	db checkmoney_command
	db \1 ; account
	dt \2 ; money
ENDM

	const givecoins_command ; $25
MACRO givecoins
	db givecoins_command
	dw \1 ; coins
ENDM

	const takecoins_command ; $26
MACRO takecoins
	db takecoins_command
	dw \1 ; coins
ENDM

	const checkcoins_command ; $27
MACRO checkcoins
	db checkcoins_command
	dw \1 ; coins
ENDM

	const addcellnum_command ; $28
MACRO addcellnum
	db addcellnum_command
	db \1 ; person
ENDM

	const delcellnum_command ; $29
MACRO delcellnum
	db delcellnum_command
	db \1 ; person
ENDM

	const checkcellnum_command ; $2a
MACRO checkcellnum
	db checkcellnum_command
	db \1 ; person
ENDM

	const checktime_command ; $2b
MACRO checktime
	db checktime_command
	db \1 ; time
ENDM

	const checkpoke_command ; $2c
MACRO checkpoke
	db checkpoke_command
	dw \1 ; pkmn
ENDM

	const checkpokelevel_command ; $2d
MACRO checkpokelevel
	db checkpokelevel_command
	dw \1 ; pkmn
	db \2 ; level
ENDM

	const givepoke_command ; $2e
MACRO givepoke
	if _NARG == 2
		givepoke \1, \2, NO_ITEM, FALSE
	elif _NARG == 3
		givepoke \1, \2, \3, FALSE
	elif _NARG == 5
		givepoke \1, \2, \3, TRUE, \4, \5
	else
		db givepoke_command
		dw \1 ; pokemon
		db \2 ; level
		db \3 ; item
		db \4 ; trainer
		if \4
			dw \5 ; nickname_pointer
			dw \6 ; ot_name_pointer
		endc
	endc
ENDM

	const giveegg_command ; $2f
MACRO giveegg
	db giveegg_command
	dw \1 ; pkmn
	db \2 ; level
ENDM

	const givepokemail_command ; $30
MACRO givepokemail
	db givepokemail_command
	dw \1 ; pointer
ENDM

	const checkpokemail_command ; $31
MACRO checkpokemail
	db checkpokemail_command
	dw \1 ; pointer
ENDM

	const checkevent_command ; $32
MACRO checkevent
	db checkevent_command
	dw \1 ; event_flag
ENDM

	const clearevent_command ; $33
MACRO clearevent
	db clearevent_command
	dw \1 ; event_flag
ENDM

	const setevent_command ; $34
MACRO setevent
	db setevent_command
	dw \1 ; event_flag
ENDM

	const checkflag_command ; $35
MACRO checkflag
	db checkflag_command
	dw \1 ; engine_flag
ENDM

	const clearflag_command ; $36
MACRO clearflag
	db clearflag_command
	dw \1 ; engine_flag
ENDM

	const setflag_command ; $37
MACRO setflag
	db setflag_command
	dw \1 ; engine_flag
ENDM

MACRO ResetEventFlag
	ld de, \1 ; load into de EVENT_FLAG
	ld b, RESET_FLAG ; reset flag/ clearevent
	call EventFlagAction
ENDM

MACRO SetEventFlag
	ld de, \1 ; load into de EVENT_FLAG
	ld b, SET_FLAG ; set flag/ setevent
	call EventFlagAction
ENDM

MACRO CheckEventFlag
	ld de, \1 ; load into de EVENT_FLAG
	ld b, CHECK_FLAG ; set checkflag/ checkevent
	call EventFlagAction
ENDM

	const wildon_command ; $38
MACRO wildon
	db wildon_command
ENDM

	const wildoff_command ; $39
MACRO wildoff
	db wildoff_command
ENDM

	const xycompare_command ; $3a
MACRO xycompare
	db xycompare_command
	dw \1 ; pointer
ENDM

	const warpmod_command ; $3b
MACRO warpmod
	db warpmod_command
	db \1 ; warp_id
	map_id \2 ; map
ENDM

	const blackoutmod_command ; $3c
MACRO blackoutmod
	db blackoutmod_command
	map_id \1 ; map
ENDM

	const warp_command ; $3d
MACRO warp
	db warp_command
	map_id \1 ; map
	db \2 ; x
	db \3 ; y
ENDM

	const getmoney_command ; $3e
MACRO getmoney
	db getmoney_command
	db \2 ; account
	db \1 ; string_buffer
ENDM

	const getcoins_command ; $3f
MACRO getcoins
	db getcoins_command
	db \1 ; string_buffer
ENDM

	const getnum_command ; $40
MACRO getnum
	db getnum_command
	db \1 ; string_buffer
ENDM

	const getmonname_command ; $41
MACRO getmonname
	db getmonname_command
	dw \2 ; pokemon (0: wScriptVar)
	db \1 ; string_buffer
ENDM

	const getitemname_command ; $42
MACRO getitemname
	db getitemname_command
	db \2 ; item
	db \1 ; string_buffer
ENDM

	const getcurlandmarkname_command ; $43
MACRO getcurlandmarkname
	db getcurlandmarkname_command
	db \1 ; string_buffer
ENDM

	const gettrainername_command ; $44
MACRO gettrainername
	db gettrainername_command
	db \2 ; trainer_group
	db \3 ; trainer_id
	db \1 ; string_buffer
ENDM

	const getstring_command ; $45
MACRO getstring
	db getstring_command
	dw \2 ; text_pointer
	db \1 ; string_buffer
ENDM

	const itemnotify_command ; $46
MACRO itemnotify
	db itemnotify_command
ENDM

	const pocketisfull_command ; $47
MACRO pocketisfull
	db pocketisfull_command
ENDM

	const opentext_command ; $48
MACRO opentext
	db opentext_command
ENDM

	const reanchormap_command ; $49
MACRO reanchormap
	if _NARG == 0
		reanchormap 0
	else
		db reanchormap_command
		db \1 ; dummy
	endc
ENDM

	const closetext_command ; $4a
MACRO closetext
	db closetext_command
ENDM

	const writeunusedbyte_command ; $4b
MACRO writeunusedbyte
	db writeunusedbyte_command
	db \1 ; byte
ENDM

	const farwritetext_command ; $4c
MACRO farwritetext
	db farwritetext_command
	dba \1
ENDM

	const writetext_command ; $4d
MACRO writetext
	db writetext_command
	dw \1 ; text_pointer
ENDM

	const repeattext_command ; $4e
MACRO repeattext
	db repeattext_command
	db \1 ; byte
	db \2 ; byte
ENDM

	const yesorno_command ; $4f
MACRO yesorno
	db yesorno_command
ENDM

	const loadmenu_command ; $50
MACRO loadmenu
	db loadmenu_command
	dw \1 ; menu_header
ENDM

	const closewindow_command ; $51
MACRO closewindow
	db closewindow_command
ENDM

	const jumptextfaceplayer_command ; $52
MACRO jumptextfaceplayer
	db jumptextfaceplayer_command
	dw \1 ; text_pointer
ENDM

	const farjumptext_command ; $53
MACRO farjumptext
	db farjumptext_command
	dba \1
ENDM

	const jumptext_command ; $54
MACRO jumptext
	db jumptext_command
	dw \1 ; text_pointer
ENDM

	const waitbutton_command ; $55
MACRO waitbutton
	db waitbutton_command
ENDM

	const promptbutton_command ; $56
MACRO promptbutton
	db promptbutton_command
ENDM

	const pokepic_command ; $57
MACRO pokepic
	db pokepic_command
	dw \1 ; pokemon (0: wScriptVar)
ENDM

	const closepokepic_command ; $58
MACRO closepokepic
	db closepokepic_command
ENDM

	const _2dmenu_command ; $59
MACRO _2dmenu
	db _2dmenu_command
ENDM

	const verticalmenu_command ; $5a
MACRO verticalmenu
	db verticalmenu_command
ENDM

	const loadpikachudata_command ; $5b
MACRO loadpikachudata
	db loadpikachudata_command
ENDM

	const randomwildmon_command ; $5c
MACRO randomwildmon
	db randomwildmon_command
ENDM

	const loadtemptrainer_command ; $5d
MACRO loadtemptrainer
	db loadtemptrainer_command
ENDM

	const loadwildmon_command ; $5e
MACRO loadwildmon
	db loadwildmon_command
	dw \1 ; pokemon
	db \2 ; level
ENDM

	const loadtrainer_command ; $5f
MACRO loadtrainer
	db loadtrainer_command
	db \1 ; trainer_group
	db \2 ; trainer_id
ENDM

	const startbattle_command ; $60
MACRO startbattle
	db startbattle_command
ENDM

	const reloadmapafterbattle_command ; $61
MACRO reloadmapafterbattle
	db reloadmapafterbattle_command
ENDM

	const catchtutorial_command ; $62
MACRO catchtutorial
	db catchtutorial_command
	db \1 ; byte
ENDM

	const trainertext_command ; $63
MACRO trainertext
	db trainertext_command
	db \1 ; text_id
ENDM

	const trainerflagaction_command ; $64
MACRO trainerflagaction
	db trainerflagaction_command
	db \1 ; action
ENDM

	const winlosstext_command ; $65
MACRO winlosstext
	db winlosstext_command
	dw \1 ; win_text_pointer
	dw \2 ; loss_text_pointer
ENDM

	const scripttalkafter_command ; $66
MACRO scripttalkafter
	db scripttalkafter_command
ENDM

	const endifjustbattled_command ; $67
MACRO endifjustbattled
	db endifjustbattled_command
ENDM

	const checkjustbattled_command ; $68
MACRO checkjustbattled
	db checkjustbattled_command
ENDM

	const setlasttalked_command ; $69
MACRO setlasttalked
	db setlasttalked_command
	db \1 ; object id
ENDM

	const applymovement_command ; $6a
MACRO applymovement
	db applymovement_command
	db \1 ; object id
	dw \2 ; data
ENDM

	const applymovementlasttalked_command ; $6b
MACRO applymovementlasttalked
	db applymovementlasttalked_command
	dw \1 ; data
ENDM

	const faceplayer_command ; $6c
MACRO faceplayer
	db faceplayer_command
ENDM

	const faceobject_command ; $6d
MACRO faceobject
	db faceobject_command
	db \1 ; object1
	db \2 ; object2
ENDM

	const variablesprite_command ; $6e
MACRO variablesprite
	db variablesprite_command
	db \1 - SPRITE_VARS ; byte
	db \2 ; sprite
ENDM

	const disappear_command ; $6f
MACRO disappear
	db disappear_command
	db \1 ; object id
ENDM

	const appear_command ; $70
MACRO appear
	db appear_command
	db \1 ; object id
ENDM

	const follow_command ; $71
MACRO follow
	db follow_command
	db \1 ; object2
	db \2 ; object1
ENDM

	const stopfollow_command ; $72
MACRO stopfollow
	db stopfollow_command
ENDM

	const moveobject_command ; $73
MACRO moveobject
	db moveobject_command
	db \1 ; object id
	db \2 ; x
	db \3 ; y
ENDM

	const writeobjectxy_command ; $74
MACRO writeobjectxy
	db writeobjectxy_command
	db \1 ; object id
ENDM

	const loademote_command ; $75
MACRO loademote
	db loademote_command
	db \1 ; bubble
ENDM

	const showemote_command ; $76
MACRO showemote
	db showemote_command
	db \1 ; bubble
	db \2 ; object id
	db \3 ; time
ENDM

	const turnobject_command ; $77
MACRO turnobject
	db turnobject_command
	db \1 ; object id
	db \2 ; facing
ENDM

	const follownotexact_command ; $78
MACRO follownotexact
	db follownotexact_command
	db \1 ; object2
	db \2 ; object1
ENDM

	const earthquake_command ; $79
MACRO earthquake
	db earthquake_command
	db \1 ; param
ENDM

	const changemapblocks_command ; $7a
MACRO changemapblocks
	db changemapblocks_command
	dba \1 ; map_data_pointer
ENDM

	const changeblock_command ; $7b
MACRO changeblock
	db changeblock_command
	db \1 ; x
	db \2 ; y
	db \3 ; block
ENDM

	const reloadmap_command ; $7c
MACRO reloadmap
	db reloadmap_command
ENDM

	const refreshmap_command ; $7d
MACRO refreshmap
	db refreshmap_command
ENDM

	const usestonetable_command ; $7e
MACRO usestonetable
	db usestonetable_command
	dw \1 ; stonetable_pointer
ENDM

	const clearstonetable_command ; $7f
MACRO clearstonetable
	db clearstonetable_command
ENDM

	const playmusic_command ; $80
MACRO playmusic
	db playmusic_command
	db \1 ; music_id
ENDM

	const encountermusic_command ; $81
MACRO encountermusic
	db encountermusic_command
ENDM

	const musicfadeout_command ; $82
MACRO musicfadeout
	db musicfadeout_command
	dw \1 ; music
	db \2 ; fadetime
ENDM

	const playmapmusic_command ; $83
MACRO playmapmusic
	db playmapmusic_command
ENDM

	const dontrestartmapmusic_command ; $84
MACRO dontrestartmapmusic
	db dontrestartmapmusic_command
ENDM

	const cry_command ; $85
MACRO cry
	db cry_command
	dw \1 ; pokemon (0: wScriptVar)
ENDM

	const playsound_command ; $86
MACRO playsound
	db playsound_command
	db \1 ; sound_id
ENDM

	const waitsfx_command ; $87
MACRO waitsfx
	db waitsfx_command
ENDM

	const warpsound_command ; $88
MACRO warpsound
	db warpsound_command
ENDM

	const specialsound_command ; $89
MACRO specialsound
	db specialsound_command
ENDM

	const autoinput_command ; $8a
MACRO autoinput
	db autoinput_command
	dba \1
ENDM

	const newloadmap_command ; $8b
MACRO newloadmap
	db newloadmap_command
	db \1 ; which_method
ENDM

	const pause_command ; $8c
MACRO pause
	db pause_command
	db \1 ; length
ENDM

	const deactivatefacing_command ; $8d
MACRO deactivatefacing
	db deactivatefacing_command
	db \1 ; time
ENDM

	const sdefer_command ; $8e
MACRO sdefer
	db sdefer_command
	dw \1 ; pointer
ENDM

	const warpcheck_command ; $8f
MACRO warpcheck
	db warpcheck_command
ENDM

	const stopandsjump_command ; $90
MACRO stopandsjump
	db stopandsjump_command
	dw \1 ; pointer
ENDM

	const endcallback_command ; $91
MACRO endcallback
	db endcallback_command
ENDM

	const end_command ; $92
MACRO end
	db end_command
ENDM

	const reloadend_command ; $93
MACRO reloadend
	db reloadend_command
	db \1 ; which_method
ENDM

	const endall_command ; $94
MACRO endall
	db endall_command
ENDM

	const pokemart_command ; $95
MACRO pokemart
	db pokemart_command
	db \1 ; dialog_id
	dw \2 ; mart_id
ENDM

	const elevator_command ; $96
MACRO elevator
	db elevator_command
	dw \1 ; floor_list_pointer
ENDM

	const trade_command ; $97
MACRO trade
	db trade_command
	db \1 ; trade_id
ENDM

	const askforphonenumber_command ; $98
MACRO askforphonenumber
	db askforphonenumber_command
	db \1 ; number
ENDM

	const phonecall_command ; $99
MACRO phonecall
	db phonecall_command
	dw \1 ; caller_name
ENDM

	const hangup_command ; $9a
MACRO hangup
	db hangup_command
ENDM

	const describedecoration_command ; $9b
MACRO describedecoration
	db describedecoration_command
	db \1 ; byte
ENDM

	const specialphonecall_command ; $9c
MACRO specialphonecall
	db specialphonecall_command
	dw \1 ; call_id
ENDM

	const checkphonecall_command ; $9d
MACRO checkphonecall
	db checkphonecall_command
ENDM

	const verbosegiveitem_command ; $9e
MACRO verbosegiveitem
	if _NARG == 1
		verbosegiveitem \1, 1
	else
		db verbosegiveitem_command
		db \1 ; item
		db \2 ; quantity
	endc
ENDM

	const verbosegiveitemvar_command ; $9f
MACRO verbosegiveitemvar
	db verbosegiveitemvar_command
	db \1 ; item
	db \2 ; var
ENDM

	const swarm_command ; $a0
MACRO swarm
	db swarm_command
	map_id \1 ; map
ENDM

	const halloffame_command ; $a1
MACRO halloffame
	db halloffame_command
ENDM

	const credits_command ; $a2
MACRO credits
	db credits_command
ENDM

	const warpfacing_command ; $a3
MACRO warpfacing
	db warpfacing_command
	db \1 ; facing
	map_id \2 ; map
	db \3 ; x
	db \4 ; y
ENDM

	const battletowertext_command ; $a4
MACRO battletowertext
	db battletowertext_command
	db \1 ; bttext_id
ENDM

	const getlandmarkname_command ; $a5
MACRO getlandmarkname
	db getlandmarkname_command
	db \2 ; landmark_id
	db \1 ; string_buffer
ENDM

	const gettrainerclassname_command ; $a6
MACRO gettrainerclassname
	db gettrainerclassname_command
	db \2 ; trainer_group
	db \1 ; string_buffer
ENDM

	const getname_command ; $a7
MACRO getname
	db getname_command
	db \2 ; type
	db \3 ; id
	db \1 ; memory
ENDM

	const wait_command ; $a8
MACRO wait
	db wait_command
	db \1 ; duration
ENDM

	const checksave_command ; $a9
MACRO checksave
	db checksave_command
ENDM

	const isdialogueminimal_command ; $aa
MACRO isdialogueminimal
	db isdialogueminimal_command
ENDM

	const writetextcheckdialogue_command ; $ab
MACRO writetextcheckdialogue
	db writetextcheckdialogue_command
	dw \1 ; Pointer to normal text
	dw \2 ; Pointer to minimal text
ENDM

	const isquicknurseset_command ; $ac
MACRO isquicknurseset
	db isquicknurseset_command
ENDM

	const isfieldactionssettoquick_command ; $ad
MACRO isfieldactionssettoquick
	db isfieldactionssettoquick_command
ENDM

	const ispokepicsonoroff_command ; $ae
MACRO ispokepicsonoroff
	db ispokepicsonoroff_command
ENDM

	const nooryes_command ; $af
MACRO nooryes
	db nooryes_command
ENDM

	const iftrue_jumptextfaceplayer_command
MACRO iftrue_jumptextfaceplayer
	db iftrue_jumptextfaceplayer_command
	dw \1 ; text_pointer
ENDM

	const jumpthistextfaceplayer_command
MACRO jumpthistextfaceplayer
	db jumpthistextfaceplayer_command
ENDM

	const endtext_command
MACRO endtext
	db endtext_command
ENDM

	const waitendtext_command
MACRO waitendtext
	db waitendtext_command
ENDM

	const jumpthisopenedtext_command
MACRO jumpthisopenedtext
	db jumpthisopenedtext_command
ENDM

	const jumpopenedtext_command
MACRO jumpopenedtext
	db jumpopenedtext_command
	dw \1 ; text_pointer
ENDM

	const iftrue_jumptext_command
MACRO iftrue_jumptext
	db iftrue_jumptext_command
	dw \1 ; text_pointer
ENDM

	const iffalse_jumptext_command
MACRO iffalse_jumptext
	db iffalse_jumptext_command
	dw \1 ; text_pointer
ENDM

	const iffalse_jumptextfaceplayer_command
MACRO iffalse_jumptextfaceplayer
	db iffalse_jumptextfaceplayer_command
	dw \1 ; text_pointer
ENDM

	const iftrue_jumpopenedtext_command
MACRO iftrue_jumpopenedtext
	db iftrue_jumpopenedtext_command
	dw \1 ; text_pointer
ENDM

	const iffalse_jumpopenedtext_command
MACRO iffalse_jumpopenedtext
	db iffalse_jumpopenedtext_command
	dw \1 ; text_pointer
ENDM

	const jumpthistext_command
MACRO jumpthistext
	db jumpthistext_command
ENDM

	const showtext_command
MACRO showtext
	db showtext_command
	dw \1 ; text_pointer
ENDM

	const showtextfaceplayer_command
MACRO showtextfaceplayer
	db showtextfaceplayer_command
	dw \1 ; text_pointer
ENDM

	const iftrue_end_command
MACRO iftrue_end
	db iftrue_end_command
ENDM

	const iffalse_endtext_command
MACRO iffalse_endtext
	db iffalse_endtext_command
ENDM

	const writethistext_command
MACRO writethistext
	db writethistext_command
ENDM

	const jumpstashedtext_command
MACRO jumpstashedtext
	db jumpstashedtext_command
ENDM

	const showthistext_command
MACRO showthistext
	db showthistext_command
ENDM

	const showthistextfaceplayer_command
MACRO showthistextfaceplayer
	db showthistextfaceplayer_command
ENDM

	const faceplayeropentext_command
MACRO faceplayeropentext
	db faceplayeropentext_command
ENDM

	const waitclosetext_command
MACRO waitclosetext
	db waitclosetext_command
ENDM

	const verbosegiveuptothreeitems_command
MACRO verbosegiveuptothreeitems
	db verbosegiveuptothreeitems_command
	db \1 ; item (or ITEM_FROM_MEM)
ENDM

	const setmonval_command
MACRO setmonval
; wScriptVar = the 8-bit ID of species \1 (a 16-bit index)
	db setmonval_command
	dw \1 ; pokemon
ENDM

	const setmoveval_command
MACRO setmoveval
; wScriptVar = the 8-bit ID of move \1 (a 16-bit index)
	db setmoveval_command
	dw \1 ; move
ENDM

	const givebp_command
MACRO givebp
	db givebp_command
	dt \1 ; battle points
ENDM

	const takebp_command
MACRO takebp
	db takebp_command
	dt \1 ; battle points
ENDM

	const checkbp_command
MACRO checkbp
	db checkbp_command
	dt \1 ; battle points
ENDM

MACRO showdefensiveability
	ld b, BANK(\1)
	ld de, \1
	call ShowDefensiveAbilityBanner
	IF _NARG < 2
	ret c ; suppressed by Neutralizing Gas
	ENDC
ENDM

; ==========================================================================
; === Macro: surefire_ability                                        ===
; ==========================================================================
; If the move used is \1 and the user has the ability, the move hits (this
; returns from _BattleCommand_CheckHit). With \3 and \4 its popup shows once
; each time the user is sent out; without them the ability is silent.
; Parameters:
;   \1 - Move animation constant (e.g., MEGAHORN)
;   \2 - Pokemon list (e.g., TrueHornPokemon)
;   \3 - (optional) SEND_OUT_POPUP_* constant (e.g., SEND_OUT_POPUP_TRUE_HORN)
;   \4 - (optional) Ability popup text label (e.g., TrueHornText)
; ==========================================================================
MACRO surefire_ability
	; Check if the specific move was used
	ld a, BATTLE_VARS_MOVE_ANIM
	call GetBattleVar
	cpmove \1
	jr nz, .skip\@

	; Check if the user has the ability
	call GetCurrentMon
	ld hl, \2
	call IsInSpeciesList
	jr nc, .skip\@

	; It hits (unless Neutralizing Gas suppresses the ability)
	IF _NARG > 2
	; its popup over the user's HUD, once per send-out
	ShowOncePerSendOutPopup \3, \4, KEEP
	ELSE
	ldh a, [hBattleTurn]
	call IsSideSuppressed
	ENDC
	ret nc

.skip\@
ENDM

; ==========================================================================
; === Macro: surefire_type_ability                                   ===
; ==========================================================================
; If the move used is of type \1 and the user has the ability, the move hits
; (this returns from _BattleCommand_CheckHit); its popup shows once each time
; the user is sent out. SpeciesHasSureHitAbility.SureHitTypes must list it too.
; Parameters:
;   \1 - Type constant (e.g., ELECTRIC)
;   \2 - Pokemon list (e.g., StormboundPokemon)
;   \3 - SEND_OUT_POPUP_* constant (e.g., SEND_OUT_POPUP_STORMBOUND)
;   \4 - Ability popup text label (e.g., StormboundText)
; ==========================================================================
MACRO surefire_type_ability
	ld a, BATTLE_VARS_MOVE_TYPE
	call GetBattleVar
	and TYPE_MASK
	cp \1
	jr nz, .skip\@
	call GetCurrentMon
	ld hl, \2
	call IsInSpeciesList
	jr nc, .skip\@
	; its popup over the user's HUD (unless Neutralizing Gas suppresses it)
	ShowOncePerSendOutPopup \3, \4, KEEP
	ret nc
.skip\@
ENDM

; ==========================================================================
; === Macro: ShowActivationOrEntryOrKOAbilityPopup                                              ===
; ==========================================================================
; Shows an ability popup over the ACTING Pokemon's HUD.
; Parameters:
;   \1 - Ability popup text label (e.g., IntimidateText)
;
; Example:
;   ShowActivationOrEntryOrKOAbilityPopup IntimidateText
; ==========================================================================

MACRO ShowActivationOrEntryOrKOAbilityPopup
	; Slide the ability popup over the acting side's HUD
	ld b, BANK(\1)
	ldh a, [hBattleTurn]
	ld c, a ; ABILITY_POPUP_PLAYER / ABILITY_POPUP_ENEMY
	ld de, \1
	farcall ShowAbilityPopup
	IF _NARG < 2
	ret c ; suppressed by Neutralizing Gas
	ENDC
ENDM

; ==========================================================================
; === Macro: ShowOncePerSendOutPopup                                      ===
; ==========================================================================
; Slides in the ability popup over the acting side's (hBattleTurn) HUD,
; once each time that side sends out a mon.
; Parameters:
;   \1 - SEND_OUT_POPUP_* constant (see constants/battle_constants.asm)
;   \2 - Ability popup text label
;
; Example:
;   ShowOncePerSendOutPopup SEND_OUT_POPUP_SURE_SHOCK, SureShockText
;
MACRO ShowOncePerSendOutPopup
	lb bc, BANK(\2), \1
	ld de, \2
	farcall _ShowOncePerSendOutPopup
	IF _NARG < 3
	ret c ; suppressed by Neutralizing Gas
	ENDC
ENDM

; As ShowOncePerSendOutPopup, over the HUD of side a
; (ABILITY_POPUP_PLAYER / ABILITY_POPUP_ENEMY) instead of the acting side's.
MACRO ShowOncePerSendOutPopupOnSide
	lb bc, BANK(\2), \1
	ld de, \2
	farcall _ShowOncePerSendOutPopupOnSide
	IF _NARG < 3
	ret c ; suppressed by Neutralizing Gas
	ENDC
ENDM

; Macro for Grand Gauntlet silent trainers
; \1 = event flag (e.g., EVENT_GG_ROOM_1_TRAINER_1)
; \2 = trainer party (e.g., SCARLET1, SCARLET2, SCARLET3)
MACRO gg_trainer
	checkevent \1
	iftrue_end
	faceplayer
	winlosstext NoText, NoText
	loadtrainer SCARLET, \2
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	iffalse .done
	sjump .heal
.done
	setevent \1
.heal
	special HealParty
	end
ENDM

; Macro for Grand Gauntlet silent trainers with 50/50 random selection.
; \1 = event flag (e.g., EVENT_GG_ROOM_1_TRAINER_1)
; \2 = primary trainer class (e.g., SCARLET)
; \3 = primary trainer party (e.g., SCARLET1)
; \4 = alt trainer class (e.g., MAXIMA)
; \5 = alt trainer party (e.g., MAXIMA1)
MACRO gg_trainer_random
	checkevent \1
	iftrue_end
	faceplayer
	winlosstext NoText, NoText
	random 2
	ifequal 0, .alt_trainer
	loadtrainer \2, \3
.sjump_main
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmap
	iffalse .done
	sjump .heal
.done
	setevent \1
.heal
	special HealParty
	end

.alt_trainer:
	loadtrainer \4, \5
	sjump .sjump_main
ENDM

; Macro for Grand Gauntlet silent trainers (section 2: rooms 26-50)
; Uses NoText2 to avoid label conflicts with section 1
; \1 = event flag (e.g., EVENT_GG_ROOM_TRAINER_1)
; \2 = trainer party (e.g., SCARLET1, SCARLET2, SCARLET3)
MACRO gg_trainer2
	checkevent \1
	iftrue_end
	faceplayer
	winlosstext NoText2, NoText2
	loadtrainer SCARLET, \2
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmapafterbattle
	callasm FadeInPalettes_EnableDynNoApply
	setevent \1
	special HealParty
	end
ENDM

; Example: gg_trainer_random2 EVENT_GG_ROOM_TRAINER_1, SCARLET, SCARLET1, MAXIMA, MAXIMA1
; Macro for Grand Gauntlet silent trainers with 50/50 random selection (section 2: rooms 26-50)
; Uses NoText2 to avoid label conflicts with section 1
; \1 = event flag (e.g., EVENT_GG_ROOM_TRAINER_1)
; \2 = primary trainer class (e.g., SCARLET)
; \3 = primary trainer party (e.g., SCARLET1)
; \4 = alt trainer class (e.g., MAXIMA)
; \5 = alt trainer party (e.g., MAXIMA1)
MACRO gg_trainer_random2
	checkevent \1
	iftrue_end
	faceplayer
	winlosstext NoText2, NoText2
	random 2
	ifequal 0, .alt_trainer
	loadtrainer \2, \3
.sjump_main
	loadvar VAR_BATTLETYPE, BATTLETYPE_CANLOSE
	startbattle
	reloadmapafterbattle
	callasm FadeInPalettes_EnableDynNoApply
	setevent \1
	special HealParty
	end

.alt_trainer:
	loadtrainer \4, \5
	sjump .sjump_main
ENDM

; Shared empty dialogue for silent trainers.
MACRO no_text
	text "<……>"
	line "<……>"
	done
ENDM

; Macro for Grand Gauntlet room crystal: checks that all required
; trainers are beaten, then offers to warp to the next floor.
; \1..N = event flags that must all be set (e.g., EVENT_GG_ROOM_1_TRAINER_1, ...)
; \N+1 = map constant (e.g., BATTLE_PLAZA_GRAND_GAUNTLET)
; \N+2 = X coordinate
; \N+3 = Y coordinate
MACRO gg_room_crystal
	REPT _NARG - 3
		checkevent \1
		iffalse .done
		SHIFT
	ENDR
	opentext
	writethistext
		text "Warp to the next"
		line "floor?"
		done
	yesorno
	iffalse_endtext
	closetext
	clearevent EVENT_GG_ROOM_ITEM_1
	clearevent EVENT_GG_ROOM_ITEM_2
	clearevent EVENT_GG_ROOM_ITEM_3
	clearevent EVENT_GG_ROOM_TRAINER_1
	clearevent EVENT_GG_ROOM_TRAINER_2
	clearevent EVENT_GG_ROOM_TRAINER_3
	playsound SFX_WARP_TO
	special FadeOutPalettes
	waitsfx
	warp \1, \2, \3
.done
	end
ENDM

DEF NUM_EVENT_COMMANDS EQU const_value

MACRO shinypokepic
	setval TRUE
	writemem wPokepicShiny
	pokepic \1
ENDM

MACRO overworldmon
; Show a Pokemon's picture while its cry plays, marking it as seen.
; Returns to the caller, so text can follow.
	setmonval \1
	callstd OverworldMonScript
ENDM

MACRO wildpokepic
; The pokepic of a wild mon about to be battled: its DVs are rolled now, so
; it shows in its shiny colours if it's going to be shiny.
	setmonval \1
	callasm PrerollWildPokepic
	pokepic 0
ENDM

; Reward cooldowns (engine/overworld/cooldown.asm). checkcooldown leaves TRUE in
; wScriptVar while the slot is locked (CooldownRemainingText then has the time left).
MACRO checkcooldown
	setval \1
	callasm CheckCooldownScript
ENDM

MACRO startcooldown
	setval \1
	callasm StartCooldownScript
ENDM

MACRO clearcooldown
	setval \1
	callasm ClearCooldownScript
ENDM
