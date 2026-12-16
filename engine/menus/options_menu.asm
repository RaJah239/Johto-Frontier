DEF NUM_OPTIONS EQU 42
DEF OPTIONS_VISIBLE_ROWS EQU 7
DEF EXPERIENCE_OPTION EQU 27
DEF EXPERIENCE_DESCRIPTION_PAGES EQU 5
DEF DESCRIPTION_BOX_Y EQU SCREEN_HEIGHT - 4
DEF DESCRIPTION_TEXT_Y EQU DESCRIPTION_BOX_Y + 1

_Option:
	call ClearJoypad
	ld hl, hInMenu
	ld a, [hl]
	push af
	ld [hl], TRUE
	call ClearBGPalettes
	xor a
	ld [wOptionsScrollOffset], a
	ld [wJumptableIndex], a
	call Options_LoadEdgeTiles
	call OptionsMenu_Redraw
	call WaitBGMap
	ld b, SCGB_PLAIN
	call GetSGBLayout
	ld hl, Options_BGPalettes
	ld de, wBGPals1
	ld bc, 1 palettes
	call FarCopyColorWRAM
	call SetDefaultBGPAndOBP

.joypad_loop
	xor a
	ldh [hBGMapMode], a
	call JoyTextDelay
	ldh a, [hJoyPressed]
	and START | B_BUTTON
	jr nz, .ExitOptions
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr z, .not_a
	ld a, [wJumptableIndex]
	cp NUM_OPTIONS - 1 ; A on Done still exits.
	jr z, .ExitOptions
	call OptionsMenu_DescriptionPageCount
	ld b, a
	ld a, [wOptionsDescriptionPage]
	inc a
	cp b
	jr c, .save_description_page
	xor a
.save_description_page
	ld [wOptionsDescriptionPage], a
	call OptionsMenu_DrawDescription
	jr .wait

.not_a
	call OptionsControl
	jr c, .dpad
	call GetOptionPointer
	jr c, .ExitOptions
	jr .wait

.dpad
	and a
	jr z, .move_cursor
	call OptionsMenu_Redraw
	jr .wait

.move_cursor
	call Options_UpdateCursorPosition
.wait
	ld a, 1
	ldh [hBGMapMode], a
	ld c, 3
	call DelayFrames
	jr .joypad_loop

.ExitOptions:
	ld de, SFX_TRANSACTION
	call PlaySFX
	call DelayFrame
	pop af
	ldh [hInMenu], a
	ret

Options_LoadEdgeTiles:
	ld hl, .EdgeTiles
	ld de, vTiles2 tile $00
	lb bc, BANK(.EdgeTiles), 3
	jmp DecompressRequest2bpp

.EdgeTiles:
	INCBIN "gfx/options/edge.2bpp.lz"

Options_BGPalettes:
	INCLUDE "gfx/options/options_bg.pal"

Options_DrawEdges:
	hlcoord 0, 0
	ld a, $01 ; left edge tile
	ld bc, SCREEN_WIDTH - 2
	ld d, DESCRIPTION_BOX_Y
.edge_loop
	ld [hli], a
	inc a ; $02 = right edge tile
	add hl, bc
	ld [hli], a
	dec a ; $01 = left edge tile
	dec d
	jr nz, .edge_loop
	ret

OptionsMenu_Redraw:
	xor a
	ldh [hBGMapMode], a
	hlcoord 0, 0
	ld a, " "
	lb bc, DESCRIPTION_BOX_Y, SCREEN_WIDTH
	call FillBoxWithByte
	call Options_DrawEdges
	call OptionsMenu_DrawLabels
	call OptionsMenu_LoadOptions
	call Options_UpdateCursorPosition
	ld a, 1
	ldh [hBGMapMode], a
	ret

OptionsMenu_DrawLabels:
	hlcoord 2, 0
	ld a, [wOptionsScrollOffset]
	ld b, a
	ld c, OPTIONS_VISIBLE_ROWS
.loop
	push bc
	push hl
	ld a, b
	ld hl, .Labels
	ld bc, 2
	call AddNTimes
	ld e, [hl]
	inc hl
	ld d, [hl]
	pop hl
	call PlaceString
	pop bc
	ld de, 2 * SCREEN_WIDTH
	add hl, de
	inc b
	dec c
	jr nz, .loop
	ret

.Labels:
	table_width 2, .Labels
	dw .TextSpeed
	dw .BattleScene
	dw .Sound
	dw .RealTimeClock
	dw .RunningShoes
	dw .MinimalDialogue
	dw .IdleSpin
	dw .WildEncounters
	dw .FoeIdleAnim
	dw .TimeOfDayTint
	dw .BattleTint
	dw .WeatherEffects
	dw .QuickNurse
	dw .FieldActions
	dw .PokePics
	dw .IntrosOutros
	dw .MonCries
	dw .DamageInfo
	dw .WeatherText
	dw .AbilityBanners
	dw .StatSkipMessages
	dw .EffectiveText
	dw .StatusText
	dw .FieldHazardsText
	dw .RecoilText
	dw .KnockoutFlair
	dw .ScaledExp
	assert (@ - .Labels) / 2 == EXPERIENCE_OPTION
	dw .ExpShare
	dw .ExpNLvUp
	dw .Nicknaming
	dw .RematchPrompt
	dw .HardMode
	dw .TurboAButton
	dw .TurboBButton
	dw .QuickSave
	dw .FastBoot
	dw .AutoBicycle
	dw .BikeTurning
	dw .BicycleMusic
	dw .SurfMusic
	dw .Frame
	dw .Done
	assert_table_length NUM_OPTIONS

