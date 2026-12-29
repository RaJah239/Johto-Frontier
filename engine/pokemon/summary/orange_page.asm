SummaryScreen_OrangePage:
; Empty: its met info is on the purple page.
	ld a, SUMMARY_TILE_OAM_MET_TITLE
	call SummaryScreen_UpdateTabTitle
	ld hl, SummaryScreenOrangePals
	jmp SummaryScreen_LoadPanelPals
