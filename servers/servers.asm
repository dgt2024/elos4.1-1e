servers.poll:
	mov ah, 0x02
	int 0x30
	cmp ah, 0x01
	je servers.pollskip
	mov ah, 0x04
	int 0x30
	jmp servers.poll
servers.pollskip:
	mov ah, 0x03
	int 0x30
	ret
servers.recv:
	mov ah, 0x01
	int 0x30
	cmp ah, 0x00
	je servers.recvskip
	mov ah, 0x04
	int 0x30
	jmp servers.recv
servers.recvskip:
	ret
servers.print:
	shl ecx, 2
	ror eax, cl
	shr ecx, 2
servers.printloop:
	rol eax, 4
	push eax
	call servers.recv
	pop eax
	push edi
	push eax
	call servers.printlow
	pop eax
	pop edi
	loop servers.printloop
	ret
servers.printlow:
	and al, 0x0f
	cmp al, 0xa
	jae servers.printletter
	add al, '0'
servers.printcont:
	movzx eax, al
	add edi, eax
	mov ah, 0x00
	int 0x30
	ret
servers.printletter:
	add al, 'a'-10
	jmp servers.printcont
servers.send:
	mov ah, 0x00
	call servers.recv
	int 0x30
	ret
%include 'servers/sigma0.asm'
%include 'servers/serial.asm'
%include 'servers/vga.asm'
%include 'servers/idtedit.asm'
%include 'servers/pci.asm'
%include 'servers/pci/storage.asm'