.TextSpeed:        db "Text Speed@"
.BattleScene:      db "Battle Scene@"
.Sound:            db "Audio Mode@"
.RealTimeClock:    db "Real Time Clock@"
.RunningShoes:     db "Running Shoes@"
.MinimalDialogue:  db "Dialogue/Text@"
.IdleSpin:         db "Idle Spin@"
.WildEncounters:   db "Wild Encounters@"
.FoeIdleAnim:      db "Foe Idle Anim@"
.TimeOfDayTint:    db "Time Tint@"
.BattleTint:       db "Battle Tint@"
.WeatherEffects:   db "Weather Effects@"
.QuickNurse:       db "#mon Center@"
.FieldActions:     db "Field Actions@"
.PokePics:         db "#pics@"
.IntrosOutros:     db "Intros & Outros@"
.MonCries:         db "#mon Cries@"
.DamageInfo:       db "Damage Info@"
.WeatherText:      db "Weather Text@"
.AbilityBanners:   db "Ability Banners@"
.StatSkipMessages: db "Stat Messages@"
.EffectiveText:    db "Effective Text@"
.StatusText:       db "Status Text@"
.FieldHazardsText: db "Field Hazards@"
.RecoilText:       db "Recoil Text@"
.KnockoutFlair:    db "Knockout Flair@"
.ScaledExp:        db "Experience Gain@"
.ExpShare:         db "Experience@"
.ExpNLvUp:         db "Exp & Level Up@"
.Nicknaming:       db "Nicknaming@"
.RematchPrompt:    db "Rematch Prompt@"
.HardMode:         db "Hard Mode@"
.TurboAButton:     db "Turbo A Button@"
.TurboBButton:     db "Turbo B Button@"
.QuickSave:        db "Quick Save@"
.FastBoot:         db "Booting Options@"
.AutoBicycle:      db "Auto Bicycle@"
.BikeTurning:      db "Bike Turning@"
.BicycleMusic:     db "Bicycle Music@"
.SurfMusic:        db "Surf Music@"
.Frame:            db "Frame   :Type@"
.Done:             db "Done@"

OptionsMenu_LoadOptions:
	ld a, [wJumptableIndex]
	push af
	ld a, [wOptionsScrollOffset]
	ld [wJumptableIndex], a
	xor a
	ldh [hJoyPressed], a
	ld c, OPTIONS_VISIBLE_ROWS
.print_text_loop
	push bc
	xor a
	ldh [hJoyLast], a
	call GetOptionPointer
	pop bc
	ld hl, wJumptableIndex
	inc [hl]
	dec c
	jr nz, .print_text_loop
	pop af
	ld [wJumptableIndex], a
	ret

GetOptionPointer:
	ld a, [wJumptableIndex]
	call StackJumpTable

.Pointers:
	table_width 2, .Pointers
	dw Options_TextSpeed
	dw Options_BattleScene
	dw Options_Sound
	dw Options_RealTimeClock
	dw Options_RunningShoes
	dw Options_MinimalDialogue
	dw Options_IdleSpin
	dw Options_WildEncounters
	dw Options_FoeIdleAnim
	dw Options_TimeOfDayTint
	dw Options_BattleTint
	dw Options_WeatherEffects
	dw Options_QuickNurse
	dw Options_FieldActions
	dw Options_Pokepics
	dw Options_IntrosOutros
	dw Options_MonCries
	dw Options_DamageInfo
	dw Options_WeatherText
	dw Options_AbilityBanners
	dw Options_StatSkipMessages
	dw Options_EffectiveText
	dw Options_StatusText
	dw Options_FieldHazardsText
	dw Options_RecoilText
	dw Options_KnockoutFlair
	dw Options_Scaled_Exp
	dw Options_ExpShare
	dw Options_ExpNLvUp
	dw Options_Nicknaming
	dw Options_RematchPrompt
	dw Options_HardMode
	dw Options_TurboAButton
	dw Options_TurboBButton
	dw Options_QuickSave
	dw Options_FastBoot
	dw Options_AutoBicycle
	dw Options_BikeTurning
	dw Options_BicycleMusic
	dw Options_SurfMusic
	dw Options_Frame
	dw Options_Done
	assert_table_length NUM_OPTIONS

	const_def
	const OPT_TEXT_SPEED_FAST ; 1
	const OPT_TEXT_SPEED_NONE ; 2

Options_TextSpeed:
	call GetTextSpeed
	ldh a, [hJoyPressed]
	bit D_RIGHT_F, a
	jr nz, .LeftPressed
	bit D_LEFT_F, a
	jr z, .NonePressed
	ld a, c ; right pressed
	cp OPT_TEXT_SPEED_NONE
	jr c, .Increase
	ld c, OPT_TEXT_SPEED_FAST - 1

.Increase:
	inc c
	ld a, e
	jr .Save

.LeftPressed:
	ld a, c
	and a
	jr nz, .Decrease
	ld c, OPT_TEXT_SPEED_NONE + 1
.Decrease:
	dec c
	ld a, d
.Save:
	ld b, a
	ld a, [wOptions]
	and $f0
	or b
	ld [wOptions], a
.NonePressed:
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Strings:
; entries correspond to OPT_TEXT_SPEED_* constants
	dw .Fast
	dw .None

.Fast: db "Fast   @"
.None: db "Instant@"

GetTextSpeed:
; converts TEXT_DELAY_* value in a to OPT_TEXT_SPEED_* value in c,
; with previous/next TEXT_DELAY_* values in d/e
	ld a, [wOptions]
	and TEXT_DELAY_MASK
	cp TEXT_DELAY_FAST
	jr z, .fast
	cp TEXT_DELAY_NONE
.none
	ld c, OPT_TEXT_SPEED_NONE
	lb de, TEXT_DELAY_FAST, TEXT_DELAY_FAST
	ret

.fast
	ld c, OPT_TEXT_SPEED_FAST
	lb de, TEXT_DELAY_NONE, TEXT_DELAY_NONE
	ret

Options_BattleScene:
	ld hl, wOptions
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit BATTLE_SCENE, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.LeftPressed:
	bit BATTLE_SCENE, [hl]
	jr z, .ToggleOff
	jr .ToggleOn

.NonePressed:
	bit BATTLE_SCENE, [hl]
	jr nz, .ToggleOff

.ToggleOn:
	res BATTLE_SCENE, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	set BATTLE_SCENE, [hl]
	ld de, .Off

.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_ExpShare:
	ld hl, wExpShareToggle
	; Forced on during a Grand Gauntlet run: still draw it, but ignore
	; left/right so it can only be changed outside.
	ld a, [wGrandGauntletRun]
	and a
	jr nz, .ToggleOn

	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit EXP_SHARE, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit EXP_SHARE, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit EXP_SHARE, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res EXP_SHARE, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set EXP_SHARE, [hl]
	ld de, .On

.Display:
	call OptionsMenu_PlaceValue
	ld bc, -4 ; Both values fit on the second row starting at column 6.
	add hl, bc
	call PlaceString
	and a
	ret

.Off: db "Participants@"
.On:  db "Party-wide  @"

Options_RunningShoes:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit RUNNING_SHOES, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit RUNNING_SHOES, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit RUNNING_SHOES, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res RUNNING_SHOES, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set RUNNING_SHOES, [hl]
	ld de, .On
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Off: db "Off@"
.On:  db "On @"

