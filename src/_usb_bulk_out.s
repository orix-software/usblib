.include "telestrat.inc"

.export _usb_bulk_out
.import usb_bulk_out
.import popax
.import popa

.proc _usb_bulk_out
    ;;@proto unsigned char usb_bulk_out(unsigned char endpoint, void *data, unsigned char length);
    ;;@brief Send one packet (64 bytes max) to a bulk or interrupt endpoint ($01 to $0F)
    ;;@returns USB_OK or USB_ERR_*
    pha
    jsr     popax
    sta     RES
    stx     RES + 1
    jsr     popa
    tay
    pla
    tax
    tya
    jsr     usb_bulk_out
    ldx     #$00
    rts
.endproc
