InitSpriteAnimStruct::
	ld [wSpriteAnimID], a
	farjp _InitSpriteAnimStruct

ReinitSpriteAnimFrame::
	ld [wSpriteAnimID], a
	farjp _ReinitSpriteAnimFrame