Options_RecoilText:
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit SKIP_RECOIL_TEXT, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.LeftPressed:
	bit SKIP_RECOIL_TEXT, [hl]
	jr z, .ToggleOff
	jr .ToggleOn

.NonePressed:
	bit SKIP_RECOIL_TEXT, [hl]
	jr nz, .ToggleOff

.ToggleOn:
	res SKIP_RECOIL_TEXT, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	set SKIP_RECOIL_TEXT, [hl]
	ld de, .Off

.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_SurfMusic:
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit SKIP_SURF_MUSIC, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit SKIP_SURF_MUSIC, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit SKIP_SURF_MUSIC, [hl]
	jr nz, .ToggleOn
.ToggleOff:
	res SKIP_SURF_MUSIC, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set SKIP_SURF_MUSIC, [hl]
	ld de, .On
.Display:
	; If the option was just toggled while surfing, switch between the
	; map music and the Surfing music right away.
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .display_value
	ld a, [wPlayerState]
	cp PLAYER_SURF
	jr z, .update_music
	cp PLAYER_SURF_PIKA
	jr nz, .display_value
.update_music
	call PlayMapMusic

.display_value
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "Off@"
.Off: db "On @"

Options_HardMode:
	ld a, [wEventFlags + EVENT_LEAGUE_HARD_MODE_LOCKED / 8]
	bit EVENT_LEAGUE_HARD_MODE_LOCKED % 8, a
	ld hl, wOptions2
	jr nz, .NonePressed
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit HARD_MODE, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit HARD_MODE, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit HARD_MODE, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res HARD_MODE, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set HARD_MODE, [hl]
	ld de, .On
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Off: db "Off@"
.On:  db "On @"

Options_StatusText:
 	ld hl, wOptions3
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit STATUS_TEXT, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
.LeftPressed:
 	bit STATUS_TEXT, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
.NonePressed:
 	bit STATUS_TEXT, [hl]
 	jr nz, .ToggleOn
 .ToggleOff:
 	res STATUS_TEXT, [hl]
 	ld de, .On
 	jr .Display
 
.ToggleOn:
 	set STATUS_TEXT, [hl]
 	ld de, .Off
 
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_Sound:
	ldh a, [hJoyPressed]
	bit D_RIGHT_F, a
	jr nz, .RightPressed
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	jr .NonePressed

.RightPressed:
; Mono -> Stereo -> No -> Mono
	ld a, [wOptions3]
	bit NO_MUSIC, a
	jr nz, .SetMono
	ld a, [wOptions]
	bit STEREO, a
	jr nz, .SetNoMusic
	jr .SetStereo

.LeftPressed:
; Mono -> No -> Stereo -> Mono
	ld a, [wOptions3]
	bit NO_MUSIC, a
	jr nz, .SetStereo
	ld a, [wOptions]
	bit STEREO, a
	jr nz, .SetMono
	jr .SetNoMusic

.NonePressed:
; No direction pressed: just show whatever is currently selected.
	ld a, [wOptions3]
	bit NO_MUSIC, a
	jr nz, .ShowNoMusic
	ld a, [wOptions]
	bit STEREO, a
	jr nz, .ShowStereo
.ShowMono:
	ld de, .Mono
	jr .Display

.ShowStereo:
	ld de, .Stereo
	jr .Display

.ShowNoMusic:
	ld de, .No
	jr .Display

.SetMono:
	ld a, [wOptions]
	res STEREO, a
	ld [wOptions], a
	ld a, [wOptions3]
	res NO_MUSIC, a
	ld [wOptions3], a
	jr .Restart

.SetStereo:
	ld a, [wOptions]
	set STEREO, a
	ld [wOptions], a
	ld a, [wOptions3]
	res NO_MUSIC, a
	ld [wOptions3], a
	jr .Restart

.SetNoMusic:
	ld a, [wOptions3]
	set NO_MUSIC, a
	ld [wOptions3], a
; Restarting with the flag set stops the current track, and the gate
; in _PlayMusic keeps everything after it silent.
.Restart:
	call RestartMapMusic
	jr .NonePressed

.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Mono:   db "Mono  @"
.Stereo: db "Stereo@"
.No:     db "Off   @"

Options_RealTimeClock:
; On: the cartridge's clock, which keeps running while the Game Boy is off.
; Off: the game's own clock, which only runs while you play and is
; NO_RTC_SPEEDUP times faster (a day lasts 4 hours).
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .Display
	ld a, [wOptions5]
	bit NO_RTC, a
	jr nz, .SwitchOn
; Start the game's clock from the time it is now.
	call GetClock
	ld hl, wOptions5
	set NO_RTC, [hl]
	jr .Display

.SwitchOn:
; Set the cartridge's clock to the game's time, so nothing jumps.
	ld hl, wOptions5
	res NO_RTC, [hl]
	call SetClock

.Display:
	ld de, .On
	ld a, [wOptions5]
	bit NO_RTC, a
	jr z, .Place
	ld de, .Off
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_MinimalDialogue:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit MINIMAL_DIALOGUE, [hl]
	jr nz, .ToggleMinimum
	jr .ToggleNormal

.LeftPressed:
	bit MINIMAL_DIALOGUE, [hl]
	jr z, .ToggleNormal
	jr .ToggleMinimum

.NonePressed:
	bit MINIMAL_DIALOGUE, [hl]
	jr nz, .ToggleNormal

.ToggleMinimum:
	res MINIMAL_DIALOGUE, [hl]
	ld de, .Minimum
	jr .Display

.ToggleNormal:
	set MINIMAL_DIALOGUE, [hl]
	ld de, .Normal

.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Strings:
; entries correspond to OPT_DIALOGUE_* constants
	dw .Normal
	dw .Minimum

.Normal:   db "Normal @"
.Minimum:  db "Minimal@"

Options_StatSkipMessages:
	ld hl, wOptions3
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit STAT_MESSAGES, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit STAT_MESSAGES, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit STAT_MESSAGES, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res STAT_MESSAGES, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set STAT_MESSAGES, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "Show@"
.Off: db "Skip@"

Options_Nicknaming:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit NICKNAMING, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit NICKNAMING, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit NICKNAMING, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res NICKNAMING, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set NICKNAMING, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_FieldHazardsText:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit FIELD_HAZARDS, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit FIELD_HAZARDS, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit FIELD_HAZARDS, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res FIELD_HAZARDS, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set FIELD_HAZARDS, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_KnockoutFlair:
	ld hl, wTextboxFlags
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit KNOCKOUT_FLAIR_F, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit KNOCKOUT_FLAIR_F, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit KNOCKOUT_FLAIR_F, [hl]
	jr nz, .ToggleOn
