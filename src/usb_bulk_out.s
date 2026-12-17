.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_bulk_out

.import usb_toggles
.import usb_set_retry
.import usb_token
.import usb_status_to_error

.proc usb_bulk_out
    ;;@brief Send one packet to a bulk or interrupt endpoint. usb_set_config must be called before
    ;;@inputA Endpoint address ($01 to $0F)
    ;;@inputX Number of bytes : 64 max, and not more than the packet size of the endpoint
    ;;@inputMEM_RES Ptr of the data
    ;;@modifyX
    ;;@modifyY
    ;;@returnsA USB_OK or USB_ERR_*, Z = 1 if USB_OK
    cpx     #65
    bcc     @size_ok
    lda     #USB_ERR_PARAM
    rts
@size_ok:
    and     #$0F
    sta     endpoint

    lda     #CH376_WR_USB_DATA
    sta     CH376_COMMAND
    stx     CH376_DATA
    cpx     #$00
    beq     @sent
    ldy     #$00
@loop:
    lda     (RES),y
    sta     CH376_DATA
    iny
    dex
    bne     @loop
@sent:

    lda     #CH376_RETRY_NAK_3S
    jsr     usb_set_retry
    ldx     endpoint
    lda     usb_toggles,x
    and     #$40
    pha
    txa
    asl
    asl
    asl
    asl
    ora     #USB_PID_OUT
    tax
    pla
    jsr     usb_token
    pha
    lda     #CH376_RETRY_NAK_FOREVER ; Default value
    jsr     usb_set_retry
    pla
    cmp     #CH376_USB_INT_SUCCESS
    bne     @error
    ldx     endpoint
    lda     usb_toggles,x
    eor     #$40
    sta     usb_toggles,x
    lda     #USB_OK
    rts
@error:
    jmp     usb_status_to_error
.endproc

.bss
endpoint:
    .res 1
