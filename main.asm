org 0x7c00
use16
; structure
; 0x1000 Current Process PID
; 0x1004 saved ESI
; 0x1008 saved ESP
; 0x100c saved PIT ESP
; 0x1010 tick count
; 0x480000 #processes
; 0x480002+7x*entry open message queue
; 0x100000+34x process list
; kernel fault EIP table
kernel.boot: 
	cli
	xor ax, ax
	mov ds, ax
	mov es, ax
	mov ss, ax
	int 0x10
	inc ah
	mov cx, 0x2607
	int 0x10
	mov ax, 0x0204
	mov bx, 0x7c00
	mov cx, 0x0001
	mov dh, 0
	int 0x13
	lgdt [kernel.gdttable]
	mov eax, cr0
	or eax, 1
	mov cr0, eax
	jmp 0x08:kernel.main
kernel.gdttable:
	dw kernel.gdtend - kernel.gdtdesc
	dd kernel.gdtdesc
kernel.gdtdesc:
	dq 0
	dq 0x00cf9a000000ffff
	dq 0x00cf92000000ffff
	dq 0x00cffe0004b0ffff
	dq 0x00c0f60000000000
	dq 0x00cffe000000ffff
	dq 0x00cff6000000ffff
	dq 0x00cff60004b0ffff
	dq 0x0040890005000068
kernel.gdtend:
use32
kernel.main:
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	mov ss, ax
	mov esp, 0x90000
	call intsr.create
	lidt [0x20000]
	call intsr.setup
	call scheduler.tasksetup
	mov esi, servers.sigma0
	mov ecx, 0x70000
	mov bl, 0xc1
	call scheduler.addq
kernel.loop:
	call scheduler.run
	jmp short kernel.loop
	intsr.setup:
	; SETUP PIC and Slave/Master ISR
	mov al, 0x11
	out 0x20, al
	out 0xa0, al
	mov al, 0x20
	out 0x21, al
	mov al, 0x28
	out 0xa1, al
	mov al, 0x04
	out 0x21, al
	mov al, 0x02
	out 0xa1, al
	mov al, 0x01
	out 0x21, al
	out 0xa1, al
	mov al, 0x00
	out 0x21, al
	out 0xa1, al
	mov al, 0xfe
	out 0x21, al
	mov al, 0xff
	out 0xa1, al
	; SETUP PIT timer
	mov al, 0x34
	out 0x43, al
	mov al, 0xa9
	out 0x40, al
	mov al, 0x04
	out 0x40, al
	sti
	ret
intsr.pittimer:
	cli
	cmp dword[0x1000], 0
	je intsr.skip
	push eax
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	pop eax
	inc dword[0x1010]
	mov esp, dword[0x1004]
	add esp, 0x20
	pushad
	mov edi, dword[0x1004]
	add edi, 0x20
	mov esi, 0x7ffec
	mov ecx, 5
	rep movsd
	mov esp, dword[0x1008]
	mov al, 0x20
	out 0x20, al
	dec dword[0x1000]
	sti
	jnz scheduler.loop
	ret
intsr.skip:
	mov al, 0x20
	out 0x20, al
	sti
	iretd
scheduler.tasksetup:
	mov dword[0x504], 0x80000
	mov word[0x508], 0x10
	mov word[0x566], 0x68
	mov ax, 0x40
	ltr ax
	ret
scheduler.run:
	xor ecx, ecx
	mov cx, word[0x480000]
	cmp cx, 0
	je exception.undefined
	mov esi, 0x100000
	mov dword[0x1000], ecx
	imul ecx, 0x38
	add esi, ecx
	add esi, 4
	mov dword[0x1004], esi
scheduler.loop:
	cli
	sub dword[0x1004], 0x38
	mov dword[0x1008], esp
	mov esp, dword[0x1004]
	mov ax, word[esp+0x34]
	mov ds, ax
	mov es, ax
	popad
	sti
	iretd
scheduler.addq: ; BL=Capabilities
	xor eax, eax
	inc word[0x480000]
	mov ax, word[0x480000]
	imul eax, 0x38
	add eax, 0x100000-0x14
	mov dword[eax], esi
	mov dword[eax+12], ecx
	mov dword[eax+16], 0x3b
	test bl, 0x01
	jnz scheduler.addiopl
	mov dword[eax+8], 0x202
	jmp short scheduler.addqc1