.ToggleOff:
	res KNOCKOUT_FLAIR_F, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set KNOCKOUT_FLAIR_F, [hl]
	ld de, .On
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Off: db "Off@"
.On:  db "On @"

Options_DamageInfo:
; Off: normal move info box. On: taller move info box with the damage
; range of the highlighted move, and the foe's HP numbers under its HP bar.
	ld hl, wTextboxFlags
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit DAMAGE_INFO_F, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit DAMAGE_INFO_F, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit DAMAGE_INFO_F, [hl]
	jr nz, .ToggleOn
.ToggleOff:
	res DAMAGE_INFO_F, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set DAMAGE_INFO_F, [hl]
	ld de, .On
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Off: db "Off@"
.On:  db "On @"

Options_IdleSpin:
; The idle player spins on the spot in the overworld (IDLE_SPIN_F set = On)
	ld hl, wTextboxFrame
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .Display
	ld a, [hl]
	xor 1 << IDLE_SPIN_F
	ld [hl], a
.Display:
	ld de, .Off
	bit IDLE_SPIN_F, [hl]
	jr z, .Place
	ld de, .On
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Off: db "Off@"
.On:  db "On @"

Options_WildEncounters:
; Manual / Auto / Run: AUTO_WILD set = the AI plays wild battles, and with
; wAutoWildRun too it runs from them
	ldh a, [hJoyPressed]
	ld b, a
	and D_LEFT | D_RIGHT
	jr z, .Display
	call .GetMode
	bit D_LEFT_F, b
	jr nz, .left
	inc a
	cp 3
	jr c, .set
	xor a
	jr .set

.left
	and a
	jr nz, .back
	ld a, 3
.back
	dec a
.set
	ld hl, wOptions5
	res AUTO_WILD, [hl]
	and a
	jr z, .store_run ; Manual
	set AUTO_WILD, [hl]
	dec a ; 0 = Auto, 1 = Run
.store_run
	ld [wAutoWildRun], a
.Display:
	call .GetMode
	ld de, .Manual
	and a
	jr z, .Place
	ld de, .Auto
	dec a
	jr z, .Place
	ld de, .Run
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.GetMode:
; Return a = 0 Manual, 1 Auto, 2 Run.
	ld a, [wOptions5]
	bit AUTO_WILD, a
	ld a, 0
	ret z
	ld a, [wAutoWildRun]
	and 1
	inc a
	ret

.Manual: db "Manual@"
.Auto:   db "Auto  @"
.Run:    db "Run   @"

Options_FoeIdleAnim:
; The foe's pic loops its animation in the battle menus (FOE_IDLE_OFF_F set = Off)
	ld hl, wTextboxFrame
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .Display
	ld a, [hl]
	xor 1 << FOE_IDLE_OFF_F
	ld [hl], a
.Display:
	ld de, .On
	bit FOE_IDLE_OFF_F, [hl]
	jr z, .Place
	ld de, .Off
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_TimeOfDayTint:
; Overworld palette tint for morning, evening and night (NO_TOD_TINT set = Off)
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .Display
	ld a, [hl]
	xor 1 << NO_TOD_TINT
	ld [hl], a
; Recompute the map palette set and make the overworld reload its colors.
	farcall ReplaceTimeOfDayPals
	ld a, $ff
	ld [wCurTimeOfDay], a
.Display:
	ld de, .On
	ld a, [wOptions5]
	bit NO_TOD_TINT, a
	jr z, .Place
	ld de, .Off
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_BattleTint:
; Night and weather colors in battle (NO_BATTLE_TINT set = Off)
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .Display
	ld a, [hl]
	xor 1 << NO_BATTLE_TINT
	ld [hl], a
.Display:
	ld de, .On
	ld a, [wOptions5]
	bit NO_BATTLE_TINT, a
	jr z, .Place
	ld de, .Off
.Place:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_WeatherEffects:
; Overworld weather particles, tints and sun shimmer (set = Off)
	ld hl, wTextboxFlags
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit OW_WEATHER_OFF_F, [hl]
	jr nz, .ToggleOn
	jr .ToggleOff

.LeftPressed:
	bit OW_WEATHER_OFF_F, [hl]
	jr z, .ToggleOff
	jr .ToggleOn

.NonePressed:
	bit OW_WEATHER_OFF_F, [hl]
	jr nz, .ToggleOff

.ToggleOn:
	res OW_WEATHER_OFF_F, [hl]
	ld de, .On
	jr .Display

.ToggleOff:
	set OW_WEATHER_OFF_F, [hl]
	ld de, .Off
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_WeatherText:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit WEATHER_TEXT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit WEATHER_TEXT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit WEATHER_TEXT, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res WEATHER_TEXT, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set WEATHER_TEXT, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_EffectiveText:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit EFFECTIVE_TEXT, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit EFFECTIVE_TEXT, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit EFFECTIVE_TEXT, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res EFFECTIVE_TEXT, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set EFFECTIVE_TEXT, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_ExpNLvUp:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit EXP_N_LV_UP, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit EXP_N_LV_UP, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit EXP_N_LV_UP, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res EXP_N_LV_UP, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set EXP_N_LV_UP, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "Show@"
.Off: db "Skip@"

Options_IntrosOutros:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit INTRO_OUTROS, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit INTRO_OUTROS, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit INTRO_OUTROS, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res INTRO_OUTROS, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set INTRO_OUTROS, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_MonCries:
	ld hl, wOptions3
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit MON_CRIES, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit MON_CRIES, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit MON_CRIES, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res MON_CRIES, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set MON_CRIES, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_Pokepics:
	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit POKE_PICS, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit POKE_PICS, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit POKE_PICS, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res POKE_PICS, [hl]
	ld de, .On
	jr .Display
 
 .ToggleOn:
	set POKE_PICS, [hl]
	ld de, .Off
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "On @"
.Off: db "Off@"

Options_Scaled_Exp:
; Three modes packed across two bytes: SCALED_EXP (wOptions2) is the
; low bit and ZERO_EXP_F (wTextboxFlags) the high one, so 0 = Normal,
; 1 = Scaled, 2 = Zero. SCALED_EXP stays where it was so a save that
; was already on Scaled still reads as Scaled. Both bits set cannot
; come from the menu; .Strings has a fourth entry so the index stays
; in bounds, and it shows Zero, which is what the battle code does
; with that value too. Normal unlocks when the Champion event is set.

