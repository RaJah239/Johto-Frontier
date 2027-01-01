SECTION "HRAM", HRAM

hROMBankBackup:: db
hSRAMBank:: db

hRTCDayHi::   db
hRTCDayLo::   db
hRTCHours::   db
hRTCMinutes:: db
hRTCSeconds:: db

; Huffman text decoder state (engine/text/huffman.asm, home/text.asm)
hHfBuf:: ds 2 ; the character being printed, "<HFCONT>"

hHours:: db
	ds 1
hMinutes:: db
	ds 1
hSeconds:: db
	ds 1

hHfBits:: db ; Huffman text: bits left in the current source byte

hVBlankCounter:: db

hMapBorderBlock:: db

hROMBank:: db
hVBlank:: db
hMapEntryMethod:: db

hMenuReturn:: db
hHfBank:: db ; Huffman text: the source's bank

hJoypadReleased:: db
hJoypadPressed::  db
hJoypadDown::     db
hJoypadSum::      db
hJoyReleased::    db
hJoyPressed::     db
hJoyDown::        db
hJoyLast::        db

hInMenu:: db

hMapWidthPlus6:: db

	ds 1
hGraphicStartTile:: db
hMoveMon:: db

UNION
hMapObjectIndex:: db
hObjectStructIndex:: db
NEXTU
hConnectionStripLength:: db
hConnectedMapWidth:: db
ENDU

hEnemyMonSpeed:: dw

UNION
; math-related values

UNION
; inputs to Multiply
	ds 1
hMultiplicand:: ds 3
hMultiplier::   db
NEXTU
; result of Multiply
hProduct::      ds 4
NEXTU
; inputs to Divide
hDividend::     ds 4
hDivisor::      db
NEXTU
; results of Divide
hQuotient::     ds 4
hRemainder::    db
ENDU

hMathBuffer:: ds 5

NEXTU
; PrintNum scratch space
hPrintNumBuffer:: ds 10
ENDU

UNION
hUsedSpriteIndex:: db
hUsedSpriteTile::  db
NEXTU
hCurSpriteXCoord::   db
hCurSpriteYCoord::   db
hCurSpriteXPixel::   db
hCurSpriteYPixel::   db
hCurSpriteTile::     db
hCurSpriteOAMFlags:: db
ENDU

hMoneyTemp:: ds 3

hLCDCPointer::     db
hLYOverrideStart:: db
hLYOverrideEnd::   db

hSerialReceivedNewData::     db
hSerialConnectionStatus::    db
hSerialIgnoringInitialData:: db
hSerialSend::                db
hSerialReceive::             db

hSCX::           db
hSCY::           db
hWX::            db
hWY::            db
hTilesPerCycle:: db
hBGMapMode::     db
hBGMapHalf:: ; used in newbox
hBGMapThird::    db
hBGMapAddress::  dw

hOAMUpdate:: db

hSPBuffer::  dw

hBGMapUpdate::    db
hBGMapTileCount:: db

hEvosAttacksBank:: db ; bank of the EvosAttacks data GetEvosAttacksPointer last found

hMapAnims::      db
hTileAnimFrame:: db

hLastTalked:: db

hRandomAdd:: db
hRandomSub:: db

hHfSrcLo:: db ; Huffman text: next source byte (low)

hBattleTurn::
; Which trainer's turn is it? 0: player, 1: opponent trainer
	db

hCGBPalUpdate:: db
hCGB::          db
hHfSrcHi:: db ; Huffman text: next source byte (high)

hDMATransfer:: db
hSystemBooted:: db

hLCDInterruptFunction::
hFunctionInstruction:: db ; $c3 jp or $d9 reti
hFunctionTarget::
hFunctionTargetLo:: db
hFunctionTargetHi:: db

hDelayFrameLY:: db

hAHoldFrames:: db
hBHoldFrames:: db

; Save-backed PRNG state (see Random in home/random.asm and
; sRandomState in ram/sram.asm). Kept in HRAM so Random can step it
; from any bank with no banking dance.
hRandomState:: ds 4

; Weather palette fade scratch byte
hWeatherFadeProgress:: db

; Tileset index whose metatile/attribute tables are currently decompressed
; into wDecompressedMetatiles/wDecompressedAttributes. 0 means nothing is
; cached, which is safe because tileset indices start at 1.
; DecompressMetatiles skips its work when the map's tileset is already
; decompressed, so map connections never re-decompress an unchanged tileset.
hDecompressedTileset:: db

; Overworld weather particle RNG (WeatherRandom in engine/overworld/weather.asm).
; Kept apart from the save-backed Random so falling rain doesn't use it up.
hWeatherRandom:: dw

hDexDirectEntry:: db

hItemTargetSelected:: db
hVBlankHookFunction:: ds 3

; frames since the player's last step, up to WILD_SPAWN_IDLE_FRAMES
; (WildSpawnIdleFrame in engine/overworld/wild_spawns.asm)
hWildSpawnIdle:: db

ENDSECTION
