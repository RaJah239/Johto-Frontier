CheckSave::
; c = 1 if the cartridge holds a save file that can still be used.
	ld a, [wSaveFileExists]
	and a
	ld c, $0
	ret z
	ld c, $1
	ret
