servers.serial:
	call servers.poll
	mov eax, edi
	mov ecx, 4
servers.serialloop:
	cmp al, 0
	je servers.serialcont
	mov dx, 0x3f8
	out dx, al
servers.serialcont:
	shr eax, 8
	loop servers.serialloop
	jmp servers.serial