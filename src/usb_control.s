.include "telestrat.inc"
.include "ch376.inc"
.include "usb.inc"

.export usb_control

.import usb_ep0_size
.import usb_set_retry
.import usb_token
.import usb_control_setup
.import usb_status_to_error

.proc usb_control
    ;;@brief Control transfer on endpoint 0. usb_device_open must be called before
    ;;@inputA Low ptr of the request (8 bytes, struct usb_setup). wLength : 255 max
    ;;@inputX High ptr of the request
    ;;@inputMEM_RESB Ptr of the data to send or to receive (not used if wLength = 0)
    ;;@modifyX
    ;;@modifyMEM_RES
    ;;@returnsA USB_OK or USB_ERR_*, Z = 1 if USB_OK
    ;;@returnsY Number of bytes transferred
    ;;@```asm
    ;;@`  lda       #<buffer
    ;;@`  sta       RESB
    ;;@`  lda       #>buffer
    ;;@`  sta       RESB + 1
    ;;@`  lda       #<request
    ;;@`  ldx       #>request
    ;;@`  jsr       usb_control
    ;;@`  bne       error
    ;;@`  rts
    ;;@`request: .byte $80, $06, $00, $01, $00, $00, 18, $00 ; device descriptor
    ;;@`buffer:  .res 18
    ;;@```
    sta     RES
    stx     RES + 1
    lda     #$00
    sta     count

    ldy     #usb_setup::wLength + 1
    lda     (RES),y
    beq     @length_ok
    ldy     #$00
    lda     #USB_ERR_PARAM
    rts
@length_ok:
    dey
    lda     (RES),y
    sta     length

    lda     #CH376_RETRY_NAK_3S
    jsr     usb_set_retry
    jsr     transfer
    jsr     usb_status_to_error
    pha
    lda     #CH376_RETRY_NAK_FOREVER ; Default value
    jsr     usb_set_retry
    ldy     count
    pla
    rts
.endproc

; Returns the ch376 status of the last transaction
.proc transfer
    jsr     usb_control_setup
    bne     @out
    lda     length
    beq     @status_in ; No data
    ldy     #usb_setup::bmRequestType
    lda     (RES),y
    bmi     @data_in

    lda     #$40 ; First data packet is DATA1
    sta     toggle
@next_out:
    lda     length
    sec
    sbc     count
    beq     @status_in ; Everything is sent
    cmp     usb_ep0_size
    bcc     @size_ok
    lda     usb_ep0_size
@size_ok:
    ldx     #CH376_WR_USB_DATA
    stx     CH376_COMMAND
    sta     CH376_DATA
    tax
    ldy     count
@send:
    lda     (RESB),y
    sta     CH376_DATA
    iny
    dex
    bne     @send
    sty     sent
    lda     toggle
    ldx     #USB_PID_OUT
    jsr     usb_token
    bne     @out
    lda     sent
    sta     count
    lda     toggle
    eor     #$40
    sta     toggle
    jmp     @next_out

@status_in:
    lda     #$80 ; The status stage is always DATA1
    ldx     #USB_PID_IN
    jmp     usb_token

@out:
    rts

@data_in:
    lda     #$80
    sta     toggle
@next_in:
    lda     toggle
    ldx     #USB_PID_IN
    jsr     usb_token
    bne     @out
    lda     toggle
    eor     #$80
    sta     toggle

    lda     #CH376_RD_USB_DATA0
    sta     CH376_COMMAND
    nop
    nop
    ldx     CH376_DATA
    stx     sent
    beq     @status_out
@receive:
    lda     CH376_DATA
    ldy     count
    cpy     length
    bcs     @skip ; Never write more than wLength
    sta     (RESB),y
    inc     count
@skip:
    dex
    bne     @receive
    lda     sent
    cmp     usb_ep0_size
    bcc     @status_out ; Short packet : no more data
    lda     count
    cmp     length
    bcc     @next_in

@status_out:
    lda     #CH376_WR_USB_DATA
    sta     CH376_COMMAND
    lda     #$00
    sta     CH376_DATA
    lda     #$40
    ldx     #USB_PID_OUT
    jmp     usb_token
.endproc

.bss
count:
    .res 1
length:
    .res 1
toggle:
    .res 1
sent:
    .res 1
