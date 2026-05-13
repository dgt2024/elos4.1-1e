servers.vga:
	mov esi, 0xb8000
servers.vgapoll:
	call servers.poll
	mov eax, edi
	mov edi, esi
	mov ecx, 0x02
servers.vgaloop:
	cmp al, 0x0a
	je servers.vgacr
	cmp al, 0x0d
	je servers.vgalf
	cmp al, 0x00
	je servers.vgacont
	stosw
servers.vgacont:
	shr eax, 16
	loop servers.vgaloop
	mov esi, edi
	jmp servers.vgapoll
servers.vgalf:
	xor edx, edx
	mov eax, edi
	sub eax, 0xb8000
	mov ebx, 0x50
	idiv ebx
	sub edi, edx
servers.vgacr:
	add edi, 80
	jmp servers.vgacont