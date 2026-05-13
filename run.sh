nasm -fbin main.asm -o main.bin
qemu-system-i386 -hda main.bin \
	-display cocoa,zoom-to-fit=on -full-screen \
	-serial file:elos.log
	# -device qemu-xhci,id=usb-controller \
	# -device usb-host,vendorid=0x413c,productid=0x2107