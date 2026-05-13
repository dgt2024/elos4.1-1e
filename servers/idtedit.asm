servers.idtedit:
	; UK/RW/Int(6b)/Addr(3B)
	call servers.poll
	cli
	mov eax, edi
	and edi, 0xffffff
	shr eax, 24
	test al, 0x40
	jnz servers.idtwrite
	and al, 0x3f
	shl eax, 3
	add eax, 0x10000
	mov di, word[eax+6]
	shl edi, 16
	mov di, word[eax]
	add edi, 0x4b0
	call servers.recv
	int 0x30
	sti
	jmp servers.idtedit
servers.idtwrite:
	xor ebx, ebx
	call servers.idtflag
	mov bl, 0x1b
	sub edi, 0x4b0
	and al, 0x3f
	shl eax, 3
	add eax, 0x10000
	xchg edi, eax
	call intsr.createindex
	sti
	jmp servers.idtedit
servers.idtflag:
	test al, 0x80
	jnz servers.idtkern
	mov ebx, 0xee000000
	ret
servers.idtkern:
	mov ebx, 0x8e000000
	ret