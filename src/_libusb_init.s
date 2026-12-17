.import libusb_init

.export _libusb_init

.proc _libusb_init
    ;;@proto Blah
    ;;@brief blah
    lda     #$01
    ldx     #$00
    jmp     libusb_init
.endproc
