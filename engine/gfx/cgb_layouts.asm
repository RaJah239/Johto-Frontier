CheckCGB:
	ldh a, [hCGB]
	and a
	ret

LoadSGBLayout:
	ld a, b
	cp SCGB_DEFAULT
	jr nz, .not_default
	ld a, [wDefaultSGBLayout]
.not_default
	cp SCGB_PARTY_MENU_HP_BARS
	jmp z, CGB_ApplyPartyMenuHPPals
	call ResetBGPals
	ld l, a
	ld h, 0
	add hl, hl
	ld de, CGBLayoutJumptable
	add hl, de
	ld a, [hli]
	ld h, [hl]
	ld l, a
	ld de, .done
	push de
	jp hl
.done:
	ret

CGBLayoutJumptable:
; entries correspond to SCGB_* constants (see constants/scgb_constants.asm)
	table_width 2, CGBLayoutJumptable
	dw _CGB_BattleGrayscale
	dw _CGB_BattleColors
	dw _CGB_PokegearPals
	dw _CGB_StatsScreenHPPals
	dw _CGB_Pokedex
	dw _CGB_Pokedex_EvoPage
 	dw _CGB_Pokedex_PicsPage
	dw _CGB_SlotMachine
	dw _CGB_Diploma
	dw _CGB_MapPals
	dw _CGB_PartyMenu
	dw _CGB_Evolution
	dw _CGB_MoveList
	dw _CGB_PokedexSearchOption
	dw _CGB_Pokepic
	dw _CGB_MagnetTrain
	dw _CGB_PackPals
	dw _CGB_TrainerCard
	dw _CGB_PokedexUnownMode
	dw _CGB_BillsPC
	dw _CGB_UnownPuzzle
	dw _CGB_GamefreakLogo
	dw _CGB_PlayerOrMonFrontpicPals
	dw _CGB_TradeTube
	dw _CGB_TrainerOrMonFrontpicPals
	dw _CGB_Plain
	dw _CGB_MusicPlayer
	dw _CGB_PCItemStorage
	dw _CGB_MysteryGift
	assert_table_length NUM_SCGB_LAYOUTS

_CGB_BattleGrayscale:
	call PrepareBattleGrayscale
	jmp _CGB_FinishBattleScreenLayout

PrepareBattleGrayscale:
	ld hl, BattleGrayscalePredefPals
	ld de, wBGPals1
	ld c, 4
	call CopyPalettes
	ld hl, BattleGrayscalePredefPals
	ld de, wBGPals1 palette PAL_BATTLE_BG_EXP
	ld c, 4
	call CopyPalettes
	ld hl, BattleGrayscalePredefPals
	ld de, wOBPals1
	ld c, 2
	call CopyPalettes
	ret

SetDefaultBattlePalette:
	ldh a, [rSVBK]
	push af
	ld a, BANK(wTempBattleMonSpecies)
	ldh [rSVBK], a
	call .do_it
	pop af
	ldh [rSVBK], a
	ret

.do_it
	ld a, b
	and a ; PAL_BATTLE_BG_PLAYER
	jr z, SetBattlePal_Player
	dec a ; PAL_BATTLE_BG_ENEMY
	jr z, SetBattlePal_Enemy
	dec a ; PAL_BATTLE_BG_ENEMY_HP
	jr z, SetBattlePal_EnemyHP
	dec a ; PAL_BATTLE_BG_PLAYER_HP
	jr z, SetBattlePal_PlayerHP
	dec a ; PAL_BATTLE_BG_EXP
	jr z, SetBattlePal_Exp
	dec a ; PAL_BATTLE_BG_5 (the item / shiny icons)
	jr z, SetBattlePal_Icons
	dec a ; PAL_BATTLE_BG_STATUS
	jr z, SetBattlePal_Status
	dec a ; PAL_BATTLE_BG_TEXT
	jr z, SetBattlePal_Text
	dec a ; PAL_BATTLE_OB_ENEMY
	jr z, SetBattlePal_Enemy
	dec a ; PAL_BATTLE_OB_PLAYER
	jr z, SetBattlePal_Player

	; At this point, a is 1-6. Load a battle object pal.
	ld hl, BattleObjectPals - 1 palettes
	ld bc, 1 palettes
	call AddNTimes
	; FarCopyColorWRAM selects the correct WRAM bank and keeps the stack
	; balanced with SetDefaultBattlePalette's wrapper
	jmp FarCopyColorWRAM

SetBattlePal_Player:
	call GetBattlemonBackpicPalettePointer
	jmp LoadBattlePalette_Tint_Col1_Col2_Black

SetBattlePal_Enemy:
	call GetEnemyFrontpicPalettePointer
	jmp LoadBattlePalette_Tint_Col1_Col2_Black

SetBattlePal_EnemyHP:
	ld a, [wEnemyHPPal]
	jr SetBattlePal_HP

SetBattlePal_PlayerHP:
	ld a, [wPlayerHPPal]
	; fallthrough
SetBattlePal_HP:
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	jmp LoadBattlePalette_Tint_Col1_Col2_Black

SetBattlePal_Exp:
	ld hl, ExpBarPalette
	jmp LoadBattlePalette_Tint_Col1_Col2_Black

SetBattlePal_Icons:
    ld hl, BattleIconsPalette
	jmp LoadBattlePalette_Tint_Col1_Col2_Black

SetBattlePal_Status:
	farjp LoadBattleStatusIconPals

SetBattlePal_Text:
; (never tinted: the battle textboxes keep their own colors)
	ld hl, PartyMenuBGPalette
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

PrepareBattleColors:
	call GetBattleTintIndex
	ld [wBattleTintApplied], a
	ld de, wBGPals1
	call SetBattlePal_Player
	call SetBattlePal_Enemy
	call SetBattlePal_EnemyHP
	call SetBattlePal_PlayerHP
	call SetBattlePal_Exp
	call SetBattlePal_Icons
	call SetBattlePal_Status
	ld de, wOBPals1
	call SetBattlePal_Enemy
	call SetBattlePal_Player
	ld a, SCGB_BATTLE_COLORS
	ld [wDefaultSGBLayout], a
	jmp ApplyPals

_CGB_BattleColors:
	call PrepareBattleColors
_CGB_FinishBattleScreenLayout:
	call PrepareBattleScreenLayout
	jmp ApplyAttrmap

