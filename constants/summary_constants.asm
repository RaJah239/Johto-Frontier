; Summary screen (Polished Crystal's): see engine/pokemon/summary_lcd.asm

; H-Blank steps in wSummaryScreenInterrupts (line, step) pairs
DEF SUMMARY_LCD_HIDE_WINDOW       EQU 0
DEF SUMMARY_LCD_SHOW_WINDOW       EQU 1
DEF SUMMARY_LCD_SCROLL_BACKGROUND EQU 2

; size of the H-Blank handlers copied to wSummaryScreenLCDCode
DEF SUMMARY_LCD_CODE_SIZE EQU 103
