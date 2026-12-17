.export _libusb_exit
.import libusb_exit

.proc _libusb_exit
    ;;@proto void 	libusb_exit (libusb_context *ctx)
    ;;@brief Exit lib usb
    jmp     libusb_exit
.endproc

