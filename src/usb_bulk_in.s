.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_bulk_in

.import usb_toggles
.import usb_set_retry
.import usb_token
.import usb_status_to_error

.proc usb_bulk_in
    ;;@brief Read one packet from a bulk or interrupt endpoint, without waiting. usb_set_config must be called before
    ;;@inputA Endpoint address ($81 to $8F)
    ;;@inputX Size of the buffer. The end of a bigger packet is lost : use the packet size of the endpoint (64 max)
    ;;@inputMEM_RES Ptr of the buffer
    ;;@modifyX
    ;;@returnsA USB_OK or USB_ERR_*, Z = 1 if USB_OK
    ;;@returnsY Number of bytes stored, 0 if the device has nothing to send
    and     #$0F
    sta     endpoint
    stx     size

    ; The device answers NAK when it has nothing to send : the ch376 must not wait
    lda     #CH376_RETRY_NAK_NEVER
    jsr     usb_set_retry
    ldx     endpoint
    lda     usb_toggles,x
    and     #$80
    pha
    txa
    asl
    asl
    asl
    asl
    ora     #USB_PID_IN
    tax
    pla
    jsr     usb_token
    pha
    lda     #CH376_RETRY_NAK_FOREVER ; Default value
    jsr     usb_set_retry
    pla

    ldy     #$00
    cmp     #CH376_USB_INT_SUCCESS
    beq     @read
    cmp     #USB_INT_NAK
    beq     @nothing
    cmp     #USB_INT_DATA0 ; Packet already received : ignored
    beq     @nothing
    cmp     #USB_INT_DATA1
    beq     @nothing
    jmp     usb_status_to_error

@read:
    ldx     endpoint
    lda     usb_toggles,x
    eor     #$80
    sta     usb_toggles,x

    lda     #CH376_RD_USB_DATA0
    sta     CH376_COMMAND
    nop
    nop
    ldx     CH376_DATA
    beq     @nothing
@loop:
    lda     CH376_DATA
    cpy     size
    bcs     @skip
    sta     (RES),y
    iny
@skip:
    dex
    bne     @loop
@nothing:
    lda     #USB_OK
    rts
.endproc

.bss
endpoint:
    .res 1
size:
    .res 1