; Locked to Scaled during a Grand Gauntlet run: still draw it, but
; ignore left/right so it can only be changed outside.
	ld a, [wGrandGauntletRun]
	and a
	jr z, .NotLocked
	ld c, 1 ; Scaled
	jr .ShowCurrent

.NotLocked:
	ld de, EVENT_PLAYER_IS_THE_POKEMON_LEAGUE_CHAMPION
	ld b, CHECK_FLAG
	call EventFlagAction
	ld a, c
	and a
	jr nz, .AfterChampion

	call .GetCurrent
	ld a, c
	and a
	jr nz, .BeforeChampionInput
	ld c, 1 ; Normal is locked before becoming Champion
	ld a, c
	jr .Save

.BeforeChampionInput:
	ldh a, [hJoyPressed]
	bit D_RIGHT_F, a
	jr nz, .ToggleBeforeChampion
	bit D_LEFT_F, a
	jr z, .ShowCurrent
.ToggleBeforeChampion:
	ld a, c
	cp 2
	jr z, .SetScaledBeforeChampion
	ld a, 2 ; Scaled -> Zero
	jr .Save

.SetScaledBeforeChampion:
	ld a, 1 ; Zero -> Scaled
	jr .Save

.AfterChampion:
	call .GetCurrent

	ldh a, [hJoyPressed]
	bit D_RIGHT_F, a
	jr nz, .RightPressed
	bit D_LEFT_F, a
	jr z, .ShowCurrent
; Left: Normal -> Zero -> Scaled -> Normal
	ld a, c
	and a
	jr nz, .LeftDecrement
	ld a, 2
	jr .Save

.LeftDecrement:
	dec a
	jr .Save

.RightPressed:
; Right: Normal -> Scaled -> Zero -> Normal
	ld a, c
	cp 2
	jr c, .Increase
	xor a
	jr .Save

.Increase:
	inc a
.Save:
	ld c, a
; low bit -> wOptions2 SCALED_EXP
	ld a, [wOptions2]
	res SCALED_EXP, a
	ld b, a
	ld a, c
	and 1
	jr z, .ScaledOff
	set SCALED_EXP, b
.ScaledOff:
	ld a, b
	ld [wOptions2], a
; high bit -> wTextboxFlags ZERO_EXP_F
	ld a, [wTextboxFlags]
	res ZERO_EXP_F, a
	ld b, a
	ld a, c
	and 2
	jr z, .ZeroOff
	set ZERO_EXP_F, b
.ZeroOff:
	ld a, b
	ld [wTextboxFlags], a
.ShowCurrent:
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

; c = the current mode, 0-3, built from the two bits.
.GetCurrent:
	ld c, 0
	ld a, [wOptions2]
	bit SCALED_EXP, a
	jr z, .ReadZero
	inc c
.ReadZero:
	ld a, [wTextboxFlags]
	bit ZERO_EXP_F, a
	ret z
	inc c
	inc c
	ret

.Strings:
	table_width 2, .Strings
	dw .Normal
	dw .Scaled
	dw .Zero
	dw .Zero
	assert_table_length 4

.Normal: db "Normal@"
.Scaled: db "Scaled@"
.Zero:   db "Zero  @"

Options_QuickNurse:
	ld hl, wOptions2
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit NURSE_HEAL, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn
 
 .LeftPressed:
	bit NURSE_HEAL, [hl]
	jr z, .ToggleOn
	jr .ToggleOff
 
 .NonePressed:
	bit NURSE_HEAL, [hl]
	jr nz, .ToggleOn
 
 .ToggleOff:
	res NURSE_HEAL, [hl]
	ld de, .Off
	jr .Display
 
 .ToggleOn:
	set NURSE_HEAL, [hl]
	ld de, .On
 .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "Quick @"
.Off: db "Normal@"

Options_FastBoot:
; Three boot targets packed across two bytes. FAST_BOOT (wOptions2)
; is the low bit and MAIN_MENU_BOOT_F (wTextboxFlags) the high one,
; but the bit values are deliberately not the display order: the old
; FAST_BOOT toggle has always meant "In Game", so it keeps meaning
; exactly that and an existing save does not silently change what it
; does. The stored pair therefore reads 0 = Intro, 1 (high) = Main
; Menu, 2 (low) = In Game, and .Save writes them back the same way.
; Both bits set cannot come from the menu; only other code setting
; FAST_BOOT on top of a saved Main Menu produces it, and low wins
; there too so it still reads In Game.
	call .GetCurrent
	ldh a, [hJoyPressed]
	bit D_RIGHT_F, a
	jr nz, .RightPressed
	bit D_LEFT_F, a
	jr z, .ShowCurrent
; Left: Intro -> In Game -> Main Menu -> Intro
	ld a, c
	and a
	jr nz, .Decrease
	ld a, 2
	jr .Save

.Decrease:
	dec a
	jr .Save

.RightPressed:
; Right: Intro -> Main Menu -> In Game -> Intro
	ld a, c
	cp 2
	jr c, .Increase
	xor a
	jr .Save

.Increase:
	inc a
.Save:
	ld c, a
; high bit: Main Menu
	ld a, [wTextboxFlags]
	res MAIN_MENU_BOOT_F, a
	ld b, a
	ld a, c
	and 1
	jr z, .HighDone
	set MAIN_MENU_BOOT_F, b
.HighDone:
	ld a, b
	ld [wTextboxFlags], a
; low bit: In Game
	ld a, [wOptions2]
	res FAST_BOOT, a
	ld b, a
	ld a, c
	and 2
	jr z, .LowDone
	set FAST_BOOT, b
.LowDone:
	ld a, b
	ld [wOptions2], a
.ShowCurrent:
	ld b, 0
	ld hl, .Strings
	add hl, bc
	add hl, bc
	ld e, [hl]
	inc hl
	ld d, [hl]
; One column left of the usual value column: "Main Menu" is nine
; characters and column 11 only leaves room for eight before the
; textbox border.
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

; c = the current boot target, 0-2. FAST_BOOT is tested first so a
; save that only carries the old toggle still reads as In Game.
.GetCurrent:
	ld a, [wOptions2]
	bit FAST_BOOT, a
	ld c, 2
	ret nz
	ld c, 0
	ld a, [wTextboxFlags]
	bit MAIN_MENU_BOOT_F, a
	ret z
	inc c
	ret

.Strings:
	table_width 2, .Strings
	dw .Intro
	dw .MainMenu
	dw .InGame
	dw .InGame
	assert_table_length 4

.Intro:    db "Intro    @"
.MainMenu: db "Main Menu@"
.InGame:   db "In Game  @"

