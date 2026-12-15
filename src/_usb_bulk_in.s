.include "telestrat.inc"

.export _usb_bulk_in
.import usb_bulk_in
.import usb_return_length
.import popax
.import popa

.proc _usb_bulk_in
    ;;@proto int usb_bulk_in(unsigned char endpoint, void *buffer, unsigned char size);
    ;;@brief Read one packet from a bulk or interrupt endpoint ($81 to $8F), without waiting
    ;;@returns Number of bytes read (0 : nothing to read), or -USB_ERR_*
    pha
    jsr     popax
    sta     RES
    stx     RES + 1
    jsr     popa
    tay
    pla
    tax
    tya
    jsr     usb_bulk_in
    jmp     usb_return_length
.endproc
