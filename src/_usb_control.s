.include "telestrat.inc"

.export _usb_control
.import usb_control
.import usb_return_length
.import popax

.proc _usb_control
    ;;@proto int usb_control(struct usb_setup *setup, void *data);
    ;;@brief Control transfer on endpoint 0. The direction is given by the bit 7 of bmRequestType. wLength : 255 max
    ;;@returns Number of bytes transferred, or -USB_ERR_*
    sta     RESB
    stx     RESB + 1
    jsr     popax
    jsr     usb_control
    jmp     usb_return_length
.endproc
