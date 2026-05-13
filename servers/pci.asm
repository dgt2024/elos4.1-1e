; 0x21000 # PCI connections
; 0x21002-0x29002 PCI connections
; 0x29100 # Storage Devices
servers.pci:
	mov edi, 0x21002
	mov esi, 0x21000
	mov eax, 0x80000000
	mov ecx, 0x1000
servers.pciloop:
	push eax
	call servers.pciport
	cmp ax, 0xffff
	je servers.pciskip
	inc word[esi]
	stosd
	mov eax, dword[esp]
	stosd
	push ecx
	call servers.pcicheck
	pop ecx
servers.pciskip:
	pop eax
	add eax, 0x800
	loop servers.pciloop
	lodsw
	movzx ecx, ax
servers.pciloop2:
	add esi, 4
	lodsd
	mov ebx, eax
	add eax, 0x08
	call servers.pciport
	rol eax, 16
	call servers.pcidriver
	loop servers.pciloop2
	cli
	jmp $
servers.pcicheck:
	push eax
	add eax, 0x0c
	call servers.pciport
	shr eax, 16
	test al, 0x80
	jnz servers.pcifunc
	pop eax
	ret
servers.pcifunc:
	pop eax
	mov ecx, 4
	sub edi, 8
servers.pcicheckloop:
	push eax
	call servers.pciport
	cmp ax, 0xffff
	je servers.pcicheckskip
	inc word[esi]
	stosd
	mov eax, dword[esp]
	stosd
servers.pcicheckskip:
	pop eax
	add eax, 0x100
	loop servers.pcicheckloop
	dec word[esi]
	ret
servers.pciport:
	mov dx, 0xcf8
	out dx, eax
	mov dx, 0xcfc
	in eax, dx
	ret
servers.pcidriver:
	cmp ah, 0x01
	je pcidev.storage
servers.pciret:
	ret