SetBattleMoveBoxPal::
; The move info box is drawn over the player's HUD palette, whose background
; is tinted. While a tint is on, give the box's cells the textbox palette
; instead (RestoreBattleScreenAttrs puts the HUD's back).
; ApplyTilemap doesn't send attributes in battle, so they are sent here,
; once: not again while the cursor moves between moves.
	call GetBattleTintIndex
	and a
	ret z
	ld a, [wBattleMoveBoxPal]
	and a
	ret nz
	inc a
	ld [wBattleMoveBoxPal], a
	ld a, [wTextboxFlags]
	bit DAMAGE_INFO_F, a
	hlcoord 0, 8, wAttrmap
	lb bc, 5, 11
	jr z, .fill
	hlcoord 0, 7, wAttrmap ; Damage Info: one row taller
	inc b
.fill
	ld a, PAL_BATTLE_BG_TEXT
	call FillBoxCGB
	jmp ApplyAttrmap

SetBattleYesNoBoxPal::
; The default yes/no box (YesNoBox, NoYesBox) covers the player's HUD too:
; give it the textbox palette while a tint is on, as SetBattleMoveBoxPal does.
	call GetBattleTintIndex
	and a
	ret z
	ld a, 1
	ld [wBattleMoveBoxPal], a
	hlcoord SCREEN_WIDTH - 6, 7, wAttrmap
	lb bc, 5, 6
	jr SetBattleMoveBoxPal.fill

RestoreBattleScreenAttrs::
; Rebuild the battle screen's BG attributes when the move menu has closed.
	ld a, [wBattleMoveBoxPal]
	and a
	ret z
	xor a
	ld [wBattleMoveBoxPal], a
	jr _CGB_FinishBattleScreenLayout

PrepareBattleInfoScreen::
; Prepare the battle palettes and attributes without exposing them over Info.
; The caller publishes the restored battle tiles and attributes together.
	call CheckCGB
	ret z
	call ResetBGPals
	ld a, [wDefaultSGBLayout]
	and a ; SCGB_BATTLE_GRAYSCALE
	jr z, .grayscale
	call PrepareBattleColors
	jr PrepareBattleScreenLayout
.grayscale
	call PrepareBattleGrayscale
	; fallthrough

PrepareBattleScreenLayout:
	call InitPartyMenuBGPal7
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call ByteFill
	hlcoord 0, 4, wAttrmap
	lb bc, 8, 10
	ld a, PAL_BATTLE_BG_PLAYER
	call FillBoxCGB
	hlcoord 10, 0, wAttrmap
	lb bc, 7, 10
	ld a, PAL_BATTLE_BG_ENEMY
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 4, 10
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call FillBoxCGB
    hlcoord 1, 1, wAttrmap
    lb bc, 2, 1
    ld a, PAL_BATTLE_BG_5
    call FillBoxCGB
	hlcoord 10, 7, wAttrmap
	lb bc, 5, 10
	ld a, PAL_BATTLE_BG_PLAYER_HP
	call FillBoxCGB
	hlcoord 19, 8, wAttrmap
    ld a, PAL_BATTLE_BG_PLAYER_HP
    ld [hl], a
	hlcoord 10, 8, wAttrmap
    ld a, PAL_BATTLE_BG_5
    ld [hl], a
	ld a, PAL_BATTLE_BG_EXP
	ldcoord_a 7, 1, wAttrmap
	ldcoord_a 16, 8, wAttrmap
; the shiny stars: the icon palette's orange-yellow (LoadBattleShinyIcon)
	ld a, PAL_BATTLE_BG_5
	ldcoord_a 8, 1, wAttrmap
	ldcoord_a 17, 8, wAttrmap
; Column 10 of the enemy HUD: the end of the level row, the HP
; bar's right tip and the last digit of the foe's max HP (Damage Info),
; so stat animations tinting the enemy's palette don't colour them.
	hlcoord 10, 1, wAttrmap
	lb bc, 3, 1
	ld a, PAL_BATTLE_BG_ENEMY_HP
	call FillBoxCGB
; The EXP bar starts one tile left of the player's HUD, so its left
; end doesn't take the player's palette either.
	hlcoord 9, 11, wAttrmap
	lb bc, 1, 10
	ld a, PAL_BATTLE_BG_EXP
	call FillBoxCGB
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, PAL_BATTLE_BG_TEXT
	call ByteFill
; the status icons
	ld a, PAL_BATTLE_BG_STATUS
	hlcoord 11, 8, wAttrmap
	ld [hli], a
	ld [hl], a
	hlcoord 2, 1, wAttrmap
	ld [hli], a
	ld [hl], a
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld hl, BattleObjectPals
	ld de, wOBPals2 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals2)
	jmp FarCopyWRAM

InitPartyMenuBGPal7:
	ld hl, PartyMenuBGPalette
	ld de, wBGPals1 palette 7
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

InitPartyMenuBGPal0:
	ld hl, PartyMenuBGPalette
	ld de, wBGPals1 palette 0
	ld bc, 1 palettes
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

_CGB_PokegearPals:
	ld a, [wPlayerGender]
	bit PLAYERGENDER_FEMALE_F, a
	jr z, .male
	ld hl, FemalePokegearPals
	jr .got_pals

.male
	ld hl, MalePokegearPals
.got_pals
	ld de, wBGPals1
	ld bc, 6 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	ld hl, PokegearOBPals
	ld de, wOBPals1
	ld bc, 8 palettes ; all icon colours, for the town map's swarm icon
	call FarCopyColorWRAM
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

