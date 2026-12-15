.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_clear_halt

.import ch376_wait_response
.import usb_toggles
.import usb_status_to_error

.proc usb_clear_halt
    ;;@brief Restart an endpoint after USB_ERR_STALL
    ;;@inputA Endpoint address, with bit 7 = 1 for an IN endpoint
    ;;@modifyX
    ;;@modifyY
    ;;@returnsA USB_OK or USB_ERR_*, Z = 1 if USB_OK
    ldx     #CH376_CLR_STALL
    stx     CH376_COMMAND
    sta     CH376_DATA
    ; Next packet is DATA0
    tay
    and     #$0F
    tax
    tya
    bmi     @in
    lda     #$80
    bne     @store
@in:
    lda     #$40
@store:
    and     usb_toggles,x
    sta     usb_toggles,x
    jsr     ch376_wait_response
    jmp     usb_status_to_error
.endproc
