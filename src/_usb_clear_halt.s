.export _usb_clear_halt
.import usb_clear_halt

.proc _usb_clear_halt
    ;;@proto unsigned char usb_clear_halt(unsigned char endpoint);
    ;;@brief Restart an endpoint after USB_ERR_STALL (bit 7 = 1 for an IN endpoint)
    ;;@returns USB_OK or USB_ERR_*
    jsr     usb_clear_halt
    ldx     #$00
    rts
.endproc