Options_TurboAButton:
 	ld hl, wOptions3
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit TURBO_A_BUTTON, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
 .LeftPressed:
 	bit TURBO_A_BUTTON, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
 .NonePressed:
 	bit TURBO_A_BUTTON, [hl]
 	jr nz, .ToggleOn
 
 .ToggleOff:
 	res TURBO_A_BUTTON, [hl]
 	ld de, .Off
 	jr .Display
 
 .ToggleOn:
 	set TURBO_A_BUTTON, [hl]
 	ld de, .On
  .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
 	and a
 	ret

.On:  db "On @"
.Off: db "Off@"

Options_AbilityBanners:
 	ld hl, wOptions4
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit ABILITY_BANNERS, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit ABILITY_BANNERS, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit ABILITY_BANNERS, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res ABILITY_BANNERS, [hl]
	ld de, .Yes
	jr .Display

.ToggleOn:
	set ABILITY_BANNERS, [hl]
	ld de, .No

.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Yes: db "Yes@"
.No:  db "No @"

Options_TurboBButton:
 	ld hl, wOptions3
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit TURBO_B_BUTTON, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
 .LeftPressed:
 	bit TURBO_B_BUTTON, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
 .NonePressed:
 	bit TURBO_B_BUTTON, [hl]
 	jr nz, .ToggleOn
 
 .ToggleOff:
 	res TURBO_B_BUTTON, [hl]
 	ld de, .Off
 	jr .Display
 
 .ToggleOn:
 	set TURBO_B_BUTTON, [hl]
 	ld de, .On
  .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
 	and a
 	ret

.On:  db "On @"
.Off: db "Off@"

Options_QuickSave:
 	ld hl, wOptions3
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit QUICK_SAVE, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
 .LeftPressed:
 	bit QUICK_SAVE, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
 .NonePressed:
 	bit QUICK_SAVE, [hl]
 	jr nz, .ToggleOn
 
 .ToggleOff:
 	res QUICK_SAVE, [hl]
 	ld de, .Off
 	jr .Display
 
 .ToggleOn:
 	set QUICK_SAVE, [hl]
 	ld de, .On
  .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
 	and a
 	ret

.On:  db "On @"
.Off: db "Off@"

Options_FieldActions:
 	ld hl, wOptions3
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit FIELD_ACTIONS, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
 .LeftPressed:
 	bit FIELD_ACTIONS, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
 .NonePressed:
 	bit FIELD_ACTIONS, [hl]
 	jr nz, .ToggleOn
 
 .ToggleOff:
 	res FIELD_ACTIONS, [hl]
 	ld de, .Normal
 	jr .Display
 
 .ToggleOn:
 	set FIELD_ACTIONS, [hl]
 	ld de, .Quick
  .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
 	and a
 	ret

.Quick:  db "Quick @"
.Normal: db "Normal@"

Options_AutoBicycle:
 	ld hl, wOptions2
 	ldh a, [hJoyPressed]
 	bit D_LEFT_F, a
 	jr nz, .LeftPressed
 	bit D_RIGHT_F, a
 	jr z, .NonePressed
 	bit AUTO_BICYCLE, [hl]
 	jr nz, .ToggleOff
 	jr .ToggleOn
 
 .LeftPressed:
 	bit AUTO_BICYCLE, [hl]
 	jr z, .ToggleOn
 	jr .ToggleOff
 
 .NonePressed:
 	bit AUTO_BICYCLE, [hl]
 	jr nz, .ToggleOn
  .ToggleOff:
 	res AUTO_BICYCLE, [hl]
 	ld de, .Off
 	jr .Display
 
 .ToggleOn:
 	set AUTO_BICYCLE, [hl]
 	ld de, .On
  .Display:
	call OptionsMenu_PlaceValue
	call PlaceString
 	and a
 	ret

.On:  db "On @"
.Off: db "Off@"


Options_BikeTurning:
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit SLOW_BICYCLE_TURN, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit SLOW_BICYCLE_TURN, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit SLOW_BICYCLE_TURN, [hl]
	jr nz, .ToggleOn
.ToggleOff:
	res SLOW_BICYCLE_TURN, [hl]
	ld de, .Normal
	jr .Display

.ToggleOn:
	set SLOW_BICYCLE_TURN, [hl]
	ld de, .Slow
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.Slow:   db "Slow  @"
.Normal: db "Normal@"

Options_BicycleMusic:
	ld hl, wOptions5
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit SKIP_BICYCLE_MUSIC, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit SKIP_BICYCLE_MUSIC, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit SKIP_BICYCLE_MUSIC, [hl]
	jr nz, .ToggleOn
.ToggleOff:
	res SKIP_BICYCLE_MUSIC, [hl]
	ld de, .Off
	jr .Display

.ToggleOn:
	set SKIP_BICYCLE_MUSIC, [hl]
	ld de, .On
.Display:
	; If the option was just toggled while riding the Bicycle, switch
	; between the map music and the Bicycle music right away.
	ldh a, [hJoyPressed]
	and D_LEFT | D_RIGHT
	jr z, .display_value
	ld a, [wPlayerState]
	cp PLAYER_BIKE
	call z, PlayMapMusicBike

.display_value
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.On:  db "Off@"
.Off: db "On @"
Options_Frame:
	ld hl, wTextboxFrame
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, UpdateFrame

.RightPressed:
	ld a, [hl]
	inc a
	jr .Save

.LeftPressed:
	ld a, [hl]
	dec a
.Save:
	maskbits NUM_FRAMES
	ld b, a
	ld a, [hl]
	and ~(NUM_FRAMES - 1) ; keep FOE_IDLE_OFF_F and IDLE_SPIN_F
	or b
	ld [hl], a
UpdateFrame:
; Place the digit on the label's own line (next to "Frame"), not on
; the value line below it: +6 columns reaches col 16, -1 row goes
; from the value row to the label row.
	call OptionsMenu_PlaceValue
	ld bc, 6 - SCREEN_WIDTH
	add hl, bc
	ld a, [wTextboxFrame]
	maskbits NUM_FRAMES
	add "1"
	ld [hl], a
	call LoadFontsExtra
	and a
	ret

Options_RematchPrompt:
; Which answer the rematch question lists first, stored in wTextboxFlags
; REMATCH_NOYES_F. RematchScript reads the bit and runs either the
; yesorno or the nooryes script command, so the value shown here is the
; order the player actually sees.
	ld hl, wTextboxFlags
	ldh a, [hJoyPressed]
	bit D_LEFT_F, a
	jr nz, .LeftPressed
	bit D_RIGHT_F, a
	jr z, .NonePressed
	bit REMATCH_NOYES_F, [hl]
	jr nz, .ToggleOff
	jr .ToggleOn