times 502 - ($ - $$) db 0
dq 0
dw 0xaa55
scheduler.addqc1:
	test bl, 0x80
	jnz scheduler.addkern
	mov dword[eax+4], 0x1b
	sub dword[eax], 0x4b0
scheduler.addqc2:
	test bl, 0x40
	jnz scheduler.addram
	mov dword[eax+20], 0x23
scheduler.addqc3:
	xor esi, esi
	mov si, word[0x480000]
	imul esi, 7
	add esi, 0x480002
	mov byte[esi], 0x80
	ret
scheduler.addiopl:
	mov dword[eax+8], 0x3202
	jmp short scheduler.addqc1
scheduler.addkern:
	mov dword[eax+4], 0x2b
	jmp short scheduler.addqc2
scheduler.addram:
	mov dword[eax+20], 0x33
	jmp short scheduler.addqc3
intsr.create:
	mov edi, 0x10000
	mov ecx, 0x20
	mov ebx, 0x8e000008
intsr.createloop1:
	mov eax, exception.undefined
	call intsr.createindex
	loop intsr.createloop1
	mov eax, intsr.pittimer
	call intsr.createindex
	mov cl, 0x0f
intsr.createloop2:
	mov eax, exception.undefined
	call intsr.createindex
	loop intsr.createloop2
	mov ebx, 0xee000008
	mov eax, iproccom.service
	call intsr.createindex
	mov cl, 0x0f
intsr.createloop3:
	mov eax, exception.undefined
	call intsr.createindex
	loop intsr.createloop3
	sub edi, 0x10000
	mov ax, di
	mov edi, 0x20000
	stosw
	mov dword[edi], 0x10000
	ret
intsr.createindex:
	stosw
	mov dword[edi], ebx
	shr eax, 16
	add edi, 4
	stosw
	ret
exception.undefined:
	cli
	hlt
iproccom.service:
	; FUNCTION LIST:
	; AH=0x00 Send message through PID - returns error:
	;	0 NOERR 1 MSGUSED
	; BX=PID
	; EDI=Data
	; AH=0x01 Check message status - returns status:
	; 	0 NOMSG 1 MSGIQ
	; BX=PID
	; AH=0x02 Read OWN status - returns error:
	;	0 NOMSG 1 MSGIQ
	; AH=0x03 Check Message - returns error:
	;	0 MSGOK 1 MSGRD
	; EAX DATA
	; BX OWNER
	; AH=0x04 Yield
	pushf
	pushad
	push eax
	mov ax, 0x10
	mov ds, ax
	mov es, ax
	pop eax
	cmp ah, 0x00
	je iproccom.sendmsg
	cmp ah, 0x01
	je iproccom.checkstatus
	cmp ah, 0x02
	je iproccom.readstatus
	cmp ah, 0x03
	je iproccom.readmessage
	cmp ah, 0x04
	je intsr.pittimer
iproccom.end:
	mov byte[0x1ffc], ah
	popad
	mov ah, byte[0x1ffc]
	popf
	iret
iproccom.end4byte:
	mov dword[0x1ffc], edi
	mov word[0x1ffa], bx
	mov byte[0x1ff9], ah
	popad
	mov edi, dword[0x1ffc]
	mov bx, word[0x1ffa]
	mov ah, byte[0x1ff9]
	popf
	iret
iproccom.readmessage:
	mov esi, dword[0x1000]
	imul esi, 7
	add esi, 0x480002
	lodsb
	test al, 0x80
	jnz iproccom.err1
	or byte[esi-1], 0x80
	lodsd
	mov edi, eax
	mov ah, 0x00
	mov bx, word[esi]
	jmp short iproccom.end4byte
iproccom.readstatus:
	mov ebx, dword[0x1000]
	jmp short iproccom.checkstatus
iproccom.checkstatus:
	movzx esi, bx
	imul esi, 7
	add esi, 0x480002
	lodsb
	test al, 0x80
	jz iproccom.err1
	mov ah, 0x00
	jmp short iproccom.end
iproccom.sendmsg:
	movzx esi, bx
	imul esi, 7
	add esi, 0x480002
	lodsb
	test al, 0x80
	jz iproccom.err1
	mov dword[esi], edi
	mov bx, word[0x1000]
	mov word[esi+4], bx
	mov byte[esi-1], 0x00
	jmp iproccom.end
iproccom.err1:
	mov ah, 0x01
	jmp iproccom.end
%include 'servers/servers.asm'