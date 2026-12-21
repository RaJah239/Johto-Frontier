BattleCommand_Splash:
	farcall AnimateCurrentMove
	call GetCurrentMon
	ld hl, VigorousSplashMons
	call IsInSpeciesList
	jr c, .vigor
	farjp PrintNothingHappened

.vigor
	ld hl, VigorousSplashText
	jmp StdBattleTextbox

VigorousSplashMons:
	dw MAGIKARP
	dw FEEBAS
	dw -1 ; end