SummaryScreen_ApplyMonPals::
; The summary screen's mon palette, gender marker colors and attrmap
; (Polished Crystal's SummaryScreen_ApplyHPPals). The pages' own palettes
; are wSummaryScreenPals, sent in H-Blank by SummaryScreen_SwitchPage.
	ld de, wBGPals1 palette SUMMARY_PAL_POKEMON
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, _CGB_StatsScreenHPPals.MaleColor ; then .FemaleColor
	ld de, wSummaryScreenPals palette SUMMARY_PAL_GENDER_MARKER
	call LoadPalette_White_Col1_Col2_Black
	farcall GetGender
	ld de, wSummaryScreenPals palette SUMMARY_PAL_GENDER_MARKER color 1
	call nc, _CGB_StatsScreenHPPals.GenderColor

	call WipeAttrmap
	hlcoord 0, 0, wAttrmap
	lb bc, 12, 8
	ld a, SUMMARY_PAL_POKEMON
	call FillBoxCGB
	hlcoord 8, 0, wAttrmap
	lb bc, 1, SCREEN_WIDTH - 8
	ld a, SUMMARY_PAL_POKEMON
	call FillBoxCGB
	hlcoord 7, 1, wAttrmap
	lb bc, 11, SCREEN_WIDTH - 7
	ld a, SUMMARY_PAL_SIDE_WINDOW
	call FillBoxCGB
	hlcoord 0, 12, wAttrmap
	ld bc, SCREEN_WIDTH
	ld a, SUMMARY_PAL_SIDE_WINDOW
	call ByteFill
	hlcoord 2, 12, wAttrmap
	xor a ; SUMMARY_PAL_LOWER_WINDOW
	assert SUMMARY_PAL_LOWER_WINDOW == 0
	ld [hli], a
	ld [hli], a
	ld [hl], a
	hlcoord 1, 11, wAttrmap
	ld a, SUMMARY_PAL_SIDE_WINDOW
	ld [hli], a
	ld a, Y_FLIP | SUMMARY_PAL_LOWER_WINDOW
	ld [hli], a
	ld [hli], a
	ld [hli], a
	ld a, X_FLIP | SUMMARY_PAL_SIDE_WINDOW
	ld [hl], a
	ldcoord_a 5, 12, wAttrmap
	ld a, SUMMARY_PAL_GENDER_MARKER
	ldcoord_a 5, 9, wAttrmap
	ld a, X_FLIP | SUMMARY_PAL_POKEMON
	ldcoord_a 19, 0, wAttrmap
	; the item icon over the level (green page)
	hlcoord 2, 8, wAttrmap
	lb bc, 3, 3
	ld a, SUMMARY_PAL_ITEM
	call FillBoxWithByte
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_StatsScreenHPPals:
	ld de, wBGPals1
	ld a, [wCurHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black ; hp palette
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black ; mon palette
	ld hl, ExpBarPalette
	call LoadPalette_White_Col1_Col2_Black ; exp palette
	ld hl, StatsScreenPagePals
	ld de, wBGPals1 palette 3
	ld bc, 4 palettes ; pink, green, blue, and orange page palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	farcall GetGender
	ld de, wBGPals1 palette 6 color 1
	call .GenderColor
	ld a, [wTempMonCaughtGender]
	and CAUGHT_GENDER_MASK
	ld de, wBGPals1 palette 2 color 1
	call .GenderColorNZ
	; the shiny star (top right) in the blue page palette's color 1, which
	; its page indicator doesn't use either
	ld hl, ShinyIconColor
	ld de, wBGPals1 palette 5 color 1
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	call WipeAttrmap

	hlcoord 0, 0, wAttrmap
	lb bc, 8, SCREEN_WIDTH
	ld a, $1 ; mon palette
	call FillBoxCGB

	hlcoord 10, 16, wAttrmap
	ld bc, 10
	ld a, $2 ; exp palette
	call ByteFill
	ldcoord_a 9, 13, wAttrmap ; the caught-by gender icon (see below)

	hlcoord 11, 5, wAttrmap
	lb bc, 2, 2
	ld a, $3 ; pink page palette
	call FillBoxCGB

	hlcoord 13, 5, wAttrmap
	lb bc, 2, 2
	ld a, $4 ; green page palette
	call FillBoxCGB

	hlcoord 15, 5, wAttrmap
	lb bc, 2, 2
	ld a, $5 ; blue page palette
	call FillBoxCGB

	hlcoord 17, 5, wAttrmap
	lb bc, 2, 2
	ld a, $6 ; orange page palette
	call FillBoxCGB

	hlcoord 8, 5, wAttrmap
	lb bc, 2, 2
	ld a, $7 ; caught ball palette (LoadStatsScreenCaughtBall)
	call FillBoxCGB

	ld a, $6 ; orange page palette (its color 1: see above)
	ldcoord_a 18, 0, wAttrmap ; the mon's gender icon
	ld a, $5 ; blue page palette (its color 1: see above)
	ldcoord_a 19, 0, wAttrmap ; the shiny star

	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.GenderColorNZ:
; Color de = the female colour (red) if nz (a girl caught it), else the male
; colour (blue).
	jr nz, .female
	jr .male

.GenderColor:
; Color de = the female colour (red) if z, else the male colour (blue).
	jr z, .female
.male
	ld hl, .MaleColor
	jr .set_color
.female
	ld hl, .FemaleColor
.set_color
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

.MaleColor:
	RGB 04, 17, 31
.FemaleColor:
	RGB 31, 12, 06

_CGB_PCItemStorage:
	ld hl, PCItemUIPals
	ld de, wBGPals1
	ld bc, 4 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	call WipeAttrmap

	; 5x5 "Withdraw Item" picture
	hlcoord 0, 2, wAttrmap
	lb bc, 5, 5
	ld a, 1
	call FillBoxWithByte

	; where "Item" and the ball overlap
	hlcoord 1, 4, wAttrmap
	lb bc, 1, 3
	ld a, 2
	call FillBoxWithByte

	; the ball
	hlcoord 1, 5, wAttrmap
	lb bc, 2, 3
	ld a, 3
	call FillBoxWithByte

	; the item icon (UpdatePCItemIconAndDescription)
	hlcoord 1, 8, wAttrmap
	lb bc, 3, 3
	ld a, 7
	call FillBoxWithByte

	call ApplyAttrmap
	jmp ApplyPals

PCItemUIPals:
INCLUDE "gfx/pc/pc_item_ui.pal"

StatsScreenPagePals:
INCLUDE "gfx/stats/pages.pal"

StatsScreenPals:
INCLUDE "gfx/stats/stats.pal"

DEF PAL_DEXENTRY_BALL EQU 6 ; free on the dex entry screen
DEF PAL_DEXPICS_BALL  EQU 2 ; free on the pictures page
DEF PAL_DEXEVO_BALL   EQU 7 ; free on the evolution page

_CGB_Pokedex:
	ld de, wBGPals1
	; light interface, like the grid (it was black panels in the dex colour:
	; CheckPokedexColor + GetPredefPal)
	ld hl, PokedexLightPalette
	call LoadHLPaletteIntoDE ; dex interface palette
	ld a, [wCurPartySpecies]
	cp $ff
	jr nz, .is_pokemon
	ld hl, PokedexQuestionMarkPalette
	call LoadHLPaletteIntoDE ; green question mark palette
	jr .got_palette

.is_pokemon
	call GetMonPalettePointer
	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	inc hl
 	inc hl
 	inc hl
 	inc hl
 .not_shiny
	call LoadPalette_White_Col1_Col2_Black ; mon palette

; white background for Pal 7 (the type labels)
	ld de, wBGPals1 palette 7
	call LoadSingleWhitePal
 ; mon type 1	
 	ld a, [wTempSpecies]
 	ld [wCurSpecies], a	
 	call GetBaseData
 	ld a, [wBaseType1]

IF SWAP_DARK_GHOST_TYPES == TRUE
 	cp GHOST
 	jr nz, .check_dark
 	ld a, DARK
 	jr .done1
 .check_dark
 	cp DARK
 	jr nz, .done1
 	ld a, GHOST
 .done1
 ENDC

 	ld c, a ; farcall will clobber a for the bank
	predef GetMonTypeIndex

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
 ; load the 1st type pal 
 	; type index is already in c
 	ld de, wBGPals1 palette 7 + 2 ; slot 2 of pal 7
 	call LoadMonBaseTypePal	; loads type color into slot 2 of pal 7
ENDC

 ; mon type 2
 	ld a, [wBaseType2]
 	ld c, a ; farcall will clobber a for the bank
	ld a, [wBaseType1]
 	cp c
	jr z, .same_type
 
 IF SWAP_DARK_GHOST_TYPES == TRUE
 	ld a, c
 	cp GHOST
 	jr nz, .check_dark2
 	ld a, DARK
 	jr .done2
 .check_dark2
 	cp DARK
 	jr nz, .done2
 	ld a, GHOST
 .done2
 	ld c, a	
 ENDC

	predef GetMonTypeIndex

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
 ; load the 2nd type pal 
 	; type index is already in c
 	ld de, wBGPals1 palette 7 + 4 ; slot 3 of pal 7
	call LoadMonBaseTypePal ; loads type color into slot 3 of pal 7
 	jr .got_palette
ENDC

.same_type
IF USE_GEN3_STYLE_TYPE_GFX == TRUE
	ld de, wBGPals1 palette 7 + 4 ; slot 3 of pal 7
	call LoadSingleWhitePal
ENDC

.got_palette
	; type label text in white, like on the grid
	ld de, wBGPals1 palette 7 + 6
	call LoadSingleWhitePal
	; palettes 2 and 3: the gender symbols (Pokedex_ColorGenderSymbols),
	; 4: the shiny star (gold)
	ld hl, PokedexGenderPalettes
	ld de, wBGPals1 palette 2
	ld bc, 3 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap
	ld a, 4
	ldcoord_a 8, 1, wAttrmap ; the shiny star by the name (or nothing)
	hlcoord 1, 1, wAttrmap
	lb bc, 7, 7
	ld a, $1 ; green question mark palette
	call FillBoxCGB

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
; mon base types
	hlcoord 9, 3, wAttrmap
	lb bc, 1, 8
	ld a, 7 | VRAM_BANK_1 ; mon base type pals ; VRAM 1
	call FillBoxCGB
ENDC

	; caught ball next to the number
	call Pokedex_SetCaughtBallPalette
	hlcoord 16, 1, wAttrmap
	ld [hl], PAL_DEXENTRY_BALL

	call InitPokedexOBPals
	ld hl, PokedexCursorPalette
	ld de, wOBPals1 palette 7 ; green cursor palette
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

; category enclosure + page nums + A >
	hlcoord 18, 5, wAttrmap
 	ld bc, 2
 	ld a, 0 | VRAM_BANK_1 ; dex pal PREDEFPAL_POKEDEX
 	call ByteFill
 	hlcoord 18, 7, wAttrmap
 	ld bc, 2
 	ld a, 0 | VRAM_BANK_1 ; dex pal PREDEFPAL_POKEDEX
 	call ByteFill
 
 	call ApplyAttrmap
 	call ApplyPals
 	ld a, TRUE
 	ldh [hCGBPalUpdate], a
 	ret
 
 _CGB_Pokedex_EvoPage:
 	call WipeAttrmap
 
 	ld de, wBGPals1
	ld hl, PokedexLightPalette ; (was the dex colour, CheckPokedexColor)
 	call LoadHLPaletteIntoDE ; dex interface palette
 
 	ld de, wBGPals1 palette 6
 	ld a, PREDEFPAL_POKEDEX
 	call GetPredefPal
 	call LoadHLPaletteIntoDE ; dex interface palette	

; the stages' type label palettes start white (an unused one shows the
; blank tiles under it)
	ld de, wBGPals1 palette 1
	ld c, 4
.white_pals
	push bc
	ld hl, PokedexAllWhitePalette
	call LoadHLPaletteIntoDE
	pop bc
	dec c
	jr nz, .white_pals
; icon boxes: white inside
	ld de, wBGPals1 palette 5
	ld hl, PokedexLightBoxPalette
	call LoadHLPaletteIntoDE
 
 ; main screen within border, vram 1
 	hlcoord 1, 1, wAttrmap
 	lb bc, 16, 19
 	ld a, 0 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
	hlcoord 1, 1, wAttrmap
	lb bc, 16, 4
	ld a, 5 | VRAM_BANK_1 ; icon boxes
	call FillBoxCGB

IF USE_GEN3_STYLE_TYPE_GFX == TRUE
 ; mon slot 1 types
 	hlcoord 16, 2, wAttrmap
 	lb bc, 2, 4
 	ld a, 1 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
 ; mon slot 2 types
 	hlcoord 16, 5, wAttrmap
 	lb bc, 2, 4
 	ld a, 2 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
 ; mon slot 3 types
 	hlcoord 16, 8, wAttrmap
 	lb bc, 3, 4
 	ld a, 3 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
 ; mon slot 4 types
 	hlcoord 16, 12, wAttrmap
 	lb bc, 3, 4
 	ld a, 4 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
ENDC

 ; flip bottom row of sprite icon borders
 	hlcoord 1, 4, wAttrmap
 	ld bc, 4
 	ld a, 5 | Y_FLIP | VRAM_BANK_1 ; VRAM 1
 	call ByteFill
 	hlcoord 1, 8, wAttrmap
 	ld bc, 4
 	call ByteFill	
 	hlcoord 1, 12, wAttrmap
 	ld bc, 4
 	call ByteFill	
 	hlcoord 1, 16, wAttrmap
 	ld bc, 4
 	call ByteFill				

; caught balls left of each stage (see Pokedex_SetCaughtBallPalette)
	ld de, wBGPals1 palette PAL_DEXEVO_BALL
	ld hl, PokedexLightBallPalette
	call LoadHLPaletteIntoDE
	ld a, PAL_DEXEVO_BALL | VRAM_BANK_1
	hlcoord 5, 1, wAttrmap
	ld [hl], a
	hlcoord 5, 4, wAttrmap
	ld [hl], a
	hlcoord 5, 8, wAttrmap
	ld [hl], a
	hlcoord 5, 12, wAttrmap
	ld [hl], a
 
 	call InitPokedexOBPals
 	call ApplyAttrmap
 	call ApplyPals
 	ld a, TRUE
 	ldh [hCGBPalUpdate], a
 	ret
 
_CGB_Pokedex_PicsPage:
 	call WipeAttrmap
 	ld de, wBGPals1
	ld hl, PokedexLightPalette ; (was the dex colour, CheckPokedexColor)
 	call LoadHLPaletteIntoDE ; dex interface palette
 ; pokemon pals
 	ld a, [wCurPartySpecies]
 	call GetMonPalettePointer
 	ld a, [wPokedexShinyToggle]
 	bit 0, a
 	jr z, .not_shiny
 	inc hl
 	inc hl
 	inc hl
 	inc hl
 .not_shiny
 	call LoadPalette_White_Col1_Col2_Black ; mon palette
 ; secondary pokedex pal
 	ld de, wBGPals1 palette 6
 	ld a, PREDEFPAL_POKEDEX
 	call GetPredefPal
 	call LoadHLPaletteIntoDE ; dex interface palette	
 	
	ld de, wBGPals1 palette 6
	call LoadSingleWhitePal
; white background
	ld de, wBGPals1 palette 7
	call LoadSingleWhitePal
 
 ; animated front pic
 	hlcoord 1, 1, wAttrmap
 	lb bc, 7, 7
 	ld a, 1 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
 
 ; back pic (VRAM 0, see Pokedex_PlaceBackPic)
 	hlcoord 11, 2, wAttrmap
 	lb bc, 6, 6
 	ld a, 1
 	call FillBoxCGB
 
 ; sprite box border (white inside)
	ld de, wBGPals1 palette 5
	ld hl, PokedexLightBoxPalette
	call LoadHLPaletteIntoDE
 	hlcoord 1, 13, wAttrmap
 	lb bc, 4, 4
 	ld a, 5 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
 
 ; page/up down arrows
 	hlcoord 9, 0, wAttrmap
 	ld [hl], 0 ; remove VRAM 1 bit
	hlcoord 19, 0, wAttrmap
 	ld [hl], 0 ; remove VRAM 1 bit
 
; caught ball left of the name (see Pokedex_SetCaughtBallPalette)
	ld de, wBGPals1 palette PAL_DEXPICS_BALL
	ld hl, PokedexLightBallPalette
	call LoadHLPaletteIntoDE
	hlcoord 5, 11, wAttrmap
	ld [hl], PAL_DEXPICS_BALL

; the shiny stars (by the name and by the picture) in gold: palette 3
	ld de, wBGPals1 palette 3
	ld hl, PokedexShinyPalette
	call LoadHLPaletteIntoDE
	ld a, 3
	ldcoord_a 8, 1, wAttrmap
	ldcoord_a 3, 11, wAttrmap

; B > BACK: VRAM 0 tiles, palette 0 (the WipeAttrmap default)

 ; animated icon, upper right corner fix
 	hlcoord 4, 13, wAttrmap
 	ld [hl], 5 | X_FLIP | VRAM_BANK_1
 ; animated icon, lower right corner fix
 	hlcoord 4, 16, wAttrmap
 	ld [hl], 5 | X_FLIP | Y_FLIP | VRAM_BANK_1
 ; animated icon, lower left corner fix
 	hlcoord 1, 16, wAttrmap
 	ld [hl], 5 | Y_FLIP | VRAM_BANK_1
 ; sprite border right side
 	hlcoord 4, 14, wAttrmap
 	ld [hl], 5 | X_FLIP | VRAM_BANK_1
 	hlcoord 4, 15, wAttrmap
 	ld [hl], 5 | X_FLIP | VRAM_BANK_1
 ; page bottom border row, bottom of sprite border	
 	hlcoord 2, 16, wAttrmap
 	ld bc, 2
 	ld a, 5 | Y_FLIP | VRAM_BANK_1
 	call ByteFill

IF USING_INCREASED_SPRITE_ANIMATION == FALSE
; > CRY, set VRAM	
	hlcoord 14, 0, wAttrmap
 	lb bc, 1, 2
 	ld a, 0 | VRAM_BANK_1 ; VRAM 1
 	call FillBoxCGB
ENDC
 
 	call InitPokedexOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

PokedexGrayPalette:
	RGB 31, 31, 31
	RGB 27, 27, 27
	RGB 23, 23, 23 ; DexGridPalGrid's line gray (the screen background)
	RGB  0,  0,  0

PokedexGenderPalettes:
; PokedexLightPalette with the text (the dex font is inverted: color 0) blue
; for "â™‚" and red for "â™€"
	RGB  4, 17, 31
	RGB 26, 10,  6
	RGB 23, 23, 23
	RGB 31, 31, 31

	RGB 31, 12,  6
	RGB 26, 10,  6
	RGB 23, 23, 23
	RGB 31, 31, 31

PokedexShinyPalette:
; the same for the shiny star ("<DEX_â‚>", drawn in color 0 too): gold
	RGB 31, 25,  0
	RGB 26, 10,  6
	RGB 23, 23, 23
	RGB 31, 31, 31

PokedexLightPalette:
; the dex entry screen's interface: text, accent, frame, panels
	RGB  0,  0,  0
	RGB 26, 10,  6
	RGB 23, 23, 23
	RGB 31, 31, 31

Pokedex_SetCaughtBallPalette:
	ld de, wBGPals1 palette PAL_DEXENTRY_BALL
	ld hl, PokedexLightBallPalette
	jmp LoadHLPaletteIntoDE

PokedexLightBallPalette:
; the caught ball: outline, bottom, top, background
	RGB  0,  0,  0
	RGB 23, 23, 23
	RGB 26, 10,  6
	RGB 31, 31, 31

PokedexLightBoxPalette:
; icon boxes on the light dex entry screens: inside, accent, frame, outside
	RGB 31, 31, 31
	RGB 26, 10,  6
	RGB 23, 23, 23
	RGB 31, 31, 31

PokedexAllWhitePalette:
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31
	RGB 31, 31, 31

PokedexQuestionMarkPalette:
INCLUDE "gfx/pokedex/question_mark.pal"

PokedexCursorPalette:
INCLUDE "gfx/pokedex/cursor.pal"

_CGB_BillsPC:
	newfarcall GetBoxTheme
BillsPC_PreviewTheme:
	; hl = BillsPC_ThemePals + a * 4 * 2
	ld h, 0
	ld l, a
	add hl, hl
	add hl, hl
	add hl, hl
	ld de, BillsPC_ThemePals
	add hl, de
	; Load palettes
	ld de, wBGPals1
	push hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	push hl
	ld hl, wBGPals1 palette 0
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	pop hl
	ld c, 2 * 2
	call LoadHLBytesIntoDE
	ld hl, BillsPC_WhitePalette
	call LoadHLPaletteIntoDE
	ld hl, wBGPals1 palette 0
	ld de, wBGPals1 palette 3
	ld c, 1 * 2
	call LoadHLBytesIntoDE
	; the gender icons (the left panel's text only uses colors 0 and 3)
	ld de, wBGPals1 palette 0 color 1
	call LoadGenderIconColors
	ld a, [wBillsPC_ApplyThemePals]
	and a
	jr nz, .apply_pals
	ld de, wOBPals1 palette 1
	ld hl, BillsPC_CursorPalette
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	ld de, wOBPals1 palette 5
	push hl
	call LoadHLPaletteIntoDE
	pop hl
	ld de, wOBPals1 palette 3
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_ItemPalette
	ld de, wOBPals1 palette 0
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_PackPalette
	ld de, wOBPals1 palette 4
	call LoadHLPaletteIntoDE
	ld hl, BillsPC_WhitePalette
	ld de, wOBPals1 palette 6
	jmp LoadHLPaletteIntoDE
.apply_pals
	farjp BillsPC_SetPals

_CGB_PokedexUnownMode:
	ld de, wBGPals1
	ld a, PREDEFPAL_POKEDEX
 	call GetPredefPal
	call LoadHLPaletteIntoDE
	ldspecies UNOWN
	call GetMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 1, 2, wAttrmap ; the picture's spot in the Unown mode grid
	lb bc, 7, 7
	ld a, $1 ; mon palette
	call FillBoxCGB
	call InitPokedexOBPals
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_Load_SlotMachine_Pal:
; RBY town map format
; couldn't do it the same way because
; running into space issues
.run
	ld a, [de]
	and a
	ret z
	ld b, a
	and $f
	ld c, a
	ld a, b
	swap a
	and $f
.run_loop
	ld [hli], a
	dec c
	jr nz, .run_loop
	inc de
	jr .run

SlotMachine_Pal:
	INCBIN "gfx/slots/slots_pal.rle"

_CGB_SlotMachine:
	ld hl, SlotMachinePals
	ld de, wBGPals1
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call WipeAttrmap
	hlcoord 0, 0, wAttrmap
	ld de, SlotMachine_Pal
	call _Load_SlotMachine_Pal
	hlcoord 0, 12, wAttrmap
	ld bc, 6 * SCREEN_WIDTH
	ld a, 7
	call ByteFill
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_Diploma:
	ld hl, DiplomaPalettes
	ld de, wBGPals1
	ld bc, 16 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM

	ld hl, DiplomaPredefPals
	call CopyFourPalettes
	call WipeAttrmap
	jmp ApplyAttrmap

NamingScreen_ColorGenderIcon::
; The naming screen's gender icon at (1, 2): BG palette 1 (unused by
; SCGB_DIPLOMA's attrmap) becomes white, red, blue, black.
; SetDefaultBGPAndOBP applies the palette afterwards.
	ld de, wBGPals1 palette 1
	ld hl, GenderIconColors
	call LoadPalette_White_Col1_Col2_Black
	ld a, 1
	ldcoord_a 1, 2, wAttrmap
	jmp ApplyAttrmap

NamingScreen_ColorShinyIcon::
; The naming screen's shiny star at (1, 4) (in color 1, see
; LoadStatsScreenShinyIcon): BG palette 2, also unused by SCGB_DIPLOMA's
; attrmap, becomes white, gold, gold, black.
	ld de, wBGPals1 palette 2
	ld hl, .Colors
	call LoadPalette_White_Col1_Col2_Black
	ld a, 2
	ldcoord_a 1, 4, wAttrmap
	jmp ApplyAttrmap

.Colors:
	RGB 31, 25, 00
	RGB 31, 25, 00

_CGB_MapPals:
	call LoadMapPals
	ld a, SCGB_MAPPALS
	ld [wDefaultSGBLayout], a
	ret

_CGB_PartyMenu:
	call _CGB_PartyMenuPals
	jmp ApplyAttrmap

LoadPartyMenuPalsOnly::
; SCGB_PARTY_MENU without pushing the attrmap, for when the caller
; is about to push it anyway.
	call ResetBGPals
_CGB_PartyMenuPals:
	ld hl, PartyMenuPredefPals
	call CopyFourPalettes
	call InitPartyMenuBGPal0
	call InitPartyMenuBGPal7
	farcall LoadPartyStatusIconPals
	; the gender icons (PlacePartyMonGender) in the text palette's colors 1
	; and 2: text only uses colors 0 and 3
	ld de, wBGPals1 palette PAL_BG_TEXT color 1
	call LoadGenderIconColors
	; the shiny stars (PlacePartyMonGender): palette 6's color 2, which the
	; status icons don't use (FNT is only white and black)
	ld hl, ShinyIconColor
	ld de, wBGPals1 palette 6 color 2
	ld bc, PAL_COLOR_SIZE
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call InitPartyMenuOBPals
	jmp InitPartyMenuMonPals

LoadGenderIconColors:
; Colors 1 and 2 at de in wBGPals1: red (female icon) and blue (male icon),
; as in the battle's EXP bar palette.
	ld hl, GenderIconColors
	ld bc, 2 * PAL_COLOR_SIZE
	ld a, BANK(wBGPals1)
	jmp FarCopyWRAM

ShinyIconColor:
	RGB 31, 25, 00 ; Polished Crystal's shiny gold

GenderIconColors:
	RGB 31, 12, 06 ; female
	RGB 04, 17, 31 ; male

_CGB_Evolution:
; c: FALSE = the mon's palette, TRUE = blacked out, 2 = the mon's palette
; with no spotlight (egg hatch)
	ld de, wBGPals1
	ld a, c
	push af
	dec a
	jr nz, .pokemon
	ld a, PREDEFPAL_BLACKOUT
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jr .got_palette

.pokemon
	ld hl, wPartyMon1DVs
	ld bc, PARTYMON_STRUCT_LENGTH
	ld a, [wCurPartyMon]
	call AddNTimes
	ld c, l
	ld b, h
	ld a, [wPlayerHPPal]
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, BattleObjectPals
	ld de, wOBPals1 palette PAL_BATTLE_OB_GRAY
	ld bc, 6 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

.got_palette
	call WipeAttrmap

	pop af
	cp 2 ; egg hatch
	jr z, .done

; the spotlight (DrawEvoSpotlight): palette 1 on rows 0-11, except the mon's
; 7x7 box at (7, 2); the cone's right side is X-flipped
	ld hl, SpotlightPalette
	ld de, wBGPals1 palette 1
	call LoadHLPaletteIntoDE

	hlcoord 0, 0, wAttrmap
	lb bc, 12, SCREEN_WIDTH
	ld a, $1
	call FillBoxWithByte

	hlcoord 7, 2, wAttrmap
	lb bc, 7, 7
	xor a
	call FillBoxWithByte

	ld a, $1 | X_FLIP
	ldcoord_a 13, 0, wAttrmap
	ldcoord_a 13, 1, wAttrmap
	ldcoord_a 14, 2, wAttrmap
	ldcoord_a 14, 3, wAttrmap
	ldcoord_a 14, 4, wAttrmap
	ldcoord_a 14, 5, wAttrmap
	ldcoord_a 15, 6, wAttrmap
	ldcoord_a 15, 7, wAttrmap
	ldcoord_a 15, 8, wAttrmap
	ldcoord_a 14, 8, wAttrmap
	ldcoord_a 11, 9, wAttrmap
	ldcoord_a 12, 9, wAttrmap
	ldcoord_a 13, 9, wAttrmap
	ldcoord_a 14, 9, wAttrmap
	ldcoord_a 15, 9, wAttrmap

.done
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

SpotlightPalette:
INCLUDE "gfx/evo/spotlight.pal"

_CGB_UnownPuzzle:
	ld hl, UnownPuzzlePredefPals
	call CopyFourPalettes
	ld de, wOBPals1
	ld a, PREDEFPAL_UNOWN_PUZZLE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ldh a, [rSVBK]
	push af
	ld a, BANK(wOBPals1)
	ldh [rSVBK], a
	ld hl, wOBPals1
	ld a, LOW(palred 31 + palgreen 0 + palblue 0)
	ld [hli], a
	ld a, HIGH(palred 31 + palgreen 0 + palblue 0)
	ld [hl], a
	pop af
	ldh [rSVBK], a
	call WipeAttrmap
	jmp ApplyAttrmap

_CGB_TrainerCard:
	ld de, wBGPals1
	xor a ; CHRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, FALKNER ; KRIS
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, BUGSY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, WHITNEY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, MORTY
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, CHUCK
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, JASMINE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld a, PRYCE
	call GetTrainerPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	ld hl, .BadgePalettes
	ld bc, 8 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM

	; fill screen with opposite-gender palette for the card border
	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, [wPlayerGender]
	and a
	ld a, $1 ; kris
	jr z, .got_gender
	ld a, $0 ; chris
.got_gender
	call ByteFill
	; fill trainer sprite area with same-gender palette
	hlcoord 14, 1, wAttrmap
	lb bc, 7, 5
	ld a, [wPlayerGender]
	and a
	ld a, $0 ; chris
	jr z, .got_gender2
	ld a, $1 ; kris
.got_gender2
	call FillBoxCGB
	; top-right corner still uses the border's palette
	hlcoord 18, 1, wAttrmap
	ld [hl], $1
	hlcoord 3, 10, wAttrmap
	lb bc, 3, 3
	ld a, $1 ; falkner
	call FillBoxCGB
	hlcoord 7, 10, wAttrmap
	lb bc, 3, 3
	ld a, $2 ; bugsy
	call FillBoxCGB
	hlcoord 11, 10, wAttrmap
	lb bc, 3, 3
	ld a, $3 ; whitney
	call FillBoxCGB
	hlcoord 15, 10, wAttrmap
	lb bc, 3, 3
	ld a, $4 ; morty
	call FillBoxCGB
	hlcoord 3, 13, wAttrmap
	lb bc, 3, 3
	ld a, $5 ; chuck
	call FillBoxCGB
	hlcoord 7, 13, wAttrmap
	lb bc, 3, 3
	ld a, $6 ; jasmine
	call FillBoxCGB
	hlcoord 11, 13, wAttrmap
	lb bc, 3, 3
	ld a, $7 ; pryce
	call FillBoxCGB
	; clair uses kris's palette
	ld a, [wPlayerGender]
	and a
	push af
	jr z, .got_gender3
	hlcoord 15, 13, wAttrmap
	lb bc, 3, 3
	ld a, $1
	call FillBoxCGB
.got_gender3
	pop af
	ld c, $0
	jr nz, .got_gender4
	inc c
.got_gender4
	ld a, c
	hlcoord 18, 1, wAttrmap
	ld [hl], a
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

.BadgePalettes:
INCLUDE "gfx/trainer_card/badges.pal"

_CGB_MoveList:
	ld de, wBGPals1
	ld a, PREDEFPAL_GOLDENROD
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld a, [wPlayerHPPal]
	ld l, a
	ld h, 0
	add hl, hl
	add hl, hl
	ld bc, HPBarPals
	add hl, bc
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	hlcoord 11, 1, wAttrmap
	lb bc, 2, 9
	ld a, $1
	call FillBoxCGB
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PokedexSearchOption:
	ld de, wBGPals1
	ld hl, PokedexGrayPalette
	call LoadHLPaletteIntoDE
	call WipeAttrmap
	call ApplyAttrmap
	call ApplyPals
	ld a, TRUE
	ldh [hCGBPalUpdate], a
	ret

_CGB_PackPals:
; pack pals
    ld a, [wBattleType]
    cp BATTLETYPE_TUTORIAL
    jr z, .tutorial_male

    ld a, [wPlayerGender]
    bit PLAYERGENDER_FEMALE_F, a
    jr z, .tutorial_male

    ld hl, .KrisPackPals
    jr .got_gender

.tutorial_male
    ld hl, .ChrisPackPals

.got_gender
    ld de, wBGPals1
    ld bc, 7 palettes
    ld a, BANK(wBGPals1)
    call FarCopyWRAM
    call WipeAttrmap
    hlcoord 7, 2, wAttrmap ; red bag arrow
    lb bc, 9, 1
    ld a, $1
    call FillBoxCGB
    hlcoord 0, 0, wAttrmap ; ribbon 1st
    lb bc, 1, 6
    ld a, $2
    call FillBoxCGB
    hlcoord 6, 0, wAttrmap  ; ribbon 2nd
    lb bc, 1, 5
    ld a, $3
    call FillBoxCGB
    hlcoord 9, 0, wAttrmap  ; ribbon 3rd
    lb bc, 1, 5
    ld a, $4
    call FillBoxCGB
    hlcoord 13, 0, wAttrmap  ; ribbon 4th
    lb bc, 1, 3
    ld a, $5
    call FillBoxCGB
    hlcoord 16, 0, wAttrmap  ; ribbon 5th
    lb bc, 1, 4
    ld a, $6
    call FillBoxCGB
;    hlcoord 0, 7, wAttrmap ; box with pocket name
;    lb bc, 3, 5
;    ld a, $4
;    call FillBoxCGB
    hlcoord 0, 2, wAttrmap ; bag box
    lb bc, 4, 5
    ld a, $1
    call FillBoxCGB
    hlcoord 1, 7, wAttrmap ; item icon
    lb bc, 3, 3
    ld a, $7
    call FillBoxCGB
    hlcoord 5, 2, wAttrmap ; "REG" icons of registered key items (white, blue)
    lb bc, 10, 2
    ld a, $4
    call FillBoxCGB
    call ApplyAttrmap
    call ApplyPals
    ld a, TRUE
    ldh [hCGBPalUpdate], a
    ret

.ChrisPackPals:
INCLUDE "gfx/pack/pack.pal"

.KrisPackPals:
INCLUDE "gfx/pack/pack_f.pal"

_CGB_Pokepic:
	call _CGB_MapPals
	ld de, SCREEN_WIDTH
	hlcoord 0, 0, wAttrmap
	ld a, [wMenuBorderTopCoord]
.loop
	and a
	jr z, .found_top
	dec a
	add hl, de
	jr .loop

.found_top
	ld a, [wMenuBorderLeftCoord]
	ld e, a
	ld d, 0
	add hl, de
	ld a, [wMenuBorderTopCoord]
	ld b, a
	ld a, [wMenuBorderBottomCoord]
	inc a
	sub b
	ld b, a
	ld a, [wMenuBorderLeftCoord]
	ld c, a
	ld a, [wMenuBorderRightCoord]
	sub c
	inc a
	ld c, a
	ld a, PAL_BG_GRAY
	call FillBoxCGB
	jmp ApplyAttrmap

_CGB_MagnetTrain: ; unused
	ret

_CGB_GamefreakLogo:
	ld de, wBGPals1
	ld a, PREDEFPAL_GAMEFREAK_LOGO_BG
	call GetPredefPal
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1
	call LoadHLPaletteIntoDE
	ld hl, .GamefreakDittoPalette
	ld de, wOBPals1 palette 1
	jmp LoadHLPaletteIntoDE

.GamefreakDittoPalette:
INCLUDE "gfx/splash/ditto.pal"

_CGB_PlayerOrMonFrontpicPals:
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetPlayerOrMonPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	; palette 1 (not used by this layout's attrmap) for the Hall of Fame's
	; gender icon: white, red, blue, black
	ld hl, GenderIconColors
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

_CGB_TradeTube:
	ld hl, TradeTubePredefPals
	call CopyFourPalettes
	ld hl, PartyMenuOBPals
	ld de, wOBPals1
	ld bc, 1 palettes
	ld a, BANK(wOBPals1)
	call FarCopyWRAM
	ld de, wOBPals1 palette 7
	ld a, PREDEFPAL_TRADE_TUBE
	call GetPredefPal
	call LoadHLPaletteIntoDE
	jmp WipeAttrmap

_CGB_TrainerOrMonFrontpicPals:
	ld de, wBGPals1
	ld a, [wCurPartySpecies]
	ld bc, wTempMonDVs
	call GetFrontpicPalettePointer
	call LoadPalette_White_Col1_Col2_Black
	call WipeAttrmap
	call ApplyAttrmap
	jmp ApplyPals

_CGB_Plain:
	ld b, 8
	ld de, wBGPals1
.loop
	ld hl, Gen1DiplomaPalette
	call LoadHLPaletteIntoDE
	dec b
	jr nz, .loop

	; de == wOBPals1
	ld hl, PokegearOBPals
	ld c, 8 palettes
	call LoadHLBytesIntoDE

	call WipeAttrmap
	jmp ApplyAttrmap

Gen1DiplomaPalette:
INCLUDE "gfx/diploma/plain.pal" ; todo: replace this polished port

PokegearOBPals:
INCLUDE "gfx/icons/icons.pal" ; todo: replace this polished port

_CGB_MusicPlayer:
	ld hl, .MusicPlayerPalettes
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap

	hlcoord 0, 0, wAttrmap
	ld bc, SCREEN_WIDTH * SCREEN_HEIGHT
	ld a, $0
	call ByteFill

	hlcoord 0, 0, wAttrmap
	lb bc, 3, 2
	ld a, $1
	call FillBoxCGB

	hlcoord 18, 0, wAttrmap
	lb bc, 3, 2
	ld a, $1
	call FillBoxCGB
	jmp ApplyAttrmap

.MusicPlayerPalettes:
INCLUDE "gfx/music_player/music_player.pal"

_CGB_MysteryGift:
	ld hl, .MysteryGiftPalettes
	ld de, wBGPals1
	ld bc, 2 palettes
	ld a, BANK(wBGPals1)
	call FarCopyWRAM
	call ApplyPals
	call WipeAttrmap
	hlcoord 3, 7, wAttrmap
	lb bc, 8, 14
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 5, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 1, 16, wAttrmap
	lb bc, 1, 18
	ld a, $1
	call FillBoxCGB
	hlcoord 0, 0, wAttrmap
	lb bc, 17, 2
	ld a, $1
	call FillBoxCGB
	hlcoord 18, 5, wAttrmap
	lb bc, 12, 1
	call FillBoxCGB
	jmp ApplyAttrmap

.MysteryGiftPalettes:
INCLUDE "gfx/mystery_gift/mystery_gift.pal"
