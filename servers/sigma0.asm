servers.sigma0:
	; 0x80 kernel 0x40 ram 0x01 I/O
	mov esi, servers.serial
	mov ecx, 0x6fff0
	mov bl, 0x01
	call servers.sigmaadd
	mov esi, servers.vga
	mov ecx, 0x6ffe0
	mov bl, 0x40
	call servers.sigmaadd
	mov esi, servers.idtedit
	mov ecx, 0x6ffd0
	mov bl, 0xc1
	call servers.sigmaadd
	mov esi, servers.pci
	mov ecx, 0x6ffc0
	mov bl, 0x41
	call servers.sigmaadd
	jmp $
servers.sigmaadd:
	cli
	call scheduler.addq
	sti
	ret