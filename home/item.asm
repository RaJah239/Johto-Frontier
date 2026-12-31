DoItemEffect::
	farjp _DoItemEffect

CheckTossableItem::
	push hl
	push de
	push bc
	farcall _CheckTossableItem
	jmp PopBCDEHL

TossItem::
	push hl
	push de
	push bc
	farcall _TossItem
	jmp PopBCDEHL

ReceiveItem::
	push hl
	push de
	push bc
	farcall _ReceiveItem
	jmp PopBCDEHL

ItemIsMail_a::
	push hl
	push de
	push bc
	ld d, a
	farcall ItemIsMail
	jmp PopBCDEHL

CheckItem::
	push hl
	push de
	push bc
	farcall _CheckItem
	jmp PopBCDEHL