.LeftPressed:
	bit REMATCH_NOYES_F, [hl]
	jr z, .ToggleOn
	jr .ToggleOff

.NonePressed:
	bit REMATCH_NOYES_F, [hl]
	jr nz, .ToggleOn

.ToggleOff:
	res REMATCH_NOYES_F, [hl]
	ld de, .YesOrNo
	jr .Display

.ToggleOn:
	set REMATCH_NOYES_F, [hl]
	ld de, .NoOrYes
.Display:
	call OptionsMenu_PlaceValue
	call PlaceString
	and a
	ret

.YesOrNo: db "Yes@"
.NoOrYes: db "No @"

Options_Done:
	ldh a, [hJoyPressed]
	and A_BUTTON
	jr nz, .exit
; No value to show; blank the value column so stale text
; from the previous screen doesn't linger
	call OptionsMenu_PlaceValue
	ld de, .Blank
	call PlaceString
	and a
	ret

.exit
	scf
	ret

.Blank: db "       @"

OptionsControl:
	ld hl, wJumptableIndex
	ldh a, [hJoyLast]
	cp D_DOWN
	jr z, .DownPressed
	cp D_UP
	jr z, .UpPressed
	and a
	ret

.DownPressed:
	ld a, [hl]
	cp NUM_OPTIONS - 1
	jr nz, .Increase
	xor a
	ld [hl], a
	ld [wOptionsScrollOffset], a
	jr .Redraw

.Increase:
	inc [hl]
	ld a, [wOptionsScrollOffset]
	add OPTIONS_VISIBLE_ROWS
	ld b, a
	ld a, [hl]
	cp b
	jr c, .NoRedraw
	ld hl, wOptionsScrollOffset
	inc [hl]
.Redraw:
	ld a, 1
	scf
	ret
.NoRedraw:
	xor a
	scf
	ret

.UpPressed:
	ld a, [hl]
	and a
	jr nz, .Decrease
	ld a, NUM_OPTIONS - 1
	ld [hl], a
	ld a, NUM_OPTIONS - OPTIONS_VISIBLE_ROWS
	ld [wOptionsScrollOffset], a
	jr .Redraw
.Decrease:
	dec [hl]
	ld a, [wOptionsScrollOffset]
	ld b, a
	ld a, [hl]
	cp b
	jr nc, .NoRedraw
	ld hl, wOptionsScrollOffset
	dec [hl]
	jr .Redraw

OptionsMenu_PlaceValue:
	ld a, [wJumptableIndex]
	ld b, a
	ld a, [wOptionsScrollOffset]
	ld c, a
	ld a, b
	sub c
	hlcoord 10, 1
	ld bc, 2 * SCREEN_WIDTH
	jmp AddNTimes

OptionsMenu_DescriptionPageCount:
	ld a, [wJumptableIndex]
	cp EXPERIENCE_OPTION
	ld a, EXPERIENCE_DESCRIPTION_PAGES
	ret z
	ld a, 2
	ret

Options_UpdateCursorPosition:
	xor a
	ld [wOptionsDescriptionPage], a
	hlcoord 1, 0
	ld de, SCREEN_WIDTH
; Blank only the option rows (rows 0 to 2 * OPTIONS_VISIBLE_ROWS - 1).
; The rows below hold the description box, which must not be
; erased here.
	ld c, 2 * OPTIONS_VISIBLE_ROWS
.loop
	ld [hl], " "
	add hl, de
	dec c
	jr nz, .loop
	ld a, [wJumptableIndex]
	ld b, a
	ld a, [wOptionsScrollOffset]
	ld c, a
	ld a, b
	sub c
	hlcoord 1, 0
	ld bc, 2 * SCREEN_WIDTH
	call AddNTimes
	ld [hl], "▶"
	; fallthrough

OptionsMenu_DrawDescription:
	hlcoord 0, DESCRIPTION_BOX_Y
	lb bc, 2, SCREEN_WIDTH - 2
	call Textbox
	ld a, [wJumptableIndex]
	cp NUM_OPTIONS - 1
	jr z, .lookup
	hlcoord 13, SCREEN_HEIGHT - 1
	ld de, .PageIndicator
	call PlaceString
	call OptionsMenu_DescriptionPageCount
	add "0"
	hlcoord 17, SCREEN_HEIGHT - 1
	ld [hl], a
	ld a, [wOptionsDescriptionPage]
	add "1"
	hlcoord 15, SCREEN_HEIGHT - 1
	ld [hl], a
.lookup
	ld a, [wJumptableIndex]
	ld hl, .Descriptions
	ld bc, 2
	call AddNTimes
	ld e, [hl]
	inc hl
	ld d, [hl]
	ld a, [wOptionsDescriptionPage]
	and a
	jr z, .place
	ld b, a
; Skip each preceding @-terminated page.
.next_page
	ld a, [de]
	inc de
	cp "@"
	jr nz, .next_page
	dec b
	jr nz, .next_page
.place
	hlcoord TEXTBOX_INNERX, DESCRIPTION_TEXT_Y
	jmp PlaceString

.PageIndicator: db "A:1/2@"

.Descriptions:
; One entry per option, in the same order as .Labels and .Pointers.
	table_width 2, .Descriptions
	dw .DescTextSpeed
	dw .DescBattleScene
	dw .DescSound
	dw .DescRealTimeClock
	dw .DescRunningShoes
	dw .DescMinimalDialogue
	dw .DescIdleSpin
	dw .DescWildEncounters
	dw .DescFoeIdleAnim
	dw .DescTimeOfDayTint
	dw .DescBattleTint
	dw .DescWeatherEffects
	dw .DescQuickNurse
	dw .DescFieldActions
	dw .DescPokepics
	dw .DescIntrosOutros
	dw .DescMonCries
	dw .DescDamageInfo
	dw .DescWeatherText
	dw .DescAbilityBanners
	dw .DescStatSkipMessages
	dw .DescEffectiveText
	dw .DescStatusText
	dw .DescFieldHazardsText
	dw .DescRecoilText
	dw .DescKnockoutFlair
	dw .DescScaledExp
	dw .DescExpShare
	dw .DescExpNLvUp
	dw .DescNicknaming
	dw .DescRematchPrompt
	dw .DescHardMode
	dw .DescTurboAButton
	dw .DescTurboBButton
	dw .DescQuickSave
	dw .DescFastBoot
	dw .DescAutoBicycle
	dw .DescBikeTurning
	dw .DescBicycleMusic
	dw .DescSurfMusic
	dw .DescFrame
	dw .DescDone
	assert_table_length NUM_OPTIONS

