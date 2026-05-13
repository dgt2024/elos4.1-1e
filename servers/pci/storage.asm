; 0x00: PROGIF
pcidev.storage:
	cmp al, 0x01
	je pcidev.idestorage
	jmp servers.pciret
pcidev.idestorage:
	mov edi, 0x29100
	mov al, byte[edi]
	inc byte[edi]
	inc edi
	movzx eax, al
	;imul eax, 1
	add edi, eax
	mov eax, ebx
	add al, 8
	call servers.pciport
	mov al, ah
	and al, 0x7f
	stosb
	jmp servers.pciret