.DescTextSpeed:
	db "Adjust the text<LF>speed.@"
	db "Fast: Type text.<LF>Instant: no delay.@"

.DescBattleScene:
	db "Turn On or Off<LF>Battle Animations.@"
	db "Off: Skip move<LF>animations.@"

.DescSound:
	db "Music/BGB Audio:<LF>Mono, Stereo, Off.@"
	db "Off: Stop music.<LF>Sound FX remain.@"

.DescRealTimeClock:
	db "Off: time runs on-<LF>ly while playing.@"
	db "Off: 6x speed.<LF>On: real time.@"

.DescRunningShoes:
	db "Set default to<LF>run or walk.@"
	db "Hold B to use the<LF>other walk speed.@"

.DescScaledExp:
	db "Scaled or Zero;<LF>Normal post-Champ.@"
	db "Zero: No EXP gain.<LF>Gauntlet: Scaled.@"

.DescQuickNurse:
	db "#mon Center<LF>fast or slow heal.@"
	db "Quick: Shorten<LF>the healing visit.@"

.DescWeatherText:
	db "Weather lingers or<LF>ends text.@"
	db "Off: Skip weather<LF>update messages.@"

.DescIdleSpin:
	db "Stand still to<LF>spin on the spot.@"
	db "Spins find #mon<LF>but aren't steps.@"

.DescWildEncounters:
	db "Auto: the game's AI<LF>fights wild.@"
	db "Run: AI runs away.<LF>Buttons: Manual.@"

.DescFoeIdleAnim:
	db "Foe moves while<LF>you pick a move.@"
	db "Off: Foe stays<LF>still in menus.@"

.DescTimeOfDayTint:
	db "Overworld colors<LF>by time of day.@"
	db "Off: Always use<LF>daytime colors.@"

.DescBattleTint:
	db "Night & weather<LF>battle colors.@"
	db "Off: Always use<LF>plain colors.@"

.DescWeatherEffects:
	db "Overworld rain,<LF>snow, sand & sun.@"
	db "Off: Hide weather<LF>visual effects.@"

.DescIntrosOutros:
	db "Encounter & Battle<LF>intros & outros.@"
	db "Off: Skip these<LF>battle sequences.@"

.DescMonCries:
	db "Also disables<LF>Knockout Flair.@"
	db "Off: Skip #mon<LF>cries in battle.@"

.DescDamageInfo:
	 db "Damage range and<LF>foe's HP numbers.@"
	db "On: See damage in<LF>the move info box.@"

.DescRematchPrompt:
	db "Which comes first:<LF>'Yes' or 'No'.@"
	db "Choose the first<LF>rematch answer.@"

.DescPokepics:
	db "Viewing overworld<LF>#pics.@"
	db "Off: Skip #mon<LF>picture displays.@"

.DescFieldActions:
	db "Normal or Quick<LF>Field Actions.@"
	db "Quick: Shorten<LF>field move scenes.@"

.DescStatSkipMessages:
	db "Stat Up or Down<LF>messages.@"
	db "Skip: Hide stat<LF>change messages.@"

.DescEffectiveText:
	db "Show Effectiveness<LF>text or not.@"
	db "Off: Hide move<LF>effectiveness text@"

.DescStatusText:
	db "Status text in<LF>battles.@"
	db "Off: Skip battle<LF>status messages.@"

.DescFieldHazardsText:
	db "S.Rock, Spikes and<LF>T.Spikes text.@"
	db "Off: Skip hazard<LF>battle messages.@"

.DescRecoilText:
	  db "Set battle recoil<LF>text On or Off.@"
	db "Off: Hide recoil<LF>damage messages.@"

.DescKnockoutFlair:
	db "Foes animate<LF>after knockout.@"
	db "On: Animate foes<LF>after a knockout.@"

.DescAbilityBanners:
	db "Display ability<LF>activation banner.@"
	db "No: Hide ability<LF>banners in battle.@"

.DescExpShare:
	db "Party-wide:<LF>Non-participants:@"
	db "Before 8 badges:<LF>Gain 50<%> EXP.@"
	db "With 8 badges:<LF>Gain 100<%> EXP.@"
	db "Participants only<LF>earn EXP.@"
	db "Gauntlet locks<LF>Party-wide mode.@"

.DescExpNLvUp:
	db "EXP Gain, Level Up<LF>and Stat Gains.@"
	db "Skip: Hide EXP and<LF>level-up messages.@"

.DescNicknaming:
	db "Nickname hatched<LF>or caught #mon.@"
	db "Off: Skip asking<LF>for a nickname.@"

.DescMinimalDialogue:
	db "Removes or reduces<LF>all NPC text.@"
	db "Normal: Keep the<LF>full NPC dialogue.@"

.DescTurboAButton:
	db "Hold 'A' briefly<LF>to rapid-fire 'A'.@"
	db "Off: Each A press<LF>is a single input.@"

.DescTurboBButton:
	db "Hold 'B' to rapid-<LF>'B'.@"
	db "Off: Each B press<LF>is a single input.@"

.DescQuickSave:
	   db "Long press 'Start'<LF>to save the game.@"
	db "Off: Use Save in<LF>the menu instead.@"

.DescFastBoot:
	db "Intro, Main Menu,<LF>or In Game.@"
	db "Choose where the<LF>game starts up.@"

.DescHardMode:
	db "20<%> trainer boost<LF>Sp/Atk & Sp/Def.@"
	db "Locked during the<LF>League challenge.@"

.DescAutoBicycle:
	db "Automount Bicycle<LF>when outdoors.@"
	db "Off: Mount the<LF>Bicycle manually.@"

.DescBikeTurning:
	db "Slow Bicycle<LF>turning speed.@"
	db "Normal: Keep the<LF>usual turn speed.@"

.DescBicycleMusic:
	db "Skip Bicycle Music<LF>when riding.@"
	db "Off: Keep playing<LF>the map's music.@"

.DescSurfMusic:
	db "Skip Surfing Music<LF>when surfing.@"
	db "Off: Keep playing<LF>the map's music.@"

.DescFrame:
	db "Select your border<LF>of textboxes.@"
	db "Left or Right:<LF>preview borders.@"

.DescDone:
	db "Save and Exit.<LF>@"
